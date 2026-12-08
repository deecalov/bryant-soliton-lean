# Axial defect in CGH charts and compactness of the axes

These 19 modules add 51 theorems and four definitions. They require no new axioms, input certificate structures or fields in `SteadyNoncollapsed3`. Transfer of the defect is proved. At this stage, identifying the limiting axis unconditionally with the axis of the classified cylinder remained open.

## Transferring the axial defect

`BracketPullback` and `CGHBracketTransport` prove naturality of the Lie bracket and time derivative under the inverse differential, including restriction to an open set and the identifications `sourceTargetDiff` and `cghSupEquiv`. These are the maps used for the original PDE and the W₆²˒¹ estimate.

From the original soliton and a sequence escaping to infinity, `steady_normalized_CGH_axis_defect` derives divergence of the scales rₙ→∞, the CGH data and, for the original fields Vₙ and normalizations dₙ, the following estimate:

    [Xₙ,Uₙ] = -rₙ^(-1/2) ∂tUₙ,
    [Xₙ,Uₙ] ∈ L⁶(Q),  ‖[Xₙ,Uₙ]‖L⁶(Q) → 0.

Uniform componentwise C⁰- bounds for the field and its source remain analytic hypotheses. Membership of the time derivative in L⁶ follows from smoothness on a larger cylinder, and the common norm bound follows from the W₆²˒¹- estimate. Membership of the defect in L⁶ is a conclusion. The value `lpNorm=0` outside Lᵖ cannot establish integrability.

## The normalized axis

`SteadyAxisEnergy` and `SteadyCGHAxisEnergy` derive C>0 and η≥1 from the original soliton. Both are uniform over the sequence and in time.

    gₙ(Xₙ,Xₙ) + rₙ⁻¹ Scal(gₙ) = C,
    2 Ric(gₙ)(Xₙ,Xₙ) ≤ (η/rₙ) Scal(gₙ)².

The identities are verified in the same CGH charts. The generator Xₙ is precisely the original grad F with normalization d=1, and its source is zero. `CoordinateMetricEnergy` turns intrinsic length into a coordinate bound using bounds on the metric and inverse metric. Thus `steady_cgh_axis_countable_compactness` extracts one subsequence for all three axial components on any countable family of interior compact sets in one chart. No additional C⁰- bounds on the axis or its source are required.

## What identifies the limit

`axis_bilinear_limits` passes the energy and Ricci inequality to the limit under convergence of the bilinear forms, vectors and scalar curvature. `cylinder_limit_axis` shows that a continuous field of length √C>0 on a connected domain, with nonpositive Ricci contraction on the round cylinder, equals (0,σ√C), with a single choice of σ=1 or σ=−1 — throughout the domain. Both nonvanishing and direction are conclusions.

`steady_cgh_axis_identification_of_limits` applies this to contractions of the transported axis. At this stage it explicitly assumes convergence of the energy, Ricci contraction and scalar curvature. These hypotheses are external to the soliton definition and still had to be proved for the extracted subsequence.

The next [section on the limiting axes](CGH_AXIS_LIMIT.md) derives those three limit passages from C⁰- convergence of the original axial components and smooth metric convergence in the same charts. The R21 classification uses the selected `HalfLineMetricConvergenceData`, and the proof computes the Ricci tensor of `scalarOneShrinkingCylinderMetric s` itself. At this stage sign agreement across charts, weak convergence in the bracket, axial invariance of the limiting field, gluing the charts and geometric improvement across scales remained open. The scope was short of the full R24 classification.

## Verification

The 19 new modules, the umbrella module and eight pinned native modules built from scratch without warnings. The build reused 626 verified parent objects. All 38 checks passed and 10 mathematical mutations were rejected. The populated input dependency cache was preserved. The official kernel replayed 144627 declarations in the closure of 7752 project declarations across all 645 modules. Only the three standard axioms were used, with no unsafe/partial, numerical or forbidden model dependencies. This was an incremental check.

The numerical project's fresh audit covered 1278 axiom statements, 157 negative controls and 91 baseline checks. On gpu2, 12 exact diagnostics and four examples rejecting erroneous conclusions about limits passed. The examples serve as diagnostics. The mathematical statements have their own Lean proofs.

[Verification record](../ci/R24_CGH_AXIS.json). The proof transfers the defect and establishes compactness of the axes. Identifying the limiting axis unconditionally remains open. See user_objective_complete=false, r24_complete=false, release_pass=false.
