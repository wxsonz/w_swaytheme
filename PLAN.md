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
| now playing | strap | - | MD deck |

## Phases
Each phase ends with `make check` passing, my look check where it's visual, and a commit
when I say so.

0. **Setup** (done 2026-12-12): repo, Code Book block, theme contract, `simple` copied
   (decisions/001), checks for B1–B4, `tools/drift`. Then, by Haiku workers: the switcher
   (switch/, B1–B8, tested only against fixtures), `make shots` (headless sway; `simple`'s
   bar, launcher and notification shots look right), `tools/fonts`, and specs/: a build
   spec per kit style plus the research for questions 1, 3 and 4.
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

Done out of order (2026-12-12, the owner's goal "finish all the themes"): phases 4–6 before
2 and 3. The new themes don't wait for simple's split: they sit on `shared/` (decisions/003),
built from the kit with the shots as the proof; `simple` stays the byte copy. The owner
chose how: Haiku workers wrote the config parts (mako, fuzzel, sway look, README); the lead
built NVH's bar and lock as the worked examples and moved every click into `shared/Hit.qml`;
Haiku workers then built the w-98 and Neo-Y2K bars and locks on that pattern. w-98's lock is
derived from its rules (the kit has none). Phase 2 (the cutover) and phase 3 (simple on
`shared/`) are still open, and still need the owner's OK.

7. **Theme panel** (decisions/004): a themes button in every bar and a launcher entry open
   a panel, in the current theme's look, that lists the themes with previews and switches.
   Designed in the kit first (~/_dot/rice: a "theme switcher" for each style; simple's from its
   own popups), then built: `swaytheme panel`, `themes/<t>/panel/`, the bars' button. Then the
   cutover (phase 2), with the owner's OK.
   Built 2026-12-12: the kit's three panel sections (rice 428c3b4); `swaytheme info` and
   `panel` (B9–B13), `shared/PanelShell.qml`, `Picture`, `Themes`, every theme's `about.json`
   (B5), `make previews` (each theme's `preview/` in huewire's colours of the moment), `make
   install` (swaytheme on PATH and the launcher's "Themes"; run at the cutover); NVH's panel and
   KIT button by the lead as the worked example, w-98's, Neo-Y2K's and simple's panels by Haiku
   workers from specs/w98.md, specs/y2k.md and specs/panel.md. simple's bar gets its button at
   the cutover, when it stops being a copy.

Phase 2, the cutover, done 2026-12-12 at the owner's request: ~/_dot/sway/config includes the
current theme's look.conf and runs its bar; sway-lock and sway-rec name the link; mako's and
fuzzel's default configs link into the theme; `make install` ran; simple's bar has its themes
button (simple stops being a copy: decisions/001 ends here, `tools/drift` is history). The old
files are kept in ~/.local/state/w_swaytheme/pre-cutover with a restore.sh (~/_dot/sway has no git).

8. **The terminal per theme**: a theme's look for tmux (status bar, pane borders, the key drawer;
   ~/_dot/tmux) and ghostty (type, cursor, padding, an idle-free shader), colours still huewire's.
   Done 2026-12-12: designed in the kit (each style's "Terminal" section), checked against the
   research in ~/_research/design/references/terminal-looks-by-style.md, built as each theme's
   `tmux/look.conf` and `ghostty/config` (B6, B7), shot by tools/shots (terminal.png). ~/_dot/tmux
   offers the pieces (status.conf's `@st_*`, borders per window, so huewire's palette reloads
   don't undo them); `swaytheme set` re-sources tmux and reloads Ghostty. The key drawer's
   contents are still drawer.sh's for every theme (only its frame and title follow the theme).
9. **Notifications and the launcher in Quickshell**, replacing mako and fuzzel's launcher, so the
   kit's killfeed, alert tape and mail bubble can be drawn (specs/qs-notifications.md).
   Notifications done and live 2026-12-13 (decisions/005): one session host, `themes/<t>/host/`,
   on shared/HostShell.qml; NVH's killfeed, ticket and wall by the lead, w-98's toasts and tape,
   Neo-Y2K's mail bubbles and alert pill, simple's mako copy by Haiku workers (specs/host.md).
   mako is retired; D-Bus starts the host.
   The launcher done and live 2026-12-13: in the same host (Alt+Space / Alt+F2 over IPC), designed
   in the kit (w-98 "Launch 起", NVH "10 Lineup"; Neo-Y2K's 検索 window was there), NVH's by the
   lead, the rest by Haiku workers; icons through `//@ pragma IconTheme breeze-dark` (the session
   sets no Qt icon theme). fuzzel stays for the tray menus and the clipboard. The owner's change
   to NVH's killfeed: a notification lands big (64 px), folds to the kit's 26 px row at 3 s, and to
   its code chip at 6 s, until 8 s.
10. **Power and stats in the bar** (specs/stats.md), done 2026-12-14: `shared/Stats`, `stats-read`
   and `StatsPanel`; the item in every bar (NVH and w-98 by the lead, Neo-Y2K and simple by Haiku
   workers). The bar's readings come once a minute (the idle rule); the open panel reads each second.
11. **A switch without the seams** (decisions/006), done 2026-12-14: the panel freezes the screens
   with a picture, switches under it, and the new theme's panel takes the picture away in the
   theme's own motion (`panel/Arrive.qml`, specs/arrive.md): NVH's slab sweep by the lead, w-98's
   stepped fold and Neo-Y2K's drop and pop by Haiku workers, simple fades. Checked in the headless
   sway (`tools/shots`: arrive-25, -50, -75.png; `SHOTS_FRAMES=1`: frames-switch.png); the owner's
   look on the live desktop is still to come.
12. **The launcher, a form per theme** (specs/launcher.md), 2026-12-14: no longer four small boxes
   near the top. Sizes come from the screen (`host.launchW`/`launchH`, a unit of height / 72). NVH:
   the whole screen as a game's menu (the big word, the leaning panel); w-98: the terminal plate
   over the dithered desktop; Neo-Y2K: the keitai 3 x 3 grid in one sky-jelly shell; simple: the
   same box, bigger (the owner's second round, same day: NVH not a popup, w-98 its terminal look
   back, Neo-Y2K in harmony). The panel's previews are close looks now
   (tools/shots step 10). The kit (~/_dot/rice) still shows the old launchers.
13. **The lock without the seams** (specs/lock.md), 2026-12-14: the lock comes and goes under the
   desktop's picture in the theme's own scene change (`LockShell.veil` = the theme's Arrive), and
   no face shows how many characters are typed (`session.typed` replaced `session.length`).
   Not seen: an unlock (the headless test cannot type a password).
14. **Brightness, the graphics setup, groups** (specs/brightness.md, specs/gfx.md,
   specs/bar-groups.md), 2026-12-14: brightness in every bar (`shared/Brightness`, a file watch);
   gfx's three setups from the bar (`shared/Gfx`: a terminal runs gfx, which asks for sudo and the
   reboot); then the owner found the right side cluttered: it is now REC (one small mark while idle, a click records), a
   sound group and a power group, each drawn as one block in the theme's idiom, with a right-click
   menu of its own for volume, brightness, power, the clock and the app icons. A notification's
   small picture file (Claude Code's mascot) is its icon again (`HostShell.isPicture`: over 128 px).
   The sound panel (specs/sound-panel.md): sound & light (levels, outputs, the mic, apps merged per
   app), a face per theme (`bar/Sound.qml`: w-98's 音 plate with trackbars, Neo-Y2K's 音声出力 window,
   NVH's AUDIO OUT card; simple's own Audio.qml), by Haiku workers. Each device keeps its own slider
   and a click makes it the default (KDE's quick switch, the owner's ask). Seen in the headless sway on
   the laptop's real PipeWire (read only): devices, levels, apps; not yet clicked or dragged.
   NVH's killfeed shows the app's icon in every stage (its code only without one), and its window
   reaches the screen edge so a row slides off it; the w-98 and NVH launchers show app icons too.
   Exits: every feed's list was `height: contentHeight`, so it shrank the moment a row left, and Qt
   hid that row at once (its exit never played: the owner saw them pop out). Then, alone, it still
   popped: rewritten so nothing races. A row that goes is marked (`going`), stays shown for the
   face's `exitMs` while it plays its own exit, and only then is taken out; the window is up because
   the row is. Lists have a fixed height; `SHOTS_EXIT=1` (and `=alone`) films an exit. Also: a
   sender's expire time is in ms (it was taken as s).

Not now: SwayFX for window frames (the owner, 2026-12-12). Long term: the owner's own desktop.

## How the work runs
- The lead (Opus) writes each task as a spec: the files, the kit section and its CSS
  values, the behaviour, the check. A Haiku worker builds it and runs `make check`. The
  lead reviews the diff and the shots, then hands me what to look at.
- If Haiku can't get a visual part right after two tries (PLAN-8), the lead says so and
  asks before moving that task to a bigger model.

## Open: phase 1 questions
1. **Shared data, per-theme looks?** Today's bar is ~1,700 lines of QML: 36% data, 18%
   look, 34% both in one item (specs/bar-split.md: the task strip, menus and popups mix
   them; its section 3 says how each splits). Copying it into
   four themes means fixing a bug four times. Recommended: one shared data folder,
   themes hold only views; done in phase 3, before theme 2 (CODE-7: we know there will be
   four copies).
2. **Who owns the bar and lock after the cutover?** Recommended: they move here; ~/_dot/sway
   keeps the config, keys and scripts, and runs whatever theme is current.
3. **Notifications: mako or Quickshell?** mako can only change layout, font and borders;
   the kit's killfeed, alert tape and mail bubble need their own drawing and motion.
   Quickshell's NotificationServer covers every mako feature in use (specs/qs-notifications.md;
   proved on a private bus). Catch: mako owns the bus name and D-Bus restarts it on the
   next notification, so a switch to a Quickshell theme must keep mako from starting.
   Recommended: a Quickshell notification server in the bar's process (no new process),
   from phase 4; `simple` keeps mako.
4. **All 16 colours for QML.** The bar reads 4 colours from huewire's sway file; the new
   themes need the whole palette, live. Found (specs/huewire-palette.md): huewire already
   rewrites ~/.cache/huewire/scheme.json on every recolour, with the 16 ansi colours and
   named roles (accent, surfaces, muted…); its format is in huewire's own contract.
   Recommended: themes watch that file. No huewire change.
5. **Which theme first?** Recommended: NVH × Sportsbrut (the newest research, the most
   parts designed).
6. **GitHub?** Recommended: private wxsonz/w_swaytheme, like rice.
7. **The kit's endless blinks.** w-98 has three blinks that never stop, Neo-Y2K a badge,
   a caret and a marquee (specs/w98.md, specs/y2k.md); the idle rule forbids them.
   Recommended: each blinks only while its thing is happening (REC while recording, the
   caret while the launcher is open), and is still otherwise.
8. **Parts the kit doesn't draw.** w-98 has no lock, launcher, window look or OSD;
   Neo-Y2K no window look. Recommended: design them in the kit first (rice), as before,
   then build: the kit stays the one design source.
9. **Fonts.** None of the kit's 8 families is installed (the kit page fetched them from
   Google Fonts). `tools/fonts` downloads all 8 (OFL) into ~/.local/share/fonts/w_swaytheme.
   Recommended: run it before phase 4.
