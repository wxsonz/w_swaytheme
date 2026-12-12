# y2k

Neo-Y2K: a 2001 keitai and MiniDisc deck drawn on a PC-98, with chrome bezels, jelly pills, a dot-matrix LCD and sparkles, Japanese first with English captions.

## Source

The theme kit's Neo-Y2K section: `~/_dot/rice/theme-kit.html` (CSS l.152-572, page l.1158-1636), built to `specs/y2k.md`. Colours are huewire's (decisions/002); the kit's derived colours are the spec's formulas.

## Look

- Bar: 24 px tall, chrome gradient with a 1 px bottom edge; pills 18 px tall with a jelly pink focus; a LCD readout (DotGothic) for the clock, desk map and labels; antenna bars for signal and volume; a 16 px tray.
- Popups: menu and calendar windows, audio, OSD and MD deck as bezel windows on paper faces; the mail bubble and the alert banner.
- Lock: the standby screen, a sky gradient with a 128 px DotGothic clock, a date pill, notification rows and a bottom bar with the unlock disc. The kit has no password field.
- Notifications: the mail bubble top right (350 px, 18 px radius, 2 px edge); critical alerts as a pill bottom centre.
- Launcher: a window top right, 3 rows of 28 px, pill-like selection radius 14; one font (Rounded Mplus 1c, the kit's M PLUS Rounded 1c).
- Window look: a 1 px edge with a left-aligned title bar, in Rounded Mplus 1c ExtraBold.

## Colours

Read from huewire through `shared/Hue.qml` (the sway, mako and fuzzel include lines). The kit's derived colours are computed from them: `--desk`, `--chrome-1..4`, `--paper`, `--ink`, `--lcd`, `--lcd-ink`, `--lcd-ghost`, `--pink`, `--sky`, `--lime`, `--yellow`, `--sun`, `--sat`. Gradients: `--gl-chrome`, the jelly set `--gl-pink`, `--gl-sky`, `--gl-red`, `--gl-lime`, `--gl-yellow`, `--bezel`, `--holo`, `--sky-grad`. The only shadow is `--drop` (3px 3px 0, black at 38%).

## Files

| Theme file | Part | Read by |
|---|---|---|
| `README.md` | about | people |
| `bar/` | bar (Quickshell, copied from simple for now) | Quickshell |
| `lock/` | lock (standby screen) | Quickshell |
| `mako/config` | notifications | mako |
| `fuzzel/fuzzel.ini` | launcher | fuzzel |
| `sway/look.conf` | window look | sway |

## What mako, fuzzel and sway can't do of the kit

- Mako: no shadow (`--drop`), no gradient fills, no bubble tail, no sticker, no marquee, no line height (1.6), and one font per popup text, so each role is a Pango span.
- Mako: the alert pill is a fixed width (mako sizes popups, not their content), and the envelope disc is the app icon, not the kit's pink disc.
- Fuzzel: one font for the whole window (no DotGothic input, no 8px captions), no gradient selection, no keypad, no key hints, no 12px pictograms, no caret blink, and no `件` unit after the count.
- Fuzzel: its sizes are in pixels and characters, so the 40% width and 9%/4% placement are approximations of the kit's 1280x720 screen.
- Sway: no rounded corners, no bezel gradient, no drop shadow, and no per-window focus mark beyond sway's own borders.
- None of the three can animate: the marquee, sparkle, blink and loader are QML or nothing.
