import BryantVerification.ReconstructionSmooth
import BryantVerification.BryantSolitonComplete
import BryantVerification.CoordinateSmooth

/-!
# Smoothness of the certified Cartesian soliton

The public data need not have smooth extensions to negative squared radii.
Reconstruction supplies representatives smooth at every nonnegative argument,
and the radius and slope identities identify their geometric fields with the
given metric and potential. The potential's additive constant is retained.
-/

namespace BryantVerification

open Set Filter CartesianChart
open scoped ContDiff Topology

theorem BryantSolitonData.exists_smooth_reconstruction {N : ℕ} (d : BryantSolitonData N)
    (hN : SupportedBryantDimension (N : ℝ)) :
    ∃ A B F : ℝ → ℝ, (∀ s, 0 < A s) ∧
      (∀ s, 0 ≤ s → ContDiffAt ℝ ∞ A s) ∧
      (∀ s, 0 ≤ s → ContDiffAt ℝ ∞ B s) ∧
      (∀ s, 0 ≤ s → ContDiffAt ℝ ∞ F s) ∧
      EqOn d.A A (Ici 0) ∧ EqOn d.B B (Ici 0) ∧
      ∀ s, 0 ≤ s → d.Fp s = F s + (d.Fp 0 - F 0) := by
  have hn : 3 ≤ (N : ℝ) ∧ (N : ℝ) ≤ 6 := by
    rcases hN with h | h | h | h <;> constructor <;> linarith
  obtain ⟨δ, hδ, hgerm⟩ := d.profile.2.2.2.1
  have hc := d.profile.2.2.2.2.1
  have hpos : ∀ t, 0 ≤ t → 0 < d.h t := fun _ ht => d.profile.height_pos ht
  have htail := d.profile.2.2.2.2.2.2.2.2.2.2.1
  have hpd := d.profile.2.2.2.2.2.1
  have hq := d.profile.2.2.2.2.2.2.1
  have hpc : ∀ t, 0 < t → ContinuousAt d.p t :=
    fun t ht => (hq t ht).choose_spec.1.continuousAt
  obtain ⟨A, A1, A2, B, B1, B2, hD, hApos, hAan, hA0, hrad, -, -⟩ :=
    exists_coefficientData_of_profile hn.1 hn.2 hc hpos htail hpd hpc hδ hgerm
  obtain ⟨F, F1, F2, hFd, -, -, hsl, hFan⟩ :=
    exists_potential_of_profile_analytic_tip hn.1 hn.2 hc hpos htail hpd hpc hq
      hδ hgerm hAan hApos hrad
  have hAA : EqOn d.A A (Ici 0) := by
    intro s hs
    change 0 ≤ s at hs
    rcases eq_or_lt_of_le hs with rfl | hs
    · exact d.metric.1.trans hA0.symm
    · have hr := Real.sqrt_pos.mpr hs
      have heq := (d.radius _ hr).symm.trans (hrad _ hr)
      rw [Real.sq_sqrt hs.le] at heq
      exact mul_left_cancel₀ hs.ne' heq
  have hBBpos : EqOn d.B B (Ioi 0) := by
    intro s hs
    change 0 < s at hs
    have h1 := d.metric.2.2.1 s
    have h2 := hD.hnorm s
    have hA := hAA hs.le
    have heq : s * d.B s = s * B s := by linarith
    exact mul_left_cancel₀ hs.ne' heq
  have hBc : Continuous B := continuous_iff_continuousAt.mpr fun s => (hD.hBd s).continuousAt
  have hBB : EqOn d.B B (Ici 0) := by
    simpa only [closure_Ioi] using hBBpos.closure d.contB hBc
  have hF1 : EqOn d.F1 F1 (Ioi 0) := by
    intro s hs
    have hr := Real.sqrt_pos.mpr hs
    have heq := (d.slope _ hr).trans (hsl _ hr).symm
    rw [Real.mul_self_sqrt hs.le] at heq
    exact mul_left_cancel₀ (mul_ne_zero two_ne_zero hr.ne') heq
  refine ⟨A, B, F, hApos,
    fun s hs => (coefficient_contDiffAt_nonneg d.profile hD hAan hA0 hrad hs).1,
    fun s hs => (coefficient_contDiffAt_nonneg d.profile hD hAan hA0 hrad hs).2,
    fun s hs => potential_contDiffAt_nonneg d.profile hFd hFan hsl hs, hAA, hBB, ?_⟩
  intro s hs
  rcases eq_or_lt_of_le hs with rfl | hs
  · ring
  · have hd : ∀ t ∈ Ioo (0 : ℝ) s,
        HasDerivAt (fun u => d.Fp u - F u) 0 t := by
      intro t ht
      have hsub := (d.potential t).sub (hFd t)
      rw [hF1 ht.1, sub_self] at hsub
      exact hsub
    have hcont : ContinuousOn (fun u => d.Fp u - F u) (Icc (0 : ℝ) s) :=
      fun t _ => ((d.potential t).sub (hFd t)).continuousAt.continuousWithinAt
    obtain ⟨t, -, heq⟩ := exists_hasDerivAt_eq_slope
      (fun u => d.Fp u - F u) (fun _ => (0 : ℝ)) hs hcont hd
    have hz : (d.Fp s - F s) - (d.Fp 0 - F 0) = 0 :=
      (div_eq_zero_iff.mp heq.symm).resolve_right (by linarith)
    linarith

/-- The actual Cartesian metric is smooth on all of Euclidean space. -/
theorem BryantSolitonData.metric_contDiff {N : ℕ} (d : BryantSolitonData N)
    (hN : SupportedBryantDimension (N : ℝ)) (i j : Fin N) :
    ContDiff ℝ ∞ (fun x => gCart (N := N) d.A d.B x i j) := by
  obtain ⟨A, B, F, -, hAs, hBs, -, hAA, hBB, -⟩ := d.exists_smooth_reconstruction hN
  have hA := contDiff_comp_sq_of_nonneg (N := N) hAs
  have hB := contDiff_comp_sq_of_nonneg (N := N) hBs
  have heq : gCart (N := N) d.A d.B = gCart A B := by
    funext x i j
    simp only [gCart, Matrix.of_apply, hAA (sq_nonneg' x), hBB (sq_nonneg' x)]
  rw [heq]
  change ContDiff ℝ ∞ (fun x : Fin N → ℝ =>
    A (sq x) * (if i = j then 1 else 0) + B (sq x) * (x i * x j))
  exact (hA.mul contDiff_const).add (hB.mul ((contDiff_apply ℝ ℝ i).mul (contDiff_apply ℝ ℝ j)))

/-- The inverse matrix field is smooth everywhere as well. -/
theorem BryantSolitonData.inverse_metric_contDiff {N : ℕ} (d : BryantSolitonData N)
    (hN : SupportedBryantDimension (N : ℝ)) (i j : Fin N) :
    ContDiff ℝ ∞ (fun x => ginvCart (N := N) d.A d.B x i j) := by
  obtain ⟨A, B, F, hApos, hAs, hBs, -, hAA, hBB, -⟩ := d.exists_smooth_reconstruction hN
  have hA := contDiff_comp_sq_of_nonneg (N := N) hAs
  have hB := contDiff_comp_sq_of_nonneg (N := N) hBs
  have heq : ginvCart (N := N) d.A d.B = ginvCart A B := by
    funext x i j
    simp only [ginvCart, Matrix.of_apply, hAA (sq_nonneg' x), hBB (sq_nonneg' x)]
  rw [heq]
  unfold ginvCart
  dsimp only [Matrix.of_apply]
  exact (contDiff_const.div hA (fun x => (hApos (sq x)).ne')).mul
    (contDiff_const.sub (hB.mul ((contDiff_apply ℝ ℝ i).mul (contDiff_apply ℝ ℝ j))))

/-- The geometric potential, including its freely chosen constant, is smooth. -/
theorem BryantSolitonData.potential_contDiff {N : ℕ} (d : BryantSolitonData N)
    (hN : SupportedBryantDimension (N : ℝ)) :
    ContDiff ℝ ∞ (fun x : Fin N → ℝ => d.Fp (sq x)) := by
  obtain ⟨A, B, F, -, -, -, hFs, -, -, hF⟩ := d.exists_smooth_reconstruction hN
  have heq : (fun x : Fin N → ℝ => d.Fp (sq x)) =
      fun x => F (sq x) + (d.Fp 0 - F 0) := funext fun x => hF _ (sq_nonneg' x)
  rw [heq]
  exact (contDiff_comp_sq_of_nonneg hFs).add contDiff_const

theorem BryantSolitonData.christoffel_contDiff {N : ℕ} (d : BryantSolitonData N)
    (hN : SupportedBryantDimension (N : ℝ)) (k i j : Fin N) :
    ContDiff ℝ ∞ (fun x => christoffel (gCart d.A d.B) (ginvCart d.A d.B) x k i j) :=
  BryantVerification.christoffel_contDiff (d.metric_contDiff hN) (d.inverse_metric_contDiff hN) k i j

theorem BryantSolitonData.riemann_contDiff {N : ℕ} (d : BryantSolitonData N)
    (hN : SupportedBryantDimension (N : ℝ)) (r s i j : Fin N) :
    ContDiff ℝ ∞ (fun x => riemann (gCart d.A d.B) (ginvCart d.A d.B) x r s i j) :=
  BryantVerification.riemann_contDiff (d.metric_contDiff hN) (d.inverse_metric_contDiff hN) r s i j

theorem BryantSolitonData.ricci_contDiff {N : ℕ} (d : BryantSolitonData N)
    (hN : SupportedBryantDimension (N : ℝ)) (i j : Fin N) :
    ContDiff ℝ ∞ (fun x => ricci (gCart d.A d.B) (ginvCart d.A d.B) x i j) :=
  BryantVerification.ricci_contDiff (d.metric_contDiff hN) (d.inverse_metric_contDiff hN) i j

end BryantVerification
