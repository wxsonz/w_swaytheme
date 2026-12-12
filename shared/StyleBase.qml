// StyleBase: every look token the shared parts read (popups, Desk's timings, Bevel), with simple's
// values as defaults. A theme's Style.qml is `pragma Singleton` + `StyleBase { <its values> }`;
// its Bar.qml and lock face read the same Style. The tokens are listed in CONTRACT.md.
import QtQuick
import Quickshell

Singleton {
	// type
	property string font: "JetBrainsMonoNL Nerd Font"
	property string fontTitle: font
	property int weight: Font.Medium
	property real size: 10                 // pt
	property var axes: ({})                // a variable font's axes, e.g. ({ "wdth": 62 })
	property bool caps: false              // body text in capitals
	property var titleAxes: axes
	property int titleWeight: weight
	property bool titleCaps: false
	property bool titleItalic: true
	property real titleSpacing: 0          // px
	// colour (huewire's, through Hue; shades only)
	property color bg: Hue.bg          // the bar
	property color panel: bg               // a popup's fill
	property color text: Hue.fg
	property color dim: Hue.alpha(text, 0.6)
	property color faint: Hue.alpha(text, 0.18)
	property color hover: Hue.alpha(text, 0.08)
	property color accent: Hue.accent
	property color accentText: Hue.accentText
	property color red: Hue.red
	property color line: Hue.alpha(text, 0.18)
	// shape
	property int barHeight: 24             // px
	property int radius: 0                 // px, popups
	property int border: 1                 // px, popups
	property bool bevel: false
	property int bevelPx: 1
	property color bevelLight: Hue.mix(panel, "#ffffff", 0.45)
	property color bevelDark: Hue.mix(panel, "#000000", 0.6)
	property int row: 26                   // px, a menu row
	property int popGap: 0                 // px between the bar and a popup
	property bool selFill: false           // menu selection: accent fill (true) or tint + 2 px bar
	// motion (Desk): the strip's fold and unfold on a desktop switch, the focus chip's draw-in
	property int foldMs: 140
	property int unfoldMs: 200
	property int foldEasing: Easing.InCubic
	property int unfoldEasing: Easing.OutCubic
	property int chipMs: 260
	property int chipEasing: Easing.OutCubic
}
