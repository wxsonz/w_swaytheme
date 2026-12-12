// Alert: Neo-Y2K's alert pill (kit .alertbar; specs/host.md "Neo-Y2K"): a critical notification as a red
// jelly pill centred at the screen's foot: a white "!" disc, then its summary in an LCD box that marquees
// one dot per 100 ms while the alert is up (90 steps, as the kit's steps(90)). Click: go there; right
// click: dismiss.
import QtQuick

Item {
	id: pill
	property var host: null
	readonly property string edges: "bottom"
	readonly property int margin: 18
	readonly property var e: host?.alerting ?? null
	readonly property int boxW: 320
	// the marquee's step, 0 to 89; it restarts with each alert
	property int tick: 0
	onEChanged: tick = 0
	implicitWidth: 372
	implicitHeight: 38

	component Jelly: Gradient {
		required property var cs
		GradientStop { position: 0; color: cs[0] }
		GradientStop { position: 0.46; color: cs[1] }
		GradientStop { position: 0.54; color: cs[2] }
		GradientStop { position: 1; color: cs[3] }
	}

	// runs only while an alert is up
	Timer {
		interval: 100
		repeat: true
		running: pill.e !== null
		onTriggered: pill.tick = (pill.tick + 1) % 90
	}

	// the drop: 3 px down and to the right
	Rectangle {
		x: 3
		y: 3
		width: body.width
		height: body.height
		radius: 19
		color: Style.drop
	}
	Rectangle {
		id: body
		width: 372
		height: 38
		radius: 19
		border.width: 2
		border.color: Style.white
		gradient: Jelly { cs: Style.redCs }

		// the "!" disc: white, the sun glyph
		Rectangle {
			x: 4
			y: 4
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

		// the LCD box: 320 by 22, the summary in DotGothic16 moving from the box's right edge to its left
		Rectangle {
			x: 40
			y: 8
			width: pill.boxW
			height: 22
			radius: 4
			color: Style.lcd
			border.width: 1
			border.color: Style.chrome4
			clip: true
			Text {
				id: msg
				y: 1
				height: 20
				verticalAlignment: Text.AlignVCenter
				x: pill.boxW - pill.tick / 90 * (pill.boxW + msg.implicitWidth)
				text: pill.e?.summary ?? ""
				color: Style.lcdInk
				font { family: Style.dot; pixelSize: 16 }
			}
		}
	}

	MouseArea {
		anchors.fill: body
		acceptedButtons: Qt.LeftButton | Qt.RightButton
		onClicked: m => {
			if (!pill.e) return;
			m.button === Qt.RightButton ? pill.host.dismiss(pill.e) : pill.host.click(pill.e);
		}
	}
}
