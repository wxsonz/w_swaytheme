#!/bin/sh
# Tests switch/swaytheme (B1-B8 of switch/CONTRACT.md) on fixture themes in a temp copy of the repo.
# Never touches the real HOME, the real themes/ or a running sway, mako or Quickshell.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
base=$(mktemp -d)
trap 'rm -rf "$base"' EXIT
fails=0

ok() { echo "ok $1"; }
failed() { echo "FAIL $1: $2"; fails=$((fails + 1)); }

make_repo() { # make_repo <dir>: swaytheme, theme_parts, and fixture themes alpha, beta, broken
	r=$1
	mkdir -p "$r/switch" "$r/tools/check"
	cp "$root/switch/swaytheme" "$r/switch/"
	cp "$root/tools/check/theme_parts" "$r/tools/check/"
	for t in alpha beta broken; do
		mkdir -p "$r/themes/$t/bar" "$r/themes/$t/lock" "$r/themes/$t/panel" "$r/themes/$t/host" "$r/themes/$t/mako" "$r/themes/$t/tmux" "$r/themes/$t/ghostty" \
			"$r/themes/$t/fuzzel" "$r/themes/$t/sway"
		echo "$t: a fixture theme." > "$r/themes/$t/README.md"
		echo "// $t bar" > "$r/themes/$t/bar/shell.qml"
		echo "// $t lock" > "$r/themes/$t/lock/shell.qml"
		echo "// $t panel" > "$r/themes/$t/panel/shell.qml"
		echo "// $t host" > "$r/themes/$t/host/shell.qml"
		echo "singleton Style 1.0 Style.qml" > "$r/themes/$t/host/qmldir"
		echo "// $t launcher" > "$r/themes/$t/host/Launcher.qml"
		echo "$t mako" > "$r/themes/$t/mako/config"
		echo "$t fuzzel" > "$r/themes/$t/fuzzel/fuzzel.ini"
		echo "# $t look" > "$r/themes/$t/sway/look.conf"
		echo '{}' > "$r/themes/$t/about.json"
		echo "# $t tmux" > "$r/themes/$t/tmux/look.conf"
		echo "# $t ghostty" > "$r/themes/$t/ghostty/config"
	done
	rm "$r/themes/broken/lock/shell.qml"
}

# the terminal's reloads after the host's (tmux re-reads ~/.tmux.conf, Ghostty its config), as logged
term_eff() { printf 'tmux source-file %s/.tmux.conf\ngdbus call --session --dest com.mitchellh.ghostty --object-path /com/mitchellh/ghostty --method org.gtk.Actions.Activate reload-config [] {}' "$D/home"; }

new_test() { # new_test <name>: sets D to a fresh test folder: repo, home, runtime dir, effects file
	D=$base/$1
	mkdir -p "$D/home" "$D/run"
	make_repo "$D/repo"
	: > "$D/effects"
	link=$D/home/.config/w_swaytheme/current
}

sw() { # sw <args...>: runs the copy's swaytheme in $D with the test env; sets rc, out, err
	# EFF_UNSET=1 leaves SWAYTHEME_EFFECTS unset (B7); otherwise it points at $D/effects
	rc=0
	(
		unset SWAYSOCK WAYLAND_DISPLAY I3SOCK TMUX
		# never the live tmux server or session bus, even if a stub is missing
		TMUX_TMPDIR=$D/run DBUS_SESSION_BUS_ADDRESS=unix:path=$D/run/no-bus
		export TMUX_TMPDIR DBUS_SESSION_BUS_ADDRESS
		HOME=$D/home
		XDG_CONFIG_HOME=$D/home/.config
		XDG_RUNTIME_DIR=$D/run
		export HOME XDG_CONFIG_HOME XDG_RUNTIME_DIR
		if [ "${EFF_UNSET:-0}" = 1 ]; then
			unset SWAYTHEME_EFFECTS
		else
			SWAYTHEME_EFFECTS=$D/effects
			export SWAYTHEME_EFFECTS
		fi
		exec "$D/repo/switch/swaytheme" "$@"
	) >"$D/out" 2>"$D/err" || rc=$?
	out=$(cat "$D/out")
	err=$(cat "$D/err")
}

# B1
new_test B1
sw list
n="B1 list prints each theme folder, sorted, one per line"
if [ "$rc" -eq 0 ] && [ "$out" = "$(printf 'alpha\nbeta\nbroken')" ]; then ok "$n"
else failed "$n" "exit $rc, output [$out]"; fi

