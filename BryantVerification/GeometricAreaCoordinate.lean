import BryantVerification.ReconstructionInverse

/-!
# A global area coordinate on the closed ray

This is the change of variable needed by the geometric converse.  Its
surjectivity is an explicit consequence of unboundedness, not of metric
completeness.  The inverse is only used on the nonnegative ray.
-/

namespace BryantVerification

open Set Filter
open scoped Topology

/-- A regular, increasing, unbounded coordinate on `[0, ∞)`. -/
structure AreaCoordinate (X M : ℝ → ℝ) : Prop where
  zero : X 0 = 0
  derivative : ∀ s, 0 ≤ s → HasDerivAt X (M s) s
  slope_pos : ∀ s, 0 ≤ s → 0 < M s
  unbounded : Tendsto X atTop atTop

/-- Inverse on the closed ray; values outside the ray are unused. -/
noncomputable def areaInverse (X : ℝ → ℝ) : ℝ → ℝ :=
  Function.invFunOn X (Ici 0)

namespace AreaCoordinate

variable {X M : ℝ → ℝ} (hX : AreaCoordinate X M)

include hX

theorem continuousOn : ContinuousOn X (Ici 0) :=
  fun s hs => (hX.derivative s hs).continuousAt.continuousWithinAt

theorem strictMonoOn : StrictMonoOn X (Ici 0) := by
  apply strictMonoOn_of_deriv_pos (convex_Ici 0) hX.continuousOn
  intro s hs
  simp only [interior_Ici, mem_Ioi] at hs
  have hs0 : 0 ≤ s := hs.le
  rw [(hX.derivative s hs0).deriv]
  exact hX.slope_pos s hs0

theorem nonneg {s : ℝ} (hs : 0 ≤ s) : 0 ≤ X s := by
  simpa only [hX.zero] using hX.strictMonoOn.monotoneOn (by simp) hs hs

theorem pos {s : ℝ} (hs : 0 < s) : 0 < X s := by
  simpa only [hX.zero] using hX.strictMonoOn (by simp) hs.le hs

theorem surj {ξ : ℝ} (hξ : 0 ≤ ξ) : ∃ s ∈ Ici (0 : ℝ), X s = ξ := by
  obtain ⟨s, hsX, hs⟩ :=
    ((hX.unbounded.eventually_ge_atTop ξ).and (eventually_ge_atTop 0)).exists
  obtain ⟨t, ht, heq⟩ := intermediate_value_Icc hs
    (hX.continuousOn.mono Icc_subset_Ici_self) (by simpa [hX.zero] using And.intro hξ hsX)
  exact ⟨t, ht.1, heq⟩

theorem right_inv {ξ : ℝ} (hξ : 0 ≤ ξ) : X (areaInverse X ξ) = ξ :=
  Function.invFunOn_eq (hX.surj hξ)

theorem inverse_nonneg {ξ : ℝ} (hξ : 0 ≤ ξ) : 0 ≤ areaInverse X ξ :=
  Function.invFunOn_mem (hX.surj hξ)

theorem left_inv {s : ℝ} (hs : 0 ≤ s) : areaInverse X (X s) = s :=
  hX.strictMonoOn.injOn.leftInvOn_invFunOn hs

theorem inverse_zero : areaInverse X 0 = 0 := by
  simpa only [hX.zero] using hX.left_inv (le_refl 0)

theorem inverse_pos {ξ : ℝ} (hξ : 0 < ξ) : 0 < areaInverse X ξ := by
  rcases eq_or_lt_of_le (hX.inverse_nonneg hξ.le) with heq | hpos
  · have h := hX.right_inv hξ.le
    rw [← heq, hX.zero] at h
    exact False.elim (hξ.ne' h.symm)
  · exact hpos

theorem inverse_strictMonoOn : StrictMonoOn (areaInverse X) (Ici 0) := by
  intro ξ hξ η hη hξη
  apply (hX.strictMonoOn.lt_iff_lt (hX.inverse_nonneg hξ) (hX.inverse_nonneg hη)).mp
  simpa only [hX.right_inv hξ, hX.right_inv hη] using hξη

theorem inverse_image : Ici (0 : ℝ) ⊆ areaInverse X '' Ici 0 := by
  intro s hs
  exact ⟨X s, hX.nonneg hs, hX.left_inv hs⟩

theorem inverse_continuousAt {ξ : ℝ} (hξ : 0 < ξ) :
    ContinuousAt (areaInverse X) ξ := by
  apply hX.inverse_strictMonoOn.continuousAt_of_image_mem_nhds (Ici_mem_nhds hξ)
  exact mem_of_superset (Ici_mem_nhds (hX.inverse_pos hξ)) hX.inverse_image

theorem inverse_continuousOn : ContinuousOn (areaInverse X) (Ici 0) := by
  intro ξ hξ
  change 0 ≤ ξ at hξ
  rcases eq_or_lt_of_le hξ with rfl | hξ
  · apply hX.inverse_strictMonoOn.continuousWithinAt_right_of_image_mem_nhdsWithin
      self_mem_nhdsWithin
    rw [hX.inverse_zero]
    exact mem_of_superset self_mem_nhdsWithin hX.inverse_image
  · exact (hX.inverse_continuousAt hξ).continuousWithinAt

theorem inverse_hasDerivAt {ξ : ℝ} (hξ : 0 < ξ) :
    HasDerivAt (areaInverse X) (M (areaInverse X ξ))⁻¹ ξ := by
  apply HasDerivAt.of_local_left_inverse (hX.inverse_continuousAt hξ)
    (hX.derivative _ (hX.inverse_nonneg hξ.le)) (hX.slope_pos _ (hX.inverse_nonneg hξ.le)).ne'
  filter_upwards [Ioi_mem_nhds hξ] with η hη
  exact hX.right_inv hη.le

theorem inverse_tendsto_tip :
    Tendsto (areaInverse X) (𝓝[>] (0 : ℝ)) (𝓝[>] (0 : ℝ)) := by
  apply tendsto_nhdsWithin_iff.mpr
  constructor
  · have h := hX.inverse_continuousOn 0 (by simp)
    rw [ContinuousWithinAt, hX.inverse_zero] at h
    exact h.mono_left (nhdsWithin_mono 0 Ioi_subset_Ici_self)
  · filter_upwards [self_mem_nhdsWithin] with ξ hξ
    exact hX.inverse_pos hξ

end AreaCoordinate
end BryantVerification
