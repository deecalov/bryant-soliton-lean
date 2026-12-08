# What has been proved about the Bryant soliton

This note describes the results as of 1 November 2026. For the three-dimensional classification proved in December, see the [reviewer note](R24_CLASSIFICATION_FOR_REVIEW.md).

R8 derives a global radial chart from a complete smooth normal family and certificates for the Gauss identity, the orbits and the convex potential. At this stage the construction of these data from ordinary Riemannian hypotheses was still open. Thus the R7 theorem on an arbitrary manifold remained conditional. [Exact scope](GLOBAL_RADIAL_CHART.md).

R7 removes the fixed scale. `UnscaledGeometricSoliton` requires only A1(0)<0. In N=3–6, the proof gives pairwise uniqueness up to positive homothety and an example with any prescribed negative slope. Under x↦a x, the metric form scales by a², the distance by a, and the potential changes by a constant. The given global radial chart, gauge and regular tensor data are retained. The sign of the initial slope selects the branch. [Precise statement](GEOMETRIC_HOMOTHETY.md).

R5 derives monotonicity, strict concavity, unboundedness of the sphere radius and the additional regularity from regular coefficients of the metric and potential, the geometric equation `Ric+Hess F=0`, dimension N≥3 and the normalized tip. Consequently `RegularGeometricSoliton` no longer assumes these properties. Reverse reduction then gives the ODE and `I=1`, equality of the metrics and distances, and equality of the potentials up to a constant. The class is nonempty for N=3–6. This intermediate normalized class has a fixed scale. R7 removes that restriction. [Precise statement and scope](GEOMETRIC_CONDITIONS.md).

R3 proves smoothness of the metric, inverse metric, potential, connection and curvature at every point. `BryantSpace.homeomorphEuclidean` identifies the topology induced by the soliton distance with the ordinary Euclidean topology. The ordinary metric is complete as well. [Proof and verification](SMOOTH_TOPOLOGY.md). The full R3 verification is `.lake/r3-full/GATE_RECEIPT.json` with `gate.release_pass=true`.



[ROADMAP.md](ROADMAP.md) reviews the proof and lists the next steps. [METRIC_UNIQUENESS_RECON.md](METRIC_UNIQUENESS_RECON.md) records corrections to the proposed metric uniqueness theorem concerning the scale `h'(0)=3A'(0)`, the range of the sphere radius and regularity. These corrections preserve the established existence theorems.

`TRUST_BOUNDARY.md` records the project's trust boundary in roughly fifty entries written over the course of the work. This document states what the Lean kernel proved about Bryant solitons at the date of the snapshot, under which hypotheses and within what scope. Technical details for each step are in `CONCRETE_ROWS_SOUND_ROADMAP.md` and `MPFI_EXECUTION_AND_SHADOWING.md`.

## 0. The two parts of the result

The proof has two parts. The first constructs a solution of a specific second-order ordinary differential equation and determines its behavior at the tip and at infinity. The second identifies this ODE with the steady gradient Ricci soliton equation for a rotationally symmetric metric.

### Part I. Solving the equation

For `n = 3, 4, 5, 6`, the kernel verifies a unique normalized profile. It leaves the tip with the prescribed slope, agrees there with the analytic germ and satisfies **both** components of the phase system (`h' = p` and `familyResidual n ξ h p p' = 0`, the original second-order equation). At every `ξ > 0` it satisfies `h > 0`, `p ≤ 0` and the first integral `= 1`. The proof gives three limits at infinity and explicit numerical bounds on the certified interval. The profile includes uniqueness on `[0,400]` and a slope bound on `(0,400)`. A separate theorem gives uniqueness on the entire half-line among physical solutions of the second-order equation (section 1).

At first-integral level `I = 1`, the phase system reduces to a scalar equation. The proof uses 1,281 cells across the four dimensions, with one tip cell per dimension and 1,277 cells away from the tip. The kernel checks the dyadic certificates by `rfl`. A Grönwall estimate with a negative coefficient controls the error within each cell. The `enteringJump` bounds control the jumps between cells, and the analytic germ supplies the initial condition at the tip. The cell certificates are split into 82 chunks, and 90 modules assemble the chains.

MPFI arithmetic, file I/O, gzip decompression and SHA-256 belong to the external verification. The full `RowsSound` replay covers a separate claim about all 103,016 primary rows. The atlas supplies data for constructing the profile. The statement of `solitonBounds` refers only to the ODE, its solution and the resulting bounds.

