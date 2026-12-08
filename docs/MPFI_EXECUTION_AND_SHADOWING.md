# Recorded MPFI runs and the scope of the shadowing result

This document presents two different results.

1. In fact, the externally preserved MPFI/MPFR-progression of the frozen binary64 spline-atlas is retained.
2. a conditional Lean theorem that converts an *additional* quantitative defect/tube certificate into closeness to an exact Bryant trajectory ODE.

The run of MPFI, the C++ compiler and the Python auditor is external. The Lean kernel checks the imported data and proves the shadowing implication under the explicit hypotheses.

## Full run on 21 August 2026

In this session, the main pipeline was actually recreated using the command line.

```powershell
external\mpfi_reproducer\reproduce.ps1 `
  -Precision 256 -MinimumAuditPrecision 256
```

On Windows Server 2022 / WSL2, Ubuntu was used on MPFI, 1.5.4, MPFR, and 4.2.2. The generator completed the process in `229.543544455 s`, and received `103 016` accepted boxes during `172 069` evaluations, `69 053` subdivisions, `0` failures, and with a maximum depth of `6`. The subsequent exact audit passed all checks, including those related to extrema, thresholds, signs, and the exact division of the `33 963` root-box.

The resulting gzip file has `12 966 744` bytes. It also provided the published digest again.

```text
38b568dd8ceeb007883aa24d3a4b9a8f909c85679c8e92c4139d0ff5c62a5f41
```

In other words, the result of the recent execution was exactly the same as that of the “frozen certificate” execution. The machine-readable receipt, along with the commands, surrounding data, counts, and hashes, is stored in `external/MPFI_EXECUTION_20260821.json`. The actual execution results are stored in `external/mpfi_reproducer/output/precision_256/`. This is a reproducible external fact of the execution process, not a calculation that occurs within the Lean kernel.

## Archived 128-, 256- and 384-bit runs

In the working catalog, there are three independent catalogs after the executed operations.

```text
external/mpfi_reproducer/output/precision_128/
external/mpfi_reproducer/output/precision_256/
external/mpfi_reproducer/output/precision_384/
```

These generated catalogs are intentionally excluded from `SOURCE_MANIFEST.json`, and can be recreated using `reproduce.ps1`. The final evidence bundle retains its fresh `output/precision_256`, because `run_verification.ps1` checks its files against the execution receipt. The diagnostic 128/384 outputs can be excluded from the compact copy, without compromising the main certificate.

In each catalog, there are its own `atlas_data.bin`, two seed files, `mpfi_certificate_summary.json`, `MPFI_FIXED_CERTIFICATE_AUDIT.json`, and the generated `mpfi_box_certificate.csv.gz`. A recheck of `Get-FileHash` yielded one SHA-256 for all three gzip files.

```text
38b568dd8ceeb007883aa24d3a4b9a8f909c85679c8e92c4139d0ff5c62a5f41
```

Each file has a size of `12 966 744` bytes. The combined file `external/MPFI_PRECISION_AUDIT.json` also indicates that the three unpacked leaf files CSV are byte-for-byte identical. It also provides the total size of these files as SHA-256.

```text
c1bcb578a790679621a70561cc0ed3b1eeedd2df368912a4d4d493665b58331e
```

The retained per-run summaries reveal the following situation:

| Precision | Role | Audit threshold in the retained JSON state | Evaluator time recorded in the summary |
|---:|---|---:|---:|
| 128 bit | Diagnostic cross-check | 128 bit | 255.452483401 s |
| 256 bit | The main certificate, with a recent test result 2026-08-21 | 256 bit | 229.543544455 s |
| 384 bit | higher-precision cross-check | 256 bit | 328.399099375 s |

In all three summaries, there is consistency in the findings.

```text
accepted boxes  103 016
evaluations     172 069
subdivisions     69 053
failed boxes          0
max depth             6
```

The `MPFI_PRECISION_AUDIT.json` aggregate stores another set of timestamps (`511.323662419`, `230.773481536`, `587.537733623` seconds). This is a separate record of independent executions, not a criterion for mathematical coincidence. The cross-precision invariants that can be verified include identical leaf bytes, hashes, counts, and extrema. The timestamps from different executions should not be mixed together.

### Primary threshold and the diagnostic 128-bit run

The policy for the main verifier is `minimum precision = 256`. The default value is set simultaneously in `reproduce.ps1` and `verify_fixed_certificate.py`. The main artifact is the 256-bit result. The 384-bit result meets this threshold and serves as an independent, more accurate cross-check.

The 128-bit process was executed with the `MinimumAuditPrecision = 128` bit clearly weakened. Its coincidence with the results of 256/384 is a strong indication of the stability of subdivision/output rounding. However, this does not change the main threshold, nor does it transform the 128-bit calculation into the main certificate.

### Versions of the arithmetic libraries

All three summaries indicate the runtime backend.

```text
MPFI 1.5.4 directed arbitrary-precision interval arithmetic
```

The pinned Dockerfile uses

```text
libmpfi-dev = 1.5.4+ds-4
libmpfr-dev = 4.2.2-1
```

The C++ evaluator links directly to `libmpfi.so.0`, `libmpfr.so.6` and `libgmp.so.10`. The base image is pinned by digest:

```text
debian:trixie-slim@sha256:3a39a0592364683e6bab97937b72cad5a8fa6dcbbee90edb3bb48c7f8e94f258
```

APT repositories are not tied to a specific snapshot URL. Therefore, the package pins, image ID, source/input hashes, and exact external audits are evidence of the provenance of a particular implementation. However, they do not constitute evidence of the correctness of MPFI/MPFR within Lean.

## What the external computation certifies

The three proscriptions give the same outward-rounded binary64 bounds for the finite frozen atlas. In particular, the exact dyadic extrema are preserved.

```text
sup |S|          7205661544391033 / 144115188075855872
inf h            5760958982407721 / 2305843009213693952
sup h_xi        -5527149327758133 / 1180591620717411303424
```

Here, `residual` is not `familyResidual`. It’s a normalized observable.

```text
S = ((ξ+1)^2/(n-2)) * familyResidual.
```

These are bounded observables of the frozen spline-atlas. They do not prove that the atlas itself is a solution to ODE. They also do not provide any evidence for the existence of a precise trajectory in its vicinity. In particular, `S` is bounded, but not equal to zero.

## Kernel structural audit concrete rows

A separate Lean layer imports the generated payloads from all 103 016 lines, treating them as explicit constructor values. These payloads are divided into 202 modules. Kernel reduction checks the supported final binary64 format and performs exact dyadic decoding for each endpoint, well-formed intervals, metadata, and row-wise bounds, relative to the summary and strict order. Aggregate theorems provide an accurate count, ensuring no duplicates, and `ncard = 103016`.

This is a verification of the properties of the already-generated Lean payload. The additional, rigorous source generator now checks the physical gzip compression, the SHA/header/trailer/CRC/ISIZE format, the exact LF/ASCII transcript, as well as all 22 atoms and 103 016 lines; in addition, `--check` verifies each 202 chunk and 1 610 bounded leaf byte-for-byte. The kernel sample independently and transparently parses, renders, and combines the actual row 0 with both downstream projections. The OS file read process, zlib/hash, and the complete transcript construction remain outside the scope of this verification. A separate, kernel-reduced split-tree layer confirms `concrete_rowsCover_intended`: these same lines cover all three intended chart domains, including the adaptively resized tail cells. However, the interval well-formedness/bounds data are still not at the evaluator-level `RowsSound` yet.

`MPFICenteredTaylorReplay.lean` formalizes the form of the C++ evaluator used: `value + D·δ + ½δᵀHδ`. It also maintains the dependency-aware `dn²`, `dx²`, and `dn·dx`. It constructs an exact second-order witness using two MVT. It ensures soundness and `CenteredRowProgramCertificate → RowsSound`. `MPFIEvaluatorEndpointReplay` specifically checks row 0 at point `(n,ξ)=(3,0)`. A separate fixed p96 checker has passed all 103 016 primary rows (721 075 916 exact interval operations) and 169 513 boundary paths (1 112 928 665 operations) without any failures. Receipt: `external/fixed_centered_audit_p96.json`. The complete kernel theorem requires massive materialization of these records, as well as `CenteredBoundaryCompatible` on knot/ULP halo. The bounded shared-SSA implementation goes beyond the compact stage checks. Direct `--trust=0` passed for the composition code, the primary rectangle of tip row 0 and its three canonical boundary cases, their family address/fit theorem, tail row 89 240 and the tail-only output continuation. These representatives have literal full-arithmetic `replay?`/`replayOn?` results and containment proofs. Each tip case took about 25–26 s with roughly 3.26 GiB working set and 7.89 GiB private memory. A shared blend attempt timed out deterministically and was removed. The compact blend check was retained. These Lean results do not confirm the physical CSV/atlas provenance, semantic domain/payload bridges, mass 103 016 arithmetic records, or concrete `CenteredBoundaryCompatible` structures. A separate, simplified layer materializes the final selector-geometry: 202 exact-dyadic chunks are matched with 103 016 rows and 169 513 canonical boundary addresses. The generic kernel theorem transforms the entire aggregate audit into a corresponding `addressSlice` structure. The fresh gate verifies `202/202` chunks without retries. Aggregate, Facts, and public theorems are directly under `--trust=0`. The selector axiom-checking leaves only standard foundations. The independent exact-`Fraction` preflight starts with 170 328 Cartesian owner candidates. It filters out 815 empty combinations and `x`/reciprocal-`z` combinations. It then produces an ordered list of 169 513 physical cases. It deliberately does not claim that these canonical slices coincide with the external replay rectangles. It also does not include centered-AD2 arithmetic calculations. The usual natural interval evaluator isn’t used here as a substitute: the exact external mirror provides `0/512` rows, whose six direct intervals fall within the printed CSV ranges.

## Conditional theorem `AtlasShadowing`

Module `BryantVerification/AtlasShadowing.lean` formalizes the missing mathematical implications. Theorem `bryant_existsUnique_shadowing_of_certificate` first constructs a solution for the globally Lipschitz-clipped field. It applies Grönwall’s theorem to prove that the solution does not escape from the given tube. After that, the clipping is removed. The result is a precise trajectory of the original Bryant field. This trajectory is quantitatively close to the approximation, and it is unique among the precise trajectories within the same positive phase box.

This is a conditional Lean theorem. For its specific application, it is necessary to provide `BryantShadowingCertificate` with the following information.

### Geometry of the interval and the box

- `0 < δ < T`;
- `0 < η ≤ H` and `0 ≤ P`;
- Initial phase state `xδ` with the first coordinate `δ`;
- Approximation `a(t)` and displayed velocity `a'(t)` on `[δ,T]`.
- Exact synchronization of the first coordinate: `a(t).1 = t`.
- shrunken-box margins

