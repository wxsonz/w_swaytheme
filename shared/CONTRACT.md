# CONTRACT: shared/

## Job
The parts every theme shares: the bar's data and behaviour, the popups, the lock's behaviour, the
theme panel's behaviour (decisions/004).
How they look is each theme's `Style` (decisions/003).

## How a theme uses it
A theme links this folder into its bar and lock as `shared` (relative links, made once):

| Path in the theme | Is |
|---|---|
| `bar/shared` | link `../../../shared` (Quickshell then knows it as `qs.shared`) |
| `bar/shell.qml` | `import Quickshell` + `import qs.shared` + `ShellRoot { Bars {} }` |
| `bar/Style.qml` | `pragma Singleton`, `import QtQuick`, `import qs.shared`, `StyleBase { <tokens> }` |
| `bar/Bar.qml` | the theme's bar (below) |
| `lock/shared` | link `../../../shared` |
| `lock/Style.qml` | link `../bar/Style.qml` (one Style per theme) |
| `lock/Arrive.qml` | link `../panel/Arrive.qml` (the theme's one scene change, also the lock's veil) |
| `lock/shell.qml` | `import QtQuick` + `import Quickshell` + `import qs.shared` + `ShellRoot { settings.watchFiles: false; LockShell { unlockDelayMs: N; face: Component { Face {} }; veil: Component { Arrive {} } } }` (one property per line) |
| `lock/Face.qml` | the theme's lock face (below) |
| `panel/shared` | link `../../../shared` |
| `panel/Style.qml` | link `../bar/Style.qml`; a theme without `bar/Style.qml` (simple) has its own: `pragma Singleton`, `import QtQuick`, `import qs.shared`, `StyleBase {}` |
| `panel/shell.qml` | `import QtQuick` + `import Quickshell` + `import qs.shared` + `ShellRoot { settings.watchFiles: false; PanelShell { columns: N; face: Component { Panel {} } } }` (one property per line) |
| `panel/Panel.qml` | the theme's panel face (below) |
| `panel/Arrive.qml` | the theme's arrival after a switch (specs/arrive.md); optional, named in `panel/shell.qml` as `arrive: Component { Arrive {} }` |
| `host/shared`, `host/Style.qml` | as `panel/`'s |
| `host/shell.qml` | `ShellRoot { settings.watchFiles: false; HostShell {} }` (the same in every theme) |
| `host/Feed.qml`, `host/Alert.qml` | the theme's notification faces (specs/host.md); no Alert: a critical one shows in the feed |
| `host/Launcher.qml` | the theme's app launcher face (specs/host.md, "The launcher") |
| `host/qmldir` | `singleton Style 1.0 Style.qml`, then `Feed 1.0 Feed.qml` (and `Alert`): the faces load from the real folder, where Quickshell doesn't register the singleton |

Files in `shared/` reach the theme's `Style` and `Bar` through `import qs`; the theme reaches
these through `import qs.shared`. Never name a type `Palette` (QtQuick has one).