### Part II. Identifying the soliton equation

The geometric reduction proceeds in six steps.

1. **Curvature in coordinates.** `CoordinateCurvature.lean` constructs the Levi-Civita connection, the Riemann tensor, and the Ricci tensor, for a metric defined by a matrix-valued function on `Fin N → ℝ`. There are no manifolds, decompositions, or charts involved here. This is a multi-dimensional analysis within a coordinate domain.
2. **The definitions are characterized by theorems.** `christoffel_symm` proves that the constructed connection is torsion-free, `christoffel_metric_compatible` proves metric compatibility, and `christoffel_unique` gives the Koszul characterization: every symmetric metric-compatible connection agrees with it. Both existence and uniqueness are established. `riemann_eq_commutator` identifies the curvature tensor with the commutator of covariant derivatives on coordinate vector fields, whose Lie brackets vanish.
3. **Ricci contraction.** For the unit round sphere of dimension `m`, the kernel checks `Ric = (m−1)g` on every component for `m = 3` and on the radial component for `m = 4`. These examples check the sign convention and the dimension-dependent factor.
4. **Warped metric.** For `g = dr² + φ(r)² g_{Sⁿ⁻¹}` with twice-differentiable warping function `φ` and radial potential `f`, the kernel computes `Ric + Hess f` in dimensions 3 through 6. The radial and angular components reduce, after clearing metric factors, to `φf'' − (n−1)φ''` and `φφ'f' − φφ'' − (n−2)(φ'²−1)`. The off-diagonal components vanish.
5. **Scalar equation.** With `ξ = φ²` and `h = (φ')²`, `SolitonReduction` derives `familyResidual = 0` from the two component equations. The theorems `familyResidual_of_coordinateSoliton_N3` through `N6` start with `Ric + Hess f = 0` in coordinates.

6. **Independence of the chart.** `soliton_pullback` demonstrates that the equation can be transferred from one map to another: if `Ric[g] + Hess[g] f = 0` is at point `ψ x`, then `Ric[ψ*g] + Hess[ψ*g](f∘ψ) = 0` is at point `x`. Therefore, the phrase “in the polar map” no longer refers to the selection of coordinates.

A single Cartesian chart covers the constructed model on `ℝⁿ`, including the tip. A Householder reflection transports the curvature calculation from the axis to every point. The structure `BryantSolitonData` packages the normalized profile, the reconstructed metric, its nonflatness and its complete distance (section 4).

### How the two parts fit together

Part II gives the equation and Part I gives a solution with the required behavior. For each of the four dimensions, that profile reconstructs a metric on all of `ℝⁿ`. It is regular at the tip, positive definite, complete and satisfies the steady gradient Ricci soliton equation everywhere. The profile is unique on the whole half-line among competitors satisfying `profile_unique` (section 1). `soliton_pullback` transports the equation to every other chart. A single global chart covers the manifold.

## 1. Final theorem

The geometric existence theorem `exists_bryantSolitonData` constructs a `BryantSolitonData n` for each of `n = 3, 4, 5, 6`. It includes the profile, the reconstructed metric, nonflatness and completeness of the induced distance. The scalar theorem `solitonBounds` supplies the profile used in this construction.

For each dimension `n = 3, 4, 5, 6`, the theorem `solitonBounds` has been proven for `Generated/ScalarChainAssemblyChunks/N{n}/Main.lean`. In its formulation, there isn’t a single generated structure at all—only the equation itself, the intervals, and the numerical constants.

