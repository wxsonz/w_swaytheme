# Spec: the bar's right side in groups, each with its own menu

Asked on 2026-12-14. The owner found the right side of every bar cluttered: REC, volume, brightness,
power and stats, battery and the graphics mode sat in one row, alike, with nothing telling one from
the next. Every right click there opened the same general menu. They chose fewer, grouped items, and
a menu of its own for volume, brightness, power/battery, the clock and the app icons.

## Layout (every theme, left to right)
1. **REC**: always there (2026-12-14, later the same day: hidden while idle, the owner missed the
   one-click record). Idle it is one small mark without the tier, so it adds no clutter: nvh `○ rec`,
   w98 `録 REC` in dim, y2k a clear disc with a red ring and a red 録, simple `⏺`. Recording or
   encoding it is the full item as before (dot, time, tier). Left click starts and stops, right
   click the tier menu. The bar's general menu also starts a recording and has a row "recording
   tier: <tier> …".
2. **The sound group**: volume, then brightness (brightness only while `Brightness.present`), in
   **one** block. Two click areas side by side, one per half: `Hit "volume"` over the volume half and
   `Hit "brightness"` over the brightness half. Each keeps its own wheel.
3. **The power group**: the profile's code (`Stats.code`), the battery (level, percent, CHG or the
   time left), the graphics mode (as specs/gfx.md draws it, with the pending look). One block, one
   `Hit "power"` over all of it. **The CPU's temperature and the watts leave the bar.** They are in
   the power menu's "readings" row and in StatsPanel (a left click).
4. The themes button and the tray, as now.

Each group is drawn as **one block in the theme's own idiom** (below). The gap between blocks is
clearly bigger than any gap inside one, so the eye reads two things, not eight.

## Clicks (shared/Hit.qml, done; shared/CONTRACT.md has the table)
| Hit | left | middle | right | wheel |
|---|---|---|---|---|
| `volume` | AudioPanel | mute | `desk.volumeMenu()`: mute, outputs (✓ the default), mixer | volume |
| `brightness` | the sound panel (specs/sound-panel.md) | 100/70 % | `desk.brightnessMenu()`: 100 70 50 30 10 % | brightness |
| `power` | StatsPanel | next profile | `desk.powerMenu(…)`: profiles, gfx setups, readings | - |
| `clock` | calendar | - | `desk.clockMenu(…)`: calendar, copy the time, copy the date | - |
| `group` (app icon) | next window | - | `desk.groupMenu(group)`: new window, close all, the grid moves all | - |

`stats` and `battery` are no longer Hit rows: use `power`. In the themes using Hit (nvh, w98,
y2k), the clock and the app icons already lay `Hit "clock"` and `Hit "group"`, so they get their
menus with no change.

