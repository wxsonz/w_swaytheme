// Launcher: NVH's lineup, as a game's menu (specs/launcher.md; the owner, 2026-12-14: "the whole
// screen become its part"). The screen is the menu: the ground goes dark, what you type stands
// across it as the big word behind everything, a leaning signal stripe cuts the right third off as
// the list's panel, and the nine rows (number, icon, name) run down along the lean, the pick a paper slab that reaches
// the screen's edge. Smooth, as all of NVH: the panel sweeps in, the rows follow, the pick glides.
import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
	id: lineup
	property var host: null
	readonly property string edges: "top left"
	readonly property int margin: 0
	readonly property int marginTop: 0
	implicitWidth: host?.launchW ?? 0
	implicitHeight: host?.launchH ?? 0

	// 1. sizes from the screen: u is 20 px on a 1440 px high screen. Everything leans as the
	// theme's slants do: `lean` px to the left for each px down; edge(y) is the panel's left side
	readonly property int u: Math.max(14, Math.round(height / 72))
	readonly property real lean: 0.3
	readonly property int topX: width - Math.max(30 * u, Math.round(width * 0.36))
	readonly property int stripe: Math.round(1.1 * u)
	readonly property int rowH: Math.round(3.4 * u)
	readonly property int listY: Math.round((height - 9 * rowH) / 2)
	readonly property var hits: host?.hits ?? []
	readonly property int sel: host?.sel ?? 0
	readonly property string query: host?.query ?? ""
	readonly property bool miss: hits.length === 0
	function edge(y: real): real { return topX - lean * y; }
	// a box leaning with the theme: a rectangle sheared about its own top left corner
	component Slab: Rectangle {
		antialiasing: true
		transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -lineup.lean, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
	}

	// 2. the opening: one move, 0 to 1
	property real openK: 1
	NumberAnimation on openK { id: openAnim; running: false; from: 0; to: 1; duration: 520; easing.type: Easing.OutExpo }
	Connections {
		target: lineup.host
		function onOpensChanged(): void { openAnim.restart(); }
		function onQueryChanged(): void { kick.restart(); }
	}
	readonly property real away: (1 - openK) * (width - edge(height) + 3 * u)   // the panel's way in from the right

	// 3. the ground: the whole screen; a click on it closes
	Rectangle {
		anchors.fill: parent
		color: Qt.rgba(Style.g1.r, Style.g1.g, Style.g1.b, 0.93)
		opacity: Math.min(1, lineup.openK * 2)
		MouseArea {
			anchors.fill: parent
			acceptedButtons: Qt.AllButtons
			onPressed: lineup.host.closeLauncher()
		}
	}

	// 4. the big word: what you typed (LINEUP until you type), as wide as the field lets it be
	Item {
		id: word
		x: 3 * lineup.u - (1 - lineup.openK) * 8 * lineup.u
		y: Math.round(lineup.height * 0.3)
		width: lineup.edge(lineup.height * 0.62) - 8 * lineup.u
		height: 24 * lineup.u
		opacity: lineup.openK
		property real kickK: 1
		NumberAnimation on kickK { id: kick; running: false; from: 1.06; to: 1; duration: 220; easing.type: Easing.OutCubic }
		transform: Scale { origin.y: word.height / 2; xScale: word.kickK; yScale: word.kickK }
		Text {
			id: big
			width: parent.width
			height: parent.height
			verticalAlignment: Text.AlignVCenter
			text: lineup.query === "" ? "Lineup" : lineup.query
			color: lineup.miss ? Style.sig : Style.paper
			opacity: lineup.miss ? 0.7 : lineup.query === "" ? 0.1 : 0.24
			Behavior on opacity { NumberAnimation { duration: 200 } }
			fontSizeMode: Text.Fit
			minimumPixelSize: 3 * lineup.u
			font { family: Style.arch; variableAxes: Style.wide; weight: 900; italic: true; pixelSize: 22 * lineup.u; capitalization: Font.AllUppercase }
		}
		// the caret: a leaning signal block after the word
		Slab {
			visible: lineup.query !== ""
			x: big.paintedWidth + 0.14 * big.fontInfo.pixelSize + lineup.lean * height / 2
			y: (word.height - height) / 2
			width: 0.16 * big.fontInfo.pixelSize
			height: 0.72 * big.fontInfo.pixelSize
			color: Style.sig
		}
	}

	// 5. the field's corners: the tag and the count at the top, the keys at the bottom
	Row {
		x: 3 * lineup.u - (1 - lineup.openK) * 4 * lineup.u
		y: 3 * lineup.u
		opacity: lineup.openK
		spacing: lineup.u
		Item {
			width: tagText.implicitWidth + 2.6 * lineup.u
			height: Math.round(2.8 * lineup.u)
			Slab {
				x: lineup.lean * parent.height
				width: parent.width - lineup.lean * parent.height
				height: parent.height
				color: Style.paper
			}
			Rectangle { width: parent.width / 2; height: parent.height; color: Style.paper }
			Text {
				id: tagText
				x: 0.8 * lineup.u
				anchors.verticalCenter: parent.verticalCenter
				text: "Lineup"
				color: Style.ink
				font { family: Style.arch; variableAxes: Style.wide; weight: 900; italic: true; pixelSize: 1.4 * lineup.u; capitalization: Font.AllUppercase }
			}
		}
		Text {
			anchors.verticalCenter: parent.verticalCenter
			text: "選手  " + String(lineup.hits.length).padStart(2, "0") + " / " + (lineup.host?.total ?? 0)
			color: Style.dim
			font { family: Style.mono; pixelSize: 0.8 * lineup.u; letterSpacing: 1.2 }
		}
	}
	Text {
		x: 3 * lineup.u
		y: lineup.height - 4 * lineup.u
		opacity: lineup.openK
		textFormat: Text.StyledText
		text: "<font color='" + Style.fg + "'>↑↓</font> PICK &nbsp;&nbsp; <font color='" + Style.fg + "'>⏎</font> GO &nbsp;&nbsp; <font color='"
			+ Style.fg + "'>1–9</font> QUICK &nbsp;&nbsp; <font color='" + Style.fg + "'>ESC</font> BACK"
		color: Style.dim
		font { family: Style.mono; pixelSize: 0.8 * lineup.u }
	}

	// 6. the panel: the right of the screen past the leaning edge, in from the right
	Item {
		id: panel
		x: lineup.away
		width: lineup.width
		height: lineup.height
		Slab {
			x: lineup.topX
			width: lineup.width
			height: lineup.height
			color: Style.g0
			// a click on the panel but on no row keeps the launcher open
			MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
		}
		// the edge: the signal stripe, and a paper hairline before it
		Slab {
			x: lineup.topX - lineup.stripe
			width: lineup.stripe
			height: lineup.height
			color: Style.sig
		}
		Slab {
			x: lineup.topX - lineup.stripe - Math.round(0.6 * lineup.u)
			width: Math.max(2, Math.round(0.15 * lineup.u))
			height: lineup.height
			color: Style.paper
		}
		// the pick's number, big, in the panel's top corner
		Text {
			anchors.right: parent.right
			anchors.rightMargin: 3 * lineup.u
			y: lineup.u
			visible: !lineup.miss
			text: String(lineup.sel + 1).padStart(2, "0")
			color: Style.line
			font { family: Style.arch; variableAxes: Style.wide; weight: 900; italic: true; pixelSize: 9 * lineup.u }
		}

		// the pick: a paper slab from past the stripe to the screen's edge, gliding along the lean
		Slab {
			id: pickSlab
			visible: !lineup.miss
			y: lineup.listY + lineup.sel * lineup.rowH
			Behavior on y { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
			x: lineup.edge(y) - lineup.stripe - Math.round(1.6 * lineup.u)
			width: lineup.width
			height: lineup.rowH
			color: Style.paper
		}
		ListView {
			id: list
			y: lineup.listY
			width: lineup.width
			height: 9 * lineup.rowH
			interactive: false
			model: ScriptModel { values: lineup.hits; objectProp: "name" }
			add: Transition {
				enabled: lineup.host?.launching ?? false
				NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
			}
			remove: Transition {
				enabled: lineup.host?.launching ?? false
				NumberAnimation { property: "opacity"; to: 0; duration: 120 }
			}
			displaced: Transition {
				enabled: lineup.host?.launching ?? false
				NumberAnimation { property: "y"; duration: 260; easing.type: Easing.OutCubic }
			}
			delegate: Item {
				id: r
				required property var modelData
				required property int index
				readonly property bool picked: index === lineup.sel
				// where the panel's edge is at this row's middle
				readonly property real lx: lineup.edge(lineup.listY + y + height / 2)
				width: ListView.view.width
				height: lineup.rowH
				// the opening: in from the right, each row 30 ms after the one above
				property real slide: 1
				SequentialAnimation {
					id: slideAnim
					PropertyAction { target: r; property: "slide"; value: 0 }
					PauseAnimation { duration: 120 + r.index * 30 }
					NumberAnimation { target: r; property: "slide"; to: 1; duration: 420; easing.type: Easing.OutExpo }
				}
				Connections {
					target: lineup.host
					function onOpensChanged(): void { slideAnim.restart(); }
				}
				opacity: r.slide
				Rectangle {
					x: lineup.edge(lineup.listY + r.y + r.height)
					anchors.bottom: parent.bottom
					width: parent.width - x
					height: 1
					color: Style.line
					opacity: 0.6
				}
				Row {
					// the pick's row is pushed out to the left with its slab
					property real push: r.picked ? 1 : 0
					Behavior on push { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
					x: r.lx + (2.4 - 2 * push) * lineup.u + (1 - r.slide) * 5 * lineup.u
					height: parent.height
					spacing: 1.1 * lineup.u
					Text {
						width: 2.2 * lineup.u
						height: parent.height
						verticalAlignment: Text.AlignVCenter
						text: String(r.index + 1).padStart(2, "0")
						color: r.picked ? Style.sig : Style.dim
						Behavior on color { ColorAnimation { duration: 160 } }
						font { family: Style.arch; variableAxes: Style.wide; weight: 900; italic: true; pixelSize: 1.4 * lineup.u }
					}
					// the app's icon (the owner, 2026-12-14: the lineup lacked them)
					IconImage {
						anchors.verticalCenter: parent.verticalCenter
						implicitSize: Math.round(2 * lineup.u)
						source: r.modelData.icon ? Quickshell.iconPath(r.modelData.icon) : ""
					}
					Text {
						height: parent.height
						verticalAlignment: Text.AlignVCenter
						text: r.modelData.name
						color: r.picked ? Style.ink : Style.fg
						Behavior on color { ColorAnimation { duration: 160 } }
						transformOrigin: Item.Left
						scale: r.picked ? 1.12 : 1
						Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
						font { family: Style.arch; variableAxes: Style.cond; weight: 900; pixelSize: 2.2 * lineup.u; capitalization: Font.AllUppercase }
					}
				}
				Text {
					anchors.right: parent.right
					anchors.rightMargin: 3 * lineup.u
					height: parent.height
					verticalAlignment: Text.AlignVCenter
					text: r.modelData.kind
					color: r.picked ? Style.ink : Style.dim
					Behavior on color { ColorAnimation { duration: 160 } }
					font { family: Style.mono; pixelSize: 0.8 * lineup.u; letterSpacing: 1.2; capitalization: Font.AllUppercase }
				}
				MouseArea {
					x: r.lx - lineup.stripe
					width: parent.width - x
					height: parent.height
					hoverEnabled: true
					onEntered: lineup.host.select(r.index)
					onClicked: lineup.host.run(r.index)
				}
			}
		}
		// a miss: one row in signal
		Text {
			visible: lineup.miss
			x: lineup.edge(lineup.listY + lineup.rowH / 2) + 2.4 * lineup.u
			y: lineup.listY
			height: lineup.rowH
			verticalAlignment: Text.AlignVCenter
			text: "NO MATCH // TRY ANOTHER"
			color: Style.sig
			font { family: Style.mono; pixelSize: lineup.u }
		}
	}
}
