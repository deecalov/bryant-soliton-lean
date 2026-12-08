# A concrete `RowsSound` for the frozen MPFI atlas

### Checks on 3–4 December 2026

Table `frozenSplinePayload` contains all 408 dimension slices. Each has 34 main-chart cells and 50 tail cells. Lean verified the knots, addresses, block lengths and exact p96 decoding of all 822 528 coefficients. These include 2 238 words whose exponents exceed the range of the row-endpoint decoder. The generator compares all 812 coefficient and rectangle input files with the frozen binary data and CSV. [Atlas table](../BryantVerification/Generated/MPFIAtlasPayload.lean) · [Decoder proof](../BryantVerification/MPFIFrozenAtlasWords.lean)

The exact spline program has proved bounds for its value, gradient and Hessian. Taylor's formula along a line segment and exact p96 rounding turn two successful checks, one on the full rectangle and one at its midpoint, into real bounds at every point. Theorem `exactProgramFitsB_encloses` applies this argument to all six observables.
[Proof](../BryantVerification/MPFIExactExprReplay.lean)

This method verifies primary row 27 601 and the first boundary rectangle in the blend chart. Each check establishes the two spline cells, their membership in the full table, the source arithmetic, the bounds from CSV and the real estimates. To reproduce the primary row, run

```sh
python scripts/generate_shared_ssa_centered_prototype.py --index 27601 --namespace BlendRow027601 --semantic --check ci/numeric/BlendRow027601.lean
lake env lean --trust=0 -s 262144 ci/numeric/BlendRow027601.lean
```

For the full atlas, theorem `rowsSound_of_complete_replay` derives `RowsSound` from a single computable condition. It checks equality of the lengths of three lists, the primary cell and every boundary address. The address identifies the exact spline coefficients. The domain check relates the estimate to the physical row bounds. The kernel also checked assembly of all 202 blocks, conditional on a witness for each block. [Assembling the full statement](../BryantVerification/MPFIFrozenRowsSound.lean)

The kernel checked rows 0, 27 601–27 602, 89 240–89 241 and the entire final block 102 912–103 015. These 109 rows account for 101 boundary rectangles. On all 210 rectangles the proof establishes six real bounds for the exact spline.
[Atlas verification record](../external/FROZEN_ATLAS_CHECKS_20261203.json)

The independent p96 integer calculation was repeated on all 272 529 rectangles. It reproduced the operation counts for 103 016 primary and 169 513 boundary rectangles with zero bound violations.
[Full external calculation](../external/fixed_centered_audit_p96.json)

For the R11 model, the kernel checked 1 281 selected records from the decompressed CSV in 82 modules. Parsing the fields yields the numerical rows and the corresponding cell indices. Joining the fields reconstructs the original lines. `lake build +BryantVerification.Generated.SelectedPhysicalSourceFamily:olean` runs this check.
[Row correspondence theorems](../BryantVerification/Generated/SelectedPhysicalSourceFamily.lean)

The generator matched 103 016 records against the decompressed CSV. The kernel checked parsing of complete rows 448–511 and 102 912–103 015 and derived the byte count for the last block. Assembly of all 202 blocks agrees with the actual numerical rows and indices, provided each block has a parsing proof and a byte-count proof. The new theorem counts bytes in the fields, delimiters and line endings, giving 35 124 069 bytes including the header. Increasing both the recorded block length and the total size by one causes Lean to reject the altered seven-row sample. Run `lake build +BryantVerification.MPFISourceCorrespondence:olean` separately to parse the complete text.
[Linking the text to the numerical rows](../BryantVerification/MPFISourceCorrespondence.lean)

Rows are indexed from zero. The full set has 103 016 primary and 169 513 boundary rectangles. The single-row, single-block and full-set commands use the pinned Lean toolchain and retain intermediate proofs for reuse.

```sh
python scripts/build_frozen_rows.py --row 27601
python scripts/build_frozen_rows.py --chunk 53
python scripts/build_frozen_rows.py --all
```

The full run produces `FrozenAtlasChecks.All.rows_sound` after the last block passes. All three commands accept `--prepare-only` to generate source files and `--jobs` to set the number of block parts checked in parallel. [Verification command](../scripts/build_frozen_rows.py)

### Earlier stages

Snapshot of 22 August 2026. The scalar argument was updated on 27 August 2026.

This document specifies the current boundaries of formalization after the physical CSV transcription audit, complete fixed-centered replay, and the addition of the evaluator/cell/midpoint- layer. The concrete `RowsSound` has not yet been combined into a single kernel-term. But this isn’t just an opaque external requirement anymore: the structural and generic semantic aspects are handled by the Lean kernel. The complete numerical replay was verified by a separate exact checker. The remaining kernel handoff has been measured and named explicitly.

Update of the current path: The fixed-domain part is no longer available. There are still 202 chunks that check all `103 016` row attachments and `169 513` replay rectangles, including the exact containment canonical `addressSlice`. The mass centered arithmetic and the semantic `CenteredRowProgramCertificate` are also available for each rectangle. The production shared-SSA shard extends the rows 1–4 and the pairs 8–9. The measured projection in the direct format for all rows takes approximately 809 CPU hours and 598 GiB `.olean`.

The parallel one-sided scalar dyadic route is now completed independently from this collective task. All the `1 281` selected cells (four tip cells and `1 277` away-tip cells), jumps, recurrence, and positive margins have been kernel-instantiated for `n=3,4,5,6`. This connects the exact normalized tip germ with a single exact reduced scalar trajectory at the level of `I=1`. Then, it connects to the quantitative segment `[0,400]` and the tail. This does not constitute a proof of a fully observable `RowsSound`. The equation for `p'` and the geometric reconstruction were published later (27 in August and 3–4 in September 2026). See `BRYANT_SOLITON_RESULT.md` for more details.

## 1. What the Lean kernel has checked

### 1.1. Structural audit of the source rows

`ConcreteMPFIRows` checks the generated constructor data for all 103 016 leaf rows:

- the exact row count;
- the supported finite binary64 endpoints and their exact dyadic interpretation;
- the orientation of every interval;
- the ranges of `root_id`, `chart` and `depth`;
- the published global extrema;
- the ordering of the semantic input keys, their distinctness and the cardinality of their set.

`generate_lean_mpfi_source_correspondence.py --check` now checks the physical gzip file (SHA-256, header/trailer, CRC32, ISIZE), the exact LF/ASCII header, the 35 124 069 decompressed bytes, 103 016 rows and all 22 atoms in each row. It compares 202 outer chunks and 1 610 bounded leaves byte for byte with the generated Lean source. In the kernel, `MPFISourceKernelSample` verifies physical row 0 in full, including its 22 literal atoms, transparent parsing, exact binary64 bits, contiguous rendering, 321 bytes and both downstream projections. Source for the full `physical_source_correspondence` theorem was generated. Section 4.4 reports the practical limits on its kernel build at this stage.

### 1.2. Positional evaluator metadata for all rows

The generated `MPFIEvaluatorChunkCore` and 202 chunks retain fields absent from the compact `RawRow`:

- `nIndex : Nat`;
- `coordinateIndex : Nat`;
- `coordinateIndex2 : Option Nat`.

`none` is a typed representation of CSV sentinel `coord_index_2 = -1`. For blending purposes, `some zCell` is stored. Therefore, the direct `xi`-cell and the inverse `z = 1 / xi`-cell do not mix together.

Metadata is not a separate, independent payload. Each chunk checks `pairedAuditB` over the line and the metadata in the same position. After that, `ConcreteMPFIEvaluatorRows` proves:

```lean
rows_eq_concrete : certified.rows = ConcreteRows.rows

paired : List.Forall₂
  (fun row item => item.validForB MPFIEvaluatorData.knots row = true)
  ConcreteRows.rows metadata

metadata_count : metadata.length = kernelManifest.partition.rows
```

In this way, none of the 103 016 lines are lost. Also, the indices cannot “float” away from `RawRow`, from which the concrete box is constructed.

### 1.3. Exact stored-midpoint semantics

The C++ evaluator uses host binary64 centers

```cpp
nm = 0.5 * (nlo + nhi);
cm = 0.5 * (clo + chi);
```

And these values cannot be replaced by exact rational midpoints. The generated layer stores the actual midpoint bit words. In total, 206 032 instances are reduced to 1 454 unique `CertifiedMidpoint` instances.

Each object contains a certificate reduced by the kernel

```lean
nearestEven : midpointRNEB lowerBits upperBits midpointBits = true
```

It checks the endpoints, the sign, the position between the endpoints, the exact nearest-neighbor Voronoi inequalities, and ties-to-even. The semantic layer makes the differences clear.

```lean
CertifiedMidpoint.exactAverage
CertifiedMidpoint.storedValue
CertifiedMidpoint.roundingError
```

Theorem `CertifiedMidpoint.voronoi_bounds` interprets a Boolean certificate as an exact rational statement. The rounding error is explicitly preserved, and it is not equal to zero according to the definition.

### 1.4. Spline-cell audit and conventions at knots

The generated knot module imports the exact bit words of all 409 `n`-, 35 `xt`-, and 51 `z`-knots. It also checks the sizes, endpoints, and the strict order of these knots.

For each row, `EvaluatorMetadata.validForB` checks

