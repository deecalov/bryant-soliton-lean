import BryantSymmetry.StaticSystemInterior
import BryantSymmetry.LocalWsixCompactness

/-! The interior bound of the gradient for the static solutions of a linear system.

For a coefficient structure `S` there is a constant `C` such that every static solution
`v_k` of the system of `S` with zero source which is smooth on a ball of radius greater than
`S.radius` and satisfies `|v_k| ≤ A` on the ball of radius `S.radius` has

    |∂_e v_k| ≤ C A        on the ball of radius (S.radius/2)²/8

for the vectors `e` of the frame (`static_interior_gradient_bound`).

The proof: the `L⁶` bound of the second derivatives (`static_interior_Wsix`) and the Morrey
inequality in space-time give the oscillation of `∂_e v_k` on the small ball; by the mean
value theorem on a segment of length `h = (S.radius/2)²/8` in the direction `e` there is a
point where `|∂_e v_k| ≤ 2A/h`. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

/-- The lift of a vector of the space to space-time has the same norm. -/
theorem norm_heatSpaceDirection (y : E3) : ‖(heatSpaceDirection y : ST3)‖ = ‖y‖ := by
  have hn := WithLp.prod_norm_sq_eq_of_L2 (heatSpaceDirection y : ST3)
  have h1 : (heatSpaceDirection y : ST3).fst = 0 := rfl
  have h2 : (heatSpaceDirection y : ST3).snd = y := rfl
  rw [h1, h2, norm_zero] at hn
  have h3 : ‖(heatSpaceDirection y : ST3)‖^2 = ‖y‖^2 := by
    rw [hn]
    ring
  rw [← Real.sqrt_sq (norm_nonneg (heatSpaceDirection y : ST3)), h3,
    Real.sqrt_sq (norm_nonneg y)]

