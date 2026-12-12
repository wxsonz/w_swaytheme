// LockShell: the lock screen's behaviour, shared by every theme. It locks the session, takes the
// password (PAM's "swaylock" service, as swaylock does), prints "sway-lock: secure" once locked and
// "sway-lock: unlocked" before it quits (bin/sway-lock watches for both, and runs plain swaylock if
// either doesn't come). It draws nothing: the theme's face (a Component) is made on each screen
// with `session` (this) and `screen` set. Keys: Esc or Ctrl+U clears, Backspace takes one back
// (Ctrl+Backspace: all), Enter checks. From ~/_dot/sway/lock/shell.qml (simple's), less the ice.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam

Scope {
	id: root
	required property Component face
	property int unlockDelayMs: 0       // the face's unlock motion, before the lock lets go

	// 1. what the face reads
	property string buffer: ""
	readonly property int length: buffer.length   // how many characters: never the characters
	property bool busy: false           // PAM is checking
	property bool unlocking: false      // the password was right; the lock lets go after unlockDelayMs
	property bool capsLock: false
	property string notice: ""          // PAM's own message, if it sent one
	property int fails: 0               // +1 at each wrong password
	property int taps: 0                // +1 at each key that changed the buffer

	// 2. keys
	function key(event: var): void {
		if (busy || unlocking) { event.accepted = true; return; }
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
				root.unlocking = true;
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

	// 4. the lock, and the theme's face on each screen
	WlSessionLock {
		id: lock
		locked: true
		onSecureChanged: if (secure) console.info("sway-lock: secure")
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
		}
	}
}
