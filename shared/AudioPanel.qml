// AudioPanel: KDE's volume applet, under the bar's volume label (shared; its look is the Style). Like Calendar.qml, a see-through layer
// over the screen holds it: a click outside, Esc or another click on the label closes it.
// Outputs and inputs: a click on a device's name makes it the default (● marks it), a slider and a
// mute button for each. Applications: a slider and mute for each app playing. Sliders: drag, click,
// or the wheel (5% a notch). Easy Effects' own sink and source are left out: apps play through it
// whatever is chosen, and it follows the default device.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import qs

PanelWindow {
	id: pop
	required property var bar
	screen: bar.screen
	visible: false
	color: "transparent"
	anchors { top: true; bottom: true; left: true; right: true }
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.namespace: "sway-bar-audio"
	WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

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

	// qs -p <bar> ipc call audio-<output> toggle   (opens at the right edge: Meta+A)
	IpcHandler {
		target: "audio-" + pop.screen.name
		function toggle(): void { pop.toggle(-1); }
	}

	function hidden(n: var): bool {
		return n.name.startsWith("easyeffects_") || (n.properties["application.id"] ?? "") === "com.github.wwmm.easyeffects";
	}
	readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio && !hidden(n))
	readonly property var sinks: nodes.filter(n => n.type === PwNodeType.AudioSink)
	readonly property var sources: nodes.filter(n => n.type === PwNodeType.AudioSource)
	readonly property var apps: nodes.filter(n => n.type === PwNodeType.AudioOutStream)
	// volume and mute are only live on bound nodes
	PwObjectTracker { objects: pop.visible ? pop.nodes : [] }

	readonly property int w: 380
	readonly property color line: Style.line

	component T: Text {
		color: Style.text
		font { family: Style.font; weight: Style.weight; pointSize: Style.size; variableAxes: Style.axes; capitalization: Style.caps ? Font.AllUppercase : Font.MixedCase }
		verticalAlignment: Text.AlignVCenter
		elide: Text.ElideRight
	}
	component Head: T {
		width: pop.w
		height: 26
		color: Style.dim
		font { family: Style.fontTitle; variableAxes: Style.titleAxes; weight: Style.titleWeight; letterSpacing: Style.titleSpacing; italic: Style.titleItalic }
		font.capitalization: Style.titleCaps ? Font.AllUppercase : Font.MixedCase
	}
	// mute button, slider, percent: one node's volume
	component Volume: Item {
		id: vol
		required property var node
		property bool mic: false
		readonly property bool muted: node?.audio?.muted ?? false
		readonly property real value: node?.audio?.volume ?? 0
		function set(v: real): void {
			if (!node?.audio) return;
			node.audio.volume = Math.max(0, Math.min(1, v));
			if (node.audio.muted && v > 0) node.audio.muted = false;
		}
		width: pop.w
		height: 26
		MouseArea {
			id: mute
			width: 26
			height: parent.height
			hoverEnabled: true
			onClicked: if (vol.node?.audio) vol.node.audio.muted = !vol.muted
			Rectangle { anchors.fill: parent; color: parent.containsMouse ? Style.hover : "transparent" }
			T {
				anchors.fill: parent
				horizontalAlignment: Text.AlignHCenter
				text: vol.mic ? (vol.muted ? "󰍭" : "󰍬") : vol.muted ? "󰝟" : vol.value < 0.34 ? "󰕿" : vol.value < 0.67 ? "󰖀" : "󰕾"
				color: vol.muted ? Style.red : Style.text
			}
		}
		Item {
			id: track
			x: 34
			width: parent.width - 34 - 48
			height: parent.height
			Rectangle {
				anchors.verticalCenter: parent.verticalCenter
				width: parent.width
				height: 4
				color: pop.line
			}
			Rectangle {
				anchors.verticalCenter: parent.verticalCenter
				width: parent.width * Math.min(1, vol.value)
				height: 4
				color: vol.muted ? Style.dim : Style.accent
			}
			Rectangle {
				anchors.verticalCenter: parent.verticalCenter
				x: parent.width * Math.min(1, vol.value) - width / 2
				width: 10
				height: 14
				color: vol.muted ? Style.dim : Style.text
			}
			MouseArea {
				anchors.fill: parent
				preventStealing: true
				onPressed: m => vol.set(m.x / track.width)
				onPositionChanged: m => { if (pressed) vol.set(m.x / track.width); }
				onWheel: w => vol.set(vol.value + (w.angleDelta.y > 0 ? 0.05 : -0.05))
			}
		}
		T {
			anchors.right: parent.right
			width: 44
			height: parent.height
			horizontalAlignment: Text.AlignRight
			text: Math.round(vol.value * 100) + "%"
			color: vol.muted ? Style.dim : Style.text
		}
	}
	// "AD107 High Definition Audio Controller Digital Stereo (HDMI)" -> "AD107 Digital Stereo (HDMI)"
	function short(n: var): string {
		return (n.description || n.nickname || n.name).replace(/\s*(High Definition|HD) Audio Controller/, "");
	}
	// a device: its name (a click makes it the default), then its volume
	component Device: Column {
		id: dev
		required property var modelData
		required property bool isDefault
		required property var choose
		MouseArea {
			width: pop.w
			height: 24
			hoverEnabled: true
			onClicked: dev.choose(dev.modelData)
			Rectangle { anchors.fill: parent; color: parent.containsMouse ? Style.hover : "transparent" }
			T {
				anchors { fill: parent; leftMargin: 4 }
				text: (dev.isDefault ? "● " : "○ ") + pop.short(dev.modelData)
				color: dev.isDefault ? Style.accent : Style.text
			}
		}
		Volume { node: dev.modelData; mic: dev.modelData.type === PwNodeType.AudioSource }
	}

	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.AllButtons
		onPressed: pop.visible = false
	}

	Rectangle {
		id: box
		x: pop.x0 < 0 ? pop.width - width - 4 : Math.max(4, Math.min(pop.width - width - 4, pop.x0 - width / 2))
		y: pop.bar.height + Style.popGap
		width: pop.w + 24
		height: col.implicitHeight + 24
		color: Style.panel
		radius: Style.radius
		border { color: pop.line; width: Style.border }
		focus: true
		Keys.onPressed: e => {
			if (e.key === Qt.Key_Escape) pop.visible = false;
			else return;
			e.accepted = true;
		}
		MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
		Bevel {}

		Column {
			id: col
			x: 12
			y: 12
			spacing: 2

			Head { text: "outputs" }
			Repeater {
				model: pop.sinks
				Device {
					isDefault: modelData === Pipewire.defaultAudioSink
					choose: n => Pipewire.preferredDefaultAudioSink = n
				}
			}
			Item { width: 1; height: 8 }
			Head { text: "inputs" }
			Repeater {
				model: pop.sources
				Device {
					isDefault: modelData === Pipewire.defaultAudioSource
					choose: n => Pipewire.preferredDefaultAudioSource = n
				}
			}
			Item { width: 1; height: 8; visible: pop.apps.length > 0 }
			Head { text: "applications"; visible: pop.apps.length > 0 }
			Repeater {
				model: pop.apps
				Column {
					id: app
					required property var modelData
					readonly property string appName: modelData.properties["application.name"] || modelData.name
					readonly property string media: modelData.properties["media.name"] ?? ""
					Row {
						height: 24
						spacing: 8
						IconImage {
							anchors.verticalCenter: parent.verticalCenter
							implicitSize: 16
							source: Quickshell.iconPath(app.modelData.properties["application.icon-name"]
								|| app.appName.toLowerCase(), true) || Quickshell.iconPath("audio-volume-high", true)
						}
						T {
							width: pop.w - 24
							height: 24
							text: app.appName + (app.media && app.media !== app.appName ? "  ·  " + app.media : "")
						}
					}
					Volume { node: app.modelData }
				}
			}
		}
	}
}
