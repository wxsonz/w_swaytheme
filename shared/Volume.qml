// Volume: the default output's volume and mute (Pipewire), for the bar's volume label; the devices, the
// mic and the apps playing, for the sound panel and the menu. set(v) 0..1 (unmutes), step(up) 5% a notch,
// toggleMute(), choose(n) an output; the same per node: level(n), setLevel(n, v), muteNode(n).
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
	id: root
	readonly property var sink: Pipewire.defaultAudioSink
	readonly property bool ready: !!(sink && sink.audio)
	readonly property bool muted: sink?.audio?.muted ?? false
	readonly property real value: sink?.audio?.volume ?? 0
	PwObjectTracker { objects: root.sink ? [root.sink] : [] }

	function set(v: real): void {
		if (!ready) return;
		sink.audio.volume = Math.max(0, Math.min(1, v));
		sink.audio.muted = false;
	}
	function step(up: bool): void { set(value + (up ? 0.05 : -0.05)); }
	function toggleMute(): void { if (ready) sink.audio.muted = !muted; }

	// the devices and streams: Easy Effects' own sink and source are left out (apps play through it)
	function hidden(n: var): bool {
		return n.name.startsWith("easyeffects_") || (n.properties["application.id"] ?? "") === "com.github.wwmm.easyeffects";
	}
	readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio && !hidden(n))
	readonly property var sinks: nodes.filter(n => n.type === PwNodeType.AudioSink)
	function choose(n: var): void { Pipewire.preferredDefaultAudioSink = n; }
	// the mic: the default input and the inputs to choose from
	readonly property var source: Pipewire.defaultAudioSource
	readonly property var sources: nodes.filter(n => n.type === PwNodeType.AudioSource)
	function chooseSource(n: var): void { Pipewire.preferredDefaultAudioSource = n; }
	// any node's level (only live on a tracked node: the panel tracks `nodes` while open)
	function level(n: var): real { return n?.audio?.volume ?? 0; }
	function isMuted(n: var): bool { return n?.audio?.muted ?? false; }
	function setLevel(n: var, v: real): void {
		if (!n?.audio) return;
		n.audio.volume = Math.max(0, Math.min(1, v));
		if (n.audio.muted && v > 0) n.audio.muted = false;
	}
	function muteNode(n: var): void { if (n?.audio) n.audio.muted = !n.audio.muted; }
	// the apps playing, one entry per app (three browser tabs are one "Zen ×3"): { name, icon, media (the
	// first stream's title), nodes }; its level is its first stream's, and a change goes to all of them
	readonly property var apps: {
		const out = [];
		for (const n of nodes.filter(n => n.type === PwNodeType.AudioOutStream)) {
			const name = n.properties["application.name"] || n.name;
			const g = out.find(a => a.name === name);
			if (g) { g.nodes.push(n); continue; }
			out.push({ name: name, media: n.properties["media.name"] ?? "", nodes: [n],
				icon: root.appIcon(n, name) });
		}
		return out;
	}
	// an app's icon: the one it names, else its desktop entry's, unchecked (Zen calls itself "Zen", its icon
	// zen-browser is only in hicolor, which iconPath's check misses), else its name as an icon name, else a speaker
	function appIcon(n: var, name: string): string {
		const own = n.properties["application.icon-name"] ?? "";
		const entry = DesktopEntries.heuristicLookup(name) ?? DesktopEntries.heuristicLookup(n.properties["application.process.binary"] ?? "");
		return (own && Quickshell.iconPath(own, true)) || (entry?.icon && Quickshell.iconPath(entry.icon))
			|| Quickshell.iconPath(name.toLowerCase(), true) || Quickshell.iconPath("audio-volume-high", true);
	}
	function setApp(a: var, v: real): void { a.nodes.forEach(n => setLevel(n, v)); }
	function muteApp(a: var): void { const m = !isMuted(a.nodes[0]); a.nodes.forEach(n => { if (n.audio) n.audio.muted = m; }); }
	// "AD107 High Definition Audio Controller Digital Stereo (HDMI)" -> "AD107 Digital Stereo (HDMI)"
	function short(n: var): string {
		return (n.description || n.nickname || n.name).replace(/\s*(High Definition|HD) Audio Controller/, "");
	}
}
