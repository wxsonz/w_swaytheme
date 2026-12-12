# w_swaytheme
Whole-desktop themes for my sway session on the laptop: one command turns the bar, lock
screen, notifications, launcher and window look into one theme, live.

Switch: `switch/swaytheme list | current | set <name>` (does nothing visible until the
cutover, phase 2: nothing reads its link yet)
Check everything: `make check`
Screenshots of a theme in a private headless sway: `make shots THEME=simple` (into out/)
Live vs the `simple` copy: `tools/drift` (reads only; prints what changed in ~/_dot/sway)
Fonts the kit's styles need: `tools/fonts` (downloads them into ~/.local/share/fonts; the
shots use a copy in out/data/fonts, made with `XDG_DATA_HOME=$PWD/out/data tools/fonts`)
Layout:
- `themes/`: one folder per theme, every file that decides how the desktop looks
  ([themes/CONTRACT.md](themes/CONTRACT.md)).
- `shared/`: what the kit's themes share: the bar's data and clicks, the popups, the lock's
  PAM and session lock, huewire's colours with the kit's colour maths
  ([shared/CONTRACT.md](shared/CONTRACT.md), decisions/003). A theme holds only its look.
- `switch/`: the command that makes a theme current ([switch/CONTRACT.md](switch/CONTRACT.md)).
- `specs/`: what to build, in numbers: one spec per kit style, and the research behind
  phase 1 ([specs/CONTRACT.md](specs/CONTRACT.md)).
- `tools/`: `check/` (the checks `make check` runs, one rule each), `shots`, `drift`, `fonts`.
- `tests/`: the tests of the checks and of the switcher; `fixtures/` holds huewire colour files.
- `decisions/`: why the shape is what it is.
- [PLAN.md](PLAN.md): the goal, the phases, what is decided and what is open.

Themes: `simple` (today's look, copied 2026-12-12), and from the theme kit
(~/_dot/rice/theme-kit.html, github.com/wxsonz/rice): `nvh` (NVH × Sportsbrut), `w98`
(w-98), `y2k` (Neo-Y2K). Each theme's README says what it shows and what mako, fuzzel and
sway can't do of its kit style.
Colours are never a theme's: they come from huewire (decisions/002).

Nothing here is live yet. Today's look still runs from ~/_dot/sway (bar/, lock/) and
~/.config/{mako,fuzzel}; the switcher takes over in phase 2 (PLAN.md).
