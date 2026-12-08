# Formalization report for Bryant with mathlib 4.34

Here, the records from the previous stages of numerical formalization are preserved. [December theorem and scope of its verification](docs/R24_CLASSIFICATION_FOR_REVIEW.md)

Date of actual verification: 5 September 2026 year.

## Environment

```text
Lean:    4.34.0-rc1, x86_64-w64-windows-gnu
Lake:    5.0.0-src+3447a66
Mathlib: v4.34.0-rc1
Commit:  de5ce8a9a66a4aa68a9bdbb35b63a06d34d9ca11
```

The mathlib dependency is local, at `require mathlib from "../mathlib4"`. The offline bundle already contains the packages and `.olean`, so repeating this check requires neither `lake update` nor `cache get`.

## Run results

```text
lake build:                              PASS (full verification run on Windows 2026-09-05, exit 0, 4718 s)
final BryantVerification integration:   PASS (gate 2026-09-05 19:54 with -NegativeControls; receipt external/GATE_RECEIPT_20260905_stage6.json)
post-filter selector full gate:          PASS (202/202 fresh + aggregate/public/Facts trust=0)
fixed boundary-domain gate:              PASS (202/202, 103016 rows, 169513 cases)
physical tube payload gate:              PASS (82/82, 1281 canonical row links)
production shared-SSA shard:             PASS (rows 1-4 and 8-9, direct trust=0)
positive atlas trajectory implication:   PASS for xiLower>0 (explicit analytic/atlas/tube premises)
exact dyadic scalar chain (n=3,4,5,6):   PASS (tip + 1277 cells + 1273 jumps)
public reduced-scalar capstone:           PASS (tip derivative, h'=p, I=1, tail, uniqueness, bounds)
second-order equation in capstone:       PASS (p differentiable at every xi>0 with familyResidual = 0)
coordinate curvature and covariance:     PASS (Koszul-characterised connection, commutator curvature, soliton_pullback)
Cartesian reconstruction D1-D8:          PASS (exists_bryantCartesianSoliton for n=3,4,5,6, positive definite)
metric completeness:                     PASS (cartPathInf_complete over Mathlib riemannianEDist)
distance separation and finiteness:      PASS (eq_of_cartPathInf_eq_zero, cartPathInf_ne_top, cartPathInf_package)
verified soliton object:                 PASS (BryantSolitonData: profile + reconstruction + non-flatness + complete distance; flat data rejected in kernel; BryantSpace complete EMetricSpace)
profile uniqueness on the whole ray:     PASS (NormalizedBryantProfile.unique_on_Ici: certified cells on [0,400], phase-space uniqueness in positive boxes past 200)
Ricci non-vanishing:                     PASS (BryantSolitonData.curved: Ric_aa = -2 F1 sqrt(A) sqrt(h) != 0 at the axis point with xi = 1)
kernel axiom audit (`--trust=0`):        PASS (exact allowlist over 341 registered claims; external/AXIOM_AUDIT.json)
Corrected MPFI CSV.GZ exact audit:       PASS
MPFI rows:                               103016
MPFI SHA-256:                            38b568dd8ceeb007883aa24d3a4b9a8f909c85679c8e92c4139d0ff5c62a5f41
Exact root partition (33963 roots):      PASS
128/256/384-bit reproducibility:         PASS (byte-identical leaf CSV)
Python scripts py_compile:               PASS
Main.lean interpreted smoke-test:        PASS
Lean source placeholder scan:            PASS (0 findings)
```

A separate run of the official `leanchecker` traversed much of the transitive graph. On Windows it stopped with a I/O- read error on the mathlib file `EulerSineProd.olean.private`, although the file existed, was readable and could be hashed. The status of this additional run is `INCONCLUSIVE`. It supplies no `FAIL` verdict on the theorems.

## Additions to the algebraic argument

### Calculus and finite partitions of unity

`AnalyticAtlas.lean` proves

- `ContDiff ℝ n smoothstep` and `ContDiff ℝ n smoothstepD1` at every order;
- Factorization `smoothstepD1 x = 30 x² (1-x)²` and non-negativity;
- Global monotony of the smoothstep.
- `0 ≤ smoothstep x ≤ 1` on `[0,1]`;
- Continuity of the final sum `Σᵢ wᵢ(x)valueᵢ(x)`;
- The exact product-formula for its derivative.
- The preservation of pointwise interval bounds as non-negative POU-sums.

The last theorems are abstract in nature. They apply to the frozen B-spline atlas after proving that it is non-negative, that the sum of one is equal to one, and that the specific coefficients are compatible with each other. These specific premises come from outside the theorem.

### Newton–Kantorovich estimates and the Hessian

`NewtonKantorovich.lean` uses the Mathlib Banach fixed-point theorem and checks the following:

- The contracting map has only one fixed point.
- If the fixed points of the Newton map are equivalent to zero values of the residuals, then there exists only one exact zero point.
- a posteriori bound `dist x x* ≤ dist x (N x)/(1-K)`;
- A uniform bound for the second derivative over an interval gives a rigorous Taylor remainder bound.

