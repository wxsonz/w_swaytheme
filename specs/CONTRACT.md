# CONTRACT: specs/

## Job
Holds the hand-over notes for building themes: what to build, in numbers, and where each
number was read.

## Owns
- `specs/*.md`. Each file has one writer, the task that made it; everyone else reads.

## Publishes
- `nvh.md`, `w98.md`, `y2k.md`: one per kit style. A section per theme part (the parts of
  themes/CONTRACT.md, then the later ones in PLAN.md's table), each with the kit's values:
  sizes in px, type (family, width axis, weight, style, size, tracking), colour roles (the
  kit's names: `--kbg --kfg --kmut --k0..--k15`, or its derived shades), borders, spacing,
  states, motion (ms, easing, held poses). Then what fuzzel and mako can and can't express.
- `fonts.md`, `bar-split.md`, `huewire-palette.md`, `qs-notifications.md`: one question
  each, asked on the file's first line under its title.
- `panel.md`: the theme panel (decisions/004): what every theme's panel shows and does, and
  simple's look (simple has no kit section, so its values are proposals from its own popups).

## Rules here
- Every fact cites where it was read: a path, and a CSS selector, QML name or line number.
  Anything not read from a file is marked **proposal**.
- Values and short quotes only, never whole blocks of the kit's code.
- A value the source doesn't give is written "not in the kit", never guessed.
- Where the kit disagrees with itself, its written rules win over its demo script (e.g. the
  killfeed keeps four rows, as NVH's text says, not the demo's three), and the spec says so.