```text
∃ h p : ℝ → ℝ,
  h 0 = 1 ∧
  p 0 = normalizedTipSlope n ∧
  HasDerivAt h (normalizedTipSlope n) 0 ∧
  (∃ δ > 0, ∀ ξ ∈ Icc 0 δ, h ξ = tipAnalyticSolution n (normalizedTipSlope n) ξ) ∧
  ContinuousOn h (Ici 0) ∧
  (∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ) ∧
  (∀ ξ, 0 < ξ → ∃ q : ℝ,
    HasDerivAt p q ξ ∧ familyResidual n ξ (h ξ) (p ξ) q = 0) ∧
  (∀ ξ, 0 < ξ →
    0 < h ξ ∧ p ξ ≤ 0 ∧ bryantFirstIntegral n ξ (h ξ) (p ξ) = 1) ∧
  Tendsto h atTop (nhds 0) ∧
  Tendsto (fun ξ => ξ * p ξ) atTop (nhds 0) ∧
  Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1) ∧
  (∀ u v : ℝ → ℝ,
     ContinuousOn u (Icc 0 400) →
     (∀ ξ ∈ Ioo 0 400, HasDerivWithinAt u (v ξ) (Ici ξ) ξ) →
     (∀ ξ ∈ Ioo 0 400, 0 < u ξ ∧ v ξ ≤ 0 ∧ bryantFirstIntegral n ξ (u ξ) (v ξ) = 1) →
     u 0 = 1 →
     (∀ ξ ∈ Icc 0 400, u ξ = h ξ) ∧
     (∀ ξ ∈ Ioo 0 400, v ξ = p ξ)) ∧
  (∀ ξ ∈ Icc 0 400, 1/500 ≤ h ξ) ∧
  (∀ ξ ∈ Ico (1/1000) 400, p ξ ≤ -1/1000000)
```

There exist functions `h` and `p`, the soliton profile and its slope, with the following properties.

1. **Tip and equation.** The profile satisfies `h(0) = 1` and `h′(0) = p(0) = normalizedTipSlope n = −(n−2)²/(n(n−1))`. On a right neighborhood of zero it agrees with the analytic tip solution. For every `ξ > 0`, `h′ = p`, the pair satisfies the second-order equation, and `h > 0`, `p ≤ 0`, `I = 1`.
2. **Asymptotics.** As `ξ → ∞`, the limits are `h → 0`, `ξ·h → 1` and `ξ·p → 0`.
3. **Uniqueness on the certified interval.** A continuous competitor `u` with `u(0) = 1` agrees with `h` on `[0,400]` if its right derivative `v` satisfies `u > 0`, `v ≤ 0` and `I(u,v) = 1` on `(0,400)`. Its slope `v` then agrees with `p` throughout `(0,400)`.
4. **Quantitative bounds.** Throughout `[0,400]`, `h(ξ) ≥ 1/500`. Throughout `[1/1000,400)`, `p(ξ) ≤ −10⁻⁶`. These rounded bounds follow from the cellwise margins for `h` and `−p`, whose minima on the applicable cells are about `2.5·10⁻³` and `3·10⁻⁶`, respectively.

The slope bound starts at `1/1000`, beyond the right edge of the singular tip cell at approximately `10⁻⁴`. The tip cell has `pMargin = 0`.

All four `solitonBounds` pass `KERNEL_AXIOMS_CHECK --trust=0` and depend only on `propext`, `Classical.choice` and `Quot.sound`. The chain contains neither `sorry` nor `native_decide` nor any project axiom.

Stage 6 (5 September 2026) added two facts about every `d : BryantSolitonData n` to the geometric statement.

- **Uniqueness on the half-line.** `BryantSolitonData.profile_unique` applies to a continuous physical solution `u` with `u(0) = 1`, `u > 0`, `u′ ≤ 0` and `I = 1` on `(0,∞)`. If it solves the second-order equation there, then `u = d.h` on `[0,∞)` and `u′ = d.p` on `(0,∞)`. Beyond the certified interval the proof uses local uniqueness of the phase system in compact boxes with positive height.
- **Curvature** (`BryantSolitonData.curved`, `ricci_ne_zero`). At the point on the axis of radius `r₀` with `reconInv h r₀ = 1`, the tangential Ricci component equals `−2F₁√A√h ≠ 0`. This detects curvature in the Ricci tensor itself, beyond nonflatness of a metric coefficient. R2 strengthens the conclusion to `Ric > 0` everywhere, as detailed below.

Stage R1 (5 September 2026) proves uniqueness of the geometry of two `BryantSolitonData N` (`BryantSolitonUniqueness`). `metric_eq` and `distance_eq` give equality of metrics and distances at every point. `potential_eq` shows that the difference of the potentials equals `d₁.Fp 0-d₂.Fp 0`. Theorem `unique` combines these conclusions and `BryantSpace.isometryEquiv` gives the isometry that acts identically in coordinates. The comparison uses coefficients on `[0,∞)`. The metric does not use their extensions to negative arguments. R5 derives the certified profile for an explicit geometric class. Removing the extra competitor assumptions was a separate step.

