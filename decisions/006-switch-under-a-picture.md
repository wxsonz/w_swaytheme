# 006 A theme switch happens under a picture of the desktop

Status: accepted
Date: 2026-12-14

## Context
A switch from the panel looked broken (the owner, 2026-12-14): the panel sat still for a second,
the bar went and came back, the new theme's panel popped up over the old one, and the old one
left 1.5 s later. The parts can't change at the same instant: `swaytheme set` stops the bar,
reloads sway (which starts the new bar), reloads the host, and the new panel is a new program.

## Choice
- On Enter the old panel photographs every screen (`grim -t ppm`, about 60 ms, into
  `$XDG_RUNTIME_DIR/swaytheme-shots/`) and shows each picture over its screen: the desktop looks
  still. `swaytheme set` runs under it.
- The old panel starts the new one with `SWAYTHEME_FROM=<its folder>`. The new panel comes up over
  it showing the same pictures, its face unseen; tells the old one to leave (IPC `panel leave`);
  waits until the new bar answers; then takes the pictures away in the new theme's own motion
  (its `panel/Arrive.qml`, specs/arrive.md: the owner, the same day: "they should have transition
  that respect their design rather than just fade dissolve"; a theme without one fades in 350 ms),
  its face coming in with it, and deletes the pictures.
- Just before it starts the new panel, the old one photographs the screens again, so the picture
  the new theme starts from has the old panel's face as it was at that moment.
- No minimum switching time any more: `busyMs` is only the length of the face's motion.
- Without grim, or if a picture fails, the switch shows as it happens; the handoff still runs.

## Why
A picture of the old desktop is the only cover that is the same in both programs, so the handoff
between them can't be seen, and the fade is a real dissolve from the old theme to the new one.
A plain colour cover would blank the screen for a second. Starting the new bar before stopping
the old one would stack two bars and move every window twice.
