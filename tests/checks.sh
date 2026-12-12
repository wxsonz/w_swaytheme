#!/bin/sh
# Tests the checks in tools/check/ (B1-B4) on fixture themes built in a temp dir: each good
# fixture must pass, each bad one must fail with its problem line. Never touches ~/.config
# or the real themes/.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
check=$root/tools/check
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fails=0

ok() { echo "ok $1"; }
failed() { echo "FAIL $1: $2"; fails=$((fails + 1)); }

run() { # run <cmd...>: sets rc and out
	rc=0
	out=$("$@" 2>&1) || rc=$?
}

pass() { # pass <name> <cmd...>: exit 0 and no output
	name=$1; shift
	run "$@"
	if [ "$rc" -eq 0 ] && [ -z "$out" ]; then ok "$name"
	else failed "$name" "exit $rc, output: $out"; fi
}

problem() { # problem <name> <line> <cmd...>: exit 1 and the line (grep -F) in the output
	name=$1; want=$2; shift 2
	run "$@"
	if [ "$rc" -ne 1 ]; then failed "$name" "exit $rc, want 1; output: $out"
	elif printf '%s\n' "$out" | grep -qF -- "$want"; then ok "$name"
	else failed "$name" "no line '$want' in output: $out"; fi
}

indented() { # indented <name> <text> <cmd...>: exit 1 and an indented output line containing <text>
	name=$1; want=$2; shift 2
	run "$@"
	if [ "$rc" -ne 1 ]; then failed "$name" "exit $rc, want 1; output: $out"
	elif printf '%s\n' "$out" | grep '^    ' | grep -qF -- "$want"; then ok "$name"
	else failed "$name" "no indented line '$want' in output: $out"; fi
}

good_theme() { # good_theme <themes-dir>: writes <themes-dir>/theme, which passes every check
	d=$1/theme
	mkdir -p "$d/bar" "$d/lock" "$d/panel" "$d/mako" "$d/fuzzel" "$d/sway"
	printf 'Test theme.\n' > "$d/README.md"
	printf 'import QtQuick\nItem {}\n' > "$d/bar/shell.qml"
	printf 'import QtQuick\nItem {}\n' > "$d/lock/shell.qml"
	printf 'import QtQuick\nItem {}\n' > "$d/panel/shell.qml"
	printf 'font=Sans 10\n' > "$d/mako/config"
	printf '[main]\nfont=Sans:size=10\n' > "$d/fuzzel/fuzzel.ini"
	printf 'default_border none\n' > "$d/sway/look.conf"
	printf '{"name": "Test", "short": "T", "line": "A test.", "type": "Sans", "shape": "square", "motion": "none"}\n' > "$d/about.json"
}

# B1
good_theme "$tmp/b1-good"
pass "B1 good theme has every part" "$check/theme_parts" "$tmp/b1-good"
good_theme "$tmp/b1-bad"
rm "$tmp/b1-bad/theme/lock/shell.qml"
problem "B1 missing lock/shell.qml" "$tmp/b1-bad/theme: missing lock/shell.qml" \
	"$check/theme_parts" "$tmp/b1-bad"
mkdir "$tmp/b1-empty"
pass "B1 themes folder with no subfolders passes" "$check/theme_parts" "$tmp/b1-empty"

# B2
good_theme "$tmp/b2-good"
pass "B2 good QML passes qmllint" "$check/qml_parse" "$tmp/b2-good"
good_theme "$tmp/b2-bad"
printf 'import QtQuick\nItem { width: 3 +\n' > "$tmp/b2-bad/theme/bar/shell.qml"
problem "B2 QML syntax error fails" "$tmp/b2-bad/theme/bar/shell.qml: qmllint failed (exit 255)" \
	"$check/qml_parse" "$tmp/b2-bad"

# B3
good_theme "$tmp/b3-good"
pass "B3 good fuzzel.ini passes fuzzel --check-config" "$check/fuzzel_config" "$tmp/b3-good"
good_theme "$tmp/b3-bad"
printf '[main]\nnonsense-key=3\n' > "$tmp/b3-bad/theme/fuzzel/fuzzel.ini"
problem "B3 bad fuzzel.ini fails" "$tmp/b3-bad/theme/fuzzel/fuzzel.ini: fuzzel --check-config failed" \
	"$check/fuzzel_config" "$tmp/b3-bad"
indented "B3 fuzzel's error is indented" "err: config.c" "$check/fuzzel_config" "$tmp/b3-bad"
good_theme "$tmp/b3-inc"
printf 'include=/nonexistent/huewire.ini\n' >> "$tmp/b3-inc/theme/fuzzel/fuzzel.ini"
pass "B3 include of a missing file is not checked" "$check/fuzzel_config" "$tmp/b3-inc"

# B4a
good_theme "$tmp/b4a-good"
pass "B4a good look.conf passes" "$check/sway_look" "$tmp/b4a-good"
good_theme "$tmp/b4a-bad"
printf 'default_border none\nexec foo\n' > "$tmp/b4a-bad/theme/sway/look.conf"
problem "B4a exec line fails" "$tmp/b4a-bad/theme/sway/look.conf:2: not a look line: exec" \
	"$check/sway_look" "$tmp/b4a-bad"

# B4b
good_theme "$tmp/b4b-bad"
printf 'default_border sideways\n' > "$tmp/b4b-bad/theme/sway/look.conf"
problem "B4b invalid sway line fails" "$tmp/b4b-bad/theme/sway/look.conf: sway -C failed" \
	"$check/sway_look" "$tmp/b4b-bad"
indented "B4b sway's error is indented" "Error on line 1" "$check/sway_look" "$tmp/b4b-bad"

# B5
good_theme "$tmp/b5-good"
pass "B5 good about.json passes" "$check/theme_about" "$tmp/b5-good"
good_theme "$tmp/b5-bad"
printf '{"name": "Test", "short": "", "line": 3}\n' > "$tmp/b5-bad/theme/about.json"
problem "B5 an empty short fails" "$tmp/b5-bad/theme/about.json: short must be a non-empty string" \
	"$check/theme_about" "$tmp/b5-bad"
problem "B5 a missing field fails" "$tmp/b5-bad/theme/about.json: motion must be a non-empty string" \
	"$check/theme_about" "$tmp/b5-bad"
good_theme "$tmp/b5-json"
printf '{"name": "Test",\n' > "$tmp/b5-json/theme/about.json"
problem "B5 broken JSON fails" "$tmp/b5-json/theme/about.json: not JSON" "$check/theme_about" "$tmp/b5-json"

if [ "$fails" -eq 0 ]; then echo "checks tests: all passed"; exit 0; fi
echo "checks tests: $fails failed"
exit 1
