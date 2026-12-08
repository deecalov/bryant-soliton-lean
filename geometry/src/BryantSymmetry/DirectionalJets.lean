import BryantSymmetry.LocalVectorInterior
import BryantSymmetry.LocalVectorLp
import BryantSymmetry.HeatWindowCzero
import BryantSymmetry.LocalWsixCompactness

/-! Directional derivatives on space-time along lists of directions.

For a function `u` on space-time `ℝ × ℝ³` (with the `L²` product norm of the accepted
parabolic estimates) `dv v u` is the derivative in the fixed direction `v`, and `Dl ℓ u` is
the iterated derivative along a list of directions, the head of the list being applied last.
On an open set where `u` is smooth these derivatives are smooth, commute, satisfy the sum and
product rules, depend only on the restriction of `u` to the set, and commute with
translations (`shift`). The raw derivatives of the accepted heat systems are `dv` in the time
direction `tdir` and in the directions `sdir i` of the standard frame of the space.

This is the calculus used by the interior estimates of all orders for linear parabolic
systems (`SystemJetBounds`). -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicJets
open BryantVerification.ParabolicLp
set_option maxHeartbeats 1000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

/-- The standard frame of the space. -/
def stdFrame : OrthonormalBasis (Fin 3) ℝ E3 := EuclideanSpace.basisFun (Fin 3) ℝ

/-- The direction of the time. -/
def tdir : ST3 := heatTimeDirection

/-- The directions of the standard frame of the space. -/
def sdir (i : Fin 3) : ST3 := heatSpaceDirection (stdFrame i)

/-- The derivative of a function on space-time in a fixed direction. -/
def dv (v : ST3) (u : ST3 → ℂ) (z : ST3) : ℂ := fderiv ℝ u z v

/-- The iterated derivative along a list of directions; the head is applied last. -/
def Dl (ℓ : List ST3) (u : ST3 → ℂ) : ST3 → ℂ := ℓ.foldr dv u

@[simp] theorem Dl_nil (u : ST3 → ℂ) : Dl [] u = u := rfl

@[simp] theorem Dl_cons (v : ST3) (ℓ : List ST3) (u : ST3 → ℂ) :
    Dl (v :: ℓ) u = dv v (Dl ℓ u) := rfl

theorem Dl_append (ℓ₁ ℓ₂ : List ST3) (u : ST3 → ℂ) : Dl (ℓ₁ ++ ℓ₂) u = Dl ℓ₁ (Dl ℓ₂ u) := by
  unfold Dl
  rw [List.foldr_append]

theorem rawHeatTime_eq_dv (u : ST3 → ℂ) : rawHeatTime u = dv tdir u := rfl

theorem rawHeatFirst_eq_dv (i : Fin 3) (u : ST3 → ℂ) :
    rawHeatFirst (stdFrame i) u = dv (sdir i) u := rfl

theorem rawHeatSecond_eq_dv (i j : Fin 3) (u : ST3 → ℂ) :
    rawHeatSecond (stdFrame i) (stdFrame j) u = dv (sdir i) (dv (sdir j) u) := rfl

section Open
variable {U : Set ST3}

/-- A function smooth on an open set is differentiable at its points. -/
theorem differentiableAt_of_contDiffOn (hU : IsOpen U) {u : ST3 → ℂ}
    (hu : ContDiffOn ℝ ∞ u U) {z : ST3} (hz : z ∈ U) : DifferentiableAt ℝ u z :=
  (hu.contDiffAt (hU.mem_nhds hz)).differentiableAt (by simp)

/-- The directional derivative of a function smooth on an open set is smooth there. -/
theorem dv_contDiffOn (hU : IsOpen U) {u : ST3 → ℂ} (hu : ContDiffOn ℝ ∞ u U) (v : ST3) :
    ContDiffOn ℝ ∞ (dv v u) U :=
  (hu.fderiv_of_isOpen hU (by rw [ENat.coe_top_add_one])).clm_apply contDiffOn_const

