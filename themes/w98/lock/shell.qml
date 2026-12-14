// w-98's lock: the shared LockShell (PAM, the session lock) showing this folder's Face.
// unlockDelayMs: the face's exit, six steps of 40 ms (the fold; Style.foldMs).
import QtQuick
import Quickshell
import qs.shared

ShellRoot {
	settings.watchFiles: false
	LockShell {
		unlockDelayMs: 240
		face: Component {
			Face {}
		}
		veil: Component {
			Arrive {}
		}
	}
}
