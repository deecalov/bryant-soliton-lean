# Existence and uniqueness up to scale of the three-dimensional Bryant soliton in Lean

Simon Brendle proved that every complete, nonflat, κ-noncollapsed three-dimensional steady gradient Ricci soliton is isometric to the Bryant soliton up to scaling. This formalization constructs a particular representative of the class, proves that it is noncollapsed and exhibits a homothety from it to every member of the class. [Brendle, Theorem 1.1](https://arxiv.org/pdf/1202.1264)

## The theorem

Let $g_B$ and $f_B$ be the metric and potential of the normalized model on $\mathbb R^3$ obtained from the dimension-three certificate. In Cartesian coordinates the certified coefficients $A,B$ determine the matrix of $g_B$, and $f_B(x)=F_p(\sum_i x_i^2)$. [Construction of the model](../BryantVerification/BryantSolitonComplete.lean) · [Metric and potential](../geometry/model/BryantModelMembership.lean)

1. There is a fixed $\kappa_B>0$ for which $(\mathbb R^3,g_B,f_B)$ satisfies `SteadyNoncollapsed3`. Lean names this constant `certifiedBryantKappa3`. The proof chooses it using noncollapsing for a positive radial representation. The existence proof supplies $\kappa_B$ without evaluating a numerical lower bound. [Noncollapsing](../geometry/src/BryantKappa/Flow.lean) · [Membership of the model](../geometry/model/BryantModelMembership.lean)
2. Let $M$ be a smooth Hausdorff σ-compact three-manifold, and suppose $(M,g,f)$ satisfies `SteadyNoncollapsed3` for some $\kappa$. There are a length scale $a>0$, a diffeomorphism $\Phi:\mathbb R^3\to M$, and $k\in\mathbb R$ such that all three identities hold simultaneously

   $$
   \Phi^*g=a^2g_B,\qquad
   d_g(\Phi x,\Phi y)=a\,d_{g_B}(x,y),\qquad
   f(\Phi x)=f_B(x)+k.
   $$

The defining conditions are connectedness, completeness of the distance induced by $g$, nonflatness, the steady gradient soliton equation and spatial noncollapsing. The last condition requires $\operatorname{Vol}_g B_g(x,r)\ge\kappa r^3$ for every ball of radius $r>0$ on which $r^4|\mathrm{Rm}|_g^2\le1$. The constant $\kappa$ for the soliton being compared may differ from $\kappa_B$. [Definition of the class](../geometry/src/BryantSymmetry/Defs.lean) · [Definition of noncollapsing](../geometry/src/BryantKappa/Static.lean)

The two conclusions form the theorem `BryantVerification.Symmetry.certifiedBryantModel3_existence_and_uniqueness`. For the first conclusion, the model carries its own complete metric. For the second, geometric classification gives a global radial chart on $M$. Composing that chart with the dilation $x\mapsto ax$ gives $\Phi$. Both the metric and the potential are compared in this chart. [Combined theorem](../geometry/model/BryantModelClassification.lean) · [Geometric classification](../geometry/src/BryantSymmetry/Classification.lean) · [Comparison of radial coefficients](../geometry/model/BryantModelComparison.lean)

## Numerical data and the tensor on the neck

**Numerical atlas.** The external p96 integer computation passed all 272,529 rectangles, comprising 103,016 primary and 169,513 boundary rectangles. Every result stayed within the prescribed bounds. The Lean kernel proved six real bounds on each of 210 rectangles, comprising 109 primary and 101 boundary rectangles. The theorem `rowsSound_of_complete_replay` requires a successful full replay. The model comparison uses a separate dimension-three dyadic certificate, as its proof dependencies show. [p96 results](../external/fixed_centered_audit_p96.json) · [Kernel checks](../external/FROZEN_ATLAS_CHECKS_20261203.json) · [Conditional theorem](../BryantVerification/MPFIFrozenRowsSound.lean) · [Comparison dependencies](../geometry/provenance/R24_CLASSIFICATION_20261203.json)

**CSV text.** For 1,281 selected model records, the kernel checked field parsing, agreement with the numerical data, and reconstruction of the original line. The generator checked all 103,016 records against the decompressed CSV. For the entire corpus the kernel verified assembly from 202 blocks, conditional on proofs of parsing and byte count for each block. Verifying all those premises in the kernel remains a separate task. [Selected records](../BryantVerification/Generated/SelectedPhysicalSourceFamily.lean) · [Assembly of the full corpus](../BryantVerification/MPFISourceCorrespondence.lean) · [Verified ranges and commands](CONCRETE_ROWS_SOUND_ROADMAP.md)

**Tensor on the neck.** Set $F=-f$ and choose $p$ so that $u=F-F(p)+1\ge1$. Suppose $A$ belongs to the kernel of the operator on symmetric 2-tensors and decays at order $u^{-1/32}$. Then $A=c\,\mathrm{Ric}_g$ for a single constant $c$ on the whole manifold. Its deviation from a multiple of Ricci therefore vanishes on every level. The earlier normalization required deviation 1, so that normalized family is empty. For any sequence $H_n$ in this kernel, one can choose $c_n$ so that $H_n-c_n\mathrm{Ric}_g$ vanishes identically for every $n$. Its norm converges uniformly to zero, including in moving neck coordinates. [Sign of the potential](../geometry/src/BryantSymmetry/Conventions.lean) · [Kernel rigidity](../geometry/src/BryantSymmetry/NeckBoundBefore.lean) · [Uniform convergence of the residual](../geometry/src/BryantSymmetry/KernelRigidityConsequences.lean)

## Reproduction

Run these commands from the root of a clone. The source check uses Python 3. The full build also needs Git and Lean 4.33.1 through elan. Lake uses the revisions in the geometry lockfile. A separate record documents verification of the unpacked 5 December reviewer archive. [Lean version](../geometry/lean-toolchain) · [Dependency revisions](../geometry/lake-manifest.json) · [Reviewer archive verification](../materials/review-snapshot-2026-12-05.json)

```sh
python ci/check_classification_sources.py
elan toolchain install leanprover/lean4:v4.33.1
python scripts/build_model_comparison.py --classification
```

The `--classification` command builds the final module, checks its source with `--trust=0` and prints the axioms for the faithful O(3) action, model comparison, model membership and the combined theorem. The permitted axioms are `propext`, `Classical.choice` and `Quot.sound`. Use `--runtime` to specify an existing Lean 4.33.1 installation. Full atlas arithmetic and parsing of the entire CSV have their own commands. [Build script](../scripts/build_model_comparison.py) · [Combined theorem verification](../geometry/provenance/R24_MODEL_CLASSIFICATION_20261205.json) · [Atlas and CSV commands](CONCRETE_ROWS_SOUND_ROADMAP.md)
