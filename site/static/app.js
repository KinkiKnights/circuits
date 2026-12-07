// 基板カタログの絞り込み・表裏切り替え・ピン表フィルタ
(function () {
  "use strict";

  // ---- 基板カタログ ----
  var filter = document.getElementById("board-filter");
  if (filter) {
    var text = filter.querySelector("[data-filter-text]");
    var archived = filter.querySelector("[data-filter-archived]");
    var chips = filter.querySelectorAll("[data-filter-cat]");
    var cards = document.querySelectorAll("#board-grid .board-card");
    var empty = document.getElementById("board-empty");
    var cat = "";
    var apply = function () {
      var q = (text.value || "").trim().toLowerCase().split(/\s+/).filter(Boolean);
      var shown = 0;
      cards.forEach(function (c) {
        var ok = (!cat || c.dataset.cat === cat) &&
          (archived.checked || c.dataset.status === "active") &&
          q.every(function (w) { return c.dataset.text.indexOf(w) >= 0; });
        c.hidden = !ok;
        if (ok) shown++;
      });
      empty.hidden = shown > 0;
    };
    chips.forEach(function (b) {
      b.addEventListener("click", function () {
        cat = b.dataset.filterCat;
        chips.forEach(function (x) { x.setAttribute("aria-pressed", String(x === b)); });
        apply();
      });
    });
    text.addEventListener("input", apply);
    archived.addEventListener("change", apply);
    apply();
  }

  // ---- 表面 / 裏面 ----
  document.querySelectorAll("[data-show-side]").forEach(function (btn) {
    btn.addEventListener("click", function () {
      var side = btn.dataset.showSide;
      var gallery = btn.closest(".gallery");
      gallery.querySelectorAll(".gallery-item").forEach(function (f) { f.hidden = f.dataset.side !== side; });
      gallery.querySelectorAll("[data-show-side]").forEach(function (b) { b.setAttribute("aria-pressed", String(b === btn)); });
    });
  });

  // ---- ピン表 ----
  document.querySelectorAll("details.pins").forEach(function (box) {
    var input = box.querySelector("[data-pin-filter]");
    var toggle = box.querySelector("[data-show-unconnected]");
    var rows = box.querySelectorAll("tbody tr");
    var apply = function () {
      var q = (input.value || "").trim().toLowerCase();
      rows.forEach(function (r) {
        var ok = (toggle.checked || !r.classList.contains("unconnected")) &&
          (!q || r.textContent.toLowerCase().indexOf(q) >= 0);
        r.hidden = !ok;
      });
    };
    input.addEventListener("input", apply);
    toggle.addEventListener("change", apply);
  });
})();
