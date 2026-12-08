# Embedding, compactness and axial defect

The 12 new modules add 29 theorems and two definitions without new axioms or fields in `SteadyNoncollapsed3`. Axial invariance of the limit remained open at this stage.

## The required embedding

W₆²˒¹ controls ∂tu and every first spatial derivative. In four-dimensional space–time this gives the usual W¹,⁶- estimate. The native Morrey inequality then gives

\[
 |u(z)-u(w)|\le C|z-w|^{1/3}\|D_{t,x}u\|_{L^6(B_R)},
 \qquad z,w\in B_{R/2}.
\]

The constant is chosen before the function and the index of the family. Isomorphism with ℝ⁴ preserves the measure; the evaluation is transferred to the complex components. This is a sufficient evaluation for C⁰- compactness. The optimal anisotropic embedding with control over the first spatial derivatives is not specified.

## The original normalized fields

`LocalWsixCompactness.local_Wsix_compactness` uses the already proven method of smooth continuation with truncation. The derivatives and L⁶- norms are compared in the inner open region, where the continuation coincides with the field in the entire vicinity. External derivatives of the continuation are not evaluated and are not added to the hypotheses.

`SteadyCGHCompactness.steady_normalized_CGH_compactness` obtains the CGH charts from the original soliton data. Both Vₙ and the normalization dₙ may vary with the index. `steady_cgh_vector_sequence_Wsix` derives the PDE and the estimate for this sequence. Common componentwise C⁰- bounds on the fields and sources give C⁰- compactness on every interior compact set. The argument derives the coefficients, PDE and compactness. The field and source use the same charts and indices `phi (co.φ (start+σ n))` as in the earlier W₆²˒¹- estimate.

`CountableFieldCompactness` extracts a strictly increasing subsequence for any given countable family of compact sets within the working cylinder. All three components converge simultaneously. The equality of the boundaries at the intersections is derived from the uniqueness of the boundary. This is a local compactness within a fixed graph; the merging of all graphs of the non-compact boundary manifold has not yet been achieved.

## The axial estimate and the remaining step

`SolitonAncientAxis` proves the following for all t∈ℝ, including those in the ancient time interval:

\[
 [X_r,U_r]=-r^{-1/2}\partial_tU_r.
\]

`SolitonAxisCoordinates` provides an exact formula for the normalized soliton in current coordinates. It also states that there is a relationship between the limited L⁶- norm of the axial defect and the r⁻¹ᐟ² temporal norm. `SolitonAxisDecay` indicates the disappearance of this defect under r→∞, as well as within the overall L⁶- boundary. The initial fields can also change with the index. Clearly, the temporal derivative L⁶ is required at the input. As a result, the applicability of the defect L⁶ and the convergence of its norm are proven. The value of `lpNorm=0` is not used as evidence of integrability outside of Lᵖ.

In the next [axis verification block](CGH_AXIS.md), the naturalness through the charts CGH, the true L⁶- belongingness, and the elimination of defects have been proven. It has also been achieved that the axes themselves are compact, without the need for additional C⁰- inputs. However, the unconditional identification of the constructed limit with the axis of the same cylinder remains open, as does the weak limit transition to the axis-invariant property.

## Passing to the limit in the axial estimate

Below is the historical plan for this block. The first item is now closed in CGH_AXIS.md. The other endpoints are divided into “proven” and “open” categories.

1. Transport the Lie bracket through `r17ThreeEquiv`, restriction to an open submanifold, `sourceTargetDiff` and `cghSupEquiv`, using the same maps as for PDE and compactness. Time differentiation commutes with these fixed spatial maps. The W₆²˒¹- estimate then gives decay of the bracket in L⁶ in the common chart.
2. From the established identity
   \(\nabla^{g_r}X_r=r^{-1/2}\operatorname{Ric}^{\sharp}_{g_r}\)
And it’s necessary to derive a non-zero parallel limit for the metrics. This non-zero value must follow from the Hamilton identity and the decay of the scalar curvature. The coincidence with the axis of the cylinder is determined by the geometry of the cylinder itself. These two steps cannot be ignored.
3. The transition to the commutator is carried out using integration by parts. If \(Z_n\) represents the coordinate axes, and \(u_n\) represents the components of the field, then \([Z_n,u_n]^k=Z_n^j\partial_j u_n^k-u_n^j\partial_j Z_n^k\) represents the components of the derivative with respect to uₙ. Transferring the derivative from uₙ to the compact test requires only C⁰- convergence of uₙ, C¹ convergence of Zₙ, and the disappearance of the commutator in L⁶. Convergence of the derivatives uₙ and the boundary condition ∂tuₙ are not required for this purpose.
4. For the identified axis, obtain \(\int u_\infty\partial_z\varphi=0\). Then, determine the independence of the continuous limit with respect to the axial coordinate. After merging the maps and transitioning to PDE, apply the already proven cylindrical vector estimation method.

## Verification

The 12 new modules, the umbrella module and eight pinned native modules built from scratch without warnings. The build reused 614 verified parent objects and preserved the cache for the eight native modules. Eight mathematical mutations were rejected, and all 29 checks passed. The official kernel replayed 144282 declarations in the closure of 7408 project declarations across all 626 modules. Only the three standard axioms occur, with no unsafe/partial, numerical or forbidden model dependencies. This was an incremental check.

A fresh audit of Legacy: 1278 statements regarding axioms; 157 negative controls; 91 basic verification. On gpu2, 13 precise diagnostics were performed, and three cases of incorrect output limits were identified. These models are not solitons, and they do not replace the evidence provided by Lean.

[Verification record](../ci/R24_FIELD_COMPACTNESS.json): Local compactness has been proven, but the axial invariance of the actual limit is still unknown. user_objective_complete=false, r24_complete=false, release_pass=false.