- exact containment of the `n` interval in the selected `n` cell;
- the chart-specific index bounds;
- the direct coordinate interval in the selected cell with an explicit one-binary64-ULP halo;
- For blend – exact positive-dyadic inequalities for the reversed reciprocal cell `z = 1 / xi`. Also, with one-ULP halos, and independently rounded knots.
- equality of the endpoint bits in the metadata with those of the corresponding `RawRow`.

A strict check without a halo would result in 3 672 for the lower-side actions, 2 856 for the upper-side actions, for the blend reciprocal selector. Additionally, 408 would be triggered at the lower tail boundary of `1 / 400`. The reason for this is that the binary64 rounding of `x`, `z`, and the rational boundary are independent of the omitted cell. With a clear one-ULP halo, all the lines related to 103 016 are checked. The halo is part of the specifications that are being verified, not an implicit allowance.

The deterministic rule for assigning each endpoint to a cell is defined separately:

```lean
HalfOpenCellOwns lower upper isLast x
```

The last cell holds `[lower, upper)`. The last one contains a global right knot. The common knot belongs to the cell on the right. This closes the abstract semantic concept of ownership. However, the existing `Covers` remains a closed-box predicate. The one-ULP slices can intersect the canonical dynamic selector. Therefore, the piece/global agreement is not automatically proven, and it is kept as a separate premise `BoundaryCompatible`.

The new module `MPFISelectorCompleteness` enhances this layer. It determines the clamped right-owned selector in the form `bisect_right(...)-1`. It also proves that the chosen index is monotonous on any closed interval. For each chosen `CellAddress`, it constructs an exact rational slice. For the blend slice, it takes into account both the direct `x`-cell and the inverse `z = 1/x`-cell simultaneously. Theorems

```lean
SelectorCuts.select_candidateAddress
SelectorCuts.select_addressSlice_covers
```

It closes off the universal quantification for all real points in the lines. The replay-free structure `SelectorGeometryCoverage` contains only finite address/domain data; its theorem `complete` already provides a precise selector-cover statement, without the need for AD2 payload. The structure `SelectorBoundaryCoverage` indexes the same geometry for the connected replay cases, and its constructor `toCenteredFamily` fills in the field `complete` for `CenteredBoundaryFamilyCertificate`. None of these transitions uses continuity at knots.

`ConcreteMPFISelector` fixes the selector on all 493 exact generated binary64 knot words: 409 dimension knots, 35 tip knots and 51 tail knots. The selector is thereby determined. The post-filter source `ConcreteMPFISelectorGeometry` adds 202 bounded exact-dyadic chunks that positionally link all 103 016 concrete rows to 169 513 canonical boundary addresses. The general theorem `all_rows_selector_geometry_coverage` turns the full aggregate audit into coverage of their exact `addressSlice`. The fresh run checked `202/202` chunks without retries, then the aggregate, Facts and the public theorem directly under `--trust=0`. The selector axiom report lists only the standard axioms Lean/Mathlib. Independent ownership ranges in the blend chart give 170 328 Cartesian candidates. A separate exact-`Fraction` generator check applies the specified cross-product criterion, excludes 815 incompatible `x`/`z=1/x` pairs and verifies that the ordered list of 169 513 cases agrees with the physical replay generator. The full fixed-domain source proves containment of the canonical slices in every generated replay rectangle. Physical provenance of `atlas_data.bin -> generated knot literals` and semantic centered arithmetic replay are separate obligations.

`ConcreteMPFISelectorSample` remains a small representative replay-free handoff. For the generated row 0, the kernel calculates the owner ranges `nCell ∈ {0,1}` and `xCell ∈ {0,1}`. It also lists the three non-primary addresses `(0,1)`, `(1,0)`, `(1,1)`. The theorem `rowZeroGeometry_complete` covers their canonical slices for **all** real points closed rows. The aggregate version of the materialized data is specified in the 202-chunk source for all 103 016 rows. It has passed the final fresh full gate check.

### 1.5. Generic exact interval evaluator

`MPFIEvaluatorSemantics` contains operations on exact rational intervals, including addition, subtraction, multiplication, and safe reciprocal operations. Additionally, AST and `ExactExpr` contain constants, while `n` deals with coordinates, arithmetic operations, and inverse operations.

Theorem

```lean
ExactExpr.intervalEval_sound
```

It proves that: if the executable interval evaluation is successful, then the exact real evaluation of the expression yields the obtained rational interval. Hardware floating-point arithmetic is not used at this level.

This is not yet a formalization of the MPFI `AD2` and centered Taylor/Hessian algorithms. AST provides a verifiable basis for the certificate trace, but it still does not replace the ungenerated per-row traces.

### 1.6. Exact algebraic programs for the three charts

Lean defines

- cubic-in-`n` Horner coefficients;
- the quintic value and its first and second derivatives;
- tip state;
- the tail state with the transformation `z = 1 / xi`;
- the blend state and the smooth weight;
- six outputs comprising the residual, invariant error, `h`, `hXi`, `K_rad` and `K_orb`.

The definitions are collected in `ExactSplineProgram.outputs`, based on the typed `CellAddress`. `binary64RatFull` decodes all the final binary64 coefficients, including those whose modulus is not within a narrow range. The endpoint decoder is used for this purpose.

Kernel checks the algebra of these Lean definitions. The physical equality of the full coefficient payload for the file `atlas_data.bin` has not yet been determined. All of the 823 023 words have not yet been imported. See section 4.1 for more details.

### 1.7. Generic evaluator-to-`RowsSound` bridge

For an individual row the proof-producing object is

```lean
structure RowProgramCertificate (payload : ExactSplinePayload)
    (box : MPFIBox) where
  address : CellAddress
  intervals : ObservableExprs.Intervals
  evaluated :
    (ExactSplineProgram.outputs payload address).intervalEval box.domain =
      some intervals
  fits : intervals.Fits box
```

`RowProgramCertificate.encloses_owned` demonstrates enclosure, when the selector selects a certified address. For points where the canonical selector selects another branch, there is a clear obligation to do so.

```lean
BoundaryCompatible payload select box certificate
```

Theorem

```lean
rowsSound_of_program_certificates
```

proves `RowsSound` from the per-row `RowProgramCertificate` and `BoundaryCompatible`. This proves the generic implication. Instantiating it for every row is a separate step.

In particular, this interface corresponds to **ordinary natural interval evaluation**. It’s a valid theorem, but it isn’t the interface used by the algorithm from which the published CSV was derived. In C++, centered AD2/Taylor enclosures are used instead.

### 1.8. Generic centered AD2/Taylor bridge

`MPFICenteredTaylorReplay` formalizes the exact interval formula used in C++:

```text
v + v_n dn + v_x dx
  + 1/2 v_nn dn^2 + v_nx dn dx + 1/2 v_xx dx^2.
```

The kernel theorem `centeredTaylorRange_contains` proves soundness of the quadratic interval composition. `dn²`, `dx²` and `dn·dx` have separate dependency-aware intervals. Ordinary interval multiplication `dn * dn` under `0 ∈ dn` would give a spurious negative lower bound and would differ from the centered evaluator. Theorem `exists_secondOrderTaylor_on_segment` applies MVT twice to construct `CenteredDirectionalTaylorWitness`. Its theorem `expansion` gives the exact second-order identity without a project axiom. Structures `CenteredTaylorScalarCertificate` and `CenteredRowProgramCertificate` retain three explicit obligations: the exact Taylor expansion/remainder identity, midpoint/Jacobian/Hessian interval data and the final `IntervalSubset` in the printed row. The theorems

```lean
rowsSound_of_centered_program_certificates
rowsSound_of_centered_cell_program_certificates
```

It requires `RowsSound` to be given; the cell variant requires `CenteredBoundaryCompatible` separately. Theorem `centeredBoundaryCompatible_of_owned` only covers cases where the box is completely contained within a single owned cell. Knot/one-ULP halos are intentionally not hidden.

The module also provides two obstruction interfaces for the natural evaluator, `no_rowProgramCertificate_at_address_of_evaluated_not_fits` and the simpler `no_rowProgramCertificate_at_address_of_h_counterexample`.

A separate 96-bit fixed exact checker reproduced the centered evaluator on all 103 016 lines: primary replay – 721 075 916 interval operations, 0 failures; adjacent boundary paths – 169 513 cases and 1 112 928 665 operations, 0 failures. The canonical receipt: `external/fixed_centered_audit_p96.json`, SHA-256 `a36edb818880cfb1eeda40b5c7d7e8550d75d6e261922a344609a4029ea9a9af`. This is a concrete external exact certificate, not 103 016 kernel terms.

### 1.9. A concrete endpoint and three sample obligations

For generated row 0, the kernel checks the point `(n,x)=(3,0)` in `MPFIEvaluatorEndpointReplay`. Independently of the quintic coefficients, the exact values are

```text
residual = 0, invariantError = 0, h = 1,
hXi = -1/6, kRad = 1/6, kOrb = 1/6,
```

And `endpoint_box_encloses` checks whether they are included in all of the six printed ranges in the first line. This is a concrete example of replaying, not an enclosure of a complete box.

The generated sample module links the partial atlas data to one row from each chart:

