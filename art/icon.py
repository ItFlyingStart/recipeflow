"""Writes the app icon: an open cookbook whose spine turns into steam.

Usage: python art/icon.py
Writes art/icon.svg, the Android vector files and, with VectorCraft, the PNGs
for Android 7 and art/icon_512.png.
"""
import os
import subprocess
from pathlib import Path

ART = Path(__file__).resolve().parent
RES = ART.parent / "android" / "app" / "src" / "main" / "res"
VECTORCRAFT = Path(os.environ["ProgramFiles"]) / "ArtCraft" / "VectorCraft" / "vectorcraft-cli.exe"
BACKGROUND = "#B4541F"
CREAM, SAGE, DARK = "#FBF5EA", "#DCE5D5", "#6B2D0F"

# On Android's 108 x 108 grid, inside the 66 wide circle that is always shown.
COVER = "M27,60 V80 C38,78 49,79 54,84 C59,79 70,78 81,80 V60 Z"
LEFT = "M52.8,62 C48,57 39,55.5 30,57 V75.5 C39,74 48,75 52.8,79 Z"
RIGHT = "M55.2,62 C60,57 69,55.5 78,57 V75.5 C69,74 60,75 55.2,79 Z"
STEAM = "M54,56 C54,50 47,48 47,42.5 C47,37 59,36.5 59,30.5 C59,28 57.5,26.3 56,25"
SIDES = "M41,50 C41,46.5 37.5,45 37.5,41.5 C37.5,38.5 42,37.5 42,34 M68,50 C68,46.5 64.5,45 64.5,41.5 C64.5,38.5 69,37.5 69,34"

FILLS = [(COVER, DARK), (LEFT, CREAM), (RIGHT, CREAM)]
# Keeps the corners of the book inside a round icon.
SCALE = 0.86
LINES = [(STEAM, CREAM, 4.2), (SIDES, SAGE, 3)]


def svg(clip):
    shape = '<rect width="108" height="108" fill="{0}"/>' if clip is None else clip
    body = [shape.format(BACKGROUND)]
    body += [f'<path d="{d}" fill="{c}"/>' for d, c in FILLS]
    body += [f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round"/>' for d, c, w in LINES]
    # Android never shows the outer edge of the grid.
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="18 18 72 72" width="512" height="512">\n'
            + body[0] + f'\n<g transform="translate(54 54) scale({SCALE}) translate(-54 -54)">\n'
            + "\n".join(body[1:]) + "\n</g>\n</svg>\n")


def vector(fills, lines):
    parts = [f'    <path android:fillColor="{c}" android:pathData="{d}" />' for d, c in fills]
    parts += [f'    <path android:strokeColor="{c}" android:strokeWidth="{w}" android:strokeLineCap="round"\n'
              f'        android:pathData="{d}" />' for d, c, w in lines]
    return ('<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
            '    android:width="108dp" android:height="108dp"\n'
            '    android:viewportWidth="108" android:viewportHeight="108">\n'
            f'  <group android:pivotX="54" android:pivotY="54" android:scaleX="{SCALE}" android:scaleY="{SCALE}">\n'
            + "\n".join(parts) + "\n  </group>\n</vector>\n")


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8", newline="\n")


def main():
    write(ART / "icon.svg", svg(None))
    write(RES / "drawable" / "ic_launcher_foreground.xml", vector(FILLS, LINES))
    white = "#FFFFFFFF"
    write(RES / "drawable" / "ic_launcher_monochrome.xml",
          vector([(LEFT, white), (RIGHT, white)], [(STEAM, white, 4.2), (SIDES, white, 3)]))
    write(RES / "values" / "ic_launcher.xml",
          f'<resources>\n    <color name="ic_launcher_background">{BACKGROUND}</color>\n</resources>\n')
    write(RES / "mipmap-anydpi-v26" / "ic_launcher.xml",
          '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
          '    <background android:drawable="@color/ic_launcher_background" />\n'
          '    <foreground android:drawable="@drawable/ic_launcher_foreground" />\n'
          '    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />\n'
          '</adaptive-icon>\n')
    round_icon = ART / "icon_round.svg"
    write(round_icon, svg('<rect x="21" y="21" width="66" height="66" rx="15" fill="{0}"/>'))
    jobs = [(ART / "icon.svg", ART / "icon_512.png", 512)]
    for density, size in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        jobs.append((round_icon, RES / f"mipmap-{density}" / "ic_launcher.png", size))
    for source, target, size in jobs:
        subprocess.run([VECTORCRAFT, "run", "--in", source, "--export", target, "--width", str(size)],
                       check=True, stdout=subprocess.DEVNULL)
    round_icon.unlink()


if __name__ == "__main__":
    main()
