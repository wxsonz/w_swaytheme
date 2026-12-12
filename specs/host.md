# The session host's faces: build spec
What a theme's `host/` draws (decisions/005): its notifications (`Feed.qml`) and a critical one
(`Alert.qml`). The behaviour is shared/HostShell.qml's; themes/nvh/host/ is the worked example.

## Every theme
- **Files:** `host/shell.qml` (`ShellRoot { settings.watchFiles: false; HostShell {} }`, the same
  in every theme), `host/qmldir` (`singleton Style 1.0 Style.qml`, `Feed 1.0 Feed.qml`, `Alert 1.0
  Alert.qml`: HostShell loads the faces from the theme's real folder), `host/Feed.qml` (it also
  sets `timeoutMs`), `host/Alert.qml` (none for simple: then `alert` is left out and a
  critical notification shows in the feed), the links `host/shared` → `../../../shared` and
  `host/Style.qml` → `../bar/Style.qml` (simple: its own file, `pragma Singleton`, `import QtQuick`,
  `import qs.shared`, `StyleBase {}`, as its panel/Style.qml).
- **A face is an Item** with `property var host: null` (HostShell sets it), and constants the host
  reads: `edges` (a string of `top`/`bottom`/`left`/`right`: the screen edges the window hangs
  on; both `left` and `right` = the screen's width), `margin` (px from those edges) and optionally
  `marginTop`; Feed also `maxVisible`. Its size: `implicitWidth`/`implicitHeight` (the window
  takes them); it fills its window.
- **What it reads:** `host.shown` (entries, newest first, at most `maxVisible`), `host.held`
  (how many more wait), `host.alerting` (the critical entry, Alert only). An entry: `{ id, app,
  code (3 letters: "claude" → CLD), summary, body (may hold markup), icon (an icon name or path),
  image (a path or URL, may be ""), critical, count (grouped: same app and summary), time
  ("hh:mm"), at (ms when it came), actions ([{ id, text }], without "default"), hasDefault }`.
- **What it calls:** left click `host.click(e)` (goes to the sender's window, runs its default
  action, dismisses), right click `host.dismiss(e)`, an action button `host.invoke(e, action.id)`.
- **Motion:** a row or card that came less than 250 ms ago (`Date.now() - e.at < 250` when its
  delegate is made) plays the style's arrival; nothing else moves. Any Timer runs only while it
  steps an arrival (or, w-98, the ▼ prompt's blink while that toast is up), never while idle.
- **Checked by:** `make check`; `tools/shots themes/<t>` prints `notification ok (<shown> <held>
  <alert> <summaries>)` and writes out/<t>/notification.png (three apps; claude's two grouped:
  ×2) and notification-alert.png (a critical "Battery low"). Kit pictures:
  out/kitref/w98-toast.png, w98-tape.png, y2k-bubble.png, y2k-alertbar.png.

## w-98 (specs/w98.md, "## Notifications")
- **Feed:** the toast plates, `edges: "top right"`, under the bar; one plate per entry, newest on
  top, gap 8, `maxVisible: 3`, `timeoutMs` 5000. Each plate is the kit's `.toast`: 360 wide, the
  plate bevel, a 24 px title row ("報 NOTIFY" left, "MAKO"-style id at right: the app's code and
  `count`), body grid (icon box 32×32 from `e.icon` via Quickshell's IconImage or a stand-in square,
  then the who-line: app in telop 700 13px .08em uppercase accent, then summary + body in
  DotGothic16 16/20), the ▼ prompt bottom right in accent, blinking (steps of 1000 ms) while the
  toast is up. Arrival: the plate appears whole (w-98 has no wipes), as 8 px steps.
- **Alert:** the alert tape (`.tape`), `edges: "bottom left right"`, margin 0, 24 px: alert
  fill, lo text, telop 700 16px .12em uppercase; the word box (`.w`, lo fill, alert text) with
  the app code, then the summary, then the chevron fill to the end (45° stripes of lo, 8 px).

## Neo-Y2K (specs/y2k.md, "## notifications")
- **Feed:** mail bubbles (`.bubble`), `edges: "top right"`, margin 18, `marginTop` 46, newest on
  top, gap 18, `maxVisible: 3`, `timeoutMs` 5000. Each: 350 wide, padding 12 14, radius 18, paper
  fill, ink text, 2 px chrome-3 border, the drop; the tail up at top right (right 44); head:
  envelope disc (28 px pink jelly, 1 px white border, a mail glyph), "メール受信" 800 15px, small
  caption "MAIL" Zen Dots 9px, sender (app) at the right 800 11px chrome-4; body 500 14px/1.6:
  summary then body. The newest bubble wears the "NEW!" sticker (yellow pill, sun text, rotated
  -12°, top -14 left -16). Arrival: the jelly pop (scale .84, 1.1, .96, 1; 45 ms each).
- **Alert:** the alert pill (`.alertbar`), `edges: "bottom"` (centred), margin 18: red jelly
  pill, 2 px white border, the drop, white 800 13px; the "!" disc (26 px white, sun glyph); the
  summary in an LCD box (320 wide, 22 tall, DotGothic16) that marquees one dot per 100 ms while
  the alert is up (the only loop allowed: it lasts as long as the alert).

## simple (from its mako config, themes/simple/mako/config, and huewire's mako colours)
- **Feed:** `edges: "top"` (centred), `margin` 16, gap 8, `maxVisible: 4`, `timeoutMs` 5000, no
  Alert (a critical one stays in the feed, red border, never times out: the host does that).
- **A popup:** 380 wide, at most 160 tall, padding 14 16, border 2, radius 10; fill `Style.bg` at
  95 % (mako: bg + f2), text `Style.text`, border `Hue.kmut` at 60 %; low urgency: border at 40 %,
  text `Hue.ksub`; critical: border `Style.red`, fill `Style.bg` mixed 12 % toward red.
- **Inside:** the icon at the left (48 max, radius 8, from `e.icon`/`e.image` with Quickshell's
  IconImage, theme breeze-dark; none: no icon column), then three lines: the app (small, 60 %
  alpha; grouped: "app · N"), the summary bold, the body (markup on), font `Style.font` 11 pt.
- **Motion:** none (simple has none).
