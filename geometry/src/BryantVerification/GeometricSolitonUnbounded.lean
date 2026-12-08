import BryantVerification.GeometricSolitonSigns

/-! # The sphere radius is unbounded, as a consequence of the soliton equations -/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology

private theorem monotoneOn_ray_of_nonneg_derivative {f d : ℝ → ℝ}
    (hd : ∀ r, 1 ≤ r → HasDerivAt f (d r) r)
    (hp : ∀ r, 1 ≤ r → 0 ≤ d r) : MonotoneOn f (Ici 1) := by
  apply monotoneOn_of_deriv_nonneg (convex_Ici 1)
    (fun r hr => (hd r hr).continuousAt.continuousWithinAt)
  · intro r hr
    have hr1 : 1 ≤ r := (by simpa only [interior_Ici, mem_Ioi] using hr : 1 < r).le
    exact (hd r hr1).differentiableAt.differentiableWithinAt
  · intro r hr
    have hr1 : 1 ≤ r := (by simpa only [interior_Ici, mem_Ioi] using hr : 1 < r).le
    rw [(hd r hr1).deriv]
    exact hp r hr1

/-- A bounded positive concave warp is incompatible with the steady soliton
equations in dimension greater than two.  The proof gives a positive lower
bound for its slope under the hypothetical bound. -/
theorem warp_unbounded_of_soliton
    {n : ℝ} (hn : 2 < n) {φ u v K : ℝ → ℝ}
    (hφ : ∀ r, 0 < r → HasDerivAt φ (u r) r)
    (hu : ∀ r, 0 < r → HasDerivAt u (φ r * K r) r)
    (hv : ∀ r, 0 < r → HasDerivAt v ((n - 1) * K r) r)
    (hφpos : ∀ r, 0 < r → 0 < φ r)
    (hupos : ∀ r, 0 < r → 0 < u r)
    (hule : ∀ r, 0 < r → u r ≤ 1)
    (hK : ∀ r, 0 < r → K r ≤ 0)
    (hsph : ∀ r, 0 < r →
      φ r ^ 2 * K r + (n - 2) * (u r ^ 2 - 1) - φ r * u r * v r = 0) :
    Tendsto φ atTop atTop := by
  have hmono : MonotoneOn φ (Ici 1) := monotoneOn_ray_of_nonneg_derivative
    (fun r hr => hφ r (by linarith)) (fun r hr => (hupos r (by linarith)).le)
  have hnb : ¬ BddAbove (φ '' Ici 1) := by
    rintro ⟨B, hB⟩
    have hB' : ∀ r, 1 ≤ r → φ r ≤ B := fun r hr => hB ⟨r, hr, rfl⟩
    let a := φ 1
    have ha : 0 < a := hφpos 1 one_pos
    have haB : a ≤ B := hB' 1 le_rfl
    have hBp : 0 < B := ha.trans_le haB
    have haφ : ∀ r, 1 ≤ r → a ≤ φ r := fun r hr => hmono (by simp) hr hr
    let Q : ℝ → ℝ := fun r => v r - (n - 1) / a * u r
    let DQ : ℝ → ℝ := fun r => (n - 1) * K r - (n - 1) / a * (φ r * K r)
    have hQd : ∀ r, 1 ≤ r → HasDerivAt Q (DQ r) r := by
      intro r hr
      exact (hv r (by linarith)).sub ((hu r (by linarith)).const_mul ((n - 1) / a))
    have hQp : ∀ r, 1 ≤ r → 0 ≤ DQ r := by
      intro r hr
      have hk := hK r (by linarith)
      have hleft : a - φ r ≤ 0 := sub_nonpos.mpr (haφ r hr)
      have hmul := mul_nonneg_of_nonpos_of_nonpos hleft hk
      have hcoef : 0 < (n - 1) / a := div_pos (by linarith) ha
      have heq : DQ r = (n - 1) / a * ((a - φ r) * K r) := by
        dsimp [DQ]
        field_simp [ha.ne']
      rw [heq]
      exact mul_nonneg hcoef.le hmul
    have hQmono := monotoneOn_ray_of_nonneg_derivative hQd hQp
    let C := |Q 1| + 1
    have hCp : 0 < C := by dsimp [C]; positivity
    have hvlower : ∀ r, 1 ≤ r → -C ≤ v r := by
      intro r hr
      have hq := hQmono (by simp) hr hr
      have hterm : 0 ≤ (n - 1) / a * u r :=
        mul_nonneg (div_pos (by linarith) ha).le (hupos r (by linarith)).le
      have habs := neg_abs_le (Q 1)
      dsimp only [Q] at hq
      dsimp only [C]
      linarith
    let D := n - 2 + B * C
    have hDp : 0 < D := by dsimp [D]; exact add_pos (by linarith) (mul_pos hBp hCp)
    let δ := (n - 2) / D
    have hδ : 0 < δ := div_pos (by linarith) hDp
    have hδu : ∀ r, 1 ≤ r → δ ≤ u r := by
      intro r hr
      have hr0 : 0 < r := by linarith
      have hup := hupos r hr0
      have hup1 := hule r hr0
      have hcurv : φ r ^ 2 * K r ≤ 0 :=
        mul_nonpos_of_nonneg_of_nonpos (sq_nonneg _) (hK r hr0)
      have hvprod : 0 ≤ φ r * u r * (v r + C) :=
        mul_nonneg (mul_pos (hφpos r hr0) hup).le (by linarith [hvlower r hr])
      have hBprod : 0 ≤ (B - φ r) * (u r * C) :=
        mul_nonneg (sub_nonneg.mpr (hB' r hr)) (mul_pos hup hCp).le
      have hu2 : u r ^ 2 ≤ u r := by nlinarith
      have hscale := mul_le_mul_of_nonneg_left hu2 (by linarith : 0 ≤ n - 2)
      have hineq : n - 2 ≤ D * u r := by
        dsimp only [D]
        nlinarith [hsph r hr0]
      exact (div_le_iff₀ hDp).mpr (by nlinarith)
    let G : ℝ → ℝ := fun r => φ r - δ * r
    have hGd : ∀ r, 1 ≤ r → HasDerivAt G (u r - δ) r := by
      intro r hr
      apply ((hφ r (by linarith)).sub
        ((hasDerivAt_id' (x := r)).const_mul δ)).congr_deriv
      ring
    have hGmono := monotoneOn_ray_of_nonneg_derivative hGd
      (fun r hr => sub_nonneg.mpr (hδu r hr))
    let r := 1 + (B - a + 1) / δ
    have hr : 1 ≤ r := by
      have hnum : 0 < B - a + 1 := by linarith
      have hdiv := div_pos hnum hδ
      dsimp only [r]
      linarith
    have hgr := hGmono (by simp) hr hr
    have hbr := hB' r hr
    have heq : δ * r = δ + B - a + 1 := by dsimp [r]; field_simp [hδ.ne']; ring
    dsimp only [G] at hgr
    change a - δ * 1 ≤ φ r - δ * r at hgr
    nlinarith
  apply tendsto_atTop.mpr
  intro b
  obtain ⟨y, ⟨r, hr, rfl⟩, hy⟩ := not_bddAbove_iff.mp hnb b
  filter_upwards [eventually_ge_atTop r] with t ht
  exact hy.le.trans (hmono hr (hr.trans ht) ht)

namespace RegularGeometricSoliton

variable {N : ℕ} (c : RegularGeometricSoliton N)

noncomputable def warp (r : ℝ) : ℝ := r * Real.sqrt (c.A (r ^ 2))

noncomputable def warpSlope (r : ℝ) : ℝ :=
  radialAreaSlope c.A c.A1 (r ^ 2) / Real.sqrt (c.A (r ^ 2))

def potentialSlope (r : ℝ) : ℝ := 2 * r * c.F1 (r ^ 2)

theorem warp_pos {r : ℝ} (hr : 0 < r) : 0 < c.warp r :=
  mul_pos hr (Real.sqrt_pos.mpr (c.A_pos _))

theorem warpSlope_pos {r : ℝ} (hr : 0 < r) : 0 < c.warpSlope r :=
  div_pos (c.area_increasing _ (sq_pos_of_pos hr)) (Real.sqrt_pos.mpr (c.A_pos _))

theorem warpSlope_sq (r : ℝ) : c.warpSlope r ^ 2 = radialProfile c.A c.A1 (r ^ 2) := by
  unfold warpSlope radialProfile
  rw [div_pow, Real.sq_sqrt (c.A_pos _).le]

theorem warpSlope_le_one {r : ℝ} (hr : 0 < r) : c.warpSlope r ≤ 1 := by
  have hh := c.profile_lt_one (sq_pos_of_pos hr)
  rw [← c.warpSlope_sq] at hh
  have hp := c.warpSlope_pos hr
  nlinarith

theorem warp_hasDerivAt {r : ℝ} (_hr : 0 < r) : HasDerivAt c.warp (c.warpSlope r) r := by
  have hsq := (hasDerivAt_id' (x := r)).pow 2
  have hA := (c.coefficients.hAd (r ^ 2)).comp r hsq
  have hS := (Real.hasDerivAt_sqrt (c.A_pos (r ^ 2)).ne').comp r hA
  simp only [Function.comp_def, Pi.pow_apply, Nat.cast_ofNat, Nat.reduceSub,
    pow_one, mul_one] at hS
  have hd := (hasDerivAt_id' (x := r)).mul hS
  apply hd.congr_deriv
  simp only [one_mul]
  unfold warpSlope radialAreaSlope
  field_simp [(Real.sqrt_pos.mpr (c.A_pos (r ^ 2))).ne']
  nlinarith [Real.sq_sqrt (c.A_pos (r ^ 2)).le]

theorem warpSlope_hasDerivAt {r : ℝ} (_hr : 0 < r) :
    HasDerivAt c.warpSlope (c.warp r * radialProfileSlope c.A c.A1 c.A2 (r ^ 2)) r := by
  have hsq := (hasDerivAt_id' (x := r)).pow 2
  have hM := (c.areaSlope_hasDerivAt (r ^ 2)).comp r hsq
  have hA := (c.coefficients.hAd (r ^ 2)).comp r hsq
  have hS := (Real.hasDerivAt_sqrt (c.A_pos (r ^ 2)).ne').comp r hA
  simp only [Function.comp_def, Pi.pow_apply, Nat.cast_ofNat, Nat.reduceSub,
    pow_one, mul_one] at hM hS
  have hd := hM.div hS (Real.sqrt_pos.mpr (c.A_pos (r ^ 2))).ne'
  apply hd.congr_deriv
  unfold warp radialProfileSlope radialAreaSlope
  generalize hroot : Real.sqrt (c.A (r ^ 2)) = z
  have hz : z ^ 2 = c.A (r ^ 2) := by rw [← hroot]; exact Real.sq_sqrt (c.A_pos _).le
  have hz0 : z ≠ 0 := by rw [← hroot]; exact (Real.sqrt_pos.mpr (c.A_pos _)).ne'
  rw [← hz]
  field_simp [hz0]

theorem potentialSlope_hasDerivAt {r : ℝ} (hr : 0 < r) :
    HasDerivAt c.potentialSlope
      (((N : ℝ) - 1) * radialProfileSlope c.A c.A1 c.A2 (r ^ 2)) r := by
  have hd := ((hasDerivAt_id' (x := r)).const_mul 2).mul
    ((c.potential_derivative (r ^ 2)).comp r ((hasDerivAt_id' (x := r)).pow 2))
  apply hd.congr_deriv
  have heq := c.radial_equation (sq_pos_of_pos hr)
  simp only [Function.comp_def, Pi.pow_apply]
  linear_combination heq

theorem warp_spherical_equation {r : ℝ} (hr : 0 < r) :
    c.warp r ^ 2 * radialProfileSlope c.A c.A1 c.A2 (r ^ 2) +
      ((N : ℝ) - 2) * (c.warpSlope r ^ 2 - 1) -
      c.warp r * c.warpSlope r * c.potentialSlope r = 0 := by
  have heq := c.spherical_equation (sq_pos_of_pos hr)
  rw [c.warpSlope_sq]
  have hprod : c.warp r * c.warpSlope r = r * radialAreaSlope c.A c.A1 (r ^ 2) := by
    unfold warp warpSlope
    field_simp [(Real.sqrt_pos.mpr (c.A_pos (r ^ 2))).ne']
  rw [hprod]
  unfold warp potentialSlope
  rw [mul_pow, Real.sq_sqrt (c.A_pos _).le]
  unfold radialArea at heq
  linear_combination -1 * heq

theorem warp_unbounded : Tendsto c.warp atTop atTop :=
  warp_unbounded_of_soliton c.dimension_real
    (fun _ hr => c.warp_hasDerivAt hr)
    (fun _ hr => c.warpSlope_hasDerivAt hr)
    (fun _ hr => c.potentialSlope_hasDerivAt hr)
    (fun _ hr => c.warp_pos hr) (fun _ hr => c.warpSlope_pos hr)
    (fun _ hr => c.warpSlope_le_one hr)
    (fun _ hr => c.radial_concavity _ (sq_pos_of_pos hr))
    (fun _ hr => c.warp_spherical_equation hr)

theorem area_unbounded : Tendsto (radialArea c.A) atTop atTop := by
  have h := c.warp_unbounded.comp Real.tendsto_sqrt_atTop
  apply tendsto_atTop.mpr
  intro b
  filter_upwards [h.eventually_ge_atTop (max b 1), eventually_gt_atTop (0 : ℝ)] with s hh hs
  change max b 1 ≤ c.warp (Real.sqrt s) at hh
  have heq : c.warp (Real.sqrt s) ^ 2 = radialArea c.A s := by
    unfold warp radialArea
    rw [mul_pow, Real.sq_sqrt hs.le, Real.sq_sqrt (c.A_pos _).le]
  have hb := le_max_left b 1
  have h1 := le_max_right b 1
  rw [← heq]
  nlinarith [sq_nonneg (c.warp (Real.sqrt s) - 1)]

end RegularGeometricSoliton
end BryantVerification
