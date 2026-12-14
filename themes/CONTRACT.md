# CONTRACT: themes/

## Job
Holds one folder per theme: every file that decides how the desktop looks.

## Owns
- `themes/<name>/`: one theme. Its files are written only by work on that theme.

## Publishes: what a theme folder holds
Every theme has every part below, at these paths (the switcher, phase 2, links them in).

| Part | Path in the theme | Today it runs from | Read by |
|---|---|---|---|
| about | `README.md` | - | people: what it is, its source, its colours' roles |
| bar | `bar/shell.qml` + its QML (on shared/Bars: `Bar.qml`, `Style.qml`, `Sound.qml`) | ~/_dot/sway/bar (`qs -n -d -p`) | Quickshell |
| lock | `lock/shell.qml` (+ its shaders) | ~/_dot/sway/lock, run by `sway-lock` | Quickshell |
| notifications | `host/shell.qml` + `Feed.qml`, `Alert.qml` | mako (retired) | the session host, Quickshell (decisions/005) |
| (retired) | `mako/config` | ~/.config/mako/config | nothing since decisions/005; kept for going back to mako |
| launcher | `fuzzel/fuzzel.ini` | ~/.config/fuzzel/fuzzel.ini | fuzzel |
| window look | `sway/look.conf` | lines of ~/_dot/sway/config | sway (`include`) |
| card | `about.json` | - | the theme panel, through `swaytheme info` |
| theme panel | `panel/shell.qml` + its QML | - | Quickshell, through `swaytheme panel` (decisions/004) |
| terminal: tmux | `tmux/look.conf` | ~/_dot/tmux/status.conf's defaults | tmux, sourced last by ~/_dot/tmux/tmux.conf |
| terminal: Ghostty | `ghostty/config` | ~/.config/ghostty/config | Ghostty, its last `config-file` |

- `sway/look.conf` holds only look lines: borders, gaps, title bars, fonts, cursor. Never
  keys, outputs, inputs, workspaces or `exec`. It is valid sway config on its own.
- `about.json` is one JSON object of strings: `name` (shown name), `short` (a word or two, for
  cells), `line` (one sentence), `type`, `shape`, `motion` (a few words each: the theme's type,
  shapes and motion, as the panels show them).
- `preview/desk.png` (a close look, 640x360 of real pixels: the bar's left end, a window's corner, the
  notification) and `preview/lock.png` (1280 wide) are the panel's pictures of the theme,
  made by `make previews` (tools/shots in huewire's colours of the moment). Not a required part:
  without them a panel shows a stand-in.
- `tmux/look.conf` sets only what ~/_dot/tmux/status.conf offers a theme: the `@st_*` pieces
  (labels, status line parts, `@st_border_on/off`, `@st_drawer_*`), `status-format[0]` (with
  its own `fill`), `pane-border-lines`. Never a global style option huewire writes
  (`status-style`, `pane-*-border-style`, ...): huewire rewrites those on every palette change.
  Colours only as `#{@gc_*}` formats, or the fixed paper/ink neutrals. simple's is empty.
- `ghostty/config` sets the terminal's type, cursor and padding (`font-family = ""` first, to
  clear the main config's list), never a colour. simple's is empty.
- A theme's `README.md` opens with one sentence: what the theme is. Then where its design
  comes from (a section of the theme kit, or "today's look"), and a table of its files.

## Uses
- huewire's colour files, read at run time: ~/.config/sway/huewire.conf,
  ~/.config/mako/huewire, ~/.config/fuzzel/huewire.ini (decisions/002).

## Behaviours (one check each)
- **B1** When a theme folder lacks a part above, then `make check` fails with
  `themes/<name>: missing <path>`.
- **B2** When a QML file in a theme doesn't parse (`qmllint` exits non-zero), then
  `make check` fails naming the file. Warnings pass: Quickshell's singletons have no qmldir.
- **B3** When a theme's `fuzzel/fuzzel.ini` fails `fuzzel --check-config` (with its
  `include=` lines left out: they name huewire's file in ~/.config), then `make check`
  fails naming the file.
- **B4** When a theme's `sway/look.conf` fails `sway -C` (run on a copy of it: through an
  `include`, sway -C exits 0 even on a bad line),
  or holds a `bindsym`, `exec`, `output`, `input` or `workspace` line, then `make check`
  fails naming the theme and line.
- **B5** When a theme's `about.json` isn't one JSON object with `name`, `short`, `line`,
  `type`, `shape` and `motion` as non-empty strings, then `make check` fails naming the file
  and each field (`tools/check/theme_about`).
- **B6** When a theme's `tmux/look.conf` doesn't parse (`tmux source-file -n`, on a private
  server), then `make check` fails naming the file, with tmux's error indented.
- **B7** When a theme's `ghostty/config` fails `ghostty +validate-config`, or sets a colour,
  then `make check` fails naming the file (and the line, for a colour).

## Rules here
- No colours of its own: a theme takes huewire's, and may add only shades derived from
  them and fixed paper/ink neutrals (as the theme kit does).
- Paths in a theme name their own folder through `Quickshell.shellDir` (QML) or are
  relative; never `/home/wxz/_dot/...`. `simple` is exempt until phase 2: it is a copy.

## Done when
- `make check` passes.
