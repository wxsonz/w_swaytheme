# nvh

NVH × Sportsbrut: the Neo-Vectorheart kit style with the Sportsbrut broadcast layout (a scoreboard bar, a timing tower, a killfeed, straps, takeovers), black and white with one signal colour.

## Source

- Theme kit, NVH style: `~/_dot/rice/theme-kit.html` (REV 0.4): CSS l.573–1005, page markup l.1637–2068.
- Build spec: `specs/nvh.md`. Every value here comes from it, or from the kit where the spec points there.
- Only the config parts are in this folder (mako, fuzzel, sway look); the bar and lock are built from the spec by other work.

## Look

- Bar: 24 px high, black ground with hairline rules. Desk block as a paper slant on the left, a map of 25 desk cells, task cells (focused one paper with a 45° corner, asleep ones outlined), the clock in a paper box in the middle, volume and battery as pips, the tray at the right. ON AIR shows only in the live stage.
- Popups: fixtures calendar as a paper card with an ink header and a month wall; head-to-head audio bars in a grey frame. Type from the spec's roles (Archivo, Share Tech Mono).
- Lock: day stage (paper on light grain), black ice replaced by the kit's echo of the clock in four held sizes, weekday and date at the right, a password strap and a footer row of six cells. PAM checks the password.
- Notifications (mako): a killfeed at the top right, 340 px wide, one row per notification, newest on top, three to four rows at most. Urgent rows use the signal colour.
- Launcher (fuzzel): the kit's lineup menu, a square list at the centre with the selected row in paper and ink.
- Window look: sway draws no borders, as in simple. The kit gives no window values and sway can't draw the 45° focus cut.
- Stages: play (default), focus, live, day; `data-stage` on the root in the kit, set by the stage buttons. Motion is the kit's four held poses at 50 ms; nothing moves while idle.

## Colours

Colours are huewire's, through `shared/Hue.qml`. Nothing in this theme sets a colour. The kit's derived colours map to huewire roles:

- `--g0` (ground), `--g1` (cards and the selected task), `--line` (rules), `--faint` (grid): from huewire's background.
- `--fg` (text), `--dim` (labels), `--paper` and `--ink` (the paper and ink fills): from huewire's text and background.
- `--sig` (signal, live and urgent) and `--on-sig` (text on signal): from huewire's red.

The kit's palette and the mapping to huewire roles are not in the kit (spec, PLAN question 4).

## Files

| File | What it is |
|---|---|
| `README.md` | This page |
| `bar/` | The bar, built from `specs/nvh.md` (Bar) by another worker |
| `lock/` | The lock screen, built from `specs/nvh.md` (Lock) by another worker |
| `mako/config` | Killfeed: anchor, size, margins, font, one-line format (Pango markup) |
| `fuzzel/fuzzel.ini` | Lineup launcher: font, width, padding, square corners |
| `sway/look.conf` | Window look: simple's lines (no borders, cursor) |

## What mako, fuzzel and sway can't do of the kit

- mako: a row is not forced to 26 px (`height` is a maximum), and the gap is set by margins only.
- mako: the code cell (paper box with the app code), the relative time, and the "N HELD" count on focus are missing; the focus stage only hides all notifications.
- mako: the ticket card (fields, stub, barcode, DotGothic16 message) and the wall alert strip (repeated words, slant) are not drawn.
- mako: the inverted row (one hold), and the 45° slant and dashed rules are not drawn.
- mako: text is not uppercased (Pango has no text-transform), and Archivo's width 62 and 125 can't be picked through fontconfig; the width is the normal one at heavy or medium weight.
- fuzzel: the selected row is square, not cut at 45°; the row height is not exact; the 236 px width is about 14 characters (estimate).
- fuzzel: no number per row, no key hint, no separator, no appear motion, no uppercase, and no outline text.
- sway: no 45° focus cut and no window frames; the kit's window look is not in the kit.
