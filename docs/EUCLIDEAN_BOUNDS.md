# Complex Euclidean PDE and uniform bounds for the original metrics

Update of 10 November. [uniform W₆²˒¹- estimate for the original family](CGH_COMMON_WP21.md) discharges the coordinate and coefficient hypotheses of the earlier results.

Update. [CGH section](CGH_VECTORS.md) proves transport of the original fields, the source and PDE, and identifies the native and standard bases. At the time, assembling the local coefficient data on a common cylinder from bounds for gSeqExt and PDE on SourceDomain remained open. The earlier results and their original verification record are retained below.

The 17 new Lean modules contain 36 theorems and 16 definitions. They derive a complex Euclidean formulation for the normalized field and uniform spatial C²/ time bounds on the metrics of the normalized sequence. The original soliton class requires no additional analytic certificates.

## Complex formulation

`EuclideanModelCoordinates` clearly constructs a continuous linear isomorphism from Euclidean space into `Model 3` with a maximum norm. The orthonormal basis bᵢ transforms into standard coordinate vectors eᵢ. The spatial-time substitution is of the following form:

\[
 (t,y)=(\tau,y_0)+L_b z.
\]

`ComplexCoordinateDifferentiation` and `SpaceTimePartialDerivatives` prove that the actual derivatives of Frees of the first and second orders are identical to the time derivative. The change in norms does not lead to an identification of the types. `RealComplexSystemAlgebra` preserves all the mixing matrix terms of B and C.

`complexHeatSystem_coordinate_adapter` identifies the current `rawHeatSystemOperator` as a complex component of the physical system. `JointVectorCoordinates` derives the combined smoothness of the current normalized field from the smoothness of the family in the tangential stratification. Theorem `normalizedSoliton_Euclidean_complex_PDE` is derived from this.

\[
 (\partial_t-a^{ij}\partial_i\partial_j-B^j\partial_j-C)u=-q
\]

For the current `normalizedEuclideanVector` and `normalizedEuclideanSource`, along with the current `geometricPrincipal`, `geometricFirst`, `geometricZero`. Its inputs include the original soliton, the eternal flow, the field, the positive scale, and the belonging of the spatial point to the area of the map. The coordinates PDE and the smoothness of the coordinate field are not taken into account by the assumptions. This identity holds true for all times and for any arbitrary shift. Therefore, the old window t=−1+s can be applied without further explanation.

## The original sequence of metrics

`NormalizedMetricExtensions` constructs `HalfLineMetricConvergenceData` for `steadyNormalizedSeq h p x` from the original `SteadyNoncollapsed3`. This applies to any sequence of points x. True local curvature boundaries of the normalized κ- solutions are used, along with injectivity at the base point and the compactness of the flow. One subsequence is obtained, with true maps CGH, extended metrics, and their smooth convergence on all compact time windows.

`CommonMetricSpatialJets` determines the uniform boundaries of the actual spatial derivatives of any given finite order, from this convergence and smoothness of the limit. `CommonCoefficientConvergence` and `CommonMetricCoefficientBounds` do the same for the opposite metric, for the symbols of Christoffel and Ricci. Compactness of the entire manifold is not required.

In each compact K within the coordinate map and the window [a,b], a<b<0, `halfLine_common_chart_bounds`, there is one C>0 and one tail of the indices.

\[
 \|D_y^r G_n\|\le C\ (r\le2),\qquad
 |G_n^{-1}|\le C,\qquad
 \|D_y^r\Gamma_n\|\le C\ (r\le1),\qquad
 |\mathrm{Ric}_n|\le C,
\]

And also |Gₙ(t,y)−Gₙ(s,y)|≤C|t−s| componentally. The norms for spatial derivatives are the operator norms of the actual `iteratedFDeriv`s. The components here are defined in the native, fixed `chartModelBasis` representation, rather than being declared to be equal to the standard basis `Model 3`.

The temporal estimate is derived in `ExtendedMetricTime` from the current equation `gSeqExt_pde`. This estimate applies to those regions where the continuation coincides with the transferred metric. From |Ricᵢⱼ|≤S, the constant 2S is obtained. `CommonPrincipalTime` proves the finite-dimensional equivalence.

\[
 A^{-1}-B^{-1}=A^{-1}(B-A)B^{-1}
\]

And the evaluation of |A⁻¹ᵢⱼ−B⁻¹ᵢⱼ|≤d²L²ε is given by the component boundaries of the inverse matrices, and ε is the difference between the matrices. In terms of dimensionality, there are three common boundaries C that are given above.
|Gₙ⁻¹(t,y)−Gₙ⁻¹(s,y)|≤9C³|t−s|.

`steady_normalized_common_bounds` combines this directly for the actual normalized sequence. Finally, it also includes the coincidence of the continued metrics with the pullback of the original normalized metrics in the open areas of each compact region, for all times. Thus, the evaluations refer to the original geometric objects, rather than to the postulated sequence of coefficients. The constants may depend on the map, the compact region, and the time window; they do not depend on the late index.

## Next proof obligation

The two results still had to be joined for the original fields and sources in the same CGH charts. This required naturality of the vector PDE under transport, a change from the native to the standard basis, uniform bounds on coordinate projections and substitution into the analytic coefficient estimates. Those steps were needed to deduce a uniform W₆²˒¹- estimate for the family from the original soliton hypotheses. Parabolic embedding, field compactness, axial invariance, improvement across scales, global correctors and the full R24 classification remained open at this stage.

The next step must use the same `phi (co.φ n)` indices and `Phi.map (co.φ n)` as the metric theorem. The available naturality theorem `pullbackVector_heatVector` allows different models for the source and target manifolds. Apply it to the diffeomorphism of open sets `sourceTargetDiff`, identify the restrictions of the normalized fields and then pass locally to the extended metric. Agreement on an open neighborhood allows comparison of derivatives. After a fixed change of basis and derivation of the uniform coefficient bounds, the existing local vector estimate applies.

## Verification

The new modules, the umbrella, and the eight native modules that are fixed in place, are all arranged neatly in 17. The parent objects that were used again are marked as 552. All ten mathematical mutations have been rejected. 36 has passed its checks. All eight native modules were already in the input cache, which remains unchanged. The official kernel has repeated 143425 declarations from the closure 6595 of all 569 modules. Only `Quot.sound`, `Classical.choice`, and `propext` are involved; there are no unsafe, partial, or prohibited model dependencies. This is an incremental check.

On gpu2, 39 exact character checks and eight model checks were performed. These do not replace the evidence provided by Lean. The latest legacy audit results are as follows: 1278 assertions about axioms, 157 negative checks, and 91 basic checks. [Verification record](../ci/R24_EUCLIDEAN_BOUNDS.json) determines the composition and boundaries of the system.
