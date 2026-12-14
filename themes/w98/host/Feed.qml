// Feed: w-98's toasts (kit .toast; specs/host.md "w-98"): notifications as plates top right, newest on
// top, three at most. A PC-98 text box: a new plate draws itself downward in 8 px steps, then its
// message types out character by character, then the ▼ prompt shows and blinks in 1 s steps; a
// plate that goes rolls back up in steps. Click: go there; right click: dismiss.
import QtQuick
import Quickshell
import Quickshell
import Quickshell.Widgets
import qs.shared

Item {
	id: feed
	property var host: null
	readonly property string edges: "top right"
	readonly property int margin: 8
	readonly property int marginTop: Style.barHeight + Style.popGap
	readonly property int maxVisible: 3
	readonly property int timeoutMs: 5000
	// a fixed size (the motion never resizes the window); the pointer only on the plates (hitItem)
	implicitWidth: 360
	implicitHeight: 3 * 150 + 2 * 8 + 2 * 160         // room for pictures (the window is see-through, masked)
	readonly property Item hitItem: hit
	Item { id: hit; width: col.width; height: col.contentHeight }
	readonly property int exitMs: 160       // a going plate's exit (the host keeps it shown that long)

	// the ▼ prompt's blink: on for one step, off for one, 1000 ms each; runs only while a toast is up
	property bool blinkOn: true
	Timer {
		interval: 1000
		repeat: true
		running: (feed.host?.shown.length ?? 0) > 0
		onTriggered: feed.blinkOn = !feed.blinkOn
	}

	component Mono: Text {
		color: Style.dim
		font { family: Style.mono; pixelSize: 12; letterSpacing: 0.24 }
		verticalAlignment: Text.AlignVCenter
	}
	component Telop: Text {
		color: Style.ink
		font { family: Style.telop; weight: Font.Bold; pixelSize: 14; letterSpacing: 1.12; capitalization: Font.AllUppercase }
		verticalAlignment: Text.AlignVCenter
	}

	ListView {
		id: col
		width: feed.implicitWidth
		// a fixed height, never contentHeight: a list that shrinks as a row leaves hides that row at once,
		// and its exit never plays (the owner saw them pop out); the pointer takes `hit`, the rows' height
		height: feed.implicitHeight
		interactive: false
		spacing: 8
		model: ScriptModel { values: feed.host?.shown ?? []; objectProp: "id" }   // by id: a change removes one row instead of resetting all
		displaced: Transition {
			NumberAnimation { property: "y"; duration: 120 }
		}
		delegate: Item {
			id: toast
			required property var modelData
			readonly property var e: modelData
			// the drawing: 0..1, shown in 8 px steps from the top; then the typing, one character
			// per 14 ms (at most 600 ms), then the prompt
			property real drawn: 1
			property int typed: 100000
			readonly property string plain: (e.body ?? "").replace(/<[^>]*>/g, "")
			readonly property bool typing: typed < plain.length
			width: 360
			height: Math.max(8, Math.ceil(drawn * plate.height / 8) * 8)
			clip: true
			NumberAnimation on drawn { id: drawAnim; running: false; from: 0; to: 1; duration: 150 }
			// going (the host's mark): rolls back up in 8 px steps, then shows nothing (exitMs)
			readonly property bool going: feed.host?.going.includes(e.id) ?? false
			NumberAnimation on drawn { id: undrawAnim; running: false; to: 0; duration: feed.exitMs }
			onGoingChanged: if (going) { drawAnim.stop(); undrawAnim.start(); }
			opacity: going && drawn <= 0 ? 0 : 1
			NumberAnimation on typed { id: typeAnim; running: false; from: 0; to: toast.plain.length; duration: Math.min(600, toast.plain.length * 14) }
			Component.onCompleted: {
				if (Date.now() - e.at < 250) {
					drawn = 0;
					typed = 0;
					drawAnim.start();
					typeTimer.start();
				}
			}
			// the typing starts once the plate is drawn
			Timer {
				id: typeTimer
				interval: 170
				onTriggered: typeAnim.start()
			}

			Rectangle {
				id: plate
				width: parent.width
				height: frame.height + 4
				color: Style.plate
				Bevel {}
				Column {
					id: frame
					x: 2
					y: 2
					width: plate.width - 4

					// the title row: 報 and NOTIFY on the left, the code and count at the right
					Item {
						width: parent.width
						height: 24
						Rectangle { anchors.fill: parent; color: Style.plate2 }
						Rectangle {
							anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
							height: 1
							color: Style.lo
						}
						Row {
							x: 8
							height: parent.height
							spacing: 8
							Text {
								height: parent.height
								text: "報"
								color: Style.accent
								font { family: Style.font; pixelSize: 16 }
								verticalAlignment: Text.AlignVCenter
							}
							Telop { height: parent.height; text: "Notify" }
						}
						Mono {
							anchors { right: parent.right; rightMargin: 8 }
							height: parent.height
							text: toast.e.code + (toast.e.count > 1 ? " ×" + toast.e.count : "")
						}
					}

					// the body: the icon box at 8, the words after 12; the prompt under them, at the right
					Item {
						width: parent.width
						height: Math.max(48, words.height) + 16 + 20

						// the icon box (48 × 48; the kit draws 32, the owner found that small): the app's icon, or a stand-in square
						Rectangle {
							id: iconBox
							x: 8
							y: 8
							width: 48
							height: 48
							color: Style.plate2
							IconImage {
								anchors.fill: parent
								visible: source !== ""
								source: toast.e.iconSrc
							}
							Text {
								anchors.centerIn: parent
								visible: toast.e.iconSrc === ""
								text: "*"
								color: Style.ink
								font { family: Style.font; pixelSize: 16 }
							}
						}

						Column {
							id: words
							x: 68
							y: 8
							width: parent.width - 68 - 8
							Telop {
								width: parent.width
								height: 20
								text: toast.e.app || toast.e.summary
								color: Style.accent
								font.pixelSize: 13
								font.letterSpacing: 1.04
								elide: Text.ElideRight
							}
							Text {
								width: parent.width
								text: toast.e.app ? toast.e.summary : ""
								visible: text !== ""
								color: Style.ink
								elide: Text.ElideRight
								textFormat: Text.PlainText
								font { family: Style.font; pixelSize: 16 }
								lineHeight: 20
								lineHeightMode: Text.FixedHeight
							}
							Text {
								width: parent.width
								visible: toast.e.body !== ""
								text: toast.typing ? toast.plain.slice(0, toast.typed) : toast.e.body
								color: Style.ink
								wrapMode: Text.Wrap
								maximumLineCount: 3
								elide: Text.ElideRight
								textFormat: Text.StyledText
								font { family: Style.font; pixelSize: 16 }
								lineHeight: 20
								lineHeightMode: Text.FixedHeight
							}
							// a picture (a screenshot, an image hint): sunk in a 2 px bevel, at most 140 tall
							Item {
								visible: toast.e.imageSrc !== "" && pic.status === Image.Ready
								width: Math.min(parent.width, pic.paintedWidth + 4)
								height: visible ? pic.paintedHeight + 4 + 8 : 0
								Rectangle {
									y: 8
									width: parent.width
									height: parent.height - 8
									color: Style.lo
									Bevel { sunken: true }
									Image {
										id: pic
										x: 2
										y: 2
										width: toast.width - 68 - 8 - 4
										height: 140
										fillMode: Image.PreserveAspectFit
										horizontalAlignment: Image.AlignLeft
										asynchronous: true
										source: toast.e.imageSrc
										sourceSize.width: 640
									}
								}
							}
						}

						// the prompt: accent, bottom right, blinking while the toast is up
						Text {
							anchors { right: parent.right; rightMargin: 8; bottom: parent.bottom; bottomMargin: 4 }
							visible: feed.blinkOn && !toast.typing && toast.drawn >= 1
							text: "▼"
							color: Style.accent
							font { family: Style.glyphs; pixelSize: 12 }
						}
					}
				}
			}
			MouseArea {
				anchors.fill: parent
				enabled: !toast.going
				acceptedButtons: Qt.LeftButton | Qt.RightButton
				onClicked: m => m.button === Qt.RightButton ? feed.host.dismiss(toast.e) : feed.host.click(toast.e)
			}
		}
	}
}
