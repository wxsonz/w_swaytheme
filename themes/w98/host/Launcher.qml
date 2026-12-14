// Launcher: w-98's terminal plate over the dithered desktop (specs/launcher.md, w98). The face is the whole
// screen: the desktop under the classic modal dither, and in its middle one plate sized from the screen, with
// the title row (起 LAUNCH, APPS n), the A:\> prompt with what is typed and a block caret, nine rows (the pick
// as one accent bar; each its number, its icon in the kit's .ico box, its name) and the footer of keys.
// Stepped motion: at each open the rows appear one at a time, 40 ms apart.
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.shared

Item {
	id: face
	property var host: null
	readonly property string edges: "top left"
	readonly property int margin: 0
	readonly property int marginTop: 0
	implicitWidth: host?.launchW ?? 0
	implicitHeight: host?.launchH ?? 0

	// 1. sizes from the screen: u is 20 px on a 1440 px high screen
	readonly property int u: Math.max(14, Math.round(height / 72))
	readonly property int plateW: Math.max(30 * u, Math.min(width - 4 * u, Math.round(width * 0.32)))
	readonly property int rowH: Math.round(2.2 * u)
	readonly property int slots: 9
	readonly property var hits: host?.hits ?? []
	readonly property int sel: host?.sel ?? 0

	// 2. the opening: the rows appear one more every 40 ms, from none to nine; the caret blinks while open
	property int shown: 0
	Connections {
		target: face.host
		function onOpensChanged(): void { face.shown = 0; }
	}
	Timer {
		interval: 40
		repeat: true
		running: face.shown < face.slots
		onTriggered: face.shown += 1
	}
	property bool blinkOn: true
	Timer {
		interval: 1000
		repeat: true
		running: face.host?.launching ?? false
		onTriggered: face.blinkOn = !face.blinkOn
	}

	component Mono: Text {
		property real k: 0.8
		color: Style.dim
		font.family: Style.mono
		font.pixelSize: k * face.u
		verticalAlignment: Text.AlignVCenter
	}
	component Body: Text {
		property real k: 1.4
		color: Style.ink
		font.family: Style.font
		font.pixelSize: k * face.u
		verticalAlignment: Text.AlignVCenter
	}
	// a double rule: a 1 px dark line with a 1 px light one beneath
	component Rule: Column {
		Rectangle { width: parent.width; height: 1; color: Style.lo }
		Rectangle { width: parent.width; height: 1; color: Style.hi }
	}

	// 3. the ground: the desktop under the modal dither; a click on it closes
	Image {
		anchors.fill: parent
		fillMode: Image.Tile
		smooth: false
		opacity: 0.6
		source: "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAQAAADYv8WvAAAAEklEQVQI12Ng+M/AwMDAwPAfAAkBAf+taq3NAAAAAElFTkSuQmCC"
	}
	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.AllButtons
		onPressed: face.host.closeLauncher()
	}

	// 4. the plate; a click on it but on nothing of it keeps the launcher open
	MouseArea {
		x: plate.x
		y: plate.y
		width: plate.width
		height: plate.height
		acceptedButtons: Qt.AllButtons
	}
	Rectangle {
		id: plate
		x: Math.round((face.width - width) / 2)
		y: Math.round((face.height - height) * 0.4)
		width: face.plateW
		height: col.height + 2 * Style.bevelPx
		color: Style.plate
		Bevel {}

		Column {
			id: col
			x: Style.bevelPx
			y: Style.bevelPx
			width: plate.width - 2 * Style.bevelPx

			// 4a. the title row: 起 and LAUNCH at the left, APPS <total> at the right, then the double rule
			Item {
				width: col.width
				height: Math.round(2.2 * face.u)
				Row {
					x: Math.round(0.9 * face.u)
					anchors.verticalCenter: parent.verticalCenter
					spacing: Math.round(0.5 * face.u)
					Text {
						text: "起"
						color: Style.accent
						font { family: Style.font; pixelSize: 1.2 * face.u }
						verticalAlignment: Text.AlignVCenter
					}
					Text {
						text: "LAUNCH"
						color: Style.ink
						font { family: Style.telop; weight: Font.Bold; pixelSize: 1.0 * face.u; letterSpacing: 0.08 * face.u; capitalization: Font.AllUppercase }
						verticalAlignment: Text.AlignVCenter
					}
				}
				Mono {
					anchors { right: parent.right; rightMargin: Math.round(0.9 * face.u); verticalCenter: parent.verticalCenter }
					text: "APPS " + (face.host?.total ?? 0)
				}
				Rule {
					anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
				}
			}

			// 4b. the prompt row: A:\> in the accent, what is typed, the block caret; the count at the right
			Item {
				width: col.width
				height: Math.round(3 * face.u)
				Row {
					x: Math.round(0.9 * face.u)
					anchors.verticalCenter: parent.verticalCenter
					spacing: Math.round(0.4 * face.u)
					Text {
						text: "A:\\>"
						color: Style.accent
						font { family: Style.font; pixelSize: 1.5 * face.u }
						verticalAlignment: Text.AlignVCenter
					}
					Body {
						k: 1.5
						text: face.host?.query ?? ""
					}
					Rectangle {
						y: Math.round((parent.height - height) / 2)
						width: Math.round(0.75 * face.u)
						height: Math.round(1.5 * face.u)
						color: Style.ink
						visible: face.blinkOn
					}
				}
				Mono {
					anchors { right: parent.right; rightMargin: Math.round(0.9 * face.u); verticalCenter: parent.verticalCenter }
					text: face.hits.length + " FILES"
				}
				Rule {
					anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
				}
			}

			// 4c. the listing: 0.4u of space, nine rows of 2.2u (the slots with no hit stay empty), 0.4u of space
			Item {
				width: col.width
				height: Math.round(0.4 * face.u)
			}
			Item {
				width: col.width
				height: face.slots * face.rowH

				Repeater {
					model: face.slots
					Item {
						id: row
						required property int index
						readonly property var hit: face.hits[index] ?? null
						readonly property bool picked: hit !== null && index === face.sel
						y: index * face.rowH
						width: row.parent.width
						height: face.rowH
						visible: index < face.shown

						// the pick: one full-width accent bar, with ▶ before the number
						Rectangle {
							anchors.fill: parent
							color: Style.accent
							visible: row.picked
						}
						Text {
							x: Math.round(0.9 * face.u)
							anchors.verticalCenter: parent.verticalCenter
							visible: row.picked
							text: "▶"
							color: Style.accentText
							font { family: Style.glyphs; pixelSize: 0.9 * face.u }
						}
						Mono {
							x: Math.round(2 * face.u)
							height: parent.height
							visible: row.hit !== null
							text: String(row.index + 1)
							color: row.picked ? Style.accentText : Style.dim
						}
						// the app's icon in the kit's .ico box (plate2), 1.6u (the owner, 2026-12-14: icons wanted)
						Rectangle {
							x: Math.round(3.2 * face.u)
							anchors.verticalCenter: parent.verticalCenter
							visible: row.hit !== null
							width: Math.round(1.6 * face.u)
							height: width
							color: Style.plate2
							IconImage {
								anchors.centerIn: parent
								implicitSize: Math.round(1.3 * face.u)
								source: row.hit?.icon ? Quickshell.iconPath(row.hit.icon) : ""
							}
						}
						Body {
							x: Math.round(5.4 * face.u)
							height: parent.height
							visible: row.hit !== null
							text: row.hit?.name ?? ""
							color: row.picked ? Style.accentText : Style.ink
						}
						Mono {
							anchors { right: parent.right; rightMargin: Math.round(0.9 * face.u) }
							height: parent.height
							visible: row.hit !== null
							text: String(row.hit?.kind ?? "").toUpperCase()
							color: row.picked ? Style.accentText : Style.dim
						}
						MouseArea {
							anchors.fill: parent
							enabled: row.hit !== null
							hoverEnabled: true
							onEntered: face.host.select(row.index)
							onClicked: face.host.run(row.index)
						}
					}
				}
				// a miss: FILE NOT FOUND in caution, on the first row's line
				Mono {
					x: Math.round(0.9 * face.u)
					height: face.rowH
					visible: face.hits.length === 0 && face.shown > 0
					text: "FILE NOT FOUND"
					color: Style.caution
				}
			}
			Item {
				width: col.width
				height: Math.round(0.4 * face.u)
			}

			// 4d. the double rule, then the footer: the keys in the ink, the words dim
			Rule {
				width: col.width
			}
			Item {
				width: col.width
				height: Math.round(2.2 * face.u)
				Row {
					x: Math.round(0.9 * face.u)
					anchors.verticalCenter: parent.verticalCenter
					spacing: Math.round(0.8 * face.u)
					Row {
						Mono { color: Style.ink; text: "↑↓" }
						Mono { text: " PICK" }
					}
					Row {
						Mono { color: Style.ink; text: "⏎" }
						Mono { text: " RUN" }
					}
					Row {
						Mono { color: Style.ink; text: "1–9" }
						Mono { text: " QUICK" }
					}
					Row {
						Mono { color: Style.ink; text: "ESC" }
						Mono { text: " CLOSE" }
					}
				}
			}
		}
	}
}
