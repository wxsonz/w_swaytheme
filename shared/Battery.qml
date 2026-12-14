// Battery: BAT0's charge and state, read again once a minute (with the clock: no timer of its own).
// While discharging, `left` is the time the charge lasts at the present draw ("3:25"), else "".
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
	id: root
	readonly property int percent: parseInt(capacity.text().trim()) || 0
	readonly property string status: statusFile.text().trim()           // Charging | Discharging | Full | Not charging
	readonly property bool charging: status === "Charging" || status === "Full"
	readonly property bool present: capacity.text().trim() !== ""
	// minutes left at the present draw: energy_now / power_now (µWh, µW), or charge_now / current_now
	// (µAh, µA) on batteries that report charge; -1 when not discharging or the draw is unknown
	readonly property int minutesLeft: {
		if (status !== "Discharging") return -1;
		const e = parseInt(energyNow.text()), p = parseInt(powerNow.text());
		if (e > 0 && p > 0) return Math.round(e / p * 60);
		const c = parseInt(chargeNow.text()), i = parseInt(currentNow.text());
		if (c > 0 && i > 0) return Math.round(c / i * 60);
		return -1;
	}
	readonly property string left: minutesLeft < 0 ? ""
		: Math.floor(minutesLeft / 60) + ":" + String(minutesLeft % 60).padStart(2, "0")

	FileView { id: capacity; path: "/sys/class/power_supply/BAT0/capacity"; printErrors: false }
	FileView { id: statusFile; path: "/sys/class/power_supply/BAT0/status"; printErrors: false }
	FileView { id: energyNow; path: "/sys/class/power_supply/BAT0/energy_now"; printErrors: false }
	FileView { id: powerNow; path: "/sys/class/power_supply/BAT0/power_now"; printErrors: false }
	FileView { id: chargeNow; path: "/sys/class/power_supply/BAT0/charge_now"; printErrors: false }
	FileView { id: currentNow; path: "/sys/class/power_supply/BAT0/current_now"; printErrors: false }
	SystemClock {
		precision: SystemClock.Minutes
		onDateChanged: {
			capacity.reload(); statusFile.reload();
			energyNow.reload(); powerNow.reload(); chargeNow.reload(); currentNow.reload();
		}
	}
}