## Per theme
### nvh: one ruled cell per group (themes/nvh/bar/Bar.qml)
The strip of ruled `Part`s stays nvh's idiom; there are just fewer, wider cells.
- REC `Part`: always visible (see Layout 1).
- Sound: one `Part` (no `does`), `padL: 14; padR: 14`, holding two `Item`s, each `width: <its
  Row>.implicitWidth; height: bar.h` with its own `Hit`. Volume: Mono vol/mute, Pips, Cond (as now)
  under `Hit "volume"`. Brightness (`visible: Brightness.present`): Mono brt, Pips, Cond under
  `Hit "brightness"`. The two are 16 px apart (the Part's Row `spacing`, or a 16 px spacer).
- Power: one `Part { does: "power"; padL: 14; padR: 14 }`, holding: Mono `Stats.code` (`bar.ink`
  when `Stats.profile === 2`, else `bar.label`), Mono chg/bat, Pips, Cond percent, Mono the time
  (if any), Mono the graphics mode (as now). The temp/watts Mono and Cond go.
- Delete the stats `Part` and the old battery `Part`.

### w98: sunken status panels (themes/w98/bar/Bar.qml)
> 2026-12-19: superseded by w98's rev 3, an instrument console (specs/w98-bar.md); the groups and
> their clicks stay.
Each group sits in a Windows-98 status panel: a sunken box with the plate's own colour, like the
classic tray area. It is not a dark well.
- A new component `Box: Item`: 20 px high at y 2, a sunken `Bevel` (lo top/left, hi bottom/right:
  the way `Well` draws its bevel) and `Style.plate` fill (not `Style.ground`). Inside, a `Row` 6 px
  from each edge, `spacing: 8`, vertically centred, with `default property alias content`. Follow
  the `Well` component already in the file for the shape.
- Inside a Box the pips sit straight on the plate, without their own `Well` around them.
- REC `Seg`: always visible, with its groove (see Layout 1).
- Sound: one `Box`: [音, Pips, Num] in an `Item` under `Hit "volume"`, then [光, Pips, Num] in an
  `Item` under `Hit "brightness"` (`visible: Brightness.present`). The two halves are 12 px apart.
- Power: one `Box` under `Hit "power"`: 電 (alert while `bar.batLow`), Pips (low while
  `bar.batLow`), Num percent, Tele CHG/time (if any), Tele `Stats.code.toUpperCase()` (`Style.ink` in
  perf, else `Style.dim`), Tele the graphics mode (as now). Drop 力 and the temp/watts.
- Between the Boxes: 8 px of bare plate, with no grooves. Keep the groove before the themes button
  only if it still reads right; say which you chose.

### y2k: chrome capsules (themes/y2k/bar/Bar.qml)
Each group is the kit's chrome capsule: the segmented control `.seg` in ~/_dot/rice/theme-kit.html
l.526. Read it: a chrome gloss background (`--gl-chrome`), a 1 px `--chrome-3` border, fully round
ends.
- A new component `Capsule: Item`: 18 px high, vertically centred, `radius: 9`, the chrome gradient
  the bar already uses for its chrome surfaces (look for `chrome1`..`chrome4` gradients in the file,
  e.g. the themes button's hover) and a 1 px `Style.chrome3` border. Inside, a `Row` 8 px from each
  end, `spacing: 6`, with `default property alias content`.
- REC disc: always visible (see Layout 1).
- Sound: one `Capsule`: the 音 + antennas `Item` under `Hit "volume"`, then the sun + percent `Item`
  under `Hit "brightness"` (`visible: Brightness.present`).
- Power: one `Capsule` under `Hit "power"`: the bolt and `Stats.code` (as the stats item draws them
  now, without the temp/watts), the battery pictogram and percent (+ time), the graphics mode Text
  (as now).
- The bar's Row `spacing` between capsules: 6.

### simple: soft blocks (themes/simple/bar/, its own copy: decisions/001)
- Theme.qml: add `readonly property color well: Qt.rgba(text.r, text.g, text.b, 0.06)` (huewire's
  text, faded: decisions/002 allows that, as `hover` does).
- A group is a `Rectangle` (`radius: 4`, `color: Theme.well`, `height: bar.height - 6`, vertically
  centred) holding a `Row` of the group's Buttons. Groups are 8 px apart.
- REC Button: always visible (see Layout 1).
- Sound block: the volume Button and the brightness Button (as now).
- Power block: one Button. Label: the profile glyph and code (as the stats Button has), then the
  battery text and the graphics mode, as now. No temp or watts. Left: `bar.stats.toggle(…)`, middle:
  `Stats.next()`, right: `powerMenu(x)`.
- Menus: simple has no Desk and no Hit, so copy the five menus from shared/Desk.qml
  (`volumeMenu`, `brightnessMenu`, `powerMenu`, `clockMenu`, `groupMenu`) into Bar.qml as
  `function xMenu(x: real): void` beside `recMenu`, using simple's `menu.open(x, title, items, pick,
  here)` (look at simple's Menu.qml for what it takes). Then wire each right click:
  - volume Button right → `volumeMenu`; brightness → `brightnessMenu`; power → `powerMenu`;
  - the clock → `clockMenu`;
  - an app's icon, if simple's strip has app icons (if it has none, say so and skip).

  Simple's volume has its own code, not shared/Volume.qml, and **must not link Volume.qml**: Audio.qml
  has an inline component named `Volume`, and the two would clash. Build volumeMenu's outputs from
  what simple already has (Audio.qml's device list, its Easy Effects filter and its name shortening;
  `Pipewire.preferredDefaultAudioSink = n` to choose). `gfxMenu` goes: its rows
  are in powerMenu now. barMenu gains the row "recording tier: <tier> …", which opens `recMenu`.
- Remove the separate stats Button and the old battery Button.

## Rules
- Nothing moves while idle (AGENTS.md). Colours only from the theme's tokens. Tabs. Never declare a
  property with a FINAL Item property's name (`left`, `right`, `x`, `width`, `state`, …): Qt 6.12
  then refuses the whole bar.
- The file's top comment and the comments over the right side say the new layout.

## Done when
- `make check` passes.
- The lead's `tools/shots themes/<theme>` shows the right side as: REC's idle mark, two group blocks,
  the themes button, the tray.
