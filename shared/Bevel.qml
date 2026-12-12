// Bevel: a raised (or sunken) edge on its parent when the Style asks for one (w-98): light top and
// left, dark bottom and right, Style.bevelPx thick. Draws nothing otherwise.
import QtQuick
import qs

Item {
	id: edge
	property bool sunken: false
	anchors.fill: parent
	visible: Style.bevel
	readonly property color hi: sunken ? Style.bevelDark : Style.bevelLight
	readonly property color lo: sunken ? Style.bevelLight : Style.bevelDark
	Rectangle { width: edge.width; height: Style.bevelPx; color: edge.hi }
	Rectangle { width: Style.bevelPx; height: edge.height; color: edge.hi }
	Rectangle { y: edge.height - Style.bevelPx; width: edge.width; height: Style.bevelPx; color: edge.lo }
	Rectangle { x: edge.width - Style.bevelPx; width: Style.bevelPx; height: edge.height; color: edge.lo }
}
