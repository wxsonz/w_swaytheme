// Feed: Neo-Y2K's mail bubbles (kit .bubble; specs/host.md "Neo-Y2K"): notifications as paper speech
// bubbles top right, newest on top, three at most; the newest wears the NEW! sticker. A bubble that
// just came pops in, jelly-like (four frames of 45 ms). Click: go there; right click: dismiss.
import QtQuick
import QtQuick.Shapes

Item {
	id: feed
	property var host: null
	readonly property string edges: "top right"
	readonly property int margin: 18
	readonly property int marginTop: 32
	readonly property int maxVisible: 3
	readonly property int timeoutMs: 5000
	readonly property int pad: 14      // room above the first bubble for its tail and the sticker
	implicitWidth: 24 + 350            // 24 px at the left for the sticker's overhang
	implicitHeight: col.height + pad

	Column {
		id: col
		x: 24
		y: feed.pad
		width: 350
		spacing: 18

		Repeater {
			model: feed.host?.shown ?? []
			Item {
				id: bub
				required property var modelData
				required property int index
				readonly property var e: modelData
				// the pop: frames 0.84, 1.1, 0.96, 1 at 45 ms each; 4 means at rest
				property int step: 4
				transformOrigin: Item.TopRight
				scale: Style.focusPop[Math.min(step, 3)]
				width: 350
				height: body.height
				Timer {
					interval: 45
					repeat: true
					running: bub.step < 4
					onTriggered: bub.step += 1
				}
				Component.onCompleted: if (Date.now() - e.at < 250) step = 0

				// the drop: 3 px down and to the right, no blur
				Rectangle {
					x: 3
					y: 3
					width: body.width
					height: body.height
					radius: 18
					color: Style.drop
				}
				Rectangle {
					id: body
					width: 350
					height: inner.height + 28
					radius: 18
					color: Style.paper
					border.width: 2
					border.color: Style.chrome3

					Column {
						id: inner
						x: 16
						y: 14
						width: 318
						spacing: 8

						// the head: the envelope disc (pink jelly, white rim), メール受信, MAIL, the sender at the right
						Item {
							width: parent.width
							height: 28
							Row {
								height: parent.height
								spacing: 8
								Rectangle {
									width: 28
									height: 28
									radius: 14
									border.width: 1
									border.color: Style.white
									// the pink jelly: four stops (Style.pinkCs, as Panel's Jelly)
									gradient: Gradient {
										GradientStop { position: 0; color: Style.pinkCs[0] }
										GradientStop { position: 0.46; color: Style.pinkCs[1] }
										GradientStop { position: 0.54; color: Style.pinkCs[2] }
										GradientStop { position: 1; color: Style.pinkCs[3] }
									}
									Text {
										anchors.centerIn: parent
										text: "✉"
										color: Style.white
										font { family: Style.round; pixelSize: 14 }
									}
								}
								Text {
									height: parent.height
									verticalAlignment: Text.AlignVCenter
									text: "メール受信"
									color: Style.ink
									font { family: Style.round; weight: Font.ExtraBold; pixelSize: 15 }
								}
								Text {
									height: parent.height
									verticalAlignment: Text.AlignVCenter
									text: "MAIL"
									color: Style.chrome4
									font { family: Style.zen; pixelSize: 9; letterSpacing: 0.9 }
								}
							}
							Text {
								anchors.right: parent.right
								height: parent.height
								verticalAlignment: Text.AlignVCenter
								text: bub.e.app
								color: Style.chrome4
								elide: Text.ElideRight
								width: Math.min(implicitWidth, 160)
								textFormat: Text.PlainText
								font { family: Style.round; weight: Font.ExtraBold; pixelSize: 11 }
							}
						}

						// the body: the summary, then the body (kit p: 500 14px/1.6)
						Text {
							width: parent.width
							visible: text !== ""
							text: bub.e.summary + (bub.e.count > 1 ? "  ×" + bub.e.count : "")
							color: Style.ink
							textFormat: Text.PlainText
							wrapMode: Text.Wrap
							maximumLineCount: 2
							elide: Text.ElideRight
							lineHeightMode: Text.FixedHeight
							lineHeight: 22.4
							font { family: Style.round; weight: Font.ExtraBold; pixelSize: 14 }
						}
						Text {
							width: parent.width
							visible: text !== ""
							text: bub.e.body ?? ""
							color: Style.ink
							textFormat: Text.StyledText
							wrapMode: Text.Wrap
							maximumLineCount: 4
							elide: Text.ElideRight
							lineHeightMode: Text.FixedHeight
							lineHeight: 22.4
							font { family: Style.round; weight: Font.Medium; pixelSize: 14 }
						}
					}

					// the tail: up at the top right (right 44); an outer triangle in chrome-3, an inner one in paper
					Shape {
						x: 0
						y: -12
						width: body.width
						height: 14
						preferredRendererType: Shape.CurveRenderer
						ShapePath {
							strokeWidth: -1
							fillColor: Style.chrome3
							startX: 282
							startY: 12
							PathLine { x: 294; y: 0 }
							PathLine { x: 306; y: 12 }
							PathLine { x: 282; y: 12 }
						}
						ShapePath {
							strokeWidth: -1
							fillColor: Style.paper
							startX: 284
							startY: 13
							PathLine { x: 294; y: 3 }
							PathLine { x: 304; y: 13 }
							PathLine { x: 284; y: 13 }
						}
					}
				}

				// the NEW! sticker on the newest: yellow pill, sun text, turned -12 degrees, over the corner
				Item {
					visible: bub.index === 0
					x: -16
					y: -14
					width: stickerText.implicitWidth + 24
					height: 28
					rotation: -12
					transformOrigin: Item.Center
					Rectangle { x: 3; y: 3; width: parent.width; height: parent.height; radius: 14; color: Style.drop }
					Rectangle {
						anchors.fill: parent
						radius: 14
						color: Style.yellow
						border.width: 2
						border.color: Style.white
						Text {
							id: stickerText
							anchors.centerIn: parent
							text: "NEW!"
							color: Style.sun
							font { family: Style.zen; pixelSize: 12; letterSpacing: 0.7 }
						}
					}
				}

				MouseArea {
					anchors.fill: body
					acceptedButtons: Qt.LeftButton | Qt.RightButton
					onClicked: m => m.button === Qt.RightButton ? feed.host.dismiss(bub.e) : feed.host.click(bub.e)
				}
			}
		}
	}
}