/-- A small ball of space-time lies in the parabolic cylinder. -/
theorem ball_subset_parabolicCylinder {r : ℝ} (hr1 : r^2 ≤ r) :
    Metric.ball (0:ST3) (r^2) ⊆ parabolicCylinder r := by
  intro z hz
  rw [Metric.mem_ball, dist_zero_right] at hz
  have hn := WithLp.prod_norm_sq_eq_of_L2 z
  rw [Real.norm_eq_abs] at hn
  have h3 := norm_nonneg z
  constructor
  · by_contra hc
    have hc' : r^2 ≤ |z.fst| := not_lt.mp hc
    have := mul_self_lt_mul_self h3 (lt_of_lt_of_le hz hc')
    nlinarith [sq_nonneg ‖z.snd‖]
  · by_contra hc
    have hc' : r ≤ ‖z.snd‖ := not_lt.mp hc
    have := mul_self_lt_mul_self h3 (lt_of_lt_of_le hz (hr1.trans hc'))
    nlinarith [sq_nonneg |z.fst|]

/-- **The interior bound of the gradient for the static solutions of the system.** -/
theorem static_interior_gradient_bound (S : HeatSystemCoefficients) {s : ℝ}
    (hs : S.radius < s) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ (v : Fin 3 → E3 → ℝ) (A : ℝ), 0 ≤ A →
      (∀ k, ContDiffOn ℝ ∞ (v k) (Metric.ball 0 s)) →
      (∀ k (x : E3), ‖x‖ < S.radius → |v k x| ≤ A) →
      (∀ k z, z ∈ parabolicCylinder S.radius →
        rawHeatSystemOperator S.frame S.principal S.first S.zeroth
          (fun l => staticLift (v l)) k z = 0) →
      ∀ (k i : Fin 3) (x : E3), ‖x‖ ≤ (S.radius/2)^2/8 →
        |fderiv ℝ (v k) x (S.frame i)| ≤ C * A := by
  obtain ⟨r, hrdef⟩ : ∃ r : ℝ, r = S.radius/2 := ⟨_, rfl⟩
  have hR := S.radius_pos
  have hR1 := S.radius_le_one
  have hr0 : 0 < r := by
    rw [hrdef]
    linarith
  have hrR : r < S.radius := by
    rw [hrdef]
    linarith
  have hrs : r < s := hrR.trans hs
  have hr1 : r ≤ 1/2 := by
    rw [hrdef]
    linarith
  have hr2r : r^2 ≤ r := by nlinarith
  have hr2 : 0 < r^2 := by positivity
  obtain ⟨CM, hCM, hM⟩ := complex_spacetime_morrey_uniform (z₀ := (0:ST3)) hr2
  obtain ⟨B₀, hB₀def⟩ : ∃ B₀ : ℝ, B₀ = S.boundConstant*(3*heatCylinderVolumeFactor 1) :=
    ⟨_, rfl⟩
  have hB₀ : 0 ≤ B₀ := by
    rw [hB₀def]
    exact mul_nonneg S.boundConstant_pos.le
      (mul_nonneg (by norm_num) (heatCylinderVolumeFactor_nonneg 1))
  have hpow : 0 ≤ (r^2)^(1/3:ℝ) := Real.rpow_nonneg hr2.le _
  refine ⟨16/r^2 + 9*CM*(r^2)^(1/3:ℝ)*B₀/r^2, by positivity, ?_⟩
  intro v A hA hv hbound hpde k i x hx
  obtain ⟨h, hhdef⟩ : ∃ h : ℝ, h = r^2/8 := ⟨_, rfl⟩
  have hh0 : 0 < h := by
    rw [hhdef]
    positivity
  have hxh : ‖x‖ ≤ h := by
    rw [hhdef, hrdef]
    exact hx
  obtain ⟨e, hedef⟩ : ∃ e : E3, e = S.frame i := ⟨_, rfl⟩
  have he1 : ‖e‖ = 1 := by
    rw [hedef]
    exact S.frame.orthonormal.1 i
  have h2hs : 2*h < r^2/2 := by
    rw [hhdef]
    linarith
  have hr2s : r^2/2 < s := by nlinarith
  have hr2R : r^2/2 < S.radius := by nlinarith
  -- the interior estimate of the second derivatives
  obtain ⟨u, hudef⟩ : ∃ u : Fin 3 → ST3 → ℂ, u = fun l => staticLift (v l) := ⟨_, rfl⟩
  have hest := static_interior_Wsix S v hs hv hA hbound hpde hr0.le hrR
  rw [← hudef] at hest
  have hSr : S.radius - r = r := by
    rw [hrdef]
    ring
  rw [hSr] at hest
  have hT0 : 0 ≤ rawSystemT u (parabolicCylinder r) :=
    Finset.sum_nonneg fun _ _ => lpNorm_nonneg
  have hG0 : 0 ≤ rawSystemG S.frame u (parabolicCylinder r) :=
    Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => lpNorm_nonneg
  have hH : rawSystemH S.frame u (parabolicCylinder r) ≤ B₀*A/r^2 := by
    rw [le_div_iff₀ hr2, hB₀def]
    linarith [mul_nonneg hr2.le hT0, mul_nonneg hr0.le hG0]
  -- the derivative in the direction `e`
  obtain ⟨g, hgdef⟩ : ∃ g : E3 → ℝ, g = fun y => fderiv ℝ (v k) y e := ⟨_, rfl⟩
  have hg : ContDiffOn ℝ ∞ g (Metric.ball 0 s) := by
    rw [hgdef]
    exact ((hv k).fderiv_of_isOpen Metric.isOpen_ball
      (by rw [ENat.coe_top_add_one])).clm_apply contDiffOn_const
  have hdiff : ∀ y : E3, ‖y‖ < s → DifferentiableAt ℝ (v k) y := fun y hy =>
    ((hv k).contDiffAt (Metric.isOpen_ball.mem_nhds (by
      rw [Metric.mem_ball, dist_zero_right]
      exact hy))).differentiableAt (by simp)
  have hgdiff : ∀ y : E3, ‖y‖ < s → DifferentiableAt ℝ g y := fun y hy =>
    (hg.contDiffAt (Metric.isOpen_ball.mem_nhds (by
      rw [Metric.mem_ball, dist_zero_right]
      exact hy))).differentiableAt (by simp)
  have hG : ContDiffOn ℝ ∞ (staticLift g) (parabolicCylinder s) := staticLift_contDiffOn hg
  obtain ⟨F, hFdef⟩ : ∃ F : SchwartzMap ST3 ℂ,
      F = localSchwartzExtension hr0.le hrs (staticLift g) hG := ⟨_, rfl⟩
  have hFG : ∀ z, z ∈ parabolicCylinder r → F z = staticLift g z := fun z hz => by
    rw [hFdef]
    exact localSchwartzExtension_eq hr0.le hrs (staticLift g) hG hz
  have hGu : ∀ z, z ∈ parabolicCylinder r → staticLift g z = rawHeatFirst e (u k) z :=
    fun z hz => by
      rw [hudef, hgdef]
      exact (rawHeatFirst_staticLift (hdiff (heatSndMap z) (hz.2.trans hrs)) e).symm
  -- the gradient of the extension in `L⁶`
  have hcongr := rawSystemNorms_congr S.frame (fun _ : Fin 3 => (F : ST3 → ℂ))
    (fun _ : Fin 3 => rawHeatFirst e (u k)) (parabolicCylinder r) (parabolicCylinder_open r)
    (fun _ z hz => (hFG z hz).trans (hGu z hz))
  have hgradF := schwartz_gradient_le_rawNorms S.frame (fun _ : Fin 3 => F)
    (parabolicCylinder_open r).measurableSet (0 : Fin 3)
  have hL : lpNorm (fun z => ‖fderiv ℝ F z‖) 6 (volume.restrict (parabolicCylinder r)) ≤
      rawSystemT (fun _ : Fin 3 => rawHeatFirst e (u k)) (parabolicCylinder r) +
        rawSystemG S.frame (fun _ : Fin 3 => rawHeatFirst e (u k)) (parabolicCylinder r) := by
    rw [← hcongr.2.1, ← hcongr.2.2.1]
    exact hgradF
  have hTw : rawSystemT (fun _ : Fin 3 => rawHeatFirst e (u k)) (parabolicCylinder r) = 0 := by
    unfold rawSystemT
    apply Finset.sum_eq_zero
    intro _ _
    have hz0 : (parabolicCylinder r).indicator (rawHeatTime (rawHeatFirst e (u k))) =
        (0 : ST3 → ℂ) := by
      funext z
      by_cases hz : z ∈ parabolicCylinder r
      · rw [Set.indicator_of_mem hz]
        have hev : rawHeatFirst e (u k) =ᶠ[𝓝 z] staticLift g := by
          filter_upwards [(parabolicCylinder_open r).mem_nhds hz] with y hy
          exact (hGu y hy).symm
        have h1 : rawHeatTime (rawHeatFirst e (u k)) z = rawHeatTime (staticLift g) z := by
          unfold rawHeatTime
          rw [hev.fderiv_eq]
        rw [h1]
        exact rawHeatTime_staticLift (hgdiff (heatSndMap z) (hz.2.trans hrs))
      · simp [hz]
    rw [hz0]
    simp
  have hterm : ∀ j : Fin 3,
      lpNorm ((parabolicCylinder r).indicator
        (rawHeatFirst (S.frame j) (rawHeatFirst e (u k)))) 6 volume ≤
        rawSystemH S.frame u (parabolicCylinder r) := by
    intro j
    rw [hedef]
    change lpNorm ((parabolicCylinder r).indicator
      (rawHeatSecond (S.frame j) (S.frame i) (u k))) 6 volume ≤ _
    unfold rawSystemH
    exact (Finset.single_le_sum (f := fun j' => lpNorm ((parabolicCylinder r).indicator
        (rawHeatSecond (S.frame j) (S.frame j') (u k))) 6 volume)
        (fun _ _ => lpNorm_nonneg) (Finset.mem_univ i)).trans
      ((Finset.single_le_sum (f := fun i' => ∑ j', lpNorm ((parabolicCylinder r).indicator
          (rawHeatSecond (S.frame i') (S.frame j') (u k))) 6 volume)
          (fun _ _ => Finset.sum_nonneg fun _ _ => lpNorm_nonneg) (Finset.mem_univ j)).trans
        (Finset.single_le_sum (f := fun k' => ∑ i', ∑ j',
          lpNorm ((parabolicCylinder r).indicator
            (rawHeatSecond (S.frame i') (S.frame j') (u k'))) 6 volume)
          (fun _ _ => Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => lpNorm_nonneg)
          (Finset.mem_univ k)))
  have e9 : ∑ _l : Fin 3, ∑ _j : Fin 3, rawSystemH S.frame u (parabolicCylinder r) =
      9 * rawSystemH S.frame u (parabolicCylinder r) := by
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    push_cast
    ring
  have hGw : rawSystemG S.frame (fun _ : Fin 3 => rawHeatFirst e (u k)) (parabolicCylinder r) ≤
      9 * rawSystemH S.frame u (parabolicCylinder r) := by
    rw [← e9]
    unfold rawSystemG
    exact Finset.sum_le_sum fun _ _ => Finset.sum_le_sum fun j _ => hterm j
  have hball := ball_subset_parabolicCylinder hr2r
  have hLball : lpNorm (fun z => ‖fderiv ℝ F z‖) 6
      (volume.restrict (Metric.ball (0:ST3) (r^2))) ≤ 9*(B₀*A/r^2) := by
    have h1 := lpNorm_restrict_le (spacetime_gradient_memLp F 6 (parabolicCylinder r)) hball
    have h2 := hL
    rw [hTw, zero_add] at h2
    linarith
  -- the lifts of the points of the space
  have hlift_mem : ∀ y : E3, ‖y‖ < r^2/2 →
      (heatSpaceDirection y : ST3) ∈ Metric.ball (0:ST3) (r^2/2) := fun y hy => by
    rw [Metric.mem_ball, dist_zero_right, norm_heatSpaceDirection]
    exact hy
  have hlift_cyl : ∀ y : E3, ‖y‖ < r^2/2 →
      (heatSpaceDirection y : ST3) ∈ parabolicCylinder r := fun y hy =>
    hball (Metric.ball_subset_ball (by linarith) (hlift_mem y hy))
  have hFval : ∀ y : E3, ‖y‖ < r^2/2 → F (heatSpaceDirection y) = ((g y : ℝ) : ℂ) :=
    fun y hy => by
      rw [hFG _ (hlift_cyl y hy)]
      rfl
  -- the mean value theorem on the segment
  have hsegnorm : ∀ t : ℝ, t ∈ Icc (0:ℝ) h → ‖x + t • e‖ ≤ 2*h := fun t ht => by
    calc ‖x + t • e‖ ≤ ‖x‖ + ‖t • e‖ := norm_add_le _ _
      _ = ‖x‖ + |t| * ‖e‖ := by rw [norm_smul, Real.norm_eq_abs]
      _ ≤ h + h := by
          rw [he1, mul_one, abs_of_nonneg ht.1]
          exact add_le_add hxh ht.2
      _ = 2*h := by ring
  have hderiv : ∀ t ∈ Icc (0:ℝ) h,
      HasDerivAt (fun t : ℝ => v k (x + t • e)) (g (x + t • e)) t := fun t ht => by
    have hmem : ‖x + t • e‖ < s := ((hsegnorm t ht).trans_lt h2hs).trans hr2s
    have hline : HasDerivAt (fun t : ℝ => x + t • e) e t := by
      have := ((hasDerivAt_id t).smul_const e).const_add x
      simpa using this
    have hcomp := (hdiff _ hmem).hasFDerivAt.comp_hasDerivAt t hline
    rw [hgdef]
    exact hcomp
  obtain ⟨c, hc, hcslope⟩ := exists_hasDerivAt_eq_slope (fun t : ℝ => v k (x + t • e))
    (fun t => g (x + t • e)) hh0
    (fun t ht => (hderiv t ht).continuousAt.continuousWithinAt)
    (fun t ht => hderiv t ⟨ht.1.le, ht.2.le⟩)
  have hvb : ∀ t ∈ Icc (0:ℝ) h, |v k (x + t • e)| ≤ A := fun t ht =>
    hbound k _ (((hsegnorm t ht).trans_lt h2hs).trans hr2R)
  have hgc : |g (x + c • e)| ≤ 2*A/h := by
    rw [hcslope, sub_zero, abs_div, abs_of_pos hh0]
    apply div_le_div_of_nonneg_right _ hh0.le
    have h1 := hvb h ⟨hh0.le, le_rfl⟩
    have h2 := hvb 0 ⟨le_rfl, hh0.le⟩
    calc |v k (x + h • e) - v k (x + (0:ℝ) • e)|
        ≤ |v k (x + h • e)| + |v k (x + (0:ℝ) • e)| := abs_sub _ _
      _ ≤ 2*A := by linarith
  -- the Morrey inequality between the two points
  have hxmem : ‖x‖ < r^2/2 := lt_of_le_of_lt hxh (by
    rw [hhdef]
    linarith)
  have hcmem : ‖x + c • e‖ < r^2/2 := (hsegnorm c ⟨hc.1.le, hc.2.le⟩).trans_lt h2hs
  have hmor := hM F (hlift_mem x hxmem) (hlift_mem _ hcmem)
  rw [hFval x hxmem, hFval _ hcmem] at hmor
  have hdist : dist (heatSpaceDirection x : ST3) (heatSpaceDirection (x + c • e)) ≤ r^2 := by
    have h1 := hlift_mem x hxmem
    have h2 := hlift_mem _ hcmem
    rw [Metric.mem_ball] at h1 h2
    have := dist_triangle_right (heatSpaceDirection x : ST3)
      (heatSpaceDirection (x + c • e)) 0
    linarith
  have hnorm : ‖((g x : ℝ) : ℂ) - ((g (x + c • e) : ℝ) : ℂ)‖ = |g x - g (x + c • e)| := by
    rw [← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs]
  rw [hnorm] at hmor
  have hpowle : (dist (heatSpaceDirection x : ST3) (heatSpaceDirection (x + c • e)))^(1/3:ℝ) ≤
      (r^2)^(1/3:ℝ) := Real.rpow_le_rpow dist_nonneg hdist (by norm_num)
  have hfinal : |g x - g (x + c • e)| ≤ CM * (r^2)^(1/3:ℝ) * (9*(B₀*A/r^2)) :=
    hmor.trans (mul_le_mul (mul_le_mul_of_nonneg_left hpowle hCM) hLball lpNorm_nonneg
      (mul_nonneg hCM hpow))
  have habs : |g x| ≤ |g (x + c • e)| + |g x - g (x + c • e)| := by
    have := abs_sub_abs_le_abs_sub (g x) (g (x + c • e))
    linarith
  have hgx : fderiv ℝ (v k) x (S.frame i) = g x := by rw [hgdef, hedef]
  rw [hgx]
  have e1 : 2*A/h = 16/r^2*A := by
    rw [hhdef]
    ring
  have e2 : CM * (r^2)^(1/3:ℝ) * (9*(B₀*A/r^2)) = 9*CM*(r^2)^(1/3:ℝ)*B₀/r^2*A := by ring
  calc |g x| ≤ 2*A/h + CM * (r^2)^(1/3:ℝ) * (9*(B₀*A/r^2)) := by linarith
    _ = (16/r^2 + 9*CM*(r^2)^(1/3:ℝ)*B₀/r^2) * A := by
        rw [e1, e2]
        ring

end BryantVerification.ParabolicLp