For a specific Bryant operator, it’s still necessary to validate the self-mapping, contraction, fixed-point/residual bridge, and interval Hessian/Jacobian bounds.

### Ordinary differential equations

`ODEBridge.lean` connects to the public Mathlib API.

- `ContDiffAt ℝ 1 v x₀` provides a local, precise integral curve.
- Lipschitz control ensures that the solution is unique, provided that the initial values are the same.

`BryantODE.lean` then defines a specific acceleration that is obtained from the solution `familyResidual = 0`, relative to `hξξ`. It also defines an autonomous phase-space field `(ξ',h',hξ')=(1,hξ,hξξ)`. Lean checks:

- Exact substitution is the reverse process of returning to the original residual values.
- `C¹` of the field under `ξ ≠ 0` and `h ≠ 0`;
- The local existence of the exact trajectory through each of these points.
- The local uniqueness of any two trajectories with the same initial state.

The singular tip `ξ=0` is closed off by the following modules, through regularization and convergent Taylor series. The subsequent first-exit and direct-limit modules continue this process along the exact physical trajectory, throughout the entire positive range.

### Algebraic regularization at the tip and compatibility of Taylor coefficients

The new `TipRegularization.lean` introduces regular coordinates.

```text
h     = 1 + ξu
hξ    = u + ξv
hξξ   = 2v + ξw.
```

Lean’s precise circular calculation shows that the original `familyResidual` is equal to `ξ²` multiplied by

```text
2ξ(1+ξu)w + (n+2)v + 2ξuv - (n-1)u² - ξ²v².
```

The last expression is a globally `C∞`-polynomial. When `ξ=0` is taken, it becomes `(n+2)v-(n-1)u²`. Therefore, for the Taylor jet `h=1+aξ+bξ²+…`, Lean proves its equivalence and uniqueness.

```text
(n+2)b = (n-1)a²,
b = (n-1)a²/(n+2)     (n ≠ -2).
```

For the normalized slope, precise values for `b=1/90`, `1/18`, `81/700`, and `8/45` have been obtained in units of `n=3,4,5,6`. For `n=3`, the values are also in `hξξ(0)=1/45`. It has been verified that the apparent remainder after substituting the compatible quadratic Taylor jet is not less than `ξ³`.

### A convergent Taylor series and an exact solution through the tip

The new `TipAnalytic.lean` closes the following analytical step. After scaling `u(ξ)=a q(aξ)`, Lean recursively assigns all the coefficients `q(z)=Σ cₖzᵏ`, and it proves a universal evaluation for `3≤n≤6`.

```text
|cₖ| ≤ 2·32ᵏ / ((k+1)(k+2)).
```

From here, the kernel produces a convergence radius of at least `1/32`. The absolute convergence of the series for `q`, `q'`, `q''` is also ensured. Additionally, the regularity of the two partial derivatives is also guaranteed. For non-linear ODEs, four Cauchy products `q²`, `qq'`, `qq''`, `(q')²` have been individually verified. The coefficient of total residual is reduced to the original recursion, and it equals zero for each order.

As a result, explicit functions are constructed.

```text
u(ξ) = a q(aξ),
h(ξ) = 1 + ξu(ξ),
```

and Lean proves

- `AnalyticAt ℝ h 0`;
- `h(0)=1`, `hξ(0)=a`,
  `hξξ(0)=2(n-1)a²/(n+2)`;
- Equality `h` holds for the complete Taylor series at `|aξ|<1/32`.
- The exact formulas for the first and second derivatives.
- The starting point `familyResidual=0` on this interval, including `ξ=0`.

In this way, the local existence of the convergent Taylor series and the exact solution through the singular point now lies within Lean.

### Uniqueness of the germ at the tip and the continuation criterion

`TipUniqueness.lean`, `GlobalContinuation.lean`, `EndpointContinuation.lean`, and `BryantFirstIntegral.lean` close the next layer. For the difference between two regular tip solutions, Lean derives a singular linear equation and applies the formalized maximum principle over a small right interval. From the continuity of the coefficients, `r>0` is automatically chosen, where damping dominates. The result is as follows:

