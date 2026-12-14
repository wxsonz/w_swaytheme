// Alert: w-98's tape (kit .tape, specs/w98.md "## Notifications"): a critical notification as a 24 px
// alert strip across the screen's foot: the app's code in a lo word box with alert text, the summary in
// lo telop, then 45-degree chevrons of lo to the end. It runs in from the left in 8 px steps, and
// its chevrons crawl one stripe (16 px) every 250 ms while it is up, as a hazard tape would; when it
// goes, it runs out to the right. Click: go there; right click: dismiss.
import QtQuick
import QtQuick.Shapes
import qs.shared

Item {
	id: tape
	property var host: null
	readonly property string edges: "bottom left right"
	readonly property int margin: 0
	// the alert on screen: the last one stays drawn while it runs out
	readonly property var live: host?.alerting ?? null
	property var e: null
	property bool leaving: false
	readonly property Item hitItem: strip
	onLiveChanged: {
		if (live) {
			e = live;
			leaving = false;
			runIn.restart();
		} else if (e) {
			leaving = true;
			runOut.restart();
		}
	}
	// 0..1 across the screen, shown in 8 px steps
	property real run: 1
	NumberAnimation on run { id: runIn; running: false; from: 0; to: 1; duration: 260 }
	SequentialAnimation {
		id: runOut
		NumberAnimation { target: tape; property: "run"; to: 2; duration: 220 }
		ScriptAction { script: { tape.leaving = false; tape.e = null; tape.run = 1; } }
	}
	// the crawl: one stripe every 250 ms while it is up
	property int crawl: 0
	Timer {
		interval: 250
		repeat: true
		running: tape.e !== null && !tape.leaving
		onTriggered: tape.crawl = (tape.crawl + 1) % 2
	}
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
		id: strip
		width: parent.width
		height: parent.height
		x: Math.round((tape.run - 1) * parent.width / 8) * 8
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
				x: tape.crawl * 8 - 8
				width: parent.width + 16
				height: parent.height
				preferredRendererType: Shape.CurveRenderer
				ShapePath {
					strokeWidth: -1
					fillColor: Style.lo
					PathSvg { path: tape.chevronPath(chevrons.width + 16) }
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
