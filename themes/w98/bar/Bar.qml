// Bar: w-98's bar (kit l.80-102; specs/w98.md "Bar"). Left: the desk map and number, then per app
// its icon box and a raised task button per window (the focused one sunk, reverse video, its fill
// drawn in by the focus chip; minimized in brackets; urgent underlined with a blinking "!"). Centre:
// the time and date. Right: REC, volume and battery pip gauges, the tray. What each click does is
// shared/Hit.qml's; this file only draws.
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
	screen: modelData
	anchors { top: true; left: true; right: true }
	implicitHeight: Style.barHeight
	color: Style.ground
	readonly property int h: height - 1

	// the bar's text parts: DotGothic16 body, Share Tech Mono labels, Barlow Condensed numbers
	component Tele: Text {
		color: Style.dim
		font { family: Style.mono; pixelSize: 12; letterSpacing: 0.24 }
		verticalAlignment: Text.AlignVCenter
	}
	component Telop: Text {
		color: Style.ink
		font { family: Style.telop; weight: Font.Bold; pixelSize: 20; letterSpacing: 1.2 }
		verticalAlignment: Text.AlignVCenter
	}
	// a 2 px divider: 1 px steel dark, 1 px steel light (kit l.83)
	component Div: Item {
		width: 2
		height: bar.h - 8
		y: 4
		Rectangle { width: 1; height: parent.height; color: Style.lo }
		Rectangle { x: 1; width: 1; height: parent.height; color: Style.plate2 }
	}
	// ten 3 x 10 px pips (kit l.98-99): on ones in ink, low ones in alert
	component Pips: Item {
		property real value: 0
		property bool low: false
		width: pips.implicitWidth
		height: bar.h
		Row {
			id: pips
			anchors.verticalCenter: parent.verticalCenter
			spacing: 1
			Repeater {
				model: 10
				Rectangle {
					required property int index
					width: 3
					height: 10
					color: index < Math.round(pips.parent.value * 10)
						? (pips.parent.low ? Style.alert : Style.ink) : Style.faint
				}
			}
		}
	}
	// a segment of the bar: padding 0 8 px, a gap of 8 px between its parts (kit l.82); a click on
	// it is `does`, through a Loader so an empty `does` lays no Hit
	component Seg: Item {
		id: seg
		default property alias content: inner.data
		property string does: ""
		property int gap: 8
		width: inner.implicitWidth + 16
		height: bar.h
		Row {
			id: inner
			x: 8
			height: parent.height
			spacing: seg.gap
		}
		Loader {
			anchors.fill: parent
			active: seg.does !== ""
			sourceComponent: Hit { owner: bar; does: seg.does }
		}
	}

	// right click on the bare bar: the bar's menu
	Hit { owner: bar; does: "bar" }
	Rectangle { y: bar.h; width: parent.width; height: 1; color: Style.hair }

	// 1. left: the desk block and its map, the divider, the task strip
	Row {
		id: left
		height: bar.h

		// the desk: the 5 x 5 map (cells 5 x 3 px, 1 px gaps, kit l.85-87), the desk label, the
		// scratchpad and other-screen counts; a click opens the grid
		Seg {
			does: "map"
			Item {
				width: 29
				height: bar.h
				visible: bar.desk.inGrid
				Grid {
					anchors.verticalCenter: parent.verticalCenter
					columns: 5
					spacing: 1
					Repeater {
						model: 25
						Rectangle {
							required property int index
							width: 5
							height: 3
							color: index + 1 === bar.desk.deskNum ? Style.accent
								: (bar.desk.desks[String(index + 1)] ?? 0) > 0 ? Style.dim : Style.faint
						}
					}
				}
			}
			Tele {
				visible: !bar.desk.inGrid
				height: bar.h
				text: bar.desk.deskName
				color: Style.ink
			}
			Tele {
				visible: bar.desk.inGrid
				height: bar.h
				text: "[" + String(bar.desk.deskNum).padStart(2, "0") + "]"
				color: Style.ink
			}
			Tele { visible: bar.desk.scratch > 0; height: bar.h; text: "◇ " + bar.desk.scratch }
			Tele { visible: bar.desk.elsewhere > 0; height: bar.h; text: "out " + bar.desk.elsewhere }
		}
		Div {}

		// 2. the task strip. Per app: an icon box (the app's icon, else its code), then one raised
		// button per window. On a desktop switch the strip folds to nothing in six 40 ms steps and
		// unfolds in six more (desk.reveal, quantized to 8 px); the labels swap while it is shut.
		Item {
			id: strip
			height: bar.h
			// the room up to the clock; the strip takes what its cells need of it
			readonly property real room: Math.max(0, bar.width / 2 - bar.clockWidth / 2 - x - 8)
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
						// the focus chip: its fill grows from the left in 8 px steps (quarters of it)
						readonly property real chipq: Style.steps(bar.desk.chip, 4)
						readonly property bool inked: focused && chipq >= 0.5
						height: bar.h
						width: task === null ? 24 : box.width + 4

						// an app's icon box (kit .ico, 16 x 16, plate2): its icon, else its code
						Rectangle {
							visible: cell.task === null
							x: 4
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
								text: bar.desk.appCode(cell.group ? cell.group.app : "")
								color: Style.ink
							}
						}
						Hit { owner: bar; does: cell.task ? "task" : "group"; task: cell.task; group: cell.group }

						// a window: a raised button, 18 px tall with 2 px margins (kit .task, l.88)
						Item {
							id: box
							visible: cell.task !== null
							x: 2
							y: 3
							height: 18
							width: contentRow.implicitWidth + 16
							// the focus mark: reverse video, grown from the left by the chip
							Rectangle {
								x: 0
								y: 0
								height: parent.height
								width: !cell.focused ? 0 : cell.chipq >= 1 ? parent.width
									: Math.min(parent.width, Math.round(parent.width * cell.chipq / 8) * 8)
								color: Style.accent
							}
							Row {
								id: contentRow
								x: 8
								height: parent.height
								spacing: 6
								// the focus marker (kit .task.f::before, 12 px)
								Text {
									visible: cell.focused
									height: parent.height
									verticalAlignment: Text.AlignVCenter
									text: "▶"
									color: cell.inked ? Style.accentText : Style.ink
									font { family: Style.glyphs; pixelSize: 12 }
								}
								// a terminal: its program's glyph in caution (on the mark: on-accent)
								Text {
									visible: cell.term !== null
									height: parent.height
									verticalAlignment: Text.AlignVCenter
									text: cell.term ? cell.term.glyph : ""
									color: cell.inked ? Style.accentText : Style.caution
									font { family: Style.glyphs; pixelSize: 12 }
								}
								// the window's number and label; minimized: label in brackets, dimmed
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
										: cell.inked ? Style.accentText : Style.ink
									font { family: Style.font; pixelSize: 16 }
								}
								// urgent: a blinking "!" while the urgent window lasts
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
							// urgent: a 2 px alert underline inside the button
							Rectangle {
								visible: cell.urgent
								x: 0
								y: parent.height - 2
								width: parent.width
								height: 2
								color: Style.alert
							}
						}
					}
				}
			}
		}
	}

	// 3. centre: the time (Barlow 700 20 px) and the date in mono, centred on the screen (kit l.96-97)
	readonly property int clockWidth: bug.width
	SystemClock {
		id: clock
		precision: SystemClock.Minutes
	}
	Item {
		id: bug
		anchors.horizontalCenter: parent.horizontalCenter
		width: bugRow.implicitWidth
		height: bar.h
		Row {
			id: bugRow
			height: bar.h
			spacing: 8
			Telop { height: bar.h; text: Qt.formatDateTime(clock.date, "HH:mm") }
			Tele { height: bar.h; text: Qt.formatDateTime(clock.date, "ddd dd MMM yyyy").toUpperCase() }
		}
		Hit { owner: bar; does: "clock" }
	}

	// 4. right: REC, volume, battery, the tray (kit l.101-102). One blink for the REC dot and the
	// urgent "!": a stepped timer, running only while something records or is urgent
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
		height: bar.h
		Div {}
		Seg {
			does: "rec"
			Tele {
				visible: Recorder.state !== "idle"
				height: bar.h
				text: "●"
				color: Style.alert
				opacity: Recorder.state === "rec" && !blink.on ? 0 : 1
			}
			Tele {
				height: bar.h
				color: Recorder.state === "idle" ? Style.dim : Style.alert
				// the kit's REC (l.44: alert, caps); idle it names the tier, dim
				text: (Recorder.state === "rec"
					? Math.floor(Recorder.seconds / 60) + ":" + String(Recorder.seconds % 60).padStart(2, "0") + " " + Recorder.tierShort
					: Recorder.state === "enc" ? "… " + Recorder.tierShort : "rec " + Recorder.tierShort).toUpperCase()
			}
		}
		Seg {
			does: "volume"
			Tele { height: bar.h; text: Volume.muted ? "MUTE" : "VOL" }
			Pips { value: Volume.muted ? 0 : Volume.value }
		}
		Seg {
			Tele {
				height: bar.h
				text: (Battery.charging ? "CHG " : "BAT ") + Battery.percent
				color: Battery.percent <= 15 && !Battery.charging ? Style.alert : Style.dim
			}
			Pips { value: Battery.percent / 100; low: Battery.percent <= 15 && !Battery.charging }
		}
		// the themes button (kit .thb: 16 x 16, 調 in DotGothic16 16 px): plate2 at rest, a 1 px steel
		// bevel on hover, accent while the theme panel is shown. Its click is Hit "themes" (below)
		Item {
			id: themesBtn
			readonly property bool open: Themes.shown
			width: Style.cellH + 16
			height: bar.h
			Rectangle {
				x: 8
				y: Math.floor((bar.h - Style.cellH) / 2)
				width: Style.cellH
				height: Style.cellH
				color: themesBtn.open ? Style.accent : Style.plate2
				Rectangle { visible: themesHit.hovered; width: parent.width; height: 1; color: Style.hi }
				Rectangle { visible: themesHit.hovered; width: 1; height: parent.height; color: Style.hi }
				Rectangle { visible: themesHit.hovered; y: parent.height - 1; width: parent.width; height: 1; color: Style.lo }
				Rectangle { visible: themesHit.hovered; x: parent.width - 1; width: 1; height: parent.height; color: Style.lo }
				Text {
					anchors.fill: parent
					horizontalAlignment: Text.AlignHCenter
					verticalAlignment: Text.AlignVCenter
					text: "調"
					color: themesBtn.open ? Style.accentText : Style.ink
					font { family: Style.font; pixelSize: 16 }
				}
			}
			Hit { id: themesHit; owner: bar; does: "themes" }
		}
		// the tray: each item a 16 x 16 plate2 box with its icon, a click is its Hit (kit l.102)
		Seg {
			gap: 4
			Repeater {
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
}
