"""KiCad ネットリスト (kicadxml) を解析して、ピン表・コネクタ・BOM を作る。"""
from __future__ import annotations

import re
import xml.etree.ElementTree as ET
from dataclasses import dataclass, field
from pathlib import Path

MCU_RE = re.compile(r"RP2350|RP2040|STM32|ESP32|XIAO|ATmega|nRF5", re.I)
CONNECTOR_REF_RE = re.compile(r"^(J|CN|P|CON)\d+$")
POWER_NET_RE = re.compile(r"^(GND|AGND|DGND|PGND|VCC|VDD|VBUS|VSYS|\+?\d+V\d*|\+?\d+\.\d+V|3V3|5V|VIN|IOVDD|DVDD|ADC_AVDD|USB_OTP_VDD|VREG_.*|QSPI_IOVDD)$", re.I)


def natural_key(s: str):
    return [int(t) if t.isdigit() else t.lower() for t in re.split(r"(\d+)", s)]


@dataclass
class Component:
    ref: str
    value: str
    footprint: str
    lib: str
    part: str
    description: str = ""
    fields: dict[str, str] = field(default_factory=dict)
    dnp: bool = False
    exclude_from_bom: bool = False


@dataclass
class Node:
    ref: str
    pin: str
    function: str
    pintype: str


@dataclass
class Net:
    name: str
    nodes: list[Node]

    @property
    def display(self) -> str:
        n = self.name.lstrip("/")
        return n

    @property
    def is_unconnected(self) -> bool:
        return self.name.startswith("unconnected-") or len(self.nodes) <= 1

    @property
    def is_auto_named(self) -> bool:
        return self.name.startswith("Net-(")


@dataclass
class PinRow:
    pin: str
    function: str
    net: str
    connected_to: list[str]
    unconnected: bool
    auto_named: bool
    power: bool


@dataclass
class ConnectorInfo:
    ref: str
    value: str
    footprint: str
    pins: list[PinRow]


@dataclass
class BomLine:
    refs: list[str]
    value: str
    footprint: str
    qty: int
    lcsc: str
    dnp: bool


class Netlist:
    def __init__(self, path: Path):
        root = ET.parse(path).getroot()
        self.components: dict[str, Component] = {}
        for c in root.find("components") or []:
            ls = c.find("libsource")
            fields = {f.get("name"): (f.text or "") for f in c.findall("fields/field")}
            props = {p.get("name"): p.get("value") for p in c.findall("property")}
            comp = Component(
                ref=c.get("ref"),
                value=c.findtext("value") or "",
                footprint=c.findtext("footprint") or "",
                lib=ls.get("lib") if ls is not None else "",
                part=ls.get("part") if ls is not None else "",
                description=(ls.get("description") if ls is not None else "") or c.findtext("description") or "",
                fields={**fields, **{k: v or "" for k, v in props.items()}},
                dnp="dnp" in props,
                exclude_from_bom="exclude_from_bom" in props,
            )
            self.components[comp.ref] = comp
        self.nets: list[Net] = []
        self.net_of: dict[tuple[str, str], Net] = {}
        for n in root.find("nets") or []:
            nodes = [Node(nd.get("ref"), nd.get("pin"), nd.get("pinfunction") or "", nd.get("pintype") or "")
                     for nd in n.findall("node")]
            net = Net(n.get("name") or "", nodes)
            self.nets.append(net)
            for nd in nodes:
                self.net_of[(nd.ref, nd.pin)] = net

    # ---- MCU ----
    def detect_mcus(self) -> list[Component]:
        res = [c for c in self.components.values() if MCU_RE.search(f"{c.part} {c.value}")]
        return sorted(res, key=lambda c: natural_key(c.ref))

    def _pin_rows(self, ref: str) -> list[PinRow]:
        rows = []
        for (r, pin), net in self.net_of.items():
            if r != ref:
                continue
            node = next(nd for nd in net.nodes if nd.ref == r and nd.pin == pin)
            others = [f"{nd.ref} {nd.function}" if nd.function and nd.function != nd.pin and not nd.function.startswith("Pin_")
                      else f"{nd.ref}.{nd.pin}" for nd in net.nodes if nd.ref != ref]
            others.sort(key=natural_key)
            rows.append(PinRow(
                pin=pin,
                function=node.function,
                net=net.display,
                connected_to=others,
                unconnected=net.is_unconnected,
                auto_named=net.is_auto_named,
                power=node.pintype.startswith("power") or bool(POWER_NET_RE.match(net.display)),
            ))
        return rows

    def mcu_pins(self, ref: str) -> list[PinRow]:
        """MCU の IO ピン一覧（電源ピンは除く）。GPIO 名順に並べる。"""
        rows = [r for r in self._pin_rows(ref) if not r.power]

        def key(r: PinRow):
            m = re.match(r"(GPIO|P[A-K]|IO)(\d+)", r.function)
            if m:
                return (0, m.group(1), int(m.group(2)))
            return (1, r.function or "~", int(r.pin) if r.pin.isdigit() else 0)
        return sorted(rows, key=key)

    # ---- コネクタ ----
    def connectors(self) -> list[ConnectorInfo]:
        res = []
        for c in self.components.values():
            if not CONNECTOR_REF_RE.match(c.ref):
                continue
            pins = sorted(self._pin_rows(c.ref), key=lambda r: natural_key(r.pin))
            if not pins or all(p.unconnected for p in pins):
                continue
            res.append(ConnectorInfo(c.ref, c.value, c.footprint, pins))
        return sorted(res, key=lambda c: natural_key(c.ref))

    # ---- BOM ----
    def bom(self) -> list[BomLine]:
        groups: dict[tuple, list[Component]] = {}
        for c in self.components.values():
            if c.exclude_from_bom or c.ref.startswith("#"):
                continue
            lcsc = next((v for k, v in c.fields.items() if k and k.upper() in ("LCSC", "LCSC PART", "LCSC_PART", "JLCPCB")), "")
            key = (c.value, c.footprint, lcsc, c.dnp)
            groups.setdefault(key, []).append(c)
        lines = []
        for (value, fp, lcsc, dnp), comps in groups.items():
            refs = sorted((c.ref for c in comps), key=natural_key)
            lines.append(BomLine(refs, value, fp.split(":")[-1], len(refs), lcsc, dnp))
        return sorted(lines, key=lambda l: natural_key(l.refs[0]))