| chart | global row | chunk / offset |
|---|---:|---:|
| tip | 0 | `000 / 0` |
| blend | 27 601 | `053 / 465` |
| tail | 89 240 | `174 / 152` |

For each row Lean checks the typed `metadata_address`, both concrete midpoint Voronoi certificates and a theorem of the form

```lean
tip_midpoint_enclosed_of
  (intervalEval : tipProgram.intervalEval tipDomain = some intervals)
  (fits : intervals.Fits tipBox) :
  tipBox.Encloses ... tipPoint
```

Similar obligations apply to blend and tail operations as well. They deliberately do not claim that `intervalEval` and `fits` have already been proven. These premises clearly indicate the remaining computational boundaries.

## 2. Exact sizes of the atlas and row set

### Frozen atlas

| array | shape | word count |
|---|---:|---:|
| `n` | `409` | 409 |
| `xt` | `35` | 35 |
| `z` | `51` | 51 |
| `ct` | `4 × 408 × 6 × 34` | 332 928 |
| `cq` | `4 × 408 × 6 × 50` | 489 600 |
| **in total** |  | **823 023** |

The production modules included in the regular build import 495 knot words and the partial coefficient payload necessary to fulfill the concrete sample obligations. Additionally, 408 bounded modules `MPFIFixedAtlas` were generated, along with all 823 023 words from the frozen atlas, as well as 202 primary and 202 boundary replay chunks. These complete modules are retained as verifiable source payload, but they are not imported into the umbrella-target: merely generating them already took approximately 49 seconds, consumed 3.46 GB of working memory and 8.1 GB of private memory, without achieving any actual results (`.olean`). Therefore, the presence of these complete generated sources does not indicate that the corresponding kernel elaboration has been successfully completed.

`atlas_data.bin` occupies 6 584 232 bytes of magic and dimension header space. The equality between SHA and 256 does not determine the evaluator by itself, nor does it replace the import of coefficients.

### Leaf rows

| chart | leaf rows |
|---|---:|
| tip (`0`) | 27 601 |
| blend (`1`) | 61 639 |
| tail (`2`) | 13 776 |
| **in total** | **103 016** |

There are 33 864 unique tuples `(chart, n_index, coord_index, coord_index_2)`. The original subdivision starts with 33 963 roots and includes 69 053 splits.

## 3. What the current formalization proves

The proved result is

```text
well-formed ConcreteRows
+ 103016 positionally tied evaluator metadata records
+ exact typed cell indices including Option coordIndex2
+ exact stored-midpoint RNE certificates
+ audited knot/cell/reciprocal/one-ULP conditions
+ sound generic rational interval AST
+ exact Lean tip/blend/tail algebraic programs
+ generic dependency-aware centered Taylor theorem from MVT
+ physical row-0 transparent source/parser/projection theorem
+ (RowProgramCertificate + BoundaryCompatible -> RowsSound)
+ external exact p96 primary/boundary replay for all 103016 rows
```

But for now, there isn’t any concrete term like that yet.

```lean
RowsSound ConcreteRows.asSet ExactFrozenAtlas.atlas
```

`EvaluationWitness.sound` and the new `RowProgramCertificate` premises should be interpreted as precise interfaces for the remaining work, rather than as already proven numerical theorems.

## 4. Open questions

### 4.1. Complete generated data and the remaining kernel assembly

All of the 823 023 binary64 words are already represented in the 408 bounded generated modules `MPFIFixedAtlas`. They provide a precise copy of the payload used by the fixed checker at the source level. What remains is to create a fairly straightforward kernel interface: by defining the necessary slabs in relation to `ExactSplinePayload`, without forcing any theorem to normalize giant rational expressions at the same time. The current complete auxiliary payload is intentionally not included in the default build.

### 4.2. All 103 016 replays passed externally. Kernel construction remains open

For each row of the fixed checker, the following concrete centered-certificate data has been calculated:

```text
midpoint value/Jacobian intervals
full-box Hessian intervals
exact delta intervals
Taylor expansion/remainder identity
centeredTaylorRange subset of the six printed ranges
```

In the 96 precision primary audit, all 103 016 lines and 721 075 916 exact interval operations were checked without any failures. The boundary audit covered the same 103 016 lines. Additionally, 169 513 neighboring selector cases and 1 112 928 665 operations were also checked without any failures. The input immutability guard re-hashes CSV and the atlas before and after the audit. The 96 precision is not chosen arbitrarily: the maximum atlas exponent requires at least 92 significant bits for exact embedding. Therefore, there are still four protection bits left.

It isn’t a numerical check that’s being performed; rather, it’s materialized as 103 016 compact Lean certificate terms. There are fully generated primary/boundary chunks present, but even one nested row theorem took around 49 seconds and 3.46 GBs of working set / 8.1 GBs of private memory, without any ready-made `.olean`. A more concise checker format or kernel primitive trace would be needed, which could separate arithmetic steps and reuse common atlas expressions.

The Generic `ExactExpr.intervalEval_sound` mechanism covers the evaluation of ordinary interval expressions. However, the direct evaluation of natural intervals can be much more extensive than that of the centered Taylor enclosure. The Generic Centered Taylor Theorem is now covered by the MVT mechanism. What remains is the proof trace, which connects each primitive AD2 step of the external replay with its midpoint/Jacobian/Hessian premises.

This distinction was tested on all of `Chunk000`. An exact external implementation of the natural evaluator found `0 / 512` rows for which all six direct ranges fit inside CSV. In each of 512 rows, none of the six fit. This diagnoses the generated formulas outside the kernel. Dependency inflation in the natural interval expression accounts for the failure despite the availability of the coefficients.

For row 0, the sample payload is filled. The required `n`/`x` knots are present, and all 24 coefficients of the selected `(nCell=0,xCell=0)` cell are also present. The exact natural `h` interval has a lower limit that is approximately `1.0882e-7` below the printed `h_lo`. The attempt to instanciate the kernel counterexample using the monolithic `norm_num` method was stopped after 95 seconds and 3.46 GBs. A stepwise straight-line trace is needed. Therefore, the production process contains a generic kernel obstruction theorem, but it does not produce any external computations for the kernel-verified concrete counterexample.

A precisely computed inequality that is not true – a counterexample.

```text
natural_h.lower =
  2417810709593507602657265 / 2417851639229258349412352

printed_h.lower = binary64Rat 4607182267305410789

natural_h.lower < printed_h.lower
```

For the kernel-instance, it’s necessary to replace one of the monolithic proofs with a generated straight-line trace. This involves setting up a separate local equality for each step of Horner/add/mul/inv. Then, `h_intervalEval_of_observables_intervalEval` transfers the component counterexample to the location where `RowProgramCertificate` is absent in the intended address.

The monolithic normalization of the exact rational midpoint replay for a single tip-line was stopped after more than 20 minutes, and it consumed more than 10 GB of memory. This isn’t an impossibility theorem; it’s a practical recommendation to generate stepwise traces and small chunks of data, instead of just one huge `norm_num` proof.

### 4.2.1. Compact SSA/AD2 proof-of-concept

An experimental kernel layer `MPFICompactCertificateCore` and a real representative layer `Generated/MPFICompactCertificateRepresentative` have been added.

The format eliminates the main cause of the previous peak – a single deeply nested reduction term. The generated trace clearly preserves the results of the local step. The separate opaque equality connects it to the fixed-p96 operation. The general Lean theorems then transfer this enclosure through this step.

```lean
fixed_add_sound
fixed_neg_sound
fixed_mul_sound
fixed_sqr_sound
fixed_inv_sound
CertifiedValue.mulFixedStep
CertifiedValue.sqrFixedStep
CertifiedValue.invFixedStep
CertifiedAD2.mulFixedStep
CertifiedAD2.invFixedStep
CertifiedAD2.divFixedStep
```

For fixed multiplication, it has been proven once that the Euclidean floor/ceiling implementation satisfies all eight corner inequalities. Therefore, the generated multiplication no longer needs to store eight separate `norm_num` proof terms. Local storage is sufficient.

```lean
Interval.mul left right = result := by rfl
```

`CertifiedAD2.mulFixedStep` extends this principle to the entire six-component product rule: a single local equality replaces the primitive interval constraints in 34 for `v/n/x/nn/nx/xx`. Similar general constructors have been added for AD2 and addition/negation. Now, the generic framework also encompasses the dependency-aware case in `Interval.sqr`, as well as the two critical cases of the successful application of `Interval.inv?`, the exact six-component reciprocal rule, and AD2 division, which can be viewed as multiplication by the reciprocal. `SquareCertificate.fixed` and `InvCertificate.fixed_of_eval` derive the endpoint inequalities directly from the p96 Euclidean implementation of floor/ceil. This is a semantic proof, not a hash-based verification: the theorem ensures that only correct algebraic expressions satisfy the given equality, and any incorrect local result will fail to satisfy it.

Representative uses the actual bits from the first line, along with atlas.

- `n` endpoints `4613937818241073152 / 4613955410427117568`;
- stored midpoint `4613946614334095360`;
- coefficient word `4887238625883656294`;
- dependency-aware `dn²`, rounded coefficient product, half/add;
- a separate reciprocal edge;
- A complete six-component AD2 multiplication step.
- Actual values are `AD2.inv?` and `AD2.div?`. It is also necessary to check the second enclosure, which is derivative/value.

