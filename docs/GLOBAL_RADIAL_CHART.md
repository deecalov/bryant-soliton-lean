# R11. A global radial chart and classification of an ordinary soliton

## The R11 result

R11 completes the coefficient and geometric steps required for R7. Smooth even profiles give C∞- regularity in s=r² on [0,∞), together with two-sided representatives A∈C³, B∈C² and F∈C² sufficient for R7. A is positive throughout R, A(0)=1, A+sB=1; 2A′(0)=a″(0), B(0)=−A′(0). The coefficients and potential agree with the original normal-coordinate tensors. The geometric Ric+Hess f=0 transfers without any extra certificate.

`ordinary_rotational_solitons_unique` compares any two given manifolds in N=3–6 by a C∞- diffeomorphism H, H(tip₂)=tip₁, H* g₁=c² g₂, c>0, f₁∘H=f₂+const. The constant is f₁(tip₁)−f₂(tip₂). In every N≥3, the variant `ordinary_rotational_solitons_homothetic` requires a certified d of type BryantSolitonData N. The scale is free. Positive Ricci curvature in one unit direction at the tip selects the branch. The other assumptions are completeness, connectedness, a smooth Riemannian metric, the ordinary soliton equation, standard rotational isometries fixing the tip and an invariant potential. The proof derives the chart, regular coefficients, Gauss identity, rank, global signs and convexity.

The bilateral continuations with s<0 are necessary for the interface of derivatives. Their values are not classified. The distances between paths in coordinates are scaled according to R7. `IntrinsicSolitonHomothetic` formalizes the diffeomorphism, the original metric forms, and the potential. There isn’t a separate statement regarding `dist` on M here.

This stage passed the native integration check `.lake/r11-ordinary-homothety-20261102/R11_ACCEPTANCE.json`. Each historical verification record refers to its own snapshot. The check did not run the full Windows verification, replay the entire earlier umbrella module in the kernel or settle the independent family of MPFI obligations.

---

## Earlier stages and the questions open at the time

# R8. Constructing a global radial chart from the geometry

Rotational symmetry is maintained as specified by the user. The theorem `StandardRotationalGeometry.exists_global_radial_chart` is implemented: the geometric normal data yields a global diffeomorphism `(Fin N → ℝ) ≃ₘ M`, not just a bijection or a local map.

**Precise scope** is a conditional theorem for a explicit bundle of normal geometries. The bundle has not yet been constructed from just standard axioms for a fully rotational-symmetric Riemann soliton. Therefore, the assumption of a global map in R7 is not yet satisfied for this broader class of cases. The new theorem provides an important part of such a transition.

## Geometric input

M – a connected Hausdorff-like manifold with no boundaries, featuring the model `ℝ^N`. The technical condition `CompactlyCoherentSpace M` is satisfied, especially for locally compact Hausdorff-like manifolds. Requirements:

1. It’s a smooth, normal mapping `normal : ℝ^N → M`, defined on all initial vectors. It also has `normal 0 = tip`. And it has **no inverse map supplied** as well. The global domain of definition represents a complete normal family. The derivation from the metric completeness here isn’t formalized.
2. An undeveloped differential only exists at the apex of the structure. This is a common local condition for normal coordinates.
3. Witnesses to the rotational symmetry: equivariance `normal`, invariance of the potential and metric form under orthogonal matrices. There is no global radial parametrization of M under these conditions.
4. Infinitesimal orbital mappings. Outside the tip, the dimension of the orbit is equal to N−1. Deriving the equivalence of the equi-variance connects the initial angular orbit with the orbit in M.
5. Gauss’s theorem for the Riemann form G and the derivative L of a normal mapping:

   ```
   G_(normal x)(L_x x, L_x w) = Σ_i x_i*w_i.
   ```

6. The continuous invariant potential U. On one axis, its first two true derivatives are given: `u'=v`, `v'=a`, `v(0)=0`, `a(r)>0`, with r>0. For steady-state conditions, `Ric+Hess F=0` corresponds to — U=−F. The positivity of its radial Hessian should be proven from the geometry of a specific soliton. This positivity is not proven based solely on completeness and symmetry in this module.

No global injectivity, surjectivity, properness, existence of a reverse map, absence of coincident points, or a pre-defined form for the coefficients A and B are assumed. Local commutativity is also derived, and it does not constitute a field of the resulting `StandardRotationalGeometry`.

## Proof dependencies

`RadialRotationAlgebra` demonstrates that for a typical cosymmetric matrix operation: the angular orbit of the non-zero vector is its orthogonal complement, and it has a dimension of N−1. These properties do not require any separate assumptions in the final package.

`RadialOrbitRank` uses `L ∘ A = B`, and the equality of the ranks of the two orbits holds: the cores A and B coincide. If `L w=0`, then the Gauss identity places w in the angular space. The equality of the cores gives w=0. In this way, the nondegeneracy of the normal derivative is satisfied at all points.

`RadialManifoldInverse` transfers the usual theorem about the inverse function through the local maps M. Local invertibility is achieved, and after global bijectivity, the smoothness of the global inverse function is also ensured. The completed version of this step, as marked in `LocalDiffeomorph.lean`, is also marked as TODO. Therefore, a separate proof is provided here.

`RadialPotentialGrowth` indicates a strict monotony in the values of u and v, along with a linear evaluation of `u(r) ≥ c*r−C`, c>0. The correctness of the growth is not determined by any assumptions. Haushofer’s rotations allow the angular formula of potential to be applied to any initial vector.

`RadialProperness` results in the compactness of the prototypes of compact sets, based on this evaluation. Therefore, the normed mapping is closed. The strict monotonicity of the potential proves that the tip layer consists solely of the zero vector.