/-- The iterated derivatives of a function smooth on an open set are smooth there. -/
theorem Dl_contDiffOn (hU : IsOpen U) {u : ST3 → ℂ} (hu : ContDiffOn ℝ ∞ u U)
    (ℓ : List ST3) : ContDiffOn ℝ ∞ (Dl ℓ u) U := by
  induction ℓ with
  | nil => exact hu
  | cons v ℓ ih => exact dv_contDiffOn hU ih v

/-- The directional derivative on an open set depends only on the values on the set. -/
theorem dv_congr (hU : IsOpen U) {u w : ST3 → ℂ} (h : ∀ z ∈ U, u z = w z) (v : ST3) :
    ∀ z ∈ U, dv v u z = dv v w z := by
  intro z hz
  have he : u =ᶠ[𝓝 z] w := by
    filter_upwards [hU.mem_nhds hz] with y hy using h y hy
  unfold dv
  rw [he.fderiv_eq]

/-- The iterated derivatives on an open set depend only on the values on the set. -/
theorem Dl_congr (hU : IsOpen U) {u w : ST3 → ℂ} (h : ∀ z ∈ U, u z = w z) (ℓ : List ST3) :
    ∀ z ∈ U, Dl ℓ u z = Dl ℓ w z := by
  induction ℓ with
  | nil => exact h
  | cons v ℓ ih => exact dv_congr hU ih v

/-- Derivatives in two directions commute for a function smooth on an open set. -/
theorem dv_comm (hU : IsOpen U) {u : ST3 → ℂ} (hu : ContDiffOn ℝ ∞ u U) (v w : ST3)
    {z : ST3} (hz : z ∈ U) : dv v (dv w u) z = dv w (dv v u) z := by
  have hcd : ContDiffAt ℝ ∞ u z := hu.contDiffAt (hU.mem_nhds hz)
  have hd : DifferentiableAt ℝ (fderiv ℝ u) z :=
    (hcd.fderiv_right (m := ∞) (by rw [ENat.coe_top_add_one])).differentiableAt (by simp)
  have key : ∀ a b : ST3, dv a (dv b u) z = fderiv ℝ (fderiv ℝ u) z a b := by
    intro a b
    have h1 : HasFDerivAt (fun y => fderiv ℝ u y b)
        ((ContinuousLinearMap.apply ℝ ℂ b).comp (fderiv ℝ (fderiv ℝ u) z)) z :=
      (ContinuousLinearMap.apply ℝ ℂ b).hasFDerivAt.comp z hd.hasFDerivAt
    change fderiv ℝ (fun y => fderiv ℝ u y b) z a = _
    rw [h1.fderiv]
    rfl
  rw [key, key]
  exact (hcd.isSymmSndFDerivAt (by
    rw [minSmoothness_of_isRCLikeNormedField]
    norm_cast)).eq v w

end Open

section Rules
variable {f g : ST3 → ℂ} {z : ST3}

theorem dv_add (hf : DifferentiableAt ℝ f z) (hg : DifferentiableAt ℝ g z) (v : ST3) :
    dv v (fun y => f y + g y) z = dv v f z + dv v g z := by
  unfold dv
  rw [fderiv_fun_add hf hg]
  rfl

theorem dv_sub (hf : DifferentiableAt ℝ f z) (hg : DifferentiableAt ℝ g z) (v : ST3) :
    dv v (fun y => f y - g y) z = dv v f z - dv v g z := by
  unfold dv
  rw [fderiv_fun_sub hf hg]
  rfl

theorem dv_mul (hf : DifferentiableAt ℝ f z) (hg : DifferentiableAt ℝ g z) (v : ST3) :
    dv v (fun y => f y * g y) z = dv v f z * g z + f z * dv v g z := by
  unfold dv
  rw [fderiv_fun_mul hf hg]
  simp only [add_apply, smul_apply, smul_eq_mul]
  ring