## 2. Components of the proof

The equation has second order, `familyResidual n ξ h hξ hξξ = 0`, that is,

```text
2 ξ² h hξξ = (n−2) h (h−1) + ξ hξ (ξ hξ − (n−2)).
```

The proof has four parts.

### 2.1. Analytic core

`TipAnalytic` constructs a precise solution through the singular point `ξ = 0`, which serves as a convergent power series. `TipUniqueness` shows that this solution is the only classical `C²`-solution. `GlobalPhysicalContinuation` combines the finite horizons into a single precise trajectory along the entire positive semi-axis. `BryantTailAsymptotics` provides the tail limits of this solution. This layer does not depend on any numerical data.

### 2.2. Scalar reduction

At level `I = 1`, under `h > 0`, `ξ > 0` and `p ≤ 0`, the height uniquely determines the slope,

```text
p = unitFirstIntegralSlope n ξ h = ((n−2) + h − √R) / ξ,
R = (n−2)² ξ h + (n−1) h (h + (n−2)),
```

The formula reduces the two-dimensional phase system to a scalar equation for `h`. Near the tip, the full phase field has a large Lipschitz bound, and the standard max-norm Grönwall test closed 0 of 40 budgets. On the certified scalar cells, the derivative of the scalar field with respect to `h` is negative. This gives a one-sided contraction estimate for the propagation of height errors.

### 2.3. Numerical certificates

The external interval pattern (MPFI, 256 bits) is reproduced by the pinned Docker script. This provides a frozen schema and precise rational compression certificates for the `1 281` cells, across a total of four dimensions. Each dimension’s sequence covers the `[0,400]` cells. Within the kernel, the structure of the cells, energy recursiveness, strict `h` margins for all cells, and strict `p` margins for the `1 277` cells outside the tips are checked. Additionally, the connectivity between adjacent cells is also verified.

Three families were generated on this basis, totaling 254 modules.

| Family | Size | Result |
| --- | --- | --- |
| `DyadicTubeWitnessChunks` | 82 chunks, 1 277 cells | `ScalarAtlasCellData` each cell: three kernel-`rfl` Boolean certificates (`h`, `hXi`, `invariantError`) in `2⁻⁹⁶` fixed-point arithmetic |
| `DyadicJumpWitnessChunks` | 82 chunks, 1 273 knots | `hjump` at every interior knot: the atlas jump is at most the recorded `enteringJump` |
| `ScalarChainAssemblyChunks` | 90 modules | chain index functions, knot wrappers, `chainFor`, `atlasShadowing`, `solitonBounds` |

Also `DyadicTipWitness`, the four initial cells and their knots.

The kernel evaluates the certificate checks on the integer mantissas in the generated Lean sources. Splitting the computation into chunks keeps the compiled object files on the scale of megabytes.

### 2.4. Assembly

`ScalarTubeBootstrap` uses a continuation argument to keep the solution inside the certified tube on each regular cell. `ScalarTipBootstrap` passes to the limit `s → 0⁺` on the singular initial cell, using that both heights equal `1` at the tip. `ScalarSlopeLipschitz` bounds variation of the scalar field in `h` using the identity below.

```text
A² − 4R = (m²ξ + (n−1)m)² + 4hm(m²ξ + (n−1)h + (n−1)m),  m = n−2,
```

giving `2√R ≤ ∂R/∂h`. `ScalarPhysicalViability` turns the bound on the height of the tube into a slope estimate, `ScalarChainUniqueness` gives uniqueness, and `ScalarTipChain` assembles the argument.

## 3. Scope of the kernel checks

`TRUST_BOUNDARY.md` describes the trust boundary in detail.

MPFI and MPFR produce the interval data externally. The external checks also cover construction of the boxes, file I/O, gzip and SHA-256. Runs at precisions 128, 256 and 384 produced byte-identical CSV data. A separate p96 replay checked 103,016 primary rectangles and 169,513 boundary rectangles.

Lean reads the rational literals from its source files and checks the deductions from those literals. Their provenance identifies the atlas used to construct the solution. The conclusion `solitonBounds` is stated directly in terms of the ODE.

Three aspects of verification have a separate scope.

