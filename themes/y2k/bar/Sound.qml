// Sound: Neo-Y2K's sound panel, 音声出力 (kit .win, .opt, .vol; specs/sound-panel.md "y2k"): levels as jelly tracks,
// outputs and the mic as pills, the apps playing. Behaviour is shared/AudioPanel.qml's and the Volume, Brightness
// and Slide singletons'; this file only draws.
import QtQuick
import Quickshell.Widgets
import qs.shared

Item {
	id: face
	required property var panel          // the AudioPanel (close() is its job; the face does not need it)
	implicitWidth: 350
	implicitHeight: frame.height

	// the kit's gel and chrome, as Panel.qml draws them
	component Jelly: Gradient {
		required property var cs
		GradientStop { position: 0; color: cs[0] }
		GradientStop { position: 0.46; color: cs[1] }
		GradientStop { position: 0.54; color: cs[2] }
		GradientStop { position: 1; color: cs[3] }
	}
	component Chrome: Gradient {
		GradientStop { position: 0; color: Style.shine }
		GradientStop { position: 0.38; color: Style.chrome1 }
		GradientStop { position: 0.52; color: Style.chrome2 }
		GradientStop { position: 1; color: Style.chrome1 }
	}

	// one level (kit .vol): an optional label, the track with Slide over it, the number at the right
	component Level: Item {
		id: lv
		required property string label   // "" for none (the apps)
		required property real value     // 0..1
		required property bool muted
		required property var cs         // the gel's stops
		required property var apply      // function(v: real), v 0..1
		property var labelClick: null    // function(), or null: the label does nothing
		height: 22

		Item {
			id: lbl
			visible: lv.label !== ""
			width: 44
			height: lv.height
			MouseArea {
				anchors.fill: parent
				enabled: lv.labelClick !== null
				onClicked: lv.labelClick()
			}
			Text {
				anchors.verticalCenter: parent.verticalCenter
				text: lv.label
				color: lv.muted ? Style.dim : Style.ink
				font { family: Style.round; weight: Font.ExtraBold; pixelSize: 12 }
			}
		}
		Item {
			id: track
			x: lbl.visible ? 52 : 0
			width: lv.width - x - 36
			height: lv.height
			Rectangle {
				anchors.verticalCenter: parent.verticalCenter
				width: parent.width
				height: 10
				radius: 5
				clip: true
				color: Qt.alpha(Style.chrome3, 0.45)   // the kit's paper mixed with chrome-3 at 45 %
				border.width: 1
				border.color: Style.chrome3
				Rectangle {
					visible: !lv.muted
					height: parent.height
					width: parent.width * Math.max(0, Math.min(1, lv.value))
					gradient: Jelly { cs: lv.cs }
				}
			}
			Slide {
				value: lv.value
				set: v => lv.apply(v)
			}
		}
		Text {
			anchors.right: parent.right
			anchors.verticalCenter: parent.verticalCenter
			width: 28
			horizontalAlignment: Text.AlignRight
			text: Math.round(lv.value * 100)
			color: lv.muted ? Style.dim : Style.ink
			font { family: Style.round; weight: Font.ExtraBold; pixelSize: 12 }
		}
	}

	// one device pill (kit .opt, 30 px): the default is the sky gel with white text and "◆ "
	component Opt: Item {
		id: opt
		required property var node
		required property bool current
		required property string label
		required property string tag      // "OUTPUT" or "INPUT", the small English line
		required property var pick       // function(node)
		height: 30

		Rectangle {
			anchors.fill: parent
			radius: 15
			visible: opt.current
			gradient: Jelly { cs: Style.skyCs }
		}
		Rectangle {
			anchors.fill: parent
			radius: 15
			visible: !opt.current && ma.containsMouse
			color: Style.hover
		}
		MouseArea {
			id: ma
			anchors.fill: parent
			hoverEnabled: true
			onClicked: opt.pick(opt.node)
		}
		Row {
			x: 10
			anchors.verticalCenter: parent.verticalCenter
			spacing: 8
			Text {
				height: opt.height
				verticalAlignment: Text.AlignVCenter
				width: Math.min(implicitWidth, 230)
				elide: Text.ElideRight
				text: (opt.current ? "◆ " : "") + opt.label
				color: opt.current ? Style.white : Style.ink
				font { family: Style.round; weight: Font.ExtraBold; pixelSize: 14 }
			}
			Text {
				height: opt.height
				verticalAlignment: Text.AlignVCenter
				text: opt.tag
				color: opt.current ? Style.white : Style.dim
				font { family: Style.zen; pixelSize: 8; letterSpacing: 0.6 }
			}
		}
	}

	// a section head: the Japanese word in ink, the English line small (kit .row small)
	component Head: Row {
		required property string jp
		required property string en
		height: 16
		spacing: 6
		Text {
			height: parent.height
			verticalAlignment: Text.AlignVCenter
			text: jp
			color: Style.ink
			font { family: Style.round; weight: Font.ExtraBold; pixelSize: 12 }
		}
		Text {
			height: parent.height
			verticalAlignment: Text.AlignVCenter
			text: en
			color: Style.chrome4
			font { family: Style.zen; pixelSize: 8; letterSpacing: 0.8 }
		}
	}

	Rectangle {
		id: frame
		width: 350
		height: 38 + bd.height + 4
		radius: 14
		border.width: 1
		border.color: Style.chrome4
		gradient: Chrome {}

		// the title bar (kit .win .tb): 音声出力, AUDIO OUT, three jelly dots at the right
		Item {
			x: 4
			y: 4
			width: 342
			height: 34
			Row {
				x: 8
				height: 34
				spacing: 8
				Text {
					height: parent.height
					verticalAlignment: Text.AlignVCenter
					text: "音声出力"
					color: Style.ink
					font { family: Style.round; weight: Font.ExtraBold; pixelSize: 15 }
				}
				Text {
					height: parent.height
					verticalAlignment: Text.AlignVCenter
					text: "AUDIO OUT"
					color: Style.chrome4
					font { family: Style.zen; pixelSize: 9; letterSpacing: 0.9 }
				}
			}
			Row {
				anchors.right: parent.right
				anchors.rightMargin: 12
				y: 11
				spacing: 5
				Repeater {
					model: [Style.limeCs, Style.skyCs, Style.pinkCs]
					Rectangle {
						required property var modelData
						width: 11
						height: 11
						radius: 5.5
						border.width: 1
						border.color: Style.chrome4
						gradient: Jelly { cs: modelData }
					}
				}
			}
		}

		// the face (kit .win .bd): paper, padding 8 10, the levels, the outputs, the mic, the apps
		Rectangle {
			id: bd
			x: 4
			y: 38
			width: 342
			height: body.height + 16
			radius: 10
			color: Style.paper
			border.width: 1
			border.color: Style.chrome3

			Column {
				id: body
				x: 10
				y: 8
				width: 322
				spacing: 8

				Level {
					width: body.width
					visible: Brightness.present
					label: "明るさ"
					value: Brightness.percent / 100
					muted: false
					cs: Style.yellowCs
					apply: v => Brightness.set(Math.round(v * 100))
				}

				// the outputs, as KDE's quick switch: each device, its own level under it; a click on
				// the pill chooses the default
				Head { jp: "出力"; en: "OUTPUT" }
				Column {
					width: body.width
					spacing: 8
					Repeater {
						model: Volume.sinks
						Column {
							required property var modelData
							width: body.width
							spacing: 2
							Opt {
								width: body.width
								node: modelData
								current: modelData === Volume.sink
								label: Volume.short(modelData)
								tag: "OUTPUT"
								pick: n => Volume.choose(n)
							}
							Level {
								width: body.width
								label: Volume.isMuted(modelData) ? "消音" : "音量"
								value: Volume.level(modelData)
								muted: Volume.isMuted(modelData)
								cs: Style.limeCs
								apply: v => Volume.setLevel(modelData, v)
								labelClick: () => Volume.muteNode(modelData)
							}
						}
					}
				}

				Head { jp: "マイク"; en: "MIC" }
				Column {
					width: body.width
					spacing: 8
					Repeater {
						model: Volume.sources
						Column {
							required property var modelData
							width: body.width
							spacing: 2
							Opt {
								width: body.width
								node: modelData
								current: modelData === Volume.source
								label: Volume.short(modelData)
								tag: "INPUT"
								pick: n => Volume.chooseSource(n)
							}
							Level {
								width: body.width
								label: Volume.isMuted(modelData) ? "消音" : "マイク"
								value: Volume.level(modelData)
								muted: Volume.isMuted(modelData)
								cs: Style.skyCs
								apply: v => Volume.setLevel(modelData, v)
								labelClick: () => Volume.muteNode(modelData)
							}
						}
					}
				}

				// the apps playing: one row each, at most six, then "+N more"
				Column {
					width: body.width
					spacing: 8
					visible: Volume.apps.length > 0
					Head { jp: "アプリ"; en: "APPS" }
					Repeater {
						model: Volume.apps.slice(0, 6)
						Column {
							required property var modelData
							width: body.width
							spacing: 2
							Item {
								width: body.width
								height: 20
								MouseArea {
									anchors.fill: parent
									onClicked: Volume.muteApp(modelData)
								}
								Rectangle {
									width: 20
									height: 20
									radius: 10
									color: Style.white
									border.width: 1
									border.color: Style.chrome3
									IconImage {
										anchors.centerIn: parent
										implicitSize: 14
										source: modelData.icon
									}
								}
								Text {
									x: 26
									width: parent.width - 26
									height: 20
									verticalAlignment: Text.AlignVCenter
									elide: Text.ElideRight
									text: modelData.name + (modelData.nodes.length > 1 ? " ×" + modelData.nodes.length : "")
									color: Style.ink
									font { family: Style.round; weight: Font.ExtraBold; pixelSize: 13 }
								}
							}
							Text {
								visible: !!modelData.media && modelData.media !== modelData.name
								x: 26
								width: body.width - 26
								height: visible ? 14 : 0
								elide: Text.ElideRight
								text: modelData.media ?? ""
								color: Style.chrome4
								font { family: Style.round; pixelSize: 11 }
							}
							Level {
								width: body.width
								label: ""
								value: Volume.level(modelData.nodes[0])
								muted: Volume.isMuted(modelData.nodes[0])
								cs: Style.limeCs
								apply: v => Volume.setApp(modelData, v)
							}
						}
					}
					Text {
						visible: Volume.apps.length > 6
						text: "+" + (Volume.apps.length - 6) + " more"
						color: Style.chrome4
						font { family: Style.round; weight: Font.ExtraBold; pixelSize: 11 }
					}
				}
			}
		}
	}
}