- Any two classical right-hand `C²` solutions with the same `u(0)` value coincide at some `[0,r]`.
- Clearly, the Taylor solution is constructed solely within this complete classical local class, without any assumption of analytical properties of the competitor. The result is formulated both for `u` and directly for `h=1+ξu`.
- The Bryant field has a uniform Lipschitz constant for every compact positive phase box.
- The compactness automatically constructs a common positive box for any two existing positive classical trajectories within the finite interval.
- Any two such global continuations, with one “tip-rock” in common, coincide across the entire `ξ≥0` region. There is no need for a separate box-cover hypothesis.
- Through any given final state of `ξ*h≠0`, there exists a local exact trajectory.
- The exact trajectory in the compact positive box has a finite left endpoint. It is a one-way ODE-jet, and it is the only trajectory that can be merged with a local restart.
- The exact first integral is constant for all solutions, and at the level of `I=1`, it gives `h≥1/(ξ+2)`. It also has a uniform slope bound at `0<h≤1` and `hξ≤0`.
- The singular first integral of the normalized analytic tip germ has a limit of 1. On the right side of the interval, it equals 1. It also yields strict seeds of `0<h<1` and `hξ<0`.
- The coordinate-wise clipping method creates a Bryant field that is globally Lipschitz bounded. For this field, the Picard–Lindelöf method constructs a solution for the entire `[δ,T]` with `ξ=t`.
- First-contact proof preserves `0<h≤1`, `hξ≤0`, `I=1`. It demonstrates strict margins relative to the clip-box, thereby eliminating clipping on all final horizons.
- Finite-horizon solutions with a single fixed analytic seed are consistent at all intersections. The direct-limit construction yields a single exact physical trajectory at `[δ,∞)`.
- For her, without any additional tail-premises, it has been proven that `h→0`, `ξhξ→0`, `ξh→1` are exact scalar drifts, and that there exists a clear eventual first-order remainder bound.

In this way, physical viability, no-zero/no-blow-up, global continuation, and first-order tails no longer depend on MPFI-atlas. A positive one-sided invariant tube has already been constructed using external exact-rational auditing, and its endpoint/recurrence records have been verified. To connect a specific frozen numerical atlas with the existing exact trajectory, semantic attachment is still necessary through concrete `RowsSound`, selector/boundary, and spline gluing.

`SemanticBridge.lean` makes this last boundary a typified one: row coverage and row soundness only provide an enclosure for frozen atlases; exact trajectories and quantitative tubes are separate hypotheses. Lean then verifies that the atlas margin minus the tube radius indeed results in a positive exact phase box. It is also proven that there is a precise relationship between residual and acceleration defects.

### Domain of ξ > 400

`DomainCoverage.lean` formally only proves the general propositional lemma: if the same `P n ξ` is known on `[0,400]` and on `ξ>400`, then it is also known on all of `ξ≥0`. This holds uniformly across `n∈[3,6]` as well. The module does not identify frozen observables with exact trajectories, and it does not replace semantic/shadowing bridge.

`BryantTailAsymptotics.lean` removes it from the global physical trajectory. `I=1` first gives a uniform bound for `ξh`. Then, `h→0` is considered. The lower scale and Gronwall bound, with a negative coefficient, yield `ξh→1`. The positive square-root branch gives `ξhξ→0`. The exact identity provides a explicit pointwise bound for `|ξh-1|`. It remains to distinguish this asymptote from the approaching Taylor representation: the tail equation allows for an exponentially flat mode.

The new `BryantTailPoincare.lean` performs the following rigorous bootstrap steps. Lean demonstrates the exact rationalized linearization of the square-root drift, the quadratic identity for the remainder, and its second-order expansion. Then, it applies the stable dyadic Grönwall method three times. For each physical unit-level trajectory under `n≥3`, a constant `K>0` is obtained. Eventually, this applies to the constructed ray under `3≤n≤6`.

```text
|ξh - 1|                                      ≤ K/ξ,
|ξh - 1 - ((5-n)/(n-2))/ξ|                   ≤ K/ξ²,
|ξh - 1 - A/ξ - B/ξ²|                        ≤ K/ξ³,
|h - 1/ξ - A/ξ² - B/ξ³|                      ≤ K/ξ⁴,
A = (5-n)/(n-2),  B = (5-n)(8-n)/(n-2)².
```

It has also been verified that the limit at `ξ(ξh-1)→A` holds. At `n=3`, the second coefficient `B=10` is also valid.

`BryantTailPoincareHigher.lean` closes the third correction.

```text
C = (5-n)(n²-19n+86)/(n-2)³
```

Lean demonstrates this for the same physical unit-level trajectory.

```text
|ξh - 1 - A/ξ - B/ξ² - C/ξ³|                 ≤ K/ξ⁴,
|h - 1/ξ - A/ξ² - B/ξ³ - C/ξ⁴|               ≤ K/ξ⁵
```

Eventually. In `n=3`, `C=76` was verified. The module also defines a triangular formal coefficient recurrence and a canonical `formalTailCoefficients`. Theorem `bryantFirstIntegral_one_formalTailCoefficients_allOrders` proves that, without any additional jet-defect premises, it holds for every fixed `N`.

```text
|ξh - Σ(j=0..N) a_j/ξ^j| ≤ K/ξ^(N+1),
|h  - Σ(j=0..N) a_j/ξ^(j+1)| ≤ K/ξ^(N+2).
```

In this way, the analytical recurrence-to-defect bridge for canonical coefficients is closed for all fixed orders. This is a family of theorems from `N`, and not a statement about the convergence of truncations or formal series, as stated in `N→∞`.

### Quantitative atlas shadowing

The new `AtlasShadowing.lean` encompasses the overall analytical implications, without replacing the specific certification. It demonstrates that:

- The exact-vs-approx Grönwall bound holds globally, and for a given set as well.
- existence/uniqueness The zero contracting Newton map is defined within an explicit closed ball.
- Existence, quantitative tube-bound conditions, removal of clipping issues, and ensuring the uniqueness of the exact Bryant trajectory within the structure `BryantShadowingCertificate`.
- Translation of `|familyResidual|≤ρ` to phase defect `ε=ρ/(2 ξ₀² h₀)` at `ξ≥ξ₀>0`, `h≥h₀>0`;
- A separate `FrozenAtlasDifferentialWitness` is used for the equivalence of `h'=p`, `p'=q`, and for the coincidence of atlas residuals with `familyResidual`.

`AtlasScaledResidual.lean` clarifies this boundary for the observable that is actually exported.

```text
S = ((ξ+1)²/(n-2)) · familyResidual.
```

Including the tail substitution `z=1/ξ`, Lean proves the exact scaling identity and a correct translation of the bound to `S`, resulting in a significantly more accurate phase-defect radius. `BryantExplicitLipschitz.lean` independently calculates the exact Jacobian Bryant field and proves a conservative closed-form majorant, from which verifiable Lipschitz constants for positive boxes and clipped fields can be obtained.

All of these theorems have been kernel-verified. The following result pertains only to the historical attempt using the standard max-norm approach: an external exact-rational audit calculated the segment-wise `K`, scaled-residual defect, and 328 knot-jump budgets for `n=3,4,5,6` and ten starting points. In the case of `tubeRadius=10⁻⁶`, even with artificially strong `Δ₀=0` values, the standard max-norm Grönwall recurrence process resulted in convergence in `0/40` cases. For starting points `ξ=12`, the maximum `K` values were approximately equal to `1.018`, `2.030`, `3.043`, `4.056`; the global maximum recorded jump was less than `3.91·10⁻¹⁶`. This constitutes a diagnostic failure of this majorant approach, rather than a theorem proving the impossibility of shadowing. The one-sided invariant estimate presented below circumvents this majorant and successfully closes the positive tube within the 1 281/1 281 segments.

### Additional exact rational summaries

`ExtendedCertificate.lean` converts the published decimals into precise `ℚ`, and checks:

- 242 continuous boxes, and 0 failures.
- 11 Newton boxes, and 0 failures, defects `< 10⁻⁴`.
- 33 963 ball-POU boxes, 33 996 evaluations, 0 random-audit violations;
- residual/invariant/sign thresholds;
- POU sum error `< 10⁻¹⁵`, PPoly equivalence `< 10⁻¹²`, branch mismatch
  `< 10⁻⁹`.

The origin of these decimals remains external. Lean checks their arithmetic properties, without any floating-point rounding being performed.

`MPFIKernelCertificate.lean` additionally imports the generated exact audit manifest. It also checks whether the extrema match with the compiled data, thresholds, chart domains, hashes, identities `33963+69053=103016` and `103016+69053=172069`. Additionally, it checks for zero partition mismatch counters. The type `KernelRowCertificate` is used to determine the typed handoff from the end lines to the atlas semantics.

`MPFIRowFormat.lean`, 202 of module `Generated/MPFIRowChunks/Chunk*.lean`, their aggregates, and `ConcreteMPFIRows.lean` now cover the structural part of this handoff. The generated payload contains 103 016 lines as explicit constructor values. Each chunk is checked for kernel reduction, and the aggregate ensures a strict overall order. For each line, the supported final binary64 format, exact dyadic decoding, well-formed intervals, metadata, and rowwise bounds are verified relative to the published summary. The final theorems provide accurate count/box counts, `Nodup`, `ncard`, well-formedness, and `RowsBoundedBySummary`.

`MPFIRowCoverage.lean`, 203 generate coverage chunks, while 78 generates domain chunks. These cover a separate part of semantic coverage. The generated proofs show that all the `sourceRows` elements belong to the already kernel-verified `ConcreteRows.rows`. Theorem `concrete_rowsCover_intended` proves that `RowsCover ConcreteRows.asSet IntendedDomain` holds for `n∈[3,6]`, tip `[0,8]`, blend `[8,12]`, and inverse-radius tail `[1/400,1/12]`. The complete physical CSV → generated Lean transcript is now deterministically verified by the external generator. The actual row 0 is independently verified by the kernel parser. The complete aggregate theorem is not built in a-gated manner.

The new `MPFIEvaluatorChunkCore.lean`, 202, `Generated/MPFIEvaluatorChunks/Chunk*.lean`, and `ConcreteMPFIEvaluatorRows.lean` enhance this handoff. For all the 103 016 positions, Lean checks the original `nIndex`, `coordinateIndex`, and typed `Option coordinateIndex2`; it also verifies the exact knot/cell bounds, the reversed reciprocal blend-cell, and the explicit one-ULP selector halo. 206 032 divides the actual usage points into 1 454 exact RNE/ties-to-even certificates; the stored binary64 center is not replaced by the exact average. The metadata is positionally related to the same `ConcreteRows.rows`, as confirmed by `rows_eq_concrete`, `paired`, and `metadata_count`.

