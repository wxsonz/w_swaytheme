# Spec: the graphics setup on the battery

> 2026-12-14: the battery joined the power group (specs/bar-groups.md); the setups are in that group's
> right-click menu (`desk.powerMenu`), and `desk.gfxMenu` and the `battery` Hit row are gone.

The owner switches this laptop between three graphics setups with ~/.local/bin/gfx (its own repo,
~/_dot/fuel): `igpu` (the RTX 4060 off: least power), `hybrid` (the 4060 on for prime-run), `dgpu`
(the panel wired to the 4060 by the MUX: most fps, most power). Each takes a reboot, and gfx asks for
sudo. Asked on 2026-12-14: switch it from the bar's battery part, in every theme. It sits on the
battery because the setup is what decides how long the battery lasts.

## Data and clicks (shared, done)
- `shared/Gfx.qml` (singleton, shared/CONTRACT.md): `present`, `now`, `next`, `pending`, `code`,
  `nextCode` (igp, hyb, dgp), `modes`, `set(id)`. `now` comes from the firmware (the MUX and the
  4060's power), read once: it only changes with a reboot. `next` is supergfxd's config, followed by a
  file watch as gfx rewrites it. No process, no timer.
- `set(id)` opens Ghostty running `gfx <id>`, which stays open after it exits (`--wait-after-command`):
  gfx needs a terminal for its sudo password, and asks before it reboots, so it does the confirming.
  The bar never runs `supergfxctl -m` (gfx's note: in 5.2.7 that can end the session).
- `desk.gfxMenu()`: the title "graphics", or "graphics: dgpu after the reboot" while pending. It has
  one row for each setup ("igpu     iGPU only, RTX 4060 off  (now)"), with ✓ on the next boot's. The
  running setup is greyed while nothing is pending (nothing to switch to).
- `Hit { owner: bar; does: "battery" }`: left opens that menu under the battery (only while
  `Gfx.present`), right the bar menu.
- `tools/shots` sets `SWAYTHEME_GFX` to a fixture: igpu now, dgpu after the reboot, so every shot shows
  the pending look.

## Rules for every theme
- The battery item gets the `battery` click (a `Hit`, or the theme's own `does: "battery"`).
- After what the battery shows today, add the mode: `Gfx.code` (or `Gfx.now` where the theme spells
  words out), and while `Gfx.pending` add "›" and the next one: "igp›dgp". `visible: Gfx.present`
  on it: a machine without the MUX shows the battery as before, with no stray gap.
- The pending look is the one state: draw it in the theme's attention colour named below. At rest the
  mode is in the theme's quiet label colour.
- Nothing moves while idle: no animation, no timer. Colours only from the theme's tokens
  (decisions/002), type from the parts the bar already has.

## Per theme
| Theme | Change |
|---|---|
| nvh | themes/nvh/bar/Bar.qml, the battery `Part` (`Mono` chg/bat, `Pips`, `Cond`, the time `Mono`): give it `does: "battery"`, and add a last `Mono` with text `Gfx.code + (Gfx.pending ? "›" + Gfx.nextCode : "")`, `visible: Gfx.present`, colour `bar.label` at rest and `bar.ink` while pending |
| w98 | themes/w98/bar/Bar.qml, the battery `Seg` (kanji 電, the pips `Well`, `Num`, the CHG/time `Tele`): give it `does: "battery"`, and add a last `Tele` with text `(Gfx.code + (Gfx.pending ? "›" + Gfx.nextCode : "")).toUpperCase()` ("IGP›DGP"), `visible: Gfx.present`, colour `Style.dim` at rest and `Style.caution` while pending |
| y2k | themes/y2k/bar/Bar.qml, the battery `Item` (frame + `Text` percent): put `Hit { owner: bar; does: "battery" }` in it, as the stats item has, and add after the percent `Text` a second `Text` in the same font (`Style.round`, ExtraBold, 11 px) with text `Gfx.now + (Gfx.pending ? " › " + Gfx.next : "")`, `visible: Gfx.present`, colour `Style.chrome4` at rest (quieter than the percent's `Style.ink`) and `Style.pink` while pending |
| simple | themes/simple/bar/: add the link `Gfx.qml -> ../../../shared/Gfx.qml` (as Brightness.qml is). Turn the battery `Label` into a `Button` like the brightness one, with the `Label` inside it, and keep its FileViews and text. Text: as now, then `" " + Gfx.now + (Gfx.pending ? " › " + Gfx.next : "")` when `Gfx.present`. Its colour is `Theme.text`, or `Theme.accent` while pending. Left click: a new `gfxMenu(x)` next to `recMenu` in that file, which opens simple's own `menu` with the same rows as shared/Desk.qml's `gfxMenu()` (copy them). Right click: `bar.barMenu(...)` as the other buttons do. Do it only while `Gfx.present`: otherwise left does nothing |

Every file's 1–3 line top comment, and the comment over the battery item, say the new part (the
mode, and that a click opens the graphics menu).

## Done when
- `make check` passes.
- `tools/shots themes/<theme>` draws the bar with the mode after the battery in the pending look
  (igp›dgp, or igpu › dgpu). The lead runs shots and looks.
