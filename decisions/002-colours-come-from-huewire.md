# 002 Colours come from huewire, never from a theme

Status: accepted
Date: 2026-12-12

## Context
huewire (~/_dot/huewire) already recolours sway, mako, fuzzel, tmux, Ghostty and more from
one terminal theme, live. The theme kit was designed on top of huewire's palette too
(`--kbg --kfg --k0..k15`), and its three styles work in each palette it was tried with.

## Choice
A theme decides shape, type, layout and motion. Its colours are huewire's, read at run
time from the files huewire writes. A theme may derive shades from them (mixes, lighter,
darker) and may add fixed paper and ink neutrals. Nothing in w_swaytheme writes a colour
file.

## Why
FLOW-1: one writer per piece of data; huewire is the writer of colours. Then a theme and
a palette are two independent choices: any theme in any huewire palette.

## Open
Today's bar reads 4 colours (bg, text, accent, accent text) from huewire's sway file. The
new themes need all 16 (NVH's red is `k1`). How they get them is decided in phase 1
(PLAN.md).
