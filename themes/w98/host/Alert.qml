// Alert: w-98's tape (kit .tape, specs/w98.md "## Notifications"): a critical notification as a 24 px
// alert strip across the screen's foot: the app's code in a lo word box with alert text, the summary in
// lo telop, then 45-degree chevrons of lo to the end. Still: no motion. Click: go there; right click: dismiss.
import QtQuick
import QtQuick.Shapes
import qs.shared

Item {
	id: tape
	property var host: null
	readonly property string edges: "bottom left right"
	readonly property int margin: 0
	readonly property var e: host?.alerting ?? null
	implicitWidth: 1
	implicitHeight: 24

	// the chevrons: lo stripes 8 px wide, 16 px apart, slanted 45 degrees up to the right
	function chevronPath(w: real): string {
		let d = "";
		for (let x = -24; x < w; x += 16)
			d += "M" + x + " 24L" + (x + 8) + " 24L" + (x + 32) + " 0L" + (x + 24) + " 0Z";
		return d;
	}

	Rectangle {
		anchors.fill: parent
		color: Style.alert
		clip: true
		Row {
			id: words
			height: parent.height
			leftPadding: 8
			spacing: 16
			// the word box: the code in alert on lo, 8 px padding
			Rectangle {
				height: parent.height
				width: word.implicitWidth + 16
				color: Style.lo
				Text {
					id: word
					anchors.centerIn: parent
					text: tape.e?.code ?? ""
					color: Style.alert
					font { family: Style.telop; weight: Font.Bold; pixelSize: 16; letterSpacing: 1.92; capitalization: Font.AllUppercase }
					verticalAlignment: Text.AlignVCenter
				}
			}
			Text {
				id: summary
				height: parent.height
				text: tape.e?.summary ?? ""
				color: Style.lo
				font { family: Style.telop; weight: Font.Bold; pixelSize: 16; letterSpacing: 1.92; capitalization: Font.AllUppercase }
				verticalAlignment: Text.AlignVCenter
			}
		}
		// the chevron fill to the end
		Item {
			id: chevrons
			x: Math.min(parent.width, words.width)
			width: Math.max(0, parent.width - x)
			height: parent.height
			clip: true
			Shape {
				anchors.fill: parent
				preferredRendererType: Shape.CurveRenderer
				ShapePath {
					strokeWidth: -1
					fillColor: Style.lo
					PathSvg { path: tape.chevronPath(chevrons.width) }
				}
			}
		}
	}
	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.LeftButton | Qt.RightButton
		onClicked: m => m.button === Qt.RightButton ? tape.host.dismiss(tape.e) : tape.host.click(tape.e)
	}
}
