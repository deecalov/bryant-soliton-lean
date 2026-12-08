import BryantSymmetry.TensorNormEstimates
import BryantSymmetry.ScalarPotentialComparison

/-! The Ricci direction and its orthogonal normalization at one point. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}

/-- The two-sided scalar estimate holds for the normalization selected by the corrector. -/
theorem steady_scalar_comparison_at_minimum (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) :
    ∃ a b : ℝ, 0 < a ∧ 0 < b ∧ ∀ x, a / shiftedPotential f p x ≤ metricScalarAt g x ∧
      metricScalarAt g x ≤ b / shiftedPotential f p x := by
  obtain ⟨q, a, b, ha, hb, hq, hR⟩ := steady_scalar_potential_comparison h
  have hmin : paperPotential f q = paperPotential f p := by
    have hpq := hu q
    have hqp := hq p
    change 1 ≤ paperPotential f q + (1 - paperPotential f p) at hpq
    change 1 ≤ paperPotential f p + (1 - paperPotential f q) at hqp
    linarith
  refine ⟨a, b, ha, hb, fun x => ?_⟩
  have heq : shiftedPotential f q x = shiftedPotential f p x := by
    change paperPotential f x + (1 - paperPotential f q) = _
    rw [hmin]
    rfl
  exact heq ▸ hR x

/-- At any minimum used to normalize the potential, Ricci has at least inverse-potential
decay. In particular it belongs to the same kernel as the corrected Lie derivatives. -/
theorem steady_ricci_mem_decaying_kernel (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) {ε : ℝ} (hε : ε ≤ 1) :
    metricRicci g ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) ε := by
  obtain ⟨_, b, _, hb, hR⟩ := steady_scalar_comparison_at_minimum h p hu
  rw [mem_decayingSymmetricTensorKernel_iff]
  refine ⟨tensorDriftField_Ricci h.steady, fun x v w => ?_, b, hb.le, fun x => ?_⟩
  · exact metricRicciAt_symm g x v w
  · calc metricTensorNorm g (metricRicci g) x
        ≤ metricScalarAt g x := (Real.sqrt_le_iff).mpr
          ⟨(steady_scalar_positive h x).le, steady_ricci_normSq_le_scalar_sq h x⟩
      _ ≤ b / shiftedPotential f p x := (hR x).2
      _ = b * shiftedPotential f p x ^ (-(1 : ℝ)) := by rw [Real.rpow_neg_one, div_eq_mul_inv]
      _ ≤ b * shiftedPotential f p x ^ (-ε) := mul_le_mul_of_nonneg_left
          (Real.rpow_le_rpow_of_exponent_le (hu x) (neg_le_neg hε)) hb.le

theorem steady_ricci_span_le_decaying_kernel (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) {ε : ℝ} (hε : ε ≤ 1) :
    Submodule.span ℝ {metricRicci g} ≤
      decayingSymmetricTensorKernel g f (shiftedPotential f p) ε :=
  (Submodule.span_singleton_le_iff_mem _ _).mpr (steady_ricci_mem_decaying_kernel h p hu hε)

/-- Subtracting the anchor coefficient leaves a kernel element orthogonal to Ricci at the
anchor. Vanishing for these normalized elements is equivalent to the full rigidity claim. -/
theorem steady_kernel_rigidity_iff_anchor_vanishing (h : SteadyNoncollapsed3 g f κ) (p q : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) {ε : ℝ} (hε : ε ≤ 1) :
    (∀ A ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) ε,
      ∃ a : ℝ, A = a • metricRicci g) ↔
    (∀ A ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) ε,
      inner0S g q 2 (A q) (metricRicci g q) = 0 → A = 0) := by
  have hn : normSq0S g q 2 (metricRicci g q) ≠ 0 := fun hz =>
    steady_ricci_ne_zero_at h q ((normSq0S_eq_zero_iff g q 2 _).mp hz)
  constructor
  · intro H A hA horth
    obtain ⟨a, ha⟩ := H A hA
    have hc := steady_ricciAnchorCoefficient_of_value h q A a (DFunLike.congr_fun ha q)
    simp only [ricciAnchorCoefficient, horth, zero_div] at hc
    simpa only [← hc, zero_smul] using ha
  · intro H A hA
    let a := ricciAnchorCoefficient g q A
    let K := decayingSymmetricTensorKernel g f (shiftedPotential f p) ε
    have hRic : metricRicci g ∈ K := steady_ricci_mem_decaying_kernel h p hu hε
    have horth : inner0S g q 2 ((A - a • metricRicci g) q) (metricRicci g q) = 0 := by
      change inner0S g q 2 (A q - a • metricRicci g q) (metricRicci g q) = 0
      rw [inner0S_sub_left, _root_.Tensor0SBundle.inner0S_smul_left,
        ← normSq0S_eq_inner]
      dsimp [a, ricciAnchorCoefficient]
      rw [div_mul_cancel₀ _ hn, sub_self]
    exact ⟨a, sub_eq_zero.mp (H _ (K.sub_mem hA (K.smul_mem a hRic)) horth)⟩

end BryantVerification.Killing
