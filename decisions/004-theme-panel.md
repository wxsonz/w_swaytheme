# 004 A theme panel, opened from the bars and the launcher

Status: accepted
Date: 2026-12-12

## Context
The owner wants to switch themes easily: from a tray icon, and from the launcher, as wallscii
opens its settings (~/_dot/ascii_bg_nature, its decisions/012). They asked for the panel's UX
and UI to be designed to match each theme, and chose (2026-12-12):
- the icon is a button in these bars' tray area, not a StatusNotifierItem;
- the panel is about themes only (not huewire's colours, not the wallpaper);
- its look is designed in the theme kit first, then built from it;
- the cutover (phase 2) comes after the panel works headless, with the owner's OK then.

## Choice
- The panel is its own small Quickshell program per theme, `themes/<t>/panel/`, built like the
  lock (links to `shared/` and to the theme's `bar/Style.qml`), so it always opens in the
  current theme's look. It runs only while open: no memory or ticks while shut.
- `swaytheme panel` opens it (`qs -p <current>/panel`), or closes it if it is open. The bar's
  button and the launcher's entry both run that.
- Picking a theme runs `swaytheme set <name>`; the desktop changes and the panel opens again in
  the new theme's look, with the new theme marked current, so the owner can keep flipping.
- Every bar gets the button, simple's too (after the cutover simple is no longer a copy of
  ~/_dot/sway: decisions/001 ends there).

## Why
A button in the bar costs nothing idle and is drawn by each theme; a tray program would run all
day for one menu (wallscii's own reason for keeping its QML window a separate program). A panel
per theme, like the lock, needs no way to load another theme's Style at run time.
