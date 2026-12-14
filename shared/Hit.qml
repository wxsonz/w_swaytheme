// Hit: what a click, the wheel and a hover do on one thing of the bar, as simple's bar does them.
// The theme draws the thing and lays a Hit over it: `Hit { owner: bar; does: "task"; task: modelData }`
// (it fills its parent). The property isn't named `bar`: in a Repeater's delegate, `bar: bar` would
// read the Hit's own property, not the bar's id (a delegate's object comes before outer ids).
// `hovered` is for the theme's hover look. The table is in CONTRACT.md.
import QtQuick
import Quickshell
import qs

MouseArea {
	id: hit
	required property var owner     // the bar
	required property string does
	property var task: null
	property var group: null
	property var item: null
	readonly property bool hovered: containsMouse
	anchors.fill: parent
	hoverEnabled: does !== "bar"
	acceptedButtons: does === "bar" ? Qt.RightButton : Qt.AllButtons

	// x in the bar's coordinates, and a menu from Desk opened there
	function at(mx: real): real { return mapToItem(null, mx, 0).x; }
	function menu(m: var, x: real): void { owner.menu.open(x, m.title, m.items, m.pick, m.here); }
	function trayMenu(x: real): void {
		if (item.hasMenu)
			owner.menu.openTray(x - 200, item.tooltipTitle || item.title || item.id, item.menu);
	}
	// per thing: left, middle, right (x: where), wheel (up: bool, dy: the raw delta); a right
	// click not listed opens the bar's menu, any other button not listed does nothing
	function row(): var {
		const d = owner.desk;
		return ({
			bar: {},
			map: { left: () => d.overview() },
			group: { left: () => d.cycle(group), right: x => menu(d.groupMenu(group), x) },
			task: { left: () => d.activate(task), right: x => menu(d.taskMenu(task), x) },
			clock: { left: () => owner.calendar.toggle(), right: x => menu(d.clockMenu(() => owner.calendar.toggle()), x - 120) },
			rec: { left: () => Recorder.toggle(), right: x => menu(d.recMenu(), x - 160) },
			themes: { left: () => Themes.toggle() },
			volume: { left: () => owner.audio.toggle(at(width / 2)), right: x => menu(d.volumeMenu(), x - 120),
				middle: () => Volume.toggleMute(), wheel: up => Volume.step(up) },
			brightness: { left: () => owner.audio.toggle(at(width / 2)), middle: () => Brightness.toggle(),
				right: x => menu(d.brightnessMenu(), x - 120),
				wheel: up => Brightness.step(up) },
			power: { left: () => owner.stats.toggle(at(width / 2)), middle: () => Stats.next(),
				right: x => menu(d.powerMenu(() => owner.stats.toggle(at(width / 2))), x - 160) },
			tray: { left: x => item.onlyMenu ? trayMenu(x) : item.activate(), middle: () => item.secondaryActivate(),
				right: x => trayMenu(x), wheel: (up, dy) => item.scroll(dy, false) },
		})[does] ?? {};
	}
	onClicked: mouse => {
		const r = row(), x = at(mouse.x);
		if (mouse.button === Qt.LeftButton && r.left) r.left(x);
		else if (mouse.button === Qt.MiddleButton && r.middle) r.middle(x);
		else if (mouse.button === Qt.RightButton)
			r.right ? r.right(x) : menu(owner.desk.barMenu(() => menu(owner.desk.recMenu(), x)), x);
	}
	onWheel: wheel => {
		const r = row();
		if (r.wheel) r.wheel(wheel.angleDelta.y > 0, wheel.angleDelta.y);
	}
}
