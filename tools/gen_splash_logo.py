#!/usr/bin/env python3
"""Generate native splash logo PNGs from docs/02-design/brand/zaghlol-mascot-coin.png.
Usage: python3 tools/gen_splash_logo.py   (needs pillow)
Android 12: 288dp canvas, bird inside the central 192dp circle (diagonal 176dp).
Android <12: 160dp bird in drawable-nodpi. iOS: ~160pt bird at 1x/2x/3x."""
import math, pathlib
from PIL import Image
root = pathlib.Path(__file__).resolve().parent.parent
src = Image.open(root / "docs/02-design/brand/zaghlol-mascot-coin.png").convert("RGBA")
src = src.crop(src.getbbox())
res = root / "app/android/app/src/main/res"
ios = root / "app/ios/Runner/Assets.xcassets/LaunchImage.imageset"

def save(img, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    img.quantize(colors=64, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE).save(path, optimize=True)
    print(path.relative_to(root), img.size, path.stat().st_size)

def resized(w, h):
    return src.resize((max(1, round(w)), max(1, round(h))), Image.LANCZOS)

# Android 12 icon: bounding-box diagonal 176dp fits in the 192dp circle
ar = src.width / src.height
h_dp = 176 / math.sqrt(1 + ar * ar); w_dp = h_dp * ar
for d, s in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
    canvas = Image.new("RGBA", (round(288 * s),) * 2, (0, 0, 0, 0))
    b = resized(w_dp * s, h_dp * s)
    canvas.paste(b, ((canvas.width - b.width) // 2, (canvas.height - b.height) // 2), b)
    save(canvas, res / f"drawable-{d}/splash_logo.png")

# Legacy: bird height 160dp at 3x in nodpi, shown at 160dp by launch_background
b = resized(160 * 3 * ar, 160 * 3)
save(b, res / "drawable-nodpi/splash_logo_legacy.png")

for suffix, s in (("", 1), ("@2x", 2), ("@3x", 3)):
    save(resized(160 * s * ar, 160 * s), ios / f"LaunchImage{suffix}.png")