- Full `RowsSound` concerns all 103,016 primary rows. The recorded extrapolation was about 858 CPU-hours and 599 GiB of `.olean` files. The scalar construction uses 1,281 selected rows.
- `CenteredBoundaryCompatible` concerns 169,513 boundary cases. The scalar construction selects an atlas row on each cell and bounds jumps at the knots by `enteringJump`.
- The external reproduction scripts handle the filesystem, gzip and SHA-256.

## 4. Scope

The profile theorems apply in dimensions 3 through 6. The numerical height and slope bounds cover the stated subintervals of `[0,400]`. The analytic tip statement and tail limits extend beyond those numerical estimates. Uniqueness on the full half-line uses the second-order hypotheses in section 1.

For each `ξ > 0`, the public theorem gives `h′(ξ) = p(ξ)` and a derivative `q = p′(ξ)` satisfying `familyResidual n ξ (h ξ) (p ξ) q = 0`.

The connection with geometry is divided into two halves, and they are in different states. `SolitonReduction.lean` proves the first case: the system of rotationally symmetric stationary gradients – the radial `f'' = (n−1)φ''/φ` and spherical `−φφ'' − (n−2)(φ'²−1) + φφ'f' = 0` – under substitution with `ξ = φ²` and `h = (φ')²` reduces to `familyResidual = 0`. This is a polynomial identity, which is verified by `ring`. The substitution also explains the boundary conditions: at the tip `φ ~ r`, it gives `ξ→0` and `h→1`. At the endpoints, it gives `φ ~ √(2r)` and `ξ·h→1`.

The second half states that these two components are indeed `Ric + Hess f = 0` for the metric `dr² + φ²g_{Sⁿ⁻¹}`–**now also checked by the kernel**. This applies to all four certified dimensions.

`CoordinateCurvature.lean` constructs the Levi-Civita connection and the Riemann and Ricci tensors of a matrix-valued metric on a coordinate domain. The Koszul characterization `christoffel_unique` identifies the unique torsion-free metric-compatible connection. The theorem `riemann_eq_commutator` computes curvature as the commutator of covariant derivatives on coordinate vector fields. The unit round sphere calculations in Part II check the Ricci contraction convention.

Next, `Generated/WarpedCurvature/N3..N6` is considered to be equivalent to `Ric + Hess f` for `dr² + φ(r)² g_{Sⁿ⁻¹}`. It also corresponds to an arbitrary twice-differentiable `φ`, and it’s also considered a radial potential. The result is exactly the same as the two components mentioned above. All non-diagonal components are zero. `WarpedSolitonComponents` completes the sequence: from `Ric + Hess f = 0` in the map, we get `familyResidual = 0`.

**Covariance has been proved.** The classical derivation of the transformation law is replaced by a verification process: candidate `Γ̃^k_ij = (J⁻¹)^k_c (Γ[g]^c_ab J^a_i J^b_j + ∂_i∂_j ψ^c)` is examined to ensure its symmetry and metric compatibility with the derived metric; subsequently, `christoffel_unique` is used to obtain `Γ[ψ*g] = Γ̃`—for this purpose, characteristic theorems were formulated and proven. A multivariate chain rule `pderiv_comp` was required; this rule allows differentiation along a coordinate line, while its combination with `ψ` leads to the desired outcome. Further algebraic manipulations reveal that `J·J⁻¹ = 1` is constant, hence `∂J⁻¹` can be expressed in terms of `∂J`. The entire combination of `∂Γ̃ + Γ̃Γ̃` is multiplied by a common factor `J⁻¹`; after antisymmetrization, the resulting expression is identified with the Riemann tensor. The terms of `Γ·∂J` are then paired and cancelled out, and symmetry of the mixed partial derivatives of `ψ` follows from Clairaut’s theorem.

`CovarianceTransfer` shifts this responsibility from the candidate to the actual metric itself. Hypotheses are needed at all points, not just one point. Within `riemann`, identification should be done under the symbol “derivative”.

```text
Ric[ψ*g]_σν       = ∑_{a,b} Ric[g]_{ba} J^a_ν J^b_σ
Hess[ψ*g](f∘ψ)_ij = ∑_{a,b} Hess[g] f_ab J^a_i J^b_j
```

and `soliton_pullback`, transport of the equation itself. The cancellation for the Hessian is simpler than for curvature: the two `∂J` terms agree term by term, without using equality of mixed partials.

