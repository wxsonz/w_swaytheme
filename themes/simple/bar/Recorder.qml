// Recorder: sway-rec's state, for the ⏺ button. sway-rec keeps its pid file while it records (the
// file's age is the time) and a .enc file while it encodes; it calls
//   qs -p ~/.config/sway/bar ipc call rec changed
// at each step, so the bar never polls. A slow check each minute catches a sway-rec that died.
// The tier (chatbox, social, youtube, raw: how sway-rec encodes) is sway-rec's state file, watched.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
	id: root

	property string state: "idle"     // idle | rec | enc
	property real since: 0            // ms since the epoch, when the recording started
	property real now: Date.now()
	readonly property int seconds: Math.max(0, Math.floor((now - since) / 1000))

	readonly property var tiers: [
		{ id: "chatbox", short: "chat", about: "720p30 <10MB" },
		{ id: "social", short: "social", about: "1080p60" },
		{ id: "youtube", short: "yt", about: "full 60fps" },
		{ id: "raw", short: "raw", about: ".mkv as is" },
	]
	readonly property string tier: tiers.some(t => t.id === tierFile.text().trim()) ? tierFile.text().trim() : "social"
	readonly property string tierShort: tiers.find(t => t.id === tier).short

	function toggle(): void {
		Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/sway-rec"]);
	}
	function setTier(t: string): void {
		Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/sway-rec", "tier", t]);
	}

	FileView {
		id: tierFile
		path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/sway-rec/tier"
		printErrors: false
		watchChanges: true
		onFileChanged: reload()
	}

	Process {
		id: check
		command: ["sh", "-c", 'r=${XDG_RUNTIME_DIR:-/tmp}; f=$r/sway-rec.pid
if [ -s "$f" ] && kill -0 "$(cat "$f")" 2>/dev/null; then echo "rec $(stat -c %Y "$f")"
elif [ -e "$r/sway-rec.enc" ]; then echo enc; else echo idle; fi']
		running: true
		stdout: StdioCollector {
			onStreamFinished: {
				const w = text.trim().split(" ");
				if (w[0] === "rec")
					root.since = Number(w[1]) * 1000;
				root.state = w[0] || "idle";
				root.now = Date.now();
			}
		}
	}
	IpcHandler {
		target: "rec"
		function changed(): void { check.running = true; tierFile.reload(); }
		function toggle(): void { root.toggle(); }
	}
	Timer {
		interval: root.state === "rec" ? 1000 : 60000
		running: true
		repeat: true
		onTriggered: {
			root.now = Date.now();
			if (root.state !== "rec")
				check.running = true;
		}
	}
}
