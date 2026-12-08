import BryantSymmetry.StaticGradientBound

/-! Compactness of the bounded static solutions of a linear system in `C¹`.

Let `v_n` be static solutions of the system of a coefficient structure `S` with zero source,
smooth on a ball of radius greater than `S.radius` and bounded by `A` on the ball of radius
`S.radius`. Then a subsequence converges uniformly on the closed ball of radius
`(S.radius/2)²/8` together with the derivatives in the directions of the frame
(`static_C1_compactness`).

The values are bounded and their gradient is bounded in `L⁶` (`static_interior_Wsix`); the
derivatives are bounded (`static_interior_gradient_bound`) and their gradient is bounded in
`L⁶` by the second derivatives (`staticLift_deriv_norms`). The accepted compactness
`local_Wsix_compactness` (Morrey and Arzelà–Ascoli in space-time) is applied to the static
lifts on the lift of the closed ball to the time zero (`static_uniform_subseq`), four times
along nested subsequences. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

/-- The lift of the space to the time zero is additive. -/
theorem heatSpaceDirection_sub (a b : E3) :
    (heatSpaceDirection (a - b) : ST3) = heatSpaceDirection a - heatSpaceDirection b := by
  apply WithLp.ofLp_injective 2
  simp [heatSpaceDirection]

/-- The lift of the space to the time zero is an isometry. -/
theorem isometry_heatSpaceDirection : Isometry (fun y : E3 => (heatSpaceDirection y : ST3)) :=
  Isometry.of_dist_eq fun a b => by
    rw [dist_eq_norm, dist_eq_norm, ← heatSpaceDirection_sub, norm_heatSpaceDirection]

/-- Uniform convergence on a set passes to subsequences. -/
theorem tendstoUniformlyOn_subseq {F : ℕ → E3 → ℝ} {w : E3 → ℝ} {K : Set E3}
    (h : TendstoUniformlyOn F w atTop K) {τ : ℕ → ℕ} (hτ : StrictMono τ) :
    TendstoUniformlyOn (fun n => F (τ n)) w atTop K := by
  rw [Metric.tendstoUniformlyOn_iff] at h ⊢
  intro ε hε
  exact hτ.tendsto_atTop.eventually (h ε hε)

