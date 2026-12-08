import BryantVerification.TipAnalytic
import Mathlib.Analysis.Calculus.LocalExtr.Basic

/-!
# Uniqueness at the regular singular tip

The Bryant equation is not a regular first-order ODE at `ξ = 0`, so the
ordinary Picard--Lindelöf uniqueness theorem cannot be invoked there.  This
file proves the required one-sided singular uniqueness lemma by a maximum
argument and applies it to the regularized tip equation.
-/

namespace BryantVerification

open Set

/-! ## A regular-singular maximum lemma -/

/-- A scalar regular-singular equation with a positive damping coefficient
has no nonzero solution with zero first jet, provided the zeroth-order term is
small on the interval.  This is the maximum-principle core of tip uniqueness. -/
theorem regularSingular_eq_zero_on_Icc
    {r A B : ℝ} (_hr : 0 ≤ r) (_hA : 0 < A) (hB : 0 ≤ B)
    (hsmall : B * r < A)
    {p q q' C D E : ℝ → ℝ}
    (hp0 : p 0 = 0) (hq0 : q 0 = 0)
    (hp : ∀ x ∈ Icc (0 : ℝ) r, HasDerivAt p (q x) x)
    (hq : ∀ x ∈ Icc (0 : ℝ) r, HasDerivAt q (q' x) x)
    (hC : ∀ x ∈ Icc (0 : ℝ) r, 0 ≤ C x)
    (hD : ∀ x ∈ Icc (0 : ℝ) r, A ≤ D x)
    (hE : ∀ x ∈ Icc (0 : ℝ) r, |E x| ≤ B)
    (hODE : ∀ x ∈ Icc (0 : ℝ) r,
      x * C x * q' x + D x * q x + E x * p x = 0) :
    EqOn p 0 (Icc (0 : ℝ) r) := by
  intro x hx
  have hx0 : 0 ≤ x := hx.1
  have hxr : x ≤ r := hx.2
  have hsub : Icc (0 : ℝ) x ⊆ Icc (0 : ℝ) r :=
    Icc_subset_Icc_right hxr
  have hqcont : ContinuousOn q (Icc (0 : ℝ) x) :=
    HasDerivAt.continuousOn fun y hy => hq y (hsub hy)
  obtain ⟨t, ht, hmax⟩ := isCompact_Icc.exists_isMaxOn
    ⟨0, left_mem_Icc.mpr hx0⟩ hqcont.abs
  have hqt : q t = 0 := by
    by_contra hqt0
    have hQpos : 0 < |q t| := abs_pos.mpr hqt0
    have htpos : 0 < t := by
      rcases ht with ⟨ht0, _⟩
      exact lt_of_le_of_ne ht0 (fun h => hqt0 (by simpa [h] using hq0))
    have hmaxSq : IsMaxOn (fun y => q y ^ 2) (Icc (0 : ℝ) x) t := by
      intro y hy
      have habs := hmax hy
      change |q y| ≤ |q t| at habs
      change q y ^ 2 ≤ q t ^ 2
      rw [← sq_abs (q y), ← sq_abs (q t)]
      exact (sq_le_sq₀ (abs_nonneg _) (abs_nonneg _)).2 habs
    have hlocal : IsLocalMaxOn (fun y => q y ^ 2) (Icc (0 : ℝ) x) t :=
      by
        filter_upwards [self_mem_nhdsWithin] with y hy
        exact hmaxSq hy
    have hdir : -t ∈ posTangentConeAt (Icc (0 : ℝ) x) t := by
      apply mem_posTangentConeAt_of_segment_subset
      simpa using (convex_Icc (0 : ℝ) x).segment_subset ht
        (left_mem_Icc.mpr hx0)
    have hderSq : HasDerivAt (fun y => q y ^ 2) (2 * q t * q' t) t := by
      change HasDerivAt (q ^ 2) (2 * q t * q' t) t
      simpa [pow_two] using (hq t (hsub ht)).pow 2
    have hslope : 0 ≤ q t * q' t := by
      have hnonpos := hlocal.hasFDerivWithinAt_nonpos
        (hasDerivAt_iff_hasFDerivAt.1 hderSq).hasFDerivWithinAt hdir
      have hprod : 0 ≤ t * (2 * q t * q' t) := by
        simpa [smul_eq_mul] using hnonpos
      have := nonneg_of_mul_nonneg_right hprod htpos
      nlinarith
    have htSlope : 0 ≤ t * C t * (q t * q' t) :=
      mul_nonneg (mul_nonneg (le_of_lt htpos) (hC t (hsub ht))) hslope
    have hpBound : |p t| ≤ t * |q t| := by
      have hmv := (convex_Icc (0 : ℝ) x).norm_image_sub_le_of_norm_hasDerivWithin_le
        (fun y hy => (hp y (hsub hy)).hasDerivWithinAt)
        (fun y hy => by
          have h := hmax hy
          change |q y| ≤ |q t| at h
          simpa only [Real.norm_eq_abs] using h)
        (left_mem_Icc.mpr hx0) ht
      simpa [hp0, Real.norm_eq_abs, abs_of_nonneg ht.1, mul_comm] using hmv
    have hDamp : A * |q t| ^ 2 ≤ |E t| * |p t| * |q t| := by
      have heq := hODE t (hsub ht)
      have hDt := hD t (hsub ht)
      have hmulD : A * q t ^ 2 ≤ D t * q t ^ 2 :=
        mul_le_mul_of_nonneg_right hDt (sq_nonneg _)
      have hright : D t * q t ^ 2 ≤ |E t| * |p t| * |q t| := by
        have habsprod : -(E t * p t * q t) ≤ |E t| * |p t| * |q t| := by
          calc
            -(E t * p t * q t) ≤ |E t * p t * q t| := neg_le_abs _
            _ = |E t| * |p t| * |q t| := by rw [abs_mul, abs_mul]
        have heqmul := congrArg (fun z => z * q t) heq
        nlinarith [htSlope]
      simpa only [sq_abs] using hmulD.trans hright
    have hUpper : |E t| * |p t| * |q t| ≤ B * r * |q t| ^ 2 := by
      have hEt := hE t (hsub ht)
      have hBt : B * t ≤ B * r := mul_le_mul_of_nonneg_left (ht.2.trans hxr) hB
      calc
        |E t| * |p t| * |q t|
            ≤ B * (t * |q t|) * |q t| :=
              mul_le_mul_of_nonneg_right
                (mul_le_mul hEt hpBound (abs_nonneg _) hB)
                (abs_nonneg _)
        _ = (B * t) * |q t| ^ 2 := by ring
        _ ≤ (B * r) * |q t| ^ 2 :=
          mul_le_mul_of_nonneg_right hBt (sq_nonneg _)
    have hstrict : B * r * |q t| ^ 2 < A * |q t| ^ 2 :=
      mul_lt_mul_of_pos_right hsmall (sq_pos_of_pos hQpos)
    exact (not_lt_of_ge (hDamp.trans hUpper)) hstrict
  have hqx : q x = 0 := by
    have habs := hmax (right_mem_Icc.mpr hx0)
    change |q x| ≤ |q t| at habs
    rw [hqt, abs_zero] at habs
    exact abs_eq_zero.mp (le_antisymm habs (abs_nonneg _))
  have hpBound : |p x| ≤ x * |q t| := by
    have hmv := (convex_Icc (0 : ℝ) x).norm_image_sub_le_of_norm_hasDerivWithin_le
      (fun y hy => (hp y (hsub hy)).hasDerivWithinAt)
      (fun y hy => by
        have h := hmax hy
        change |q y| ≤ |q t| at h
        simpa only [Real.norm_eq_abs] using h)
      (left_mem_Icc.mpr hx0) (right_mem_Icc.mpr hx0)
    simpa [hp0, Real.norm_eq_abs, abs_of_nonneg hx0, mul_comm] using hmv
  have : |p x| = 0 := by
    apply le_antisymm
    simpa [hqt] using hpBound
    exact abs_nonneg _
  simpa using abs_eq_zero.mp this

/-! ## Specialization to the Bryant tip equation -/

/-- Coefficient of the derivative of the difference of two regular tip
solutions. -/
def tipDifferenceC (u : ℝ → ℝ) (x : ℝ) : ℝ :=
  2 * (1 + x * u x)

/-- Damping coefficient in the difference equation. -/
def tipDifferenceD (n : ℝ) (u u₁ v₁ : ℝ → ℝ) (x : ℝ) : ℝ :=
  (n + 2) + 2 * x * u x - x ^ 2 * (u₁ x + v₁ x)

/-- Zeroth-order coefficient in the difference equation. -/
def tipDifferenceE (n : ℝ) (u v v₁ v₂ : ℝ → ℝ) (x : ℝ) : ℝ :=
  2 * x ^ 2 * v₂ x + 2 * x * v₁ x - (n - 1) * (u x + v x)

/-- Exact subtraction identity for the nonlinear regularized equation. -/
theorem regularizedTipResidual_sub (n x : ℝ)
    (u u₁ u₂ v v₁ v₂ : ℝ → ℝ) :
    regularizedTipResidual n x (u x) (u₁ x) (u₂ x) -
        regularizedTipResidual n x (v x) (v₁ x) (v₂ x) =
      x * tipDifferenceC u x * (u₂ x - v₂ x) +
        tipDifferenceD n u u₁ v₁ x * (u₁ x - v₁ x) +
        tipDifferenceE n u v v₁ v₂ x * (u x - v x) := by
  unfold regularizedTipResidual tipDifferenceC tipDifferenceD tipDifferenceE
  ring

/-- On an interval where the displayed damping/barrier estimates hold, any
two classical regularized tip solutions with the same tip value coincide.
No analyticity assumption is used. -/
theorem regularTipSolution_unique_on_Icc_of_bounds
    {n r B : ℝ} (hn3 : 3 ≤ n) (hr : 0 ≤ r) (hB : 0 ≤ B)
    (hsmall : B * r < 4)
    {u u₁ u₂ v v₁ v₂ : ℝ → ℝ}
    (hu0 : u 0 = v 0)
    (hu : ∀ x ∈ Icc (0 : ℝ) r,
      HasDerivAt u (u₁ x) x ∧ HasDerivAt u₁ (u₂ x) x ∧
        regularizedTipResidual n x (u x) (u₁ x) (u₂ x) = 0)
    (hv : ∀ x ∈ Icc (0 : ℝ) r,
      HasDerivAt v (v₁ x) x ∧ HasDerivAt v₁ (v₂ x) x ∧
        regularizedTipResidual n x (v x) (v₁ x) (v₂ x) = 0)
    (hC : ∀ x ∈ Icc (0 : ℝ) r, 0 ≤ tipDifferenceC u x)
    (hD : ∀ x ∈ Icc (0 : ℝ) r, 4 ≤ tipDifferenceD n u u₁ v₁ x)
    (hE : ∀ x ∈ Icc (0 : ℝ) r, |tipDifferenceE n u v v₁ v₂ x| ≤ B) :
    EqOn u v (Icc (0 : ℝ) r) := by
  have hu1zero : u₁ 0 = tipQuadraticCoefficient n (u 0) :=
    (tipCompatibility_iff_of_ge_three hn3).1 (hu 0 ⟨le_rfl, hr⟩).2.2
  have hv1zero : v₁ 0 = tipQuadraticCoefficient n (v 0) :=
    (tipCompatibility_iff_of_ge_three hn3).1 (hv 0 ⟨le_rfl, hr⟩).2.2
  have hd0 : u₁ 0 - v₁ 0 = 0 := by rw [hu1zero, hv1zero, hu0, sub_self]
  have hzero := regularSingular_eq_zero_on_Icc
    (r := r) (A := 4) (B := B) hr (by norm_num) hB hsmall
    (p := u - v) (q := u₁ - v₁) (q' := u₂ - v₂)
    (C := tipDifferenceC u) (D := tipDifferenceD n u u₁ v₁)
    (E := tipDifferenceE n u v v₁ v₂)
    (by change u 0 - v 0 = 0; rw [hu0, sub_self])
    (by simpa [Pi.sub_apply] using hd0)
    (fun x hx => (hu x hx).1.sub (hv x hx).1)
    (fun x hx => (hu x hx).2.1.sub (hv x hx).2.1)
    hC hD hE (fun x hx => by
      rw [Pi.sub_apply, Pi.sub_apply, Pi.sub_apply]
      rw [← regularizedTipResidual_sub n x u u₁ u₂ v v₁ v₂,
        (hu x hx).2.2, (hv x hx).2.2, sub_zero])
  intro x hx
  have := hzero hx
  change u x - v x = 0 at this
  linarith

/-- **Tip uniqueness among all classical local solutions.**  If two
regularized solutions are `C²` from the right at the tip and have the same
tip value, then they agree on some nontrivial right-hand interval.  In
particular, the competitor is not assumed analytic or represented by a power
series. -/
theorem regularTipSolution_eventuallyEq_of_classical
    {n R : ℝ} (hn3 : 3 ≤ n) (hR : 0 < R)
    {u u₁ u₂ v v₁ v₂ : ℝ → ℝ}
    (hu0 : u 0 = v 0)
    (hu : ∀ x ∈ Icc (0 : ℝ) R,
      HasDerivAt u (u₁ x) x ∧ HasDerivAt u₁ (u₂ x) x ∧
        regularizedTipResidual n x (u x) (u₁ x) (u₂ x) = 0)
    (hv : ∀ x ∈ Icc (0 : ℝ) R,
      HasDerivAt v (v₁ x) x ∧ HasDerivAt v₁ (v₂ x) x ∧
        regularizedTipResidual n x (v x) (v₁ x) (v₂ x) = 0)
    (_hu₂ : ContinuousWithinAt u₂ (Ici (0 : ℝ)) 0)
    (hv₂ : ContinuousWithinAt v₂ (Ici (0 : ℝ)) 0) :
    ∃ r, 0 < r ∧ r ≤ R ∧ EqOn u v (Icc (0 : ℝ) r) := by
  have h0R : (0 : ℝ) ∈ Icc (0 : ℝ) R := ⟨le_rfl, hR.le⟩
  have huCont : ContinuousAt u 0 := (hu 0 h0R).1.continuousAt
  have hu₁Cont : ContinuousAt u₁ 0 := (hu 0 h0R).2.1.continuousAt
  have hvCont : ContinuousAt v 0 := (hv 0 h0R).1.continuousAt
  have hv₁Cont : ContinuousAt v₁ 0 := (hv 0 h0R).2.1.continuousAt
  have hCCont : ContinuousWithinAt (tipDifferenceC u) (Ici (0 : ℝ)) 0 := by
    unfold tipDifferenceC
    fun_prop
  have hDCont : ContinuousWithinAt (tipDifferenceD n u u₁ v₁) (Ici (0 : ℝ)) 0 := by
    unfold tipDifferenceD
    fun_prop
  have hECont : ContinuousWithinAt (tipDifferenceE n u v v₁ v₂) (Ici (0 : ℝ)) 0 := by
    unfold tipDifferenceE
    fun_prop
  let E := tipDifferenceE n u v v₁ v₂
  let B : ℝ := |E 0| + 1
  have hBpos : 0 < B := by dsimp [B]; positivity
  have hC0 : 0 < tipDifferenceC u 0 := by norm_num [tipDifferenceC]
  have hD0 : 4 < tipDifferenceD n u u₁ v₁ 0 := by
    simp [tipDifferenceD]
    linarith
  have hE0 : |E 0| < B := by dsimp [B]; linarith
  have hCev : ∀ᶠ x in nhdsWithin 0 (Ici (0 : ℝ)),
      0 < tipDifferenceC u x :=
    hCCont (lt_mem_nhds hC0)
  have hDev : ∀ᶠ x in nhdsWithin 0 (Ici (0 : ℝ)),
      4 < tipDifferenceD n u u₁ v₁ x :=
    hDCont (lt_mem_nhds hD0)
  have hEev : ∀ᶠ x in nhdsWithin 0 (Ici (0 : ℝ)), |E x| < B :=
    hECont.abs (gt_mem_nhds hE0)
  have hall : ∀ᶠ x in nhdsWithin 0 (Ici (0 : ℝ)),
      0 < tipDifferenceC u x ∧
        4 < tipDifferenceD n u u₁ v₁ x ∧ |E x| < B :=
    hCev.and (hDev.and hEev)
  rcases Metric.mem_nhdsWithin_iff.mp hall with ⟨δ, hδ, hδall⟩
  let r := min R (min (δ / 2) (1 / B))
  have hrpos : 0 < r := by
    dsimp [r]
    exact lt_min hR (lt_min (half_pos hδ) (one_div_pos.mpr hBpos))
  have hrR : r ≤ R := by dsimp [r]; exact min_le_left _ _
  have hrδ : r < δ := by
    have hrhalf : r ≤ δ / 2 := by
      dsimp [r]
      exact (min_le_right _ _).trans (min_le_left _ _)
    linarith
  have hrB : r ≤ 1 / B := by
    dsimp [r]
    exact (min_le_right _ _).trans (min_le_right _ _)
  have hsmall : B * r < 4 := by
    have hle : B * r ≤ 1 := calc
      B * r ≤ B * (1 / B) := mul_le_mul_of_nonneg_left hrB hBpos.le
      _ = 1 := by field_simp
    linarith
  have hbounds (x : ℝ) (hx : x ∈ Icc (0 : ℝ) r) :
      0 < tipDifferenceC u x ∧
        4 < tipDifferenceD n u u₁ v₁ x ∧ |E x| < B := by
    apply hδall
    constructor
    · rw [Metric.mem_ball, Real.dist_eq]
      simpa [abs_of_nonneg hx.1] using lt_of_le_of_lt hx.2 hrδ
    · exact hx.1
  refine ⟨r, hrpos, hrR,
    regularTipSolution_unique_on_Icc_of_bounds hn3 hrpos.le hBpos.le hsmall hu0
      (fun x hx => hu x ⟨hx.1, hx.2.trans hrR⟩)
      (fun x hx => hv x ⟨hx.1, hx.2.trans hrR⟩) ?_ ?_ ?_⟩
  · intro x hx
    exact (hbounds x hx).1.le
  · intro x hx
    exact (hbounds x hx).2.1.le
  · intro x hx
    simpa only [E] using (hbounds x hx).2.2.le

/-! ## The constructed Taylor solution is the unique classical germ -/

/-- The second shifted universal Taylor series is continuous on every closed
subinterval of the proved convergence disk. -/
theorem tipUniversalD2_continuousOn {n r : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hr0 : 0 ≤ r) (hr : r < 1 / 32) :
    ContinuousOn (tipUniversalD2 n) (Icc (-r) r) := by
  let M : ℕ → ℝ := fun k => 2048 * (32 * r) ^ k
  have hratio : ‖(32 : ℝ) * r‖ < 1 := by
    rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 32),
      abs_of_nonneg hr0]
    nlinarith
  have hM : Summable M :=
    (summable_geometric_of_norm_lt_one hratio).mul_left 2048
  unfold tipUniversalD2
  apply continuousOn_tsum (u := M)
  · intro k
    unfold tipSeriesD2Term
    fun_prop
  · exact hM
  · intro k y hy
    have hyabs : |y| ≤ r := (abs_le).2 hy
    have hcoef : ((k + 2 : ℕ) : ℝ) * (k + 1 : ℕ) *
        |tipSeriesCoeff n (k + 2)| ≤ 2 * (32 : ℝ) ^ (k + 2) := calc
      ((k + 2 : ℕ) : ℝ) * (k + 1 : ℕ) * |tipSeriesCoeff n (k + 2)|
          ≤ ((k + 2 : ℕ) : ℝ) * (k + 1 : ℕ) *
              tipSeriesMajorant (k + 2) := by
            exact mul_le_mul_of_nonneg_left
              (tipSeriesCoeff_le_majorant hn3 hn6 (k + 2)) (by positivity)
      _ ≤ 2 * (32 : ℝ) ^ (k + 2) := by
        simpa only [show k + 2 - 1 = k + 1 by omega] using
          nat_mul_pred_mul_tipSeriesMajorant_le (k + 2)
    rw [tipSeriesD2Term, Real.norm_eq_abs, abs_mul, abs_mul, abs_mul, abs_pow,
      abs_of_nonneg (by positivity : (0 : ℝ) ≤ (k + 2 : ℕ)),
      abs_of_nonneg (by positivity : (0 : ℝ) ≤ (k + 1 : ℕ))]
    calc
      ((k + 2 : ℕ) : ℝ) * (k + 1 : ℕ) *
          |tipSeriesCoeff n (k + 2)| * |y| ^ k
          ≤ (2 * (32 : ℝ) ^ (k + 2)) * r ^ k := by
            exact mul_le_mul hcoef (pow_le_pow_left₀ (abs_nonneg y) hyabs k)
              (by positivity) (by positivity)
      _ = M k := by
        dsimp [M]
        rw [show k + 2 = k + 1 + 1 by omega, pow_succ, pow_succ, mul_pow]
        ring

theorem tipUniversalD2_continuousAt_zero {n : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ContinuousAt (tipUniversalD2 n) 0 := by
  let r : ℝ := 1 / 64
  have hr0 : 0 ≤ r := by dsimp [r]; norm_num
  have hr : r < 1 / 32 := by dsimp [r]; norm_num
  have hcont := tipUniversalD2_continuousOn hn3 hn6 hr0 hr
  apply hcont.continuousAt
  exact Icc_mem_nhds (by dsimp [r]; norm_num) (by dsimp [r]; norm_num)

theorem tipAnalyticU2_continuousAt_zero {n a : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ContinuousAt (tipAnalyticU2 n a) 0 := by
  have hD2 := tipUniversalD2_continuousAt_zero (n := n) hn3 hn6
  unfold tipAnalyticU2
  have hlin : ContinuousAt (fun ξ : ℝ => a * ξ) 0 := by fun_prop
  have hcomp : ContinuousAt (fun ξ : ℝ => tipUniversalD2 n (a * ξ)) 0 :=
    hD2.comp_of_eq hlin (by simp)
  exact continuousAt_const.mul hcomp

/-- The explicit Taylor solution is the unique germ among **all** classical
right-local regularized solutions with the same tip slope.  The arbitrary
competitor needs only two derivatives with a continuous second derivative;
it need not be analytic. -/
theorem tipAnalyticU_unique_among_classical
    {n a R : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hR : 0 < R)
    {v v₁ v₂ : ℝ → ℝ}
    (hv0 : v 0 = a)
    (hv : ∀ x ∈ Icc (0 : ℝ) R,
      HasDerivAt v (v₁ x) x ∧ HasDerivAt v₁ (v₂ x) x ∧
        regularizedTipResidual n x (v x) (v₁ x) (v₂ x) = 0)
    (hv₂ : ContinuousWithinAt v₂ (Ici (0 : ℝ)) 0) :
    ∃ r, 0 < r ∧ r ≤ R ∧
      EqOn v (tipAnalyticU n a) (Icc (0 : ℝ) r) := by
  let R₀ : ℝ := min R (1 / (64 * (|a| + 1)))
  have haDen : 0 < 64 * (|a| + 1) := by positivity
  have hR₀pos : 0 < R₀ := by
    dsimp [R₀]
    exact lt_min hR (one_div_pos.mpr haDen)
  have hR₀R : R₀ ≤ R := by dsimp [R₀]; exact min_le_left _ _
  have hscaled (x : ℝ) (hx : x ∈ Icc (0 : ℝ) R₀) : |a * x| < 1 / 32 := by
    rw [abs_mul, abs_of_nonneg hx.1]
    have hxB : x ≤ 1 / (64 * (|a| + 1)) :=
      hx.2.trans (by dsimp [R₀]; exact min_le_right _ _)
    have haFrac : |a| / (|a| + 1) < 1 := by
      apply (div_lt_one (by positivity : 0 < |a| + 1)).2
      linarith [abs_nonneg a]
    calc
      |a| * x ≤ |a| * (1 / (64 * (|a| + 1))) :=
        mul_le_mul_of_nonneg_left hxB (abs_nonneg _)
      _ = (1 / 64) * (|a| / (|a| + 1)) := by field_simp
      _ < (1 / 64) * 1 := mul_lt_mul_of_pos_left haFrac (by norm_num)
      _ < 1 / 32 := by norm_num
  have hu (x : ℝ) (hx : x ∈ Icc (0 : ℝ) R₀) :
      HasDerivAt (tipAnalyticU n a) (tipAnalyticU1 n a x) x ∧
        HasDerivAt (tipAnalyticU1 n a) (tipAnalyticU2 n a x) x ∧
        regularizedTipResidual n x (tipAnalyticU n a x)
          (tipAnalyticU1 n a x) (tipAnalyticU2 n a x) = 0 :=
    ⟨tipAnalyticU_hasDerivAt hn3 hn6 (hscaled x hx),
      tipAnalyticU1_hasDerivAt hn3 hn6 (hscaled x hx),
      tipAnalyticU_regularizedODE hn3 hn6 (hscaled x hx)⟩
  have hu0 : tipAnalyticU n a 0 = v 0 := by
    rw [hv0]
    simp [tipAnalyticU, tipUniversalSolution_zero]
  rcases regularTipSolution_eventuallyEq_of_classical hn3 hR₀pos hu0 hu
    (fun x hx => hv x ⟨hx.1, hx.2.trans hR₀R⟩)
    (tipAnalyticU2_continuousAt_zero hn3 hn6).continuousWithinAt hv₂ with
      ⟨r, hr, hrR₀, heq⟩
  refine ⟨r, hr, hrR₀.trans hR₀R, ?_⟩
  intro x hx
  exact (heq hx).symm

/-- User-facing form in the original value coordinate: every classical
regular competitor restores to the same local `h` as the Taylor solution. -/
theorem tipAnalyticSolution_unique_among_classical
    {n a R : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hR : 0 < R)
    {v v₁ v₂ : ℝ → ℝ}
    (hv0 : v 0 = a)
    (hv : ∀ x ∈ Icc (0 : ℝ) R,
      HasDerivAt v (v₁ x) x ∧ HasDerivAt v₁ (v₂ x) x ∧
        regularizedTipResidual n x (v x) (v₁ x) (v₂ x) = 0)
    (hv₂ : ContinuousWithinAt v₂ (Ici (0 : ℝ)) 0) :
    ∃ r, 0 < r ∧ r ≤ R ∧
      EqOn (fun x => tipH x (v x)) (tipAnalyticSolution n a)
        (Icc (0 : ℝ) r) := by
  obtain ⟨r, hr, hrR, heq⟩ :=
    tipAnalyticU_unique_among_classical hn3 hn6 hR hv0 hv hv₂
  refine ⟨r, hr, hrR, ?_⟩
  intro x hx
  change tipH x (v x) = tipAnalyticSolution n a x
  rw [tipAnalyticSolution, heq hx]

end BryantVerification
