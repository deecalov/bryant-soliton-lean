import BryantSymmetry.RectangularSourceL2

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1800000
set_option backward.isDefEq.respectTransparency false
variable {E ι : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [Fintype ι]

def exhaustionBox (c : E ≃L[ℝ] (ι → ℝ)) (r : ℝ) : Set E :=
  rectangularClosure c (fun _ => -r) (fun _ => r)

def exhaustionPlateau (c : E ≃L[ℝ] (ι → ℝ)) (r : ℝ) : E → ℝ :=
  rectangularCutoff c (fun _ => -r-1) (fun _ => r+1) 0

omit [Fintype ι] in
theorem exhaustionBox_isCompact (c : E ≃L[ℝ] (ι → ℝ)) (r : ℝ) :
    IsCompact (exhaustionBox c r) := rectangularClosure_isCompact _ _ _

omit [Fintype ι] in
theorem exhaustionBox_isClosed (c : E ≃L[ℝ] (ι → ℝ)) (r : ℝ) :
    IsClosed (exhaustionBox c r) := rectangularClosure_isClosed _ _ _

theorem exhaustionPlateau_contDiff (c : E ≃L[ℝ] (ι → ℝ)) (r : ℝ) :
    ContDiff ℝ ∞ (exhaustionPlateau c r) := rectangularCutoff_contDiff _ _ _ _

theorem exhaustionPlateau_hasCompactSupport (c : E ≃L[ℝ] (ι → ℝ)) (r : ℝ) :
    HasCompactSupport (exhaustionPlateau c r) := rectangularCutoff_hasCompactSupport _ _ _ _

theorem exhaustionPlateau_bounds (c : E ≃L[ℝ] (ι → ℝ)) (r : ℝ) (x : E) :
    0≤exhaustionPlateau c r x ∧ exhaustionPlateau c r x≤1 := rectangularCutoff_bounds _ _ _ _ _

theorem exhaustionPlateau_one (c : E ≃L[ℝ] (ι → ℝ)) (r : ℝ) {x : E}
    (hx : x ∈ exhaustionBox c r) : exhaustionPlateau c r x=1 := by
  classical
  dsimp only [exhaustionPlateau,rectangularCutoff,smoothBoxCutoff]
  apply Finset.prod_eq_one
  intro i hi
  have hl : -r≤c x i := hx.1 i
  have hr : c x i≤r := hx.2 i
  simp only [smoothIntervalCutoff,Nat.cast_zero,zero_add,one_mul]
  rw [smoothTransition.one_of_one_le (by linarith : 1≤c x i-(-r-1)),
      smoothTransition.one_of_one_le (by linarith : 1≤r+1-c x i),one_mul]

theorem exhaustionPlateau_tsupport (c : E ≃L[ℝ] (ι → ℝ)) (r : ℝ) :
    tsupport (exhaustionPlateau c r) ⊆ exhaustionBox c (r+1) := by
  have h := rectangularCutoff_tsupport c (fun _ => -r-1) (fun _ => r+1) 0
  simpa only [exhaustionPlateau,exhaustionBox,neg_add_rev,sub_eq_add_neg,add_comm] using h

theorem exhaustionBox_eventually_mem (c : E ≃L[ℝ] (ι → ℝ)) (x : E) :
    ∀ᶠ n : ℕ in atTop, x ∈ exhaustionBox c ((n : ℝ)+1) := by
  obtain ⟨N,hN⟩ := exists_nat_gt ‖c x‖
  filter_upwards [eventually_ge_atTop N] with n hn
  have hn' : (N : ℝ)≤(n : ℝ) := by exact_mod_cast hn
  have hb (i : ι) : |c x i|≤(n : ℝ)+1 := by
    have hi := norm_le_pi_norm (c x) i
    rw [Real.norm_eq_abs] at hi
    linarith
  exact ⟨fun i => (abs_le.mp (hb i)).1,fun i => (abs_le.mp (hb i)).2⟩

end BryantVerification.ParabolicLp
