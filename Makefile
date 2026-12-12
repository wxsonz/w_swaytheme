# make check: the tests of the checks (tests/), then every check in tools/check/ against
# themes/. Runs them all, then fails if any failed.
CHECKS := $(sort $(wildcard tools/check/*))
TESTS := $(sort $(wildcard tests/*.sh))

check:
	@fail=0; \
	for t in $(TESTS); do echo "== $$t"; sh $$t || fail=1; done; \
	for c in $(CHECKS); do echo "== $$c"; $$c themes || fail=1; done; \
	if [ $$fail = 0 ]; then echo "check: all passed"; else echo "check: FAILED"; exit 1; fi

# make shots: photographs THEME (default simple) in a private headless sway into out/<theme>/.
THEME ?= simple

shots:
	tools/shots themes/$(THEME)

# make previews: every theme's preview/desk.png and lock.png for the theme panel (decisions/004),
# shot in huewire's colours of the moment (read only).
previews:
	@for t in themes/*/; do SHOTS_COLOURS=live SHOTS_PREVIEW=1 tools/shots "$$t" || exit 1; done

# make install: puts swaytheme on PATH (a link, so it still finds this repo), the launcher's
# "Themes" entry (it opens the theme panel), and the D-Bus file that makes the session host the
# notification server (decisions/005). Writes PREFIX (~/.local), nothing in ~/.config.
PREFIX ?= $(HOME)/.local
CONFIG ?= $(or $(XDG_CONFIG_HOME),$(HOME)/.config)

install:
	mkdir -p $(PREFIX)/bin $(PREFIX)/share/applications $(PREFIX)/share/dbus-1/services
	ln -sfn $(CURDIR)/switch/swaytheme $(PREFIX)/bin/swaytheme
	sed 's|@BIN@|$(PREFIX)/bin|' share/swaytheme.desktop.in > $(PREFIX)/share/applications/swaytheme.desktop
	sed 's|@CONFIG@|$(CONFIG)|' share/org.freedesktop.Notifications.service.in \
		> $(PREFIX)/share/dbus-1/services/org.freedesktop.Notifications.service

uninstall:
	rm -f $(PREFIX)/bin/swaytheme $(PREFIX)/share/applications/swaytheme.desktop \
		$(PREFIX)/share/dbus-1/services/org.freedesktop.Notifications.service

.PHONY: check shots previews install uninstall
