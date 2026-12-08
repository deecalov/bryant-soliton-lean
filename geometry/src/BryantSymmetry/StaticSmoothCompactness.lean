import BryantSymmetry.StaticClassicalSystem

/-! Local compactness with a smooth, pointwise elliptic limit, derived from the raw
static `C¹` compactness theorem. No weak-equation or regularity hypothesis about the
extracted limit is supplied by the caller. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Set Filter
open scoped Topology ContDiff

namespace BryantVerification.ParabolicLp
open BryantVerification.EllipticSystem
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
set_option maxHeartbeats 1000000

/-- **A bounded sequence of smooth static solutions has a smooth solution as a `C¹`
subsequential limit on a smaller ball.** The coefficient structure is only used for the
quantitative estimate; its coefficients agree with the actual elliptic coefficients. -/
theorem static_smooth_compactness (S : HeatSystemCoefficients)
    (hframe : S.frame = EuclideanSpace.basisFun (Fin 3) ℝ)
    (a : E3 → M3) (B : Fin 3 → Fin 3 → Fin 3 → E3 → ℝ)
    (C : Fin 3 → Fin 3 → E3 → ℝ)
    (haS : ∀ z ∈ parabolicCylinder S.radius, S.principal z = a (heatSndMap z))
    (hBS : ∀ z ∈ parabolicCylinder S.radius, ∀ i k l, S.first z i k l = B k l i (heatSndMap z))
    (hCS : ∀ z ∈ parabolicCylinder S.radius, ∀ k l, S.zeroth z k l = C k l (heatSndMap z))
    {s A : ℝ} (hs : S.radius < s) (hA : 0 ≤ A)
    (ha : ∀ i j, ContDiffOn ℝ ∞ (fun x => a x i j) (Metric.ball 0 s))
    (hpos : ∀ x ∈ Metric.ball 0 s, (a x).PosDef)
    (hB : ∀ k l i, ContDiffOn ℝ ∞ (B k l i) (Metric.ball 0 s))
    (hC : ∀ k l, ContDiffOn ℝ ∞ (C k l) (Metric.ball 0 s))
    (v : ℕ → Fin 3 → E3 → ℝ) (hv : ∀ n k, ContDiffOn ℝ ∞ (v n k) (Metric.ball 0 s))
    (hbound : ∀ n k x, ‖x‖ < S.radius → |v n k x| ≤ A)
    (hpde : ∀ n k x, x ∈ Metric.ball 0 S.radius → nondivergenceSystem a B C (v n) k x = 0) :
    ∃ (σ : ℕ → ℕ) (w : Fin 3 → E3 → ℝ), StrictMono σ ∧
      (∀ k, ContDiffOn ℝ ∞ (w k) (Metric.ball 0 ((S.radius/2)^2/16))) ∧
      (∀ k x, x ∈ Metric.ball 0 ((S.radius/2)^2/16) → nondivergenceSystem a B C w k x = 0) ∧
      (∀ k, TendstoUniformlyOn (fun n => v (σ n) k) (w k) atTop
        (Metric.closedBall 0 ((S.radius/2)^2/16))) ∧
      ∀ k i, TendstoUniformlyOn
        (fun n x => fderiv ℝ (v (σ n) k) x (EuclideanSpace.single i 1))
        (fun x => fderiv ℝ (w k) x (EuclideanSpace.single i 1)) atTop
        (Metric.closedBall 0 ((S.radius/2)^2/16)) := by
  obtain ⟨σ, hσ, hval, hder⟩ := static_C1_compactness S hs v hA hv hbound
    (fun n => raw_static_eq_zero_of_nondivergence S hframe a B C haS hBS hCS hs (v n) (hv n) (hpde n))
  choose w hw using hval
  choose D hD using hder
  let r : ℝ := (S.radius/2)^2/8
  have hr : 0 < r := by
    have hp := S.radius_pos
    dsimp [r]
    positivity
  have hrR : r < S.radius := by
    have hp := S.radius_pos
    have h1 := S.radius_le_one
    dsimp [r]
    nlinarith
  have hrs : r < s := hrR.trans hs
  have hsmall : Metric.closedBall (0 : E3) (r/2) ⊆ Metric.ball 0 r :=
    Metric.closedBall_subset_ball (by linarith)
  have hrr : Metric.closedBall (0 : E3) (r/2) ⊆ Metric.closedBall 0 r :=
    hsmall.trans Metric.ball_subset_closedBall
  have hrsub : Metric.ball (0 : E3) r ⊆ Metric.ball 0 s := Metric.ball_subset_ball hrs.le
  have hrRsub : Metric.ball (0 : E3) r ⊆ Metric.ball 0 S.radius := Metric.ball_subset_ball hrR.le
  have hc1 : ∀ k, ContDiffOn ℝ 1 (w k) (Metric.ball 0 r) ∧
      ∀ i x, x ∈ Metric.ball 0 r → fderiv ℝ (w k) x (S.frame i) = D i k x := by
    intro k
    exact contDiffOn_one_of_uniform_frame_limits S.frame (fun n => v (σ n) k) (w k)
      (fun i => D i k)
      (fun n => ((hv (σ n) k).of_le (by simp)).mono hrsub)
      ((hw k).mono Metric.ball_subset_closedBall)
      (fun i => (hD i k).mono Metric.ball_subset_closedBall)
  have hdsmall : ∀ k i, TendstoUniformlyOn
      (fun n x => fderiv ℝ (v (σ n) k) x (EuclideanSpace.single i 1))
      (fun x => fderiv ℝ (w k) x (EuclideanSpace.single i 1)) atTop (Metric.closedBall 0 (r/2)) := by
    intro k i
    have hd := hD i k
    simp only [hframe, EuclideanSpace.basisFun_apply] at hd
    rw [Metric.tendstoUniformlyOn_iff] at hd ⊢
    intro ε hε
    filter_upwards [hd ε hε] with n hn x hx
    have he := (hc1 k).2 i x (hsmall hx)
    rw [hframe, EuclideanSpace.basisFun_apply] at he
    rw [he]
    exact hn x (hrr hx)
  have hβ := divergenceFirst_contDiffOn Metric.isOpen_ball a ha B hB
  have hpair := smooth_classicalSystem_limit Metric.isOpen_ball
    (isCompact_closedBall (0 : E3) (r/2)) hsmall Metric.isOpen_ball Metric.ball_subset_closedBall
    a (fun i j => (ha i j).mono hrsub) (fun x hx => hpos x (hrsub hx))
    (divergenceFirst a B) C (fun k l i => (hβ k l i).mono hrsub)
    (fun k l => (hC k l).mono hrsub) (fun n => v (σ n)) w
    (fun n k => (hv (σ n) k).mono hrsub) (fun k => (hc1 k).1)
    (fun k => (hw k).mono hrr) hdsmall (fun n k x hx => by
      rw [classicalSystem_eq_nondivergenceSystem Metric.isOpen_ball a
        (fun i j => (ha i j).mono hrsub) B C (v (σ n))
        (fun l => (hv (σ n) l).mono hrsub) k hx]
      exact hpde (σ n) k x (hrRsub hx))
  have hhalf : r/2 = (S.radius/2)^2/16 := by dsimp [r]; ring
  refine ⟨σ, w, hσ, ?_, ?_, ?_, ?_⟩
  · simpa only [← hhalf] using hpair.1
  · intro k x hx
    rw [← hhalf] at hx
    rw [← classicalSystem_eq_nondivergenceSystem Metric.isOpen_ball a
      (fun i j => (ha i j).mono ((Metric.ball_subset_ball (by linarith : r/2 ≤ r)).trans hrsub))
      B C w hpair.1 k hx]
    exact hpair.2 k x hx
  · intro k
    simpa only [← hhalf] using (hw k).mono hrr
  · simpa only [← hhalf] using hdsmall

end BryantVerification.ParabolicLp
