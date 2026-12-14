// Neo-Y2K's lock: the shared LockShell (PAM, the session lock) showing this folder's Face.
// unlockDelayMs: the face's exit: the stage drops in three frames of 40 ms, the unlock disc pops in four of 45 ms.
import QtQuick
import Quickshell
import qs.shared

ShellRoot {
	settings.watchFiles: false
	LockShell {
		unlockDelayMs: 180
		face: Component {
			Face {}
		}
		veil: Component {
			Arrive {}
		}
	}
}
