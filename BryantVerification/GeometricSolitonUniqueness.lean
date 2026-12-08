import BryantVerification.GeometricScalarProfile
import BryantVerification.BryantSolitonUniqueness
import BryantVerification.BryantProfileStrict

/-! # Uniqueness against a geometric competitor in the declared R5 class -/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology

namespace GeometricSolitonCompetitor

variable {N : ℕ} (c : GeometricSolitonCompetitor N) (d : BryantSolitonData N)

theorem height_along_area {s : ℝ} (hs : 0 ≤ s) :
    d.h (radialArea c.A s) = radialProfile c.A c.A1 s :=
  ((c.scalar_unique d.profile).1 _ (c.areaCoordinate.nonneg hs)).symm.trans (c.scalarHeight_area hs)

theorem slope_along_area {s : ℝ} (hs : 0 < s) :
    d.p (radialArea c.A s) = radialProfileSlope c.A c.A1 c.A2 s :=
  ((c.scalar_unique d.profile).2 _ (c.areaCoordinate.pos hs)).symm.trans (c.scalarSlope_area hs.le)

theorem radius_sqrt_identity {r : ℝ} (hr : 0 < r) :
    Real.sqrt (radialArea c.A (r ^ 2) * d.h (radialArea c.A (r ^ 2))) =
      r * radialAreaSlope c.A c.A1 (r ^ 2) := by
  rw [c.height_along_area d (sq_nonneg r)]
  have heq : radialArea c.A (r ^ 2) * radialProfile c.A c.A1 (r ^ 2) =
      (r * radialAreaSlope c.A c.A1 (r ^ 2)) ^ 2 := by
    unfold radialArea radialProfile
    field_simp [c.coefficients.hAne (r ^ 2)]
  rw [heq, Real.sqrt_sq (mul_pos hr (c.area_increasing _ (sq_pos_of_pos hr))).le]

