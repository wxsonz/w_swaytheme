// Theme: huewire's colours, read from the sway file it rewrites at each theme change, so the bar
// recolours live. bg and text are the bar's (background, statusline), accent and accentText the focused
// window's border and title text. Without huewire: swaybar's defaults.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
	id: root

	property color bg: "#000000"
	property color text: "#ffffff"
	property color accent: "#4c7899"
	property color accentText: "#ffffff"
	readonly property color dim: Qt.rgba(text.r, text.g, text.b, 0.6)
	readonly property color faint: Qt.rgba(text.r, text.g, text.b, 0.18)
	readonly property color hover: Qt.rgba(text.r, text.g, text.b, 0.08)
	readonly property color well: Qt.rgba(text.r, text.g, text.b, 0.06)
	readonly property color red: "#ff5a4a"

	// the clock's font, as in KDE's panel (size 6 there was too small here)
	readonly property string font: "JetBrainsMonoNL Nerd Font"
	readonly property int weight: Font.Medium
	readonly property real size: 10

	FileView {
		path: Quickshell.env("HOME") + "/.config/sway/huewire.conf"
		watchChanges: true
		printErrors: false
		onFileChanged: reload()
		onLoaded: root.parse(text())
	}

	function parse(conf: string): void {
		for (const line of conf.split("\n")) {
			const w = line.trim().split(/\s+/);
			const head = w.slice(0, 4).join(" ");
			if (w[0] === "client.focused") {
				accent = w[1];
				accentText = w[3];
			}
			else if (head === "bar bar-0 colors background")
				bg = w[4];
			else if (head === "bar bar-0 colors statusline")
				text = w[4];
		}
	}
}
