// sway-lock's lock screen: black ice over the screen, run by bin/sway-lock as
//   qs -p ~/_dot/sway/lock/shell.qml
// with SWAY_LOCK_RUN (the screenshots, <output>.ppm), SWAY_LOCK_SHADERS (the baked .qsb files)
// and SWAY_LOCK_ACCENT / SWAY_LOCK_BG (huewire's theme; icy blue without them).
// The password goes to PAM's "swaylock" service, as swaylock's does. Nothing is drawn for it:
// the ice shows it (see ice.frag). Esc or Ctrl+U clears, Backspace takes one back, Enter checks.
// Prints "sway-lock: secure" once the session is locked and "sway-lock: unlocked" just before it
// quits; bin/sway-lock watches for both and runs plain swaylock if either doesn't come.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam

ShellRoot {
	id: root
	settings.watchFiles: false

	readonly property string run: Quickshell.env("SWAY_LOCK_RUN") || ""
	readonly property string shaders: Quickshell.env("SWAY_LOCK_SHADERS") || ""
	readonly property real seed: Math.random() * 100

	// the theme: the ice is cast in the accent, its highlights are the accent paled half to white
	readonly property color tint: Quickshell.env("SWAY_LOCK_ACCENT") || "#8fb0d8"
	readonly property color deep: Quickshell.env("SWAY_LOCK_BG") || "#0f1a26"
	readonly property color frost: Qt.tint(tint, "#80ffffff")

	// --- the clock. One property drives every animation, so the frame rate is set here, not by
	// the 240 Hz panel: 60 fps for a moment after anything happens, 20 while the mist drifts,
	// and none at all once nothing has happened for 30 s (a key or the mouse wakes it). On the
	// RTX 4060 the drifting mist costs about 2-3 W over plain swaylock; the still picture, nothing.
	property real time: 0
	property real lastStir: 0
	readonly property bool lively: time - lastStir < 3 || busy || unlocking
	readonly property bool idle: time - lastStir > 30 && !lively
	property double wall: Date.now()

	Timer {
		interval: root.lively ? 16 : 50
		repeat: true
		running: !root.idle
		onTriggered: {
			const now = Date.now();
			root.time += Math.min(now - root.wall, 100) / 1000;
			root.wall = now;
		}
	}

	function stir() {
		if (idle) wall = Date.now();
		lastStir = time;
	}

	// --- what the ice shows
	// the freeze starts once sway has the lock and the ice's shader is ready, so it's seen whole
	property real frozeAt: -1
	property bool shaderReady: false
	function startFreeze(force) {
		if (frozeAt < 0 && lock.secure && (shaderReady || force)) {
			frozeAt = time + 0.05;
			stir();
		}
	}
	readonly property real freeze: frozeAt < 0 ? 0 : ease((time - frozeAt) / 0.9)
	property real meltAt: -1
	readonly property real melt: meltAt < 0 ? 0 : ease((time - meltAt) / 0.5)
	property real failAt: -100
	readonly property real crack: Math.max(0, 1 - (time - failAt) / 1.6)
	property real tapAt: -100
	property point tapPos: Qt.point(0, 0)
	property real breathShown: 0
	readonly property real breath: 1 - Math.exp(-buffer.length / 2.5)   // saturates: no count
	Behavior on breathShown { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
	onBreathChanged: breathShown = breath

	function ease(x) {
		const c = Math.max(0, Math.min(1, x));
		return 1 - Math.pow(1 - c, 3);
	}

	// --- the password
	property string buffer: ""
	property bool busy: false
	property bool unlocking: false
	property bool capsLock: false
	property string notice: ""

	function key(event) {
		stir();
		if (busy || unlocking) { event.accepted = true; return; }
		const ctrl = event.modifiers & Qt.ControlModifier;
		if (event.key === Qt.Key_CapsLock) {
			capsLock = !capsLock;
		} else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
			submit();
		} else if (event.key === Qt.Key_Escape || (ctrl && event.key === Qt.Key_U)) {
			buffer = "";
		} else if (event.key === Qt.Key_Backspace) {
			buffer = ctrl ? "" : buffer.slice(0, -1);
			tap();
		} else if (event.text.length > 0 && !ctrl && !(event.modifiers & Qt.AltModifier)
				&& event.text.charCodeAt(0) >= 32) {
			// Caps Lock's state, as far as a letter shows it
			const ch = event.text;
			if (ch.toLowerCase() !== ch.toUpperCase())
				capsLock = (ch === ch.toUpperCase()) !== !!(event.modifiers & Qt.ShiftModifier);
			buffer += ch;
			tap();
		}
		event.accepted = true;
	}

	function tap() {
		tapAt = time;
		const a = Math.random() * Math.PI * 2, r = Math.random() * 0.05;
		tapPos = Qt.point(Math.cos(a) * r, Math.sin(a) * r);
	}

	function submit() {
		if (buffer.length === 0) return;
		busy = true;
		notice = "";
		if (!pam.start()) fail();
	}

	function fail() {
		busy = false;
		buffer = "";
		failAt = time;
	}

	PamContext {
		id: pam
		configDirectory: "/etc/pam.d"
		config: "swaylock"
		onPamMessage: {
			if (this.responseRequired) this.respond(root.buffer);
			else if (this.messageIsError) root.notice = this.message;
		}
		onCompleted: result => {
			if (result === PamResult.Success) {
				root.buffer = "";
				root.busy = false;
				root.unlocking = true;
				root.meltAt = root.time;
				unlockLater.start();
			} else {
				root.fail();
			}
		}
		onError: error => {
			root.notice = PamError.toString(error);
			root.fail();
		}
	}

	// never leave the screen shown clear under the lock, ready shader or not
	Timer {
		id: freezeAnyway
		interval: 1500
		onTriggered: root.startFreeze(true)
	}

	Timer {
		id: unlockLater
		interval: 520
		onTriggered: {
			lock.locked = false;
			console.info("sway-lock: unlocked");
			Qt.quit();
		}
	}

	WlSessionLock {
		id: lock
		locked: true
		onSecureChanged: if (secure) {
			console.info("sway-lock: secure");
			root.startFreeze(false);
			freezeAnyway.start();
		}

		WlSessionLockSurface {
			id: surface
			color: "black"

			Item {
				id: view
				anchors.fill: parent
				focus: true
				Keys.onPressed: event => root.key(event)

				readonly property string shotUrl: root.run && surface.screen
					? "file://" + root.run + "/" + surface.screen.name + ".ppm" : ""

				Image {
					id: shot
					anchors.fill: parent
					visible: false
					source: view.shotUrl
					cache: false
				}
				Image {
					id: shotLow
					anchors.fill: parent
					visible: false
					source: view.shotUrl
					sourceSize.width: 160
					cache: false
				}

				// drawn once: the still ice (cracks, waves), the screen seen through it, mist noise
				ShaderEffect {
					id: still
					anchors.fill: parent
					visible: false
					layer.enabled: true
					property vector2d res: Qt.vector2d(width, height)
					property real seed: root.seed
					fragmentShader: "file://" + root.shaders + "/ice-static.frag.qsb"
				}
				ShaderEffect {
					id: base
					anchors.fill: parent
					visible: false
					layer.enabled: true
					property vector2d res: Qt.vector2d(width, height)
					property real seed: root.seed
					property vector2d lowSize: Qt.vector2d(shotLow.implicitWidth, shotLow.implicitHeight)
					property var shotLow: shotLow
					property color tint: root.tint
					property color deep: root.deep
					property var still: still
					fragmentShader: "file://" + root.shaders + "/ice-base.frag.qsb"
				}
				ShaderEffect {
					id: mist
					width: 512
					height: 512
					visible: false
					layer.enabled: true
					layer.wrapMode: ShaderEffectSource.Repeat
					property real seed: root.seed
					fragmentShader: "file://" + root.shaders + "/ice-mist.frag.qsb"
				}

				// every frame
				ShaderEffect {
					anchors.fill: parent
					property vector2d res: Qt.vector2d(width, height)
					property real time: root.time
					property real freeze: root.freeze
					property real melt: root.melt
					property real breath: root.breathShown
					property real busy: root.busy ? 1 : 0
					property real tapAge: root.time - root.tapAt
					property vector2d tapPos: Qt.vector2d(root.tapPos.x, root.tapPos.y)
					property real crack: root.crack
					property real seed: root.seed
					property color frost: root.frost
					property color deep: root.deep
					property var shot: shot
					property var base: base
					property var still: still
					property var mist: mist
					fragmentShader: "file://" + root.shaders + "/ice.frag.qsb"
					onStatusChanged: if (status === ShaderEffect.Compiled) {
						root.shaderReady = true;
						root.startFreeze(false);
					}
				}

				// the only words: Caps Lock, and what PAM says when it refuses (a locked-out account)
				Text {
					anchors.horizontalCenter: parent.horizontalCenter
					anchors.bottom: parent.bottom
					anchors.bottomMargin: parent.height * 0.12
					text: [root.capsLock ? "caps lock" : "", root.notice].filter(s => s).join("  ·  ")
					color: root.frost
					opacity: root.melt > 0 ? 0 : 0.55
					font.family: "JetBrainsMonoNL"
					font.pixelSize: 15
					font.letterSpacing: 2
				}

				MouseArea {
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.BlankCursor
					onPositionChanged: root.stir()
					onPressed: root.stir()
				}
			}
		}
	}
}
