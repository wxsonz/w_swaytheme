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

.PHONY: check shots
