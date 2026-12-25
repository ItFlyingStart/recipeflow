"""Turns the PNGs in art/source/ into the WebP files the app ships.

Usage: python art/export.py      (needs Pillow)
Also writes art/preview.png, which shows everything on both page colours.
"""
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ART = Path(__file__).resolve().parent
ASSETS = ART.parent / "assets"
LIMIT = 4 * 1024 * 1024
BACKGROUNDS = [(250, 246, 239), (31, 27, 23)]
# kind: size of the longest side
CUT_OUTS = {"scenes": 640, "categories": 384}
PHOTOS = {"samples": 1200, "steps": 1000}
# Points inside holes that the cut-out step leaves filled, on a 0 to 1 scale.
HOLES = {"snack": [(0.36, 0.45), (0.64, 0.45), (0.5, 0.615)]}


def clear_holes(image, points):
    image = image.convert("RGBA")
    filled = image.convert("RGB")
    for x, y in points:
        ImageDraw.floodfill(filled, (round(x * image.width), round(y * image.height)), (255, 0, 255), thresh=40)
    hole = Image.new("L", image.size)
    hole.putdata([255 if pixel == (255, 0, 255) else 0 for pixel in filled.getdata()])
    # A little wider and softer, so that no light edge remains.
    hole = hole.filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.GaussianBlur(1.5))
    image.putalpha(ImageChops.multiply(image.getchannel("A"), ImageChops.invert(hole)))
    return image


def cut_out(image, size):
    """Trims the picture and centres it on a square."""
    image = image.convert("RGBA")
    # Ignore nearly invisible pixels, so that stray specks do not affect the trim.
    alpha = image.getchannel("A").point(lambda a: 0 if a < 10 else a)
    image.putalpha(alpha)
    image = image.crop(alpha.point(lambda a: 255 if a > 40 else 0).getbbox())
    side = round(max(image.size) * 1.04)
    square = Image.new("RGBA", (side, side))
    square.paste(image, ((side - image.width) // 2, (side - image.height) // 2))
    return square.resize((size, size), Image.Resampling.LANCZOS)


def main():
    pictures, total = [], 0
    for kind, size in (PHOTOS | CUT_OUTS).items():
        folder = "samples" if kind in PHOTOS else kind
        for source in sorted((ART / "source" / kind).glob("*.png")):
            image = Image.open(source)
            if source.stem in HOLES:
                image = clear_holes(image, HOLES[source.stem])
            if kind in CUT_OUTS:
                picture = cut_out(image, size)
            else:
                picture = image.convert("RGB")
                picture.thumbnail((size, size), Image.Resampling.LANCZOS)
            target = ASSETS / folder / f"{source.stem}.webp"
            target.parent.mkdir(parents=True, exist_ok=True)
            picture.save(target, quality=80, method=6)
            total += target.stat().st_size
            pictures.append(picture)
    print(f"{len(pictures)} pictures, {total // 1024} KB")
    if total > LIMIT:
        raise SystemExit("Artwork is over the 4 MB limit")

    cell, columns = 240, 6
    rows = -(-len(pictures) // columns)
    preview = Image.new("RGB", (cell * columns, cell * rows * 2))
    for half, color in enumerate(BACKGROUNDS):
        preview.paste(color, (0, half * rows * cell, preview.width, (half + 1) * rows * cell))
        for i, picture in enumerate(pictures):
            small = picture.convert("RGBA")
            small.thumbnail((cell - 16, cell - 16))
            preview.paste(small, (i % columns * cell + 8, (i // columns + half * rows) * cell + 8), small)
    preview.save(ART / "preview.png")


main()