**The transfer has mathematical content.** The preceding conditional theorems alone do not realize their hypotheses when the second derivative of `ψ` is nonzero. Its inhomogeneous term is what makes the transformation law substantive. `CovarianceWitness` gives an explicit example using the shear `ψ(x) = (x₀ + x₁², x₁)` of the flat plane. The kernel checks all hypotheses, including that the proposed Jacobian differentiates `ψ` along coordinate lines. It gives `Γ[ψ*g]^0₁₁ = 2` at every point while `Ric[ψ*g] = 0`. The connection is nonzero and the curvature vanishes, with the vanishing identities derived from covariance.

**A Cartesian chart through the tip.** The constructed Bryant metric is defined on `ℝⁿ`. The single global chart in `CartesianChart` expresses it in terms of two radial coefficients.

```text
g_ij(x) = A(|x|²)·δ_ij + B(|x|²)·x_i x_j,    A(s) + s·B(s) = 1
```

The normalization makes `r = |x|` the radial arclength and simplifies the inverse metric to `(δ − B·x xᵀ)/A` when `A ≠ 0`. At the origin, `A(0) = 1` gives `g(0) = δ`. Expressing the regular coefficients as functions of `s = r²` yields a chart that extends through the tip.

Orthogonal maps are isometries of this metric. Their `PullbackData` is straightforward to compute because a linear map has constant Jacobian and every term with `∂J` vanishes. Thus `soliton_ortho_transfer` transports the equation from a point to its orthogonal image, reducing the problem on all of `ℝⁿ` to **on a single axis**, where the metric is again diagonal.

**The kernel checks the axial calculation**, in a single theorem for every dimension. `CartesianAxis` gives the closed form `Γᵏᵢⱼ = P·(xᵢδⱼₖ + xⱼδᵢₖ) + Q·δᵢⱼxₖ + R·xᵢxⱼxₖ` of the connection and computes all components of `Ric + Hess F` on the axis: radial, tangential and vanishing off-diagonal terms. The dimension enters only through lemmas for splitting sums. `CartesianBridge` identifies `φ·E₀₀` and `t²·E₁₁` with the same two residuals as in polar coordinates. Finally `familyResidual_of_cartesianSoliton` derives `familyResidual N ξ h dh ddh = 0` from `Ric + Hess f = 0` at an axial point. The polar and Cartesian charts yield the same ODE, and the Cartesian chart is regular at the tip.

**From the axis to every point.** The theorem `soliton_global_of_axis` transports the soliton equation to `x` using a Householder reflection with normal `x − |x|e_z`. The reflection sends `x` to `|x|e_z` and preserves the metric. For fixed `x`, its matrix is constant during the curvature calculation. When the normal vanishes, the formula gives the identity, including at the origin.

The converse construction starts with the scalar solution and reconstructs a metric and potential on all of `ℝⁿ`.

- `CartesianConverse` proves `soliton_everywhere_of_residuals`. If the two warped-product residuals vanish for all `t ≠ 0`, the soliton equation holds throughout `ℝⁿ`. Continuity extends it to the origin.
- `CartesianCoefficients` (`CoefficientData`, `soliton_everywhere_of_profileData`): The correlation coefficients are determined as partial derivatives of the primary data `A, A₁, A₂, B, B₁, B₂`. All hypotheses regarding them are discarded once and for all. The data related to metrics, potential, and the seven obligations remain unchanged, without any division into profiles.
- `ConverseReduction`: Potential – no additional data. The spherical equation is interpreted as defining `f′`, while the radial equation is interpreted as defining `f″ = (n−1)h′`. With these definitions, both residua are zero. Their consistency along the radius is exactly `familyResidual = 0`, through the connection `(ξ′)² = 4ξh`.
- `ReconstructionRadius` and `ReconstructionInverse` define the radial arclength `r(ξ) = ∫₀^ξ dη/(2√(η·h(η)))`. Comparison with `η^(−1/2)` gives convergence at the tip. The function is strictly increasing, continuous at the tip and unbounded by the tail limit `ξh → 1`. Its inverse `ξ(r)` satisfies `ξ′ = 2√(ξ·h)` for `r > 0`.
- `ReconstructionConsistency`: `Xd = 2√(ξh)` is differentiable by itself. `(Xd)′ = 2(h + ξh′)` The consistency lemma holds along the reconstructed radius, under the condition `familyResidual = 0`.
- `AnalyticTools`, `ReconstructionTip` (`exists_tip_expansion`). Near the tip, `ξ(r) = r²·W(r²)` with `W` analytic at zero and `W 0 = 1`, for `3 ≤ n ≤ 6`. The germ from Part I is analytic. Substitution of `η = ζ²` gives an odd analytic primitive whose local analytic inverse is `√(ξ(r))`. Its square is even and therefore analytic in `r²`, and `dslope` divides out the double zero. The three general lemmas concern analyticity of `√` at a positive point, analyticity of a primitive, and representation of an even analytic function as an analytic function of the square.

