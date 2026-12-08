# The November Bryant soliton atlas

The [English atlas](bryant-proven-results-en.pdf) presents all fourteen A3 pages of the 16 November 2026 snapshot. The November main tree and separate R24 draft were at different stages. The dated statements on open problems describe their status on 16 November. The [December atlas](../infographic-2026-12-04/bryant-proven-results-en.pdf) and the [combined theorem](../../geometry/model/BryantModelClassification.lean) record the subsequent results.

The [source index](sources.json) gives historical paths and hashes for the 24 groups S01–S24. The [rendering check](FINAL_QA.json) identifies the English PDF and the original November PDF independently.

## Reproduce the PDF

From the repository root, install the illustration dependencies and run the renderer.

```sh
python -m pip install -r materials/infographic-2026-12-04/requirements.txt
python materials/infographic-2026-11-16/render.py
```

The default destination is `.lake/infographic/november/bryant-proven-results-en.pdf`. Pass `--output` to select another file. The renderer uses Arial, Arial Bold and Segoe UI Symbol from the Windows fonts directory or the directory specified by `BRYANT_FONTS`. [Renderer](render.py)
