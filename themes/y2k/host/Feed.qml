// Feed: Neo-Y2K's mail bubbles (kit .bubble; specs/host.md "Neo-Y2K"): notifications as paper speech
// bubbles top right under the bar, newest on top, three at most. Motion in the keitai's stepped
// frames (45 ms each), from where things belong (the owner, 2026-12-13): a bubble pops out of its own
// tail (.4, 1.1, .96, 1), the ones under it jump to their places, the NEW! sticker slaps on in steps
// after it lands, a bubble that goes drops back into its tail in three steps. Click: go there; right
// click: dismiss.
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets

Item {
	id: feed
	property var host: null
	readonly property string edges: "top right"
	readonly property int margin: 18
	readonly property int marginTop: Style.barHeight          // the window from the bar's foot down
	readonly property int maxVisible: 3
	readonly property int timeoutMs: 5000
	// room above the first bubble: the kit's 22 px gap under the bar, which also holds the tail, the
	// sticker and the pop's overshoot (the window clips what goes past its top)
	readonly property int pad: 22
	// a fixed size (the motion never resizes the window); the pointer only on the bubbles (hitItem)
	implicitWidth: 24 + 350 + 12       // 24 px at the left for the sticker's overhang
	implicitHeight: feed.pad + 3 * 150 + 2 * 180      // room for pictures (the window is see-through, masked)
	readonly property Item hitItem: hit
	Item { id: hit; x: list.x; y: list.y; width: list.width; height: list.contentHeight }
	readonly property int exitMs: 3 * 45   // a going bubble's exit (the host keeps it shown that long)

	ListView {
		id: list
		x: 24
		y: feed.pad
		width: 350
		// a fixed height, never contentHeight: a list that shrinks as a row leaves hides that row at once,
		// and its exit never plays (the owner saw them pop out); the pointer takes `hit`, the rows' height
		height: feed.implicitHeight - feed.pad
		interactive: false
		spacing: 18
		model: ScriptModel { values: feed.host?.shown ?? []; objectProp: "id" }   // by id: a change removes one row instead of resetting all
		// in: four stepped frames out of its tail; going: three back into it (dropT); the rest jump (no glide)
		add: Transition {
			NumberAnimation { property: "popT"; from: 0; to: 1; duration: 4 * 45 }
		}
		delegate: Item {
			id: bub
			required property var modelData
			required property int index
			readonly property var e: modelData
			// grows from and shrinks into the tail (its tip: 294, -12)
			transform: Scale { origin.x: 294; origin.y: -12; xScale: bub.pop; yScale: bub.pop }
			// the frames: in (popT 0..1: .4, 1.1, .96, 1) and out (dropT 0..1: .75, .5, .25, then gone)
			property real popT: 1
			property real dropT: 0
			// going (the host's mark): back into the tail (exitMs)
			readonly property bool going: feed.host?.going.includes(e.id) ?? false
			NumberAnimation on dropT { id: dropAnim; running: false; from: 0; to: 1; duration: feed.exitMs }
			onGoingChanged: if (going) dropAnim.start()
			readonly property real pop: dropT > 0 ? [1, 0.75, 0.5, 0.25][Math.min(3, Math.floor(dropT * 4))]
				: Style.step(Style.deskPop, popT)
			opacity: dropT >= 1 ? 0 : 1
			width: 350
			height: body.height
			// the sticker: slapped on 220 ms after the bubble lands, on the newest only
			property bool landed: false
			Timer {
				interval: 220
				running: true
				onTriggered: bub.landed = true
			}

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
								// the kit's mail pictogram (ICONS.mail, 12 × 12 dots), white, drawn as cells
								Shape {
									anchors.centerIn: parent
									width: 12
									height: 12
									preferredRendererType: Shape.CurveRenderer
									ShapePath {
										strokeWidth: -1
										fillColor: Style.white
										PathSvg { path: "M0 2h12v1h-12zM0 3h2v1h-2zM10 3h2v1h-2zM0 4h1v1h-1zM2 4h1v1h-1zM9 4h1v1h-1zM11 4h1v1h-1zM0 5h1v1h-1zM3 5h1v1h-1zM8 5h1v1h-1zM11 5h1v1h-1zM0 6h1v1h-1zM4 6h1v1h-1zM7 6h1v1h-1zM11 6h1v1h-1zM0 7h1v1h-1zM5 7h2v1h-2zM11 7h1v1h-1zM0 8h1v1h-1zM11 8h1v1h-1zM0 9h12v1h-12z" }
									}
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

					// the body: the sender's icon (a white keitai tile, 40 px, the icon 32 px), then the summary
					// and the body (kit p: 500 14px/1.6)
					Row {
						width: parent.width
						spacing: 12
						Rectangle {
							visible: bub.e.iconSrc !== ""
							width: 40
							height: 40
							radius: 12
							color: Style.white
							border.width: 1
							border.color: Style.chrome3
							// asked for big: there the theme has the full-colour app icon (its small sizes are light
							// symbolic ones, made for dark backgrounds, which vanish on the white tile)
							Image {
								anchors.centerIn: parent
								width: 32
								height: 32
								sourceSize: Qt.size(64, 64)
								smooth: true
								source: bub.e.iconSrc
							}
						}
						Column {
							width: parent.width - (bub.e.iconSrc !== "" ? 40 + parent.spacing : 0)
							spacing: 8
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
					}
					// a picture (a screenshot, an image hint): in a white keitai photo frame, at most
					// the bubble's width and 160 tall
					Rectangle {
						visible: bub.e.imageSrc !== "" && pic.status === Image.Ready
						width: Math.min(parent.width, pic.paintedWidth + 6)
						height: pic.paintedHeight + 6
						radius: 9
						color: Style.white
						border.width: 1
						border.color: Style.chrome3
						Image {
							id: pic
							x: 3
							y: 3
							width: parent.parent.width - 6
							height: 160
							fillMode: Image.PreserveAspectFit
							horizontalAlignment: Image.AlignLeft
							asynchronous: true
							source: bub.e.imageSrc
							sourceSize.width: 640
						}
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
				// the tail opens into the bubble: paper over the border where its base meets it (no line
				// across the notch), the tail's outline running on into the border
				Rectangle {
					x: 284
					y: 0
					width: 20
					height: 3
					color: Style.paper
				}
			}

			// the NEW! sticker on the newest: yellow pill, sun text, turned -12 degrees, over the corner
			Item {
				id: sticker
				// slapped on in four stepped frames (bigger, past it, back, still), tilting as it lands
				property real on: bub.landed && bub.index === 0 ? 1 : 0
				Behavior on on { NumberAnimation { duration: 4 * 45 } }
				readonly property int f: Math.min(4, Math.floor(on * 4.999))
				visible: f > 0
				scale: [0, 1.5, 0.85, 1.1, 1][f]
				x: -16
				y: -14
				width: stickerText.implicitWidth + 24
				height: 28
				rotation: [-40, -30, -6, -14, -12][f]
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
				enabled: !bub.going
				acceptedButtons: Qt.LeftButton | Qt.RightButton
				onClicked: m => m.button === Qt.RightButton ? feed.host.dismiss(bub.e) : feed.host.click(bub.e)
			}
		}
	}
}
