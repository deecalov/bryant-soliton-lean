import BryantVerification.GeometricScalarTipGerm
import BryantVerification.ScalarDirectUniqueness

/-! # Direct comparison of two existing geometric competitors -/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology

set_option backward.isDefEq.respectTransparency false

namespace GeometricSolitonCompetitor

variable {N : ℕ} (c e : GeometricSolitonCompetitor N)

theorem selfRadius_sqrt {r : ℝ} (hr : 0 < r) :
    Real.sqrt (radialArea c.A (r ^ 2) * c.scalarHeight (radialArea c.A (r ^ 2))) =
      r * radialAreaSlope c.A c.A1 (r ^ 2) := by
  rw [c.scalarHeight_area (sq_nonneg r)]
  have heq : radialArea c.A (r ^ 2) * radialProfile c.A c.A1 (r ^ 2) =
      (r * radialAreaSlope c.A c.A1 (r ^ 2)) ^ 2 := by
    unfold radialArea radialProfile
    field_simp [c.coefficients.hAne (r ^ 2)]
  rw [heq, Real.sqrt_sq (mul_pos hr (c.area_increasing _ (sq_pos_of_pos hr))).le]

theorem selfRadius_hasDerivAt {r : ℝ} (hr : 0 < r) :
    HasDerivAt (fun t => reconRadius c.scalarHeight (radialArea c.A (t ^ 2))) 1 r := by
  have hd := (reconRadius_hasDerivAt c.scalarHeight_continuousOn
    (fun η hη => c.scalarHeight_pos hη) (c.areaCoordinate.pos (sq_pos_of_pos hr))).comp r
    ((c.area_hasDerivAt (r ^ 2)).comp r ((hasDerivAt_id' (x := r)).pow 2))
  apply hd.congr_deriv
  unfold reconIntegrand
  rw [c.selfRadius_sqrt hr]
  field_simp [hr.ne', (c.area_increasing _ (sq_pos_of_pos hr)).ne']
  ring

theorem selfRadius_eq {r : ℝ} (hr : 0 ≤ r) :
    reconRadius c.scalarHeight (radialArea c.A (r ^ 2)) = r := by
  rcases eq_or_lt_of_le hr with rfl | hr
  · simp [radialArea, reconRadius_zero]
  · have hAc : Continuous c.A := continuous_iff_continuousAt.mpr fun s =>
      (c.coefficients.hAd s).continuousAt
    have hXc : Continuous (fun t => radialArea c.A (t ^ 2)) := by
      unfold radialArea
      fun_prop
    have hc := (reconRadius_continuousOn c.scalarHeight_continuousOn
      (fun η hη => c.scalarHeight_pos hη)).comp hXc.continuousOn
      (s := Icc 0 r) (fun t _ => c.areaCoordinate.nonneg (sq_nonneg t))
    obtain ⟨t, -, heq⟩ := exists_hasDerivAt_eq_slope
      (fun t => reconRadius c.scalarHeight (radialArea c.A (t ^ 2)))
      (fun _ => (1 : ℝ)) hr hc (fun t ht => c.selfRadius_hasDerivAt ht.1)
    simp only [zero_pow (by omega : 2 ≠ 0), radialArea, zero_mul, reconRadius_zero,
      sub_zero] at heq
    simpa only [radialArea, one_mul] using (div_eq_iff hr.ne').mp heq.symm

theorem radius_eq_of_height_eq (hh : EqOn c.scalarHeight e.scalarHeight (Ici 0))
    {ξ : ℝ} (hξ : 0 ≤ ξ) : reconRadius c.scalarHeight ξ = reconRadius e.scalarHeight ξ := by
  unfold reconRadius
  apply intervalIntegral.integral_congr
  intro η hη
  rw [uIcc_of_le hξ] at hη
  simp only [reconIntegrand, hh hη.1]

theorem A_eqOn_of_height_eq (hh : EqOn c.scalarHeight e.scalarHeight (Ici 0)) :
    EqOn c.A e.A (Ici 0) := by
  intro s hs
  change 0 ≤ s at hs
  rcases eq_or_lt_of_le hs with rfl | hs
  · exact c.A_zero.trans e.A_zero.symm
  · have hc := c.selfRadius_eq (Real.sqrt_nonneg s)
    have he := e.selfRadius_eq (Real.sqrt_nonneg s)
    rw [Real.sq_sqrt hs.le] at hc he
    have harea : radialArea c.A s = radialArea e.A s := by
      apply (reconRadius_strictMonoOn c.scalarHeight_continuousOn
        (fun η hη => c.scalarHeight_pos hη)).injOn
        (c.areaCoordinate.nonneg hs.le) (e.areaCoordinate.nonneg hs.le)
      rw [c.radius_eq_of_height_eq e hh (e.areaCoordinate.nonneg hs.le), hc, he]
    exact mul_left_cancel₀ hs.ne' harea

theorem B_eqOn_of_A_eqOn (hA : EqOn c.A e.A (Ici 0)) : EqOn c.B e.B (Ici 0) := by
  have hpos : EqOn c.B e.B (Ioi 0) := by
    intro s hs
    change 0 < s at hs
    have h₁ := c.coefficients.hnorm s
    have h₂ := e.coefficients.hnorm s
    apply mul_left_cancel₀ hs.ne'
    rw [hA hs.le] at h₁
    linarith
  have hc : Continuous c.B := continuous_iff_continuousAt.mpr fun s =>
    (c.coefficients.hBd s).continuousAt
  have he : Continuous e.B := continuous_iff_continuousAt.mpr fun s =>
    (e.coefficients.hBd s).continuousAt
  simpa only [closure_Ioi] using hpos.closure hc he

theorem F1_eqOn_of_scalar_eq
    (hh : EqOn c.scalarHeight e.scalarHeight (Ici 0))
    (hp : EqOn c.scalarSlope e.scalarSlope (Ioi 0)) : EqOn c.F1 e.F1 (Ioi 0) := by
  have hA := c.A_eqOn_of_height_eq e hh
  intro s hs
  change 0 < s at hs
  have hA1 : c.A1 s = e.A1 s :=
    ((c.coefficients.hAd s).congr_of_eventuallyEq
      (hA.eventuallyEq_of_mem (Ici_mem_nhds hs)).symm).unique (e.coefficients.hAd s)
  have harea : radialArea c.A s = radialArea e.A s := by simp only [radialArea, hA hs.le]
  have hM : radialAreaSlope c.A c.A1 s = radialAreaSlope e.A e.A1 s := by
    simp only [radialAreaSlope, hA hs.le, hA1]
  have hH : radialProfile c.A c.A1 s = radialProfile e.A e.A1 s := by
    simp only [radialProfile, hM, hA hs.le]
  have hK : radialProfileSlope c.A c.A1 c.A2 s = radialProfileSlope e.A e.A1 e.A2 s := by
    rw [← c.scalarSlope_area hs.le, hp (c.areaCoordinate.pos hs), harea, e.scalarSlope_area hs.le]
  have hc := c.spherical_equation hs
  have he := e.spherical_equation hs
  rw [hM, harea, hH, hK] at hc
  apply mul_left_cancel₀ (mul_ne_zero (mul_ne_zero two_ne_zero hs.ne')
    (e.area_increasing s hs).ne')
  linear_combination hc - he

theorem potential_sub_eq_of_scalar_eq
    (hh : EqOn c.scalarHeight e.scalarHeight (Ici 0))
    (hp : EqOn c.scalarSlope e.scalarSlope (Ioi 0)) {s : ℝ} (hs : 0 ≤ s) :
    c.Fp s - e.Fp s = c.Fp 0 - e.Fp 0 := by
  rcases eq_or_lt_of_le hs with rfl | hs
  · rfl
  · have hd : ∀ t ∈ Ioo (0 : ℝ) s, HasDerivAt (fun u => c.Fp u - e.Fp u) 0 t := by
      intro t ht
      have h := (c.potential t).sub (e.potential t)
      rw [c.F1_eqOn_of_scalar_eq e hh hp ht.1, sub_self] at h
      exact h
    have hc : ContinuousOn (fun u => c.Fp u - e.Fp u) (Icc (0 : ℝ) s) :=
      fun t _ => ((c.potential t).sub (e.potential t)).continuousAt.continuousWithinAt
    obtain ⟨t, -, heq⟩ := exists_hasDerivAt_eq_slope
      (fun u => c.Fp u - e.Fp u) (fun _ => (0 : ℝ)) hs hc hd
    have hz : (c.Fp s - e.Fp s) - (c.Fp 0 - e.Fp 0) = 0 :=
      (div_eq_zero_iff.mp heq.symm).resolve_right (by linarith)
    exact sub_eq_zero.mp hz

theorem scalar_direct_unique (hc : HasSmoothRadialRepresentative c.A)
    (he : HasSmoothRadialRepresentative e.A) :
    EqOn c.scalarHeight e.scalarHeight (Ici 0) ∧ EqOn c.scalarSlope e.scalarSlope (Ioi 0) := by
  obtain ⟨A, hA, hApos, hAEq⟩ := hc
  obtain ⟨B, hB, hBpos, hBEq⟩ := he
  have hn : (3 : ℝ) ≤ N := by exact_mod_cast c.dimension
  exact positiveScalarSolutions_unique hn
    (fun x hx => c.scalarHeight_hasDerivAt hx) (fun x hx => c.scalarSlope_hasDerivAt hx)
    (fun x hx => e.scalarHeight_hasDerivAt hx) (fun x hx => e.scalarSlope_hasDerivAt hx)
    (fun x hx => c.scalar_residual hx) (fun x hx => e.scalar_residual hx)
    (fun x hx => c.scalarHeight_pos hx.le) (fun x hx => e.scalarHeight_pos hx.le)
    (c.scalarTipGerm_of_smooth_representative hA hApos hAEq)
    (e.scalarTipGerm_of_smooth_representative hB hBpos hBEq)

theorem direct_unique (hc : HasSmoothRadialRepresentative c.A)
    (he : HasSmoothRadialRepresentative e.A) :
    gCart (N := N) c.A c.B = gCart e.A e.B ∧
    ∀ s, 0 ≤ s → c.Fp s - e.Fp s = c.Fp 0 - e.Fp 0 := by
  obtain ⟨hh, hp⟩ := c.scalar_direct_unique e hc he
  have hA := c.A_eqOn_of_height_eq e hh
  have hB := c.B_eqOn_of_A_eqOn e hA
  refine ⟨?_, fun s hs => c.potential_sub_eq_of_scalar_eq e hh hp hs⟩
  funext x i j
  simp only [gCart, Matrix.of_apply, hA (sq_nonneg' x), hB (sq_nonneg' x)]

end GeometricSolitonCompetitor
end BryantVerification