`RadialGlobalInverse` demonstrates the general topological step: in a closed local homomorphism, the set of values with a unique image is both open and closed. The connectivity of M and the unique image of the tip give rise to the uniqueness of the image at each point, including the existence of such images.

The resulting map is equal to the original normal mapping. It preserves the tip and equivalency properties. The potential in this map is radial in nature. Gauss’ theorem gives the length of the radial unit vector outside the tip.

## Nonemptiness and verification

`RadialChartWitness` constructs a specific Euclidean example for any positive dimension. The resulting graph is identical to itself. This serves as evidence of the compatibility of the geometric package. **not** represents a new steady-state solution with potential −|x|². However, this does not hold for all the original assumptions regarding steady-state solutions.

The modules are tested using the native Linux Lean `--trust=0` through `gpu-ssh`. The declarations are included in the overall registry of axioms. The checks for T113–T120 ensure that the layer is unique, that there is a strict sign of Hessiana, that the direction of growth is correct, that the ranks are equal, that there is a angular dimension, that there is an argument for radial potential, that there is a single radial length, and that the derivatives are consistent. The checks for qualifications are located in `.lake/r8-global-chart-20261101/`. The full release-gate and full fresh replay of all imports are separate checks. The previous acceptance of new sources by R7 is not carried over.

## Remaining steps for the original class of manifolds

It is necessary to construct exactly this package from ordinary Riemann data: a global smooth family of normal geodetic norms, Gauss’ identity, orbital rank outside the tip, and a positive radial Hessian potential. Then, it is necessary to obtain the initial coefficients of jets and to transfer the tensor equation to the constructed map, in order to apply R7. These requirements are not replaced by new axioms, and they are not considered to be closed.

## R9. Constructing geodesics and part of the certificates

The original geodetic layer has been added, without any assumptions about the normal map.

- `CoordinateGeodesic` calculates the acceleration from the Levi-Civita symbols of the metric. Based on the smoothness of the metric and the inverse matrix, local geodetic measurements can be constructed for any initial data. This leads to a unified continuous family of measures over the entire interval, for all nearby initial positions and velocities.
- `CoordinateGeodesicPotential` differentiates the original potential along the actual geodetic line. From `Ric + Hess F = 0`, `(−F ∘ γ)″ = Ric(γ′, γ′)` is derived.
- `CoordinateGeodesicEnergy` indicates the preservation of the metric speed over the interval of existence, from proven compatibility with the connectivity metric.
- `RadialTipCritical` outputs `dU(tip)=0` directly onto the manifold, in terms of the invariance of U and the central reflection in the tangent representation. No normal family is required for this.
- `RadialGeodesicProfile` calculates the first two jets of the radial potential. The criticality is derived from the reflection, while the second derivative is obtained from the soliton equation. The positivity of Ricci along the geodesical path remains as an input.
- `RadialGeodesicEndpoint` On a complete Riemann manifold, the existence of a limit of positions occurs at a finite time.

**The complete task assigned to the user remains open.** Until a global smooth dependence of the geodesics on the initial vector has been established, the continuation of the velocity vector to its final state, the global exponential map, Gauss’s identity, and the properties of the geometric orbits derived from the initial isotropic action remain unproven. Similarly, the positive radial Ricci curvature in the initial non-flat soliton branch has not been obtained. The smoothness of the family of solutions based on the initial conditions does not necessarily follow from the continuity properties established here. Moreover, the coordinate geodesics still need to be aligned between the local maps corresponding to different values of M. Therefore, the assumption `RotationalNormalData` in R8 and the global map proposed by the competitor in R7 have not yet been verified.

The R9 check was a separate native Linux integration via `gpu-ssh`. `.lake/r9-normal-family-20261101/` states its scope and the full problem then open. The R8 records remain available.

## R10. Deriving the normal-coordinate certificates from the original geometry

The geodesic obligations from the historical R9 section are now derived. `RadialOrdinaryTipBranch` imports velocity continuation, global existence, joint smoothness of the flow and normal family, first variation and the Gauss identity, equivariance under isometries, the radial Gram metric, local transport of Ricci/Hess and extraction of both ODEs. The spherical equation rules out a first angular zero before construction of the inverse chart. Consequently the differential of the normal chart is invertible everywhere without a principal-rank assumption. The proof computes the rank of the orbit using exp(K−Kᵀ).

For a(r)=G(r e_z)(e_a,e_a), a≠z, the smoothness along the usual direction r and the evenness are determined. The curvature profile continues up to the tip through dslope(a′,0), with the value 3a″(0)/2. It is not assumed that the regularity of a(sqrt s) as a function of s is regular at zero. From a″(0)<0, the ODEs yield definite signs; Ric>0 also yields definite signs. The actual Ricci smoothness and isotropy complete the tip. This branch is equivalent to Ric>0 in one direction along the tip. The positive Ricci potential on all M is determined after the global analysis. The potential −f results in a definite radial convexity and linear growth.

Normal inputs: N≥3, a complete connected smooth Riemannian manifold M, Ric+Hess f=0. Rotational isometries with a fixed tip and a standard tangent action. Invariance under f, and a specified local branch choice. It’s a complete normal family. Gaussian, rank, global Ricci signature, concavity, and the graph do not constitute inputs. `standardGeometry_of_positive_tip` constructs the entire previous package StandardRotationalGeometry. `globalNormalChart` constructs the diffeomorphism.

The remaining R7 step at this stage was to obtain suitable regular s-coefficients near the tip for UnscaledGeometricSoliton. Classification of ordinary solitons up to homothety still depended on that step. The historical R9/R8 records are retained. The R10 integration record has its own source digest and covers a narrower check than the full Windows verification.
