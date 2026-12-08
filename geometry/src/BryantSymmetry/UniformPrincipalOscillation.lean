import BryantSymmetry.HeatFamilyUniformEstimate

noncomputable section
set_option autoImplicit false
open Set Filter
open scoped Topology
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

theorem parabolicCylinder_norm_lt {R : ℝ} (hR : 0 < R) (hR1 : R ≤ 1)
    {z : ST3} (hz : z ∈ parabolicCylinder R) : ‖z‖ < 2*R := by
  have hn := WithLp.prod_norm_sq_eq_of_L2 z
  rw [Real.norm_eq_abs] at hn
  have ht := hz.1
  have hx := hz.2
  have ht0 := abs_nonneg z.fst
  have hx0 := norm_nonneg z.snd
  have hz0 := norm_nonneg z
  have hr2 : R^2 ≤ R := by nlinarith
  have htR : |z.fst| < R := ht.trans_le hr2
  nlinarith [sq_nonneg (|z.fst|-‖z.snd‖),sq_nonneg (2*R-‖z‖)]

/-- Uniform convergence to a continuous limit gives a single small cylinder
and a single late-index tail. The radius is not chosen separately for each n. -/
theorem eventually_common_principal_oscillation
    (a : ℕ → ST3 → Matrix (Fin 3) (Fin 3) ℝ) (aInf : ST3 → Matrix (Fin 3) (Fin 3) ℝ)
    {s ε : ℝ} (hs : 0 < s) (hε : 0 < ε)
    (hlim : ∀ i j, ContinuousAt (fun z => aInf z i j) 0)
    (hconv : ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop,
      ∀ z ∈ parabolicCylinder s, ∀ i j, |a n z i j-aInf z i j| ≤ δ) :
    ∃ R : ℝ, 0 < R ∧ R ≤ 1 ∧ R < s ∧ ∀ᶠ n in atTop,
      ∀ z ∈ parabolicCylinder R, ∀ i j, |a n z i j-a n 0 i j| ≤ ε := by
  have hε3 : 0 < ε/3 := by positivity
  have hev : ∀ᶠ z in 𝓝 (0 : ST3), ∀ i j : Fin 3, |aInf z i j-aInf 0 i j| < ε/3 := by
    apply eventually_all.mpr; intro i
    apply eventually_all.mpr; intro j
    have hh := (hlim i j).tendsto.eventually (Metric.ball_mem_nhds (aInf 0 i j) hε3)
    simpa only [Metric.mem_ball,Real.dist_eq] using hh
  obtain ⟨δ,hδ,hδosc⟩ := Metric.eventually_nhds_iff.mp hev
  let R := min (s/2) (min 1 (δ/4))
  have hR : 0 < R := lt_min (by positivity) (lt_min zero_lt_one (by positivity))
  have hRs : R < s := (min_le_left _ _).trans_lt (by linarith)
  have hR1 : R ≤ 1 := (min_le_right _ _).trans (min_le_left _ _)
  have hRδ : R ≤ δ/4 := (min_le_right _ _).trans (min_le_right _ _)
  have hz₀ : (0 : ST3) ∈ parabolicCylinder s := by
    constructor
    · simpa using sq_pos_of_pos hs
    · simpa using hs
  refine ⟨R,hR,hR1,hRs,(hconv (ε/3) hε3).mono ?_⟩
  intro n hn z hz i j
  have hzs := parabolicCylinder_mono hR.le hRs.le hz
  have hzd : dist z 0 < δ := by
    rw [dist_zero_right]
    exact (parabolicCylinder_norm_lt hR hR1 hz).trans (by linarith)
  have ho := hδosc hzd i j
  have hzconv := hn z hzs i j
  have h0conv := hn 0 hz₀ i j
  calc
    _ = |(a n z i j-aInf z i j)+(aInf z i j-aInf 0 i j)+(aInf 0 i j-a n 0 i j)| := by congr 1; ring
    _ ≤ |a n z i j-aInf z i j|+|aInf z i j-aInf 0 i j|+|aInf 0 i j-a n 0 i j| :=
      (abs_add_le _ _).trans (add_le_add (abs_add_le _ _) le_rfl)
    _ ≤ ε := by
      have h0 : |aInf 0 i j-a n 0 i j| ≤ ε/3 := by rw [abs_sub_comm]; exact h0conv
      linarith

end BryantVerification.ParabolicLp
