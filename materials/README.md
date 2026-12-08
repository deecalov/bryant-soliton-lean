# Supplementary material

| Material | Scope |
| --- | --- |
| [Reviewer note](../docs/R24_CLASSIFICATION_FOR_REVIEW.md) | The combined existence and uniqueness theorem, its hypotheses, the evidence for the numerical atlas, and the neck rigidity statement. |
| [Illustrated atlas, 4 December 2026](infographic-2026-12-04/bryant-proven-results-en.pdf) · [Page overview](infographic-2026-12-04/overview.png) · [Rendering instructions](infographic-2026-12-04/README.md) | Fourteen English A3 pages. The dated edition covers the comparison with the model. The combined theorem was added on 5 December. |
| [November illustrated atlas](infographic-2026-11-16/bryant-proven-results-en.pdf) · [Source index and reproduction](infographic-2026-11-16/README.md) | The status on 16 November, including the distinction between the main tree and the R24 draft. |
| [Reviewer snapshot record, 5 December](review-snapshot-2026-12-05.json) | SHA-256 of the earlier review ZIP, its source closure and the four kernel-checked modules rebuilt from that ZIP. The public tree has its own [source manifest](../SOURCE_MANIFEST.json). |
| [Public-edition checks, 8 December](publication-checks.json) | Kernel checks for the English proof sources, axiom and control results, and reproducible renders of both English PDFs. [Comment-level source correspondence](english-source-map.json) · [Earlier public-edition record](provenance/public-edition-57acd92.json). |
| [Dependency catalog receipt](differential-geometry-catalog/CLASSIFICATION_RECEIPT.json) · [Module table](differential-geometry-catalog/modules.csv) | The 14,197 upstream modules in the audited Poincaré import closure. The English table preserves the module names, source hashes and numerical columns. The dated catalog record identifies the original table. The Bryant theorem has its own [proof dependency record](../geometry/provenance/R24_MODEL_CLASSIFICATION_20261205.json). |
| [Older verification records](historical-records.json) | Paths and original SHA-256 digests of the older records whose machine-specific fields were removed or shortened for this edition. |

The model uses mathlib and DifferentialGeometry as external dependencies fetched at the revisions in the Lake
lock. Their repositories carry their own licenses and attribution notices.
[Dependency lock](../geometry/lake-manifest.json) · [mathlib](https://github.com/leanprover-community/mathlib4/tree/0df444a360eaa60ab8c11dca51a86af692955474) · [DifferentialGeometry](https://github.com/qinz1yang/differential-geometry/tree/7a48598d35109aa99d1cc678e2724c213cdf4ff3)

The public Git history starts with the English edition. Commit identifiers in the dated records refer to the preparation snapshots. To compare the published sources with the recorded kernel run, use `python ci/check_classification_sources.py` from the repository root.
