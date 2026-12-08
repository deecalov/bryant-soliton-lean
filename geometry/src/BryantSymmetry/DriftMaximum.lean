import BryantSymmetry.VectorKato
import DifferentialGeometry.Geometry.Operator.HessianExtrema

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)

theorem weighted_laplacian_nonpos_at_localMax (u : C^∞⟮model 3, M; ℝ⟯)
    {x : M} (hm : IsLocalMax (u : M → ℝ) x) : weightedLaplacian g f u x ≤ 0 := by
  classical
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  have hg : gradFun g u x = 0 :=
    gradientFun_eq_zero_of_isLocalMax g hm (u.contMDiff.mdifferentiable (by simp) x)
  rw [weightedLaplacian_apply, hg]
  simp only [map_zero, sub_zero]
  have hu : (⟨(u : M → ℝ), u.contMDiff⟩ : C^∞⟮model 3, M; ℝ⟯) = u := by ext y; rfl
  rw [← hu, ← sum_abstractHessian_smoothOrthoFrame_eq_laplacian g u.contMDiff x]
  exact Finset.sum_nonpos (fun i _ =>
    hm.abstractHessian_nonpos g ((u.contMDiff x).of_le (by decide))
      BoundarylessManifold.isInteriorPoint _)

theorem weighted_strict_maximum (u : C^∞⟮model 3, M; ℝ⟯) {K : Set M}
    (hK : IsCompact K) {B : ℝ}
    (hLu : ∀ x ∈ interior K, 0 < weightedLaplacian g f u x)
    (hb : ∀ x ∈ frontier K, u x ≤ B) : ∀ x ∈ K, u x ≤ B := by
  intro x hx
  obtain ⟨y, hy, hmax⟩ :=
    u.contMDiff.continuous.continuousOn.upperSemicontinuousOn.exists_isMaxOn ⟨x, hx⟩ hK
  have hny : y ∉ interior K := by
    intro hyi
    have hm : IsLocalMax (u : M → ℝ) y :=
      hmax.isLocalMax (mem_of_superset (isOpen_interior.mem_nhds hyi) interior_subset)
    exact (not_lt_of_ge (weighted_laplacian_nonpos_at_localMax g f u hm)) (hLu y hyi)
  have hyf : y ∈ frontier K := ⟨subset_closure hy, hny⟩
  exact (hmax hx).trans (hb y hyf)

/-- A positive drift exhaustion supplies a weak maximum principle on every compact set. -/
theorem weighted_weak_maximum (u w : C^∞⟮model 3, M; ℝ⟯) {K : Set M}
    (hK : IsCompact K) {B W : ℝ} (hW : 0 ≤ W)
    (hw : ∀ x ∈ K, 0 ≤ w x ∧ w x ≤ W)
    (hLu : ∀ x ∈ interior K, 0 ≤ weightedLaplacian g f u x)
    (hLw : ∀ x ∈ interior K, 0 < weightedLaplacian g f w x)
    (hb : ∀ x ∈ frontier K, u x ≤ B) : ∀ x ∈ K, u x ≤ B := by
  intro x hx
  apply le_of_forall_pos_le_add
  intro ε hε
  let δ := ε / (W + 1)
  have hden : 0 < W + 1 := by linarith
  have hδ : 0 < δ := div_pos hε hden
  have hcmp := weighted_strict_maximum g f (u + δ • w) hK
    (B := B + δ * W) (fun y hy => ?_) (fun y hy => ?_) x hx
  · have hlow : u x ≤ (u + δ • w) x := by
      change u x ≤ u x + δ * w x
      exact le_add_of_nonneg_right (mul_nonneg hδ.le (hw x hx).1)
    have herr : δ * W ≤ ε := by
      dsimp [δ]
      rw [div_mul_eq_mul_div]
      apply (div_le_iff₀ hden).mpr
      nlinarith
    linarith
  · rw [weightedLaplacian_add, weightedLaplacian_const_smul]
    exact add_pos_of_nonneg_of_pos (hLu y hy) (mul_pos hδ (hLw y hy))
  · have hyK : y ∈ K := by simpa only [hK.isClosed.closure_eq] using hy.1
    change u y + δ * w y ≤ B + δ * W
    exact add_le_add (hb y hy) (mul_le_mul_of_nonneg_left (hw y hyK).2 hδ.le)

end BryantVerification.Killing