# B2
new_test B2
sw set alpha
want_link=$(readlink -f "$D/repo/themes/alpha")
got_link=$(readlink "$link" || true)
eff=$(cat "$D/effects")
n="B2 set with no current link points it at the theme and logs swaymsg reload, the host's reload, the terminal's"
if [ "$rc" -eq 0 ] && [ "$got_link" = "$want_link" ] &&
	[ "$eff" = "$(printf 'swaymsg reload\nqs -p %s/host ipc call host reload\n%s' "$link" "$(term_eff)")" ]; then ok "$n"
else failed "$n" "exit $rc, link [$got_link] want [$want_link], effects [$eff]"; fi

# B3
new_test B3
sw set alpha
: > "$D/effects"
sw set beta
got_link=$(readlink "$link" || true)
want_link=$(readlink -f "$D/repo/themes/beta")
eff=$(cat "$D/effects")
folder=$(ls -A "$D/home/.config/w_swaytheme")
want_eff=$(printf 'qs kill -p %s/bar\nswaymsg reload\nqs -p %s/host ipc call host reload\n%s' "$link" "$link" "$(term_eff)")
n="B3 set again logs qs kill, swaymsg reload, the host's reload in order; only current is left"
if [ "$rc" -eq 0 ] && [ "$got_link" = "$want_link" ] && [ "$eff" = "$want_eff" ] &&
	[ "$folder" = current ]; then ok "$n"
else failed "$n" "exit $rc, link [$got_link], effects [$eff], folder [$folder]"; fi

# B3, the kill comes before the flip: the link's folder is read-only, so the flip must fail
# after the kill is logged. If the flip came first the effects file would stay empty.
new_test B3-order
sw set alpha
: > "$D/effects"
n="B3 qs kill is logged before the link flips"
if [ "$(id -u)" -eq 0 ]; then
	echo "skip B3 qs kill before the flip: running as root, a read-only folder cannot stop it"
else
	chmod 555 "$D/home/.config/w_swaytheme"
	sw set beta
	chmod 755 "$D/home/.config/w_swaytheme"
	got_link=$(readlink "$link" || true)
	eff=$(cat "$D/effects")
	want_alpha=$(readlink -f "$D/repo/themes/alpha")
	if [ "$rc" -ne 0 ] && [ "$eff" = "qs kill -p $link/bar" ] && [ "$got_link" = "$want_alpha" ]; then
		ok "$n"
	else
		failed "$n" "exit $rc, effects [$eff], link [$got_link]"
	fi
fi

# B4
new_test B4
sw set alpha
before_link=$(readlink "$link")
before_eff=$(cat "$D/effects")
sw set nope
n="B4 set of an unknown theme exits 3, names it on stderr, changes nothing"
if [ "$rc" -eq 3 ] && [ "$err" = "swaytheme: no theme nope" ] &&
	[ "$(readlink "$link")" = "$before_link" ] && [ "$(cat "$D/effects")" = "$before_eff" ]; then
	ok "$n"
else failed "$n" "exit $rc, stderr [$err]"; fi

# B5
new_test B5
sw set alpha
before_link=$(readlink "$link")
before_eff=$(cat "$D/effects")
sw set broken
n="B5 set of a theme missing lock/shell.qml exits 4, names the part, changes nothing"
if [ "$rc" -eq 4 ] && printf '%s\n' "$err" | grep -qF "missing lock/shell.qml" &&
	[ "$(readlink "$link")" = "$before_link" ] && [ "$(cat "$D/effects")" = "$before_eff" ]; then
	ok "$n"
else failed "$n" "exit $rc, stderr [$err]"; fi

# B6
new_test B6
sw current
r1=$rc
e1=$err
sw set alpha
sw current
r2=$rc
o2=$out
n="B6 current prints the theme name, and exits 3 with no link"
if [ "$r1" -eq 3 ] && [ "$e1" = "swaytheme: no current theme" ] && [ "$r2" -eq 0 ] &&
	[ "$o2" = alpha ]; then ok "$n"
else failed "$n" "no link: exit $r1, stderr [$e1]; after set: exit $r2, output [$o2]"; fi