```text
η + r ≤ a_h(t) ≤ H - r,
-P + r ≤ a_p(t) ≤ P - r.
```

### Quantitative witnesses

- It is evident that `K : NNReal`, and there is evidence that the clipped Bryant field is `K`-Lipschitz.
- Initial radius `Δ₀ ≥ 0` and `dist(xδ, a(δ)) ≤ Δ₀`;
- Defect radius `ε ≥ 0` and `dist(a'(t), V_n(a(t))) ≤ ε`;
- tube radius `r ≥ 0`;
- the closing budget

```text
gronwallBound Δ₀ K ε (T - δ) ≤ r.
```

Then, Lean outputs for each `t ∈ [δ,T]` are as follows:

```text
dist(exact(t), a(t)) ≤ gronwallBound Δ₀ K ε (t - δ) ≤ r.
```

The existing MPFI summary does not contain the complete set of `K`, `Δ₀`, and `r` for `BryantShadowingCertificate`. The next standard max-norm audit assigns conservative parameters, but it does not complete its budget. The subsequent one-sided invariant audit uses a different approach and completes the positive tube at 1 281/1 281 segments.

### Explicit Lipschitz constant

Module `BryantVerification/BryantExplicitLipschitz.lean` replaces the compactness-only existence constant with a formula that is checked. If on the box

