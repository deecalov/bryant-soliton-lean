import BryantSymmetry.HeatCoefficientFreezing

noncomputable section
open MeasureTheory LineDeriv
open scoped ENNReal LineDeriv MatrixOrder
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

def heatProduct (η f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    SchwartzMap (WithLp 2 (ℝ × V)) ℂ :=
  SchwartzMap.pairing (ContinuousLinearMap.mul ℂ ℂ) η f

@[simp] theorem heatProduct_apply (η f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ)
    (z : WithLp 2 (ℝ × V)) : heatProduct η f z = η z * f z := rfl

theorem heatProduct_deriv (m : WithLp 2 (ℝ × V))
    (η f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    ∂_{m} (heatProduct η f) = heatProduct (∂_{m} η) f + heatProduct η (∂_{m} f) := by
  ext z
  simp only [SchwartzMap.lineDerivOp_apply_eq_fderiv, add_apply, heatProduct_apply]
  have he : (heatProduct η f : WithLp 2 (ℝ × V) → ℂ) = η * f := rfl
  rw [he, fderiv_mul ((η.smooth 1).differentiable (by norm_num) z)
    ((f.smooth 1).differentiable (by norm_num) z)]
  simp only [add_apply, smul_apply, smul_eq_mul]
  ring

theorem spaceSecond_heatProduct (v w : V) (η f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    spaceSecondSchwartz v w (heatProduct η f) =
      heatProduct η (spaceSecondSchwartz v w f) +
      heatProduct (∂_{heatSpaceDirection v} η) (∂_{heatSpaceDirection w} f) +
      heatProduct (∂_{heatSpaceDirection w} η) (∂_{heatSpaceDirection v} f) +
      heatProduct (spaceSecondSchwartz v w η) f := by
  simp only [spaceSecondSchwartz, heatProduct_deriv, lineDerivOp_add]
  abel

local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def heatCutoffError (b : OrthonormalBasis (Fin 3) ℝ E3) (a : ST3 → M3)
    (η f : SchwartzMap ST3 ℂ) (z : ST3) : ℂ :=
  heatTimeSchwartz η z * f z - ∑ i, ∑ j, (a z i j : ℂ) *
    (spaceSecondSchwartz (b i) (b j) η z * f z +
      (∂_{heatSpaceDirection (b i)} η) z * (∂_{heatSpaceDirection (b j)} f) z +
      (∂_{heatSpaceDirection (b j)} η) z * (∂_{heatSpaceDirection (b i)} f) z)

/-- The full commutator with a spatially and temporally dependent cutoff.
No derivative of a nondivergence principal coefficient is introduced. -/
theorem heatVariable_cutoff_identity (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (η f : SchwartzMap ST3 ℂ) :
    heatVariableOperator b a (heatProduct η f) =
      (fun z => η z * heatVariableOperator b a f z) + heatCutoffError b a η f := by
  funext z
  simp only [heatVariableOperator, heatCutoffError, heatTimeSchwartz, heatProduct_deriv,
    spaceSecond_heatProduct, heatProduct_apply, add_apply, Pi.add_apply]
  simp only [mul_add, mul_sub, Finset.sum_add_distrib, Finset.mul_sum]
  simp only [mul_left_comm, mul_comm]
  ring

theorem heatProduct_tsupport_left (η f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    tsupport (heatProduct η f) ⊆ tsupport η := by
  apply closure_mono
  intro z hz
  exact left_ne_zero_of_mul (Function.mem_support.mp hz)

/-- The estimate for a genuine cutoff PDE after absorbing the coefficient
error. The commutator is the explicit expression above. -/
theorem heat_cutoff_second_Lsix (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (A : M3) (hA : A.PosDef) (η f : SchwartzMap ST3 ℂ)
    {ε : ℝ} (hε : 0 ≤ ε)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hosc : ∀ z ∈ tsupport η, ∀ i j, |a z i j - A i j| ≤ ε)
    (hsmall : heatMatrixConstant b A hA * ε ≤ 1 / 2) :
    heatSecondSixNorm b (heatProduct η f) ≤ 2 * heatMatrixConstant b A hA *
      lpNorm ((fun z => η z * heatVariableOperator b a f z) + heatCutoffError b a η f) 6 volume := by
  have h := (heatVariable_second_Lsix_absorb b a A hA (heatProduct η f) hε ha
    (fun z hz => hosc z (heatProduct_tsupport_left η f hz)) hsmall).2
  rwa [heatVariable_cutoff_identity] at h

end BryantVerification.ParabolicLp
