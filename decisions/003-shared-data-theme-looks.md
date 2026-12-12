# 003 New themes share shared/; each holds only its look

Status: accepted
Date: 2026-12-12

## Context
Phase-1 question 1 (PLAN.md): copying simple's ~1,700-line bar into three more themes would
mean fixing every bug four times. specs/bar-split.md found 36% pure data and 34% mixed.
The owner set the goal "finish all the theme" and accepted the plan's recommendations.

## Choice
`shared/` holds the data (Sway, Recorder, Programs, Battery, Volume, Hue), the behaviour
(Desk: the desktop, the fold and its turn-around, the focus chip, the menus' items; LockShell:
PAM and the session lock) and the popups (Menu, Calendar, AudioPanel), which draw with the
theme's `Style` tokens. A theme links `shared/` into its bar and lock folders and holds only
Style.qml, Bar.qml, the lock's Face.qml and its config files (shared/CONTRACT.md).
Popups are styled through tokens, not redrawn per theme: a theme's own popup design (NVH's
lineup menu, fixtures calendar) is later work. `simple` stays the byte copy of decisions/001;
its Sway, Recorder and Programs are copied in shared/ until phase 3 rebuilds simple on shared/
with the shots as proof.

## Why
CODE-7: four copies were certain. FLOW-4: what differs between themes is values, so popups take
tokens (rows, not branches). Quickshell 0.3.2 loads a linked folder as a module (`qs.shared`),
and its files reach the theme's root through `import qs` (tried 2026-12-12).
Colours: `Hue` reads huewire's scheme.json (phase-1 question 4: no huewire change), with the
kit's colour maths; its oklch clipping matches Chromium's (the kit's NVH red is #ff002a in both).
