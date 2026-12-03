# Mockup generator
Requires Python 3, Node + Playwright (Chromium). Put the fonts in `assets/` (segoeui.ttf, seguisb.ttf, segoeuib.ttf, SegoeIcons.ttf, seguiemj.ttf — or swap @font-face in base.css for IBM Plex Sans Arabic + Material Symbols).
    python3 s_screens.py && node render.js
Output: `out/*.png`.

PLAN-AHEAD (T-402): `FONT_DIR=<node_modules with @fontsource/ibm-plex-sans-arabic and material-symbols> python3 s_plan_ahead.py && PW_CHANNEL=chrome node render.js plan-` (needs `playwright-core`). Fonts are copied into `out/` and are not committed.
