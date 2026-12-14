// Feed: NVH's killfeed (kit .kfeed), top right, newest on top, four at most. A notification slides
// in big (a 64 px card: the slab with its icon, or its code without one, the app, its message), eases into the 26 px killfeed row at
// 3 s, then out of the way as its code chip alone at 6 s, until it slides out at 8 s; the rows
// under it glide to their places. All smooth (the owner, 2026-12-13: not the kit's held poses).
// Hover a row: big again, and its ticket (kit .ticket) fades in under the feed. Click: go there;
// right click: dismiss. More than four: the rest fold into a held count.
import QtQuick
import Quickshell

Item {
	id: feed
	property var host: null
	readonly property string edges: "top right"
	// the window reaches the screen's right edge and keeps the 34 px gap inside it: a row leaving to the
	// right slides off the screen, instead of being cut at the window's edge (the owner: it popped out)
	readonly property int margin: 0
	readonly property int edgeGap: 34
	readonly property int marginTop: 40
	readonly property int maxVisible: 4
	readonly property int timeoutMs: 8000      // the kit: each row leaves after 8 s
	property var hovered: null
	readonly property var detail: host?.shown.find(e => e.id === hovered?.id) ?? null
	// a fixed size: the motion never resizes the window; the pointer only on the column (hitItem)
	implicitWidth: 380 + edgeGap
	implicitHeight: 4 * 64 + 3 * 3 + 29 + 240
	readonly property Item hitItem: col
	readonly property int exitMs: 300       // a going row's exit (the host keeps it shown that long)
	readonly property int ease: 420         // ms: a size change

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
		anchors.rightMargin: feed.edgeGap
		spacing: 3

		// the column (and the ticket under it) takes the rows' height; the list itself a fixed one: a list
		// that shrinks as a row leaves hides that row at once, and its exit never plays (the owner saw
		// them pop out)
		Item {
			anchors.right: parent.right
			width: 340
			height: list.contentHeight
			ListView {
				id: list
				width: 340
				height: 4 * 64 + 3 * 3
				interactive: false
				spacing: 3
				model: ScriptModel { values: feed.host?.shown ?? []; objectProp: "id" }   // by id: a change removes one row instead of resetting all
				// in from the right, out to the right, the rest gliding to their places
				add: Transition {
					NumberAnimation { property: "x"; from: 90; to: 0; duration: 520; easing.type: Easing.OutExpo }
					NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 260; easing.type: Easing.OutCubic }
				}
				displaced: Transition {
					NumberAnimation { property: "y"; duration: feed.ease; easing.type: Easing.OutCubic }
				}
				delegate: Item {
					id: row
					required property var modelData
					readonly property var e: modelData
					// going (the host's mark): the card slides out to the right and fades (exitMs)
					readonly property bool going: feed.host?.going.includes(e.id) ?? false
					property real out: 0
					NumberAnimation on out { id: outAnim; running: false; to: 1; duration: feed.exitMs; easing.type: Easing.InCubic }
					onGoingChanged: if (going) outAnim.start()
					// its stage by age: big (lands, readable), compact (the killfeed row), away (the code
					// chip only); hover brings it back to big
					readonly property int bigMs: 3000
					readonly property int compactMs: 6000
					property int stage: 0
					readonly property int shown: hover.containsMouse ? 0 : stage
					width: 340
					height: card.height
					// a new row: the paper flash, fading out as it lands
					property real flash: 0
					NumberAnimation on flash { id: flashAnim; running: false; from: 1; to: 0; duration: 450; easing.type: Easing.OutCubic }
					Timer {
						id: toCompact
						onTriggered: row.stage = Math.max(row.stage, 1)
					}
					Timer {
						id: toAway
						onTriggered: row.stage = 2
					}
					Component.onCompleted: {
						const age = Date.now() - e.at;
						if (age < 300) flashAnim.start();
						stage = age >= compactMs ? 2 : age >= bigMs ? 1 : 0;
						if (stage < 1) { toCompact.interval = bigMs - age; toCompact.start(); }
						if (stage < 2) { toAway.interval = compactMs - age; toAway.start(); }
					}

					Rectangle {
						id: card
						anchors.right: parent.right
						width: row.shown === 2 ? 44 : 340
						height: row.shown === 0 ? 64 : 26
						Behavior on width { NumberAnimation { duration: feed.ease; easing.type: Easing.OutCubic } }
						Behavior on height { NumberAnimation { duration: feed.ease; easing.type: Easing.OutCubic } }
						clip: true
						opacity: 1 - row.out
						transform: Translate { x: row.out * 140 }
						color: Qt.rgba(Style.g0.r, Style.g0.g, Style.g0.b, 0.9)
						border { width: row.shown === 2 ? 0 : 1; color: Style.line }
						// the code on paper: a big slab while big, the 44 px cell after
						Rectangle {
							id: slab
							x: 1
							y: 1
							width: row.shown === 0 ? 64 : 44
							height: parent.height - 2
							Behavior on width { NumberAnimation { duration: feed.ease; easing.type: Easing.OutCubic } }
							color: row.e.critical ? Style.sig : Style.paper
							// the app's icon when it sent one, in every stage (40 px big, 20 px in the row and the
							// chip: the owner wanted it there too); its code only for an app without one
							readonly property bool iconic: row.e.iconSrc !== ""
							Image {
								anchors.centerIn: parent
								visible: slab.iconic
								width: row.shown === 0 ? 40 : 20
								height: width
								Behavior on width { NumberAnimation { duration: feed.ease; easing.type: Easing.OutCubic } }
								sourceSize: Qt.size(80, 80)
								smooth: true
								source: row.e.iconSrc
							}
							Text {
								anchors.centerIn: parent
								visible: !slab.iconic
								text: row.e.code
								color: row.e.critical ? Style.sigText : Style.ink
								font { family: Style.arch; variableAxes: Style.cond; weight: 900; pixelSize: row.shown === 0 ? 28 : 15; capitalization: Font.AllUppercase }
							}
						}
						// big: the app on top, the message under it, the time top right
						Item {
							anchors.fill: parent
							opacity: row.shown === 0 ? 1 : 0
							visible: opacity > 0
							Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
							Column {
								x: 64 + 12
								y: 7
								width: parent.width - x - 10 - (inset.visible ? 100 : 0)
								spacing: 1
								Row {
									spacing: 7
									Cond {
										text: row.e.app || row.e.summary
										font.pixelSize: 20
									}
									Cond {
										text: row.e.count > 1 ? "×" + row.e.count : ""
										color: Style.dim
										font.pixelSize: 20
									}
								}
								Cond {
									width: parent.width
									text: row.e.app ? row.e.summary + (row.e.body ? "  ▸  " + row.e.body : "") : row.e.body
									elide: Text.ElideRight
									textFormat: Text.PlainText
									font.weight: 500
									font.pixelSize: 17
									color: Qt.rgba(Style.fg.r, Style.fg.g, Style.fg.b, 0.75)
								}
							}
							Mono {
								anchors.right: inset.visible ? inset.left : parent.right
								anchors.rightMargin: 10
								y: 9
								text: row.e.time
								color: row.e.critical ? Style.sig : Style.dim
							}
							// a picture (a screenshot, an image hint): an inset box at the card's right, as a
							// broadcast's picture-in-picture
							Rectangle {
								id: inset
								visible: row.e.imageSrc !== "" && inPic.status === Image.Ready
								anchors.right: parent.right
								anchors.rightMargin: 4
								y: 4
								width: 96
								height: 56
								color: Style.ink
								border { width: 1; color: Style.paper }
								Image {
									id: inPic
									anchors.fill: parent
									anchors.margins: 1
									fillMode: Image.PreserveAspectCrop
									asynchronous: true
									source: row.e.imageSrc
									sourceSize.width: 192
								}
							}
						}
						// compact: the killfeed row (kit .kfeed .row)
						Row {
							x: 45
							height: 26
							width: 340 - 45
							opacity: row.shown === 1 ? 1 : 0
							visible: opacity > 0
							Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
							Row {
								width: parent.width - time.width
								height: parent.height
								leftPadding: 8
								spacing: 7
								clip: true
								Cond {
									height: parent.height
									text: row.e.app || row.e.summary
								}
								Cond {
									height: parent.height
									text: "▸"
									color: Style.dim
								}
								Cond {
									height: parent.height
									text: (row.e.app ? row.e.summary : row.e.body) + (row.e.count > 1 ? "  ×" + row.e.count : "")
									font.weight: 500
									color: Qt.rgba(Style.fg.r, Style.fg.g, Style.fg.b, 0.75)
									textFormat: Text.PlainText
								}
							}
							Mono {
								id: time
								height: parent.height
								leftPadding: 8
								rightPadding: 8
								text: row.e.time
								color: row.e.critical ? Style.sig : Style.dim
							}
						}
						// the arrival's paper flash over all of it
						Rectangle {
							anchors.fill: parent
							color: Style.paper
							opacity: row.flash
							visible: opacity > 0
						}
					}
					MouseArea {
						id: hover
						anchors.fill: card
						enabled: !row.going
						hoverEnabled: true
						acceptedButtons: Qt.LeftButton | Qt.RightButton
						onEntered: feed.hovered = row.e
						onExited: if (feed.hovered?.id === row.e.id) feed.hovered = null
						onClicked: m => m.button === Qt.RightButton ? feed.host.dismiss(row.e) : feed.host.click(row.e)
					}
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
			id: ticketCard
			// fades in under the feed and settles down 8 px; while hidden it takes no room
			opacity: feed.detail !== null ? 1 : 0
			visible: opacity > 0
			Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
			transform: Translate { y: (1 - ticketCard.opacity) * -8 }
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