`MPFIEvaluatorSemantics.lean` adds sound exact-rational interval AST, typed `CellAddress`, an algebraic transcription of tip/blend/tail programs, `RowProgramCertificate`, explicit `BoundaryCompatible` and theorem `rowsSound_of_program_certificates`. For the tip row 0, blend row 27 601 and tail row 89 240, the kernel checks the concrete address and midpoint semantics. The samples retain the two explicit hypotheses `intervalEval` and `fits`.

`MPFICenteredTaylorReplay.lean` adds a sound that is exactly centered within a quadratic Taylor range. `CenteredTaylorScalarCertificate` involves centered programs. row/cell deals with program certificates. `CenteredBoundaryCompatible` involves explicit transitions to `RowsSound`. Finally, `MPFIEvaluatorEndpointReplay.lean` precisely reproduces all six observables at point `(n,x)=(3,0)`. It also identifies the raw endpoint row with the first generated row, and proves the enclosure condition.

The direct natural interval evaluator cannot substitute for centered AD2 semantics. Lean proves that an exact mismatch for the direct evaluator rules out its `RowProgramCertificate`. An independent exact external implementation found `0/512` fits on the first chunk. Row-0 **natural-interval** normalization had yet to be expressed as a compact kernel proof and is separate from the centered fixed-point replay below. This illustrates dependency overestimation in natural interval arithmetic. The centered MPFI data use a different evaluation.

So, on this initial layer of the proof-producing centered evaluator interface, the `RowsCover` and one concrete endpoint replay have been completed. However, the full `RowsSound` has not yet been generated. The bounded shared-SSA supplement is described below. The complete 823 023-word evaluator payload and all primary/boundary replay sources have been generated. The numerical fit has been fully verified by an external exact checker. The scalable kernel representation of these records and the concrete `CenteredBoundaryCompatible` on knots/one-ULP slivers are also fully developed. The physical transcript has also been fully audited externally, along with the kernel sample for row 0.

## Addendum of 21 August 2026

After the initial report, the five layers have been significantly strengthened.

Firstly, the main MPFI/MPFR/C++/Python pipeline was actually recreated using the 256 bit. It successfully built `103 016` boxes without any errors. The frozen gzip data was also reproduced exactly as it was. The receipts, counts, and hashes were saved in `external/MPFI_EXECUTION_20260821.json`. This is a strong reproducibility result. However, the actual execution process is, by definition, outside of the Lean core.

Secondly, `MPFICenteredTaylorReplay.lean` has been corrected to have the exact semantics of MPFI and `sqr`. The intervals `dn²`, `dx²`, and `dn·dx` are separate dependency-aware obligations. Lean also proves the exact second-order Lagrange theorem along the center-to-point segment, using two MVTs and a constructor based on directional derivatives/Hessian premises. Thus, the centered algebraic/analytic bridge no longer hides any arbitrary Taylor identities.

The concrete arithmetic replay is also completely independent of the exact checker. In p96, `103 016/103 016` primary rows were processed, 721 075 916 interval operations were performed, and the boundary pass verified 169 513 neighboring selector paths and 1 112 928 665 operations. Failures occurred in `0`. The receipt `external/fixed_centered_audit_p96.json` has SHA-256 `a36edb818880cfb1eeda40b5c7d7e8550d75d6e261922a344609a4029ea9a9af`. All 823 023 atlas words and primary/boundary replay chunks are generated as Lean source code. However, they are not declared as kernel-built due to their measured cost.

Between the compact probes and this massive payload, there now exists a bounded shared-SSA layer. `MPFISharedSSAReplayCore` is composed of opaque full/midpoint states, output, displacement, and centered-combiner equalities. This avoids reusing expensive stages. The composition core went through a direct `--trust=0` process. For the tip row 0, complete fixed-arithmetic `replay?`/`replayOn?` calculations were performed, and the final fits were verified in the primary and all three canonical selector boundary cases. The family theorem connects the three exact addresses and all four fit facts. Each tip case took approximately 25–26 seconds, with a working set of ~3.26 GiB and ~7.89 GiB of private data. The tail row 89 240 and the corresponding tail-only output continuation also underwent direct processing `--trust=0`. The attempted shared blending was removed after a deterministic timeout; the existing compact blending stage was retained. The production shard additionally checked rows 1–4 and the pair 8–9. In the pair, one opaque coefficient stage was actually used twice, but the total amount of data processed was `.olean` bytes, which is equivalent to 12 739 440 bytes compared to the baseline of 12 504 240 bytes (+1.881%). The direct processing of all rows was estimated to take approximately 809 to CPU hours and consume 598 GiB of resources. These results do not provide information regarding the physical origin of the data CSV/atlas, the semantic relationships between elements arithmetic/payload, the arithmetic operations performed on the data 103 016, or any concrete details about the data itself `CenteredBoundaryCompatible`.

