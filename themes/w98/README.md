# w98

A PC-98 deck with Vectorheart telemetry: opaque plates with steel bevels, 16-dot type on an 8 x 16 cell, reverse-video focus, stepped motion, square corners.

## Source

- The theme kit, `~/_dot/rice/theme-kit.html`, style `.kit-w98`: CSS lines 52-151, page lines 1006-1157 (rev 0.2, line 1008).
- `specs/w98.md`: the build spec, with every value taken from those lines. The kit has no launcher, no lock and no window look for w-98; those parts are derived as the spec says.

## Look

- Bar: 24 px high, an instrument console on the steel plate (rev 3, specs/w98-bar.md): readings on dark monitors in 7-segment digits, labels silkscreened beside them that light as lamps, knobs with LED rings for volume and brightness, LEDs for the power profile and graphics setup, a segmented clock display with Japanese weekday annunciators, window keys pressed when focused, the battery at the right end (see `bar/`).
- Popups: square plates with a 2 px raised bevel and a title strip in Barlow Condensed bold; menu rows 24 px, the selected row reverse video (see `bar/`).
- Lock: derived from the style's rules, since the kit has none for w-98: a bevelled plate on the 8 x 16 cell, the alert tape for failures, a pip gauge for the password length (see `lock/`).
- Notifications (mako): a toast plate 360 px wide, square corners, 2 px border, 8 px padding; the app name is the who-line (Barlow Condensed bold 13 px), the summary and body are DotGothic16 16 px; an urgent notification is underlined with a "!" and stays until dismissed.
- Launcher (fuzzel): the kit has no launcher for w-98, so it is derived from the style's menu popup: a 200 px plate (25 characters of 8 px), DotGothic16 16 px, 24 px rows, 6 rows shown, 2 px border, square corners, reverse-video selection.
- Window look (sway): none beyond simple's. The kit draws no window frame, gap or title bar, and sway can't draw bevels; focus is the bar's reverse-video task.

## Colours

Colours are huewire's, read at run time through `shared/Hue.qml` (`~/.cache/huewire/scheme.json`) for the bar, popups and lock, and through huewire's include lines for mako and fuzzel (`decisions/002`). The theme adds no colours. The kit's roles map onto huewire's palette as the kit's `--k*` values:

- `ground` = kbg, `plate` = ksurf, `plate2` = ksurf2 (title strips), `ink` = kfg, `subtle` = ksub, `dim` = kmut
- derived: `faint` = ksurf2 mixed 78% with kfg (empty cells, hairlines), `hair` = faint
- `accent` = k2 (focus, today, selection), `on-accent` = kbg
- `alert` = k1 (urgent, recording, low battery, destructive), `caution` = k3 (glyphs, warnings), `info` = k6
- bevel light `hi` = k7, bevel dark `lo` = k0

Nothing in this folder names a colour; mako and fuzzel take theirs from the huewire include lines.

## Files

| File | Is |
|---|---|
| `README.md` | this file |
| `bar/` | the bar and its popups: `shell.qml`, `Style.qml`, `Bar.qml` (being built) |
| `lock/` | the lock screen: `shell.qml`, `Face.qml`, `Style.qml` link (being built) |
| `mako/config` | notifications: width, padding, border, cell font, who-line format, urgent state |
| `fuzzel/fuzzel.ini` | launcher: font, width, rows, border, square corners |
| `sway/look.conf` | window look: borders, title bar padding, cursor (look lines only) |

## What mako, fuzzel and sway can't do of the kit

- mako: a two-tone bevel (border-size draws one colour all round); the full-width alert tape with chevrons (mako draws only a popup).
- mako: blinking (the urgent "!" is an underline, not a blink); the uppercase and letter-spacing of the kit's who-line are typed by hand, so an app's own name is shown as it sends it.
- mako: the kit's 24 px line height (mako takes the font's own metrics); the separate title strip (the summary is in the body).
- fuzzel: a per-row "▶" marker and 24 px indent, a right-aligned shortcut hint, a row separator, and per-row padding (the pad is the whole window's).
- fuzzel: a two-tone bevel (`[border]` is one colour all round).
- sway: bevels, and the kit's frame of the desk sample; the stepped fold and focus chip are drawn by the bar, not sway.
