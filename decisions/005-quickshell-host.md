# 005 One Quickshell host per session: notifications (and later the launcher)

## Context
mako draws every theme's notifications the same way, and the kit's notification designs
(NVH's killfeed and wall, w-98's toast and tape, Neo-Y2K's mail bubble and alert pill) need
their own drawing and motion. PLAN question 3 proposed a notification server in each theme's
bar process; but the bar restarts on every theme switch, which would drop the notifications
on screen and leave a gap in which D-Bus starts mako again (its activation file).

Tested on a private D-Bus (2026-12-12): a long-lived `qs` with a `NotificationServer`
(`keepOnReload: true`) keeps the bus name across `Quickshell.reload(true)` (same PID), reads
the new theme's files through the `current` link after the reload, and re-sends the
notifications still on screen (`lastGeneration: true`).

## Decision
The owner's choices, 2026-12-12:
- **One host for the session**: `themes/<t>/host/`, a Quickshell program started once
  (`exec qs -n -d -p ~/.config/w_swaytheme/current/host` in sway's config, and by D-Bus
  activation through a user service file that names it, so mako is never activated). A theme
  switch doesn't restart it: `swaytheme set` asks it to reload (IPC `host reload`): it resolves
  the link again and loads the new theme's faces from that theme's real folder, keeping its
  notifications. (First built as `Quickshell.reload(true)` through the link; on the laptop that
  failed after a switch: every theme's Feed.qml had one path, and Qt's type cache mixed them.)
- **mako retires for every theme.** simple gets a QML face copying today's mako config
  (top-centre, 380 wide, newest first, four at most, grouped, click to jump).
- The behaviour is shared (`shared/HostShell.qml`): the server, which notifications show,
  grouping, timeouts, the alert for critical ones, click to jump (`shared/notify-jump`, the
  window half of `~/_dot/sway/bin/sway-notify-jump`). A theme's `host/` only draws:
  `Feed.qml` (the notifications) and `Alert.qml` (a critical one).
- **The launcher** joins the same host later (Alt+Space opens it over IPC, at once). Only the
  app launcher moves; the tray-menu and clipboard pickers stay on fuzzel.

## Consequences
- `swaytheme set` no longer reloads mako; it reloads the host. `~/_dot/sway/config` drops
  `exec mako` and starts the host. Each theme's `mako/config` is no longer read.
- A notification sent while the host reloads is kept (re-sent after the reload).
- If the host dies, the next notification starts it again through D-Bus activation.
