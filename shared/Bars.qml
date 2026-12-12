// Bars: a theme's bar, wired: on each screen its Desk (shared state), the theme's Bar, and the shared
// popups (Menu, Calendar, AudioPanel). A theme's bar/shell.qml is `ShellRoot { Bars {} }`; its
// Bar.qml takes modelData (the screen), desk, menu, calendar and audio (CONTRACT.md).
import QtQuick
import Quickshell
import Quickshell.Io
import qs

Scope {
	// no "Quickshell reloaded" popup after a live reload: under sway it stays on screen
	Connections {
		target: Quickshell
		function onReloadCompleted() { Quickshell.inhibitReloadPopup(); }
	}
	// qs -p <bar> ipc call themes shown true|false: the theme panel opened or closed (it and
	// swaytheme say so); the bar's themes button shows it
	IpcHandler {
		target: "themes"
		function shown(on: bool): void { Themes.shown = on; }
	}
	Variants {
		model: Quickshell.screens
		Scope {
			id: one
			required property ShellScreen modelData
			Desk { id: desk; screen: one.modelData }
			Bar { id: bar; modelData: one.modelData; desk: desk; menu: menu; calendar: calendar; audio: audio }
			Menu { id: menu; bar: bar }
			Calendar { id: calendar; bar: bar }
			AudioPanel { id: audio; bar: bar }
			// qs -p <bar> ipc call menu-<output> open | task: the bar's menu, or the first task's
			IpcHandler {
				target: "menu-" + one.modelData.name
				function open(): void {
					const m = desk.barMenu();
					menu.open(bar.width / 2 - 120, m.title, m.items, m.pick, m.here);
				}
				function task(): void {
					const t = desk.tasks[0];
					if (!t) return;
					const m = desk.taskMenu(t);
					menu.open(240, m.title, m.items, m.pick, m.here);
				}
				function close(): void { menu.close(); }
			}
		}
	}
}