```text
ξ ≥ δ > 0,   η ≤ h ≤ H,   |p| ≤ P,   |n-2| ≤ m,
```

It shows that Lean can be used to estimate the values of the modules of the three partial derivatives of acceleration.

```text
J = m(H+1)/δ^3
  + mP/(2δ^2η)
  + m/(2δ^2)
  + P^2/(2η^2)
  + mP/(2δη^2)
  + P/η
  + m/(2δη),
K = max(1,J).
```

Theorem `bryantVectorField_lipschitzOn_positiveBox_explicit` gives `K` for the original field in the positive box, and `clippedBryantVectorField_lipschitz_explicit` for the coordinate-wise clipped field over the entire phase space. The formula and the proof of the Lipschitz property are verified by Lean. The choice of specific row-wise extrema for substitution into this formula remains part of the numerical verification process.

### From polynomial residual to phase defect

MPFI/C++ evaluator exports the scaled residual.

```text
S = ((ξ+1)^2/(n-2)) * familyResidual,
```

And not `familyResidual` directly. The module `BryantVerification/AtlasScaledResidual.lean` captures this difference as a Lean-defined `atlasScaledResidual`, and it proves the exact inverse equality.

```text
familyResidual = ((n-2)/(ξ+1)^2) * S.
```

Therefore, for scalar approximations with `h'=p`, `p'=q`, `n≥3`, `ξ ≥ ξ₀ > 0`, `h ≥ h₀ > 0`, and `|S|≤ρ`, it has been proven that the estimates are more accurate.

