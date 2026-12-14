// Panel: Neo-Y2K's theme panel, 着せかえ (kit section 12, .win.tp; specs/y2k.md "Theme panel"): a paper
// window on a chrome bezel. The pick's desk preview and LCD on the left; the themes as jelly tiles with
// their lock pictures on the right, the pick ringed in pink, the worn one with its 使用中 sticker; the
// key hints, or the 通信中 loader while busy, or the red alert pill. Behaviour is shared/PanelShell.qml's;
// this file draws.
import QtQuick
import QtQuick.Shapes
import qs.shared

Item {
	id: face
	property var session: null
	property var screen: null
	readonly property int rightGap: 32
	width: 548
	height: frame.height + 3

	// 1. what it shows
	readonly property var themes: session?.themes ?? []
	readonly property var pick: session?.picked ?? null
	readonly property var worn: session?.worn ?? null
	readonly property bool same: !pick || !worn || pick.name === worn.name
	readonly property string phase: session?.phase ?? "idle"
	readonly property int busyMs: session?.busyMs ?? 1000
	readonly property string hangerPath: "M5 0h2v1h-2zM4 1h1v1h-1zM7 1h1v1h-1zM7 2h1v1h-1zM6 3h1v1h-1zM5 4h2v1h-2zM4 5h4v1h-4zM3 6h2v1h-2zM7 6h2v1h-2zM2 7h2v1h-2zM8 7h2v1h-2zM1 8h2v1h-2zM9 8h2v1h-2zM0 9h12v1h-12z"
	function jp(t: var): string { return ({ nvh: "中継", simple: "いつもの", w98: "ドット", y2k: "ケータイ" })[t.name] ?? t.short; }
	readonly property var lockPops: [0.4, 1.15, 0.95, 1]    // the sticker's pop after a switch
	readonly property real tileW: 104

	// 2. motion: open pop, the pick's pop, the sticker's pop, the busy steps (all stepped, all finite)
	property real openT: 0
	NumberAnimation on openT { from: 0; to: 1; duration: 180; easing.type: Easing.Linear }
	property real popT: 1
	NumberAnimation { id: popAnim; target: face; property: "popT"; from: 0; to: 1; duration: 180; easing.type: Easing.Linear }
	property real stickerT: 1
	NumberAnimation { id: stickerAnim; target: face; property: "stickerT"; from: 0; to: 1; duration: 180; easing.type: Easing.Linear }
	property int stepI: 0
	Timer {
		running: face.phase === "busy" && face.stepI < 8
		interval: Math.max(1, Math.round(face.busyMs / 8))
		repeat: true
		onTriggered: face.stepI += 1
	}
	Connections {
		target: face.session
		function onMovesChanged(): void { popAnim.restart(); }
		function onPhaseChanged(): void {
			if (face.phase === "busy") face.stepI = 0;
			if (face.phase === "done") stickerAnim.restart();
		}
	}

	// 3. type and fills: the kit's round face, the jelly and chrome gradients, the LCD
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
	// the dot-matrix readout (kit .lcd): fill, 2 px scan lines, a two-tone edge; its contents are its children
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
	// the phone's signal bars (kit .ant): five steps, `lit` filled
	component Antenna: Row {
		property int lit: 0
		height: 14
		spacing: 2
		Repeater {
			model: [4, 6, 9, 11, 14]
			Rectangle {
				required property var modelData
				required property int index
				width: 3
				height: modelData
				y: parent.height - height
				color: index < parent.lit ? Style.ink : Style.chrome4
			}
		}
	}
	// the loading dots (kit .loading): three, `lit` of them pink
	component Dots: Row {
		property int lit: 0
		height: 8
		spacing: 4
		Repeater {
			model: 3
			Rectangle {
				required property int index
				width: 8
				height: 8
				radius: 4
				color: index < parent.lit ? Style.pink : Style.chrome4
			}
		}
	}
	component Kbd: Item {
		id: kbd
		property string key: ""
		property string label: ""
		width: keyBox.width + 6 + labelText.implicitWidth
		height: 20
		Rectangle { x: 0; y: 1; width: keyBox.width; height: 19; radius: 5; color: Style.chrome3 }
		Rectangle {
			id: keyBox
			width: keyText.implicitWidth + 12
			height: 19
			radius: 5
			color: Style.white
			border.width: 1
			border.color: Style.chrome3
			Text {
				id: keyText
				anchors.centerIn: parent
				text: kbd.key
				color: Style.chrome4
				font { family: Style.round; weight: Font.ExtraBold; pixelSize: 10 }
			}
		}
		Text {
			id: labelText
			x: keyBox.width + 6
			height: 20
			verticalAlignment: Text.AlignVCenter
			text: kbd.label
			color: Style.chrome4
			font { family: Style.round; weight: Font.ExtraBold; pixelSize: 12 }
		}
	}

	// 4. the window: opens with the jelly pop from its top-right; nothing moves while idle
	Item {
		id: win
		width: face.width
		height: frame.height + 3
		transformOrigin: Item.TopRight
		scale: Style.step(Style.focusPop, face.openT)

		Rectangle {
			x: 3
			y: 3
			width: frame.width
			height: frame.height
			radius: 14
			color: Style.drop
		}
		Rectangle {
			id: frame
			width: 548
			height: 38 + bd.height + 4
			radius: 14
			border.width: 1
			border.color: Style.chrome4
			gradient: Chrome {}

			// 4a. the title bar (kit .win .tb): the hanger at 2x in pink, 着せかえ, THEMES, three jelly dots
			Item {
				x: 4
				y: 4
				width: 540
				height: 34
				Shape {
					x: 12
					y: 5
					width: 12
					height: 12
					transform: Scale { xScale: 2; yScale: 2 }
					preferredRendererType: Shape.CurveRenderer
					ShapePath {
						strokeWidth: -1
						fillColor: Style.pink
						PathSvg { path: face.hangerPath }
					}
				}
				Row {
					x: 44
					height: 34
					spacing: 8
					Text {
						height: parent.height
						verticalAlignment: Text.AlignVCenter
						text: "着せかえ"
						color: Style.ink
						font { family: Style.round; weight: Font.ExtraBold; pixelSize: 15 }
					}
					Text {
						height: parent.height
						verticalAlignment: Text.AlignVCenter
						text: "THEMES"
						color: Style.chrome4
						font { family: Style.zen; pixelSize: 9; letterSpacing: 0.9 }
					}
				}
				Row {
					anchors.right: parent.right
					anchors.rightMargin: 12
					y: 11
					spacing: 5
					Repeater {
						model: [Style.limeCs, Style.skyCs, Style.pinkCs]
						Rectangle {
							required property var modelData
							width: 11
							height: 11
							radius: 5.5
							border.width: 1
							border.color: Style.chrome4
							gradient: Jelly { cs: modelData }
						}
					}
				}
			}

			// 4b. the face (kit .win .bd): paper, padding 10, the two columns and the footer
			Rectangle {
				id: bd
				x: 4
				y: 38
				width: 540
				height: 10 + content.height + 10 + 38 + 10
				radius: 10
				color: Style.paper
				border.width: 1
				border.color: Style.chrome3

				Item {
					id: content
					x: 10
					y: 10
					width: 520
					height: Math.max(leftCol.height, rightCol.height)

					// left: the pick's desk, its LCD, its line (kit .tp .lf)
					Item {
						id: leftCol
						width: 288
						height: line.y + line.implicitHeight
						Rectangle {
							x: 3
							y: 3
							width: 288
							height: 164.6
							radius: 13
							color: Style.drop
						}
						Rectangle {
							width: 288
							height: 164.6
							radius: 13
							color: Style.white
							border.width: 1
							border.color: Style.chrome3
						}
						Picture {
							id: desk
							x: 3
							y: 3
							width: 282
							height: 158.6
							radius: 10
							source: face.pick?.desk ?? ""
							stand: Style.chrome2
							Text {
								visible: !desk.ok
								anchors.centerIn: parent
								text: face.pick?.short ?? ""
								color: Style.chrome4
								font { family: Style.round; weight: Font.ExtraBold; pixelSize: 28 }
							}
						}
						Lcd {
							y: 174.6
							width: 288
							Row {
								x: 6
								height: 20
								spacing: 6
								Rectangle {
									y: 2.5
									width: 15
									height: 15
									radius: 7.5
									color: Style.lcdInk
									Text {
										anchors.centerIn: parent
										text: "着"
										color: Style.lcd
										font { family: Style.round; weight: Font.ExtraBold; pixelSize: 10 }
									}
								}
								Text {
									height: parent.height
									verticalAlignment: Text.AlignVCenter
									text: face.pick?.title ?? ""
									color: Style.lcdInk
									font { family: Style.dot; pixelSize: 16 }
								}
							}
						}
						Text {
							id: line
							y: 198.6
							width: 288
							wrapMode: Text.Wrap
							text: face.pick?.line ?? ""
							color: Style.chrome4
							// the kit's 12px/1.45, in px: ProportionalHeight would scale the font's own line height
							lineHeightMode: Text.FixedHeight
							lineHeight: 17.4
							font { family: Style.round; weight: Font.ExtraBold; pixelSize: 12 }
						}
					}

					// right: the themes as tiles, two columns (kit .tp .tiles)
					Grid {
						id: rightCol
						x: 300
						y: 8
						columns: 2
						columnSpacing: 12
						rowSpacing: 16
						Repeater {
							model: face.themes
							Item {
								id: tile
								required property var modelData
								readonly property bool isPick: face.pick !== null && modelData.name === face.pick.name
								readonly property bool isWorn: face.worn !== null && modelData.name === face.worn.name
								width: face.tileW
								height: tileCol.height + 10
								scale: isPick ? Style.step(Style.focusPop, face.popT) : 1

								// the pick's ring: a 1 px pink line, 3 px white inside it
								Rectangle {
									anchors.fill: parent
									anchors.margins: -4
									visible: tile.isPick
									radius: 16
									color: "transparent"
									border.width: 1
									border.color: Style.pink
								}
								Rectangle {
									anchors.fill: parent
									anchors.margins: -3
									visible: tile.isPick
									radius: 15
									color: "transparent"
									border.width: 3
									border.color: Style.white
								}
								Rectangle {
									anchors.fill: parent
									radius: 12
									visible: !tile.isPick
									color: Hue.mix(Style.paper, Style.chrome2, 0.35)
									border.width: 1
									border.color: Style.chrome3
								}
								Rectangle {
									anchors.fill: parent
									radius: 12
									visible: tile.isPick
									border.width: 1
									border.color: Style.pinkEdge
									gradient: Jelly { cs: Style.pinkCs }
								}
								Column {
									id: tileCol
									x: 4
									y: 4
									width: parent.width - 8
									spacing: 3
									Picture {
										id: lock
										width: parent.width
										height: width * 9 / 16
										radius: 7
										source: tile.modelData.lock
										stand: Style.chrome2
										Text {
											visible: !lock.ok
											anchors.centerIn: parent
											text: tile.modelData.short
											color: Style.chrome4
											font { family: Style.round; weight: Font.ExtraBold; pixelSize: 11 }
										}
									}
									Text {
										width: parent.width
										horizontalAlignment: Text.AlignHCenter
										elide: Text.ElideRight
										text: face.jp(tile.modelData)
										color: tile.isPick ? Style.white : Style.ink
										font { family: Style.round; weight: Font.ExtraBold; pixelSize: 13 }
									}
									Text {
										width: parent.width
										horizontalAlignment: Text.AlignHCenter
										elide: Text.ElideRight
										text: tile.modelData.short
										color: tile.isPick ? Style.white : Style.chrome4
										font { family: Style.zen; capitalization: Font.AllUppercase; pixelSize: 8; letterSpacing: 0.8 }
									}
								}
								// the pick's sparkle at its top-right (kit .tile.s .sp)
								Text {
									visible: tile.isPick
									x: parent.width - 10
									y: -11
									text: "✦"
									color: Style.yellow
									font { family: Style.round; pixelSize: 17 }
								}
								// the worn one's sticker at its top-left, popping on after a switch (kit .sticker)
								Item {
									id: sticker
									visible: tile.isWorn
									x: -12
									y: -12
									width: stickerText.implicitWidth + 18
									height: 23
									rotation: -12
									scale: Style.step(face.lockPops, face.stickerT)
									transformOrigin: Item.Center
									Rectangle { x: 3; y: 3; width: parent.width; height: parent.height; radius: 12; color: Style.drop }
									Rectangle {
										anchors.fill: parent
										radius: 12
										color: Style.yellow
										border.width: 2
										border.color: Style.white
										Text {
											id: stickerText
											anchors.centerIn: parent
											text: "使用中"
											color: Style.sun
											font { family: Style.round; weight: Font.ExtraBold; pixelSize: 11 }
										}
									}
								}
								MouseArea {
									anchors.fill: parent
									hoverEnabled: true
									cursorShape: Qt.PointingHandCursor
									onEntered: face.session?.select(tile.modelData.name)
									onClicked: { face.session?.select(tile.modelData.name); face.session?.go(); }
								}
							}
						}
					}
				}

				// 4c. the footer (kit .tp .ftr): a dotted rule, the keys, the state on the right
				Item {
					x: 0
					y: 10 + content.height + 10
					width: content.width
					height: 38
					// the kit's 2px dotted rule: 2px dots, 2px apart (static rectangles: a Shape's dashes
					// draw solid on some renderers)
					Repeater {
						model: Math.floor(parent.width / 4)
						Rectangle {
							required property int index
							x: index * 4
							width: 2
							height: 2
							color: Style.chrome2
						}
					}
					Row {
						visible: face.phase !== "fail"
						x: 0
						y: 13
						spacing: 12
						Kbd { key: "←→"; label: "選ぶ" }
						Kbd { key: "⏎"; label: "決定" }
						Kbd { key: "Esc"; label: "戻る" }
					}
					// busy: the phone's 通信中, held over busyMs in eight steps
					Row {
						visible: face.phase === "busy"
						anchors.right: parent.right
						height: 30
						spacing: 6
						Item {
							width: antenna.width
							height: parent.height
							Antenna {
								id: antenna
								y: 8
								lit: Math.ceil(face.stepI * 5 / 8)
							}
						}
						Text {
							height: parent.height
							verticalAlignment: Text.AlignVCenter
							text: "通信中"
							color: Style.ink
							font { family: Style.round; weight: Font.ExtraBold; pixelSize: 12 }
						}
						Item {
							width: dots.width
							height: parent.height
							Dots {
								id: dots
								y: 11
								lit: face.stepI % 4
							}
						}
					}
					Text {
						visible: face.phase === "done" || face.phase === "same"
						anchors.right: parent.right
						y: 8
						height: 30
						verticalAlignment: Text.AlignVCenter
						text: face.phase === "done" ? "着せかえ完了 ✦" : "いま使用中 ✦"
						color: Style.ink
						font { family: Style.round; weight: Font.ExtraBold; pixelSize: 12 }
					}
					// fail: the keys go; the red jelly alert with the message in an LCD after it
					Item {
						id: alert
						visible: face.phase === "fail"
						x: 0
						y: 8
						width: alertRow.implicitWidth + 24
						height: 30
						Rectangle { x: 3; y: 3; width: alert.width; height: alert.height; radius: 15; color: Style.drop }
						Rectangle {
							anchors.fill: parent
							radius: 15
							border.width: 2
							border.color: Style.white
							gradient: Jelly { cs: Style.redCs }
						}
						Row {
							id: alertRow
							x: 12
							height: alert.height
							spacing: 8
							Rectangle {
								y: 2
								width: 26
								height: 26
								radius: 13
								color: Style.white
								Text {
									anchors.centerIn: parent
									text: "!"
									color: Style.sun
									font { family: Style.round; weight: Font.ExtraBold; pixelSize: 14 }
								}
							}
							Text {
								height: parent.height
								verticalAlignment: Text.AlignVCenter
								text: "着せかえ失敗"
								color: Style.white
								font { family: Style.round; weight: Font.ExtraBold; pixelSize: 13 }
							}
							Lcd {
								visible: (face.session?.message ?? "") !== ""
								y: 5
								width: msg.implicitWidth + 12
								Text {
									id: msg
									y: 0
									height: 20
									verticalAlignment: Text.AlignVCenter
									x: 6
									text: face.session?.message ?? ""
									color: Style.lcdInk
									font { family: Style.dot; pixelSize: 14 }
								}
							}
						}
					}
				}
			}
		}
	}
}
