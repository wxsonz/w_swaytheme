// Feed: NVH's killfeed (kit .kfeed): notifications as 26 px rows top right, newest on top, four at
// most; each row: the app's code on paper, the app and its message, the time. A new row lands
// inverted (paper) and slides in over the four held poses, then all is still. Hover a row: its
// ticket (kit .ticket, the notification's detail) hangs under the feed. Click: go there; right
// click: dismiss. More than four: the rest fold into a held count.
import QtQuick

Item {
	id: feed
	property var host: null
	readonly property string edges: "top right"
	readonly property int margin: 34
	readonly property int marginTop: 40
	readonly property int maxVisible: 4
	readonly property int timeoutMs: 8000      // the kit: each row leaves after 8 s
	property var hovered: null
	readonly property var detail: host?.shown.find(e => e.id === hovered?.id) ?? null
	implicitWidth: detail ? 380 : 340
	implicitHeight: col.implicitHeight

	component Cond: Text {
		color: Style.fg
		font { family: Style.arch; variableAxes: Style.cond; weight: 900; pixelSize: 15; capitalization: Font.AllUppercase }
		verticalAlignment: Text.AlignVCenter
	}
	component Mono: Text {
		color: Style.dim
		font { family: Style.mono; pixelSize: 10; capitalization: Font.AllUppercase }
		verticalAlignment: Text.AlignVCenter
	}

	Column {
		id: col
		anchors.right: parent.right
		spacing: 3

		Repeater {
			model: feed.host?.shown ?? []
			Item {
				id: row
				required property var modelData
				readonly property var e: modelData
				// the arrival: inverted for two holds, in from the right over four (kit: reactive)
				property int step: 4
				readonly property bool inv: step < 2
				width: 340
				height: 26
				Timer {
					interval: Style.hold
					repeat: true
					running: row.step < 4
					onTriggered: row.step += 1
				}
				Component.onCompleted: if (Date.now() - e.at < 250) step = 0
				Rectangle {
					x: (1 - Style.held(row.step / 4)) * 40
					width: parent.width
					height: parent.height
					color: row.inv ? Style.paper : Qt.rgba(Style.g0.r, Style.g0.g, Style.g0.b, 0.9)
					border { width: 1; color: Style.line }
					Row {
						anchors.fill: parent
						anchors.margins: 1
						Rectangle {
							width: 44
							height: parent.height
							color: row.e.critical ? Style.sig : Style.paper
							Cond {
								anchors.centerIn: parent
								text: row.e.code
								color: row.e.critical ? Style.sigText : Style.ink
							}
						}
						Row {
							width: parent.width - 44 - time.width
							height: parent.height
							leftPadding: 8
							spacing: 7
							clip: true
							Cond {
								height: parent.height
								text: row.e.app || row.e.summary
								color: row.inv ? Style.ink : Style.fg
							}
							Cond {
								height: parent.height
								text: "▸"
								color: row.inv ? Style.ink : Style.dim
							}
							Cond {
								height: parent.height
								text: (row.e.app ? row.e.summary : row.e.body) + (row.e.count > 1 ? "  ×" + row.e.count : "")
								font.weight: 500
								color: row.inv ? Style.ink : Qt.rgba(Style.fg.r, Style.fg.g, Style.fg.b, 0.75)
								textFormat: Text.PlainText
							}
						}
						Mono {
							id: time
							height: parent.height
							leftPadding: 8
							rightPadding: 8
							text: row.e.time
							color: row.e.critical ? Style.sig : row.inv ? Style.ink : Style.dim
						}
					}
				}
				MouseArea {
					anchors.fill: parent
					hoverEnabled: true
					acceptedButtons: Qt.LeftButton | Qt.RightButton
					onEntered: feed.hovered = row.e
					onExited: if (feed.hovered?.id === row.e.id) feed.hovered = null
					onClicked: m => m.button === Qt.RightButton ? feed.host.dismiss(row.e) : feed.host.click(row.e)
				}
			}
		}

		// the rest, folded: a dashed count, right-aligned (kit .held)
		Rectangle {
			visible: (feed.host?.held ?? 0) > 0
			anchors.right: parent.right
			width: heldText.implicitWidth + 20
			height: 26
			color: "transparent"
			border { width: 1; color: Style.line }
			Mono {
				id: heldText
				anchors.centerIn: parent
				font.pixelSize: 11
				text: (feed.host?.held ?? 0) + " HELD"
			}
		}

		// the hovered row's ticket (kit .ticket): paper, ruled fields, a torn stub
		Rectangle {
			visible: feed.detail !== null
			width: 380
			height: visible ? ticket.implicitHeight : 0
			color: Style.paperFixed
			Row {
				id: ticket
				Column {
					width: 380 - 64
					// the top bar: the status in signal, the time
					Item {
						width: parent.width
						height: 26
						Mono {
							x: 12
							height: parent.height
							text: "● " + (feed.detail?.app || "notification")
							color: Style.sig
						}
						Mono {
							anchors.right: parent.right
							anchors.rightMargin: 12
							height: parent.height
							text: feed.detail?.time ?? ""
							color: Style.inkFixed
						}
						Rectangle {
							anchors.bottom: parent.bottom
							width: parent.width
							height: 1
							color: Style.inkFixed
						}
					}
					Text {
						width: parent.width
						leftPadding: 12
						rightPadding: 12
						topPadding: 6
						text: feed.detail?.summary ?? ""
						elide: Text.ElideRight
						textFormat: Text.PlainText
						color: Style.inkFixed
						font { family: Style.arch; variableAxes: Style.wide; weight: 900; italic: true; pixelSize: 28; capitalization: Font.AllUppercase }
					}
					// four ruled fields
					Row {
						x: 12
						topPadding: 6
						Repeater {
							model: [["APP", feed.detail?.code ?? ""], ["TIME", feed.detail?.time ?? ""],
								["COUNT", String(feed.detail?.count ?? "")], ["ID", String(feed.detail?.id ?? "")]]
							Rectangle {
								required property var modelData
								width: (316 - 24) / 4
								height: 36
								color: "transparent"
								border { width: 1; color: Style.inkFixed }
								Column {
									x: 6
									y: 3
									Mono {
										text: modelData[0]
										color: Style.inkFixed
										font.pixelSize: 8
									}
									Text {
										text: modelData[1]
										color: Style.inkFixed
										font { family: Style.arch; variableAxes: Style.cond; weight: 900; pixelSize: 16; capitalization: Font.AllUppercase }
									}
								}
							}
						}
					}
					Text {
						width: parent.width
						leftPadding: 12
						rightPadding: 12
						topPadding: 8
						bottomPadding: 10
						visible: (feed.detail?.body ?? "") !== ""
						text: feed.detail?.body ?? ""
						textFormat: Text.StyledText
						wrapMode: Text.Wrap
						maximumLineCount: 4
						elide: Text.ElideRight
						color: Style.inkFixed
						font { family: "DotGothic16"; pixelSize: 16 }
						lineHeightMode: Text.FixedHeight
						lineHeight: 20
					}
				}
				// the stub: dashed tear, two notches, a barcode from the id
				Item {
					width: 64
					height: parent.height
					Column {
						x: 0
						height: parent.height
						Repeater {
							model: Math.floor(parent.height / 6)
							Rectangle { width: 2; height: 3; color: Style.inkFixed; y: index * 6; required property int index }
						}
					}
					Row {
						anchors.centerIn: parent
						spacing: 2
						Repeater {
							model: 10
							Rectangle {
								required property int index
								width: ((feed.detail?.id ?? 0) * 7 + index * 13) % 3 + 1
								height: 44
								color: Style.inkFixed
							}
						}
					}
				}
			}
		}
	}
}
