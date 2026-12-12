# Bar split

Which parts of the simple bar are data (shared by every theme) and which are look (each theme's own)?

Read from `themes/simple/bar/` (9 files, 1,676 lines), by line numbers from `grep -n`. Sections 1 and 4
are read from the files; sections 2 and 3 are **proposal**.

Key: **D** = data (talks to the world or computes state: sway IPC, Pipewire, the tray, processes,
files, the glyph table, parsing). **L** = look (draws: sizes, fonts, colours, layout, animation,
mouse areas that only show things). **B** = both, mixed in one item.

## 1. Per-file table

### shell.qml (29 lines)

| Name | Lines | D/L/B | Why |
|---|---|---|---|
| ShellRoot, reload hook (Connections) | 11-17 | D | Quickshell reload popup switch, no drawing |
| Variants over screens (bar, menu, calendar, audio) | 18-28 | D | Creates one set of layers per screen (wiring) |

### Theme.qml (48 lines)

| Name | Lines | D/L/B | Why |
|---|---|---|---|
| Colours bg, text, accent, accentText | 12-15 | D | huewire's colours, from the sway file |
| Tints dim, faint, hover; red | 16-19 | L | Alpha tints and a red constant, for drawing |
| font, weight, size | 21-24 | L | The clock font and type size |
| FileView on huewire.conf, parse() | 26-47 | D | Reads and parses the four colours |

### Sway.qml (107 lines)

| Name | Lines | D/L/B | Why |
|---|---|---|---|
| tree, bin | 13-14 | D | Window tree; path to ~/.local/bin |
| tasks(name) | 16-42 | D | Window tree to task list (id, title, app, focus, min, floating, fullscreen) |
| counts (desks, outputs, scratch) | 44-65 | D | Window counts per desk, screen and scratchpad |
| soon Timer, Component.onCompleted | 67-77 | D | Batches refreshes after window or workspace events |
| get Process (swaymsg get_tree) | 78-89 | D | Process: fetches the tree, parses JSON |
| events Process, retry Timer | 90-102 | D | Process: sway's event stream, restarts it |
| run(args) | 104-106 | D | Runs a command detached |

### Recorder.qml (74 lines)

| Name | Lines | D/L/B | Why |
|---|---|---|---|
| state, since, now, seconds | 14-17 | D | sway-rec's state and elapsed seconds |
| tiers (id, short, about) | 19-24 | D | sway-rec's four tiers; `short` and `about` are text the bar and menu show |
| tier, tierShort | 25-26 | D | Current tier from the state file |
| toggle(), setTier() | 28-33 | D | Runs sway-rec |
| tierFile FileView | 35-41 | D | Watches the tier file |
| check Process (pid, enc file) | 43-58 | D | Process: `sh -c` checks pid and enc file |
| IpcHandler "rec" | 59-63 | D | Gets `changed` and `toggle` from outside |
| poll Timer (1 s while recording, else 60 s) | 64-73 | D | Idle catch-up of a dead sway-rec |

### Programs.qml (282 lines)

| Name | Lines | D/L/B | Why |
|---|---|---|---|
| fallback | 11 | D | Glyph for a program not in the table |
| table | 12-275 | D | Glyph and colour per program name (264 lines of data) |
| of(name) | 277-281 | D | Lookup with fallbacks, returns glyph and colour |

### Audio.qml (235 lines)

| Name | Lines | D/L/B | Why |
|---|---|---|---|
| PanelWindow setup (layer, namespace, focus) | 14-25 | L | A layer-shell window |
| x0, toggle(x) | 26-35 | B | Open state (data) and the box's x (look) |
| IpcHandler "audio-<output>" | 37-41 | D | Opened from outside by IPC |
| hidden, nodes, sinks, sources, apps | 43-49 | D | Pipewire node filters by type |
| PwObjectTracker | 50-51 | D | Keeps volume and mute live |
| width, line | 53-54 | L | Sizes and rule colour |
| T, Head components | 56-66 | L | Text styles |
| Volume: node, muted, value, set() | 70-78 | D | Reads and writes one node's volume and mute |
| Volume header, sizes | 68-69, 79-80 | L | Component frame |
| Volume mute button | 81-94 | B | Click writes mute; the icon is by level |
| Volume track drawing | 95-118 | L | Rectangles for bar and knob |
| Volume slider mouse area | 119-125 | B | Drag and wheel write volume |
| Volume percent label | 126-134 | L | Text |
| short(n) | 137-139 | D | Shortens a device name (string parsing) |
| Device: name, click, volume | 141-159 | B | Click makes the default; dot and name from data |
| click-outside MouseArea | 161-165 | L | Closes the layer, no data |
| box frame, Esc | 167-181 | L | Position, background, border |
| column layout, heads, spacers | 183-188, 197-199, 206-207 | L | Layout |
| outputs head | 189 | L | Heading text |
| sinks repeater | 190-196, 200-205 | B | Model is Pipewire's; delegates draw |
| apps rows (name, icon, volume) | 208-232 | B | Name and icon from node properties; draws them |
| close | 233 | L | Brace |

### Bar.qml (460 lines)

| Name | Lines | D/L/B | Why |
|---|---|---|---|
| PanelWindow frame, anchors, height, colour | 20-29 | L | Window geometry |
| monitor, desk, deskHidden | 31-37 | D | I3 monitors and the current desk; hides gridview's desk |
| deskName, deskNum bindings | 38-41 | D | Keeps the last real desk |
| shownName, stripReveal, onDeskNameChanged | 42-65 | B | Which desk's strip shows (data); fold timing (look) |
| fold and unfold animations | 66-74 | L | Animation |
| tasks | 75 | D | `Sway.tasks(shownName)` |
| focusId | 78 | D | Focused window id |
| chipFill, chipDraw, onFocusIdChanged | 79-84 | L | Chip draw-in animation |
| groups | 85-93 | D | Tasks grouped by app |
| groupIcon, taskWidth | 94-96 | L | Button sizes |
| termTitle(t) | 98-109 | D | Parses tmux title, looks up `Programs` |
| clockWidth, taskMax, gap | 111-113 | L | Sizes |
| Label component | 115-120 | L | Text style |
| Button component | 121-130 | L | Hover tint and mouse routing |
| TaskFace component | 132-163 | L | Draws glyph, title, chip text |
| sh(), swaymsg() | 166-167 | D | Builds shell commands |
| barMenu(x) | 168-179 | B | Menu items: commands (data), labels (look) |
| recMenu(x) | 180-188 | B | Tier items from Recorder |
| taskMenu(x, t) | 189-200 | B | Per-window actions (data), labels (look) |
| right-click MouseArea | 201-205 | L | Only opens barMenu |
| where button: grid map, scratch and output counts | 216-262 | B | Counts from Sway (data); 5x5 map drawn (look) |
| strip container and group repeater | 266-282 | L | Clip, fold offset, layout |
| group button: app icon, next-window click | 283-306 | B | Icon lookup (data), click cycles windows (data), glyph (look) |
| task repeater header | 307-310 | L | Repeater header and comment |
| task button: click, face, chip | 311-339 | B | Click runs sway-min (data), face and chip (look) |
| strip close | 340-344 | L | Braces |
| SystemClock | 348-351 | D | Time source |
| clock button, centred label | 352-362 | B | Click shows calendar; label is formatted time |
| rec button (⏺ label, colour, blink) | 369-391 | B | Recorder state (data); colour and breathing (look) |
| volume button (Pipewire sink, wheel, middle click) | 393-416 | B | Sink and writes (data); label (look) |
| battery label, FileView on BAT0 | 418-432 | B | Reads `capacity` (data); label (look) |
| tray repeater and slots | 434-458 | B | SystemTray items (data), icon and click routing (both) |

### Calendar.qml (203 lines)

| Name | Lines | D/L/B | Why |
|---|---|---|---|
| PanelWindow frame | 9-19 | L | Layer and layout |
| today, year, month, loc, first | 21-25 | D | Date state and locale |
| toggle() | 27-37 | B | Opens and resets to today (data); focus and visibility (look) |
| shift, home, days, isoWeek, same | 38-63 | D | Month arithmetic, 42-day grid, ISO week |
| T component | 65-70 | L | Text style |
| click-outside MouseArea | 72-76 | L | Closes the layer |
| box frame | 78-87 | L | Position, size, colours |
| Keys | 88-95 | B | Keys call shift and home (data), return (look) |
| wheel MouseArea | 96-100 | B | Wheel calls shift |
| column layout | 102-106 | L | Spacing |
| title line (today's date text) | 108-114 | B | Date text from locale (data); colour (look) |
| month header (‹ month year ›) | 115-148 | B | Shift and home (data); buttons and text (look) |
| weekday header | 149-163 | B | Day names from locale; drawn |
| week rows and day cells | 164-200 | B | isoWeek and days (data); the cells (look) |

### Menu.qml (238 lines)

| Name | Lines | D/L/B | Why |
|---|---|---|---|
| PanelWindow frame | 13-23 | L | Layer and focus |
| title, items, pick, here, x0, sel, levels, openers, shown | 25-35 | B | Menu state (data) and its selection and place (look) |
| QsMenuOpener x3 | 37-39 | D | Tray menu trees (dbusmenu) |
| trayItems(), openTray() | 41-64 | D | Maps dbusmenu entries to items (text, on, off, actions) |
| open(), close() | 66-77 | B | Sets items and resets state (data); shows and focuses (look) |
| run(), step() | 78-96 | D | Runs an item's action; skips separators and greyed items |
| FontMetrics | 98-101 | L | Width measurement |
| click-outside MouseArea | 103-107 | L | Closes the layer |
| box frame and width | 109-118 | L | Width is the longest line |
| Keys | 119-126 | B | Keys call close, step, run (data); returns (look) |
| inner MouseArea | 127-128 | L | Keeps the box open on a click |
| title text | 136-147 | L | Text |
| item rows (sep, hover, check, label) | 148-190 | B | Actions on click (data); rows and marks (look) |
| move-to grid (5x5 desktops) | 192-235 | B | Calls pick (data); grid drawn, desk marked (look) |

## 2. Published surface (proposal)

What the look side reads from the data side today: every distinct use of `Sway.`, `Recorder.`,
`Programs.`, `Theme.`, Pipewire, SystemTray and tray items in the files. Each row lists the files
and lines (`grep -n`). The data side is what a shared data folder would publish.

### 2a. Sway (all uses in Bar.qml; Sway.qml is data only)

| Name | Used at | Note |
|---|---|---|
| Sway.tasks(name) | Bar 75 | Task list of one desk |
| Sway.counts.desks | Bar 236 | Window count per desk (grid map) |
| Sway.counts.scratch | Bar 249, 251 | Scratchpad count |
| Sway.counts.outputs | Bar 254, 256 | Counts per screen |
| Sway.run(args) | Bar 166, 199, 220, 290, 317 | Runs a command |
| Sway.bin | Bar 174, 175, 190, 290, 317 | Path to ~/.local/bin |

### 2b. Recorder (all in Bar.qml)

| Name | Used at | Note |
|---|---|---|
| Recorder.state | Bar 172, 173, 182, 183, 371, 379, 381, 384 | idle, rec or enc |
| Recorder.toggle() | Bar 172, 182, 374 | Start or stop |
| Recorder.tiers | Bar 185 | Tier list (id, short, about) |
| Recorder.tier | Bar 186 | Current tier |
| Recorder.setTier(t) | Bar 186 | Sets the tier |
| Recorder.seconds | Bar 380 | Elapsed seconds |
| Recorder.tierShort | Bar 380, 381 | Short label |

### 2c. Programs (all in Bar.qml)

| Name | Used at | Note |
|---|---|---|
| Programs.fallback | Bar 106 | Default glyph |
| Programs.of(name) | Bar 107 | Returns { glyph, colour } |

### 2d. Theme (read by every look file)

| Name | Used at | Note |
|---|---|---|
| Theme.bg | Bar 29; Menu 116, 229; Calendar 85, 193; Audio 173 | huewire |
| Theme.text | Bar 116, 160, 378, 412; Menu 117, 160, 185, 224; Calendar 66, 86, 173, 194, 195; Audio 54, 57, 92, 117, 133, 155 | huewire |
| Theme.accent | Bar 149, 240, 328; Menu 177, 222, 223; Calendar 113, 188; Audio 110, 155 | huewire |
| Theme.accentText | Bar 149, 160 | huewire |
| Theme.dim | Bar 149, 160, 240, 250, 258, 412; Menu 145, 185, 202, 229; Calendar 160, 195; Audio 65, 110, 117, 133 | derived |
| Theme.faint | Bar 240 | derived |
| Theme.hover | Bar 128; Menu 171; Calendar 124, 133, 145; Audio 87, 151 | derived |
| Theme.red | Bar 378; Audio 92 | constant |
| Theme.font, Theme.weight, Theme.size | Bar 117, 142, 152; Menu 100, 146, 186, 203, 230; Calendar 67, 174; Audio 58 | constants |

### 2e. Pipewire, SystemTray and tray items

| Name | Used at | Note |
|---|---|---|
| Pipewire.nodes.values | Audio 46 | Every node |
| Pipewire.defaultAudioSink, defaultAudioSource | Bar 395; Audio 193, 202 | Current defaults |
| Pipewire.preferredDefaultAudioSink, preferredDefaultAudioSource (write) | Audio 194, 203 | Sets the default |
| PwNodeType, PwObjectTracker | Audio 47-49, 51, 158; Bar 398 | Node types, live binding |
| node.audio.volume, node.audio.muted (read and write) | Bar 396, 397, 401, 406, 407; Audio 72-77, 86 | Writes change the system |
| node properties (name, description, nickname, application.name, media.name, application.id, application.icon-name) | Audio 44, 138, 213, 214, 221, 222 | Labels and icons |
| SystemTray.items | Bar 435 | Tray items |
| SystemTrayItem: onlyMenu, activate, secondaryActivate, hasMenu, tooltipTitle, title, id, menu, scroll, icon | Bar 440-455 | Tray actions and icon |
| QsMenuOpener, dbusmenu entries (text, isSeparator, hasChildren, enabled, buttonType, checkState, triggered) | Menu 37-39, 41-60 | Tray menus |

## 3. The "both" items (proposal)

How each mixed item could split: what goes to the shared data folder, and what stays in the theme.

- **Bar.barMenu, recMenu, taskMenu (168-200)**: data publishes the action list (command, on, off, target). The theme keeps the labels' wording and the menu's drawing (Menu.qml).
- **Bar.where: grid map and counts (216-262)**: data publishes `desks`, `scratch` and `outputs`. The theme draws the 5x5 map and its dim or lit cells.
- **Bar.strip, group and task buttons (283-339)**: data publishes `groups` and the per-window `termTitle` result (glyph, colour, label). The theme keeps the face, chip and fold animation. The group click's "next window" choice stays data.
- **Bar.rec button (369-391)**: data publishes `state`, `seconds` and `tierShort`. The theme picks red, the breathing blink and the text layout.
- **Bar.volume button (393-416) and Audio Volume (81-134)**: data publishes the default sink and a `setVolume`/`setMuted` call. The theme keeps the label, icon thresholds and slider.
- **Bar.battery (418-432)**: data publishes the percentage (FileView on BAT0). The theme keeps the label text and padding.
- **Bar.tray slots (434-458)**: data publishes the tray items and the actions (activate, secondary, scroll, menu). The theme keeps the 26 px slot and the 16 px icon.
- **Bar.clock button (352-362) and Calendar title and header (108-163)**: data publishes the date, the month arithmetic and the locale names. The theme keeps the text style and cell sizes.
- **Calendar Keys, wheel and toggle (27-37, 88-100)**: data keeps shift and home. The theme keeps the key map and the focus.
- **Menu open, close, items and the move-to grid (25-35, 66-77, 148-235)**: data keeps the state (items, pick, sel, levels). The theme keeps rows, marks and grid drawing.
- **Audio Device and apps rows (141-159, 190-232)**: data publishes the device list, defaults and the setters. The theme keeps the dot and the name layout.
- **Bar.shownName and onDeskNameChanged (42-65)**: data keeps which desk shows. The fold and unfold durations (140 ms, 200 ms, OutCubic and InCubic) stay in the theme.

## 4. Numbers

Estimate from the line ranges in section 1, not a count of every line. D, L and B are the three
classes above; "other" is comments, imports, pragmas, braces and blank lines, found by subtraction.

| File | Lines | Data | Look | Both | Other |
|---|---|---|---|---|---|
| shell.qml | 29 | 18 | 0 | 0 | 11 |
| Theme.qml | 48 | 26 | 8 | 0 | 14 |
| Sway.qml | 107 | 90 | 0 | 0 | 17 |
| Recorder.qml | 74 | 56 | 0 | 0 | 18 |
| Programs.qml | 282 | 270 | 0 | 0 | 12 |
| Audio.qml | 235 | 26 | 95 | 88 | 26 |
| Bar.qml | 460 | 40 | 110 | 255 | 55 |
| Calendar.qml | 203 | 31 | 37 | 117 | 18 |
| Menu.qml | 238 | 46 | 44 | 118 | 30 |
| **Total** | **1,676** | **603 (36%)** | **294 (18%)** | **578 (34%)** | **201 (12%)** |

Reading: the pure data is about a third of the bar (PLAN's estimate holds), but a third more is
mixed, and it sits in the bar's task strip, menus and popups. A data folder can take the 603
pure-data lines (mostly Programs' table and Sway) without changes to the look. The "both" items need
the split in section 3 before the data side can be published without the look.
