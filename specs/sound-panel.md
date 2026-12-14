# Spec: the sound panel, a face per theme

Asked on 2026-12-14. The owner found the panel under the volume outdated: one generic KDE-like list
for every theme, with outputs, inputs, then every audio stream as its own row (three Zen tabs, three
rows), and no brightness although the bar's sound group holds both. They chose a **sound & light**
panel, drawn by **each theme in its own look**, from the kit's audio popups.

## What is shared (done)
- `shared/AudioPanel.qml`: the layer (opens under the group, a click outside or Esc closes it, IPC
  `audio-<output> toggle`), and while open it tracks every audio node so the levels are live.
  It shows the theme's **`bar/Sound.qml`**, which draws everything, frame included.
- A left click on volume **or** brightness opens it (shared/Hit.qml; the 100/70 % toggle moved to
  brightness's middle click).
- Data (shared/CONTRACT.md):
  - `Volume`: `value`, `muted`, `set(v)`, `toggleMute()`, `sink`, `sinks`, `choose(n)`, `short(n)`;
    the mic `source`, `sources`, `chooseSource(n)`; per node `level(n)`, `isMuted(n)`, `setLevel(n,
    v)`, `muteNode(n)`; `apps` (one per app: `{name, icon, media, nodes}`), `setApp(a, v)`,
    `muteApp(a)`.
  - `Brightness`: `present`, `percent`, `set(p)` (a drag asking the same level twice starts nothing).
  - `Slide` (shared/Slide.qml): lay it over a track to make it a slider:
    `Slide { value: Volume.value; set: v => Volume.set(v) }` (press, drag, wheel 5 %).

## Sound.qml (every theme on shared/Bars: nvh, w98, y2k)
`themes/<t>/bar/Sound.qml`, an `Item` with `required property var panel` (the AudioPanel: `close()`).
Its `implicitWidth` and `implicitHeight` size the panel. It holds, in this order:
1. **The head**, in the theme's idiom (below).
2. **Light**: one level row for brightness, only while `Brightness.present`: the theme's label, the
   theme's track with `Slide { value: Brightness.percent / 100; set: v => Brightness.set(Math.round(v * 100)) }`
   over it, the number (percent).
3. **Output**, as KDE's applet does it (the owner's ask, 2026-12-14: a quick switch when there are
   several): for **each** `Volume.sinks` entry, a device row (`Volume.short(n)`; the default, `n ===
   Volume.sink`, marked in the theme's idiom; a click on another calls `Volume.choose(n)`) and under it
   **its own level row**: the theme's label (a click mutes that device: `Volume.muteNode(n)`; muted:
   the label says so, the track and number dim), the track with `Slide { value: Volume.level(n); set:
   v => Volume.setLevel(n, v) }`, the number. There is no separate master volume row: the default
   device's slider is the volume (the bar's own scroll still sets it).
4. **Mic**: the same for **each** `Volume.sources` entry (the default `Volume.source`, choose with
   `Volume.chooseSource(n)`), each with its own level row.
5. **Apps**: only while `Volume.apps.length > 0`. One row per app: its icon (`a.icon`, 16 px,
   `IconImage`), its name and ` ×N` when it has more than one stream, the first stream's title
   (`a.media`, dim, elided, only when it differs from the name), then a level: the track with
   `Slide { value: Volume.level(a.nodes[0]); set: v => Volume.setApp(a, v) }` and the number; a click
   on the icon or name mutes it (`Volume.muteApp(a)`; muted is `Volume.isMuted(a.nodes[0])`). At
   most **6** apps: past that, one dim line "+N more".

Section heads (Output, Mic, Apps) and the head's words follow the theme's language: Japanese with a
small English line in y2k, kanji marks in w98, mono caps in nvh.

Rules:
- Nothing moves while idle: no animation, no timer. A hover look is allowed (it changes only while
  the pointer moves).
- Colours only from the theme's Style tokens (decisions/002). Sizes, type and corners from the kit's
  CSS for the style (~/_dot/rice/theme-kit.html; line numbers below). Read it.
- Tabs. Every file starts with 1–3 lines saying what it does. Never declare a property with a FINAL
  Item property's name (`left`, `right`, `x`, `width`, `state`, …): Qt 6.12 refuses the whole bar.
- The face's controls take their clicks. The AudioPanel already swallows clicks elsewhere inside.

## Per theme
### w98: the 音 Audio plate (kit l.1291-1295, CSS l.52-144; the bar's parts in themes/w98/bar/Bar.qml)
- Width **360**. A `.plate`: `Style.plate` fill with a raised `Bevel` (shared/Bevel.qml, as the bar uses).
- Head (`.t`, 24 px): the kanji 音 (DotGothic16 16 px, `Style.dim`), "Audio" (Telop, Barlow
  Condensed 700, as the bar's `Telop`), and at the right an id in the Tele face ("PW · 3 APPS": the
  number of apps).
