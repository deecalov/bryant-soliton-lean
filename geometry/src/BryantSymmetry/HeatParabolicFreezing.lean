import BryantSymmetry.HeatTimeEstimate

noncomputable section
open MeasureTheory Set
open scoped ENNReal MatrixOrder
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

/-- Derivative bounds on the genuine coefficients give an explicit
parabolic support radius at which the actual L6 principal estimate holds.
The radius is chosen from the previously proved oscillation formula. -/
theorem exists_heat_parabolic_freezing_radius (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ℝ → E3 → M3) (dx : ℝ → E3 → Fin 3 → Fin 3 → E3 →L[ℝ] ℝ)
    (dt : ℝ → E3 → M3) (J : Set ℝ) (Ω : Set E3) (hJ : Convex ℝ J) (hΩ : Convex ℝ Ω)
    {s : ℝ} {x : E3} (hs : s ∈ J) (hx : x ∈ Ω) (hA : (a s x).PosDef)
    {Lx Lt : ℝ} (hLx : 0 ≤ Lx) (hLt : 0 ≤ Lt)
    (hxd : ∀ i j, ∀ t ∈ J, ∀ y ∈ Ω, HasFDerivAt (fun y => a t y i j) (dx t y i j) y)
    (htd : ∀ i j, ∀ y ∈ Ω, ∀ t ∈ J, HasDerivAt (fun t => a t y i j) (dt t y i j) t)
    (hxb : ∀ i j, ∀ t ∈ J, ∀ y ∈ Ω, ‖dx t y i j‖ ≤ Lx)
    (htb : ∀ i j, ∀ t ∈ J, ∀ y ∈ Ω, ‖dt t y i j‖ ≤ Lt)
    (ha : ∀ i j, AEStronglyMeasurable (fun z : ST3 => (a z.fst z.snd i j : ℂ)) volume) :
    ∃ ρ : ℝ, 0 < ρ ∧ ρ ≤ 1 ∧ ∀ f : SchwartzMap ST3 ℂ,
      (∀ z ∈ tsupport f, z.fst ∈ J ∧ z.snd ∈ Ω ∧ ‖z.snd - x‖ ≤ ρ ∧ |z.fst - s| ≤ ρ ^ 2) →
      heatSecondSixNorm b f ≤ 2 * heatMatrixConstant b (a s x) hA *
        lpNorm (heatVariableOperator b (fun z => a z.fst z.snd) f) 6 volume := by
  let C := heatMatrixConstant b (a s x) hA
  let ρ := coefficientFreezingRadius C Lx Lt
  have hC : 0 ≤ C := (heatMatrixConstant_pos b (a s x) hA).le
  obtain ⟨hρ, hρ1, hsmall⟩ := coefficientFreezingRadius_control hC hLx hLt
  refine ⟨ρ, hρ, hρ1, ?_⟩
  intro f hf
  have hε : 0 ≤ Lx * ρ + Lt * ρ ^ 2 := by positivity
  have hosc (z : ST3) (hz : z ∈ tsupport f) (i j : Fin 3) :
      |a z.fst z.snd i j - a s x i j| ≤ Lx * ρ + Lt * ρ ^ 2 := by
    obtain ⟨ht, hy, hdist, htime⟩ := hf z hz
    have hh := coefficient_parabolic_oscillation (fun t y => a t y i j)
      (fun t y => dx t y i j) (fun t y => dt t y i j) hΩ hJ hLx hLt
      (hxd i j) (htd i j) (hxb i j) (htb i j) hs ht hx hy hdist htime
    simpa only [Real.norm_eq_abs] using hh
  exact (heatVariable_second_Lsix_absorb b (fun z => a z.fst z.snd) (a s x) hA f
    hε ha hosc hsmall.le).2

end BryantVerification.ParabolicLp
