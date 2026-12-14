# w_swaytheme
Whole-desktop themes for my sway session on the laptop: one command turns the bar, lock
screen, notifications, launcher and window look into one theme, live. Each theme brings its
own theme panel, a switcher drawn in that theme's look, opened from a button in the bar.

[![check](https://github.com/wxsonz/w_swaytheme/actions/workflows/check.yml/badge.svg)](https://github.com/wxsonz/w_swaytheme/actions/workflows/check.yml)

## The themes
Each picture: the desktop with the theme panel open (top), then a popup, the launcher, a
notification and the lock screen. Shot in a private headless sway by `tools/shots`; colours
are whatever [huewire](https://github.com/wxsonz/huewire) holds at the time, since no theme
has colours of its own.

### NVH × Sportsbrut · `nvh`
A broadcast for one desktop: scoreboard bar, killfeed, motion in held poses.
The panel is "Kit select": the theme in play and the pick, split at 45° with a VS chip.

![NVH × Sportsbrut](docs/nvh.png)

### w-98 · `w98`
A PC-98 deck: bevelled plates, 16-dot type, reverse video.
The panel is the 調 Themes plate: a list, a sunk preview with the lock inset, pips while it switches.

![w-98](docs/w98.png)

### Neo-Y2K · `y2k`
2001 keitai: chrome bezels, jelly pills, LCD, stickers.
The panel is 着せかえ, a phone's theme gallery: lock-screen tiles, the 使用中 sticker, 通信中 while it switches.

![Neo-Y2K](docs/y2k.png)

### simple · `simple`
Today's look: one quiet bar, a focus chip, no borders, ice on the lock.
The panel is one of its own menus, with a picture of the picked theme.

![simple](docs/simple.png)

## How it works
- A theme is a folder, `themes/<name>/`, holding every file that decides how the desktop
  looks: `bar/` and `lock/` (Quickshell), `panel/` (the theme panel), `mako/config`,
  `fuzzel/fuzzel.ini`, `sway/look.conf` (window look only: no keys, no outputs),
  `tmux/look.conf` and `ghostty/config` (the terminal: tmux's bar, pane labels and frames;
  Ghostty's type and cursor) and `about.json` (the panel's card). [themes/CONTRACT.md](themes/CONTRACT.md) lists the parts.
- `swaytheme set <name>` points `~/.config/w_swaytheme/current` at the theme, then has sway,
  the bar and mako reload. Every program reads its theme through that link.
- Notifications come from a session host (`themes/<name>/host/`, decisions/005): one
  Quickshell process for the session that draws them in the theme's look (NVH's killfeed and
  wall, w-98's toasts and alert tape, Neo-Y2K's mail bubbles, simple's mako-like cards) and
  keeps them on screen across a theme switch. A click jumps to the window it came from. The
  same host is the app launcher (Alt+Space), drawn in the theme's look too.
- `swaytheme panel` opens the current theme's panel: arrows or 1-9 to pick, Enter to switch,
  Esc to close. After a switch the panel reopens in the new look.
- `shared/` holds what the themes share: the bar's data and every click, the popups, the
  lock's PAM and session lock, the panel's behaviour. A theme holds only its look
  ([decisions/003](decisions/003-shared-data-theme-looks.md)).
- Colours come from huewire, never from a theme
  ([decisions/002](decisions/002-colours-come-from-huewire.md)), so any palette fits any theme.

## Use
Needs sway, [Quickshell](https://quickshell.org) 0.3, mako, fuzzel, huewire, and the fonts
the themes name (`tools/fonts` fetches them into `~/.local/share/fonts`).

```sh
make install                  # swaytheme on PATH and a "Themes" launcher entry (~/.local)
swaytheme list                # the themes
swaytheme set nvh             # make one current
swaytheme panel               # open (or close) the theme panel
swaytheme info                # the themes and their cards, as JSON
```

sway then reads the theme through the link: the bar as
`exec_always qs -n -d -p ~/.config/w_swaytheme/current/bar`, the window look as
`include ~/.config/w_swaytheme/current/sway/look.conf`, and so on
([switch/CONTRACT.md](switch/CONTRACT.md), "Read by").

Status: live on my laptop since 2026-12-12 (the cutover, [PLAN.md](PLAN.md) phase 2). mako and
fuzzel read their usual config paths, linked into the current theme, so every script that runs
fuzzel follows the theme too.

## Development
- `make check`: the tests (the checks, the switcher against fixtures), then every check
  against `themes/`: QML parses, fuzzel and sway accept the configs, every theme has every
  part, links and card. CI runs it on Arch.
- `make shots THEME=nvh`: screenshots of a theme in a private headless sway, in a temp
  HOME; it never touches the live session. `make previews`: every theme's `preview/`
  pictures for the panel. `tools/gallery`: the pictures above, from the shots.
- `tools/drift`: what changed in my old config since `simple` was copied from it (history: since
  the cutover simple is the source, and has its own themes button).

Layout:
- `themes/`: one folder per theme ([themes/CONTRACT.md](themes/CONTRACT.md)).
- `shared/`: what the themes share ([shared/CONTRACT.md](shared/CONTRACT.md)).
- `switch/`: `swaytheme` ([switch/CONTRACT.md](switch/CONTRACT.md)).
- `specs/`: what to build, in numbers: one build spec per style, taken from my theme kit (a
  private design file), and the research behind the shape ([specs/CONTRACT.md](specs/CONTRACT.md)).
- `tools/`: `check/` (one rule each), `shots`, `gallery`, `drift`, `fonts`.
- `tests/`: the tests of the checks and of the switcher; `fixtures/` holds huewire colour files.
- `share/`: the launcher entry `make install` writes.
- `decisions/`: why the shape is what it is. [PLAN.md](PLAN.md): the phases.

Built with Claude Code: the lead writes specs and reviews, workers build one part each
([AGENTS.md](AGENTS.md)).

## License
[MIT](LICENSE)
