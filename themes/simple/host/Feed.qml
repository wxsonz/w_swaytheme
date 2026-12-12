// Feed: simple's notification popups, copied from its mako config (themes/simple/mako/config): top
// centre, 380 wide, newest on top, four at most, grouped as "app · N". Each: the icon at the left, then
// the app (small, dim), the summary (bold) and the body (markup on). Click: go there; right click:
// dismiss. No motion.
import QtQuick
import QtQuick.Effects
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
	implicitWidth: 380
	implicitHeight: col.implicitHeight

	Column {
		id: col
		width: 380
		spacing: 8

		Repeater {
			model: feed.host?.shown ?? []
			Rectangle {
				id: card
				required property var modelData
				readonly property var e: modelData
				readonly property bool low: e.n.urgency === NotificationUrgency.Low
				readonly property string iconSrc: e.image ? e.image
					: (e.icon ? Quickshell.iconPath(e.icon, true) : "")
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
						IconImage {
							id: icon
							anchors.fill: parent
							source: card.iconSrc
							visible: false
						}
						Rectangle {
							id: iconMask
							anchors.fill: parent
							radius: 8
							visible: false
						}
						MultiEffect {
							anchors.fill: parent
							source: icon
							maskEnabled: true
							maskSource: iconMask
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
					acceptedButtons: Qt.LeftButton | Qt.RightButton
					onClicked: m => m.button === Qt.RightButton ? feed.host.dismiss(card.e) : feed.host.click(card.e)
				}
			}
		}
	}
}
