import BryantVerification.GlobalContinuation
import BryantVerification.RadialSmoothSlope

/-! # Classical scalar tip germs without a constructed model -/

namespace BryantVerification

open Set Filter
open scoped Topology ContDiff

/-- A regular classical germ of a given scalar profile. No numerical bounds
or reference solution occur in this predicate. -/
def ClassicalScalarTipGerm (n : ℝ) (h : ℝ → ℝ) (a : ℝ) : Prop :=
  ∃ R > 0, ∃ u u₁ u₂ : ℝ → ℝ,
    u 0 = a ∧
    (∀ x ∈ Icc (0 : ℝ) R,
      HasDerivAt u (u₁ x) x ∧ HasDerivAt u₁ (u₂ x) x ∧
        regularizedTipResidual n x (u x) (u₁ x) (u₂ x) = 0) ∧
    ContinuousWithinAt u₂ (Ici (0 : ℝ)) 0 ∧
    EqOn h (fun x => tipH x (u x)) (Icc (0 : ℝ) R)

/-- Three derivatives of the restored height supply the two derivatives
needed by singular uniqueness. The residual at zero follows by continuity. -/
theorem classicalScalarTipGerm_of_contDiff {n a R : ℝ} {H : ℝ → ℝ}
    (hR : 0 < R) (hH : ContDiff ℝ 3 H) (hH0 : H 0 = 1)
    (ha : deriv H 0 = a)
    (hres : ∀ x ∈ Ioo (0 : ℝ) R,
      familyResidual n x (H x) (deriv H x) (deriv (deriv H) x) = 0) :
    ClassicalScalarTipGerm n H a := by
  let u := dslope H 0
  let u₁ := deriv u
  let u₂ := deriv u₁
  have hu : ContDiff ℝ 2 u := contDiff_dslope_zero_nat 2 hH
  have hu₁ : ContDiff ℝ 1 u₁ := hu.deriv'
  have hu₂ : Continuous u₂ := hu₁.continuous_deriv_one
  have hud (x : ℝ) : HasDerivAt u (u₁ x) x :=
    (hu.differentiable (by norm_num) x).hasDerivAt
  have hu₁d (x : ℝ) : HasDerivAt u₁ (u₂ x) x :=
    (hu₁.differentiable (by norm_num) x).hasDerivAt
  have hHrep : H = fun x => tipH x (u x) := by
    funext x
    have h := sub_smul_dslope H 0 x
    simp only [sub_zero, smul_eq_mul, hH0] at h
    dsimp [tipH, u]
    linarith
  have hdrep : deriv H = fun x => tipHXi x (u x) (u₁ x) := by
    funext x
    have hd := tipH_hasDerivAt (hud x)
    rw [← hHrep] at hd
    exact hd.deriv
  have hddrep (x : ℝ) : deriv (deriv H) x = tipHXiXi x (u₁ x) (u₂ x) := by
    have hd := tipHXi_hasDerivAt (hud x) (hu₁d x)
    rw [← hdrep] at hd
    exact hd.deriv
  have hreg : ∀ x ∈ Ioo (0 : ℝ) R,
      regularizedTipResidual n x (u x) (u₁ x) (u₂ x) = 0 := by
    intro x hx
    have hr := hres x hx
    rw [hddrep x, congrFun hdrep x, congrFun hHrep x, familyResidual_tip_factorization] at hr
    exact (mul_eq_zero.mp hr).resolve_left (pow_ne_zero 2 hx.1.ne')
  have hcont : Continuous (fun x => regularizedTipResidual n x (u x) (u₁ x) (u₂ x)) := by
    unfold regularizedTipResidual
    fun_prop
  have hclosed : EqOn (fun x => regularizedTipResidual n x (u x) (u₁ x) (u₂ x))
      (fun _ => (0 : ℝ)) (Icc 0 R) := by
    have heq : EqOn (fun x => regularizedTipResidual n x (u x) (u₁ x) (u₂ x))
        (fun _ => (0 : ℝ)) (Ioo 0 R) := hreg
    simpa only [closure_Ioo hR.ne] using heq.closure hcont continuous_const
  refine ⟨R, hR, u, u₁, u₂, ?_, ?_, hu₂.continuousAt.continuousWithinAt, ?_⟩
  · simpa only [u, dslope_same] using ha
  · intro x hx
    exact ⟨hud x, hu₁d x, hclosed hx⟩
  · intro x _
    exact congrFun hHrep x

end BryantVerification
