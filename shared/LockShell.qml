// LockShell: the lock screen's behaviour, shared by every theme. It locks the session, takes the
// password (PAM's "swaylock" service, as swaylock does), prints "sway-lock: secure" once locked and
// "sway-lock: unlocked" before it quits (bin/sway-lock watches for both, and runs plain swaylock if
// either doesn't come). It draws nothing: the theme's face (a Component) is made on each screen
// with `session` (this) and `screen` set. Keys: Esc or Ctrl+U clears, Backspace takes one back
// (Ctrl+Backspace: all), Enter checks. From ~/_dot/sway/lock/shell.qml (simple's), less the ice.
// With a `veil` (the theme's Arrive) the lock comes and goes under bin/sway-lock's picture of the
// desktop: the picture leaves in the theme's own motion at the lock, and comes back at the unlock.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam

Scope {
	id: root
	required property Component face
	property int unlockDelayMs: 0       // the face's unlock motion, before the lock lets go (no picture)
	// the theme's scene change (its panel/Arrive.qml, specs/arrive.md), run over the desktop's picture
	property Component veil: null

	// 1. what the face reads
	property string buffer: ""
	// something is typed: all a face may know. Never the characters, and never how many (the
	// owner, 2026-12-14: a face must not show the password's length)
	readonly property bool typed: buffer.length > 0
	property bool busy: false           // PAM is checking
	property bool unlocking: false      // the password was right, no picture: the face's own exit plays
	property bool leaving: false        // the password was right: the desktop's picture is coming back
	property bool capsLock: false
	property string notice: ""          // PAM's own message, if it sent one
	property int fails: 0               // +1 at each wrong password
	property int taps: 0                // +1 at each key that changed the buffer

	// 2. keys
	function key(event: var): void {
		if (busy || unlocking || leaving) { event.accepted = true; return; }
		const ctrl = event.modifiers & Qt.ControlModifier;
		if (event.key === Qt.Key_CapsLock) {
			capsLock = !capsLock;
		} else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
			submit();
		} else if (event.key === Qt.Key_Escape || (ctrl && event.key === Qt.Key_U)) {
			buffer = "";
			taps += 1;
		} else if (event.key === Qt.Key_Backspace) {
			buffer = ctrl ? "" : buffer.slice(0, -1);
			taps += 1;
		} else if (event.text.length > 0 && !ctrl && !(event.modifiers & Qt.AltModifier)
				&& event.text.charCodeAt(0) >= 32) {
			const ch = event.text;
			if (ch.toLowerCase() !== ch.toUpperCase())
				capsLock = (ch === ch.toUpperCase()) !== !!(event.modifiers & Qt.ShiftModifier);
			buffer += ch;
			taps += 1;
		}
		event.accepted = true;
	}

	// 3. checking
	function submit(): void {
		if (buffer.length === 0) return;
		busy = true;
		notice = "";
		if (!pam.start()) fail();
	}
	function fail(): void {
		busy = false;
		buffer = "";
		fails += 1;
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
				// the timer lets the lock go, whatever the motion does
				if (root.veiled) {
					root.leaving = true;
					enter.stop();
					leave.start();
					unlockLater.interval = root.veilMs;
				} else {
					root.unlocking = true;
				}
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
	Timer {
		id: unlockLater
		interval: Math.max(1, root.unlockDelayMs)
		onTriggered: {
			lock.locked = false;
			console.info("sway-lock: unlocked");
			Qt.quit();
		}
	}

	// 4. the picture of the desktop (bin/sway-lock shoots each output to $SWAY_LOCK_RUN/<output>.ppm
	// just before the lock) and the veil's clock: veilT 0 is the desktop whole, 1 the lock's face
	// alone. It runs up once the session is locked, and back down once the password was right.
	// SWAY_LOCK_HOLD (tools/shots) holds it at one point, to be looked at.
	readonly property string run: Quickshell.env("SWAY_LOCK_RUN") ?? ""
	readonly property bool veiled: veil !== null && run !== ""
	readonly property real holdAt: parseFloat(Quickshell.env("SWAY_LOCK_HOLD") ?? "")
	property int veilMs: 400            // from the veil itself, once one is made
	property real veilT: veiled ? 0 : 1
	NumberAnimation { id: enter; target: root; property: "veilT"; to: 1; duration: root.veilMs }
	NumberAnimation { id: leave; target: root; property: "veilT"; to: 0; duration: root.veilMs }

	// 5. the lock, and the theme's face on each screen
	WlSessionLock {
		id: lock
		locked: true
		onSecureChanged: {
			if (!secure) return;
			console.info("sway-lock: secure");
			if (!root.veiled) return;
			if (isNaN(root.holdAt)) enter.start();
			else root.veilT = root.holdAt;
		}
		WlSessionLockSurface {
			id: surface
			color: "black"
			Loader {
				anchors.fill: parent
				focus: true
				sourceComponent: root.face
				// a binding: the surface learns its screen after the face is made
				onLoaded: { item.session = root; item.screen = Qt.binding(() => surface.screen); }
				Keys.onPressed: event => root.key(event)
			}
			// the veil, over the face, only while the picture is on its way out or back
			Loader {
				id: veilLoader
				anchors.fill: parent
				active: root.veiled && root.veilT < 1
				sourceComponent: root.veil
				// the veil's own length (it may depend on the screen's size); one whose picture is
				// gone before its end (`coverMs`) stops there
				readonly property int whole: item ? item.ms : 0
				readonly property int cover: item ? (item.coverMs ?? item.ms) : 0
				onCoverChanged: if (cover > 0) root.veilMs = cover
				onLoaded: {
					item.picture = Qt.binding(() => surface.screen ? "file://" + root.run + "/" + surface.screen.name + ".ppm" : "");
					item.t = Qt.binding(() => root.veilT * veilLoader.cover / Math.max(1, veilLoader.whole));
					if ("note" in item) item.note = Qt.binding(() => root.leaving ? "Kit in play" : "Session");
					if ("word" in item) item.word = Qt.binding(() => root.leaving ? "Open" : "Lock");
				}
			}
		}
	}
}