/-- The norms of the static lift of the derivatives: the time derivative vanishes and the
gradient is bounded by the second derivatives. -/
theorem staticLift_deriv_norms (b : OrthonormalBasis (Fin 3) ℝ E3) (v : Fin 3 → E3 → ℝ)
    {r s : ℝ} (hrs : r < s) (hv : ∀ k, ContDiffOn ℝ ∞ (v k) (Metric.ball 0 s)) (i : Fin 3) :
    rawSystemT (fun k => staticLift (fun y => fderiv ℝ (v k) y (b i))) (parabolicCylinder r) = 0 ∧
    rawSystemG b (fun k => staticLift (fun y => fderiv ℝ (v k) y (b i))) (parabolicCylinder r) ≤
      rawSystemH b (fun k => staticLift (v k)) (parabolicCylinder r) := by
  have hdiff : ∀ k (y : E3), ‖y‖ < s → DifferentiableAt ℝ (v k) y := fun k y hy =>
    ((hv k).contDiffAt (Metric.isOpen_ball.mem_nhds (by
      rw [Metric.mem_ball, dist_zero_right]
      exact hy))).differentiableAt (by simp)
  have hg : ∀ k, ContDiffOn ℝ ∞ (fun y => fderiv ℝ (v k) y (b i)) (Metric.ball 0 s) := fun k =>
    ((hv k).fderiv_of_isOpen Metric.isOpen_ball
      (by rw [ENat.coe_top_add_one])).clm_apply contDiffOn_const
  have hgdiff : ∀ k (y : E3), ‖y‖ < s →
      DifferentiableAt ℝ (fun y => fderiv ℝ (v k) y (b i)) y := fun k y hy =>
    ((hg k).contDiffAt (Metric.isOpen_ball.mem_nhds (by
      rw [Metric.mem_ball, dist_zero_right]
      exact hy))).differentiableAt (by simp)
  constructor
  · unfold rawSystemT
    apply Finset.sum_eq_zero
    intro k _
    have hz0 : (parabolicCylinder r).indicator
        (rawHeatTime (staticLift (fun y => fderiv ℝ (v k) y (b i)))) = (0 : ST3 → ℂ) := by
      funext z
      by_cases hz : z ∈ parabolicCylinder r
      · rw [Set.indicator_of_mem hz]
        exact rawHeatTime_staticLift (hgdiff k (heatSndMap z) (hz.2.trans hrs))
      · simp [hz]
    rw [hz0]
    simp
  · have hcongr := rawSystemNorms_congr b
      (fun k => staticLift (fun y => fderiv ℝ (v k) y (b i)))
      (fun k => rawHeatFirst (b i) (staticLift (v k))) (parabolicCylinder r)
      (parabolicCylinder_open r)
      (fun k z hz => (rawHeatFirst_staticLift (hdiff k (heatSndMap z) (hz.2.trans hrs))
        (b i)).symm)
    rw [hcongr.2.1]
    unfold rawSystemG rawSystemH
    exact Finset.sum_le_sum fun k _ => Finset.sum_le_sum fun j _ =>
      Finset.single_le_sum (f := fun j' => lpNorm ((parabolicCylinder r).indicator
        (rawHeatSecond (b j) (b j') (staticLift (v k)))) 6 volume)
        (fun _ _ => lpNorm_nonneg) (Finset.mem_univ i)

/-- **One extraction**: a sequence of triples of functions on the space, smooth on a ball,
bounded on a closed ball whose lift lies in a cylinder and with the gradient of the static
lifts bounded in `L⁶` on the cylinder, has a subsequence converging uniformly on the closed
ball. -/
theorem static_uniform_subseq (b : OrthonormalBasis (Fin 3) ℝ E3) {r s ρ A B : ℝ}
    (hr : 0 ≤ r) (hrs : r < s)
    (hρ : ∀ y : E3, ‖y‖ ≤ ρ → (heatSpaceDirection y : ST3) ∈ parabolicCylinder r)
    (hA : 0 ≤ A) (hB : 0 ≤ B) (f : ℕ → Fin 3 → E3 → ℝ)
    (hf : ∀ n k, ContDiffOn ℝ ∞ (f n k) (Metric.ball 0 s))
    (hval : ∀ n k (y : E3), ‖y‖ ≤ ρ → |f n k y| ≤ A)
    (hder : ∀ n, rawSystemT (fun k => staticLift (f n k)) (parabolicCylinder r) +
      rawSystemG b (fun k => staticLift (f n k)) (parabolicCylinder r) ≤ B) :
    ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∃ w : Fin 3 → E3 → ℝ,
      ∀ k, TendstoUniformlyOn (fun n y => f (σ n) k y) (w k) atTop (Metric.closedBall 0 ρ) := by
  classical
  have hK : IsCompact ((fun y : E3 => (heatSpaceDirection y : ST3)) '' Metric.closedBall 0 ρ) :=
    (isCompact_closedBall 0 ρ).image isometry_heatSpaceDirection.continuous
  have hKR : (fun y : E3 => (heatSpaceDirection y : ST3)) '' Metric.closedBall 0 ρ ⊆
      parabolicCylinder r := by
    rintro _ ⟨y, hy, rfl⟩
    exact hρ y (mem_closedBall_zero_iff.mp hy)
  obtain ⟨σ, hσ, W, -, hW⟩ := local_Wsix_compactness b hr hrs hK hKR
    (fun n k => staticLift (f n k)) (fun n k => staticLift_contDiffOn (hf n k)) hA hB
    (fun n k z hz => by
      obtain ⟨y, hy, rfl⟩ := hz
      change ‖staticLift (f n k) (heatSpaceDirection y)‖ ≤ A
      rw [norm_staticLift]
      exact hval n k y (mem_closedBall_zero_iff.mp hy))
    hder
  refine ⟨σ, hσ, fun k y => if hy : y ∈ Metric.closedBall (0:E3) ρ then
    (W ⟨heatSpaceDirection y, y, hy, rfl⟩ k).re else 0, fun k => ?_⟩
  rw [Metric.tendstoUniformlyOn_iff]
  intro ε hε
  filter_upwards [(Metric.tendstoUniformly_iff.mp hW) ε hε] with n hn y hy
  rw [dif_pos hy]
  have h1 := hn ⟨heatSpaceDirection y, y, hy, rfl⟩
  have h2 : dist (W ⟨heatSpaceDirection y, y, hy, rfl⟩ k)
      (((f (σ n) k y : ℝ) : ℂ)) < ε :=
    lt_of_le_of_lt (dist_le_pi_dist (W ⟨heatSpaceDirection y, y, hy, rfl⟩)
      (fun k => staticLift (f (σ n) k) (heatSpaceDirection y)) k) h1
  rw [Complex.dist_eq] at h2
  rw [Real.dist_eq]
  calc |(W ⟨heatSpaceDirection y, y, hy, rfl⟩ k).re - f (σ n) k y|
      = |(W ⟨heatSpaceDirection y, y, hy, rfl⟩ k - ((f (σ n) k y : ℝ) : ℂ)).re| := by
        rw [Complex.sub_re, Complex.ofReal_re]
    _ ≤ ‖W ⟨heatSpaceDirection y, y, hy, rfl⟩ k - ((f (σ n) k y : ℝ) : ℂ)‖ :=
        Complex.abs_re_le_norm _
    _ < ε := h2

/-- **Compactness of the bounded static solutions in `C¹`.** -/
theorem static_C1_compactness (S : HeatSystemCoefficients) {s : ℝ} (hs : S.radius < s)
    (v : ℕ → Fin 3 → E3 → ℝ) {A : ℝ} (hA : 0 ≤ A)
    (hv : ∀ n k, ContDiffOn ℝ ∞ (v n k) (Metric.ball 0 s))
    (hbound : ∀ n k (x : E3), ‖x‖ < S.radius → |v n k x| ≤ A)
    (hpde : ∀ n k z, z ∈ parabolicCylinder S.radius →
      rawHeatSystemOperator S.frame S.principal S.first S.zeroth
        (fun l => staticLift (v n l)) k z = 0) :
    ∃ σ : ℕ → ℕ, StrictMono σ ∧
      (∀ k, ∃ w : E3 → ℝ, TendstoUniformlyOn (fun n x => v (σ n) k x) w atTop
        (Metric.closedBall 0 ((S.radius/2)^2/8))) ∧
      ∀ i k, ∃ d : E3 → ℝ,
        TendstoUniformlyOn (fun n x => fderiv ℝ (v (σ n) k) x (S.frame i)) d atTop
          (Metric.closedBall 0 ((S.radius/2)^2/8)) := by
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
  rw [← hrdef]
  obtain ⟨ρ, hρdef⟩ : ∃ ρ : ℝ, ρ = r^2/8 := ⟨_, rfl⟩
  rw [← hρdef]
  have hρlift : ∀ y : E3, ‖y‖ ≤ ρ → (heatSpaceDirection y : ST3) ∈ parabolicCylinder r :=
    fun y hy => by
      refine ⟨?_, ?_⟩
      · change |(0:ℝ)| < r^2
        rw [abs_zero]
        exact hr2
      · change ‖y‖ < r
        rw [hρdef] at hy
        nlinarith
  have hρR : ρ < S.radius := by
    rw [hρdef]
    nlinarith
  obtain ⟨C, hC, hgrad⟩ := static_interior_gradient_bound S hs
  obtain ⟨B₀, hB₀def⟩ : ∃ B₀ : ℝ, B₀ = S.boundConstant*(3*heatCylinderVolumeFactor 1) :=
    ⟨_, rfl⟩
  have hB₀ : 0 ≤ B₀ := by
    rw [hB₀def]
    exact mul_nonneg S.boundConstant_pos.le
      (mul_nonneg (by norm_num) (heatCylinderVolumeFactor_nonneg 1))
  have hSr : S.radius - r = r := by
    rw [hrdef]
    ring
  have hnorms : ∀ n,
      rawSystemT (fun k => staticLift (v n k)) (parabolicCylinder r) ≤ B₀*A/r^2 ∧
      rawSystemH S.frame (fun k => staticLift (v n k)) (parabolicCylinder r) ≤ B₀*A/r^2 ∧
      rawSystemG S.frame (fun k => staticLift (v n k)) (parabolicCylinder r) ≤ B₀*A/r := by
    intro n
    have hest := static_interior_Wsix S (v n) hs (hv n) hA (hbound n) (hpde n) hr0.le hrR
    rw [hSr] at hest
    have hT0 : 0 ≤ rawSystemT (fun k => staticLift (v n k)) (parabolicCylinder r) :=
      Finset.sum_nonneg fun _ _ => lpNorm_nonneg
    have hH0 : 0 ≤ rawSystemH S.frame (fun k => staticLift (v n k)) (parabolicCylinder r) :=
      Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ =>
        Finset.sum_nonneg fun _ _ => lpNorm_nonneg
    have hG0 : 0 ≤ rawSystemG S.frame (fun k => staticLift (v n k)) (parabolicCylinder r) :=
      Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => lpNorm_nonneg
    refine ⟨?_, ?_, ?_⟩
    · rw [le_div_iff₀ hr2, hB₀def]
      linarith [mul_nonneg hr2.le hH0, mul_nonneg hr0.le hG0]
    · rw [le_div_iff₀ hr2, hB₀def]
      linarith [mul_nonneg hr2.le hT0, mul_nonneg hr0.le hG0]
    · rw [le_div_iff₀ hr0, hB₀def]
      linarith [mul_nonneg hr2.le hT0, mul_nonneg hr2.le hH0]
  obtain ⟨B₁, hB₁def⟩ : ∃ B₁ : ℝ, B₁ = B₀*A/r^2 + B₀*A/r := ⟨_, rfl⟩
  have hBA : 0 ≤ B₀*A := mul_nonneg hB₀ hA
  have hB₁ : 0 ≤ B₁ := by
    rw [hB₁def]
    positivity
  have hq1 : 0 ≤ B₀*A/r := div_nonneg hBA hr0.le
  -- the values
  obtain ⟨σ₀, hσ₀, w, hw⟩ := static_uniform_subseq S.frame hr0.le hrs hρlift hA hB₁ v hv
    (fun n k y hy => hbound n k y (lt_of_le_of_lt hy hρR))
    (fun n => by
      rw [hB₁def]
      exact add_le_add (hnorms n).1 (hnorms n).2.2)
  -- the derivatives in one direction, along a given sequence of indices
  have hgradfam : ∀ (i : Fin 3) (τ : ℕ → ℕ), ∃ σ : ℕ → ℕ, StrictMono σ ∧
      ∃ d : Fin 3 → E3 → ℝ, ∀ k, TendstoUniformlyOn
        (fun n y => fderiv ℝ (v (τ (σ n)) k) y (S.frame i)) (d k) atTop
        (Metric.closedBall 0 ρ) := by
    intro i τ
    refine static_uniform_subseq S.frame hr0.le hrs hρlift (mul_nonneg hC hA) hB₁
      (fun n k y => fderiv ℝ (v (τ n) k) y (S.frame i))
      (fun n k => ((hv (τ n) k).fderiv_of_isOpen Metric.isOpen_ball
        (by rw [ENat.coe_top_add_one])).clm_apply contDiffOn_const)
      (fun n k y hy => hgrad (v (τ n)) A hA (hv (τ n)) (hbound (τ n)) (hpde (τ n)) k i y (by
        rw [← hrdef, ← hρdef]
        exact hy))
      (fun n => ?_)
    have h1 := staticLift_deriv_norms S.frame (v (τ n)) hrs (hv (τ n)) i
    rw [h1.1, zero_add, hB₁def]
    exact h1.2.trans ((hnorms (τ n)).2.1.trans (by linarith))
  obtain ⟨σ₁, hσ₁, d0, hd0⟩ := hgradfam 0 σ₀
  obtain ⟨σ₂, hσ₂, d1, hd1⟩ := hgradfam 1 (fun n => σ₀ (σ₁ n))
  obtain ⟨σ₃, hσ₃, d2, hd2⟩ := hgradfam 2 (fun n => σ₀ (σ₁ (σ₂ n)))
  refine ⟨fun n => σ₀ (σ₁ (σ₂ (σ₃ n))), hσ₀.comp (hσ₁.comp (hσ₂.comp hσ₃)), fun k => ?_,
    fun i k => ?_⟩
  · exact ⟨w k, tendstoUniformlyOn_subseq (F := fun n y => v (σ₀ n) k y) (hw k)
      (τ := fun n => σ₁ (σ₂ (σ₃ n))) (hσ₁.comp (hσ₂.comp hσ₃))⟩
  · fin_cases i
    · exact ⟨d0 k, tendstoUniformlyOn_subseq
        (F := fun n y => fderiv ℝ (v (σ₀ (σ₁ n)) k) y (S.frame 0)) (hd0 k)
        (τ := fun n => σ₂ (σ₃ n)) (hσ₂.comp hσ₃)⟩
    · exact ⟨d1 k, tendstoUniformlyOn_subseq
        (F := fun n y => fderiv ℝ (v (σ₀ (σ₁ (σ₂ n))) k) y (S.frame 1)) (hd1 k) hσ₃⟩
    · exact ⟨d2 k, hd2 k⟩

end BryantVerification.ParabolicLp
