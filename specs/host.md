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

## NVH (the worked example, themes/nvh/host/)
- The killfeed with the owner's stages (2026-12-13): big (a 64 px card: the code slab 64 wide at
  28 px, the app 20 px and its message 17 px on two lines), the kit's 26 px row from 3 s, the code
  chip alone from 6 s, gone at 8 s; each change in the four held poses; hover: big again.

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

## The launcher (every theme)
Its form, size and place per theme are in specs/launcher.md since 2026-12-14 (each theme its own
form, sized from the screen); where the sizes and places below differ, that file wins.
- **File:** `host/Launcher.qml`, listed in `host/qmldir` (`Launcher 1.0 Launcher.qml`). HostShell
  loads it from the theme's real folder; themes/nvh/host/Launcher.qml is the worked example.
- **The face** is an Item with `property var host: null`, `edges`, `margin`, `marginTop` (where
  it hangs on the focused screen; none of left/right: centred), and its implicit size. HostShell
  takes the keys (typing, ↑↓/Tab, Enter, 1–9, Backspace, Esc) and closes on a click outside.
- **Reads:** `host.query` (what was typed), `host.hits` (nine at most, best first: `{ name, kind
  (one word: terminal, audio, system, utility, ...), icon (an icon name), entry }`), `host.sel`
  (the pick's index), `host.total` (all apps), `host.opens` (+1 at each open: the opening motion).
- **Calls:** hover `host.select(i)`, click `host.run(i)`.
- **Checked by:** `tools/shots themes/<t>` prints `launcher host (<open> <hits> <total> <pick>)`
  and writes out/<t>/launcher.png (open, nothing typed) and launcher-query.png ("te" typed). Kit
  pictures: out/kitref/w98-launch.png, out/kitref/y2k-launch.png.

### w-98 (kit "Launch 起", the w-98 section after "Terminal 端")
- `edges: "top left"`, `margin` 8, `marginTop` `Style.barHeight + Style.popGap`.
- The plate, 432 wide: the title row (起 in accent, "LAUNCH" telop, "APPS <total>" right, mono
  dim); the prompt row, 32 px, DotGothic16 16px: "A:\>" in accent, the query, a block cursor
  (8×16, ink, blinking in 1 s steps while open: a stepped Timer running only while the launcher
  is open), "<n> FILES" right (mono 12 dim), a 1 px lo rule with plate2 under it; the rows as the
  menu's (24 px, number 1–9 mono 12 dim, name DotGothic16, kind uppercase mono 12 dim at the
  right; the pick in reverse video, accent, with ▶ at x 8); a miss: "FILE NOT FOUND" in caution;
  the footer (24 px, mono 12 dim): "↑↓ PICK  ⏎ RUN  1–9 QUICK  ESC CLOSE" with the keys in ink.
  No motion: the plate appears whole.

### Neo-Y2K (specs/y2k.md, "## launcher")
- `edges: "top right"`, `margin` 18, `marginTop` 46 (kit: right 4 %, top 9 %).
- The window (the y2k window look, as the theme panel's: bezel, title bar "検索 LAUNCH" with the
  three jelly dots), about 360 wide; the input (32 px, radius 6, the LCD fill and ink, DotGothic16
  16px, a sparkle in front, the caret 8×16 blinking in steps while open, the count "<n> 件" at
  the right); the rows (the y2k menu's rows: the app's icon 12–16 px, the name 800 14px, the
  kind in Zen Dots 8px uppercase, the number at the right in DotGothic16 12px; the pick in the sky
  jelly, white text); the footer: key chips "⏎ 起動", "Esc 閉じる", "1-9 · * 0 #". Opening: the
  jelly pop (as the theme panel opens).

### simple (from its menus, themes/simple/bar/Menu.qml, as its theme panel)
- `edges: "top"` (centred), `margin` 0, `marginTop` 40.
- One of simple's menus, 380 wide: the box (fill Style.panel, 1 px Style.line), the query row
  (26 px, "› " then the query in Style.text, a 1 px caret), the separator, the rows (26 px,
  padding 0 12, the icon 16 px then the name, the kind at the right in Style.dim; the pick:
  Style.hover fill and the 2 px accent bar), a miss: "no match" italic dim. No motion.

## Motion (the owner, 2026-12-13: "much more fancy"; over the kit's motion where they differ)
- Every face keeps its rows in a ListView over a ScriptModel (rows stay put while the list
  changes, compared by `id`), so rows animate in and into their new places; the windows keep a
  fixed size and name the part that takes the pointer (`hitItem`). The exit: a row that goes is
  marked in the host's `going` and stays shown for the face's `exitMs`, while the row plays its own
  exit on that mark; then the host takes it out (no remove transition, no linger: a list that
  shrank or a window that unmapped first made them pop out). A list has a fixed height, never
  `contentHeight`. Motion runs only while something changes (or, a breathing pick, only
  while the launcher is open).
- **NVH: smooth and eased, all of it** ("all of nvh need smooth with ease motion"): slides and
  wipes on OutExpo/OutCubic eases, a paper flash fading out on arrival, the killfeed's big → row
  → chip stages eased, a pick that glides; the bar, theme panel and lock too: `Style.held()` is a
  smooth out-back through the kit's poses (.55, .9, 1.04, 1) over `Style.ease` (320 ms), the
  strip folds eased, the shakes are damped eases, the REC/urgent blink a soft pulse.
- **Neo-Y2K: after Nintendo's menus** ("borrow Nintendo ... a lot of animation just popping in
  without care for the context"; stepped, choppy frames are fine here, keitai-like): things come
  from where they belong (the bar's window strip: its cells pop in one by one left to right in the
  jelly's stepped frames, and drop out right to left) (a bubble out of its tail,
  the launcher out of its corner, the alert up from the screen's foot) on springy overshoots, the
  NEW! sticker slaps on after the bubble lands, rows cascade in, the pick is one jelly that glides
  on a spring and breathes while open, the count bumps.
- **w-98: stepped, as the machine moved**: plates draw downward in 8 px steps, then the message
  types out character by character with the ▼ after; the launcher unrolls a 24 px row at a time,
  the reverse-video pick travels row by row; the tape runs in and out in 8 px steps and its
  chevrons crawl while it is up.
- **simple: quiet**: cards ease into place and fade, the launcher drops in 6 px, the pick glides.
