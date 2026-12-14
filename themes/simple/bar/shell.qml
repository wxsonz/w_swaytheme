// The bar, one per screen: started by sway's config as
//   qs -n -p ~/.config/sway/bar
// (install.sh links ~/.config/sway/bar to this folder). Saving any file here reloads it live.
// Bar.qml is the bar, Menu.qml its right-click menu and Calendar.qml the clock's month, Audio.qml the sound & light panel, StatsPanel.qml
// the power profile and the machine's readings (each a layer of its own, one per screen); Theme, Stats,
// Sway and Recorder are what it shows (huewire's colours, sway's windows, sway-rec's state);
// Programs the glyph and colour of what runs in a terminal.
import QtQuick
import Quickshell

ShellRoot {
	// No "Quickshell reloaded" popup after a live reload: under sway it stays on screen.
	// A failed reload still shows its popup, with the error.
	Connections {
		target: Quickshell
		function onReloadCompleted() { Quickshell.inhibitReloadPopup(); }
	}
	Variants {
		model: Quickshell.screens
		Scope {
			id: screen
			required property ShellScreen modelData
			Bar { id: bar; modelData: screen.modelData; menu: menu; calendar: calendar; audio: audio; stats: stats }
			Menu { id: menu; bar: bar }
			Calendar { id: calendar; bar: bar }
			Audio { id: audio; bar: bar }
			StatsPanel { id: stats; bar: bar }
		}
	}
}
