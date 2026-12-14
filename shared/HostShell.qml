// HostShell: the session's Quickshell host (decisions/005), shared by every theme: the
// notification server and which notifications show; a theme's host/ only draws them (its Feed and
// Alert). One host runs for the session. A theme switch (IPC `host reload`) swaps the faces: they
// load from the theme's real folder (the link resolved), never through the link, so no two themes'
// files share a path (Qt's type cache mixes files with one path). Idle costs nothing: one timer,
// armed only while a notification waits to time out.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.I3
import Quickshell.Services.Notifications

Scope {
	id: root
	// the faces, from <the theme's real host folder>/Feed.qml and Alert.qml (none: a critical one
	// shows in the feed). Feed sets `edges` ("top right", ...), `margin` (and `marginTop`),
	// `maxVisible`, `timeoutMs`, its implicit size (the window's; anchored to both sides, the
	// screen's width instead); both get `host` (this) and fill their window
	// the link resolved, e.g. { dir: ".../themes/nvh/host", alert: true }: one object, so the two
	// never change one at a time (a half-changed pair would look for another theme's Alert)
	property var faces: ({ dir: "", alert: false, launcher: false })
	readonly property bool alert: faces.alert && alertLoader.status === Loader.Ready
	readonly property int timeoutMs: feedLoader.item?.timeoutMs ?? 5000

	// the theme: resolve the link (at start and on each switch)
	Process {
		id: resolve
		command: ["sh", "-c", 'd=$(readlink -f "$1") && echo "$d" && if [ -f "$d/Alert.qml" ]; then echo alert; else echo -; fi && if [ -f "$d/Launcher.qml" ]; then echo launcher; fi',
			"sh", Quickshell.shellDir]
		running: true
		stdout: StdioCollector {
			onStreamFinished: {
				const l = text.trim().split("\n");
				root.faces = { dir: l[0], alert: l[1] === "alert", launcher: l[2] === "launcher" };
			}
		}
	}

	// 1. what the faces read
	// an entry: { id, key, n (the Notification), app, code (3 letters), summary, body, icon, image
	// (both as sent), iconSrc and imageSrc (ready to draw, "" for none: below),
	// critical, count (how many grouped into it), time ("hh:mm"), at (ms: when it came), actions ([{ id, text }], the
	// default one left out), hasDefault, due (ms since the epoch, 0: never), low (low urgency),
	// gone (ms: when a going one is taken out) }; newest first
	property var entries: []
	// the ids of the shown ones going: each stays shown while its face plays its exit (the Feed's
	// `exitMs`), then it is taken out. The exit never depends on the list's remove transition or on
	// the window's timing: the row is still there, so the window is too (the owner: they popped out)
	property var going: []
	readonly property int maxVisible: feedLoader.item?.maxVisible ?? 4
	readonly property var shown: entries.filter(e => !e.critical || !root.alert).slice(0, maxVisible)
	readonly property int held: Math.max(0, entries.filter(e => !e.critical || !root.alert).length - maxVisible)
	readonly property var alerting: root.alert ? (entries.find(e => e.critical) ?? null) : null
	property int arrivals: 0           // +1 at each new or grouped notification: the faces' motion

	// 2. what the faces call
	// a left click: to the window it came from (notify-jump), its default action, then it goes
	function click(e: var): void {
		Quickshell.execDetached([Quickshell.shellDir + "/shared/notify-jump", String(e.id), e.app,
			e.n.desktopEntry ?? ""]);
		const def = e.n.actions.find(a => a.identifier === "default");
		if (def) def.invoke();
		dismiss(e);
	}
	function dismiss(e: var): void {
		drop(e.n);
		if (e.n.tracked) e.n.dismiss();
	}
	function invoke(e: var, actionId: string): void {
		const a = e.n.actions.find(x => x.identifier === actionId);
		if (a) a.invoke();
		dismiss(e);
	}

	// 3. the server: notifications in, as entries. Its ids start at 1 with each start of the host,
	// so the window pointers senders left for older ids ($XDG_RUNTIME_DIR/notify-jump/<id>) would
	// send a click to the wrong window: they go when the host starts (a theme switch doesn't restart it)
	Component.onCompleted: Quickshell.execDetached(["sh", "-c",
		'find "${XDG_RUNTIME_DIR:-/tmp}/notify-jump" -maxdepth 1 -type f -name "[0-9]*" -delete 2>/dev/null'])
	NotificationServer {
		keepOnReload: true
		actionsSupported: true
		bodyMarkupSupported: true
		imageSupported: true
		onNotification: n => root.add(n)
	}
	// a source a face can draw: a path or URL as it is (a path as a file URL), an icon name through
	// the icon theme
	function src(s: string): string {
		if (!s) return "";
		if (s.startsWith("/")) return "file://" + s;
		if (/^(file|image|qrc|https?):/.test(s)) return s;
		return Quickshell.iconPath(s, true);
	}
	// a picture, not an icon: an image file bigger than an icon (a screenshot sent as the icon, as
	// sway-shot does). One of 128 px or less is an icon, as mako shows it (Claude Code's 48 px mascot).
	function isPicture(s: string): bool {
		if (!/\.(png|jpe?g|webp|bmp)$/i.test(s) || /\/icons\//.test(s)) return false;
		probe.source = src(s);       // a local file loads at once, so its size is known here
		const big = probe.status !== Image.Ready || Math.max(probe.implicitWidth, probe.implicitHeight) > 128;
		probe.source = "";
		return big;
	}
	Image { id: probe; visible: false; cache: false }
	// "claude" -> CLD: the first letter and the consonants after it, else the first three letters
	function code(name: string): string {
		const s = name.toUpperCase().replace(/[^A-Z0-9]/g, "");
		const c = (s.charAt(0) + s.slice(1).replace(/[AEIOU]/g, "")).slice(0, 3);
		return c.length === 3 ? c : s.slice(0, 3);
	}
	function add(n: var): void {
		n.tracked = true;
		const app = n.appName || n.desktopEntry || "";
		const key = app + "\u0000" + n.summary;
		const critical = n.urgency === NotificationUrgency.Critical;
		const old = critical ? null : entries.find(e => e.key === key && !e.critical && !e.gone);
		// the icon and the picture. notify-send -i arrives as the image `image://icon/<name or path>`
		// (the app icon left empty): an icon name or icon file is the icon, a picture file (one over
		// 128 px) the picture. Else the notification's own icon, else its app's (desktop entry); a real image
		// (a path, or image data as image://qsimage/...) is the picture.
		const img = n.image ?? "";
		const hint = img.startsWith("image://icon/") ? img.slice("image://icon/".length) : "";
		const pictureSrc = hint ? (isPicture(hint) ? hint : "") : (img || (isPicture(n.appIcon) ? n.appIcon : ""));
		const own = n.appIcon && !isPicture(n.appIcon) ? n.appIcon : hint && !isPicture(hint) ? hint : "";
		const entry = own ? null : DesktopEntries.heuristicLookup(n.desktopEntry || app);
		const e = {
			id: n.id, key: key, n: n, app: app, code: code(app), summary: n.summary, body: n.body,
			icon: n.appIcon, image: n.image, critical: critical, count: old ? old.count + 1 : 1,
			iconSrc: src(own || (entry?.icon ?? "")),
			imageSrc: src(pictureSrc),
			time: Qt.formatTime(new Date(), "hh:mm"), at: Date.now(),
			actions: n.actions.filter(a => a.identifier !== "default").map(a => ({ id: a.identifier, text: a.text })),
			hasDefault: n.actions.some(a => a.identifier === "default"),
			due: critical ? 0 : Date.now() + (n.expireTimeout > 0 ? n.expireTimeout : timeoutMs),   // expireTimeout is in ms
			low: n.urgency === NotificationUrgency.Low, gone: 0
		};
		// grouped: the older one goes quietly (it timed out, as far as its sender knows)
		if (old) {
			drop(old.n);
			old.n.expire();
		}
		n.closed.connect(() => root.drop(n));
		entries = [e, ...entries];
		arrivals += 1;
		arm();
	}
	// a shown one goes: marked going, taken out once its exit has played; one not shown goes at once
	function drop(n: var): void {
		const e = entries.find(x => x.n === n);
		if (!e || e.gone) return;
		const exit = feedLoader.item?.exitMs ?? 0;
		if (exit > 0 && shown.includes(e)) {
			e.gone = Date.now() + exit + 50;   // and a frame or three: the exit ends first
			going = [...going, e.id];
			sweepArm();
		} else {
			entries = entries.filter(x => x !== e);
		}
		arm();
	}
	Timer {
		id: sweep
		repeat: false
		onTriggered: {
			const now = Date.now();
			const out = root.entries.filter(x => x.gone && x.gone <= now);
			root.entries = root.entries.filter(x => !out.includes(x));
			root.going = root.going.filter(id => !out.some(x => x.id === id));
			root.sweepArm();
		}
	}
	function sweepArm(): void {
		const next = entries.filter(e => e.gone).reduce((m, e) => Math.min(m, e.gone), Infinity);
		sweep.stop();
		if (next === Infinity) return;
		sweep.interval = Math.max(1, next - Date.now());
		sweep.start();
	}

	// 4. timeouts: one timer, set for the next one due
	Timer {
		id: due
		repeat: false
		onTriggered: {
			const now = Date.now();
			for (const e of root.entries.filter(x => x.due > 0 && x.due <= now && !x.gone)) {
				root.drop(e.n);
				e.n.expire();
			}
			root.arm();
		}
	}
	function arm(): void {
		const next = entries.filter(e => e.due > 0 && !e.gone).reduce((m, e) => Math.min(m, e.due), Infinity);
		due.stop();
		if (next === Infinity) return;
		due.interval = Math.max(1, next - Date.now());
		due.start();
	}

	// raise(): the windows unmapped for a moment and mapped again, which puts them back on top of the
	// Overlay layer (a full-screen overlay mapped after them, gridview's overview, would cover them)
	property bool remapping: false
	function raise(): void {
		remapping = true;
		Qt.callLater(() => root.remapping = false);
	}

	// 5. the windows: the feed and the alert, on the laptop's screen (as mako's output=eDP-2)
	readonly property var screen: Quickshell.screens.find(s => s.name.startsWith("eDP")) ?? Quickshell.screens[0]
	function edge(item: var, side: string): bool { return (item?.edges ?? "").split(" ").includes(side); }
	PanelWindow {
		id: feedWin
		screen: root.screen
		visible: Hue.loaded && root.shown.length > 0 && !root.remapping   // a going one is still shown
		color: "transparent"
		// a face may keep a fixed size (its motion never resizes the window) and name the part that
		// takes the pointer (`hitItem`); everywhere else, clicks go through to the windows under it
		mask: Region { item: feedLoader.item?.hitItem ?? feedLoader }
		WlrLayershell.layer: WlrLayer.Overlay
		WlrLayershell.namespace: "swaytheme-notify"
		WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
		exclusionMode: ExclusionMode.Ignore
		anchors {
			top: root.edge(feedLoader.item, "top")
			bottom: root.edge(feedLoader.item, "bottom")
			left: root.edge(feedLoader.item, "left")
			right: root.edge(feedLoader.item, "right")
		}
		margins {
			top: feedLoader.item?.marginTop ?? feedLoader.item?.margin ?? 0
			bottom: feedLoader.item?.margin ?? 0
			left: feedLoader.item?.margin ?? 0
			right: feedLoader.item?.margin ?? 0
		}
		implicitWidth: Math.max(1, feedLoader.item?.implicitWidth ?? 1)
		implicitHeight: Math.max(1, feedLoader.item?.implicitHeight ?? 1)
		Loader {
			id: feedLoader
			anchors.fill: parent
			source: root.faces.dir ? "file://" + root.faces.dir + "/Feed.qml" : ""
			onLoaded: item.host = root
		}
	}
	PanelWindow {
		screen: root.screen
		visible: Hue.loaded && (root.alerting !== null || (alertLoader.item?.leaving ?? false)) && !root.remapping
		color: "transparent"
		mask: Region { item: alertLoader.item?.hitItem ?? alertLoader }
		WlrLayershell.layer: WlrLayer.Overlay
		WlrLayershell.namespace: "swaytheme-alert"
		WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
		exclusionMode: ExclusionMode.Ignore
		anchors {
			top: root.edge(alertLoader.item, "top")
			bottom: root.edge(alertLoader.item, "bottom")
			left: root.edge(alertLoader.item, "left")
			right: root.edge(alertLoader.item, "right")
		}
		margins {
			top: alertLoader.item?.marginTop ?? alertLoader.item?.margin ?? 0
			bottom: alertLoader.item?.margin ?? 0
			left: alertLoader.item?.margin ?? 0
			right: alertLoader.item?.margin ?? 0
		}
		implicitWidth: Math.max(1, alertLoader.item?.implicitWidth ?? 1)
		implicitHeight: Math.max(1, alertLoader.item?.implicitHeight ?? 1)
		Loader {
			id: alertLoader
			anchors.fill: parent
			source: root.faces.alert ? "file://" + root.faces.dir + "/Alert.qml" : ""
			onLoaded: item.host = root
		}
	}

	// 6. the launcher (decisions/005): Alt+Space (IPC `launcher toggle`) opens it on the focused
	// screen; the keys are here, the theme's Launcher.qml draws. The apps are the desktop entries,
	// matched on the name first (its start, a word's start, anywhere), then keywords and categories.
	property bool launching: false
	property string query: ""
	property int sel: 0
	property int opens: 0              // +1 at each open: the face's opening motion
	// the launcher's screen, in px: a face takes its sizes from these (specs/launcher.md). A face
	// may fill the screen (its own ground behind it); it then calls closeLauncher() on a click there
	readonly property int launchW: launchWin.width
	readonly property int launchH: launchWin.height
	readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay)
	readonly property int total: apps.length
	// a hit: { name, kind (one word from its categories), icon, entry }; nine at most
	readonly property var hits: {
		const q = query.toLowerCase().trim();
		const score = a => {
			const n = a.name.toLowerCase();
			if (q === "") return 1;
			if (n.startsWith(q)) return 4;
			if (n.split(/\s+/).some(w => w.startsWith(q))) return 3;
			if (n.includes(q)) return 2;
			return [a.genericName, ...(a.keywords ?? []), ...(a.categories ?? [])].join(" ").toLowerCase().includes(q) ? 1 : 0;
		};
		return apps.map(a => ({ a: a, s: score(a) })).filter(x => x.s > 0)
			.sort((x, y) => y.s - x.s || x.a.name.localeCompare(y.a.name)).slice(0, 9)
			.map(x => ({ name: x.a.name, kind: kind(x.a.categories ?? []), icon: x.a.icon, entry: x.a }));
	}
	function kind(cats: var): string {
		const table = [["TerminalEmulator", "terminal"], ["WebBrowser", "network"], ["Audio", "audio"], ["Video", "video"],
			["AudioVideo", "audio"], ["Graphics", "graphics"], ["Office", "office"], ["Development", "dev"],
			["Game", "game"], ["Settings", "settings"], ["Network", "network"], ["System", "system"], ["Utility", "utility"]];
		return (table.find(t => cats.includes(t[0])) ?? [null, "app"])[1];
	}
	function openLauncher(): void {
		query = "";
		sel = 0;
		launching = true;
		opens += 1;
	}
	function closeLauncher(): void { launching = false; }
	function select(i: int): void { if (i >= 0 && i < hits.length) sel = i; }
	function run(i: int): void {
		const h = hits[i];
		if (!h) return;
		closeLauncher();
		h.entry.execute();
	}
	function key(e: var): void {
		const k = e.key;
		const cols = launchLoader.item?.columns ?? 1;     // a face that lays the hits in a grid: ↑↓ move by a row, ←→ by one
		if (k === Qt.Key_Escape) closeLauncher();
		else if (k === Qt.Key_Return || k === Qt.Key_Enter) run(sel);
		else if (k === Qt.Key_Tab && !(e.modifiers & Qt.ShiftModifier)) select(Math.min(sel + 1, hits.length - 1));
		else if (k === Qt.Key_Backtab) select(Math.max(sel - 1, 0));
		else if (k === Qt.Key_Down) select(Math.min(sel + cols, hits.length - 1));
		else if (k === Qt.Key_Up) select(Math.max(sel - cols, 0));
		else if (k === Qt.Key_Right && cols > 1) select(Math.min(sel + 1, hits.length - 1));
		else if (k === Qt.Key_Left && cols > 1) select(Math.max(sel - 1, 0));
		else if (k === Qt.Key_Backspace) { query = query.slice(0, -1); sel = 0; }
		else if (k >= Qt.Key_1 && k <= Qt.Key_9 && !(e.modifiers & Qt.ShiftModifier)) run(k - Qt.Key_1);
		else if (e.text.length === 1 && e.text >= " ") { query += e.text; sel = 0; }
		else return;
		e.accepted = true;
	}
	PanelWindow {
		id: launchWin
		screen: Quickshell.screens.find(s => s.name === (I3.focusedMonitor?.name ?? "")) ?? root.screen
		visible: root.launching && Hue.loaded && root.faces.launcher
		color: "transparent"
		anchors {
			top: true
			bottom: true
			left: true
			right: true
		}
		WlrLayershell.layer: WlrLayer.Overlay
		WlrLayershell.namespace: "swaytheme-launcher"
		WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
		exclusionMode: ExclusionMode.Ignore
		onVisibleChanged: if (visible) launchKeys.forceActiveFocus()
		// a click outside the face closes; one on the face but on nothing of it doesn't
		MouseArea {
			anchors.fill: parent
			acceptedButtons: Qt.AllButtons
			onPressed: root.closeLauncher()
		}
		Item {
			id: launchKeys
			anchors.fill: parent
			focus: true
			Keys.onPressed: e => root.key(e)
		}
		MouseArea {
			anchors.fill: launchLoader
			acceptedButtons: Qt.AllButtons
		}
		// placed by the face's edges and margins, inside the screen
		Loader {
			id: launchLoader
			readonly property var it: item
			width: it?.implicitWidth ?? 0
			height: it?.implicitHeight ?? 0
			x: root.edge(it, "left") ? (it?.margin ?? 0) : root.edge(it, "right") ? parent.width - width - (it?.margin ?? 0) : (parent.width - width) / 2
			y: root.edge(it, "top") ? (it?.marginTop ?? it?.margin ?? 0) : root.edge(it, "bottom") ? parent.height - height - (it?.margin ?? 0) : (parent.height - height) / 2
			source: root.faces.launcher ? "file://" + root.faces.dir + "/Launcher.qml" : ""
			onLoaded: item.host = root
		}
	}
	// qs -p <host> ipc call launcher toggle | open | close | type <text> | state
	IpcHandler {
		target: "launcher"
		function toggle(): void { root.launching ? root.closeLauncher() : root.openLauncher(); }
		function open(): void { root.openLauncher(); }
		function close(): void { root.closeLauncher(); }
		// for tests: as if typed
		function type(text: string): void {
			root.query = text;
			root.sel = 0;
		}
		// "<open 0|1> <hits> <total> <the pick's name>"
		function state(): string {
			return (root.launching ? 1 : 0) + " " + root.hits.length + " " + root.total + " " + (root.hits[root.sel]?.name ?? "");
		}
		// what drawing it needs: "window <visible> face <loaded> ... drawn <w>x<h>" (the size the face laid
		// its parts out at: 0 wide or tall, it draws nothing)
		function why(): string {
			return "window " + launchWin.visible + " face " + (launchLoader.status === Loader.Ready) + " launcherFile "
				+ root.faces.launcher + " dir " + root.faces.dir + " hue " + Hue.loaded + " screen " + (launchWin.screen?.name ?? "none")
				+ " drawn " + Math.round(launchLoader.item?.childrenRect.width ?? 0) + "x" + Math.round(launchLoader.item?.childrenRect.height ?? 0);
		}
	}

	// 7. a theme switch: the faces again, from the link's new target (the server, its notifications
	// and this program stay)
	IpcHandler {
		target: "host"
		function reload(): void { resolve.running = true; }
		// another full-screen overlay just showed (gridview's overview calls this): back on top
		function raise(): void { root.raise(); }
		// for tests: a left click on the i-th shown notification (0: the newest)
		function click(i: int): void { if (root.shown[i]) root.click(root.shown[i]); }
		// for tests: "<shown> <held> <alert 0|1> <summaries, newest first, joined by |>"
		function state(): string {
			return root.shown.filter(e => !e.gone).length + " " + root.held + " " + (root.alerting ? 1 : 0) + " "
				+ root.entries.filter(e => !e.gone).map(e => e.summary).join("|");
		}
	}
}
