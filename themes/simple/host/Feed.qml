// Feed: simple's notification popups, copied from its mako config (themes/simple/mako/config): top
// centre, 380 wide, newest on top, four at most, grouped as "app · N". Each: the icon at the left, then
// the app (small, dim), the summary (bold) and the body (markup on). Click: go there; right click:
// dismiss. Quiet motion: a new card eases down into place and fades in, the others make room, one
// that goes fades out upward.
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.shared

Item {
	id: feed
	property var host: null
	readonly property string edges: "top"
	readonly property int margin: 16
	readonly property int maxVisible: 4
	readonly property int timeoutMs: 5000
	// a fixed size (the motion never resizes the window); the pointer only on the cards (hitItem)
	implicitWidth: 380
	implicitHeight: 4 * 160 + 3 * 8
	readonly property Item hitItem: hit
	Item { id: hit; width: col.width; height: col.contentHeight }
	readonly property int exitMs: 180       // a going card's fade (the host keeps it shown that long)

	ListView {
		id: col
		width: 380
		// a fixed height, never contentHeight: a list that shrinks as a row leaves hides that row at once,
		// and its exit never plays (the owner saw them pop out); the pointer takes `hit`, the rows' height
		height: feed.implicitHeight
		interactive: false
		spacing: 8
		model: ScriptModel { values: feed.host?.shown ?? []; objectProp: "id" }   // by id: a change removes one row instead of resetting all
		add: Transition {
			NumberAnimation { property: "y"; from: -12; duration: 220; easing.type: Easing.OutCubic }
			NumberAnimation { property: "appear"; from: 0; to: 1; duration: 200; easing.type: Easing.OutCubic }
		}
		displaced: Transition {
			NumberAnimation { property: "y"; duration: 220; easing.type: Easing.OutCubic }
		}
		delegate: Rectangle {
			id: card
			required property var modelData
			readonly property var e: modelData
			readonly property bool low: e.low
			// in: `appear` (the add transition); going (the host's mark): fades out (exitMs)
			property real appear: 1
			property real fade: 0
			readonly property bool going: feed.host?.going.includes(e.id) ?? false
			NumberAnimation on fade { id: fadeAnim; running: false; to: 1; duration: feed.exitMs; easing.type: Easing.InCubic }
			onGoingChanged: if (going) fadeAnim.start()
			opacity: appear * (1 - fade)
			// mako's one icon: the picture if there is one (a screenshot), else the icon
			readonly property string iconSrc: e.imageSrc || e.iconSrc
			readonly property color ink: low ? Hue.ksub : Style.text

			width: 380
			height: content.implicitHeight + 2 * (2 + 14)
			radius: 10
			color: e.critical ? Hue.alpha(Hue.mix(Style.bg, Style.red, 0.12), 0.95) : Hue.alpha(Style.bg, 0.95)
			border {
				width: 2
				color: e.critical ? Style.red : Hue.alpha(Hue.kmut, low ? 0.4 : 0.6)
			}

			Row {
				id: content
				x: 2 + 16
				y: 2 + 14
				spacing: 12

				// the icon: 48 at most, radius 8 (mako's icon-border-radius)
				Item {
					visible: card.iconSrc !== ""
					width: visible ? 48 : 0
					height: 48
					ClippingRectangle {
						anchors.fill: parent
						radius: 8
						color: "transparent"
						IconImage {
							anchors.fill: parent
							source: card.iconSrc
						}
					}
				}

				Column {
					width: 380 - 2 * (2 + 16) - (card.iconSrc !== "" ? 48 + 12 : 0)
					Text {
						width: parent.width
						text: card.e.count > 1 ? card.e.app + " · " + card.e.count : card.e.app
						elide: Text.ElideRight
						textFormat: Text.PlainText
						color: Hue.alpha(card.ink, 0.6)
						font { family: Style.font; pointSize: 9 }
					}
					Text {
						width: parent.width
						text: card.e.summary
						wrapMode: Text.Wrap
						maximumLineCount: 2
						elide: Text.ElideRight
						textFormat: Text.StyledText
						color: card.ink
						font { family: Style.font; pointSize: 11; bold: true }
					}
					Text {
						width: parent.width
						visible: card.e.body !== ""
						text: card.e.body
						wrapMode: Text.Wrap
						maximumLineCount: 3
						elide: Text.ElideRight
						textFormat: Text.StyledText
						color: card.ink
						font { family: Style.font; pointSize: 11 }
					}
				}
			}

			MouseArea {
				anchors.fill: parent
				enabled: !card.going
				acceptedButtons: Qt.LeftButton | Qt.RightButton
				onClicked: m => m.button === Qt.RightButton ? feed.host.dismiss(card.e) : feed.host.click(card.e)
			}
		}
	}
}