`Generated/MPFICompactCertificateChartStages` identifies three actual production samples: rows 0 (tip), 27 601 (blend), and 89 240 (tail). For tip full-box, a complete kernel chain of sharing boundaries is obtained.

```text
binary64 variables
→ explicit six-component State
→ generic outputs_tip_of_state
→ explicit State→Outputs continuation
→ explicit Outputs
```

For the blend and tail kernels, the success of the full state/output and the complete centered control flow is processed separately. The explicit centered endpoints of all three lines are processed separately using `CenteredOutputs.fitsRowB`. The last two facts are intentionally not combined using equality within the compact module. It remains a diagnostic stage POC, and it does not replace the final composition receipt/hash. For the tip and tail, this equality is now closed separately with a shared-SSA layer below; the compact blend stage remains the only bounded blend representation.

The measured result for Windows / Lean 4.34.0-rc1:

| Verification | Result |
|---|---:|
| `lake build +BryantVerification.MPFICompactCertificateCore` | PASS, 9.12 s |
| core `lean --trust=0` | PASS, 25.65 s |
| representative `lean --trust=0` | PASS, 22.25 s |
| representative Lake build | PASS, 22.87 s |
| chart-stages `lean --trust=0` | PASS, 28.21 s |
| chart-stages Lake build | PASS, 32.98 s |
| core / representative / chart `.olean` | 940 736 / 219 784 / 15 162 880 bytes |
| axiom audit | Only `propext`, `Classical.choice`, `Quot.sound` |

The control of the very first `MPFIFixedCenteredCore` without a concrete row theorem already consumes approximately 3.37 GB of working memory and 8.34 GB of private memory. In other words, most of the observed memory is occupied by Mathlib and the generic evaluator. In the early compact representation, it was measured that approximately 3.32 GB / 8.28 GB of memory is used. The local SSA proof does not create any additional nested peaks, and, unlike the monolithic row theorem, it consistently produces `.olean`.

The attempt to re-encapsulate the already verified tip stages into a single reducible `outputsStage? = some explicitOutputs` structure led to the same problem: after more than 100 seconds, the process reached 8.4 GB working set / 13.2 GB private. It was stopped at a specific PID, and the wrapper was not left in place. In contrast, the opaque stage theorem consistently results in `.olean`.

### 4.2.2. Bounded full shared-SSA replay

`MPFISharedSSAReplayCore` formalizes the inexpensive final composition of opaque stages. Theorems `replayOn_eq_of_stages` and `replay_eq_of_stages` assemble the verified full/midpoint variables, states, outputs, displacement intervals and `combineOutputs` into a literal equality for the result of `replay?`/`replayOn?`. Separate lemmas combine this equality with `fitsRowB = true` to obtain `replayFitsB = true` or `boundaryReplayFitsB = true`. The composition code itself passed a direct `--trust=0` check.

For the generated tip row 0 kernel, it fully verifies the primary domain and all three canonical selector boundary cases. The module `MPFISharedSSAReplayTipRow000000Family` proves that `selector_cases_attached_by_address` and `primary_and_all_boundary_replays_fit` are true: the three boundary inputs correspond to the three addresses of the selector geometry. Moreover, both the primary and all boundary replays actually fit into the same row. All four case modules have passed the direct `--trust=0` test; each took approximately 25–26 seconds to complete, with a working set of ~3.26 GiB and private space of ~7.89 GiB.

For the generated tail row 89 240, the direct `--trust=0` full primary `replay? = some result`, `replayFitsB = true`, and the extracted `tailOutputContinuation?` were processed separately. This is already a bounded full fixed-arithmetic replay, rather than just a staged control-flow probe.

The production-shard adds rows 1–4 and a pair 8–9. For the pair, the common full/midpoint coefficient is stored in one opaque module, and it’s used with two coordinate-specific continuations. This is correct. However, the exact size benchmark showed 12 739 440 bytes, compared to 12 504 240 bytes as the baseline (+1.881%). Therefore, sharing the coefficient alone with multiplicity 2 doesn’t solve the problem of mass scaling.

A more inexpensive hypothesis was also tested separately: the 19 literal-data declarations in one production row were replaced from `def` to `abbrev`. This also didn’t result in any gains: `.olean` increased from 6 238 784 to 6 239 688 bytes (+0.014%), the generated C code increased from 4 853 501 to 4 944 163 bytes (+1.868%), and `.ilean` increased from 44 050 to 45 114 bytes. The indicative direct `--trust=0` time increased from 48.167 to 56.476 seconds. Therefore, the `abbrev` variant is removed and not used as a strategy for mass replay.

The boundary of the result remains rigid. It does not prove the physical origin of row/atlas literals from CSV/`atlas_data.bin`, their semantic arithmetic/payload attachments, the mass replay of the remaining lines, or the concrete `CenteredBoundaryCompatible`. The geometry of the fixed-domain in all cases is now closed by a new layer. The shared blend prototype was removed after a reproducible timeout; the existing compact row 27 601 remains a working stage probe, but not a full shared replay.

The individual bounded benchmark for the smallest existing nested primary shard `MPFIFixedCenteredChunks/Chunk201` (104 line) was stopped at the pre-determined boundary of 301.03 seconds, without `.olean`. The peak process tree involved 4.61 GB of working set / 9.88 GB of private resources. The Lean version consumed 4.16 GB / 8.92 GB of resources. Before the benchmark, the missing atlas slices were sequentially assembled; their cost is not included in the total calculation. The boundary shard was not executed, as one primary result is sufficient to determine that the current 404-chunk family is not suitable as a mandatory kernel gate.

Therefore, these bounded results do not mean that 103 016 lines can be immediately incorporated into the default build. The primitive trace contains 721 075 916 interval operations; it’s still impractical to materialize the proof object for each of these operations. The necessary next generator should be able to operate on **AD2 or larger Horner/state boundaries**, rather than on individual endpoint operations.

1. Generate an explicit result for each high-level AD2/Horner/state stage.
2. Use general composition theorems instead of repeated unfolding.
3. To reuse the opaque results of the spline jet and chart state within all leaf rows of the same address.
4. Scale up those already successful tip/tail shared traces with bounded batches.
5. Find a manageable way to divide the full/midpoint continuation and the combiner.
6. After successful blending of equality, it is necessary to measure the bounded mass chunks. The existing nested `all_fit := by rfl` chunks are not suitable for this purpose.

If we require bit-for-bit replay of all 721 million primitive operations, then without a trusted native bridge (`native_decide`/`Lean.ofReduceBool`) or a cryptographic succinct-proof assumption, the kernel will actually have to perform a comparable amount of arithmetic operations. The project does not use such bridge/assumptions methods. Therefore, a fair and scalable approach is to use a shared semantic AD2/high-level trace, rather than trying to hide the entire external replay within the receipt hash.

### 4.2.3. Restricting to rows used by the invariant tube

The full `RowsSound` on all 103 016 lines is necessary in order to assert that the atlas exists as such. It isn’t needed for the unconditional atlas-to-trajectory theorems. In the case of shadowing, the atlas isn’t used as a whole; instead, only those cells from which the chain `[0,400]` is formed are used.

`scripts/estimate_fixed_dimension_tube_scope.py` measures this reduced volume using precise arithmetic operations. It then compares this measurement with the already generated Lean data. M0 independently reconstructs the four paths from the physical gzip. It also checks whether the values of `x_lo`/`piece` match those of `INVARIANT_SHADOWING_TUBE_AUDIT.json`. Additionally, it checks whether the values of `sourceIndex` match those of 82 and `PhysicalTubePayloadChunks`. The results are stored in `external/FIXED_DIMENSION_TUBE_SCOPE.json`.

| quantity | all rows | rows used by the tube |
|---|---:|---:|
| physical rows | 103 016 | **1 281** |
| distinct spline pieces | 33 864 | **332** |
| projected CPU-hours (2-D shared-SSA) | ~858 | **~10.7** |
| projected `.olean` | ~599 GiB | **~7.4 GiB** |

In other words, the obligation is reduced by approximately 80 times, and it moves from the category of “unrealizable” to the category of “one night’s count”. Breakdown by chart:

| `n` | cells | tip | blend | tail | distinct pieces |
|---:|---:|---:|---:|---:|---:|
| 3 | 532 | 45 | 449 | 38 | 83 |
| 4 | 252 | 59 | 159 | 34 | 83 |
| 5 | 242 | 78 | 131 | 33 | 83 |
| 6 | 255 | 90 | 132 | 33 | 83 |

Additionally, a cheaper format has been measured. For shadowing, a dimension that is fixed as a whole number is required. Therefore, `dn = 0` and the centered decomposition reduce to a one-dimensional representation of `x`. Using the same exact fixed-point evaluator for `n_bounds = (n, n)` and precision 96, we get `1281/1281` rows. The one-dimensional intervals `invariantError`, `h`, and `hXi` are confined within the printed CSV boundaries. `0` represents the number of failures for all six observables. This means that the reduced materialization is not only cheaper, but it also doesn’t require a full two-dimensional representation of AD2. A three-component jet without `dn`, `dn²`, and `dn·dx` is sufficient.

