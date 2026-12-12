// Battery: BAT0's charge and state, read again once a minute (with the clock: no timer of its own).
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

	FileView { id: capacity; path: "/sys/class/power_supply/BAT0/capacity"; printErrors: false }
	FileView { id: statusFile; path: "/sys/class/power_supply/BAT0/status"; printErrors: false }
	SystemClock {
		precision: SystemClock.Minutes
		onDateChanged: { capacity.reload(); statusFile.reload(); }
	}
}
