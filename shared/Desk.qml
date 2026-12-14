// Desk: one screen's desktop and its windows, for that screen's bar: which desktop it shows, the
// task strip's fold on a desktop switch (reveal 1 -> 0, swap, 0 -> 1; mid-fold back to the shown one:
// turn around), the focus chip's draw-in (chip 0 -> 1), tasks grouped by app, and the bar's menus.
// Timings and easings come from the theme's Style (foldMs, unfoldMs, chipMs, ...): see CONTRACT.md.
import QtQuick
import Quickshell
import Quickshell.I3
import qs

Scope {
	id: desk
	required property ShellScreen screen

	// 1. this screen's desktop: a grid number, or a name ("tv", sway-screens' second screen)
	// (looked up by name in I3.monitors, which notifies: I3.monitorFor() is a call, read once)
	readonly property var monitor: I3.monitors.values.find(m => m.name === screen.name) ?? null
	readonly property var ws: monitor ? monitor.activeWorkspace : null
	// gridview's empty workspace while its grid or a slide is up (~/_dot/sway_gridview, its
	// decisions/007): the bar keeps the desktop it came from, by name and number
	readonly property bool hidden: ws !== null && ws.name === "gridview"
	property string deskName: ""
	property int deskNum: -1
	Binding on deskName { when: !desk.hidden; value: desk.ws ? desk.ws.name : ""; restoreMode: Binding.RestoreNone }
	Binding on deskNum { when: !desk.hidden; value: desk.ws ? desk.ws.number : -1; restoreMode: Binding.RestoreNone }
	readonly property bool inGrid: deskNum >= 1 && deskNum <= 25

	// 2. the strip shows shownName's windows: on a switch it folds (reveal -> 0), takes the new
	// desktop, and unfolds (reveal -> 1). Spamming switches keeps it folded until you land; landing
	// back on the shown desktop mid-fold turns it around with no swap.
	property string shownName: ""
	property real reveal: 1
	readonly property bool folding: fold.running   // reveal on its way to 0 (else to 1, or at rest)
	onDeskNameChanged: {
		if (shownName === "") {
			shownName = deskName;
			return;
		}
		if (fold.running && deskName === shownName) {
			fold.stop();
			unfold.duration = Math.max(1, Math.round(Style.unfoldMs * (1 - reveal)));
			unfold.restart();
			return;
		}
		if (fold.running || deskName === shownName)
			return;
		unfold.stop();
		foldStep.duration = Math.max(1, Math.round(Style.foldMs * reveal)); // fold from where it is
		fold.start();
	}
	SequentialAnimation {
		id: fold
		NumberAnimation { id: foldStep; target: desk; property: "reveal"; to: 0; easing.type: Style.foldEasing }
		ScriptAction { script: { desk.shownName = desk.deskName; unfold.duration = Style.unfoldMs; unfold.restart(); } }
	}
	NumberAnimation {
		id: unfold
		target: desk; property: "reveal"; to: 1; duration: Style.unfoldMs; easing.type: Style.unfoldEasing
	}

	// 3. the shown desktop's windows ({ id, title, app, focused, min, floating, fullscreen }), and
	// the same by app: [{ app, tasks }], apps in the order their first window opened
	readonly property var tasks: Sway.tasks(shownName)
	readonly property var groups: {
		const out = [];
		for (const t of tasks) {
			const g = out.find(g => g.app === t.app);
			g ? g.tasks.push(t) : out.push({ app: t.app, tasks: [t] });
		}
		return out;
	}
	// the focus chip draws in (chip 0 -> 1) whenever the focus lands on another window; fromId is
	// the window it came from on this desktop (-1: none), for a theme whose mark slides across
	readonly property int focusId: (tasks.find(t => t.focused) ?? { id: -1 }).id
	property real chip: 1
	property int fromId: -1
	property int lastId: -1
	onFocusIdChanged: {
		if (focusId < 0)
			return;
		fromId = tasks.some(t => t.id === lastId) ? lastId : -1;
		lastId = focusId;
		chip = 0;
		chipDraw.restart();
	}
	NumberAnimation {
		id: chipDraw
		target: desk; property: "chip"; to: 1; duration: Style.chipMs; easing.type: Style.chipEasing
	}

	// 4. window counts: per grid desktop ({ "1": n, ... }), in the scratchpad, on the other screens
	readonly property var desks: Sway.counts.desks
	readonly property int scratch: Sway.counts.scratch
	readonly property int elsewhere: Object.keys(Sway.counts.outputs)
		.filter(o => o !== screen.name)
		.reduce((a, o) => a + Sway.counts.outputs[o], 0)

	// 5. a terminal's title as tmux sets it ("<program> · <folder>", ~/_dot/tmux/tmux.conf):
	// { glyph, colour, label } (the program's look from Programs.qml), or null for any other window
	readonly property var terms: ["com.mitchellh.ghostty", "kitty", "foot", "Alacritty", "org.wezfurlong.wezterm"]
	function termTitle(t: var): var {
		if (!terms.includes(t.app))
			return null;
		const at = t.title.indexOf(" · ");
		if (at < 0)
			return { glyph: Programs.fallback, colour: null, label: t.title };
		const p = Programs.of(t.title.slice(0, at));
		return { glyph: p.glyph, colour: p.colour, label: t.title.slice(at + 3) };
	}

	// an app's icon from its desktop entry ("" when it has none), and a three-letter code for it
	// (the kit's timing-tower code: "GHO" for ghostty, "CHR" for chromium)
	function appIcon(app: string): string {
		const e = DesktopEntries.heuristicLookup(app);
		return e && e.icon ? Quickshell.iconPath(e.icon, true) : "";
	}
	function appCode(app: string): string {
		const name = app.split(".").pop().replace(/[^A-Za-z0-9]/g, "");
		return (name || "?").slice(0, 3).toUpperCase();
	}

	// 6. what a click does: the grid overview; a task (a minimized one comes back, the focused one
	// is minimized, any other is focused); an app's icon (its next window)
	function overview(): void { Sway.run(["gridview", "toggle"]); }
	function activate(t: var): void { Sway.run([Sway.bin + "sway-min", "toggle", String(t.id)]); }
	function cycle(group: var): void {
		const ws = group.tasks;
		const at = ws.findIndex(t => t.focused);
		activate(ws[(at + 1) % ws.length]);
	}

	// 7. the menus, as Menu.qml's open() takes them: { title, items, pick, here }
	function sh(cmd: string): var { return () => Sway.run(["sh", "-c", cmd]); }
	function con(id: int, cmd: string): var { return sh("swaymsg '[con_id=" + id + "]' " + cmd); }
	// openRec: the recording tier's menu (REC shows only while recording, so its menu lives here too)
	function barMenu(openRec: var): var {
		return { title: "", pick: null, here: -1, items: [
			{ label: "grid overview", act: sh("gridview toggle") },
			{ label: "themes", act: () => Themes.toggle() },
			{ sep: true },
			{ label: Recorder.state === "idle" ? "record screen" : "stop recording", act: () => Recorder.toggle(),
			  off: Recorder.state === "enc" },
			{ label: "recording tier: " + Recorder.tier + " …", off: !openRec, act: openRec ?? (() => {}) },
			{ label: "screenshot: region", act: sh(Sway.bin + "sway-shot region") },
			{ label: "screenshot: screen", act: sh(Sway.bin + "sway-shot screen") },
			{ sep: true },
			{ label: "reload sway", act: sh("swaymsg reload") },
		] };
	}
	function recMenu(): var {
		return { title: "recording tier", pick: null, here: -1, items: [
			{ label: Recorder.state === "idle" ? "record screen" : "stop recording", act: () => Recorder.toggle(),
			  off: Recorder.state === "enc" },
			{ sep: true },
		].concat(Recorder.tiers.map(t => ({
			label: t.id.padEnd(8) + " " + t.about, on: t.id === Recorder.tier, act: () => Recorder.setTier(t.id),
		}))) };
	}
	// each group's own right-click menu (CONTRACT.md's Hit table): ✓ marks what is set now
	function volumeMenu(): var {
		return { title: "sound", pick: null, here: -1, items: [
			{ label: "mute", on: Volume.muted, off: !Volume.ready, act: () => Volume.toggleMute() },
			{ sep: true },
		].concat(Volume.sinks.map(n => ({ label: Volume.short(n), on: n === Volume.sink, act: () => Volume.choose(n) })), [
			{ sep: true },
			{ label: "mixer", act: sh("pavucontrol") },
		]) };
	}
	function brightnessMenu(): var {
		return { title: "brightness", pick: null, here: -1, items: [100, 70, 50, 30, 10].map(p => ({
			label: String(p).padStart(3) + " %", on: Brightness.percent === p, act: () => Brightness.set(p),
		})) };
	}
	// the power group's: the profile, the graphics setup (Gfx.qml: a terminal runs gfx, which asks
	// for sudo and offers the reboot; the running one says "now"), the readings; openStats: StatsPanel
	function powerMenu(openStats: var): var {
		const bat = Battery.present ? "battery " + Battery.percent + " %"
			+ (Battery.charging ? ", charging" : Battery.left ? ", " + Battery.left + " left" : "") : "power";
		const gfx = !Gfx.present ? [] : [{ sep: true }].concat(Gfx.modes.map(m => ({
			label: m.id.padEnd(8) + " " + m.about + (m.id === Gfx.now ? "  (now)" : ""),
			on: m.id === Gfx.next, off: m.id === Gfx.now && !Gfx.pending, act: () => Gfx.set(m.id),
		})));
		return { title: bat + (Gfx.pending ? " · " + Gfx.next + " after the reboot" : ""), pick: null, here: -1,
			items: Stats.names.map((n, i) => ({
				label: n, on: i === Stats.profile, off: i === 2 && !Stats.canPerf, act: () => Stats.setProfile(i),
			})).concat(gfx, [
				{ sep: true },
				{ label: "readings" + (Stats.temp >= 0 ? "  " + Stats.temp + " °C" : "")
					+ (Stats.watts >= 0 ? "  " + Math.round(Stats.watts) + " W" : ""), act: openStats },
			]) };
	}
	// the clock's: openCalendar shows the month
	function clockMenu(openCalendar: var): var {
		const now = new Date(), time = Qt.formatTime(now, "HH:mm"), date = Qt.formatDate(now, "yyyy-MM-dd");
		return { title: Qt.formatDate(now, "dddd d MMMM yyyy"), pick: null, here: -1, items: [
			{ label: "calendar", act: openCalendar },
			{ sep: true },
			{ label: "copy " + time, act: () => Sway.run(["wl-copy", time]) },
			{ label: "copy " + date, act: () => Sway.run(["wl-copy", date]) },
		] };
	}
	// an app's icon: a new window (its desktop entry), close them all; the grid moves them all
	function groupMenu(group: var): var {
		const entry = DesktopEntries.heuristicLookup(group.app);
		const n = group.tasks.length;
		return { title: entry?.name || group.app, here: desk.deskNum, items: [
			{ label: "new window", off: !entry, act: () => entry.execute() },
			{ sep: true },
			{ label: n > 1 ? "close all " + n : "close", act: () => group.tasks.forEach(t => con(t.id, "kill")()) },
		], pick: d => group.tasks.forEach(t => Sway.run(["swaymsg", "[con_id=" + t.id + "]", "move", "to", "workspace", "number", String(d)])) };
	}
	function taskMenu(t: var): var {
		const min = Sway.bin + "sway-min";
		return { title: t.title, here: desk.deskNum, items: [
			t.min ? { label: "restore", act: sh(min + " toggle " + t.id) }
			      : { label: "minimize", act: t.focused ? sh(min + " toggle " + t.id)
			                                           : sh("swaymsg '[con_id=" + t.id + "]' focus && " + min + " hide") },
			{ label: "fullscreen", on: t.fullscreen, off: t.min, act: con(t.id, "fullscreen toggle") },
			{ label: "float", on: t.floating, off: t.min, act: con(t.id, "floating toggle") },
			{ sep: true },
			{ label: "close", act: con(t.id, "kill") },
		], pick: n => Sway.run(["swaymsg", "[con_id=" + t.id + "]", "move", "to", "workspace", "number", String(n)]) };
	}
}