The projection of `~10.7` CPU-hours uses the conservative measured rate for the two-dimensional format, about 30 s and 6 238 784 bytes of `.olean` per row. The one-dimensional format is expected to cost substantially less. Its cost still needs a separate measurement.

The choice of format is not arbitrary: the same script checks two more straightforward alternatives. Natural interval evaluation, with a fixed `n`, yields `2/1281` lines with nested `invariant/h/hp`. First-order centered gives `27/1281`. Only second-order centered (with the value and the first derivative at the midpoint, plus a full-bounded second derivative) yields `1281/1281`. Therefore, the kernel-certificate must contain three components of “jet”. Natural or linear formats are not suitable.

The kernel-side of this format is already ready, with the generic layer `BryantVerification/ScalarAtlasCellWitness.lean`:

- `scalar_centered_enclosure` – A one-dimensional second-order centered enclosure, as described by the Taylor theorem in the project (`exists_secondOrderTaylor_on_segment`). It confirms three interval data points (midpoint value, midpoint first, full-cell second), which serve as estimates of the function values over the entire cell.
- `cellDelta`/`cellDeltaSq` – dependency-aware delta-intervals for the cell.
- `abs_sub_unitSlope_le_of_invariant_bound` – This is an accurate translation of the perimetric evaluation `|I-1|` into a scalar slope defect, using rationalization of the square root, compared to the certified value `branchLower`.
- `ScalarAtlasCellData.ofPointwiseBounds` – This is the process of assembling the entire “witness” cell from the individual enclosure facts. `Real.sqrt` and its related formula do not appear at all in the generated tasks.

For each cell the generator must provide the functions `atlasH`/`atlasP` (the exact polynomials of the selected piece for the given `n`), their `HasDerivWithinAt`, three centered quantities for each of the observables `h`, `hXi` and `invariantError`, and the derivative identities used by the centered lemma. The chart identity `invariantError.eval = I − 1` is proved for all three charts (`ScalarObservableSemantics.lean`): tip, tail at the physical point `ξ = z⁻¹`, and blend. The kernel proves it for any data, any cell and any `n ≠ 2`, without unfolding the spline jet. The necessary reciprocals occur as identical formal atoms on both sides, so even `h ≠ 0` is unnecessary.

The derived chains observed no longer constitute a catalog of maps. `ExactExprDeriv.lean` introduces the formal operator `ExactExpr.dCoord` and, through a single induction step (`hasDerivAt_eval_dCoord`), proves that this operator indeed constitutes a proper derivative wherever the arguments of all its reciprocal subterms do not vanish to zero; this condition (`InvSafe`) is derived from the success of `intervalEval` across the entire domain (`invSafe_of_intervalEval_isSome`). The layer is further enriched by zero/one-, which incorporates `simpZero` along with a precisely evaluated theorem; the core component is `scalar_centered_enclosure_of_intervalEval(_simpZero)`, which employs five interval estimations to obtain a second-order centered enclosure for the entire domain; and finally, `centeredFitsB` provides a Boolean certificate along with the soundness theorem `contains_of_centeredFitsB`. This layer also encompasses the blending process: per-chart, only three algebraic identities remain (`hXi = dCoord h` (tip/blend directly), and the tail term with factor `-z²`), all of which have already been proven using kernel methods (`*_dCoord_h_eval`).

The measured reduction boundary is as follows: kernel/elaborator of this toolchain (4.34.0-rc1) does not reduce the core-`Rat`-arithmetic operations to numbers of the form `(a : ℚ) / b` – `decide`. The diagnosis stops at `Rat.add`/`Rat.mul`. However, `Nat.gcd` and the Int-arithmetic operations are reduced. This is the same limitation that causes the entire existing mass kernel layer of the project to operate on scaled-integer fixed points (`MPFIFixedCentered`). The ℚ-facts for the generated chunks are proven using `norm_num`.

**The fixed-point implementation has been ported and benchmarked.** `DyadicExprEval.lean` inputs `DExpr` — which uses the same expression language with binary constants `mantissa/2^exponent` — and mirrors the entire analytical layer (`dCoord`, `InvSafe` for computational correctness, `simpZero`, centered expansion). The interval evaluator operates on `MPFIFixedCentered.Interval` (integer pairs, scale `2^96`) via existing soundness lemmas `fixed_*_sound` and precise embedding techniques `pointDyadic`. The final architecture consists of a Boolean circuit `dCenteredFitsB` (five fixed-point interval evaluations + cross-multiplication comparisons with binary budgets) and its corresponding soundness proof `le_of_dCenteredFitsB`. `DyadicSplineSemantics.lean` generates DExpr programs for three graphs: node-to-node mirrored trees, verified using exact-preflight checking; these programs also prove six kernel-theorem assertions: `invariantError = I − 1` and `hXi = dCoord h` for tip/tail/blend. The invariance of these assertions is demonstrated through variable-level circuit designs (`invariant_schema_u`, `invariant_schema_tail`) and structural instantiation techniques—`field_simp` never modifies large trees during the evaluation process.

Benchmarks on actual cells n=3 (`scripts/generate_dyadic_cell_probe.py`, python- implementation confirms the Boolean results before emission). The tip cell (83 thousand fixed-point operations) and blend cell (512 thousand) pass kernel `rfl`. Imports take 26.6 s. The marginal cost is **about 9.2 s per blend cell** for three Boolean theorems, measured with three copies in one file. For all `1 281` cells in chunks of 16, this projects to **about 3.5–4 CPU-hours** and megabyte-sized `.olean`. The kernel recomputes the numbers, keeping the certificate terms small. The full 2-D shared-SSA format was estimated at 858 CPU-hours and 599 GiB, and the restricted format at 10.7 CPU-hours and 7.4 GiB.

**The full witness family has been constructed and checked by the kernel (2026-08-26).**
`scripts/generate_dyadic_tube_certificates.py`, with chunks of 16 mirroring `InvariantTubeRecurrenceChunks`, emits three Boolean certificates checked by kernel `rfl` (`h`, `hXi`, `invariantError`) for each cell away from the tip. It assembles `ScalarAtlasCellData` via `DyadicCellWitness.scalarAtlasCellData_of_direct` (tip/blend) or `_of_tail`, the reciprocal wrapper using the chain rule for `t⁻¹`, `inv_mem_reversed` and `inv_inv` for the invariant. The physical cell bounds, differential identities and `invariantRadius` comparisons are linked by `norm_num` bindings. In total there are `1 277/1 277` cells (`N3:531/N4:251/N5:241/N6:254`), excluding four `xi=0` starting cells that need gluing at the tip. The generated tree has 82 chunk modules and aggregate `Generated/DyadicTubeWitness.lean`. The Python mirror has successfully verified all Boolean conditions (484,7 million fixed operations). The full build process (`lake build` umbrella, 10 319 targets) and tests (`KERNEL_AXIOMS_CHECK --trust=0` – only propext/Classical.choice/Quot.sound, AXLE, Main) were carried out in a test environment (Windows Server 2025, 48 cores / 256 GB, official elan-toolchain `leanprover/lean4:v4.34.0-rc1`, `LEAN_NUM_THREADS=20` for controlling parallelism in lake); the actual cost is approximately 260–280 s per chunk, with 20 parallel lean processes. The kernel has been locally tested for representative chunks of all three types of maps (N3 Chunk000 tip / Chunk031 tail / Chunk003 blend). At this intermediate stage, for atlas-premises of one dimension, `hjump` remained at the internal nodes, and `ξ=0` was used for tip gluing. Both steps are closed below this point.

