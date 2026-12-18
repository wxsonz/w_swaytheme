// Bar: w-98's bar, rev 2 (specs/w98-bar.md): one steel plate with a 2 px raised bevel, readouts in sunk
// wells, a raised button per window (the focused one pressed, its accent chip grown in by the focus
// chip; minimized flat; urgent with a blinking "!" and an alert line), each group named by a kanji mark.
// Left: the desk map and number, the task strip. Centre: the time and date. Right: REC (a click records),
// the sound, machine (CPU and RAM) and power groups, each a sunken status panel, the themes button, the tray. What each click does is shared/Hit.qml's; this file only draws.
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
	// the battery is low: 15 % or less and not charging (its kanji, pips and the alert)
	readonly property bool batLow: Battery.percent <= 15 && !Battery.charging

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
	// a group's kanji mark (the kit's plate titles): DotGothic16 16 px, dim
	component Kanji: Text {
		height: bar.h
		color: Style.dim
		font { family: Style.font; pixelSize: 16 }
		verticalAlignment: Text.AlignVCenter
	}
	// a readout's number: Barlow Condensed 700 16 px
	component Num: Text {
		height: bar.h
		color: Style.ink
		font { family: Style.telop; weight: Font.Bold; pixelSize: 16 }
		verticalAlignment: Text.AlignVCenter
	}
	// a sunk well cut into the plate: 20 px tall at y 2, ground fill, a 2 px sunk bevel. Its content
	// goes in `content`, `pad` px from the well's edge (the bevel counts in it), centred on the bar
	component Well: Item {
		id: well
		default property alias content: inner.data
		property int pad: 8
		property int gap: 8
		y: 2
		height: 20
		width: inner.implicitWidth + pad * 2
		Rectangle { id: ground; anchors.fill: parent; color: Style.ground }
		Bevel { id: edge; sunken: true }
		Row {
			id: inner
			x: well.pad
			anchors.verticalCenter: parent.verticalCenter
			height: bar.h
			spacing: well.gap
		}
	}
	// a w-98 status panel: a sunken box in the plate's own colour, 20 px tall at y 2, its parts `gap`
	// px apart in a Row 6 px in from each edge. A click on it is `does` (as Seg's), through a Loader so
	// an empty `does` lays no Hit; with an empty `does` each part takes its own click
	component Box: Item {
		id: box
		default property alias content: inner.data
		property string does: ""
		property int gap: 8
		y: 2
		height: 20
		width: inner.implicitWidth + 12
		Rectangle { anchors.fill: parent; color: Style.plate }
		Bevel { sunken: true }
		Row {
			id: inner
			x: 6
			anchors.verticalCenter: parent.verticalCenter
			height: bar.h
			spacing: box.gap
		}
		Loader {
			anchors.fill: parent
			active: box.does !== ""
			sourceComponent: Hit { owner: bar; does: box.does }
		}
	}
	// a groove between groups: 1 px steel dark then 1 px light, 16 px tall at y 4, 8 px clear each side
	component Groove: Item {
		width: 18
		height: bar.h
		Rectangle { x: 8; y: 4; width: 1; height: 16; color: Style.lo }
		Rectangle { x: 9; y: 4; width: 1; height: 16; color: Style.hi }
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

	// right click on the bare bar: the bar's menu
	Hit { owner: bar; does: "bar" }
	// the plate's bevel, over the whole bar (drawn here; it takes no mouse)
	Bevel {}

	// 1. left: the desk block and its map, the task strip. The bar's left edge is the bevel's 2 px
	Row {
		id: left
		x: 2
		height: bar.h

		// the desk: the 5 x 5 map (cells 5 x 3 px, 1 px gaps, kit l.85-87) or the desk name; a click
		// opens the grid
		Seg {
			does: "map"
			padR: 0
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
		}
		// the desk number in a well, while the map shows (a click opens the grid too)
		Seg {
			does: "map"
			visible: bar.desk.inGrid
			padR: 0
			Well {
				Tele {
					height: bar.h
					text: "[" + String(bar.desk.deskNum).padStart(2, "0") + "]"
					color: Style.ink
				}
			}
		}
		// the scratchpad and other-screen counts, in the plate
		Seg {
			padR: 0
			visible: bar.desk.scratch > 0 || bar.desk.elsewhere > 0
			Tele { visible: bar.desk.scratch > 0; height: bar.h; text: "◇ " + bar.desk.scratch }
			Tele { visible: bar.desk.elsewhere > 0; height: bar.h; text: "out " + bar.desk.elsewhere }
		}
		Groove {}
		Seg {
			padL: 0
			Kanji { text: "窓" }
		}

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

						// a window: a raised button at y 2, 20 px tall; its content 8 px in (kit .task, l.88).
						// Layers: the plate2 fill, the focus chip inside the bevel, the bevel, the text
						Item {
							id: box
							visible: cell.task !== null
							x: 0
							y: 2
							height: 20
							width: contentRow.implicitWidth + 16
							readonly property real inW: width - 4
							Rectangle { anchors.fill: parent; color: Style.plate2; visible: !cell.min }
							// the focus mark: accent, grown from the left by the chip, inside the bevel
							Rectangle {
								x: 2
								y: 2
								height: 16
								width: !cell.focused ? 0 : cell.chipq >= 1 ? box.inW
									: Math.min(box.inW, Math.round(box.inW * cell.chipq / 8) * 8)
								color: Style.accent
							}
							// raised, or sunk while focused (pressed); none when minimized
							Bevel { sunken: cell.focused; visible: Style.bevel && !cell.min }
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
								// the window's label; minimized: in brackets, dimmed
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
							// urgent: a 2 px alert line along the inside bottom, above the bevel
							Rectangle {
								visible: cell.urgent
								x: 2
								y: parent.height - 4
								width: parent.width - 4
								height: 2
								color: Style.alert
							}
						}
					}
				}
			}
		}
	}

	// 3. centre: the kanji mark, the time in a well (Barlow 700 20 px) and the date in mono, centred on
	// the screen (kit l.96-97)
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
			Kanji { text: "暦" }
			Well {
				pad: 10
				Telop { height: bar.h; text: Qt.formatDateTime(clock.date, "HH:mm") }
			}
			Tele { height: bar.h; text: Qt.formatDateTime(clock.date, "ddd dd MMM yyyy").toUpperCase() }
		}
		Hit { owner: bar; does: "clock" }
	}

	// 4. right: REC, the sound group, the power group, the themes button, the
	// tray (kit l.101-102), 6 px in from the right edge (the bevel and 4 px). The sound and power groups
	// are each one sunken Box, 8 px of bare plate between them. One blink for the REC dot and the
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
		anchors.rightMargin: 6
		height: bar.h
		// REC: always there, a click starts and stops (specs/bar-groups.md). Idle it is 録 REC in dim;
		// recording, the alert dot, the time and the tier
		Seg {
			id: recSeg
			does: "rec"
			padL: 0
			padR: 0
			Kanji { text: "録"; color: Recorder.state === "rec" ? Style.alert : Style.dim }
			Tele {
				height: bar.h
				visible: Recorder.state !== "idle"
				text: "●"
				color: Style.alert
				opacity: Recorder.state === "rec" && !blink.on ? 0 : 1
			}
			Tele {
				height: bar.h
				color: Recorder.state === "idle" ? Style.dim : Style.alert
				// the kit's REC (l.44: alert, caps); while encoding it names the tier
				text: Recorder.state === "idle" ? "REC" : (Recorder.state === "rec"
					? Math.floor(Recorder.seconds / 60) + ":" + String(Recorder.seconds % 60).padStart(2, "0") + " " + Recorder.tierShort
					: "… " + Recorder.tierShort).toUpperCase()
			}
		}
		Groove {}
		// the sound group: volume, then brightness (only while `present`), in one sunken Box, 12 px apart;
		// each half is its own click area (its own wheel)
		Box {
			gap: 12
			Seg {
				does: "volume"
				padL: 0
				padR: 0
				Kanji { text: "音" }
				Pips { value: Volume.muted ? 0 : Volume.value }
				Num { visible: !Volume.muted; text: String(Math.round(Volume.value * 100)) }
				Tele { visible: Volume.muted; height: bar.h; text: "MUTE" }
			}
			Seg {
				does: "brightness"
				visible: Brightness.present
				padL: 0
				padR: 0
				Kanji { text: "光" }
				Pips { value: Brightness.percent / 100 }
				Num { text: String(Brightness.percent) }
			}
		}
		// 8 px of bare plate between the groups
		Item { width: 8; height: bar.h }
		// the machine group, a NERV-style monitor (Evangelion's HUD grammar: a dark screen cut into the
		// plate, all-caps English on solid tag blocks, one accent, red only for alarms) so it reads apart
		// from the steel sound and power panels. Each reading: its tag (CPU, RAM: the accent's fill), a
		// gauge fit for it (Trace, Tank) and its number, in the accent; alert at 90 % and over. A 1 px
		// hairline between the two. One click area, the power group's (StatsPanel has the rest). Read
		// with the clock, so the CPU's share is the minute's average (every second while StatsPanel shows)
		component Tag: Rectangle {
			property alias text: tagText.text
			anchors.verticalCenter: parent.verticalCenter
			width: tagText.implicitWidth + 8
			height: 14
			Text {
				id: tagText
				anchors.centerIn: parent
				color: Style.accentText
				font { family: Style.mono; pixelSize: 12; letterSpacing: 0.6 }
			}
		}
		// CPU: activity over time, so a trace: the last 12 readings as 3 px bars rising from the floor of a
		// 14 px field, newest at the right, each in alert at 90 % and over; then the newest in percent
		component Trace: Row {
			id: trace
			property real value: -1
			property var history: []
			readonly property bool hot: value >= 0.9
			visible: value >= 0
			height: bar.h
			spacing: 6
			Tag { text: "CPU"; color: trace.hot ? Style.alert : Style.accent }
			Item {
				width: 12 * 4 - 1
				height: bar.h
				// the field's floor: a 1 px hairline the bars stand on
				Rectangle { x: 0; y: 18; width: parent.width; height: 1; color: Style.plate2 }
				Repeater {
					// right-aligned: fewer than 12 readings leave the left of the field empty
					model: trace.history.length ? trace.history : [trace.value]
					Rectangle {
						required property real modelData
						required property int index
						readonly property int n: trace.history.length || 1
						x: (12 - n + index) * 4
						width: 3
						height: Math.max(2, Math.round(Math.min(1, modelData) * 14))
						y: 18 - height
						color: modelData >= 0.9 ? Style.alert : Style.accent
						// older readings fade back so the newest leads the eye
						opacity: index === n - 1 ? 1 : 0.7
					}
				}
			}
			Row {
				height: bar.h
				spacing: 1
				Num { text: String(Math.round(trace.value * 100)); color: trace.hot ? Style.alert : Style.accent }
				Tele { height: bar.h; text: "%"; color: Style.dim }
			}
		}
		// RAM: a share of a fixed capacity, so a tank: a 1 px outline 48 x 10 filled from the left to the
		// share in use (alert at 90 % and over); then the GB in use, one decimal
		component Tank: Row {
			id: tank
			property real value: -1
			property real used: 0
			readonly property bool hot: value >= 0.9
			readonly property color tone: hot ? Style.alert : Style.accent
			visible: value >= 0
			height: bar.h
			spacing: 6
			Tag { text: "RAM"; color: tank.tone }
			Item {
				width: 48
				height: bar.h
				Rectangle {
					anchors.verticalCenter: parent.verticalCenter
					width: 48
					height: 10
					color: "transparent"
					border { color: tank.tone; width: 1 }
					Rectangle {
						x: 2
						y: 2
						height: 6
						width: Math.round(44 * Math.max(0, Math.min(1, tank.value)))
						color: tank.tone
					}
				}
			}
			Row {
				height: bar.h
				spacing: 1
				Num { text: tank.used.toFixed(1); color: tank.tone }
				Tele { height: bar.h; text: "G"; color: Style.dim }
			}
		}
		Item {
			id: machine
			readonly property real cpu: Stats.load
			readonly property real mem: Stats.memTotal > 0 ? Stats.memUsed / Stats.memTotal : -1
			visible: cpu >= 0 || mem >= 0
			width: monitor.width
			height: bar.h
			Well {
				id: monitor
				pad: 6
				gap: 8
				Trace { value: machine.cpu; history: Stats.history }
				Rectangle {
					visible: machine.cpu >= 0 && machine.mem >= 0
					anchors.verticalCenter: parent.verticalCenter
					width: 1
					height: 12
					color: Style.plate2
				}
				Tank { value: machine.mem; used: Stats.memUsed }
			}
			Hit { owner: bar; does: "power" }
		}
		Item { width: 8; height: bar.h }
		// the power group: the battery (its kanji and pips alert while low), the time left or CHG, the
		// profile's code (ink in perf), the graphics mode (gfx's code, IGP›DGP while a switch is pending,
		// in caution). One Box, one click area (specs/bar-groups.md)
		Box {
			does: "power"
			Kanji { text: "電"; color: bar.batLow ? Style.alert : Style.dim }
			Pips { value: Battery.percent / 100; low: bar.batLow }
			Num { text: String(Battery.percent) }
			Tele {
				visible: Battery.charging || Battery.left !== ""
				height: bar.h
				text: Battery.charging ? "CHG" : Battery.left
			}
			Tele {
				height: bar.h
				text: Stats.code.toUpperCase()
				color: Stats.profile === 2 ? Style.ink : Style.dim
			}
			Tele {
				visible: Gfx.present
				height: bar.h
				text: (Gfx.code + (Gfx.pending ? "›" + Gfx.nextCode : "")).toUpperCase()
				color: Gfx.pending ? Style.caution : Style.dim
			}
		}
		// the groove before the themes button (kept: it still separates the panels from the raised button)
		Groove {}
		// the themes button (kit .thb): a 20 x 20 raised plate2 with 調 in DotGothic16 16 px; hovered, the
		// 調 turns accent; pressed (sunk, accent fill) while the theme panel is shown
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
				Text {
					anchors.fill: parent
					horizontalAlignment: Text.AlignHCenter
					verticalAlignment: Text.AlignVCenter
					text: "調"
					color: themesBtn.open ? Style.accentText : themesHit.hovered ? Style.accent : Style.ink
					font { family: Style.font; pixelSize: 16 }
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
	}
}
