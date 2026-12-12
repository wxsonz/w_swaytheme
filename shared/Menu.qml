// Menu: the bar's right-click menu (shared: every theme's; its look is the theme's Style). A see-through layer over the whole screen holds it, so a
// click anywhere else closes it; Esc too. Keys: j/k or arrows move, Enter or l picks.
//   open(x, title, items, pick)
// items: [{ label, act: function, on: bool (a check mark), off: bool (greyed) } | { sep: true }]
// pick: optional function(n): a 5x5 grid of desktops under the items ("move to"), n from 1.
//   openTray(x, title, menu)
// a tray app's menu (dbusmenu), drawn the same way from its entries; a submenu opens in place,
// with "‹ back" on top.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs

PanelWindow {
	id: pop
	required property var bar
	screen: bar.screen
	visible: false
	color: "transparent"
	anchors { top: true; bottom: true; left: true; right: true }
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.namespace: "sway-bar-menu"
	WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

	property string title: ""
	property var items: []
	property var pick: null
	property int here: -1        // the grid's current desktop, marked
	property int x0: 0
	property int sel: -1
	// a tray menu: levels[0] is the app's menu, then each submenu opened in it. Every level keeps
	// its own opener open: closing a menu frees its entries, so a submenu whose parent closed is gone.
	property var levels: []
	readonly property var openers: [o0, o1, o2]
	readonly property var shown: levels.length > 0 ? trayItems(openers[levels.length - 1].children.values) : items

	QsMenuOpener { id: o0; menu: pop.levels[0] ?? null }
	QsMenuOpener { id: o1; menu: pop.levels[1] ?? null }
	QsMenuOpener { id: o2; menu: pop.levels[2] ?? null }

	function trayItems(entries: var): var {
		const out = pop.levels.length < 2 ? [] : [
			{ label: "‹ back", keep: true, act: () => pop.levels = pop.levels.slice(0, -1) },
			{ sep: true }];
		for (const e of entries) {
			if (e.isSeparator) {
				out.push({ sep: true });
				continue;
			}
			const deeper = e.hasChildren && pop.levels.length < pop.openers.length;
			out.push({
				label: e.text.replace(/_(.)/g, "$1") + (e.hasChildren ? "  ›" : ""),   // "_" marks a mnemonic
				off: !e.enabled || (e.hasChildren && !deeper),
				on: e.buttonType !== QsMenuButtonType.None && e.checkState === Qt.Checked,
				keep: e.hasChildren,
				act: e.hasChildren ? () => pop.levels = pop.levels.concat([e]) : () => e.triggered(),
			});
		}
		return out;
	}
	function openTray(x: int, title: string, menu: var): void {
		open(x, title, [], null, -1);
		levels = [menu];
	}

	function open(x: int, title: string, items: var, pick: var, here: int): void {
		pop.title = title;
		pop.items = items;
		pop.pick = pick ?? null;
		pop.here = here ?? -1;
		pop.sel = -1;
		pop.levels = [];
		pop.x0 = x;
		pop.visible = true;
		box.forceActiveFocus();
	}
	function close(): void { visible = false; levels = []; }
	function run(i: int): void {
		const it = shown[i];
		if (!it || it.sep || it.off)
			return;
		if (it.keep) {
			sel = -1;
			it.act();
			return;
		}
		close();
		it.act();
	}
	function step(d: int): void {
		let i = sel;
		for (let n = 0; n < shown.length; n++) {
			i = (i + d + shown.length) % shown.length;
			if (!shown[i].sep && !shown[i].off) { sel = i; return; }
		}
	}

	FontMetrics {
		id: metrics
		font { family: Style.font; weight: Style.weight; pointSize: Style.size; variableAxes: Style.axes; capitalization: Style.caps ? Font.AllUppercase : Font.MixedCase }
	}

	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.AllButtons
		onPressed: pop.close()
	}

	Rectangle {
		id: box
		x: Math.max(4, Math.min(pop.x0, pop.width - width - 4))
		y: pop.bar.height + Style.popGap
		// 240 wide, or as wide as its longest line
		width: Math.max(240, ...pop.shown.map(i => i.sep ? 0 : metrics.advanceWidth("✓ " + (i.label ?? "")) + 28))
		height: col.implicitHeight + 12
		color: Style.panel
		radius: Style.radius
		border { color: Style.line; width: Style.border }
		focus: true
		Keys.onPressed: e => {
			if (e.key === Qt.Key_Escape || e.key === Qt.Key_H) pop.close();
			else if (e.key === Qt.Key_J || e.key === Qt.Key_Down) pop.step(1);
			else if (e.key === Qt.Key_K || e.key === Qt.Key_Up) pop.step(-1);
			else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_L) pop.run(pop.sel);
			else return;
			e.accepted = true;
		}
		// a click inside the box but not on an item keeps it open
		MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
		Bevel {}

		Column {
			id: col
			x: 1
			y: 6
			width: parent.width - 2

			Text {
				visible: pop.title !== ""
				width: parent.width
				height: 24
				leftPadding: 12
				rightPadding: 12
				verticalAlignment: Text.AlignVCenter
				elide: Text.ElideRight
				text: Style.titleCaps ? pop.title.toUpperCase() : pop.title
				color: Style.dim
				font { family: Style.fontTitle; variableAxes: Style.titleAxes; weight: Style.titleWeight; pointSize: Style.size; italic: Style.titleItalic;
					letterSpacing: Style.titleSpacing }
			}
			Repeater {
				model: pop.shown
				Item {
					required property var modelData
					required property int index
					width: col.width
					height: modelData.sep ? 9 : Style.row
					Rectangle {
						visible: !!parent.modelData.sep
						anchors.centerIn: parent
						width: parent.width - 16
						height: 1
						color: Style.line
					}
					MouseArea {
						id: area
						visible: !parent.modelData.sep
						anchors.fill: parent
						hoverEnabled: true
						onEntered: pop.sel = parent.index
						onClicked: pop.run(parent.index)
						readonly property bool picked: pop.sel === parent.index && !parent.modelData.off
						Rectangle {
							anchors.fill: parent
							color: area.picked ? (Style.selFill ? Style.accent : Style.hover) : "transparent"
						}
						Rectangle {
							visible: area.picked && !Style.selFill
							width: 2
							height: parent.height
							color: Style.accent
						}
						Text {
							anchors.fill: parent
							leftPadding: 12
							rightPadding: 12
							verticalAlignment: Text.AlignVCenter
							text: (parent.parent.modelData.on ? "✓ " : "  ") + (parent.parent.modelData.label ?? "")
							color: area.picked && Style.selFill ? Style.accentText : parent.parent.modelData.off ? Style.dim : Style.text
							font { family: Style.font; weight: Style.weight; pointSize: Style.size; variableAxes: Style.axes; capitalization: Style.caps ? Font.AllUppercase : Font.MixedCase }
						}
					}
				}
			}

			// move to: the 5x5 grid, the window's desktop marked
			Item {
				visible: pop.pick !== null
				width: col.width
				height: visible ? grid.height + 34 : 0
				Text {
					x: 12
					height: 24
					verticalAlignment: Text.AlignVCenter
					text: Style.titleCaps ? "MOVE TO" : "move to"
					color: Style.dim
					font { family: Style.fontTitle; variableAxes: Style.titleAxes; weight: Style.titleWeight; pointSize: Style.size; italic: Style.titleItalic;
						letterSpacing: Style.titleSpacing }
				}
				Grid {
					id: grid
					x: 12
					y: 26
					columns: 5
					spacing: 4
					Repeater {
						model: 25
						MouseArea {
							required property int index
							readonly property int n: index + 1
							width: 38
							height: 22
							hoverEnabled: true
							onClicked: { const f = pop.pick; pop.close(); f(n); }
							Rectangle {
								anchors.fill: parent
								radius: Math.min(Style.radius, 4)
								color: parent.containsMouse ? Style.accent
									: parent.n === pop.here ? Qt.rgba(Style.accent.r, Style.accent.g, Style.accent.b, 0.3)
									: Qt.rgba(Style.text.r, Style.text.g, Style.text.b, 0.07)
							}
							Text {
								anchors.centerIn: parent
								text: ((parent.n - 1) % 5 + 1) + ":" + (Math.floor((parent.n - 1) / 5) + 1)
								color: parent.containsMouse ? Style.accentText : Style.dim
								font { family: Style.font; weight: Style.weight; pointSize: Style.size - 1 }
							}
						}
					}
				}
			}
		}
	}
}
