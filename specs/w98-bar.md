# Spec: w-98's bar, rev 3 (an instrument console)

The owner, 2026-12-19: the bar should look "more like an actual thing that would appear in anime
while still not too distracting", the whole bar, not one group. Rev 3 keeps the kit's tokens (the
steel plate and its bevels, huewire's roles, DotGothic16 / Share Tech Mono, the 24 px bar, stepped
motion) and redraws every part as one console of a mecha cockpit or a control room: readings on
monitors, labels silkscreened on the plate, lamps, keys. Then, the same day, the owner made it
smaller: the volume and brightness as knobs with LED rings and a pictogram each, the power profile
and graphics setup as a pictogram and three LEDs each, the themes key a pictogram, the battery a
segmented cell at the right end, the centre one segmented display with Japanese annunciators. It departs from the kit's flat bar sample
(rev 2 below followed it). Sources: ~/_research/design/references/industrial-panel-layout.md (a
label beside its readout, red only for a fault, calm monochrome otherwise), the kit's own
telemetry and alert tape, and the anime HUD conventions found in fan analyses (dark screens,
caps labels, one accent, 7-segment counters); see specs/stats.md for the machine units' history.

## Parts (components in Bar.qml)
| Part | Is |
|---|---|
| `Well` | a monitor: a dark well (`Style.ground`, 2 px sunk bevel) 20 px tall at y 2 |
| `Lamp` | a legend in Share Tech Mono 12 px in a 14 px box, 3 px in. glow 0 off (a silkscreen label, `Style.dim`), 1 lit (the tone's legend in a 1 px frame of it), 2 alarm (a fill of the tone, the ground's legend) |
| `Digit`, `Readout` | 7-segment digits drawn as rectangles, 2 px strokes, open corners: 8 x 14 for readings, 10 x 16 for the time. Unlit segments in the lit colour at 14 % over the ground; leading zeros unlit; a point and a colon are 2 x 2 dots |
| `Matrix` | a letter on a 5 x 7 dot matrix, 2 px a dot (10 x 14), the unlit dots as 1 px ghosts: the month (7-segment digits can't draw letters; clock displays use a matrix) |
| `Scope` | activity over time (CPU, GPU): the last 12 readings as a stepped line, 3 px a reading, the newest 2 px thick, over a baseline (40 %) and a dotted half line (14 %); 36 x 14 |
| `Thermo` | a temperature (CPU, GPU): a 4 x 14 tube (1 px outline at 40 %) with a 2 px column filled from the foot over 30 to 95 °C, then the degrees on digits and a ° (Share Tech Mono 12, dim). At 85 °C and over (`hotC`, as StatsPanel's) the unit is hot |
| `Tank` | a share of a capacity (RAM): a 36 x 8 outline (40 %) filled from the left, quarter ticks under it |
| `Pict` | a 12 x 12 pictogram, 1 px a dot, from `bar.picts`: speaker, speaker crossed, sun, gauge, chip, palette, bolt |
| `Knob`, `Dial` | a level you set (volume, brightness): the pictogram, a 16 x 16 knob on the plate (an 8 px round body, plate2 with a dark rim, a 2 px pointer dot) in a ring of 9 LEDs (2 x 2) on a 270° arc lit up to the level, then the level on a small monitor |
| `Led` | a 6 px round LED: on, its colour with a 1 px glint; off, its colour at 25 % over the ground; `next`, ringed in its colour |
| `Cells` | the battery: a 23 x 10 outline with a 2 x 4 nub, 5 cells (3 x 6), one lit per 20 % |
| `Unit` | a Lamp as its label, 2 px, then a monitor with the reading, its sign (Share Tech Mono 10, dim), the unit's instruments and, given `celsius`, a Thermo. Hot (a share at 90 % and over, or 85 °C and over): the label alarms and the monitor turns `Style.alert` |
| `Groove` | the seam between zones, as rev 2 |

## Layout
- Left: DESK and its monitor (the 5 x 5 map, cells 5 x 2 px: the desk in force lit, desks with
  windows at 40 %, the rest 14 %; then the desk's number on two digits; out of the grid, the desk's
  name), MIN n and OUT n on the plate while there are any, a seam, 窓, the window keys.
- A window key: raised `Style.plate2`, label in `Style.subtle`. Focused: pressed (sunk bevel,
  content 1 px down and right), a ▶ in the accent, label in `Style.ink`, and a 2 px lamp strip in
  the accent along the inside foot, grown in by the focus chip (four steps, as rev 2's fill).
  Minimized: flat, "(label)" dim. Urgent: the strip and label in alert, the blinking "!".
- Centre, the owner's "full segmented display with Japanese text": one monitor centred on the
  screen: the weekday's annunciators 日 月 火 水 木 金 土 (`Style.cjk`, Noto Sans CJK JP bold 11 px;
  today's in the accent, the others at 22 %, as a Japanese display's printed legends), a rule, the
  day on two digits and the month in English on the matrix ("19 DEC"), a rule, the time on big
  digits. The window keys stop at `clockLeft`.
- Right, zones parted by seams: REC (a lamp; recording it blinks between alarm and lit and a
  monitor counts the time, the tier after it) | the dials: speaker (volume; muted, crossed in
  caution, the level dim) and sun (brightness) | CPU (with its temperature), RAM, GPU (with the
  temperature of the card shown: the 4060 while awake, else the iGPU) | the modes: the gauge and three LEDs
  for the power profile (eco, balanced, performance), the chip and three LEDs for the graphics setup
  (iGPU, hybrid, dGPU), low to high from left to right in `Style.levels` (huewire's green, yellow
  and red slots: the theme's colours, read as low, mid, high); the one in force on, the setup the
  next boot brings ringed | the themes key (the palette), the tray, and rightmost the battery (a
  monitor: the cells, the charge on digits, the bolt while charging or the time left on battery;
  low, all in alert).
- Clicks as before (shared/Hit.qml): map, task, group, clock, rec, volume, brightness, power (the
  machine units, the modes, the battery), themes, tray, bar.

## Rules
- At rest: no fills but the keys' faces; one accent for everything lit; red only for a fault
  (hot, low battery, recording, urgent), and for the "high" mode LED, which the owner asked for.
- No timer added: readings change with the clock's minute; the one blink is rev 2's (REC, urgent).

# Rev 2 (a bar of its own), kept for the record

> 2026-12-14: the right side is now two sunken status panels, sound and power (specs/bar-groups.md);
> REC is always there, `録 REC` in dim while idle.
> 2026-12-19: between the two sits the machine console, three small monitors for CPU, RAM and GPU
> (specs/stats.md).

The owner, 2026-12-14: the w-98 bar looked like a copy of simple and nvh (a flat strip of text).
Rev 2 builds the bar from the kit's own w-98 parts instead of its flat bar sample: the whole bar is
one **steel plate** (`.plate`, 2 px raised bevel), readouts sit in **sunk wells** cut into it
(`.sunk`), windows are **raised buttons** and the focused one is **pressed** (`.play:active`: sunk,
accent fill), groups are named by a **kanji mark** as the kit's plates are (暦 音 報 調). Sizes stay
on the 8 px grid: plate bevel 2 + well bevel 2 + one 16 px DotGothic cell + 2 + 2 = 24 px, the
kit's bar height. Mockup: /tmp/claude-1000/s/406921410666/scratchpad/mock/mock.html (and mock.png,
the first bar); colours there are the shots' fixture.

What stays: every data binding, every `Hit`, the fold (desk.reveal in 8 px steps), the focus chip
(desk.chip, four 40 ms steps), the urgent and REC blink (`blink`, stepped Timer), the strip's room
and label sizing, the tray model. Only the drawing changes. Kit values in Style.qml (specs/w98.md).

## Parts (components in Bar.qml)
All edges by `Bevel` (shared/Bevel.qml, 2 px, `Style.hi` / `Style.lo`).

| Part | Size | Fill | Edge |
|---|---|---|---|
| the bar | full width x 24 | `Style.plate` (the PanelWindow's colour) | `Bevel {}` raised over the whole bar |
| `Well` | content + 8 px each side (2 bevel + 6 pad) x 20, y 2 | `Style.ground` | `Bevel { sunken: true }` |
| `Raised` (a window button) | content + 8 px each side x 20, y 2 | `Style.plate2` | `Bevel {}` |
| pressed (`Raised` focused) | same | `Style.accent` (drawn in by the chip, inside the bevel) | `Bevel { sunken: true }` |
| `Kanji` | DotGothic16 16 px, `Style.dim` | - | - |
| `Groove` (between groups) | 2 x 16, y 4 | 1 px `Style.lo` then 1 px `Style.hi` | - |

Content inside the bar lies between y 2 and y 22 (the plate's bevel); `bar.h` becomes the full
height (no 1 px hair line at the bottom any more: the plate's dark edge is the bar's end).

## Left
1. 2 px in from the left edge (the bevel), 8 px pad: the 5 x 5 map as now (5 x 3 cells, 1 px gaps),
   straight on the plate. Without the grid: the desk name as now.
2. 8 px, a `Well` holding the desk number "[01]" (`Tele`, `Style.ink`).
3. Scratch "◇ n" and "out n" `Tele`s on the plate, 8 px apart, as now (only when > 0).
4. a `Groove` (8 px on each side), then `Kanji` "窓", 8 px.
5. The strip, entries 4 px apart:
   - an app's icon box: as now (16 x 16 `Style.plate2`, its icon or code), vertically centred.
   - a window: a `Raised` button. Inside, a Row (spacing 6): ▶ (only focused, 12 px glyph font),
     the terminal glyph (`Style.caution`; on the accent `Style.accentText`), the label (DotGothic 16,
     `Style.ink`; on the accent `Style.accentText`), "!" when urgent (blinking, `Style.alert`).
   - focused: pressed (above). The bevel flips to sunk at once; the accent fill inside it grows from
     the left in the chip's steps as now (`chipq`), the text turns `accentText` once `inked`.
   - minimized: no bevel and no fill (flat), label "(title)" in `Style.dim`.
   - urgent: raised, label `Style.alert`, a 2 px `Style.alert` line along the inside bottom of the
     button (above the bevel), the blinking "!".

## Centre
The clock group, centred on the screen as now: `Kanji` "暦", 8 px, a `Well` (pad 8 px instead of 6)
holding the time (`Telop`, Barlow Condensed 700 20 px, `Style.ink`, vertically centred in the
well's 16 px), 8 px, the date `Tele` ("SUN 13 DEC 2026"). `Hit "clock"` over the whole group.

## Right
From the right edge: 2 px bevel + 4 px. Groups left to right, each starting with its `Kanji`,
parts 8 px apart, a `Groove` between groups (8 px each side):
1. REC: `Kanji` "録" (`Style.alert` while recording), then the REC `Tele`s as now. `Hit "rec"`.
2. volume: "音", a `Well` with the `Pips` (muted: 0), the percent in `Num` (Barlow Condensed 700
   16 px, `Style.ink`; muted: the `Tele` "MUTE" instead). `Hit "volume"` over the group.
3. brightness (only while `Brightness.present`, its groove too): "光", a `Well` with the `Pips`,
   the percent in `Num`. `Hit "brightness"`.
4. battery: "電" (`Style.alert` when low), a `Well` with the `Pips` (low: alert), the percent in
   `Num`, then a `Tele`: "CHG" while charging, else `Battery.left` when not "". No Hit (as now).
5. the themes button: a 20 x 20 `Raised` with 調 (DotGothic 16) centred: at rest `Style.plate2`,
   `Style.ink`; hovered (the Hit's `hovered`) 調 in `Style.accent`; while `Themes.shown` pressed
   (sunk, `Style.accent` fill, 調 in `Style.accentText`). `Hit "themes"`.
6. the tray (only with items): 4 px after the button, one `Well` (pad 2 px) holding the items,
   16 x 16 each, 4 px apart, each a `Style.plate2` box with its icon (14 px), `Hit "tray"` each.

## Rules
- No animation, no timer added; the chip and fold stay stepped as now.
- Colours only from Style (huewire's, decisions/002). Radius 0 everywhere.
- The top comment says what the bar is now.

## Done when
`make check` passes; `tools/shots themes/w98` draws the bar (the lead looks at bar.png against the
mockup).
