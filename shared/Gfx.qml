// Gfx: the laptop's graphics setup, for the battery's menu: what runs now (the firmware's MUX and the
// RTX 4060's power) and what the next boot will be (supergfxd's config, followed as gfx rewrites it).
// set(id) opens a terminal running ~/.local/bin/gfx <id>: it asks for sudo and offers the reboot.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
	id: root
	// SWAYTHEME_GFX: a folder holding attributes/ and supergfxd.conf instead of the real ones (tools/shots)
	readonly property string fixture: Quickshell.env("SWAYTHEME_GFX") || ""
	readonly property string attrs: fixture ? fixture + "/attributes" : "/sys/class/firmware-attributes/asus-armoury/attributes"
	readonly property string conf: fixture ? fixture + "/supergfxd.conf" : "/etc/supergfxd.conf"
	readonly property string gfx: Quickshell.env("HOME") + "/.local/bin/gfx"

	// the setups, as gfx names them, with its 3-letter code and a line on each
	readonly property var modes: [
		{ id: "igpu", code: "igp", about: "iGPU only, RTX 4060 off" },
		{ id: "hybrid", code: "hyb", about: "iGPU panel, 4060 for prime-run" },
		{ id: "dgpu", code: "dgp", about: "panel on the 4060 (MUX)" },
	]
	readonly property bool present: mux.text().trim() !== ""
	// now: the MUX on the 4060 is dgpu; else the 4060 powered off is igpu; else hybrid
	readonly property string now: !present ? "" : mux.text().trim() === "0" ? "dgpu"
		: off.text().trim() === "1" ? "igpu" : "hybrid"
	// next boot: supergfxd's mode (gfx writes it with every switch)
	readonly property string next: {
		const m = (conf_.text().match(/"mode":\s*"([^"]*)"/) ?? [])[1];
		return m === "Integrated" ? "igpu" : m === "Hybrid" ? "hybrid" : m === "AsusMuxDgpu" ? "dgpu" : now;
	}
	readonly property bool pending: present && next !== now
	readonly property string code: codeOf(now)
	readonly property string nextCode: codeOf(next)
	function codeOf(id: string): string { return (modes.find(m => m.id === id) ?? { code: "" }).code; }

	// the firmware's values only change with a reboot: read once
	FileView { id: mux; path: root.attrs + "/gpu_mux_mode/current_value"; printErrors: false }
	FileView { id: off; path: root.attrs + "/dgpu_disable/current_value"; printErrors: false }
	FileView { id: conf_; path: root.conf; printErrors: false; watchChanges: true; onFileChanged: reload() }

	function set(id: string): void {
		Quickshell.execDetached(["ghostty", "--wait-after-command=true", "--title=gfx " + id, "-e", gfx, id]);
	}
}
