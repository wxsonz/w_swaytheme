# Spec: each theme's arrival after a switch

A theme switch happens under a picture of the old desktop (decisions/006). The new theme's panel
then takes that picture away, showing the new desktop. How it goes is the theme's own motion: its
`panel/Arrive.qml`. Asked by the owner on 2026-12-14: "they should have transition that respect
their design rather than just fade dissolve".

## The part (shared/PanelShell's `arrive`, done)
- `themes/<t>/panel/Arrive.qml`: an `Item` that PanelShell stretches over each screen. It is given:
  `property url picture` (the old desktop on this screen), `property real t: 0` (0..1, rising evenly
  in time), `property var theme: null` (the theme arrived in: `short`, `title`, ...).
- It publishes `readonly property int ms`: how long the arrival lasts. PanelShell runs `t` from 0
  to 1 in that time. The Item does its own steps or easing from `t`.
- At `t` 0 the picture covers the whole screen, untouched. At `t` 1 nothing of the Item shows.
- It may publish `readonly property real face` (0..1: the opacity of the panel's face, which sits
  top right over the arrival; without it the face fades in with `t`) and `faceScale` (default 1;
  the face scales from its top right corner).
- The panel's `shell.qml` names it: `arrive: Component { Arrive {} }` inside `PanelShell { }`, after
  `face`. A theme without one fades (simple).
- The picture is drawn with `Image { source: a.picture; cache: false }`. To show only a part of
  it, put the Image, shifted, inside an `Item { clip: true }` (a clip is a rectangle; hide a
  slanted or round edge under something opaque, as NVH's slab hides its cut).
- It may publish `readonly property int coverMs` (when the picture is wholly gone, if that is
  before `ms`: Neo-Y2K's 330 of 510) and take `property string note` / `word` (NVH's two lines on
  the slab). The lock uses all three (specs/lock.md): the same Arrive is its veil.
- Rules: colours only from `Style`; no timers, no animations of its own (`t` is the only clock);
  nothing takes clicks.
- Worked example: themes/nvh/panel/Arrive.qml (a leaning paper slab sweeps left to right, 700 ms,
  in-out cubic; the picture is clipped at the slab's middle; the face comes in the second half).

## Per theme
| Theme | Motion | From the kit |
|---|---|---|
| nvh (done) | the paper slab's sweep, the signal on its trailing edge, "KIT IN PLAY" and the theme's short name on it; smooth, 700 ms | the desk-switch takeover (specs/nvh.md "Desk switch"), all of NVH eased |
| w98 | **the stepped fold**: the picture is cut into rows 120 px high; each row folds away to the left in 6 steps, one step every 40 ms, the rows starting one after the other from the top, 40 ms apart. A row's shown width at step i (1..6) is `W − round(W × i / 6 / 8) × 8` px, as the kit's fold (W the screen's width; at step 6 it is 0). No easing: `step = floor(t × ms / 40)`, row r's own step is `step − r`, kept within 0..6. At a row's fold edge, while it is folding (its step 1..5), a 2 px line in `Style.ink` the row's height. `ms` = (rows + 6) × 40 with rows = `ceil(height / 120)` (1440 px: 18 steps, 720 ms). The face: `face` is 0 until the first rows are gone (`step >= 6`), then 1 (no fade: w-98 has none) | the task strip's fold (specs/w98.md "Demo (`#w98-fold`)": 6 steps of 40 ms, widths in 8 px cells, no easing curve) |
| y2k | **drop and pop**: the picture is cut into 8 equal columns; column j starts at j × 30 ms and drops in three frames of 40 ms: at frame i (1..3) it is moved down `i × 24` px, squashed to `scaleY: 1 − i × 0.25` from its bottom edge, at `opacity: 1 − i / 3` (gone at frame 3). Stepped, not eased: column j's frame is `floor((t × ms − j × 30) / 40)` kept within 0..3. After the last column is gone (at 330 ms) the face pops: `faceScale` .4, 1.1, .96, 1 for 45 ms each, `face` 0 before the pop and 1 from its first frame. `ms` = 330 + 180 = 510 | the desk switch (specs/y2k.md "desk switch (drop and pop)": 30 ms stagger, 40 ms drop frames, scale .4 → 1.1 → .96 → 1 at 45 ms) |
| simple | none: PanelShell's fade | - |

## Done when
- `make check` passes.
- `tools/shots themes/<theme> <out>` writes `arrive-25.png`, `arrive-50.png` and `arrive-75.png`:
  the arrival held at those three points, the old desktop shown in negative (light) so what is
  left of it is plain to see. They must match the motion above at t = .25, .5, .75 (the lead looks).
