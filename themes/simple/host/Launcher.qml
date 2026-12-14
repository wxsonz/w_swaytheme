// Launcher: simple's menu look (bar/Menu.qml, as the theme panel): the box, a query row with "›" and a
// caret, the separator, rows (icon, name, kind at the right; the pick with the hover fill and the 2 px
// accent bar), and "no match" in the first row when nothing fits. Sizes come from the screen (u, from
// host.launchH; specs/launcher.md, "### simple"): the box is centred near the top, with room for nine
// rows whatever the hits. Quiet motion: it drops in 6 px and fades in, the pick's fill and bar glide.
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.shared

Item {
	id: menu
	property var host: null
	readonly property string edges: "top"
	readonly property int margin: 0
	readonly property int marginTop: Math.round((host?.launchH ?? 0) * 0.22)
	// the unit: 20 px on a 1440 px high screen
	readonly property int u: Math.max(14, Math.round((host?.launchH ?? 0) / 72))
	readonly property int w: host?.launchW ?? 0
	readonly property int rowH: Math.round(1.9 * u)
	implicitWidth: Math.max(28 * u, Math.min(w - 4 * u, Math.round(w * 0.3)))
	implicitHeight: col.implicitHeight + 2
	// the opening: down 6 px and in
	property real openK: 1
	NumberAnimation on openK { id: openAnim; running: false; from: 0; to: 1; duration: 180; easing.type: Easing.OutCubic }
	Connections {
		target: menu.host
		function onOpensChanged(): void { openAnim.restart(); }
	}
	opacity: openK
	transform: Translate { y: (1 - menu.openK) * -6 }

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
		width: menu.width - 2

		// the query row: "› " then what was typed, then a 1 px caret
		Row {
			x: Math.round(0.6 * menu.u)
			height: Math.round(2.2 * menu.u)
			Text {
				id: prompt
				height: parent.height
				verticalAlignment: Text.AlignVCenter
				text: "› " + (menu.host?.query ?? "")
				color: Style.text
				font { family: Style.font; weight: Style.weight; pixelSize: Math.round(0.95 * menu.u) }
			}
			Rectangle {
				anchors.verticalCenter: parent.verticalCenter
				width: 1
				height: Math.round(0.7 * menu.u)
				color: Style.text
			}
		}

		// the separator (Menu.qml's: a 1 px line at 15 %, inset from each side)
		Item {
			width: col.width
			height: Math.round(0.5 * menu.u)
			Rectangle {
				anchors.centerIn: parent
				width: parent.width - Math.round(0.8 * menu.u)
				height: 1
				color: Qt.rgba(Style.text.r, Style.text.g, Style.text.b, 0.15)
			}
		}

		// the rows: nine slots tall, always; the pick's hover tint and accent bar glide from row to row
		Item {
			width: col.width
			height: 9 * menu.rowH

			ListView {
				anchors.fill: parent
				interactive: false
				model: ScriptModel { values: menu.host?.hits ?? []; objectProp: "name" }
				currentIndex: menu.host?.sel ?? 0
				highlightMoveDuration: 140
				highlightMoveVelocity: -1
				highlightResizeDuration: 0
				highlight: Rectangle {
					visible: (menu.host?.hits.length ?? 0) > 0
					color: Style.hover
					Rectangle {
						width: 2
						height: parent.height
						color: Style.accent
					}
				}
				displaced: Transition {
					NumberAnimation { property: "y"; duration: 160; easing.type: Easing.OutCubic }
				}
				delegate: Item {
					id: row
					required property var modelData
					required property int index
					readonly property bool picked: index === (menu.host?.sel ?? -1)
					width: ListView.view.width
					height: menu.rowH

					IconImage {
						id: icon
						x: Math.round(0.6 * menu.u)
						anchors.verticalCenter: parent.verticalCenter
						implicitSize: Math.round(1.2 * menu.u)
						source: row.modelData.icon ? Quickshell.iconPath(row.modelData.icon) : ""
					}
					Text {
						x: Math.round(0.6 * menu.u) + Math.round(1.2 * menu.u) + Math.round(0.6 * menu.u)
						width: parent.width - x - Math.round(0.6 * menu.u) - kindText.implicitWidth - Math.round(0.6 * menu.u)
						height: parent.height
						verticalAlignment: Text.AlignVCenter
						elide: Text.ElideRight
						text: row.modelData.name
						color: Style.text
						font { family: Style.font; weight: Style.weight; pixelSize: Math.round(0.8 * menu.u) }
					}
					Text {
						id: kindText
						anchors.right: parent.right
						anchors.rightMargin: Math.round(0.6 * menu.u)
						height: parent.height
						verticalAlignment: Text.AlignVCenter
						text: row.modelData.kind
						color: Style.dim
						font { family: Style.font; weight: Style.weight; pixelSize: Math.round(0.65 * menu.u) }
					}
					MouseArea {
						anchors.fill: parent
						hoverEnabled: true
						onEntered: menu.host?.select(row.index)
						onClicked: menu.host?.run(row.index)
					}
				}
			}

			// a miss: the first row's place, italic and dim
			Text {
				visible: (menu.host?.hits.length ?? 0) === 0
				width: parent.width
				height: menu.rowH
				leftPadding: Math.round(0.6 * menu.u)
				rightPadding: Math.round(0.6 * menu.u)
				verticalAlignment: Text.AlignVCenter
				elide: Text.ElideRight
				text: "no match"
				color: Style.dim
				font { family: Style.font; weight: Style.weight; pixelSize: Math.round(0.8 * menu.u); italic: true }
			}
		}
	}
}
