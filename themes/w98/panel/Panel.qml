// Panel: w-98's theme panel (kit section w-98 "Themes 調", .plate.tp; specs/w98.md "Theme panel"). A plate
// 576 wide: the title row, the themes in a list (the pick reverse video, NOW on the worn one), the about
// block, the sunk desk preview with its lock inset, the failure tape and the key footer. Eight pips fill
// while a switch runs. Behaviour is shared/PanelShell.qml's; this file draws.
import QtQuick
import QtQuick.Shapes
import qs.shared

Item {
	id: face
	property var session: null
	property var screen: null
	readonly property int rightGap: 40
	width: 576
	height: plate.height

	// 1. what it shows
	readonly property var themes: session?.themes ?? []
	readonly property var pick: session?.picked ?? null
	readonly property var worn: session?.worn ?? null
	readonly property string phase: session?.phase ?? "idle"
	readonly property int count: themes.length
	readonly property int pickNum: pick ? session.index(pick.name) + 1 : 0
	readonly property string tag: pick ? String(pick.short).toUpperCase() : ""
	readonly property string status: phase === "busy" ? "SWITCHING → " + tag
		: phase === "done" ? "WORN · " + tag
		: phase === "same" ? "ALREADY WORN" : ""
	function pad(n: int): string { return String(n).padStart(2, "0"); }
	function isPick(t: var): bool { return pick !== null && t.name === pick.name; }
	function isWorn(t: var): bool { return worn !== null && t.name === worn.name; }
	// the chevrons of the tape: lo stripes 8 px wide, 16 px apart, slanted 45 degrees up to the right
	function chevronPath(w: real): string {
		let d = "";
		for (let x = -24; x < w; x += 16)
			d += "M" + x + " 24L" + (x + 8) + " 24L" + (x + 32) + " 0L" + (x + 24) + " 0Z";
		return d;
	}

	// 2. motion: only the pips run, while a switch lasts (session.busyMs), in eight steps (kit: 125 ms
	// each). A pick and a failure do not animate; nothing runs while idle.
	property real fillT: 0
	NumberAnimation on fillT {
		running: face.phase === "busy"
		from: 0
		to: 1
		duration: face.session?.busyMs ?? 1000
	}
	readonly property int lit: Math.min(8, Math.floor(fillT * 8))

	// 3. the text parts: Share Tech Mono labels, Barlow Condensed titles, DotGothic16 words
	component Mono: Text {
		color: Style.dim
		font { family: Style.mono; pixelSize: 12; letterSpacing: 0.24 }
		verticalAlignment: Text.AlignVCenter
	}
	component Telop: Text {
		color: Style.ink
		font { family: Style.telop; weight: Font.Bold; pixelSize: 14; letterSpacing: 1.12; capitalization: Font.AllUppercase }
		verticalAlignment: Text.AlignVCenter
	}
	component Dot: Text {
		color: Style.ink
		font { family: Style.font; pixelSize: 16 }
		verticalAlignment: Text.AlignVCenter
	}
	component Tape: Text {
		color: Style.lo
		font { family: Style.telop; weight: Font.Bold; pixelSize: 16; letterSpacing: 1.92; capitalization: Font.AllUppercase }
		verticalAlignment: Text.AlignVCenter
	}

	// 4. the plate: a 2 px steel bevel, a 1 px ring of plate2 inside it, then the parts in a column
	Rectangle {
		id: plate
		width: parent.width
		height: col.height + 4
		color: Style.plate
		Bevel {}
		Rectangle {
			x: 2
			y: 2
			width: plate.width - 4
			height: plate.height - 4
			color: "transparent"
			border { width: 1; color: Style.plate2 }
		}

		Column {
			id: col
			x: 2
			y: 2
			width: plate.width - 4

			// 4a. the title row (kit .plate>.t): 調 and THEMES, THEME pick/count at the right
			Item {
				width: parent.width
				height: 24
				Rectangle { anchors.fill: parent; color: Style.plate2 }
				Rectangle {
					anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
					height: 1
					color: Style.lo
				}
				Row {
					x: 8
					height: parent.height
					spacing: 8
					Dot { height: parent.height; text: "調"; color: Style.accent; font.pixelSize: 16 }
					Telop { height: parent.height; text: "Themes" }
				}
				Mono {
					anchors { right: parent.right; rightMargin: 8 }
					height: parent.height
					text: "THEME " + face.pad(face.pickNum) + "/" + face.pad(face.count)
				}
			}

			// 4b. the body (kit .plate>.b, .tp>.b): the list and about block at 200, the preview at 348
			Item {
				width: parent.width
				height: 16 + Math.max(leftCol.height, preview.height)

				Column {
					id: leftCol
					x: 8
					y: 8
					width: 200

					// the list (kit .ls): a row of 24 px per theme
					Repeater {
						model: face.themes
						Item {
							id: row
							required property var modelData
							required property int index
							readonly property bool picked: face.isPick(modelData)
							readonly property bool worn: face.isWorn(modelData)
							width: 200
							height: 24

							Rectangle {
								anchors.fill: parent
								visible: row.picked
								color: Style.accent
							}
							Text {
								visible: row.picked
								x: 8
								height: parent.height
								verticalAlignment: Text.AlignVCenter
								text: "▶"
								color: Style.accentText
								font { family: Style.glyphs; pixelSize: 12 }
							}
							Mono {
								x: 24
								height: parent.height
								text: String(row.index + 1)
								color: row.picked ? Style.accentText : Style.dim
							}
							Dot {
								x: 38
								height: parent.height
								width: row.width - 38 - (row.worn ? 44 : 8)
								elide: Text.ElideRight
								text: row.modelData.title
								color: row.picked ? Style.accentText : Style.ink
							}
							// NOW on the worn one; on the pick, while a switch runs, the eight pips
							Mono {
								visible: row.worn && !(row.picked && face.phase === "busy")
								anchors { right: parent.right; rightMargin: 8 }
								height: parent.height
								text: "NOW"
								color: row.picked ? Style.accentText : Style.caution
							}
							Row {
								visible: row.picked && face.phase === "busy"
								anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
								spacing: 1
								Repeater {
									model: 8
									Rectangle {
										required property int index
										width: 3
										height: 10
										color: index < face.lit ? Style.accentText
											: Style.srgb(Style.accentText, Style.accent, 0.7)
									}
								}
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

					// the about block (kit .ab): a rule of lo over a line of plate2, 8 px padding
					Item { width: 200; height: 8 }
					Rectangle { width: 200; height: 1; color: Style.lo }
					Rectangle { width: 200; height: 1; color: Style.plate2 }
					Item { width: 200; height: 7 }
					Text {
						width: 200
						wrapMode: Text.WordWrap
						text: face.pick?.line ?? ""
						color: Style.subtle
						font { family: Style.font; pixelSize: 16 }
						lineHeight: 24
						lineHeightMode: Text.FixedHeight
					}
					Item { width: 200; height: 8 }
					Grid {
						columns: 2
						columnSpacing: 8
						Mono { width: 56; height: 24; text: "TYPE" }
						Dot { width: 136; height: 24; elide: Text.ElideRight; text: face.pick?.type ?? "" }
						Mono { width: 56; height: 24; text: "SHAPE" }
						Dot { width: 136; height: 24; elide: Text.ElideRight; text: face.pick?.shape ?? "" }
						Mono { width: 56; height: 24; text: "MOTION" }
						Dot { width: 136; height: 24; elide: Text.ElideRight; text: face.pick?.motion ?? "" }
					}
				}

				// the preview (kit .pv): the desk shot under a sunk 2 px bevel, a DESK caption, the lock inset
				Item {
					id: preview
					x: 216
					y: 8
					width: 348
					height: 198
					Bevel { sunken: true }
					Item {
						x: 2
						y: 2
						width: 344
						height: 194
						clip: true
						Picture {
							id: desk
							width: parent.width
							height: parent.height
							source: face.pick?.desk ?? ""
							stand: Style.plate2
						}
						// the stand-in while the shot is missing: the pick's short name
						Telop {
							visible: !desk.ok
							anchors.centerIn: parent
							color: Style.dim
							font.pixelSize: 40
							text: face.tag
						}
						Rectangle {
							x: 0
							y: 0
							width: caption.implicitWidth + 16
							height: 16
							color: Style.lo
							Mono {
								id: caption
								x: 8
								height: parent.height
								font.pixelSize: 12
								text: "DESK"
							}
						}
						// the lock inset: 120 wide, a raised 2 px bevel, 8 px from the right and the bottom
						Item {
							x: 212
							y: 114
							width: 124
							height: 72
							Rectangle { anchors.fill: parent; color: Style.plate2 }
							Picture {
								id: lock
								x: 2
								y: 2
								width: 120
								height: 68
								source: face.pick?.lock ?? ""
								stand: Style.plate2
							}
							Mono {
								visible: !lock.ok
								anchors.centerIn: parent
								text: "LOCK"
							}
							Bevel {}
						}
					}
				}
			}

			// 4c. the failure tape (kit .tape): between the body and the footer, 8 px at the sides and below
			Item {
				width: parent.width
				visible: face.phase === "fail"
				height: visible ? 32 : 0
				Item {
					id: tape
					x: 8
					y: 0
					width: parent.width - 16
					height: 24
					clip: true
					Rectangle { anchors.fill: parent; color: Style.alert }
					Rectangle {
						id: tapeTag
						height: parent.height
						width: tagWord.implicitWidth + 16
						color: Style.lo
						Tape {
							id: tagWord
							anchors.centerIn: parent
							color: Style.alert
							text: "Failed"
						}
					}
					Tape {
						id: message
						x: tapeTag.width + 16
						height: parent.height
						text: face.session?.message ?? ""
					}
					// the chevrons: lo stripes, 8 px wide, 16 px apart, slanted up to the right
					Item {
						id: chevrons
						x: Math.min(tape.width, message.x + message.implicitWidth + 16)
						width: Math.max(0, tape.width - x)
						height: parent.height
						clip: true
						Shape {
							anchors.fill: parent
							preferredRendererType: Shape.CurveRenderer
							ShapePath {
								strokeWidth: -1
								fillColor: Style.lo
								PathSvg { path: face.chevronPath(chevrons.width) }
							}
						}
					}
				}
			}

			// 4d. the footer (kit .tp>.ft): the keys in ink, the status at the right in caution
			Item {
				width: parent.width
				height: 24
				Rectangle { width: parent.width; height: 1; color: Style.lo }
				Rectangle { y: 1; width: parent.width; height: 1; color: Style.plate2 }
				Row {
					x: 8
					height: parent.height
					spacing: 16
					Repeater {
						model: [["↑↓", "PICK"], ["⏎", "SWITCH"], ["ESC", "CLOSE"]]
						Row {
							required property var modelData
							height: parent.height
							spacing: 4
							Mono { height: parent.height; text: modelData[0]; color: Style.ink }
							Mono { height: parent.height; text: modelData[1] }
						}
					}
				}
				Mono {
					anchors { right: parent.right; rightMargin: 8 }
					height: parent.height
					color: Style.caution
					text: face.status
				}
			}
		}
	}
}