## Publishes
Singletons:
- `Hue`: huewire's colours from `$XDG_CACHE_HOME/huewire/scheme.json` (else `~/.cache/...`), live:
  `bg fg cursor selBg selFg surface0 surface1 surface2 overlay subtle muted red green yellow blue
  magenta cyan orange accent accentText isDark name`, `ansi` (16), and the kit's names `kbg ksurf
  ksurf2 kfg ksub kmut k0`…`k15`. Maths: `mix(a, b, t)` (CSS `color-mix(in oklab, A, B p%)` =
  `mix(A, B, p/100)`), `lch(c)` → `{l, c, h}`, `fromLch(l, c, h, alpha)` (clipped per channel,
  as Chromium paints the kit), `alpha(c, a)`.
- `Sway`: `tasks(name)`, `counts` `{desks, scratch, outputs}`, `run(argv)`, `bin`. A task is
  `{id, title, app, focused, urgent, min, floating, fullscreen}`.
- `Recorder`: `state` (idle | rec | enc), `seconds`, `tier`, `tierShort`, `tiers`, `toggle()`,
  `setTier(id)`; IPC target `rec` (`changed`, `toggle`).
- `Programs`: `of(program)` → `{glyph, colour}`, `fallback`.
- `Battery`: `percent`, `status`, `charging`, `present`, `minutesLeft` (-1 unless discharging),
  `left` ("3:25" while discharging, else "") (read once a minute).
- `Stats`: the machine's readings for the bar's stats item. The power profile, told by
  power-profiles-daemon: `profile` (0 power-saver, 1 balanced, 2 performance), `code` (`eco`, `bal`,
  `perf`; `codes`, `names`), `setProfile(i)`, `next()`. From `stats-read`, each -1 where the
  machine has none: `onAc`, `temp` (°C, the CPU), `watts` (the whole machine: on battery only),
  `pkgWatts` (the CPU package), `load` (0..1 since the reading before), `ghz`, `capGhz`, `memUsed`,
  `memTotal` (GiB), `gpu` (% busy), `gpuTemp`, `ssd` (°C), `health` (% of the new battery),
  `cycles`, `fans` (`[{l, v}]`: label, rpm). Read once a minute with the clock, at a profile change
  and a plug, and every second while a StatsPanel is open (`watchers`); `$SWAYTHEME_STATS` names a
  file with one line to show instead (tools/shots: tests/fixtures/stats.json, which may add
  `profile` and `load`).
- `Volume`: `sink`, `ready`, `muted`, `value` (0..1), `set(v)`, `step(up)`, `toggleMute()`; the
  devices: `nodes` (audio, Easy Effects' own left out), `sinks`, `choose(n)` (the default output),
  `short(n)` (a device's name, shortened); the mic: `source`, `sources`, `chooseSource(n)`; any node:
  `level(n)`, `isMuted(n)`, `setLevel(n, v)`, `muteNode(n)`; the apps playing, one per app: `apps`
  (`[{name, icon, media, nodes}]`), `setApp(a, v)`, `muteApp(a)` (all its streams).
- `Brightness`: the backlight: `present` (false without one: the bar hides its item), `percent`
  (0..100), `dir` (the knob shown: `$SWAYTHEME_BACKLIGHT`, else the one brightnessctl picks unnamed,
  so the one sway's keys move), `knobs` (every backlight's name: a laptop with two graphics chips has
  two and only one moves the panel), `set(p)` (1..100, through brightnessctl, to every knob),
  `step(up)` (to the next 5 % mark), `toggle()` (100 %, or 70 % when at 100: sway-brightness's two
  levels). Read again when the kernel says the file changed (keys, scripts).
- `Gfx`: the laptop's graphics setup (~/.local/bin/gfx's: igpu, hybrid, dgpu): `present` (false
  without the ASUS firmware's MUX: the bar shows no mode and the power menu no setups), `now`
  (from the MUX and the RTX 4060's power, read once: they change only with a reboot), `next` (the next
  boot's, from /etc/supergfxd.conf, followed as gfx rewrites it), `pending` (`next` differs), `code`
  and `nextCode` (igp, hyb, dgp), `modes` (`[{id, code, about}]`), `set(id)` (a Ghostty window running
  `gfx <id>`, which asks for sudo and offers the reboot). `$SWAYTHEME_GFX` names a fixture folder
  (tools/shots: igpu now, dgpu next).

Components:
- `Bars`: one Desk, Bar, Menu, Calendar, AudioPanel and StatsPanel per screen; IPC `menu-<output>`
  (`open`, `task`, `power`, `close`).
- `Desk` (per screen; the Bar gets it as `desk`): `deskName deskNum inGrid hidden shownName`,
  `reveal` (0..1: the strip folds to 0 on a desktop switch and unfolds to 1; mid-fold back to the
  shown desktop it turns around), `folding` (reveal is on its way to 0), `tasks` (Sway's),
  `groups` (`[{app, tasks}]`), `focusId`, `fromId` (the window the focus came from on this
  desktop, -1: none), `chip` (0..1, from 0 each time the focus moves), `appIcon(app)` (an icon
  path or ""), `appCode(app)` (three capitals: "GHO" for ghostty), `desks`
  (`{"1": n, ...}`), `scratch`, `elsewhere`, `termTitle(t)` → `{glyph, colour, label}` or null,
  `overview()`, `activate(t)`, `cycle(group)`, `barMenu()`, `recMenu()`, `taskMenu(t)`, and the groups'
  own: `volumeMenu()`, `brightnessMenu()`, `powerMenu(openStats)`, `clockMenu(openCalendar)`,
  `groupMenu(group)` → `{title, items, pick, here}`.
- `Menu` (`menu`): `open(x, title, items, pick, here)`, `openTray(x, title, qsMenu)`, `close()`.
- `Calendar` (`calendar`): `toggle()`; IPC `calendar-<output>` `toggle`.
- `AudioPanel` (`audio`): `toggle(x)` (x < 0: at the right edge), `close()`; IPC `audio-<output>`
  `toggle`. It holds the layer (a click outside, Esc) and tracks every node while open; its face is the
  theme's `bar/Sound.qml`: an Item with `required property var panel`, sized by its `implicitWidth`
  and `implicitHeight`, drawing everything (frame included) from `Volume`, `Brightness` and
  `Slide` (specs/sound-panel.md).
- `Slide`: lay it over a theme's track to make it a slider: `value` (0..1, for the wheel), `set`
  (function(v)); a press or drag sets x / width, the wheel steps 5 %.
- `StatsPanel` (`stats`): `toggle(x)` (x < 0: at the right edge); IPC `stats-<output>` `toggle`.
  Every reading of `Stats`, live, and three buttons for the power profile (keys 1 2 3, ← →).
- `Hit`: what a click and the wheel do on one thing of the bar. The theme draws; it lays
  `Hit { owner: bar; does: "<thing>" }` over the thing (it fills its parent: never put it straight in
  a Row or Column), with `task`, `group` or `item` where the table says. `hovered` is for a hover
  look. Any right click not in the table opens `desk.barMenu()`.

  | does | needs | left | middle | right | wheel |
  |---|---|---|---|---|---|
  | `bar` (the bare bar, laid first) | - | - | - | bar menu | - |
  | `map` (grid map, desk name) | - | `desk.overview()` | - | bar menu | - |
  | `group` (an app's icon or code) | `group` | `desk.cycle(group)` | - | `desk.groupMenu(group)` | - |
  | `task` | `task` | `desk.activate(task)` | - | `desk.taskMenu(task)` | - |
  | `clock` | - | `calendar.toggle()` | - | `desk.clockMenu(…)` | - |
  | `rec` | - | `Recorder.toggle()` | - | `desk.recMenu()` | - |
  | `volume` | - | `audio.toggle(x)` | `Volume.toggleMute()` | `desk.volumeMenu()` | `Volume.step` |
  | `brightness` | - | `audio.toggle(x)` | `Brightness.toggle()` | `desk.brightnessMenu()` | `Brightness.step` |
  | `power` (profile, battery, graphics) | - | `stats.toggle(x)` | `Stats.next()` (the next profile) | `desk.powerMenu(…)` | - |
  | `tray` | `item` | `activate()` (its menu if menu-only) | `secondaryActivate()` | its menu | `scroll` |
  | `themes` (the themes button) | - | `Themes.toggle()` | - | bar menu | - |
- `Themes`: the bar's side of the theme panel: `toggle()` (runs `swaytheme panel`), `shown` (true
  while a panel is open: set over the bar's IPC target `themes`, `shown(bool)`), `command` (the
  swaytheme path: `$SWAYTHEME`, else `~/.local/bin/swaytheme`). The bar menu has "themes".
- `PanelShell`: the theme panel. `face` (Component), `columns` (themes per row of the face: up and
  down move by it), `busyMs` (1000: the length of the face's switching motion), `doneMs` (4000), `fadeMs` (350). Reads
  `swaytheme info` once; a full-screen see-through Overlay layer on the focused screen (a click
  outside the face closes), shown once `Hue.loaded` and the themes are in; the face is loaded
  top-right under the bar (`Style.barHeight + Style.popGap`, right margin `face.rightGap`) with
  `session` (this) and `screen` set. Keys: arrows/hjkl move, 1-9 pick, Enter `go()`, Esc `close()`.
  A face reads `themes` (each `{name, dir, title, short, line, type, shape, motion, desk, lock}`:
  about.json's fields, the folder name where missing; `desk`/`lock` the preview URLs), `current`,
  `sel`, `picked`, `worn` (the theme objects of sel and current), `phase` (`idle`, `busy` while
  `swaytheme set` runs and until this panel goes, `done` (this panel just arrived after a switch),
  `fail` (`message`: one line), `same` (Enter on the worn one)),
  `moves` (+1 after each change of `sel`; `from` is the one it left), `busyMs`, `index(name)`; it
  calls `select(name)`, `step(d)`, `go()`, `close()`. IPC target `panel`: `pick(name)`, `go()`,
  `close()`, `leave()`, `state()` ("<phase> <sel> <current>[ <message>]"). A switch happens under a
  picture of each screen (decisions/006): the panel freezes the screens (grim), runs `swaytheme
  set`, and starts the new theme's panel with `$SWAYTHEME_FROM` (its own folder); that one comes up
  over it with the same pictures, tells it `leave`, waits for the new bar and runs `arrive` (a
  Component, the theme's `panel/Arrive.qml`, specs/arrive.md: it takes the pictures away in the
  theme's motion; without one they fade in `fadeMs`). `$SWAYTHEME_ARRIVE_AT` (0..1) holds the
  arrival at that point (tools/shots: arrive-25, -50, -75.png).
- `HostShell`: the session host (decisions/005): the notification server (`keepOnReload`), the
  entries (newest first; grouped by app and summary; `due` timeouts on one timer, armed only
  while something waits; critical ones never time out), the feed and alert windows on the
  laptop's screen (Overlay layer, no keyboard), IPC target `host`: `reload()` (a theme switch:
  the `current` link resolved again, the faces loaded from the theme's real host/ folder, never
  through the link: through it every theme's Feed.qml has one path, and Qt's type cache mixes
  them), `state()`, `raise()` (its windows mapped again, back on top of the Overlay layer: a
  full-screen overlay mapped after them covers them; ~/_dot/sway_gridview calls it when its
  overview shows). Faces get `host` and read
  `shown`, `held`, `alerting`, `arrivals`, `going` (the ids of shown ones leaving: a row plays its
  exit on it, then the host takes it out); call `click(e)`, `dismiss(e)`, `invoke(e, id)`; they
  set `edges`, `margin`, `marginTop`, `maxVisible`, `timeoutMs`, `exitMs` (Feed) and their implicit size
  (specs/host.md).
- `HostShell`'s launcher: IPC target `launcher`: `toggle()`, `open()`, `close()`, `type(text)`,
  `state()` ("<open> <hits> <total> <pick>"). It opens on the focused screen (a full-screen Overlay
  layer with the keyboard; a click outside closes), takes the keys (typing, ↑↓ Tab, Enter, 1–9,
  Backspace, Esc) and runs the pick (`DesktopEntry.execute()`). The face reads `query`, `hits`
  (nine at most: `{ name, kind, icon, entry }`; name start, word start, anywhere, then keywords
  and categories), `sel`, `total`, `opens`, and the screen's size `launchW`, `launchH` (a face takes
  every size from them: specs/launcher.md); calls `select(i)`, `run(i)`, `closeLauncher()`; sets
  `edges`, `margin`, `marginTop`, its implicit size (it may fill the screen and draw its own ground),
  and `columns` (a grid of hits: ↑↓ move by a row, ←→ by one).
- `stats-read [SECONDS]`: one line of JSON with the machine's readings (its head lists the fields),
  once, or again every SECONDS; -1 for a reading the machine lacks. `Stats` runs it.
- `notify-jump ID APP [ENTRY]`: a click's jump to the sender's window (its desktop through
  gridview, out of the scratchpad, its tmux pane), the window half of ~/_dot/sway's
  sway-notify-jump; reads `$XDG_RUNTIME_DIR/notify-jump/ID` when the sender left it.
- `Picture`: a preview shot in a shape: `source`, `radius` or `cut` (a polygon, points in its own
  coordinates), `stand` (the fill until the shot loads, or without one); `ok`. The shot fills the
  width; its top (the bar) always shows.
- `Hue.loaded`: true once huewire's file was read or found missing.
- `Bevel`: drop in any Rectangle: a raised edge (`sunken: true`: sunk) when `Style.bevel`.
- `StyleBase`: the tokens below, with simple's values as defaults.
- `LockShell`: `face` (Component), `unlockDelayMs`, `veil` (Component: the theme's Arrive);
  gives each face `session` (itself) and `screen`. A face reads `session.typed busy unlocking
  capsLock notice fails taps` (`fails` and `taps` count up: react to their change). `typed` says
  only that something is typed: a face never learns, and never shows, how many characters
  (specs/lock.md). With a veil and bin/sway-lock's picture of the desktop, the picture leaves in
  the veil's motion once locked and comes back once the password was right (`leaving`; the face's
  own exit, on `unlocking`, plays only without a picture). Prints `sway-lock: secure` /
  `sway-lock: unlocked`.

## The theme's Bar.qml
A `PanelWindow`: `required property ShellScreen modelData`, `required property var desk`,
`menu`, `calendar`, `audio`, and `property var stats` (the StatsPanel); `screen: modelData`; `anchors { top: true; left: true; right: true }`;
`implicitHeight: Style.barHeight`. It only draws; every click is a `Hit` (above). It shows:
`Hit "bar"` first; the 5×5 grid map (`desk.deskNum`, `desk.desks`, `desk.inGrid`, else
`desk.deskName`) and the counts (`desk.scratch`, `desk.elsewhere`) under `Hit "map"`; the task
strip from `desk.groups` (each app's icon or code under `Hit "group"`, each window under
`Hit "task"`; a terminal shows `desk.termTitle(t)`; minimized, urgent and focused windows look
different; the strip moves with `desk.reveal` and `desk.folding`, the focus mark with `desk.chip`
and `desk.fromId`); the clock (`SystemClock`, minute precision) under `Hit "clock"`; ⏺
(`Recorder.state`, `seconds`, `tierShort`; always shown, one small mark while `idle`) under `Hit "rec"`; the sound
group: volume (`Volume`) under `Hit "volume"` and brightness (`Brightness`, only while `present`) under
`Hit "brightness"`, in one frame; the power group (`Stats.code`, `Battery`, the graphics mode
`Gfx.code`, with `Gfx.nextCode` while `Gfx.pending`) under `Hit "power"` (specs/bar-groups.md); the themes button (the kit's, by the tray: rest, hover from
the Hit's `hovered`, open while `Themes.shown`) under `Hit "themes"`; the tray (`SystemTray.items`,
`IconImage`) under `Hit "tray"`.
Popups open under the bar at `bar.height + Style.popGap`. themes/nvh/bar/Bar.qml is the worked
example.

## The theme's panel/Panel.qml
An `Item` with `property var session`, `property var screen`, `readonly property int rightGap`,
a fixed `width` and `height`. It only draws; behaviour is PanelShell's. From the theme kit's
section for the style (~/_dot/rice/theme-kit.html, "theme panel"), it shows: every theme (its
number from 1, `short` or `title`, the worn one marked), the picked theme's `desk` preview (a
`Picture`) with its `line` and facts, the key hints, and the phase: `busy` as a motion that lasts
`session.busyMs`, `done`, `same` ("already ..."), `fail` with `session.message`. Hover on a theme
calls `session.select`, a click `select` then `go()`. It opens with the style's motion; nothing
moves while idle. themes/nvh/panel/Panel.qml is the worked example.

## Style tokens (StyleBase; readers: the shared popups, Desk, Bevel, the theme's own files)
| Token | Type | Default | Meaning |
|---|---|---|---|
| `font`, `fontTitle` | string | JetBrainsMonoNL Nerd Font | body and title families |
| `weight`, `size` | int, real pt | Medium, 10 | body type |
| `axes`, `caps` | object, bool | `{}`, false | body: a variable font's axes (`{"wdth": 62}`), capitals |
| `titleAxes`, `titleWeight` | object, int | axes, weight | titles |
| `titleCaps`, `titleItalic`, `titleSpacing` | bool, bool, px | false, true, 0 | popup titles |
| `bg`, `panel` | color | Hue.bg | the bar's fill, a popup's fill |
| `text`, `dim`, `faint`, `hover`, `line` | color | fg at 1, .6, .18, .08, .18 | text and lines |
| `accent`, `accentText`, `red` | color | Hue's | marks, text on the accent, alarm |
| `barHeight` | int px | 24 | the bar |
| `radius`, `border` | int px | 0, 1 | popups |
| `bevel`, `bevelPx`, `bevelLight`, `bevelDark` | bool, int, color, color | false, 1, mixes | raised edges |
| `row`, `popGap`, `selFill` | int px, int px, bool | 26, 0, false | menu rows; bar-to-popup gap; selection as fill |
| `foldMs`, `unfoldMs`, `foldEasing`, `unfoldEasing` | int ms, Easing | 140, 200, InCubic, OutCubic | the strip's fold |
| `chipMs`, `chipEasing` | int ms, Easing | 260, OutCubic | the focus chip |

## Behaviours (checked by shots, `make shots THEME=<t>`, and `tools/check/shared_parse`)
- **B1** Every file here parses (`qmllint` exit 0).
- **B2** A theme built as above draws its bar with three windows' tasks, and its calendar, audio,
  stats and menu popups open through IPC (`tools/shots`).
- **B3** A theme's lock says `sway-lock: secure` and its face shows (`tools/shots`).
- **B4** A theme's panel opens with `swaytheme panel`, takes a pick and a switch to the next theme
  through its IPC, and the next theme's panel then opens by itself (`tools/shots`: "panel ok").

## Rules here
- No colour of its own outside `Hue`'s fallbacks (the values before huewire's file loads).
- Idle costs nothing: the only tick is a `SystemClock` with minute precision (Battery's);
  animations run only when their value changes. A theme's blink is a `Timer` that runs only
  while its thing lasts (recording, an urgent window: PLAN question 7), never an endless animation.
- A property name never starts with `on` and a capital (QML takes it for a signal handler), and
  never with a capital.
- Sway.qml, Recorder.qml and Programs.qml are copies of simple's (decisions/003); Sway adds
  `urgent` to a task.