```text
ε = ((n-2)ρ/(ξ₀+1)^2) / (2ξ₀^2h₀).
```

This is Theorem `scalarApproxBryant_defect_le_of_scaledResidual_bound`. The original generic theorem `scalarApproxBryant_defect_le_of_residual_bound` is used within the framework after the scale has been removed. For the tail chart, Theorem `atlasScaledResidual_tailState` is separately verified in Lean, with the replacement `z=1/ξ`.

```text
h=zH,
p=-z^2(H+zH_z),
q=2z^3H+4z^4H_z+z^5H_zz
```

The same observable value is equal to `(1+z)^2/(n-2)`. This value is then multiplied by the tail residual polynomial. In other words, tail-normalization now becomes a proven algebraic equality, rather than some external comment related to C++.

In order to apply it specifically to the frozen atlas, the structure `FrozenAtlasScaledDifferentialWitness` requires separate proof.

- That is, the generic cellwise theorems `h→hXi→hXiXi`, which have already been proven for exact tip/tail spline jets, are instantiated with the full generated payload and the selected cell.
- That is, one-sided values/derived values are correctly combined together, and the jump budget is taken into account at each knot.
- The observable `residual` is exactly equal to `atlasScaledResidual` for these three functions.
- The representation `ξ ↦ (chartId,n,coordinate)` selects the correct spline-piece.

`RowsCover`, `RowsSound` and the bounds of the six observables do not replace these differential/semantic equalities.

## PPoly knots and jump terms

One global `HasDerivWithinAt` across the entire `[δ,T]` requires compatibility in every internal knot. For the direct application of one certificate, a zero-value jump is required, as well as a match between the left and right derivatives.

A more general and honest way is to apply shadowing separately for each spline-piece `[t_i,t_{i+1}]`. Let’s say

```text
J_i = dist(a_i(t_{i+1}), a_{i+1}(t_{i+1}))
```

– The exact state transition between two frozen PPoly pieces. If `B_i` is the initial error for piece `i`, then its endpoint bound is equal to

```text
G_i = gronwallBound B_i K_i ε_i (t_{i+1} - t_i),
```

And the next initial radius must be sufficient to meet the requirements.

```text
B_{i+1} ≥ G_i + J_i.
```

It is actually `J_i` that is added to the state error. A non-zero derivative jump means that the unified two-sided derivative at the knot does not exist. This does not cause an immediate state jump, but it requires a separate right-piece derivative certificate. If only one global certificate is used, then it is necessary to prove both the value jump `J_i=0` and the derivative compatibility.

The same check is needed for chart transitions, as well as when replacing the coordinate `ξ` with tail-coordinate. The physical phase values must match, and the chain rule and the side of the piece chosen must be accurately determined.

## External audit of the max-norm tube

`external/SHADOWING_TUBE_AUDIT.json` and its corresponding scenario `scripts/audit_shadowing_tube.py` assign specific row-wise bounds to the formulas mentioned above. The audit process uses exact rational values for all binary64 endpoints, `K`, defects, and state jumps. Each jump is stored in a positional manner, and it is calculated when entering the next right-hand piece according to `ξ`. This eliminates ambiguity in repeated `root_id` situations. For each segment, recursion is applied.

```text
B_next = (B + J_enter) exp(K Δt) + (ε/K)(exp(K Δt)-1).
```

Therefore, the input jump passes through the same growth factor as the already accumulated errors. `Decimal.exp` is calculated with higher precision, and it is rounded upward (`ROUND_CEILING` plus `next_plus`). All rational inputs remain accurate up to the exponential term. These calculations are performed in Python, outside of the Lean kernel.

Four integer parameters `n=3,4,5,6` and ten initial values have been verified.

```text
1/40, 1/2, 1, 2, 4, 8, 12, 20, 50, 100,
```

It always uses the artificially strongest `Δ₀=0` and tube radius `r=10^-6`. The result is clear: all `40/40` standard max-norm Grönwall budgets exceed `r`. None of the budgets closed. JSON also retains the exact piece/knot ownership, input jump budgets, worst `K`, worst defects, and the first unsuccessful segment of each run.

This is a negative result, applicable only to this conservative max-norm evaluation. It doesn’t prove the absence of a nearby, exact trajectory, nor does it refute all of the shadowing methods. It’s precisely the one-sided structure of the first integral that allows us to circumvent this ineffective majorant.

