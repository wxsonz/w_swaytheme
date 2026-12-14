// Arrive: how Neo-Y2K arrives after a theme switch (specs/arrive.md "y2k"; decisions/006). The old
// desktop's picture is cut into 8 columns that drop away in stepped frames, then the face pops in.
// Stepped, not eased, as the desk switch in specs/y2k.md; no timers, `t` is the only clock.
import QtQuick

Item {
	id: a
	property url picture
	property real t: 0
	property var theme: null
	readonly property int ms: 510
	readonly property int coverMs: 330   // the last column is gone; the rest is the panel's pop
	// milliseconds into the arrival
	readonly property real now: t * ms

	// 1. the columns: column j starts at j × 30 ms and drops in three frames of 40 ms
	Repeater {
		model: 8
		delegate: Item {
			id: c
			required property int index
			readonly property int frame: Math.max(0, Math.min(3, Math.floor((a.now - index * 30) / 40)))
			readonly property real w: a.width / 8
			x: Math.round(index * w)
			width: Math.round((index + 1) * w) - Math.round(index * w)
			height: a.height
			clip: true
			visible: frame < 3
			opacity: 1 - frame / 3
			transform: [
				Scale { origin.y: a.height; yScale: 1 - c.frame * 0.25 },
				Translate { y: c.frame * 24 }
			]
			Image {
				x: -c.x
				width: a.width
				height: a.height
				cache: false
				source: a.picture
			}
		}
	}

	// 2. the face: pops after the last column is gone (330 ms), 45 ms a step
	readonly property int pop: Math.floor((now - 330) / 45)
	readonly property real face: pop >= 0 ? 1 : 0
	readonly property real faceScale: pop < 0 ? 0.4 : pop === 0 ? 0.4 : pop === 1 ? 1.1 : pop === 2 ? 0.96 : 1
}
