import BryantSymmetry.LocalDirichletBarrier
import BryantSymmetry.VectorDriftSmooth

/-! From a local classical zero-Dirichlet solver to the exact original
SublevelDriftSolvable statement.  The solver premise is explicit and remains
to be discharged from the variational construction. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1200000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

omit [SigmaCompactSpace M] in
/-- The original boundary estimate follows with E = 1 and ell = 0.  A thin
larger domain makes the linear Dirichlet barrier small on the requested level. -/
theorem sublevelDriftSolvable_of_classical_dirichlet
    (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (p : M) (U : SmoothVectorField M) {C : ℝ} (hC : 0 < C)
    (hLu : ∀ x, weightedLaplacian g f (shiftedPotential f p) x = C)
    (hcompact : ∀ T : ℝ, IsCompact {x : M | shiftedPotential f p x ≤ T})
    (hsol : ∀ T : ℝ, 1 ≤ T → ∃ W : ∀ x : M, TangentSpace (model 3) x,
      ContMDiffOn (model 3) (model 3).tangent ∞ (T% W) {x | shiftedPotential f p x < T} ∧
      ContinuousOn (fun x => Real.sqrt (g.inner x (W x) (W x))) {x | shiftedPotential f p x ≤ T} ∧
      (∀ x, shiftedPotential f p x = T → W x = 0) ∧
      ∀ x, shiftedPotential f p x < T → localVectorDrift g f W x = vectorDrift g f U x) :
    SublevelDriftSolvable g f p U := by
  refine ⟨1, zero_le_one, 1, fun R hR => ?_⟩
  let u := shiftedPotential f p
  let P := vectorDriftField g f U
  have hc : Continuous (fun x => Real.sqrt (g.inner x (P x) (P x))) :=
    Real.continuous_sqrt.comp (Metric.contMDiff_metric_inner g P P).continuous
  obtain ⟨D, hD⟩ := (hcompact (R + 1)).exists_bound_of_continuousOn hc.continuousOn
  let B := max D 0
  have hB : 0 ≤ B := le_max_right _ _
  have hsource : ∀ x, u x ≤ R + 1 → Real.sqrt
      (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤ B := by
    intro x hx
    have hd := hD x hx
    dsimp only [P] at hd
    simp only [Real.norm_eq_abs, vectorDriftField_apply] at hd
    exact ((le_abs_self _).trans hd).trans (le_max_left _ _)
  let A := B / C
  have hA : 0 ≤ A := div_nonneg hB hC.le
  let δ := 1 / (A + 1)
  have hden : 0 < A + 1 := by linarith
  have hδ : 0 < δ := one_div_pos.mpr hden
  have hδ1 : δ ≤ 1 := by
    apply (div_le_iff₀ hden).mpr
    linarith
  let T := R + δ
  have hRT : R < T := by dsimp [T]; linarith
  have hT : T ≤ R + 1 := by dsimp [T]; linarith
  obtain ⟨W, hW, hNorm, hzero, hP⟩ := hsol T (hR.trans hRT.le)
  have hbar := local_dirichlet_linear_barrier g f u hC (hcompact T) hLu W hW hNorm hzero
    (B := B) (fun x hx => by
      rw [hP x hx]
      exact hsource x (hx.le.trans hT))
  obtain ⟨V, hV, he⟩ := extend_sublevel_drift_solution g f u hRT W hW
    (vectorDrift g f U) hP
  refine ⟨V, hV, 0, fun x hx => ?_⟩
  simp only [zero_smul, sub_zero, one_mul]
  change Real.sqrt (g.inner x (V x) (V x)) ≤ R ^ (15 / 32 : ℝ)
  rw [he x hx.le]
  have hbx := hbar x (hx.le.trans hRT.le)
  have heq : (A + 1) * δ = 1 := mul_one_div_cancel hden.ne'
  have hAδ : A * δ ≤ 1 := by nlinarith
  have hbr : Real.sqrt (g.inner x (W x) (W x)) ≤ 1 := by
    change Real.sqrt (g.inner x (W x) (W x)) ≤ B / C * (T - u x) at hbx
    rw [hx] at hbx
    change Real.sqrt (g.inner x (W x) (W x)) ≤ A * (R + δ - R) at hbx
    nlinarith
  exact hbr.trans (Real.one_le_rpow hR (by norm_num))

/-- All geometry and the quantitative boundary condition are discharged.
The remaining premise is classical local zero-Dirichlet existence. -/
theorem steady_sublevelDriftSolvable_of_classical_dirichlet
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) (p : M) (U : SmoothVectorField M)
    (hsol : ∀ T : ℝ, 1 ≤ T → ∃ W : ∀ x : M, TangentSpace (model 3) x,
      ContMDiffOn (model 3) (model 3).tangent ∞ (T% W) {x | shiftedPotential f p x < T} ∧
      ContinuousOn (fun x => Real.sqrt (g.inner x (W x) (W x))) {x | shiftedPotential f p x ≤ T} ∧
      (∀ x, shiftedPotential f p x = T → W x = 0) ∧
      ∀ x, shiftedPotential f p x < T → localVectorDrift g f W x = vectorDrift g f U x) :
    SublevelDriftSolvable g f p U := by
  obtain ⟨C, hC, hid⟩ := hamilton_constant_positive h
  exact sublevelDriftSolvable_of_classical_dirichlet g f p U hC
    (shiftedPotential_weighted_laplacian h.steady hid p)
    (shiftedPotential_sublevel_compact h p) hsol

end BryantVerification.VectorTransport
