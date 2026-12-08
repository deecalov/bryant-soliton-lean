# A uniform W₆²˒¹-estimate for the original CGH family

The proof establishes agreement of the `SourceDomain` and `gSeqExt` coordinates, measurability of the coefficients and a common small radius. The 21 new modules contain 43 theorems, four definitions and one structure for the output data.

Starting from the existing `SteadyNoncollapsed3`, `SteadyCGHWsix.steady_normalized_CGH_Wsix` constructs CGH and proves a uniform local estimate for the original normalized fields and their source terms. It derives the coordinate PDE, measurability, coefficient bounds and smallness of the radius. The given C⁰- bounds on the field and source form the right-hand side of the estimate.

## Agreement of the coordinates and operators

The transition from the Euclidean model to `Model 3` involves a restriction on the open submorphism. It has been proven that all of `ChartedSpace` holds true. Additionally, formulas for regions of maps, inverse maps, and tangent trivalizations have been derived.

`CGHMetricGerms.cgh_metric_coordinate_germ` uses the open neighborhood from `BumpFamily.chi_one`, where the cut-off value is exactly one for all times. `NativeCoefficientGerms` eliminates the discrepancy between the metric growth and the inverse metric, the Christoffel symbols, curvature, and Ricci curvature. `CGHCoefficientCompatibility.cgh_geometric_coefficients_eq` transfers the actual connectivity and its actual derivative with Fréchet. It would not be sufficient to have a simple equality for the metrics at just one point.

The native basis remains arbitrary: proven matrix couplings are used, along with the standard analytical basis. `CGHChartWindow` selects one “tail” on which the entire compact coordinate set belongs to regions CGH and cores of the cuts.

## Measurability and a common radius

From the joint smoothness of this actual metric family, the joint smoothness of the principal coefficients, the terms of the first order, and the zero matrix terms is derived. This includes the derivative of smoothness. The continuation of the coefficients with zeros outside the working cylinder is measurable, and it coincides with the actual PDE inside the working cylinder. The values of the inverse charts outside their domains are not necessary here.

`StandardPrincipalConvergence` converts the internal smooth convergence of the actual main matrices into uniform convergence. The continuity of the limit and `UniformPrincipalOscillation` provide one radius and one tail for the indices. `CGHCommonCoefficients.cgh_common_coefficients` returns the overall boundaries of the metric, the inverse metric, Γ, DΓ, Ric, and a small oscillation already on the actual `SourceDomain`. The structure of `CGHCommonCoefficients` is the result of a theorem; no new fields are added to the original class of solitons.

The cylinder is centered at time 1. The outer window lies within the range [−2,−1/2]. The entire cylinder is located within this old interval. The size of the cylinder is chosen based on the index n.

## The uniform estimate and its scope

For a single R>0, one common constant C and the entire chosen tail,

\[
 (R-r)^2(\|\partial_tu_n\|_6+\|D^2u_n\|_6)
 +(R-r)\|Du_n\|_6+\|u_n\|_6
 \le C\bigl(A_n+(R-r)^2B_n\bigr),\qquad 0\le r<R.
\]

In the code, the sums of the actual component L⁶- norms are used. Aₙ and Bₙ — C⁰- represent the boundaries of the field and the source, respectively, in terms of Q_R. The external derivatives of the fields on the right side are not included. The fields, source, and metric use the same index `phi (co.φ (start+n))` and the same maps CGH. The sign of the source in equation `(∂t−Heat)u=−q` is preserved.

In [next section](FIELD_COMPACTNESS.md), the estimate gives the required embedding, uniform continuity and local C⁰- compactness of the normalized fields under common C⁰- bounds on the field and source. At this stage axial invariance of the limit and improvement across scales still needed proof. Global correctors, tensor kernel rigidity, exact Killing fields and classification were later steps.

## Verification

The 21 new modules, the umbrella module and eight pinned native modules built from scratch without warnings. The build reused 593 verified parent objects and preserved the cache containing the eight native modules. Eight mathematical mutations were rejected and all 38 checks passed. The official kernel replayed 144120 declarations in the closure of 7275 project declarations across all 614 modules. Only `Quot.sound`, `Classical.choice` and `propext` occur, with no unsafe, partial, generated numerical or forbidden model dependencies. This was an incremental check.

On gpu2, 198 number of tests for the final branches and six negative checks for the models were performed. These do not replace the evidence provided by Lean. The latest audit results are as follows: 1278 statements regarding axioms, 157 negative checks, and 91 basic tests. [Verification record](../ci/R24_CGH_COMMON_WP21.json) records `user_objective_complete=true` for this block; `r24_complete=false` – the full release has not been announced yet.
