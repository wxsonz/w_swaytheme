// Themes: the bar's side of the theme panel (decisions/004). toggle() opens or closes it, through
// `swaytheme panel`; `shown` is true while it is open (the panel and swaytheme tell the bar, over
// its IPC target "themes"), for the themes button's open look.
pragma Singleton
import QtQuick
import Quickshell

Singleton {
	id: root
	property bool shown: false
	// the command: the one that started us (the panel's own env), else ~/.local/bin's (make install)
	readonly property string command: Quickshell.env("SWAYTHEME") || Sway.bin + "swaytheme"

	function toggle(): void { Quickshell.execDetached([command, "panel"]); }
}
