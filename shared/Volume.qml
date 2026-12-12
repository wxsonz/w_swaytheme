// Volume: the default output's volume and mute (Pipewire), for the bar's volume label.
//   set(v) 0..1 (unmutes), step(up) 5% a notch, toggleMute()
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
}
