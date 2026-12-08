# The three-dimensional Bryant soliton in Lean

This repository gives a kernel-checked example and uniqueness theorem for the three-dimensional Bryant soliton.
One theorem supplies a fixed certified metric $g_B$ and potential $f_B$ on $\mathbb R^3$, proves that they
belong to `SteadyNoncollapsed3` for a positive $\kappa_B$, and compares every member of that class to them.
[The Lean statement](geometry/model/BryantModelClassification.lean) · [Definition of the class](geometry/src/BryantSymmetry/Defs.lean)

For a complete, connected, nonflat steady gradient Ricci soliton $(M,g,f)$ with spatial $\kappa$-noncollapse,
there are a length scale $a>0$, a diffeomorphism $\Phi:\mathbb R^3\to M$, and a constant $k$ such that

$$
\Phi^*g=a^2g_B,\qquad d_g(\Phi x,\Phi y)=a\,d_{g_B}(x,y),\qquad
f(\Phi x)=f_B(x)+k.
$$

The classical uniqueness theorem is due to Simon Brendle. This formalization connects the geometric
classification to a particular model constructed from a certified radial profile. Its noncollapse constant
is chosen by an existence proof. [Brendle's paper](https://arxiv.org/abs/1202.1264) · [Model membership](geometry/model/BryantModelMembership.lean) · [Geometric classification](geometry/src/BryantSymmetry/Classification.lean)

## Reproduce the theorem

From the root of a clone, with Python 3.13, Git and elan on your path, run

```sh
elan toolchain install leanprover/lean4:v4.33.1
python scripts/build_model_comparison.py --classification
```

The script prepares 1,557 local Lean modules, resolves the pinned dependencies, builds the target, and
checks the final source with `--trust=0`. It prints the axiom lists for the faithful action of $O(3)$,
comparison with the model, model membership, and the combined theorem. The permitted axioms are
`propext`, `Classical.choice`, and `Quot.sound`. Set `--runtime` to an installed Lean 4.33.1 directory
to use that toolchain directly. [Build script](scripts/build_model_comparison.py) · [Dependency lock](geometry/lake-manifest.json) · [Kernel verification record](geometry/provenance/R24_MODEL_CLASSIFICATION_20261205.json)

For a quick check with Python alone, run `python ci/check_classification_sources.py`. It verifies the English proof sources and their correspondence to the December kernel record. The root numerical project uses a separate toolchain,
Lean 4.34.0-rc1. [Workspace configuration](workspace.json) · [Public verification workflow](.github/workflows/check.yml)

## What the numerical evidence covers

| Result | Verified scope |
| --- | --- |
| Three-dimensional classification | Uses a dimension-three dyadic certificate. The full-atlas `RowsSound` module is outside the proof dependencies. |
| Frozen atlas | External p96 arithmetic passed all 272,529 rectangles. Lean proved six real bounds on each of 210 rectangles, including 109 primary and 101 boundary rectangles. Full `RowsSound` is conditional on complete replay. |
| Physical CSV | Lean checked 1,281 selected records. Assembly of all 103,016 records requires parsing and byte-count witnesses for each of 202 blocks. |
| Decaying tensor kernel | Every element is a constant multiple of Ricci under the stated decay hypotheses. Subtracting that multiple gives zero residual and uniform convergence. |

[Numerical verification record](external/FROZEN_ATLAS_CHECKS_20261203.json) · [Atlas and CSV reproduction commands](docs/CONCRETE_ROWS_SOUND_ROADMAP.md) · [Tensor rigidity](geometry/src/BryantSymmetry/KernelRigidityConsequences.lean)

## Code and supplementary material

- [Geometric proofs](geometry/src) and [the certified model](geometry/model).
- [Numerical proofs and generated certificates](BryantVerification), [frozen inputs](external) and [generators](scripts).
- [Reviewer note](docs/R24_CLASSIFICATION_FOR_REVIEW.md) and [illustrated PDF, 14 pages](materials/infographic-2026-12-04/bryant-proven-results-en.pdf).
- [Checks performed on this public edition](materials/publication-checks.json) and [index of supporting material](materials/README.md).

## License

Copyright © 2026 Pavel Deecalov.

The original Lean formalization, verification scripts, documentation and supplementary materials are licensed under the Apache License, Version 2.0. External dependencies retain their respective licenses. [License](LICENSE) · [Copyright notice](NOTICE)
