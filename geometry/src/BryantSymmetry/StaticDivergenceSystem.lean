import BryantSymmetry.EllipticSystemLimit

/-! The actual conversion between a scalar-principal nondivergence system and the
divergence system used in the weak regularity theorem. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Set Filter
open DeGiorgi
open scoped Topology ContDiff

namespace BryantVerification.EllipticSystem

variable {d : ℕ} {ι : Type*} [Fintype ι]
local notation "E" => EuclideanSpace ℝ (Fin d)

/-- The classical nondivergence operator. -/
def nondivergenceSystem (a : E → Matrix (Fin d) (Fin d) ℝ)
    (B : ι → ι → Fin d → E → ℝ) (C : ι → ι → E → ℝ) (v : ι → E → ℝ)
    (k : ι) (x : E) : ℝ :=
  (∑ i, ∑ j, a x i j * fderiv ℝ (fun y => fderiv ℝ (v k) y
    (EuclideanSpace.single j 1)) x (EuclideanSpace.single i 1)) + classicalSource B C v k x

/-- Subtract the derivative of the principal matrix from the diagonal first order term. -/
def divergenceFirst (a : E → Matrix (Fin d) (Fin d) ℝ)
    (B : ι → ι → Fin d → E → ℝ) (k l : ι) (j : Fin d) (x : E) : ℝ := by
  classical
  exact B k l j x - if k = l then
    ∑ i, fderiv ℝ (fun y => a y i j) x (EuclideanSpace.single i 1) else 0

omit [Fintype ι] in
theorem divergenceFirst_contDiffOn {U : Set E} (hU : IsOpen U)
    (a : E → Matrix (Fin d) (Fin d) ℝ) (ha : ∀ i j, ContDiffOn ℝ ∞ (fun x => a x i j) U)
    (B : ι → ι → Fin d → E → ℝ) (hB : ∀ k l j, ContDiffOn ℝ ∞ (B k l j) U) (k l : ι) (j : Fin d) :
    ContDiffOn ℝ ∞ (divergenceFirst a B k l j) U := by
  classical
  unfold divergenceFirst
  split_ifs
  · exact (hB k l j).sub (ContDiffOn.sum fun i _ =>
      ((ha i j).fderiv_of_isOpen hU (by rw [ENat.coe_top_add_one])).clm_apply contDiffOn_const)
  · exact (hB k l j).sub contDiffOn_const

theorem classicalSource_divergenceFirst
    (a : E → Matrix (Fin d) (Fin d) ℝ)
    (B : ι → ι → Fin d → E → ℝ) (C : ι → ι → E → ℝ) (v : ι → E → ℝ) (k : ι) (x : E) :
    classicalSource (divergenceFirst a B) C v k x = classicalSource B C v k x -
      ∑ j, (∑ i, fderiv ℝ (fun y => a y i j) x (EuclideanSpace.single i 1)) *
        fderiv ℝ (v k) x (EuclideanSpace.single j 1) := by
  classical
  simp only [classicalSource, divergenceFirst, sub_mul, Finset.sum_sub_distrib]
  have he : (∑ l, ∑ j, (if k = l then
      ∑ i, fderiv ℝ (fun y => a y i j) x (EuclideanSpace.single i 1) else 0) *
      fderiv ℝ (v l) x (EuclideanSpace.single j 1)) =
      ∑ j, (∑ i, fderiv ℝ (fun y => a y i j) x (EuclideanSpace.single i 1)) *
        fderiv ℝ (v k) x (EuclideanSpace.single j 1) := by
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro j _
    simp [ite_mul]
  rw [he]
  ring

/-- The product rule for the principal flux. -/
theorem classicalFlux_derivative {U : Set E} (hU : IsOpen U)
    (a : E → Matrix (Fin d) (Fin d) ℝ) (ha : ∀ i j, ContDiffOn ℝ ∞ (fun x => a x i j) U)
    (v : E → ℝ) (hv : ContDiffOn ℝ ∞ v U) {x : E} (hx : x ∈ U) (i : Fin d) :
    fderiv ℝ (fun y => classicalFlux a v y i) x (EuclideanSpace.single i 1) =
      ∑ j, (a x i j * fderiv ℝ (fun y => fderiv ℝ v y (EuclideanSpace.single j 1)) x
        (EuclideanSpace.single i 1) +
        fderiv ℝ (fun y => a y i j) x (EuclideanSpace.single i 1) *
          fderiv ℝ v x (EuclideanSpace.single j 1)) := by
  have hda : ∀ j, DifferentiableAt ℝ (fun y => a y i j) x := fun j =>
    ((ha i j).contDiffAt (hU.mem_nhds hx)).differentiableAt (by simp)
  have hdv : ∀ j, DifferentiableAt ℝ (fun y => fderiv ℝ v y (EuclideanSpace.single j 1)) x :=
    fun j => (((hv.fderiv_of_isOpen hU (by rw [ENat.coe_top_add_one])).clm_apply
      contDiffOn_const).contDiffAt (hU.mem_nhds hx)).differentiableAt (by simp)
  change fderiv ℝ (fun y => ∑ j, a y i j * fderiv ℝ v y (EuclideanSpace.single j 1)) x _ = _
  rw [fderiv_fun_sum (u := Finset.univ)
    (A := fun j y => a y i j * fderiv ℝ v y (EuclideanSpace.single j 1))
    (fun j _ => (hda j).mul (hdv j))]
  simp only [sum_apply]
  apply Finset.sum_congr rfl
  intro j _
  rw [fderiv_fun_mul (hda j) (hdv j)]
  simp only [add_apply, smul_apply, smul_eq_mul]
  ring

/-- **The two classical operators agree**, including the derivative-of-principal correction. -/
theorem classicalSystem_eq_nondivergenceSystem {U : Set E} (hU : IsOpen U)
    (a : E → Matrix (Fin d) (Fin d) ℝ) (ha : ∀ i j, ContDiffOn ℝ ∞ (fun x => a x i j) U)
    (B : ι → ι → Fin d → E → ℝ) (C : ι → ι → E → ℝ) (v : ι → E → ℝ)
    (hv : ∀ k, ContDiffOn ℝ ∞ (v k) U) (k : ι) {x : E} (hx : x ∈ U) :
    classicalSystem a (divergenceFirst a B) C v k x = nondivergenceSystem a B C v k x := by
  unfold classicalSystem nondivergenceSystem
  simp_rw [classicalFlux_derivative hU a ha (v k) (hv k) hx, Finset.sum_add_distrib]
  rw [classicalSource_divergenceFirst]
  have he : (∑ j, (∑ i, fderiv ℝ (fun y => a y i j) x (EuclideanSpace.single i 1)) *
      fderiv ℝ (v k) x (EuclideanSpace.single j 1)) =
      ∑ i, ∑ j, fderiv ℝ (fun y => a y i j) x (EuclideanSpace.single i 1) *
        fderiv ℝ (v k) x (EuclideanSpace.single j 1) := by
    simp_rw [Finset.sum_mul]
    rw [Finset.sum_comm]
  rw [he]
  ring

end BryantVerification.EllipticSystem
