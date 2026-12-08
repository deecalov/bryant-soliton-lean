import BryantSymmetry.SystemSpatialLadder

/-! From `L⁶` bounds of a function and of its gradient in space-time to pointwise bounds.

`sup_of_Lsix_gradient`: for `0 < r ≤ 1/2` there is a constant such that every function
smooth on a cylinder larger than `Q_r` satisfies, on the small cylinder `Q_{r²/8}`,

    |g| ≤ C (‖g‖ + ‖∂_t g‖ + Σ ‖∂_i g‖),

the norms being the `L⁶` norms on `Q_r`. The proof: the Morrey inequality in space-time
(dimension four, exponent six) bounds the oscillation of `g` on the ball of radius `r²/2`,
and if `|g(x)|` exceeded the oscillation by `m`, then `|g| ≥ m` on the whole small cylinder,
so that `m |Q|^{1/6} ≤ ‖g‖` (`lower_Lsix`).

`locBdd_of_Lsix_gradient` is the statement for sequences, and `SystemSeq.spatial_bounds`
applies it to the space derivatives of all orders of the solutions of a sequence of
parabolic systems: they are eventually bounded near every point. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicJets
open BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

/-- The `L⁶` norm of the indicator of a parabolic cylinder of positive radius is positive. -/
theorem heatCylinderVolumeFactor_pos {ρ : ℝ} (hρ : 0 < ρ) : 0 < heatCylinderVolumeFactor ρ := by
  have hΩ := (parabolicCylinder_open (V := E3) ρ).measurableSet
  have hpos : 0 < volume (parabolicCylinder (V := E3) ρ) :=
    (parabolicCylinder_open ρ).measure_pos volume ⟨0, zero_mem_cylinder hρ⟩
  have hfin := (parabolicCylinder_volume_finite ρ).ne
  unfold heatCylinderVolumeFactor
  rw [← toReal_eLpNorm (aestronglyMeasurable_const.indicator hΩ),
    eLpNorm_indicator_const hΩ (by norm_num) (by norm_num), enorm_one, one_mul]
  exact ENNReal.toReal_pos (ENNReal.rpow_pos hpos hfin).ne'
    (ENNReal.rpow_ne_top_of_nonneg (by positivity) hfin)

/-- A small ball of space-time around the origin lies in the parabolic cylinder. -/
theorem ball_subset_cylinder {r : ℝ} (hr1 : r^2 ≤ r) :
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

/-- A function of modulus at least `m` on a cylinder has `L⁶` norm at least `m |Q|^{1/6}`. -/
theorem lower_Lsix {ρ m : ℝ} (hm : 0 ≤ m) (g : ST3 → ℂ)
    (hgm : MemLp ((parabolicCylinder ρ).indicator g) 6 volume)
    (hb : ∀ z ∈ parabolicCylinder ρ, m ≤ ‖g z‖) :
    m * heatCylinderVolumeFactor ρ ≤ lpNorm ((parabolicCylinder ρ).indicator g) 6 volume := by
  classical
  let c : ST3 → ℂ := (parabolicCylinder ρ).indicator (fun _ => (1:ℂ))
  have hc : MemLp c 6 volume := memLp_indicator_const 6 (parabolicCylinder_open ρ).measurableSet
    (1:ℂ) (Or.inr (parabolicCylinder_volume_finite ρ).ne)
  have hp : ∀ z : ST3, ‖m • c z‖ ≤ ‖(parabolicCylinder ρ).indicator g z‖ := by
    intro z
    by_cases hz : z ∈ parabolicCylinder (V := E3) ρ
    · simpa only [c, indicator_of_mem hz, norm_smul, Real.norm_of_nonneg hm, norm_one, mul_one]
        using hb z hz
    · simp only [c, indicator_of_notMem hz, smul_zero, norm_zero, le_refl]
  have hh := lpNorm_mono_norm_real (hc.const_smul m).aestronglyMeasurable hgm hp
  rw [lpNorm_const_smul] at hh
  simpa only [coe_nnnorm, Real.norm_eq_abs, abs_of_nonneg hm, c, heatCylinderVolumeFactor]
    using hh