- Levels as **Win98 trackbars**: a sunken groove 4 px high (lo top/left, hi bottom/right) across the
  track, the part up to the level filled with `Style.accent`, and a raised thumb 10 × 18 (plate2
  fill, raised Bevel) at the level. Label in Tele ("VOL", "MUTE" when muted, "BRT", "MIC"), the
  number in the bar's `Num` face. Rows 24 px, 8 px grid.
- Device rows 20 px: the default **reversed** (accent fill, `Style.accentText` or the colour the
  bar's pressed button uses for its text, "▶ " before the name, padding 8), the others padded 24 at
  the left. A hover on a row: the plate2 fill.
- Section heads: Tele dim caps ("OUTPUT", "MIC", "APPS") with a 2 px groove line after (lo then hi),
  as the bar's `Groove` turned flat.
- Apps: the kit's 16 px icon box (`.ico`, plate2) holding the icon, the name in DotGothic16, the
  title dim in Tele; the trackbar under it.

### y2k: the 音声出力 window (kit l.1842-1844 and the OSD l.1838; CSS .win l.268-275, .opt l.295-297, .vol l.298-300)
- Width **350**. `.win`: the bezel fill (Style has no `bezel`: draw the window frame the way the y2k
  theme panel or launcher already draws a kit `.win`, themes/y2k/panel/ and host/Launcher.qml), radius 14, padding 4, a 1 px `chrome4` border, the drop
  (3 px down-right, no blur, as Feed.qml's bubble draws it). `.tb`: the title "音声出力" (800 15 px
  `Style.round`), the small "AUDIO OUT" (9 px `Style.zen`, `chrome4`, letter-spaced), the three dots
  at the right. `.bd`: `Style.paper`, radius 10, a 1 px `chrome3` border, padding 8 10.
- Levels as the kit's `.vol`: the label (800 12 px round: "音量", "消音" when muted, "明るさ", "マイク"),
  a track 10 px high, radius 5, a 1 px `chrome3` border, the fill a gel (lime for volume, yellow for
  brightness, sky for the mic): Style's `limeCs` and `skyCs` four-stop lists, drawn as the bar draws
  its jellies. There is no `yellowCs`: add one to themes/y2k/bar/Style.qml from `Style.yellow`, built
  the way `limeCs` is. Then the number.
- Device rows as `.opt`: 30 px, radius 15, 800 14 px round. The default is `.opt.s`: the sky gel
  fill and white text, with "◆ " before the name. The others are plain ink. Each row's small English
  line: "OUTPUT"/"INPUT" in 8 px zen.
- Section heads: "出力 OUTPUT", "マイク MIC", "アプリ APPS": the Japanese 800 12 px round in ink,
  the English 8 px zen `chrome4`.
- Apps: the icon in a 20 px white disc (as the bar's tray balls), the name 800 13 px, the title in
  `chrome4` 11 px, the `.vol` track.

### nvh: the AUDIO OUT card (kit .card l.706-711, the head-to-head l.2283-2287; the bar's parts in themes/nvh/bar/Bar.qml)
- Width **380**. A `.card`: the paper fill (the bar's Style paper and ink tokens), square corners.
  Head (`.hd`): 30 px, the ink band with paper text: "AUDIO OUT" in the Archivo heavy face (as the
  bar's `Cond`), and at the right Mono "PW · 3 APPS" (paper at 70 %).
- Levels as the card's `.segbar`: 20 segments, each 8 × 10 with 2 px gaps, on in ink, off in ink at
  15 % over paper. Mono label at the left ("VOL", "MUTE", "BRT", "MIC"), the number at the right in
  the Archivo heavy face (`Cond`).
- Device rows 24 px in Mono caps: the default is an **ink band with paper text** and "▶ "; the others
  ink on paper. Hover: ink at 8 %.
- Section heads: Mono 9 px, `dim`, with a 1 px ink rule under.
- Apps: the icon 16 px, the name in Mono caps, the title in Mono dim, the segbar.
- No motion at all (nvh's held poses are for the bar's switches, not this panel).

### simple: its own Audio.qml (decisions/001)
simple has no shared Bars: restyle **themes/simple/bar/Audio.qml** in place, keeping its window,
its IPC and its positioning code. Clean, KDE-like, as now, but in the new order: levels (volume +
brightness, brightness through the link Brightness.qml already there), outputs, the mic, apps merged
per app (do the merge in Audio.qml itself, as `Volume.apps` does in shared/Volume.qml: copy that
code), with at most 6 apps and "+N more". Theme colours only (Theme.qml). In simple's Bar.qml,
a left click on brightness opens this panel too (as volume's left click does), and the 100/70 %
toggle moves to its middle click.

## Done when
- `make check` passes.
- The lead's `tools/shots themes/<theme>` writes audio.png showing the panel in the theme's look.
  The test sway has no real audio devices, so it shows the levels and empty or near-empty lists.
