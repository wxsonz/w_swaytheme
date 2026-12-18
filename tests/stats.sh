#!/bin/sh
# Tests shared/stats-read (shared/CONTRACT.md "stats-read"): its line is JSON with every field as a
# number (-1 where the machine has none) and `fans` as a list, and the fixture has the same fields.
# Reads this machine's /sys and /proc only; writes nothing.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
python3 - "$root/shared/stats-read" "$root/tests/fixtures/stats.json" <<'PY'
import json, subprocess, sys
want = "ac draw pkg temp busy total khz cap memTotal memAvail gpu gpuTemp ssd full design cycles dgpu dgpuTemp".split()
fails = 0
def check(name, line):
	global fails
	try:
		j = json.loads(line)
		bad = [k for k in want if not isinstance(j.get(k), int)]
		fans = j.get("fans")
		if not isinstance(fans, list) or any(not isinstance(f.get("l"), str) or not isinstance(f.get("v"), int) for f in fans):
			bad.append("fans")
	except ValueError as e:
		bad = [str(e)]
	if bad:
		print("FAIL", name + ":", ", ".join(bad)); fails += 1
	else:
		print("ok", name)
out = subprocess.run([sys.argv[1]], capture_output=True, text=True, timeout=10).stdout
check("stats-read prints one line of JSON with every field", out)
if out.count("\n") != 1:
	print("FAIL stats-read without an argument prints once:", out.count("\n"), "lines"); fails += 1
check("the shots' fixture has every field", open(sys.argv[2]).read())
print("stats tests: all passed" if not fails else "stats tests: FAILED")
sys.exit(1 if fails else 0)
PY
