// Style: w-98's tokens (specs/w98.md; kit = ~/_dot/rice/theme-kit.html, .kit-w98 l.52-151). Opaque
// plates, square corners, 2 px steel bevels, DotGothic16 on the 8 x 16 cell, motion in 40 ms steps.
// Colours are the kit's roles over huewire's palette (the kit's --k* are Hue.k*).
pragma Singleton
import QtQuick
import qs.shared

StyleBase {
	id: s
	// 1. the kit's roles (kit l.53-55, l.56 families)
	readonly property color ground: Hue.kbg
	readonly property color plate: Hue.ksurf
	readonly property color plate2: Hue.ksurf2
	readonly property color ink: Hue.kfg
	readonly property color subtle: Hue.ksub
	readonly property color hi: Hue.k7
	readonly property color lo: Hue.k0
	readonly property color alert: Hue.k1
	readonly property color caution: Hue.k3
	readonly property color info: Hue.k6
	// low, mid, high: huewire's green, yellow and red slots, for the bar's mode LEDs (power profile,
	// graphics setup): the theme's own colours, read as a level at a glance
	readonly property var levels: [Hue.k2, Hue.k3, Hue.k1]
	// the kit's --faint: ksurf2 at 78% in sRGB with kfg (srgb, not oklab, as the kit's color-mix)
	readonly property color empty: srgb(Hue.ksurf2, Hue.kfg, 0.22)
	readonly property color hair: empty

	// 2. families (kit l.56); the nerd font for glyphs DotGothic16 lacks, Share Tech Mono for labels
	readonly property string mono: "Share Tech Mono"
	readonly property string telop: "Barlow Condensed"
	readonly property string glyphs: "JetBrainsMonoNL Nerd Font"
	// the clock's weekday annunciators (日 to 土): a CJK face clean at 11 px, where DotGothic16 blurs
	readonly property string cjk: "Noto Sans CJK JP"

	// 3. the cell: sizes are whole 8 px across and 16 px down (kit l.1090); motion holds are 40 ms
	readonly property int cell: 8
	readonly property int cellH: 16
	readonly property int beat: 500

	// 4. the shared tokens
	font: "DotGothic16"
	fontTitle: telop
	weight: Font.Normal
	size: 12                   // pt: DotGothic16 at 16 px (kit l.57)
	axes: ({})
	caps: false
	titleWeight: Font.Bold     // Barlow Condensed 700
	titleCaps: true
	titleItalic: false
	titleSpacing: 1            // px: .08em of 14 px (kit l.75)
	bg: ground
	panel: plate
	text: ink
	dim: Hue.kmut
	faint: empty
	hover: plate2
	accent: Hue.k2
	accentText: Hue.kbg
	red: alert
	line: hair
	barHeight: 24
	radius: 0
	border: 1
	bevel: true                // raised plates and buttons, sunk when focused (kit l.71-73)
	bevelPx: 2
	bevelLight: hi
	bevelDark: lo
	row: 24                    // menu rows, one cell tall (kit l.114)
	popGap: 4                  // the kit's sample puts a popup 4 px under the bar (top 28 px)
	selFill: true

	// 5. motion (specs/w98.md, desk switch and focus): stepped, no easing curve. The fold is six
	// 40 ms steps and so is the unfold; the focus chip draws in four steps of 40 ms. The bar
	// quantizes the animated values with steps() so each step is a whole cell.
	foldMs: 240
	unfoldMs: 240
	foldEasing: Easing.Linear
	unfoldEasing: Easing.Linear
	chipMs: 160
	chipEasing: Easing.Linear

	// a value 0..1 rounded to n equal steps (0 stays 0, 1 stays 1)
	function steps(v: real, n: int): real {
		return Math.round(Math.max(0, Math.min(1, v)) * n) / n;
	}
	// a mix in sRGB (the kit's color-mix(in srgb, A, B t)): t of b in a
	function srgb(a: color, b: color, t: real): color {
		return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
	}
}
