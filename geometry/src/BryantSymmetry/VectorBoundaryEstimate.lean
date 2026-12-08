import BryantSymmetry.DriftMaximum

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

omit [T2Space M] in
theorem regularizedVectorNorm_apply (U : SmoothVectorField M) (δ : ℝ) (hδ : 0 < δ) (x : M) :
    regularizedVectorNorm g U δ hδ x = Real.sqrt (g.inner x (U x) (U x) + δ) := by
  rw [Real.sqrt_eq_rpow]
  rfl

/-- Boundary comparison for the actual vector drift; no solution-existence premise is hidden here. -/
theorem vector_boundary_estimate (U : SmoothVectorField M)
    (w η : C^∞⟮model 3, M; ℝ⟯) {K : Set M} (hK : IsCompact K)
    {B W : ℝ} (hW : 0 ≤ W) (hη : ∀ x ∈ K, 0 ≤ η x ∧ η x ≤ W)
    (hLη : ∀ x ∈ interior K, 0 < weightedLaplacian g f η x)
    (hQ : ∀ x ∈ interior K,
      Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
        weightedLaplacian g f w x)
    (hb : ∀ x ∈ frontier K, Real.sqrt (g.inner x (U x) (U x)) + w x ≤ B) :
    ∀ x ∈ K, Real.sqrt (g.inner x (U x) (U x)) + w x ≤ B := by
  intro x hx
  apply le_of_forall_pos_le_add
  intro ε hε
  let δ := ε ^ 2
  have hδ : 0 < δ := sq_pos_of_pos hε
  have hcmp := weighted_weak_maximum g f (regularizedVectorNorm g U δ hδ + w) η
    hK hW hη (fun y hy => ?_) hLη (B := B + ε) (fun y hy => ?_) x hx
  · have hl : Real.sqrt (g.inner x (U x) (U x)) ≤ regularizedVectorNorm g U δ hδ x := by
      rw [regularizedVectorNorm_apply]
      exact Real.sqrt_le_sqrt (le_add_of_nonneg_right hδ.le)
    change regularizedVectorNorm g U δ hδ x + w x ≤ B + ε at hcmp
    linarith
  · rw [weightedLaplacian_add]
    have hk := regularized_vector_kato_source g f U δ hδ y
    linarith [hQ y hy]
  · have hs : Real.sqrt (g.inner y (U y) (U y) + δ) ≤
        Real.sqrt (g.inner y (U y) (U y)) + Real.sqrt δ := by
      apply Real.sqrt_le_iff.mpr
      refine ⟨add_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _), ?_⟩
      nlinarith [Real.sq_sqrt (metric_inner_self_nonneg g y (U y)),
        Real.sq_sqrt hδ.le, mul_nonneg (Real.sqrt_nonneg (g.inner y (U y) (U y)))
          (Real.sqrt_nonneg δ)]
    have hδε : Real.sqrt δ = ε := Real.sqrt_sq hε.le
    rw [hδε] at hs
    change regularizedVectorNorm g U δ hδ y + w y ≤ B + ε
    rw [regularizedVectorNorm_apply]
    linarith [hb y hy]

theorem vector_zero_boundary_unique (U : SmoothVectorField M)
    (η : C^∞⟮model 3, M; ℝ⟯) {K : Set M} (hK : IsCompact K)
    {W : ℝ} (hW : 0 ≤ W) (hη : ∀ x ∈ K, 0 ≤ η x ∧ η x ≤ W)
    (hLη : ∀ x ∈ interior K, 0 < weightedLaplacian g f η x)
    (hPU : ∀ x ∈ interior K, vectorDrift g f U x = 0)
    (hb : ∀ x ∈ frontier K, U x = 0) : ∀ x ∈ K, U x = 0 := by
  have hh := vector_boundary_estimate g f U (ContMDiffMap.const 0) η hK hW hη hLη
    (B := 0) (fun y hy => by rw [weightedLaplacian_const, hPU y hy]; simp)
    (fun y hy => by rw [hb y hy]; change Real.sqrt (g.inner y 0 0) + 0 ≤ 0; simp)
  intro x hx
  have hn : Real.sqrt (g.inner x (U x) (U x)) ≤ 0 := by
    have hhx := hh x hx
    change Real.sqrt (g.inner x (U x) (U x)) + 0 ≤ 0 at hhx
    simpa only [add_zero] using hhx
  have hn0 : g.inner x (U x) (U x) = 0 :=
    (Real.sqrt_eq_zero (metric_inner_self_nonneg g x (U x))).mp
      (le_antisymm hn (Real.sqrt_nonneg _))
  by_contra hne
  exact (ne_of_gt (g.pos x (U x) hne)) hn0

theorem vector_dirichlet_unique (U V : SmoothVectorField M)
    (η : C^∞⟮model 3, M; ℝ⟯) {K : Set M} (hK : IsCompact K)
    {W : ℝ} (hW : 0 ≤ W) (hη : ∀ x ∈ K, 0 ≤ η x ∧ η x ≤ W)
    (hLη : ∀ x ∈ interior K, 0 < weightedLaplacian g f η x)
    (hP : ∀ x ∈ interior K, vectorDrift g f U x = vectorDrift g f V x)
    (hb : ∀ x ∈ frontier K, U x = V x) : ∀ x ∈ K, U x = V x := by
  have hPUV : ∀ x ∈ interior K, vectorDrift g f (U - V) x = 0 := by
    intro x hx
    have hh := congrFun ((vectorDriftLinearMap g f).map_sub U V) x
    change vectorDrift g f (U - V) x = vectorDrift g f U x - vectorDrift g f V x at hh
    rw [hh, hP x hx, sub_self]
  have hbUV : ∀ x ∈ frontier K, (U - V) x = 0 := by
    intro x hx
    change U x - V x = 0
    rw [hb x hx, sub_self]
  have hh := vector_zero_boundary_unique g f (U - V) η hK hW hη hLη hPUV hbUV
  intro x hx
  exact sub_eq_zero.mp (hh x hx)

end BryantVerification.Killing
