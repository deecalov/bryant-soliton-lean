import BryantSymmetry.HalfLineCommonBounds

noncomputable section
set_option autoImplicit false
open Set Filter
open scoped Manifold ContDiff Topology BigOperators Matrix
universe u
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false

theorem inverse_entry_oscillation {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (A B : Matrix Idx Idx ℝ) (hA : A.PosDef) (hB : B.PosDef)
    {L ε : ℝ} (hL : 0 ≤ L) (hε : 0 ≤ ε)
    (hAi : ∀ i j, |A⁻¹ i j| ≤ L) (hBi : ∀ i j, |B⁻¹ i j| ≤ L)
    (hosc : ∀ i j, |A i j-B i j| ≤ ε) (i j : Idx) :
    |A⁻¹ i j-B⁻¹ i j| ≤ (Fintype.card Idx : ℝ)^2*L^2*ε := by
  have hAu : IsUnit A.det := isUnit_iff_ne_zero.mpr (ne_of_gt hA.det_pos)
  have hBu : IsUnit B.det := isUnit_iff_ne_zero.mpr (ne_of_gt hB.det_pos)
  have he : A⁻¹-B⁻¹ = A⁻¹*(B-A)*B⁻¹ := by
    rw [Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_assoc, Matrix.mul_nonsing_inv B hBu,
      Matrix.mul_one, Matrix.nonsing_inv_mul A hAu, Matrix.one_mul]
  have ht (k l : Idx) : |(A⁻¹ i l*(B l k-A l k))*B⁻¹ k j| ≤ L*ε*L := by
    rw [abs_mul, abs_mul]
    apply mul_le_mul _ (hBi k j) (abs_nonneg _) (mul_nonneg hL hε)
    apply mul_le_mul (hAi i l) _ (abs_nonneg _) hL
    simpa only [abs_sub_comm] using hosc l k
  change |(A⁻¹-B⁻¹) i j| ≤ _
  rw [he]
  simp only [Matrix.mul_apply, Matrix.sub_apply, Finset.sum_mul]
  calc
    _ ≤ ∑ k, |∑ l, (A⁻¹ i l*(B l k-A l k))*B⁻¹ k j| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ k, ∑ l, |(A⁻¹ i l*(B l k-A l k))*B⁻¹ k j| :=
      Finset.sum_le_sum (fun k _ => Finset.abs_sum_le_sum_abs _ _)
    _ ≤ ∑ _k : Idx, ∑ _l : Idx, L*ε*L :=
      Finset.sum_le_sum (fun k _ => Finset.sum_le_sum (fun l _ => ht k l))
    _ = _ := by simp; ring
end BryantVerification.ParabolicLp

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.ParabolicLp
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false

/-- The common spatial bounds and the derived metric time bound also control
the actual inverse metric. This is a finite difference argument. -/
def CommonPrincipalTimeBounds {P : PointedRiemannianManifold.{u,0,0} I3}
    (G : ℕ → ℝ → SmoothRiemannianMetric I3 P.M) (α : P.M) (K : Set ThreeSpace) (a b : ℝ) : Prop :=
  ∃ C : ℝ, 0 < C ∧ ∀ᶠ n in atTop,
    ∀ i j : Fin (Module.finrank ℝ ThreeSpace), ∀ s ∈ Icc a b, ∀ t ∈ Icc a b, ∀ y ∈ K,
      |chartInvGramOnE (G n t) α i j y - chartInvGramOnE (G n s) α i j y| ≤ C*|t-s|

theorem common_bounds_principal_time {P : PointedRiemannianManifold.{u,0,0} I3}
    (G : ℕ → ℝ → SmoothRiemannianMetric I3 P.M) (α : P.M) {K : Set ThreeSpace}
    (hKt : K ⊆ (extChartAt I3 α).target) {a b : ℝ} (h : CommonChartBounds G α K a b) :
    CommonPrincipalTimeBounds G α K a b := by
  obtain ⟨C,hC,hB⟩ := h
  refine ⟨9 * C ^ 3, by positivity, hB.mono ?_⟩
  intro n hn i j s hs t ht y hy
  have hbase : (extChartAt I3 α).symm y ∈
      (trivializationAt ThreeSpace (TangentSpace I3) α).baseSet := by
    have hx := (extChartAt I3 α).map_target (hKt hy)
    rw [extChartAt_source_eq_chartAt_source (I := I3)] at hx
    rwa [trivializationAt_baseSet_eq_chartAt_source]
  have hh := inverse_entry_oscillation
    (chartGramMatrix (G n t) α ((extChartAt I3 α).symm y))
    (chartGramMatrix (G n s) α ((extChartAt I3 α).symm y))
    (chartGramMatrix_posDef _ α hbase) (chartGramMatrix_posDef _ α hbase)
    hC.le (mul_nonneg hC.le (abs_nonneg (t-s)))
    (fun i j => hn.2.1 i j t ht y hy) (fun i j => hn.2.1 i j s hs y hy)
    (fun i j => hn.2.2.2.2 i j s hs t ht y hy) i j
  have hc : (Fintype.card (Fin (Module.finrank ℝ ThreeSpace)) : ℝ)^2 = 9 := by
    norm_num [ThreeSpace]
  rw [hc] at hh
  simpa only [chartInvGramOnE, chartInvGramMatrix,
    show 9 * C ^ 2 * (C * |t-s|) = 9 * C ^ 3 * |t-s| by ring] using hh

end BryantVerification.Symmetry
