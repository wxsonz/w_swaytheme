# Spec: brightness in the bar

> 2026-12-14: brightness now sits with volume in the sound group, and has its own right-click menu
> (specs/bar-groups.md).

The screen's brightness, shown and changed from every theme's bar. One item, right after volume and
before battery, drawn in the theme's own idiom for a level, the way that bar already draws volume
and battery. Asked by the owner on 2026-12-13.

## Data and clicks (shared, done)
- `shared/Brightness.qml` (singleton, shared/CONTRACT.md): `present`, `percent` (0..100),
  `set(p)`, `step(up)`, `toggle()`. The level follows the keys and scripts by a file watch; no timer.
- Two knobs (2026-12-14). With both graphics chips on (hybrid, or the mux on the dGPU) there are two
  backlights, `amdgpu_bl1` and `nvidia_0`, and which one moves the panel depends on the mode. The
  bar doesn't guess: it shows the knob brightnessctl picks when no device is named (the one sway's
  keys and sway-brightness move, so the bar and the keys always agree) and writes a change to every
  knob. The list is read once at start: a mode change needs a new session anyway.
- `Hit { owner: bar; does: "brightness" }`: left `Brightness.toggle()` (100 %, or 70 % when at
  100), wheel `Brightness.step(up)` (5 % marks), right the bar menu.
- simple's bar has no `shared/`: `themes/simple/bar/Brightness.qml` is a link to the shared file, so
  simple uses the same `Brightness` singleton (no `Hit` there: simple's own `Button`).
- `tools/shots` sets `SWAYTHEME_BACKLIGHT` to a fixture at 70 %, so every shot shows the item.

## Rules for every theme
- `visible: Brightness.present` on the whole item (a desktop without a backlight shows nothing,
  and no stray divider or gap is left).
- Nothing moves while idle: no animation, no timer. The level just redraws when it changes.
- Colours only from the theme's `Style` tokens (huewire's, decisions/002); sizes and type from the
  parts the bar already has (kit values are in them).
- Muted/low states don't exist for brightness: draw the level in the normal ink.

## Per theme
| Theme | Item | Built from |
|---|---|---|
| nvh | `Part { does: "brightness" }`: `Mono` "brt", `Pips { value: Brightness.percent / 100 }`, `Cond` the percent | the volume `Part` in themes/nvh/bar/Bar.qml |
| w98 | `Seg { does: "brightness" }`: `Tele` "BRT", `Pips { value: Brightness.percent / 100 }` | the volume `Seg` in themes/w98/bar/Bar.qml |
| y2k | an `Item` with the kit's 12 px **sun** pictogram (below), 4 px gap, the percent ("70%"), with `Hit "brightness"` over it | the battery item in themes/y2k/bar/Bar.qml (its `Text` font and colour) |
| simple | a `Button` like the volume one: label `<icon> 70%`, icon U+F00DE (󰃞) under 34 %, U+F00DF (󰃟) under 67 %, else U+F00E0 (󰃠); a click `Brightness.toggle()`, wheel `Brightness.step(wheel.angleDelta.y > 0)`; a right click does what a right click on the bar's bare part does (simple's buttons all click so) | the volume `Button` in themes/simple/bar/Bar.qml |

### y2k's sun (kit pictogram `sun`, 12 x 12, 1 px a dot, `#` on)
```
.....##.....
.#...##...#.
..#......#..
....####....
...######...
##.######.##
##.######.##
...######...
....####....
..#......#..
.#...##...#.
.....##.....
```
Draw it as an `Item` 12 x 12, vertically centred in the bar, with a `Repeater` over the on dots
(1 x 1 `Rectangle`s, `Style.ink`). Text: as the battery's percent (`Style.round`, ExtraBold, 11 px,
`Style.ink`).

## Done when
- `make check` passes.
- The theme's `bar.png` from `tools/shots themes/<theme>` shows the item at 70 % between volume and
  battery, in the theme's look (the lead runs shots and looks).
