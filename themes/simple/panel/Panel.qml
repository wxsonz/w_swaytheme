// Panel: simple's theme panel in simple's own popup look (bar/Menu.qml: the box, the title row, 26 px
// rows with the hover fill and the 2 px accent bar, the separator), with the pick's desk picture and
// line under them (specs/panel.md, "## simple"). No motion. Behaviour is shared/PanelShell.qml's; this
// file draws.
import QtQuick
import qs.shared

Item {
	id: face
	property var session: null
	property var screen: null
	readonly property int rightGap: 4
	width: 360
	height: col.height + 2

	// 1. what it shows
	readonly property var themes: session?.themes ?? []
	readonly property var pick: session?.picked ?? null
	readonly property var worn: session?.worn ?? null
	readonly property string phase: session?.phase ?? "idle"
	function status(): string {
		const title = pick?.title ?? "";
		switch (phase) {
		case "busy": return "switching to " + title + "…";
		case "done": return "now " + title;
		case "same": return "already in use";
		case "fail": return session?.message ?? "";
		default: return "enter switch · esc close";
		}
	}

	// the box (Menu.qml's: panel fill, 1 px line, no radius)
	Rectangle {
		anchors.fill: parent
		color: Style.panel
		border { width: 1; color: Style.line }
	}

	Column {
		id: col
		x: 1
		y: 1
		width: face.width - 2

		// 2. the title row (Menu.qml's title: 24 px, italic, dim)
		Text {
			width: parent.width
			height: 24
			leftPadding: 12
			rightPadding: 12
			verticalAlignment: Text.AlignVCenter
			elide: Text.ElideRight
			text: "themes"
			color: Style.dim
			font { family: Style.font; weight: Style.weight; pointSize: Style.size; italic: true }
		}

		// 3. the themes: 26 px rows; ✓ on the worn one, the pick with the hover fill and accent bar
		Repeater {
			model: face.themes
			Item {
				id: row
				required property var modelData
				readonly property bool isPick: face.pick !== null && modelData.name === face.pick.name
				readonly property bool isWorn: face.worn !== null && modelData.name === face.worn.name
				width: col.width
				height: 26
				Rectangle {
					anchors.fill: parent
					visible: row.isPick
					color: Style.hover
				}
				Rectangle {
					visible: row.isPick
					width: 2
					height: parent.height
					color: Style.accent
				}
				Text {
					anchors.fill: parent
					leftPadding: 12
					rightPadding: 12
					verticalAlignment: Text.AlignVCenter
					elide: Text.ElideRight
					text: (row.isWorn ? "✓ " : "  ") + row.modelData.title
					color: Style.text
					font { family: Style.font; weight: Style.weight; pointSize: Style.size }
				}
				MouseArea {
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onEntered: face.session.select(row.modelData.name)
					onClicked: { face.session.select(row.modelData.name); face.session.go(); }
				}
			}
		}

		// 4. the separator (Menu.qml's: 9 px, 1 px line at 15%, the width less 16)
		Item {
			width: col.width
			height: 9
			Rectangle {
				anchors.centerIn: parent
				width: parent.width - 16
				height: 1
				color: Qt.rgba(Style.text.r, Style.text.g, Style.text.b, 0.15)
			}
		}

		// 5. the pick's desk picture, 336 wide at 16:9; a stand-in while it is not loaded
		Item {
			width: col.width
			height: 189
			Picture {
				x: 12
				width: 336
				height: 189
				source: face.pick?.desk ?? ""
				stand: Style.faint
				Text {
					anchors.fill: parent
					visible: !parent.ok
					horizontalAlignment: Text.AlignHCenter
					verticalAlignment: Text.AlignVCenter
					text: face.pick?.short ?? ""
					color: Style.dim
					font { family: Style.font; weight: Style.weight; pointSize: Style.size + 14 }
				}
			}
			// a 1 px frame (the box's line): simple's desk shares the panel's fill
			Rectangle {
				x: 11
				y: -1
				width: 338
				height: 191
				color: "transparent"
				border { width: 1; color: Style.line }
			}
		}

		// 6. the pick's line, wrapped (padding 6 12)
		Text {
			width: col.width
			leftPadding: 12
			rightPadding: 12
			topPadding: 6
			bottomPadding: 6
			wrapMode: Text.WordWrap
			text: face.pick?.line ?? ""
			color: Style.dim
			font { family: Style.font; weight: Style.weight; pointSize: Style.size }
		}

		// 7. the last row (24 px, italic, dim): the keys, or the phase's text (a failure in red)
		Text {
			width: col.width
			height: 24
			leftPadding: 12
			rightPadding: 12
			verticalAlignment: Text.AlignVCenter
			elide: Text.ElideRight
			text: face.status()
			color: face.phase === "fail" ? Style.red : Style.dim
			font { family: Style.font; weight: Style.weight; pointSize: Style.size; italic: true }
		}
	}
}