## Positive scalar tube at the level of `I=1`

On the physical branch, the function is a one-to-one function at `m=n-2`.

```text
F(ξ,h) = (m+h-sqrt(m² ξ h +(m+1)h(h+m))) / ξ.
```

It strictly decreases along the `h` axis. For the atlas state, the exact identity is

```text
(m+h-ξp)² = R(ξ,h) + h m² ξ (I-1)
```

It translates the minor errors of the first integral directly into the defect `|p-F(ξ,h)|`. There is no need to divide the final evaluation by `ξ`. The module `BryantVerification/InvariantShadowing.lean` checks this identity, selects a negative physical branch, a negative energy-Grönwall estimate, and a rational bound.

```text
exp(-λ Δt) ≤ 1/(1+λ Δt).
```

Scenario `scripts/audit_invariant_shadowing_tube.py` applies these formulas to integral segments `n=3,4,5,6`. All solutions of type pass/fail are achieved only through `fractions.Fraction`. The roots are equipped with dyadic lower/upper certificates, and each of the 328 input spline jumps is explicitly calculated. A positive certificate is obtained for all 1 281 consecutive segments in `[0,400]`.

| `n` | segments | max radius | radius at `400` | minimum margin `h>0` | minimum margin `p<0` |
|---:|---:|---:|---:|---:|---:|
| 3 | 532 | `1.26108e-3` | `8.82314e-7` | `2.50811e-3` | `3.35414e-6` |
| 4 | 252 | `2.92302e-3` | `9.38571e-8` | `2.50216e-3` | `4.40422e-6` |
| 5 | 242 | `4.97783e-3` | `2.56019e-8` | `2.49993e-3` | `4.57164e-6` |
| 6 | 255 | `7.34122e-3` | `1.73460e-8` | `2.49840e-3` | `4.58296e-6` |

The complete exact-rational trace lies in `external/INVARIANT_SHADOWING_TUBE_AUDIT.json`, and it can be reproduced byte-for-byte using the option `--check`. This constitutes a concrete positive atlas-to-trajectory tube at the level of the external exact certificate.

`InvariantShadowingConcrete.lean` and 82 endpoint chunks are materialized in all 1 281 cells, as exact `ℚ` records. For each Lean kernel, it checks the 13 endpoint inequalities `Valid`. Then, the theorem `Valid.toReal` translates these inequalities into a real-valued contraction schema. The aggregate separately proves the counts `532+252+242+255=1281`.

The separate module `InvariantTubeRecurrence.lean` and 82 further generated chunks let the kernel check the exact rational radius/jump trace. For each cell it proves

- the relation of the defect to `invariantRadius` and `branchLower`;
- The input jump is calculated with an upper dyadic error of `2^-120`.
- exact bootstrap-expanded `h`-box;
- Both branches are of rational energy recurrence. forcing/equilibrium identities, and the dyadic upper bound of the new radius.
- a strict margin `h>0`, and for every cell with `xiLower>0` a strict margin `p<0`.

`Adjacent` connects the index, the coordinate boundary, and `radiusAfter → radiusBeforeJump` the neighboring records. Within one spline-piece, it is additionally proven that there is no entry jump. The four aggregate theorems `cellsN*_pathValid` prove that there are complete chains from the exact tip `xi=0`, radius `0`, up to `xi=400`. And `cellsN*_margins` transfers the margin fact to any cell within the chain.

`InvariantTubeRecurrenceSemantics.lean` now gives this rational recursive relation a precise physical meaning. From `Valid` in each cell of Lean, it follows that the corresponding negative scalar Grönwall bound does not exceed `radiusAfter²`. The aggregate theorem checks this for all 1 281 cells at the same time. This is a numerical one-step semantics; it does not construct a frozen-atlas function, its derivatives, or a precise trajectory. Therefore, it itself is not an `BryantShadowingCertificate`.

Recurrence records now not only import endpoint records. The modules `InvariantTubeAttachmentChunks` prove `List.Forall₂ EndpointAligned` for each pair of chunks. The aggregate provides a per-index attachment for all 1 281 records. The kernel inequalities are related to the common fields `xiLower/xiUpper`, expanded `hLower/hUpper`, `aUpper/radicandDhUpper`, and `contraction/lambda`. Endpoint-only `sqrtRadicandUpper` and `contractionNumeratorLower` remain in the corresponding, already verified endpoint records.

