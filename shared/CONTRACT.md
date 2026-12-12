# CONTRACT: shared/

## Job
The parts every theme shares: the bar's data and behaviour, the popups, the lock's behaviour.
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
| `lock/shell.qml` | `import QtQuick` + `import Quickshell` + `import qs.shared` + `ShellRoot { settings.watchFiles: false; LockShell { unlockDelayMs: N; face: Component { Face {} } } }` (one property per line) |
| `lock/Face.qml` | the theme's lock face (below) |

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
- `Battery`: `percent`, `status`, `charging`, `present` (read once a minute).
- `Volume`: `sink`, `ready`, `muted`, `value` (0..1), `set(v)`, `step(up)`, `toggleMute()`.

Components:
- `Bars`: one Desk, Bar, Menu, Calendar and AudioPanel per screen; IPC `menu-<output>`
  (`open`, `task`, `close`).
- `Desk` (per screen; the Bar gets it as `desk`): `deskName deskNum inGrid hidden shownName`,
  `reveal` (0..1: the strip folds to 0 on a desktop switch and unfolds to 1; mid-fold back to the
  shown desktop it turns around), `folding` (reveal is on its way to 0), `tasks` (Sway's),
  `groups` (`[{app, tasks}]`), `focusId`, `fromId` (the window the focus came from on this
  desktop, -1: none), `chip` (0..1, from 0 each time the focus moves), `appIcon(app)` (an icon
  path or ""), `appCode(app)` (three capitals: "GHO" for ghostty), `desks`
  (`{"1": n, ...}`), `scratch`, `elsewhere`, `termTitle(t)` → `{glyph, colour, label}` or null,
  `overview()`, `activate(t)`, `cycle(group)`, `barMenu()`, `recMenu()`, `taskMenu(t)` → `{title,
  items, pick, here}`.
- `Menu` (`menu`): `open(x, title, items, pick, here)`, `openTray(x, title, qsMenu)`, `close()`.
- `Calendar` (`calendar`): `toggle()`; IPC `calendar-<output>` `toggle`.
- `AudioPanel` (`audio`): `toggle(x)` (x < 0: at the right edge); IPC `audio-<output>` `toggle`.
- `Hit`: what a click and the wheel do on one thing of the bar. The theme draws; it lays
  `Hit { bar: bar; does: "<thing>" }` over the thing (it fills its parent: never put it straight in
  a Row or Column), with `task`, `group` or `item` where the table says. `hovered` is for a hover
  look. Any right click not in the table opens `desk.barMenu()`.

  | does | needs | left | middle | right | wheel |
  |---|---|---|---|---|---|
  | `bar` (the bare bar, laid first) | - | - | - | bar menu | - |
  | `map` (grid map, desk name) | - | `desk.overview()` | - | bar menu | - |
  | `group` (an app's icon or code) | `group` | `desk.cycle(group)` | - | bar menu | - |
  | `task` | `task` | `desk.activate(task)` | - | `desk.taskMenu(task)` | - |
  | `clock` | - | `calendar.toggle()` | - | bar menu | - |
  | `rec` | - | `Recorder.toggle()` | - | `desk.recMenu()` | - |
  | `volume` | - | `audio.toggle(x)` | `Volume.toggleMute()` | `audio.toggle(x)` | `Volume.step` |
  | `tray` | `item` | `activate()` (its menu if menu-only) | `secondaryActivate()` | its menu | `scroll` |
- `Bevel`: drop in any Rectangle: a raised edge (`sunken: true`: sunk) when `Style.bevel`.
- `StyleBase`: the tokens below, with simple's values as defaults.
- `LockShell`: `face` (Component), `unlockDelayMs`; gives each face `session` (itself) and
  `screen`. A face reads `session.length busy unlocking capsLock notice fails taps` (`fails` and
  `taps` count up: react to their change). Prints `sway-lock: secure` / `sway-lock: unlocked`.

## The theme's Bar.qml
A `PanelWindow`: `required property ShellScreen modelData`, `required property var desk`,
`menu`, `calendar`, `audio`; `screen: modelData`; `anchors { top: true; left: true; right: true }`;
`implicitHeight: Style.barHeight`. It only draws; every click is a `Hit` (above). It shows:
`Hit "bar"` first; the 5×5 grid map (`desk.deskNum`, `desk.desks`, `desk.inGrid`, else
`desk.deskName`) and the counts (`desk.scratch`, `desk.elsewhere`) under `Hit "map"`; the task
strip from `desk.groups` (each app's icon or code under `Hit "group"`, each window under
`Hit "task"`; a terminal shows `desk.termTitle(t)`; minimized, urgent and focused windows look
different; the strip moves with `desk.reveal` and `desk.folding`, the focus mark with `desk.chip`
and `desk.fromId`); the clock (`SystemClock`, minute precision) under `Hit "clock"`; ⏺
(`Recorder.state`, `seconds`, `tierShort`) under `Hit "rec"`; volume (`Volume`) under
`Hit "volume"`; battery (`Battery`); the tray (`SystemTray.items`, `IconImage`) under `Hit "tray"`.
Popups open under the bar at `bar.height + Style.popGap`. themes/nvh/bar/Bar.qml is the worked
example.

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
- **B2** A theme built as above draws its bar with three windows' tasks, and its calendar, audio
  and menu popups open through IPC (`tools/shots`).
- **B3** A theme's lock says `sway-lock: secure` and its face shows (`tools/shots`).

## Rules here
- No colour of its own outside `Hue`'s fallbacks (the values before huewire's file loads).
- Idle costs nothing: the only tick is a `SystemClock` with minute precision (Battery's);
  animations run only when their value changes. A theme's blink is a `Timer` that runs only
  while its thing lasts (recording, an urgent window: PLAN question 7), never an endless animation.
- A property name never starts with `on` and a capital (QML takes it for a signal handler), and
  never with a capital.
- Sway.qml, Recorder.qml and Programs.qml are copies of simple's (decisions/003); Sway adds
  `urgent` to a task.
