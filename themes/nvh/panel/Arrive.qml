// Arrive: how NVH × Sportsbrut arrives after a theme switch (decisions/006; shared/PanelShell's
// `arrive`). A paper slab with slanted edges sweeps the screen left to right, the signal on its
// trailing edge and the theme's name on it (the kit's desk-switch takeover, scene 2): the old
// desktop's picture is left of nothing and right of the slab; behind the slab the new desktop shows.
// Smooth and eased, as all of NVH (Style.ease's kind of move, 700 ms for a whole screen).
import QtQuick
import QtQuick.Shapes
import qs.shared

Item {
	id: a
	property url picture
	property real t: 0
	property var theme: null
	// the slab's two lines: the lock sets its own (shared/LockShell)
	property string note: "Kit in play"
	property string word: theme?.short ?? ""
	readonly property int ms: 700
	// the panel's face comes in over the second half
	readonly property real face: Math.max(0, Math.min(1, (e - 0.5) * 2))

	// 1. the move: in-out cubic over t; the slab's bottom-left corner runs from off the left edge
	// to the right edge. The slab leans right (its top is `slant` ahead) and is `band` wide, so a
	// straight cut through its middle is always under it: the picture is clipped there
	readonly property real e: t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2
	readonly property real slant: Math.round(height * 0.3)
	readonly property real band: slant + 300
	readonly property real x0: -(slant + band) + e * (width + slant + band)
	readonly property real cut: Math.max(0, Math.min(width, x0 + (slant + band) / 2))

	// 2. the old desktop, right of the cut
	Item {
		x: a.cut
		width: a.width - a.cut
		height: a.height
		clip: true
		Image {
			x: -a.cut
			width: a.width
			height: a.height
			cache: false
			source: a.picture
		}
	}

	// 3. the slab: paper, the signal along its trailing edge, the theme's name
	Shape {
		anchors.fill: parent
		visible: a.t > 0 && a.t < 1
		preferredRendererType: Shape.CurveRenderer
		ShapePath {
			strokeWidth: -1
			fillColor: Style.sig
			PathPolyline {
				path: [Qt.point(a.x0 + a.slant - 18, 0), Qt.point(a.x0 + a.slant, 0), Qt.point(a.x0, a.height),
					Qt.point(a.x0 - 18, a.height), Qt.point(a.x0 + a.slant - 18, 0)]
			}
		}
		ShapePath {
			strokeWidth: -1
			fillColor: Style.paper
			PathPolyline {
				path: [Qt.point(a.x0 + a.slant, 0), Qt.point(a.x0 + a.slant + a.band, 0), Qt.point(a.x0 + a.band, a.height),
					Qt.point(a.x0, a.height), Qt.point(a.x0 + a.slant, 0)]
			}
		}
	}
	Column {
		visible: a.t > 0 && a.t < 1
		x: a.x0 + (a.slant + a.band) / 2 - width / 2
		anchors.verticalCenter: parent.verticalCenter
		Text {
			anchors.horizontalCenter: parent.horizontalCenter
			text: a.note
			color: Style.ink
			font { family: Style.mono; pixelSize: 14; letterSpacing: 1.6; capitalization: Font.AllUppercase }
		}
		Text {
			anchors.horizontalCenter: parent.horizontalCenter
			text: a.word
			color: Style.ink
			font { family: Style.arch; variableAxes: Style.wide; weight: 900; italic: true; pixelSize: 150; capitalization: Font.AllUppercase }
		}
	}
}
