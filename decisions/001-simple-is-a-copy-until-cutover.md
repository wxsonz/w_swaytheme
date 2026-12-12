# 001 `simple` starts as a copy; ~/_dot/sway stays live until the cutover

Status: accepted
Date: 2026-12-12

## Context
I asked to save today's look as a theme, `simple`, before any new theme is built. Today's
look runs from ~/_dot/sway (bar/, lock/, the config's look lines) and ~/.config/{mako,fuzzel}.
Moving those now would change my running session before the switcher exists.

## Choice
`themes/simple/` is a byte-for-byte copy of those files as they were on 2026-12-12 (the
sway look lines are cut out of the config into `sway/look.conf`). Until the switcher's
cutover (phase 2), the live files stay the truth; `tools/drift` shows what changed in
them since the copy, so the copy can be refreshed before the cutover.

## Why
FLOW-8 wants one source of truth, so two copies are allowed only for a known, short time
with a tool that shows the difference. PROOF-3: the copy is also the pin. After the
cutover, `simple` must look the same as today, pixel for pixel.
