// NVH × Sportsbrut's lock: the shared LockShell (PAM, the session lock) showing this folder's Face.
// unlockDelayMs: the face's exit, four holds of 50 ms.
import QtQuick
import Quickshell
import qs.shared

ShellRoot {
	settings.watchFiles: false
	LockShell {
		unlockDelayMs: 200
		face: Component {
			Face {}
		}
		veil: Component {
			Arrive {}
		}
	}
}
