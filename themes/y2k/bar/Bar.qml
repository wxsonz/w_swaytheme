// Bar: Neo-Y2K's device edge (kit scene 1, l.1195-1211; specs/y2k.md "bar"). Left: the desk LCD with its
// 5x5 map, then the windows as jelly pills, grouped by app (its icon, then its windows): the focused one
// pink with a sparkle, urgent red with a blinking "!", minimized dashed. Centre: the LCD clock and date.
// Right: REC, the volume antennas, the battery, the tray. What each click does is shared/Hit.qml's; this file only draws.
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
	screen: modelData
	anchors { top: true; left: true; right: true }
	implicitHeight: Style.barHeight
	color: "transparent"

	readonly property int h: height - 1
	readonly property int clockWidth: bug.width
	readonly property int vol: Volume.muted ? 0 : Math.round(Volume.value * 5)
	function dayJp(d: date): string { return "日月火水木金土"[d.getDay()]; }

	// a dot-matrix readout (kit l.220-222): LCD fill, 1 px scanlines every 2 px, a two-tone edge. Its
	// contents are its children
	component Lcd: Rectangle {
		height: 20
		radius: 4
		color: Style.lcd
		border.color: Style.chrome4
		border.width: 1
		Repeater {
			model: 9
			Rectangle {
				required property int index
				x: 1
				y: 2 + index * 2
				width: parent.width - 2
				height: 1
				color: Style.lcdScan
			}
		}
		Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 1; color: Style.white }
		Rectangle { anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.right: parent.right; width: 1; color: Style.white }
	}

	// the bar's own look: chrome gradient (kit l.217-218), a white top edge, the chrome bottom edge
	Hit { owner: bar; does: "bar" }
	Rectangle {
		anchors.fill: parent
		gradient: Gradient {
			GradientStop { position: 0; color: Style.chrome1 }
			GradientStop { position: 0.48; color: Style.chrome2 }
			GradientStop { position: 0.52; color: Style.chrome3 }
			GradientStop { position: 1; color: Style.chrome2 }
		}
	}
	Rectangle { width: parent.width; height: 1; color: Style.white; opacity: 0.7 }
	Rectangle { y: bar.h; width: parent.width; height: 1; color: Style.chrome4 }

	// 1. left: the desk LCD with its map, then the window pills (kit l.1197-1204)
	Row {
		id: left
		x: 6
		height: bar.h
		spacing: 8

		// the desk: the 面 chip, the desk number (or its name off the grid), the 5x5 map (kit l.625-626)
		Item {
			width: deskLcd.width
			height: bar.h
			Lcd {
				id: deskLcd
				anchors.verticalCenter: parent.verticalCenter
				width: deskRow.implicitWidth + 12
				Row {
					id: deskRow
					x: 6
					anchors.verticalCenter: parent.verticalCenter
					spacing: 6
					Rectangle {
						anchors.verticalCenter: parent.verticalCenter
						width: 15
						height: 15
						radius: 7.5
						color: Style.lcdInk
						Text {
							anchors.centerIn: parent
							text: "面"
							color: Style.lcd
							font { family: Style.round; weight: Font.ExtraBold; pixelSize: 10 }
						}
					}
					Text {
						anchors.verticalCenter: parent.verticalCenter
						text: bar.desk.inGrid ? String(bar.desk.deskNum).padStart(2, "0") : bar.desk.deskName
						color: Style.lcdInk
						font { family: Style.dot; pixelSize: 16 }
					}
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
								radius: 1
								color: index + 1 === bar.desk.deskNum ? Style.lcdInk
									: (bar.desk.desks[String(index + 1)] ?? 0) > 0 ? Hue.mix(Style.lcdInk, Style.lcd, 0.5)
									: Style.lcdGhost
							}
						}
					}
				}
			}
			Hit { owner: bar; does: "map" }
		}

		// 2. the window strip: per app its icon (or code), then a pill per window. On a desktop switch it
		// drops in three frames and pops back in four (kit l.2352-2358), all of it in one step per frame.
		Item {
			id: strip
			height: bar.h
			// the room up to the clock; the strip takes what its pills need of it
			readonly property real room: Math.max(0, bar.width / 2 - bar.clockWidth / 2 - (x + left.x) - 8)
			width: Math.min(cells.implicitWidth, room)
			clip: true
			// entries: [{ group }] then [{ task }] per window, apps in strip order
			readonly property var entries: {
				const out = [];
				for (const g of bar.desk.groups) {
					out.push({ group: g });
					for (const t of g.tasks)
						out.push({ task: t });
				}
				return out;
			}
			readonly property int dropN: bar.desk.folding ? Style.dropN(1 - bar.desk.reveal) : 0
			readonly property real popS: bar.desk.folding ? 1 - 0.25 * dropN : Style.step(Style.deskPop, bar.desk.reveal)

			Row {
				id: cells
				height: bar.h
				spacing: 4
				opacity: bar.desk.folding ? 1 - strip.dropN / 3 : 1
				transform: [
					Translate { y: bar.desk.folding ? 3 * strip.dropN : 0 },
					Scale {
						origin.x: cells.width / 2
						origin.y: bar.h / 2
						xScale: bar.desk.folding ? 1 : strip.popS
						yScale: strip.popS
					}
				]
				Repeater {
					model: strip.entries
					Item {
						id: cell
						required property var modelData
						readonly property var task: modelData.task ?? null
						readonly property string app: task ? task.app : (modelData.group ? modelData.group.app : "")
						readonly property string iconPath: bar.desk.appIcon(app)
						readonly property bool focused: task !== null && task.focused
						readonly property bool urgent: task !== null && task.urgent && !focused
						readonly property bool asleep: task !== null && task.min
						readonly property var term: task ? bar.desk.termTitle(task) : null
						// the focused pill pops in four stepped frames (kit y2k-pop); the others sit at 1
						readonly property real pop: focused ? Style.step(Style.focusPop, bar.desk.chip) : 1
						width: task ? pill.width + 4 : 26
						height: bar.h

						// a window: a pill, 18 px tall, radius 9
						Item {
							id: pill
							visible: cell.task !== null
							anchors.verticalCenter: parent.verticalCenter
							width: pillRow.x + pillRow.implicitWidth + 10
							height: 18
							scale: cell.pop

							Rectangle {
								anchors.fill: parent
								radius: 9
								visible: !cell.focused && !cell.urgent && !cell.asleep
								gradient: Gradient {
									GradientStop { position: 0; color: Style.white }
									GradientStop { position: 0.38; color: Style.chrome1 }
									GradientStop { position: 0.52; color: Style.chrome2 }
									GradientStop { position: 1; color: Style.chrome1 }
								}
							}
							Rectangle {
								anchors.fill: parent
								radius: 9
								visible: cell.focused
								gradient: Gradient {
									GradientStop { position: 0; color: Style.pinkCs[0] }
									GradientStop { position: 0.46; color: Style.pinkCs[1] }
									GradientStop { position: 0.54; color: Style.pinkCs[2] }
									GradientStop { position: 1; color: Style.pinkCs[3] }
								}
							}
							Rectangle {
								anchors.fill: parent
								radius: 9
								visible: cell.urgent
								gradient: Gradient {
									GradientStop { position: 0; color: Style.redCs[0] }
									GradientStop { position: 0.46; color: Style.redCs[1] }
									GradientStop { position: 0.54; color: Style.redCs[2] }
									GradientStop { position: 1; color: Style.redCs[3] }
								}
							}
							Rectangle {
								anchors.fill: parent
								radius: 9
								visible: cell.asleep
								color: Hue.alpha(Style.chrome1, 0.35)
							}
							Rectangle {
								anchors.fill: parent
								radius: 9
								color: "transparent"
								border.width: 1
								border.color: cell.focused ? Style.pinkEdge : cell.urgent ? Style.sunEdge : Style.chrome3
								visible: !cell.asleep
							}
							// asleep: a dashed edge in chrome-4 (kit .pill.m)
							Shape {
								visible: cell.asleep
								anchors.fill: parent
								preferredRendererType: Shape.CurveRenderer
								ShapePath {
									strokeColor: Style.chrome4
									strokeWidth: 1
									fillColor: "transparent"
									strokeStyle: ShapePath.DashLine
									dashPattern: [3, 2]
									PathSvg {
										path: "M 9 0.5 H " + (pill.width - 9) + " A 8.5 8.5 0 0 1 " + (pill.width - 9)
											+ " 17.5 H 9 A 8.5 8.5 0 0 1 9 0.5 Z"
									}
								}
							}

							Row {
								id: pillRow
								x: cell.iconPath !== "" || cell.term ? 7 : 10
								anchors.verticalCenter: parent.verticalCenter
								spacing: 5
								IconImage {
									visible: cell.iconPath !== ""
									anchors.verticalCenter: parent.verticalCenter
									implicitSize: 12
									source: cell.iconPath
								}
								Text {
									visible: cell.iconPath === "" && cell.term !== null
									anchors.verticalCenter: parent.verticalCenter
									text: cell.term ? cell.term.glyph : ""
									color: cell.focused ? Style.white : Style.ink
									font { family: "JetBrainsMonoNL Nerd Font"; pixelSize: 12 }
								}
								Text {
									id: label
									anchors.verticalCenter: parent.verticalCenter
									width: Math.min(implicitWidth, 160)
									elide: Text.ElideRight
									text: cell.task ? (cell.term ? cell.term.label : cell.task.title) : ""
									color: cell.focused || cell.urgent ? Style.white : cell.asleep ? Style.chrome4 : Style.ink
									font { family: Style.round; weight: Font.ExtraBold; pixelSize: 12 }
									style: cell.focused ? Text.Raised : Text.Normal
									styleColor: Style.pinkShadow
								}
								// the sparkle, on the focused one only (kit em.sp)
								Text {
									visible: cell.focused
									anchors.verticalCenter: parent.verticalCenter
									text: "✦"
									color: Style.yellow
									font { family: Style.round; pixelSize: 11 }
								}
								// asleep: "Zz" (kit .pill.m em)
								Text {
									visible: cell.asleep
									anchors.verticalCenter: parent.verticalCenter
									text: "Zz"
									color: Style.chrome4
									font { family: Style.round; weight: Font.ExtraBold; pixelSize: 9 }
								}
							}
							// urgent: the badge, a sun disc with "!" that blinks while it lasts (kit .badge)
							Rectangle {
								visible: cell.urgent
								x: parent.width - 7
								y: -4
								width: 14
								height: 14
								radius: 7
								color: Style.sun
								border.width: 1
								border.color: Style.white
								opacity: blink.on ? 1 : 0
								Text {
									anchors.centerIn: parent
									text: "!"
									color: Style.white
									font { family: Style.round; weight: Font.ExtraBold; pixelSize: 9 }
								}
							}
						}

						// an app with several windows: its icon, or its code without one (a click: its next window)
						Item {
							visible: cell.task === null
							anchors.verticalCenter: parent.verticalCenter
							width: 22
							height: 18
							IconImage {
								visible: cell.iconPath !== ""
								anchors.centerIn: parent
								implicitSize: 14
								source: cell.iconPath
							}
							Text {
								visible: cell.iconPath === ""
								anchors.centerIn: parent
								text: cell.modelData.code ?? ""
								color: Style.chrome4
								font { family: Style.round; weight: Font.ExtraBold; pixelSize: 10 }
							}
						}
						Hit { owner: bar; does: cell.task ? "task" : "group"; task: cell.task; group: cell.modelData.group ?? null }
					}
				}
			}
		}
	}

	// 3. centre: the LCD clock with the date (kit l.1197, .clock l.242), centred on the screen
	SystemClock {
		id: clock
		precision: SystemClock.Minutes
	}
	Lcd {
		id: bug
		anchors.horizontalCenter: parent.horizontalCenter
		anchors.verticalCenter: parent.verticalCenter
		width: clockRow.implicitWidth + 12
		Row {
			id: clockRow
			x: 6
			anchors.verticalCenter: parent.verticalCenter
			spacing: 6
			Item {
				width: ghost.implicitWidth
				height: 20
				anchors.verticalCenter: parent.verticalCenter
				Text {
					id: ghost
					anchors.verticalCenter: parent.verticalCenter
					text: "88:88"
					color: Style.lcdGhost
					font { family: Style.dot; pixelSize: 16 }
				}
				Text {
					anchors.verticalCenter: parent.verticalCenter
					text: Qt.formatDateTime(clock.date, "HH:mm")
					color: Style.lcdInk
					font { family: Style.dot; pixelSize: 16 }
				}
			}
			Text {
				anchors.verticalCenter: parent.verticalCenter
				text: Qt.formatDateTime(clock.date, "M/d") + "(" + bar.dayJp(clock.date) + ")"
				color: Style.lcdInk
				font { family: Style.dot; pixelSize: 16 }
			}
		}
		Hit { owner: bar; does: "clock" }
	}

	// 4. right: REC, volume, battery, the tray (kit l.638-644)
	// one blink for everything that blinks (kit: 1 s, on for the first half): it runs only while
	// something is recording or urgent
	QtObject {
		id: blink
		property bool on: true
	}
	Timer {
		interval: 500
		repeat: true
		running: Recorder.state === "rec" || bar.desk.tasks.some(t => t.urgent)
		onRunningChanged: if (!running) blink.on = true
		onTriggered: blink.on = !blink.on
	}
	Row {
		anchors.right: parent.right
		anchors.rightMargin: 6
		height: bar.h
		spacing: 7

		// REC: the red jelly disc with 録 (kit .rec l.244); blinks while recording
		Item {
			width: 18
			height: bar.h
			Rectangle {
				anchors.verticalCenter: parent.verticalCenter
				width: 18
				height: 18
				radius: 9
				border.width: 1
				border.color: Style.recEdge
				opacity: Recorder.state === "rec" && !blink.on ? 0.3 : 1
				gradient: Gradient {
					GradientStop { position: 0; color: Style.redCs[0] }
					GradientStop { position: 0.46; color: Style.redCs[1] }
					GradientStop { position: 0.54; color: Style.redCs[2] }
					GradientStop { position: 1; color: Style.redCs[3] }
				}
				Rectangle { x: 4; y: 3; width: 3; height: 3; radius: 1.5; color: Style.white }
				Text {
					anchors.centerIn: parent
					text: "録"
					color: Style.white
					font { family: Style.round; weight: Font.ExtraBold; pixelSize: 10 }
				}
			}
			Hit { owner: bar; does: "rec" }
		}
		// volume: the speaker's 音 and five antenna bars (kit .ant, level 0-5)
		Item {
			width: volRow.implicitWidth
			height: bar.h
			Row {
				id: volRow
				height: bar.h
				spacing: 4
				Text {
					height: bar.h
					verticalAlignment: Text.AlignVCenter
					text: "音"
					color: Style.chrome4
					font { family: Style.round; weight: Font.ExtraBold; pixelSize: 11 }
				}
				Item {
					width: 19
					height: 14
					y: (bar.h - 14) / 2
					Repeater {
						model: [4, 6, 9, 11, 14]
						Rectangle {
							required property int index
							required property int modelData
							x: index * 4
							y: 14 - modelData
							width: 3
							height: modelData
							radius: 1
							color: index < bar.vol ? Style.ink : Style.chrome3
						}
					}
				}
			}
			Hit { owner: bar; does: "volume" }
		}
		// battery: four segments in a 1 px frame with its nub, the percent; low turns the segments sun (kit .batt)
		Item {
			width: battRow.implicitWidth
			height: bar.h
			Row {
				id: battRow
				height: bar.h
				spacing: 4
				Item {
					width: 25
					height: 11
					y: (bar.h - 11) / 2
					Rectangle {
						width: 23
						height: 11
						radius: 2
						color: "transparent"
						border.width: 1
						border.color: Style.ink
						Repeater {
							model: 4
							Rectangle {
								required property int index
								x: 2 + index * 5
								y: 2
								width: 4
								height: 7
								color: index < Math.round(Battery.percent / 25)
									? (Battery.percent <= 15 && !Battery.charging ? Style.sun : Style.ink) : "transparent"
							}
						}
					}
					Rectangle { x: 23; y: 3; width: 2; height: 5; radius: 1; color: Style.ink }
				}
				Text {
					height: bar.h
					verticalAlignment: Text.AlignVCenter
					text: Battery.percent + "%"
					color: Style.ink
					font { family: Style.round; weight: Font.ExtraBold; pixelSize: 11 }
				}
			}
		}
		// the themes button: the hanger (kit .thb, Neo-Y2K 着せかえ): 24 x 18, radius 9; chrome on hover,
		// pink jelly with a white hanger while the theme panel is open (specs/y2k.md "Theme panel")
		Item {
			id: themesBtn
			readonly property bool open: Themes.shown
			width: 24
			height: bar.h
			Rectangle {
				anchors.centerIn: parent
				width: 24
				height: 18
				radius: 9
				visible: themesHit.hovered || themesBtn.open
				border.width: 1
				border.color: themesBtn.open ? Style.pinkEdge : Style.chrome3
				gradient: themesBtn.open ? pinkJelly : chromeGrad
				Gradient {
					id: pinkJelly
					GradientStop { position: 0; color: Style.pinkCs[0] }
					GradientStop { position: 0.46; color: Style.pinkCs[1] }
					GradientStop { position: 0.54; color: Style.pinkCs[2] }
					GradientStop { position: 1; color: Style.pinkCs[3] }
				}
				Gradient {
					id: chromeGrad
					GradientStop { position: 0; color: Style.white }
					GradientStop { position: 0.38; color: Style.chrome1 }
					GradientStop { position: 0.52; color: Style.chrome2 }
					GradientStop { position: 1; color: Style.chrome1 }
				}
			}
			Shape {
				anchors.centerIn: parent
				width: 12
				height: 12
				preferredRendererType: Shape.CurveRenderer
				ShapePath {
					strokeWidth: -1
					fillColor: themesBtn.open ? Style.white : Style.chrome4
					PathSvg {
						path: "M5 0h2v1h-2zM4 1h1v1h-1zM7 1h1v1h-1zM7 2h1v1h-1zM6 3h1v1h-1zM5 4h2v1h-2zM4 5h4v1h-4zM3 6h2v1h-2zM7 6h2v1h-2zM2 7h2v1h-2zM8 7h2v1h-2zM1 8h2v1h-2zM9 8h2v1h-2zM0 9h12v1h-12z"
					}
				}
			}
			Hit { id: themesHit; owner: bar; does: "themes" }
		}
		// the tray: 16 px chrome discs with the icon in grey (kit .tray l.253)
		Item {
			width: trayRow.implicitWidth
			height: bar.h
			Row {
				id: trayRow
				height: bar.h
				spacing: 4
				Repeater {
					model: SystemTray.items
					Item {
						id: slot
						required property SystemTrayItem modelData
						width: 16
						height: bar.h
						Rectangle {
							anchors.centerIn: parent
							width: 16
							height: 16
							radius: 8
							border.width: 1
							border.color: Style.chrome4
							gradient: RadialGradient {
								centerX: 5.6
								centerY: 4.8
								centerRadius: 14
								focalX: 5.6
								focalY: 4.8
								GradientStop { position: 0; color: Style.white }
								GradientStop { position: 0.6; color: Style.chrome2 }
								GradientStop { position: 1; color: Style.chrome3 }
							}
						}
						IconImage {
							id: icon
							anchors.centerIn: parent
							implicitSize: 12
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
}
