import BryantVerification.RadialSolitonPresentation

/-! # Coordinate classification gives a homothety of the original manifolds -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold CartesianChart
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

noncomputable def positiveDilationDiffeomorph {N : ℕ} (a : ℝ) (ha : 0 < a) :
    (Fin N → ℝ) ≃ₘ[ℝ] (Fin N → ℝ) where
  toEquiv :=
    { toFun := fun x => a • x
      invFun := fun x => a⁻¹ • x
      left_inv := fun x => by simp [smul_smul, ha.ne']
      right_inv := fun x => by simp [smul_smul, ha.ne'] }
  contMDiff_toFun := contMDiff_iff_contDiff.mpr (contDiff_const.smul contDiff_id)
  contMDiff_invFun := contMDiff_iff_contDiff.mpr (contDiff_const.smul contDiff_id)

theorem positiveDilationDiffeomorph_apply {N : ℕ} (a : ℝ) (ha : 0 < a) (x : Fin N → ℝ) :
    positiveDilationDiffeomorph a ha x = a • x := rfl

theorem positiveDilationDiffeomorph_mfderiv {N : ℕ} (a : ℝ) (ha : 0 < a)
    (x v : Fin N → ℝ) :
    modelDifferential (positiveDilationDiffeomorph a ha) x v = a • v := by
  exact modelDifferential_dilation a x v

variable {N : ℕ} {M : Type*} [MetricSpace M] [ChartedSpace (Fin N → ℝ) M]

theorem normalChart_inverse_differential
    (e : (Fin N → ℝ) ≃ₘ⟮𝓘(ℝ, Fin N → ℝ), 𝓘(ℝ, Fin N → ℝ)⟯ M)
    (q : M) (v : Fin N → ℝ) :
    modelDifferential e (e.symm q)
      (modelDifferential e.symm q v) = v := by
  have heq : (e ∘ e.symm) = id := funext e.apply_symm_apply
  have h := modelDifferential_comp q (e.mdifferentiable (by simp) (e.symm q))
    (e.symm.mdifferentiable (by simp) q)
  rw [heq, modelDifferential_id] at h
  exact congrArg (fun L => L v) h.symm

variable [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  {M' : Type*} [MetricSpace M'] [ChartedSpace (Fin N → ℝ) M']
  [RiemannianBundle (fun p : M' => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

def IntrinsicSolitonHomothetic (p : M) (f : M → ℝ) (p' : M') (f' : M' → ℝ) : Prop :=
  ∃ a : ℝ, 0 < a ∧ ∃ F : M' ≃ₘ⟮𝓘(ℝ, Fin N → ℝ), 𝓘(ℝ, Fin N → ℝ)⟯ M,
    F p' = p ∧
    (∀ (q : M') (v w : Fin N → ℝ),
      intrinsicMetric (F q)
        (modelDifferential F q v)
        (modelDifferential F q w) =
          a ^ 2 * intrinsicMetric q v w) ∧
    ∃ k : ℝ, ∀ q, f (F q) = f' q + k

theorem IntrinsicSolitonHomothetic.tip_potential_constant
    {p : M} {f : M → ℝ} {p' : M'} {f' : M' → ℝ}
    (h : IntrinsicSolitonHomothetic (N := N) p f p' f') :
    ∃ (a : ℝ) (_ : 0 < a) (F : M' ≃ₘ⟮𝓘(ℝ, Fin N → ℝ), 𝓘(ℝ, Fin N → ℝ)⟯ M),
      F p' = p ∧ ∀ q, f (F q) = f' q + (f p - f' p') := by
  obtain ⟨a, ha, F, htip, -, k, hk⟩ := h
  refine ⟨a, ha, F, htip, ?_⟩
  have hzero := hk p'
  rw [htip] at hzero
  intro q
  rw [hk q]
  linarith

namespace NormalSolitonPresentation

variable {p : M} {f : M → ℝ} {p' : M'} {f' : M' → ℝ}
  (P : NormalSolitonPresentation (N := N) p f) (Q : NormalSolitonPresentation (N := N) p' f')

include P Q

noncomputable def comparison (a : ℝ) (ha : 0 < a) :
    M' ≃ₘ⟮𝓘(ℝ, Fin N → ℝ), 𝓘(ℝ, Fin N → ℝ)⟯ M :=
  (Q.chart.symm.trans (positiveDilationDiffeomorph a ha)).trans P.chart

theorem comparison_on_chart (a : ℝ) (ha : 0 < a) (x : Fin N → ℝ) :
    P.comparison Q a ha (Q.chart x) = P.chart (a • x) := by
  change P.chart (a • Q.chart.symm (Q.chart x)) = _
  rw [Q.chart.symm_apply_apply]

theorem comparison_chart_differential (a : ℝ) (ha : 0 < a) (x v : Fin N → ℝ) :
    modelDifferential (P.comparison Q a ha) (Q.chart x)
      (modelDifferential Q.chart x v) =
        modelDifferential P.chart (a • x) (a • v) := by
  have heq : (P.comparison Q a ha ∘ Q.chart) =
      P.chart ∘ positiveDilationDiffeomorph a ha := funext (P.comparison_on_chart Q a ha)
  have h := congrArg (fun F => modelDifferential (N := N) F x) heq
  rw [modelDifferential_comp x ((P.comparison Q a ha).mdifferentiable (by simp) _)
    (Q.chart.mdifferentiable (by simp) _),
    modelDifferential_comp x (P.chart.mdifferentiable (by simp) _)
      ((positiveDilationDiffeomorph a ha).mdifferentiable (by simp) _)] at h
  have hv := congrArg (fun L => L v) h
  simpa only [ContinuousLinearMap.comp_apply, positiveDilationDiffeomorph_mfderiv,
    positiveDilationDiffeomorph_apply] using hv

theorem intrinsic_homothetic_of_coordinates
    (h : CartesianSolitonHomothetic N P.coefficients.A P.coefficients.B P.coefficients.Fp
      Q.coefficients.A Q.coefficients.B Q.coefficients.Fp) :
    IntrinsicSolitonHomothetic (N := N) p f p' f' := by
  obtain ⟨a, ha, -, hmetric, -, k, hpotential⟩ := h
  refine ⟨a, ha, P.comparison Q a ha, ?_, ?_, k, ?_⟩
  · have htip := P.comparison_on_chart Q a ha 0
    simpa only [Q.tip, smul_zero, P.tip] using htip
  · intro q v w
    let x := Q.chart.symm q
    let v' := modelDifferential Q.chart.symm q v
    let w' := modelDifferential Q.chart.symm q w
    have hq : Q.chart x = q := Q.chart.apply_symm_apply q
    have hv : modelDifferential Q.chart x v' = v :=
      normalChart_inverse_differential Q.chart q v
    have hw : modelDifferential Q.chart x w' = w :=
      normalChart_inverse_differential Q.chart q w
    have hdv := P.comparison_chart_differential Q a ha x v'
    have hdw := P.comparison_chart_differential Q a ha x w'
    rw [hq, hv] at hdv
    rw [hq, hw] at hdw
    have hfq := P.comparison_on_chart Q a ha x
    rw [hq] at hfq
    rw [hfq, hdv, hdw, P.metric, hmetric]
    have hm := Q.metric x v' w'
    rw [hq, hv, hw] at hm
    rw [hm]
  · intro q
    let x := Q.chart.symm q
    have hq : Q.chart x = q := Q.chart.apply_symm_apply q
    have hp := P.comparison_on_chart Q a ha x
    rw [hq] at hp
    rw [hp, P.potential, hpotential, ← Q.potential, hq]

theorem homothetic (d : BryantSolitonData N) :
    IntrinsicSolitonHomothetic (N := N) p f p' f' :=
  P.intrinsic_homothetic_of_coordinates Q (P.coefficients.homothetic Q.coefficients d)

theorem unique (hN : SupportedBryantDimension (N : ℝ)) :
    IntrinsicSolitonHomothetic (N := N) p f p' f' :=
  P.intrinsic_homothetic_of_coordinates Q
    (unscaledGeometricSoliton_unique hN P.coefficients Q.coefficients)

end NormalSolitonPresentation
end BryantVerification.GlobalRadialChart
