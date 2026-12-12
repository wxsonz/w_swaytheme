// Calendar: the month, under the clock, when the clock is clicked (shared; its look is the Style). Like Menu.qml, a see-through
// layer over the screen holds it: a click outside, Esc or another click on the clock closes it.
// Today in the accent, weekends dimmer, ISO week numbers at the left, weeks start as the locale
// says. Months: ‹ ›, h/l or arrows, the wheel; t (or a click on the title) comes back to today.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import qs

PanelWindow {
	id: cal
	required property var bar
	screen: bar.screen
	visible: false
	color: "transparent"
	anchors { top: true; bottom: true; left: true; right: true }
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.namespace: "sway-bar-calendar"
	WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

	property date today: new Date()
	property int year: today.getFullYear()
	property int month: today.getMonth()       // 0-11
	readonly property var loc: Qt.locale()
	readonly property int first: loc.firstDayOfWeek   // 0 = Sunday, as Date.getDay()

	function toggle(): void {
		if (visible) {
			visible = false;
			return;
		}
		today = new Date();
		year = today.getFullYear();
		month = today.getMonth();
		visible = true;
		box.forceActiveFocus();
	}
	// qs -p <bar> ipc call calendar-<output> toggle
	IpcHandler {
		target: "calendar-" + cal.screen.name
		function toggle(): void { cal.toggle(); }
	}
	function shift(d: int): void {
		const m = year * 12 + month + d;
		year = Math.floor(m / 12);
		month = m - year * 12;
	}
	function home(): void {
		year = today.getFullYear();
		month = today.getMonth();
	}
	// the six weeks shown: 42 dates from the first week that holds the 1st
	readonly property var days: {
		const one = new Date(year, month, 1);
		const back = (one.getDay() - first + 7) % 7;
		const out = [];
		for (let i = 0; i < 42; i++)
			out.push(new Date(year, month, 1 - back + i));
		return out;
	}
	function isoWeek(d: date): int {
		const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
		t.setUTCDate(t.getUTCDate() + 4 - (t.getUTCDay() || 7));
		return Math.ceil(((t - Date.UTC(t.getUTCFullYear(), 0, 1)) / 86400000 + 1) / 7);
	}
	function same(a: date, b: date): bool {
		return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
	}

	component T: Text {
		color: Style.text
		font { family: Style.font; weight: Style.weight; pointSize: Style.size; variableAxes: Style.axes; capitalization: Style.caps ? Font.AllUppercase : Font.MixedCase }
		horizontalAlignment: Text.AlignHCenter
		verticalAlignment: Text.AlignVCenter
	}

	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.AllButtons
		onPressed: cal.visible = false
	}

	Rectangle {
		id: box
		readonly property int cell: 34
		x: (cal.width - width) / 2
		y: cal.bar.height + Style.popGap
		width: cell * 8 + 24
		height: col.implicitHeight + 24
		color: Style.panel
		radius: Style.radius
		border { color: Style.line; width: Style.border }
		focus: true
		Keys.onPressed: e => {
			if (e.key === Qt.Key_Escape) cal.visible = false;
			else if (e.key === Qt.Key_H || e.key === Qt.Key_Left || e.key === Qt.Key_K || e.key === Qt.Key_Up) cal.shift(-1);
			else if (e.key === Qt.Key_L || e.key === Qt.Key_Right || e.key === Qt.Key_J || e.key === Qt.Key_Down) cal.shift(1);
			else if (e.key === Qt.Key_T || e.key === Qt.Key_Period || e.key === Qt.Key_Home) cal.home();
			else return;
			e.accepted = true;
		}
		MouseArea {
			anchors.fill: parent
			acceptedButtons: Qt.AllButtons
			onWheel: w => cal.shift(w.angleDelta.y > 0 ? -1 : 1)
		}
		Bevel {}

		Column {
			id: col
			x: 12
			y: 12
			spacing: 4

			// today in full, the way KDE's calendar heads it
			T {
				width: box.cell * 8
				height: 26
				readonly property string full: cal.today.toLocaleDateString(cal.loc, "dddd d MMMM yyyy")
				text: Style.titleCaps ? full.toUpperCase() : full
				fontSizeMode: Text.HorizontalFit
				minimumPointSize: 6
				color: Style.accent
				font { family: Style.fontTitle; variableAxes: Style.titleAxes; weight: Style.titleWeight; letterSpacing: Style.titleSpacing; italic: Style.titleItalic }
			}
			// ‹ month year ›
			Item {
				width: box.cell * 8
				height: 30
				MouseArea {
					width: box.cell
					height: parent.height
					hoverEnabled: true
					onClicked: cal.shift(-1)
					Rectangle { anchors.fill: parent; color: parent.containsMouse ? Style.hover : "transparent" }
					T { anchors.fill: parent; text: "‹" }
				}
				MouseArea {
					x: box.cell
					width: parent.width - 2 * box.cell
					height: parent.height
					hoverEnabled: true
					onClicked: cal.home()
					Rectangle { anchors.fill: parent; color: parent.containsMouse ? Style.hover : "transparent" }
					T {
						anchors.fill: parent
						readonly property string month: cal.loc.standaloneMonthName(cal.month) + " " + cal.year
						text: Style.titleCaps ? month.toUpperCase() : month
						fontSizeMode: Text.HorizontalFit
						minimumPointSize: 6
						font { family: Style.fontTitle; variableAxes: Style.titleAxes; weight: Style.titleWeight; letterSpacing: Style.titleSpacing }
					}
				}
				MouseArea {
					anchors.right: parent.right
					width: box.cell
					height: parent.height
					hoverEnabled: true
					onClicked: cal.shift(1)
					Rectangle { anchors.fill: parent; color: parent.containsMouse ? Style.hover : "transparent" }
					T { anchors.fill: parent; text: "›" }
				}
			}
			// the week: an empty corner over the week numbers, then the day names
			Row {
				Item { width: box.cell; height: 24 }
				Repeater {
					model: 7
					T {
						required property int index
						readonly property int day: (cal.first + index) % 7
						width: box.cell
						height: 24
						text: cal.loc.dayName(day, Locale.ShortFormat).slice(0, 2)
						color: Style.dim
					}
				}
			}
			Repeater {
				model: 6
				Row {
					id: week
					required property int index
					T {
						width: box.cell
						height: box.cell
						text: cal.isoWeek(cal.days[week.index * 7])
						color: Qt.rgba(Style.text.r, Style.text.g, Style.text.b, 0.35)
						font.pointSize: Style.size - 1
					}
					Repeater {
						model: 7
						Item {
							required property int index
							readonly property date d: cal.days[week.index * 7 + index]
							readonly property bool now: cal.same(d, cal.today)
							readonly property bool inMonth: d.getMonth() === cal.month
							readonly property bool weekend: d.getDay() === 0 || d.getDay() === 6
							width: box.cell
							height: box.cell
							Rectangle {
								anchors { fill: parent; margins: 2 }
								radius: Math.min(Style.radius, (box.cell - 4) / 2)
								color: parent.now ? Style.accent : "transparent"
							}
							T {
								anchors.fill: parent
								text: parent.d.getDate()
								color: parent.now ? Style.accentText
									: !parent.inMonth ? Qt.rgba(Style.text.r, Style.text.g, Style.text.b, 0.25)
									: parent.weekend ? Style.dim : Style.text
							}
						}
					}
				}
			}
		}
	}
}
