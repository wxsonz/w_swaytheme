// Bar: the KDE panel, bare, on one screen. Left: where this screen is in the 5x5 grid (a tiny map;
// a click opens the grid overview), the scratchpad's and other screens' window counts, then a task
// button per window of its desktop, grouped by app (the app's icon once, then its windows; a
// terminal's show tmux's program glyph and folder; on a desktop switch they fold left into the map
// and unfold with the new desktop's). Middle:
// the clock (KDE's format), centred on the screen; a click shows the month (Calendar.qml). Right: ⏺ (sway-rec), volume, battery, the themes button (w_swaytheme), the tray.
// Volume (KDE's applet): a click opens Audio.qml (devices, default, apps), the wheel 5% a notch,
// middle click mutes.
// Right click: on a task, that window's menu (minimize, fullscreen, float, move to, close);
// on ⏺, the recording tier (chatbox, social, youtube, raw; ⏺'s label names it); anywhere else, the
// bar's (grid overview, record, screenshots, reload sway).
import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import Quickshell.Services.Pipewire

PanelWindow {
	id: bar
	required property ShellScreen modelData
	required property var menu
	required property var calendar
	required property var audio
	screen: modelData
	anchors { top: true; left: true; right: true }
	implicitHeight: 24
	color: Theme.bg

	// this screen's desktop: a grid number, or a name ("tv", sway-screens' second screen)
	// (looked up by name in I3.monitors, which notifies: I3.monitorFor() is a call, read once)
	readonly property var monitor: I3.monitors.values.find(m => m.name === modelData.name) ?? null
	readonly property var desk: monitor ? monitor.activeWorkspace : null
	// gridview's empty workspace while its grid or a slide is up (~/_dot/sway_gridview, its
	// decisions/007): the bar keeps the desktop it came from, by name and number (an empty one is gone)
	readonly property bool deskHidden: desk !== null && desk.name === "gridview"
	property string deskName: ""
	property int deskNum: -1
	Binding on deskName { when: !bar.deskHidden; value: bar.desk ? bar.desk.name : ""; restoreMode: Binding.RestoreNone }
	Binding on deskNum { when: !bar.deskHidden; value: bar.desk ? bar.desk.number : -1; restoreMode: Binding.RestoreNone }
	// the task strip shows shownName's windows: on a desktop switch it folds left into the map,
	// takes the new desktop, and unfolds again (stripReveal 1 → 0, swap, 0 → 1)
	property string shownName: ""
	property real stripReveal: 1
	onDeskNameChanged: {
		if (shownName === "") {
			shownName = deskName;
			return;
		}
		// a fold already under way just carries on and swaps in whatever desktop is current when it
		// ends, so spamming switches keeps the strip folded and it opens once you land
		// back on the desktop the strip still shows, mid-fold: turn around and unfold, no swap
		if (fold.running && deskName === shownName) {
			fold.stop();
			unfold.duration = Math.max(1, Math.round(200 * (1 - stripReveal)));
			unfold.restart();
			return;
		}
		if (fold.running || deskName === shownName)
			return;
		unfold.stop();
		foldStep.duration = Math.max(1, Math.round(140 * stripReveal)); // fold from where it is
		fold.start();
	}
	SequentialAnimation {
		id: fold
		NumberAnimation { id: foldStep; target: bar; property: "stripReveal"; to: 0; easing.type: Easing.InCubic }
		ScriptAction { script: { bar.shownName = bar.deskName; unfold.duration = 200; unfold.restart(); } }
	}
	NumberAnimation {
		id: unfold
		target: bar; property: "stripReveal"; to: 1; duration: 200; easing.type: Easing.OutCubic
	}
	readonly property var tasks: Sway.tasks(shownName)
	// the focus chip draws in left to right whenever the focus lands on another window (kept here,
	// not in the task buttons: those are made again at each tree refresh)
	readonly property int focusId: (tasks.find(t => t.focused) ?? { id: -1 }).id
	property real chipFill: 1
	onFocusIdChanged: if (focusId >= 0) { chipFill = 0; chipDraw.restart(); }
	NumberAnimation {
		id: chipDraw
		target: bar; property: "chipFill"; to: 1; duration: 260; easing.type: Easing.OutCubic
	}
	// the tasks by app: [{ app, tasks }], apps in the order their first window opened
	readonly property var groups: {
		const out = [];
		for (const t of tasks) {
			const g = out.find(g => g.app === t.app);
			g ? g.tasks.push(t) : out.push({ app: t.app, tasks: [t] });
		}
		return out;
	}
	readonly property int groupIcon: 26
	readonly property int taskWidth: Math.min(taskMax, Math.floor(
		(width / 2 - clockWidth / 2 - where.width - groups.length * groupIcon) / Math.max(1, tasks.length)))

	// a terminal's title as tmux sets it ("<program> · <folder>", ~/_dot/tmux/tmux.conf):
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

	readonly property int clockWidth: 300
	readonly property int taskMax: 220
	readonly property int gap: 6

	component Label: Text {
		color: Theme.text
		font { family: Theme.font; weight: Theme.weight; pointSize: Theme.size }
		verticalAlignment: Text.AlignVCenter
		height: bar.height
	}
	// a flat button: hover tint, any mouse button reaches onPress
	component Button: MouseArea {
		height: bar.height
		hoverEnabled: true
		acceptedButtons: Qt.AllButtons
		Rectangle {
			anchors.fill: parent
			color: parent.containsMouse ? Theme.hover : "transparent"
		}
	}

	// a task button's face: a terminal's program glyph and folder, else the window's title
	component TaskFace: Item {
		id: face
		property var owner: null
		property bool inChip: false
		readonly property var t: owner ? owner.modelData : ({})
		Row {
			anchors.centerIn: parent
			spacing: 6
			Text {
				font { family: Theme.font; weight: Theme.weight; pointSize: Theme.size }
				verticalAlignment: Text.AlignVCenter
				height: face.height
				id: glyph
				visible: face.owner.term !== null
				text: face.owner.term ? face.owner.term.glyph : ""
				// a program's own colour (Claude's orange), else the theme's accent
				color: face.inChip ? Theme.accentText : face.t.min ? Theme.dim : face.owner.term?.colour ?? Theme.accent
			}
			Text {
				font { family: Theme.font; weight: Theme.weight; pointSize: Theme.size }
				verticalAlignment: Text.AlignVCenter
				height: face.height
				width: Math.min(implicitWidth, face.width - (glyph.visible ? glyph.implicitWidth + 6 : 0))
				text: face.owner.term ? face.owner.term.label : face.t.title
				elide: Text.ElideRight
				font.italic: face.t.min
				font.bold: face.t.focused
				color: face.inChip ? Theme.accentText : face.t.min ? Theme.dim : Theme.text
			}
		}
	}

	// --- right-click menus
	function sh(cmd: string): var { return () => Sway.run(["sh", "-c", cmd]); }
	function swaymsg(id: int, cmd: string): var { return sh("swaymsg '[con_id=" + id + "]' " + cmd); }
	function barMenu(x: real): void {
		menu.open(x, "", [
			{ label: "grid overview", act: sh("gridview toggle") },
			{ label: "themes", act: () => Themes.toggle() },
			{ sep: true },
			{ label: Recorder.state === "idle" ? "record screen" : "stop recording", act: () => Recorder.toggle(),
			  off: Recorder.state === "enc" },
			{ label: "screenshot: region", act: sh(Sway.bin + "sway-shot region") },
			{ label: "screenshot: screen", act: sh(Sway.bin + "sway-shot screen") },
			{ sep: true },
			{ label: "reload sway", act: sh("swaymsg reload") },
		]);
	}
	function recMenu(x: real): void {
		menu.open(x, "recording tier", [
			{ label: Recorder.state === "idle" ? "record screen" : "stop recording", act: () => Recorder.toggle(),
			  off: Recorder.state === "enc" },
			{ sep: true },
		].concat(Recorder.tiers.map(t => ({
			label: t.id.padEnd(8) + " " + t.about, on: t.id === Recorder.tier, act: () => Recorder.setTier(t.id),
		}))));
	}
	function taskMenu(x: real, t: var): void {
		const min = Sway.bin + "sway-min";
		menu.open(x, t.title, [
			t.min ? { label: "restore", act: sh(min + " toggle " + t.id) }
			      : { label: "minimize", act: t.focused ? sh(min + " toggle " + t.id)
			                                           : sh("swaymsg '[con_id=" + t.id + "]' focus && " + min + " hide") },
			{ label: "fullscreen", on: t.fullscreen, off: t.min, act: swaymsg(t.id, "fullscreen toggle") },
			{ label: "float", on: t.floating, off: t.min, act: swaymsg(t.id, "floating toggle") },
			{ sep: true },
			{ label: "close", act: swaymsg(t.id, "kill") },
		], n => Sway.run(["swaymsg", "[con_id=" + t.id + "]", "move", "to", "workspace", "number", String(n)]), bar.deskNum);
	}
	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.RightButton
		onClicked: mouse => bar.barMenu(mouse.x)
	}

	// --- left: grid position, tasks
	Row {
		id: left
		anchors { left: parent.left; top: parent.top }
		spacing: 0

		// a 5x5 map of the grid: this screen's desktop lit, desktops with windows dimmer, empty
		// ones faint (a named desktop, like "tv", shows its name); then, when there are any, how
		// many windows sit in the scratchpad (󰘸, sway's hidden workspace) and on the other screens (󰍹)
		Button {
			id: where
			width: whereRow.implicitWidth + 16
			onClicked: mouse => mouse.button === Qt.RightButton ? bar.barMenu(mapToItem(null, mouse.x, 0).x)
				: Sway.run(["gridview", "toggle"])
			Row {
				id: whereRow
				x: 8
				height: bar.height
				spacing: 8
				Grid {
					visible: bar.deskNum >= 1 && bar.deskNum <= 25
					anchors.verticalCenter: parent.verticalCenter
					columns: 5
					spacing: 1
					Repeater {
						model: 25
						Rectangle {
							required property int index
							readonly property bool here: index + 1 === bar.deskNum
							readonly property int n: Sway.counts.desks[String(index + 1)] ?? 0
							width: 5
							height: 3
							radius: 0.5
							color: here ? Theme.accent : n > 0 ? Theme.dim : Theme.faint
						}
					}
				}
				Label {
					visible: !(bar.deskNum >= 1 && bar.deskNum <= 25)
					text: bar.deskName
				}
				Label {
					visible: Sway.counts.scratch > 0
					color: Theme.dim
					text: "󰘸 " + Sway.counts.scratch
				}
				Label {
					readonly property int n: Object.keys(Sway.counts.outputs)
						.filter(o => o !== bar.modelData.name)
						.reduce((a, o) => a + Sway.counts.outputs[o], 0)
					visible: n > 0
					color: Theme.dim
					text: "󰍹 " + n
				}
			}
		}
		// tasks grouped by app, in the order each app's first window opened: the app's icon once,
		// then a button per window. A terminal's button shows what runs in it (tmux's title,
		// "<program> · <folder>": the program's glyph, the folder); any other app's, its title.
		Item {
			id: strip
			height: bar.height
			width: Math.round(stripRow.implicitWidth * bar.stripReveal)
			clip: true
			Row {
				id: stripRow
				x: -Math.round(stripRow.implicitWidth * 0.25 * (1 - bar.stripReveal))
				opacity: bar.stripReveal
				Repeater {
					model: bar.groups
					Row {
						id: group
						required property var modelData
						height: bar.height
						spacing: 0
						// the app: a click goes to its next window (sway-min toggle: a minimized one comes back)
						Button {
							width: bar.groupIcon
							onClicked: mouse => {
								if (mouse.button === Qt.RightButton)
									return bar.barMenu(mapToItem(null, mouse.x, 0).x);
								const ws = group.modelData.tasks;
								const at = ws.findIndex(t => t.focused);
								Sway.run([Sway.bin + "sway-min", "toggle", String(ws[(at + 1) % ws.length].id)]);
							}
							IconImage {
								id: appIcon
								readonly property var entry: DesktopEntries.heuristicLookup(group.modelData.app)
								readonly property string path: entry && entry.icon ? Quickshell.iconPath(entry.icon, true) : ""
								visible: path !== ""
								anchors.centerIn: parent
								implicitSize: 16
								source: path
							}
							Label {
								visible: !appIcon.visible
								anchors.centerIn: parent
								text: "\u{f0570}"
							}
						}
						Repeater {
							model: group.modelData.tasks
							// a click: a minimized window comes back, the focused one is minimized, any other is
							// focused (sway-min toggle)
							Button {
								id: task
								required property var modelData
								readonly property var term: bar.termTitle(modelData)
								width: bar.taskWidth
								onClicked: mouse => mouse.button === Qt.RightButton ? bar.taskMenu(mapToItem(null, mouse.x, 0).x, modelData)
									: mouse.button === Qt.LeftButton ? Sway.run([Sway.bin + "sway-min", "toggle", String(modelData.id)]) : 0
								// the window's glyph and title; the focused one's again in dark on top, clipped to
								// the accent chip as it draws in (sway draws no borders, so the chip is the cue)
								TaskFace {
									anchors { fill: parent; leftMargin: 4; rightMargin: 4 + bar.gap }
									owner: task
								}
								Rectangle {
									visible: task.modelData.focused
									anchors { left: parent.left; top: parent.top; bottom: parent.bottom; topMargin: 3; bottomMargin: 3 }
									width: Math.round((parent.width - bar.gap) * bar.chipFill)
									color: Theme.accent
									clip: true
									TaskFace {
										x: 4
										y: -3
										width: task.width - 8 - bar.gap
										height: task.height
										owner: task
										inChip: true
									}
								}
							}
						}
					}
				}
			}
		}
	}

	// --- middle: the clock, centred on the screen
	SystemClock {
		id: clock
		precision: SystemClock.Minutes
	}
	Button {
		anchors.horizontalCenter: parent.horizontalCenter
		width: bar.clockWidth
		onClicked: mouse => mouse.button === Qt.RightButton ? bar.barMenu(mapToItem(null, mouse.x, 0).x)
			: bar.calendar.toggle()
		Label {
			anchors.fill: parent
			horizontalAlignment: Text.AlignHCenter
			text: Qt.formatDateTime(clock.date, "HH:mm  dd ddd MMMM yyyy")
		}
	}

	// --- right: ⏺, battery, the themes button, tray
	Row {
		anchors { right: parent.right; top: parent.top; rightMargin: 4 }
		spacing: 0

		Button {
			id: rec
			readonly property bool on: Recorder.state !== "idle"
			width: recLabel.implicitWidth + 16
			onClicked: mouse => mouse.button === Qt.RightButton ? bar.recMenu(mapToItem(null, mouse.x, 0).x - 160)
				: mouse.button === Qt.LeftButton ? Recorder.toggle() : 0
			Label {
				id: recLabel
				anchors.centerIn: parent
				color: rec.on ? Theme.red : Theme.text
				text: Recorder.state === "rec"
					? "⏺ " + Math.floor(Recorder.seconds / 60) + ":" + String(Recorder.seconds % 60).padStart(2, "0") + " " + Recorder.tierShort
					: Recorder.state === "enc" ? "⏺ … " + Recorder.tierShort : "⏺ " + Recorder.tierShort
				// while recording the dot breathes, so it is seen from the corner of an eye
				SequentialAnimation on opacity {
					running: Recorder.state === "rec"
					loops: Animation.Infinite
					onRunningChanged: if (!running) recLabel.opacity = 1
					NumberAnimation { to: 0.45; duration: 700; easing.type: Easing.InOutSine }
					NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
				}
			}
		}

		Button {
			id: volume
			readonly property var sink: Pipewire.defaultAudioSink
			readonly property bool muted: sink?.audio?.muted ?? false
			readonly property real value: sink?.audio?.volume ?? 0
			PwObjectTracker { objects: volume.sink ? [volume.sink] : [] }
			width: volLabel.implicitWidth + 16
			onClicked: mouse => {
				if (mouse.button === Qt.MiddleButton) { if (sink?.audio) sink.audio.muted = !muted; }
				else bar.audio.toggle(mapToItem(null, width / 2, 0).x);
			}
			onWheel: wheel => {
				if (!sink?.audio) return;
				sink.audio.volume = Math.max(0, Math.min(1, value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05)));
				sink.audio.muted = false;
			}
			Label {
				id: volLabel
				anchors.centerIn: parent
				color: volume.muted ? Theme.dim : Theme.text
				text: (volume.muted ? "󰝟 " : volume.value < 0.34 ? "󰕿 " : volume.value < 0.67 ? "󰖀 " : "󰕾 ")
					+ Math.round(volume.value * 100) + "%"
			}
		}

		Label {
			id: battery
			leftPadding: 10
			rightPadding: 10
			FileView {
				id: capacity
				path: "/sys/class/power_supply/BAT0/capacity"
				printErrors: false
			}
			Connections {
				target: clock
				function onDateChanged() { capacity.reload(); }
			}
			text: "bat " + capacity.text().trim() + "%"
		}

		// the theme panel (w_swaytheme): lit in the accent while it is open
		Button {
			id: themes
			width: themesLabel.implicitWidth + 16
			onClicked: Themes.toggle()
			Label {
				id: themesLabel
				anchors.centerIn: parent
				color: Themes.shown ? Theme.accent : Theme.text
				text: "󰏘"
			}
		}

		Repeater {
			model: SystemTray.items
			// left: the app's action (or its menu, if that's all it has), right: its menu (drawn by
			// Menu.qml, like the bar's own), middle: its second action, wheel: its scroll
			Button {
				id: slot
				required property SystemTrayItem modelData
				width: 26
				onClicked: mouse => {
					if (mouse.button === Qt.LeftButton && !modelData.onlyMenu)
						modelData.activate();
					else if (mouse.button === Qt.MiddleButton)
						modelData.secondaryActivate();
					else if (modelData.hasMenu)
						bar.menu.openTray(mapToItem(null, mouse.x, 0).x - 200,
							modelData.tooltipTitle || modelData.title || modelData.id, modelData.menu);
				}
				onWheel: wheel => modelData.scroll(wheel.angleDelta.y, false)
				IconImage {
					anchors.centerIn: parent
					implicitSize: 16
					source: slot.modelData.icon
				}
			}
		}
	}
}
