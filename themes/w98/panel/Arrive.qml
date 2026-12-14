// Arrive: how w-98 arrives after a theme switch (specs/arrive.md "Per theme", decisions/006). The old
// desktop's picture is cut into rows 120 px high; each row folds away to the left in 6 stepped frames
// (40 ms each), the rows starting one after another from the top. A 2 px ink line marks each folding
// edge. No easing: the kit's fold on the 8 px cell (specs/w98.md "Demo (#w98-fold)"). The face shows
// once the first rows are gone.
import QtQuick
import qs.shared

Item {
	id: a
	property url picture
	property real t: 0
	property var theme: null
	readonly property int rows: Math.ceil(height / 120)
	readonly property int ms: (rows + 6) * 40
	readonly property int step: Math.floor(t * ms / 40)
	// the face appears once the first rows are gone (no fade: w-98 has none)
	readonly property real face: step >= 6 ? 1 : 0

	Repeater {
		model: a.rows
		delegate: Item {
			id: row
			required property int index
			// this row's own frame: 0 whole, 6 gone; rows start one step apart
			readonly property int own: Math.max(0, Math.min(6, a.step - index))
			// the shown width: W minus the fold, in 8 px cells (6 steps: W to 0)
			readonly property int shown: a.width - Math.round(a.width * own / 6 / 8) * 8
			width: a.width
			height: a.height

			// its own 120 px slice of the picture, cut from the right as it folds
			Item {
				y: row.index * 120
				width: row.shown
				height: 120
				clip: true
				visible: row.shown > 0
				Image {
					y: -row.index * 120
					width: a.width
					height: a.height
					cache: false
					source: a.picture
				}
			}
			// the fold edge, while the row is folding
			Rectangle {
				x: row.shown - 2
				y: row.index * 120
				width: 2
				height: 120
				color: Style.ink
				visible: row.own >= 1 && row.own <= 5
			}
		}
	}
}