theorem dv_sum {κ : Type*} (s : Finset κ) {F : κ → ST3 → ℂ}
    (hF : ∀ i ∈ s, DifferentiableAt ℝ (F i) z) (v : ST3) :
    dv v (fun y => ∑ i ∈ s, F i y) z = ∑ i ∈ s, dv v (F i) z := by
  unfold dv
  rw [fderiv_fun_sum hF, sum_apply]

theorem dv_zero (v : ST3) : dv v (fun _ => (0:ℂ)) z = 0 := by
  unfold dv
  rw [fderiv_fun_const]
  rfl

end Rules

/-- The translate of a function on space-time. -/
def shift (z₀ : ST3) (u : ST3 → ℂ) (z : ST3) : ℂ := u (z₀ + z)

theorem dv_shift (z₀ v : ST3) (u : ST3 → ℂ) : dv v (shift z₀ u) = shift z₀ (dv v u) := by
  funext z
  unfold dv shift
  rw [fderiv_comp_add_left]

theorem Dl_shift (z₀ : ST3) (ℓ : List ST3) (u : ST3 → ℂ) :
    Dl ℓ (shift z₀ u) = shift z₀ (Dl ℓ u) := by
  induction ℓ with
  | nil => rfl
  | cons v ℓ ih => rw [Dl_cons, ih, dv_shift, Dl_cons]

/-- The translate of a function smooth on a set is smooth on every set mapped into it. -/
theorem shift_contDiffOn {U : Set ST3} {u : ST3 → ℂ} (hu : ContDiffOn ℝ ∞ u U) (z₀ : ST3)
    {V : Set ST3} (hV : ∀ z ∈ V, z₀ + z ∈ U) : ContDiffOn ℝ ∞ (shift z₀ u) V :=
  hu.comp (contDiff_const.add contDiff_id).contDiffOn hV

/-- The norm of a point of a parabolic cylinder of radius at most one. -/
theorem norm_le_of_cylinder {ρ : ℝ} (hρ : 0 ≤ ρ) (hρ1 : ρ ≤ 1) {z : ST3}
    (ht : |z.fst| ≤ ρ^2) (hx : ‖z.snd‖ ≤ ρ) : ‖z‖ ≤ 2*ρ := by
  have hn := WithLp.prod_norm_sq_eq_of_L2 z
  rw [Real.norm_eq_abs] at hn
  have h0 := norm_nonneg z
  have h1 := abs_nonneg z.fst
  have h2 := norm_nonneg z.snd
  have hρ2 : ρ^2 ≤ ρ := by nlinarith
  by_contra hc
  rw [not_le] at hc
  nlinarith [mul_self_le_mul_self h1 ht, mul_self_le_mul_self h2 hx,
    mul_self_lt_mul_self (by positivity : (0:ℝ) ≤ 2*ρ) hc]

/-- Around a point of an open set there is a closed parabolic cylinder inside the set. -/
theorem exists_cylinder_subset {U : Set ST3} (hU : IsOpen U) {z₀ : ST3} (hz : z₀ ∈ U) :
    ∃ ρ : ℝ, 0 < ρ ∧ ρ ≤ 1 ∧ ∀ z : ST3, |z.fst| ≤ ρ^2 → ‖z.snd‖ ≤ ρ → z₀ + z ∈ U := by
  obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.mp hU z₀ hz
  refine ⟨min 1 (ε/3), lt_min one_pos (by positivity), min_le_left _ _, fun z ht hx => ?_⟩
  apply hball
  rw [Metric.mem_ball, dist_eq_norm, add_sub_cancel_left]
  have h := norm_le_of_cylinder (le_min zero_le_one (by positivity)) (min_le_left _ _) ht hx
  have h3 : min 1 (ε/3) ≤ ε/3 := min_le_right _ _
  linarith

/-- The points of an open parabolic cylinder lie in the closed one. -/
theorem cylinder_bounds {ρ : ℝ} {z : ST3} (hz : z ∈ parabolicCylinder ρ) :
    |z.fst| ≤ ρ^2 ∧ ‖z.snd‖ ≤ ρ := ⟨hz.1.le, hz.2.le⟩

end BryantVerification.ParabolicJets
