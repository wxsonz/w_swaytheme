// AudioPanel: the sound group's panel, under the bar's volume and brightness (shared: where it opens and
// how it closes). Its face is the theme's own bar/Sound.qml (specs/sound-panel.md): the levels, outputs,
// the mic, the apps playing. A see-through layer over the screen holds it: a click outside or Esc closes it.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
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
		scope.forceActiveFocus();
	}
	function close(): void { visible = false; }

	// qs -p <bar> ipc call audio-<output> toggle   (opens at the right edge: Meta+A)
	IpcHandler {
		target: "audio-" + pop.screen.name
		function toggle(): void { pop.toggle(-1); }
	}

	// levels and mutes are only live on tracked nodes: all of them while the panel is open
	PwObjectTracker { objects: pop.visible ? Volume.nodes : [] }

	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.AllButtons
		onPressed: pop.visible = false
	}

	FocusScope {
		id: scope
		x: pop.x0 < 0 ? pop.width - width - 4 : Math.max(4, Math.min(pop.width - width - 4, pop.x0 - width / 2))
		y: pop.bar.height + Style.popGap
		width: face.implicitWidth
		height: face.implicitHeight
		focus: true
		Keys.onPressed: e => {
			if (e.key === Qt.Key_Escape) pop.visible = false;
			else return;
			e.accepted = true;
		}
		// a click inside the face but not on a control keeps it open
		MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
		Sound {
			id: face
			panel: pop
			anchors.fill: parent
		}
	}
}
