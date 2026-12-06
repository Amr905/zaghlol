# Mockup generator
Requires Python 3, Node + Playwright (Chromium). Put the fonts in `assets/` (segoeui.ttf, seguisb.ttf, segoeuib.ttf, SegoeIcons.ttf, seguiemj.ttf — or swap @font-face in base.css for IBM Plex Sans Arabic + Material Symbols).
    python3 s_screens.py && node render.js
Output: `out/*.png`.

PLAN-AHEAD (T-402): `FONT_DIR=<node_modules with @fontsource/ibm-plex-sans-arabic and material-symbols> python3 s_plan_ahead.py && PW_CHANNEL=chrome node render.js plan-` (needs `playwright-core`). Fonts are copied into `out/` and are not committed.

CHARTS-PLUS (T-411): `FONT_DIR=<node_modules> python3 s_charts_plus.py && NODE_PATH=<node_modules> PW_CHANNEL=chrome node render.js cplus-`, then copy `out/cplus-*.png` to `../charts-plus/`.
**Requirement (FU-494, renderer part):** `render.js` needs the npm package `playwright-core` (`npm i playwright-core`; it is not a repo dependency) and a Chromium: either the one Playwright downloads or the system Chrome via `PW_CHANNEL=chrome`. `FONT_DIR` must also hold `@fontsource/ibm-plex-sans-arabic` and `material-symbols`. Run `python3 -I` is not needed; run from this folder.
