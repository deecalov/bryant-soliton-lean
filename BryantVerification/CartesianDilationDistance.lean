import BryantVerification.CartesianDilation
import BryantVerification.CartesianDistance

/-! # Dilation of the metric form, path lengths and path distance -/

namespace BryantVerification
namespace CartesianChart

open Set MeasureTheory
open scoped ENNReal

variable {N : ℕ}

theorem gCLM_dilation (A B : ℝ → ℝ) (a : ℝ) (x v w : Fin N → ℝ) :
    gCLM A B (a • x) (a • v) (a • w) =
      a ^ 2 * gCLM (fun s => A (a ^ 2 * s)) (fun s => a ^ 2 * B (a ^ 2 * s)) x v w := by
  have hg := congrFun (gCart_rescale (N := N) A B a) x
  simp only [gCLM_apply, Pi.smul_apply, smul_eq_mul]
  rw [← hg, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro j _
  ring

theorem cartSpeed_dilation (A B : ℝ → ℝ) {a : ℝ} (ha : 0 < a)
    (γ V : ℝ → (Fin N → ℝ)) (t : ℝ) :
    cartSpeed A B (fun u => a • γ u) (fun u => a • V u) t =
      a * cartSpeed (fun s => A (a ^ 2 * s)) (fun s => a ^ 2 * B (a ^ 2 * s)) γ V t := by
  have he := gCLM_dilation A B a (γ t) (V t) (V t)
  simp only [gCLM_apply] at he
  unfold cartSpeed
  rw [he, Real.sqrt_mul (sq_nonneg a), Real.sqrt_sq ha.le]

noncomputable def cartPathCost (A B : ℝ → ℝ) (γ : ℝ → (Fin N → ℝ)) : ℝ≥0∞ :=
  ENNReal.ofReal (∫ t in (0 : ℝ)..1, cartSpeed A B γ (fun u => deriv γ u) t)

theorem cartPathCost_dilation (A B : ℝ → ℝ) {a : ℝ} (ha : 0 < a)
    (γ : ℝ → (Fin N → ℝ)) :
    cartPathCost A B (fun t => a • γ t) =
      ENNReal.ofReal a *
        cartPathCost (fun s => A (a ^ 2 * s)) (fun s => a ^ 2 * B (a ^ 2 * s)) γ := by
  have hv : (fun t => deriv (fun u => a • γ u) t) = fun t => a • deriv γ t := by
    funext t
    exact deriv_fun_const_smul_field a γ
  unfold cartPathCost
  rw [hv]
  simp_rw [cartSpeed_dilation A B ha]
  rw [intervalIntegral.integral_const_mul, ENNReal.ofReal_mul ha.le]

theorem cartPathInf_as_iInf (A B : ℝ → ℝ) (x y : Fin N → ℝ) :
    cartPathInf A B x y =
      ⨅ (γ : ℝ → (Fin N → ℝ)) (_ : ContDiff ℝ 1 γ) (_ : γ 0 = x) (_ : γ 1 = y),
        cartPathCost A B γ := rfl

theorem cartPathInf_le_cost (A B : ℝ → ℝ) {x y : Fin N → ℝ}
    {γ : ℝ → (Fin N → ℝ)} (hc : ContDiff ℝ 1 γ) (h0 : γ 0 = x) (h1 : γ 1 = y) :
    cartPathInf A B x y ≤ cartPathCost A B γ := by
  exact iInf_le_of_le γ (iInf_le_of_le hc (iInf_le_of_le h0 (iInf_le _ h1)))

/-- The dilation changes lengths, and hence the infimum over all paths, by `a`. -/
theorem cartPathInf_dilation (A B : ℝ → ℝ) {a : ℝ} (ha : 0 < a)
    (x y : Fin N → ℝ) :
    cartPathInf A B (a • x) (a • y) = ENNReal.ofReal a *
      cartPathInf (fun s => A (a ^ 2 * s)) (fun s => a ^ 2 * B (a ^ 2 * s)) x y := by
  let A' := fun s => A (a ^ 2 * s)
  let B' := fun s => a ^ 2 * B (a ^ 2 * s)
  have hc0 : ENNReal.ofReal a ≠ 0 := ne_of_gt (ENNReal.ofReal_pos.mpr ha)
  apply le_antisymm
  · change cartPathInf A B (a • x) (a • y) ≤ ENNReal.ofReal a * cartPathInf A' B' x y
    rw [cartPathInf_as_iInf A' B']
    simp_rw [ENNReal.mul_iInf_of_ne hc0 ENNReal.ofReal_ne_top]
    refine le_iInf fun γ => le_iInf fun hγ => le_iInf fun h0 => le_iInf fun h1 => ?_
    have hd : ContDiff ℝ 1 (fun t => a • γ t) := by
      exact ContDiff.const_smul a hγ
    calc
      cartPathInf A B (a • x) (a • y) ≤ cartPathCost A B (fun t => a • γ t) :=
        cartPathInf_le_cost A B hd (congrArg (fun v => a • v) h0)
          (congrArg (fun v => a • v) h1)
      _ = ENNReal.ofReal a * cartPathCost A' B' γ := cartPathCost_dilation A B ha γ
  · change ENNReal.ofReal a * cartPathInf A' B' x y ≤ cartPathInf A B (a • x) (a • y)
    rw [cartPathInf_as_iInf A B]
    refine le_iInf fun η => le_iInf fun hη => le_iInf fun h0 => le_iInf fun h1 => ?_
    let γ := fun t => a⁻¹ • η t
    have hd : ContDiff ℝ 1 γ := by
      exact ContDiff.const_smul a⁻¹ hη
    have hg0 : γ 0 = x := by simp [γ, h0, smul_smul, ha.ne']
    have hg1 : γ 1 = y := by simp [γ, h1, smul_smul, ha.ne']
    have he : (fun t => a • γ t) = η := by
      funext t
      simp [γ, smul_smul, ha.ne']
    calc
      ENNReal.ofReal a * cartPathInf A' B' x y ≤
          ENNReal.ofReal a * cartPathCost A' B' γ :=
        mul_le_mul_right (cartPathInf_le_cost A' B' hd hg0 hg1) _
      _ = cartPathCost A B η := by
        rw [← cartPathCost_dilation A B ha γ, he]

theorem cartPathInf_eq_of_metric {A B C D : ℝ → ℝ}
    (h : gCart (N := N) A B = gCart C D) : cartPathInf (N := N) A B = cartPathInf C D := by
  funext x y
  simp only [cartPathInf, cartSpeed, h]

theorem dilation_bijective {a : ℝ} (ha : a ≠ 0) :
    Function.Bijective (fun x : Fin N → ℝ => a • x) := by
  constructor
  · intro x y h
    have hh := congrArg (fun v => a⁻¹ • v) h
    simpa only [smul_smul, inv_mul_cancel₀ ha, one_smul] using hh
  · intro y
    refine ⟨a⁻¹ • y, ?_⟩
    simp only [smul_smul, mul_inv_cancel₀ ha, one_smul]

end CartesianChart
end BryantVerification
