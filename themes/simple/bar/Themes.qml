// Themes: the bar's side of the theme panel (w_swaytheme decisions/004): toggle() runs
// `swaytheme panel`; shown is set over IPC (`qs -p <bar> ipc call themes shown true|false`)
// while a panel is open, so the button can light up.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
	id: root
	property bool shown: false
	readonly property string command: Quickshell.env("SWAYTHEME") || Sway.bin + "swaytheme"
	function toggle(): void { Quickshell.execDetached([command, "panel"]); }

	IpcHandler {
		target: "themes"
		function shown(on: bool): void { root.shown = on; }
	}
}
