// Hue: huewire's colours, live: ~/.cache/huewire/scheme.json, which huewire rewrites on every
// recolour (its sys/recolour B7), parsed whole. The kit's names are here too (kbg, ksurf, k0..k15),
// and the kit's colour maths: mix() is CSS color-mix in oklab, lch()/fromLch() its oklch(from ...).
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
	id: root

	// 0. true once the file was read (or found missing): a window that must not show the fallback
	// colours first waits for it
	property bool loaded: false

	// 1. the scheme: huewire's "single", or for a light/dark pair its "dark" half
	property var s: ({})
	readonly property string name: s.theme_name ?? ""
	readonly property bool isDark: s.is_dark ?? true
	readonly property color bg: s.bg ?? "#2a2e3a"
	readonly property color fg: s.fg ?? "#f3f3f3"
	readonly property color cursor: s.cursor ?? fg
	readonly property color selBg: s.sel_bg ?? "#cacaca"
	readonly property color selFg: s.sel_fg ?? "#000000"
	readonly property var ansi: (s.ansi && s.ansi.length === 16) ? s.ansi
		: ["#080808", "#bc5553", "#a0b56c", "#f6c987", "#7baec1", "#b98aae", "#85c9b8", "#d8d8d8",
		   "#626262", "#bc5553", "#a0b56c", "#f6c987", "#7baec1", "#b98aae", "#85c9b8", "#f7f7f7"]
	readonly property color surface0: s.surface0 ?? "#313540"
	readonly property color surface1: s.surface1 ?? "#383c47"
	readonly property color surface2: s.surface2 ?? "#424651"
	readonly property color overlay: s.overlay ?? "#565a64"
	readonly property color subtle: s.subtle ?? "#bcbdc1"
	readonly property color muted: s.muted ?? "#92949b"
	readonly property color red: s.red ?? ansi[1]
	readonly property color green: s.green ?? ansi[2]
	readonly property color yellow: s.yellow ?? ansi[3]
	readonly property color blue: s.blue ?? ansi[4]
	readonly property color magenta: s.magenta ?? ansi[5]
	readonly property color cyan: s.cyan ?? ansi[6]
	readonly property color orange: s.orange ?? "#da926f"
	readonly property color accent: s.accent ?? ansi[2]
	readonly property color accentText: s.on_accent ?? bg

	// 2. the theme kit's names for the same colours (theme-kit.html l.15-20)
	readonly property color kbg: bg
	readonly property color ksurf: surface0
	readonly property color ksurf2: surface1
	readonly property color kfg: fg
	readonly property color ksub: subtle
	readonly property color kmut: muted
	readonly property color k0: ansi[0]
	readonly property color k1: ansi[1]
	readonly property color k2: ansi[2]
	readonly property color k3: ansi[3]
	readonly property color k4: ansi[4]
	readonly property color k5: ansi[5]
	readonly property color k6: ansi[6]
	readonly property color k7: ansi[7]
	readonly property color k8: ansi[8]
	readonly property color k9: ansi[9]
	readonly property color k10: ansi[10]
	readonly property color k11: ansi[11]
	readonly property color k12: ansi[12]
	readonly property color k13: ansi[13]
	readonly property color k14: ansi[14]
	readonly property color k15: ansi[15]

	FileView {
		path: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/huewire/scheme.json"
		watchChanges: true
		printErrors: false
		onFileChanged: reload()
		onLoaded: { root.parse(text()); root.loaded = true; }
		onLoadFailed: root.loaded = true
	}

	function parse(t: string): void {
		// 1. a file that doesn't parse keeps the colours we have
		let d;
		try { d = JSON.parse(t); } catch (e) { return; }
		const sc = d.schemes ?? {};
		const one = sc.single ?? sc.dark ?? sc.light;
		if (one)
			s = one;
	}

	// --- the kit's colour maths: oklab (Björn Ottosson's), on QML colours (r, g, b, a in 0..1)
	function lin(c: real): real { return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4); }
	function gam(c: real): real {
		const v = c <= 0.0031308 ? 12.92 * c : 1.055 * Math.pow(c, 1 / 2.4) - 0.055;
		return Math.max(0, Math.min(1, v));
	}
	// lab(c): [L, a, b]
	function lab(c: color): var {
		const r = lin(c.r), g = lin(c.g), b = lin(c.b);
		const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
		const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
		const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
		return [0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
			1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
			0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s];
	}
	// linear sRGB of an oklab colour: [r, g, b], maybe outside 0..1
	function linRgb(L: real, A: real, B: real): var {
		const l = Math.pow(L + 0.3963377774 * A + 0.2158037573 * B, 3);
		const m = Math.pow(L - 0.1055613458 * A - 0.0638541728 * B, 3);
		const s = Math.pow(L - 0.0894841775 * A - 1.2914855480 * B, 3);
		return [4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
			-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
			-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s];
	}
	function fromLab(L: real, A: real, B: real, alpha: real): color {
		const v = linRgb(L, A, B);
		return Qt.rgba(gam(v[0]), gam(v[1]), gam(v[2]), alpha);
	}
	// mix(a, b, t): t of b in a, in oklab. CSS `color-mix(in oklab, A, B p%)` = mix(A, B, p / 100);
	// `color-mix(in oklab, A p%, B)` = mix(A, B, 1 - p / 100)
	function mix(a: color, b: color, t: real): color {
		const x = lab(a), y = lab(b);
		return fromLab(x[0] + (y[0] - x[0]) * t, x[1] + (y[1] - x[1]) * t, x[2] + (y[2] - x[2]) * t,
			a.a + (b.a - a.a) * t);
	}
	// lch(c): { l, c, h } (h in degrees); fromLch(l, c, h, alpha): CSS oklch(l c h / alpha).
	// `oklch(from X calc(l + .04) calc(c * 2) h)` = (x => fromLch(x.l + .04, x.c * 2, x.h, 1))(lch(X))
	function lch(c: color): var {
		const x = lab(c);
		const h = Math.atan2(x[2], x[1]) * 180 / Math.PI;
		return { l: x[0], c: Math.hypot(x[1], x[2]), h: h < 0 ? h + 360 : h };
	}
	// Out of sRGB, each channel is clipped, as Chromium paints the kit's oklch() (checked: the kit's
	// NVH red from #bc5553 is #ff002a in both).
	function fromLch(l: real, c: real, h: real, alpha: real): color {
		const r = h * Math.PI / 180;
		return fromLab(Math.max(0, Math.min(1, l)), c * Math.cos(r), c * Math.sin(r), alpha);
	}
	// alpha(c, a): the same colour, a see-through
	function alpha(c: color, a: real): color { return Qt.rgba(c.r, c.g, c.b, a); }
}