# B7: real stub commands in PATH, no effects file; swaymsg fails, the later effects must still run
new_test B7
mkdir -p "$D/bin"
printf '#!/bin/sh\necho "qs $*" >> "%s"\n' "$D/stublog" > "$D/bin/qs"
printf '#!/bin/sh\necho "swaymsg $*" >> "%s"\nexit 1\n' "$D/stublog" > "$D/bin/swaymsg"
printf '#!/bin/sh\necho "makoctl $*" >> "%s"\n' "$D/stublog" > "$D/bin/makoctl"
printf '#!/bin/sh\necho "tmux $*" >> "%s"\n' "$D/stublog" > "$D/bin/tmux"
printf '#!/bin/sh\necho "gdbus $1" >> "%s"\n' "$D/stublog" > "$D/bin/gdbus"
chmod +x "$D/bin/qs" "$D/bin/swaymsg" "$D/bin/makoctl" "$D/bin/tmux" "$D/bin/gdbus"
oldpath=$PATH
PATH=$D/bin:$PATH
EFF_UNSET=1
sw set alpha
EFF_UNSET=0
PATH=$oldpath
stublog=$(cat "$D/stublog")
got_link=$(readlink "$link" || true)
want_link=$(readlink -f "$D/repo/themes/alpha")
n="B7 a failing effect exits 6, still links the theme, and the later effects still run"
if [ "$rc" -eq 6 ] && printf '%s\n' "$err" | grep -qF "swaytheme: swaymsg reload failed" &&
	[ "$got_link" = "$want_link" ] &&
	[ "$stublog" = "$(printf 'swaymsg reload\nqs -p %s/host ipc call host reload\ntmux source-file %s/.tmux.conf\ngdbus call' "$link" "$D/home")" ]; then
	ok "$n"
else failed "$n" "exit $rc, stderr [$err], link [$got_link], stubs [$stublog]"; fi

# B8: a second set with every stub working except qs kill (no bar running): exit 0
new_test B8
mkdir -p "$D/bin"
printf '#!/bin/sh\necho "qs $*" >> "%s"\n[ "$1" = kill ] && exit 1\nexit 0\n' "$D/stublog" > "$D/bin/qs"
printf '#!/bin/sh\necho "swaymsg $*" >> "%s"\n' "$D/stublog" > "$D/bin/swaymsg"
printf '#!/bin/sh\necho "makoctl $*" >> "%s"\n' "$D/stublog" > "$D/bin/makoctl"
printf '#!/bin/sh\necho "tmux $*" >> "%s"\n' "$D/stublog" > "$D/bin/tmux"
printf '#!/bin/sh\necho "gdbus $1" >> "%s"\n' "$D/stublog" > "$D/bin/gdbus"
chmod +x "$D/bin/qs" "$D/bin/swaymsg" "$D/bin/makoctl" "$D/bin/tmux" "$D/bin/gdbus"
oldpath=$PATH
PATH=$D/bin:$PATH
EFF_UNSET=1
sw set alpha
sw set beta
EFF_UNSET=0
PATH=$oldpath
n="B8 a failing qs kill (no bar running) is ignored: exit 0"
if [ "$rc" -eq 0 ] && [ -z "$err" ] && grep -qF "qs kill -p" "$D/stublog"; then ok "$n"
else failed "$n" "exit $rc, stderr [$err]"; fi

# B9-B13: the panel (every fixture theme has one). Real stub commands in PATH log
# what they were asked, and `qs kill` exits $KILL_RC (0: a panel was running, 1: none was)
panel_test() { # panel_test <name>: a new test with panels and a logging qs stub
	new_test "$1"
	mkdir -p "$D/bin"
	cat > "$D/bin/qs" <<STUB
#!/bin/sh
echo "qs \$* SWAYTHEME=\${SWAYTHEME:-} SWAYTHEME_BAR=\${SWAYTHEME_BAR:-}" >> "$D/stublog"
case "\$1" in kill) exit \${KILL_RC:-1} ;; esac
exit 0
STUB
	printf '#!/bin/sh\n' > "$D/bin/swaymsg"
	printf '#!/bin/sh\n' > "$D/bin/makoctl"
	chmod +x "$D/bin/qs" "$D/bin/swaymsg" "$D/bin/makoctl"
	: > "$D/stublog"
}
stubbed() { # stubbed <args...>: swaytheme with the stubs and no effects file
	oldpath=$PATH
	PATH=$D/bin:$PATH
	EFF_UNSET=1
	sw "$@"
	EFF_UNSET=0
	PATH=$oldpath
}

# B9
panel_test B9
sw set alpha
: > "$D/stublog"
KILL_RC=1
export KILL_RC
stubbed panel
want_dir=$(readlink -f "$D/repo/themes/alpha")
n="B9 panel with none open starts the current theme's panel from its real folder, told where swaytheme is"
if [ "$rc" -eq 0 ] && grep -qxF "qs -n -d -p $want_dir/panel SWAYTHEME=$D/repo/switch/swaytheme SWAYTHEME_BAR=$link/bar" "$D/stublog" &&
	[ "$(grep -c '^qs kill -p ' "$D/stublog")" -eq 3 ]; then ok "$n"
