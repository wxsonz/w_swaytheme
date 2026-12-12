// Picture: a theme's preview shot, drawn into a shape: a rectangle with `radius`, or the polygon
// `cut` (points in this item's coordinates). The shot fills the width; what doesn't fit is cut off
// at the bottom, so its top (where the bar is) always shows. Until the file loads, or with no
// file, the shape is filled with `stand` instead: `ok` tells the face to draw its own stand-in.
import QtQuick
import QtQuick.Shapes

Item {
	id: pic
	property url source
	property real radius: 0
	property var cut: null
	property color stand: "transparent"
	readonly property bool ok: img.status === Image.Ready
	// a fill draws the texture one texel per unit: it was loaded at twice the width (sharp on a
	// scaled screen), so scale it back to the width
	readonly property real texScale: img.implicitWidth > 0 ? pic.width / img.implicitWidth : 1

	Image {
		id: img
		visible: false
		source: pic.source
		asynchronous: true
		cache: false
		sourceSize.width: Math.ceil(pic.width * 2)
		width: pic.width
		height: implicitWidth > 0 ? pic.width * implicitHeight / implicitWidth : pic.height
	}
	Shape {
		anchors.fill: parent
		visible: pic.cut === null
		preferredRendererType: Shape.CurveRenderer
		ShapePath {
			strokeWidth: -1
			fillColor: pic.ok ? "transparent" : pic.stand
			fillItem: pic.ok ? img : null
			fillTransform: PlanarTransform.fromScale(pic.texScale, pic.texScale)
			PathRectangle {
				width: pic.width
				height: pic.height
				radius: pic.radius
			}
		}
	}
	Shape {
		anchors.fill: parent
		visible: pic.cut !== null
		preferredRendererType: Shape.CurveRenderer
		ShapePath {
			strokeWidth: -1
			fillColor: pic.ok ? "transparent" : pic.stand
			fillItem: pic.ok ? img : null
			fillTransform: PlanarTransform.fromScale(pic.texScale, pic.texScale)
			PathPolyline { path: pic.cut ?? [] }
		}
	}
}
