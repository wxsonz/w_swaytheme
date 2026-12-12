# w_swaytheme: for agents

## Code design
Follow my Code Book: ~/_research/software/me/code-book.md
(read it first, then the chapters it names). Kind: none (QML, shell, config files).
Check command: `make check`. One rule's check: `tools/check/<name>`.
Differences from the book: none yet.

## Read first
README.md, PLAN.md, themes/CONTRACT.md, the decisions/. The design of every theme is the
theme kit, ~/_dot/rice/theme-kit.html (its own repo): read the style's section before
building a part of it, and take sizes, type and motion from its CSS, not from memory.

## Rules here
- My session is live: never write ~/.config, never reload sway, mako or Quickshell, never
  run the switcher against my real HOME. Tests and shots use a temp HOME and a headless
  sway (WLR_BACKENDS=headless; see ~/_dot/sway_gridview/tests/gui for how).
- ~/_dot/sway is another project. Read it, never edit it from here.
- Colours come from huewire, never from a theme (decisions/002).
- Idle costs nothing: no timers, no animation while nothing changes; no blur. The one tick
  allowed is the clock's, once a minute (`SystemClock` with `precision: SystemClock.Minutes`,
  as simple's bar does). A blink runs only while its thing lasts (recording, an urgent
  window), as a stepped `Timer`, never an endless animation. The laptop runs at 240 Hz
  and must not drop frames during a switch.
- QML: tabs, as in ~/_dot/sway/bar. Every file starts with 1–3 lines saying what it does.

## Workers
The owner's choice: worker jobs (copying, check scripts, building one part of one theme
from a written spec) go to Haiku subagents; the lead (Opus) writes specs, reviews, runs
the checks and talks to me. A worker does one task, runs `make check`, and reports in
PLAN-7's form. Workers don't commit; the lead does, when I say so.
