// Feed: w-98's toasts (kit .toast, specs/w98.md "## Notifications"): 360 wide plates under the bar, top
// right, newest on top, three at most. Each: a title row (報 NOTIFY, the app's code and count), the icon
// box, the app in telop accent, then the summary and body in DotGothic16; the ▼ prompt blinks in
// steps while the toast is up. Arrival: the plate steps in from the right in 8 px steps, no wipe.
// Click: go there; right click: dismiss.
import QtQuick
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
	implicitWidth: 360
	implicitHeight: col.implicitHeight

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

	Column {
		id: col
		width: feed.implicitWidth
		spacing: 8

		Repeater {
			model: feed.host?.shown ?? []
			Item {
				id: toast
				required property var modelData
				readonly property var e: modelData
				// the arrival: three 8 px steps in from the right, 40 ms each (none when it is old)
				property int step: 3
				width: 360
				height: plate.height
				x: (3 - step) * 8
				Timer {
					interval: 40
					repeat: true
					running: toast.step < 3
					onTriggered: toast.step += 1
				}
				Component.onCompleted: if (Date.now() - e.at < 250) step = 0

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
							height: Math.max(32, words.height) + 16 + 20

							// the icon box (32 × 32): the app's icon, or a stand-in square
							Rectangle {
								id: iconBox
								x: 8
								y: 8
								width: 32
								height: 32
								color: Style.plate2
								IconImage {
									anchors.fill: parent
									visible: source !== ""
									source: toast.e.icon ? Quickshell.iconPath(toast.e.icon, true) : ""
								}
								Text {
									anchors.centerIn: parent
									visible: !toast.e.icon
									text: "*"
									color: Style.ink
									font { family: Style.font; pixelSize: 16 }
								}
							}

							Column {
								id: words
								x: 52
								y: 8
								width: parent.width - 52 - 8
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
									text: toast.e.body
									color: Style.ink
									wrapMode: Text.Wrap
									maximumLineCount: 3
									elide: Text.ElideRight
									textFormat: Text.StyledText
									font { family: Style.font; pixelSize: 16 }
									lineHeight: 20
									lineHeightMode: Text.FixedHeight
								}
							}

							// the prompt: accent, bottom right, blinking while the toast is up
							Text {
								anchors { right: parent.right; rightMargin: 8; bottom: parent.bottom; bottomMargin: 4 }
								visible: feed.blinkOn
								text: "▼"
								color: Style.accent
								font { family: Style.glyphs; pixelSize: 12 }
							}
						}
					}
				}
				MouseArea {
					anchors.fill: parent
					acceptedButtons: Qt.LeftButton | Qt.RightButton
					onClicked: m => m.button === Qt.RightButton ? feed.host.dismiss(toast.e) : feed.host.click(toast.e)
				}
			}
		}
	}
}
