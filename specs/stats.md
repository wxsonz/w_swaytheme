# Spec: power and stats in the bar

> 2026-12-14: on the bar the readings left the item: it is now the power group, which also holds
> the battery and the graphics mode, and the temperature and watts show only in its menu and in StatsPanel
> (specs/bar-groups.md).

The power profile and the machine's readings, on every theme's bar: one item, right after
brightness and before battery, and a panel under it with everything. Asked by the owner on
2026-12-14, after a boot left the laptop in the quiet profile on mains with nothing showing it.

> 2026-12-18: the owner wanted CPU and RAM always on the bar. w98 has a machine group between the
> sound and power groups, `Hit "power"`. First drawn like its neighbours (kanji 算 憶, pips, percent),
> which the owner found blended in and hard to read; redrawn as an Evangelion-style monitor: a dark
> `Well` cut into the plate, each reading a solid accent `Tag` (CPU, RAM), accent pips and number, a
> hairline between them; alert at 90 % and over. Then (owner: "their own kind of bar, more
> appropriate for their function") the pips went: CPU is a Trace (the last 12 minute readings,
> `Stats.history`, as bars, newest at the right) and RAM a Tank (an outlined fill bar, GB in use). Stats takes its second
> reading 3 s after the start (once), so the CPU share shows without waiting a minute.

## Data and clicks (shared, done)
- `shared/Stats.qml` (singleton, shared/CONTRACT.md): the profile (`profile` 0..2, `code` "eco" |
  "bal" | "perf", `setProfile(i)`, `next()`) and the readings (`temp`, `watts`, `load`, `fans`, …;
  -1 where the machine has none). The profile is told by power-profiles-daemon. The readings come
  from `shared/stats-read`: once a minute with the clock (the idle rule), at a profile change or a
  plug, and every second only while a panel is open.
- `shared/StatsPanel.qml`: the panel, in the theme's `Style` like AudioPanel: three profile buttons
  (keys 1 2 3, ← →), then power, cpu, fans, memory, graphics, disk. `Bars` makes one per screen and
  gives it to the bar as `stats`; IPC `stats-<output>` `toggle`.
- `Hit { owner: bar; does: "stats" }`: left opens the panel under the item, middle steps to the
  next profile, right the bar menu. No wheel: a stray scroll must not change the profile.
- `tools/shots` sets `SWAYTHEME_STATS` to tests/fixtures/stats.json (balanced, 62 °C, 21 W on
  battery), so every shot shows the same made-up machine; `stats.png` is the open panel.

## Rules for every theme
- The item shows three things, in this order: the profile's code, the CPU's temperature
  (`visible: Stats.temp >= 0`), the draw in whole watts (`visible: Stats.watts >= 0`: on battery only;
  on mains this laptop reports none).
- The code is in the label ink while eco or balanced, and in the normal ink in performance.
  The temperature turns the theme's alert colour at 85 °C and over.
- Nothing moves while idle: no animation, no timer. The item redraws when a reading changes.
- Colours only from the theme's `Style` tokens (huewire's, decisions/002); sizes and type from the
  parts the bar already has.

## Per theme
| Theme | Item | Built from |
|---|---|---|
| nvh (done) | `Part { does: "stats" }`: `Mono` the code, `Cond` the temperature, `Mono` "°c", `Cond` the watts, `Mono` "w" | the brightness `Part` |
| w98 (done) | `Seg { does: "stats" }`: `Kanji` "力", `Tele` the code in capitals, `Num` the temperature, `Tele` "°C", `Num` the watts, `Tele` "W"; a `Groove` after it | the brightness `Seg` |
| y2k | an `Item` with the 12 px **bolt** pictogram (below), 4 px gap, one `Text`: `BAL 62° 21W` (the code in capitals; the watts part only on battery), with `Hit "stats"` over it. At 85 °C and over the text is `Style.sun` | the brightness item in themes/y2k/bar/Bar.qml (the sun's `Repeater`, the `Text`'s font and colour) |
| simple | a `Button` like the brightness one: label `<icon> bal 62°C 21W` (the watts part only on battery), icon by profile: U+F0F86 (eco), U+F0F85 (bal), U+F04C5 (perf), written as `String.fromCodePoint(0xF0F86)`; left click `bar.stats.toggle(x)`, middle `Stats.next()`, right the bar's menu; at 85 °C and over the label is `Theme.red` | the brightness `Button` in themes/simple/bar/Bar.qml |

### y2k's bolt (12 x 12, 1 px a dot, `#` on)
```
.......##...
......##....
.....##.....
....##......
...#######..
..#######...
......##....
.....##.....
....##......
...##.......
..##........
............
```
Draw it as the sun is drawn: an `Item` 12 x 12, vertically centred in the bar, a `Repeater` over the
on dots (1 x 1 `Rectangle`s, `Style.ink`).

### simple's own files
simple's bar has no `shared/` and no `Style`. In themes/simple/bar/:
- `Stats.qml`, `Battery.qml`: relative links to `../../../shared/Stats.qml` and
  `../../../shared/Battery.qml` (as `Brightness.qml` is); `stats-read`: a relative link to
  `../../../shared/stats-read` (Stats looks for it in the bar's own folder too).
- `StatsPanel.qml`: a copy of shared/StatsPanel.qml in simple's look, changed the way
  themes/simple/bar/Audio.qml differs from shared/AudioPanel.qml (`diff` them and do the same): no
  `import qs`; `Style.x` becomes `Theme.x` for `text`, `dim`, `hover`, `accent`, `accentText`, `red`,
  `font`, `weight`, `size`; `Style.line` becomes a `line` property as in Audio.qml; `Style.panel`
  is `Theme.bg`; `Style.row` is 26; no `radius`, no `popGap`, `border.width: 1`; no `Bevel`; the
  fonts lose `variableAxes` and the capitalization lines; `Head` is Audio.qml's. Its first lines
  say it is simple's copy.
- `shell.qml`: `StatsPanel { id: stats; bar: bar }` next to `Audio`, and `stats: stats` on `Bar`;
  its head comment names the panel. `Bar.qml`: `required property var stats`.

## Done when
- `make check` passes.
- The theme's `bar.png` from `tools/shots themes/<theme> <out>` shows the item between brightness
  and battery as `bal`, 62 and 21, and `stats.png` shows the open panel (the lead looks at both).
