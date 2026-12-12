# CONTRACT: switch/

## Job
Makes one theme the current one: links it in, then has the running programs reload. Opens and
closes the theme panel (decisions/004) and tells it what themes there are.

## Owns
- `switch/swaytheme`, the command.
- The link `${XDG_CONFIG_HOME:-$HOME/.config}/w_swaytheme/current` -> `<repo>/themes/<name>`
  (absolute). Only this command writes it (FLOW-1).

## Publishes: the command
- `swaytheme list`: every folder of `<repo>/themes/`, sorted, one name per line.
- `swaytheme current`: the name the link points at.
- `swaytheme set <name>`: checks the theme has every part (`tools/check/theme_parts`, run on
  a temp folder holding only a link to that theme), then:
  1. if a current link exists: effect `qs kill -p <link>/bar` (before the flip: the bar
     runs from the old theme's path). Its exit code is ignored: it fails when no bar runs.
     Whether qs matches the bar by the link's path or the resolved one is checked in phase 2.
  2. flips the link atomically: a new link under a temp name in the same folder, then
     `mv -T` over the old one; nothing else is left in the folder
  3. effect `swaymsg reload` (sway re-reads look.conf; its exec_always starts the bar again)
  4. the session host (decisions/005): effect `qs -p <link>/host ipc call host reload`, quiet;
     if that fails (no host runs), effect `qs -n -d -p <link>/host`
  5. effect `tmux source-file ~/.tmux.conf` (it sources the theme's tmux/look.conf), quiet,
     failure ignored (no tmux server is normal)
  6. effect `gdbus call --session --dest com.mitchellh.ghostty --object-path
     /com/mitchellh/ghostty --method org.gtk.Actions.Activate reload-config [] {}` (Ghostty
     re-reads its config, which includes the theme's ghostty/config), quiet, failure ignored
- Effects run through one function. With `SWAYTHEME_EFFECTS=<file>` set, it appends the
  command line to the file instead of running it (PROOF-9).
- `swaytheme info`: one JSON object: `{"current": <name> | null, "themes": [{"name", "dir"
  (absolute), "about" (the theme's about.json as it is, `{}` without one)}, ...]}`, themes as `list`
  orders them. The panel reads this, never the folders.
- `swaytheme panel [open|close]` (no argument: toggle). Panels are started from the theme's real
  folder, `<repo>/themes/<name>/panel` (qs names an instance by the path it was given, so a panel
  stays findable after the link flips), and closed by it:
  - close: effect `qs kill -p <repo>/themes/<t>/panel` for each theme that has `panel/shell.qml`
    (its exit code tells whether one was running), then effect `qs -p <link>/bar ipc call themes
    shown false` (the bar's button), both quiet;
  - open: with `SWAYTHEME=<repo>/switch/swaytheme` and `SWAYTHEME_BAR=<link>/bar` in its
    environment, effect `qs -n -d -p <the link's target>/panel`;
  - toggle: close; if none was running, open.
- The repo is found from the script's own path (`readlink -f "$0"`), never from the cwd.

## Exit codes
| Code | Means |
|---|---|
| 0, 2 | done; usage (unknown command, missing or extra argument) |
| 3 | no such theme (`swaytheme: no theme <name>`); `current`, `panel` or `panel open` with no link (`swaytheme: no current theme`) |
| 4 | the theme lacks a part: theme_parts' lines on stderr; link unchanged, no effects. `panel` opening a theme with no `panel/shell.qml`: `swaytheme: <name> has no panel/shell.qml` |
| 6 | linked, but an effect failed: `swaytheme: <command line> failed` on stderr; the later effects still run |
| 1 | the link could not be written (mv's own error on stderr); the old link stays |

## Read by (live since the cutover, 2026-12-12; ~/_dot/sway's side, not built here)
| Program | Reaches the theme as |
|---|---|
| sway | `include ~/.config/w_swaytheme/current/sway/look.conf` |
| the bar | `exec_always qs -n -d -p ~/.config/w_swaytheme/current/bar` |
| the bar's themes button, the bar menu's "themes", the launcher's Themes entry | `~/.local/bin/swaytheme panel` (`make install`) |
| sway-lock (~/_dot/sway/bin) | `qs -p ~/.config/w_swaytheme/current/lock/shell.qml` (its `*.frag` baked first), else its own ice |
| sway-rec, Meta+A | `qs -p ~/.config/w_swaytheme/current/bar ipc call ...` |
| the session host (notifications) | `exec qs -n -d -p ~/.config/w_swaytheme/current/host` in sway's config, and D-Bus activation (`make install`'s service file); mako no longer runs (decisions/005) |
| tmux (~/_dot/tmux/tmux.conf) | `source-file -q "$HOME/.config/w_swaytheme/current/tmux/look.conf"`, after status.conf and drawer.conf |
| Ghostty (~/.config/ghostty/config) | `config-file = ?~/.config/w_swaytheme/current/ghostty/config`, after huewire's |
| fuzzel (and every script that runs it) | its default `~/.config/fuzzel/fuzzel.ini`, a link to `current/fuzzel/fuzzel.ini` |

## Behaviours (one test each, tests/switch.sh)
- **B1** `list` prints each theme folder, sorted, one per line.
- **B2** `set <complete theme>` with no current link: the link points at the theme's absolute
  path; the effects file holds exactly `swaymsg reload`, `qs -p <link>/host ipc call host
  reload`, then the tmux and Ghostty reloads; exit 0.
- **B3** `set` again to another theme: effects are `qs kill -p <link>/bar`, `swaymsg reload`,
  the host's reload, the terminal's, in that order; only `current` is left in the link's folder.
- **B4** `set <unknown>`: exit 3, the message on stderr, link and effects file unchanged.
- **B5** `set <theme missing lock/shell.qml>`: exit 4, `missing lock/shell.qml` on stderr,
  link and effects file unchanged.
- **B6** `current` after B2 prints the name; with no link it exits 3.
- **B7** with a real effect failing (`SWAYTHEME_EFFECTS` unset, `PATH` stubs for `qs`,
  `swaymsg`, `tmux`, `gdbus`, the `swaymsg` one exiting 1): exit 6, the link is flipped, the
  later effects still ran.

- **B8** a second `set` where the `qs kill` stub exits 1 (no bar running): exit 0, nothing
  on stderr.
- **B14** `set` where the host's IPC reload fails (no host runs): `qs -n -d -p <link>/host`
  starts it; exit 0.
- **B9** `panel` with a `qs` stub whose `kill` exits 1 (no panel running): a kill per theme with a
  panel, then `qs -n -d -p <real folder>/panel` with `SWAYTHEME` and `SWAYTHEME_BAR` set; exit 0.
- **B10** `panel` with the `kill` stub exiting 0 (one was running): no start; the bar is told
  `themes shown false`.
- **B11** `panel open` starts one and kills none; `panel close` kills every panel and starts none.
- **B12** `panel` with no link exits 3 (`swaytheme: no current theme`); `panel open` on a theme
  without `panel/shell.qml` exits 4 naming it.
- **B13** `info` is valid JSON: `current` null with no link, the theme's name after `set`; the
  themes in order with their absolute `dir`; `about` holds about.json as written (quotes
  escaped in names), `{}` without one.

## Rules here
- Tests never touch the real session: a temp copy of the repo layout (switch/, tools/check/,
  fixture themes/), a temp `HOME` and `XDG_CONFIG_HOME`, `SWAYSOCK` and `WAYLAND_DISPLAY`
  unset, `XDG_RUNTIME_DIR` a temp folder.

## Done when
- `make check` passes (tests/switch.sh is one of its tests).
