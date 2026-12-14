// Bar: NVH × Sportsbrut's scoreboard (kit scene 1, l.620-644; specs/nvh.md "Bar"). Left: the desk
// block (12 px slant), ON AIR while recording, the 5×5 map, then a cell per window by app (the app's
// code, then its windows), the focused one under a paper slab with an 8 px 45° cut that slams across
// in four held poses. Centre: date, clock, week. Right: REC (a click records), then the sound group
// (volume, brightness), the power group (profile, battery, graphics mode), each one ruled cell with its
// own clicks (specs/bar-groups.md), the kit cell, the tray.
// What each click does is shared/Hit.qml's; this file only draws.
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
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
	color: ground

	// 1. the bar's own colours: live fills it with the signal (kit l.975-979)
	readonly property bool live: Style.live
	readonly property color ground: live ? Style.sig : Style.g0
	readonly property color ink: live ? Style.sigText : Style.fg
	readonly property color rule: live ? Hue.alpha(Style.sigText, 0.35) : Style.line
	readonly property color label: live ? Hue.alpha(Style.sigText, 0.75) : Style.dim
	readonly property int h: height - 1

	component Mono: Text {
		color: bar.label
		font { family: Style.mono; pixelSize: 9; letterSpacing: 0.6; capitalization: Font.AllUppercase }
		verticalAlignment: Text.AlignVCenter
	}
	component Cond: Text {
		color: bar.ink
		font { family: Style.arch; variableAxes: Style.cond; weight: 900; pixelSize: 17; letterSpacing: 0.34; capitalization: Font.AllUppercase }
		verticalAlignment: Text.AlignVCenter
	}
	component Wide: Text {
		color: bar.ink
		font { family: Style.arch; variableAxes: Style.wide; weight: 900; italic: true; pixelSize: 18; letterSpacing: -0.18; capitalization: Font.AllUppercase }
		verticalAlignment: Text.AlignVCenter
	}
	// a label as a 1 px outline, nothing inside: an asleep thing (kit l.631, .ol l.584)
	component Outline: Item {
		id: ol
		property alias text: metrics.text
		property alias font: metrics.font
		property real maxWidth: 1e6
		property color stroke: bar.ink
		width: Math.ceil(metrics.advanceWidth)
		TextMetrics {
			id: metrics
			elide: Text.ElideRight
			elideWidth: ol.maxWidth
		}
		Shape {
			anchors.fill: parent
			preferredRendererType: Shape.CurveRenderer
			ShapePath {
				strokeColor: ol.stroke
				strokeWidth: 1
				fillColor: "transparent"
				PathText {
					x: 0
					y: (ol.height - metrics.height) / 2
					font: metrics.font
					text: metrics.elidedText
				}
			}
		}
	}
	// every part has a 1 px rule on its right (kit l.621)
	component Rule: Rectangle {
		anchors { right: parent.right; top: parent.top }
		width: 1
		height: bar.h
		color: bar.rule
	}
	// a part: padded content, its rule, and what a click does
	component Part: Item {
		id: part
		default property alias content: inner.data
		property int padL: 10
		property int padR: 10
		property bool ruled: true
		property string does: ""
		property alias fill: back.color
		width: inner.implicitWidth + padL + padR
		height: bar.h
		Rectangle { id: back; anchors.fill: parent; color: "transparent" }
		Row {
			id: inner
			x: part.padL
			height: parent.height
			spacing: 6
		}
		Rule { visible: part.ruled }
		Loader {
			anchors.fill: parent
			active: part.does !== ""
			sourceComponent: Hit { owner: bar; does: part.does }
		}
	}
	// ten 3 × 10 px pips (kit l.643): on ones in fg, low ones in the signal
	component Pips: Row {
		property real value: 0
		property bool low: false
		anchors.verticalCenter: parent.verticalCenter
		spacing: 1
		Repeater {
			model: 10
			Rectangle {
				required property int index
				width: 3
				height: 10
				color: index < Math.round(parent.value * 10) ? (parent.low ? Style.sig : bar.live ? Style.sigText : Style.fg) : bar.live ? Hue.alpha(Style.sigText, 0.3) : Style.faint
			}
		}
	}

	// right click on the bare bar: the bar's menu
	Hit { owner: bar; does: "bar" }
	Rectangle { y: bar.h; width: parent.width; height: 1; color: bar.live ? Style.sig : Style.line }

	// 2. left: desk block, ON AIR, map and counts, the task strip
	Row {
		id: left
		height: bar.h

		// the desk block: paper, ink, the 12 px slant (kit l.622-624); a click opens the grid
		Item {
			id: deskBlock
			width: deskRow.implicitWidth + 8 + 18
			height: bar.h
			Shape {
				anchors.fill: parent
				preferredRendererType: Shape.CurveRenderer
				ShapePath {
					strokeWidth: 0
					strokeColor: "transparent"
					fillColor: Style.paper
					PathPolyline { path: [Qt.point(0, 0), Qt.point(deskBlock.width, 0), Qt.point(deskBlock.width - 12, bar.h), Qt.point(0, bar.h)] }
				}
			}
			Row {
				id: deskRow
				x: 8
				height: parent.height
				spacing: 6
				Mono { height: parent.height; text: "desk"; color: Style.ink; font.letterSpacing: 0.72 }
				Wide {
					height: parent.height
					font.pixelSize: 19
					color: Style.ink
					text: bar.desk.inGrid ? String(bar.desk.deskNum).padStart(2, "0") : bar.desk.deskName
				}
			}
			Hit { owner: bar; does: "map" }
		}
		// ON AIR: live only (kit l.642, l.974)
		Part {
			visible: bar.live
			padL: 12
			padR: 12
			fill: Style.paperFixed
			Text {
				height: bar.h
				verticalAlignment: Text.AlignVCenter
				text: "● ON AIR"
				color: Style.inkFixed
				font { family: Style.arch; variableAxes: Style.cond; weight: 900; pixelSize: 15; letterSpacing: 1.2 }
			}
		}
		// the map: 25 cells 4 × 3 px, the current one paper, used ones dim (kit l.625-626); then the
		// scratchpad's and the other screens' window counts when there are any
		Part {
			padL: 4
			padR: 10
			does: "map"
			Grid {
				visible: bar.desk.inGrid
				anchors.verticalCenter: parent.verticalCenter
				columns: 5
				spacing: 1
				Repeater {
					model: 25
					Rectangle {
						required property int index
						width: 4
						height: 3
						color: index + 1 === bar.desk.deskNum ? Style.paper
							: (bar.desk.desks[String(index + 1)] ?? 0) > 0 ? bar.label : bar.live ? Hue.alpha(Style.sigText, 0.3) : Style.faint
					}
				}
			}
			Mono { height: bar.h; visible: bar.desk.scratch > 0; text: "scr" }
			Cond { height: bar.h; visible: bar.desk.scratch > 0; text: bar.desk.scratch }
			Mono { height: bar.h; visible: bar.desk.elsewhere > 0; text: "out" }
			Cond { height: bar.h; visible: bar.desk.elsewhere > 0; text: bar.desk.elsewhere }
		}

		// 3. the task strip: per app its code ("GHO"), then a cell per window, numbered 01, 02, ...
		// (kit l.627-633). On a desktop switch it folds back and slides in again, eased.
		Item {
			id: strip
			readonly property real shown: bar.desk.folding ? bar.desk.reveal : Style.held(bar.desk.reveal)
			height: bar.h
			// the room up to the clock; the strip takes what its cells need of it
			readonly property real room: Math.max(0, bar.width / 2 - bar.clockWidth / 2 - x - 8)
			width: Math.min(cells.implicitWidth, room)
			clip: true
			// entries: [{ code, group }] and [{ task, place }] in strip order
			readonly property var entries: {
				const out = [];
				let n = 0;
				for (const g of bar.desk.groups) {
					out.push({ group: g, code: bar.desk.appCode(g.app) });
					for (const t of g.tasks)
						out.push({ task: t, place: ++n });
				}
				return out;
			}
			readonly property int count: entries.filter(e => e.task).length
			// a window's label may take its share of the room (after the codes), at least 60 px
			readonly property int labelMax: Math.max(60, Math.floor((room - (entries.length - count) * 40) / Math.max(1, count)) - 56)

			// the focus slab: it slides from the cell the focus came from to the focused one over the
			// four holds (kit l.2358-2363), the cell's text goes ink at hold 2
			function cellOf(id: int): Item {
				if (id < 0)
					return null;
				for (const c of cells.children)
					if (c.tid === id)
						return c;
				return null;
			}
			readonly property real slam: Style.held(bar.desk.chip)
			readonly property Item to: cellOf(bar.desk.focusId)
			readonly property Item from: cellOf(bar.desk.fromId) ?? to
			Item {
				id: slabBox
				x: cells.x
				height: bar.h
				visible: strip.to !== null && !strip.to.task.min
				readonly property real x0: strip.from ? strip.from.x : 0
				readonly property real w0: strip.from ? strip.from.width : 0
				readonly property real x1: strip.to ? strip.to.x : 0
				readonly property real w1: strip.to ? strip.to.width : 0
				Shape {
					id: slab
					x: slabBox.x0 + (slabBox.x1 - slabBox.x0) * strip.slam
					width: Math.max(8, slabBox.w0 + (slabBox.w1 - slabBox.w0) * strip.slam)
					height: bar.h
					preferredRendererType: Shape.CurveRenderer
					ShapePath {
						strokeWidth: 0
						strokeColor: "transparent"
						fillColor: Style.paper
						PathPolyline { path: [Qt.point(0, 0), Qt.point(slab.width - 8, 0), Qt.point(slab.width, 8), Qt.point(slab.width, bar.h), Qt.point(0, bar.h)] }
					}
				}
			}
			Row {
				id: cells
				x: -44 * (1 - strip.shown)
				opacity: strip.shown > 0 ? 1 : 0
				height: bar.h
				Repeater {
					model: strip.entries
					Item {
						id: cell
						required property var modelData
						readonly property var task: modelData.task ?? null
						readonly property int tid: task ? task.id : -1
						readonly property var term: task ? bar.desk.termTitle(task) : null
						// ink on the slab: the focused cell from hold 2, the one it left until then
						readonly property bool inked: task !== null && !task.min && !task.urgent
							&& ((tid === bar.desk.focusId && bar.desk.chip >= 0.25) || (tid === bar.desk.fromId && bar.desk.chip < 0.25))
						readonly property color tone: inked ? Style.ink : task && task.urgent ? (bar.live ? Style.paperFixed : Style.sigText) : bar.ink
						width: row.implicitWidth + (task ? 24 : 16)
						height: bar.h
						// urgent: the signal fill (in live, ink on paper), "!" blinking while it lasts
						Rectangle {
							anchors.fill: parent
							visible: cell.task !== null && cell.task.urgent
							color: bar.live ? Style.inkFixed : Style.sig
						}
						Row {
							id: row
							x: cell.task ? 12 : 8
							height: bar.h
							spacing: 6
							// the app's code (a click: its next window)
							Mono {
								visible: !cell.task
								height: bar.h
								text: cell.modelData.code ?? ""
							}
							Mono {
								visible: cell.task !== null
								height: bar.h - 3
								y: 3
								verticalAlignment: Text.AlignTop
								color: cell.inked ? Style.ink : cell.task && cell.task.urgent ? cell.tone : bar.label
								text: String(cell.modelData.place ?? 0).padStart(2, "0")
							}
							// a terminal: its program's glyph, then the folder; any other window: its title
							Text {
								visible: cell.term !== null
								height: bar.h
								verticalAlignment: Text.AlignVCenter
								text: cell.term ? cell.term.glyph : ""
								color: cell.tone
								font { family: "JetBrainsMonoNL Nerd Font"; pixelSize: 13 }
							}
							Cond {
								id: label
								visible: cell.task !== null && !cell.task.min
								height: bar.h
								width: Math.min(implicitWidth, strip.labelMax)
								elide: Text.ElideRight
								text: cell.term ? cell.term.label : cell.task ? cell.task.title : ""
								color: cell.tone
							}
							// asleep (minimized): the label as an outline (kit l.631)
							Outline {
								visible: cell.task !== null && cell.task.min
								height: bar.h
								text: label.text
								font: label.font
								maxWidth: strip.labelMax
							}
							Cond {
								id: bang
								visible: cell.task !== null && cell.task.urgent
								height: bar.h
								text: "!"
								color: cell.tone
								opacity: blink.level
							}
						}
						Rule {}
						Hit { owner: bar; does: cell.task ? "task" : "group"; task: cell.task; group: cell.modelData.group ?? null }
					}
				}
			}
		}
	}

	// 4. centre: date, the clock on paper, the week (kit l.634-636), centred on the screen
	readonly property int clockWidth: bug.width
	SystemClock {
		id: clock
		precision: SystemClock.Minutes
	}
	function isoWeek(d: date): int {
		const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
		const dn = t.getUTCDay() || 7;
		t.setUTCDate(t.getUTCDate() + 4 - dn);
		const y0 = new Date(Date.UTC(t.getUTCFullYear(), 0, 1));
		return Math.ceil(((t - y0) / 864e5 + 1) / 7);
	}
	Item {
		id: bug
		anchors.horizontalCenter: parent.horizontalCenter
		width: bugRow.implicitWidth
		height: bar.h
		Row {
			id: bugRow
			height: bar.h
			Rectangle { width: 1; height: bar.h; color: bar.rule }
			Part {
				Mono {
					height: bar.h
					font { pixelSize: 11; letterSpacing: 0.66 }
					color: bar.ink
					text: Qt.formatDateTime(clock.date, "ddd dd.MM")
				}
			}
			Part {
				padL: 14
				padR: 14
				fill: Style.paper
				ruled: false
				Wide {
					height: bar.h
					color: Style.ink
					text: Qt.formatDateTime(clock.date, "HH:mm")
				}
			}
			Part {
				Mono {
					height: bar.h
					font { pixelSize: 11; letterSpacing: 0.66 }
					color: bar.ink
					text: "wk" + String(bar.isoWeek(clock.date)).padStart(2, "0")
				}
			}
		}
		// over the three parts: the calendar
		Hit { owner: bar; does: "clock" }
	}

	// 5. right: REC, the sound group, the power group, the kit cell, the tray (kit l.638-644)
	// one pulse for everything that blinks: a smooth fade down and up over 1 s (the owner: all of NVH
	// eased; the kit's blink was on/off steps). It runs only while something records or is urgent.
	QtObject {
		id: blink
		property real level: 1          // 1: fully on, 0: at its faintest
	}
	SequentialAnimation {
		running: Recorder.state === "rec" || bar.desk.tasks.some(t => t.urgent)
		loops: Animation.Infinite
		onRunningChanged: if (!running) blink.level = 1
		NumberAnimation { target: blink; property: "level"; to: 0; duration: 500; easing.type: Easing.InOutSine }
		NumberAnimation { target: blink; property: "level"; to: 1; duration: 500; easing.type: Easing.InOutSine }
	}

	Row {
		anchors.right: parent.right
		height: bar.h
		Rectangle { width: 1; height: bar.h; color: bar.rule }
		// REC: always there, a click starts and stops (specs/bar-groups.md). Idle it is the bare word
		// with a ring; recording, the dot, the time and the tier
		Part {
			does: "rec"
			Mono {
				height: bar.h
				color: bar.live ? Style.sigText : Recorder.state === "idle" ? bar.label : Style.sig
				text: Recorder.state === "rec"
					? "● " + Math.floor(Recorder.seconds / 60) + ":" + String(Recorder.seconds % 60).padStart(2, "0") + " " + Recorder.tierShort
					: Recorder.state === "enc" ? "● … " + Recorder.tierShort : "○ rec"
				opacity: Recorder.state === "rec" ? 0.25 + 0.75 * blink.level : 1
			}
		}
		// the sound group: volume, then brightness (only while present), one ruled cell. Two click
		// areas side by side, each with its own wheel; the 16 px between them is the spacer (6 + 4 + 6)
		Part {
			padL: 14
			padR: 14
			Item {
				width: soundVol.implicitWidth
				height: bar.h
				Row {
					id: soundVol
					height: bar.h
					spacing: 6
					Mono { height: bar.h; text: Volume.muted ? "mute" : "vol" }
					Pips { value: Volume.muted ? 0 : Volume.value }
					Cond { height: bar.h; text: Math.round(Volume.value * 100); color: Volume.muted ? bar.label : bar.ink }
				}
				Hit { owner: bar; does: "volume" }
			}
			Item { width: 4; height: bar.h; visible: Brightness.present }
			Item {
				visible: Brightness.present
				width: soundBrt.implicitWidth
				height: bar.h
				Row {
					id: soundBrt
					height: bar.h
					spacing: 6
					Mono { height: bar.h; text: "brt" }
					Pips { value: Brightness.percent / 100 }
					Cond { height: bar.h; text: Brightness.percent }
				}
				Hit { owner: bar; does: "brightness" }
			}
		}
		// the power group: the profile's code, the battery, the graphics mode, one ruled cell and
		// one click area (StatsPanel, next profile, the power menu). The CPU's temperature and the
		// watts are not here: the power menu's readings and StatsPanel have them.
		// The graphics mode is the last cell: "igp" or "dgp"; while a switch waits for the reboot,
		// "igp›dgp" in the attention colour (the ink on the bar). Only on a machine with the MUX.
		Part {
			does: "power"
			padL: 14
			padR: 14
			Mono { height: bar.h; text: Stats.code; color: Stats.profile === 2 ? bar.ink : bar.label }
			Mono { height: bar.h; text: Battery.charging ? "chg" : "bat" }
			Pips { value: Battery.percent / 100; low: Battery.percent <= 15 && !Battery.charging }
			Cond { height: bar.h; text: Battery.percent }
			Mono { height: bar.h; visible: Battery.left !== ""; text: Battery.left }
			Mono {
				height: bar.h
				visible: Gfx.present
				text: Gfx.code + (Gfx.pending ? "›" + Gfx.nextCode : "")
				color: Gfx.pending ? bar.ink : bar.label
			}
		}
		// the KIT cell: opens the theme panel (decisions/004; kit section 08): a 1 px outline on
		// hover; while the panel is open, the paper slab with the 8 px 45° cut
		Item {
			id: kit
			readonly property bool open: Themes.shown
			width: kitRow.implicitWidth + 20
			height: bar.h
			Shape {
				anchors.fill: parent
				visible: kit.open
				preferredRendererType: Shape.CurveRenderer
				ShapePath {
					strokeWidth: -1
					fillColor: Style.paper
					PathPolyline {
						path: [Qt.point(0, 0), Qt.point(kit.width - 8, 0), Qt.point(kit.width, 8), Qt.point(kit.width, kit.height),
							Qt.point(0, kit.height), Qt.point(0, 0)]
					}
				}
			}
			Rectangle {
				anchors.fill: parent
				visible: kitHit.hovered && !kit.open
				color: "transparent"
				border { width: 1; color: bar.ink }
			}
			Row {
				id: kitRow
				x: 10
				height: bar.h
				spacing: 5
				Mono {
					height: bar.h
					topPadding: 3
					verticalAlignment: Text.AlignTop
					text: "k"
					color: kit.open ? Style.ink : bar.label
				}
				Cond { height: bar.h; text: "kit"; color: kit.open ? Style.ink : bar.ink }
			}
			Rule { visible: !kit.open }
			Hit { id: kitHit; owner: bar; does: "themes" }
		}
		// the tray: icons in grey, the kit's 14 px squares (kit l.644)
		Part {
			padL: 8
			padR: 8
			ruled: false
			Repeater {
				model: SystemTray.items
				Item {
					id: slot
					required property SystemTrayItem modelData
					width: 14
					height: bar.h
					IconImage {
						id: icon
						anchors.centerIn: parent
						implicitSize: 14
						source: slot.modelData.icon
						visible: false
					}
					MultiEffect {
						anchors.fill: icon
						source: icon
						saturation: -1
					}
					Hit { owner: bar; does: "tray"; item: slot.modelData; anchors.margins: -2 }
				}
			}
		}
	}
}