The individual scalable finite-domain layer is completely closed: 202 chunks materialize 103 016 row attachments and 169 513 fixed boundary rectangles. The kernel checks for exact scaled-dyadic containment of each canonical selector `addressSlice`. Blend cases use proven reciprocal-product criteria. Theorem `centeredBoundaryCompatible_of_fixed_domains` leads to `CenteredBoundaryCompatible` after applying the semantic `CenteredRowProgramCertificate` to each outer rectangle. Therefore, the domain geometry is closed, and the centered program semantics remains a premise.

The physical source handoff is no longer an unstructured promise: a strict generator checks the gzip SHA/header/trailer/CRC/ISIZE, exact LF/ASCII/header and 22 atoms of all `103 016` records. Then, `--check` byte-for-byte compares 202 chunks with 1 610 leaves. The kernel separately parses, renders, and connects the actual row 0 with RawRow and the evaluator projection. The tree chunks/leaves occupies 111 952 327 bytes, and the aggregate occupies 65 049 bytes. The complete transcript theorem source is preserved, but it is not included in the build gate.

Thirdly, the failure of `0/40` is solely related to the crude phase-space max-norm estimation. In the physical branch `I=1`, the slope is a strictly decreasing scalar function of height. The modules `InvariantShadowing.lean` and `InvariantShadowingContraction.lean` perform kernel checks to verify the square-error identity, derivative, rationalized gap, endpoint-checkable strong contraction, negative energy-Grönwall estimate, and other criteria `exp(-u)≤1/(1+u)`. Subsequently, an external “Fraction-only audit” ensures that the positive tube condition is satisfied across all consecutive segments `1 281` of `[0,400]` for `n=3,4,5,6`. For 328, explicit jumps are taken into account; `h>0` provides strict redundancy at all grid points, and `p<0` ensures sufficient safety at the “away-tip” grid cells 1 277. Finally, four initial conditions at `xi=0` utilize the results obtained from `pMargin=0`. The generated layer further divides these data into 82 modules: Lean checks the 13 exact-rational endpoint contraction conditions for each of the 1 281 cells, their `ℚ→ℝ` bridges, and the overall count. Additionally, 82 recurrence chunks verify the exact energy/radius/jump steps, adjacency, complete chains from `0` to `400`, as well as the strict `h`/away-tip `p` margins. The third set of 82 attachment chunks pairs the common fields of recurrence records with endpoint records. Finally, 82 physical-payload chunks link each recurrence cell to the canonical generated `RawRow` and `CSVIndices` data: the ownership dimension, chart-clipped physical values `xi`, invariant radius, atlas bounds `h/p`, and branch formula are all checked for exact-rational reduction. The source of this material is intentionally not disclosed.

`ConcretePositiveAtlasTrajectory.lean` is compositionaly closed at the conditional positive endpoint away from the tip. The valid recurrence cell with `xiLower>0` plus the obvious `BryantShadowingCertificate` values, along with the separate atlas coordinate bounds and tube radii within the concrete budgets, result in a precise Bryant trajectory with `h>0` and `p<0` values in the cell. The uniqueness is proven among solutions with the same initial state, which remain within the specified `positiveBryantBox` bounds. This does not construct an analytical certificate/atlas bound from the frozen atlas. The four starting `xiLower=0` cells also require separate connection with the tip solution.

`ScalarTubeBootstrap.lean` calculates the final analytical gap in the away-tip portion. The direct application of the already-established negative-Grönwall estimate to a specific cell is performed in a cyclic manner: the compression certificate is valid only as long as the exact height within the bootstrap-expanded box is known, and this is precisely what is being verified. The module then generates a closed-form relaxation expression `gronwallBound E (-λ) (d²/λ) τ = d²/λ² + (E-d²/λ²)·exp(-λτ)`, from which it derives the time envelope in `[0,dt]` and a rigorous internal estimate in `τ<dt`. Furthermore, by using the first intersection argument, it proves that the error does not exceed the bootstrap radius before reaching the right end of the cell. As a result, `scalarTubeCellStep` provides values for `|h-atlasH| ≤ cellRadius` across the entire cell and for `≤ radiusAfter` at its right end, while `scalarTubeChain` propagates these values throughout the entire chain via `Adjacent` and the certified `enteringJump`.

Practical effect: The away-tip terms, which are of the same dimension, are reduced to exactly two loop points – `ScalarAtlasCellData` (the functions `atlasH`/`atlasP`, their `HasDerivWithinAt`, the embedding into `[atlasHLower, atlasHUpper]`, and the transformation of `invariantRadius` into a scalar slope defect) and `hjump` at each internal node. A full-phase max-norm tube is not required here, so the previous negative result `0/40` is not relevant in this context. Now, all `1277/1277` away-tip terms, `ScalarAtlasCellData`, the four tip-loops, and `1273/1273` the internal jump nodes are represented by generated exact-dyadic terms. `scalarTipChain` closes the singular starting point `xi=0`, and the four instances of `atlasShadowing` ensure that a single precise physical scalar solution is obtained throughout the entire chain `[0,400]`.

