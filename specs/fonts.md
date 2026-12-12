# Fonts

Which fonts do the themes need, which are installed here, and where does each come from?

Read on 2026-12-12. Kit = `~/_dot/rice/theme-kit.html`. Line numbers are that file's unless a path is given.

## Where the families are named

- Google Fonts link: kit line 8 (`<link href="https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@500;700&family=DotGothic16&family=M+PLUS+Rounded+1c:wght@500;700;800&family=Share+Tech+Mono&family=Archivo:ital,wdth,wght@0,62..125,400..900;1,62..125,400..900&family=Michroma&family=Hachi+Maru+Pop&family=Zen+Dots&display=swap">`).
- Variables: no `--fd` or `--fm` in the kit. The families sit in `--dot`, `--telop`, `--mono` (line 56, w-98, shared), `--round`, `--zen`, `--dot`, `--mono`, `--tech`, `--hand` (lines 172-173, Neo-Y2K) and `--arch`, `--dot`, `--mono` (line 577, NVH × Sportsbrut).
- Shared, lines 1-51: `.sw` and `.switch` (lines 34, 40, 44, 47) use `"Share Tech Mono"` directly.
- Uses per style, counted from `var(...)` occurrences: w-98 (lines 52-151): `--dot` 10, `--telop` 7, `--mono` 9. Neo-Y2K (152-572): `--round` 52, `--zen` 27, `--mono` 7, `--dot` 14, `--tech` 4, `--hand` 1. NVH (573-1005): `--arch` 32, `--mono` 39, `--dot` 2. Each count is a count of the variable's uses, not of distinct rules.
- Weights and width/italic in use: `--arch` rules set `font-stretch:62%` and `font-weight:900` (lines 583, 605, 612, 629, 639, 642) and `font-stretch:125%` with `font-style:italic` on `.xw` (line 582). Neo-Y2K uses `font:800` on `--round` (lines 186-260) and `font:400` on `--zen` (line 191). w-98 uses `font:700` on `--telop` (lines 63, 65, 75, 97, 111, 121, 124).

## Theme `simple` (today's look)

- `themes/simple/mako/config:21`: `font=JetBrainsMono Nerd Font 11`.
- `themes/simple/fuzzel/fuzzel.ini:4`: `font=JetBrainsMono Nerd Font:size=23`.
- `themes/simple/bar/Theme.qml:22`: `readonly property string font: "JetBrainsMonoNL Nerd Font"` (the clock, comment at line 21).

## Table

