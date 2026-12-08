# The original fields and their PDE in CGH charts

Update of 10 November. [coordinate compatibility and the uniform W₆²˒¹-estimate](CGH_COMMON_WP21.md) discharge the coefficient hypotheses listed below in this historical section.

The 24 new modules contain 74 theorems, 20 definitions and one abbreviation. The fields, their source and the vector PDE are transported through the same CGH charts used for the metrics of the normalized sequence. Deriving an unconditional uniform W₆²˒¹- estimate for this family directly from the original soliton class remained open at this stage.

## Transporting the original flow and fields

`EternalFlowCross` transports the same eternal flow when changing models. The metric is pulled back and the family of diffeomorphisms is conjugated. This preserves the particular `r17ThreeFlow` used in CGH. A second flow chosen by the existence theorem would require a separate identification.

For the original field and its elliptic source, `SteadyCGHFields.steady_cgh_vector_PDE` proves

\[
 \partial_t\widetilde U_n
 =\operatorname{Heat}_{\Phi_n^*g_n}\widetilde U_n-\widetilde Q_n.
\]

The actual `sourceMetric` is used, along with the inverse derivative of the same `sourceTargetDiff`. The time scale is represented by r=1/R(xᵢ), and all valid times are utilized. PDE is not accepted as a hypothesis after the transfer. `VectorHeatOpenRestriction` demonstrates the naturalness of the connectivity, the crude Laplacean, and the complete heat operator, under the condition of an open submanifold.

`SteadyNativeRegularity`, `FixedVectorFamilySmooth`, and `LocalDiffeoFamilySmooth` maintain their joint smoothness over time and space. `CGHVectorEuclidean.steady_cgh_complex_PDE`, on the other hand, becomes a true complex system within the corresponding supnorm-maps in the region CGH.

\[
 (\partial_t-a_n^{ij}\partial_i\partial_j-B_n^j\partial_j-C_n)u_n=-q_n.
\]

Here, a, B, and C are constructed using the metric that was transferred. The source point is also transferred using the same inverse derivative. The sign of the source point is negative.

## Uniform coefficients and the estimate for the family

The native `chartModelBasis` is not considered a standard basis. The modules `BasisOperatorCoordinates`, `BasisConnectionBounds`, `BasisMetricMatrix`, `BasisMetricBounds`, `BasisRicciBounds` demonstrate the actual transformations of components and the boundaries of operator norms. In particular, if B contains native basis vectors, then T=B⁻¹

\[
 G_{\rm std}=T^{\mathsf T}G_{\rm native}T,\qquad
 G_{\rm std}^{-1}=B G_{\rm native}^{-1}B^{\mathsf T}.
\]

`CommonGeometricSpatialBounds` determines the overall boundaries of the metric, its inverse metric, Γ, DΓ, and the Ricci endomorphism from the smooth inner convergence of the metrics. `CGHGeometricBounds.cgh_common_geometric_spatial_bounds` applies this result to the actual extended metrics CGH that operate on compact negative time windows. `HeatEntryEllipticity` obtains uniform ellipticity from the component boundaries of the metric and its inverse, without the need to choose the eigenvalues.

`HeatFamilyUniformEstimate.local_vector_family_Wsix` and `GeometricFamilyWsix.geometric_vector_family_Wsix` give the same constant C for the family, including in the case of varying manifolds. With common geometric boundaries and minimal fluctuations in the main coefficient, the result is obtained.

\[
 \delta^2(\|\partial_tu_n\|_6+\|D^2u_n\|_6)
 +\delta\|Du_n\|_6+\|u_n\|_6
 \le C\,(A_n+\delta^2 B_n),\qquad \delta=R-r.
\]

The norms in the code represent the sums of the actual component L⁶- norms for the internal cylinder. Aₙ and Bₙ — C⁰- represent the boundaries of the field and the source of energy for the external cylinder. It’s a constant that applies to all n values. The derivatives of the external field are not present on the right side. The coordinates PDE and the relationship between the local source and L⁶ are derived within the geometric theorem, based on the actual internal PDE and smoothness conditions.

`UniformPrincipalOscillation` separately proves that the uniform convergence of the main coefficients towards the continuous limit results in one small cylinder and one late tail in the sequence.

## What remained open on 9 November

In `geometric_vector_family_Wsix`, the measurability of the coefficients and the overall small oscillations remain clear prerequisites. The boundaries of the extended metrics `gSeqExt` are proven to hold for a fixed extremal manifold. The actual fields and PDE exist in the changing `SourceDomain Phi k`.

It is necessary to prove the consistency of the coordinate growth patterns of these two implementations on a single compact cylinder. Next, the overall boundaries should be transferred there, uniform convergence should be applied to the selection of the overall radius, measurable local coefficients should be constructed, and then everything should be plugged into the family theorem. This requirement is not hidden in the new assumption `SteadyNoncollapsed3`, nor has it been declared to be proven. The unconditional estimates for this family, the parabolic embedding, the compactness of the fields, the axisymmetric invariance, and the geometric improvement with respect to scale remain open.

## Verification

The 24 new modules, the umbrella module and eight pinned native modules built from scratch without warnings. The build reused 569 verified parent objects and preserved the cache containing the eight native modules. Eight mathematical mutations were rejected and all 41 checks passed. The official kernel replayed 143861 declarations in the closure of 7018 project declarations across all 593 modules. Only `Quot.sound`, `Classical.choice` and `propext` occur, with no unsafe, partial, generated numerical or forbidden model dependencies. This was an incremental check.

On gpu2, 304 precise algebraic verifications and eight model checks have been performed. These do not replace the proof of Lean. The latest legacy audit results are as follows: 1278 statements about axioms; 157 negative checks; 91 basic verifications. [Verification record](../ci/R24_CGH_VECTORS.json) retains open obligations; `user_objective_complete=false`, `r24_complete=false`.
