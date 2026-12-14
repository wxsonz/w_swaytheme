// Sound: w-98's sound panel, the 音 Audio plate (specs/sound-panel.md; kit l.52-144): the levels as Win98
// trackbars, the outputs and the mic as device rows, the apps playing. AudioPanel shows it under the bar.
import QtQuick
import Quickshell.Widgets
import qs.shared

Item {
	id: face
	required property var panel
	implicitWidth: 360
	implicitHeight: body.y + body.height + 10

	// the bar's text parts (bar Bar.qml): Share Tech Mono labels, DotGothic16 kanji, Barlow Condensed numbers
	component Tele: Text {
		color: Style.dim
		font { family: Style.mono; pixelSize: 12; letterSpacing: 0.24 }
		verticalAlignment: Text.AlignVCenter
	}
	component Kanji: Text {
		color: Style.dim
		font { family: Style.font; pixelSize: 16 }
		verticalAlignment: Text.AlignVCenter
	}
	component Num: Text {
		color: Style.ink
		horizontalAlignment: Text.AlignRight
		font { family: Style.telop; weight: Font.Bold; pixelSize: 16 }
		verticalAlignment: Text.AlignVCenter
	}

	// a section head (340 px): the kanji and dim caps, then a 2 px groove (lo, then hi) to the right edge
	component Head: Item {
		property string kanji: ""
		property string tag: ""
		width: 340
		height: 16
		Row {
			id: hr
			height: 16
			width: implicitWidth
			spacing: 6
			Kanji { height: 16; text: parent.parent.kanji }
			Tele { height: 16; text: parent.parent.tag }
		}
		Rectangle { x: hr.width + 8; y: 7; width: parent.width - hr.width - 8; height: 1; color: Style.lo }
		Rectangle { x: hr.width + 8; y: 8; width: parent.width - hr.width - 8; height: 1; color: Style.hi }
	}

	// a level row (24 px): the label (its click is labelClicked), a Win98 trackbar under a Slide, the number.
	// Muted (off): the track and the number in dim
	component Level: Item {
		id: lv
		property string tag: ""
		property real amount: 0
		property bool off: false
		property var setTo: null
		signal labelClicked()
		width: 340
		height: 24
		Item {
			width: 56
			height: 24
			Tele { anchors.fill: parent; text: lv.tag }
			MouseArea { anchors.fill: parent; onClicked: lv.labelClicked() }
		}
		Item {
			x: 56
			width: 240
			height: 24
			// the groove: 4 px, lo on the top and left, hi on the bottom and right, the ground within
			Rectangle { y: 10; width: parent.width; height: 4; color: Style.ground }
			Rectangle { y: 10; width: parent.width; height: 1; color: Style.lo }
			Rectangle { x: 0; y: 10; width: 1; height: 4; color: Style.lo }
			Rectangle { y: 13; width: parent.width; height: 1; color: Style.hi }
			Rectangle { x: parent.width - 1; y: 10; width: 1; height: 4; color: Style.hi }
			// the part up to the level: accent (dim while muted), inside the groove's edges
			Rectangle {
				x: 1
				y: 11
				width: Math.max(0, (parent.width - 2) * lv.amount)
				height: 2
				color: lv.off ? Style.dim : Style.accent
			}
			// the thumb: 10 x 18, raised, centred on the groove
			Rectangle {
				x: Math.round((parent.width - 10) * lv.amount)
				y: 3
				width: 10
				height: 18
				color: Style.plate2
				Bevel {}
			}
			Slide { value: lv.amount; set: v => lv.setTo(v) }
		}
		Num {
			x: 304
			width: 36
			height: 24
			text: String(Math.round(lv.amount * 100))
			color: lv.off ? Style.dim : Style.ink
		}
	}

	// a device row (20 px): the default is reversed (accent fill, "▶" at 8 px, its name in on-accent); the
	// others have their name at 24 px, a hover fills them plate2. A click on another calls picked()
	component Device: Rectangle {
		id: dev
		property var node: null
		property bool current: false
		signal picked()
		width: 340
		height: 20
		color: current ? Style.accent : (area.containsMouse ? Style.plate2 : "transparent")
		Text {
			visible: dev.current
			x: 8
			height: parent.height
			verticalAlignment: Text.AlignVCenter
			text: "▶"
			color: Style.accentText
			font { family: Style.glyphs; pixelSize: 12 }
		}
		Text {
			x: 24
			width: parent.width - 32
			height: parent.height
			verticalAlignment: Text.AlignVCenter
			elide: Text.ElideRight
			text: Volume.short(dev.node)
			color: dev.current ? Style.accentText : Style.ink
			font { family: Style.font; pixelSize: 16 }
		}
		MouseArea {
			id: area
			anchors.fill: parent
			hoverEnabled: true
			onClicked: if (!dev.current) dev.picked()
		}
	}

	// the plate: plate fill, raised bevel (kit .plate, l.63-70)
	Rectangle {
		anchors.fill: parent
		color: Style.plate
		Bevel {}
	}

	// the head (kit .plate > .t): 24 px on plate2, a 1 px lo line under it: the kanji, "Audio", "PW · N APPS"
	Rectangle {
		x: 2
		y: 2
		width: 356
		height: 24
		color: Style.plate2
		Rectangle { y: 23; width: parent.width; height: 1; color: Style.lo }
		Kanji { x: 8; height: 24; text: "音" }
		Text {
			x: 32
			height: 24
			verticalAlignment: Text.AlignVCenter
			text: "Audio"
			color: Style.ink
			font {
				family: Style.telop
				weight: Font.Bold
				pixelSize: 14
				letterSpacing: 1.12
				capitalization: Font.AllUppercase
			}
		}
		Text {
			anchors.right: parent.right
			anchors.rightMargin: 8
			height: 24
			verticalAlignment: Text.AlignVCenter
			text: "PW · " + Volume.apps.length + " APPS"
			color: Style.dim
			font { family: Style.mono; pixelSize: 12 }
		}
	}

	// the body: 8 px inside the plate's 2 px bevel and its own 8 px padding
	Column {
		id: body
		x: 10
		y: 34
		width: 340
		height: implicitHeight

		// 1. the light: the brightness row, while the screen has one (no master volume row: each device has its own)
		Level {
			visible: Brightness.present
			tag: "BRT"
			amount: Brightness.percent / 100
			setTo: v => Brightness.set(Math.round(v * 100))
		}
		Item { width: 340; height: 8 }

		// 2. the outputs: each device, the default reversed (a click on another chooses it), then its own level
		Head { kanji: "出"; tag: "OUTPUT" }
		Repeater {
			model: Volume.sinks
			Column {
				id: sinkRow
				required property var modelData
				readonly property var dev: modelData
				width: 340
				height: implicitHeight
				Device {
					node: sinkRow.dev
					current: sinkRow.dev === Volume.sink
					onPicked: Volume.choose(sinkRow.dev)
				}
				Level {
					tag: Volume.isMuted(sinkRow.dev) ? "MUTE" : "VOL"
					amount: Volume.level(sinkRow.dev)
					off: Volume.isMuted(sinkRow.dev)
					setTo: v => Volume.setLevel(sinkRow.dev, v)
					onLabelClicked: Volume.muteNode(sinkRow.dev)
				}
			}
		}
		Item { width: 340; height: 8 }

		// 3. the mic: each input, the default reversed (a click on another chooses it), then its own level
		Head { kanji: "入"; tag: "MIC" }
		Repeater {
			model: Volume.sources
			Column {
				id: srcRow
				required property var modelData
				readonly property var dev: modelData
				width: 340
				height: implicitHeight
				Device {
					node: srcRow.dev
					current: srcRow.dev === Volume.source
					onPicked: Volume.chooseSource(srcRow.dev)
				}
				Level {
					tag: Volume.isMuted(srcRow.dev) ? "MUTE" : "MIC"
					amount: Volume.level(srcRow.dev)
					off: Volume.isMuted(srcRow.dev)
					setTo: v => Volume.setLevel(srcRow.dev, v)
					onLabelClicked: Volume.muteNode(srcRow.dev)
				}
			}
		}
		Item { width: 340; height: 8; visible: Volume.apps.length > 0 }

		// 4. the apps playing (at most 6, then "+N more"): icon and name mute the app; its level under it
		Head { visible: Volume.apps.length > 0; kanji: "奏"; tag: "APPS" }
		Repeater {
			model: Volume.apps.slice(0, 6)
			Column {
				id: app
				required property var modelData
				readonly property var ap: modelData
				width: 340
				height: implicitHeight
				Item {
					width: 340
					height: 20
					Rectangle { x: 0; y: 2; width: 16; height: 16; color: Style.plate2 }
					IconImage { x: 1; y: 3; implicitSize: 14; source: app.ap.icon }
					Text {
						id: nm
						x: 24
						height: 20
						verticalAlignment: Text.AlignVCenter
						text: app.ap.name + (app.ap.nodes.length > 1 ? " ×" + app.ap.nodes.length : "")
						color: Volume.isMuted(app.ap.nodes[0]) ? Style.dim : Style.ink
						font { family: Style.font; pixelSize: 16 }
					}
					MouseArea {
						x: 0
						y: 0
						width: 24 + nm.implicitWidth
						height: 20
						onClicked: Volume.muteApp(app.ap)
					}
				}
				// the first stream's title, dim, only when it says more than the name
				Item {
					width: 340
					height: 16
					visible: app.ap.media !== "" && app.ap.media !== app.ap.name
					Tele {
						x: 24
						width: 316
						height: 16
						elide: Text.ElideRight
						text: app.ap.media
					}
				}
				Level {
					amount: Volume.level(app.ap.nodes[0])
					off: Volume.isMuted(app.ap.nodes[0])
					setTo: v => Volume.setApp(app.ap, v)
				}
				Item { width: 340; height: 4 }
			}
		}
		Tele {
			visible: Volume.apps.length > 6
			width: 340
			height: 16
			text: "+" + (Volume.apps.length - 6) + " more"
		}
	}
}
