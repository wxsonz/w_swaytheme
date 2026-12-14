# Spec: w-98's bar, rev 2 (a bar of its own)

> 2026-12-14: the right side is now two sunken status panels, sound and power (specs/bar-groups.md);
> REC is always there, `録 REC` in dim while idle.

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
