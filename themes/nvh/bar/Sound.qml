// Sound: the NVH sound & light panel (specs/sound-panel.md, nvh): an AUDIO OUT card with the levels
// as segment bars, the outputs, the mic and the apps playing. Drawn only; AudioPanel holds it.
import QtQuick
import Quickshell.Widgets
import qs.shared

Item {
	id: sound
	required property var panel
	implicitWidth: 380
	implicitHeight: body.height + 50

	// Mono caps, the kit's .mono
	component Mono: Text {
		color: Style.dim
		font { family: Style.mono; pixelSize: 11; letterSpacing: 0.66; capitalization: Font.AllUppercase }
		verticalAlignment: Text.AlignVCenter
	}
	// Archivo heavy, condensed, as the bar's Cond
	component Cond: Text {
		color: Style.ink
		font { family: Style.arch; variableAxes: Style.cond; weight: 900; pixelSize: 17; letterSpacing: 0.34; capitalization: Font.AllUppercase }
		verticalAlignment: Text.AlignVCenter
	}
	// a section head: Mono 9 dim, a 1 px ink rule under
	component SecHead: Item {
		property string title: ""
		width: 360
		height: 22
		Mono {
			anchors.left: parent.left
			anchors.bottom: parent.bottom
			anchors.bottomMargin: 4
			text: title
			font.pixelSize: 9
		}
		Rectangle {
			anchors.bottom: parent.bottom
			width: 360
			height: 1
			color: Style.ink
		}
	}
	// a level: label (a click on it runs labelFn), 20 segments 8 x 10 with 2 px gaps (the card's
	// .segbar), the number; the segbar is a Slide
	component Level: Item {
		id: lv
		property string label: ""
		property real value: 0
		property bool muted: false
		property var setFn: null
		property var labelFn: null
		width: 360
		height: 24
		Item {
			width: 56
			height: 24
			Mono {
				anchors.verticalCenter: parent.verticalCenter
				text: lv.label
			}
			MouseArea {
				anchors.fill: parent
				onClicked: if (lv.labelFn) lv.labelFn()
			}
		}
		Item {
			x: 64
			width: 198
			height: 24
			Row {
				anchors.verticalCenter: parent.verticalCenter
				spacing: 2
				Repeater {
					model: 20
					Rectangle {
						required property int index
						width: 8
						height: 10
						color: index < Math.round(lv.value * 20) ? (lv.muted ? Style.dim : Style.ink) : Hue.mix(Style.paper, Style.ink, 0.15)
					}
				}
			}
			Slide {
				value: lv.value
				set: v => lv.setFn(v)
			}
		}
		Cond {
			x: 270
			width: 90
			height: 24
			horizontalAlignment: Text.AlignRight
			text: Math.round(lv.value * 100)
			color: lv.muted ? Style.dim : Style.ink
		}
	}
	// a device row, 24 px: the default is an ink band with paper text and "▶ "; a hover is ink at 8 %
	component Device: Item {
		id: dev
		property string label: ""
		property bool sel: false
		property var pick: null
		width: 360
		height: 24
		Rectangle {
			anchors.fill: parent
			color: dev.sel ? Style.ink : (ma.containsMouse ? Hue.alpha(Style.ink, 0.08) : "transparent")
		}
		Mono {
			x: 8
			anchors.verticalCenter: parent.verticalCenter
			text: (dev.sel ? "▶ " : "") + dev.label
			color: dev.sel ? Style.paper : Style.ink
		}
		MouseArea {
			id: ma
			anchors.fill: parent
			hoverEnabled: true
			onClicked: if (dev.pick) dev.pick()
		}
	}

	// the frame: paper, and the ink head band with the title and the count
	Rectangle {
		anchors.fill: parent
		color: Style.paper
	}
	Rectangle {
		width: 380
		height: 30
		color: Style.ink
		Cond {
			x: 10
			anchors.verticalCenter: parent.verticalCenter
			text: "AUDIO OUT"
			color: Style.paper
			font.pixelSize: 20
		}
		Mono {
			anchors.right: parent.right
			anchors.rightMargin: 10
			anchors.verticalCenter: parent.verticalCenter
			text: "PW · " + Volume.apps.length + " APPS"
			color: Hue.alpha(Style.paper, 0.7)
		}
	}

	Column {
		id: body
		x: 10
		y: 40
		width: 360

		// 1. light: brightness, while there is a backlight
		Level {
			visible: Brightness.present
			label: "BRT"
			value: Brightness.percent / 100
			setFn: v => Brightness.set(Math.round(v * 100))
		}
		Item { width: 360; height: 12 }

		// 2. outputs: each device, then its own level (the default one's is the volume)
		SecHead { title: "OUTPUT" }
		Repeater {
			model: Volume.sinks
			delegate: Item {
				required property var modelData
				width: 360
				height: 48
				Device {
					label: Volume.short(modelData)
					sel: modelData === Volume.sink
					pick: () => Volume.choose(modelData)
				}
				Level {
					y: 24
					label: Volume.isMuted(modelData) ? "MUTE" : "VOL"
					value: Volume.level(modelData)
					muted: Volume.isMuted(modelData)
					setFn: v => Volume.setLevel(modelData, v)
					labelFn: () => Volume.muteNode(modelData)
				}
			}
		}
		Item { width: 360; height: 12 }

		// 3. the mic: each device, then its own level
		SecHead { title: "MIC" }
		Repeater {
			model: Volume.sources
			delegate: Item {
				required property var modelData
				width: 360
				height: 48
				Device {
					label: Volume.short(modelData)
					sel: modelData === Volume.source
					pick: () => Volume.chooseSource(modelData)
				}
				Level {
					y: 24
					label: Volume.isMuted(modelData) ? "MUTE" : "MIC"
					value: Volume.level(modelData)
					muted: Volume.isMuted(modelData)
					setFn: v => Volume.setLevel(modelData, v)
					labelFn: () => Volume.muteNode(modelData)
				}
			}
		}
		Item { width: 360; height: 12; visible: Volume.apps.length > 0 }

		// 4. the apps playing: at most six, then "+N more"
		Column {
			width: 360
			visible: Volume.apps.length > 0
			SecHead { title: "APPS" }
			Repeater {
				model: Volume.apps.slice(0, 6)
				delegate: Item {
					id: app
					required property var modelData
					readonly property var a: modelData
					width: 360
					height: 44
					Item {
						width: 360
						height: 20
						IconImage {
							x: 0
							anchors.verticalCenter: parent.verticalCenter
							implicitSize: 16
							source: app.a.icon
						}
						Mono {
							id: appName
							x: 22
							anchors.verticalCenter: parent.verticalCenter
							text: app.a.name + (app.a.nodes.length > 1 ? " ×" + app.a.nodes.length : "")
							color: Style.ink
						}
						Mono {
							x: appName.x + appName.implicitWidth + 8
							width: Math.max(0, 360 - x)
							anchors.verticalCenter: parent.verticalCenter
							elide: Text.ElideRight
							text: app.a.media
							visible: app.a.media !== "" && app.a.media !== app.a.name
						}
						MouseArea {
							x: 0
							y: 0
							width: appName.x + appName.implicitWidth
							height: 20
							onClicked: Volume.muteApp(app.a)
						}
					}
					Level {
						y: 20
						value: Volume.level(app.a.nodes[0])
						muted: Volume.isMuted(app.a.nodes[0])
						setFn: v => Volume.setApp(app.a, v)
					}
				}
			}
			Mono {
				visible: Volume.apps.length > 6
				height: 20
				text: "+" + (Volume.apps.length - 6) + " more"
			}
		}
	}
}
