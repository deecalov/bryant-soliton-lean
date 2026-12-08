import BryantSymmetry.BasisMetricMatrix

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators Matrix
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "E" => Model 3
local notation "Idx" => Fin (Module.finrank ℝ E)

def basisMatrixBound : ℝ := 1+(∑ k : Fin 3,∑ i : Idx, |basisColumns k i|)+
  ∑ i : Idx,∑ k : Fin 3, |basisCoordinates i k|

theorem basisMatrixBound_pos : 0 < basisMatrixBound := by
  have hB : 0 ≤ ∑ k : Fin 3,∑ i : Idx, |basisColumns k i| :=
    Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _
  have hT : 0 ≤ ∑ i : Idx,∑ k : Fin 3, |basisCoordinates i k| :=
    Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _
  unfold basisMatrixBound; linarith

theorem basisMatrix_entries :
    (∀ k i, |basisColumns k i| ≤ basisMatrixBound) ∧
    (∀ i k, |basisCoordinates i k| ≤ basisMatrixBound) := by
  have hB (k : Fin 3) (i : Idx) : |basisColumns k i| ≤ ∑ k : Fin 3,∑ i : Idx, |basisColumns k i| := by
    calc
      _ ≤ ∑ j : Idx, |basisColumns k j| := Finset.single_le_sum (fun _ _ => abs_nonneg _) (Finset.mem_univ i)
      _ ≤ _ := Finset.single_le_sum (f := fun k : Fin 3 => ∑ i : Idx, |basisColumns k i|)
        (fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _) (Finset.mem_univ k)
  have hT (i : Idx) (k : Fin 3) : |basisCoordinates i k| ≤ ∑ i : Idx,∑ k : Fin 3, |basisCoordinates i k| := by
    calc
      _ ≤ ∑ l : Fin 3, |basisCoordinates i l| := Finset.single_le_sum (fun _ _ => abs_nonneg _) (Finset.mem_univ k)
      _ ≤ _ := Finset.single_le_sum (f := fun i : Idx => ∑ k : Fin 3, |basisCoordinates i k|)
        (fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _) (Finset.mem_univ i)
  have hB0 : 0 ≤ ∑ k : Fin 3,∑ i : Idx, |basisColumns k i| :=
    Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _
  have hT0 : 0 ≤ ∑ i : Idx,∑ k : Fin 3, |basisCoordinates i k| :=
    Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _
  constructor
  · intro k i; have hh := hB k i; unfold basisMatrixBound; linarith
  · intro i k; have hh := hT i k; unfold basisMatrixBound; linarith

theorem rectangular_matrix_product_entry_bound {m n : Type*} [Fintype m] [Fintype n]
    (B : Matrix m n ℝ) (A : Matrix n n ℝ) (C : Matrix n m ℝ) {Q K : ℝ}
    (hQ : 0 ≤ Q) (hK : 0 ≤ K) (hb : ∀ i j, |B i j| ≤ Q)
    (ha : ∀ i j, |A i j| ≤ K) (hc : ∀ i j, |C i j| ≤ Q) (i j : m) :
    |(B*A*C) i j| ≤ (Fintype.card n : ℝ)^2*Q^2*K := by
  simp only [Matrix.mul_apply,Finset.sum_mul]
  calc
    _ ≤ ∑ k : n,∑ l : n, |B i l*A l k*C k j| :=
      (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun _ _ => Finset.abs_sum_le_sum_abs _ _)
    _ ≤ ∑ _k : n,∑ _l : n, Q*K*Q := by
      apply Finset.sum_le_sum; intro k _
      apply Finset.sum_le_sum; intro l _
      simp only [abs_mul]
      exact mul_le_mul (mul_le_mul (hb i l) (ha l k) (abs_nonneg _) hQ) (hc k j)
        (abs_nonneg _) (mul_nonneg hQ hK)
    _ = _ := by simp; ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M]

/-- The fixed basis conversion has one constant, independent of the metric,
the time and the member of the sequence. -/
theorem localMetricMatrix_entry_bound_native (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (y : E) {K : ℝ} (hK : 0 ≤ K)
    (h : ∀ i j : Idx, |chartGramOnE g α i j y| ≤ K) (k l : Fin 3) :
    |localMetricMatrix g α y k l| ≤ (Fintype.card Idx : ℝ)^2*basisMatrixBound^2*K := by
  rw [localMetricMatrix_native]
  exact rectangular_matrix_product_entry_bound _ _ _ basisMatrixBound_pos.le hK
    (fun k i => basisMatrix_entries.2 i k) h basisMatrix_entries.2 k l

theorem localMetricMatrix_inverse_entry_bound_native (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : E} (hy : y ∈ (extChartAt (model 3) α).target) {K : ℝ} (hK : 0 ≤ K)
    (h : ∀ i j : Idx, |chartInvGramOnE g α i j y| ≤ K) (k l : Fin 3) :
    |(localMetricMatrix g α y)⁻¹ k l| ≤ (Fintype.card Idx : ℝ)^2*basisMatrixBound^2*K := by
  rw [localMetricMatrix_inverse_native g α hy]
  exact rectangular_matrix_product_entry_bound _ _ _ basisMatrixBound_pos.le hK
    basisMatrix_entries.1 h (fun i k => basisMatrix_entries.1 k i) k l

end BryantVerification.VectorTransport
