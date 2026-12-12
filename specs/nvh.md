# NVH × Sportsbrut: build spec

What does each part of the NVH × Sportsbrut theme look like and move like, in numbers?

The style, from the kit's lede (K l.1642): "A broadcast toolkit for one desktop. Neo-Vectorheart gives the 45° marks and the hard contrast; the rest is read from how esports and sports broadcasts are actually built: a scoreboard bar, a timing tower for windows, a killfeed for notifications, lower-third straps, takeovers framed in type, four stages that re-colour everything, and motion that lands in four held poses."

**Sources.** K = `~/_dot/rice/theme-kit.html` (read only, REV 0.4). Line numbers are K's. Selectors are `.kit-nvh …`: one nested CSS block (l.573–940) plus stage rules (l.942–984). Page markup l.1637–2068; script l.2069–2423. Not in K: **not in the kit**. My own values: **proposal**.

---

## Type

Families (`--arch`, `--mono`, `--dot` at K l.577; Google link K l.7):

- **Archivo** (`--arch`, `"Archivo","Arial Narrow",sans-serif`): all display text. Loaded with `wdth` 62..125, `wght` 400..900, italic.
- **Share Tech Mono** (`--mono`): labels, strips, corner data, tables.
- **DotGothic16** (`--dot`): one line only, `.ticket .msg`.
- Not used by NVH, though the page link loads them (K l.7): Michroma, Zen Dots, Barlow Condensed, M PLUS Rounded 1c, Hachi Maru Pop.
- Installed here: none of the three (`fc-list`); `fc-match` falls back to Noto Sans. No render was checked.

Width: `.xw` = `font-stretch:125%` + weight 900 + italic + uppercase (K l.582). `.xc` = `font-stretch:62%` + weight 900 + uppercase (K l.583). Plain text = width 100.

Roles (size in px unless noted; "xw"/"xc" = the class the markup adds):

| Role | Family, width, weight, italic | Size, tracking | Selector (K line) |
|---|---|---|---|
| base | Archivo 100, 400 | 15px / 1.55 | `.kit-nvh` l.579 |
| mono label | Mono, 400 | 11px / 1.3, .06em, upper | `.mono` l.585 |
| vertical strip | Mono, 400 | 10px / 1, .2em, upper | `.vstrip` l.586 |
| corner data | Mono, 400 | 10px / 1.5, .12em, upper | `.cm` l.661 |
| bar cell label | Archivo 62, 900 | 17px, .02em, upper | `.cell b` l.629 |
| bar cell index, desk label | Mono | 9px, .08em | `.cell i` l.628, `.desk i` l.623 |
| desk number | Archivo 125 (xw), 900, italic | 19px / 24 | `.desk b` l.624 |
| clock | Archivo 125 (xw), 900, italic | 18px | `.bug .t` l.636 |
| stat value | Archivo 62, 900 | 17px | `.stat b` l.639 |
| ON AIR | Archivo 62, 900 | 15px, .08em | `.air` l.642 |
| tower header | Archivo 125 (xw), 900, italic | 15px | `.tower .th b` l.670 |
| tower place / code | Archivo 125 / 62, 900 | 14px / 17px | `.tower .r .p` l.672, `.cd` l.674 |
| tower name / gap | Mono | 10px / 11px | `.tower .r .nm` l.675, `.gap` l.676 |
| feed code / text | Archivo 62, 900 | 15px | `.kfeed .row .cd` l.685, `.tx` l.686 |
| feed message | Archivo 62, 500 | inherit | `.kfeed .row .tx span` l.688 |
| feed time, held count | Mono | 10px / 11px | `.kfeed .row .t` l.689, `.held` l.692 |
| strap number | Archivo 125 (xw), 900, italic | 34px / 1 | `.strap .pos` l.696 |
| strap name | Archivo 62, 900 | 26px / 1 (18px `.ol`) | `.strap .nm` l.699 |
| strap sub bar | Mono | 10px, .06em, upper | `.strap .sub` l.702 |
| ticket who | Archivo 125 (xw), 900, italic | 28px / 1 (20px `.ol`) | `.ticket .who` l.736 |
| ticket fields | Archivo 62, 900 / Mono 8px label | 16px / 1.1 | `.ticket .fields b` l.741, `small` l.740 |
| ticket message | DotGothic16 | 16px / 20px | `.ticket .msg` l.742 |
| wall alert big / repeats | Archivo 125 (xw) italic / 62 | 22px / 24px | `.wallert .big` l.764, `.rep` l.765 |
| lineup number / label | Archivo 125 (xw) italic / 62 | 15px / 18px | `.lineup .r i` l.725, `b` l.726 |
| lineup key hint | Mono | 10px | `.lineup .r kbd` l.727 |
| calendar title | Archivo 125 (xw) italic | 20px | `.card .hd b` l.708 |
| calendar month wall | Archivo 62 | 34px / .84 | `.cal .wall` l.713 |
| calendar table | Archivo 100, 700, tabular | 15px / 26px | `.cal table` l.715 |
| calendar heads | Mono | 9px / 18px, .06em | `.cal th` l.716 |
| head-to-head labels / bars | Archivo 62, 900 / Mono | 16px / 11px | `.vs b` l.900, `.vs` l.898 |
| lock echo | Archivo 62, 900 | 230px / .8 (0.74^i steps) | `.lock .echo` l.820–821, `.echo` l.591 |
| lock weekday / date | Archivo 125 (xw) italic | 46px / 1, 118px / .85 | `.lock .rt .d1` l.823, `.d2` l.824 |
| footer row label / value | Mono 10px .08em / Archivo 62 17px | 1.4 / 1.1 | `.metarow span` l.827, `b` l.829 |
| desk switch band | Archivo 62 | `--fs` 72px (demo 34px), `--bh` = .8 × `--fs` | `.frame .fw` l.781, `--fs` l.780, l.915 |
| desk switch number / name | Archivo 125 (xw) italic / 62 | 150px / .9 (demo 56px); 38px (demo 16px) | `.frame .ctr .big` l.789, `.nmx` l.790 |
| roster head | Archivo 62 | 46px / .84 | `.roster .head .wall` l.798 |
| roster card number / name / list | Archivo 125 italic / 62 / Mono | 52px / .9, 20px / 1.1, 10px / 1.5 | `.dc .num` l.803, `.nm` l.804, `ul` l.805 |
| roster card footer, keys | Mono | 9px; inherit | `.dc .ft .mono` l.808, `.keys` l.814 |
| countdown number / unit / colon | Archivo 125 italic / Mono 9px .1em / Archivo 100 900 40px | 58px / .95 | `.count .u b` l.881, `small` l.882, `>i` l.883 |
| roll digits | Archivo 125 (xw) italic | font-size set per use | `.roll` l.901 |
| spec label title / rows / values | Archivo 62 30px / 100 700 14px / 62 900 16px | - | `.spl .h` l.769, `.r` l.771, `.r b` l.772 |
| player slab / title / values | Archivo 125 italic / 62 / 62 | 62px / 30px / 18px | `.player .slab b` l.751, `.tt` l.756, `.row3 b` l.760 |
| leaderboard rank / name | Archivo 125 italic / 62 | 18px / 16px | `.lb td.rk` l.895, `td.nm` l.896 |
| double rule | Archivo 125 italic | 22px | `.dbl b` l.872 |
| crosshair, terminal | Mono | 14px; 13px / 20px | `.plus` l.655, `.term` l.657 |
| ghost number | Archivo 125 italic, outline | 430px | `.wpnum` l.660 |

