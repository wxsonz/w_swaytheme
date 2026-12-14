// Face: w-98's lock. The kit has none (specs/w98.md "Lock"), so this is derived from the style's own
// rules (kit l.52-151, l.1067-1069, l.1138-1153): the 8 x 16 cell, a raised steel-bevelled plate, the
// alert tape, the pip gauge, DotGothic16 for numbers and words, Barlow Condensed for short capital
// labels, Share Tech Mono for telemetry, one accent, flat rectangles, stepped motion and no timers.
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.I3
import qs.shared

Rectangle {
	id: face
	property var session
	property var screen
	color: Style.ground

	// the clock and the date: the minute tick is the only one (SystemClock, as the bar's)
	SystemClock {
		id: clock
		precision: SystemClock.Minutes
	}
	readonly property string hhmm: Qt.formatDateTime(clock.date, "HH:mm")
	readonly property string day: Qt.formatDateTime(clock.date, "ddd dd MMM yyyy").toUpperCase()

	// sway's desktops: this process asks once (the bar's own copy lives in another process)
	Component.onCompleted: { I3.refreshMonitors(); I3.refreshWorkspaces(); }
	readonly property var monitor: screen ? I3.monitors.values.find(m => m.name === screen.name) ?? null : null
	readonly property string desk: monitor && monitor.activeWorkspace ? monitor.activeWorkspace.name : "-"

	// the password: never the characters and never how many. While something is typed the strap's
	// 24 cells are scrambled, and each key scrambles them again (lit(i) is a hash of the cell and
	// the key count: about a third of the cells, different ones each time)
	readonly property bool typed: session ? session.typed : false
	readonly property int taps: session ? session.taps : 0
	function lit(i: int): bool {
		const h = Math.sin((i + 1) * 12.9898 + taps * 78.233) * 43758.5453;
		return typed && h - Math.floor(h) < 0.36;
	}
	readonly property int fails: session ? session.fails : 0
	// a wrong password: the alert tape shows for one beat (two steps of 500 ms), no timer
	property bool alarm: false
	onFailsChanged: if (fails > 0) tapeRun.restart()
	SequentialAnimation {
		id: tapeRun
		PropertyAction { target: face; property: "alarm"; value: true }
		PauseAnimation { duration: Style.beat * 2 }
		PropertyAction { target: face; property: "alarm"; value: false }
	}

	// the exit: the plate folds to nothing in six steps of 40 ms, as the desk strip does (kit l.2343)
	property real out: 0
	NumberAnimation on out {
		running: face.session ? face.session.unlocking : false
		to: 1
		duration: Style.foldMs
	}

	// the construction grid: the 8 x 16 cell, hairlines in the empty colour (kit .cellgrid, l.131)
	Repeater {
		model: Math.ceil(face.width / Style.cell)
		Rectangle {
			required property int index
			x: index * Style.cell
			width: 1
			height: face.height
			color: Style.empty
		}
	}
	Repeater {
		model: Math.ceil(face.height / Style.cellH)
		Rectangle {
			required property int index
			y: index * Style.cellH
			width: face.width
			height: 1
			color: Style.empty
		}
	}

	// type: DotGothic16 at 16 px multiples (one dot pitch per whole pixel); NativeRendering for the big sizes
	component Dot: Text {
		renderType: Text.NativeRendering
		color: Style.ink
		font { family: Style.font; pixelSize: 32 }
	}
	component Telop: Text {
		color: Style.ink
		font { family: Style.telop; pixelSize: 14; weight: Font.Bold; letterSpacing: 1.1; capitalization: Font.AllUppercase }
	}
	component Tele: Text {
		color: Style.dim
		font { family: Style.mono; pixelSize: 12; letterSpacing: 0.24; capitalization: Font.AllUppercase }
	}
	// the pip gauge (kit .pips, l.98-99): ten 3 x 10 pips, on in ink, low in alert
	component Pips: Row {
		property real value: 0
		property bool low: false
		spacing: 1
		Repeater {
			model: 10
			Rectangle {
				required property int index
				width: 3
				height: 10
				color: index < Math.round(parent.value * 10) ? (parent.low ? Style.alert : Style.ink) : Style.empty
			}
		}
	}
	// a raised plate: the kit's .plate (l.73), a 1 px inset line in plate2 inside the bevel
	component Plate: Rectangle {
		color: Style.plate
		Bevel {}
		Rectangle { x: Style.bevelPx; y: Style.bevelPx; width: parent.width - 2 * Style.bevelPx; height: parent.height - 2 * Style.bevelPx; color: "transparent"; border.width: 1; border.color: Style.plate2 }
	}

	// the locked stage: the plate in the middle; it folds in whole 8 px cells (six steps)
	readonly property int plateCells: 96
	readonly property int plateH: 32 + 16 + body.implicitHeight + 16
	Item {
		id: stage
		anchors.centerIn: parent
		width: Math.round(face.plateCells * (1 - Style.steps(face.out, 6))) * Style.cell
		height: face.plateH
		clip: true
		visible: width > 0

		Plate {
			id: frame
			width: face.plateCells * Style.cell
			height: face.plateH
			x: Math.round((stage.width - width) / 2)

			// the title strip (kit .plate>.t, l.74-77): the kanji mark, the word, the desk
			Rectangle {
				id: title
				x: Style.bevelPx; y: Style.bevelPx
				width: parent.width - 2 * Style.bevelPx
				height: 32
				color: Style.plate2
				Rectangle { width: parent.width; height: 1; y: parent.height - 1; color: Style.lo }
				Row {
					x: 8; anchors.verticalCenter: parent.verticalCenter
					spacing: 8
					Text {
						renderType: Text.NativeRendering
						color: Style.accent
						font { family: Style.font; pixelSize: 16 }
						text: "錠"
						anchors.verticalCenter: parent.verticalCenter
					}
					Telop { text: "lock"; anchors.verticalCenter: parent.verticalCenter }
				}
				Tele {
					anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
					text: "desk " + face.desk
				}
			}

			Column {
				id: body
				x: 16 + Style.bevelPx
				y: 32 + 16
				width: frame.width - 32 - 2 * Style.bevelPx
				// the clock, big: DotGothic16 at 192 px (twelve cells)
				Dot {
					text: face.hhmm
					font.pixelSize: 192
					height: 192
					verticalAlignment: Text.AlignVCenter
				}
				Item { width: 1; height: 8 }
				Dot { text: face.day; height: 32 }
				Item { width: 1; height: 16 }
				Rectangle { width: parent.width; height: 1; color: Style.hair }
				Item { width: 1; height: 16 }
				// telemetry: battery with its pips, the screen's name, the desk
				Row {
					spacing: 40
					height: 16
					Row {
						spacing: 8
						Tele { text: "bat " + Battery.percent + " " + Battery.status; anchors.verticalCenter: parent.verticalCenter }
						Pips {
							anchors.verticalCenter: parent.verticalCenter
							value: Battery.percent / 100
							low: Battery.percent <= 15 && !Battery.charging
						}
					}
					Tele { text: "screen " + (face.screen ? face.screen.name : "-") }
					Tele { text: "desk " + face.desk }
				}
				Item { width: 1; height: 16 }
				Rectangle { width: parent.width; height: 1; color: Style.hair }
				Item { width: 1; height: 16 }
				// the strap: the PW tab, then 24 cells (scrambled while something is typed); busy shows in the tab
				Row {
					id: strap
					height: 32
					spacing: 16
					Rectangle {
						width: 48
						height: 32
						color: face.session && face.session.busy ? Style.accent : Style.plate2
						Telop {
							anchors.centerIn: parent
							color: face.session && face.session.busy ? Style.accentText : Style.ink
							text: face.session && face.session.busy ? "··" : "pw"
						}
					}
					Row {
						spacing: 8
						Repeater {
							model: 24
							Rectangle {
								required property int index
								width: 16
								height: 32
								color: face.lit(index) ? Style.ink : Style.empty
							}
						}
					}
				}
				Item { width: 1; height: 8 }
				// the caption: caps lock and PAM's notice, the password's state on the right
				Item {
					width: parent.width
					height: 16
					Tele {
						id: label
						anchors.verticalCenter: parent.verticalCenter
						text: "password"
					}
					Row {
						anchors { left: label.right; leftMargin: 16; verticalCenter: parent.verticalCenter }
						spacing: 16
						Rectangle {
							visible: face.session && face.session.capsLock
							width: caps.implicitWidth + 16
							height: 16
							color: Style.caution
							Tele { id: caps; anchors.centerIn: parent; color: Style.ground; text: "caps lock" }
						}
						Tele {
							visible: text !== ""
							color: Style.caution
							text: face.session ? face.session.notice : ""
						}
					}
					Tele {
						anchors { right: parent.right; verticalCenter: parent.verticalCenter }
						color: face.session && face.session.busy ? Style.accent : face.fails > 0 ? Style.alert : Style.dim
						text: face.session && face.session.busy ? "checking" : face.fails > 0 ? "wrong x" + face.fails : "enter"
					}
				}
			}
		}
	}

	// the alert tape (kit .tape, l.123-126): full width at the bottom, for a beat after a wrong password
	Item {
		id: tape
		visible: face.alarm
		anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
		height: 32
		Rectangle { anchors.fill: parent; color: Style.alert }
		Rectangle {
			id: word
			x: 16
			anchors.verticalCenter: parent.verticalCenter
			height: parent.height
			width: tapeWord.implicitWidth + 32
			color: Style.lo
			Text {
				id: tapeWord
				anchors.centerIn: parent
				color: Style.alert
				text: "wrong password"
				font { family: Style.telop; pixelSize: 16; weight: Font.Bold; letterSpacing: 1.92; capitalization: Font.AllUppercase }
			}
		}
		Shape {
			id: chev
			x: word.x + word.width + 16
			width: parent.width - x
			height: parent.height
			clip: true
			preferredRendererType: Shape.CurveRenderer
			ShapePath {
				strokeWidth: 0
				strokeColor: "transparent"
				fillColor: Style.lo
				PathSvg { path: face.stripes(chev.width, tape.height) }
			}
		}
	}

	// 45-degree bands of 8 px every 16 px (the kit's repeating gradient, l.124-125), as one path
	function stripes(w: real, h: real): string {
		let d = "";
		for (let x = -h; x < w; x += 16)
			d += "M" + x + " 0L" + (x + 8) + " 0L" + (x + 8 - h) + " " + h + "L" + (x - h) + " " + h + "Z";
		return d;
	}
}