`BryantSolitonCapstone.lean` provides a single, name-free interface for `n=3,4,5,6`. For those witnesses `h,p`, it exports `p(0)=normalizedTipSlope n`, the ordinary derivative of `h` in tip, `ContinuousOn h (Ici 0)`, the ordinary `h'=p` when `xi>0` is present, the exact `0<h`, `p≤0`, `I=1`, tip-germ, uniqueness `h` on `[0,400]`, and `p` on `(0,400)`. It also includes explicit bounds, three tail limits, and a second-order equation: at `xi>0`, the slope of differentiation is `familyResidual n xi (h xi) (p xi) (p' xi) = 0`. The geometric reconstruction of Bryant solitons from this profile is shown in 4 for September.

Finally, the truth-layer of the complete formal tail series is now accurate: Gevrey-1 upper bound is proven for `3≤n≤6`; for `n=3,4,6`, Lean proves that it is bounded by lower/ratio and has a radius of `0`. For `n=5`, the series terminates, with a radius of `∞`, and it gives a precise `h=1/ξ`. Therefore, the all-fixed-orders Poincaré theorem is an asymptote, rather than a hidden convergence claim.

## What is checked externally

1. The actual implementation of MPFI/MPFR directed rounding, in C++ and Python, is now possible. It can be reproduced exactly, and it can be audited accurately. However, it does not involve kernel computation.
2. The OS file is read, with implementations of zlib/DEFLATE and SHA/CRC. Bytes are copied into Lean literals. Similarly, the entire binary atlas payload is read. The entire physical CSV transcript is already reproduced by the external `--check`. The row 0 is closed by the kernel theorem.
3. Massive kernel-materialization `103 016` focuses on AD2/Hessian records and semantic program certificates for absolute certainty `CenteredBoundaryCompatible`. It was separately verified that, for the atlas-to-trajectory theorem, this full set of data is not necessary: shadowing requires only `1 281` lines and `332` spline segments, which amounts to approximately ~10.7 CPU hours of computation and ~7.4 GiB of memory, compared to ~858 CPU hours and ~599 GiB. When the total size is fixed at `n`, the decomposition simplifies into a one-dimensional format that fits within the printed boundaries of all `1281/1281` lines. The measurement was conducted in `external/FIXED_DIMENSION_TUBE_SCOPE.json`, the analysis in `docs/CONCRETE_ROWS_SOUND_ROADMAP.md`, and the division of tasks was outlined in 4.2.3. The fixed domains for all 169 513 cases have already been determined. The bounded shared-SSA approach checks row 0 along with three boundaries, row 89 240, rows 1–4, and pair 8–9, but it does not extend this calculation to other lines. The entire full primary/boundary numerical replay process was verified using an exact checker, and the general Taylor/`RowsSound` implications were proven using the Lean method.
4. The composition of concrete row enclosures, together with the fresh-gated, finite all-row selector geometry and the centered arithmetic framework, constitutes a single **full six-observable phase-space** atlas-to-trajectory theorem. This represents a separate, more substantial goal: the reduced scalar atlas-to-trajectory chain has now been fully established. All `202/202` post-filter chunks, aggregates, Facts, and public theorems have undergone direct `--trust=0` verification; the selector axiom-check only reveals the standard foundational aspects Lean/Mathlib. The cell-wise exact PPoly value/first/second derivative identities, all 1 281 endpoint records, radius/jump recurrence relationships, chaining mechanisms, and strict `h` margins have been verified everywhere. Additionally, strict `p` margins have been established for the cells located 1 277 away from the edges, and the mutual connectivity between these elements has also been confirmed through kernel-checking. The canonical selector is complete in the generic argument. It is fixed by 493 knot words and lists 169 513 addresses across all 103 016 rows. The exact cross-product blend filter removes 815 empty direct/reciprocal combinations from 170 328 Cartesian candidates. An independent `Fraction` preflight matches the ordered physical case list. The kernel checks the link between the exact `addressSlice` and every replay rectangle. Concrete arithmetic attachment remained open at this stage.

A control build of an existing nested primary chunk with 104 rows was stopped after 301 s at a peak working set of about 4.6 GB and private memory of 9.9 GB. It produced no `.olean`. The best 64-row physical transcript leaf produced a 9 390 760-byte `.olean` in about 201 s, projecting to approximately 15 GB and 90 CPU-hours for the full set. The kernel checked the rationalized tube in 82 chunks of 16 records using at most two processes. Therefore, the entire external trace is not marked as kernel-closed, simply because there is generated Lean text present. The compact checker closes the fixed `sqr/inv/div`, AD2, inverse/division probes, as well as the staged real tip/blend/tail probes. The shared-SSA composition has already been successfully extended to full `replay?`/fits on bounded tip/tail representatives. The next generator should be able to scale this high-level trace down to individual lines, without revealing the huge nested reduction structure. The shared blend prototype that was set as a limit has not been passed, and has been removed. The compact blend probe remains as a diagnostic template.

