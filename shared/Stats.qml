// Stats: the machine's readings for the bar's stats item and its panel (StatsPanel). The power
// profile comes from power-profiles-daemon, which tells (no polling). The rest is stats-read's line:
// once a minute with the clock (and once 3 s after the start), at a profile change or a plug, and every
// second while a panel is open.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
	id: root
	// 1. the power profile: 0 power-saver, 1 balanced, 2 performance
	readonly property var names: ["power-saver", "balanced", "performance"]
	readonly property var codes: ["eco", "bal", "perf"]
	readonly property var enums: [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance]
	property int fixedProfile: -1                 // a fixture's (tools/shots)
	readonly property int profile: fixedProfile >= 0 ? fixedProfile : Math.max(0, enums.indexOf(PowerProfiles.profile))
	readonly property string code: codes[profile]
	function setProfile(i: int): void {
		if (i < 0 || i > 2 || (i === 2 && !PowerProfiles.hasPerformanceProfile)) return;
		PowerProfiles.profile = enums[i];
	}
	readonly property bool canPerf: PowerProfiles.hasPerformanceProfile
	function next(): void { setProfile((profile + 1) % (canPerf ? 3 : 2)); }

	// 2. the readings; -1 (or an empty list): this machine has none, or none was read yet
	property var raw: ({})
	property real load: -1                        // the CPU's busy share, 0..1, since the reading before
	property var history: []                      // the last 12 loads read while no panel shows (about a minute apart), oldest first
	property var gpuHistory: []                   // the same for gpuNow, 0..1
	readonly property bool onAc: raw.ac === 1
	readonly property int temp: raw.temp > 0 ? Math.round(raw.temp / 1000) : -1          // °C, the CPU
	readonly property real watts: !onAc && raw.draw > 0 ? raw.draw / 1e6 : -1            // the whole machine, on battery only
	readonly property real pkgWatts: raw.pkg > 0 ? raw.pkg / 1e6 : -1                    // the CPU package
	readonly property real ghz: raw.khz > 0 ? raw.khz / 1e6 : -1                         // the fastest core now
	readonly property real capGhz: raw.cap > 0 ? raw.cap / 1e6 : -1                      // the highest clock allowed
	readonly property real memTotal: raw.memTotal > 0 ? raw.memTotal / 1048576 : -1      // GiB
	readonly property real memUsed: memTotal > 0 ? (raw.memTotal - raw.memAvail) / 1048576 : -1
	readonly property int gpu: raw.gpu ?? -1                                             // % busy
	readonly property int gpuTemp: raw.gpuTemp > 0 ? Math.round(raw.gpuTemp / 1000) : -1
	readonly property int dgpu: raw.dgpu ?? -1                                           // % busy, the NVIDIA card while awake
	readonly property int dgpuTemp: raw.dgpuTemp > 0 ? Math.round(raw.dgpuTemp / 1000) : -1
	// the GPU doing the work: the NVIDIA card while it is awake, else the amdgpu one
	readonly property int gpuNow: dgpu >= 0 ? dgpu : gpu
	readonly property string gpuName: dgpu >= 0 ? "dgpu" : "igpu"
	readonly property int gpuTempNow: dgpu >= 0 ? dgpuTemp : gpuTemp            // °C, of gpuNow's card
	readonly property int ssd: raw.ssd > 0 ? Math.round(raw.ssd / 1000) : -1             // °C
	readonly property int health: raw.full > 0 && raw.design > 0 ? Math.round(raw.full * 100 / raw.design) : -1   // % of the new battery
	readonly property int cycles: raw.cycles ?? -1
	readonly property var fans: raw.fans ?? []                                           // [{ l: "cpu_fan", v: rpm }]

	// 3. reading: each open panel counts one watcher; while there is one, the reader loops
	property int watchers: 0
	readonly property bool live: watchers > 0
	readonly property string fixture: Quickshell.env("SWAYTHEME_STATS") || ""    // a file with one line, never the real machine
	// the reader is next to this file: in the bar's shared/, or in the bar's own folder (simple)
	readonly property var reader: ["sh", "-c", 'r=$0/shared/stats-read; [ -x "$r" ] || r=$0/stats-read; exec "$r" "$@"', Quickshell.shellDir]
	function take(line: string): void {
		let j;
		try { j = JSON.parse(line); } catch (e) { return; }
		if (raw.total > 0 && j.total > raw.total) load = (j.busy - raw.busy) / (j.total - raw.total);
		if (j.profile !== undefined) fixedProfile = j.profile;
		if (j.load !== undefined) load = j.load;
		const fresh = !live && j.total !== raw.total;     // a minute reading, not the panel's per-second one
		if (j.history !== undefined) history = j.history;
		else if (load >= 0 && fresh) history = history.concat([load]).slice(-12);
		const g = (j.dgpu ?? -1) >= 0 ? j.dgpu : (j.gpu ?? -1);
		if (j.gpuHistory !== undefined) gpuHistory = j.gpuHistory;
		else if (g >= 0 && fresh) gpuHistory = gpuHistory.concat([g / 100]).slice(-12);
		raw = j;
	}
	function read(): void { if (!fixture && !live) once.running = true; }
	Process {
		id: once
		command: root.reader
		stdout: SplitParser { onRead: line => root.take(line) }
	}
	Process {
		running: root.live && !root.fixture
		command: root.reader.concat(["1"])
		stdout: SplitParser { onRead: line => root.take(line) }
	}
	FileView {
		path: root.fixture
		printErrors: false
		onLoaded: root.take(text())
	}
	SystemClock {
		precision: SystemClock.Minutes
		onDateChanged: root.read()
	}
	Connections {
		target: PowerProfiles
		function onProfileChanged(): void { root.read(); }
	}
	Connections {
		target: UPower
		function onOnBatteryChanged(): void { root.read(); }
	}
	// the CPU's share needs two readings: the second comes 3 s after the first, once, so the bar shows
	// it without waiting a minute (then the clock's tick goes on alone)
	Timer {
		id: second
		interval: 3000
		onTriggered: root.read()
	}
	Component.onCompleted: { read(); second.start(); }
}
