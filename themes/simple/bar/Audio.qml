// Audio: the sound & light panel under the bar's sound group (KDE's volume applet, with the backlight): the light
// (brightness), each output and mic (a row to choose it, then its own level), the apps (one row per app, six at most).
// A click outside, Esc or another click on the label closes it. Sliders: drag, click, or the wheel (5% a notch).
// Easy Effects' own sink and source are left out: apps play through it whatever is chosen.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Pipewire

PanelWindow {
	id: pop
	required property var bar
	screen: bar.screen
	visible: false
	color: "transparent"
	anchors { top: true; bottom: true; left: true; right: true }
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.namespace: "sway-bar-audio"
	WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

	property int x0: 0
	function toggle(x: int): void {
		if (visible) {
			visible = false;
			return;
		}
		x0 = x;
		visible = true;
		box.forceActiveFocus();
	}

	// qs -p ~/.config/sway/bar ipc call audio-<output> toggle   (opens at the right edge: Meta+A)
	IpcHandler {
		target: "audio-" + pop.screen.name
		function toggle(): void { pop.toggle(-1); }
	}

	function hidden(n: var): bool {
		return n.name.startsWith("easyeffects_") || (n.properties["application.id"] ?? "") === "com.github.wwmm.easyeffects";
	}
	readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio && !hidden(n))
	readonly property var sinks: nodes.filter(n => n.type === PwNodeType.AudioSink)
	readonly property var sources: nodes.filter(n => n.type === PwNodeType.AudioSource)
	readonly property var sink: Pipewire.defaultAudioSink
	readonly property var source: Pipewire.defaultAudioSource
	// one entry per app (three browser tabs are one "Zen ×3"): { name, icon, media (the first stream's title), nodes };
	// its level is its first stream's, and a change goes to all of them (copied from shared/Volume.qml)
	// an app's icon: the one it names, else its desktop entry's, unchecked (Zen calls itself "Zen", its icon
	// zen-browser is only in hicolor, which iconPath's check misses), else its name as an icon name, else a speaker (as shared/Volume.qml)
	function appIcon(n: var, name: string): string {
		const own = n.properties["application.icon-name"] ?? "";
		const entry = DesktopEntries.heuristicLookup(name) ?? DesktopEntries.heuristicLookup(n.properties["application.process.binary"] ?? "");
		return (own && Quickshell.iconPath(own, true)) || (entry?.icon && Quickshell.iconPath(entry.icon))
			|| Quickshell.iconPath(name.toLowerCase(), true) || Quickshell.iconPath("audio-volume-high", true);
	}
	readonly property var apps: {
		const out = [];
		for (const n of nodes.filter(n => n.type === PwNodeType.AudioOutStream)) {
			const name = n.properties["application.name"] || n.name;
			const g = out.find(a => a.name === name);
			if (g) { g.nodes.push(n); continue; }
			out.push({ name: name, media: n.properties["media.name"] ?? "", nodes: [n],
				icon: pop.appIcon(n, name) });
		}
		return out;
	}
	readonly property var shownApps: apps.slice(0, 6)
	// volume and mute are only live on bound nodes
	PwObjectTracker { objects: pop.visible ? pop.nodes : [] }

	function level(n: var): real { return n?.audio?.volume ?? 0; }
	function isMuted(n: var): bool { return n?.audio?.muted ?? false; }
	function setLevel(n: var, v: real): void {
		if (!n?.audio) return;
		n.audio.volume = Math.max(0, Math.min(1, v));
		if (n.audio.muted && v > 0) n.audio.muted = false;
	}
	function muteNode(n: var): void { if (n?.audio) n.audio.muted = !n.audio.muted; }
	function setApp(a: var, v: real): void { a.nodes.forEach(n => setLevel(n, v)); }
	function muteApp(a: var): void { const m = !isMuted(a.nodes[0]); a.nodes.forEach(n => { if (n.audio) n.audio.muted = m; }); }
	// "AD107 High Definition Audio Controller Digital Stereo (HDMI)" -> "AD107 Digital Stereo (HDMI)"
	function short(n: var): string {
		return (n.description || n.nickname || n.name).replace(/\s*(High Definition|HD) Audio Controller/, "");
	}

	readonly property int w: 380
	readonly property color line: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.18)

	component T: Text {
		color: Theme.text
		font { family: Theme.font; weight: Theme.weight; pointSize: Theme.size }
		verticalAlignment: Text.AlignVCenter
		elide: Text.ElideRight
	}
	component Head: T {
		width: pop.w
		height: 26
		color: Theme.dim
	}
	// one level: an optional glyph (a click on it runs tap), a track with a slider over it, the percent
	component Level: Item {
		id: lv
		required property real value
		required property var setTo
		property string glyph: ""
		property bool muted: false
		property var tap: null
		readonly property int gap: glyph === "" ? 0 : 34
		width: pop.w
		height: 26
		MouseArea {
			width: 26
			height: parent.height
			visible: lv.glyph !== ""
			enabled: lv.tap !== null
			hoverEnabled: true
			onClicked: lv.tap?.()
			Rectangle { anchors.fill: parent; color: parent.containsMouse ? Theme.hover : "transparent" }
			T {
				anchors.fill: parent
				horizontalAlignment: Text.AlignHCenter
				text: lv.glyph
				color: lv.muted ? Theme.red : Theme.text
			}
		}
		Item {
			id: track
			x: lv.gap
			width: parent.width - lv.gap - 48
			height: parent.height
			Rectangle {
				anchors.verticalCenter: parent.verticalCenter
				width: parent.width
				height: 4
				color: pop.line
			}
			Rectangle {
				anchors.verticalCenter: parent.verticalCenter
				width: parent.width * Math.min(1, lv.value)
				height: 4
				color: lv.muted ? Theme.dim : Theme.accent
			}
			Rectangle {
				anchors.verticalCenter: parent.verticalCenter
				x: parent.width * Math.min(1, lv.value) - width / 2
				width: 10
				height: 14
				color: lv.muted ? Theme.dim : Theme.text
			}
			MouseArea {
				anchors.fill: parent
				preventStealing: true
				onPressed: m => lv.setTo(m.x / track.width)
				onPositionChanged: m => { if (pressed) lv.setTo(m.x / track.width); }
				onWheel: w => lv.setTo(lv.value + (w.angleDelta.y > 0 ? 0.05 : -0.05))
			}
		}
		T {
			anchors.right: parent.right
			width: 44
			height: parent.height
			horizontalAlignment: Text.AlignRight
			text: Math.round(lv.value * 100) + "%"
			color: lv.muted ? Theme.dim : Theme.text
		}
	}
	// an output or a mic: its name (a click makes it the default, ● marks it)
	component Device: MouseArea {
		id: dev
		required property var modelData
		required property bool isDefault
		required property var choose
		width: pop.w
		height: 24
		hoverEnabled: true
		onClicked: dev.choose(dev.modelData)
		Rectangle { anchors.fill: parent; color: parent.containsMouse ? Theme.hover : "transparent" }
		T {
			anchors { fill: parent; leftMargin: 4 }
			text: (dev.isDefault ? "● " : "○ ") + pop.short(dev.modelData)
			color: dev.isDefault ? Theme.accent : Theme.text
		}
	}
	// an app: its icon and name (a click mutes it), its title, then its level
	component AppRow: Column {
		id: row
		required property var modelData
		readonly property var first: modelData.nodes[0]
		readonly property bool muted: pop.isMuted(first)
		readonly property string name: modelData.name
		readonly property string media: modelData.media
		Item {
			width: pop.w
			height: 24
			MouseArea {
				anchors.fill: parent
				hoverEnabled: true
				onClicked: pop.muteApp(row.modelData)
				Rectangle { anchors.fill: parent; color: parent.containsMouse ? Theme.hover : "transparent" }
			}
			Row {
				x: 4
				anchors.verticalCenter: parent.verticalCenter
				spacing: 8
				IconImage {
					anchors.verticalCenter: parent.verticalCenter
					implicitSize: 16
					source: row.modelData.icon
				}
				T {
					height: 24
					width: pop.w - 28
					color: row.muted ? Theme.dim : Theme.text
					text: row.name + (row.modelData.nodes.length > 1 ? "  ×" + row.modelData.nodes.length : "")
						+ (row.media && row.media !== row.name ? "  ·  " + row.media : "")
				}
			}
		}
		Level {
			value: pop.level(row.first)
			muted: row.muted
			setTo: v => pop.setApp(row.modelData, v)
		}
	}

	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.AllButtons
		onPressed: pop.visible = false
	}

	Rectangle {
		id: box
		x: pop.x0 < 0 ? pop.width - width - 4 : Math.max(4, Math.min(pop.width - width - 4, pop.x0 - width / 2))
		y: pop.bar.height
		width: pop.w + 24
		height: col.implicitHeight + 24
		color: Theme.bg
		border { color: pop.line; width: 1 }
		focus: true
		Keys.onPressed: e => {
			if (e.key === Qt.Key_Escape) pop.visible = false;
			else return;
			e.accepted = true;
		}
		MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

		Column {
			id: col
			x: 12
			y: 12
			spacing: 2

			// the light: brightness (only with a backlight)
			Level {
				visible: Brightness.present
				value: Brightness.percent / 100
				glyph: value < 0.34 ? "󰃞" : value < 0.67 ? "󰃟" : "󰃠"
				setTo: v => Brightness.set(Math.round(v * 100))
			}
			Item { width: 1; height: 8 }
			Head { text: "outputs" }
			// each output: its row (● default, a click chooses it), then its own level
			Repeater {
				model: pop.sinks
				Column {
					id: outRow
					required property var modelData
					Device {
						modelData: outRow.modelData
						isDefault: outRow.modelData === pop.sink
						choose: n => Pipewire.preferredDefaultAudioSink = n
					}
					Level {
						value: pop.level(outRow.modelData)
						muted: pop.isMuted(outRow.modelData)
						glyph: muted ? "󰝟" : value < 0.34 ? "󰕿" : value < 0.67 ? "󰖀" : "󰕾"
						tap: () => pop.muteNode(outRow.modelData)
						setTo: v => pop.setLevel(outRow.modelData, v)
					}
				}
			}
			Item { width: 1; height: 8 }
			Head { text: "mic" }
			// each mic: its row (● default, a click chooses it), then its own level
			Repeater {
				model: pop.sources
				Column {
					id: micRow
					required property var modelData
					Device {
						modelData: micRow.modelData
						isDefault: micRow.modelData === pop.source
						choose: n => Pipewire.preferredDefaultAudioSource = n
					}
					Level {
						value: pop.level(micRow.modelData)
						muted: pop.isMuted(micRow.modelData)
						glyph: muted ? "󰍭" : "󰍬"
						tap: () => pop.muteNode(micRow.modelData)
						setTo: v => pop.setLevel(micRow.modelData, v)
					}
				}
			}
			Item { width: 1; height: 8; visible: pop.apps.length > 0 }
			Head { text: "applications"; visible: pop.apps.length > 0 }
			Repeater {
				model: pop.shownApps
				AppRow {}
			}
			T {
				width: pop.w
				height: 24
				visible: pop.apps.length > pop.shownApps.length
				color: Theme.dim
				text: "+" + (pop.apps.length - pop.shownApps.length) + " more"
			}
		}
	}
}
