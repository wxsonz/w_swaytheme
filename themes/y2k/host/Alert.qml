// Alert: Neo-Y2K's alert pill (kit .alertbar; specs/host.md "Neo-Y2K"): a critical notification as a red
// jelly pill centred at the screen's foot: a white "!" disc, then its summary in an LCD box that marquees
// one dot per 100 ms while the alert is up (90 steps, as the kit's steps(90)). It hangs at the top
// centre under the bar (the owner, 2026-12-13: not at the foot): it drops down from under the bar in
// stepped frames (45 ms each, past its place and back), its "!" wiggles once in steps, and it goes
// back up in steps when it goes. Click: go there; right click: dismiss.
import QtQuick

Item {
	id: pill
	property var host: null
	readonly property string edges: "top"
	readonly property int margin: 0
	readonly property int marginTop: Style.barHeight      // the window from the bar's foot down
	// the alert on screen: the last one stays drawn while it drops away
	readonly property var live: host?.alerting ?? null
	property var e: null
	property bool leaving: false
	readonly property Item hitItem: body
	onLiveChanged: {
		if (live) {
			e = live;
			leaving = false;
			riseAnim.restart();
			wiggle.restart();
		} else if (e) {
			leaving = true;
			dropAnim.restart();
		}
	}
	// 0: up out of sight (under the bar), 1: down in its place
	property real rise: 0
	NumberAnimation on rise { id: riseAnim; running: false; from: 0; to: 1; duration: 5 * 45 }
	SequentialAnimation {
		id: dropAnim
		NumberAnimation { target: pill; property: "rise"; to: 0; duration: 3 * 45 }
		ScriptAction { script: { pill.leaving = false; pill.e = null; } }
	}
	readonly property int boxW: 320
	// the marquee's step, 0 to 89; it restarts with each alert
	property int tick: 0
	onEChanged: tick = 0
	implicitWidth: 372
	implicitHeight: 12 + 38 + 14          // 12 px under the bar, the pill, room for the overshoot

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
		// the frames: up under the bar, down past its place, back, there (up again in the same steps)
		y: 12 + [-80, -40, 6, -3, 0][Math.min(4, Math.floor(pill.rise * 4.999))]
		radius: 19
		border.width: 2
		border.color: Style.white
		gradient: Jelly { cs: Style.redCs }

		// the "!" disc: white, the sun glyph; it wiggles once as the pill lands
		Rectangle {
			x: 4
			y: 4
			width: 26
			height: 26
			radius: 13
			color: Style.white
			SequentialAnimation on rotation {
				id: wiggle
				running: false
				PauseAnimation { duration: 5 * 45 }
				PropertyAction { value: -18 }
				PauseAnimation { duration: 45 }
				PropertyAction { value: 14 }
				PauseAnimation { duration: 45 }
				PropertyAction { value: -8 }
				PauseAnimation { duration: 45 }
				PropertyAction { value: 0 }
			}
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
