# Quickshell notifications

Can a Quickshell notification server replace mako for themes that need their own notification look, and what does switching between the two need?

Sources: qmltypes at `/usr/lib/qt6/qml/Quickshell/Services/Notifications/quickshell-service-notifications.qmltypes` (Quickshell 0.3.2, `pacman -Q quickshell`). Docs: https://quickshell.org/docs/v0.2.0/types/Quickshell.Services.Notifications/NotificationServer/ (also `Notification/` and `NotificationAction/` on the same path; read in full). The installed 0.3.2 pages at `https://quickshell.org/docs/v0.3.2/types/Quickshell.Services.Notifications/` exist and name the same members, checked by name only.

## The API

Read from the qmltypes (names, types, read-only flags, signals, methods).

**NotificationServer** (`Quickshell.Services.Notifications`, creatable, a `PostReloadHook`)
- Properties (all bool unless noted, all default false except where marked): `keepOnReload` (default true per docs), `persistenceSupported`, `bodySupported` (default true), `bodyMarkupSupported`, `bodyHyperlinksSupported`, `bodyImagesSupported`, `actionsSupported`, `actionIconsSupported`, `imageSupported`, `inlineReplySupported`; `extraHints` (string list); `trackedNotifications` (ObjectModel of Notification, read-only).
- Signal `notification(Notification)`: fired for each incoming notification. A notification is discarded unless the handler sets `tracked = true`.
- The `*Supported` properties are what the server advertises to clients. They are hints, not filters: a client may still send markup, hyperlinks or images.

**Notification** (not creatable, from the server)
- Read-only: `id` (uint), `appName`, `appIcon`, `desktopEntry`, `summary`, `body`, `image`, `urgency` (NotificationUrgency), `expireTimeout` (double, seconds), `actions` (list of NotificationAction), `hasActionIcons`, `resident`, `transient`, `hasInlineReply`, `inlineReplyPlaceholder`, `hints` (QVariantMap), `lastGeneration` (bool).
- Writable: `tracked` (bool; setting false = `dismiss()`).
- Methods: `dismiss()` (closes with a user dismissal hint), `expire()` (closes as timed out), `sendInlineReply(replyText)`.
- Signal `closed(reason)`; plus one change signal per property above.

**NotificationAction**
- Read-only: `identifier` (with `hasActionIcons`, the icon name), `text` (localized label).
- Method: `invoke()`. If the notification is not `resident`, it is dismissed after invoke.

**Enums**
- NotificationUrgency (singleton): `Low`, `Normal`, `Critical`.
- NotificationCloseReason (singleton): `Expired`, `Dismissed`, `CloseRequested`.

## What mako does today