theorem reconstructedRadius_hasDerivAt {r : ℝ} (hr : 0 < r) :
    HasDerivAt (fun t => reconRadius d.h (radialArea c.A (t ^ 2))) 1 r := by
  have hd := (reconRadius_hasDerivAt d.profile.2.2.2.2.1
    (fun η hη => d.profile.height_pos hη) (c.areaCoordinate.pos (sq_pos_of_pos hr))).comp r
    ((c.area_hasDerivAt (r ^ 2)).comp r ((hasDerivAt_id' (x := r)).pow 2))
  apply hd.congr_deriv
  unfold reconIntegrand
  rw [c.radius_sqrt_identity d hr]
  field_simp [hr.ne', (c.area_increasing _ (sq_pos_of_pos hr)).ne']
  ring

/-- Recover the arclength coordinate from the scalar profile.  The constant
of integration is fixed at the regular tip. -/
theorem reconstructedRadius_eq {r : ℝ} (hr : 0 ≤ r) :
    reconRadius d.h (radialArea c.A (r ^ 2)) = r := by
  rcases eq_or_lt_of_le hr with rfl | hr
  · simp [radialArea, reconRadius_zero]
  · have hAc : Continuous c.A := continuous_iff_continuousAt.mpr fun s =>
      (c.coefficients.hAd s).continuousAt
    have hXc : Continuous (fun t => radialArea c.A (t ^ 2)) := by
      unfold radialArea
      fun_prop
    have hc : ContinuousOn (fun t => reconRadius d.h (radialArea c.A (t ^ 2))) (Icc 0 r) :=
      (reconRadius_continuousOn d.profile.2.2.2.2.1
        (fun η hη => d.profile.height_pos hη)).comp hXc.continuousOn
        (fun t _ => c.areaCoordinate.nonneg (sq_nonneg t))
    obtain ⟨t, -, heq⟩ := exists_hasDerivAt_eq_slope
      (fun t => reconRadius d.h (radialArea c.A (t ^ 2))) (fun _ => (1 : ℝ)) hr hc
      (fun t ht => c.reconstructedRadius_hasDerivAt d ht.1)
    simp only [zero_pow (by omega : 2 ≠ 0), radialArea, zero_mul, reconRadius_zero,
      sub_zero] at heq
    simpa only [radialArea, one_mul] using (div_eq_iff hr.ne').mp heq.symm

theorem reconstructedInverse_eq {r : ℝ} (hr : 0 ≤ r) :
    reconInv d.h r = radialArea c.A (r ^ 2) := by
  have h := reconInv_reconRadius d.profile.2.2.2.2.1
    (fun η hη => d.profile.height_pos hη) (c.areaCoordinate.nonneg (sq_nonneg r))
  rwa [c.reconstructedRadius_eq d hr] at h

theorem A_eqOn : EqOn c.A d.A (Ici 0) := by
  intro s hs
  change 0 ≤ s at hs
  rcases eq_or_lt_of_le hs with rfl | hs
  · exact c.A_zero.trans d.metric.1.symm
  · have hr := Real.sqrt_pos.mpr hs
    have heq := (c.reconstructedInverse_eq d hr.le).symm.trans (d.radius _ hr)
    rw [Real.sq_sqrt hs.le] at heq
    exact mul_left_cancel₀ hs.ne' heq

theorem B_eqOn : EqOn c.B d.B (Ici 0) := by
  have hpos : EqOn c.B d.B (Ioi 0) := by
    intro s hs
    change 0 < s at hs
    have h₁ := c.coefficients.hnorm s
    have h₂ := d.metric.2.2.1 s
    have hA := c.A_eqOn d hs.le
    apply mul_left_cancel₀ hs.ne'
    linarith
  have hc : Continuous c.B := continuous_iff_continuousAt.mpr fun s =>
    (c.coefficients.hBd s).continuousAt
  simpa only [closure_Ioi] using hpos.closure hc d.contB

theorem F1_eqOn : EqOn c.F1 d.F1 (Ioi 0) := by
  intro s hs
  change 0 < s at hs
  have hr := Real.sqrt_pos.mpr hs
  have hsp := c.spherical_equation hs
  have hcsl : 2 * Real.sqrt s * c.F1 s = reconSlope (N : ℝ) d.h d.p (Real.sqrt s) := by
    unfold reconSlope reconXd
    rw [c.reconstructedInverse_eq d hr.le, c.radius_sqrt_identity d hr, Real.sq_sqrt hs.le,
      c.height_along_area d hs.le, c.slope_along_area d hs]
    field_simp [hr.ne', (c.area_increasing s hs).ne']
    rw [Real.sq_sqrt hs.le]
    linear_combination hsp
  have hdsl := d.slope (Real.sqrt s) hr
  rw [Real.mul_self_sqrt hs.le] at hdsl
  exact mul_left_cancel₀ (mul_ne_zero two_ne_zero hr.ne') (hcsl.trans hdsl.symm)

theorem potential_sub_eq {s : ℝ} (hs : 0 ≤ s) :
    c.Fp s - d.Fp s = c.Fp 0 - d.Fp 0 := by
  rcases eq_or_lt_of_le hs with rfl | hs
  · rfl
  · have hd : ∀ t ∈ Ioo (0 : ℝ) s, HasDerivAt (fun u => c.Fp u - d.Fp u) 0 t := by
      intro t ht
      have h := (c.potential t).sub (d.potential t)
      rw [c.F1_eqOn d ht.1, sub_self] at h
      exact h
    have hc : ContinuousOn (fun u => c.Fp u - d.Fp u) (Icc (0 : ℝ) s) :=
      fun t _ => ((c.potential t).sub (d.potential t)).continuousAt.continuousWithinAt
    obtain ⟨t, -, heq⟩ := exists_hasDerivAt_eq_slope
      (fun u => c.Fp u - d.Fp u) (fun _ => (0 : ℝ)) hs hc hd
    have hz : (c.Fp s - d.Fp s) - (c.Fp 0 - d.Fp 0) = 0 :=
      (div_eq_zero_iff.mp heq.symm).resolve_right (by linarith)
    exact sub_eq_zero.mp hz

theorem metric_eq : gCart (N := N) c.A c.B = gCart d.A d.B := by
  funext x i j
  have hs : 0 ≤ CartesianChart.sq x := Finset.sum_nonneg fun k _ => mul_self_nonneg (x k)
  simp only [gCart, Matrix.of_apply, c.A_eqOn d hs, c.B_eqOn d hs]

theorem inverse_metric_eq : ginvCart (N := N) c.A c.B = ginvCart d.A d.B := by
  funext x i j
  have hs : 0 ≤ CartesianChart.sq x := Finset.sum_nonneg fun k _ => mul_self_nonneg (x k)
  simp only [ginvCart, Matrix.of_apply, c.A_eqOn d hs, c.B_eqOn d hs]

theorem distance_eq : cartPathInf (N := N) c.A c.B = cartPathInf d.A d.B := by
  funext x y
  simp only [cartPathInf, cartSpeed, c.metric_eq d]

/-- A geometric competitor in the declared class has the certified metric,
the same path distance, and the potential up to its tip constant. -/
theorem unique :
    gCart (N := N) c.A c.B = gCart d.A d.B ∧
    cartPathInf (N := N) c.A c.B = cartPathInf d.A d.B ∧
    ∃ k : ℝ, ∀ x : Fin N → ℝ, c.Fp (CartesianChart.sq x) = d.Fp (CartesianChart.sq x) + k := by
  refine ⟨c.metric_eq d, c.distance_eq d, c.Fp 0 - d.Fp 0, ?_⟩
  intro x
  have hs : 0 ≤ CartesianChart.sq x := Finset.sum_nonneg fun i _ => mul_self_nonneg (x i)
  linarith [c.potential_sub_eq d hs]

end GeometricSolitonCompetitor
end BryantVerification
