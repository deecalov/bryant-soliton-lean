import BryantVerification.RadialRiemannianChartInverse

/-! # The chart Gram coefficients evaluate the intrinsic Riemannian metric -/

namespace BryantVerification.GlobalRadialChart

open Set Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

noncomputable def coordinateTangentLift (p q : M) :
    (Fin N → ℝ) →L[ℝ] TangentSpace 𝓘(ℝ, Fin N → ℝ) q :=
  (trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) p).symmL ℝ q

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem coordinateFrame_eq_lift (p q : M)
    (hq : q ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) (i : Fin N) :
    coordinateFrame p i q = coordinateTangentLift p q (Pi.single i 1) := by
  have hbase : q ∈
      (trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) p).baseSet := by
    simpa only [TangentBundle.trivializationAt_baseSet, extChartAt_source] using hq
  simp only [coordinateFrame, coordinateTangentLift,
    Bundle.Trivialization.localFrame_apply_of_mem_baseSet _ _ hbase,
    Bundle.Trivialization.basisAt, Module.Basis.map_apply, Pi.basisFun_apply,
    Bundle.Trivialization.linearEquivAt_symm_apply,
    Bundle.Trivialization.symmL_apply _ hbase]

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem coordinateTangentLift_eq_sum (p q : M)
    (hq : q ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) (v : Fin N → ℝ) :
    coordinateTangentLift p q v = ∑ i, v i • coordinateFrame p i q := by
  simp_rw [coordinateFrame_eq_lift p q hq]
  simp only [← map_smul]
  rw [← map_sum]
  congr 1
  ext i
  simp [Pi.single_apply]

theorem riemannianChartMetric_inner_lifts (p : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target) (v w : Fin N → ℝ) :
    tensorEvaluation (riemannianChartMetric p x) v w =
      inner ℝ (coordinateTangentLift p ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) v)
        (coordinateTangentLift p ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) w) := by
  rw [coordinateTangentLift_eq_sum p _ ((extChartAt _ p).map_target hx),
    coordinateTangentLift_eq_sum p _ ((extChartAt _ p).map_target hx)]
  simp only [tensorEvaluation, riemannianChartMetric, Matrix.gram_apply,
    sum_inner, inner_sum, real_inner_smul_left, real_inner_smul_right]
  conv_rhs => rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  ring

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem coordinateTangentLift_eq_chart_inverse_derivative (p q : M)
    (hq : q ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) :
    coordinateTangentLift p q =
      mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ)
        (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm (extChartAt 𝓘(ℝ, Fin N → ℝ) p q) := by
  have h := TangentBundle.symmL_trivializationAt
    (I := 𝓘(ℝ, Fin N → ℝ))
    (by simpa only [extChartAt_source] using hq)
  simpa only [coordinateTangentLift, ModelWithCorners.range_eq_univ, mfderivWithin_univ] using h

theorem riemannianChartMetric_energy (p : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target) (v : Fin N → ℝ) :
    tensorEvaluation (riemannianChartMetric p x) v v =
      ‖coordinateTangentLift p ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) v‖ ^ 2 := by
  rw [riemannianChartMetric_inner_lifts p hx, real_inner_self_eq_norm_sq]

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem coordinateTangentLift_of_curve_derivative (p : M) {γ : ℝ → M}
    {t : ℝ} {v : Fin N → ℝ}
    (hq : γ t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source)
    (hγ : MDifferentiableAt 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t)
    (hv : HasDerivAt (fun s => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ s)) v t) :
    coordinateTangentLift p (γ t) v =
      mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t 1 := by
  have hchart : MDifferentiableAt 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ)
      (extChartAt 𝓘(ℝ, Fin N → ℝ) p) (γ t) :=
    mdifferentiableAt_extChartAt (by simpa only [extChartAt_source] using hq)
  have hcomp := mfderiv_comp_apply t hchart hγ (1 : ℝ)
  have hcoord : mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ)
      ((extChartAt 𝓘(ℝ, Fin N → ℝ) p) ∘ γ) t 1 = v := by
    simpa only [mfderiv_eq_fderiv, Function.comp_def, ContinuousLinearMap.toSpanSingleton_apply,
      one_smul] using!
      congrArg (fun L : ℝ →L[ℝ] (Fin N → ℝ) => L 1) hv.hasFDerivAt.fderiv
  rw [hcoord] at hcomp
  rw [hcomp, coordinateTangentLift,
    ← TangentBundle.continuousLinearMapAt_trivializationAt
      (by simpa only [extChartAt_source] using hq)]
  apply Bundle.Trivialization.symmL_continuousLinearMapAt
  simpa only [TangentBundle.trivializationAt_baseSet, extChartAt_source] using hq

theorem riemannianChartMetric_curve_energy (p : M) {γ : ℝ → M}
    {t : ℝ} {v : Fin N → ℝ}
    (hq : γ t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source)
    (hγ : MDifferentiableAt 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t)
    (hv : HasDerivAt (fun s => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ s)) v t) :
    tensorEvaluation (riemannianChartMetric p (extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ t))) v v =
      ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t 1‖ ^ 2 := by
  rw [riemannianChartMetric_energy p ((extChartAt _ p).map_source hq),
    (extChartAt _ p).left_inv hq, coordinateTangentLift_of_curve_derivative p hq hγ hv]

end BryantVerification.GlobalRadialChart
