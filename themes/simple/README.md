# simple

Today's look, as it ran on 2026-12-12: the bar, lock screen, notifications, launcher and window look that the sway session already had.

## Source

Copied from ~/_dot/sway and ~/.config on 2026-12-12 (decisions/001). Nothing here is live yet. `tools/drift` shows what changed in the live files since.

## Look

- Bar: 24 px high (`implicitHeight`), on the top edge of each screen. Text is JetBrainsMonoNL Nerd Font, medium weight, size 10.
- Bar contents: left, the grid position map, window counts and a task button per window on this desktop; middle, the clock; right, the recording button, volume, battery and the tray.
- Lock screen: black ice over the screen, drawn by the `.frag` shaders in `lock/`. The password is checked by PAM.
- Notifications (mako): top-centre, 380 px wide, 10 px corner radius, 2 px border, JetBrainsMono Nerd Font 11.
- Launcher (fuzzel): JetBrainsMono Nerd Font 23, 40 characters wide, 10 px corner radius, 2 px border.
- Windows: no borders, title bar padding 1, and the KDE cursor (Breeze, size 48).

## Colours

Colours are huewire's (decisions/002). At the copy, huewire's theme was "Spacegray Bright" with accent green (`#a0b56c`). The bar reads bg, text, accent and accent text from ~/.config/sway/huewire.conf (`Theme.qml`).

## Files

| Theme file | Copied from |
|---|---|
| `bar/` (9 QML files) | ~/_dot/sway/bar/ |
| `lock/` (`shell.qml`, 4 `.frag` files) | ~/_dot/sway/lock/ |
| `mako/config` | ~/.config/mako/config |
| `fuzzel/fuzzel.ini` | ~/.config/fuzzel/fuzzel.ini |
| `sway/look.conf` | the look lines of ~/_dot/sway/config (cut out, not copied whole) |

## Paths

The copies still name ~/_dot/sway and ~/.config paths in comments and code. They are fixed at the cutover (phase 2), not now.
