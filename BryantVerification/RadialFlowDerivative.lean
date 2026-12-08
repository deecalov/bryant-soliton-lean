import BryantVerification.RadialFlowLinearization
import Mathlib.Analysis.ODE.Gronwall

/-! # Differentiating an ODE endpoint using its variational equation

The derivative is proved using the uniform Taylor estimate and Gronwall.
It is not postulated as part of a smooth-family certificate.
-/

namespace BryantVerification

open Set Filter Metric
open scoped Topology ContDiff NNReal

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

theorem gronwallBound_zero_initial_factor (K ε t : ℝ) :
    gronwallBound 0 K ε t = ε * gronwallBound 0 K 1 t := by
  unfold gronwallBound
  split_ifs <;> ring

theorem ode_endpoint_hasFDerivAt_of_variational_equation
    {V : E → E} (hV : ContDiff ℝ 1 V) {K : ℝ≥0} (hLip : LipschitzWith K V)
    {Φ : E → ℝ → E} {x : E} {a b : ℝ} (hab : a ≤ b)
    (hΦ : ∀ᶠ y in 𝓝 x, Φ y a = y ∧
      ∀ s ∈ Icc a b, HasDerivAt (Φ y) (V (Φ y s)) s)
    {A : ℝ → E →L[ℝ] E} (hA0 : A a = ContinuousLinearMap.id ℝ E)
    (hA : ∀ s ∈ Icc a b,
      HasDerivAt A ((fderiv ℝ V (Φ x s)).comp (A s)) s) :
    HasFDerivAt (fun y => Φ y b) (A b) x := by
  have hbase := hΦ.self_of_nhds
  have hγcont : ContinuousOn (Φ x) (Icc a b) :=
    fun s hs => (hbase.2 s hs).continuousAt.continuousWithinAt
  have hAcont : ContinuousOn A (Icc a b) :=
    fun s hs => (hA s hs).continuousAt.continuousWithinAt
  obtain ⟨C, hC, hbound⟩ :=
    (isCompact_Icc.image_of_continuousOn hAcont).isBounded.exists_pos_norm_le
  have hΦshift : ∀ᶠ w in 𝓝 (0 : E), Φ (x + w) a = x + w ∧
      ∀ s ∈ Icc a b, HasDerivAt (Φ (x + w)) (V (Φ (x + w) s)) s := by
    have hshift : Tendsto (fun w : E => x + w) (𝓝 0) (𝓝 x) := by
      simpa only [add_zero, id_eq] using
        (tendsto_const_nhds.add (tendsto_id : Tendsto (id : E → E) (𝓝 0) (𝓝 0)))
    exact hshift.eventually hΦ
  rw [hasFDerivAt_iff_isLittleO_nhds_zero, Asymptotics.isLittleO_iff]
  intro ε hε
  let G := gronwallBound 0 K 1 (b - a)
  let η := ε / (|G| + 1)
  have hden : 0 < |G| + 1 := by positivity
  have hη : 0 < η := div_pos hε hden
  have hTaylor := eventually_uniform_linearization_along_bounded_operators hV
    (isCompact_Icc.image_of_continuousOn hγcont)
    (fun s : Icc a b => Φ x s) (fun s : Icc a b => A s)
    (fun s => mem_image_of_mem _ s.property) hC
    (fun s => hbound _ (mem_image_of_mem _ s.property)) hη
  filter_upwards [hΦshift, hTaylor] with w hw hTw
  let R := fun s => Φ (x + w) s - Φ x s - A s w
  let R' := fun s => V (Φ (x + w) s) - V (Φ x s) -
    fderiv ℝ V (Φ x s) (A s w)
  have hR : ∀ s ∈ Icc a b, HasDerivAt R (R' s) s := by
    intro s hs
    have hAw := (hA s hs).clm_apply (hasDerivAt_const s w)
    convert! ((hw.2 s hs).sub (hbase.2 s hs)).sub hAw using 1
    simp only [R', ContinuousLinearMap.comp_apply, map_zero, add_zero]
  have hR0 : ‖R a‖ ≤ 0 := by simp [R, hw.1, hbase.1, hA0]
  have hdiff : ∀ s ∈ Ico a b, ‖R' s‖ ≤ (K : ℝ) * ‖R s‖ + η * ‖w‖ := by
    intro s hs
    have hnorm := hLip.norm_sub_le (Φ (x + w) s) (Φ x s + A s w)
    have ht := hTw ⟨s, ⟨hs.1, hs.2.le⟩⟩
    have heq : R' s = (V (Φ (x + w) s) - V (Φ x s + A s w)) +
        (V (Φ x s + A s w) - V (Φ x s) - fderiv ℝ V (Φ x s) (A s w)) := by
      dsimp [R']; abel
    rw [heq]
    have harg : Φ (x + w) s - (Φ x s + A s w) = R s := by dsimp [R]; abel
    rw [harg] at hnorm
    exact (norm_add_le _ _).trans (add_le_add hnorm ht)
  have hgr := norm_le_gronwallBound_of_norm_deriv_right_le
    (fun s hs => (hR s hs).continuousAt.continuousWithinAt)
    (fun s hs => (hR s ⟨hs.1, hs.2.le⟩).hasDerivWithinAt) hR0 hdiff b ⟨hab, le_rfl⟩
  rw [gronwallBound_zero_initial_factor] at hgr
  have hηG : η * G ≤ ε := by
    calc
      _ ≤ η * (|G| + 1) := mul_le_mul_of_nonneg_left
        ((le_abs_self G).trans (le_add_of_nonneg_right zero_le_one)) hη.le
      _ = ε := div_mul_cancel₀ ε hden.ne'
  exact hgr.trans (by
    change (η * ‖w‖) * G ≤ ε * ‖w‖
    nlinarith [mul_le_mul_of_nonneg_right hηG (norm_nonneg w)])

end BryantVerification
