//@ pragma IconTheme breeze-dark
// NVH × Sportsbrut's session host (decisions/005): the shared HostShell, which loads this theme's faces
// (Feed.qml, Alert.qml) from its real folder. Started once by sway; a theme switch swaps the faces.
import QtQuick
import Quickshell
import qs.shared

ShellRoot {
	settings.watchFiles: false
	HostShell {}
}
