import BryantVerification.RadialNormalMetricRepresentation
import BryantVerification.CoordinateGeodesicRicciPullback
import BryantVerification.RadialTensorPullbackEvaluation

/-! # Rotational invariance of Ricci follows from the actual metric invariance -/

namespace BryantVerification.GlobalRadialChart

open Set Filter CartesianChart Matrix
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)]

noncomputable def cartesianRicciTensor (G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (x : Fin N → ℝ) : Matrix (Fin N) (Fin N) ℝ :=
  fun i j => ricci G (fun y => (G y)⁻¹) x i j

omit [Nonempty (Fin N)] in
theorem matrixAction_coordinateJacobian (Q : Matrix (Fin N) (Fin N) ℝ) (x : Fin N → ℝ) :
    coordinateJacobian (matrixAction Q) x = Q := by
  ext i j
  change fderiv ℝ (matrixAction Q) x (Pi.single j 1) i = Q i j
  rw [(matrixAction Q).hasFDerivAt.fderiv]
  simp [matrixAction_apply, orthoMap, Pi.single_apply]

omit [Nonempty (Fin N)] in
theorem orthogonal_matrix_isUnit {Q : Matrix (Fin N) (Fin N) ℝ}
    (hQ : ∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) : IsUnit Q := by
  apply Matrix.mulVec_injective_iff_isUnit.mp
  intro v w hvw
  change orthoMap Q v = orthoMap Q w at hvw
  ext i
  calc
    v i = ∑ c, Q c i * orthoMap Q v c := by simpa only [mul_comm] using (ortho_contract hQ v i).symm
    _ = ∑ c, Q c i * orthoMap Q w c := congrArg (fun y => ∑ c, Q c i * y c) hvw
    _ = w i := by simpa only [mul_comm] using ortho_contract hQ w i

theorem cartesianRicciTensor_invariant
    {G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hG : ∀ i j, ContDiff ℝ ∞ (fun x => G x i j)) (hpos : ∀ x, Matrix.PosDef (G x))
    (hrot : IsOrthogonallyInvariantTensor G) : IsOrthogonallyInvariantTensor (cartesianRicciTensor G) := by
  have hsym (y : Fin N → ℝ) (i j : Fin N) : G y i j = G y j i := by
    simpa only [star_trivial] using (hpos y).1.apply j i
  have hgisym (y : Fin N → ℝ) (i j : Fin N) : (G y)⁻¹ i j = (G y)⁻¹ j i := by
    simpa only [star_trivial] using (hpos y).inv.1.apply j i
  have hgi (y : Fin N → ℝ) (i j : Fin N) : ContDiffAt ℝ ∞ (fun u => (G u)⁻¹ i j) y :=
    matrix_inverse_contDiffAt (fun a b => (hG a b).contDiffAt)
      ((Matrix.isUnit_iff_isUnit_det _).mp (hpos y).isUnit).ne_zero i j
  have hinv (y : Fin N → ℝ) (i j : Fin N) :
      ∑ k, (G y)⁻¹ i k * G y j k = if i = j then 1 else 0 := by
    have h := congrArg (fun B : Matrix (Fin N) (Fin N) ℝ => B i j)
      (Matrix.nonsing_inv_mul (G y) ((Matrix.isUnit_iff_isUnit_det _).mp (hpos y).isUnit))
    simpa only [Matrix.mul_apply, Matrix.one_apply, hsym] using h
  intro Q hQ x v w
  let ψ := matrixAction Q
  let J := coordinateJacobian ψ
  have hψ : ContDiff ℝ ∞ ψ := ψ.contDiff
  have hmetric : G =ᶠ[𝓝 x] pullbackMetric G ψ J := by
    apply Filter.Eventually.of_forall
    intro y
    ext i j
    have h := hrot Q hQ y (Pi.single i 1) (Pi.single j 1)
    simpa [tensorEvaluation, pullbackMetric, J, ψ, matrixAction_coordinateJacobian,
      matrixAction_apply, orthoMap, Pi.single_apply, mul_ite, ite_mul] using h.symm
  have hR (i j : Fin N) := ricci_of_smooth_metric_pullback
    (Filter.Eventually.of_forall fun _ => hψ.contDiffAt)
    (by rw [matrixAction_coordinateJacobian]; exact orthogonal_matrix_isUnit hQ)
    (Filter.Eventually.of_forall fun _ a b => (hG a b).contDiffAt)
    (hgi (ψ x)) hsym (Filter.Eventually.of_forall fun y => hgisym (ψ y))
    (Filter.Eventually.of_forall fun y => hinv (ψ y)) hmetric i j
  have hmat : cartesianRicciTensor G x = pullbackMetric (cartesianRicciTensor G) ψ J x := by
    ext i j
    change ricci G (fun y => (G y)⁻¹) x i j = _
    rw [hR i j]
    unfold pullbackMetric
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => by
      dsimp only [cartesianRicciTensor]
      ring
  have h := tensorEvaluation_pullbackMetric (cartesianRicciTensor G) J ψ x v w
  rw [← hmat] at h
  simpa only [J, ψ, matrixAction_coordinateJacobian, matrixAction_apply] using! h.symm

end BryantVerification.GlobalRadialChart
