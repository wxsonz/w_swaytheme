// NVH × Sportsbrut's theme panel: the shared PanelShell (themes, keys, switching) showing this
// folder's Panel, and Arrive after a switch to this theme. Opened by `swaytheme panel` (decisions/004).
import QtQuick
import Quickshell
import qs.shared

ShellRoot {
	settings.watchFiles: false
	PanelShell {
		columns: 1
		face: Component {
			Panel {}
		}
		arrive: Component {
			Arrive {}
		}
	}
}
