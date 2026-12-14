// Brightness: the screen's backlight, for the bar's brightness item. A laptop with two graphics chips has
// one knob per chip and only one moves the panel: the level shown is the knob sway's keys move, and a
// change is written to every knob. Read again when the kernel says the file changed: no timer.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
	id: root
	// the knob shown: $SWAYTHEME_BACKLIGHT (tools/shots points it at a fixture), else the one
	// brightnessctl picks when no device is named (so the one sway's keys and sway-brightness move),
	// found once at start; "" while unknown or without one
	property string dir: Quickshell.env("SWAYTHEME_BACKLIGHT") || ""
	// every knob's name: set() writes them all, so the level holds whichever chip drives the panel
	property list<string> knobs: []
	readonly property int max: parseInt(maxFile.text()) || 0
	readonly property bool present: max > 0
	readonly property int percent: present ? Math.round((parseInt(levelFile.text()) || 0) * 100 / max) : 0
	// toggle()'s two levels: sway-brightness's (~/_dot/sway), 100 % on AC and 70 % on battery
	readonly property int full: 100
	readonly property int dim: 70

	FileView { id: maxFile; path: root.dir ? root.dir + "/max_brightness" : ""; printErrors: false }
	FileView {
		id: levelFile
		path: root.dir ? root.dir + "/brightness" : ""
		printErrors: false
		watchChanges: true
		onFileChanged: reload()
	}
	Process {
		running: root.dir === ""
		// prints every knob's name, the keys' one first
		command: ["sh", "-c", 'cd /sys/class/backlight 2>/dev/null || exit 0\n'
			+ 'k=$(brightnessctl -m -c backlight 2>/dev/null | cut -d, -f1)\n'
			+ '[ -n "$k" ] && [ -r "$k/brightness" ] && echo "$k"\n'
			+ 'for d in *; do [ -r "$d/brightness" ] && [ "$d" != "$k" ] && echo "$d"; done; true']
		stdout: StdioCollector {
			onStreamFinished: {
				root.knobs = text.split("\n").filter(n => n !== "");
				if (root.knobs.length) root.dir = "/sys/class/backlight/" + root.knobs[0];
			}
		}
	}

	// never 0: on some panels that is a black screen. A slider's drag asks many times: a level already
	// set, or already asked for and not read back yet, starts nothing
	property int asked: -1
	onPercentChanged: asked = -1
	function set(p: int): void {
		if (!present) return;
		const v = Math.max(1, Math.min(100, p));
		if (v === percent || v === asked) return;
		asked = v;
		for (const k of knobs.length ? knobs : [dir.split("/").pop()])
			Quickshell.execDetached(["brightnessctl", "-q", "-d", k, "set", v + "%"]);
	}
	function step(up: bool): void { set(up ? Math.floor(percent / 5) * 5 + 5 : Math.ceil(percent / 5) * 5 - 5); }
	function toggle(): void { set(percent < full ? full : dim); }
}
