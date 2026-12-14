# Spec: the launcher's form, per theme

The launchers were four small boxes (about 360 px) pinned near the screen's top: on a 2560x1440
screen they read as one dropdown menu in four skins (the owner, 2026-12-14: "it should aware of
the screen size ... each of the design could have it own way of this. instead of looking like a
dropdown"). Each theme now has its own form, sized from the screen. This replaces the launcher's
size and place in specs/host.md and the kit's launcher sizes; the type, colours and the kind of
motion stay each theme's own (keep them from the theme's present `host/Launcher.qml`).

## The part (shared/HostShell, done)
- `host.launchW`, `host.launchH`: the launcher's screen in px. Every size in a face comes from
  the unit `u = Math.max(14, Math.round(height / 72))` (20 px on a 1440 px high screen), never a
  bare pixel number (1 and 2 px lines and bevels excepted).
- A face may fill the screen: `implicitWidth: host?.launchW ?? 0`, `implicitHeight: host?.launchH
  ?? 0`, `edges: "top left"`, `margin: 0`, `marginTop: 0`. It then draws its own ground first
  (what the desktop looks like behind the launcher) with a `MouseArea` on it that calls
  `host.closeLauncher()`, then a `MouseArea` the size of its body that does nothing (a click on
  the body keeps it open), then the body.