Page-only type (the kit's sections, not the desktop): h2 40px, h3 18px, lede 15px, notes 12px.

---

## Colour roles

Inputs: the palette block `[data-pal=spacegray]` (K l.15): `--kbg #233`, `--kfg #eee`, `--kmut #999`, `--k1 #b55`. The style reads only these four of the 16 `--k*` values (grep). Mapping to huewire: **not in the kit** (PLAN question 4).

Fixed in `.kit-nvh` (K l.574–578):
- `--P: color-mix(in oklab,var(--kfg),#fff 62%)` (paper)
- `--K: color-mix(in oklab,var(--kbg) 25%,#000)` (ink)
- `--red: oklch(from var(--k1) clamp(.56, calc(l + .04), .66) calc(c * 2) h)` (signal, the only hue)
- `--grain`: SVG fractal-noise tile, alpha .07, under every ground (l.578). Static.

Stage variables (K l.943–971). Play is the default; `data-stage` on the root (l.1637) is set by the STAGE buttons (l.1646–1648):

| Role | play (l.943–951) | focus (l.953–955) | live (l.956–961) | day (l.963–970) |
|---|---|---|---|---|
| `--sig` | `var(--red)` | `color-mix(in oklab,var(--kmut),var(--fg) 20%)` | red (unchanged) | `var(--red)` |
| `--g0` ground | `color-mix(in oklab,var(--kbg) 32%,#000)` | - | `oklch(from var(--red) .17 calc(c * .45) h)` | `color-mix(in oklab,var(--P),var(--kmut) 9%)` |
| `--g1` cards | `color-mix(in oklab,var(--kbg) 58%,#000)` | - | `oklch(from var(--red) .22 calc(c * .5) h)` | `color-mix(in oklab,var(--P),var(--kmut) 20%)` |
| `--line` rules | `color-mix(in oklab,var(--kfg) 26%,var(--g0))` | - | `oklch(from var(--red) .4 calc(c * .55) h)` | `color-mix(in oklab,var(--K) 34%,var(--g0))` |
| `--faint` grid | `color-mix(in oklab,var(--kfg) 12%,var(--g0))` | - | `oklch(from var(--red) .27 calc(c * .45) h)` | `color-mix(in oklab,var(--K) 11%,var(--g0))` |
| `--fg` text | `color-mix(in oklab,var(--kfg),#fff 45%)` | - | - | `var(--K)` |
| `--dim` labels | `var(--kmut)` | - | `oklch(from var(--red) .72 calc(c * .3) h)` | `color-mix(in oklab,var(--K) 62%,var(--g0))` |
| `--paper` / `--ink` | `var(--P)` / `var(--K)` | - | - | `var(--K)` / `var(--P)` |
| `--on-sig` | `#fff` | `var(--K)` | `#fff` | `#fff` |

"-" = unchanged from play.

Stage meaning (K Stages section, l.1840–1856, the kit's words):
- **Play**: "Normal. Black ground, paper focus, red only for live and urgent."
- **Focus**: "Do-not-disturb. No signal colour, nothing blinks, the killfeed folds into a held count." `--sig` turns grey, not removed (l.954). Killfeed rows hide, held count shows (l.980–981). All animation off (l.983).
- **Live**: "Recording or sharing the screen. The bar itself goes red with ON AIR and the ground turns deep red." ON AIR shows (l.974), bar fills with `--sig` (l.975), children get a 35% `--on-sig` rule (l.976), urgent cell goes ink on paper (l.979).
- **Day**: "Light ground for bright rooms and the lock screen. Paper and ink swap; focus becomes a black block." The lock is always day (K l.1753).

Use (K l.1861–1866): paper = you are here; signal = live or wants you; outline = asleep.

---

## Bar

K scene 1 (l.1653–1715). Bar row `.bar` (l.620): height 24px, flex, ground `--g0`, bottom rule 1px `--line`; every child gets a right rule 1px `--line` (l.621).

- **Desk block** `.desk` (l.622–624): padding 0 18px 0 8px, gap 6px, paper fill, ink text. Shape `clip-path: polygon(0 0,100% 0,calc(100% - 12px) 100%,0 100%)` (12px slant). Label 9px mono; number 19px / 24px xw. Markup "DESK 06".
- **Desk map** `.map` (l.625–626): grid 5 columns × 4px, gap 1px, padding 0 10px 0 4px. 25 `i` cells 4 × 3px, `--faint`; `.w` (dim) for used desks; `.h` (paper) for the current one (script l.2133–2134).
- **Task cells** `.cell` (l.627–633): padding 0 12px, gap 6px, flex centred. Index 9px mono, label 17px condensed.
  - Normal: text `--fg`.
  - Focused `.cell.f` (l.630): paper fill, ink text, `clip-path: polygon(0 0,calc(100% - 8px) 0,100% 8px,100% 100%,0 100%)` (8px 45° corner).
  - Asleep `.cell.m` (l.631): label outline, 1px `--fg` stroke.
  - Urgent `.cell.u` (l.632–633): `--sig` fill, `--on-sig` text, "!" 17px blinking.
- **Clock** `.bug` (l.634–636): centred at top, height 24px. Parts `.bug>span` (padding 0 10px, right rule) and `.bug .t` (paper fill, ink text, 18px, padding 0 14px). Text `HH:MM` from `data-clock`; date `data-date="nvh"` = "WED 12.12" (script l.2238). Updates by `setInterval(tick, 30000)` (script l.2250); see UNSURE.
- **Volume and battery** `.stat` (l.638–640): flex, gap 6px, padding 0 10px. Label mono 9px dim; value 17px condensed. Pips `.pips` (l.643): 10 × `i` 3 × 10px, gap 1px, faint; `.on` = `--fg`. Markup: VOL 4 pips "40", BAT 8 pips "82" (K l.1663–1667). `.pips.low` = `--sig` (l.643), not used in the markup.
- **Record** `.rec` (l.641): `--sig` text, "● " blinking. Text "REC".
- **ON AIR** `.air` (l.642): hidden; shown in the live stage only (l.974). Padding 0 12px, paper fill, ink text, 15px condensed, .08em. Text "● ON AIR".
- **Tray** `.tray` (l.644): gap 4px, padding 0 8px, two 14 × 14px `--faint` squares.
- **Timing tower** `.tower` (l.668–680), the window list (K "Parts" l.1933): width 214px, background `--g0` 92%, border 1px `--line`.
  - Header `.th`: 26px tall, padding 0 8px, paper fill, ink text; title 15px xw.
  - Row `.r` (l.671): 26px tall, padding 0 8px 0 6px, top rule `--line`, grid `22px 3px 34px 1fr auto`, gap 0 7px. Place `.p` (14px italic, dim), tick `.tk` (3 × 16px `--line`), code `.cd` (17px condensed), name `.nm` (10px mono, ellipsis, upper), gap `.gap` (11px mono, `--fg`: "FOCUS", "+12s").
  - `.r.lead` (l.677): fill `--g1`, tick paper, place `--fg`. Focused window.
  - `.r.u` (l.678): tick and gap `--sig`. Urgent.
  - `.r.m` (l.679): code outline. Hidden.
  - Footer `.tf` (l.680): padding 4px 8px, top rule, mono 9px, .06em. Text "GAP = SINCE FOCUS · OUTLINE = HIDDEN".
  - Order: focus order (K l.667). Motion: **not in the kit**.

---

## Popups

- **Lineup menu**: see Launcher.
- **Fixtures calendar** `.cal` (l.712–721), markup `class="card cal"` (K l.1992–1997). Card = paper fill, ink text (`.card` l.706). Width 300px.
  - Head `.card .hd` (l.707): 30px tall, ink fill, paper text, padding 0 10px. Title 20px xw; date `data-date="ym2"` ("2026.12") mono right.
  - Month wall `.cal .wall` (l.713–714): padding 6px 10px 2px, 34px / .84, overflow hidden; `data-wall="#MONTH#|3|1|-1"`: three rows, row 1 solid, others outline; even rows indented -.45em.
  - Table `.cal table` (l.715): arch 700 15px / 26px, centred, tabular. Heads (l.716) mono 9px / 18px .06em, ink 60%, bottom rule ink. `.sat`/`.sun` = `--sig` (l.718). Cells: top rule ink 14% (l.717); `.o` outside month ink 25% (l.719); `.t` today: ink fill, paper text, 900 (l.720). Monday first (`data-cal="mon"`).
  - Footer `.cal .ft` (l.721): padding 4px 10px 6px, top rule ink. Text "WK50" and "暦 CALENDAR".
  - Motion: **not in the kit**.
- **Head-to-head audio** `.vs` (l.898–900), K "Head to head · audio out" (l.1960–1965): grid `1fr auto 1fr`, gap 8px 10px, mono 11px.
  - Left bars `.vs .l i` (l.899): 10px tall, paper fill, right-aligned. Right bars `.vs .r i`: `--line`.
  - Centre label `.vs b` (l.900): arch 900 16px, 62 width, min-width 64px. Rows VOLUME, BASS, BALANCE; headers SPEAKERS / HEADPHONES. Bar widths are inline %.
  - Frame `.demo` (l.890): fill `--g1`, border 1px `--line`, padding 16px.
  - Motion: **not in the kit**.

---

## Lock

K scene 4 (l.1753–1764), markup `class="screen bp day"`. The kit's lock is a 16:9 model; **proposal**: use the monitor's size.

- Ground `.screen.bp` (l.651–654): grain, 6-column grid of 1px `--line`, 12px grid of 1px `--faint`, `--g0`. All of it is day stage.
- **Echo** `.lock .echo` (l.820–821, `.echo` l.591): left 30px, top 26px, 230px, line-height .8. Four lines at 0.74^i × 230 = 230, 170, 126, 93 px (script l.2206). First `--fg` solid, others outline. Text `data-clock`.
- **Right block** `.lock .rt` (l.822–825): right 44px, top 40px, right-aligned, gap 6px.
  - Label mono 11px dim "W-98 // LOCKED // DESK 06".
  - Weekday `.d1` 46px xw (`data-date="wday"`, script l.2241). Date `.d2` 118px / .85 xw (`data-date="dm"`).
  - Password strap, margin-top 26px (l.825): "PW" pos, "Unlock Desk 06" name, sub "PASSWORD ▸ ●●●●●●" + "ENTER". Strap values: see Now playing.
- **Footer row** `.metarow` (l.826–829): absolute bottom, full width, six columns, top rule `--line`, fill `--g0`. Cell padding 6px 10px 8px, right rule `--line`. Label mono 10px / 1.4 .08em dim; value 17px condensed `--fg`, .02em. Values: "Locked", "06 _dot", "home 5G", "82% · 3:10", WEEK, DATE.
- Motion: **not in the kit**.

---

## Notifications

**Killfeed** `.kfeed` (l.683–692), scene 1 at right 34px, top 40px (K l.1688), Parts demo (l.1939–1945).
- Width 340px; grid, gap 3px, newest on top.
- Row `.kfeed .row` (l.684): 26px tall, fill `--g0` 90%, border 1px `--line`, flex.
  - Code `.cd` (l.685): 44px wide, paper fill, ink text, 15px condensed.
  - Text `.tx` (l.686–688): padding 0 8px, gap 7px, 15px condensed upper, nowrap, clipped. "▸" dim; message weight 500, `--fg` 75%.
  - Time `.t` (l.689): mono 10px dim, padding 0 8px.
- `.row.u` (l.690): code `--sig` / `--on-sig`; time `--sig`. Urgent.
- `.row.inv` (l.691): paper fill, ink text (one hold, reactive move).
- `.held` (l.692): hidden; shown in focus stage (l.981). 26px tall, padding 0 10px, dashed border 1px `--line`, mono 11px dim, right-aligned. Text "3 HELD · FOCUS STAGE".
- Row count: K l.1945 says "four rows at most, each leaves after 8 s"; the script keeps three (see UNSURE).

**Ticket** `.ticket` (l.731–748), markup `class="card ticket"` (scene 1 l.1694–1702; Parts l.1974–1981).
- Width 380px; grid `1fr 64px`; card (paper fill, ink text).
- Top bar `.top2` (l.733–734): 26px, padding 0 12px, bottom rule 1px ink. Mono 10px. Status `.in` = `--sig`.
- Title `.who` (l.736–737): 28px xw, padding 6px 12px 2px, gap 10px; `.ol` 20px.
- Fields `.fields` (l.738–741): four columns, margin 6px 12px 0, top and left rules ink; each cell padding 2px 6px 3px, right and bottom rules ink. Label 8px mono .08em; value 16px / 1.1 condensed.
- Message `.msg` (l.742): padding 8px 12px 0, DotGothic16 16px / 20px.
- Stub `.stub` (l.743–747): left dashed 2px ink, padding 10px 0. Two notches 16px circles at left -9px, fill `--g0`, top -8px and bottom -8px. Barcode 44 × 56px.
- Motion: **not in the kit**.

**Wall alert** `.wallert` (l.762–766), scene 1 bottom full width (l.1709–1712).
- Height 34px, fill `--sig`, text `--on-sig`, overflow hidden, nowrap.
- `.big` (l.764): fill `--K`, text `--P`, 22px xw, padding 0 22px 0 12px, clip `polygon(0 0,100% 0,calc(100% - 16px) 100%,0 100%)` (16px slant).
- `.rep` (l.765–766): gap 14px, padding-left 10px, 24px condensed; solid words and `.ol` outline words alternate. Cropped by the strip, never shrunk.
- Focus stage hides outline words (l.982). No CSS animation. Rule: "no looping tickers unless an alert is up" (K l.2061).

---

## Launcher

**Not in the kit as a launcher.** The kit's menu is the lineup (K l.1681–1687 scene 1, l.1988–1991 Parts "Lineup · menu"). **proposal**: the launcher uses this menu look.

`.lineup` (l.722–730): width 236px, fill `--g0`, border 1px `--line`.
- Row `.lineup .r` (l.723–724): 30px tall, gap 10px, padding 0 10px, bottom rule 1px `--line` (none on last).
  - Number `i` (l.725): 15px wide xw, width 22px, dim.
  - Label `b` (l.726): 18px condensed upper.
  - Key `kbd` (l.727): margin-left auto, mono 10px dim.
- Selected `.r.s` (l.728): paper fill, ink text, `transform: translateX(10px)`, clip `polygon(0 0,calc(100% - 10px) 0,100% 10px,100% 100%,0 100%)` (10px corner).
- Close `.r.x b` (l.729): `--sig`.
- Separator `.r.sep` (l.730): 6px tall, `repeating-linear-gradient(90deg, --line 0 2px, transparent 2px 6px)`.
- Entries: "01 Minimize M-PGDN", "02 Fullscreen M-F", "03 Move to ▸", sep, "✕ Close M-Q".
- Motion: up-tempo "menus open" (K l.2011 recipe). No lineup demo: **not in the kit** in code.

---

## Window look

**Not in the kit**: window border width, gaps, title bars, window colours. The kit's focus mark, "45° corner · focus only" (K l.1900, `.cutbox` 110 × 70, 22px cut):
- Focused cell: 8px cut (l.630). Focused roster card: 18px cut (l.809). Selected menu row: 10px cut (l.728). Desk block: 12px slant (l.622). Lead tower row: `--g1` fill, paper tick (l.677).
- Rule (K l.1921): "45° is the only angle: the focused cut, the chevron, the split. Everything else is square."
- **proposal** for window frames: a 45° cut on the focused window's corner only. No border role is given for it.
- Hidden windows: outline (`.r.m`, l.679). Urgent: `--sig` (`.r.u`, l.678).

---

## Desk switch

K scene 2 (l.1716–1730), "L2 takeover · on screen for 600 ms, then gone". Markup `class="frame xc" data-frame="_dot ✕ desk 06 ✕ "`.

- Frame `.frame` (l.780): absolute, `inset: 24px 0 0` (bar stays), overflow hidden, `--fs: 72px`, `--bh: calc(var(--fs) * .8)` (57.6px).
- Bands `.fw` (l.781–786), text repeated 14× (script l.2203–2204), 72px line-height .8:
  - `.t` top, `.b` bottom (rotated 180°), height `--bh`.
  - `.r` right, `.l` left: vertical writing, width `--bh`, outline text (1px `--fg` stroke); `.l` rotated 180°.
- Rays `svg.lines` (l.787; script l.2207–2212): 32 lines radius 22 → 75 of 100, 1px non-scaling, `--faint`.
- Centre `.frame .ctr` (l.788–791): absolute centre, fill `--g0`, padding 10px 26px 14px, 1px `--line` outline.
  - "DESK" mono label. Number `.big` 150px / .9 xw "06". Name `.nmx` 38px / 1, padding 2px 12px, paper fill, ink text, "_dot". Foot mono "3 WINDOWS · GHO GHO ZEN".
- Corners `.frame .cm` (l.792–793): at `calc(var(--bh) + 14px)` / `+12px` from the edges. "FROM 04 SPOTIFY", date and clock, "W-98", "TO 06 / 10".
- Demo `#nvh-switch` (l.915–918): `--fs` 34px; centre padding 4px 14px 6px; `.big` 56px; `.nmx` 16px.
- Motion: see Motion rules (ambient desk switch, about 450 ms).

---

## Focus

K "Up-tempo · focus slam" (l.2015–2017). The focus slab moves between task cells.

- `#nvh-focus .slab2` (l.910): absolute, top 0, height 24px, paper fill, `clip-path: polygon(0 0,calc(100% - 8px) 0,100% 8px,100% 100%,0 100%)` (8px 45° corner), z-index 0.
- Cells above it (l.911–912): z-index 1, no fill, no clip; `.cell.on` ink text.
- Motion (script l.2358–2363): 4 holds of `H` = 50 ms; slab left and width interpolate from the current cell to the next; `on` moves at t ≥ .9 (hold 2). Hold 3 overshoots (1.04). Total 200 ms. Held poses, no CSS transition, no easing curve.
- Focus stage: no animation (l.983).

---

## OSD

**Number roll** (K "Reactive · number roll", l.2029–2033).
- `.roll` (l.901–904): inline-flex, overflow hidden, height 1em, line-height 1. Digit `.d` block 1em tall, overflow hidden. Column `.col` flex column of digits 0–9, each 1em; translateY(-d em) shows digit d.
- Demo font 64px; desk switch centre 56px (demo) or 150px (scene). Start value 82 (script `rollVal`, l.2295); tick adds 7 mod 100 (script l.2395).
- Motion (`rollTo`, script l.2337–2338): per column, offset = a + (b − a) × hold, clamped to 0..9 em; 4 holds × 50 ms = 200 ms.

**Countdown** (static, K l.1949–1952 "Countdown · battery left"):
- `.count` (l.879): flex, gap 8px. Unit `.u` centred. Number `b` 58px / .95 xw. Unit `small` mono 9px .1em. Separator `i`: 40px / 1.1 condensed dim (l.883). HOURS / MINUTES / SECONDS.
- Motion: none in the kit.

**Volume or battery as an OSD popup**: **not in the kit**. They sit in the bar (`.stat`).

---

## Now playing

**Strap** `.strap` (l.695–703), scene 1 at left 14px, bottom 52px (K l.1703–1707); Parts l.1948.
- Flex, `width: max-content`.
- Position `.pos` (l.696): 58px wide, paper fill, ink text, 34px / 1 xw. Text "04".
- Line 1 `.l1` (l.698): 36px tall.
- Name `.nm` (l.699–700): gap 12px, padding 0 14px, fill `--g1`, border 1px `--line` (no left), overflow hidden, 26px / 1 condensed. `.ol` 18px outline "Spotify".
- Tip `.tip` (l.701): 18px wide, paper fill, `clip-path: polygon(0 0,100% 50%,0 100%)` (18 × 36, a 45° chevron).
- Sub `.sub` (l.702–703): 22px tall, padding 0 12px, width max-content, fill `--g0`, border 1px `--line` (no top, no left), mono 10px .06em upper, dim. Text "NOW PLAYING", segment bar, "02:14 / 03:46".
- Segment bar `.segbar` (l.761, l.703): 110px wide; 16 `i` segments, flex 1, gap 2px, 6px tall, `--faint`; `.on` paper. Markup `data-segbar="7/16"`.
- Motion: up-tempo "strap build" (script l.2365–2376), see Motion rules. Tracks: 04 Keitai Blue (7 of 16), 05 Pocket Bell (2), 06 Rental Love (11) (script l.2366).

---

## Overview

K scene 3 (l.1731–1750), "L2 takeover". Markup `class="roster"`.

- Roster `.roster` (l.796–797): absolute inset 0, padding 18px 34px 18px 18px, grid rows `auto 1fr auto`, gap 12px.
- Head (l.797–800): flex, flex-end, space-between, gap 20px. Title `.wall` 46px / .84 condensed "Desks", 3 rows, 1 solid. Side text mono dim right: "ROSTER · 08 / 10 IN USE", "12 WINDOWS · DESK 06 ACTIVE".
- Cards `.cards` (l.801): grid 5 × 2, gap 10px.
- Card `.dc` (l.802): relative, border 1px `--line`, fill `--g1`, padding 8px 10px, grid rows `auto auto 1fr auto`, overflow hidden.
  - Number `.num` (l.803): 52px / .9 xw. Name `.nm` (l.804): 20px / 1.1 condensed upper. List `ul` (l.805–806): mono 10px / 1.5 dim, "▪ " prefix, at most three facts (K l.2062).
  - Footer `.ft` (l.807–808): top rule `--line`, padding-top 3px; mono 9px dim ("WIN 02", "CPU 3%").
  - `.dc.on` (l.809–810): paper fill, ink text, border paper, `clip-path: polygon(0 0,calc(100% - 18px) 0,100% 18px,100% 100%,0 100%)` (18px corner), list and footer 70% ink.
  - `.dc.u` (l.811): number `--sig`; "!" 24px at right 10px top 6px, blinking.
  - `.dc.e` (l.812–813): transparent fill, dashed border, number as 1px `--line` outline, name `--dim`.
- Keys `.keys` (l.814–816): flex, border 1px `--line`, width max-content; cells padding 4px 12px, right rule `--line`; `b` paper, weight 400. Text "1–0 JUMP", "SHIFT MOVE WINDOW", "←→ PICK", "ESC BACK".
- Motion: roster itself **not in the kit**. Reordering desks: the reconfigure demo (script l.2405–2408), see Motion rules.

---

## Other parts shown

- **Corner metadata** `.cm` (l.661–665): corner data as in Type; two sides 1px `--dim`, padding 4px 7px, text right-aligned on the right corners. Kit rule: "corners carry data, the centre carries one thing" (K l.2062).
- **Vertical strip** `.vstrip` (l.586; `.screen>.vstrip` l.656): vertical-rl, rotated 180°, mono 10px, .2em, dim.
- **Crosshair** `.plus` (l.655): mono 14px dim, on grid joints.
- **Ghost number** `.wpnum` (l.660): 430px outline `--line`, right -24px, bottom -96px.
- **Terminal** `.term` (l.657): desk scene only; not a part.
- **Double-rule footer** `.dbl` (l.870–872): flex gap 12px; flex-1 rules 10px tall, 3px `--line` top and bottom; title 22px xw. Text "W-98 · DIVISION _DOT · DESK 06 · ✕" (K l.1908). **proposal** as a panel footer.
- **Leaderboard** `.lb` (l.892–897), monitor (K l.1955–1958): mono 13px; header 9px, bottom rule `--fg`; cells padding 4px 6px, bottom rule `--line`. Rank 18px italic 125 (44px wide). Name 16px condensed upper. Bar `.bar2` 8px tall paper, top row `--sig`.
- **Player card** `.player` (l.749–760): grid 96px + 1fr, fill `--g0`, border 1px `--line`. Slab paper fill, 62px number. Body padding 8px 12px 10px: "NOW PLAYING" dim, "LIVE" `--sig`, title 30px / .95 condensed, segment bar, row of three values (8px labels, 18px condensed, top rule).
- **Spec label** `.spl` (l.767–777): kit only (K l.2003 "packaging spec label"). Paper fill, ink text, 2px ink border, width 250px, padding 6px 10px 8px. Title 30px; rows 14px with 1px ink top rule; `.r.k` 7px rule, `.r.k2` 3px. Not in the PLAN table.

---

## Motion rules

Constants (script l.2289–2290 and K header):
- `H = 50` ms: one hold. Every move is `wait(H)` steps.
- `HOLDS = [.55, .9, 1.04, 1]`: four held poses; hold 3 overshoots. Kit bar: HOLD 1 55%, 2 90%, 3 104%, 4 100% (K l.2006).
- `--beat: 500ms` (`:root`, K l.22). Blink `calc(var(--beat)*2)` = 1000 ms, `steps(1,end)`, off for the second half (`@keyframes blink` K l.36; used l.633, l.641, l.811).
- Clock tick `setInterval(tick, 30000)` (K l.2250).
- Segment fill: 30 ms per segment (`steps(sg, 30)`, K l.2376).
- Strap: slide −24px in 2 steps `[.5, 1]` × H (K l.2370); name width `HOLDS × full`; sub `translateY((1 − t) × −22px)` over 4 holds (K l.2374).
- Killfeed: new row slides from the right over 4 holds; old rows up half a row at hold 1, back at hold 2 (K l.2386–2392). Urgent: one-hold invert, then shake `[5,-4,2,0]` px at 33 ms each (K l.2392–2394).
- Desk switch: offset `D = 44` px (K l.2396); phase 1 bands out at `[.5, 1]` × H while the centre fades; number rolls; bands return staggered `i × H` with 4 holds each (K l.2403).
- Number roll: 4 holds of H; column offset `a + (b − a) × hold`, clamped 0..9 em.
- Reduced motion: CSS sets animation and transition to none (K l.984); script `wait` returns 0 (K l.2333).
- Focus stage: all animation off (K l.983).

Tempos (K l.2008–2014):

| Tempo | When | Recipe |
|---|---|---|
| Up-tempo | you did something: focus moves, menus open, straps build | 4 holds × 50 ms = 200 ms · overshoot on hold 3 · linear |
| Reactive | something happened: a notification lands, a number changes | 2–4 holds · urgent adds a 3-frame shake and a one-hold invert |
| Ambient | the scene changes: desk switch, lock, reordering desks | 4 holds per object · 50 ms stagger · 600 ms at most |

Measured from the script (estimates, not run): focus slam 200 ms; number roll 200 ms; strap build about 500 ms; killfeed 200 ms, plus 132 ms shake if urgent; desk switch about 450 ms; reconfigure 200 ms plus the text swap.

Rules (K l.2046–2065):
- Do: "One layout per surface, from the eleven in 01." "Black and white navigate, signal alerts, and the stage decides the combination." "Corners carry data, the centre carries one thing." "Four held poses per move, three tempos, nothing moving while idle." "Cut what doesn't serve."
- Don't: "No neon, no glow, no acid green on black, no hanging notch tabs." "No perspective-warped type; fake a push with four held scale steps." "No cut corners on everything; 45° marks the focused thing only." "No shake except on urgent; no looping tickers unless an alert is up." "No busy cards. A card shows a number, a name and at most three facts."

---

## Config-only parts

Read from `man 5 fuzzel.ini` (fuzzel 2026-11-16 page) and `man 5 mako`. Launcher uses the lineup stand-in. Notifications = killfeed, ticket, wall alert.

**Fuzzel** (`fuzzel.ini`)

| kit value | fuzzel option | can / can't |
|---|---|---|
| lineup ground `--g0` | `[colors] background` (RGBA) | can, read at each launch |
| text `--fg` | `[colors] text` | can |
| selected fill `--paper` | `[colors] selection` | can |
| selected text `--ink` | `[colors] selection-text` | can |
| border `--line` | `[colors] border` | can |
| border 1px | `[border] width` (default 1) | can |
| square corners | `[border] radius=0` | can |
| selected 10px 45° cut | `[border] selection-radius` | can't: rounded, not a clip |
| row 30px tall | none; `line-height` overrides font metrics, unit not stated | can't set exactly |
| width 236px | `[main] width` in characters | can't set px exactly |
| padding 0 10px per row | `[main] horizontal-pad` (px, whole window) | partly: window only |
| rows shown | `[main] lines` | can |
| number "01" per row | none | can't |
| key hint "M-Q" | none | can't |
| separator 6px | none | can't |
| no prompt | `[main] hide-prompt` | can |
| uppercase | none (no text-transform in the man page) | can't |
| Archivo 62/125 widths | `[main] font`, fontconfig string; man lists `width` as condensed, normal, expanded only | partly: family, weight, size; exact 62 and 125 unverified |
| size | `font` `:size=N` | can |
| letter spacing .02em | `[main] letter-spacing` (px) | can |
| position | `anchor`, `x-margin`, `y-margin` | can, approximate |
| appear motion | none (checked the man page: no animation option) | can't |
| outline text | none | can't |

**Mako** (`mako`)

| kit value | mako option | can / can't |
|---|---|---|
| killfeed width 340px | `width=340` (px) | can |
| row 26px tall | `height=` is a maximum; boxes shrink to fit | can't force 26px |
| gap 3px | `margin=3` (per notification) | can, approximate |
| rows shown | `max-visible` | can |
| newest on top | `sort=-time` (default) | can |
| leaves after 8 s | `default-timeout=8000` | can |
| row fill `--g0` 90% | `background-color=#RRGGBBAA` | can |
| text `--fg` | `text-color` | can |
| border 1px `--line` | `border-size=1`, `border-color` | can |
| square corners | `border-radius=0` | can |
| urgent row `--sig` | `[urgency=critical] background-color`, `text-color` | can |
| inverted row, one hold | none | can't |
| code cell (44px paper) | none | can't: one box per notification |
| relative time "−2m" | format `%a %s %b %g %i` only; no time | can't |
| "N HELD" count | `[hidden]` criteria; `%h` hidden count | partly: shows only above `max-visible`, not on focus |
| focus stage folds to count | `[mode=focus] invisible=1` with `makoctl mode` | partly: hides all, no count |
| font | `font` (Pango description) | can set family and size; width names unchecked |
| icons | `icons=0` | can |
| ticket fields, stub, dashed rule, barcode | none | can't |
| wall alert strip, repeated word, slant | `width` only | can't: no repeat, no slant |
| 45° slant, dashed rule | none | can't |

---

## UNSURE

- Killfeed rows: K l.1945 says four at most; the script keeps three (`slice(3)`, K l.2387–2389). Which one the lead uses.
- Focus "no signal colour" (K l.1846): `--sig` turns grey, it is not removed (l.954). Does grey count?
- Desk switch "600 ms" (K l.1716) vs about 450 ms from the script (estimated, not measured).
- Killfeed "leaves after 8 s" (K l.1945): text only, no timer in the script.
- Clock `setInterval(tick, 30000)` (K l.2250) conflicts with PLAN's "no timers". Lead decides.
- Urgent shake: rule text says "3-frame shake" (K l.2011); the script runs four offsets (K l.2394).
- Rule "fake a push with four held scale steps" (K l.2059): the desk switch moves bands with translate (K l.2397–2402), not scale.
- Archivo, Share Tech Mono and DotGothic16 are not installed here. Values come from CSS only; nothing rendered.
- Desk map's used-desk list (script l.2133) not read.
- Barcodes (`data-bc`, script l.2147) not read.
- Not checked: fuzzel `line-height` unit, fontconfig numeric widths, whether mako `font` takes a width name.
- No render, no sway, no browser, no network.
