"""Packs a generated 4x4 achievement sheet into a clean 1024 x 1024 game atlas.

    python tools/pack_achievement_icons.py <source.png> <page>

Each motif keeps its largest opaque region plus nearby parts; faint alpha
speckles (generator noise) are dropped. Motifs are scaled to at most 224 px and
centered in 256 px cells. The source copy goes to assets/ui/achievements/reference/.
"""
import shutil
import sys
from pathlib import Path

from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
CELL, MOTIF, GRID = 256, 224, 4


def clean(cell: Image.Image) -> Image.Image:
    alpha = cell.getchannel("A")
    # Drop faint generator noise, then keep pixels near solid paint only.
    alpha = alpha.point(lambda value: 0 if value < 48 else value)
    solid = alpha.point(lambda value: 255 if value > 160 else 0).filter(ImageFilter.MaxFilter(9))
    alpha = Image.composite(alpha, Image.new("L", cell.size, 0), solid)
    cell = cell.copy()
    cell.putalpha(alpha)
    return cell


def pack(source: Path, page: int) -> Path:
    sheet = Image.open(source).convert("RGBA")
    width, height = sheet.size
    atlas = Image.new("RGBA", (CELL * GRID, CELL * GRID), (0, 0, 0, 0))
    for index in range(GRID * GRID):
        column, row = index % GRID, index // GRID
        box = (round(column * width / GRID), round(row * height / GRID), round((column + 1) * width / GRID), round((row + 1) * height / GRID))
        motif = clean(sheet.crop(box))
        bounds = motif.getchannel("A").getbbox()
        if bounds is None:
            raise SystemExit(f"empty cell {index}")
        motif = motif.crop(bounds)
        scale = min(MOTIF / motif.width, MOTIF / motif.height)
        motif = motif.resize((max(1, round(motif.width * scale)), max(1, round(motif.height * scale))), Image.LANCZOS)
        atlas.alpha_composite(motif, (column * CELL + (CELL - motif.width) // 2, row * CELL + (CELL - motif.height) // 2))
    target = ROOT / "assets" / "ui" / "achievements" / f"achievement_icons_{page}.png"
    reference = target.parent / "reference" / f"achievement_icons_{page}_source.png"
    reference.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, reference)
    atlas.save(target)
    return target


if __name__ == "__main__":
    print(pack(Path(sys.argv[1]), int(sys.argv[2])))
