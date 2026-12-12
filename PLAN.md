# Plan

## Goal
One command turns my whole sway desktop into one theme, live: the bar and its popups,
the lock screen, notifications, the launcher, the window look, and later the OSD, the
desk-switch takeover and the wallpaper. Four themes: `simple` (today's look), NVH ×
Sportsbrut, w-98 and Neo-Y2K, built from the theme kit (~/_dot/rice/theme-kit.html).
Any theme works in any huewire palette (decisions/002).

Done means:
- `<switcher> <theme>` changes everything above in under a second, without restarting
  sway or losing a window, and `<switcher> simple` gives back today's look pixel for pixel.
- Each theme matches its kit section (my look-and-feel check, PROOF-10).
- Idle costs nothing: no timers, no animation while nothing changes, no blur. Switching
  desks and themes drops no frames at 240 Hz.
- `make check` passes.

Not the goal: changing what the desktop does (keys, Alt+Tab, minimize, recording, the
grid), GTK/Qt app themes, Spotify (w_spicetify), the grid overview (gridview, own repo).

## Parts a theme holds
Now (themes/CONTRACT.md): bar, lock, notifications, launcher, window look.
Later, each added to the contract first (PLAN-5), as the kit has them:

| Part | NVH × Sportsbrut | w-98 | Neo-Y2K |
|---|---|---|---|
| bar | bar cells, timing tower | task buttons, pip gauge | pills, LCD readouts |
| popups | lineup menu, fixtures calendar, head-to-head audio | menu | menu |
| lock | scene 4: day paper, echo clock | - (to design) | standby screen |
| notifications | killfeed + ticket | alert tape | alert banner, mail bubble |
| desk switch | frame takeover (scene 2) | fold, swap, unfold | drop and pop |
| focus | focus slam | draws in, 8 px steps | jelly pop |
| OSD | number roll | plate | OSD |
| now playing | strap | - | - |

## Phases
Each phase ends with `make check` passing, my look check where it's visual, and a commit
when I say so.

0. **Setup** (done 2026-12-12): repo, Code Book block, theme contract, `simple` copied
   (decisions/001), checks for B1–B4, `tools/drift`.
1. **Decide the shape**: the open questions below, answered at once. Each answer that
   changes the shape becomes a decision file.
2. **Switcher + cutover, `simple` only.** The switcher links a theme in, recolours nothing,
   reloads what it must. A headless-sway shot tool (`make shots`) photographs a theme's
   bar, lock and a notification in a temp HOME. Pin today's look as shots first; after the
   cutover the shots of `simple` must match them. Then ~/_dot/sway's config and sway-lock
   point at the switcher's paths (with my OK: it is another project and my live session).
3. **Split the bar's data from its look** (if question 1 says so), proved by the same
   shots: `simple` unchanged, pixel for pixel.
4. **NVH × Sportsbrut**, one part at a time: bar, popups, lock, notifications, window look,
   then the later parts. One worker task per part, spec'd from the kit's CSS.
5. **w-98**. 6. **Neo-Y2K**. Same way.

## How the work runs
- The lead (Opus) writes each task as a spec: the files, the kit section and its CSS
  values, the behaviour, the check. A Haiku worker builds it and runs `make check`. The
  lead reviews the diff and the shots, then hands me what to look at.
- If Haiku can't get a visual part right after two tries (PLAN-8), the lead says so and
  asks before moving that task to a bigger model.

## Open: phase 1 questions
1. **Shared data, per-theme looks?** Today's bar is ~1,700 lines of QML. About a third is
   data (sway's windows, sway-rec, the program glyph table, Pipewire, the tray); the rest is
   look. Copying it into
   four themes means fixing a bug four times. Recommended: one shared data folder,
   themes hold only views; done in phase 3, before theme 2 (CODE-7: we know there will be
   four copies).
2. **Who owns the bar and lock after the cutover?** Recommended: they move here; ~/_dot/sway
   keeps the config, keys and scripts, and runs whatever theme is current.
3. **Notifications: mako or Quickshell?** mako can only change layout, font and borders;
   the kit's killfeed, alert tape and mail bubble need their own drawing and motion.
   Recommended: a Quickshell notification server in the bar's process (no new process),
   from phase 4; `simple` keeps mako.
4. **All 16 colours for QML.** The bar reads 4 colours from huewire's sway file; the new
   themes need the whole palette, live. Recommended: a huewire target that writes the
   palette as a small file the themes watch (a huewire change, through its own team).
5. **Which theme first?** Recommended: NVH × Sportsbrut (the newest research, the most
   parts designed).
6. **GitHub?** Recommended: private wxsonz/w_swaytheme, like rice.
