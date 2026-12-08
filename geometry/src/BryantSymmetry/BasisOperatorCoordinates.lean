import BryantSymmetry.CanonicalGeometricPDE
import DifferentialGeometry.Geometry.Connection.ChartBridge.Curvature.BasisIdentityOffCenter
import DifferentialGeometry.Geometry.Curvature.CurvatureOperator.Ricci.Chart

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
local notation "E" => Model 3
local notation "Idx" => Fin (Module.finrank ℝ E)

def basisBilinearTerm (i j k : Idx) : E →L[ℝ] E →L[ℝ] E :=
  ((chartModelBasis E).coord i).toContinuousLinearMap.smulRight
    (((chartModelBasis E).coord j).toContinuousLinearMap.smulRight (chartModelBasis E k))

def basisBilinear (A : Idx → Idx → Idx → ℝ) : E →L[ℝ] E →L[ℝ] E :=
  ∑ i, ∑ j, ∑ k, A i j k • basisBilinearTerm i j k

theorem basisBilinearTerm_apply (i j k : Idx) (v w : E) :
    basisBilinearTerm i j k v w =
      ((chartModelBasis E).repr v i * (chartModelBasis E).repr w j) • chartModelBasis E k := by
  change (chartModelBasis E).repr v i • ((chartModelBasis E).repr w j • chartModelBasis E k) = _
  rw [smul_smul]

theorem basisBilinear_coefficients (A : Idx → Idx → Idx → ℝ) (i j k : Idx) :
    (chartModelBasis E).repr (basisBilinear A (chartModelBasis E i) (chartModelBasis E j)) k = A i j k := by
  simp only [basisBilinear,sum_apply,smul_apply,basisBilinearTerm_apply,
    map_sum,map_smul,Finsupp.coe_finsetSum,Finsupp.coe_smul,Finset.sum_apply,Pi.smul_apply,
    Module.Basis.repr_self,Finsupp.single_apply,smul_eq_mul]
  simp only [mul_ite,mul_one,mul_zero,Finset.sum_ite_eq',Finset.sum_ite_eq,Finset.mem_univ,if_true]

theorem basisBilinear_reconstruct (L : E →L[ℝ] E →L[ℝ] E) :
    basisBilinear (fun i j k => (chartModelBasis E).repr (L (chartModelBasis E i) (chartModelBasis E j)) k) = L := by
  have hb (i j : Idx) :
      basisBilinear (fun i j k => (chartModelBasis E).repr (L (chartModelBasis E i) (chartModelBasis E j)) k)
        (chartModelBasis E i) (chartModelBasis E j) = L (chartModelBasis E i) (chartModelBasis E j) := by
    apply (chartModelBasis E).repr.injective
    ext k
    exact basisBilinear_coefficients _ i j k
  ext v w
  rw [← (chartModelBasis E).sum_repr v,← (chartModelBasis E).sum_repr w]
  simp only [map_sum,map_smul,sum_apply,smul_apply]
  simp_rw [hb]

def basisBilinearMap : (Idx → Idx → Idx → ℝ) →L[ℝ] E →L[ℝ] E →L[ℝ] E :=
  LinearMap.toContinuousLinearMap {
    toFun := basisBilinear
    map_add' := by
      intro A B
      ext v w
      simp only [basisBilinear,sum_apply,smul_apply,Pi.add_apply,add_apply,
        add_smul,Finset.sum_add_distrib]
    map_smul' := by
      intro c A
      change (∑ i,∑ j,∑ k,(c*A i j k) • basisBilinearTerm i j k) = _
      simp only [basisBilinear,Finset.smul_sum,smul_smul,RingHom.id_apply] }

variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M] [T2Space M]
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)

theorem localConnectionForm_native_coefficients (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : E} (hy : y ∈ (extChartAt (model 3) α).target) (i j k : Idx) :
    (chartModelBasis E).repr (localConnectionForm g α y (chartModelBasis E i) (chartModelBasis E j)) k =
      chartChristoffel g α i j k y := by
  let x := (extChartAt (model 3) α).symm y
  have hx : x ∈ chartLeviCivitaGoodSet (I := model 3) α :=
    (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source α x).mpr ((extChartAt (model 3) α).map_target hy)
  have hh := localCoordinateFrame_covariant g α hx (chartModelBasis E i) (chartModelBasis E j)
  have he : extChartAt (model 3) α x = y := (extChartAt (model 3) α).right_inv hy
  have hc := LeviCivita_chartBasisVec_alpha_basis_apply g α i j hx
  change LeviCivita g (localCoordinateFrame α (chartModelBasis E j)) x
    (localCoordinateFrame α (chartModelBasis E i) x) = _ at hc
  dsimp only [localCoordinateFrame] at hc hh
  rw [hc,map_sum] at hh
  simp_rw [map_smul] at hh
  have hb (l : Idx) : trivToE (model 3) α x (chartBasisVecFiber α l x) = chartModelBasis E l :=
    trivToE_trivFromE (model 3) α (chartLeviCivitaGoodSet_mem_baseSet hx) _
  simp_rw [hb] at hh
  rw [he] at hh
  rw [← hh]
  simp only [map_sum,map_smul,Finsupp.coe_finsetSum,Finsupp.coe_smul,Finset.sum_apply,Pi.smul_apply,
    Module.Basis.repr_self,Finsupp.single_apply,smul_eq_mul,
    mul_ite,mul_one,mul_zero,Finset.sum_ite_eq',Finset.mem_univ,if_true]

theorem localConnectionForm_eq_basisBilinear (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : E} (hy : y ∈ (extChartAt (model 3) α).target) :
    localConnectionForm g α y = basisBilinear (fun i j k => chartChristoffel g α i j k y) := by
  rw [← basisBilinear_reconstruct (localConnectionForm g α y)]
  congr 1
  funext i j k
  exact localConnectionForm_native_coefficients g α hy i j k

end BryantVerification.VectorTransport