- `GlueTools` and `ReconstructionCoefficients` construct the coefficients on the entire real line. Away from the tip, `A(s) = ξ(√s)/s`. Near zero, `A = W`. An exponential extension matches the value and first two derivatives at a negative cutoff and keeps `A` positive. The definition of `B` uses `(1−A)/s` for `s ≠ 0` and `−dslope W 0` at zero. The exported identities include `A + sA′ = √A·√h` and `2s²A″ = sAp + h − 5√A√h + 4A`.
- `ReconstructionPotential` (Stage D7): The slope of the potential is determined by a spherical equation. Its derivative is a consistency lemma. In the Cartesian variable, the pieces are glued together into C¹. `Fp` is primitive, while `F₂` is continuous.
- `ReconstructionCapstone` (stage D8). **`exists_bryantCartesianSoliton`** states that for each of the four dimensions there is `A, B, Fp` with `A 0 = 1`, `A > 0` and `A + sB = 1` such that `Ric + Hess F = 0` at every point of `ℝⁿ`, including the tip. Four relations imply all seven obligations: two structural relations for `A`, the normalization and its derivative. Reverse reduction then gives the two warped-product residuals.

And thus, the constructive approach is completed: the solution to half of the ODE problem gives a true metric for all `ℝⁿ`. It’s not just an equation related to the profile.

- `CartesianPositive` proves positive definiteness of `A·|v|² + B·⟨x,v⟩²`. For `v ≠ 0` and `B ≥ 0`, the first term is positive and the second nonnegative. For `B < 0`, Cauchy–Schwarz bounds the form below by `(A + |x|²B)·|v|² = |v|²`.

- `CartesianComplete` and `BryantSolitonMetric` give a radial length bound. Away from the origin, the quadratic form splits into `⟨x,v⟩²/|x|² + A·(|v|² − ⟨x,v⟩²/|x|²)`. Cauchy–Schwarz makes the second term nonnegative. Integration gives `length_g(γ) ≥ |γ(b)| − |γ(a)|`, so any path escaping to infinity has infinite length. The predicate `BryantCartesianSolitonMetric` includes regularity at the tip, positive definiteness, the soliton equation and this length bound in all four dimensions.

- `CartesianRiemannian`, `CartesianPathLength`, `CartesianDistance`: **completeness is proved**. The previous claim that the Mathlib library did not contain a Riemann distance function was incorrect: in `Mathlib/Geometry/Manifold/Riemannian/`, there are definitions for path length, distance as the infimum of path lengths `C¹`, and the triangle inequality related to these concepts. What was missing was merely a theorem proving their completeness. Three things have now been established: a bridge connecting the matrix field of coefficients in `RiemannianMetric` with the tangent bundle; a correspondence between Mathlib’s Lebesgue integral and our interval integral; and finally, the proof of completeness itself. The Cauchy sequence associated with these concepts is bounded above by a radial estimate, and by the Heine-Borel theorem, it has a converging subsequence. Additionally, the axioms of metric space theory and the identification of distance with the infimum of path lengths were added to ensure that the concept of distance remains well-defined. The caveat “a curve does not pass through a tip” was removed through the regularization in `√(|x|²+ε²)`.

The geometric construction passes the Riemannian metric explicitly to its theorems and uses `cartPathInf` for distance. This keeps the tangent bundle's ambient sup norm distinct from the norm induced by the metric. An independent calculation in `StereographicChart` recovers `Ric = g` for the unit two-sphere in stereographic coordinates. The script `scripts/audit_warped_soliton_reduction.py` checks the warped-product calculation with a computer algebra system.

