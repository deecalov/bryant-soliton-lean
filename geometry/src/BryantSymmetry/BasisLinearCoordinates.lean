import BryantSymmetry.BasisRicciBounds

noncomputable section
set_option autoImplicit false
open scoped BigOperators
namespace BryantVerification.VectorTransport
open DifferentialGeometry.Tensor.Coordinates BryantVerification.UpstreamAdapter
set_option maxHeartbeats 400000
set_option backward.isDefEq.respectTransparency false
local notation "E" => Model 3
local notation "Idx" => Fin (Module.finrank ℝ E)

def basisLinearTerm (i j : Idx) : E →L[ℝ] E :=
  ((chartModelBasis E).coord i).toContinuousLinearMap.smulRight (chartModelBasis E j)

def basisLinear (A : Idx → Idx → ℝ) : E →L[ℝ] E :=
  ∑ i, ∑ j, A i j • basisLinearTerm i j

theorem basisLinear_coefficients (A : Idx → Idx → ℝ) (i j : Idx) :
    (chartModelBasis E).repr (basisLinear A (chartModelBasis E i)) j = A i j := by
  simp only [basisLinear,basisLinearTerm,sum_apply,smul_apply,
    ContinuousLinearMap.smulRight_apply,
    map_sum,map_smul,Finsupp.coe_finsetSum,Finsupp.coe_smul,Finset.sum_apply,Pi.smul_apply,
    Module.Basis.repr_self,Finsupp.single_apply,smul_eq_mul]
  simp only [mul_ite,mul_one,mul_zero,Finset.sum_ite_eq',Finset.mem_univ,if_true]
  change (∑ x : Idx, A x j * (chartModelBasis E).repr (chartModelBasis E i) x) = A i j
  simp only [Module.Basis.repr_self,Finsupp.single_apply,mul_ite,mul_one,mul_zero,
    Finset.sum_ite_eq,Finset.mem_univ,if_true]

theorem basisLinear_reconstruct (L : E →L[ℝ] E) :
    basisLinear (fun i j => (chartModelBasis E).repr (L (chartModelBasis E i)) j) = L := by
  have hb (i : Idx) : basisLinear (fun i j => (chartModelBasis E).repr (L (chartModelBasis E i)) j)
      (chartModelBasis E i) = L (chartModelBasis E i) := by
    apply (chartModelBasis E).repr.injective
    ext j
    exact basisLinear_coefficients _ i j
  ext v
  rw [← (chartModelBasis E).sum_repr v]
  simp only [map_sum,map_smul,hb]

def basisLinearMap : (Idx → Idx → ℝ) →L[ℝ] E →L[ℝ] E :=
  LinearMap.toContinuousLinearMap {
    toFun := basisLinear
    map_add' := by
      intro A B
      ext v
      simp only [basisLinear,sum_apply,smul_apply,Pi.add_apply,add_apply,
        add_smul,Finset.sum_add_distrib]
    map_smul' := by
      intro c A
      change (∑ i,∑ j,(c*A i j) • basisLinearTerm i j) = _
      simp only [basisLinear,Finset.smul_sum,smul_smul,RingHom.id_apply] }

end BryantVerification.VectorTransport
