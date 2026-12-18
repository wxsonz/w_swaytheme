// Bar: w-98's bar, rev 3 (specs/w98-bar.md): an instrument console on one steel plate (2 px raised
// bevel). Readings sit on dark monitors cut into the plate, on 7-segment digits whose unlit segments
// glow faintly; a monitor's label is silkscreened beside it and lights as a lamp when its reading
// needs you. Left: the desk monitor, the window keys (the focused one pressed, its lamp strip lit).
// Centre: one segmented display, the weekday's annunciators (日 to 土), the date, the time. Right: REC,
// the knobs (volume, brightness), the machine units (CPU, RAM, GPU), the mode LEDs (power profile,
// graphics; low, mid, high), the themes key, the tray, the battery. Calm at rest: one accent, no
// fills; red only for a fault. What each click does is shared/Hit.qml's; this file only draws.
import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs.shared

PanelWindow {
	id: bar
	required property ShellScreen modelData
	required property var desk
	required property var menu
	required property var calendar
	required property var audio
	property var stats: null
	screen: modelData
	anchors { top: true; left: true; right: true }
	implicitHeight: Style.barHeight
	color: Style.plate
	readonly property int h: height
	// the battery is low: 15 % or less and not charging (its lamp alarms)
	readonly property bool batLow: Battery.present && Battery.percent <= 15 && !Battery.charging
	// a share at or over this is hot: its label alarms and its monitor turns alert; so is a temperature
	// at or over hotC (°C, as StatsPanel's)
	readonly property real hotAt: 0.9
	readonly property int hotC: 85

	// 7-segment digits. The segments a to g of a digit w x h px with 2 px strokes, as [x, y, w, h]:
	// open corners, as a real display's. Two sizes: 8 x 14 for readings, 10 x 16 for the time
	function segs(w: int, h: int): var {
		const t = 2, m = (h - t) / 2, lo = h - 2 * t - m;
		return [[t, 0, w - 2 * t, t], [w - t, t, t, m - t], [w - t, m + t, t, lo], [t, h - t, w - 2 * t, t],
			[0, m + t, t, lo], [0, t, t, m - t], [t, m, w - 2 * t, t]];
	}
	readonly property var segSmall: segs(8, 14)
	readonly property var segBig: segs(10, 16)
	// for each of 0 to 9, which segments are lit (a flag per segment, a to g)
	readonly property var segLit: ["1111110", "0110000", "1101101", "1111001", "0110011", "1011011", "1011111", "1110000", "1111111", "1111011"]
	// pictograms, 12 x 12, 1 px a dot ("#" on): drawn by Pict on the plate, in the plate's inks
	readonly property var picts: ({
		speaker: ["............", "......#.....", ".....##..#..", "....###...#.", ".######.#..#", ".######..#.#",
			".######..#.#", ".######.#..#", "....###...#.", ".....##..#..", "......#.....", "............"],
		mute: ["............", "......#.....", ".....##.....", "....###.....", ".######.#..#", ".######..##.",
			".######..##.", ".######.#..#", "....###.....", ".....##.....", "......#.....", "............"],
		sun: [".....##.....", ".....##.....", ".#........#.", "..#.####.#..", "...######...", "##.######.##",
			"##.######.##", "...######...", "..#.####.#..", ".#........#.", ".....##.....", ".....##....."],
		gauge: ["............", "....####....", "..##....##..", ".#........#.", "#.......#..#", "#......#...#",
			"#.....#....#", "#....##....#", "#....##....#", "............", "............", "............"],
		chip: ["....#..#....", "....#..#....", "..########..", "..#......#..", "###.####.###", "..#.####.#..",
			"..#.####.#..", "###.####.###", "..#......#..", "..########..", "....#..#....", "....#..#...."],
		palette: ["...######...", "..#......#..", ".#.##.##..#.", "#..##.##...#", "#..........#", "#.##.......#",
			"#.##.....##.", "#.......#...", ".#......#...", "..#.....##..", "...######...", "............"],
		bolt: [".......##...", "......##....", ".....##.....", "....##......", "...#######..", "..#######...",
			"......##....", ".....##.....", "....##......", "...##.......", "..##........", "............"]
	})
	// the letters of the months on a 5 x 7 dot matrix ("#" lit), as a clock display shows letters
	readonly property var letters: ({
		A: [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
		B: ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
		C: [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
		D: ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
		E: ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
		F: ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
		G: [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".####"],
		J: ["..###", "...#.", "...#.", "...#.", "...#.", "#..#.", ".##.."],
		L: ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
		M: ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
		N: ["#...#", "#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#"],
		O: [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
		P: ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
		R: ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
		S: [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
		T: ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
		U: ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
		V: ["#...#", "#...#", "#...#", "#...#", "#...#", ".#.#.", "..#.."],
		Y: ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."]
	})
	readonly property var months: ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
	// the weekday annunciators, Sunday first (Date.getDay's order)
	readonly property var weekdays: ["日", "月", "火", "水", "木", "金", "土"]
	// the knob's ring: 9 LEDs (2 x 2) on a 270° arc of radius 6.5 around a 16 x 16 cell's centre, from
	// 7:30 clockwise to 4:30, as [x, y] of each LED's top left
	readonly property var ringDots: {
		const out = [];
		for (let i = 0; i < 9; i++) {
			const a = (225 - i * 270 / 8) * Math.PI / 180;
			out.push([Math.round(7 + 6.5 * Math.cos(a)), Math.round(7 - 6.5 * Math.sin(a))]);
		}
		return out;
	}
	// a whole number on `places` digits, leading zeros as spaces (unlit digits); over the top: all nines
	function pad(n: real, places: int): string {
		return String(Math.min(Math.round(Math.max(0, n)), Math.pow(10, places) - 1)).padStart(places, " ");
	}
	// a number with one decimal on `places` digits ("11.0", " 8.4")
	function tenths(n: real, places: int): string {
		return Math.min(Math.max(0, n), Math.pow(10, places - 1) - 0.1).toFixed(1).padStart(places + 1, " ");
	}
	// a monitor's colours from its lit one: unlit segments and graticule dots (14 % over the ground),
	// rules, outlines and ticks (40 %)
	function ghostOf(c: color): color { return Style.srgb(Style.ground, c, 0.14); }
	function ruleOf(c: color): color { return Style.srgb(Style.ground, c, 0.4); }

	// the bar's text: Share Tech Mono 12 px for readouts on the plate, DotGothic16 16 px for kanji marks
	component Tele: Text {
		color: Style.dim
		font { family: Style.mono; pixelSize: 12; letterSpacing: 0.24 }
		verticalAlignment: Text.AlignVCenter
	}
	component Kanji: Text {
		height: bar.h
		color: Style.dim
		font { family: Style.font; pixelSize: 16 }
		verticalAlignment: Text.AlignVCenter
	}
	// a monitor: a dark well cut into the plate, 20 px tall at y 2, a 2 px sunk bevel. Its content goes
	// in `content`, `pad` px from the well's edge (the bevel counts in it), centred on the bar
	component Well: Item {
		id: well
		default property alias content: inner.data
		property int pad: 8
		property int gap: 8
		y: 2
		height: 20
		width: inner.implicitWidth + pad * 2
		Rectangle { anchors.fill: parent; color: Style.ground }
		Bevel { sunken: true }
		Row {
			id: inner
			x: well.pad
			anchors.verticalCenter: parent.verticalCenter
			height: bar.h
			spacing: well.gap
		}
	}
	// a seam between zones of the console: 1 px steel dark then 1 px light, 16 px tall at y 4, 8 px
	// clear each side
	component Groove: Item {
		width: 18
		height: bar.h
		Rectangle { x: 8; y: 4; width: 1; height: 16; color: Style.lo }
		Rectangle { x: 9; y: 4; width: 1; height: 16; color: Style.hi }
	}
	// a segment of the bar: its parts `gap` px apart, padL and padR clear on either side; a click on
	// it is `does`, through a Loader so an empty `does` lays no Hit
	component Seg: Item {
		id: seg
		default property alias content: inner.data
		property string does: ""
		property int gap: 8
		property int padL: 8
		property int padR: 8
		width: inner.implicitWidth + padL + padR
		height: bar.h
		Row {
			id: inner
			x: seg.padL
			height: parent.height
			spacing: seg.gap
		}
		Loader {
			anchors.fill: parent
			active: seg.does !== ""
			sourceComponent: Hit { owner: bar; does: seg.does }
		}
	}

	// a lamp: a legend that lights, Share Tech Mono 12 px in a 14 px box. glow 0: off, its legend in
	// `legend` (dim for a silkscreen label, faint for a mode not in force); 1: lit, the tone's legend
	// in a 1 px frame of it; 2: alarm, a fill of the tone with the ground's legend
	component Lamp: Rectangle {
		id: lamp
		property alias text: legendText.text
		property int glow: 0
		property color tone: Style.accent
		property color legend: Style.dim
		anchors.verticalCenter: parent.verticalCenter
		width: legendText.implicitWidth + 6
		height: 14
		color: glow === 2 ? tone : "transparent"
		border { width: glow === 1 ? 1 : 0; color: tone }
		Text {
			id: legendText
			anchors.centerIn: parent
			color: lamp.glow === 2 ? Style.ground : lamp.glow === 1 ? lamp.tone : lamp.legend
			font { family: Style.mono; pixelSize: 12; letterSpacing: 0.6 }
		}
	}
	// one 7-segment digit, small (8 x 14) or big (10 x 16); value -1 lights none (a blank place)
	component Digit: Item {
		id: digit
		property int value: -1
		property bool big: false
		property color lit
		property color ghost
		readonly property var rects: big ? bar.segBig : bar.segSmall
		width: big ? 10 : 8
		height: big ? 16 : 14
		Repeater {
			model: 7
			Rectangle {
				required property int index
				x: digit.rects[index][0]
				y: digit.rects[index][1]
				width: digit.rects[index][2]
				height: digit.rects[index][3]
				color: digit.value >= 0 && bar.segLit[digit.value][index] === "1" ? digit.lit : digit.ghost
			}
		}
	}
	// a reading on 7-segment digits: each character of `text` a digit ("0"-"9"), an unlit place (" "),
	// a point (".") or a colon (":"), 2 px apart, centred on the bar
	component Readout: Row {
		id: readout
		property string text
		property bool big: false
		property color lit
		property color ghost
		readonly property int dh: big ? 16 : 14
		anchors.verticalCenter: parent.verticalCenter
		spacing: 2
		Repeater {
			model: readout.text.split("")
			Item {
				id: place
				required property string modelData
				readonly property bool mark: modelData === "." || modelData === ":"
				width: mark ? 2 : readout.big ? 10 : 8
				height: readout.dh
				Digit {
					visible: !place.mark
					value: /[0-9]/.test(place.modelData) ? Number(place.modelData) : -1
					big: readout.big
					lit: readout.lit
					ghost: readout.ghost
				}
				// a point sits at the foot; a colon is two dots, a quarter and three quarters down
				Rectangle {
					visible: place.mark
					y: place.modelData === "." ? readout.dh - 2 : Math.round(readout.dh / 4)
					width: 2
					height: 2
					color: readout.lit
				}
				Rectangle {
					visible: place.modelData === ":"
					y: Math.round(readout.dh * 3 / 4) - 2
					width: 2
					height: 2
					color: readout.lit
				}
			}
		}
	}
	// instruments, each fit for what it measures, 14 px tall on the small digits' lines.
	// Scope, activity over time: the readings (0..1, oldest first, the last 12) as a stepped line, 3 px
	// a reading, the newest at the right and 2 px thick, over a graticule (a baseline, a dotted half
	// line); a hot reading in alert
	component Scope: Item {
		id: scope
		property var history: []
		property color lit
		property color ghost
		property color rule
		readonly property var shown: history.slice(-12)
		function level(v: real): int { return 13 - Math.round(Math.max(0, Math.min(1, v)) * 13); }
		width: 36
		height: bar.h
		Item {
			y: (bar.h - 14) / 2
			width: 36
			height: 14
			Rectangle { y: 13; width: 36; height: 1; color: scope.rule }
			Repeater {
				model: 12
				Rectangle {
					required property int index
					x: index * 3 + 1
					y: 6
					width: 1
					height: 1
					color: scope.ghost
				}
			}
			Repeater {
				model: scope.shown
				Item {
					id: sample
					required property real modelData
					required property int index
					readonly property bool newest: index === scope.shown.length - 1
					readonly property int col: 12 - scope.shown.length + index
					readonly property int at: scope.level(modelData)
					readonly property int before: index > 0 ? scope.level(scope.shown[index - 1]) : at
					readonly property color tone: modelData >= bar.hotAt ? Style.alert : scope.lit
					// the step from the reading before, then this reading's run
					Rectangle { x: sample.col * 3; y: Math.min(sample.at, sample.before); width: 1; height: Math.abs(sample.at - sample.before) + 1; color: sample.tone }
					Rectangle { x: sample.col * 3; y: sample.newest ? Math.max(0, sample.at - 1) : sample.at; width: 3; height: sample.newest ? 2 : 1; color: sample.tone }
				}
			}
		}
	}
	// Tank, a share of a fixed capacity (RAM, the battery): an outline 36 x 8 filled from the left, 2 px
	// in, quarter ticks under it (the half one longer)
	component Tank: Item {
		id: tank
		property real value: 0
		property color lit
		property color rule
		width: 36
		height: bar.h
		Item {
			y: (bar.h - 14) / 2
			width: 36
			height: 14
			Rectangle {
				y: 1
				width: 36
				height: 8
				color: "transparent"
				border { color: tank.rule; width: 1 }
			}
			Rectangle { x: 2; y: 3; width: Math.round(32 * Math.max(0, Math.min(1, tank.value))); height: 4; color: tank.lit }
			Repeater {
				model: 3
				Rectangle {
					required property int index
					x: 9 * (index + 1)
					y: index === 1 ? 11 : 12
					width: 1
					height: index === 1 ? 3 : 2
					color: tank.rule
				}
			}
		}
	}
	// Thermo, a temperature: a thermometer (a 4 x 14 tube, its 1 px outline at the rule's level, a 2 px
	// column filled from the foot over 30 to 95 °C) and the degrees on digits with a ° sign
	component Thermo: Row {
		id: thermo
		property int celsius: -1
		property color lit
		property color ghost
		property color rule
		readonly property real level: Math.max(0, Math.min(1, (celsius - 30) / 65))
		height: bar.h
		spacing: 3
		Item {
			width: 4
			height: bar.h
			Item {
				y: (bar.h - 14) / 2
				width: 4
				height: 14
				Rectangle {
					anchors.fill: parent
					color: "transparent"
					border { width: 1; color: thermo.rule }
				}
				Rectangle {
					x: 1
					width: 2
					height: Math.round(12 * thermo.level)
					y: 13 - height
					color: thermo.lit
				}
			}
		}
		Row {
			height: bar.h
			spacing: 1
			Readout { text: bar.pad(thermo.celsius, thermo.celsius >= 100 ? 3 : 2); lit: thermo.lit; ghost: thermo.ghost }
			Text {
				y: 4
				text: "°"
				color: Style.dim
				font { family: Style.mono; pixelSize: 12 }
			}
		}
	}
	// a unit of the console: its label silkscreened on the plate as a Lamp, 2 px, then its monitor: a
	// Well with the reading, its sign, the instruments (the unit's children) and, with `celsius`, a
	// Thermo. Hot (a share at hotAt and over, or a temperature at hotC and over): the label alarms and
	// the monitor turns alert
	component Unit: Item {
		id: unit
		property string label
		property real value: -1                  // the share, 0..1; -1: nothing read, the unit hides
		property int celsius: -1                 // °C; -1: none, no Thermo
		property string reading
		property string sign: "%"
		default property alias instruments: slot.data
		readonly property bool hot: value >= bar.hotAt || celsius >= bar.hotC
		readonly property color lit: hot ? Style.alert : Style.accent
		readonly property color ghost: bar.ghostOf(lit)
		readonly property color rule: bar.ruleOf(lit)
		visible: value >= 0
		width: unitRow.implicitWidth
		height: bar.h
		Row {
			id: unitRow
			height: bar.h
			spacing: 2
			Lamp { text: unit.label; glow: unit.hot ? 2 : 0; tone: Style.alert }
			Well {
				pad: 6
				gap: 5
				Row {
					height: bar.h
					spacing: 2
					Readout { text: unit.reading; lit: unit.lit; ghost: unit.ghost }
					Text {
						visible: unit.sign !== ""
						y: 5
						height: 14
						verticalAlignment: Text.AlignBottom
						text: unit.sign
						color: Style.dim
						font { family: Style.mono; pixelSize: 10 }
					}
				}
				Row {
					id: slot
					height: bar.h
					spacing: 5
				}
				Thermo { visible: unit.celsius >= 0; celsius: unit.celsius; lit: unit.lit; ghost: unit.ghost; rule: unit.rule }
			}
		}
	}
	// a pictogram from bar.picts, 1 px a dot, in `colour`
	component Pict: Item {
		id: pict
		property var rows: []
		property color colour: Style.dim
		readonly property var dots: {
			const d = [];
			rows.forEach((row, y) => row.split("").forEach((c, x) => { if (c === "#") d.push([x, y]); }));
			return d;
		}
		width: rows.length ? rows[0].length : 0
		height: rows.length
		Repeater {
			model: pict.dots
			Rectangle {
				required property var modelData
				x: modelData[0]
				y: modelData[1]
				width: 1
				height: 1
				color: pict.colour
			}
		}
	}
	// a knob for a level you set, on the plate: a round body (plate2, a 1 px dark rim) with a pointer
	// dot at the level, in a ring of 9 LEDs lit up to the level (unlit ones at 25 %, as an Led's). 16 x 16
	component Knob: Item {
		id: knob
		property real value: 0
		property color lit
		readonly property real level: Math.max(0, Math.min(1, value))
		readonly property real angle: (225 - level * 270) * Math.PI / 180
		width: 16
		height: 16
		Repeater {
			model: bar.ringDots
			Rectangle {
				required property var modelData
				required property int index
				x: modelData[0]
				y: modelData[1]
				width: 2
				height: 2
				color: index < Math.round(knob.level * 9) ? knob.lit : Style.srgb(Style.ground, knob.lit, 0.25)
			}
		}
		Rectangle {
			x: 4
			y: 4
			width: 8
			height: 8
			radius: 4
			color: Style.plate2
			border { width: 1; color: Style.lo }
		}
		Rectangle {
			x: Math.round(7 + 2.2 * Math.cos(knob.angle))
			y: Math.round(7 - 2.2 * Math.sin(knob.angle))
			width: 2
			height: 2
			color: Style.ink
		}
	}
	// a dial: its pictogram on the plate, the knob, and the level on a small monitor; a click on it
	// is `does`
	component Dial: Item {
		id: dial
		property var pict: []
		property color pictColour: Style.dim
		property real value: 0
		property color lit: Style.accent
		property string does
		width: dialRow.implicitWidth
		height: bar.h
		Row {
			id: dialRow
			height: bar.h
			spacing: 3
			Pict { anchors.verticalCenter: parent.verticalCenter; rows: dial.pict; colour: dial.pictColour }
			Knob { anchors.verticalCenter: parent.verticalCenter; value: dial.value; lit: dial.lit }
			Well {
				pad: 5
				Readout { text: bar.pad(dial.value * 100, 3); lit: dial.lit; ghost: bar.ghostOf(dial.lit) }
			}
		}
		Hit { owner: bar; does: dial.does }
	}
	// an LED, 6 px round: on, its colour with a 1 px glint; off, its colour at 25 % over the ground;
	// `next` rings it in its colour (the setup the next boot brings)
	component Led: Item {
		id: led
		property color colour
		property bool on: false
		property bool next: false
		width: 6
		height: 6
		Rectangle {
			anchors.fill: parent
			radius: 3
			color: led.on ? led.colour : Style.srgb(Style.ground, led.colour, 0.25)
			border { width: led.next ? 1 : 0; color: led.colour }
		}
		Rectangle { visible: led.on; x: 1; y: 1; width: 1; height: 1; color: Style.ink }
	}
	// the battery's cells: a 23 x 10 outline with a 2 x 4 nub, 5 cells (3 x 6) in it, one lit per 20 %
	// of charge (the first from any charge at all)
	component Cells: Item {
		id: cells
		property real value: 0
		property color lit
		readonly property int on: value <= 0 ? 0 : Math.max(1, Math.round(value * 5))
		width: 25
		height: 10
		Rectangle {
			width: 23
			height: 10
			color: "transparent"
			border { width: 1; color: bar.ruleOf(cells.lit) }
		}
		Rectangle { x: 23; y: 3; width: 2; height: 4; color: bar.ruleOf(cells.lit) }
		Repeater {
			model: 5
			Rectangle {
				required property int index
				x: 2 + index * 4
				y: 2
				width: 3
				height: 6
				color: index < cells.on ? cells.lit : bar.ghostOf(cells.lit)
			}
		}
	}
	// a letter on a 5 x 7 dot matrix, 2 px a dot (10 x 14): its dots lit, the others as 1 px ghosts
	component Matrix: Item {
		id: matrix
		property string letter
		property color lit
		property color ghost
		readonly property var rows: bar.letters[letter] ?? []
		width: 10
		height: 14
		Repeater {
			model: 35
			Rectangle {
				required property int index
				readonly property bool on: (matrix.rows[Math.floor(index / 5)] ?? "").charAt(index % 5) === "#"
				x: (index % 5) * 2
				y: Math.floor(index / 5) * 2
				width: on ? 2 : 1
				height: on ? 2 : 1
				color: on ? matrix.lit : matrix.ghost
			}
		}
	}

	// right click on the bare bar: the bar's menu
	Hit { owner: bar; does: "bar" }
	// the plate's bevel, over the whole bar (drawn here; it takes no mouse)
	Bevel {}

	// 1. left: the desk unit, the window keys. The bar's left edge is the bevel's 2 px
	Row {
		id: left
		x: 2
		height: bar.h

		// the desk: DESK and its monitor, the 5 x 5 map (cells 5 x 2 px, 1 px apart: the desk in force
		// lit, the ones with windows at the rule's level) and the desk's number; out of the grid, the
		// desk's name. A click opens the grid
		Seg {
			does: "map"
			padR: 0
			gap: 2
			Lamp { text: "DESK" }
			Well {
				pad: 6
				gap: 6
				Item {
					visible: bar.desk.inGrid
					width: 29
					height: bar.h
					Grid {
						anchors.verticalCenter: parent.verticalCenter
						columns: 5
						spacing: 1
						Repeater {
							model: 25
							Rectangle {
								required property int index
								width: 5
								height: 2
								color: index + 1 === bar.desk.deskNum ? Style.accent
									: (bar.desk.desks[String(index + 1)] ?? 0) > 0 ? bar.ruleOf(Style.accent) : bar.ghostOf(Style.accent)
							}
						}
					}
				}
				Readout {
					visible: bar.desk.inGrid
					text: String(bar.desk.deskNum).padStart(2, "0")
					lit: Style.accent
					ghost: bar.ghostOf(Style.accent)
				}
				Tele {
					visible: !bar.desk.inGrid
					height: bar.h
					text: bar.desk.deskName.toUpperCase()
					color: Style.accent
				}
			}
		}
		// windows hidden in the scratchpad and on other screens, on the plate (only while there are any)
		Seg {
			padR: 0
			visible: bar.desk.scratch > 0 || bar.desk.elsewhere > 0
			Tele { visible: bar.desk.scratch > 0; height: bar.h; text: "MIN " + bar.desk.scratch }
			Tele { visible: bar.desk.elsewhere > 0; height: bar.h; text: "OUT " + bar.desk.elsewhere }
		}
		Groove {}
		Seg {
			padL: 0
			Kanji { text: "窓" }
		}

		// 2. the window keys. Per app: an icon box (the app's icon, else its code), then one raised
		// key per window. On a desktop switch the strip folds to nothing in six 40 ms steps and
		// unfolds in six more (desk.reveal, quantized to 8 px); the labels swap while it is shut.
		Item {
			id: strip
			height: bar.h
			// the room up to the clock; the strip takes what its cells need of it
			readonly property real room: Math.max(0, bar.clockLeft - left.x - x - 8)
			// entries: { group } for an app's icon box, { task, place } for a window, in strip order
			readonly property var entries: {
				const out = [];
				let n = 0;
				for (const g of bar.desk.groups) {
					out.push({ group: g });
					for (const t of g.tasks)
						out.push({ task: t, place: ++n });
				}
				return out;
			}
			readonly property int count: entries.filter(e => e.task).length
			// a window's label takes its share of the room, at least 64 px
			readonly property int labelMax: Math.max(64, Math.floor(room / Math.max(1, count)) - 40)
			readonly property real full: Math.min(cells.implicitWidth, room)
			readonly property real frac: Style.steps(bar.desk.reveal, 6)
			width: frac >= 1 ? full : Math.min(full, Math.round(full * frac / 8) * 8)
			clip: true

			Row {
				id: cells
				height: bar.h
				Repeater {
					model: strip.entries
					Item {
						id: cell
						required property var modelData
						readonly property var task: modelData.task ?? null
						readonly property var group: modelData.group ?? null
						readonly property bool focused: task !== null && task.focused
						readonly property bool min: task !== null && task.min
						readonly property bool urgent: task !== null && task.urgent
						readonly property var term: task ? bar.desk.termTitle(task) : null
						readonly property string icon: group ? bar.desk.appIcon(group.app) : ""
						// the focus chip: the key's lamp strip grows from the left in 8 px steps (quarters of it)
						readonly property real chipq: Style.steps(bar.desk.chip, 4)
						readonly property bool inked: focused && chipq >= 0.5
						height: bar.h
						// an icon box and 4 px after it; a window's button and 4 px after it
						width: task === null ? Style.cellH + 4 : box.width + 4

						// an app's icon box (kit .ico, 16 x 16, plate2, one glyph): its icon, else its code's first letter
						Rectangle {
							visible: cell.task === null
							x: 0
							y: Math.floor((bar.h - Style.cellH) / 2)
							width: Style.cellH
							height: Style.cellH
							color: Style.plate2
							IconImage {
								anchors.centerIn: parent
								implicitSize: 14
								source: cell.icon
								visible: cell.icon !== ""
							}
							Tele {
								anchors.fill: parent
								horizontalAlignment: Text.AlignHCenter
								visible: cell.icon === ""
								text: bar.desk.appCode(cell.group ? cell.group.app : "").charAt(0)
								color: Style.ink
							}
						}
						Hit { owner: bar; does: cell.task ? "task" : "group"; task: cell.task; group: cell.group }

						// a window: a key at y 2, 20 px tall, its content 8 px in. Focused, it is pressed: the bevel
						// sunk, the content 1 px down and right, a ▶, and a 2 px lamp strip in the accent along
						// the inside foot, grown in by the chip. Minimized: flat, its label in brackets, dim.
						// Urgent: the strip and label in alert, a "!" blinking while it lasts
						Item {
							id: box
							visible: cell.task !== null
							x: 0
							y: 2
							height: 20
							width: contentRow.implicitWidth + 16
							readonly property real inW: width - 4
							Rectangle { anchors.fill: parent; color: Style.plate2; visible: !cell.min }
							Bevel { sunken: cell.focused; visible: Style.bevel && !cell.min }
							Rectangle {
								x: 2
								y: 16
								height: 2
								width: cell.urgent ? box.inW : !cell.focused ? 0 : cell.chipq >= 1 ? box.inW
									: Math.min(box.inW, Math.round(box.inW * cell.chipq / 8) * 8)
								color: cell.urgent ? Style.alert : Style.accent
							}
							Row {
								id: contentRow
								x: cell.focused ? 9 : 8
								y: cell.focused ? 1 : 0
								height: parent.height
								spacing: 6
								Text {
									visible: cell.focused
									height: parent.height
									verticalAlignment: Text.AlignVCenter
									text: "▶"
									color: Style.accent
									font { family: Style.glyphs; pixelSize: 12 }
								}
								// a terminal: its program's glyph in caution
								Text {
									visible: cell.term !== null
									height: parent.height
									verticalAlignment: Text.AlignVCenter
									text: cell.term ? cell.term.glyph : ""
									color: Style.caution
									font { family: Style.glyphs; pixelSize: 12 }
								}
								Text {
									id: label
									height: parent.height
									width: Math.min(implicitWidth, strip.labelMax)
									elide: Text.ElideRight
									verticalAlignment: Text.AlignVCenter
									text: {
										const t = cell.term ? cell.term.label : cell.task ? cell.task.title : "";
										return cell.min ? "(" + t + ")" : t;
									}
									color: cell.urgent ? Style.alert
										: cell.min ? Style.dim
										: cell.focused ? Style.ink : Style.subtle
									font { family: Style.font; pixelSize: 16 }
								}
								Text {
									visible: cell.urgent
									height: parent.height
									verticalAlignment: Text.AlignVCenter
									text: "!"
									color: Style.alert
									opacity: blink.on ? 1 : 0
									font { family: Style.font; pixelSize: 16 }
								}
							}
						}
					}
				}
			}
		}
	}

	// 3. centre: one segmented display, centred on the screen: the weekday's annunciators (日 to 土,
	// today's lit, the others faint as unlit legends), the day on digits and the month on the dot
	// matrix, then the time on big digits, the three parted by 1 px rules. clockLeft is where the
	// window keys must stop
	readonly property real clockLeft: bug.x
	SystemClock {
		id: clock
		precision: SystemClock.Minutes
	}
	component Rule: Rectangle {
		anchors.verticalCenter: parent.verticalCenter
		width: 1
		height: 12
		color: bar.ruleOf(Style.accent)
	}
	Item {
		id: bug
		anchors.horizontalCenter: parent.horizontalCenter
		width: face.width
		height: bar.h
		Well {
			id: face
			pad: 8
			gap: 7
			Row {
				height: bar.h
				spacing: 2
				Repeater {
					model: bar.weekdays
					Text {
						required property string modelData
						required property int index
						height: bar.h
						verticalAlignment: Text.AlignVCenter
						text: modelData
						color: clock.date.getDay() === index ? Style.accent : Style.srgb(Style.ground, Style.accent, 0.22)
						font { family: Style.cjk; pixelSize: 11; weight: Font.Bold }
					}
				}
			}
			Rule {}
			Row {
				height: bar.h
				spacing: 5
				Readout { text: bar.pad(clock.date.getDate(), 2); lit: Style.accent; ghost: bar.ghostOf(Style.accent) }
				Row {
					anchors.verticalCenter: parent.verticalCenter
					spacing: 2
					Repeater {
						model: bar.months[clock.date.getMonth()].split("")
						Matrix {
							required property string modelData
							letter: modelData
							lit: Style.accent
							ghost: bar.ghostOf(Style.accent)
						}
					}
				}
			}
			Rule {}
			Readout {
				big: true
				text: Qt.formatDateTime(clock.date, "HH:mm")
				lit: Style.accent
				ghost: bar.ghostOf(Style.accent)
			}
		}
		Hit { owner: bar; does: "clock" }
	}

	// 4. right, 6 px in from the right edge (the bevel and 4 px), zones parted by grooves: REC, the
	// knobs, the machine units, the mode LEDs, then the themes key, the tray and the battery. One blink for the REC lamp and the urgent "!":
	// a stepped timer, running only while something records or is urgent
	QtObject {
		id: blink
		property bool on: true
	}
	Timer {
		interval: Style.beat
		repeat: true
		running: Recorder.state === "rec" || bar.desk.tasks.some(t => t.urgent)
		onRunningChanged: if (!running) blink.on = true
		onTriggered: blink.on = !blink.on
	}
	Row {
		anchors.right: parent.right
		anchors.rightMargin: 6
		height: bar.h
		// REC: a lamp, always there (a click starts and stops, specs/bar-groups.md). Recording, it
		// blinks between lit and alarm, and a monitor beside it counts the time; the tier follows.
		// Encoding, the lamp is lit and the tier says "…"
		Seg {
			does: "rec"
			padL: 0
			padR: 0
			gap: 4
			Lamp {
				text: "REC"
				tone: Style.alert
				glow: Recorder.state === "rec" ? (blink.on ? 2 : 1) : Recorder.state === "enc" ? 1 : 0
			}
			Well {
				visible: Recorder.state === "rec"
				pad: 6
				Readout {
					text: Math.floor(Recorder.seconds / 60) + ":" + String(Recorder.seconds % 60).padStart(2, "0")
					lit: Style.alert
					ghost: bar.ghostOf(Style.alert)
				}
			}
			Tele {
				visible: Recorder.state !== "idle"
				height: bar.h
				color: Style.alert
				text: (Recorder.state === "rec" ? Recorder.tierShort : "… " + Recorder.tierShort).toUpperCase()
			}
		}
		Groove {}
		// the knobs: volume (the speaker) and brightness (the sun, only with a backlight), each its own
		// click area with its own wheel. Muted: the speaker crossed, in caution, the level dim
		Row {
			height: bar.h
			spacing: 10
			Dial {
				does: "volume"
				pict: Volume.muted ? bar.picts.mute : bar.picts.speaker
				pictColour: Volume.muted ? Style.caution : Style.dim
				value: Volume.value
				lit: Volume.muted ? Style.dim : Style.accent
			}
			Dial {
				visible: Brightness.present
				does: "brightness"
				pict: bar.picts.sun
				value: Brightness.percent / 100
			}
		}
		Groove {}
		// machine: CPU and GPU (a Scope of the last 12 minute readings, a Thermo), RAM (a Tank, GB in use). One click
		// area, the power one (StatsPanel has the rest). Read with the clock, so a share is the minute's
		// average (every second while StatsPanel shows)
		Item {
			id: machine
			readonly property real cpu: Stats.load
			readonly property real mem: Stats.memTotal > 0 ? Stats.memUsed / Stats.memTotal : -1
			readonly property real gpu: Stats.gpuNow >= 0 ? Stats.gpuNow / 100 : -1
			visible: cpu >= 0 || mem >= 0 || gpu >= 0
			width: units.implicitWidth
			height: bar.h
			Row {
				id: units
				height: bar.h
				spacing: 10
				Unit {
					id: cpuUnit
					label: "CPU"
					value: machine.cpu
					celsius: Stats.temp
					reading: bar.pad(machine.cpu * 100, 3)
					Scope { history: Stats.history.length ? Stats.history : [machine.cpu]; lit: cpuUnit.lit; ghost: cpuUnit.ghost; rule: cpuUnit.rule }
				}
				Unit {
					id: ramUnit
					label: "RAM"
					value: machine.mem
					reading: bar.tenths(Stats.memUsed, 3)
					sign: "G"
					Tank { value: machine.mem; lit: ramUnit.lit; rule: ramUnit.rule }
				}
				Unit {
					id: gpuUnit
					label: "GPU"
					value: machine.gpu
					celsius: Stats.gpuTempNow
					reading: bar.pad(machine.gpu * 100, 3)
					Scope { history: Stats.gpuHistory.length ? Stats.gpuHistory : [machine.gpu]; lit: gpuUnit.lit; ghost: gpuUnit.ghost; rule: gpuUnit.rule }
				}
			}
			Hit { owner: bar; does: "power" }
		}
		Groove {}
		// the modes, each a pictogram and three LEDs, low, mid, high from left to right in Style.levels:
		// the power profile (the gauge: eco, balanced, performance) and, with a graphics switch, the
		// setup (the chip: iGPU only, hybrid, dGPU). The one in force lit; the setup the next boot
		// brings ringed. One click area, the power one
		Item {
			width: modes.implicitWidth
			height: bar.h
			Row {
				id: modes
				height: bar.h
				spacing: 10
				Row {
					height: bar.h
					spacing: 4
					Pict { anchors.verticalCenter: parent.verticalCenter; rows: bar.picts.gauge }
					Repeater {
						model: Stats.canPerf ? 3 : 2
						Led {
							required property int index
							anchors.verticalCenter: parent.verticalCenter
							colour: Style.levels[index]
							on: Stats.profile === index
						}
					}
				}
				Row {
					visible: Gfx.present
					height: bar.h
					spacing: 4
					Pict { anchors.verticalCenter: parent.verticalCenter; rows: bar.picts.chip }
					Repeater {
						model: Gfx.modes
						Led {
							required property var modelData
							required property int index
							anchors.verticalCenter: parent.verticalCenter
							colour: Style.levels[index]
							on: Gfx.now === modelData.id
							next: Gfx.pending && Gfx.next === modelData.id
						}
					}
				}
			}
			Hit { owner: bar; does: "power" }
		}
		// the seam before the themes key
		Groove {}
		// the themes key: a 20 x 20 raised plate2 with the palette pictogram; hovered, the palette turns
		// accent; pressed (sunk, accent fill) while the theme panel is shown
		Item {
			id: themesBtn
			readonly property bool open: Themes.shown
			width: 20
			height: bar.h
			Item {
				x: 0
				y: 2
				width: 20
				height: 20
				Rectangle { anchors.fill: parent; color: themesBtn.open ? Style.accent : Style.plate2 }
				Bevel { sunken: themesBtn.open }
				Pict {
					anchors.centerIn: parent
					rows: bar.picts.palette
					colour: themesBtn.open ? Style.accentText : themesHit.hovered ? Style.accent : Style.ink
				}
			}
			Hit { id: themesHit; owner: bar; does: "themes" }
		}
		// the tray (only with items): 4 px after the button, one well (2 px pad inside its bevel) holding
		// each item as a 16 x 16 plate2 box with its icon (14 px), 4 px apart; a click is its Hit
		Seg {
			padL: 4
			padR: 0
			visible: trayRep.count > 0
			Well {
				pad: 4
				gap: 4
				Repeater {
					id: trayRep
					model: SystemTray.items
					Item {
						id: slot
						required property SystemTrayItem modelData
						width: Style.cellH
						height: bar.h
						Rectangle {
							anchors.centerIn: parent
							width: Style.cellH
							height: Style.cellH
							color: Style.plate2
							IconImage {
								anchors.centerIn: parent
								implicitSize: 14
								source: slot.modelData.icon
							}
						}
						Hit { owner: bar; does: "tray"; item: slot.modelData }
					}
				}
			}
		}
		// the battery, rightmost: a monitor with the cells, the charge on digits, then the bolt while
		// charging, or the time it lasts on battery. Low: in alert. A click is the power one
		Seg {
			visible: Battery.present
			does: "power"
			padR: 0
			Well {
				id: batWell
				readonly property color lit: bar.batLow ? Style.alert : Style.accent
				pad: 6
				gap: 5
				Cells { anchors.verticalCenter: parent.verticalCenter; value: Battery.percent / 100; lit: batWell.lit }
				Readout { text: bar.pad(Battery.percent, 3); lit: batWell.lit; ghost: bar.ghostOf(batWell.lit) }
				Pict { visible: Battery.charging; anchors.verticalCenter: parent.verticalCenter; rows: bar.picts.bolt; colour: batWell.lit }
				Readout {
					visible: !Battery.charging && Battery.left !== ""
					text: Battery.left
					lit: batWell.lit
					ghost: bar.ghostOf(batWell.lit)
				}
			}
		}
	}
}
