// Panel: NVH × Sportsbrut's theme panel, "Kit select" (kit section 08, ~/_dot/rice; decisions/004),
// layout 09 Split. The kits in a row of cells, the paper slab on the pick; under them the kit in
// play (left) and the pick (right) meet at a 45° cut with VS on it, and the corners carry each one's
// number, name and facts. Opens from its right edge in four held poses; the slab slams to a pick;
// a switch is ambient (the pick covers the kit in play while the bar fills); a failure is urgent
// (a one-hold flash, a three-frame shake). Behaviour is shared/PanelShell.qml's; this file draws.
import QtQuick
import QtQuick.Shapes
import qs.shared

Item {
	id: face
	property var session: null
	property var screen: null
	readonly property int rightGap: 8
	width: 640
	height: col.height + 2

	// 1. what it shows
	readonly property var themes: session?.themes ?? []
	readonly property int n: Math.max(1, themes.length)
	readonly property var pick: session?.picked ?? null
	readonly property var worn: session?.worn ?? null
	readonly property bool same: !pick || !worn || pick.name === worn.name
	readonly property string phase: session?.phase ?? "idle"
	readonly property int inner: width - 2
	function num(t: var): string { return t ? String(session.index(t.name) + 1).padStart(2, "0") : "--"; }
	function facts(t: var): string { return t ? [t.type, t.motion].filter(x => x).join(" · ") : ""; }

	component Mono: Text {
		color: Style.dim
		font { family: Style.mono; pixelSize: 10; letterSpacing: 0.6; capitalization: Font.AllUppercase }
		verticalAlignment: Text.AlignVCenter
	}
	component Cond: Text {
		color: Style.fg
		font { family: Style.arch; variableAxes: Style.cond; weight: 900; pixelSize: 17; letterSpacing: 0.34; capitalization: Font.AllUppercase }
		verticalAlignment: Text.AlignVCenter
	}
	component Wide: Text {
		color: Style.fg
		font { family: Style.arch; variableAxes: Style.wide; weight: 900; italic: true; pixelSize: 15; letterSpacing: -0.15; capitalization: Font.AllUppercase }
		verticalAlignment: Text.AlignVCenter
	}
	component Rule: Rectangle {
		color: Style.line
		width: 1
		height: parent.height
	}

	// 2. motion: values 0..1 run through Style.held (one smooth out-back over Style.ease ms)
	// open: shown from the right edge leftwards (kit: clip-path inset from the left)
	property real openT: 0
	NumberAnimation on openT { from: 0; to: 1; duration: Style.ease }
	// the slab: from the cell it was on to the pick's; the pick's cell goes ink from hold 2
	property real slabFrom: 0
	property real slabTo: 0
	property real slabT: 1
	readonly property real slabAt: slabFrom + (slabTo - slabFrom) * Style.held(slabT)
	readonly property int inkAt: Style.held(slabT) >= 0.9 ? slabTo : slabFrom
	NumberAnimation { id: slam; target: face; property: "slabT"; from: 0; to: 1; duration: Style.ease }
	Connections {
		target: face.session
		function onMovesChanged(): void {
			face.slabFrom = face.slabAt;
			face.slabTo = face.session.index(face.session.sel);
			slam.restart();
		}
		function onThemesChanged(): void {
			face.slabFrom = face.slabTo = Math.max(0, face.session.index(face.session.sel));
		}
		function onPhaseChanged(): void {
			if (face.phase === "busy") { cover.restart(); fill.restart(); }
			if (face.phase === "fail") urgent.restart();
		}
	}
	// a switch: the pick covers the kit in play (four holds), the segment bar fills while it runs
	property real coverT: 0
	property real segT: 0
	NumberAnimation { id: cover; target: face; property: "coverT"; from: 0; to: 1; duration: Style.ease }
	NumberAnimation { id: fill; target: face; property: "segT"; from: 0; to: 1; duration: face.session?.busyMs ?? 1000 }
	// a failure: one hold of flash, then a three-frame shake
	property real shake: 0
	SequentialAnimation {
		id: urgent
		PropertyAction { target: flash; property: "visible"; value: true }
		PauseAnimation { duration: Style.hold }
		PropertyAction { target: flash; property: "visible"; value: false }
		// a damped, eased shake (was three 33 ms frames)
		NumberAnimation { target: face; property: "shake"; to: 6; duration: 45; easing.type: Easing.OutQuad }
		NumberAnimation { target: face; property: "shake"; to: -5; duration: 80; easing.type: Easing.InOutQuad }
		NumberAnimation { target: face; property: "shake"; to: 3; duration: 80; easing.type: Easing.InOutQuad }
		NumberAnimation { target: face; property: "shake"; to: 0; duration: 110; easing.type: Easing.OutQuad }
	}

	// 3. the window onto the panel: its width is the open motion
	Item {
		anchors.right: parent.right
		width: face.width * Math.min(1, Style.held(face.openT))
		height: parent.height
		clip: true
		Item {
			id: body
			x: parent.width - face.width + face.shake
			width: face.width
			height: face.height
			Rectangle {
				anchors.fill: parent
				color: Style.g0
				border { width: 1; color: Style.line }
			}
			Column {
				id: col
				x: 1
				y: 1
				width: face.inner

				// 3a. the head (kit .tp .th): paper, the title wide
				Rectangle {
					width: parent.width
					height: 26
					color: Style.paper
					Wide { x: 10; height: parent.height; text: "Kit select"; color: Style.ink }
					Mono {
						anchors { right: parent.right; rightMargin: 10 }
						height: parent.height
						font.pixelSize: 11
						color: Style.ink
						text: "swaytheme // " + String(face.themes.length).padStart(2, "0") + " kits"
					}
				}

				// 3b. the kits (kit .tp .ln): a cell each, the slab under the pick
				Item {
					width: parent.width
					height: 31
					Shape {
						x: face.slabAt * width
						width: parent.width / face.n
						height: 30
						preferredRendererType: Shape.CurveRenderer
						ShapePath {
							strokeWidth: -1
							fillColor: Style.paper
							PathPolyline {
								path: [Qt.point(0, 0), Qt.point(face.inner / face.n - 8, 0), Qt.point(face.inner / face.n, 8),
									Qt.point(face.inner / face.n, 30), Qt.point(0, 30), Qt.point(0, 0)]
							}
						}
					}
					Repeater {
						model: face.themes
						Item {
							id: cell
							required property var modelData
							required property int index
							readonly property bool inked: index === face.inkAt
							x: index * face.inner / face.n
							width: face.inner / face.n
							height: 30
							Mono {
								x: 10
								y: 5
								font.pixelSize: 9
								verticalAlignment: Text.AlignTop
								text: String(cell.index + 1).padStart(2, "0")
								color: cell.inked ? Style.ink : Style.dim
							}
							Cond {
								x: 26
								height: parent.height
								width: parent.width - x - (wornTag.visible ? wornTag.width + 14 : 10)
								elide: Text.ElideRight
								text: cell.modelData.short
								color: cell.inked ? Style.ink : Style.fg
							}
							Mono {
								id: wornTag
								anchors { right: parent.right; rightMargin: 10 }
								height: parent.height
								font.pixelSize: 9
								visible: face.worn !== null && cell.modelData.name === face.worn.name
								text: "● in play"
								color: cell.inked ? Style.ink : Style.dim
							}
							Rule { anchors.right: parent.right; visible: cell.index < face.themes.length - 1 }
							MouseArea {
								anchors.fill: parent
								hoverEnabled: true
								cursorShape: Qt.PointingHandCursor
								onEntered: face.session.select(cell.modelData.name)
								onClicked: { face.session.select(cell.modelData.name); face.session.go(); }
							}
						}
					}
					Rectangle { y: 30; width: parent.width; height: 1; color: Style.line }
				}

				// 3c. the split (kit .tp .split): in play left, the pick right, a 45° cut 200 px tall
				Item {
					id: split
					width: parent.width
					height: 201
					clip: true
					readonly property real w: width
					readonly property real d: (w / 2 + 100) * Math.min(1, Style.held(face.coverT))
					Picture {
						width: split.w
						height: 200
						source: face.worn?.desk ?? ""
						stand: Style.g1
						cut: face.same ? null
							: [Qt.point(0, 0), Qt.point(split.w / 2 + 100, 0), Qt.point(split.w / 2 - 100, 200), Qt.point(0, 200), Qt.point(0, 0)]
						Cond {
							visible: !parent.ok
							x: face.same ? 0 : 0
							width: face.same ? split.w : split.w / 2 - 40
							height: 150
							horizontalAlignment: Text.AlignHCenter
							font.pixelSize: 44
							color: Style.dim
							text: face.worn?.short ?? ""
						}
					}
					Picture {
						visible: !face.same
						width: split.w
						height: 200
						source: face.pick?.desk ?? ""
						stand: Style.g1
						cut: [Qt.point(split.w / 2 + 100 - split.d, 0), Qt.point(split.w, 0), Qt.point(split.w, 200),
							Qt.point(split.w / 2 - 100 - split.d, 200), Qt.point(split.w / 2 + 100 - split.d, 0)]
						Cond {
							visible: !parent.ok
							x: split.w / 2 + 40
							width: split.w / 2 - 40
							height: 150
							horizontalAlignment: Text.AlignHCenter
							font.pixelSize: 44
							color: Style.dim
							text: face.pick?.short ?? ""
						}
						MouseArea {
							anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
							width: split.w / 2 - 100
							cursorShape: Qt.PointingHandCursor
							onClicked: face.session.go()
						}
					}
					// corners: number, name, facts (kit .tp .cn)
					Rectangle {
						anchors { left: parent.left; bottom: parent.bottom; bottomMargin: 1 }
						width: leftCorner.width + 24
						height: leftCorner.height + 15
						color: Style.g0
						Rectangle { width: parent.width; height: 1; color: Style.line }
						Rule { anchors.right: parent.right }
						Column {
							id: leftCorner
							x: 12
							y: 8
							Wide { font.pixelSize: 30; height: 28; text: face.num(face.worn) }
							Cond { font.pixelSize: 21; height: 22; text: face.worn?.short ?? "" }
							Mono { font.pixelSize: 9; height: 14; text: "in play · " + face.facts(face.worn) }
						}
					}
					Rectangle {
						visible: !face.same
						anchors { right: parent.right; bottom: parent.bottom; bottomMargin: 1 }
						width: rightCorner.width + 24
						height: rightCorner.height + 15
						color: Style.g0
						Rectangle { width: parent.width; height: 1; color: Style.line }
						Rule { anchors.left: parent.left }
						Column {
							id: rightCorner
							x: 12
							y: 8
							Wide { anchors.right: parent.right; font.pixelSize: 30; height: 28; text: face.num(face.pick) }
							Cond { anchors.right: parent.right; font.pixelSize: 21; height: 22; text: face.pick?.short ?? "" }
							Mono { anchors.right: parent.right; font.pixelSize: 9; height: 14; text: "pick · " + face.facts(face.pick) }
						}
					}
					// VS on the cut
					Rectangle {
						visible: !face.same
						anchors.centerIn: parent
						anchors.verticalCenterOffset: -1
						width: vs.implicitWidth + 24
						height: 32
						color: Style.paper
						Wide { id: vs; anchors.centerIn: parent; font.pixelSize: 24; text: "VS"; color: Style.ink }
					}
					Rectangle { y: 200; width: parent.width; height: 1; color: Style.line }
				}

				// 3d. keys and state (kit .keys), or the failure (kit .err) in the signal
				Item {
					width: parent.width
					height: 28
					visible: face.phase !== "fail"
					Row {
						height: parent.height
						Repeater {
							model: [["←→", "pick"], ["⏎", "set kit"], ["esc", "back"]]
							Item {
								required property var modelData
								width: keyRow.implicitWidth + 24
								height: 28
								Row {
									id: keyRow
									x: 12
									height: parent.height
									spacing: 6
									Mono { height: parent.height; text: parent.parent.modelData[0]; color: Style.fg }
									Mono { height: parent.height; text: parent.parent.modelData[1] }
								}
								Rule { anchors.right: parent.right }
							}
						}
					}
					Row {
						anchors.right: parent.right
						height: parent.height
						spacing: 12
						// the segment bar, filling while the switch runs (kit .segbar: 16 × 6 px)
						Row {
							visible: face.phase === "busy" || face.phase === "done"
							anchors.verticalCenter: parent.verticalCenter
							spacing: 2
							Repeater {
								model: 16
								Rectangle {
									required property int index
									width: 7
									height: 6
									color: index < Math.floor(16 * face.segT) || face.phase === "done" ? Style.paper : Style.faint
								}
							}
						}
						Item {
							visible: status.text !== ""
							width: status.implicitWidth + 24
							height: parent.height
							Rule { anchors.left: parent.left }
							Mono {
								id: status
								x: 12
								height: parent.height
								color: Style.fg
								text: ({ busy: "kit change", done: "in play", same: "already in play" })[face.phase] ?? ""
							}
						}
					}
				}
				Rectangle {
					width: parent.width
					height: 28
					visible: face.phase === "fail"
					color: Style.sig
					Row {
						x: 10
						height: parent.height
						spacing: 10
						Cond { height: parent.height; font.pixelSize: 15; text: "! kit rejected"; color: Style.sigText }
						Mono { height: parent.height; text: face.session?.message ?? ""; color: Style.sigText }
					}
				}
			}
			// the urgent flash: one hold of paper over everything
			Rectangle {
				id: flash
				anchors.fill: parent
				visible: false
				color: Style.paper
			}
		}
	}
}
