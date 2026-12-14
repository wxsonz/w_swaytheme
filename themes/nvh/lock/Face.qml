// Face: NVH × Sportsbrut's lock (kit scene 4, l.1753-1764, CSS l.818-829; specs/nvh.md "Lock"),
// always the day stage: the construction grid, the clock as an echo, weekday and date, the password
// strap, the footer row. Sizes are the kit's 16:9 model scaled to the screen.
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.I3
import qs.shared

Rectangle {
	id: face
	property var session
	property var screen
	readonly property var c: Style.dayRoles
	// the kit's screen model is 1160 px wide
	readonly property real k: width / 1160
	color: c.g0

	SystemClock {
		id: clock
		precision: SystemClock.Minutes
	}
	readonly property int fails: session ? session.fails : 0
	onFailsChanged: if (fails > 0) wrong.restart()
	readonly property string hhmm: Qt.formatDateTime(clock.date, "HH:mm")
	// sway's desktops: this process asks once (the bar's own copy lives in another process)
	Component.onCompleted: { I3.refreshMonitors(); I3.refreshWorkspaces(); }
	readonly property var monitor: screen ? I3.monitors.values.find(m => m.name === screen.name) ?? null : null
	readonly property string desk: monitor && monitor.activeWorkspace ? monitor.activeWorkspace.name : "-"
	function isoWeek(d: date): int {
		const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
		const dn = t.getUTCDay() || 7;
		t.setUTCDate(t.getUTCDate() + 4 - dn);
		const y0 = new Date(Date.UTC(t.getUTCFullYear(), 0, 1));
		return Math.ceil(((t - y0) / 864e5 + 1) / 7);
	}

	// type: the condensed and wide Archivo, the mono labels
	// big type through FreeType: the variable font's overlapping contours smear in Qt's own renderers
	component Cond: Text {
		renderType: Text.NativeRendering
		color: face.c.fg
		font { family: Style.arch; variableAxes: Style.cond; weight: 900; capitalization: Font.AllUppercase }
	}
	component Wide: Text {
		renderType: Text.NativeRendering
		color: face.c.fg
		font { family: Style.arch; variableAxes: Style.wide; weight: 900; italic: true; capitalization: Font.AllUppercase }
	}
	component Mono: Text {
		color: face.c.dim
		font { family: Style.mono; pixelSize: 10 * face.k; letterSpacing: 0.8 * face.k; capitalization: Font.AllUppercase }
	}
	// a 1 px outline of a text, nothing inside (kit .ol, l.584)
	component Outline: Item {
		id: ol
		property alias text: metrics.text
		property alias font: metrics.font
		width: Math.ceil(metrics.advanceWidth)
		height: metrics.height
		TextMetrics { id: metrics }
		Shape {
			anchors.fill: parent
			preferredRendererType: Shape.CurveRenderer
			ShapePath {
				strokeColor: face.c.fg
				strokeWidth: 1
				fillColor: "transparent"
				PathText { x: 0; y: 0; font: metrics.font; text: metrics.text }
			}
		}
	}

	// 1. the construction grid: six columns in line, a 12 px grid in faint (kit l.651-654)
	Repeater {
		model: Math.ceil(face.width / (12 * face.k))
		Rectangle {
			required property int index
			x: Math.round(index * 12 * face.k)
			width: 1
			height: face.height
			color: face.c.faint
		}
	}
	Repeater {
		model: Math.ceil(face.height / (12 * face.k))
		Rectangle {
			required property int index
			y: Math.round(index * 12 * face.k)
			width: face.width
			height: 1
			color: face.c.faint
		}
	}
	Repeater {
		model: 6
		Rectangle {
			required property int index
			x: Math.round(index * face.width / 6)
			width: 1
			height: face.height
			color: face.c.line
		}
	}

	// the exit: everything leaves upward, eased, once the password was right
	property real out: 0
	NumberAnimation on out {
		running: face.session ? face.session.unlocking : false
		to: 1
		duration: Style.ease
	}
	readonly property real gone: Style.held(out)
	Item {
		id: stage
		width: face.width
		height: face.height
		y: -44 * face.k * face.gone
		opacity: 1 - face.gone

		// 2. the echo: the clock, then three outlines at 0.74^i (kit l.820-821, script l.2206)
		Column {
			x: 30 * face.k
			y: 26 * face.k
			Cond {
				text: face.hhmm
				font.pixelSize: 230 * face.k
				lineHeight: 0.8
			}
			Repeater {
				model: 3
				Item {
					required property int index
					readonly property real size: 230 * face.k * Math.pow(0.74, index + 1)
					width: echo.width
					height: size * 0.8
					Outline {
						id: echo
						y: -size * 0.12
						text: face.hhmm
						font { family: Style.arch; variableAxes: Style.cond; weight: 900; pixelSize: parent.size }
					}
				}
			}
		}

		// 3. the right block: label, weekday, date, the password strap (kit l.822-825)
		Column {
			id: rt
			anchors { right: parent.right; rightMargin: 44 * face.k }
			y: 40 * face.k
			spacing: 6 * face.k
			Mono {
				anchors.right: parent.right
				font.pixelSize: 11 * face.k
				text: "nvh // locked // desk " + face.desk
			}
			Wide {
				anchors.right: parent.right
				font.pixelSize: 46 * face.k
				lineHeight: 1
				text: Qt.formatDateTime(clock.date, "dddd")
			}
			Wide {
				anchors.right: parent.right
				font.pixelSize: 118 * face.k
				lineHeight: 0.85
				text: Qt.formatDateTime(clock.date, "dd.MM")
			}
			Item { width: 1; height: 20 * face.k }
			// a notice from PAM, caps lock: signal labels above the strap
			Row {
				anchors.right: parent.right
				spacing: 8 * face.k
				Rectangle {
					visible: face.session && face.session.capsLock
					width: capsText.implicitWidth + 12 * face.k
					height: capsText.implicitHeight + 4 * face.k
					color: Style.sig
					Mono { id: capsText; anchors.centerIn: parent; color: Style.sigText; text: "caps lock" }
				}
				Mono {
					visible: text !== ""
					color: Style.sig
					text: face.session ? face.session.notice : ""
				}
			}
			// the strap (kit l.695-703): PW, "Unlock desk n" with its chevron, and under it the
			// password as dots (never the characters); a wrong password inverts it for one hold and
			// shakes it (kit l.2392-2394)
			Item {
				id: strap
				anchors.right: parent.right
				width: strapRow.width
				height: strapRow.height
				property bool inverted: false
				property real shake: 0
				SequentialAnimation {
					id: wrong
					PropertyAction { target: strap; property: "inverted"; value: true }
					PauseAnimation { duration: Style.hold }
					PropertyAction { target: strap; property: "inverted"; value: false }
					// a damped, eased shake (was three 33 ms frames)
					NumberAnimation { target: strap; property: "shake"; to: 6; duration: 45; easing.type: Easing.OutQuad }
					NumberAnimation { target: strap; property: "shake"; to: -5; duration: 80; easing.type: Easing.InOutQuad }
					NumberAnimation { target: strap; property: "shake"; to: 3; duration: 80; easing.type: Easing.InOutQuad }
					NumberAnimation { target: strap; property: "shake"; to: 0; duration: 110; easing.type: Easing.OutQuad }
				}
				readonly property color plate: inverted ? Style.sig : face.c.paper
				readonly property color plateText: inverted ? Style.sigText : face.c.ink
				Row {
					id: strapRow
					x: strap.shake * face.k
					Rectangle {
						width: 58 * face.k
						height: col.height
						color: strap.plate
						Wide {
							anchors.centerIn: parent
							font.pixelSize: 34 * face.k
							color: strap.plateText
							text: face.session && face.session.busy ? "··" : "pw"
						}
					}
					Column {
						id: col
						Row {
							height: 36 * face.k
							Rectangle {
								width: nm.implicitWidth + 28 * face.k
								height: parent.height
								color: face.c.g1
								Rectangle { width: parent.width; height: 1; color: face.c.line }
								Rectangle { width: parent.width; height: 1; y: parent.height - 1; color: face.c.line }
								Rectangle { width: 1; height: parent.height; x: parent.width - 1; color: face.c.line }
								Row {
									id: nm
									x: 14 * face.k
									anchors.verticalCenter: parent.verticalCenter
									spacing: 12 * face.k
									Cond {
										anchors.verticalCenter: parent.verticalCenter
										font.pixelSize: 26 * face.k
										text: face.session && face.session.busy ? "checking" : face.session && face.session.fails > 0 ? "try again" : "unlock"
									}
									Outline {
										anchors.verticalCenter: parent.verticalCenter
										text: "DESK " + face.desk.toUpperCase()
										font { family: Style.arch; variableAxes: Style.cond; weight: 900; pixelSize: 18 * face.k }
									}
								}
							}
							Shape {
								width: 18 * face.k
								height: parent.height
								preferredRendererType: Shape.CurveRenderer
								ShapePath {
									strokeWidth: 0
									strokeColor: "transparent"
									fillColor: strap.plate
									PathPolyline { path: [Qt.point(0, 0), Qt.point(18 * face.k, 18 * face.k), Qt.point(0, 36 * face.k)] }
								}
							}
						}
						Rectangle {
							width: sub.implicitWidth + 24 * face.k
							height: 22 * face.k
							color: face.c.g0
							Rectangle { width: parent.width; height: 1; y: parent.height - 1; color: face.c.line }
							Rectangle { width: 1; height: parent.height; x: parent.width - 1; color: face.c.line }
							Row {
								id: sub
								x: 12 * face.k
								anchors.verticalCenter: parent.verticalCenter
								spacing: 10 * face.k
								Mono {
									font.letterSpacing: 0.6 * face.k
									text: "password ▸"
								}
								// something is typed: the bar fills, and kicks at each key (never a count)
								Rectangle {
									id: typedBar
									anchors.verticalCenter: parent.verticalCenter
									width: 72 * face.k
									height: 8 * face.k
									color: "transparent"
									border { width: 1; color: face.c.line }
									Rectangle {
										height: parent.height
										width: parent.width * typedBar.fill * typedBar.kick
										color: face.c.fg
									}
									property real fill: face.session && face.session.typed ? 1 : 0
									Behavior on fill { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
									property real kick: 1
									NumberAnimation on kick { id: kickAnim; running: false; from: 0.7; to: 1; duration: 220; easing.type: Easing.OutCubic }
									readonly property int taps: face.session ? face.session.taps : 0
									onTapsChanged: kickAnim.restart()
								}
								Mono {
									font.letterSpacing: 0.6 * face.k
									color: face.session && face.session.fails > 0 ? Style.sig : face.c.dim
									text: face.session && face.session.busy ? "wait" : face.session && face.session.fails > 0 ? "wrong ×" + face.session.fails : "enter"
								}
							}
						}
					}
				}
			}
		}

		// 4. the vertical strip on the right edge (kit .screen>.vstrip, l.656)
		Mono {
			x: face.width - 6 * face.k - height
			y: 34 * face.k + width
			transformOrigin: Item.TopLeft
			rotation: -90
			font.letterSpacing: 2 * face.k
			text: "nvh // lock // stage day"
		}
	}

	// 5. the footer row: six cells on the grid's columns (kit l.826-829)
	Rectangle {
		anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
		height: 48 * face.k
		color: face.c.g0
		Rectangle { width: parent.width; height: 1; color: face.c.line }
		Repeater {
			model: [
				["lock", face.session && face.session.busy ? "checking" : "locked"],
				["desk", face.desk],
				["screen", face.screen ? face.screen.name : "-"],
				["bat", Battery.present ? Battery.percent + "% · " + Battery.status : "none"],
				["week", "wk" + String(face.isoWeek(clock.date)).padStart(2, "0")],
				["date", Qt.formatDateTime(clock.date, "yyyy.MM")],
			]
			Item {
				required property var modelData
				required property int index
				x: Math.round(index * face.width / 6)
				width: Math.round(face.width / 6)
				height: parent.height
				Rectangle { visible: index < 5; x: parent.width - 1; width: 1; height: parent.height; color: face.c.line }
				Column {
					x: 10 * face.k
					y: 6 * face.k
					Mono { text: modelData[0]; lineHeight: 1.4 }
					Cond { text: modelData[1]; font.pixelSize: 17 * face.k; font.letterSpacing: 0.34 * face.k }
				}
			}
		}
	}
}