| Family | Used by | Installed (path) | Source (Arch package, or google/fonts path) | Licence | Axes needed |
|---|---|---|---|---|---|
| Barlow Condensed | w-98 (`--telop`, kit line 56) | no | google/fonts `ofl/barlowcondensed/`: `BarlowCondensed-Medium.ttf`, `-Bold.ttf`. Not in Arch repos. | OFL | none; static files for weights 500 and 700 (the link asks `wght@500;700`) |
| DotGothic16 | w-98, Neo-Y2K, NVH (`--dot`, line 56, 172, 577) | no | google/fonts `ofl/dotgothic16/DotGothic16-Regular.ttf`. Not in Arch repos. | OFL | none (static, 400) |
| M PLUS Rounded 1c | Neo-Y2K (`--round`, line 172) | no | google/fonts `ofl/mplusrounded1c/`: `MPLUSRounded1c-Medium.ttf`, `-Bold.ttf`, `-ExtraBold.ttf`. Arch has `ttf-mplus-nerd` (a Nerd Fonts patch of M+ 1m, a different family, not a substitute). | OFL | none; static 500, 700, 800 (the link asks `wght@500;700;800`) |
| Share Tech Mono | shared (`.sw`, `.switch`, lines 34-47), all three styles (`--mono`) | no | google/fonts `ofl/sharetechmono/ShareTechMono-Regular.ttf`. Not in Arch repos. | OFL | none (static, 400) |
| Archivo | NVH (`--arch`, 32 uses; `.xw` is italic, lines 582-583) | no | google/fonts `ofl/archivo/Archivo[wdth,wght].ttf` and `Archivo-Italic[wdth,wght].ttf`. Arch has no `archivo` package (a `texlive-fontsextra` entry matched the name; not checked, not a substitute). | OFL | `wdth` 62..125 and `wght` 400..900 (link: `Archivo:ital,wdth,wght@0,62..125,400..900;1,62..125,400..900`; METADATA.pb axes read as wdth 62-125, wght 100-900). The kit uses wght 900 and `font-stretch` 62% and 125%. Italic file needed for `.xw`. |
| Michroma | Neo-Y2K (`--tech`, 4 uses, `.tl` at line 209) | no | google/fonts `ofl/michroma/Michroma-Regular.ttf`. Not in Arch repos. | OFL | none (static, 400) |
| Hachi Maru Pop | Neo-Y2K (`--hand`, 1 use) | no | google/fonts `ofl/hachimarupop/HachiMaruPop-Regular.ttf`. Not in Arch repos. | OFL | none (static, 400) |
| Zen Dots | Neo-Y2K (`--zen`, 27 uses; also in the kit's own notes below line 1005) | no | google/fonts `ofl/zendots/ZenDots-Regular.ttf`. Not in Arch repos. | OFL | none (static, 400) |
| JetBrainsMono Nerd Font | `simple`: mako, fuzzel | yes: `/usr/share/fonts/TTF/JetBrainsMonoNerdFont-*.ttf` (21 faces via fc-list) | Arch `ttf-jetbrains-mono-nerd` 3.5.1-2 (local repo, owns the files per `pacman -Qo`) | OFL (upstream JetBrains Mono; **proposal**, not read from a file) | n/a (system font) |
| JetBrainsMonoNL Nerd Font | `simple`: bar (`Theme.qml:22`) | yes: `/usr/share/fonts/TTF/JetBrainsMonoNLNerdFont-*.ttf` | same package | OFL (**proposal**, as above) | n/a |

## Checks run

- `fc-list : family | grep -i '<family>'` for each of the eight kit families: none installed. For the two `simple` families: installed, paths from `fc-list -f '%{file}\n'`.
- Google Fonts folders and file names: GitHub API `https://api.github.com/repos/google/fonts/contents/ofl/<dir>` (curl -A research-script) for barlowcondensed, dotgothic16, mplusrounded1c, sharetechmono, archivo, michroma, hachimarupop, zendots.
- Licence: each folder's `METADATA.pb` says `license: "OFL"`.
- Download URLs: each answered HTTP 200 on `curl -sI` (the 12 URLs in `tools/fonts`).
- Arch: `pacman -Ss` for each family name finds no official package; `pacman -Qo` for the JetBrains files.
- CJK coverage: DotGothic16 and Hachi Maru Pop downloaded to the scratchpad (not the real home), `fc-query` charset counted. Both list hiragana (about 90) and katakana (about 94) and many CJK ideographs (about 6,700 by my count, not checked glyph by glyph). DotGothic16 also lists halfwidth katakana (about 63); Hachi Maru Pop lists none. Archivo's variable file was checked with `fc-query` (the instances, not the axes; axes from METADATA.pb).

## Notes

- Nothing from the kit's families is installed yet. `tools/fonts` installs the eight kit families (12 files) into `${XDG_DATA_HOME:-$HOME/.local/share}/fonts/w_swaytheme/`.
- M PLUS Rounded 1c and DotGothic16 carry Japanese text in the kit (for example `カレンダー` at line 1370, `入力待ち` at line 1888). Michroma is Latin only, by its design (kit line 1381 says it is for labels).
- The kit's Archivo rules use weight 900 and width 62% and 125%; the link asks for the full ranges, so the variable file is needed, not a static cut.
- `simple` uses JetBrains Mono Nerd Font only; it needs nothing from Google.
- Fontconfig family names for the Google files are the kit's names; `fc-list` should match them after `fc-cache` (not yet checked on the real home, by design).