**A single public object** (4 in September 2026, `BryantSolitonComplete`). The predicate `BryantCartesianSolitonMetric` and the conclusion `exists_bryantCartesianSoliton` consist of `A 0 = 1`, `A > 0`, normalization, positive definiteness, the soliton equation, and an estimation of length; all six elements are also present in the flat spaces `A ≡ 1`, `B ≡ 0`, `Fp ≡ 0`, so they alone do not determine the object in question. What actually determines the object is its structure `BryantSolitonData N`: the profile `(h,p)` of the first half of the object (`NormalizedBryantProfile`), the reconstruction relationships `reconInv h t = t²·A(t²)` and `2t·F1(t²) = reconSlope`, the metric that incorporates the soliton equation at all points, the non-degeneracy of the structure `∃ s, A s ≠ 1` (under `A ≡ 1`, the first structural relationship would result in `h ≡ 1` being located opposite the tail of the object `h → 0`), and finally the distance `cartPathInf` along with axioms relating to finiteness, separability, radial distribution, and completeness. The separability is proven by the first exit from the sphere along the `C¹` path around the starting point. Below this point, there is a lower evaluation of the eigenvalues of the map. The length of `√m·ρ` dominates. `exists_bryantSolitonData` constructs a structure for `n = 3,4,5,6`. `flat_not_bryantSolitonData` acts as a negative control in the core. `BryantSpace N d` and `ℝⁿ` have this distance as their full `EMetricSpace`. Details and controls are represented by `TRUST_BOUNDARY.md`. Point 75

## 5. How to verify the result

```powershell
.\run_verification.ps1
```

The script timestamps its sections. It supports `-From`/`-Skip` for a partial run, `-Profile static` for checks without Lean, `-MaxThreads` and a free-memory check. It runs external audits and `--check` for all generators, including determinism of the three dyadic families. It compares five `#print axioms` files with the `claims.json` registry, checks module coverage, builds the chunk families in batches, then runs `lake build`, `AXLE_CHECK` and verification files under `--trust=0` with the exact axiom allowlist `{propext, Classical.choice, Quot.sound}` for all 443 post-R3 registry entries (`external/AXIOM_AUDIT.json`). It also scans for `sorry`/`admit`/`axiom` and runs interpreted `Main`. Option `-NegativeControls` adds 91 negative controls (`negative/manifest.json`). The kernel must reject the mutated statements and accept the flat witness for the old predicate (`docs/GATE_AUDITS.md`).

The historical run on Windows Server 2025 used 48 cores, 256 GB of RAM and `LEAN_NUM_THREADS=20`. With a warm cache it took about 80 minutes, or 89 minutes with negative controls. The 5 September 2026 Stage 6 run has a [verification record](../external/GATE_RECEIPT_20260905_stage6.json). Large generated families were built in batches to limit memory use.

## R2: strict sign estimates and positive curvature

For `N = 3, 4, 5, 6`, the theorems `strict_signs`, `sectional_curvature_pos` and `ricci_pos` show that `0 < h < 1` and `p < 0` for `ξ > 0`, that every tangent two-plane has positive sectional curvature, and that Ricci curvature is positive at every point, including the tip. The derivation uses the scale relation `h′(0) = 3A′(0)`. [Proof and verification](POSITIVE_CURVATURE.md)

The integration gate R2 in Windows: **PASS**, 2026-09-06T15:47:34+03:00 — 2026-09-06T15:58:41+03:00, 667.1. The library, AXLE_CHECK, all 413 records are under `--trust=0`. Main, 81/81 control, and 32/32 basic modules have been processed. All 13 new controls have been rejected. There are no new warnings (1973 remains in its original position). There are no errors; the input images match up, `gate=0`, `summary=0`. Run ID: `65916d1d-18ef-4e98-8006-b9e28182b6fc`. This is a partial execution; the final acceptance is stored separately in `.lake/r2-full/GATE_RECEIPT.json`.

Integration acceptance for R3 in Windows: **PASS**, 2026-09-06T22:45:16+03:00 — 2026-09-06T22:57:05+03:00, 709.5. The library, AXLE_CHECK, 443/443 records of audit axioms under `--trust=0`, Main, 91/91 controls, and 37/37 basic modules have been processed. All 10 new controls have been rejected. There are no errors or new warnings (1973 remains in its original position). The inputs have not changed. Run ID: `4720aee7-39f9-4853-98f2-a9d6e02ea916`. This is a partial execution; full acceptance will be handled by a separate `.lake/r3-full/GATE_RECEIPT.json` with `gate.release_pass=true`.
