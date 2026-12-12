// PanelShell: the theme panel's behaviour, shared by every theme (decisions/004). It asks
// `swaytheme info` for the themes, shows the theme's face (a Component) under the bar on the
// focused screen, takes the keys, and switches with `swaytheme set`; after a switch it starts the
// new theme's panel and goes. It draws nothing but a see-through layer: a click outside the face
// closes. Keys: arrows or hjkl move (up/down by `columns`), 1-9 pick, Enter switches, Esc closes.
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
	property int busyMs: 1000      // a switch shows for at least this long: the face's motion
	property int doneMs: 1500      // after a switch, how long this panel stays while the new one starts

	// 1. what the face reads
	// a theme: { name, dir, title, short, line, type, shape, motion, desk, lock } (title...motion
	// from its about.json, the name where it has none; desk and lock: its preview shots' URLs)
	property var themes: []
	property string current: ""    // the theme in use
	property string sel: ""        // the theme under the cursor
	readonly property var picked: themes.find(t => t.name === sel) ?? null
	readonly property var worn: themes.find(t => t.name === current) ?? null
	property string phase: "idle"  // idle | busy (switching) | done (switched) | fail | same (Enter on the worn one)
	property string message: ""    // fail: what went wrong, one line
	property int moves: 0          // +1 at each change of sel, after it: the face's pick motion
	property string from: ""       // the theme sel left at the last move
	function index(name: string): int { return themes.findIndex(t => t.name === name); }

	// 2. what the face calls
	function select(name: string): void {
		if (phase === "busy" || phase === "done" || name === sel || index(name) < 0) return;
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
		if (phase === "busy" || phase === "done" || !picked) return;
		if (sel === current) {
			phase = "same";
			return;
		}
		phase = "busy";
		message = "";
		exited = false;
		setProc.command = [Themes.command, "set", sel];
		setProc.running = true;
		minBusy.restart();
	}
	// swaytheme closes every panel and tells the bar; quitting here too covers a swaytheme that
	// only logs its effects (tests)
	function close(): void {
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

	// 4. switching: `swaytheme set`, shown for at least busyMs; 0 or 6 (linked, a reload failed)
	// means the theme is in: start its panel, stay doneMs while it comes, then go
	property bool exited: false
	property int code: 0
	Process {
		id: setProc
		stderr: StdioCollector { id: setErr }
		onExited: (exitCode, exitStatus) => {
			root.code = exitCode;
			root.exited = true;
			root.settle();
		}
	}
	Timer {
		id: minBusy
		interval: root.busyMs
		onTriggered: root.settle()
	}
	Timer {
		id: leave
		interval: root.doneMs
		onTriggered: Qt.quit()
	}
	function settle(): void {
		if (!exited || minBusy.running || phase !== "busy") return;
		if (code === 0 || code === 6) {
			current = sel;
			phase = "done";
			Quickshell.execDetached([Themes.command, "panel", "open"]);
			leave.start();
		} else {
			const line = setErr.text.split("\n").find(l => l.trim() !== "") ?? "";
			phase = "fail";
			message = line.replace(/^.*\/themes\//, "").replace(/^swaytheme: /, "") || "swaytheme set exited " + code;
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
			// the bar's themes button shows the panel open
			const bar = Quickshell.env("SWAYTHEME_BAR");
			if (bar) Quickshell.execDetached(["qs", "-p", bar, "ipc", "call", "themes", "shown", "true"]);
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
			onLoaded: {
				item.session = root;
				item.screen = Qt.binding(() => win.screen);
			}
		}
	}

	// 7. qs -p <panel> ipc call panel pick <name> | go | close | state: what the keys do, for
	// tests and scripts; state is "<phase> <sel> <current>[ <message>]"
	IpcHandler {
		target: "panel"
		function pick(name: string): void { root.select(name); }
		function go(): void { root.go(); }
		function close(): void { root.close(); }
		function state(): string {
			return root.phase + " " + root.sel + " " + root.current + (root.message ? " " + root.message : "");
		}
	}
}
