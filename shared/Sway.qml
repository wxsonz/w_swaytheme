// Sway: sway's window tree, fetched again (once per burst) after each window or workspace event,
// and the task buttons made from it. Workspaces and screens come from Quickshell.I3 in Desk.qml;
// on sway it loads nothing until asked (0.3.2), so it is refreshed here at start and with each burst.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.I3

Singleton {
	id: root

	property var tree: null
	readonly property string bin: Quickshell.env("HOME") + "/.local/bin/"

	// tasks(name): the windows of desktop <name>, in the order they opened (sway's ids grow), as
	// { id, title, app, focused, urgent, min, floating, fullscreen }. Minimized ones live in the scratchpad with a "_min_<x>_<name>"
	// mark (sway-min) and still show here, dimmed.
	function tasks(name: string): var {
		const out = [];
		if (!tree || name === "")
			return out;
		const kids = n => (n.nodes || []).concat(n.floating_nodes || []);
		const walk = (n, f) => { f(n); for (const c of kids(n)) walk(c, f); };
		const task = (w, min) => ({ id: w.id, title: w.name || w.app_id || "?", focused: !min && w.focused, urgent: !!w.urgent, min: min,
			app: w.app_id || (w.window_properties && w.window_properties.class) || "",
			floating: w.type === "floating_con", fullscreen: (w.fullscreen_mode || 0) > 0 });
		walk(tree, n => {
			if (n.type !== "workspace")
				return;
			if (n.name === "__i3_scratch") {
				for (const w of n.floating_nodes || []) {
					const mark = (w.marks || []).find(m => m.startsWith("_min_"));
					if (w.shell && mark && mark.split("_")[3] === name)
						out.push(task(w, true));
				}
			} else if (n.name === name) {
				walk(n, w => { if (w.shell) out.push(task(w, false)); });
			}
		});
		return out.sort((a, b) => a.id - b.id);
	}

	// counts: windows per desktop name ({ "3": 2, ... }), per screen ({ "eDP-2": 5, ... }), and in
	// the scratchpad (minimized or put there by hand: sway's hidden, "special" workspace)
	readonly property var counts: {
		const out = { desks: {}, outputs: {}, scratch: 0 };
		if (!tree)
			return out;
		const kids = n => (n.nodes || []).concat(n.floating_nodes || []);
		const wins = n => (n.shell ? 1 : 0) + kids(n).reduce((a, c) => a + wins(c), 0);
		for (const o of tree.nodes || [])
			for (const ws of o.nodes || []) {
				if (ws.type !== "workspace")
					continue;
				const n = wins(ws);
				if (ws.name === "__i3_scratch")
					out.scratch += n;
				else {
					out.desks[ws.name] = n;
					out.outputs[o.name] = (out.outputs[o.name] || 0) + n;
				}
			}
		return out;
	}

	// one action is often a few events (a minimize: mark, floating, move): fetch once after them
	Timer {
		id: soon
		interval: 30
		onTriggered: {
			I3.refreshMonitors();
			I3.refreshWorkspaces();
			get.running ? get.again = true : get.running = true;
		}
	}
	Component.onCompleted: soon.start()
	Process {
		id: get
		property bool again: false
		command: ["swaymsg", "-r", "-t", "get_tree"]
		running: true
		stdout: StdioCollector {
			onStreamFinished: {
				try { root.tree = JSON.parse(text); } catch (e) {}
			}
		}
		onExited: if (again) { again = false; running = true; }
	}
	// sway's own event stream; if it ever ends (sway restarting), start it again
	Process {
		id: events
		command: ["swaymsg", "-m", "-t", "subscribe", '["window","workspace"]']
		running: true
		stdout: SplitParser { onRead: soon.restart() }
		onExited: retry.start()
	}
	Timer {
		id: retry
		interval: 1000
		onTriggered: { events.running = true; soon.restart(); }
	}

	function run(args: var): void {
		Quickshell.execDetached(args);
	}
}
