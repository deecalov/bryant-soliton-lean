# Limit of the geometric axes in the same CGH charts

These 8 modules contain 40 theorems and three definitions. They use no new axioms, input certificate structures or fields in `SteadyNoncollapsed3`. The nonzero limit of the original axes is identified with the axis of the R21 cylinder using the same CGH data. The proof derives the required convergence. At this stage the choice of sign across charts, weak passage to the limit in the Lie bracket and axial invariance of the limit remained open.

In [axis verification block](CGH_AXIS.md), identification required three limit passages and was stated for `unitCylinderMetric` without a link to the selected CGH data. Here the proof derives all three passages, classifies the cylinder on the same `HalfLineMetricConvergenceData` and reads the conclusion on the R21 metric itself.

## Cylinder on the same data

Given any `Phi`, `bf` and `co`, `HalfLineLimitFlow` takes the flow `co.pointedFlow` with metric `co.gInf t`. The same maps `Phi` along `co.φ` give canonical convergence data for each t ≤ 0. `halfLineLimitFlow_klim` proves that this flow has nonnegative curvature operator, is noncollapsed, satisfies the Harnack inequality and has scalar curvature one at the base point. `halfLineLimitFlow_ancient` proves it is an ancient κ-solution. Bounded curvature of the limit is not assumed.

`steady_halfLine_limit_cylinder`. For any complete connected limit `co` of normalized flows along a sequence escaping to infinity, there exist `mark` and a diffeomorphism `e` from the cylinder onto `P.M` such that

    e(mark,0) = P.basepoint,
    e^*(co.gInf s) = scalarOneShrinkingCylinderMetric s for every s ≤ 0.

The argument uses a single family of charts and a single limit flow. `steady_normalized_cylindrical_extensions` applies this to the soliton data selected in `steady_normalized_metric_extensions`.

## Axis of the R21 cylinder

`ShrinkingCylinderAxis` keeps the R21 metric distinct from `unitCylinderMetric`. `scalarOneShrinkingCylinder_ricci` computes the Ricci tensor of `scalarOneShrinkingCylinderMetric s` itself. At every s < 1 it is the unit round angular form because the factor 2(1−s) cancels. Consequently a vector of length √C with nonpositive Ricci contraction equals (0, ±√C) (`scalarOneShrinkingCylinder_null_vector`). `classified_cylinder_axis_at` transfers this conclusion to any manifold whose metric is identified by `e`.

## Three limiting arguments

`LocalCoordinateContractions` records the actual values of g(U,V) and Ric(U,V), using `localMetricMatrix`, `localRicciEndomorphism`, and `localVectorCoordinates` as the notation. These are the same objects on which the parabolic estimates are based. `StandardCoefficientConvergence` determines the convergence of the metrics, as well as the convergence of the Ricci endomorphism at that point.

`cgh_contraction_limits` states that if the components of the fields Uₙ on their actual domains `SourceDomain` converge at a point of the common cylinder, then

    gₙ(Uₙ,Uₙ) → co.gInf(Z,Z),   Ric(gₙ)(Uₙ,Uₙ) → Ric(co.gInf)(Z,Z),

where Z is the vector with the limiting components in the chart of the limit manifold. `cgh_scalar_tendsto` gives Scal(gₙ) → Scal(co.gInf) at the same point. All three limit passages are conclusions of the argument.

## Identifying the limit

`steady_cgh_axis_limit_energy_Ricci` states that for every subsequence and every pointwise limit of the components of the original axes,

    co.gInf(Z,Z) = C > 0,   Ric(co.gInf)(Z,Z) ≤ 0.

In the theorem, these packages are described using the same metric as in `supMetric (co.gInf t)`. The transition to the native model is done in `supMetric_inner` and `supMetric_ricci`.

`steady_normalized_CGH_axis_limit` – From the soliton and the sequence that continues beyond it: some charts are CGH, and one limit is `co`. These elements carry the cylinder’s characteristics, as well as the determination of axes. At every point within the compact region, the limit is a non-zero value, equal to ±√C multiplied by the image of the cylinder’s axis at `e`.

`steady_normalized_CGH_axis_limit_oriented` adds one symbol to each connected component of the entire cylinder. The axial coordinate of the cylinder in the map is smooth; its derivative at the limiting components is continuous, and it has a constant square C.

## Open questions

The sign is proven to be valid within a single cylinder, with only one type of chart being used. The compatibility of signs between different charts, as well as the connection between charts, has not been proven. There is a weak limit transition in the commutator. The axial invariance of the field’s limit, along with geometric improvements in terms of scale, have also been demonstrated. The full R24 and the original classification have not been claimed.

## Verification

The script is `geometry/ci/verify_cgh_axis_limit.py`, starting from `verify_cgh_axis.py`. The 8 new modules, the umbrella module and eight pinned native modules built from scratch without warnings. The build reused 645 verified parent objects. All 32 checks passed and 15 mathematical mutations were rejected. The input dependency cache was preserved. The official kernel replayed 144801 declarations in the closure of 7905 project declarations across all 653 modules, with just the three standard axioms and no unsafe/partial, numerical or forbidden model dependencies. This was an incremental check.

The verification used the tree of commit c3254c2 on gpu-ssh. The proof-source digest matched (e4f1548097ea…, 5452 files), and `geometry/`, `scripts/` and `negative/` matched file for file. The checkout lacked 112 files outside that digest, including documentation, historical records, numerical data, workflows and Windows tests. One older record, `ci/R24_HEAT_KERNEL_BRIDGE.json`, differed. These files were outside the dependencies of the check.

A fresh audit of Legacy: 1278 statements regarding axioms; 157 negative checks; 91 basic verification. On gpu2, 10 precise diagnostics were performed, and five examples were used to reject incorrect conclusions. These models are not solitons, and they do not replace the evidence provided by Lean.

[Verification record](../ci/R24_CGH_AXIS_LIMIT.json): Three extreme transitions have been identified. The cylinder R21 is consistent with the same data CGH. The non-zero limit of the axes has been identified. The consistency between the signs of the charts and the axis invariance are open; user_objective_complete=false, r24_complete=false, release_pass=false.
