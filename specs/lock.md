# Spec: the lock, without the seams and without a count

Asked by the owner on 2026-12-14: "make the lock screen more seamless while making the design
dont show the password counts. we can use better transition than what we have now". Before this
the lock's face cut in over the desktop at once, left by a short move of its own onto a black
frame, and every face drew one mark per typed character.

## The veil (shared/LockShell, done)
- bin/sway-lock (~/_dot/sway, not ours) shoots every output to `$SWAY_LOCK_RUN/<output>.ppm` just
  before it starts the lock. LockShell lays that picture over the face on each screen and takes it
  away with the theme's own scene change: `veil: Component { Arrive {} }` in `lock/shell.qml`,
  `lock/Arrive.qml` a link to `../panel/Arrive.qml` (specs/arrive.md: the motion a theme switch
  ends with). So the lock starts as the desktop, untouched, and the desktop leaves.
- `veilT` runs 0 to 1 once the session says it is locked, over the veil's `coverMs` (else `ms`).
  At 1 the veil is unloaded: nothing of the desktop stays in the locked session's scene.
- The right password: `leaving` is set, `veilT` runs back to 0 (the desktop's picture returns,
  the same motion backwards), then the lock lets go onto the real desktop. A timer of the same
  length lets the lock go, whatever the motion does. The face's own exit (`unlocking`,
  `unlockDelayMs`) plays only when there is no picture or no veil.
- NVH's slab reads "SESSION / LOCK" going in and "KIT IN PLAY / OPEN" coming out (`note`, `word`).
- simple keeps its ice (its own shell, already over the picture).
- `SWAY_LOCK_HOLD=<0..1>` holds the veil there; `tools/shots` writes lock-veil-25/50/75.png.

## No count (done)
`session.length` is gone; a face gets `session.typed` (something is typed) and `session.taps` (+1
at each key that changed the buffer), and shows only those:

| Theme | Was | Is |
|---|---|---|
| w-98 | 24 cells, one filled per character | the same 24 cells, scrambled while something is typed: about a third lit, a different third after each key (a hash of the cell and `taps`) |
| NVH | `password ▸ ●●●●` | `password ▸` and a bar: empty outline, full when typed, a short eased kick at each key |
| Neo-Y2K | one dot per character | three dots when typed, the pink one moving on at each key |
| simple | the ice's breath grew with the first few characters | the breath is on or off |

## Done when
- `make check` passes; `tools/shots themes/<t>` says `lock ok` and its lock-veil-25/50/75.png
  show the theme's motion with the lock's face behind it.
- Not checked by any test: typing and the unlock (the headless session has no password to type).