- `readonly property int columns` on the face (default 1): with more than 1, ↑↓ move by a row
  of that many and ←→ by one (HostShell's keys).
- A body keeps its size while you type: nine slots always, the unused ones empty.
- Unchanged: `host.query`, `host.hits` (nine at most: `{ name, kind, icon, entry }`), `host.sel`,
  `host.total`, `host.opens` (+1 at each open: the opening motion), `host.launching`;
  `host.select(i)` on hover, `host.run(i)` on click. Icons: `IconImage { source: icon ?
  Quickshell.iconPath(icon, true) : "" }` (`import Quickshell.Widgets`).
- Worked example: themes/nvh/host/Launcher.qml.

## Per theme
### nvh: the whole screen, as a game's menu
The owner, 2026-12-14: a board in the middle was still a popup; "this kind of style they usually
just make the whole screen become its part": the list like a game's menu at one side, the keyword
big, as a background.
- **Ground:** the whole screen, `g1` at 93 %; a click on it closes.
- **The lean:** everything leans as the theme's slants do, 0.3 px to the left for each px down.
  `edge(y) = topX − 0.3 × y`, with `topX = width − max(30u, 36 % of the width)`, is the list
  panel's left side.
- **The big word:** what you typed (LINEUP at 10 % until you type), Archivo wide 900 italic,
  capitals, fitted to the field left of the panel (22u at most, 3u at least), paper at 24 %; a
  leaning signal block after it as the caret; in signal at 70 % on a miss. It kicks (scale 1.06 to
  1, 220 ms) at each key.
- **The corners:** top left the LINEUP tag on paper with "選手 <hits> / <total>"; bottom left the keys.
- **The panel:** right of `edge`, `g0`, opaque, with a signal stripe (1.1u) and a paper hairline
  along its edge; the pick's number (9u, in the line colour) in its top right corner.
- **The rows:** nine of 3.4u, centred down the screen, each starting where the edge is at its
  height (so they step left going down): number (wide italic 1.4u), name (condensed 900, 2.2u),
  kind at the right (mono 0.8u). The pick: a leaning paper slab from past the stripe to the
  screen's edge, its row pushed out 2u, its name 12 % bigger, its number in signal.
- **Motion:** smooth. Open (520 ms, out-expo): the ground fades, the panel sweeps in from the
  right, the rows slide in 30 ms apart, the word comes from the left. The pick's slab glides
  (240 ms) along the lean.

### w98: the terminal plate over the dithered desktop
The owner, 2026-12-14: the first redesign (a dialog with a RUN well, icons and OK / CANCEL
buttons) read as a find box and lost the terminal look of the launcher before it. That look is
back, at the new size and place: a prompt, a listing, no icons, no buttons, no wells.
- **Ground:** the desktop under the classic modal dither: `Image { anchors.fill: parent; fillMode:
  Image.Tile; smooth: false; opacity: 0.6; source: "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAQAAADYv8WvAAAAEklEQVQI12Ng+M/AwMDAwPAfAAkBAf+taq3NAAAAAElFTkSuQmCC" }` (a 2x2 tile, two
  black dots).
- **Body:** one plate (the raised bevel), centred across, its top at `(height − its height) ×
  0.4`. Width `Math.max(30 * u, Math.min(width − 4 * u, Math.round(width * 0.32)))`. Rows run the
  plate's full inner width (inside the bevel), text 0.9u in from each side. Top to bottom:
  1. the title row, 2.2u: 起 in the accent (DotGothic16, 1.2u), "LAUNCH" (the telop face, 1.0u,
     letter-spaced), and at the right "APPS <total>" (mono 0.8u dim); under it a 1 px rule in the
     bevel's dark colour with a 1 px light one beneath;
  2. the prompt row, 3u: `A:\>` in the accent, what was typed, the block caret (0.75u × 1.5u, in
     the ink, blinking in 1 s steps: a stepped Timer running only while the launcher is open), all
     DotGothic16 at 1.5u; at the right "<n> FILES" (mono 0.8u dim); the same double rule under it;
  3. 0.4u of space, then nine rows of 2.2u, then 0.4u of space. A row: ▶ at 0.9u (the pick only),
     the number 1–9 at 2u (mono 0.8u dim), the name at 3.2u (DotGothic16, 1.4u), the kind at the
     right (mono 0.8u, capitals, dim). The pick is in reverse video: the accent fill across the
     full inner width, its texts in the accent's text colour. A miss: "FILE NOT FOUND" in the
     caution colour in the first row. Slots past the hits stay empty;
  4. the double rule, then the footer, 2.2u (mono 0.8u): "↑↓ PICK   ⏎ RUN   1–9 QUICK   ESC
     CLOSE", the keys in the ink, the words dim.
- **Motion:** stepped: at each open the rows appear one more every 40 ms; the pick moves row by
  row with no glide.

### y2k: the keitai menu, a 3 x 3 grid
The owner, 2026-12-14, on the first build (a gunmetal window with a title bar and three dots, a
dark body, a mint LCD, dark tiles with hard shadows, lime number discs): the form is right, but
"everything look out of place like an old app ... better just be well in harmony". So: one
material and one colour family.
- `columns: 3`. Its unit is bigger than the others': `u = Math.max(14, Math.round(height / 52))`
  (28 px on a 1440 px high screen), since the grid is the whole face.
- **Colours:** sky only, with white outlines; the LCD (the sky's neighbour); pink for the pick
  and nothing else. No grey chrome, no lime, no second shadow. The shell is sky jelly: on a dark
  palette `mix(sky, #001133, 46 %)` at the top to `74 %` at the bottom with white text; on a light
  one `mix(sky, white, 62 %)` to `30 %` with deep sky ink.
- **Ground:** black at 38 % (the kit's only shade).
- **The shell:** one rounded body (radius 2u, 2 px white outline, the kit's one hard shadow 0.2u
  off, a sheen over its top third), centred across, its top at `(height − its height) × 0.42`,
  1.2u of padding. No title bar, no window dots. Top to bottom:
  1. the head, 1.6u: ✦ 検索 (0.9u) LAUNCH (Zen Dots 0.5u, 60 %), and "<total> APPS" at the right;
  2. the input: a round LCD (2.4u, fully rounded, 2 px white ring): what was typed (DotGothic16
     1.15u), the block caret (stepped, only while open), "<n> 件" at the right;
  3. the grid: 3 x 3 tiles of 6u, 0.8u apart, nine always. A tile: radius 1.3u, clear jelly (white
     at 20 % to 6 %; on a light palette 75 % to 40 %), 2 px white outline; the icon (2.1u) on a
     white bubble (3.3u, white to the sky's tint) so every app's icon sits on the same ground; the
     name under it (800, 0.62u); the key's digit at the top left (Zen Dots 0.6u, 60 %), no disc.
     An empty slot: a 1 px ring at 22 %. The pick: the pink jelly, white text, 6 % bigger, ✦ at
     its top right;
  4. a miss: 見つかりません over the empty grid;
  5. the soft keys (outlined capsules, no filled chips): ⏎ 起動, 1–9 直行, ←→↑↓ 移動, Esc 閉じる.
- **Motion:** stepped, the kit's pop: at each open the shell pops (scale .4, 1.1, .96, 1 at 45 ms
  each), then the tiles the same way one after another, 40 ms apart (a tile is not there, scale
  0, until its turn); a tile becomes the pick at once (no glide).

### simple: the same quiet box, bigger and placed by the screen
- Not full screen: `edges: "top"` (centred across), `marginTop: Math.round((host?.launchH ?? 0) *
  0.22)`, `implicitWidth: Math.max(28 * u, Math.min(w − 4 * u, Math.round(w * 0.3)))` with `w` =
  `host?.launchW ?? 0` and `u = Math.max(14, Math.round((host?.launchH ?? 0) / 72))`.
- Everything in it scales with u: the query row 2.2u high with its text at 0.95u (pixelSize, not
  pointSize); rows 1.9u with a 1.2u icon, the name at 0.8u, the kind at 0.65u; paddings in
  proportion (what is 26 px now is 1.9u, 16 px icons 1.2u, 10 px gaps 0.6u). Nine slots: the box
  keeps nine rows' height. No ground, no dimming. The motion as now.

## Done when
- `make check` passes.
- `tools/shots themes/<theme> <out>` prints `launcher host (1 2 10 Terminal)` and writes
  launcher.png (open, nothing typed: nine apps) and launcher-query.png ("te" typed: two hits). The
  lead looks at both.
