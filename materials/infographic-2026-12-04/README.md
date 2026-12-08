# Illustrated atlas of the Bryant soliton

The [English PDF](bryant-proven-results-en.pdf) presents the 4 December 2026 results in fourteen A3 pages. The [overview](overview.png) shows all pages. The [combined theorem](../../geometry/model/BryantModelClassification.lean) was verified the following day. The comparison on page 4 uses the [November edition](../infographic-2026-11-16/bryant-proven-results-en.pdf).

The [source map](sources.json) records the data, source identifiers, file hashes and page numbers. Its active paths resolve relative to the three listed repository directories. The historical hash table identifies the original December inputs. The inventory on page 8 is available in the [dependency catalog](../differential-geometry-catalog).

## Pages

| 01–07 | 08–14 |
| --- | --- |
| [01 · The Bryant soliton: from symmetry to classification](sheets/01.png) | [08 · Two theorems in one Lean environment](sheets/08.png) |
| [02 · How the Bryant model is constructed](sheets/02.png) | [09 · What one rectangle proves](sheets/09.png) |
| [03 · Which solitons satisfy the hypotheses?](sheets/03.png) | [10 · How many rectangles were verified?](sheets/10.png) |
| [04 · The proof of rotational symmetry](sheets/04.png) | [11 · From CSV bytes to Lean data](sheets/11.png) |
| [05 · What the O(3) action does](sheets/05.png) | [12 · What the kernel checked](sheets/12.png) |
| [06 · One Bryant soliton for the entire class](sheets/06.png) | [13 · Two complete checks remain](sheets/13.png) |
| [07 · Why the deviation vanishes](sheets/07.png) | [14 · Where to check the results](sheets/14.png) |

## Reproduce the PDF and previews

From the repository root, install the typesetting package and run the renderer.

```sh
python -m pip install -r materials/infographic-2026-12-04/requirements.txt
python materials/infographic-2026-12-04/render.py
```

The [renderer](render.py) checks the hashes of both numerical inputs before plotting the 532 intervals of the dimension-three profile. It writes `.lake/infographic/bryant-proven-results-en.pdf`. Use `--output` to choose another destination. The typefaces are Arial, Arial Bold, Georgia, Georgia Italic, Consolas and Segoe UI Symbol. Set `BRYANT_FONTS` to the font directory when they are installed outside the Windows fonts directory.

The [preview renderer](render_previews.py) uses the PDF bookmarks for the English page titles and produces all fourteen page images and their overview.

```sh
python -m pip install PyMuPDF==2.2.0 Pillow==13.0.0
python materials/infographic-2026-12-04/render_previews.py
```

By default, the previews are written to `.lake/infographic/previews` using the PDF shipped in this directory. Use `--pdf` to supply a rebuilt PDF and `--output` to select the preview directory.
