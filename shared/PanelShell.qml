// PanelShell: the theme panel's behaviour, shared by every theme (decisions/004). It asks
// `swaytheme info` for the themes, shows the theme's face (a Component) under the bar on the
// focused screen, takes the keys, and switches with `swaytheme set`. A switch happens under a
// picture of the desktop as it was (decisions/006): this panel freezes every screen, switches,
// and starts the new theme's panel, which takes that picture away in the theme's own motion (its
// `arrive`), showing the new desktop. It draws nothing else but a see-through layer: a click
// outside the face closes.
// Keys: arrows or hjkl move (up/down by `columns`), 1-9 pick, Enter switches, Esc closes.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.I3
import Quickshell.Wayland
import qs

Scope {
	id: root
	required property Component face
	property int columns: 1        // themes per row in the face: up and down move by this many
	property int busyMs: 1000      // the length of the face's switching motion (the switch may end sooner)
	property int doneMs: 4000      // after a switch, the longest this panel waits for the new one's word
	property int fadeMs: 350       // without an `arrive`: the old desktop's picture fades out in this long
	// how this theme arrives after a switch: a Component that fills a screen and takes the old
	// desktop's picture away. It gets `picture` (the URL), `t` (0..1, even in time over its `ms`)
	// and `theme` (the worn one); at t 0 it shows the picture whole, at 1 nothing of it. It may
	// publish `face` (0..1: the panel face's opacity; else t) and `faceScale` (else 1).
	property Component arrive: fadeOut
	Component {
		id: fadeOut
		Image {
			property url picture
			property real t: 0
			property var theme: null
			readonly property int ms: root.fadeMs
			source: picture
			cache: false
			opacity: (1 + Math.cos(Math.PI * t)) / 2
		}
	}

	// 1. what the face reads
	// a theme: { name, dir, title, short, line, type, shape, motion, desk, lock } (title...motion
	// from its about.json, the name where it has none; desk and lock: its preview shots' URLs)
	property var themes: []
	property string current: ""    // the theme in use
	property string sel: ""        // the theme under the cursor
	readonly property var picked: themes.find(t => t.name === sel) ?? null
	readonly property var worn: themes.find(t => t.name === current) ?? null
	// idle | busy (switching, until this panel goes) | done (just arrived after a switch) | fail |
	// same (Enter on the worn one)
	property string phase: cameFrom !== "" ? "done" : "idle"
	property string message: ""    // fail: what went wrong, one line
	property int moves: 0          // +1 at each change of sel, after it: the face's pick motion
	property string from: ""       // the theme sel left at the last move
	function index(name: string): int { return themes.findIndex(t => t.name === name); }

	// 2. what the face calls
	function select(name: string): void {
		if (phase === "busy" || name === sel || index(name) < 0) return;
		from = sel;
		sel = name;
		phase = "idle";
		message = "";
		moves += 1;
	}
	function step(d: int): void {
		const n = themes.length;
		if (n === 0) return;
		select(themes[((Math.max(0, index(sel)) + d) % n + n) % n].name);
	}
	function go(): void {
		if (phase === "busy" || !picked) return;
		if (sel === current) {
			phase = "same";
			return;
		}
		phase = "busy";
		message = "";
		shotProc.command = ["sh", "-c", 'mkdir -p "$0" && for o; do grim -t ppm -o "$o" "$0/$o.ppm" || exit 1; done',
			shotDir].concat(Quickshell.screens.map(s => s.name));
		shotProc.running = true;
	}
	// swaytheme closes every panel and tells the bar; quitting here too covers a swaytheme that
	// only logs its effects (tests). Not in the middle of a switch.
	function close(): void {
		if (phase === "busy") return;
		Quickshell.execDetached([Themes.command, "panel", "close"]);
		Qt.quit();
	}

	// 3. the themes, once
	Process {
		command: [Themes.command, "info"]
		running: true
		stdout: StdioCollector {
			onStreamFinished: root.load(text)
		}
	}
	function load(t: string): void {
		let d;
		try {
			d = JSON.parse(t);
		} catch (e) {
			phase = "fail";
			message = "swaytheme info said no themes";
			return;
		}
		themes = (d.themes ?? []).map(x => {
			const a = x.about ?? {};
			return { name: x.name, dir: x.dir, title: a.name ?? x.name, short: a.short ?? x.name,
				line: a.line ?? "", type: a.type ?? "", shape: a.shape ?? "", motion: a.motion ?? "",
				desk: "file://" + x.dir + "/preview/desk.png", lock: "file://" + x.dir + "/preview/lock.png" };
		});
		current = d.current ?? "";
		sel = index(current) >= 0 ? current : themes.length > 0 ? themes[0].name : "";
		from = sel;
	}

	// 4. switching (decisions/006): a picture of every screen (grim), shown over it, so the desktop
	// looks still; `swaytheme set` under it; 0 or 6 (linked, a reload failed) means the theme is in:
	// the pictures again (now with the face as it is this moment), then start the new theme's
	// panel, told where this one is, and stay until that one says leave (doneMs at most).
	// Without grim the switch just shows.
	readonly property string cameFrom: Quickshell.env("SWAYTHEME_FROM") || ""    // the panel that switched to this theme
	readonly property string shotDir: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/swaytheme-shots"
	property bool frozen: cameFrom !== ""      // the screens show their pictures
	function shot(screen: var): string { return frozen && screen ? "file://" + shotDir + "/" + screen.name + ".ppm" : ""; }
	function thaw(): void {
		frozen = false;
		Quickshell.execDetached(["rm", "-rf", shotDir]);
	}
	function openNext(): void {
		Quickshell.execDetached(["env", "SWAYTHEME_FROM=" + Quickshell.shellDir, Themes.command, "panel", "open"]);
		leave.start();
	}
	Process {
		id: shotProc
		onExited: (exitCode, exitStatus) => {
			if (root.current === root.sel) {       // the second pictures: the theme is in
				root.openNext();
				return;
			}
			root.frozen = exitCode === 0;
			setProc.command = [Themes.command, "set", root.sel];
			setProc.running = true;
		}
	}
	Process {
		id: setProc
		stderr: StdioCollector { id: setErr }
		onExited: (exitCode, exitStatus) => {
			if (exitCode === 0 || exitCode === 6) {
				root.current = root.sel;
				if (root.frozen) shotProc.running = true;
				else root.openNext();
				return;
			}
			const line = setErr.text.split("\n").find(l => l.trim() !== "") ?? "";
			root.thaw();
			root.phase = "fail";
			root.message = line.replace(/^.*\/themes\//, "").replace(/^swaytheme: /, "") || "swaytheme set exited " + exitCode;
		}
	}
	Timer {
		id: leave
		interval: root.doneMs
		onTriggered: {
			root.thaw();
			Qt.quit();
		}
	}

	// 4b. arriving after a switch: this panel comes up over the old one with the same pictures and
	// its face unseen, tells the old one to leave, waits for the new bar, then runs the theme's
	// `arrive` over every screen: the pictures go, its face comes
	property bool revealing: cameFrom !== ""
	property real fade: 0          // arrive's t. 0: the old desktop's picture, 1: the new desktop
	Timer {
		id: handoff                // the window's first frames, before the old panel goes
		interval: 120
		onTriggered: leaveProc.running = true
	}
	Process {
		id: leaveProc
		command: ["qs", "-p", root.cameFrom, "ipc", "call", "panel", "leave"]
		onExited: barWait.running = true
	}
	// the bar's themes button shows the panel open; after a switch the bar is still starting: 2 s at most
	Process {
		id: barWait
		command: ["sh", "-c", 'i=0; while [ $i -lt 40 ]; do qs -p "$0" ipc call themes shown true >/dev/null 2>&1 && exit 0; i=$((i + 1)); sleep 0.05; done; exit 1',
			Quickshell.env("SWAYTHEME_BAR") || ""]
		onExited: if (root.revealing) firstFrames.start()
	}
	// $SWAYTHEME_ARRIVE_AT (0..1): the arrival stops there and stays (tools/shots photographs it)
	readonly property real holdAt: parseFloat(Quickshell.env("SWAYTHEME_ARRIVE_AT") || "")
	Timer {
		id: firstFrames            // the new bar's own first frames
		interval: 120
		onTriggered: {
			if (isNaN(root.holdAt)) reveal.start();
			else root.fade = root.holdAt;
		}
	}
	NumberAnimation {
		id: reveal
		target: root
		property: "fade"
		from: 0
		to: 1
		duration: arriving.item?.ms ?? root.fadeMs
		onFinished: {
			root.revealing = false;
			root.thaw();
		}
	}

	// 5. keys
	function key(e: var): void {
		const k = e.key;
		if (k === Qt.Key_Escape) close();
		else if (k === Qt.Key_Return || k === Qt.Key_Enter) go();
		else if (k === Qt.Key_Right || k === Qt.Key_L) step(1);
		else if (k === Qt.Key_Left || k === Qt.Key_H) step(-1);
		else if (k === Qt.Key_Down || k === Qt.Key_J) step(columns);
		else if (k === Qt.Key_Up || k === Qt.Key_K) step(-columns);
		else if (k >= Qt.Key_1 && k <= Qt.Key_9 && k - Qt.Key_1 < themes.length) select(themes[k - Qt.Key_1].name);
		else return;
		e.accepted = true;
	}

	// 6. the window: the whole focused screen, see-through, over everything; shown once Hue has
	// the colours and the themes are in, so the face never shows the fallback colours first
	PanelWindow {
		id: win
		screen: Quickshell.screens.find(s => s.name === (I3.focusedMonitor?.name ?? "")) ?? Quickshell.screens[0] ?? null
		visible: Hue.loaded && (root.themes.length > 0 || root.phase === "fail")
		color: "transparent"
		anchors { top: true; bottom: true; left: true; right: true }
		exclusionMode: ExclusionMode.Ignore
		WlrLayershell.layer: WlrLayer.Overlay
		WlrLayershell.namespace: "swaytheme-panel"
		WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
		onVisibleChanged: {
			if (!visible) return;
			keys.forceActiveFocus();
			if (root.revealing) handoff.start();
			else barWait.running = true;
		}

		// this screen as it was before the switch: still while this panel switches, going in the
		// theme's motion when it has just arrived
		Image {
			anchors.fill: parent
			visible: !root.revealing && status === Image.Ready
			cache: false
			source: root.revealing ? "" : root.shot(win.screen)
		}
		Loader {
			id: arriving
			anchors.fill: parent
			active: root.revealing && root.frozen
			sourceComponent: root.arrive
			onLoaded: {
				item.picture = Qt.binding(() => root.shot(win.screen));
				item.t = Qt.binding(() => root.fade);
				item.theme = Qt.binding(() => root.worn);
			}
		}

		MouseArea {
			anchors.fill: parent
			acceptedButtons: Qt.AllButtons
			onPressed: root.close()
		}
		Item {
			id: keys
			anchors.fill: parent
			focus: true
			Keys.onPressed: e => root.key(e)
		}
		// a click on the face but on nothing of it keeps the panel open
		MouseArea {
			anchors.fill: faceLoader
			acceptedButtons: Qt.AllButtons
		}
		Loader {
			id: faceLoader
			sourceComponent: root.face
			anchors.top: parent.top
			anchors.right: parent.right
			anchors.topMargin: Style.barHeight + Style.popGap
			anchors.rightMargin: item?.rightGap ?? 8
			opacity: !root.revealing ? 1 : arriving.item?.face ?? root.fade
			scale: root.revealing ? arriving.item?.faceScale ?? 1 : 1
			transformOrigin: Item.TopRight
			onLoaded: {
				item.session = root;
				item.screen = Qt.binding(() => win.screen);
			}
		}
	}

	// 6b. the other screens' pictures, while frozen: nothing else of the panel is on them
	Variants {
		model: Quickshell.screens
		PanelWindow {
			id: still
			required property ShellScreen modelData
			screen: modelData
			visible: root.frozen && modelData !== win.screen
			color: "transparent"
			anchors { top: true; bottom: true; left: true; right: true }
			exclusionMode: ExclusionMode.Ignore
			WlrLayershell.layer: WlrLayer.Overlay
			WlrLayershell.namespace: "swaytheme-still"
			Image {
				anchors.fill: parent
				visible: !root.revealing && status === Image.Ready
				cache: false
				source: still.visible && !root.revealing ? root.shot(still.modelData) : ""
			}
			Loader {
				anchors.fill: parent
				active: still.visible && root.revealing
				sourceComponent: root.arrive
				onLoaded: {
					item.picture = Qt.binding(() => root.shot(still.modelData));
					item.t = Qt.binding(() => root.fade);
					item.theme = Qt.binding(() => root.worn);
				}
			}
		}
	}

	// 7. qs -p <panel> ipc call panel pick <name> | go | close | state: what the keys do, for
	// tests and scripts; state is "<phase> <sel> <current>[ <message>]". leave: the new theme's
	// panel is up over this one after a switch (4b)
	IpcHandler {
		target: "panel"
		function pick(name: string): void { root.select(name); }
		function go(): void { root.go(); }
		function close(): void { root.close(); }
		function leave(): void { Qt.quit(); }
		function state(): string {
			return root.phase + " " + root.sel + " " + root.current + (root.message ? " " + root.message : "");
		}
	}
}
