// Style: Neo-Y2K's tokens (specs/y2k.md; kit = ~/_dot/rice/theme-kit.html l.152-184 for the colour formulas).
// Colours are the kit's formulas over huewire's palette, computed here (QML has no color-mix or oklch(from ...)).
// Motion is stepped, as the kit's jelly is: four frames per pop, three per drop (specs/y2k.md, Motion rules).
pragma Singleton
import QtQuick
import qs.shared

StyleBase {
	id: s
	// 1. the families (fontconfig names; installed by tools/fonts, specs/y2k.md "Type")
	readonly property string round: "Rounded Mplus 1c"
	readonly property string zen: "Zen Dots"
	readonly property string dot: "DotGothic16"
	readonly property string hand: "Hachi Maru Pop"

	// 2. the kit's roles (l.153-171), by the palette's lightness (the owner, 2026-12-13: a dark palette
	// gets dark surfaces, a light one light). The neutrals come from two anchors, never from the
	// ANSI slots (a light palette fills those the other way round): `hi`, the surface's light end,
	// and `lo`, the text's end. Light: the kit's white chrome and paper with dark ink. Dark: the same
	// chrome as gunmetal, dark paper, light ink. "#013" is #001133 in the kit's CSS shorthand.
	readonly property bool dark: Hue.isDark
	readonly property color hi: dark ? Hue.mix(Hue.kbg, "#ffffff", 0.16) : Hue.mix(Hue.kbg, "#ffffff", 0.6)
	readonly property color lo: dark ? Hue.mix(Hue.kfg, "#ffffff", 0.35) : Hue.mix(Hue.kfg, "#000000", 0.35)
	readonly property color desk: Hue.mix(Hue.kbg, "#001133", 0.18)
	readonly property color chrome1: dark ? Hue.mix(hi, "#ffffff", 0.14) : Hue.mix(hi, Hue.k4, 0.10)
	readonly property color chrome2: dark ? hi : Hue.mix(Hue.mix(hi, lo, 0.13), Hue.k4, 0.08)
	readonly property color chrome3: Hue.mix(hi, lo, dark ? 0.28 : 0.36)
	readonly property color chrome4: Hue.mix(hi, lo, dark ? 0.62 : 0.68)
	readonly property color paper: dark ? Hue.mix(Hue.kbg, "#ffffff", 0.07) : Hue.mix(hi, Hue.k4, 0.05)
	readonly property color ink: lo
	// the chrome's shine (a gradient's top stop): white on the light chrome, a soft sheen on gunmetal
	readonly property color shine: dark ? Hue.mix(hi, "#ffffff", 0.34) : "#ffffff"
	readonly property color lcd: Hue.fromLch(Hue.lch(Hue.k6).l + 0.08, Hue.lch(Hue.k6).c * 0.8, Hue.lch(Hue.k6).h, 1)
	readonly property color lcdInk: Hue.mix(Hue.k6, "#000000", 0.82)
	readonly property color lcdGhost: Hue.mix(lcd, lcdInk, 0.14)
	readonly property color lcdScan: Hue.alpha(lcdInk, 0.07)
	readonly property color pink: Hue.fromLch(Math.min(Hue.lch(Hue.k5).l + 0.04, 0.66), Hue.lch(Hue.k5).c * 2.2, Hue.lch(Hue.k5).h, 1)
	readonly property color sky: Hue.fromLch(Math.min(Hue.lch(Hue.k4).l + 0.02, 0.66), Hue.lch(Hue.k4).c * 1.9, Hue.lch(Hue.k4).h, 1)
	readonly property color lime: Hue.fromLch(Hue.lch(Hue.k2).l + 0.05, Hue.lch(Hue.k2).c * 1.7, Hue.lch(Hue.k2).h, 1)
	readonly property color yellow: Hue.fromLch(Hue.lch(Hue.k3).l + 0.02, Hue.lch(Hue.k3).c * 1.6, Hue.lch(Hue.k3).h, 1)
	readonly property color sun: Hue.fromLch(Math.min(Hue.lch(Hue.k1).l, 0.58), Hue.lch(Hue.k1).c * 1.9, Hue.lch(Hue.k1).h, 1)
	readonly property color sat: Hue.fromLch(Hue.lch(Hue.k4).l - 0.14, Hue.lch(Hue.k4).c * 2.2, Hue.lch(Hue.k4).h, 1)
	readonly property color skyHi: Hue.mix(sky, "#ffffff", 0.74)
	readonly property color skyLo: Hue.mix(sky, "#001133", 0.42)
	readonly property color white: "#ffffff"

	// 3. the darker edges and the shadows the jelly uses (l.174-179, .pill.f, .pill.u)
	readonly property color pinkEdge: Hue.mix(pink, "#000000", 0.30)
	readonly property color pinkShadow: Hue.mix(pink, "#000000", 0.45)
	readonly property color sunEdge: Hue.mix(sun, "#000000", 0.30)
	readonly property color recEdge: Hue.mix(sun, "#000000", 0.35)
	readonly property color drop: Qt.rgba(0, 0, 0, 0.38)   // --drop: 3px 3px 0, the only shadow

	// a jelly gradient's four stops (l.175-179): the tint at 0, the colour at 46%, the colour darkened at
	// 54%, the tint at 100%. Tints and darkening are the kit's per-colour amounts.
	function jelly(c: color, t0: real, dk: real, t1: real): var {
		return [Hue.mix(c, "#ffffff", t0), c, Hue.mix(c, "#000000", dk), Hue.mix(c, "#ffffff", t1)];
	}
	readonly property var pinkCs: jelly(pink, 0.62, 0.12, 0.22)
	readonly property var skyCs: jelly(sky, 0.62, 0.12, 0.22)
	readonly property var redCs: jelly(sun, 0.55, 0.14, 0.18)
	readonly property var limeCs: jelly(lime, 0.60, 0.12, 0.22)
	readonly property var yellowCs: jelly(yellow, 0.60, 0.12, 0.22)

	// 4. the shared tokens (StyleBase): popups are paper windows on a bezel
	font: round
	fontTitle: round
	weight: Font.ExtraBold
	size: 10.5                  // pt = 14 px: the menu and option size (l.285, l.295)
	axes: ({})
	caps: false
	titleAxes: ({})
	titleWeight: Font.ExtraBold
	titleCaps: false
	titleItalic: false
	titleSpacing: 0
	bg: chrome2
	panel: paper
	text: ink
	dim: chrome4
	faint: chrome3
	line: chrome3
	hover: Hue.mix(paper, sky, 0.12)
	accent: sky
	accentText: white
	red: sun
	barHeight: 32               // the owner's (2026-12-13): the kit's 24 px left the tray unreadable
	radius: 14                  // the window frame (l.268)
	border: 1
	row: 28                     // a menu row (l.285)
	popGap: 6                   // the menu's top 30 px under a 24 px bar (l.1216)
	selFill: true

	// 5. motion (kit l.2348-2358, specs/y2k.md): the drop is three frames of 40 ms over 180 ms, the pop
	// four frames of 45 ms over 180 ms (focus) or 260 ms (desk switch). Linear easing: the frames are
	// picked from the linear progress, see step() and dropN().
	foldMs: 300                 // the strip's cells drop one after another (the owner, 2026-12-13)
	unfoldMs: 420               // and pop back one after another, left to right
	foldEasing: Easing.Linear
	unfoldEasing: Easing.Linear
	chipMs: 180
	chipEasing: Easing.Linear
	readonly property var focusPop: [0.84, 1.1, 0.96, 1]     // the focused pill (y2k-pop)
	readonly property var deskPop: [0.4, 1.1, 0.96, 1]       // the strip coming back (y2k-fold)
	// a stepped value: frame i of fs for t in [i/n, (i+1)/n); t 1 is the last frame
	function step(fs: var, t: real): real {
		return fs[Math.max(0, Math.min(fs.length - 1, Math.floor(t * fs.length)))];
	}
	// the drop's frame at progress d (0..1): 0 to 3, 3 is the end (9 px down, scaleY .25, opacity 0)
	function dropN(d: real): int { return Math.max(0, Math.min(3, Math.floor(d * 3))); }
}
