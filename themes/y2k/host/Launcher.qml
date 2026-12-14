// Launcher: Neo-Y2K's app search as a keitai menu (specs/launcher.md, "y2k"): the desktop dimmed, and
// in its middle one clear sky-jelly shell sized from the screen: a round LCD for what you type, then a
// 3 x 3 grid of white-outlined tiles (nine always), each app's icon on a white bubble. One material
// and one colour family (sky, white outlines, the LCD), pink for the pick alone. The shell pops at
// each open, the tiles pop one after another.
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.shared

Item {
	id: launcher
	property var host: null
	readonly property string edges: "top left"
	readonly property int margin: 0
	readonly property int marginTop: 0
	implicitWidth: host?.launchW ?? 0
	implicitHeight: host?.launchH ?? 0

	// 1. sizes from the screen: the grid is the whole face, so its unit is a big one: 28 px on a
	// 1440 px high screen (the shell is then about 620 x 820 there)
	readonly property int u: Math.max(14, Math.round(height / 52))
	readonly property int columns: 3
	readonly property int cell: Math.round(6 * u)
	readonly property int gap: Math.round(0.8 * u)
	readonly property int gridW: 3 * cell + 2 * gap
	readonly property int pad: Math.round(1.2 * u)
	readonly property int headH: Math.round(1.6 * u)
	readonly property int lcdH: Math.round(2.4 * u)
	readonly property int keysH: Math.round(1.2 * u)
	readonly property int frameW: gridW + 2 * pad
	readonly property int frameH: pad + headH + Math.round(0.5 * u) + lcdH + gap + gridW + gap + keysH + pad
	readonly property var hits: host?.hits ?? []
	readonly property int sel: host?.sel ?? 0

	// 2. the colours: one family. The shell is sky jelly (deep on a dark palette, pale on a light
	// one), everything on it is white or the shell's own ink, the outlines are white
	readonly property color shellTop: Style.dark ? Hue.mix(Style.sky, "#001133", 0.46) : Hue.mix(Style.sky, "#ffffff", 0.62)
	readonly property color shellBot: Style.dark ? Hue.mix(Style.sky, "#001133", 0.74) : Hue.mix(Style.sky, "#ffffff", 0.30)
	readonly property color on: Style.dark ? "#ffffff" : Hue.mix(Style.sky, "#001133", 0.78)
	function white(a: real): color { return Qt.rgba(1, 1, 1, a); }
	function onA(a: real): color { return Qt.rgba(on.r, on.g, on.b, a); }

	// 3. the caret: a block that blinks in steps while the launcher is open, and only then
	property bool caretOn: true
	Timer {
		interval: 500
		repeat: true
		running: launcher.host?.launching ?? false
		onTriggered: launcher.caretOn = !launcher.caretOn
	}

	// a soft key: the key in an outlined capsule, its label beside it
	component Key: Row {
		id: key
		property string cap: ""
		property string label: ""
		spacing: Math.round(0.3 * launcher.u)
		Rectangle {
			anchors.verticalCenter: parent.verticalCenter
			width: capText.implicitWidth + Math.round(0.7 * launcher.u)
			height: Math.round(1.0 * launcher.u)
			radius: height / 2
			color: launcher.white(0.12)
			border.width: 1
			border.color: launcher.white(0.7)
			Text {
				id: capText
				anchors.centerIn: parent
				text: key.cap
				color: launcher.on
				font { family: Style.round; weight: Font.ExtraBold; pixelSize: 0.5 * launcher.u }
			}
		}
		Text {
			anchors.verticalCenter: parent.verticalCenter
			text: key.label
			color: launcher.onA(0.7)
			font { family: Style.round; weight: Font.ExtraBold; pixelSize: 0.55 * launcher.u }
		}
	}
	component Jelly: Gradient {
		required property var cs
		GradientStop { position: 0; color: cs[0] }
		GradientStop { position: 0.46; color: cs[1] }
		GradientStop { position: 0.54; color: cs[2] }
		GradientStop { position: 1; color: cs[3] }
	}
	// a pop: scale .4, 1.1, .96, 1 at 45 ms each, after `wait` ms out of sight
	component Pop: SequentialAnimation {
		id: pop
		required property Item on
		property int wait: 0
		PropertyAction { target: pop.on; property: "scale"; value: pop.wait > 0 ? 0 : 0.4 }
		PauseAnimation { duration: pop.wait }
		PropertyAction { target: pop.on; property: "scale"; value: 0.4 }
		PauseAnimation { duration: 45 }
		PropertyAction { target: pop.on; property: "scale"; value: 1.1 }
		PauseAnimation { duration: 45 }
		PropertyAction { target: pop.on; property: "scale"; value: 0.96 }
		PauseAnimation { duration: 45 }
		PropertyAction { target: pop.on; property: "scale"; value: 1 }
	}

	// 4. the ground: the desktop dimmed (the kit's one shade); a click on it closes
	Rectangle {
		anchors.fill: parent
		color: Qt.rgba(0, 0, 0, 0.38)
		MouseArea {
			anchors.fill: parent
			acceptedButtons: Qt.AllButtons
			onPressed: launcher.host.closeLauncher()
		}
	}

	// 5. the shell, in the middle: its top at 42 % of the free height
	Item {
		id: shell
		x: Math.round((launcher.width - launcher.frameW) / 2)
		y: Math.round((launcher.height - launcher.frameH) * 0.42)
		width: launcher.frameW
		height: launcher.frameH
		transformOrigin: Item.Center
		Pop { id: shellPop; on: shell }
		Connections {
			target: launcher.host
			function onOpensChanged(): void { shellPop.restart(); }
		}
		// a click on the shell but on no tile keeps the launcher open
		MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

		// 5a. the body: the one hard shadow, the sky jelly with its white outline, the sheen
		Rectangle {
			x: Math.round(0.2 * launcher.u)
			y: Math.round(0.2 * launcher.u)
			width: parent.width
			height: parent.height
			radius: Math.round(2 * launcher.u)
			color: Style.drop
		}
		Rectangle {
			anchors.fill: parent
			radius: Math.round(2 * launcher.u)
			border.width: 2
			border.color: launcher.white(0.95)
			gradient: Gradient {
				GradientStop { position: 0; color: launcher.shellTop }
				GradientStop { position: 1; color: launcher.shellBot }
			}
		}
		Rectangle {
			x: Math.round(0.5 * launcher.u)
			y: Math.round(0.5 * launcher.u)
			width: parent.width - 2 * x
			height: Math.round(parent.height * 0.3)
			radius: Math.round(1.5 * launcher.u)
			gradient: Gradient {
				GradientStop { position: 0; color: launcher.white(0.2) }
				GradientStop { position: 1; color: launcher.white(0) }
			}
		}

		Column {
			x: launcher.pad
			y: launcher.pad
			width: launcher.gridW

			// 5b. the head: the name, and how many apps there are
			Item {
				width: parent.width
				height: launcher.headH + Math.round(0.5 * launcher.u)
				Row {
					x: Math.round(0.3 * launcher.u)
					height: launcher.headH
					spacing: Math.round(0.4 * launcher.u)
					Text {
						anchors.verticalCenter: parent.verticalCenter
						text: "✦"
						color: launcher.on
						font { family: Style.round; pixelSize: 0.8 * launcher.u }
					}
					Text {
						anchors.verticalCenter: parent.verticalCenter
						text: "検索"
						color: launcher.on
						font { family: Style.round; weight: Font.ExtraBold; pixelSize: 0.9 * launcher.u }
					}
					Text {
						anchors.verticalCenter: parent.verticalCenter
						text: "LAUNCH"
						color: launcher.onA(0.6)
						font { family: Style.zen; pixelSize: 0.5 * launcher.u; letterSpacing: 0.05 * launcher.u }
					}
				}
				Text {
					anchors.right: parent.right
					anchors.rightMargin: Math.round(0.3 * launcher.u)
					height: launcher.headH
					verticalAlignment: Text.AlignVCenter
					text: (launcher.host?.total ?? 0) + " APPS"
					color: launcher.onA(0.6)
					font { family: Style.zen; pixelSize: 0.5 * launcher.u; letterSpacing: 0.05 * launcher.u }
				}
			}

			// 5c. the input: a round LCD in a white ring: what is typed, the caret, the count
			Rectangle {
				width: parent.width
				height: launcher.lcdH
				radius: height / 2
				color: Style.lcd
				border.width: 2
				border.color: launcher.white(0.95)
				Row {
					x: Math.round(1.0 * launcher.u)
					height: parent.height
					spacing: Math.round(0.4 * launcher.u)
					Text {
						height: parent.height
						verticalAlignment: Text.AlignVCenter
						text: launcher.host?.query ?? ""
						color: Style.lcdInk
						font { family: Style.dot; pixelSize: 1.15 * launcher.u }
					}
					Rectangle {
						anchors.verticalCenter: parent.verticalCenter
						width: Math.round(0.55 * launcher.u)
						height: Math.round(1.15 * launcher.u)
						color: Style.lcdInk
						visible: launcher.caretOn
					}
				}
				Text {
					anchors.right: parent.right
					anchors.rightMargin: Math.round(1.0 * launcher.u)
					height: parent.height
					verticalAlignment: Text.AlignVCenter
					text: launcher.hits.length + " 件"
					color: Style.lcdInk
					opacity: 0.6
					font { family: Style.round; weight: Font.ExtraBold; pixelSize: 0.65 * launcher.u }
					// the count bumps as it changes
					transformOrigin: Item.Right
					onTextChanged: bump.restart()
					property real bumpT: 1
					NumberAnimation on bumpT { id: bump; running: false; from: 0; to: 1; duration: 3 * 45 }
					scale: [1.45, 0.9, 1.08, 1][Math.min(3, Math.floor(bumpT * 3.999))]
				}
			}
			Item { width: 1; height: launcher.gap }

			// 5d. the grid: nine tiles, 3 x 3; a miss says so over the empty grid
			Item {
				width: parent.width
				height: launcher.gridW
				Grid {
					columns: launcher.columns
					spacing: launcher.gap
					Repeater {
						model: 9
						Item {
							id: tile
							required property int index
							readonly property var hit: launcher.hits[index] ?? null
							readonly property bool picked: hit !== null && index === launcher.sel
							width: launcher.cell
							height: launcher.cell
							z: picked ? 1 : 0
							// an empty slot: a faint ring
							Rectangle {
								anchors.fill: parent
								visible: tile.hit === null
								radius: Math.round(1.3 * launcher.u)
								color: "transparent"
								border.width: 1
								border.color: launcher.white(0.22)
							}
							// the tile pops in its turn, after the shell's pop; the pick stands 6 % bigger
							Item {
								id: body
								anchors.fill: parent
								visible: tile.hit !== null
								transformOrigin: Item.Center
								Pop { id: tilePop; on: body; wait: 135 + 40 * tile.index }
								Connections {
									target: launcher.host
									function onOpensChanged(): void { tilePop.restart(); }
								}
								Item {
									anchors.fill: parent
									transformOrigin: Item.Center
									scale: tile.picked ? 1.06 : 1
									// the card: clear jelly with a white outline; the pick is the pink jelly
									Rectangle {
										anchors.fill: parent
										visible: !tile.picked
										radius: Math.round(1.3 * launcher.u)
										border.width: 2
										border.color: launcher.white(0.85)
										gradient: Gradient {
											GradientStop { position: 0; color: launcher.white(Style.dark ? 0.2 : 0.75) }
											GradientStop { position: 1; color: launcher.white(Style.dark ? 0.06 : 0.4) }
										}
									}
									Rectangle {
										anchors.fill: parent
										visible: tile.picked
										radius: Math.round(1.3 * launcher.u)
										border.width: 2
										border.color: Style.white
										gradient: Jelly { cs: Style.pinkCs }
									}
									// the icon on its white bubble
									Rectangle {
										id: bubble
										anchors.horizontalCenter: parent.horizontalCenter
										y: Math.round(0.75 * launcher.u)
										width: Math.round(3.3 * launcher.u)
										height: width
										radius: width / 2
										gradient: Gradient {
											GradientStop { position: 0; color: Style.white }
											GradientStop { position: 1; color: Style.skyHi }
										}
										IconImage {
											anchors.centerIn: parent
											implicitSize: Math.round(2.1 * launcher.u)
											source: tile.hit && tile.hit.icon ? Quickshell.iconPath(tile.hit.icon) : ""
										}
									}
									Text {
										x: Math.round(0.4 * launcher.u)
										y: Math.round(4.4 * launcher.u)
										width: parent.width - 2 * x
										horizontalAlignment: Text.AlignHCenter
										elide: Text.ElideRight
										text: tile.hit?.name ?? ""
										color: tile.picked ? Style.white : launcher.on
										font { family: Style.round; weight: Font.ExtraBold; pixelSize: 0.62 * launcher.u }
									}
									// the key's digit, as on a keypad
									Text {
										x: Math.round(0.55 * launcher.u)
										y: Math.round(0.4 * launcher.u)
										text: tile.index + 1
										color: tile.picked ? Style.white : launcher.onA(0.6)
										font { family: Style.zen; pixelSize: 0.6 * launcher.u }
									}
									Text {
										anchors.right: parent.right
										anchors.rightMargin: Math.round(0.5 * launcher.u)
										y: Math.round(0.3 * launcher.u)
										visible: tile.picked
										text: "✦"
										color: Style.white
										font { family: Style.round; pixelSize: 0.8 * launcher.u }
									}
								}
							}
							MouseArea {
								anchors.fill: parent
								enabled: tile.hit !== null
								hoverEnabled: true
								onEntered: launcher.host.select(tile.index)
								onClicked: launcher.host.run(tile.index)
							}
						}
					}
				}
				Text {
					anchors.centerIn: parent
					visible: launcher.hits.length === 0
					text: "見つかりません"
					color: launcher.onA(0.85)
					font { family: Style.round; weight: Font.ExtraBold; pixelSize: 0.8 * launcher.u }
				}
			}
			Item { width: 1; height: launcher.gap }

			// 5e. the soft keys
			Item {
				width: parent.width
				height: launcher.keysH
				Row {
					anchors.centerIn: parent
					spacing: Math.round(0.9 * launcher.u)
					Key { cap: "⏎"; label: "起動" }
					Key { cap: "1–9"; label: "直行" }
					Key { cap: "←→↑↓"; label: "移動" }
					Key { cap: "Esc"; label: "閉じる" }
				}
			}
		}
	}
}