The newly generated `MPFIPhysicalTubePayload.lean` and 82 chunks additionally link each recurrence cell with the canonical `RawRow` and `CSVIndices` elements. `PhysicalTubePayloadLink.Valid` verifies the bound `sourceIndex<103016`, the ownership of half-open dimensions, the physical `xi` endpoints that are within the chart’s boundaries, the invariant radius, the atlas `h/p` bounds, and the branch formula. The individual generated `rows_canonical`/`indices_canonical` equations fix the selected row/index lists, while the “selected-source family” identifies the corresponding literal source indices. Aggregate counts are provided by `532+252+242+255=1281`. This represents the mathematical connection between the already generated Lean records; filesystem/gzip/SHA further ensures that the origins of the literals are properly verified through external audits. The complete 1 281 record family has been generated and undergoes `--check`, but the kernel materialization parser/render/projection is only performed for the 16 record production shard.

`ConcretePositiveAtlasTrajectory.lean` closes the next logical step. For valid recurrence cells with `xiLower>0`, explicit analysis with `BryantShadowingCertificate`, individual atlas coordinate bounds, and `tubeRadius≤cellRadius,pError`, Lean constructs an exact Bryant trajectory and proves `h>0`, `p<0` for the entire cell. Uniqueness refers to trajectories with the same initial state that remain in the specified `positiveBryantBox`. The existence of all premises for the generated cells has not yet been proven: the analytical certificate and atlas bounds still need to be constructed using the frozen atlas evaluator semantics. The four starting cells with `xiLower=0` require separate processing with a tip-resolution.

## Avoiding circularity in the bootstrap argument with `ScalarTubeBootstrap.lean`

`ConcretePositiveAtlasTrajectory` requires a ready-made `BryantShadowingCertificate` – that is, a max-norm scheme. This scheme doesn’t get integrated into the existing atlas (`0/40`). The working method involves using a scalar scheme at the level of `I=1`. It’s this scheme that is utilized by the new module.

In direct application of `sq_error_le_gronwall_of_strong_contraction` to a specific cell, there is indeed a certain degree of circularity. The compression certificate is valid only as long as the exact height lies within the bootstrap-extended box `[atlasHLower - bootstrapRadius, atlasHUpper + bootstrapRadius]`. And this is exactly what the estimate must prove.

The module captures it without changing the data. The key is a closed form.

```text
gronwallBound E (-λ) (d²/λ) τ = d²/λ² + (E - d²/λ²)·exp(-λτ),
```

which implies two theorems:

- `gronwallBound_neg_le_max_endpoints` – on `[0,dt]`, the value does not exceed the maximum value at either the starting or ending points. Therefore, `cellRadius = max(radiusAtEntry,
  radiusAfter)` indeed represents a uniform evaluation across the entire cell, not just at its endpoints.
- `gronwallBound_neg_lt_of_lt_dt`. Under `τ < dt`, the value **strictly** is below the threshold. Above equilibrium it decreases and never exceeds its entry energy. Below equilibrium it increases strictly and stays below its terminal value before the endpoint.

Further, `sq_error_le_of_bootstrap` shows through the argument of the first intersection point (which has already been proven in project `exists_first_zero_of_pos_of_nonpos`) that the error does not reach the bootstrap radius before reaching the right side of the cell. Therefore, the hypothesis of compression is valid everywhere, and the estimate is concluded.

Practical consequence: From the 1 281 cells, five have `n=3` indices (2, 9, 10); `n=4` has the index 9; `n=5` has the index 7. All of these cells have `cellRadius = bootstrapRadius`, meaning they are fully saturated with certificates. They are closed using the same argument: the rigor is determined by the direction of time, not by numerical gaps. The only additional numerical condition is `radiusAtEntry < bootstrapRadius`. This condition is met in all `1281/1281` cells. Therefore, no re-generation of audits is required.

These results yield

- `contraction_of_endpointAligned` — converts `EndpointAligned` and `RationalizedInvariantContractionCellQ.Valid` into a quadratic inequality in the expanded box of the cell.
- `ScalarAtlasCellData` – a detailed list of what the atlas must present in a single cell: functions `atlasH`/`atlasP`, `HasDerivWithinAt`; subordination to `[atlasHLower, atlasHUpper]`; and translation of `invariantRadius` into a scalar slope defect. Neither enclosure, digest, nor line counter can replace this information.
- `scalarTubeCellStep` – one certified cell at `xiLower>0` yields `|h - atlasH| ≤ cellRadius` across the entire cell, and `≤ radiusAfter` at the right end of the cell.
- `scalarTubeChain` – Chain induction: `Adjacent` transfers `radiusAfter` to `radiusBeforeJump`. The only additional task is that `hjump` calculates the difference between two adjacent branches of the atlas at the node, compared to the certified `enteringJump`.

