// Style: NVH × Sportsbrut's tokens (specs/nvh.md; kit = ~/_dot/rice/theme-kit.html). The stage
// re-colours everything: play (normal), live (while recording: the ground goes deep red), day (when
// huewire's scheme is light: paper and ink swap). Colours are the kit's formulas over huewire's.
pragma Singleton
import QtQuick
import qs.shared

StyleBase {
	id: s
	// 1. the stage (kit l.942-971); focus (do-not-disturb) is not used
	readonly property bool live: Recorder.state === "rec"
	readonly property bool day: !Hue.isDark && !live

	// 2. fixed roles (kit l.574-576): paper, ink, the one signal hue
	// paper is always the light one and ink the dark one (the owner, 2026-12-13: a light palette had
	// them muddy): from the palette's light end toward white, its dark end toward black
	readonly property color paperFixed: Hue.isDark ? Hue.mix(Hue.kfg, "#ffffff", 0.62) : Hue.mix(Hue.kbg, "#ffffff", 0.55)
	readonly property color inkFixed: Hue.isDark ? Hue.mix(Hue.kbg, "#000000", 0.75) : Hue.mix(Hue.kfg, "#000000", 0.6)
	readonly property var redLch: Hue.lch(Hue.k1)
	readonly property color sig: Hue.fromLch(Math.max(0.56, Math.min(0.66, redLch.l + 0.04)), redLch.c * 2, redLch.h, 1)
	readonly property var sigLch: Hue.lch(sig)
	function deep(l: real, k: real): color { return Hue.fromLch(l, sigLch.c * k, sigLch.h, 1); }
	readonly property color sigText: "#ffffff"

	// 3. stage roles (kit l.943-970)
	readonly property color g0: live ? deep(0.17, 0.45) : day ? Hue.mix(paperFixed, Hue.kmut, 0.09) : Hue.mix(Hue.kbg, "#000000", 0.68)
	readonly property color g1: live ? deep(0.22, 0.5) : day ? Hue.mix(paperFixed, Hue.kmut, 0.2) : Hue.mix(Hue.kbg, "#000000", 0.42)
	readonly property color fg: day ? inkFixed : Hue.isDark ? Hue.mix(Hue.kfg, "#ffffff", 0.45) : paperFixed
	readonly property color paper: day ? inkFixed : paperFixed
	readonly property color ink: day ? paperFixed : inkFixed

	// the day stage's roles, for the lock, which is always day (kit l.1753, l.963-970)
	readonly property var dayRoles: {
		const g0 = Hue.mix(paperFixed, Hue.kmut, 0.09);
		return { g0: g0, g1: Hue.mix(paperFixed, Hue.kmut, 0.2), line: Hue.mix(inkFixed, g0, 0.66),
			faint: Hue.mix(inkFixed, g0, 0.89), fg: inkFixed, dim: Hue.mix(inkFixed, g0, 0.38),
			paper: inkFixed, ink: paperFixed };
	}

	// 4. type (kit l.577-583): Archivo at two widths, Share Tech Mono for labels
	readonly property string arch: "Archivo"
	readonly property string mono: "Share Tech Mono"
	readonly property var cond: ({ "wdth": 62 })
	readonly property var wide: ({ "wdth": 125 })

	// 5. the shared tokens
	font: arch
	fontTitle: arch
	weight: 900
	size: 12                    // pt = 16 px: the lineup's 18 px, a notch down for long rows
	axes: cond
	caps: true
	titleAxes: wide
	titleWeight: 900
	titleCaps: true
	titleItalic: true
	titleSpacing: 0
	bg: g0
	panel: g0
	text: fg
	dim: live ? deep(0.72, 0.3) : day ? Hue.mix(inkFixed, g0, 0.38) : Hue.kmut
	faint: live ? deep(0.27, 0.45) : day ? Hue.mix(inkFixed, g0, 0.89) : Hue.mix(Hue.kfg, g0, 0.88)
	line: live ? deep(0.4, 0.55) : day ? Hue.mix(inkFixed, g0, 0.66) : Hue.mix(Hue.kfg, g0, 0.74)
	hover: Hue.mix(fg, g0, 0.9)
	accent: paper
	accentText: ink
	red: sig
	barHeight: 24
	radius: 0
	border: 1
	row: 30
	popGap: 0
	selFill: true
	// motion: smooth and eased (the owner, 2026-12-13: "all of nvh need smooth with ease motion"; the
	// kit's four held poses of 50 ms looked choppy). held() keeps the kit's shape (past 1, back to 1:
	// its poses .55, .9, 1.04, 1) as one smooth out-back curve; `ease` is a move's length.
	readonly property int hold: 50          // a flash's length (an urgent row, a wrong password)
	readonly property int ease: 320
	foldMs: 220
	unfoldMs: ease
	foldEasing: Easing.InCubic
	unfoldEasing: Easing.Linear             // the bar runs it through held()
	chipMs: ease
	chipEasing: Easing.Linear               // the same
	// a value 0..1 through a smooth out-back (overshoots to about 1.04, as the kit's poses did)
	function held(t: real): real {
		if (t <= 0) return 0;
		if (t >= 1) return 1;
		const s = 1.0, u = t - 1;
		return 1 + (s + 1) * u * u * u + s * u * u;
	}
}
