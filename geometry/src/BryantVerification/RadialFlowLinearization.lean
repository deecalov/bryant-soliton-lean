import BryantVerification.CoordinateGeodesic

/-! # Uniform first-order linearization on a compact trajectory

This is the uniform Taylor estimate needed to differentiate a local ODE
family in its initial data. The estimate is derived from C¹ regularity.
-/

namespace BryantVerification

open Set Filter Metric
open scoped Topology ContDiff

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

theorem eventually_uniform_linearization_at
    {V : E → F} (hV : ContDiff ℝ 1 V) (p : E) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ z : E × E in 𝓝 (0, p),
      ‖V (z.2 + z.1) - V z.2 - fderiv ℝ V z.2 z.1‖ ≤ ε * ‖z.1‖ := by
  have hs := (hV.hasStrictFDerivAt (by simp) (x := p)).isLittleO
  have ht := (Asymptotics.isLittleO_iff.mp hs) (half_pos hε)
  have hc : Tendsto (fun z : E × E => (z.2 + z.1, z.2)) (𝓝 (0, p)) (𝓝 (p, p)) := by
    convert! (continuousAt_snd.add continuousAt_fst).tendsto.prodMk_nhds
      (continuousAt_snd.tendsto : Tendsto (Prod.snd : E × E → E) (𝓝 (0, p)) (𝓝 p)) using 1
    simp
  have hD : ∀ᶠ z : E × E in 𝓝 (0, p),
      ‖fderiv ℝ V p - fderiv ℝ V z.2‖ ≤ ε / 2 := by
    have hcont : ContinuousAt (fun z : E × E => ‖fderiv ℝ V p - fderiv ℝ V z.2‖) (0, p) :=
      (continuousAt_const.sub ((hV.continuous_fderiv (by simp)).continuousAt.comp
        continuousAt_snd)).norm
    exact (hcont.eventually (gt_mem_nhds (by simpa using half_pos hε))).mono
      fun _ h => h.le
  filter_upwards [hc.eventually ht, hD] with z hz hDz
  have hTaylor : ‖V (z.2 + z.1) - V z.2 - fderiv ℝ V p z.1‖ ≤ (ε / 2) * ‖z.1‖ := by
    simpa only [add_sub_cancel_left] using hz
  have heq : V (z.2 + z.1) - V z.2 - fderiv ℝ V z.2 z.1 =
      (V (z.2 + z.1) - V z.2 - fderiv ℝ V p z.1) +
        (fderiv ℝ V p - fderiv ℝ V z.2) z.1 := by
    rw [sub_apply]
    abel
  rw [heq]
  calc
    _ ≤ ‖V (z.2 + z.1) - V z.2 - fderiv ℝ V p z.1‖ +
        ‖(fderiv ℝ V p - fderiv ℝ V z.2) z.1‖ := norm_add_le _ _
    _ ≤ (ε / 2) * ‖z.1‖ + (ε / 2) * ‖z.1‖ :=
      add_le_add hTaylor ((ContinuousLinearMap.le_opNorm _ _).trans
        (mul_le_mul_of_nonneg_right hDz (norm_nonneg _)))
    _ = ε * ‖z.1‖ := by ring

theorem eventually_uniform_linearization_on_compact
    {V : E → F} (hV : ContDiff ℝ 1 V) {K : Set E} (hK : IsCompact K)
    {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ w : E in 𝓝 0, ∀ y ∈ K,
      ‖V (y + w) - V y - fderiv ℝ V y w‖ ≤ ε * ‖w‖ := by
  apply hK.eventually_forall_of_forall_eventually
  intro p _
  exact eventually_uniform_linearization_at hV p hε

theorem eventually_uniform_linearization_along_bounded_operators
    {V : E → F} (hV : ContDiff ℝ 1 V) {K : Set E} (hK : IsCompact K)
    {Y : Type*} (γ : Y → E) (A : Y → E →L[ℝ] E)
    (hγ : ∀ t, γ t ∈ K) {C : ℝ} (hC : 0 < C) (hA : ∀ t, ‖A t‖ ≤ C)
    {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ w : E in 𝓝 0, ∀ t,
      ‖V (γ t + A t w) - V (γ t) - fderiv ℝ V (γ t) (A t w)‖ ≤ ε * ‖w‖ := by
  have hTaylor := eventually_uniform_linearization_on_compact hV hK (div_pos hε hC)
  obtain ⟨r, hr, hbound⟩ := Metric.mem_nhds_iff.mp hTaylor
  filter_upwards [ball_mem_nhds (0 : E) (div_pos hr hC)] with w hw t
  have hn : ‖w‖ < r / C := by simpa only [mem_ball, dist_zero_right] using hw
  have hAw : ‖A t w‖ ≤ C * ‖w‖ :=
    (A t).le_opNorm w |>.trans (mul_le_mul_of_nonneg_right (hA t) (norm_nonneg _))
  have hmem : A t w ∈ ball (0 : E) r := by
    rw [mem_ball, dist_zero_right]
    exact hAw.trans_lt (by simpa only [mul_comm] using (lt_div_iff₀ hC).mp hn)
  calc
    _ ≤ (ε / C) * ‖A t w‖ := hbound hmem (γ t) (hγ t)
    _ ≤ (ε / C) * (C * ‖w‖) := mul_le_mul_of_nonneg_left hAw (div_pos hε hC).le
    _ = ε * ‖w‖ := by field_simp

end BryantVerification
