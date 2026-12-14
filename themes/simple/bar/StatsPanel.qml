// StatsPanel: simple's copy of the shared stats panel (shared/StatsPanel.qml), in simple's look. Like Audio.qml, a see-through layer
// over the screen holds it: a click outside, Esc or another click on the item closes it. While it shows, Stats reads every second. The three buttons (or the
// keys 1 2 3, ← →) set the power profile.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
	id: pop
	required property var bar
	screen: bar.screen
	visible: false
	color: "transparent"
	anchors { top: true; bottom: true; left: true; right: true }
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.namespace: "sway-bar-stats"
	WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
	onVisibleChanged: Stats.watchers += visible ? 1 : -1

	property int x0: 0
	function toggle(x: int): void {
		if (visible) {
			visible = false;
			return;
		}
		x0 = x;
		visible = true;
		box.forceActiveFocus();
	}

	// qs -p ~/.config/sway/bar ipc call stats-<output> toggle   (opens at the right edge)
	IpcHandler {
		target: "stats-" + pop.screen.name
		function toggle(): void { pop.toggle(-1); }
	}

	readonly property int w: 320
	readonly property color line: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.18)
	function deg(c: int): string { return c + " °C"; }

	component T: Text {
		color: Theme.text
		font { family: Theme.font; weight: Theme.weight; pointSize: Theme.size }
		verticalAlignment: Text.AlignVCenter
		elide: Text.ElideRight
	}
	component Head: T {
		width: pop.w
		height: 26
		color: Theme.dim
	}
	// one reading: its name, a meter when it has a scale (0..1), its value at the right
	component Line: Item {
		id: ln
		property string label
		property string value
		property real meter: -1
		property bool hot: false
		width: pop.w
		height: 24
		T { width: 84; height: parent.height; text: ln.label; color: Theme.dim }
		Item {
			visible: ln.meter >= 0
			x: 92
			width: 96
			height: parent.height
			Rectangle {
				anchors.verticalCenter: parent.verticalCenter
				width: parent.width
				height: 4
				color: pop.line
			}
			Rectangle {
				anchors.verticalCenter: parent.verticalCenter
				width: parent.width * Math.max(0, Math.min(1, ln.meter))
				height: 4
				color: ln.hot ? Theme.red : Theme.accent
				Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
			}
		}
		T {
			anchors.right: parent.right
			width: parent.width - (ln.meter >= 0 ? 196 : 92)
			height: parent.height
			horizontalAlignment: Text.AlignRight
			text: ln.value
			color: ln.hot ? Theme.red : Theme.text
		}
	}

	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.AllButtons
		onPressed: pop.visible = false
	}

	Rectangle {
		id: box
		x: pop.x0 < 0 ? pop.width - width - 4 : Math.max(4, Math.min(pop.width - width - 4, pop.x0 - width / 2))
		y: pop.bar.height
		width: pop.w + 24
		height: col.implicitHeight + 24
		color: Theme.bg
		border { color: pop.line; width: 1 }
		focus: true
		Keys.onPressed: e => {
			if (e.key === Qt.Key_Escape) pop.visible = false;
			else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_3) Stats.setProfile(e.key - Qt.Key_1);
			else if (e.key === Qt.Key_Left) Stats.setProfile(Stats.profile - 1);
			else if (e.key === Qt.Key_Right) Stats.setProfile(Stats.profile + 1);
			else return;
			e.accepted = true;
		}
		MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

		Column {
			id: col
			x: 12
			y: 12
			spacing: 2

			Head { text: "power" }
			Row {
				spacing: 4
				Repeater {
					model: Stats.codes
					MouseArea {
						id: pick
						required property string modelData
						required property int index
						readonly property bool on: Stats.profile === index
						width: (pop.w - 8) / 3
						height: 26
						hoverEnabled: true
						onClicked: Stats.setProfile(index)
						Rectangle {
							anchors.fill: parent
							color: pick.on ? Theme.accent : pick.containsMouse ? Theme.hover : "transparent"
							border { color: pick.on ? Theme.accent : pop.line; width: 1 }
						}
						T {
							anchors.fill: parent
							horizontalAlignment: Text.AlignHCenter
							text: pick.modelData
							color: pick.on ? Theme.accentText : Theme.text
						}
					}
				}
			}
			Item { width: 1; height: 4 }
			Line { label: "source"; value: Stats.onAc ? "mains" : "battery" }
			Line { visible: Stats.watts >= 0; label: "draw"; value: Stats.watts.toFixed(1) + " W" }
			Line {
				visible: Battery.present
				label: "battery"
				meter: Battery.percent / 100
				hot: Battery.percent <= 15 && !Battery.charging
				value: Battery.percent + " %" + (Battery.left ? "  ·  " + Battery.left : "")
			}
			Line {
				visible: Stats.health >= 0
				label: "health"
				value: Stats.health + " %" + (Stats.cycles > 0 ? "  ·  " + Stats.cycles + " cycles" : "")
			}

			Item { width: 1; height: 8 }
			Head { text: "cpu" }
			Line { visible: Stats.load >= 0; label: "load"; meter: Stats.load; value: Math.round(Stats.load * 100) + " %" }
			Line {
				visible: Stats.ghz >= 0
				label: "clock"
				meter: Stats.capGhz > 0 ? Stats.ghz / Stats.capGhz : -1
				value: Stats.ghz.toFixed(2) + (Stats.capGhz > 0 ? " / " + Stats.capGhz.toFixed(2) : "") + " GHz"
			}
			Line { visible: Stats.temp >= 0; label: "temp"; meter: (Stats.temp - 30) / 65; hot: Stats.temp >= 85; value: pop.deg(Stats.temp) }
			Line { visible: Stats.pkgWatts >= 0; label: "package"; value: Stats.pkgWatts.toFixed(1) + " W" }

			Item { width: 1; height: 8; visible: Stats.fans.length > 0 }
			Head { text: "fans"; visible: Stats.fans.length > 0 }
			Repeater {
				model: Stats.fans
				Line {
					required property var modelData
					label: modelData.l.replace(/_?fan_?/, "") || "fan"
					value: modelData.v + " rpm"
				}
			}

			Item { width: 1; height: 8; visible: Stats.memTotal > 0 }
			Head { text: "memory"; visible: Stats.memTotal > 0 }
			Line {
				visible: Stats.memTotal > 0
				label: "used"
				meter: Stats.memUsed / Stats.memTotal
				value: Stats.memUsed.toFixed(1) + " / " + Stats.memTotal.toFixed(1) + " GB"
			}

			Item { width: 1; height: 8; visible: Stats.gpu >= 0 }
			Head { text: "graphics"; visible: Stats.gpu >= 0 }
			Line { visible: Stats.gpu >= 0; label: "busy"; meter: Stats.gpu / 100; value: Stats.gpu + " %" }
			Line { visible: Stats.gpuTemp >= 0; label: "temp"; meter: (Stats.gpuTemp - 30) / 65; hot: Stats.gpuTemp >= 85; value: pop.deg(Stats.gpuTemp) }

			Item { width: 1; height: 8; visible: Stats.ssd >= 0 }
			Head { text: "disk"; visible: Stats.ssd >= 0 }
			Line { visible: Stats.ssd >= 0; label: "ssd"; value: pop.deg(Stats.ssd) }
		}
	}
}