Config: `themes/simple/mako/config` (copy of `~/_dot/sway`'s mako config; `~/_dot/sway/config` line 85 runs `exec mako`). Other mako uses in `~/_dot/sway`:
- `bin/sway-notify-jump`: runs `makoctl list -j`, `makoctl invoke -n ID default`, `makoctl dismiss -n ID`. Its header says the click comes from mako's `on-button-left`.
- `bin/sway-shot`, `bin/sway-rec`, `bin/sway-clip`: send `notify-send` messages (sway-shot uses `--action=default=Annotate --wait`).
- `grep -rn 'notify-send\|makoctl\|mako' ~/_dot/sway/config ~/_dot/sway/bin` is the full list; nothing in `~/_dot/sway/bar` or `lock` uses notifications.

Features in use:
- `output=eDP-2`: always show on the laptop screen.
- `anchor=top-center`, `outer-margin=16`, `margin=8`, `width=380`, `height=160`, `padding=14,16`, `border-size=2`, `border-radius=10`.
- `max-visible=4`.
- `sort=-time`: newest first.
- `group-by=app-name,summary`, and `[grouped]` format `%a · %g` (group count).
- `default-timeout=5000`, `ignore-timeout=0`; `[urgency=critical] default-timeout=0`: critical never times out.
- `on-button-left=exec ... sway-notify-jump "$id"`: a click jumps to the source window, then invokes the `default` action.
- `icons=1`, `max-icon-size=48`, `icon-location=left`, `icon-border-radius=8`, `icon-path=/usr/share/icons/breeze-dark`.
- `markup=1`, `format=<span size="small" alpha="60%">%a</span>\n<b>%s</b>\n%b`.
- `font=JetBrainsMono Nerd Font 11`.
- `include=/home/wxz/.config/mako/huewire`: colours from huewire (decisions/002).
- `[app-name=tag-grid]`: a centred card, `anchor=center`, `width=220`, `height=320`, `padding=22,24`, `border-radius=22`, `icons=0`, `text-alignment=center`, `format` with `letter_spacing="3000"`. The sender is not in `~/_dot/sway` or `~/_dot` (grep for `tag-grid` found nothing), so it is not checked here.

| mako feature | how in Quickshell | gap |
|---|---|---|
| Popup placement (`anchor`, `margin`, `outer-margin`, `output=eDP-2`) | a `PanelWindow` per popup, anchors, margins, screen chosen in QML (PanelWindow is listed in the docs; not read in detail) | none known; proposal: one window for the stack, not one per popup |
| Size, padding, border, radius, font | QML `Rectangle`/`Text` (theme's own look) | none; this is the point of the switch |
| `max-visible=4` | slice the model in QML | write it |
| `sort=-time` | `trackedNotifications` is an ObjectModel; sort in QML | write it |
| `group-by=app-name,summary`, group count | no grouping in the API; group in QML by `appName` + `summary` | write it |
| `default-timeout`, `ignore-timeout` | `expireTimeout` gives seconds; nothing expires by itself. Proposal: a `Timer` per popup calls `expire()` | write it (timer per popup; idle must cost nothing) |
| critical never times out | `urgency === NotificationUrgency.Critical` → no timer | write it |
| click-to-jump, default action | a click handler calls the notification's `actions` entry `identifier === "default"`.`invoke()`; the jump itself is a `Process` running the sway commands (`sway-notify-jump` logic) | the jump is a process, as today |
| dismiss after click | `dismiss()` | none |
| icons (`icon-path`, size, radius) | `appIcon` / `image` are strings; drawing an icon name is the docs' `IconImage` (Quickshell.Widgets, listed; not read) | check the icon-theme lookup (proposal) |
| `markup=1` | `Text` renders markup by default (docs, `bodyMarkupSupported`) | none; set `textFormat` to PlainText if a theme wants none |
| per-app rule (`[app-name=tag-grid]`) | branch on `appName` in QML | none |
| colours from huewire | QML reads the huewire palette, not the server | none in the API; see PLAN question 4 |
| `format` string (`%a %s %b %g`) | QML template | none |
| `[grouped]` format | QML template | none |
| actions, buttons | `actions` list, `invoke()` | none |
| inline reply | `hasInlineReply`, `sendInlineReply()`; mako's config has none | none, a new feature |
| `closed` reason | `closed(reason)` | none |
| history / `makoctl list` | `trackedNotifications` while the server lives | not kept after the server stops (proposal) |

## Who owns the bus name

Only one process can own `org.freedesktop.Notifications` on the session bus.

Now (read-only, `busctl --user status org.freedesktop.Notifications 2>&1 | head -5`): `PID=3525`, `COMMAND mako` (`ps -p 3525`: `mako`). So mako owns the name now.

Facts from the installed files:
- `/usr/share/dbus-1/services/fr.emersion.mako.service` activates mako on demand (`Exec=/usr/bin/mako`, `SystemdService=mako.service`). If mako is stopped and a program sends a notification, D-Bus starts mako again. A theme switch must stop that, not only mako.
- `/usr/share/dbus-1/services/org.kde.plasma.Notifications.service` also exists. Not checked in detail (KDE only).
- Quickshell's `keepOnReload` (docs, default true): on a Quickshell reload, notifications from the last generation are re-emitted with `lastGeneration = true`. A reload is therefore not a loss of popups; a server stop is.

Proposal: a switch between a mako theme and a Quickshell-notifications theme needs:
1. Mako to release the name. `makoctl exit` (mako's own stop) or `systemctl --user stop mako.service`, and the D-Bus activation file must not start it again during the switch. Proposal: the switcher stops the unit and then runs `makoctl exit` only if the unit stop leaves it running. Not tested here.
2. The Quickshell `NotificationServer` to start after that, living in the bar's `qs` process (PLAN question 3: no new process). It takes the name when it starts. Not read: what Quickshell does if the name is already owned at start (probably an error in the log, not a retry). Proposal: the switcher checks `busctl` before starting `qs`.
3. Going back: stop `qs`'s server (or the whole bar for a theme with no notifications) and start mako.

What happens to notifications during a switch (proposal, not tested):
- Popups on screen when mako stops: they disappear. mako keeps no history across a stop.
- A notification sent between the two steps: with mako stopped and the activation file present, D-Bus starts mako again, and the notification shows in mako (wrong theme). Avoid this by starting the Quickshell server first where the bar process can take the name in the same step, or accept the gap (small).
- A notification sent while `qs` is reloading: re-emitted with `lastGeneration`; the theme can drop or keep it.
- Notifications already tracked by mako are not moved. Nothing carries them over.

## Proof

Private bus only (`dbus-run-session`), temp folder deleted afterwards. Ran once; it worked on the first try.

```
  INFO: Launching config: "<tmp>/shell.qml"
  INFO: Configuration Loaded
 DEBUG qml: got hello
```

Also printed: `WARN: Quickshell was built against Qt 6.12.0 but the system has updated to Qt 6.12.1 without rebuilding the package.` (a packaging note; the server worked).

Shown: the server got `hello` from `notify-send -a test hello world` on the private bus. The real mako was not touched.

## Open

- Quickshell 0.3.2 is installed; the full text read is the 0.2.0 docs. Only member names were checked on 0.3.2.
- The `tag-grid` sender was not found.
- The switch steps, the start-while-owned behaviour and the gap behaviour are proposals; none was run.
- Icon lookup, PanelWindow screen selection and the `IconImage` API were not read.
- The notification timer and jump process cost while idle: the timer exists only while a popup shows (proposal, to keep idle free).
