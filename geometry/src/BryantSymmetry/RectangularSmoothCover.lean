import BryantSymmetry.RectangularSourceL2

noncomputable section
open Set Real
open scoped ContDiff
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1000000
variable {E ι : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [Fintype ι]

theorem rectangular_expansion_separates (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ)
    {z : E} (hz : z ∉ rectangularClosure c a b) :
    ∃ eps : ℝ, 0<eps ∧
      z ∉ rectangularClosure c (fun i => a i-eps) (fun i => b i+eps) := by
  classical
  have he : ∃ i, c z i<a i ∨ b i<c z i := by
    by_contra! hh
    exact hz ⟨fun i => (hh i).1,fun i => (hh i).2⟩
  obtain ⟨i,hi | hi⟩ := he
  · refine ⟨(a i-c z i)/2,by linarith,?_⟩
    intro h
    have hh := h.1 i
    dsimp only at hh
    linarith
  · refine ⟨(c z i-b i)/2,by linarith,?_⟩
    intro h
    have hh := h.2 i
    dsimp only at hh
    linarith

/-- An actual smooth compact function is one on the whole closed source
box and has support disjoint from a prescribed exterior point. -/
theorem exists_smooth_rectangular_cover (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ)
    {z : E} (hz : z ∉ rectangularClosure c a b) :
    ∃ psi : E → ℝ, ContDiff ℝ ∞ psi ∧ HasCompactSupport psi ∧
      (∀ x, 0≤psi x ∧ psi x≤1) ∧
      (∀ x ∈ rectangularClosure c a b, psi x=1) ∧ z ∉ tsupport psi := by
  obtain ⟨eps,heps,hout⟩ := rectangular_expansion_separates c a b hz
  obtain ⟨N,hN⟩ := exists_nat_gt eps⁻¹
  let psi := rectangularCutoff c (fun i => a i-eps) (fun i => b i+eps) N
  have hn : 0≤(N : ℝ)+1 := by positivity
  have hscale : 1≤((N : ℝ)+1)*eps := by
    have hh := mul_le_mul_of_nonneg_right hN.le heps.le
    rw [inv_mul_cancel₀ heps.ne'] at hh
    nlinarith
  refine ⟨psi,rectangularCutoff_contDiff _ _ _ _,rectangularCutoff_hasCompactSupport _ _ _ _,
    rectangularCutoff_bounds _ _ _ _,?_,?_⟩
  · intro x hx
    dsimp only [psi,rectangularCutoff,smoothBoxCutoff]
    apply Finset.prod_eq_one
    intro i hi
    have hl := mul_le_mul_of_nonneg_left (hx.1 i) hn
    have hr := mul_le_mul_of_nonneg_left (hx.2 i) hn
    have hl1 : 1≤((N : ℝ)+1)*(c x i-(a i-eps)) := by nlinarith
    have hr1 : 1≤((N : ℝ)+1)*((b i+eps)-c x i) := by nlinarith
    simp only [smoothIntervalCutoff,smoothTransition.one_of_one_le hl1,
      smoothTransition.one_of_one_le hr1,one_mul]
  · intro h
    exact hout (rectangularCutoff_tsupport _ _ _ _ h)

end BryantVerification.ParabolicLp
