"""Render the fourteen December atlas pages and their English contact sheet."""
import argparse
import os
from pathlib import Path

import pymupdf
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent


def render(pdf: Path, destination: Path) -> None:
    pages = destination / "sheets"
    pages.mkdir(parents=True, exist_ok=True)
    with pymupdf.open(pdf) as doc:
        titles = {page: title for level, title, page in doc.get_toc() if level == 1}
        if len(doc) != 14 or set(titles) != set(range(1, 15)):
            raise ValueError("The PDF must contain the fourteen numbered atlas pages and bookmarks.")
        thumb_width, gap = 480, 24
        thumb_height = round(thumb_width * doc[0].rect.height / doc[0].rect.width)
        cell = thumb_height + 46
        overview = Image.new("RGB", (thumb_width * 2 + 3 * gap, cell * 7 + gap), "#F6F4ED")
        draw = ImageDraw.Draw(overview)
        fonts = Path(os.environ.get("BRYANT_FONTS", "C:/Windows/Fonts"))
        font = ImageFont.truetype(str(fonts / "arial.ttf"), 15)
        for i, page in enumerate(doc):
            pix = page.get_pixmap(matrix=pymupdf.Matrix(1.6, 1.6), alpha=False)
            sheet = Image.frombytes("RGB", (pix.width, pix.height), pix.samples)
            sheet.save(pages / f"{i+1:02}.png", optimize=True)
            x, y = gap + (i % 2) * (thumb_width + gap), gap + (i // 2) * cell
            overview.paste(sheet.resize((thumb_width, thumb_height), Image.Resampling.LANCZOS), (x, y))
            draw.rectangle((x, y, x + thumb_width - 1, y + thumb_height - 1), outline="#C6D1CA")
            draw.text((x, y + thumb_height + 6), f"{i+1:02}   {titles[i+1]}", font=font, fill="#142F39")
        overview.save(destination / "overview.png", optimize=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pdf", type=Path, default=HERE / "bryant-proven-results-en.pdf")
    parser.add_argument("--output", type=Path, default=HERE.parents[1] / ".lake/infographic/previews")
    args = parser.parse_args()
    render(args.pdf, args.output)
