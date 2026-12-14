// Slide: what makes a theme's bar or gauge a slider: a press or a drag sets set(x / width), the wheel
// steps 5 %. The theme draws the track under it and lays this over it (it fills its parent).
import QtQuick

MouseArea {
	id: slide
	required property real value          // 0..1, for the wheel
	required property var set             // function(v: real), v 0..1
	anchors.fill: parent
	preventStealing: true
	cursorShape: Qt.PointingHandCursor
	onPressed: m => set(Math.max(0, Math.min(1, m.x / width)))
	onPositionChanged: m => { if (pressed) set(Math.max(0, Math.min(1, m.x / width))); }
	onWheel: w => set(Math.max(0, Math.min(1, value + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
}
