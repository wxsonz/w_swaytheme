# Neo-Y2K: build spec

What does each part of the Neo-Y2K theme look like and move like, in numbers?

> "A 2001 keitai, a MiniDisc deck and a Japanese laptop's factory wallpaper, drawn on a PC-98. Chrome bezels, jelly pills, dot-matrix LCD, 12×12 pictograms, stickers and sparkles, Japanese first with English captions." (kit l.1185-1186)
> "The kit now covers the whole range: from a 24px bar up to full standby screens and wallpapers." (kit l.1186-1187)

Source: `~/_dot/rice/theme-kit.html` ("kit"). `l.N` is a line of the kit. Every CSS selector below nests under `.kit-y2k` (l.152-572), so `.pill` means `.kit-y2k .pill`. "not in the kit" = the kit gives no value. Colours come from huewire (decisions/002); the kit's `--k*` names are the palette. Fonts: the kit loads six families from Google Fonts (l.5-6). On this machine none of them is installed (`fc-list` finds none, checked 2026-12-12), so they must be installed before the theme can render.

## Type

Six families. Barlow and Archivo (in the kit's font link, l.5-6) are not used by y2k. Tracking is 0 unless a role says otherwise. Weights loaded: M PLUS Rounded 1c 500/700/800 (l.5); the other five only at 400.

- `--round` M PLUS Rounded 1c, the main face:
  - body 500 15px/1.6 (`.kit-y2k` l.186)
  - window title 800 15px/1.2 (`.win .tb h4` l.270)
  - menu/launcher row 800 14px (`.row` l.285); row caption `small` Zen Dots 8px, tracking .08em (l.287); shortcut `kbd` 800 10px/1 (l.288)
  - option 800 14px (`.opt` l.295); volume label 800 12px (`.vol` l.298)
  - calendar: month 800 16px (`.cal .ym` l.276); days 800 13px/26px (`.cal table` l.278); weekday 800 12px/20px (`.cal th` l.279)
  - bubble: head 800 15px (`.bubble .hd` l.307); sender 800 11px (`.bubble .from` l.310); body 500 14px/1.6 (`.bubble p` l.311)
  - pill 800 12px/18px (`.pill` l.230); pill count `em` 11px (l.232); sleeping pill `em` 9px (`.pill.m em` l.237); badge 800 9px/12px (`.badge` l.239)
  - alert banner 800 13px (`.alertbar` l.314)
  - standby: date 800 16px (`.bigdate` l.353); notification row 800 13px (`.srow` l.357); bottom-bar labels 800 14px (`.soft` l.363); unlock disc 800 13px/1.1 (`.soft .ck` l.367)
  - launcher key kana 800 11px and name 800 11px (`.key .kana` l.376, `.key .nm` l.377); input hint 800 10px (`.input .hint` l.390)
  - LCD label 800 10px (`.lcd .lab` l.223); OSD label 800 13px (`.osd .lbl` l.342)
  - controls 800 13px (`.lbl` l.525, `.btn` l.533); segment and tabs 800 12px (`.seg span` l.527, `.ftabs>span` l.530); tooltip 800 12px (`.tip` l.536); demo button 800 14px (`.play` l.512)
  - loading 800 13px (`.loading` l.558); MD deck side label 800 11px (`.md .lab3` l.335); rung title 800 15px (`.rung .lv` l.425)
  - kit body caption 500 12px/1.6 (`.note` l.208); not a part, page heads 800 22px and 800 15px (`h2` l.199, `h3` l.203)
- `--dot` DotGothic16, 400 only, the LCD face. Use it for every number on a screen:
  - LCD 16px/20px (`.lcd` l.220); big LCD 32px/56px (`.lcd.big` l.226)
  - standby clock 128px/1 with a 5px 5px 0 shadow in `--sky-lo` (`.bigclock` l.352); status-bar time 16px (`.sbar b` l.351); standby row time 13px (`.srow em` l.362)
  - launcher input 16px (`.input` l.387); launcher count 12px (`.launch .row em` l.392); MD deck 12px (`.md .modes` l.325); data panel 16px/1 with 12px header (`.lcdp` l.542, `.lcdp .hd` l.544)
- `--zen` Zen Dots 400, captions and numerals, always caps with tracking:
  - window caption 9px tracking .1em (`.win .tb small` l.271); bubble caption 9px .1em (`.bubble .hd small` l.308); option caption 8px .08em (`.opt small` l.296); row caption 8px .08em (`.row small` l.287)
  - sticker 12px/1 tracking .06em (`.sticker` l.312); key number 26px/1 (`.key .n` l.375)
  - standby captions 8px (`.srow small` l.361, `.soft small` l.366 at .1em); OSD caption 8px .1em (`.osd .lbl small` l.342)
  - section chips 10px (`.chip` l.190, `h2 small` l.202, `.scn b` l.257, `.scn small` 9px .12em l.258); rung level 10px and caption 8px .1em (`.rung .lv b` l.426, `.rung .lv small` l.427)
- `--mono` Share Tech Mono 400: spec text only, not a part (`.term` 13px/20px l.263; `.rung .cost` 11px/1.4 l.430).
- `--tech` Michroma 400: labels, 8px/1.4 uppercase tracking .12em (`.tl` l.209). Not in a part.
- Display only (not parts): Hachi Maru Pop for scribble (`.raku` 26px/1.1, l.458); Zen Dots chrome numeral 44px (`.chromet` l.463) on the L2 rung example (l.1332); Zen Dots echo 30px (`.echo` l.461).

## Colour roles

Palette inputs used by y2k: `--kbg` (desk), `--k1` (sun), `--k2` (lime), `--k3` (yellow), `--k4` (sky), `--k5` (pink), `--k6` (LCD), `--k7`, `--k8`, `--k15` (paper). Neutrals `#fff`, `#000`, `#013` only. The page's swatch labels for the roles are at l.2257-2259.

Formulas, as written in the kit (l.153-184). QML has no `color-mix()` or `oklch(from ...)`, so huewire or the palette step must compute these, and the formula is the spec.

- `--desk` = mix(`--kbg` 82%, `#013`) (l.153). Wallpaper ground.
- `--chrome-1` = mix(`--k15` 90%, `--k4`) (l.154); `--chrome-2` = mix(`--k7` 85%, `--k4`) (l.155); `--chrome-3` = mix(`--k8` 70%, `--k7`) (l.156); `--chrome-4` = mix(`--k8` 55%, `#000`) (l.157). Chrome edges and borders.
- `--paper` = mix(`--k15` 93%, `--k4`) (l.158). Window faces.
- `--ink` = mix(`--kbg` 70%, `#000`) (l.159). Text on paper and chrome.
- `--lcd` = oklch(from `--k6`, l+.08, c×.8) (l.160). `--lcd-ink` = mix(`--k6` 18%, `#000`) (l.161). `--lcd-ghost` = mix(`--lcd` 86%, `--lcd-ink`) (l.162).
- `--pink` = oklch(from `--k5`, min(l+.04, .66), c×2.2) (l.163). Focus jelly.
- `--sky` = oklch(from `--k4`, min(l+.02, .66), c×1.9) (l.164). Selection jelly.
- `--lime` = oklch(from `--k2`, l+.05, c×1.7) (l.165). "On, ok" only.
- `--yellow` = oklch(from `--k3`, l+.02, c×1.6) (l.166). Stickers, sparkles.
- `--sun` = oklch(from `--k1`, min(l, .58), c×1.9) (l.167). Alerts, Sunday.
- `--sat` = oklch(from `--k4`, l−.14, c×2.2) (l.168). Saturday.
- `--peach` = mix(`--yellow`, `--pink` 42%) (l.169). L3 stripes only.
- `--sky-hi` = mix(`--sky`, `#fff` 74%) (l.170). `--sky-lo` = mix(`--sky`, `#013` 42%) (l.171).
- `--gridline` = `--sky` at 9% (l.184). Desk grid, 16px squares (l.185).
- Gradients, all vertical 180deg unless stated:
  - `--gl-chrome`: `#fff` 0%, `--chrome-1` 38%, `--chrome-2` 52%, `--chrome-1` 100% (l.174). Pills, keys, buttons, date pill, soft bar.
  - jelly gradients `--gl-pink`, `--gl-sky`, `--gl-red`, `--gl-lime`, `--gl-yellow` (l.175-179): tint of the colour (+62%, +62%, +55%, +60%, +60% white) at 0%; the colour at 46%; the colour darkened (−12%, −12%, −14%, −12%, −10% black) at 54%; tint (+22%, +22%, +18%, +22%, +22%) at 100%.
  - `--bezel` (l.180): `--chrome-1` 0%, `--chrome-2` 30%, `--chrome-3` 50%, `--chrome-2` 70%, `--chrome-1` 100%. Window frame and screen bezel.
  - `--holo` (l.181), 115deg: pink, sky, lime, yellow, pink, each tinted. L3 and frames only.
  - `--sky-grad` (l.182): `#fff` 0%, `--sky-hi` 26%, sky +30% white at 52%, `#fff` 58%, `--sky` 59%, `--sky-lo` 100%. Standby, L3.
- `--drop` = 3px 3px 0 `#000` at 38% (sRGB, l.183). The only shadow: solid, offset, never blurred.
- `--beat` = 500ms (`:root` l.22). The blink period is 2×beat.
- Bar base: `--chrome-1` 0%, `--chrome-2` 48%, `--chrome-3` 52%, `--chrome-2` 100% (`.bar` l.217-218).

## Graphics ladder

The kit's rule: "Climb the ladder, don't skip it. A surface uses its own rung's families and those below, never above." (l.1618)

- **L0 bar** (rung text l.1319-1322): pictograms, LCD, pills. One jelly colour per state. Text and flat rects; gradients static. Parts: bar, pills, desk map, clock, signal and battery, volume, tray, record, focus and desk-switch demos (both run in the bar).
- **L1 popups** (l.1323-1326): adds windows, bubbles, stickers, sparkles, one offset shadow rect. Parts: menu, calendar, audio, OSD, MD deck, window look, mail bubble, alert banner (inferred: it sits in scene 1, which is "L0 bar · L1 popups", l.1193).
- **L2 takeovers** (l.1328-1332): adds patterns, chrome type, big LCD, keypad, one tiled image while open. Parts: launcher, overview, standby's big LCD and clock.
- **L3 wallpaper and standby** (l.1336-1339): adds objects, full compositions, halftone, mosaic, CGI gloss; one pre-rendered image per palette. Parts: standby wallpaper (aqua sky, sea, bubbles), overview pattern (the pipes art).
- Not stated by the kit: the rung of loading (通信中) and of the lock field. Loading is in the bar demos (l.1608), so L0 is the lead's inference.

## bar

Kit: scene 1 `.bar` (l.1195-1211); the bar itself `.bar` (l.217-218); demo (l.1543).

- Bar: 24px tall, padding 0 6px, gap 8px, `white-space: nowrap`, ink text. Base gradient in Colour roles. Border-bottom 1px `--chrome-4`; inset top highlight `#fff` 1px. Radius 0 in the scene, 8px in the demos (`.demo .bar` l.408).
- Pills (`.pills` l.229, gap 4px). Common `.pill`: 18px tall, padding 0 10px, gap 5px, radius 9px (half the height), `flex: none`, 1px `--chrome-3` border, `--gl-chrome` fill, inset top highlight, 800 12px/18px ink. Icon 12px (`.ico`) with margin-left −3px.
  - normal: the common look above.
  - focused `.pill.f` (l.234-235): `--gl-pink` fill, text `#fff`, border pink darkened 30%, text-shadow 0 1px 0 pink darkened 45%. Sparkle `em.sp` (`✦`, `--yellow`, 11px) shown only here (l.233).
  - sleeping `.pill.m` (l.236-237): fill `--chrome-1` at 35% transparent, 1px dashed `--chrome-4` border, text `--chrome-4`, no shadow, "Zz" at 9px.
  - urgent `.pill.u` (l.238): `--gl-red` fill, text `#fff`, border `--sun` darkened 30%. Badge `.badge` (l.239-240): 14px circle, top −4px, right −7px, `--sun` fill, 1px white border, 800 9px/12px `!`, blinks (see Motion rules).
- Desk map (`.map` l.227-228; JS l.2133): 25 cells in 5 columns, cells 4×3px, gap 1px, radius 1px, `--lcd-ghost`. Used desks `.w`: `--lcd-ink` at 50% mixed with `--lcd`. Current desk `.h`: `--lcd-ink`. Shown inside the LCD with the desk label.
- LCD readout (`.lcd` l.220-222): inline-flex, 20px tall, padding 0 6px, gap 6px, radius 4px, DotGothic 16px/20px, text `--lcd-ink`, fill `--lcd` with 1px scanlines (`--lcd-ink` 7%) every 2px. Border 1px, two-tone: top and left `--chrome-4`, bottom and right `#fff`.
  - big LCD `.lcd.big` (l.226): 56px tall, padding 0 14px, 32px/56px, radius 6px.
  - ghost digits `.tm .ghost` in `--lcd-ghost` under the live digits (l.225).
  - label chip `.lcd .lab` (l.223): 15px circle, `--lcd-ink` fill, `--lcd` glyph, 800 10px. Shows 面 (desk).
- Clock (`.clock` l.242): centred, gap 10px, padding 0 10px. Text `HH:MM` from the JS tick every 30 s (l.2249-2250). Date `M/D(曜)` in Japanese weekday (`data-date="jp"`, l.2246).
- Signal (`.ant` l.247): 14px tall, five bars 3px wide, gap 1px, heights 4, 6, 9, 11, 14px (JS l.2137). On `--ink`, off `--chrome-3`.
- Battery (`.batt` l.248-250): 11px tall, 1px `--ink` border, radius 2px, padding 1px, gap 1px, segments 4px wide, nub 2×5px at the right. Low: the on-segment turns `--sun` (`.batt.low`). Big `.batt.big` (l.251): 22px, 2px border, radius 4px, segments 10px, nub 4×8px.
- Percentage `.pct` 800 11px (l.252).
- Volume: a speaker icon (12px) and antenna bars (`.ant`), as the kit's note says "音 volume as antenna bars" (l.1571). Level 0-5. The OSD is in its own part.
- Tray (`.tray` l.253): 16px circles, gap 4px, 1px `--chrome-4` border, radial fill white at 35% 30% → `--chrome-2` 60% → `--chrome-3`.
- Record (`.rec` l.244-245): 18px circle, 1px border `--sun` darkened 35%, radial gloss (white 2px at 35% 28%) over `--gl-red`, glyph 録 800 10px `#fff`.
- Right group `.right` (l.243): auto margin-left, gap 7px.
- Motion: the bar only moves in the focus and desk-switch demos (see those parts). Idle: the urgent badge blink.

## popups

### menu
Kit: `.win.menu` (l.1216, placed top 30px left 110px, width 236px), `.menu .bd` (l.284); demo l.1583.
- Window frame as in window look. Body padding 4px (l.284). Dividers: `hr` 2px dotted `--chrome-2`, margin 4px 10px (l.294).
- Row `.row`: 28px tall, padding 0 10px, gap 8px, radius 14px, 800 14px, caption `small` Zen 8px .08em. Dot marker 6px `--chrome-3` circle (l.286).
- Selected `.row.s` (l.289-291): `--gl-sky` fill, text `#fff`, text-shadow 0 1px 0 sky darkened 40%, marker "◆" 9px.
- Destructive `.row.x` (l.292): text `--sun`.
- Shortcut `kbd` (l.288): pushed right, 800 10px/1, padding 3px 6px, 1px `--chrome-3` border, radius 5px, `#fff` fill, `--chrome-4` text, shadow 0 1px 0 `--chrome-3`.
- Motion: not in the kit.

### calendar
Kit: `.win.cal` (l.1227, width 272px, top 30px, centred at 50% −136px), `.cal` (l.276-283); JS l.2214-2219.
- Month head `.ym` 800 16px, caption "TODAY ✦" in Zen 9px (`.cal .ym small` l.277).
- Grid `table`: border-spacing 2px, row height 26px, cells radius 7px, fill paper mixed 40% with `--chrome-2` (l.280). Weekday header 800 12px/20px `--chrome-4` (l.279).
- Sunday `.sun` in `--sun` (l.281); Saturday `.sat` in `--sat`.
- Out-of-month `td.o`: no fill, `--chrome-2` text (l.282).
- Today `td.t` (l.283): `--gl-pink` circle, text `#fff`, ring 2px white + 3px `--pink`.
- Week starts Sunday in the demo (`data-cal="sun"`, l.1229). Japanese weekday heads 日月火水木金土 (JS l.2213).
- Motion: not in the kit.

### audio
Kit: `.win` titled 音声出力 (l.1579).
- Option `.opt` (l.295-297): 30px tall, padding 0 10px, gap 8px, radius 15px, 800 14px, caption Zen 8px .08em. Selected `.opt.s`: `--gl-sky`, text `#fff`. Dimmed `.opt.dim`: `--chrome-3`.
- Volume row `.vol` (l.298): margin-top 8px, 800 12px, gap 8px. Track `.vol .trk`: flex 1, 10px tall, radius 5px, 1px `--chrome-3` border, fill paper mixed 45% with `--chrome-3`. Fill `.trk span`: `--gl-lime` (l.299-300).
- Motion: not in the kit.

## lock

Kit: scene 2 standby (l.1258-1276). PLAN.md maps "lock" to the standby screen. The kit has no password or PIN field: "not in the kit".

- Screen `.screen.sky` (l.345): 16:9, max-height 720px, radius 18px, 6px border showing the bezel gradient (`--bezel`), fill `--sky-grad`.
- Sea `.sea` (l.346): from 59% to the bottom; repeating ellipse stripes, 14px to 16px, white at 18%.
- Bubbles `.bub` (l.347-348): circles 22px to 120px, radial highlight at 32% 28%, fading to a white rim. Six in the demo at 8% to 78% across.
- Status bar `.sbar` (l.349-351): 28px tall, padding 0 16px, gap 8px, text `--sky-lo`. Icons 24px (`.ico.x2`). Battery number DotGothic 16px.
- Big clock `.bigclock` (l.352): top 15%, DotGothic 128px/1, `#fff`, text-shadow 5px 5px 0 `--sky-lo`.
- Date pill `.bigdate` (l.353-355): top 41%, centred, gap 10px, padding 4px 16px 4px 6px, radius 999px, `--gl-chrome`, 1px `--chrome-3` border, ink 800 16px, `--drop`. Weather disc 26px `--gl-yellow` with a sun icon.
- Notification rows `.stack` (l.356): top 56%, width 340px, gap 6px. Row `.srow` (l.357-362): 34px tall, padding 0 14px 0 6px, gap 10px, radius 17px, `#fff` fill, 2px white border, `--drop`, 800 13px ink. Disc `.srow .d` 24px `--gl-pink` (`.d.sky`: `--gl-sky`). Time right, DotGothic 13px.
- Bottom bar `.soft` (l.363-366): 52px tall, padding 0 22px, grid 1fr auto 1fr, `--chrome-1` → `--chrome-2` 48% → `--chrome-3` 52% → `--chrome-2`, 1px top white. Labels 800 14px ink with Zen 8px captions. Right-aligned text on the right.
- Unlock disc `.soft .ck` (l.367): 64px circle, margin-top −26px, 3px white border, `--gl-sky` with a white highlight, text `#fff` 800 13px/1.1 "解除".
- Motion: none in the kit for standby.

## notifications

### alert banner
Kit: `.alertbar` (l.314-317); scene 1 (l.1251, bottom 18px, centred); demo (l.1587, `--w:180px`).
- Pill: flex, gap 10px, padding 4px 8px 4px 4px, radius 999px, `--gl-red` fill, 2px white border, `--drop`, text `#fff` 800 13px, nowrap.
- Icon disc `.ex` (l.315): 26px circle, `#fff` fill, `--sun` glyph.
- Marquee `.alertbar .lcd` (l.316): 320px wide, 22px tall, overflow hidden, left-aligned. Text in DotGothic 16px.
- `.marq` (l.317): `translateX(var(--w, 320px))` → −100%, 9s, `steps(90)`, infinite. That is 100 ms per dot.
- Kit note: "The marquee steps one dot at a time and only runs while the alert is up." (l.1588)
- Motion beyond the marquee: not in the kit.

### mail bubble
Kit: `.bubble` (l.303-311); scene 1 (l.1231, top 46px, right 18px); demo (l.1589).
- Bubble: width 350px, padding 12px 14px, radius 18px, `--paper` fill, `--ink` text, 2px `--chrome-3` border, `--drop`.
- Tail (l.305-306): up-pointing triangle at the top right, right 44px. Outer 12px triangle `--chrome-3`, top −12px. Inner 10px triangle `--paper`, top −9px, right 46px.
- Head `.bubble .hd` (l.307): flex, gap 8px, 800 15px. Envelope disc `.env` (l.309): 28px circle, `--gl-pink`, 1px white border, mail icon. Sender `.from` (l.310): margin-left auto, 800 11px `--chrome-4`. Caption `small` Zen 9px .1em (l.308).
- Body `p` (l.311): margin 8px 0 0, 500 14px/1.6 `--ink`.
- Sticker `.sticker` (l.312-313): rotate −12deg, top −14px, left −16px, `--yellow` fill, text `--sun`, Zen 12px/1, padding 6px 10px, radius 999px, 2px white border, `--drop`, tracking .06em. Text "NEW!".
- Motion: not in the kit.

## launcher

Kit: scene 3 `.win.launch` (l.386 placement: right 4%, top 9%, width 40%; l.1296); demo (l.1310 area, not separate).
- Window: the window look below, with a three-dot title bar "検索 / LAUNCH".
- Input `.input` (l.387-389): flex, gap 8px, 32px tall, padding 0 10px, radius 6px, DotGothic 16px in `--lcd-ink`, fill `--lcd`, 1px border two-tone like the LCD (l.387). Sparkle icon in front. Caret `.input .caret`: 8×16px `--lcd-ink`, blinks at `calc(beat×2)` steps(1, end) (l.389).
- Hint `.input .hint` (l.390): right, 800 10px, `--lcd-ink` at 60% mixed with `--lcd`. Demo text "3 件".
- Result list `.launch .res` (l.391): margin-top 6px. Rows as in the menu. Selected `.row.s` in `--gl-sky`. Icon 12px in front. Name 800 14px. Caption Zen 8px. Count `.launch .row em` (l.392): DotGothic 12px, margin-left auto, `--chrome-4` (white when selected).
- Footer row: 12px round `--chrome-4`, key chips (`kbd`, 1px border): ⏎ 起動, Esc 閉じる, 1–9 · * 0 #.
- Motion: the caret blink only. Results: not in the kit.

## overview

Kit: scene 3 `.screen.pool` (l.371-372, l.1280-1295); keypad `.keypad` (l.373); `.key` (l.374-385). Rung L2 on an L3 pattern.
- Screen fill `--sky`, bezel border, `.pool-art` full bleed (pipes art; JS `data-pool`).
- Keypad: left 4%, top 9%, bottom 7%, width 47%, 3 columns, gap 10px. Twelve keys: 1–9, 0, `*`, `#`.
- Key `.key` (l.374): radius 12px, padding 6px 8px, `--gl-chrome` fill, 1px `--chrome-3` border, shadow 0 3px 0 `--chrome-3` plus inset top highlight, overflow hidden.
  - number `.n` Zen 26px/1; kana `.kana` 800 11px `--chrome-4`; name `.nm` 800 11px at left 8px, bottom 5px; icon 24px at top 8px, right 8px, `--chrome-4`.
  - window count `.wins`: up to three bars 9×6px, gap 2px, `--chrome-4`, at right 8px, bottom 7px.
  - empty `.key.empty` (l.381): dashed border, `--chrome-1` at 55% fill, no shadow.
  - current `.key.on` (l.382-384): `--gl-pink` fill, text `#fff`, border pink darkened 30%, shadow pink darkened 30% plus a 3px white ring; sparkle "✦" `--yellow` 14px at right 30px, top 4px.
  - urgent `.key.urg .ico` (l.385): `--sun`.
- Motion: not in the kit.

## window look

Kit: `.win` (l.268-275); scene 1 windows (l.1216-1248); demo (l.1579-1583). Sway's own look (`sway/look.conf`) is not in the kit; the kit's window is the look of a QML or launcher window.
- Frame `.win` (l.268): radius 14px, padding 4px, fill `--bezel` gradient, 1px `--chrome-4` border, `--drop`.
- Title bar `.win .tb` (l.269): flex, gap 8px, padding 2px 6px 4px 8px, ink text, no fill of its own (sits on the bezel). Title `h4` 800 15px/1.2 (l.270). Caption Zen 9px .1em (l.271).
- Three dots `.win .dots` (l.272-274): pushed right, gap 4px. Each 11px circle with 1px black-30% border. Colours: `--gl-lime`, `--gl-sky`, `--gl-pink`, in that order.
- Face `.win .bd` (l.275): fill `--paper`, ink text, radius 10px, padding 8px 10px, 1px `--chrome-3` border.
- Widths in the scene: menu 236px, calendar 272px, MD deck 372px, OSD 216px, audio and launcher per their parts. Gaps between windows: not in the kit (absolute placement).
- Focus mark on a window: not in the kit. The kit's focus language is the pink jelly (`.pill.f`, `.key.on`) and the sky selection (`.row.s`).
- Kit rules: "Chrome on edges, flat on faces. Bar and bezels shine; window faces are flat paper, screens flat LCD." (l.1619). "No blur, no glass, no live transparency behind windows." (l.1625)

## desk switch (drop and pop)

Kit: demo `#y2k-fold` (l.1604-1607); JS `y2k-fold` (l.2352-2358); `sets` (l.2339).
- Bar with three pills, labels `_dot`, `btop`, `zen`. Button 切替 Switch desk. The labels swap to `spotify`, `vesktop`, `tixati` on the next run.
- Drop (stepped, not eased): pill j starts at j×30 ms. Three frames at 40 ms each: translateY(i×3px), scaleY(1 − i×.25), opacity 1 − i/3. Ends 9px down, scaleY .25, opacity 0. Last pill done at 180 ms.
- Swap: labels replaced in one step.
- Pop: pill j starts at j×40 ms, opacity 1, then scale .4 → 1.1 → .96 → 1 at 45 ms each (180 ms). Last pill done at 260 ms.
- Total about 440 ms, with 180 ms for the drop and 260 ms for the pop.
- Overshoot: 1.1. Easing: none (stepped).
- Reduced motion: the demo jumps to the end state (`reduce`, l.2333-2335).

## focus (jelly pop)

Kit: demo `#y2k-pop` (l.1600-1602); JS `y2k-pop` (l.2348-2351).
- Pills `_dot`, `btop`, `zen`. Button 次へ Next focus. Focus moves to the next pill, cyclic.
- Pop: the new focused pill gets scale frames .84, 1.1, .96, 1 at 45 ms each (180 ms). Overshoot +10%, undershoot −16%. Easing: none (stepped).
- Sparkle: `em.sp` opacity 0, 1, 0, 1, each 110 ms (440 ms) after the pop.
- Focus colour and state: `.pill.f` (see bar). The old pill loses `.f` at once.

## OSD

Kit: `.osd` (l.338-342); scene 1 (l.1248, right 18px, bottom 70px); demo (l.1574-1577).
- Window `.win.osd`: width 216px, text centred. Body padding 12px, grid centred, gap 6px.
- Icon 36px (`.ico.x3`): speaker or sun.
- Segments `.segs` (l.340): gap 3px; each segment 12×16px, radius 2px. Off `--lcd-ghost`, on `--lcd-ink`. Ten segments: volume "音量 40" at 4/10 (l.1249), brightness "明るさ 70" at 7/10.
- LCD box `.osd .lcd` (l.341): height auto, padding 6px 8px.
- Label `.osd .lbl` (l.342): 800 13px ink, caption Zen 8px .1em `--chrome-4`, 6px to the left.
- Motion: not in the kit (no OSD demo). Segments repaint in one step.

## loading (通信中)

Kit: section 11 demo `#y2k-load` (l.1608-1610); JS `y2k-load` (l.2411-2415); data graphics `.loading` (l.558-559, demo l.1527).
- Row `.loading` (l.558): flex, gap 10px, 800 13px `--paper`. Antenna 16px tall (`data-ant`). Text 通信中. Dots `.loading .dots` (l.559): gap 4px, three 8px circles; off `--chrome-4`, on `--gl-pink`.
- Run: 12 frames at 160 ms (1.92 s). Antenna level min(5, floor(i/2)): rises every two frames. Dots lit at i mod 4, so 0 to 3 lit.
- Finish: text 接続完了 ✦, level 5, all three dots lit, held 1200 ms. Then back to 通信中, level 0, no dots.
- Easing: none (stepped). Reduced motion: jumps to end.

## now playing

Kit: MD deck `.md` (l.319-335), scene 1 (l.1236, left 18px, bottom 70px). PLAN.md's table marks now playing as "-" for Neo-Y2K. The kit does show a player, so it is listed here for the lead to confirm.
- Window `.win.md` (l.320): width 372px. Body grid, gap 8px (l.321).
- Panel `.md .screen2` (l.322-323): padding 6px 10px, radius 6px, grid 1fr auto, gap 2px 10px. Title marquee `.md .screen2 .marq` (l.324): `--w` 220px, 12s, steps(90) (133 ms per dot). Elapsed "02:14" and remaining "−01:48" in DotGothic 16px.
- Mode row `.md .modes` (l.325-327): DotGothic 12px, gap 6px. Modes "REP", "SHUF" (off: `--lcd-ghost`), "ST" in 1px boxes, radius 2px, line-height 13px.
- Progress `.md .pos` (l.328-329): 6px tall, radius 3px, `--lcd-ghost`, fill 38% `--lcd-ink`, static in the sample.
- Transport `.transport` (l.330-335): `.rbtn` 30px circle, 1px `--chrome-3` border, fill white highlight over `--gl-chrome`, shadow 0 2px 0 `--chrome-3`. `.rbtn.big` 40px, `--gl-pink`, white text. Glyphs: ◀︎◀︎ ▶︎ ■. Level antenna `.transport .ant` 16px. Label 音 800 11px `--chrome-4`.
- Motion: the title marquee only. Track change, seek: not in the kit.

## other parts shown

### controls (l.517-537)
- Toggle `.tog` (l.518-520): 44×24px, radius 12px, fill paper mixed 45% with `--chrome-3`, 1px `--chrome-4` border, shadow inset 0 2px. Knob 18px circle at 2px. On: `--gl-lime` fill, knob at left 22px.
- Gem check `.gem` (l.521-522): 22px square, radius 6px, `--gl-chrome`; on `--gl-pink`.
- Radio `.rad` (l.523-524): 22px circle, `--gl-chrome`; on: 10px dot `--gl-sky` with 1px white border.
- Segment `.seg` (l.526-528): 2px padding, radius 999px, `--gl-chrome`. Span 24px tall, radius 12px, 800 12px. On: `--gl-sky`, text `#fff`.
- Tabs `.ftabs` (l.529-532): tab 26px, radius 10px 10px 0 0, `--gl-chrome`, 1px border without bottom. Current tab 32px, paper fill. Body `.ftab-body` 8px tall.
- Button `.btn` (l.533): 30px tall, radius 15px, padding 0 16px, `--gl-chrome`, shadow 0 2px 0 `--chrome-3`, 800 13px ink. Primary `.btn.j` (l.534): `--gl-pink`, text `#fff`. Ghost `.btn.o` (l.535): transparent, 1px dashed `--chrome-2`.
- Tooltip `.tip` (l.536-537): paper fill, 2px `--chrome-3` border, radius 10px, padding 5px 10px, `--drop`, 800 12px. Tail 8px at bottom −9px, left 18px.
- Demo `.play` (l.512-514): `--gl-pink`, 2px white border, radius 999px, min-height 36px, `--drop`. Active: moves 2px, 2px.

### data panels (l.540-557)
- Panel `.lcdp` (l.542-543): radius 8px, padding 10px 12px, DotGothic 16px/1, LCD fill, 2px two-tone border. Header 12px.
- Spectrum `.spectrum` (l.545-547): 72px tall, bars of 3px segments, gap 2px; on `--lcd-ink`, off `--lcd-ghost`.
- Level meter `.lvl` (l.548-550): 7×10px segments; hot segments `--sun`.
- CPU sparkline `.spark` 56px tall (l.551). Ring `.ringg` 112px, value 24px DotGothic (l.552-554).
- Segmented progress `.prog` (l.555): 12px segments, gap 2px.
- Smooth progress `.jprog` (l.556-557): 16px tall, radius 8px, 1px `--chrome-4` border; fill `--gl-sky` with 45° stripes (white 35%, 6px/12px).
- Refresh rates: audio strip at its frame rate; monitors at 1 s (l.1536). Not in the kit: any easing.

## Motion rules

Timing constants used by the y2k demos. JS constants are in the demo functions; `H` and `HOLDS` (l.2289) belong to the NVH demos and are not used here.
- Stepped helper: each step is a timer tick; reduced motion jumps to the end state (l.2333-2335).
- Focus pop: 45 ms per scale frame; sparkle 110 ms per toggle, four toggles (l.2348-2351).
- Desk switch: 30 ms per pill stagger, 40 ms per drop frame (three frames), 40 ms per pop stagger, 45 ms per pop frame (l.2352-2358).
- Loading: 160 ms per frame, 12 frames; 1200 ms hold on 接続完了 (l.2411-2415).
- Blink: period `calc(var(--beat)*2)` = 1000 ms, `steps(1, end)` (`.input .caret` l.389, `.badge` l.239).
- Marquee: 9 s, `steps(90)`, 100 ms per dot (`.marq` l.317). MD: 12 s, about 133 ms per dot (l.324).
- Clock: 30 000 ms tick (l.2250).
- Kit rules quoted: "Jelly, but stepped: a pop is four frames (squash, overshoot, settle, rest) instead of a smooth spring" (l.1597). "No idle animation: the marquee, sparkle and loader run only while there is news." (l.1627). "Live data updates on its own clock (the audio strip at its frame rate, monitors at 1 s)" (l.1536).
- Discrepancy: the kit's CSS runs the badge blink (l.239), the caret blink (l.389) and the marquee (l.317) as infinite loops, while the rule (l.1627) allows only marquee, sparkle and loader. Proposal: the QML pauses blink and marquee unless the alert is up. Marked **proposal**.

## Config-only parts

Only the launcher (fuzzel) and the notifications (mako) can be set in config. Checked against `man 5 fuzzel.ini` and `man 5 mako` (2026-12-12). Neither has any shadow, gradient, blur or animation option.

Launcher (fuzzel.ini):

| kit value | fuzzel option | can / can't |
|---|---|---|
| window fill `--paper`/ink-on-paper text | `[colors] background`, `text` (RRGGBBAA) | can, flat colour only |
| window border 1px `--chrome-4` | `[border] width=1`, `[colors] border` | can |
| window radius 14px | `[border] radius=14` | can |
| row radius 14px | `[border] selection-radius=14` | can |
| row selection `--gl-sky` gradient | `[colors] selection`, `selection-text` | can flat only; no gradient |
| match highlight | `[colors] match`, `selection-match` | can (not in the kit) |
| window padding 8px 10px, bezel 4px | `[main] horizontal-pad`, `vertical-pad` (px) | can (bezel gradient: can't) |
| row height 28px | `[main] line-height` (px) | can, approximate |
| width 40% of screen | `[main] width` (characters) | can approximate; % can't |
| placement top-right 9% 4% | `[main] anchor=top-right`, `x-margin`, `y-margin` (px) | can, px not % |
| 3 visible rows | `[main] lines=3` | can |
| input in DotGothic 16px, rows in M PLUS Rounded 800 14px | `[main] font` | can't: one font for the whole window; the man page gives one list |
| 800 weight | `font=...:weight=...` (man example `Dina:weight=bold`) | can, if the font is installed |
| input 2-tone border, LCD fill | none | can't |
| `✦` prompt | `[main] prompt` (text only) | can text, no 12px pictogram |
| placeholder | `[main] placeholder` | can |
| "3 件" count | `[main] match-counter=yes`, `[colors] counter` | can show the count; the 件 unit cannot be set |
| key hint row | none | can't |
| 1–9 keypad overview | none (a list, not a grid) | can't |
| row icons | `[main] icons-enabled`, `icon-theme` | can, app icons only |
| sparkle motion, caret blink | none | can't |

Notifications (mako):

| kit value | mako option | can / can't |
|---|---|---|
| bubble width 350px | `width=350` | can |
| bubble padding 12px 14px | `padding=12,14` (vertical, horizontal) | can |
| bubble border 2px `--chrome-3` | `border-size=2`, `border-color` | can, flat |
| bubble radius 18px | `border-radius=18` | can |
| bubble fill `--paper`, text `--ink` | `background-color`, `text-color` | can, flat |
| body 500 14px/1.6 | `font=` (Pango description), no line height | can size; can't line-height 1.6 |
| head "メール受信 · sender" | `format="<b>メール受信</b> %a\n%b"` | can, text only |
| envelope disc `--gl-pink` | `icons=1`, `max-icon-size`, `icon-border-radius` | partial: the disc's gradient must come from the icon file |
| bubble tail | none | can't |
| `--drop` shadow | none | can't |
| sticker "NEW!" | none (text in `format` only) | can't as a sticker |
| alert pill, red gradient | `border-radius` large, `background-color` (flat) | partial: flat red only; no gradient |
| alert marquee | none | can't |
| standby rows: 34px, radius 17px | `height` (max), `border-radius`, `padding` | can, no shadow |
| popup top 46px right 18px | `anchor=top-right`, `outer-margin=46,18` | can |
| text alignment left | `text-alignment=left` | can |
| timeout | `default-timeout` (ms) | can (the kit gives none) |
| motion | none | can't: no animation option in the man page |

The window, bar, lock, calendar, audio and OSD are not config-only: the bar, lock and popups need QML, the window look needs `sway/look.conf`.

## Open for the lead

- Now playing: PLAN.md's Neo-Y2K row says "-", but the kit shows an MD deck (l.1236). Listed here.
- Loading and lock field have no rung in the kit (see Graphics ladder).
- The discrepancy in Motion rules (infinite blink and marquee against "no idle animation").
- Six fonts must be installed; none is on this machine.

## Theme panel
decisions/004. Kit: ~/_dot/rice/theme-kit.html, Neo-Y2K section "12 着せかえ THEMES", CSS
`.kit-y2k .thb` and `.kit-y2k .tp ...` (after `/* ネオY2K: 着せかえ, a window with a phone's theme
gallery */`), the kit's `.win`, `.lcd`, `.sticker`, `.kbd`, `.loading`, `.ant`, `.alertbar`; script
`TPS.y2k`. Pictures at 1:1: out/kitref/y2k-{idle,pick,busy,fail}.png. Behaviour: specs/panel.md.

- **Button** (`.thb`): 24 × 18, radius 9, the hanger pictogram (12 × 12, one bit, kit
  `ICONS.hanger`; as one path: `M5 0h2v1h-2zM4 1h1v1h-1zM7 1h1v1h-1zM7 2h1v1h-1zM6 3h1v1h-1zM5 4h2v1h-2zM4 5h4v1h-4zM3 6h2v1h-2zM7 6h2v1h-2zM2 7h2v1h-2zM8 7h2v1h-2zM1 8h2v1h-2zM9 8h2v1h-2zM0 9h12v1h-12z`)
  in `--chrome-4`; hover: the chrome gradient (`--gl-chrome`) with an inset 1px `--chrome-3`; open
  (while `Themes.shown`): `--gl-pink`, the pictogram white, an inset 1px of pink 30% darker. In the
  bar's right group, just left of the tray.
- **Window** (`.win.tp`): 548 wide, 6px under the bar, `rightGap` 32; `.win`: radius 14, padding 4,
  the bezel gradient, 1px `--chrome-4`, the drop (3px 3px 0, black 38%). Title bar (`.win .tb`): the
  hanger at 2× (24px) in `--pink`, "着せかえ" M PLUS Rounded 1c 800 15px `--ink`, "THEMES" Zen Dots
  9px `--chrome-4` tracking .1em, the three dots at the right (11px, lime/sky/pink jelly).
- **Face** (`.win .bd`): `--paper`, radius 10, 1px `--chrome-3`; `.tp .bd`: padding 10, two
  columns 288px + rest, gaps 10 (rows) 12 (columns).
- **Left**: the pick's `desk` picture, 288 wide at 16:9, radius 10, a 3px white border, a 1px
  `--chrome-3` ring and the drop. 10px under it an LCD (`.lcd`) the full width: 20px tall, radius 4,
  `--lcd` with the 2px scan lines, `--lcd-ink` DotGothic16 16px, the "着" label (a 15px `--lcd-ink`
  circle, M PLUS Rounded 800 10px in `--lcd`), then the pick's `title`. 4px under it the pick's
  `line`: M PLUS Rounded 800 12px/1.45 `--chrome-4`.
- **Tiles** (`.tp .tiles`, `.tp .tile`): two columns, gaps 16 (rows) 12 (columns), padding-top 8. A
  tile: radius 12, fill `mix(--paper, --chrome-2 35%)`, 1px `--chrome-3`, padding 4 4 6; the theme's
  `lock` picture the tile's width, radius 7; under it its Japanese label (M PLUS Rounded 800
  13px `--ink`: nvh 中継, simple いつもの, w98 ドット, y2k ケータイ; another theme: its `short`) and
  caption (`short` in capitals, Zen Dots 8px `--chrome-4`, tracking .1em). The pick (`.tile.s`):
  `--gl-pink`, border pink 30% darker, a 3px white ring and 1px `--pink` outside it, labels white,
  a yellow "✦" (17px) at its top-right (-7, -11). The worn one: the sticker "使用中" (`.sticker`:
  `--yellow` pill, `--sun` text M PLUS Rounded 800 11px, padding 4 7, 2px white border, the drop,
  rotated -12°) at its top-left (-12, -12).
- **Footer** (`.tp .ftr`): the full width, a 2px dotted `--chrome-2` rule above, padding-top 8,
  min 30px, M PLUS Rounded 800 12px `--chrome-4`: keys (`.kbd`: 800 10px, padding 3 6, 1px
  `--chrome-3`, radius 5, white, `--chrome-4`, a 1px `--chrome-3` shadow) "←→" 選ぶ, "⏎" 決定, "Esc"
  戻る. At the right: busy, the phone's 通信中 (`.loading` in `--ink`: the five antenna bars, then
  通信中, then three 8px dots, `--chrome-4` off and pink on), stepping over `busyMs` as the kit's
  eight steps of 140 ms do (bars ceil(i×5/8), dots i mod 4); done "着せかえ完了 ✦"; same "いま使用中 ✦";
  fail: the keys go and the alert pill (`.alertbar`: the red jelly, 2px white border, the drop,
  white 800 13px; "!" in a 26px white circle in `--sun`) says 着せかえ失敗 with `session.message`
  in an LCD after it.
- **Motion** (`TPS.y2k`): the window opens with the jelly pop (scale .84, 1.1, .96, 1, 45 ms each,
  from its top-right); a picked tile pops the same way; after a switch the sticker pops onto the new
  worn tile (.4, 1.15, .95, 1). `columns`: 2 (up and down move a row). Nothing moves while idle.
