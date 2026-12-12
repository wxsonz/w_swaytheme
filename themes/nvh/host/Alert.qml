// Alert: NVH's wall (kit .wallert): a critical notification as a signal strip across the screen's
// foot: the app's code on an ink block with a 16 px slant, then its summary repeated, solid and
// outline in turn, cropped by the strip (never shrunk). Still: no ticker. Click: go there; right
// click: dismiss.
import QtQuick

Item {
	id: wall
	property var host: null
	readonly property string edges: "bottom left right"
	readonly property int margin: 0
	readonly property var e: host?.alerting ?? null
	implicitWidth: 1
	implicitHeight: 34

	Rectangle {
		anchors.fill: parent
		color: Style.sig
		clip: true
		Row {
			height: parent.height
			// the code on ink, its right edge cut at a slant
			Item {
				width: big.implicitWidth + 34
				height: parent.height
				Canvas {
					anchors.fill: parent
					onPaint: {
						const c = getContext("2d");
						c.reset();
						c.fillStyle = Style.inkFixed;
						c.beginPath();
						c.moveTo(0, 0);
						c.lineTo(width, 0);
						c.lineTo(width - 16, height);
						c.lineTo(0, height);
						c.fill();
					}
				}
				Text {
					id: big
					x: 12
					anchors.verticalCenter: parent.verticalCenter
					text: wall.e?.code ?? ""
					color: Style.paperFixed
					font { family: Style.arch; variableAxes: Style.wide; weight: 900; italic: true; pixelSize: 22; capitalization: Font.AllUppercase }
				}
			}
			// the summary, solid and outline in turn, as many as the strip holds and one more
			Row {
				height: parent.height
				leftPadding: 10
				spacing: 14
				Repeater {
					model: 12
					Text {
						required property int index
						anchors.verticalCenter: parent.verticalCenter
						text: wall.e?.summary ?? ""
						color: index % 2 ? "transparent" : Style.sigText
						style: index % 2 ? Text.Outline : Text.Normal
						styleColor: Style.sigText
						font { family: Style.arch; variableAxes: Style.cond; weight: 900; pixelSize: 24; capitalization: Font.AllUppercase }
					}
				}
			}
		}
	}
	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.LeftButton | Qt.RightButton
		onClicked: m => m.button === Qt.RightButton ? wall.host.dismiss(wall.e) : wall.host.click(wall.e)
	}
}
