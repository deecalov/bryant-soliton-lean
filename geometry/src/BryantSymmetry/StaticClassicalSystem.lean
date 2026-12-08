import BryantSymmetry.StaticDivergenceSystem

/-! Static lifts identify the raw heat system with its classical elliptic system. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Set Filter
open scoped Topology ContDiff

namespace BryantVerification.ParabolicLp
open BryantVerification.EllipticSystem
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

/-- The second space derivative of a static lift is the lift of the second derivative. -/
theorem rawHeatSecond_staticLift {U : Set E3} (hU : IsOpen U) (v : E3 → ℝ)
    (hv : ContDiffOn ℝ ∞ v U) {z : ST3} (hz : heatSndMap z ∈ U) (e f : E3) :
    rawHeatSecond e f (staticLift v) z =
      staticLift (fun x => fderiv ℝ (fun y => fderiv ℝ v y f) x e) z := by
  have hg : rawHeatFirst f (staticLift v) =ᶠ[𝓝 z] staticLift (fun y => fderiv ℝ v y f) := by
    filter_upwards [(hU.preimage (heatSndMap (V := E3)).continuous).mem_nhds hz] with y hy
    exact rawHeatFirst_staticLift
      ((hv.contDiffAt (hU.mem_nhds hy)).differentiableAt (by simp)) f
  change fderiv ℝ (rawHeatFirst f (staticLift v)) z (heatSpaceDirection e) = _
  rw [hg.fderiv_eq]
  have hvf : ContDiffOn ℝ ∞ (fun y => fderiv ℝ v y f) U :=
    (hv.fderiv_of_isOpen hU (by rw [ENat.coe_top_add_one])).clm_apply contDiffOn_const
  exact rawHeatFirst_staticLift
    ((hvf.contDiffAt (hU.mem_nhds hz)).differentiableAt (by simp)) e

/-- **The raw static heat operator equals the negative of the elliptic operator.** -/
theorem rawHeatSystemOperator_staticLift {U : Set E3} (hU : IsOpen U)
    (a : E3 → M3) (B : Fin 3 → Fin 3 → Fin 3 → E3 → ℝ)
    (C : Fin 3 → Fin 3 → E3 → ℝ) (v : Fin 3 → E3 → ℝ)
    (hv : ∀ k, ContDiffOn ℝ ∞ (v k) U) (k : Fin 3) {z : ST3} (hz : heatSndMap z ∈ U) :
    rawHeatSystemOperator (EuclideanSpace.basisFun (Fin 3) ℝ)
      (fun z => a (heatSndMap z)) (fun z i k l => B k l i (heatSndMap z))
      (fun z k l => C k l (heatSndMap z)) (fun k => staticLift (v k)) k z =
        -(nondivergenceSystem a B C v k (heatSndMap z) : ℂ) := by
  have hd : ∀ l, DifferentiableAt ℝ (v l) (heatSndMap z) := fun l =>
    ((hv l).contDiffAt (hU.mem_nhds hz)).differentiableAt (by simp)
  unfold rawHeatSystemOperator
  simp only [EuclideanSpace.basisFun_apply, rawHeatTime_staticLift (hd k),
    rawHeatSecond_staticLift hU _ (hv k) hz,
    fun i l => rawHeatFirst_staticLift (hd l) (EuclideanSpace.single i 1), staticLift]
  unfold nondivergenceSystem classicalSource
  push_cast
  rw [Finset.sum_comm (f := fun i l =>
    (B k l i (heatSndMap z) : ℂ) *
      (fderiv ℝ (v l) (heatSndMap z) (EuclideanSpace.single i 1) : ℂ))]
  ring

/-- The coefficient equalities on a cylinder suffice to use the static compactness theorem. -/
theorem raw_static_eq_zero_of_nondivergence (S : HeatSystemCoefficients)
    (hframe : S.frame = EuclideanSpace.basisFun (Fin 3) ℝ)
    (a : E3 → M3) (B : Fin 3 → Fin 3 → Fin 3 → E3 → ℝ)
    (C : Fin 3 → Fin 3 → E3 → ℝ)
    (ha : ∀ z ∈ parabolicCylinder S.radius, S.principal z = a (heatSndMap z))
    (hB : ∀ z ∈ parabolicCylinder S.radius, ∀ i k l, S.first z i k l = B k l i (heatSndMap z))
    (hC : ∀ z ∈ parabolicCylinder S.radius, ∀ k l, S.zeroth z k l = C k l (heatSndMap z))
    {s : ℝ} (hs : S.radius < s) (v : Fin 3 → E3 → ℝ)
    (hv : ∀ k, ContDiffOn ℝ ∞ (v k) (Metric.ball 0 s))
    (hpde : ∀ k x, x ∈ Metric.ball 0 S.radius → nondivergenceSystem a B C v k x = 0)
    (k : Fin 3) (z : ST3) (hz : z ∈ parabolicCylinder S.radius) :
    rawHeatSystemOperator S.frame S.principal S.first S.zeroth
      (fun k => staticLift (v k)) k z = 0 := by
  have hx : heatSndMap z ∈ Metric.ball (0 : E3) S.radius := mem_ball_zero_iff.mpr hz.2
  have hx' : heatSndMap z ∈ Metric.ball (0 : E3) s := mem_ball_zero_iff.mpr (hz.2.trans hs)
  have h := rawHeatSystemOperator_staticLift Metric.isOpen_ball a B C v hv k hx'
  unfold rawHeatSystemOperator at h ⊢
  simp only [hframe, ha z hz, hB z hz, hC z hz]
  rw [h, hpde k _ hx, Complex.ofReal_zero, neg_zero]

end BryantVerification.ParabolicLp
