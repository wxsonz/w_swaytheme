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
import Quickshell.Services.Notifications

Scope {
	id: root
	// the faces, from <the theme's real host folder>/Feed.qml and Alert.qml (none: a critical one
	// shows in the feed). Feed sets `edges` ("top right", ...), `margin` (and `marginTop`),
	// `maxVisible`, `timeoutMs`, its implicit size (the window's; anchored to both sides, the
	// screen's width instead); both get `host` (this) and fill their window
	// the link resolved, e.g. { dir: ".../themes/nvh/host", alert: true }: one object, so the two
	// never change one at a time (a half-changed pair would look for another theme's Alert)
	property var faces: ({ dir: "", alert: false })
	readonly property bool alert: faces.alert && alertLoader.status === Loader.Ready
	readonly property int timeoutMs: feedLoader.item?.timeoutMs ?? 5000

	// the theme: resolve the link (at start and on each switch)
	Process {
		id: resolve
		command: ["sh", "-c", 'd=$(readlink -f "$1") && echo "$d" && if [ -f "$d/Alert.qml" ]; then echo alert; fi',
			"sh", Quickshell.shellDir]
		running: true
		stdout: StdioCollector {
			onStreamFinished: {
				const l = text.trim().split("\n");
				root.faces = { dir: l[0], alert: l[1] === "alert" };
			}
		}
	}

	// 1. what the faces read
	// an entry: { id, key, n (the Notification), app, code (3 letters), summary, body, icon, image,
	// critical, count (how many grouped into it), time ("hh:mm"), at (ms: when it came), actions ([{ id, text }], the
	// default one left out), hasDefault, due (ms since the epoch, 0: never) }; newest first
	property var entries: []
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

	// 3. the server: notifications in, as entries
	NotificationServer {
		keepOnReload: true
		actionsSupported: true
		bodyMarkupSupported: true
		imageSupported: true
		onNotification: n => root.add(n)
	}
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
		const old = critical ? null : entries.find(e => e.key === key && !e.critical);
		const e = {
			id: n.id, key: key, n: n, app: app, code: code(app), summary: n.summary, body: n.body,
			icon: n.appIcon, image: n.image, critical: critical, count: old ? old.count + 1 : 1,
			time: Qt.formatTime(new Date(), "hh:mm"), at: Date.now(),
			actions: n.actions.filter(a => a.identifier !== "default").map(a => ({ id: a.identifier, text: a.text })),
			hasDefault: n.actions.some(a => a.identifier === "default"),
			due: critical ? 0 : Date.now() + (n.expireTimeout > 0 ? n.expireTimeout * 1000 : timeoutMs)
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
	function drop(n: var): void {
		if (!entries.some(e => e.n === n)) return;
		entries = entries.filter(e => e.n !== n);
		arm();
	}

	// 4. timeouts: one timer, set for the next one due
	Timer {
		id: due
		repeat: false
		onTriggered: {
			const now = Date.now();
			for (const e of root.entries.filter(x => x.due > 0 && x.due <= now)) {
				root.drop(e.n);
				e.n.expire();
			}
			root.arm();
		}
	}
	function arm(): void {
		const next = entries.filter(e => e.due > 0).reduce((m, e) => Math.min(m, e.due), Infinity);
		due.stop();
		if (next === Infinity) return;
		due.interval = Math.max(1, next - Date.now());
		due.start();
	}

	// 5. the windows: the feed and the alert, on the laptop's screen (as mako's output=eDP-2)
	readonly property var screen: Quickshell.screens.find(s => s.name.startsWith("eDP")) ?? Quickshell.screens[0]
	function edge(item: var, side: string): bool { return (item?.edges ?? "").split(" ").includes(side); }
	PanelWindow {
		id: feedWin
		screen: root.screen
		visible: Hue.loaded && root.shown.length > 0
		color: "transparent"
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
		visible: Hue.loaded && root.alerting !== null
		color: "transparent"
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

	// 6. a theme switch: the faces again, from the link's new target (the server, its notifications
	// and this program stay)
	IpcHandler {
		target: "host"
		function reload(): void { resolve.running = true; }
		// for tests: "<shown> <held> <alert 0|1> <summaries, newest first, joined by |>"
		function state(): string {
			return root.shown.length + " " + root.held + " " + (root.alerting ? 1 : 0) + " "
				+ root.entries.map(e => e.summary).join("|");
		}
	}
}