## Addendum of 4 September 2026

Between 27 August and 4 September, the geometric part of the proof was completed. The proof covers the coordinate curvature with its connection properties (Koszul) and the curvature tensor (commutator); the warp calculation `Ric + Hess f` for `n=3..6`; the covariance of connection, curvature, and the Hessian matrix upon map transformation, as well as the soliton equation (`soliton_pullback`) with explicit evidence of non-triviality; the global Cartesian frame, which is regular at the tip; the axial calculation of a single theorem for all `N`; the equivalence “everywhere ⇔ axis” established through the Householder reflection and reverse assembly; the reconstruction of the metric from the profile constructed in Part I—including the radius, arc length, inverse transformation, consistency, and the analytic layer at the tip; the combination of various coefficients; the potential function; and the theorem `exists_bryantCartesianSoliton` for `n=3,4,5,6` with positive definiteness. Additionally, concepts such as “completeness” (radial length estimation) and the bridge construction in `RiemannianMetric` Mathlib, along with a dictionary of lengths and `cartPathInf_complete`, are also discussed. The public capstone of the scalar part also contains an equation of second order. Details are `TRUST_BOUNDARY.md`, points 54–74, and `docs/BRYANT_SOLITON_RESULT.md`. The complete gate in Windows is from 4 September 2026: exit 0, 4713 s, `ALL MATHLIB BRYANT CHECKS PASSED`; receipt — `external/GATE_RECEIPT_20260904.json`, snapshot — git tag `gate-2026-09-04`. The re-fulfilled complete gate after enhancing the public formulation is 5 September 2026: exit 0, 4718 s, receipt `external/GATE_RECEIPT_20260905.json`, tag `gate-2026-09-05`. The acceptance gate of the stages is 2–3 (approval list, exact allowlist axioms, module coverage, `-NegativeControls`) — 5 September 2026: exit 0, 5034 s, receipt `external/GATE_RECEIPT_20260905_stage3.json`, tag `gate-2026-09-05-stage3`. The acceptance phase of the process is 4–6 (sections of the gate, profile `static`, CI, uniqueness of the profile in the beam, curvature). This phase continues until 5 September. From 2026 to 19:54, there are 0, 5365 seconds of time. After that, it’s 14 sections. Finally, there’s `external/GATE_RECEIPT_20260905_stage6.json` for receipt, and `gate-2026-09-05-stage6` for tagging.

Flat space also satisfies the predicate `BryantCartesianSolitonMetric`. On 4 September the public object therefore became the structure `BryantSolitonData N` (`BryantSolitonComplete.lean`). It carries the profile `(h,p)` with `NormalizedBryantProfile`, reconstruction identities `reconInv h t = t²·A(t²)` and `2t·F1(t²) = reconSlope`, a metric satisfying the soliton equation, nontriviality `∃ s, A s ≠ 1`, and distance `cartPathInf`. The proof gives the distance axioms, finiteness, separation (first exit of a `C¹` path from a ball around its initial point), a radial bound and completeness. `exists_bryantSolitonData` provides this object for `n = 3,4,5,6`, `flat_not_bryantSolitonData` is a kernel negative control and `BryantSpace N d` is a complete `EMetricSpace` (`TRUST_BOUNDARY.md`, item 75).

## Derivation

```text
Lean-verified exact Bryant tip/global/all-fixed-orders Poincaré theory
+ freshly executed validated MPFI numerics
+ exact full physical-source and centered/boundary audits
+ positive exact-rational invariant tube
+ full fixed-domain and recurrence-to-row payload attachment
+ bounded kernel full fixed replay/fits for selected tip/tail rows
+ kernel-closed exact reduced scalar profile for n=3,4,5,6 from tip to tail
+ public capstone with p(0), h'(0), h'=p, the p' equation, I=1, uniqueness
  and finite bounds
+ kernel-closed complete rotationally symmetric steady soliton metric on R^n
  reconstructed from that profile (coordinate frame, one Cartesian chart)
+ one structure (BryantSolitonData) tying the profile, the reconstruction
  relations, non-flatness and the complete Riemannian distance together;
  flat data is rejected in the kernel
!= end-to-end kernel replay of the physical numerical pipeline
```

The remaining boundary is now narrow and specific: mass-based kernel-materialization arithmetic replay/program certificates, unconditional full six-observable `CenteredBoundaryCompatible`/`RowsSound`, filesystem/gzip/SHA provenance, and physical MPFI/MPFR execution – all of these are numerical quantities. On the geometric side, the public formulation is enhanced to a structure of `BryantSolitonData` (`TRUST_BOUNDARY.md`, point 75); the next goals are: uniqueness of the profile across the entire axis, explicit curvature, and uniqueness of the metrics (`docs/ROADMAP.md`, step 6).