/-- **Pointwise bound from the `L⁶` norms of the function and its space-time gradient.** -/
theorem sup_of_Lsix_gradient {r s : ℝ} (hr : 0 < r) (hr1 : r ≤ 1/2) (hrs : r < s) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ g : ST3 → ℂ, ContDiffOn ℝ ∞ g (parabolicCylinder s) →
      ∀ x ∈ parabolicCylinder (r^2/8), ‖g x‖ ≤
        C * (nV g (parabolicCylinder r) + nT g (parabolicCylinder r) +
          nG g (parabolicCylinder r)) := by
  have hr2 : 0 < r^2 := by positivity
  have hr2r : r^2 ≤ r := by nlinarith
  obtain ⟨ρ', hρ'def⟩ : ∃ ρ' : ℝ, ρ' = r^2/8 := ⟨_, rfl⟩
  have hρ' : 0 < ρ' := by
    rw [hρ'def]
    positivity
  have hρ'1 : ρ' ≤ 1 := by
    rw [hρ'def]
    nlinarith
  have hQball : ∀ z ∈ parabolicCylinder (V := E3) ρ', z ∈ Metric.ball (0:ST3) (r^2/2) := by
    intro z hz
    have h := norm_le_of_cylinder hρ'.le hρ'1 hz.1.le hz.2.le
    rw [Metric.mem_ball, dist_zero_right]
    rw [hρ'def] at h
    linarith
  have hballcyl := ball_subset_cylinder hr2r
  have hQcyl : parabolicCylinder (V := E3) ρ' ⊆ parabolicCylinder r := fun z hz =>
    hballcyl (Metric.ball_subset_ball (by linarith) (hQball z hz))
  obtain ⟨CM, hCM, hM⟩ := complex_spacetime_morrey_uniform (z₀ := (0:ST3)) hr2
  have hlam := heatCylinderVolumeFactor_pos hρ'
  obtain ⟨P, hPdef⟩ : ∃ P : ℝ, P = (r^2)^(1/3:ℝ) := ⟨_, rfl⟩
  have hP : 0 ≤ P := by
    rw [hPdef]
    exact Real.rpow_nonneg hr2.le _
  refine ⟨3*CM*P + 1/heatCylinderVolumeFactor ρ', by positivity, ?_⟩
  intro g hg x hx
  rw [← hρ'def] at hx
  obtain ⟨F, hFdef⟩ : ∃ F : SchwartzMap ST3 ℂ, F = localSchwartzExtension hr.le hrs g hg :=
    ⟨_, rfl⟩
  have hFg : ∀ z, z ∈ parabolicCylinder r → F z = g z := fun z hz => by
    rw [hFdef]
    exact localSchwartzExtension_eq hr.le hrs g hg hz
  -- the gradient of the extension in `L⁶`
  have hcongr := rawSystemNorms_congr stdFrame (fun _ : Fin 3 => (F : ST3 → ℂ))
    (fun _ : Fin 3 => g) (parabolicCylinder r) (parabolicCylinder_open r)
    (fun _ z hz => hFg z hz)
  have hgradF := schwartz_gradient_le_rawNorms stdFrame (fun _ : Fin 3 => F)
    (parabolicCylinder_open r).measurableSet (0 : Fin 3)
  have e3 : ∀ c : ℝ, ∑ _k : Fin 3, c = 3*c := by
    intro c
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    push_cast
    ring
  have hT : rawSystemT (fun _ : Fin 3 => g) (parabolicCylinder r) =
      3 * nT g (parabolicCylinder r) := e3 _
  have hG : rawSystemG stdFrame (fun _ : Fin 3 => g) (parabolicCylinder r) =
      3 * nG g (parabolicCylinder r) := e3 _
  have hL : lpNorm (fun z => ‖fderiv ℝ F z‖) 6 (volume.restrict (Metric.ball (0:ST3) (r^2))) ≤
      3 * nT g (parabolicCylinder r) + 3 * nG g (parabolicCylinder r) := by
    have h1 := lpNorm_restrict_le (spacetime_gradient_memLp F 6 (parabolicCylinder r)) hballcyl
    have h2 := hgradF
    rw [hcongr.2.2.1, hcongr.2.1, hT, hG] at h2
    exact h1.trans h2
  have hnT := nT_nonneg g (parabolicCylinder r)
  have hnG := nG_nonneg g (parabolicCylinder r)
  have hnV := nV_nonneg g (parabolicCylinder r)
  -- the oscillation on the small cylinder
  obtain ⟨osc, hoscdef⟩ : ∃ osc : ℝ, osc = CM * P *
      (3 * nT g (parabolicCylinder r) + 3 * nG g (parabolicCylinder r)) := ⟨_, rfl⟩
  have hosc : ∀ y ∈ parabolicCylinder (V := E3) ρ', ‖g x - g y‖ ≤ osc := by
    intro y hy
    have hxb := hQball x hx
    have hyb := hQball y hy
    have hmor := hM F hxb hyb
    rw [hFg x (hQcyl hx), hFg y (hQcyl hy)] at hmor
    have hdist : dist x y ≤ r^2 := by
      rw [Metric.mem_ball] at hxb hyb
      have := dist_triangle_right x y 0
      linarith
    have hpow : (dist x y)^(1/3:ℝ) ≤ P := by
      rw [hPdef]
      exact Real.rpow_le_rpow dist_nonneg hdist (by norm_num)
    rw [hoscdef]
    exact hmor.trans (mul_le_mul (mul_le_mul_of_nonneg_left hpow hCM) hL lpNorm_nonneg
      (mul_nonneg hCM hP))
  have hosc0 : 0 ≤ osc := (norm_nonneg _).trans (hosc x hx)
  -- the lower bound of the `L⁶` norm
  have hmemQ := restricted_lpNorm_mono (local_smooth_memLp hr.le hrs g hg).1
    (parabolicCylinder_open ρ').measurableSet hQcyl
  have hmain : ‖g x‖ ≤ osc + nV g (parabolicCylinder r) / heatCylinderVolumeFactor ρ' := by
    by_cases hm : ‖g x‖ - osc ≤ 0
    · have : 0 ≤ nV g (parabolicCylinder r) / heatCylinderVolumeFactor ρ' :=
        div_nonneg hnV hlam.le
      linarith
    · rw [not_le] at hm
      have hlow := lower_Lsix hm.le g hmemQ.1 (fun y hy => by
        have h1 := hosc y hy
        have h2 := norm_sub_norm_le (g x) (g y)
        linarith)
      have h3 : (‖g x‖ - osc) * heatCylinderVolumeFactor ρ' ≤ nV g (parabolicCylinder r) :=
        hlow.trans hmemQ.2
      have h4 : ‖g x‖ - osc ≤ nV g (parabolicCylinder r) / heatCylinderVolumeFactor ρ' := by
        rw [le_div_iff₀ hlam]
        exact h3
      linarith
  refine hmain.trans ?_
  rw [hoscdef]
  have t1 : 0 ≤ 3*CM*P*nV g (parabolicCylinder r) := by positivity
  have t2 : 0 ≤ 1/heatCylinderVolumeFactor ρ' *
      (nT g (parabolicCylinder r) + nG g (parabolicCylinder r)) := by positivity
  have e : nV g (parabolicCylinder r) / heatCylinderVolumeFactor ρ' =
      1/heatCylinderVolumeFactor ρ' * nV g (parabolicCylinder r) := by ring
  rw [e]
  nlinarith

variable {U : Set ST3}

/-- **A sequence of smooth functions which is locally bounded in `L⁶` together with its
derivatives in the frame directions is eventually bounded near every point.** -/
theorem locBdd_of_Lsix_gradient (hU : IsOpen U) {w : ℕ → ST3 → ℂ}
    (hw : ∀ n, ContDiffOn ℝ ∞ (w n) U) (h0 : LocL6 U w)
    (ht : LocL6 U (fun n => dv tdir (w n))) (hx : ∀ i, LocL6 U (fun n => dv (sdir i) (w n))) :
    LocBdd U w := by
  intro z₀ hz
  obtain ⟨ρ₀, hρ₀, hρ₀1, hsub⟩ := exists_cylinder_subset hU hz
  obtain ⟨ρ1, hρ1, B0, h0'⟩ := h0 z₀ hz
  obtain ⟨ρ2, hρ2, Bt, ht'⟩ := ht z₀ hz
  obtain ⟨ρ3, hρ3, Bx, hBx, hxmem, hxb⟩ :=
    LocL6.finite_at (F := fun i n => dv (sdir i) (w n)) hx hz
  obtain ⟨r1, hr1, h1a, h1b⟩ := exists_min_radius (half_pos hρ₀) (by norm_num : (0:ℝ) < 1/2)
  obtain ⟨r2, hr2, h2a, h2b⟩ := exists_min_radius hr1 hρ1
  obtain ⟨r3, hr3, h3a, h3b⟩ := exists_min_radius hr2 hρ2
  obtain ⟨r, hr, h4a, h4b⟩ := exists_min_radius hr3 hρ3
  obtain ⟨C, hC, hsup⟩ := sup_of_Lsix_gradient hr (by linarith : r ≤ 1/2)
    (by linarith : r < ρ₀)
  have hΩm : MeasurableSet (parabolicCylinder (V := E3) r) :=
    (parabolicCylinder_open r).measurableSet
  refine ⟨r^2/8, by positivity, C*(B0 + Bt + 3*Bx), ?_⟩
  filter_upwards [(h0'.mono hr.le (by linarith) le_rfl).2,
    (ht'.mono hr.le (by linarith) le_rfl).2, hxb] with n hn0 hnt hnx z hzc
  have hg : ContDiffOn ℝ ∞ (shift z₀ (w n)) (parabolicCylinder ρ₀) :=
    shift_contDiffOn (hw n) z₀ (fun z hz' => hsub z hz'.1.le hz'.2.le)
  refine (hsup (shift z₀ (w n)) hg z hzc).trans (mul_le_mul_of_nonneg_left ?_ hC)
  have e0 : nV (shift z₀ (w n)) (parabolicCylinder r) ≤ B0 := hn0
  have et : nT (shift z₀ (w n)) (parabolicCylinder r) ≤ Bt := by
    unfold nT nV
    rw [dv_shift]
    exact hnt
  have ex : nG (shift z₀ (w n)) (parabolicCylinder r) ≤ 3*Bx := by
    unfold nG
    calc _ ≤ ∑ _i : Fin 3, Bx := Finset.sum_le_sum fun i _ => by
          unfold nV
          rw [dv_shift]
          exact (restricted_lpNorm_mono (hxmem i n) hΩm
            (parabolicCylinder_mono (V := E3) hr.le h4b)).2.trans (hnx i)
      _ = 3*Bx := by
        simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
        push_cast
        ring
  linarith

variable {ι : Type*} [Fintype ι]

/-- **All space derivatives of the solutions of a sequence of parabolic systems are
eventually bounded near every point.** -/
theorem SystemSeq.spatial_bounds (hU : IsOpen U) (S : SystemSeq U ι) (u : ℕ → ι → ST3 → ℂ)
    (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) U) (hsol : S.Solves u (fun _ _ _ => 0))
    (hub : ∀ k, LocBdd U (fun n => u n k)) (β : List (Fin 3)) (k : ι) :
    LocBdd U (fun n => Dl (β.map sdir) (u n k)) :=
  locBdd_of_Lsix_gradient hU (fun n => Dl_contDiffOn hU (hu n k) _)
    (S.spatial_ladder hU u hu hsol hub β k).1 (S.spatial_ladder hU u hu hsol hub β k).2
    (fun i => (S.spatial_ladder hU u hu hsol hub (i :: β) k).1)

end BryantVerification.ParabolicJets