Thus, the unconditional away-tip theorem for a single dimension is reduced to a finite list of **cellwise** tasks. It does not contain any hidden analytical gaps. What remains open are the constructions of the `ScalarAtlasCellData` structures themselves, using the frozen atlas (which are concrete `RowsSound` structures in the correct positions), as well as the connection between the singular cell `xi=0`.

The next layer `ScalarAtlasCellWitness.lean` reduces this structure to purely mechanical operations. External measurements show that, with a fixed overall `n`, only the second-order centered format is suitable: natural – `2/1281`, first-order – `27/1281`, second-order – `1281/1281`. The lines with nested `invariant/h/hp` are confined within printed boundaries. The kernel layer of this format consists of a one-dimensional centered theorem `scalar_centered_enclosure` (midpoint value/first + full-cell second →, a pointwise evaluation on each cell using the Taylor theorem, delta helpers `cellDelta`/`cellDeltaSq`, precise translation `abs_sub_unitSlope_le_of_invariant_bound` (`|I-1| ≤ invariantRadius` → `|p - F| ≤ defect`, rationalization of roots against `branchLower`, and a constructor `ScalarAtlasCellData.ofPointwiseBounds`. As a result, the generated certificate for the cell does not mention either `Real.sqrt` or the branch formula; it merely presents the polynomials piece corresponding to the given `n`, their derivative factors, and three centered interval values for each of the three observed values. The chart-equivalence of `invariantError.eval = I − 1` with respect to the kernel has been proven for all three charts (`ScalarObservableSemantics.lean`) for any payload, and also for the cell at `n ≠ 2`, without the need to explicitly derive the spline jet or to assume the hypotheses of non-degeneracy `h`/`H`. The derivative chains of the observed values are not closed by a catalog of charts, but rather by the formal operator `ExactExpr.dCoord` (`ExactExprDeriv.lean`); one induction argument demonstrates that this operator indeed represents a derivative, and the differentiability of the function with respect to the cell is derived from the correctness of `intervalEval`. Furthermore, the Boolean formula `centeredFitsB`, together with its soundness theorem, reduces the certificate for a single observed value to five interval evaluations. The three theorems `hXi = dCoord h` (tip/blend, with the factor `-z²`) are also proven using the kernel method. In other words, blending no longer constitutes an exception.

The toolchain's kernel cannot reduce the original `Rat` arithmetic on `(a : ℚ)/b` literals. The large certificate therefore uses the fixed-point implementation (`DyadicExprEval`/`DyadicSplineSemantics`), the expression language `DExpr` with dyadic constants, the same analytic argument, an evaluator on `MPFIFixedCentered.Interval`, and a Boolean certificate `dCenteredFitsB` with soundness theorem `le_of_dCenteredFitsB`. The six chart identities were re-established over `DExpr`. The invariant identities use variable-level formulas, avoiding field normalization of large expression trees. Measurements on the actual cells n=3: tip- and the blend certificates pass kernel `rfl` at a marginal cost of about 9.2 s per blend cell. The projection for all 1 281 cells was about 3.5–4 CPU-hours and megabyte-sized `.olean`. At this stage bulk generation of 1 281 certificates and assembly of `ScalarAtlasCellData` from them remained open.

This does not prove that Lean has opened or hashed the physical JSON/CSV/NPZ. The names of sources SHA-256 exist in separate namespaces, but they are merely labels. Translating the verified finite recurrence into an unconditional atlas-to-trajectory theorem still depends on the concrete centered `RowsSound` and spline selector/gluing semantics, as well as the relationship between the generated atlas and the precise trajectory. The cellwise exact value/first/second derivative identities have already been proven separately. These dependencies cannot be hidden behind the term “Lean-verified”.

## Trust boundary

At this stage, Lean checks:

- the general defect/Gronwall implication;
- Conditional clipped-field shadowing, eliminating clipping and ensuring uniqueness.
- The explicit positive-box and clipped-field Lipschitz constants are given by the specified formula `K=max(1,J)`.
- Proper scaling down of `S→familyResidual`, tail substitution, and the identity between residual and acceleration-defect.
- The stability principle applies to the already independently constructed exact normalized Bryant trajectory.
- 13 Rational endpoint contraction inequalities and exact real semantics for all 1 281-generated invariant cells, including their aggregate counts.
- Exact rational radius/jump/energy recurrence, complete adjacent chains `0→400`, and positive `h`/away-tip `p` margins for all 1 281 records;
- A real negative-Grönwall endpoint bound, consistent with the certified `radiusAfter²`, for each of the same 1 281 recurrence cells.
- per-index `EndpointAligned` attachment recurrence records, along with the corresponding endpoint contraction records, for all common rational fields.
- Canonical `RawRow`/`CSVIndices` payload attachments for all 1 281 recurrence cells, along with exact positive-trajectory implications from explicit analytic, atlas-coordinate, and tube-budget premises.
- The exact parser/render/projection attachment is used for the production shard of the 16 selected physical CSV records. The complete selected-source family contains 1 281 records within 82 bounded modules. It is processed by a deterministic generator `--check`. However, only this 16-row shard is included in the kernel build process.

What remain as external to the *fully kernel-enclosed connection MPFI atlas → exact trajectory* are:

- Confidence in the execution of MPFI/MPFR directed arithmetic and C++/Python pipelines is maintained. The fully updated 2026-08-21 execution has been successfully completed and preserved, but it is not included within Lean.
- OS/zlib/hash is part of `CSV.GZ → generated Lean source`. The deterministic external `--check` applies to all 103 016 rows, as well as the individual 1 281-row selected family. The kernel’s exact handoff covers 16 selected records. The complete 1 281-row String-token family remains generated at the source level; it isn’t built yet.
- The kernel-materialization of the complete 823 023-word payload, as well as those external records that have already undergone 103 016 primary / 169 513 boundary arithmetic processing, includes semantic certificates for the concrete `CenteredBoundaryCompatible`. This is necessary for the concrete `RowsSound`. The fixed domains of all 169 513 cases have already been verified by the kernel. The bounded shared-SSA rows 0 + three boundaries, the tail row 89 240, the rows 1–4, and the pair 8–9 undergo full fixed replay/fits processing. However, they do not provide any mass or provenance-related information.
- The “selector-to-arithmetic attachment” and the “kernel-link” of all knot/chart jump witnesses with the generated atlas. The cellwise PPoly derivative identities, the generic right-owned selector completeness, all 493 knot words, and the post-filter finite geometry 103 016 rows / 169 513 canonical addresses have undergone a fresh full gate (`202/202` chunks, aggregate/public/Facts `--trust=0`). Additionally, 202 chunks connect the canonical slices with fixed replay rectangles.
- The physical provenance of JSON and its connection to the original CSV/NPZ and jump audit are already processed. Radius/jump chaining, margin aggregation, and recurrence-to-row payload for all 1 281 embedded Lean records have been processed and re-replayed within the kernel. The exact tokens parser/render/projections have been further verified within the 16-record context. However, SHA/file-I/O/gzip remains an external operation.
- Constructing an explicit analytic certificate from concrete `RowsSound` and differential attachment requires additional components: a specific atlas function with its derivatives and residual bounds, an initial attachment to the tip solution, the semantics of jumps/selector at the boundaries, as well as the transformation of separate `h`/`p` budgets into a full-phase tube and the gluing of singular tips together. The numerical real-Grönwall recurrence relation is now kernel-closed, but it does not replace these functional requirements. The application of the prepared certificate at the theorem level to precise trajectories has already been demonstrated. The old max-norm audit method additionally relies on an external `Decimal.exp`, but the new positive audit approach only requires a rational estimation of the exponent.

Therefore, the exact formulation of the result remains as follows:

```text
freshly executed reproducible validated numerics for a frozen atlas
+ exact-rational positive invariant shadowing tube certificate
+ full deterministic physical-source and p96 centered/boundary audits
+ full fixed-domain and recurrence-to-row payload attachment
+ 16-row kernel CSV-token/parser/render/projection representative
+ bounded kernel full fixed replay/fits for selected tip/tail rows
+ Lean-verified algebraic/analytic shadowing implication
+ away-tip positive exact-trajectory implication from explicit analytic/atlas/tube premises
+ independently Lean-constructed exact Bryant trajectory
```

The positive concrete tube has now been obtained, and it can be fully audited from the outside of the core. Its endpoint inequalities, finite radius/jump recurrence, chains, and margins kernel have been verified on embedded exact-rational records. They are also pairwise connected to each other. The remaining gap isn’t due to a lack of numerical radii or centered fits, but rather due to the massive kernel-materialization arithmetic/program certificates, the physical filesystem provenance, and the construction of explicit analytic certificates from the frozen atlas. The old `40/40` failures relate only to another, much more crude max-norm estimation.
