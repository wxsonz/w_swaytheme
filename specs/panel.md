# The theme panel: build spec
What every theme's panel shows and does, and simple's look (simple is not in the kit).
decisions/004; the shell is shared/PanelShell.qml (shared/CONTRACT.md "PanelShell", "The theme's
panel/Panel.qml"); the worked example is themes/nvh/panel/Panel.qml.

## Every panel
- **Files** (shared/CONTRACT.md, "How a theme uses it"): `panel/shell.qml`, `panel/Panel.qml`, the
  links `panel/shared` (`../../../shared`) and `panel/Style.qml` (`../bar/Style.qml`; simple: a file).
  `tools/check/theme_links` checks the links.
- **Shows**: every theme in `session.themes` order, numbered from 1; the worn one marked; the pick
  marked; the pick's `desk` picture (shared/Picture.qml) and its `line`; the key hints; the phase
  (`session.phase`): `busy` as a motion lasting `session.busyMs`, `done`, `same`, `fail` with
  `session.message`. A missing picture (`Picture.ok` false) shows a stand-in, never an empty hole.
- **Mouse**: hover on a theme: `session.select(name)`; click: `select` then `session.go()`.
- **Keys** are the shell's; a face takes none.
- **Cost**: still while idle: no Timer or animation runs unless the face is opening, a pick is
  moving or a switch is running (themes/CONTRACT.md, AGENTS.md).
- **Checked by**: `make check`; `tools/shots themes/<t>` prints "panel ok" (the next theme by
  name must have a panel too) and writes out/<t>/panel.png, panel-pick.png, panel-busy.png,
  panel-switched.png; compare them with the kit's pictures, out/kitref/<style>-*.png.

## simple (proposal: from simple's own popups, themes/simple/bar/Menu.qml, Calendar.qml)
- `panel/Style.qml`: its own file, `StyleBase {}`: StyleBase's defaults are simple's values
  (shared/CONTRACT.md, "Style tokens").
- **Box**: like Menu.qml's `box`: fill `Style.panel`, 1px border of `Style.text` at 18%, no radius;
  360 wide; `rightGap` 4. Type: `Style.font`, `Style.weight`, `Style.size` everywhere.
- **Title row**: 24px, "themes" in italic `Style.dim`, padding 0 12 (Menu.qml's title).
- **Rows**: 26px each (Menu.qml), padding 0 12: "✓ " before the worn theme's `title`, two spaces
  before the others; the pick: `Style.hover` fill and a 2px `Style.accent` bar at its left edge.
- Under the rows, a separator (Menu.qml: 1px of `Style.text` at 15%, the width less 16, centred,
  9px tall), then the pick's `desk` picture, 336 wide at 16:9, x 12; then its `line` in
  `Style.dim`, wrapped, padding 6 12.
- **Last row**: 24px, italic `Style.dim`: "enter switch · esc close"; while busy "switching to
  <title>…", done "now <title>", same "already in use", fail `session.message` in `Style.red`.
- **Motion**: none (simple has none). `columns`: 1.
- The themes button in simple's bar comes with the cutover: until then simple's bar stays a copy
  of ~/_dot/sway/bar (decisions/001).
