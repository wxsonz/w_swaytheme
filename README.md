# w_swaytheme
Whole-desktop themes for my sway session on the laptop: one command turns the bar, lock
screen, notifications, launcher and window look into one theme, live.

Check everything: `make check`
Live vs the `simple` copy: `tools/drift` (reads only; prints what changed in ~/_dot/sway)
Layout:
- `themes/`: one folder per theme, every file that decides how the desktop looks
  ([themes/CONTRACT.md](themes/CONTRACT.md)).
- `tools/check/`: the checks `make check` runs, one rule each.
- `decisions/`: why the shape is what it is.
- [PLAN.md](PLAN.md): the goal, the phases, what is decided and what is open.

Themes: `simple` (today's look, copied 2026-12-12). Next, from the theme kit
(~/_dot/rice/theme-kit.html, github.com/wxsonz/rice): NVH × Sportsbrut, w-98, Neo-Y2K.
Colours are never a theme's: they come from huewire (decisions/002).

Nothing here is live yet. Today's look still runs from ~/_dot/sway (bar/, lock/) and
~/.config/{mako,fuzzel}; the switcher takes over in phase 2 (PLAN.md).