else failed "$n" "exit $rc, stderr [$err], stubs [$(cat "$D/stublog")]"; fi

# B10
panel_test B10
sw set alpha
: > "$D/stublog"
KILL_RC=0
stubbed panel
n="B10 panel with one open closes it, tells the bar, and starts none"
if [ "$rc" -eq 0 ] && ! grep -q '^qs -n -d' "$D/stublog" &&
	grep -qF "qs -p $link/bar ipc call themes shown false" "$D/stublog"; then ok "$n"
else failed "$n" "exit $rc, stubs [$(cat "$D/stublog")]"; fi

# B11
panel_test B11
sw set alpha
: > "$D/stublog"
KILL_RC=0
stubbed panel open
n="B11 panel open starts the current theme's panel and closes nothing"
if [ "$rc" -eq 0 ] && grep -q '^qs -n -d -p ' "$D/stublog" && ! grep -q '^qs kill' "$D/stublog"; then ok "$n"
else failed "$n" "exit $rc, stubs [$(cat "$D/stublog")]"; fi
KILL_RC=1
stubbed panel close
n="B11 panel close closes every panel and starts none"
if [ "$rc" -eq 0 ] && [ "$(grep -c '^qs kill -p ' "$D/stublog")" -eq 3 ] && [ "$(grep -c '^qs -n -d' "$D/stublog")" -eq 1 ]; then ok "$n"
else failed "$n" "exit $rc, stubs [$(cat "$D/stublog")]"; fi

# B12
panel_test B12
KILL_RC=1
stubbed panel
r1=$rc
e1=$err
sw set beta
rm "$D/repo/themes/beta/panel/shell.qml"
stubbed panel open
n="B12 panel open exits 3 with no current theme, 4 when the theme has no panel"
if [ "$r1" -eq 3 ] && [ "$e1" = "swaytheme: no current theme" ] && [ "$rc" -eq 4 ] &&
	printf '%s\n' "$err" | grep -qF "beta has no panel/shell.qml"; then ok "$n"
else failed "$n" "no link: exit $r1 [$e1]; no panel: exit $rc [$err]"; fi

# B13
new_test B13
printf '{"name": "Alpha \\"A\\"", "short": "A"}\n' > "$D/repo/themes/alpha/about.json"
rm "$D/repo/themes/beta/about.json"
sw info
r1=$rc
o1=$out
sw set alpha
sw info
n="B13 info prints the themes, their folders and about.json, and the current one, as JSON"
if [ "$r1" -eq 0 ] && [ "$rc" -eq 0 ] && printf '%s' "$o1" | python3 -c '
import json, sys
d = json.load(sys.stdin)
assert d["current"] is None
assert [t["name"] for t in d["themes"]] == ["alpha", "beta", "broken"]
assert d["themes"][0]["about"]["name"] == "Alpha \"A\"" and d["themes"][1]["about"] == {}
assert d["themes"][0]["dir"].endswith("/repo/themes/alpha")' &&
	[ "$(printf '%s' "$out" | python3 -c 'import json,sys; print(json.load(sys.stdin)["current"])')" = alpha ]; then ok "$n"
else failed "$n" "exit $r1/$rc, output [$o1] [$out]"; fi

# B14: set with no host running (its IPC reload fails): the host is started from the link
new_test B14
mkdir -p "$D/bin"
printf '#!/bin/sh\necho "qs $*" >> "%s"\n[ "$3" = ipc ] && exit 1\nexit 0\n' "$D/stublog" > "$D/bin/qs"
for c in swaymsg tmux gdbus; do printf '#!/bin/sh\n' > "$D/bin/$c"; chmod +x "$D/bin/$c"; done
chmod +x "$D/bin/qs"
oldpath=$PATH
PATH=$D/bin:$PATH
EFF_UNSET=1
sw set alpha
EFF_UNSET=0
PATH=$oldpath
n="B14 set with no host running starts it from the link: exit 0"
if [ "$rc" -eq 0 ] && grep -qxF "qs -p $link/host ipc call host reload" "$D/stublog" &&
	grep -qxF "qs -n -d -p $link/host" "$D/stublog"; then ok "$n"
else failed "$n" "exit $rc, stderr [$err], stubs [$(cat "$D/stublog")]"; fi

if [ "$fails" -eq 0 ]; then echo "switch tests: all passed"; exit 0; fi
echo "switch tests: $fails failed"
exit 1
