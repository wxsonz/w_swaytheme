// Neo-Y2K's theme panel: the shared PanelShell (themes, keys, switching) showing this folder's
// Panel, the 着せかえ window (kit section 12; decisions/004), and Arrive after a switch to this theme.
import QtQuick
import Quickshell
import qs.shared

ShellRoot {
	settings.watchFiles: false
	PanelShell {
		columns: 2
		face: Component {
			Panel {}
		}
		arrive: Component {
			Arrive {}
		}
	}
}
