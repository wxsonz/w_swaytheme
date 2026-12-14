// Face: Neo-Y2K's lock, the kit's standby screen (scene 2, l.1258-1276; CSS l.344-367; specs/y2k.md "lock").
// Sky gradient, sea rings and bubbles; the big DotGothic clock with its shadow, the date pill, the stack
// (password, wrong-password alert, caps lock, PAM's notice) and the bottom bar with the unlock disc.
// The password is dots, never the characters. Busy holds the kit's 通信中 look still; the exit drops and pops.
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.I3
import qs.shared

Rectangle {
	id: face
	property var session
	property var screen
	// the kit's screen model is 1160 px wide
	readonly property real k: width / 1160
	readonly property int fails: session ? session.fails : 0
	readonly property int taps: session ? session.taps : 0
	readonly property bool typed: session ? session.typed : false   // never how many characters
	readonly property bool busy: session ? session.busy : false
	readonly property bool caps: session ? session.capsLock : false
	readonly property string notice: session ? session.notice : ""

	// the clock and date: the kit's M/D(曜) and HH:MM, once a minute
	SystemClock {
		id: clock
		precision: SystemClock.Minutes
	}
	readonly property string hhmm: Qt.formatDateTime(clock.date, "HH:mm")
	readonly property string day: Qt.formatDateTime(clock.date, "M/d") + "(" + ["日", "月", "火", "水", "木", "金", "土"][clock.date.getDay()] + ")"

	// sway's desktops: this process asks once (the bar's own copy lives in another process)
	Component.onCompleted: { I3.refreshMonitors(); I3.refreshWorkspaces(); }
	readonly property var monitor: screen ? I3.monitors.values.find(m => m.name === screen.name) ?? null : null
	readonly property string desk: monitor && monitor.activeWorkspace ? monitor.activeWorkspace.name : "-"

	// 1. the wrong password: the alert pops once (four frames of 45 ms), and stays until the next key
	property bool wrongShown: fails > 0
	property real popT: 1
	readonly property real pop: Style.step(Style.focusPop, popT)
	NumberAnimation { id: popAnim; target: face; property: "popT"; from: 0; to: 1; duration: 180; easing.type: Easing.Linear }
	onFailsChanged: if (fails > 0) { wrongShown = true; popAnim.restart(); }
	onTapsChanged: wrongShown = false;

	// 2. the exit: the stage drops (three frames of 40 ms: 9 px down, scaleY .25, opacity 0), the unlock disc pops
	property real dropT: 0
	property real unlockT: 1
	readonly property int dropF: Style.dropN(dropT)
	readonly property real unlockPop: Style.step(Style.focusPop, unlockT)
	NumberAnimation on dropT { running: face.session ? face.session.unlocking : false; from: 0; to: 1; duration: 120; easing.type: Easing.Linear }
	NumberAnimation on unlockT { running: face.session ? face.session.unlocking : false; from: 0; to: 1; duration: 180; easing.type: Easing.Linear }

	// type and fills: the kit's round face, the DotGothic clock, the jelly and chrome gradients
	component Jelly: Gradient {
		required property var cs
		GradientStop { position: 0; color: cs[0] }
		GradientStop { position: 0.46; color: cs[1] }
		GradientStop { position: 0.54; color: cs[2] }
		GradientStop { position: 1; color: cs[3] }
	}
	component Chrome: Gradient {
		GradientStop { position: 0; color: Style.shine }
		GradientStop { position: 0.38; color: Style.chrome1 }
		GradientStop { position: 0.52; color: Style.chrome2 }
		GradientStop { position: 1; color: Style.chrome1 }
	}
	// a white-edged paper row with its 3 px drop (kit .srow, l.357-362); its children go in `content`
	component Srow: Item {
		id: row
		default property alias content: inner.data
		width: stack.width
		height: 34 * face.k
		Rectangle { x: 3 * face.k; y: 3 * face.k; width: row.width; height: row.height; radius: height / 2; color: Style.drop }
		Rectangle {
			anchors.fill: parent
			radius: height / 2
			color: Style.paper
			border.width: 2 * face.k
			border.color: Style.white
		}
		Item { id: inner; anchors.fill: parent }
	}
	// the kit's signal bars (antHTML, l.2137): five steps, `lit` of them filled
	component Antenna: Row {
		property int lit: 0
		height: 14 * face.k
		spacing: 2 * face.k
		Repeater {
			model: [4, 6, 9, 11, 14]
			Rectangle {
				required property var modelData
				required property int index
				width: 3 * face.k
				height: modelData * face.k
				y: parent.height - height
				color: index < parent.lit ? Style.ink : Style.chrome4
			}
		}
	}
	// the kit's loading dots (dotsHTML, l.2143): three, `lit` of them pink
	component Dots: Row {
		property int lit: 0
		height: 8 * face.k
		spacing: 4 * face.k
		Repeater {
			model: 3
			Rectangle {
				required property int index
				width: 8 * face.k
				height: 8 * face.k
				radius: 4 * face.k
				color: index < parent.lit ? Style.pink : Style.chrome4
			}
		}
	}

	// 3. the wallpaper: the kit's sky gradient (l.182), the sea rings (.sea, l.346), the bubbles (.bub, l.347-348)
	gradient: Gradient {
		GradientStop { position: 0; color: Style.shine }
		GradientStop { position: 0.26; color: Style.skyHi }
		GradientStop { position: 0.52; color: Hue.mix(Style.sky, Style.white, 0.30) }
		GradientStop { position: 0.58; color: Style.shine }
		GradientStop { position: 0.59; color: Style.sky }
		GradientStop { position: 1; color: Style.skyLo }
	}
	Item {
		id: sea
		x: 0
		y: Math.round(face.height * 0.59)
		width: face.width
		height: face.height - y
		clip: true
		Repeater {
			model: Math.ceil(sea.height / (16 * face.k)) + 1
			Shape {
				required property int index
				width: sea.width
				height: sea.height
				preferredRendererType: Shape.CurveRenderer
				ShapePath {
					strokeColor: Qt.rgba(1, 1, 1, 0.18)
					strokeWidth: 2 * face.k
					fillColor: "transparent"
					PathAngleArc {
						centerX: sea.width / 2
						centerY: 0
						radiusY: (15 + 16 * index) * face.k
						radiusX: radiusY * 1.4 * face.width / (0.3 * sea.height)
						startAngle: 0
						sweepAngle: 360
					}
				}
			}
		}
	}
	Repeater {
		// left %, top %, size px (kit l.1264-1265)
		model: [[8, 22, 90], [15, 46, 40], [78, 14, 120], [86, 42, 46], [70, 48, 22], [24, 12, 26]]
		Rectangle {
			required property var modelData
			x: face.width * modelData[0] / 100
			y: face.height * modelData[1] / 100
			width: modelData[2] * face.k
			height: width
			radius: width / 2
			color: Qt.rgba(1, 1, 1, 0.10)
			border.width: 2 * face.k
			border.color: Qt.rgba(1, 1, 1, 0.85)
			Rectangle {
				// the highlight at 32% 28% (kit .bub, l.347)
				x: parent.width * 0.23
				y: parent.height * 0.28 - parent.width * 0.09
				width: parent.width * 0.18
				height: width
				radius: width / 2
				color: Style.white
			}
		}
	}
	Repeater {
		// left %, top %, size px (kit l.1266)
		model: [[30, 30, 16], [66, 20, 12]]
		Text {
			required property var modelData
			x: face.width * modelData[0] / 100
			y: face.height * modelData[1] / 100
			text: "✦"
			color: Style.white
			font.family: Style.round
			font.pixelSize: modelData[2] * face.k
		}
	}

	// 4. the stage: everything that drops on the exit
	Item {
		id: stage
		width: face.width
		height: face.height
		y: 9 * face.k * face.dropF / 3
		opacity: 1 - face.dropF / 3
		transform: Scale {
			origin.x: stage.width / 2
			yScale: 1 - 0.75 * face.dropF / 3
		}

		// the status bar (kit .sbar, l.349-351): signal bars, battery. No mail or bell: nothing feeds them here.
		Item {
			id: sbar
			width: stage.width
			height: 28 * face.k
			Row {
				x: 16 * face.k
				height: parent.height
				spacing: 8 * face.k
				Antenna { anchors.verticalCenter: parent.verticalCenter }
			}
			Row {
				anchors.right: parent.right
				anchors.rightMargin: 16 * face.k
				height: parent.height
				spacing: 4 * face.k
				Rectangle {
					visible: Battery.present
					width: 22 * face.k
					height: 12 * face.k
					y: (parent.height - height) / 2
					radius: 2 * face.k
					color: "transparent"
					border.width: Math.max(1, face.k)
					border.color: Style.skyLo
					Rectangle {
						x: 2 * face.k
						y: 2 * face.k
						height: 8 * face.k
						width: 18 * face.k * Math.min(100, Battery.percent) / 100
						color: Style.skyLo
					}
					Rectangle { x: 22 * face.k; y: 4 * face.k; width: 2 * face.k; height: 4 * face.k; color: Style.skyLo }
				}
				Text {
					visible: Battery.present
					y: (parent.height - height) / 2
					renderType: Text.NativeRendering
					text: String(Battery.percent)
					color: Style.skyLo
					font.family: Style.dot
					font.pixelSize: 16 * face.k
				}
			}
		}

		// the big clock (kit .bigclock, l.352): DotGothic 128 px, white, a 5 px shadow in sky-lo
		Item {
			id: bigclock
			y: Math.round(face.height * 0.15)
			width: stage.width
			height: 128 * face.k
			Text {
				y: 5 * face.k
				width: parent.width
				horizontalAlignment: Text.AlignHCenter
				renderType: Text.NativeRendering
				text: face.hhmm
				color: Style.skyLo
				font.family: Style.dot
				font.pixelSize: 128 * face.k
			}
			Text {
				width: parent.width
				horizontalAlignment: Text.AlignHCenter
				renderType: Text.NativeRendering
				text: face.hhmm
				color: Style.white
				font.family: Style.dot
				font.pixelSize: 128 * face.k
			}
		}

		// the date pill (kit .bigdate, l.353-355): chrome, a 1 px chrome-3 edge, the drop, 800 16 px
		Item {
			id: dateTag
			anchors.horizontalCenter: parent.horizontalCenter
			y: Math.round(face.height * 0.41)
			width: dateText.implicitWidth + 32 * face.k
			height: dateText.implicitHeight + 8 * face.k
			Rectangle { x: 3 * face.k; y: 3 * face.k; width: parent.width; height: parent.height; radius: height / 2; color: Style.drop }
			Rectangle {
				anchors.fill: parent
				radius: height / 2
				border.width: 1
				border.color: Style.chrome3
				gradient: Chrome {}
			}
			Text {
				id: dateText
				anchors.centerIn: parent
				text: face.day
				color: Style.ink
				font.family: Style.round
				font.weight: Style.weight
				font.pixelSize: 16 * face.k
			}
		}

		// the stack (kit .stack, l.356): top 56%, 340 px wide, 6 px gaps
		Column {
			id: stack
			anchors.horizontalCenter: parent.horizontalCenter
			y: Math.round(face.height * 0.56)
			width: 340 * face.k
			spacing: 6 * face.k

			// the password: the key disc, PASSWORD, and the dots (never the characters); busy: 通信中 held still
			Srow {
				Rectangle {
					x: 6 * face.k
					anchors.verticalCenter: parent.verticalCenter
					width: 24 * face.k
					height: 24 * face.k
					radius: 12 * face.k
					gradient: Jelly { cs: Style.pinkCs }
					Text {
						anchors.centerIn: parent
						text: "鍵"
						color: Style.white
						font.family: Style.round
						font.weight: Style.weight
						font.pixelSize: 13 * face.k
					}
				}
				Row {
					x: 40 * face.k
					anchors.verticalCenter: parent.verticalCenter
					spacing: 8 * face.k
					visible: !face.busy
					Text {
						anchors.verticalCenter: parent.verticalCenter
						text: "パスワード"
						color: Style.ink
						font.family: Style.round
						font.weight: Style.weight
						font.pixelSize: 13 * face.k
					}
					Text {
						anchors.verticalCenter: parent.verticalCenter
						text: "PASSWORD"
						color: Style.chrome4
						font.family: Style.zen
						font.pixelSize: 8 * face.k
						font.letterSpacing: 0.8 * face.k
					}
				}
				Row {
					anchors.right: parent.right
					anchors.rightMargin: 14 * face.k
					anchors.verticalCenter: parent.verticalCenter
					spacing: 4 * face.k
					visible: !face.busy
					// something is typed: three dots, the pink one moving on at each key (never a count)
					Repeater {
						model: face.typed ? 3 : 0
						Rectangle {
							required property int index
							anchors.verticalCenter: parent.verticalCenter
							width: 8 * face.k
							height: 8 * face.k
							radius: 4 * face.k
							color: index === face.taps % 3 ? Style.pink : Style.chrome4
						}
					}
					Text {
						visible: !face.typed
						anchors.verticalCenter: parent.verticalCenter
						text: "—"
						color: Style.chrome4
						font.family: Style.round
						font.pixelSize: 13 * face.k
					}
				}
				Row {
					x: 40 * face.k
					anchors.verticalCenter: parent.verticalCenter
					spacing: 8 * face.k
					visible: face.busy
					Antenna { lit: 3; anchors.verticalCenter: parent.verticalCenter }
					Text {
						anchors.verticalCenter: parent.verticalCenter
						text: "通信中"
						color: Style.ink
						font.family: Style.round
						font.weight: Style.weight
						font.pixelSize: 13 * face.k
					}
					Dots { lit: 1; anchors.verticalCenter: parent.verticalCenter }
				}
			}

			// a wrong password: the kit's alert banner (.alertbar, l.314-316), red jelly, pops once
			Item {
				id: alert
				width: stack.width
				height: 34 * face.k
				visible: face.wrongShown
				transform: Scale {
					origin.x: alert.width / 2
					origin.y: alert.height / 2
					xScale: face.pop
					yScale: face.pop
				}
				Rectangle { x: 3 * face.k; y: 3 * face.k; width: parent.width; height: parent.height; radius: height / 2; color: Style.drop }
				Rectangle {
					anchors.fill: parent
					radius: height / 2
					gradient: Jelly { cs: Style.redCs }
					border.width: 2 * face.k
					border.color: Style.white
				}
				Rectangle {
					x: 4 * face.k
					anchors.verticalCenter: parent.verticalCenter
					width: 26 * face.k
					height: 26 * face.k
					radius: 13 * face.k
					color: Style.white
					Text {
						anchors.centerIn: parent
						text: "!"
						color: Style.sun
						font.family: Style.round
						font.weight: Style.weight
						font.pixelSize: 16 * face.k
					}
				}
				Text {
					x: 38 * face.k
					anchors.verticalCenter: parent.verticalCenter
					text: "パスワードが違います"
					color: Style.white
					font.family: Style.round
					font.weight: Style.weight
					font.pixelSize: 13 * face.k
				}
				Text {
					anchors.right: parent.right
					anchors.rightMargin: 14 * face.k
					anchors.verticalCenter: parent.verticalCenter
					text: "WRONG ×" + face.fails
					color: Style.white
					font.family: Style.zen
					font.pixelSize: 8 * face.k
					font.letterSpacing: 0.8 * face.k
				}
			}

			// caps lock: a pink pill (kit .pill.f, l.233)
			Item {
				width: capsText.implicitWidth + 24 * face.k
				height: 22 * face.k
				visible: face.caps
				Rectangle {
					anchors.fill: parent
					radius: height / 2
					gradient: Jelly { cs: Style.pinkCs }
					border.width: 1
					border.color: Style.white
				}
				Text {
					id: capsText
					anchors.centerIn: parent
					text: "CAPS LOCK"
					color: Style.white
					font.family: Style.round
					font.weight: Style.weight
					font.pixelSize: 12 * face.k
				}
			}

			// PAM's own message, if it sent one
			Srow {
				visible: face.notice !== ""
				Text {
					x: 14 * face.k
					anchors.verticalCenter: parent.verticalCenter
					width: parent.width - 28 * face.k
					elide: Text.ElideRight
					text: face.notice
					color: Style.ink
					font.family: Style.round
					font.weight: Style.weight
					font.pixelSize: 13 * face.k
				}
			}
		}

		// the bottom bar (kit .soft, l.363-367): chrome, a white top edge; desk left, the unlock disc, screen right
		Item {
			id: soft
			y: stage.height - height
			width: stage.width
			height: 52 * face.k
			Rectangle {
				anchors.fill: parent
				gradient: Gradient {
					GradientStop { position: 0; color: Style.chrome1 }
					GradientStop { position: 0.48; color: Style.chrome2 }
					GradientStop { position: 0.52; color: Style.chrome3 }
					GradientStop { position: 1; color: Style.chrome2 }
				}
				Rectangle { width: parent.width; height: 1; color: Style.white }
			}
			Column {
				x: 22 * face.k
				anchors.verticalCenter: parent.verticalCenter
				Text {
					text: "デスク"
					color: Style.ink
					font.family: Style.round
					font.weight: Style.weight
					font.pixelSize: 14 * face.k
				}
				Text {
					text: "DESK " + face.desk
					color: Style.chrome4
					font.family: Style.zen
					font.pixelSize: 8 * face.k
					font.letterSpacing: 0.8 * face.k
				}
			}
			Column {
				anchors.right: parent.right
				anchors.rightMargin: 22 * face.k
				anchors.verticalCenter: parent.verticalCenter
				Text {
					text: face.screen ? face.screen.name : "-"
					color: Style.ink
					font.family: Style.round
					font.weight: Style.weight
					font.pixelSize: 14 * face.k
				}
				Text {
					text: "SCREEN"
					color: Style.chrome4
					font.family: Style.zen
					font.pixelSize: 8 * face.k
					font.letterSpacing: 0.8 * face.k
				}
			}
			// the unlock disc (kit .soft .ck, l.367): 64 px, 3 px white edge, sky jelly, the drop; it pops on unlock
			Item {
				id: unlockDisc
				width: 64 * face.k
				height: 64 * face.k
				anchors.horizontalCenter: parent.horizontalCenter
				y: -26 * face.k
				scale: face.unlockPop
				Rectangle { x: 3 * face.k; y: 3 * face.k; width: parent.width; height: parent.height; radius: height / 2; color: Style.drop }
				Rectangle {
					anchors.fill: parent
					radius: height / 2
					gradient: Jelly { cs: Style.skyCs }
					border.width: 3 * face.k
					border.color: Style.white
				}
				Text {
					anchors.centerIn: parent
					text: "解除"
					color: Style.white
					font.family: Style.round
					font.weight: Style.weight
					font.pixelSize: 13 * face.k
				}
			}
		}
	}
}