**The hjump family has been constructed and checked by the kernel (2026-08-26).**
For each of the `1 273` interior knots joining adjacent cells away from the tip, `scripts/generate_dyadic_jump_certificates.py` emits theorem `|atlasH_left(knot) − atlasH_right(knot)| ≤ enteringJump`. This is exactly hypothesis `hjump` of `scalarTubeChain`, using the same data constants as the witness chunks. The two sides in the tail chart are evaluated at the reciprocal point `1/knot`. The recurrence cells store `enteringJump` as the exact rational `max(|Δh|,|Δp|)` at the knot. At `215` of the `324` knots where the spline piece changes, the `h` component attains the maximum. These cases have zero slack, so an outward-rounded p96 interval cannot fit within the budget. Therefore, the kernel-Boolean for jump was not even introduced at all. All piece-change nodes are proven using the exact elaborator path – `simp
(maxSteps := 10^8) only [...]` reveals the tree of observed elements up to rational literals (the payload table is revealed using `norm_num [tables]`; the simp-ground reduction takes indices 0–2, but not 3). `norm_num` compares two exact rational heights with an exact budget, including cases where they are equal. Same-piece nodes (949) have a budget of zero, and their syntaxes match – they are closed using `sub_self`. At the boundaries of channels, the payload constants of adjacent channels are merged using the `rfl`-bridge. The measured marginal value is ~12–26 s per piece-change node. The family consists of 82 chunk-module + aggregate `Generated/DyadicJumpWitness.lean`. The complete assembly and glueing are done at Windows 2026-08-26 (JUMP_EXIT=0, UMBRELLA_EXIT=0 on 10 402 target nodes. `KERNEL_AXIOMS_CHECK --trust=0` has standard axioms. Locally, there are representative chunks (tip transitions N3 Chunk000, blend→tail at the boundary of `ξ=12` N3 Chunk030; cross-chunk same-piece N6 Chunk007). After this step, only `ξ=0` tip gluing of the four starting cells remains, along with mechanical instantiation of `scalarTubeChain` according to the dimensions. The following sections describe their subsequent closing process.

**The proof of gluing at the tip is complete (2026-08-26).** The scalar field `unitFirstIntegralSlope` divides the space into `ξ`; as a result, in `ξ=0` neither the slope identity of the exact solution nor the defect conversion of the atlas are applicable—initial conditions require separate analysis. `ScalarTipBootstrap.lean` demonstrates the open-interval variant of the bootstrap estimation method `sq_error_le_of_tip_bootstrap`: all hypotheses (derivative, field, defect, contraction) are only applicable in `Ioo`, and the initial discrepancy is exactly zero (both heights are equal in `1` within `ξ=0`: the tip-normalization of the exact solution and the generic lemma `dTipObservables_h_eval_zero` for the chart-programming approach). The first-crossing argument utilizes a classical estimation method based on prefixes in `[s, c] ⊂ (0, ξ₁]` and the limit transition in `s → 0⁺`, expressed in closed-form terms using negative Green’s functions (`ge_of_tendsto` along `𝓝[Ioo] 0`, NeBot through `closure_Ioo`). On top of it: `TipScalarAtlasCellData` (100 fields + precise start time); `scalarTipCellStep` (covering cell + exit ≤ `radiusAfter` with `radiusAtEntry = 0` – confirmed by audit); collector `tipScalarAtlasCellData_of_direct` from the same three `dCenteredFitsB`; and `ScalarTipChain.lean` with a composite theorem `scalarTipChain` (tip-step → `hjump` of the first node → entry-budget → is shifted `scalarTubeChain`). `scripts/generate_dyadic_tip_certificates.py` materializes `Generated/DyadicTipWitness.lean`: four `TipScalarAtlasCellData` (kernel-`rfl` Boolean certificates on hull `[0, ξ₁]`; cells are small – `[0, 10⁻⁴]`); and four postponed `hjump`-theorems of the first node (piece-change with precise budget, same exact route). Everything has been gathered and passed through the gates at Windows 2026-08-26 (TIP_EXIT=0, UMBRELLA_EXIT=0 to 10 405 targets. It also passes through `--trust=0` with standard axioms.

Instance creation is complete (2026-08-26): unconditional `atlasShadowing` requirements have been satisfied for all four dimensions. `ScalarChainSolution.lean` constructs an exact physical solution on `[0, T]` in conjunction with `h(0)=1`; the analytical tip-germ and finite-horizon phase extension (`bryantPhase_exists_on_unitFirstIntegralBox_with_physical_phase`) are reorganized using a common seed radius `δ = min(r/2, T/2)` — previous exports contained only half of the required data, with inconsistent constants. The merging process in `if t <
δ` is seamless (`ContinuousOn.union_of_isClosed`); derivatives are transferred using local congruence arguments, and the phase derivative is projected onto the h-component via `hasFDerivWithinAt.snd.fst`. `ScalarChainAssembly.lean` represents generic bridging mechanisms: projection lemmas from three different combiners are applied (`atlasH`); the combiner bodies deconstruct `Valid` before constructing the final structure, so the projections do not result in opaque proofs; these lemmas restore the necessary reduction by decomposing the 33-conjunctive `Valid` into its components and closing `rfl`. Additionally, `Ioo` provides a contraction-transfer method for the starting cell, while `ChainIndex` serves as auxiliary tools for verifying the correctness of the `PathValid` list (validity, adjacency, positivity of internal `xiLower` values derived from `Adjacent`+`Valid`, and the correctness of `xiUpper ≤ 400` boundaries via reverse induction, along with the `radiusAtEntry < bootstrapRadius` Boolean mass-fact checking mechanism). `scripts/generate_scalar_chain_assembly.py` emits 90 modules. For each dimension it generates `Base`, with an index function `cellF` whose minimum clamp reduces even for variable indices. The 16-element `Jump` chunks restate the knot jump theorem in the form required by `scalarTipChain`. A directed rewrite transports the reciprocal tail points in the jump theorem itself because the built-in simplification procedures normalize casts nondeterministically. `Main` provides a 531-arm (n=3) `dataF`- match, total `jumpF` and final theorem `atlasShadowing`, which applies `scalarTipChain` to the solution from `exists_normalizedTip_scalar_solution`. All four `atlasShadowing` built and passed the Windows 2026-08-26 checks (full umbrella covering 10 498 targets, `--trust=0` using only propext/Classical.choice/Quot.sound).

**Quantitative viability on the physical domain (2026-08-27).** The phrase “the solution is close to the atlas” is translated into a statement about the soliton itself. The height is immediately given as `hshadow` gives `h(ξ) ≥ atlasH(ξ) − cellRadius`, and `atlasH_lower` and the field `hMargin = atlasHLower − cellRadius > 0` from `Valid` give `h(ξ) ≥ hMargin`. The slope requires an additional analytical lemma: `ScalarSlopeLipschitz.lean` proves that the certified `slopeLipschitz` indeed restricts the continuity module `unitFirstIntegralSlope` along `h`. The scheme involves rationalizing `√R₁ − √R₂ = (R₁−R₂)/(√R₁+√R₂)` and `R₁ − R₂ = (h₁−h₂)·A`, where `A = m²ξ + (n−1)(h₁+h₂+m)` is involved. The non-trivial ingredient is the auxiliary lemma `two_sqrt_radicand_le_radicandDh` (`2√R ≤ ∂R/∂h`), which is proven through a precise identity `A² − 4R = (m²ξ + (n−1)m)² + 4hm(m²ξ + (n−1)h + (n−1)m)`. From `√R₁+√R₂ ≤ A`, the difference in the roots is one sign, and it dominates the difference in heights. Thus, the rough step `|1−u| ≤ u` becomes precise. In the end, `|slope(h₁) − slope(h₂)| ≤ (aUpper/(2·sqrtRLower·xiLower))·|h₁−h₂|` represents the recorded value `slopeLipschitz`. `ScalarPhysicalViability.lean` summarizes the results: the precise inclination is equal to the branch at the exact height (`unitFirstIntegralSlope_eq`); the atlas-based inclination is within the range `defect` from the branch at the atlas height (`defect_le`); and the two branches are within the range `slopeLipschitz · cellRadius`. The sum is exactly recorded as `pError = defect + slopeLipschitz · cellRadius`, from which `p(ξ) ≤ atlasPUpper + pError = −pMargin < 0` is derived. The upper boundary `aUpper` is taken from the endpoint certificate (`radicandDh n xiUpper hUpper ≤
radicandDhUpper`), plus `0 < radicandDhUpper` for the sign. The lower root is taken from `Valid`. The only structural change is the addition of a new field `atlasP_upper` in `ScalarAtlasCellData`/`TipScalarAtlasCellData`. The collectors have already received this fact as an argument. Therefore, none of the 172 modules that generate witness/jump- modules has changed. All that was needed was a reassembly process. The final `atlasShadowing` values for `n=3,4,5,6` now contain both quantitative boundaries. The data has been collected and processed through all the gates in Windows 2026-08-27 (FAMILY/UMBRELLA/AXLE/AXIOMS/MAIN = 0).

**Readable statement of the result (2026-08-27).** The statement of `atlasShadowing` uses generated index functions `cellF`/`dataF`, with per-cell rational margins stored inside a list of certificates. Each `Main` therefore also includes the readable theorem `solitonBounds`. It asserts the existence of an exact solution with `h(0)=1`, satisfying `h(ξ) ≥ 1/500` throughout `[0,400]` and `p(ξ) ≤ −10⁻⁶` on `[1/1000, 400)`. The proof has two parts. (1) Uniform lower bounds on the margins are established by the Boolean checks `heightMarginB (1/500)` and `slopeMarginB (1/1000000)` on each chunk and assembled by `List.all_append`. The actual minima over the four dimensions are `≈2.5·10⁻³` and `≈3·10⁻⁶`, leaving slack in both constants. (2) The general covering lemmas `cover_Ico` and `cover_Icc` pass from the 532 cellwise statements to the interval. Induction on the chain index uses only `xiLower` for the first cell `= 0`, `Adjacent` (`xiLower(i+1) = xiUpper(i)`), and `xiUpper` for the last cell `= 400` from `PathValid`. The left endpoint `1/1000` for the slope bound is chosen beyond the singular initial cell. Its right endpoint is `≈10⁻⁴`, and its certificate guarantees only `pMargin = 0`.

**Identification and uniqueness (2026-08-27).** There remained the quantifier of existence: “there exists a solution with such boundaries.” It was closed on both sides. (1) `exists_normalizedTip_scalar_solution` now additionally provides `∃ δ > 0`, upon which the constructed `h` coincides with `tipAnalyticSolution n (normalizedTipSlope n)`—this had already been proven internally (the construction begins precisely with that “growth point”); what remained was to express it in a formalized form. (2) `ScalarChainUniqueness.lean` proves that there is no other solution. An observation that makes this approach straightforward: the hypotheses `scalarTipChain` do not mention atlases or certificates at all—only the physical properties at the levels of `I = 1` and `h(0) = 1`. Therefore, **any** is also automatically excluded by the same logic; in other words, it falls within the scope of the bootstrap-enhanced framework, where the certified endpoint contract constitutes a one-sided Lipschitz condition with a *negative* constant. Then `sq_error_le_gronwall_of_strong_contraction` with `defect = 0` and `initialEnergy = 0` yields `(h₁−h₂)² ≤ 0` (`scalarCellUnique`), using `gronwallBound_neg_eq` for closure of `gronwallBound 0 (−λ) 0 τ = 0`. The singular starting cell uses the same limit `s → 0⁺` as the bootstrap estimate (`scalarTipCellUnique`, reusing `tip_prefix_estimate` and `tip_limit_estimate` after removing `private`). Both solutions equal `1` at the tip, which justifies this limit. `chain_eq_of_physical` propagates equality along the chain by induction on `Adjacent`. The final statement `solitonBounds` says that the constructed solution agrees near zero with the germ and that every exact physical solution with `h(0) = 1` agrees with it throughout `[0,400]`, without a tube hypothesis. By the way, the “Main” template has been refactored as follows: the general facts about the chain are presented as separate theorems (`chainValid`, `chainAdjacent`, `chainBounds`, `chainTipContraction`, `chainContraction`, …). Meanwhile, `chainFor` abstracts the application of `scalarTipChain` in solving problems. Therefore, both shading and uniqueness use the same set of arguments.

**A single curve from the tip to infinity (2026-08-27).** There was still a structural discrepancy: the tail asymptotics (`h → 0`, `ξp → 0`, `ξh → 1`) were proven for a different curve than the quantitative segment `[0,400]`. The reason for this was technical: both structures independently led to `exists_normalizedTip_physical_germ`, and they each had their own radii. Therefore, the constants did not match. It was also impossible to “merge” the curve with the global curve below its `δ` radius. This issue has been corrected at the export level: `exists_fixed_normalizedTip_
seed_all_finite_horizons` and three theorems related to it now additionally provide facts about the curve at `Ioo 0 (2δ)`. This is exactly the radius of the curve, since it lies within `δ = r/2`. The revised `exists_normalizedTip_scalar_solution`, built on `exists_normalizedTip_exact_physical_with_tail`, gives one solution on `[0, ∞)` with `h(0)=1`, agreement with the germ near zero, physical admissibility on the open half-line and three limits at infinity. The global curve agrees with the germ on the interval `[δ, ρ]`. The glued function therefore equals the germ on `[0, ρ′]` and the global curve on `[δ, ∞)`. The overlap supplies its derivative at the join. The choice `ρ′ = min ρ (3δ/2)` uses the exported `ρ > δ` to ensure `ρ′ < 2δ`. Since `solitonBounds` now includes the tail, one theorem covers the exact tip normalization, the certified quantitative segment and the asymptotics.

**Main public theorem without generated names (2026-08-27).**
`BryantSolitonCapstone.lean` combines four independently verified `solitonBounds`s into a predicate `VerifiedNormalizedBryantProfile n` and a theorem `verifiedNormalizedBryantProfile_of_supportedDimension`. For each `n=3,4,5,6`, the same witnesses are exported as `h(0)=1`, along with the exact `p(0)=normalizedTipSlope n`, `HasDerivAt h (normalizedTipSlope n) 0`, `ContinuousOn h (Ici 0)`, ordinary `HasDerivAt h (p ξ) ξ`s in `ξ>0`. Additionally, `0<h`, `p≤0`, exact `I=1`, analytic tip germ, three tail-limits, uniqueness `h` are also present on `[0,400]` and `p` on `(0,400)`. Furthermore, uniform bounds are also present. This is the exact **reduced scalar profile** stage. At this stage, capstone has not yet declared an equation for `p'`, and the geometric soliton is also added later (see `BRYANT_SOLITON_RESULT.md`).

The scalar dyadic invariant-tube program is end-to-end closed within this kernel. The full six-observable `RowsSound` remains an independent, unfinished goal in the current roadmap.

### 4.3. `BoundaryCompatible` at knots and one-ULP slivers

The SciPy/PPoly convention in `z` uses `[z_i,z_{i+1})` and closes the last cell. After `z = 1 / xi`, the orientation becomes `(1/z_{i+1}, 1/z_i]`. Independently rounded binary64 `xi` boundaries need not be the exact reciprocals of the `z` knots.

Therefore, the row-selected coefficient path can differ from the canonical dynamic selector at the microscopic level. For the final theorem, one of the following two options must be chosen:

- Determine the “frozen atlas” using a clearly row-selected semantics. Also, properly handle any possible jumps that may occur.
- Prove that both of the adjacent branches are enclosed at knot/sliver, and that `BoundaryCompatible` is also closed.

The second variant has now been verified using a dedicated p96 boundary checker. All of the 169 513 paths that actually exist are correctly placed in the corresponding printed boxes. The universal selector-geometry is covered by generic Lean theorems: the canonical right-owned address belongs to the calculated candidate interval, and the corresponding exact direct/reciprocal slice indeed covers the point. `SelectorGeometryCoverage.complete` makes this certificate completely independent of the heavy-centered replay mechanism. After attachment, `SelectorBoundaryCoverage.toCenteredFamily` transforms it into the required field `complete`.

Lean checks the finite geometry for 169 513 canonical cases. The full aggregate lists the selected `CandidateAddress` and covers the exact selector `addressSlice`. A fresh direct `--trust=0` run checked the `202/202` chunks, the aggregate, Facts and the public theorem. The second set of 202 chunks constructs the fixed replay rectangles and proves that each canonical slice is contained in its rectangle, including the reciprocal blend criteria. A general theorem constructs `CenteredBoundaryCompatible` from this audit and a semantic centered-program certificate for each rectangle. At this stage the full set of arithmetic certificates still awaited kernel elaboration.

### 4.4. Provenance of the physical CSV.GZ/atlas

The physical CSV handoff is now divided into two distinct layers. The external generator checks for the following: exact gzip SHA-256 `38b568dd8ceeb007883aa24d3a4b9a8f909c85679c8e92c4139d0ff5c62a5f41`, uncompressed SHA-256 `c1bcb578a790679621a70561cc0ed3b1eedd2df368912a4d4d493665b58331e`, CRC32 `599523361`, ISIZE/length `35124069`, header, LF/ASCII grammar, 22 fields, and 103 016 records. The kernel sample independently parses and connects the entire first physical line of the downstream payload.

The complete generated transcript occupies 111 952 327 bytes. The best measured 64-row String-token leaf was compiled in approximately 201 seconds. It occupied about 1.07 GBs of working set and 2.0 GBs of private space. It produced `.olean` 9 390 760 bytes of output. The total size of the entire set is approximately 15 GBs, with `.olean` and 90 CPU hours of processing time. Therefore, `physical_source_correspondence` is saved as a generated theorem source, but it does not make it into the build gate.

For the mathematically used sub-set, a compact kernel handoff is implemented: 82 `PhysicalTubePayloadChunks` connect all 1 281 recurrence cells to the canonically generated `RawRow` and evaluator `CSVIndices`. Exact reduction checks the boundaries of `sourceIndex < 103016`, dimension ownership, physical `xi` boundaries for chart conversion, invariant radius, `h/p` bounds, and branch expressions. The chunk theorems separately connect the payload to the canonical row/evaluator address. The actual numerical value of `sourceIndex` does not derive from `Valid`.

The individual `SelectedPhysicalSourceChunks` family materializes the exact 22 tokens and the declared source address for all the 1 281 selected links. The generator checks them against the specified gzip compression and creates the 82 bounded module. Within Lean, each such module has transparent parse/render and `RawRow`/`CSVIndices`/`sourceIndex` projection theorems. The production gate deliberately compiles only representative `N3.Chunk000` from the 16 records; the entire family undergoes source-level regeneration/`--check`, but it is not declared as built.

Outside the kernel are OS file reads, zlib/DEFLATE, the SHA-256/CRC implementations and the copying and splitting of physical bytes into Lean literals. For the atlas, this also includes reading binary header/arrays and binding the complete generated coefficient data. The generators reproduce these conversions and support `--check`. Python I/O checks the audit/reproducibility boundary.

## 5. Remaining implementation steps

These stages correspond to a full MPFI/evaluator handoff. They are not considered to be missing premises for the already closed scalar dyadic capstone.

1. **Complete** Structural row audit and exact set cardinality.
2. **Complete** 103 016 positional metadata records, typed indices, and `Option coordIndex2`.
3. **Complete** 1 454 exact stored-midpoint RNE certificates.
4. **Complete** knot data, chart bounds; direct/reciprocal cell audit; and explicit one-ULP halo.
5. **Complete** Abstract half-open/last-closed ownership semantics; concrete right-owned selectors on 493 generated knot words; universal real-point candidate/slice completeness theorem.
6. **Complete** Generic exact intervals AST and soundness theorem.
7. **Complete** Lean algebraic transcription tip/tail/blend programs.
8. **Complete** generic
   `RowProgramCertificate + BoundaryCompatible -> RowsSound` theorem.
9. **Complete** concrete tip/blend/tail address/midpoint obligations.
10. **Partially complete** The full 823 023-word payload is generated in bounded modules. Practical kernel aggregation is still under development.
11. **Complete** Generic, centered quadratic interval soundness, and honest `CenteredRowProgramCertificate -> RowsSound` bridges.
12. **Partially complete** The exact external p96 replay was performed for all 103 016 lines; the compact SSA/AD2 core covers `sqr/inv/div`, while the staged probes for the actual rows 0/27601/89240 follow the tip/blend/tail control flow under `--trust=0`. The bounded shared-SSA mechanism further ensures the integrity of the full fixed `replay?`/fits for the tip row 0, as well as for the three canonical boundaries, the tail row 89 240, rows 1–4, and the pair 8–9; the family theorem establishes a connection between these selector addresses. The direct mass projection is estimated to require 809CPU hours of computation / 598 GiB of memory. However, achieving full shared equality was not possible: the attempt was aborted after a deterministic timeout, and only the compact probe data was retained. Further steps involve generating shared-trace mass data. The old nested chunk containing rows 104 was stopped after approximately 301 seconds, using about 9.9 GB of private memory—without the use of `.olean`—so its format is not suitable for use as a mass gate.
13. **Domain checks complete, arithmetic checks partial** All boundary cases 169 513 are checked using an external exact checker. The universal selector theorem and the concrete all-row enumeration/`addressSlice` coverage have been verified using a fresh full gate (`202/202` chunks, aggregate/public/Facts `--trust=0`). Additionally, 202 chunks verify the fixed replay-domain containment of all canonical slices. The semantic arithmetic attachment for the concrete `CenteredBoundaryCompatible` is also open.
14. **Partially complete** The complete physical CSV.GZ → generated source `--check` and kernel row-0 samples are processed. The complete transcript build and the atlas binary I/O remain outside the external boundaries.
15. **Proved cell by cell** The exact Horner quintic `value/first/second`, tip `h/hXi/hXiXi`, and reciprocal-tail `auxiliary/first/second` are related by `HasDerivAt`-theorems, for any payload and any cell. The specific gluing of adjacent cells into knots remains part of the boundary attachment process.
16. **Final result** Construct a concrete theorem `RowsSound ConcreteRows.asSet ExactFrozenAtlas.atlas`.

`RowsCover` from roots/splits is a separate global premise enclosure. It does not belong to the evaluator-level `RowsSound`.

## 6. Verification and reproduction

The relevance of the evaluator metadata payload is verified by teams that can be directly included in `run_verification.ps1`.

```powershell
python scripts\generate_lean_mpfi_evaluator_rows.py `
  external\mpfi_box_certificate.csv.gz `
  external\mpfi_reproducer\results\atlas_data.bin `
  BryantVerification\Generated\MPFIEvaluatorChunks `
  --knot-module BryantVerification\Generated\MPFIEvaluatorData.lean `
  --midpoint-module BryantVerification\Generated\MPFIMidpointData.lean `
  --aggregate BryantVerification\Generated\MPFIEvaluatorChunks.lean `
  --check

python scripts\generate_lean_mpfi_evaluator_samples.py `
  external\mpfi_box_certificate.csv.gz `
  external\mpfi_reproducer\results\atlas_data.bin `
  BryantVerification\Generated\MPFIEvaluatorSamples.lean `
  --check

python -B scripts\generate_lean_mpfi_source_correspondence.py `
  external\mpfi_box_certificate.csv.gz `
  BryantVerification\Generated\MPFISourceChunks `
  --aggregate BryantVerification\Generated\MPFISourceChunks.lean `
  --leaf-size 64 --check

python scripts\generate_fixed_centered_replay.py `
  --target BryantVerification\Generated\MPFIFixedCenteredRepresentative.lean `
  --check

python scripts\generate_fixed_centered_replay.py `
  --all-atlas-dir BryantVerification\Generated\MPFIFixedAtlas `
  --all-chunk-dir BryantVerification\Generated\MPFIFixedCenteredChunks `
  --boundary-dir BryantVerification\Generated\MPFIFixedBoundaryChunks `
  --check

python scripts\audit_fixed_centered_full.py `
  --precision 96 --workers 4 --check

python scripts\generate_lean_mpfi_selector_geometry.py `
  --source external\mpfi_box_certificate.csv.gz `
  --atlas external\mpfi_reproducer\results\atlas_data.bin `
  --output-dir BryantVerification\Generated\MPFISelectorGeometryChunks `
  --aggregate-output BryantVerification\Generated\MPFISelectorGeometryChunks.lean `
  --check

lake build BryantVerification.MPFISelectorCompleteness
lake build BryantVerification.ConcreteMPFISelector
lake build BryantVerification.ConcreteMPFISelectorSample
lake build BryantVerification.Generated.MPFISelectorGeometryChunks
lake env lean --trust=0 BryantVerification\ConcreteMPFISelectorGeometryFacts.lean
lake env lean --trust=0 BryantVerification\ConcreteMPFISelectorGeometry.lean
lake env lean --trust=0 SELECTOR_AXIOMS_CHECK.lean
lake env lean --trust=0 SELECTOR_GEOMETRY_AXIOMS_CHECK.lean
```

Expected output

```text
PASS: 103016 evaluator rows in 202 chunks
PASS: three exact evaluator midpoint obligations
PASS: physical gzip/source transcript 103016 rows, 35124069 bytes,
      202 generated chunks / 1610 bounded leaves
PASS: generated file is current: ...MPFIFixedCenteredRepresentative.lean
PASS: 103016 rows, 812 generated modules
PASS: fixed centered primary 103016 and boundary 169513 cases
PASS: canonical selector geometry 103016 rows / 169513 boundary addresses
```

Main Lean verification command

```powershell
lake build BryantVerification.ConcreteMPFIEvaluatorRows `
  BryantVerification.Generated.MPFIEvaluatorSamples `
  BryantVerification.MPFICenteredTaylorReplay `
  BryantVerification.MPFIEvaluatorEndpointReplay `
  BryantVerification.MPFISourceParserCore `
  BryantVerification.MPFISourceKernelSample `
  BryantVerification.ConcreteMPFISelectorGeometry
```

All of the 202 evaluation chunks, aggregates, concrete bridges, and sample obligations have been successfully compiled in Lean 4.34.0-rc1 / Mathlib 4.34.0-rc1.

The source scan does not detect `sorry`, `admit`, `native_decide`, or `Lean.ofReduceBool`. Checking `lean --trust=0` and `#print axioms` reveals that only the standard bases Lean/Mathlib (`propext`, `Classical.choice`, `Quot.sound`) are present. Project axioms and native execution bridges are not used.

## 7. Trust boundary

Kernel-closed:

```text
generated Lean data as finite terms
+ positional metadata/RawRow relation
+ bit-level finite checks
+ exact midpoint RNE certificates
+ generic natural-interval and centered-Taylor RowsSound implications
+ concrete kernel endpoint replay for generated row 0
+ transparent source/parser/render/downstream-projection theorem for row 0
+ compact fixed sqr/inv/div and AD2 inverse/division soundness
+ staged tip/blend/tail control-flow probes for rows 0/27601/89240
+ bounded full shared-SSA replay/fits for tip row 0 primary + three canonical
  boundaries and tail row 89240
+ exact cellwise spline value/first/second derivative identities
+ complete scalar dyadic chain for n=3,4,5,6, including tip gluing, all
  selected-cell recurrence and positive margins
+ generated-name-free exact reduced scalar capstone: p(0), h'(0), continuity,
  ordinary h'=p on xi>0, I=1/signs, germ/tails/pair uniqueness/bounds
```

External steps

```text
OS/zlib/hash implementation and physical bytes -> generated Lean literals
+ full transcript/atlas/replay source exists but is not fully kernel-built
+ 103016 primary and 169513 boundary cases pass an exact external checker
+ those numerical records are not materialized as compact kernel terms
+ concrete selector is fixed by all generated knot words, and finite all-row
  canonical address/domain enumeration is fresh-gated in 202/202 chunks plus
  aggregate/public/Facts direct trust=0 checks
+ external replay-domain equality and centered arithmetic attachment remain open
```

Therefore, the correct status of the project at this stage is:

```text
concrete structural + evaluator-metadata audit
+ Lean-verified exact algebraic/interval bridge
+ deterministic physical-source and full centered exact audits
+ explicit final kernel handoff obligations,
```

The scalar dyadic route is already kernel-closed end-to-end for reduced profiles in the `n=3,4,5,6` dimension. However, the entire project still does not have a concrete kernel-verified full six-observable `RowsSound` solution. Therefore, it does not qualify as a fully end-to-end formal proof MPFI pipeline. The equations for `p'` and the geometric reconstruction are separate from each other, and thus do not depend on this roadmap.

## 8. Completion criterion

The roadmap is only completed after the theorem without `sorry`, `admit`, project axioms, and `Lean.ofReduceBool`. In essence, it has the following signature:

```lean
theorem concrete_rows_sound :
  RowsSound ConcreteRows.asSet ExactFrozenAtlas.atlas
```

In the implementation starting from 3 December, the exact atlas and the transition from numerical calculations to finite inequalities have been verified. The condition for completion is that the `FrozenAtlasChecks.All.rows_sound` commands are successfully compiled by the `python scripts/build_frozen_rows.py --all` program. The compiler checks each numerical block and associates it with three input lists, including all boundaries. The results of the limited sample are recorded separately.
