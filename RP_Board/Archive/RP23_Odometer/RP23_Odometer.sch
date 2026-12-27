(kicad_sch
	(version 20260306)
	(generator "eeschema")
	(generator_version "10.0")
	(uuid "1a697abc-9a67-49bf-b8a5-24fe0cb23eb6")
	(paper "A3")
	(title_block
		(title "RP2350 60QFN Minimal Design Example")
		(date "2020-12-18")
		(rev "REV1")
		(company "Raspberry Pi (Trading) Ltd")
	)
	(lib_symbols
		(symbol "Connector:USB_B_Micro"
			(pin_names
				(offset 1.016)
			)
			(exclude_from_sim no)
			(in_bom yes)
			(on_board yes)
			(in_pos_files yes)
			(duplicate_pin_numbers_are_jumpers no)
			(property "Reference" "J"
				(at -5.08 11.43 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
					(justify left)
				)
			)
			(property "Value" "USB_B_Micro"
				(at -5.08 8.89 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
					(justify left)
				)
			)
			(property "Footprint" ""
				(at 3.81 -1.27 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Datasheet" ""
				(at 3.81 -1.27 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Description" "USB Micro Type B connector"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_keywords" "connector USB micro"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_fp_filters" "USB*Micro*B*"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(symbol "USB_B_Micro_0_1"
				(rectangle
					(start -5.08 -7.62)
					(end 5.08 7.62)
					(stroke
						(width 0.254)
						(type default)
					)
					(fill
						(type background)
					)
				)
				(polyline
					(pts
						(xy -4.699 5.842) (xy -4.699 5.588) (xy -4.445 4.826) (xy -4.445 4.572) (xy -1.651 4.572) (xy -1.651 4.826)
						(xy -1.397 5.588) (xy -1.397 5.842) (xy -4.699 5.842)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(polyline
					(pts
						(xy -4.318 5.588) (xy -1.778 5.588) (xy -2.032 4.826) (xy -4.064 4.826) (xy -4.318 5.588)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type outline)
					)
				)
				(circle
					(center -3.81 2.159)
					(radius 0.635)
					(stroke
						(width 0.254)
						(type default)
					)
					(fill
						(type outline)
					)
				)
				(polyline
					(pts
						(xy -3.175 2.159) (xy -2.54 2.159) (xy -1.27 3.429) (xy -0.635 3.429)
					)
					(stroke
						(width 0.254)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(polyline
					(pts
						(xy -2.54 2.159) (xy -1.905 2.159) (xy -1.27 0.889) (xy 0 0.889)
					)
					(stroke
						(width 0.254)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(polyline
					(pts
						(xy -1.905 2.159) (xy 0.635 2.159)
					)
					(stroke
						(width 0.254)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(circle
					(center -0.635 3.429)
					(radius 0.381)
					(stroke
						(width 0.254)
						(type default)
					)
					(fill
						(type outline)
					)
				)
				(rectangle
					(start -0.127 -7.62)
					(end 0.127 -6.858)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 0.254 1.27)
					(end -0.508 0.508)
					(stroke
						(width 0.254)
						(type default)
					)
					(fill
						(type outline)
					)
				)
				(polyline
					(pts
						(xy 0.635 2.794) (xy 0.635 1.524) (xy 1.905 2.159) (xy 0.635 2.794)
					)
					(stroke
						(width 0.254)
						(type default)
					)
					(fill
						(type outline)
					)
				)
				(rectangle
					(start 5.08 4.953)
					(end 4.318 5.207)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 5.08 -0.127)
					(end 4.318 0.127)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 5.08 -2.667)
					(end 4.318 -2.413)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 5.08 -5.207)
					(end 4.318 -4.953)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
			)
			(symbol "USB_B_Micro_1_1"
				(pin power_out line
					(at 7.62 5.08 180)
					(length 2.54)
					(name "VBUS"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin bidirectional line
					(at 7.62 -2.54 180)
					(length 2.54)
					(name "D-"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "2"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin bidirectional line
					(at 7.62 0 180)
					(length 2.54)
					(name "D+"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "3"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 -5.08 180)
					(length 2.54)
					(name "ID"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "4"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin power_out line
					(at 0 -10.16 90)
					(length 2.54)
					(name "GND"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "5"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -2.54 -10.16 90)
					(length 2.54)
					(name "Shield"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "SH"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
			)
			(embedded_fonts no)
		)
		(symbol "Connector_Generic:Conn_01x02"
			(pin_names
				(offset 1.016)
				(hide yes)
			)
			(exclude_from_sim no)
			(in_bom yes)
			(on_board yes)
			(in_pos_files yes)
			(duplicate_pin_numbers_are_jumpers no)
			(property "Reference" "J"
				(at 0 2.54 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Value" "Conn_01x02"
				(at 0 -5.08 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Footprint" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Datasheet" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Description" "Generic connector, single row, 01x02, script generated (kicad-library-utils/schlib/autogen/connector/)"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_keywords" "connector"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_fp_filters" "Connector*:*_1x??_*"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(symbol "Conn_01x02_1_1"
				(rectangle
					(start -1.27 1.27)
					(end 1.27 -3.81)
					(stroke
						(width 0.254)
						(type default)
					)
					(fill
						(type background)
					)
				)
				(rectangle
					(start -1.27 0.127)
					(end 0 -0.127)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 -2.413)
					(end 0 -2.667)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(pin passive line
					(at -5.08 0 0)
					(length 3.81)
					(name "Pin_1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 -2.54 0)
					(length 3.81)
					(name "Pin_2"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "2"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
			)
			(embedded_fonts no)
		)
		(symbol "Connector_Generic:Conn_02x18_Odd_Even"
			(pin_names
				(offset 1.016)
				(hide yes)
			)
			(exclude_from_sim no)
			(in_bom yes)
			(on_board yes)
			(in_pos_files yes)
			(duplicate_pin_numbers_are_jumpers no)
			(property "Reference" "J"
				(at 1.27 22.86 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Value" "Conn_02x18_Odd_Even"
				(at 1.27 -25.4 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Footprint" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Datasheet" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Description" "Generic connector, double row, 02x18, odd/even pin numbering scheme (row 1 odd numbers, row 2 even numbers), script generated (kicad-library-utils/schlib/autogen/connector/)"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_keywords" "connector"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_fp_filters" "Connector*:*_2x??_*"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(symbol "Conn_02x18_Odd_Even_1_1"
				(rectangle
					(start -1.27 21.59)
					(end 3.81 -24.13)
					(stroke
						(width 0.254)
						(type default)
					)
					(fill
						(type background)
					)
				)
				(rectangle
					(start -1.27 20.447)
					(end 0 20.193)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 17.907)
					(end 0 17.653)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 15.367)
					(end 0 15.113)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 12.827)
					(end 0 12.573)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 10.287)
					(end 0 10.033)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 7.747)
					(end 0 7.493)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 5.207)
					(end 0 4.953)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 2.667)
					(end 0 2.413)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 0.127)
					(end 0 -0.127)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 -2.413)
					(end 0 -2.667)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 -4.953)
					(end 0 -5.207)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 -7.493)
					(end 0 -7.747)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 -10.033)
					(end 0 -10.287)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 -12.573)
					(end 0 -12.827)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 -15.113)
					(end 0 -15.367)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 -17.653)
					(end 0 -17.907)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 -20.193)
					(end 0 -20.447)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.27 -22.733)
					(end 0 -22.987)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 20.447)
					(end 2.54 20.193)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 17.907)
					(end 2.54 17.653)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 15.367)
					(end 2.54 15.113)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 12.827)
					(end 2.54 12.573)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 10.287)
					(end 2.54 10.033)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 7.747)
					(end 2.54 7.493)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 5.207)
					(end 2.54 4.953)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 2.667)
					(end 2.54 2.413)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 0.127)
					(end 2.54 -0.127)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 -2.413)
					(end 2.54 -2.667)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 -4.953)
					(end 2.54 -5.207)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 -7.493)
					(end 2.54 -7.747)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 -10.033)
					(end 2.54 -10.287)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 -12.573)
					(end 2.54 -12.827)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 -15.113)
					(end 2.54 -15.367)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 -17.653)
					(end 2.54 -17.907)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 -20.193)
					(end 2.54 -20.447)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start 3.81 -22.733)
					(end 2.54 -22.987)
					(stroke
						(width 0.1524)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(pin passive line
					(at -5.08 20.32 0)
					(length 3.81)
					(name "Pin_1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 20.32 180)
					(length 3.81)
					(name "Pin_2"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "2"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 17.78 0)
					(length 3.81)
					(name "Pin_3"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "3"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 17.78 180)
					(length 3.81)
					(name "Pin_4"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "4"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 15.24 0)
					(length 3.81)
					(name "Pin_5"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "5"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 15.24 180)
					(length 3.81)
					(name "Pin_6"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "6"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 12.7 0)
					(length 3.81)
					(name "Pin_7"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "7"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 12.7 180)
					(length 3.81)
					(name "Pin_8"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "8"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 10.16 0)
					(length 3.81)
					(name "Pin_9"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "9"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 10.16 180)
					(length 3.81)
					(name "Pin_10"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "10"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 7.62 0)
					(length 3.81)
					(name "Pin_11"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "11"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 7.62 180)
					(length 3.81)
					(name "Pin_12"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "12"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 5.08 0)
					(length 3.81)
					(name "Pin_13"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "13"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 5.08 180)
					(length 3.81)
					(name "Pin_14"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "14"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 2.54 0)
					(length 3.81)
					(name "Pin_15"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "15"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 2.54 180)
					(length 3.81)
					(name "Pin_16"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "16"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 0 0)
					(length 3.81)
					(name "Pin_17"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "17"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 0 180)
					(length 3.81)
					(name "Pin_18"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "18"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 -2.54 0)
					(length 3.81)
					(name "Pin_19"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "19"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 -2.54 180)
					(length 3.81)
					(name "Pin_20"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "20"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 -5.08 0)
					(length 3.81)
					(name "Pin_21"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "21"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 -5.08 180)
					(length 3.81)
					(name "Pin_22"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "22"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 -7.62 0)
					(length 3.81)
					(name "Pin_23"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "23"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 -7.62 180)
					(length 3.81)
					(name "Pin_24"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "24"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 -10.16 0)
					(length 3.81)
					(name "Pin_25"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "25"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 -10.16 180)
					(length 3.81)
					(name "Pin_26"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "26"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 -12.7 0)
					(length 3.81)
					(name "Pin_27"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "27"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 -12.7 180)
					(length 3.81)
					(name "Pin_28"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "28"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 -15.24 0)
					(length 3.81)
					(name "Pin_29"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "29"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 -15.24 180)
					(length 3.81)
					(name "Pin_30"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "30"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 -17.78 0)
					(length 3.81)
					(name "Pin_31"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "31"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 -17.78 180)
					(length 3.81)
					(name "Pin_32"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "32"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 -20.32 0)
					(length 3.81)
					(name "Pin_33"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "33"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 -20.32 180)
					(length 3.81)
					(name "Pin_34"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "34"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at -5.08 -22.86 0)
					(length 3.81)
					(name "Pin_35"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "35"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 7.62 -22.86 180)
					(length 3.81)
					(name "Pin_36"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "36"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
			)
			(embedded_fonts no)
		)
		(symbol "Device:C"
			(pin_numbers
				(hide yes)
			)
			(pin_names
				(offset 0.254)
			)
			(exclude_from_sim no)
			(in_bom yes)
			(on_board yes)
			(in_pos_files yes)
			(duplicate_pin_numbers_are_jumpers no)
			(property "Reference" "C"
				(at 0.635 2.54 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
					(justify left)
				)
			)
			(property "Value" "C"
				(at 0.635 -2.54 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
					(justify left)
				)
			)
			(property "Footprint" ""
				(at 0.9652 -3.81 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Datasheet" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Description" "Unpolarized capacitor"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_keywords" "cap capacitor"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_fp_filters" "C_*"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(symbol "C_0_1"
				(polyline
					(pts
						(xy -2.032 0.762) (xy 2.032 0.762)
					)
					(stroke
						(width 0.508)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(polyline
					(pts
						(xy -2.032 -0.762) (xy 2.032 -0.762)
					)
					(stroke
						(width 0.508)
						(type default)
					)
					(fill
						(type none)
					)
				)
			)
			(symbol "C_1_1"
				(pin passive line
					(at 0 3.81 270)
					(length 2.794)
					(name ""
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 0 -3.81 90)
					(length 2.794)
					(name ""
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "2"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
			)
			(embedded_fonts no)
		)
		(symbol "Device:Crystal"
			(pin_numbers
				(hide yes)
			)
			(pin_names
				(offset 1.016)
				(hide yes)
			)
			(exclude_from_sim no)
			(in_bom yes)
			(on_board yes)
			(in_pos_files yes)
			(duplicate_pin_numbers_are_jumpers no)
			(property "Reference" "Y"
				(at 0 3.81 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Value" "Crystal"
				(at 0 -3.81 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Footprint" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Datasheet" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Description" "Two pin crystal"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_keywords" "quartz ceramic resonator oscillator"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_fp_filters" "Crystal*"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(symbol "Crystal_0_1"
				(polyline
					(pts
						(xy -2.54 0) (xy -1.905 0)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(polyline
					(pts
						(xy -1.905 -1.27) (xy -1.905 1.27)
					)
					(stroke
						(width 0.508)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(rectangle
					(start -1.143 2.54)
					(end 1.143 -2.54)
					(stroke
						(width 0.3048)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(polyline
					(pts
						(xy 1.905 -1.27) (xy 1.905 1.27)
					)
					(stroke
						(width 0.508)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(polyline
					(pts
						(xy 2.54 0) (xy 1.905 0)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
			)
			(symbol "Crystal_1_1"
				(pin passive line
					(at -3.81 0 0)
					(length 1.27)
					(name "1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 3.81 0 180)
					(length 1.27)
					(name "2"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "2"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
			)
			(embedded_fonts no)
		)
		(symbol "Device:R"
			(pin_numbers
				(hide yes)
			)
			(pin_names
				(offset 0)
			)
			(exclude_from_sim no)
			(in_bom yes)
			(on_board yes)
			(in_pos_files yes)
			(duplicate_pin_numbers_are_jumpers no)
			(property "Reference" "R"
				(at 2.032 0 90)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Value" "R"
				(at 0 0 90)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Footprint" ""
				(at -1.778 0 90)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Datasheet" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Description" "Resistor"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_keywords" "R res resistor"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_fp_filters" "R_*"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(symbol "R_0_1"
				(rectangle
					(start -1.016 -2.54)
					(end 1.016 2.54)
					(stroke
						(width 0.254)
						(type default)
					)
					(fill
						(type none)
					)
				)
			)
			(symbol "R_1_1"
				(pin passive line
					(at 0 3.81 270)
					(length 1.27)
					(name ""
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin passive line
					(at 0 -3.81 90)
					(length 1.27)
					(name ""
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "2"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
			)
			(embedded_fonts no)
		)
		(symbol "Mechanical:MountingHole"
			(pin_names
				(offset 1.016)
			)
			(exclude_from_sim no)
			(in_bom no)
			(on_board yes)
			(in_pos_files yes)
			(duplicate_pin_numbers_are_jumpers no)
			(property "Reference" "H"
				(at 0 5.08 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Value" "MountingHole"
				(at 0 3.175 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Footprint" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Datasheet" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Description" "Mounting Hole without connection"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_keywords" "mounting hole"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_fp_filters" "MountingHole*"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(symbol "MountingHole_0_1"
				(circle
					(center 0 0)
					(radius 1.27)
					(stroke
						(width 1.27)
						(type default)
					)
					(fill
						(type none)
					)
				)
			)
			(embedded_fonts no)
		)
		(symbol "Memory_Flash:W25Q128JVS"
			(exclude_from_sim no)
			(in_bom yes)
			(on_board yes)
			(in_pos_files yes)
			(duplicate_pin_numbers_are_jumpers no)
			(property "Reference" "U"
				(at -6.35 11.43 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Value" "W25Q128JVS"
				(at 7.62 11.43 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Footprint" "Package_SO:SOIC-8_5.3x5.3mm_P1.27mm"
				(at 0 22.86 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Datasheet" "https://www.winbond.com/resource-files/w25q128jv_dtr%20revc%2003272018%20plus.pdf"
				(at 0 25.4 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Description" "128Mbit / 16MiB Serial Flash Memory, Standard/Dual/Quad SPI, 2.7-3.6V, SOIC-8"
				(at 0 27.94 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_keywords" "flash memory SPI QPI DTR"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_fp_filters" "*SOIC*5.3x5.3mm*P1.27mm*"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(symbol "W25Q128JVS_0_1"
				(rectangle
					(start -7.62 10.16)
					(end 10.16 -10.16)
					(stroke
						(width 0.254)
						(type default)
					)
					(fill
						(type background)
					)
				)
			)
			(symbol "W25Q128JVS_1_1"
				(pin input line
					(at -10.16 7.62 0)
					(length 2.54)
					(name "~{CS}"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin bidirectional line
					(at -10.16 0 0)
					(length 2.54)
					(name "DO/IO_{1}"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "2"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin bidirectional line
					(at -10.16 -2.54 0)
					(length 2.54)
					(name "~{WP}/IO_{2}"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "3"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin power_in line
					(at 0 -12.7 90)
					(length 2.54)
					(name "GND"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "4"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin bidirectional line
					(at -10.16 2.54 0)
					(length 2.54)
					(name "DI/IO_{0}"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "5"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin input line
					(at -10.16 5.08 0)
					(length 2.54)
					(name "CLK"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "6"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin bidirectional line
					(at -10.16 -5.08 0)
					(length 2.54)
					(name "~{HOLD}/~{RESET}/IO_{3}"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "7"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin power_in line
					(at 0 12.7 270)
					(length 2.54)
					(name "VCC"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "8"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
			)
			(embedded_fonts no)
		)
		(symbol "Regulator_Linear:NCP1117-3.3_SOT223"
			(exclude_from_sim no)
			(in_bom yes)
			(on_board yes)
			(in_pos_files yes)
			(duplicate_pin_numbers_are_jumpers no)
			(property "Reference" "U"
				(at -3.81 3.175 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Value" "NCP1117-3.3_SOT223"
				(at 0 3.175 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
					(justify left)
				)
			)
			(property "Footprint" "Package_TO_SOT_SMD:SOT-223-3_TabPin2"
				(at 0 5.08 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Datasheet" "http://www.onsemi.com/pub_link/Collateral/NCP1117-D.PDF"
				(at 2.54 -6.35 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Description" "1A Low drop-out regulator, Fixed Output 3.3V, SOT-223"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_keywords" "REGULATOR LDO 3.3V"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_fp_filters" "SOT?223*TabPin2*"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(symbol "NCP1117-3.3_SOT223_0_1"
				(rectangle
					(start -5.08 -5.08)
					(end 5.08 1.905)
					(stroke
						(width 0.254)
						(type default)
					)
					(fill
						(type background)
					)
				)
			)
			(symbol "NCP1117-3.3_SOT223_1_1"
				(pin power_in line
					(at 0 -7.62 90)
					(length 2.54)
					(name "GND"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin power_out line
					(at 7.62 0 180)
					(length 2.54)
					(name "VO"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "2"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
				(pin power_in line
					(at -7.62 0 0)
					(length 2.54)
					(name "VI"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "3"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
			)
			(embedded_fonts no)
		)
		(symbol "power:+1V1"
			(power global)
			(pin_numbers
				(hide yes)
			)
			(pin_names
				(offset 0)
				(hide yes)
			)
			(exclude_from_sim no)
			(in_bom yes)
			(on_board yes)
			(in_pos_files yes)
			(duplicate_pin_numbers_are_jumpers no)
			(property "Reference" "#PWR"
				(at 0 -3.81 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Value" "+1V1"
				(at 0 3.556 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Footprint" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Datasheet" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Description" "Power symbol creates a global label with name \"+1V1\""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_keywords" "global power"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(symbol "+1V1_0_1"
				(polyline
					(pts
						(xy -0.762 1.27) (xy 0 2.54)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(polyline
					(pts
						(xy 0 2.54) (xy 0.762 1.27)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(polyline
					(pts
						(xy 0 0) (xy 0 2.54)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
			)
			(symbol "+1V1_1_1"
				(pin power_in line
					(at 0 0 90)
					(length 0)
					(name ""
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
			)
			(embedded_fonts no)
		)
		(symbol "power:+3V3"
			(power global)
			(pin_numbers
				(hide yes)
			)
			(pin_names
				(offset 0)
				(hide yes)
			)
			(exclude_from_sim no)
			(in_bom yes)
			(on_board yes)
			(in_pos_files yes)
			(duplicate_pin_numbers_are_jumpers no)
			(property "Reference" "#PWR"
				(at 0 -3.81 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Value" "+3V3"
				(at 0 3.556 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Footprint" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Datasheet" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Description" "Power symbol creates a global label with name \"+3V3\""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_keywords" "global power"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(symbol "+3V3_0_1"
				(polyline
					(pts
						(xy -0.762 1.27) (xy 0 2.54)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(polyline
					(pts
						(xy 0 2.54) (xy 0.762 1.27)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(polyline
					(pts
						(xy 0 0) (xy 0 2.54)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
			)
			(symbol "+3V3_1_1"
				(pin power_in line
					(at 0 0 90)
					(length 0)
					(name ""
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
			)
			(embedded_fonts no)
		)
		(symbol "power:GND"
			(power global)
			(pin_numbers
				(hide yes)
			)
			(pin_names
				(offset 0)
				(hide yes)
			)
			(exclude_from_sim no)
			(in_bom yes)
			(on_board yes)
			(in_pos_files yes)
			(duplicate_pin_numbers_are_jumpers no)
			(property "Reference" "#PWR"
				(at 0 -6.35 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Value" "GND"
				(at 0 -3.81 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Footprint" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Datasheet" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Description" "Power symbol creates a global label with name \"GND\" , ground"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_keywords" "global power"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(symbol "GND_0_1"
				(polyline
					(pts
						(xy 0 0) (xy 0 -1.27) (xy 1.27 -1.27) (xy 0 -2.54) (xy -1.27 -1.27) (xy 0 -1.27)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
			)
			(symbol "GND_1_1"
				(pin power_in line
					(at 0 0 270)
					(length 0)
					(name ""
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
			)
			(embedded_fonts no)
		)
		(symbol "power:VBUS"
			(power global)
			(pin_numbers
				(hide yes)
			)
			(pin_names
				(offset 0)
				(hide yes)
			)
			(exclude_from_sim no)
			(in_bom yes)
			(on_board yes)
			(in_pos_files yes)
			(duplicate_pin_numbers_are_jumpers no)
			(property "Reference" "#PWR"
				(at 0 -3.81 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Value" "VBUS"
				(at 0 3.556 0)
				(show_name no)
				(do_not_autoplace no)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Footprint" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Datasheet" ""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "Description" "Power symbol creates a global label with name \"VBUS\""
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(property "ki_keywords" "global power"
				(at 0 0 0)
				(show_name no)
				(do_not_autoplace no)
				(hide yes)
				(effects
					(font
						(size 1.27 1.27)
					)
				)
			)
			(symbol "VBUS_0_1"
				(polyline
					(pts
						(xy -0.762 1.27) (xy 0 2.54)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(polyline
					(pts
						(xy 0 2.54) (xy 0.762 1.27)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
				(polyline
					(pts
						(xy 0 0) (xy 0 2.54)
					)
					(stroke
						(width 0)
						(type default)
					)
					(fill
						(type none)
					)
				)
			)
			(symbol "VBUS_1_1"
				(pin power_in line
					(at 0 0 90)
					(length 0)
					(name ""
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
					(number "1"
						(effects
							(font
								(size 1.27 1.27)
							)
						)
					)
				)
			)
			(embedded_fonts no)
		)
	)
	(text "Make sure C8 is close to pin 45 of RP2040"
		(exclude_from_sim no)
		(at 120.65 82.55 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "19e1212b-0ff4-4b73-ba3e-c21fb628dc50")
	)
	(text "Make sure C10 is close to pin 44 of RP2040"
		(exclude_from_sim no)
		(at 231.14 83.82 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "29cff6ed-dbb6-4d1d-8151-34276c121fe4")
	)
	(text "Make sure R3 and R4 are close to RP2040"
		(exclude_from_sim no)
		(at 252.73 100.33 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "622bea22-7e66-4c39-82d0-e538e8ea0da1")
	)
	(text "Power"
		(exclude_from_sim no)
		(at 54.61 33.02 0)
		(effects
			(font
				(size 2.54 2.54)
			)
			(justify left bottom)
		)
		(uuid "65caf8ec-1fc2-4c3d-88b3-9d8287eabc2e")
	)
	(text "IOs"
		(exclude_from_sim no)
		(at 347.98 110.49 0)
		(effects
			(font
				(size 2.54 2.54)
			)
			(justify left bottom)
		)
		(uuid "7597b18b-72e1-4533-acdf-53a840ef4427")
	)
	(text "Crystal"
		(exclude_from_sim no)
		(at 59.69 207.01 0)
		(effects
			(font
				(size 2.54 2.54)
			)
			(justify left bottom)
		)
		(uuid "e2e8b65c-801c-4c5d-880d-85add127a345")
	)
	(text "Flash"
		(exclude_from_sim no)
		(at 46.99 99.06 0)
		(effects
			(font
				(size 2.54 2.54)
			)
			(justify left bottom)
		)
		(uuid "e8bed0c1-0690-41ae-9c7d-b4966b8a2ee0")
	)
	(junction
		(at 157.48 71.12)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "01228621-5405-4634-9ac3-f6afee63ec53")
	)
	(junction
		(at 204.47 81.28)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "023b82be-de3e-4047-82d8-63d48a3bec3b")
	)
	(junction
		(at 93.98 44.45)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "096f471b-f1fb-4ebd-a550-b1c5d30f03ce")
	)
	(junction
		(at 384.81 129.54)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "0c9f62d8-8e4d-4c4e-bf89-f859bb1ed9c9")
	)
	(junction
		(at 384.81 154.94)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "13c9735a-98d8-4ad1-aa3b-27f84f164cbb")
	)
	(junction
		(at 78.74 115.57)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "15fd2378-e2cd-47ee-84bf-e2d66e4c009f")
	)
	(junction
		(at 63.5 125.73)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "1a51db8c-828b-4a21-8ced-2857a8795c82")
	)
	(junction
		(at 269.24 72.39)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "1b688f0f-18eb-421b-a7b9-66a429bce5d7")
	)
	(junction
		(at 177.8 81.28)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "258fc358-68fa-427b-904e-3b3e751e7930")
	)
	(junction
		(at 384.81 132.08)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "2594f25d-3bd0-4659-80e9-8fde183d252b")
	)
	(junction
		(at 234.95 72.39)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "262ecbc8-78d8-446a-b806-e553908c24b7")
	)
	(junction
		(at 214.63 81.28)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "2d0ced09-50d5-4bdb-9390-a9a68e527a4d")
	)
	(junction
		(at 207.01 81.28)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "32be8d8a-49d1-4aa4-b5ae-bd077edeefda")
	)
	(junction
		(at 384.81 157.48)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "3c9a1786-1002-4be1-b115-aafc07676406")
	)
	(junction
		(at 194.31 81.28)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "43642b79-ffcd-42bf-b755-2b13c41253f9")
	)
	(junction
		(at 384.81 165.1)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "453f786e-cd9c-42ee-a665-3149a3578f21")
	)
	(junction
		(at 384.81 134.62)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "47f3a31d-b5e0-426b-9628-fe00a0ddc47e")
	)
	(junction
		(at 384.81 162.56)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "50b41cfe-0159-45e0-8fa1-a8ff7272124e")
	)
	(junction
		(at 312.42 165.1)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "51339839-acd8-490e-81f3-d89da086a0f2")
	)
	(junction
		(at 312.42 134.62)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "52184122-f6af-4424-b97d-2f703ac3c0dd")
	)
	(junction
		(at 312.42 142.24)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "5bd2910e-85c8-49fd-9a69-11e287182206")
	)
	(junction
		(at 66.04 228.6)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "5bed4c8d-8a24-4044-b958-f75e189512df")
	)
	(junction
		(at 234.95 60.96)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "5cc2bf1c-ff67-452b-b868-832a72611ee6")
	)
	(junction
		(at 312.42 124.46)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "60a1eb86-385f-44a5-bede-c30976dfd5df")
	)
	(junction
		(at 58.42 44.45)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "61558c40-5cd5-4421-899b-87ea06e57c53")
	)
	(junction
		(at 384.81 149.86)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "6a28a141-16b3-4325-93cb-9e2760f2c74a")
	)
	(junction
		(at 312.42 137.16)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "6e644f99-67c3-46e4-9dbe-579d06a842db")
	)
	(junction
		(at 312.42 139.7)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "6ff2f7b1-ecf5-47c2-a59a-cffc77a36939")
	)
	(junction
		(at 177.8 76.2)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "71b337b1-f8df-4164-9ff5-541949ec690b")
	)
	(junction
		(at 312.42 149.86)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "73f64354-5788-47e6-a628-94874779aafb")
	)
	(junction
		(at 78.74 101.6)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "73f7575f-6495-4877-8d2e-6db43ff4de1e")
	)
	(junction
		(at 180.34 81.28)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "750631ba-0c07-4eb1-b2b9-91d026c89da1")
	)
	(junction
		(at 384.81 147.32)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "779cba2b-fa3e-4653-92e3-222d5b63d485")
	)
	(junction
		(at 384.81 152.4)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "781d382f-4375-47bb-8b53-6c3161cc0349")
	)
	(junction
		(at 312.42 132.08)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "80540ab7-192f-474c-a4cc-4bc015a2ef84")
	)
	(junction
		(at 269.24 60.96)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "8267ea55-0bd3-40d4-9be9-6db3dbf39d93")
	)
	(junction
		(at 312.42 127)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "826b9738-e61e-4a4c-bb05-7629df78540a")
	)
	(junction
		(at 292.1 72.39)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "8431eb71-58b6-44b8-90de-8dc5e6a251da")
	)
	(junction
		(at 312.42 157.48)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "84a06542-af74-4a84-a84c-c343e6a5b926")
	)
	(junction
		(at 312.42 129.54)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "868adb97-d140-4cae-b032-4051ebe4bb0d")
	)
	(junction
		(at 44.45 228.6)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "88bbcb83-504a-4b11-b275-6bb550bff2b9")
	)
	(junction
		(at 223.52 60.96)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "8bd8258e-c483-449f-a3b7-104e3e13bbf2")
	)
	(junction
		(at 312.42 162.56)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "8dabcc0d-88f6-4b35-ba5a-c4d1c34a5dac")
	)
	(junction
		(at 384.81 144.78)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "92ebde4b-b508-41c7-ad30-79e453028f5b")
	)
	(junction
		(at 384.81 160.02)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "93acf726-49d6-41c0-b73c-4e100f57811f")
	)
	(junction
		(at 312.42 160.02)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "93bb23e8-e40e-4bc2-946a-67eeebf004ed")
	)
	(junction
		(at 168.91 60.96)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "95b69f51-7499-422b-8038-79283a10832f")
	)
	(junction
		(at 48.26 44.45)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "9dd78724-860a-4252-a6de-8352811fb939")
	)
	(junction
		(at 214.63 76.2)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "9fbd5011-850c-4601-b3bd-b1a231ba5fa5")
	)
	(junction
		(at 257.81 60.96)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "a21561c4-314b-44b6-ba74-047474e6261f")
	)
	(junction
		(at 280.67 60.96)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "a6859f46-0f9a-4b8f-a909-951fb3f9650a")
	)
	(junction
		(at 257.81 72.39)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "a8e99ce6-c129-4e63-9721-6de70fae6ffc")
	)
	(junction
		(at 312.42 144.78)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "affa00d0-b1e1-4013-80c8-7357c7db4fbb")
	)
	(junction
		(at 312.42 154.94)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "b0498bb5-e102-40d2-91a9-976ae57d2fdb")
	)
	(junction
		(at 78.74 105.41)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "b35594b8-5bec-480a-918d-58a846136c9a")
	)
	(junction
		(at 177.8 60.96)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "b73f7bbb-9a44-4a83-81d7-8d63ccbc902f")
	)
	(junction
		(at 312.42 147.32)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "b95c76bb-8d68-4a25-9a10-4b9d6a8a0c48")
	)
	(junction
		(at 312.42 152.4)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "c0edf765-1208-4db5-b485-fad75ed4c946")
	)
	(junction
		(at 384.81 139.7)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "cc67e931-ebcc-4761-b186-c8ddbc181ce8")
	)
	(junction
		(at 384.81 124.46)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "cde9b3ac-23b1-44eb-a22a-16a3aef00b80")
	)
	(junction
		(at 246.38 60.96)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "d3803594-1ca9-4607-8c40-73d16ef6038c")
	)
	(junction
		(at 214.63 60.96)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "d760b780-7196-4592-969c-f26117a1d160")
	)
	(junction
		(at 201.93 81.28)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "d922d040-cf1a-4946-bc8c-85791399a341")
	)
	(junction
		(at 246.38 72.39)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "daf835ab-083f-48e6-9bba-7517bac87f33")
	)
	(junction
		(at 30.48 60.96)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "db88c854-717e-40f7-8e40-f3940a7c5247")
	)
	(junction
		(at 384.81 142.24)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "dba75526-1563-4a0e-a576-72b15cfbb7fe")
	)
	(junction
		(at 280.67 72.39)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "df9541f4-06f0-44ee-ab81-2e5083747e62")
	)
	(junction
		(at 210.82 81.28)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "e0d96351-a55d-48c1-8aa5-638fb6e989b3")
	)
	(junction
		(at 384.81 127)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "e4352ccc-2400-4e77-be48-a1160cc31c00")
	)
	(junction
		(at 66.04 218.44)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "eae3fed0-cf35-4a83-8f6e-a9ac526d2189")
	)
	(junction
		(at 199.39 81.28)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "f04e37ea-356a-47f8-b54a-d9d426943ba6")
	)
	(junction
		(at 384.81 137.16)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "f2d15121-b796-4468-bc93-63917fa36030")
	)
	(junction
		(at 196.85 81.28)
		(diameter 0)
		(color 0 0 0 0)
		(uuid "fa71070c-b650-4446-b7de-0370e8357e5f")
	)
	(no_connect
		(at 40.64 54.61)
		(uuid "97356002-24d8-4b73-a7bb-3c697f4bc970")
	)
	(wire
		(pts
			(xy 339.09 124.46) (xy 326.39 124.46)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "00f3d216-3c6e-465d-9737-2252e9d3c7e3")
	)
	(wire
		(pts
			(xy 313.69 165.1) (xy 312.42 165.1)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "0208f38f-7810-49fe-88f0-5a6db8a70c20")
	)
	(wire
		(pts
			(xy 339.09 162.56) (xy 326.39 162.56)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "03594c99-ebc5-4a6e-91ed-fd2ee3d6fc04")
	)
	(wire
		(pts
			(xy 85.09 101.6) (xy 78.74 101.6)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "03719d81-81b7-4458-a3e0-acd05d219648")
	)
	(wire
		(pts
			(xy 339.09 139.7) (xy 326.39 139.7)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "04511f9d-26bb-42e7-a22a-25e52c623d5c")
	)
	(wire
		(pts
			(xy 312.42 154.94) (xy 312.42 157.48)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "08f116e5-5fab-4a36-924b-99da90267e18")
	)
	(wire
		(pts
			(xy 312.42 121.92) (xy 312.42 124.46)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "09373d26-a7e9-4942-acdd-ba435c83e469")
	)
	(wire
		(pts
			(xy 214.63 76.2) (xy 223.52 76.2)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "09480340-f461-404a-a521-7a8136186e8b")
	)
	(wire
		(pts
			(xy 180.34 81.28) (xy 177.8 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "09809552-51c2-4cd5-a1c4-a9d129f79141")
	)
	(wire
		(pts
			(xy 383.54 134.62) (xy 384.81 134.62)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "0a1f99e5-9e8e-4ab0-b436-3468deef295b")
	)
	(wire
		(pts
			(xy 370.84 152.4) (xy 358.14 152.4)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "0abfbe50-ea25-4431-b49b-576ceee10ae4")
	)
	(wire
		(pts
			(xy 383.54 147.32) (xy 384.81 147.32)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "0b7665e3-ac9b-4862-90d4-3f2c1871eb9a")
	)
	(wire
		(pts
			(xy 339.09 144.78) (xy 326.39 144.78)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "0c8c9ca6-8350-4a6d-a4a6-033d2847130f")
	)
	(wire
		(pts
			(xy 46.99 218.44) (xy 44.45 218.44)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "0cd647d8-292a-41bf-b6eb-a5bafe255a31")
	)
	(wire
		(pts
			(xy 229.87 187.96) (xy 245.11 187.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "0d218f5c-ea87-48ac-969d-1131ec59d2d3")
	)
	(wire
		(pts
			(xy 384.81 132.08) (xy 384.81 134.62)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "0d53cfd4-b01a-4c15-9ef1-04d53ae7a27f")
	)
	(wire
		(pts
			(xy 54.61 228.6) (xy 66.04 228.6)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "0d84b459-ff90-403a-8d7f-945b691dea45")
	)
	(wire
		(pts
			(xy 370.84 139.7) (xy 358.14 139.7)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "0da43da7-f0e8-4b2d-ba1d-8cf8efcbf6fe")
	)
	(wire
		(pts
			(xy 384.81 157.48) (xy 384.81 160.02)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "0ee54701-fb79-420d-96f0-33ac006058a3")
	)
	(wire
		(pts
			(xy 384.81 147.32) (xy 384.81 149.86)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "100fd883-dcb4-446d-b5ac-5d7d9b739f1e")
	)
	(wire
		(pts
			(xy 229.87 132.08) (xy 245.11 132.08)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "10714ed3-d21d-4965-8699-3f2af98ad26e")
	)
	(wire
		(pts
			(xy 229.87 116.84) (xy 245.11 116.84)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "111f27fd-bb8f-4d76-b111-77d32c4864be")
	)
	(wire
		(pts
			(xy 229.87 182.88) (xy 245.11 182.88)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "112b8b99-1317-486e-96a3-e6fc75b0d69c")
	)
	(wire
		(pts
			(xy 214.63 60.96) (xy 214.63 76.2)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "11501253-6dc5-42a3-a2a5-4928976e521d")
	)
	(wire
		(pts
			(xy 312.42 152.4) (xy 312.42 154.94)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "1219421c-7e19-4f02-9c0d-1fb12c06009e")
	)
	(wire
		(pts
			(xy 246.38 69.85) (xy 246.38 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "13b8ca30-3269-41d3-a3ec-c7f6e5c31b0a")
	)
	(wire
		(pts
			(xy 313.69 147.32) (xy 312.42 147.32)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "18c4ff36-db5c-4cb9-881c-47d94ea17585")
	)
	(wire
		(pts
			(xy 370.84 137.16) (xy 358.14 137.16)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "19c0371e-1cf9-49ee-83a2-a3ebb872f5f5")
	)
	(wire
		(pts
			(xy 229.87 121.92) (xy 245.11 121.92)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "19f50ead-bcaa-4ca3-861d-597e67fff38e")
	)
	(wire
		(pts
			(xy 229.87 104.14) (xy 241.3 104.14)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "1c83fc4d-7650-42f5-bab3-3ce6d9a73a81")
	)
	(wire
		(pts
			(xy 370.84 160.02) (xy 358.14 160.02)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "1d143fe9-fcc2-44e2-b049-589011c7256e")
	)
	(wire
		(pts
			(xy 214.63 59.69) (xy 214.63 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "1eee3f90-f1e1-4fee-9c52-03da5b2bd542")
	)
	(wire
		(pts
			(xy 339.09 121.92) (xy 339.09 120.65)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "1f176d28-9649-4173-8f19-557f3c4a646a")
	)
	(wire
		(pts
			(xy 234.95 62.23) (xy 234.95 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "213450b2-c0c8-444e-bd2b-0f8ff6f3e999")
	)
	(wire
		(pts
			(xy 229.87 175.26) (xy 245.11 175.26)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "217f4630-d6fd-4c21-b7e0-071f67eee273")
	)
	(wire
		(pts
			(xy 229.87 165.1) (xy 245.11 165.1)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "21d7b062-bf8a-4c79-95d1-cdfdb4e01c82")
	)
	(wire
		(pts
			(xy 66.04 219.71) (xy 66.04 218.44)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "25a81c44-6b92-4551-8476-e9aab670c473")
	)
	(wire
		(pts
			(xy 157.48 62.23) (xy 157.48 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "25ef7345-4874-46f4-b052-351b46577c25")
	)
	(wire
		(pts
			(xy 313.69 134.62) (xy 312.42 134.62)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "27d64763-5cb9-449b-bf8a-5d6455b4f380")
	)
	(wire
		(pts
			(xy 223.52 85.09) (xy 223.52 86.36)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "280be43c-5ec8-408f-95cd-dc302903fd41")
	)
	(wire
		(pts
			(xy 229.87 160.02) (xy 245.11 160.02)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "2afb0167-3552-467b-8db9-5a37fb7a29f2")
	)
	(wire
		(pts
			(xy 177.8 76.2) (xy 177.8 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "2aff1e0e-c908-4960-ae9c-b853b79bf4a0")
	)
	(wire
		(pts
			(xy 339.09 160.02) (xy 326.39 160.02)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "2c9411b7-277c-4c41-9e9a-47fb6e6ffc63")
	)
	(wire
		(pts
			(xy 339.09 142.24) (xy 326.39 142.24)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "2c9466b6-2bf3-4218-8aa0-2f4823843323")
	)
	(wire
		(pts
			(xy 234.95 69.85) (xy 234.95 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "2c9e3ff4-ea33-4702-82ce-cc0b65e10657")
	)
	(wire
		(pts
			(xy 370.84 142.24) (xy 358.14 142.24)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "2ce8396a-4acd-418f-a99a-e770c6dcc3e3")
	)
	(wire
		(pts
			(xy 152.4 124.46) (xy 166.37 124.46)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "2cf3e8d7-74a0-4c07-aa24-73a4f1a55720")
	)
	(wire
		(pts
			(xy 229.87 129.54) (xy 245.11 129.54)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "2dc849cd-4bba-4776-8009-9ddaa583ba83")
	)
	(wire
		(pts
			(xy 91.44 133.35) (xy 107.95 133.35)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "2eda2cab-7953-4614-8b8f-bf761bd591dc")
	)
	(wire
		(pts
			(xy 93.98 44.45) (xy 93.98 43.18)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "30527c75-3ce2-4f6f-a99a-7a7b9f11c12a")
	)
	(wire
		(pts
			(xy 78.74 138.43) (xy 78.74 139.7)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "31817a1e-4cf1-427e-9287-d54e0e5e5205")
	)
	(wire
		(pts
			(xy 201.93 93.98) (xy 201.93 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "31ad27e8-e7b1-4afb-abf0-31ab21b1e11a")
	)
	(wire
		(pts
			(xy 91.44 125.73) (xy 107.95 125.73)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "32b62408-eebb-407d-80f1-31119d998ab1")
	)
	(wire
		(pts
			(xy 313.69 144.78) (xy 312.42 144.78)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "33fedadd-176a-413a-ba32-a9e15fca8341")
	)
	(wire
		(pts
			(xy 78.74 105.41) (xy 78.74 115.57)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "343d3bba-0260-48c6-af30-91d4143b9ad0")
	)
	(wire
		(pts
			(xy 229.87 149.86) (xy 245.11 149.86)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "35653572-a1f9-4913-9c0f-fd91d2af4ec9")
	)
	(wire
		(pts
			(xy 312.42 142.24) (xy 312.42 144.78)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "36098a79-db0a-44be-aa92-2065a9b73bb4")
	)
	(wire
		(pts
			(xy 168.91 77.47) (xy 168.91 76.2)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "37216926-e4eb-49ab-a631-7e7e5017a0da")
	)
	(wire
		(pts
			(xy 229.87 157.48) (xy 245.11 157.48)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "387813a7-afbf-438d-9df7-0aad9b4799ac")
	)
	(wire
		(pts
			(xy 246.38 62.23) (xy 246.38 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "38841fe2-c360-4783-bfd1-5994390a66e1")
	)
	(wire
		(pts
			(xy 370.84 149.86) (xy 358.14 149.86)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "392e06f4-3e53-4bb2-bda7-4a635b0c1f2e")
	)
	(wire
		(pts
			(xy 339.09 165.1) (xy 326.39 165.1)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "39979339-455b-449c-9261-944697947418")
	)
	(wire
		(pts
			(xy 339.09 132.08) (xy 326.39 132.08)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "3b564cec-a002-499a-944e-2624e5ab6821")
	)
	(wire
		(pts
			(xy 223.52 77.47) (xy 223.52 76.2)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "3c9312f5-d2fc-4229-94a4-4aca2364e093")
	)
	(wire
		(pts
			(xy 31.75 128.27) (xy 33.02 128.27)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "3cbd7868-efa8-4a94-a802-ba95d1b5a14e")
	)
	(wire
		(pts
			(xy 166.37 128.27) (xy 152.4 128.27)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "3de7dd7d-5a2d-4056-83e5-4569d7ce6f40")
	)
	(wire
		(pts
			(xy 312.42 127) (xy 312.42 129.54)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "3de8cd2c-f571-40d9-9526-3dc23bd9b8fa")
	)
	(wire
		(pts
			(xy 44.45 218.44) (xy 44.45 228.6)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "3fcf398e-fa5e-4515-8e2b-ebe7def21e89")
	)
	(wire
		(pts
			(xy 30.48 59.69) (xy 30.48 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "413c021d-0ad4-4442-a9ae-82c5868e9547")
	)
	(wire
		(pts
			(xy 339.09 157.48) (xy 326.39 157.48)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "41471e7d-9761-42b3-8257-58323df4c958")
	)
	(wire
		(pts
			(xy 199.39 93.98) (xy 199.39 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "42e67532-1a23-449c-aff3-ba26c09c3a2e")
	)
	(wire
		(pts
			(xy 383.54 139.7) (xy 384.81 139.7)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "45868da7-2666-4822-87d8-47b0620882fc")
	)
	(wire
		(pts
			(xy 196.85 93.98) (xy 196.85 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "462b25e1-3d8d-4eaf-8cd3-b12994e9df11")
	)
	(wire
		(pts
			(xy 30.48 60.96) (xy 30.48 62.23)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "46816132-5245-433d-96b4-a2014cd311c3")
	)
	(wire
		(pts
			(xy 93.98 45.72) (xy 93.98 44.45)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "46b50743-3c59-4e13-82bb-b91e16719bf9")
	)
	(wire
		(pts
			(xy 351.79 186.69) (xy 351.79 189.23)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "46dc7a23-124d-45a0-9ad4-c7247c8509cc")
	)
	(wire
		(pts
			(xy 370.84 134.62) (xy 358.14 134.62)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "48786aed-7052-4e6e-ad6f-c2ffa2fb0bb8")
	)
	(wire
		(pts
			(xy 54.61 130.81) (xy 66.04 130.81)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "493ceca5-b5aa-4364-bae1-f004fbdc8a67")
	)
	(wire
		(pts
			(xy 383.54 152.4) (xy 384.81 152.4)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "4a444daf-2179-409f-9dd4-6f1267456a33")
	)
	(wire
		(pts
			(xy 210.82 93.98) (xy 210.82 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "4ae28617-e8a8-4d7c-bcf9-425c469cc772")
	)
	(wire
		(pts
			(xy 312.42 157.48) (xy 312.42 160.02)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "4dd52b83-19bc-4c7f-a1ee-e10de9bc3e59")
	)
	(wire
		(pts
			(xy 339.09 154.94) (xy 326.39 154.94)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "51b2d003-b3e6-4933-b6c2-b56a1d48dbe2")
	)
	(wire
		(pts
			(xy 40.64 52.07) (xy 49.53 52.07)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "51c7db6f-755f-4b01-b969-99e2f6e64f39")
	)
	(wire
		(pts
			(xy 383.54 132.08) (xy 384.81 132.08)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "5281ff5c-e941-44a3-833a-47a2133dca0e")
	)
	(wire
		(pts
			(xy 313.69 129.54) (xy 312.42 129.54)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "52a6f1bb-a01b-49e6-aacf-0f8677d600e3")
	)
	(wire
		(pts
			(xy 384.81 137.16) (xy 384.81 139.7)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "52cbca3e-8ceb-4262-bcda-32be652f63cb")
	)
	(wire
		(pts
			(xy 207.01 81.28) (xy 210.82 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "52fc42e6-bf67-4194-8437-f2f282721f57")
	)
	(wire
		(pts
			(xy 168.91 62.23) (xy 168.91 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "53d696fc-07c8-41fe-b396-9bc3b44335b8")
	)
	(wire
		(pts
			(xy 339.09 127) (xy 326.39 127)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "540200f7-d4fa-4a0a-a804-7907b73ffbc9")
	)
	(wire
		(pts
			(xy 370.84 162.56) (xy 358.14 162.56)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "5535c6a9-025d-4d5b-8611-6ce976bd2beb")
	)
	(wire
		(pts
			(xy 384.81 154.94) (xy 384.81 157.48)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "555dccd4-65fd-4023-991e-d554ff918586")
	)
	(wire
		(pts
			(xy 280.67 60.96) (xy 292.1 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "558c71a4-e86d-4f88-b523-87b675bc9186")
	)
	(wire
		(pts
			(xy 339.09 121.92) (xy 326.39 121.92)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "567e2288-dd89-4bf0-98e1-490f400e02e7")
	)
	(wire
		(pts
			(xy 168.91 76.2) (xy 177.8 76.2)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "591b8bf4-0284-4198-bb9e-c39cadffd02f")
	)
	(wire
		(pts
			(xy 157.48 71.12) (xy 157.48 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "5996b7f6-ce55-4b57-9059-841a0d014c2e")
	)
	(wire
		(pts
			(xy 384.81 139.7) (xy 384.81 142.24)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "5a183c12-7f63-4581-a47e-03314fc4e07b")
	)
	(wire
		(pts
			(xy 234.95 60.96) (xy 246.38 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "5b837802-103d-4e78-af81-70907c66f8e6")
	)
	(wire
		(pts
			(xy 229.87 147.32) (xy 245.11 147.32)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "5bff40be-3c71-445c-bdec-e5ecf1b21e19")
	)
	(wire
		(pts
			(xy 383.54 127) (xy 384.81 127)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "5c68fb0c-c8e6-4eb3-8703-cc34c739e0a1")
	)
	(wire
		(pts
			(xy 204.47 81.28) (xy 207.01 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "5e061c3b-5283-4685-83d1-253b408a0f21")
	)
	(wire
		(pts
			(xy 87.63 228.6) (xy 97.79 228.6)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "5e707a38-7af9-4430-bedf-645b7aecca2b")
	)
	(wire
		(pts
			(xy 223.52 69.85) (xy 223.52 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "602dc9d5-51e9-4661-a775-51987e1ab9fa")
	)
	(wire
		(pts
			(xy 204.47 93.98) (xy 204.47 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "608c4491-5bf7-4b37-86ed-04e069698dcb")
	)
	(wire
		(pts
			(xy 166.37 152.4) (xy 152.4 152.4)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "60e38a93-674e-49c4-ba12-f18f2cfbcdff")
	)
	(wire
		(pts
			(xy 33.02 59.69) (xy 33.02 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "633c53fa-4e83-4793-b2e4-62f6e671da11")
	)
	(wire
		(pts
			(xy 229.87 167.64) (xy 245.11 167.64)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "6444d98b-8c1d-4a8c-954e-7d71596d588d")
	)
	(wire
		(pts
			(xy 384.81 160.02) (xy 384.81 162.56)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "65bc952d-7b3a-47a5-a281-87fb4820af58")
	)
	(wire
		(pts
			(xy 46.99 228.6) (xy 44.45 228.6)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "6831f5fe-3816-4853-802e-8a1e7c51dd76")
	)
	(wire
		(pts
			(xy 384.81 129.54) (xy 384.81 132.08)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "69e6b8b5-3d23-4f6c-9cc2-309d16644d2e")
	)
	(wire
		(pts
			(xy 189.23 81.28) (xy 194.31 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "6af3f9ef-a229-4e5d-8191-2b4ada90c814")
	)
	(wire
		(pts
			(xy 269.24 60.96) (xy 280.67 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "6b03908e-2984-45f2-94fd-8c8178ef8c88")
	)
	(wire
		(pts
			(xy 383.54 137.16) (xy 384.81 137.16)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "6b3ab7b6-eb6c-43c4-9769-fecb518131ec")
	)
	(wire
		(pts
			(xy 383.54 121.92) (xy 384.81 121.92)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "6bd31944-57b9-4ea2-bc16-3d04e5e88035")
	)
	(wire
		(pts
			(xy 339.09 137.16) (xy 326.39 137.16)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "6c8ab88d-7634-4848-a1ac-fa703a36ccee")
	)
	(wire
		(pts
			(xy 313.69 160.02) (xy 312.42 160.02)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "6cc03e8e-23d2-4d6c-a4b2-308ca940df32")
	)
	(wire
		(pts
			(xy 58.42 53.34) (xy 58.42 54.61)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "6e63256a-1b3b-45e3-b72b-05bc5736137f")
	)
	(wire
		(pts
			(xy 214.63 76.2) (xy 214.63 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "6eea53fd-49d9-409d-a812-6f187b6a26fd")
	)
	(wire
		(pts
			(xy 52.07 125.73) (xy 63.5 125.73)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "744eaacd-81b5-43cc-9614-fd1ad47e9b1f")
	)
	(wire
		(pts
			(xy 229.87 162.56) (xy 245.11 162.56)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "74f3c913-b3ba-4d1a-a50e-8b7cf5d85fdc")
	)
	(wire
		(pts
			(xy 229.87 152.4) (xy 245.11 152.4)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "75ea29ba-4d80-43c8-bf55-531bf3d5c41b")
	)
	(wire
		(pts
			(xy 312.42 165.1) (xy 312.42 167.64)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "7646e392-4c19-4e98-a8cd-cb319e186bd5")
	)
	(wire
		(pts
			(xy 48.26 44.45) (xy 58.42 44.45)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "76cc3e8c-3325-43be-a71c-d28b4af4cde2")
	)
	(wire
		(pts
			(xy 91.44 130.81) (xy 107.95 130.81)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "772cf813-80b0-4d1a-b656-99e1e30bae3e")
	)
	(wire
		(pts
			(xy 48.26 43.18) (xy 48.26 44.45)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "77c2b10b-76a9-48d6-b667-66dd1cf6c837")
	)
	(wire
		(pts
			(xy 383.54 149.86) (xy 384.81 149.86)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "791714a2-1ac3-4e69-9eb7-cc401a46546d")
	)
	(wire
		(pts
			(xy 313.69 124.46) (xy 312.42 124.46)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "7a706e14-a280-4c6d-b6c0-f3129377b92c")
	)
	(wire
		(pts
			(xy 185.42 195.58) (xy 185.42 198.12)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "7b114deb-9fe7-4379-bc1e-414243787eba")
	)
	(wire
		(pts
			(xy 229.87 144.78) (xy 245.11 144.78)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "7e456486-5be2-44f0-b6cd-f68d928ec72d")
	)
	(wire
		(pts
			(xy 229.87 127) (xy 245.11 127)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "7f65caad-44a9-4193-98b3-856da4ade94d")
	)
	(wire
		(pts
			(xy 66.04 227.33) (xy 66.04 228.6)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "815de3d8-69b5-43d9-b6b5-9888336d3264")
	)
	(wire
		(pts
			(xy 168.91 71.12) (xy 168.91 69.85)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "821e0a33-b3c3-4051-906e-263173bd86d3")
	)
	(wire
		(pts
			(xy 384.81 127) (xy 384.81 129.54)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "8325ee77-9aa9-4522-9526-9839216fbefc")
	)
	(wire
		(pts
			(xy 44.45 125.73) (xy 31.75 125.73)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "84107948-4709-4aab-90af-90fc15802672")
	)
	(wire
		(pts
			(xy 152.4 119.38) (xy 166.37 119.38)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "85d7e63f-e99e-44b7-a320-b8a459b522ce")
	)
	(wire
		(pts
			(xy 269.24 72.39) (xy 257.81 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "85fd7fb8-6e94-415f-ad11-9e10397de1d9")
	)
	(wire
		(pts
			(xy 166.37 179.07) (xy 152.4 179.07)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "86bfc1c2-c25f-4842-b97f-89dfdca121ab")
	)
	(wire
		(pts
			(xy 339.09 147.32) (xy 326.39 147.32)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "87283234-1320-4d79-93e8-9c84b446f3a0")
	)
	(wire
		(pts
			(xy 269.24 69.85) (xy 269.24 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "87769ab2-498a-4a2d-8c7e-792ecb58b39f")
	)
	(wire
		(pts
			(xy 313.69 162.56) (xy 312.42 162.56)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "8881a77d-adb1-4e52-a405-6e06c77c7f37")
	)
	(wire
		(pts
			(xy 313.69 127) (xy 312.42 127)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "888824d2-ce1a-4fc3-9ebf-d174b109814a")
	)
	(wire
		(pts
			(xy 257.81 62.23) (xy 257.81 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "88d85740-2497-43b3-87f4-a46d9f2ce28c")
	)
	(wire
		(pts
			(xy 40.64 44.45) (xy 48.26 44.45)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "88dab4a7-1bd0-4dda-ac0a-196f9dc93298")
	)
	(wire
		(pts
			(xy 370.84 157.48) (xy 358.14 157.48)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "890fed90-a2d5-4d75-9bd1-4a9ca1639827")
	)
	(wire
		(pts
			(xy 198.12 195.58) (xy 198.12 198.12)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "8979a4f6-f1e4-46bc-826d-c476bb947158")
	)
	(wire
		(pts
			(xy 313.69 149.86) (xy 312.42 149.86)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "8ae2451a-57bd-4b0f-a096-fc73d6a47f86")
	)
	(wire
		(pts
			(xy 177.8 59.69) (xy 177.8 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "8ae46b9e-e2ea-46b3-a99c-52a14b2369d9")
	)
	(wire
		(pts
			(xy 383.54 124.46) (xy 384.81 124.46)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "8b04932e-d510-41f6-9e8f-9b3a242577e3")
	)
	(wire
		(pts
			(xy 78.74 115.57) (xy 78.74 118.11)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "8c777491-8832-4860-a1c3-802d8720a363")
	)
	(wire
		(pts
			(xy 383.54 142.24) (xy 384.81 142.24)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "8ce12a5a-12f8-4a2e-b57c-5e1c69b3fd0f")
	)
	(wire
		(pts
			(xy 339.09 166.37) (xy 339.09 165.1)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "8d4eb00e-ac37-4e36-a926-eaa66462160c")
	)
	(wire
		(pts
			(xy 312.42 139.7) (xy 312.42 142.24)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "8d89b1b7-6c6b-4e30-8a54-021cff59ec0a")
	)
	(wire
		(pts
			(xy 194.31 81.28) (xy 196.85 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "8de9cc21-cc83-4aea-ba96-b349df5187dc")
	)
	(wire
		(pts
			(xy 229.87 142.24) (xy 245.11 142.24)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "90192b38-febc-460d-901c-26eef4a2f89c")
	)
	(wire
		(pts
			(xy 229.87 172.72) (xy 245.11 172.72)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "901f0788-b548-4d3f-b80f-bf373644c4cb")
	)
	(wire
		(pts
			(xy 83.82 44.45) (xy 93.98 44.45)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "91aa8a22-1f06-4310-ac3f-1814a359ce44")
	)
	(wire
		(pts
			(xy 248.92 104.14) (xy 262.89 104.14)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "933fe70c-2f26-4336-a149-6ca57da5057d")
	)
	(wire
		(pts
			(xy 229.87 114.3) (xy 245.11 114.3)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "934e1055-b0b4-41ed-862c-1729b5062983")
	)
	(wire
		(pts
			(xy 93.98 53.34) (xy 93.98 54.61)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "93a27abf-60ea-45d7-8684-5760c56168bd")
	)
	(wire
		(pts
			(xy 312.42 162.56) (xy 312.42 165.1)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "93b081b9-a522-4643-b15e-068073c6a2fa")
	)
	(wire
		(pts
			(xy 312.42 134.62) (xy 312.42 137.16)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "93ecc817-70a5-44fe-ac6f-20e269cd4c0e")
	)
	(wire
		(pts
			(xy 313.69 154.94) (xy 312.42 154.94)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "97ae07ec-402f-4f59-9576-611e4e80f22a")
	)
	(wire
		(pts
			(xy 280.67 62.23) (xy 280.67 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "97bd5a50-ead6-470d-b1e0-a0380fa9b1bb")
	)
	(wire
		(pts
			(xy 384.81 152.4) (xy 384.81 154.94)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "9813ae11-40cf-438b-aa38-223642251455")
	)
	(wire
		(pts
			(xy 223.52 60.96) (xy 234.95 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "9aecc2f2-edc8-43ec-857d-47523d79a3f4")
	)
	(wire
		(pts
			(xy 229.87 134.62) (xy 245.11 134.62)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "9b5ec756-d92e-4f92-b39d-8088ade9b848")
	)
	(wire
		(pts
			(xy 229.87 139.7) (xy 245.11 139.7)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "9c42d759-6f9a-41b7-97f5-9d6229aea846")
	)
	(wire
		(pts
			(xy 63.5 125.73) (xy 66.04 125.73)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "9c4ba1e1-9d73-4f2e-841f-1a7df89eb4ef")
	)
	(wire
		(pts
			(xy 166.37 165.1) (xy 152.4 165.1)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "9e8cba0b-0b91-47da-bb42-93e30b8ae4e1")
	)
	(wire
		(pts
			(xy 292.1 62.23) (xy 292.1 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "9e9647c4-41c1-4e69-9d4a-3da39cae91df")
	)
	(wire
		(pts
			(xy 157.48 69.85) (xy 157.48 71.12)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "9ec5ad13-dc6c-4e35-9853-a7e6a4a68dc7")
	)
	(wire
		(pts
			(xy 214.63 81.28) (xy 214.63 93.98)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "9f0b30bb-8710-4dd9-92dd-46ef84f2f302")
	)
	(wire
		(pts
			(xy 189.23 93.98) (xy 189.23 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "9fa02675-9673-4ce0-acc5-04aa9ab6ea16")
	)
	(wire
		(pts
			(xy 312.42 149.86) (xy 312.42 152.4)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "a0e45a1c-ebbe-4c5e-b0b8-2243934564d8")
	)
	(wire
		(pts
			(xy 370.84 127) (xy 358.14 127)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "a281f13d-488d-4573-8d48-a6f574cc8e21")
	)
	(wire
		(pts
			(xy 236.22 96.52) (xy 236.22 101.6)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "a2bef045-0121-402b-b7a8-b0c3ab76462f")
	)
	(wire
		(pts
			(xy 257.81 69.85) (xy 257.81 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "a6392bde-2778-4e36-8868-4bc4504d7001")
	)
	(wire
		(pts
			(xy 383.54 129.54) (xy 384.81 129.54)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "a6f6c430-2c34-4bb1-96ed-55d192975c70")
	)
	(wire
		(pts
			(xy 177.8 60.96) (xy 177.8 76.2)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "a8d22bc3-b6b7-4f15-ba92-0060bf74e79c")
	)
	(wire
		(pts
			(xy 66.04 228.6) (xy 80.01 228.6)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "aa82b0ec-4b60-40cc-afb5-6dd0fb1318d2")
	)
	(wire
		(pts
			(xy 168.91 85.09) (xy 168.91 86.36)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "abc9f961-35ed-4e42-8bb2-1b29ca447e48")
	)
	(wire
		(pts
			(xy 180.34 93.98) (xy 180.34 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "ad2055a2-d363-419a-8baf-0386620d322b")
	)
	(wire
		(pts
			(xy 313.69 137.16) (xy 312.42 137.16)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "aff14e12-f248-4152-9feb-3c8606101655")
	)
	(wire
		(pts
			(xy 312.42 137.16) (xy 312.42 139.7)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "b08d9d69-8036-4a65-89b9-07afd64f1208")
	)
	(wire
		(pts
			(xy 384.81 134.62) (xy 384.81 137.16)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "b0e6bc92-71cf-430f-9e22-ea3c8c780887")
	)
	(wire
		(pts
			(xy 312.42 144.78) (xy 312.42 147.32)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "b18ac3ef-f28c-4cf2-9447-fba2bb7e49f0")
	)
	(wire
		(pts
			(xy 351.79 196.85) (xy 351.79 198.12)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "b1cb994c-e5fb-47ab-a9ab-e40e4a8834b3")
	)
	(wire
		(pts
			(xy 58.42 45.72) (xy 58.42 44.45)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "b275b5d8-6f26-4395-ac24-efcb924ab4de")
	)
	(wire
		(pts
			(xy 370.84 154.94) (xy 358.14 154.94)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "b55dd1c4-fab6-428c-b2ca-e03b07b6dd09")
	)
	(wire
		(pts
			(xy 229.87 154.94) (xy 245.11 154.94)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "b5c02a46-f8b0-4e11-9a56-2c755fae30ba")
	)
	(wire
		(pts
			(xy 383.54 154.94) (xy 384.81 154.94)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "b67222d2-e8bd-4c1b-92a2-a44b98a1d036")
	)
	(wire
		(pts
			(xy 199.39 81.28) (xy 201.93 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "b7f9e7db-b767-4556-a287-bc2aac4d6a86")
	)
	(wire
		(pts
			(xy 177.8 81.28) (xy 177.8 93.98)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "b831056d-b11e-4f54-8c32-0e1b7ae52548")
	)
	(wire
		(pts
			(xy 280.67 69.85) (xy 280.67 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "b83212bd-7247-4b43-8268-955c9df16eaf")
	)
	(wire
		(pts
			(xy 157.48 60.96) (xy 168.91 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "b8445779-0f52-4f38-8dd5-5bd36c5ca074")
	)
	(wire
		(pts
			(xy 383.54 157.48) (xy 384.81 157.48)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "b9eee126-accd-4486-92ff-ff286f58fe68")
	)
	(wire
		(pts
			(xy 78.74 100.33) (xy 78.74 101.6)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "bb8f9d0b-0107-43e6-8cc1-9a482e032d6c")
	)
	(wire
		(pts
			(xy 229.87 180.34) (xy 245.11 180.34)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "bc32ea65-87ec-4df1-8744-efb9f42e0284")
	)
	(wire
		(pts
			(xy 384.81 142.24) (xy 384.81 144.78)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "bee08b93-9a94-4665-816f-4090a0cef1b1")
	)
	(wire
		(pts
			(xy 339.09 129.54) (xy 326.39 129.54)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "bfcb821e-cb31-4cb1-8ffd-9daf8d69ebae")
	)
	(wire
		(pts
			(xy 78.74 101.6) (xy 78.74 105.41)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "bff82021-5ec4-4a22-8b8f-1e07531f6918")
	)
	(wire
		(pts
			(xy 312.42 124.46) (xy 312.42 127)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c0b0dfcc-7d27-4c11-823f-b5b3dc79b167")
	)
	(wire
		(pts
			(xy 85.09 110.49) (xy 85.09 111.76)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c0d2f66b-56b9-42b0-b117-4cc1b579a5b6")
	)
	(wire
		(pts
			(xy 246.38 72.39) (xy 234.95 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c2477a0b-273c-41f6-96a2-6cbeb5cc3d38")
	)
	(wire
		(pts
			(xy 370.84 129.54) (xy 358.14 129.54)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c260773b-285d-4d6b-b013-5e6b2950c82e")
	)
	(wire
		(pts
			(xy 201.93 81.28) (xy 204.47 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c27aac08-97b1-498b-bd6e-65cef07ee0e4")
	)
	(wire
		(pts
			(xy 63.5 105.41) (xy 78.74 105.41)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c2be8587-ad38-4fdf-9714-95e2f57d6a3d")
	)
	(wire
		(pts
			(xy 370.84 144.78) (xy 358.14 144.78)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c2f805d2-15e8-4e48-8caf-7e671024136a")
	)
	(wire
		(pts
			(xy 370.84 132.08) (xy 358.14 132.08)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c33cfcb9-89c0-41a0-b31f-ba6902151ed7")
	)
	(wire
		(pts
			(xy 40.64 49.53) (xy 49.53 49.53)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c3951b0c-d90b-4071-85bf-5e88a6468663")
	)
	(wire
		(pts
			(xy 223.52 62.23) (xy 223.52 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c44dc385-d3f1-4d28-9e09-ad62f221b789")
	)
	(wire
		(pts
			(xy 313.69 142.24) (xy 312.42 142.24)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c4a5798a-221f-4026-83aa-ca7436fc6c86")
	)
	(wire
		(pts
			(xy 292.1 69.85) (xy 292.1 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c4fc72ae-5d23-4a47-9dda-0a0a424879f5")
	)
	(wire
		(pts
			(xy 210.82 81.28) (xy 214.63 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c55d27c6-3088-473d-97d2-9e91162eed5c")
	)
	(wire
		(pts
			(xy 339.09 152.4) (xy 326.39 152.4)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c56f77c1-fc8a-4b44-a078-c1866bbfc670")
	)
	(wire
		(pts
			(xy 185.42 93.98) (xy 185.42 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c8778a44-668a-44f9-88ed-04657c04daab")
	)
	(wire
		(pts
			(xy 370.84 147.32) (xy 358.14 147.32)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c8963c8b-79da-4220-af05-2605297ef9c8")
	)
	(wire
		(pts
			(xy 229.87 101.6) (xy 236.22 101.6)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c8bd9d98-df9e-4bb9-a245-c1f0dec1a822")
	)
	(wire
		(pts
			(xy 229.87 124.46) (xy 245.11 124.46)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c8ef7ba9-8bab-429c-b449-b171feb85eb1")
	)
	(wire
		(pts
			(xy 384.81 149.86) (xy 384.81 152.4)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c975c0b3-8d8c-42d1-9e67-ad0eb913faf5")
	)
	(wire
		(pts
			(xy 269.24 62.23) (xy 269.24 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "c9e6bc19-df43-4417-94b4-9a40f09bc177")
	)
	(wire
		(pts
			(xy 152.4 116.84) (xy 166.37 116.84)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "ca42a457-bd2d-4eea-afbd-c0d626bd0a1b")
	)
	(wire
		(pts
			(xy 229.87 111.76) (xy 245.11 111.76)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "ca7f913b-b074-45a6-9a3f-914e049207ec")
	)
	(wire
		(pts
			(xy 383.54 165.1) (xy 384.81 165.1)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "cabb5a09-9c66-4849-8a9b-7e9e9a3dd5ca")
	)
	(wire
		(pts
			(xy 383.54 160.02) (xy 384.81 160.02)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "cb98e208-4c97-49bb-bffa-c593ee50e986")
	)
	(wire
		(pts
			(xy 168.91 60.96) (xy 177.8 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "cd2d5379-a6aa-4e25-86f5-bdc2b5bff7a2")
	)
	(wire
		(pts
			(xy 44.45 228.6) (xy 44.45 231.14)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "cd403dfd-e1df-45d5-bc51-d93320f080b0")
	)
	(wire
		(pts
			(xy 312.42 129.54) (xy 312.42 132.08)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "cdf3e3ba-6edd-4a4f-b9db-e2651a0a4d12")
	)
	(wire
		(pts
			(xy 358.14 166.37) (xy 358.14 165.1)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "cea7fbae-768d-4576-9c91-24395117929c")
	)
	(wire
		(pts
			(xy 280.67 72.39) (xy 292.1 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "d18803e1-e8d0-4d05-b3f2-2b13f0d0ad77")
	)
	(wire
		(pts
			(xy 339.09 149.86) (xy 326.39 149.86)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "d1ca0efc-749d-44e8-9c7a-79c7e7e723f4")
	)
	(wire
		(pts
			(xy 76.2 52.07) (xy 76.2 53.34)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "d2158c5f-8e45-4a78-810d-e59637336372")
	)
	(wire
		(pts
			(xy 370.84 121.92) (xy 358.14 121.92)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "d2180ad1-6a92-4821-ac08-c6338fabdc76")
	)
	(wire
		(pts
			(xy 257.81 60.96) (xy 269.24 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "d30bb9cf-55c9-422a-aa3b-4e934333ab81")
	)
	(wire
		(pts
			(xy 312.42 132.08) (xy 312.42 134.62)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "d54f08d8-9f73-49c1-a4bc-959ea0dbfd64")
	)
	(wire
		(pts
			(xy 85.09 102.87) (xy 85.09 101.6)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "d5d407f3-182e-4829-b875-0a2d4d93ca52")
	)
	(wire
		(pts
			(xy 312.42 147.32) (xy 312.42 149.86)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "d670543d-c3a3-40e4-8659-9f931d4ddb55")
	)
	(wire
		(pts
			(xy 229.87 170.18) (xy 245.11 170.18)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "d7948aad-290d-4627-b659-cf60940eb001")
	)
	(wire
		(pts
			(xy 313.69 132.08) (xy 312.42 132.08)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "d7c735ab-894b-4027-8860-10a4ca7cdb1f")
	)
	(wire
		(pts
			(xy 229.87 185.42) (xy 245.11 185.42)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "d9bd1b8a-4fa1-4036-9588-b4aaabd95467")
	)
	(wire
		(pts
			(xy 358.14 165.1) (xy 370.84 165.1)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "da1faffd-8f34-4b1d-ad35-75fd8f9884e3")
	)
	(wire
		(pts
			(xy 383.54 144.78) (xy 384.81 144.78)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "dadfc23d-2101-4e2c-aaf0-21140f78baa1")
	)
	(wire
		(pts
			(xy 166.37 113.03) (xy 152.4 113.03)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "dcea487c-1158-4d68-a89e-01e9502b6e16")
	)
	(wire
		(pts
			(xy 246.38 60.96) (xy 257.81 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "de0d022e-adeb-4cf9-921a-8df2457343e2")
	)
	(wire
		(pts
			(xy 196.85 81.28) (xy 199.39 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "de481ed7-f4de-4ed2-80f7-d748d08acf5b")
	)
	(wire
		(pts
			(xy 383.54 162.56) (xy 384.81 162.56)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "de9d061d-9ba1-4f7e-a710-f4f666a99926")
	)
	(wire
		(pts
			(xy 257.81 72.39) (xy 246.38 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "e0c9208f-b541-4801-aef2-dbe6740e604e")
	)
	(wire
		(pts
			(xy 370.84 124.46) (xy 358.14 124.46)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "e2be1d74-d7fe-4e98-bae2-8e7823f474fe")
	)
	(wire
		(pts
			(xy 33.02 60.96) (xy 30.48 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "e2e9fd6d-ca7c-4246-b856-248b9976d5ed")
	)
	(wire
		(pts
			(xy 91.44 123.19) (xy 107.95 123.19)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "e30972bb-f24a-4689-a088-e25b8cadb7b9")
	)
	(wire
		(pts
			(xy 313.69 157.48) (xy 312.42 157.48)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "e5574191-20a4-4655-a49c-5ca0140f9702")
	)
	(wire
		(pts
			(xy 384.81 144.78) (xy 384.81 147.32)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "e60be34c-9f5a-4f2c-b478-072dc882c0ad")
	)
	(wire
		(pts
			(xy 312.42 160.02) (xy 312.42 162.56)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "e694a000-9e5e-4559-96f8-6d4d4c53004a")
	)
	(wire
		(pts
			(xy 185.42 81.28) (xy 180.34 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "e73c7c10-c29a-4f5a-bd39-967365a3bfbb")
	)
	(wire
		(pts
			(xy 229.87 119.38) (xy 245.11 119.38)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "e7c958e4-4cff-46ba-b0b2-4d3e2acb9cae")
	)
	(wire
		(pts
			(xy 54.61 218.44) (xy 66.04 218.44)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "ea6abbc3-fcad-4b8d-84b6-909c918aec5a")
	)
	(wire
		(pts
			(xy 313.69 139.7) (xy 312.42 139.7)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "ea95bb1a-847d-4c67-95f3-3ecec5799921")
	)
	(wire
		(pts
			(xy 152.4 121.92) (xy 166.37 121.92)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "eaeab614-f0ce-4359-8270-0a22a7eef094")
	)
	(wire
		(pts
			(xy 214.63 60.96) (xy 223.52 60.96)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "eb22cfd2-5e24-4918-9a62-9a7a83b143a4")
	)
	(wire
		(pts
			(xy 63.5 114.3) (xy 63.5 125.73)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "ebc951d7-e924-4cde-be8c-6ef140278a82")
	)
	(wire
		(pts
			(xy 339.09 134.62) (xy 326.39 134.62)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "ef3e1709-3ca0-4b43-b8bc-6df57d4d914d")
	)
	(wire
		(pts
			(xy 194.31 93.98) (xy 194.31 81.28)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "ef5d8441-72e3-45fa-8cf6-c16c7ff3d173")
	)
	(wire
		(pts
			(xy 248.92 96.52) (xy 262.89 96.52)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "efea77f1-6d4c-4e00-9331-ec9ed294934e")
	)
	(wire
		(pts
			(xy 63.5 106.68) (xy 63.5 105.41)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "f0360a50-d568-4484-bcfc-140259f96cd5")
	)
	(wire
		(pts
			(xy 68.58 44.45) (xy 58.42 44.45)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "f0471f46-504b-4b5c-a52e-371028ab32b0")
	)
	(wire
		(pts
			(xy 292.1 72.39) (xy 292.1 73.66)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "f0bad942-95c6-4ec9-ac15-3a70940a8cc0")
	)
	(wire
		(pts
			(xy 384.81 121.92) (xy 384.81 124.46)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "f1bee6b0-e888-4467-9f7d-2b05a02dcf9f")
	)
	(wire
		(pts
			(xy 384.81 162.56) (xy 384.81 165.1)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "f257c337-0696-4dbe-9887-afb547874202")
	)
	(wire
		(pts
			(xy 207.01 81.28) (xy 207.01 93.98)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "f3a446f6-9bb1-49af-82ca-1550dfb98acf")
	)
	(wire
		(pts
			(xy 33.02 128.27) (xy 33.02 129.54)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "f491f273-2695-4ab6-bb20-9005381f37ed")
	)
	(wire
		(pts
			(xy 384.81 124.46) (xy 384.81 127)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "f5802ab0-88b0-4c17-bc15-602c5c2de467")
	)
	(wire
		(pts
			(xy 384.81 165.1) (xy 384.81 167.64)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "f5be6207-3df3-4fdd-af19-61ed298eeada")
	)
	(wire
		(pts
			(xy 152.4 147.32) (xy 166.37 147.32)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "f61e45b5-b0fc-4aec-8318-cf61857d3054")
	)
	(wire
		(pts
			(xy 229.87 137.16) (xy 245.11 137.16)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "f61ff39c-7a48-40c0-b5bb-00e24f2bc8cb")
	)
	(wire
		(pts
			(xy 157.48 71.12) (xy 168.91 71.12)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "f867e05f-20e4-42ae-b34f-8c7721f6c600")
	)
	(wire
		(pts
			(xy 234.95 72.39) (xy 223.52 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "f97f01bc-f1bf-4491-85d4-4c65a3ccc2ac")
	)
	(wire
		(pts
			(xy 166.37 176.53) (xy 152.4 176.53)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "fb496efc-da84-4999-85cc-33af6f2b768a")
	)
	(wire
		(pts
			(xy 313.69 121.92) (xy 312.42 121.92)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "fba60b44-81c9-41ae-bdb9-324f2c405732")
	)
	(wire
		(pts
			(xy 313.69 152.4) (xy 312.42 152.4)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "fba67c3c-b881-4f75-a17f-a9a8d1f3aee4")
	)
	(wire
		(pts
			(xy 280.67 72.39) (xy 269.24 72.39)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "fd8e475e-3e41-43b2-ba0e-e5f15a83b8b4")
	)
	(wire
		(pts
			(xy 236.22 96.52) (xy 241.3 96.52)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "fef936cc-56ba-4a37-ac27-01ea40b3f47c")
	)
	(wire
		(pts
			(xy 66.04 218.44) (xy 97.79 218.44)
		)
		(stroke
			(width 0)
			(type default)
		)
		(uuid "fffe50c7-4d67-41d6-be7f-827239ccaf65")
	)
	(label "GPIO16"
		(at 358.14 154.94 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "02430753-f41b-4147-a019-43098481e116")
	)
	(label "XOUT"
		(at 152.4 152.4 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "037b15ba-f6ab-4ab4-bea6-267d50154eb8")
	)
	(label "GPIO22"
		(at 245.11 167.64 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "03a91e78-d0f9-48c7-84d8-faab315fffee")
	)
	(label "GPIO15"
		(at 245.11 149.86 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "089207f3-aea9-4611-8411-0728aec76509")
	)
	(label "GPIO8"
		(at 245.11 132.08 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "0eef36dc-0e5a-4e0f-bca2-a04af0b88ad1")
	)
	(label "GPIO18"
		(at 245.11 157.48 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "10ed1b88-654e-4ee1-af00-f3ada61adbfb")
	)
	(label "GPIO8"
		(at 339.09 144.78 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "11054b12-543f-4ed4-913d-41f4e8299cf4")
	)
	(label "GPIO10"
		(at 245.11 137.16 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "11382764-1f02-4314-a77e-da9e066fc1e6")
	)
	(label "GPIO7"
		(at 245.11 129.54 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "11ffb2c2-669b-4d77-9446-799582905712")
	)
	(label "GPIO17"
		(at 245.11 154.94 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "170712bf-6ac2-468d-b4d5-4b92cb478c56")
	)
	(label "QSPI_SD3"
		(at 107.95 133.35 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "1ca2806c-4932-4d5c-972a-df3e82cad309")
	)
	(label "GPIO2"
		(at 339.09 129.54 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "2375e3a8-e880-43ff-81df-030df67025be")
	)
	(label "SWCLK"
		(at 152.4 176.53 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "255d3a4a-ef3d-4003-978a-c647883b3a3a")
	)
	(label "USB_D+"
		(at 49.53 49.53 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "2613df54-f046-4af5-ba5d-1f0409ce4d87")
	)
	(label "QSPI_SCLK"
		(at 54.61 130.81 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "277f7886-5314-4caa-9120-2ce7b9e1f991")
	)
	(label "GPIO14"
		(at 339.09 160.02 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "295e5cce-3a8a-4d4b-b9fb-0af69ef3e8a9")
	)
	(label "QSPI_SD2"
		(at 152.4 121.92 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "2aa5e00f-5e1b-4776-babf-03528e64f596")
	)
	(label "GPIO5"
		(at 245.11 124.46 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "2ae580d6-a8fc-4d7e-9bcc-4f0a9911415c")
	)
	(label "GPIO3"
		(at 339.09 132.08 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "2c49fd46-d7ca-4796-b934-f4adc05d0863")
	)
	(label "GPIO25"
		(at 245.11 175.26 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "2ecdecbc-c38e-474d-a62a-33415b2e451f")
	)
	(label "SWCLK"
		(at 358.14 162.56 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "311a3edf-fcce-4066-87de-955a9f900c6c")
	)
	(label "GPIO25"
		(at 358.14 132.08 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "35630a7a-dc90-427d-be24-04b7a08b0b09")
	)
	(label "GPIO23"
		(at 358.14 137.16 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "39cda422-4adb-4d35-b1cf-e4714f33e7df")
	)
	(label "GPIO14"
		(at 245.11 147.32 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "3ab10765-6e8f-4f83-b645-8521c28a6818")
	)
	(label "RUN"
		(at 152.4 165.1 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "44d7a35a-6eda-40ab-949f-5d295a5838a5")
	)
	(label "GPIO27_ADC1"
		(at 358.14 127 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "487c3803-0d25-4cfc-96de-a738fcc9f018")
	)
	(label "USB_D-"
		(at 262.89 104.14 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "4b79709e-1b3b-4e0d-b245-447b7184766a")
	)
	(label "GPIO5"
		(at 339.09 137.16 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "4b7aed06-32ba-4a1d-a3cc-ea3ad41abc21")
	)
	(label "GPIO6"
		(at 339.09 139.7 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "4d4292a3-dc27-4aba-b4f3-db57e223589b")
	)
	(label "GPIO1"
		(at 245.11 114.3 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "4f2032c9-10ea-43e8-85d3-88123aca5136")
	)
	(label "GPIO20"
		(at 358.14 144.78 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "4f64ec27-6154-4c1a-80fc-63b6551bb5be")
	)
	(label "GPIO0"
		(at 245.11 111.76 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "4f74091c-4fdc-4dd1-903b-793dec2a07d8")
	)
	(label "QSPI_SD3"
		(at 152.4 124.46 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "4fdb5d8e-d02d-4db1-b207-f52c1844aa91")
	)
	(label "XIN"
		(at 97.79 218.44 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "5506fd8a-1bea-4de3-8e94-239d65ac6b8e")
	)
	(label "GPIO3"
		(at 245.11 119.38 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "56240d71-95b3-40fc-a9d0-deaad3f1a284")
	)
	(label "GPIO7"
		(at 339.09 142.24 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "5696c501-8b37-45ae-b750-984114c77008")
	)
	(label "GPIO20"
		(at 245.11 162.56 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "594b124a-0bab-4f35-82fd-e2dec278ae7c")
	)
	(label "GPIO2"
		(at 245.11 116.84 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "5955fae4-c6f2-40ec-b252-06e6a5206492")
	)
	(label "GPIO19"
		(at 245.11 160.02 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "5a6a6229-f428-4f57-aa17-fdf3e20552e7")
	)
	(label "~{USB_BOOT}"
		(at 31.75 125.73 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "5bbaece9-dd61-498b-9a4a-2ad99f44b975")
	)
	(label "GPIO21"
		(at 358.14 142.24 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "5e02a3d5-46ce-4464-acda-e9b632455eb3")
	)
	(label "GPIO11"
		(at 245.11 139.7 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "60b331eb-2166-4bb0-ba64-00d56e50b65d")
	)
	(label "GPIO16"
		(at 245.11 152.4 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "66ea36f6-059b-46e4-a7ad-6a05950cf3b1")
	)
	(label "GPIO19"
		(at 358.14 147.32 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "67ee9c13-95db-4e6d-97da-12dd6ba3dfd5")
	)
	(label "USB_D-"
		(at 49.53 52.07 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "6e0f3cbe-686f-4236-8619-100ea1638ce9")
	)
	(label "GPIO27_ADC1"
		(at 245.11 182.88 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "6f30400f-ac74-4f13-ad26-3c580000e35f")
	)
	(label "SWD"
		(at 358.14 160.02 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "7162edaf-98c3-4092-a944-34f9a4124cb0")
	)
	(label "GPIO12"
		(at 339.09 154.94 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "817ffbcd-a784-40e5-8ef5-80f024fd9726")
	)
	(label "GPIO0"
		(at 339.09 124.46 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "84368633-4ab3-4b50-a57b-1bd446ed991e")
	)
	(label "GPIO9"
		(at 339.09 147.32 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "86b7fc1e-e4ec-46e2-9cf8-292622d89dcc")
	)
	(label "GPIO4"
		(at 339.09 134.62 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "87491888-205f-4219-8a16-8129f08aea4c")
	)
	(label "GPIO21"
		(at 245.11 165.1 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "89cd545a-bc91-4e64-9f8b-28ae9ad31b16")
	)
	(label "QSPI_SS"
		(at 152.4 113.03 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "8b87b51b-7cc7-43b4-ab49-72750369dc38")
	)
	(label "GPIO22"
		(at 358.14 139.7 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "8e8952be-6f48-4516-b4a5-65463750bcc1")
	)
	(label "SWD"
		(at 152.4 179.07 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "8ff3c858-e427-4244-a9d7-142b76db9b0c")
	)
	(label "GPIO28_ADC2"
		(at 245.11 185.42 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "916e3161-e400-4f47-931a-1d2242ea0392")
	)
	(label "GPIO4"
		(at 245.11 121.92 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "94de08be-7712-4ddd-8bf3-77e4f31966a9")
	)
	(label "GPIO24"
		(at 358.14 134.62 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "94fdcd26-f015-4915-bfc0-f231a183e245")
	)
	(label "GPIO1"
		(at 339.09 127 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "95a9dcc9-2062-4cb8-8aaf-dab3ed1bb3f0")
	)
	(label "GPIO28_ADC2"
		(at 358.14 124.46 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "9b263770-ca9f-441b-b99b-2301cfc72c2b")
	)
	(label "GPIO9"
		(at 245.11 134.62 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "9ef45cb6-2520-42dd-9b40-6f7c74649d7b")
	)
	(label "QSPI_SD1"
		(at 152.4 119.38 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "9fa14a63-417c-47b6-a900-334fc8b07034")
	)
	(label "QSPI_SD2"
		(at 107.95 130.81 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "aeb08b55-0b48-4b95-9f90-f329a2c3acb9")
	)
	(label "QSPI_SD0"
		(at 107.95 123.19 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "b208eaa9-2e9a-4192-8d20-4fbfefbc5763")
	)
	(label "USB_D+"
		(at 262.89 96.52 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "b4cc5fd5-0210-4254-a750-2894f34b95e5")
	)
	(label "GPIO29_ADC3"
		(at 245.11 187.96 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "b9ebcc4a-cd4e-4a8b-a86e-25394eee464e")
	)
	(label "GPIO18"
		(at 358.14 149.86 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "bcd5cb25-7d07-4a21-9014-4ac626db6d38")
	)
	(label "GPIO11"
		(at 339.09 152.4 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "bd969965-0262-4c31-889a-523de14f1a23")
	)
	(label "GPIO24"
		(at 245.11 172.72 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "cac6e39f-2390-49c6-b3f4-dbda0d11f10b")
	)
	(label "QSPI_SD0"
		(at 152.4 116.84 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "cb17e35e-f92d-4477-9b8f-7e34a8709ad3")
	)
	(label "XIN"
		(at 152.4 147.32 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "cbba4817-a6ea-4fac-a02b-134c83680900")
	)
	(label "QSPI_SD1"
		(at 107.95 125.73 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "cee665ba-bc2f-4d9e-9fae-f8685f0b62b5")
	)
	(label "GPIO26_ADC0"
		(at 245.11 180.34 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "d06e9ea2-97c3-450a-9be3-2b25e4ea5bef")
	)
	(label "GPIO17"
		(at 358.14 152.4 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "d6fc8773-05cb-498e-a1ae-61a09a49126d")
	)
	(label "GPIO15"
		(at 339.09 162.56 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "d72d3d5d-54ac-4c89-86f9-a1f26e3d2b4e")
	)
	(label "GPIO6"
		(at 245.11 127 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "d8148dee-425b-4a1a-ae1e-3c20bbcfaf46")
	)
	(label "GPIO10"
		(at 339.09 149.86 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "db1c0b3f-24e1-45d0-b931-dd1de0b1bff3")
	)
	(label "GPIO29_ADC3"
		(at 358.14 121.92 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "db660368-c66b-48f1-aeb8-872e1ea69d0a")
	)
	(label "GPIO26_ADC0"
		(at 358.14 129.54 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "df931576-c0ff-43b4-99f7-f91431d7b0d9")
	)
	(label "QSPI_SS"
		(at 54.61 125.73 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "e0d39d3c-a866-4799-8721-81928666c526")
	)
	(label "XOUT"
		(at 97.79 228.6 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "e85185e4-3568-4d8e-9db0-9394bb71829f")
	)
	(label "GPIO12"
		(at 245.11 142.24 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "e9cf8cd6-c6b9-488a-8522-c0b24c835224")
	)
	(label "RUN"
		(at 358.14 157.48 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "e9f3482b-7e53-461a-a5ed-727f73365537")
	)
	(label "GPIO13"
		(at 339.09 157.48 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "ef477bbc-f9af-4bdf-98b2-56dc3ca2dc84")
	)
	(label "GPIO13"
		(at 245.11 144.78 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "eff64119-9f13-4c17-899a-f82232501c8c")
	)
	(label "GPIO23"
		(at 245.11 170.18 180)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify right bottom)
		)
		(uuid "f662621c-7572-4a88-84f3-3eed196164e7")
	)
	(label "QSPI_SCLK"
		(at 152.4 128.27 0)
		(effects
			(font
				(size 1.27 1.27)
			)
			(justify left bottom)
		)
		(uuid "f68a8038-e0e5-479a-9e39-0caaff306edf")
	)
	(symbol
		(lib_id "MCU_RaspberryPi_RP2350_60QFN:RP2040")
		(at 198.12 144.78 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ed8f5d6")
		(property "Reference" "U3"
			(at 170.18 95.25 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "RP2040"
			(at 222.25 195.58 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" "RP2350_60QFN_minimal:RP2040-QFN-56"
			(at 179.07 144.78 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 179.07 144.78 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 198.12 144.78 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "U3")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "U3")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 50.8 218.44 270)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ed96b87")
		(property "Reference" "C2"
			(at 51.9684 221.361 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "27p"
			(at 49.657 221.361 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 46.99 219.4052 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 50.8 218.44 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 50.8 218.44 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "6733c7e8-51c7-4f6f-a743-19a29b8e9fee")
		)
		(pin "2"
			(uuid "2e1e7a06-dbfd-4e3b-83c2-0e8cbdbe52a1")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C2")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C2")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 50.8 228.6 270)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ed98685")
		(property "Reference" "C3"
			(at 51.9684 231.521 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "27p"
			(at 49.657 231.521 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 46.99 229.5652 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 50.8 228.6 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 50.8 228.6 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "6ac38b82-d4df-4e73-a1ce-d94bd66fdcaf")
		)
		(pin "2"
			(uuid "774881ba-aff8-482d-9482-1595ca2d79f1")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C3")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C3")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 44.45 231.14 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ed9b1cb")
		(property "Reference" "#PWR06"
			(at 44.45 237.49 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 44.577 235.5342 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 44.45 231.14 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 44.45 231.14 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 44.45 231.14 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "089a22ae-e2f2-4baf-87ad-a43d0e8a21b1")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR06")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR06")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Memory_Flash:W25Q128JVS")
		(at 78.74 128.27 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005eda5f2c")
		(property "Reference" "U2"
			(at 69.85 118.11 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "W25Q128JVS"
			(at 86.36 138.43 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" "Package_SO:SOIC-8_5.23x5.23mm_P1.27mm"
			(at 78.74 128.27 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "http://www.winbond.com/resource-files/w25q128jv_dtr%20revc%2003272018%20plus.pdf"
			(at 78.74 128.27 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 78.74 128.27 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "e2a6aa8a-fb69-4b52-b657-32602ad2dcc1")
		)
		(pin "2"
			(uuid "64985547-12fe-4f01-8db8-c6cdd44621ec")
		)
		(pin "3"
			(uuid "f535883b-740a-4bc7-92f8-3539af3da5bc")
		)
		(pin "4"
			(uuid "3374e279-b059-48e9-b3b3-c773874ebc51")
		)
		(pin "5"
			(uuid "c66d5ed1-19fb-4934-944d-a75df05cd937")
		)
		(pin "6"
			(uuid "16b7384b-acee-4205-8523-b246b09a76e5")
		)
		(pin "7"
			(uuid "8c98965b-da60-4818-994a-615df1393eeb")
		)
		(pin "8"
			(uuid "67d85ace-bac6-4afa-92f7-022b9bb78a26")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "U2")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "U2")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:+3V3")
		(at 78.74 100.33 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005eda6c1c")
		(property "Reference" "#PWR07"
			(at 78.74 104.14 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "+3V3"
			(at 79.121 95.9358 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 78.74 100.33 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 78.74 100.33 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 78.74 100.33 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "e09604b5-5023-43dc-90db-87c1976d10a4")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR07")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR07")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 78.74 139.7 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005eda75f4")
		(property "Reference" "#PWR08"
			(at 78.74 146.05 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 74.93 140.97 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 78.74 139.7 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 78.74 139.7 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 78.74 139.7 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "2f6f4fc4-caba-4cab-ac48-cfcac22b70f2")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR08")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR08")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:R")
		(at 63.5 110.49 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005edac067")
		(property "Reference" "R2"
			(at 65.278 109.3216 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "DNF"
			(at 65.278 111.633 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 61.722 110.49 90)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 63.5 110.49 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 63.5 110.49 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "f6055b45-ce3e-404f-acdc-5c491c56fbb6")
		)
		(pin "2"
			(uuid "59204583-8e67-47fe-bfa2-17e11cfacc01")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "R2")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "R2")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:R")
		(at 48.26 125.73 270)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005edae9f0")
		(property "Reference" "R1"
			(at 48.26 120.4722 90)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "1k"
			(at 48.26 122.7836 90)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 48.26 123.952 90)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 48.26 125.73 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 48.26 125.73 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "5a88cf18-0e09-4ad1-bb59-cff1d3f97519")
		)
		(pin "2"
			(uuid "ac57d55e-1bfc-4efd-b9e9-0b6c7e3c0441")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "R1")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "R1")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 85.09 106.68 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005edb1aa1")
		(property "Reference" "C5"
			(at 88.011 105.5116 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "100n"
			(at 88.011 107.823 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 86.0552 110.49 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 85.09 106.68 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 85.09 106.68 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "99d8f512-a12d-4afc-bef0-beca65558c72")
		)
		(pin "2"
			(uuid "b757aab1-b9a6-462c-af5a-c812626e5600")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C5")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C5")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 85.09 111.76 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005edb5c1d")
		(property "Reference" "#PWR011"
			(at 85.09 118.11 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 88.9 113.03 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 85.09 111.76 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 85.09 111.76 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 85.09 111.76 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "3e2be190-51d3-4556-8d2f-38c84d5e408e")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR011")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR011")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Connector:USB_B_Micro")
		(at 33.02 49.53 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005edb7d8d")
		(property "Reference" "J1"
			(at 29.21 39.37 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify right)
			)
		)
		(property "Value" "USB_B_Micro"
			(at 46.99 59.69 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify right)
			)
		)
		(property "Footprint" "RP2350_60QFN_minimal:USB_Micro-B_Amphenol_10103594-0001LF_Horizontal_modified"
			(at 36.83 50.8 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 36.83 50.8 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 33.02 49.53 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "2938c394-72f2-4bf4-bf8e-cbb406c137ef")
		)
		(pin "2"
			(uuid "9b57e21f-4bb6-423b-bf0e-06e33c4eff80")
		)
		(pin "3"
			(uuid "866f7f5a-a109-4bcf-be44-c907269e9987")
		)
		(pin "4"
			(uuid "7c5a8bae-579c-46f8-b7af-ae92b475d28e")
		)
		(pin "5"
			(uuid "69c47c0f-0af2-44ad-b9c9-6066d05b7bb4")
		)
		(pin "SH"
			(uuid "0577326c-608c-4093-b462-6dc1b640f5a8")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "J1")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "J1")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 198.12 198.12 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005edc82df")
		(property "Reference" "#PWR016"
			(at 198.12 204.47 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 198.247 202.5142 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 198.12 198.12 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 198.12 198.12 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 198.12 198.12 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "78271daa-0c2c-4505-b4aa-54deb0f979e8")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR016")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR016")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 185.42 198.12 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005edc8ac7")
		(property "Reference" "#PWR015"
			(at 185.42 204.47 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 185.547 202.5142 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 185.42 198.12 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 185.42 198.12 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 185.42 198.12 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "0c9fe8d8-4c98-4d3d-b150-5c0abd9ee77a")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR015")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR015")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:R")
		(at 245.11 96.52 270)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ede0881")
		(property "Reference" "R3"
			(at 245.11 91.2622 90)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "27"
			(at 245.11 93.5736 90)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 245.11 94.742 90)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 245.11 96.52 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 245.11 96.52 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "81e193ea-dacf-4b90-b29f-bafd48a84ae1")
		)
		(pin "2"
			(uuid "0da7956a-5ad0-4fbb-956c-52ee49865c6b")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "R3")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "R3")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:R")
		(at 245.11 104.14 270)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ede1624")
		(property "Reference" "R4"
			(at 245.11 98.8822 90)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "27"
			(at 245.11 101.1936 90)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 245.11 102.362 90)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 245.11 104.14 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 245.11 104.14 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "27051d87-1943-4b6e-97f4-852b0172b39d")
		)
		(pin "2"
			(uuid "9dcdb277-61a6-4c80-851c-30fea3f7f987")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "R4")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "R4")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 30.48 62.23 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005edebea6")
		(property "Reference" "#PWR01"
			(at 30.48 68.58 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 30.607 66.6242 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 30.48 62.23 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 30.48 62.23 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 30.48 62.23 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "8c643e35-63be-480f-8128-d871dcb31595")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR01")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR01")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 339.09 166.37 0)
		(mirror y)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ee21a10")
		(property "Reference" "#PWR020"
			(at 339.09 172.72 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 338.963 170.7642 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 339.09 166.37 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 339.09 166.37 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 339.09 166.37 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "83bf3526-688c-40fc-bd69-93e16ab4f7e8")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR020")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR020")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 358.14 166.37 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ee89ad5")
		(property "Reference" "#PWR0101"
			(at 358.14 172.72 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 358.267 170.7642 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 358.14 166.37 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 358.14 166.37 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 358.14 166.37 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "7574f241-82fa-40b1-ac25-28c8752d3c76")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR0101")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR0101")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:+3V3")
		(at 214.63 59.69 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005eed9ba4")
		(property "Reference" "#PWR017"
			(at 214.63 63.5 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "+3V3"
			(at 215.011 55.2958 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 214.63 59.69 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 214.63 59.69 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 214.63 59.69 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "3c6c9f0f-9763-4a5b-9d7d-fabe710a9896")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR017")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR017")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:+1V1")
		(at 177.8 59.69 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005eee74ce")
		(property "Reference" "#PWR014"
			(at 177.8 63.5 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "+1V1"
			(at 178.181 55.2958 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 177.8 59.69 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 177.8 59.69 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 177.8 59.69 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "f27237a2-85db-49b9-9647-84cfba77376d")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR014")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR014")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 223.52 66.04 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005eeee897")
		(property "Reference" "C9"
			(at 226.441 64.8716 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "100n"
			(at 226.441 67.183 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 224.4852 69.85 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 223.52 66.04 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 223.52 66.04 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "5b57c87a-7513-4ff5-bfd9-ad753cda6d11")
		)
		(pin "2"
			(uuid "1a32076b-2921-41e3-9890-713a69a1623a")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C9")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C9")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 234.95 66.04 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005eef00bb")
		(property "Reference" "C11"
			(at 237.871 64.8716 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "100n"
			(at 237.871 67.183 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 235.9152 69.85 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 234.95 66.04 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 234.95 66.04 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "b6c111b8-10bf-482d-b37b-31a76cb9bdcc")
		)
		(pin "2"
			(uuid "924accf3-45a5-41f7-8687-91b699656bc7")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C11")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C11")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 246.38 66.04 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005eef0473")
		(property "Reference" "C12"
			(at 249.301 64.8716 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "100n"
			(at 249.301 67.183 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 247.3452 69.85 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 246.38 66.04 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 246.38 66.04 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "2"
			(uuid "700e3fe6-0280-407e-aa45-0f137bfeef72")
		)
		(pin "1"
			(uuid "83239651-403a-40fa-83e1-43a1ae491831")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C12")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C12")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 257.81 66.04 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005eef0994")
		(property "Reference" "C13"
			(at 260.731 64.8716 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "100n"
			(at 260.731 67.183 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 258.7752 69.85 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 257.81 66.04 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 257.81 66.04 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "92cbdda2-bd0f-45c7-b5e7-855c4febcfad")
		)
		(pin "2"
			(uuid "82c82e2e-ade5-4fae-8eee-400738d4da28")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C13")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C13")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 269.24 66.04 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005eef89b3")
		(property "Reference" "C14"
			(at 272.161 64.8716 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "100n"
			(at 272.161 67.183 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 270.2052 69.85 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 269.24 66.04 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 269.24 66.04 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "78507862-be2f-4d23-ac07-cdafeb884184")
		)
		(pin "2"
			(uuid "0e1d7d7f-230f-4344-9684-7ed6dcf923ab")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C14")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C14")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 280.67 66.04 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005eef89bd")
		(property "Reference" "C15"
			(at 283.591 64.8716 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "100n"
			(at 283.591 67.183 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 281.6352 69.85 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 280.67 66.04 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 280.67 66.04 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "455a6770-4a1e-4177-868d-cf6f37ddba92")
		)
		(pin "2"
			(uuid "49a9ec90-e6dd-4e9b-8130-e5aa88a73ea2")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C15")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C15")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 292.1 66.04 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005eef89c7")
		(property "Reference" "C16"
			(at 295.021 64.8716 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "100n"
			(at 295.021 67.183 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 293.0652 69.85 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 292.1 66.04 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 292.1 66.04 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "554e9416-cea6-44ee-bfeb-d7fe880980b4")
		)
		(pin "2"
			(uuid "641ba156-099d-493a-8ee7-80c64594ca64")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C16")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C16")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 157.48 66.04 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ef00505")
		(property "Reference" "C6"
			(at 160.401 64.8716 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "100n"
			(at 160.401 67.183 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 158.4452 69.85 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 157.48 66.04 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 157.48 66.04 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "60d02f2d-4bf1-4a85-92bc-990d5e0f8280")
		)
		(pin "2"
			(uuid "5ec2cacb-3f6a-44d7-b81e-387f2bf4442a")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C6")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C6")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 168.91 66.04 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ef0050f")
		(property "Reference" "C7"
			(at 171.831 64.8716 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "100n"
			(at 171.831 67.183 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 169.8752 69.85 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 168.91 66.04 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 168.91 66.04 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "65023e31-458e-42f5-88d9-641a80f2ac24")
		)
		(pin "2"
			(uuid "b7729bcf-b78b-4f79-a5fb-97644cc2846b")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C7")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C7")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 168.91 81.28 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ef07987")
		(property "Reference" "C8"
			(at 171.831 80.1116 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "1u"
			(at 171.831 82.423 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 169.8752 85.09 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 168.91 81.28 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 168.91 81.28 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "5bd3bd63-7c6d-41d0-81b6-72ecc8dba915")
		)
		(pin "2"
			(uuid "df291cd3-618a-485d-8308-6eefcc66fd3a")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C8")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C8")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 223.52 81.28 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ef08170")
		(property "Reference" "C10"
			(at 226.441 80.1116 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "1u"
			(at 226.441 82.423 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 224.4852 85.09 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 223.52 81.28 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 223.52 81.28 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "2"
			(uuid "3c2656e5-2039-450e-bb74-d23c604ea6c1")
		)
		(pin "1"
			(uuid "7a74b520-6313-40d4-b1f5-14e96febf102")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C10")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C10")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Mechanical:MountingHole")
		(at 251.46 259.08 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ef4c292")
		(property "Reference" "H1"
			(at 254 257.9116 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "MountingHole"
			(at 254 260.223 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "MountingHole:MountingHole_2.7mm_M2.5"
			(at 251.46 259.08 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 251.46 259.08 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 251.46 259.08 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "H1")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "H1")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Mechanical:MountingHole")
		(at 251.46 264.16 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ef4cf1f")
		(property "Reference" "H2"
			(at 254 262.9916 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "MountingHole"
			(at 254 265.303 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "MountingHole:MountingHole_2.7mm_M2.5"
			(at 251.46 264.16 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 251.46 264.16 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 251.46 264.16 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "H2")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "H2")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Mechanical:MountingHole")
		(at 251.46 269.24 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ef4d323")
		(property "Reference" "H3"
			(at 254 268.0716 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "MountingHole"
			(at 254 270.383 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "MountingHole:MountingHole_2.7mm_M2.5"
			(at 251.46 269.24 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 251.46 269.24 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 251.46 269.24 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "H3")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "H3")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Mechanical:MountingHole")
		(at 251.46 274.32 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ef4d57b")
		(property "Reference" "H4"
			(at 254 273.1516 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "MountingHole"
			(at 254 275.463 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "MountingHole:MountingHole_2.7mm_M2.5"
			(at 251.46 274.32 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 251.46 274.32 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 251.46 274.32 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "H4")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "H4")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 292.1 73.66 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005ef621a6")
		(property "Reference" "#PWR023"
			(at 292.1 80.01 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 292.227 78.0542 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 292.1 73.66 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 292.1 73.66 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 292.1 73.66 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "26d811c6-b8da-477b-b194-2908190970bc")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR023")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR023")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 157.48 72.39 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005efccd2a")
		(property "Reference" "#PWR012"
			(at 157.48 78.74 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 157.607 76.7842 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 157.48 72.39 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 157.48 72.39 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 157.48 72.39 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "3676a38a-a214-43fc-a263-1ade2057fd12")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR012")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR012")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 168.91 86.36 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f00afba")
		(property "Reference" "#PWR013"
			(at 168.91 92.71 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 169.037 90.7542 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 168.91 86.36 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 168.91 86.36 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 168.91 86.36 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "c19abb46-3b35-489d-b764-4a26cb9ee4ca")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR013")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR013")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 223.52 86.36 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f00b2d4")
		(property "Reference" "#PWR018"
			(at 223.52 92.71 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 223.647 90.7542 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 223.52 86.36 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 223.52 86.36 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 223.52 86.36 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "aac8bdf4-5793-4020-bd4a-007803ee5575")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR018")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR018")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Regulator_Linear:NCP1117-3.3_SOT223")
		(at 76.2 44.45 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f04c8b7")
		(property "Reference" "U1"
			(at 76.2 38.3032 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "NCP1117-3.3_SOT223"
			(at 76.2 40.6146 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" "Package_TO_SOT_SMD:SOT-223-3_TabPin2"
			(at 76.2 39.37 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "http://www.onsemi.com/pub_link/Collateral/NCP1117-D.PDF"
			(at 78.74 50.8 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 76.2 44.45 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "0c4c761e-ab20-4ef2-b218-2fd33f433f4e")
		)
		(pin "2"
			(uuid "0c1a0ef7-2633-4e09-b875-b077d9b8d3f3")
		)
		(pin "3"
			(uuid "bc484260-efee-4434-8b1b-5ff958351534")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "U1")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "U1")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:VBUS")
		(at 48.26 43.18 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f069fc0")
		(property "Reference" "#PWR03"
			(at 48.26 46.99 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "VBUS"
			(at 48.641 38.7858 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 48.26 43.18 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 48.26 43.18 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 48.26 43.18 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "c5b94970-492a-4b12-9080-66b8a2e67d4e")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR03")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR03")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 76.2 53.34 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f06a60b")
		(property "Reference" "#PWR05"
			(at 76.2 59.69 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 72.39 54.61 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 76.2 53.34 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 76.2 53.34 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 76.2 53.34 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "a2389fb2-f94b-442e-8ee9-86086485287f")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR05")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR05")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:+3V3")
		(at 93.98 43.18 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f077314")
		(property "Reference" "#PWR09"
			(at 93.98 46.99 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "+3V3"
			(at 94.361 38.7858 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 93.98 43.18 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 93.98 43.18 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 93.98 43.18 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "ad600c58-73c7-4e32-92fc-ccd42786df80")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR09")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR09")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 58.42 49.53 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f09255d")
		(property "Reference" "C1"
			(at 61.341 48.3616 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "10u"
			(at 61.341 50.673 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0805_2012Metric"
			(at 59.3852 53.34 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 58.42 49.53 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 58.42 49.53 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "40cb5370-0b73-4e6a-bd01-84c552064a6c")
		)
		(pin "2"
			(uuid "0a8e6e1b-be27-4ed5-904c-b28ac56a1272")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C1")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C1")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 93.98 49.53 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f0930a1")
		(property "Reference" "C4"
			(at 96.901 48.3616 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "10u"
			(at 96.901 50.673 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0805_2012Metric"
			(at 94.9452 53.34 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 93.98 49.53 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 93.98 49.53 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "f11f1443-2789-4421-8e45-6477bbfeec1f")
		)
		(pin "2"
			(uuid "3f9f6790-6af0-46ab-8cd4-7d8d600a7e85")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C4")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C4")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 58.42 54.61 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f093d45")
		(property "Reference" "#PWR04"
			(at 58.42 60.96 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 54.61 55.88 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 58.42 54.61 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 58.42 54.61 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 58.42 54.61 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "000b5a9b-5e2d-4bd6-84c1-80f241260dfd")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR04")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR04")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 93.98 54.61 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f0a1049")
		(property "Reference" "#PWR010"
			(at 93.98 60.96 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 90.17 55.88 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 93.98 54.61 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 93.98 54.61 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 93.98 54.61 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "ca48db3c-bd11-46c5-af73-c6219857cf2e")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR010")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR010")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:R")
		(at 83.82 228.6 270)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f0d8ebf")
		(property "Reference" "R5"
			(at 83.82 223.3422 90)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "1k"
			(at 83.82 225.6536 90)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0402_1005Metric"
			(at 83.82 226.822 90)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 83.82 228.6 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 83.82 228.6 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "4792796c-628f-4fa3-a572-35be0ee0a7c2")
		)
		(pin "2"
			(uuid "facd3362-f66f-493c-80c2-98ebe53a3da4")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "R5")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "R5")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:Crystal")
		(at 66.04 223.52 270)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f0dd35c")
		(property "Reference" "Y1"
			(at 69.3674 222.3516 90)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "ABLS-12.000MHZ-B4-T"
			(at 59.69 215.9 90)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "RP2350_60QFN_minimal:Crystal_SMD_HC49-US"
			(at 66.04 223.52 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 66.04 223.52 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 66.04 223.52 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "3c46910a-6863-4133-8913-51a4e6987bcc")
		)
		(pin "2"
			(uuid "4b903c3c-a25f-4c5e-b0ff-25a65b5ca214")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "Y1")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "Y1")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:+3V3")
		(at 351.79 186.69 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f1af967")
		(property "Reference" "#PWR024"
			(at 351.79 190.5 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "+3V3"
			(at 352.171 182.2958 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 351.79 186.69 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 351.79 186.69 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 351.79 186.69 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "070ba6c6-5f94-47b0-83b4-11e906011eb0")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR024")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR024")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Device:C")
		(at 351.79 193.04 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f1af96d")
		(property "Reference" "C17"
			(at 354.711 191.8716 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Value" "10u"
			(at 354.711 194.183 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify left)
			)
		)
		(property "Footprint" "Capacitor_SMD:C_0805_2012Metric"
			(at 352.7552 196.85 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 351.79 193.04 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 351.79 193.04 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "2f474267-d9da-4e81-a4cc-cebed201db1a")
		)
		(pin "2"
			(uuid "18bc7dde-135c-4176-b913-60422623edd3")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "C17")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "C17")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 351.79 198.12 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f1af973")
		(property "Reference" "#PWR025"
			(at 351.79 204.47 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 347.98 199.39 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 351.79 198.12 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 351.79 198.12 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 351.79 198.12 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "05285904-1ce8-4497-986b-33d8de64e711")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR025")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR025")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 312.42 167.64 0)
		(mirror y)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f2f6199")
		(property "Reference" "#PWR021"
			(at 312.42 173.99 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 312.293 172.0342 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 312.42 167.64 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 312.42 167.64 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 312.42 167.64 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "daff94e3-4bc4-4438-94a0-637ff9f78d45")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR021")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR021")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 384.81 167.64 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f2f6ecf")
		(property "Reference" "#PWR022"
			(at 384.81 173.99 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 384.937 172.0342 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 384.81 167.64 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 384.81 167.64 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 384.81 167.64 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "2723a8ac-a2f3-46cb-ab98-dc0bf0ad4008")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR022")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR022")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Connector_Generic:Conn_01x02")
		(at 26.67 125.73 0)
		(mirror y)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f30f0ba")
		(property "Reference" "J2"
			(at 25.4 121.92 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "Conn_01x02"
			(at 25.4 132.08 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" "Connector_PinHeader_2.54mm:PinHeader_1x02_P2.54mm_Vertical"
			(at 26.67 125.73 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 26.67 125.73 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 26.67 125.73 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "d658120b-626d-4600-adc3-6570cf042da6")
		)
		(pin "2"
			(uuid "c56b9f93-e1fd-4837-9cc8-b721a5151198")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "J2")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "J2")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:GND")
		(at 33.02 129.54 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f30fde4")
		(property "Reference" "#PWR02"
			(at 33.02 135.89 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "GND"
			(at 33.147 133.9342 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 33.02 129.54 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 33.02 129.54 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 33.02 129.54 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "303bd76f-9509-4bf7-9456-249507ea78d3")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR02")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR02")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "power:+3V3")
		(at 339.09 120.65 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f33953d")
		(property "Reference" "#PWR019"
			(at 339.09 124.46 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "+3V3"
			(at 339.471 116.2558 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" ""
			(at 339.09 120.65 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" ""
			(at 339.09 120.65 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 339.09 120.65 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "c0b47839-beb1-4409-893f-a80b04721c77")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "#PWR019")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "#PWR019")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Connector_Generic:Conn_02x18_Odd_Even")
		(at 375.92 142.24 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f4b0bc9")
		(property "Reference" "J4"
			(at 377.19 116.4082 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "Conn_02x18_Odd_Even"
			(at 377.19 118.7196 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" "Connector_PinHeader_2.54mm:PinHeader_2x18_P2.54mm_Vertical"
			(at 375.92 142.24 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 375.92 142.24 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 375.92 142.24 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "8882db06-b194-433f-a76c-6c579fb621de")
		)
		(pin "2"
			(uuid "3c6e1557-ab7e-4fa5-a97e-fd0e075193c1")
		)
		(pin "3"
			(uuid "63feaaca-8107-4f79-9011-16568fd108e1")
		)
		(pin "4"
			(uuid "f124d7d4-da9a-4db1-b509-b5f12e99a166")
		)
		(pin "5"
			(uuid "f4e029a4-3b03-479d-888f-e162387f5a7d")
		)
		(pin "6"
			(uuid "8c56295b-ae01-49f0-8ce6-c6c2f63c459c")
		)
		(pin "7"
			(uuid "9ac60c79-e97c-4c57-933e-11c6a234121d")
		)
		(pin "8"
			(uuid "532814d0-1abc-4bf9-b6a4-31f5b2af3879")
		)
		(pin "9"
			(uuid "c384ceac-5937-4f62-8b82-afbf5a56e316")
		)
		(pin "10"
			(uuid "6cb8c4f1-f896-40ea-9d41-703c8f7c5101")
		)
		(pin "11"
			(uuid "2a8797f2-a48f-4fb5-8b4e-dfc57daf0538")
		)
		(pin "12"
			(uuid "14cf1da8-63a4-4856-8c8c-50dbd8ebf74f")
		)
		(pin "13"
			(uuid "db906133-d3ff-4bfc-ba69-ae6f1922c73a")
		)
		(pin "14"
			(uuid "5422e686-a0d9-4bea-8af8-1e78383fe95e")
		)
		(pin "15"
			(uuid "eaf092b7-28e7-46c2-a33a-d65ab71acbc3")
		)
		(pin "16"
			(uuid "b4fca9a5-559a-49af-90f3-551577fcffa0")
		)
		(pin "17"
			(uuid "821846bb-1d50-4d7d-a6a3-b88398430ff0")
		)
		(pin "18"
			(uuid "9810c553-53db-493e-b00f-030dca82bf37")
		)
		(pin "19"
			(uuid "1ade81fd-1885-4306-bd30-8d555a469a67")
		)
		(pin "20"
			(uuid "96da8803-0746-4fef-a587-bc50e3f604cf")
		)
		(pin "21"
			(uuid "1c2eb9d3-883e-4256-ada5-25f154cb27a1")
		)
		(pin "22"
			(uuid "de76d406-8acb-4cf0-8799-e1ca7fdbd269")
		)
		(pin "23"
			(uuid "601d36da-afe4-4e2c-8195-18b337846c52")
		)
		(pin "24"
			(uuid "4659f1ff-491a-443e-8d1e-8838adb6addf")
		)
		(pin "25"
			(uuid "213e5d9f-e0d4-4fb2-93a3-5c1a46bfcae9")
		)
		(pin "26"
			(uuid "7742f3db-3a88-448f-8fe1-2ba78d8e7b71")
		)
		(pin "27"
			(uuid "e4259e7b-98c7-431d-8771-4aab37787bcf")
		)
		(pin "28"
			(uuid "dd779a6d-dea8-4cbd-b28d-54b68a506deb")
		)
		(pin "29"
			(uuid "a1261cd4-0e5f-4719-8c65-5a00f91d3ec8")
		)
		(pin "30"
			(uuid "52b93dc4-4414-4efb-a4f1-ef9579b5dd36")
		)
		(pin "31"
			(uuid "b5e746cc-8a77-4b2b-a8eb-cb00d0db86dc")
		)
		(pin "32"
			(uuid "e85f1243-4f9d-4be3-8f86-07784940f4db")
		)
		(pin "33"
			(uuid "1e23d8d6-56d2-4eaa-a948-e319bf23b711")
		)
		(pin "34"
			(uuid "545afe75-06d3-49da-881e-b08bd18f2b71")
		)
		(pin "35"
			(uuid "4d891e1d-57f7-4056-b75f-d411c8f65433")
		)
		(pin "36"
			(uuid "bd130bed-40bb-4582-ad96-3512f9620bdb")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "J4")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "J4")
					(unit 1)
				)
			)
		)
	)
	(symbol
		(lib_id "Connector_Generic:Conn_02x18_Odd_Even")
		(at 318.77 142.24 0)
		(unit 1)
		(body_style 1)
		(exclude_from_sim no)
		(in_bom yes)
		(on_board yes)
		(in_pos_files yes)
		(dnp no)
		(uuid "00000000-0000-0000-0000-00005f4b4ce4")
		(property "Reference" "J3"
			(at 320.04 116.4082 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Value" "Conn_02x18_Odd_Even"
			(at 320.04 118.7196 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Footprint" "Connector_PinHeader_2.54mm:PinHeader_2x18_P2.54mm_Vertical"
			(at 318.77 142.24 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Datasheet" "~"
			(at 318.77 142.24 0)
			(hide yes)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(property "Description" ""
			(at 318.77 142.24 0)
			(show_name no)
			(do_not_autoplace no)
			(effects
				(font
					(size 1.27 1.27)
				)
			)
		)
		(pin "1"
			(uuid "882af4ad-0725-44b2-afe9-fde0b1809c56")
		)
		(pin "2"
			(uuid "e07121e0-7e76-4104-b758-449c46181ba7")
		)
		(pin "3"
			(uuid "6b9835a0-4e27-4456-a2b2-4cbb0354829f")
		)
		(pin "4"
			(uuid "fe6139ad-ecc1-4959-814c-a8f42ca2ab31")
		)
		(pin "5"
			(uuid "e68f0286-abf0-44c9-8b23-594f4ed23990")
		)
		(pin "6"
			(uuid "f85ebfc0-3521-43e9-93b0-8e171dc472eb")
		)
		(pin "7"
			(uuid "1eeafc67-ff06-412b-b5e4-da07fd7bf8a6")
		)
		(pin "8"
			(uuid "c44da548-6f4f-4a11-ac14-160021bb8b27")
		)
		(pin "9"
			(uuid "cc36098b-e40c-448b-95e6-9f46ead401a3")
		)
		(pin "10"
			(uuid "51b2cff8-32ca-40f6-887c-20629bccef7c")
		)
		(pin "11"
			(uuid "a7dc1406-0bfe-4ecb-9c6b-c04248171d54")
		)
		(pin "12"
			(uuid "110d7c9f-bd63-400f-b6b0-9b20d04df852")
		)
		(pin "13"
			(uuid "98fe59fc-5cfa-470f-a049-b10558d4d056")
		)
		(pin "14"
			(uuid "7eb5f829-6703-4c6c-91de-298f6c0c7d21")
		)
		(pin "15"
			(uuid "967c03ee-265f-47ca-adee-77fb57044ac5")
		)
		(pin "16"
			(uuid "2bbb0af6-379d-4689-b28a-514f85aa7fee")
		)
		(pin "17"
			(uuid "2110f947-badd-4e34-a61e-1d453eac6bf7")
		)
		(pin "18"
			(uuid "fa0b0efd-646e-4fda-8f77-59247e5e4f53")
		)
		(pin "19"
			(uuid "32eb633b-a5f4-4bec-8e88-e154b5e7ef85")
		)
		(pin "20"
			(uuid "e75da28c-58e6-433c-9d31-8f99dc9e6030")
		)
		(pin "21"
			(uuid "d045ac9e-2427-4f05-9509-adc4fb50a3bc")
		)
		(pin "22"
			(uuid "fa4aa515-cc3d-4eb0-9d49-494bdedb9f77")
		)
		(pin "23"
			(uuid "44d978f3-0796-4ad6-afc3-6a63fc7268f0")
		)
		(pin "24"
			(uuid "42096826-0acc-4009-9e83-e7f402d701ad")
		)
		(pin "25"
			(uuid "1e0922ad-fca5-45a3-bacf-9b578486403e")
		)
		(pin "26"
			(uuid "00155af1-91ca-4de4-b29d-d76d794beea0")
		)
		(pin "27"
			(uuid "71227625-0a30-420f-86dd-2604013682c6")
		)
		(pin "28"
			(uuid "fdc96efc-ae9a-4a4a-8441-86d4341d3704")
		)
		(pin "29"
			(uuid "41e1d5f7-a4ad-4998-bd9c-1700cdd86d45")
		)
		(pin "30"
			(uuid "1bf24438-5c6e-4d13-9d8c-f3b6ec6590ee")
		)
		(pin "31"
			(uuid "3920d7e8-d68f-45ab-b907-e14275d72f35")
		)
		(pin "32"
			(uuid "a22d97a6-407e-478a-9d10-c7630a2662c4")
		)
		(pin "33"
			(uuid "078ee15b-d683-4d9d-90e4-6d9ccda517f7")
		)
		(pin "34"
			(uuid "9898fd00-b574-4ab8-820a-fc92a2373b66")
		)
		(pin "35"
			(uuid "8be5462c-3438-446f-b1e2-d60772c52ed9")
		)
		(pin "36"
			(uuid "810eb016-2e56-4e39-ba44-bce8fa273a20")
		)
		(instances
			(project ""
				(path "/1a697abc-9a67-49bf-b8a5-24fe0cb23eb6"
					(reference "J3")
					(unit 1)
				)
			)
			(project "RP23_Odometer"
				(path "/b2daed6b-8781-4aad-8f24-07316b20550a"
					(reference "J3")
					(unit 1)
				)
			)
		)
	)
	(sheet_instances
		(path "/"
			(page "1")
		)
	)
	(embedded_fonts no)
)
