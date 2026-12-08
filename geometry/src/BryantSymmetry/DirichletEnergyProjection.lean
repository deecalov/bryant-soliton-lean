import BryantSymmetry.VectorEnergySpace
import Mathlib.Analysis.InnerProductSpace.Projection.Basic
import Mathlib.Topology.Sequences

/-! Existence and uniqueness of the zero-Dirichlet variational solution in the
actual energy completion.  This file does not yet construct a pointwise smooth
representative or prove the weak boundary comparison estimate. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators RealInnerProductSpace InnerProductSpace

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1200000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

/-- Smooth compactly supported tests whose topological support lies in the domain. -/
def supportedEnergyTests (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (Ω : Set M) : Submodule ℝ (VectorEnergyTest g f) where
  carrier := {W | tsupport (W.field : ∀ x, TangentSpace (model 3) x) ⊆ Ω}
  zero_mem' := by
    change tsupport (fun x : M => (0 : TangentSpace (model 3) x)) ⊆ Ω
    simp
  add_mem' := by
    intro U V hU hV
    change tsupport (fun x => U.field x + V.field x) ⊆ Ω
    exact (tsupport_add _ _).trans (union_subset hU hV)
  smul_mem' := by
    intro c W hW
    change tsupport (fun x => c • W.field x) ⊆ Ω
    exact (tsupport_smul_subset_right (fun _ => c) _).trans hW

/-- The zero-Dirichlet energy space is the closure of these actual tests. -/
def DirichletEnergySpace (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (Ω : Set M) : Submodule ℝ (VectorEnergySpace g f) :=
  ((supportedEnergyTests g f Ω).map VectorEnergyTest.toEnergy.toLinearMap).topologicalClosure

instance (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) (Ω : Set M) :
    CompleteSpace (DirichletEnergySpace g f Ω) :=
  (Submodule.isClosed_topologicalClosure _).completeSpace_coe

theorem supported_toEnergy_mem {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {Ω : Set M} (W : VectorEnergyTest g f)
    (hW : tsupport (W.field : ∀ x, TangentSpace (model 3) x) ⊆ Ω) :
    W.toEnergy ∈ DirichletEnergySpace g f Ω :=
  Submodule.le_topologicalClosure _ (Submodule.mem_map.mpr ⟨W, hW, rfl⟩)

/-- Orthogonal projection is the variational solution for data of the form P U. -/
def dirichletEnergySolution (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (Ω : Set M) (U : VectorEnergyTest g f) :
    DirichletEnergySpace g f Ω :=
  (DirichletEnergySpace g f Ω).orthogonalProjectionOnto U.toEnergy

theorem dirichletEnergySolution_weak (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (Ω : Set M) (U φ : VectorEnergyTest g f)
    (hφ : tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ Ω) :
    ⟪(dirichletEnergySolution g f Ω U : VectorEnergySpace g f), φ.toEnergy⟫_ℝ =
      vectorEnergyPair g f U.field φ.field := by
  let ψ : DirichletEnergySpace g f Ω := ⟨φ.toEnergy, supported_toEnergy_mem φ hφ⟩
  have hp := (DirichletEnergySpace g f Ω).inner_orthogonalProjectionOnto_eq_of_mem_right ψ U.toEnergy
  have he : ⟪(dirichletEnergySolution g f Ω U : VectorEnergySpace g f), φ.toEnergy⟫_ℝ =
      ⟪U.toEnergy, φ.toEnergy⟫_ℝ := hp
  rw [he, VectorEnergyTest.inner_toEnergy]

/-- The variational solution is unique in the zero-Dirichlet energy space. -/
theorem dirichletEnergySolution_unique (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (Ω : Set M) (U : VectorEnergyTest g f)
    (V : DirichletEnergySpace g f Ω)
    (hV : ∀ φ : VectorEnergyTest g f,
      tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ Ω →
      ⟪(V : VectorEnergySpace g f), φ.toEnergy⟫_ℝ = vectorEnergyPair g f U.field φ.field) :
    V = dirichletEnergySolution g f Ω U := by
  have hzero : ∀ z : VectorEnergySpace g f, z ∈ DirichletEnergySpace g f Ω →
      ⟪U.toEnergy - (V : VectorEnergySpace g f), z⟫_ℝ = 0 := by
    intro z hz
    have hclosed : IsClosed {z : VectorEnergySpace g f |
        ⟪U.toEnergy - (V : VectorEnergySpace g f), z⟫_ℝ = 0} :=
      isClosed_eq (continuous_const.inner continuous_id) continuous_const
    apply (closure_minimal ?_ hclosed) hz
    rintro z ⟨φ, hφ, rfl⟩
    change ⟪U.toEnergy - (V : VectorEnergySpace g f), φ.toEnergy⟫_ℝ = 0
    rw [inner_sub_left, hV φ hφ, VectorEnergyTest.inner_toEnergy, sub_self]
  apply Subtype.ext
  have horth : U.toEnergy - (V : VectorEnergySpace g f) ∈ (DirichletEnergySpace g f Ω)ᗮ := by
    rw [Submodule.mem_orthogonal']
    exact hzero
  exact ((DirichletEnergySpace g f Ω).eq_starProjection_of_mem_orthogonal
    V.property horth).symm

/-- Every energy solution is a limit of tests compactly supported strictly inside the domain. -/
theorem dirichletEnergy_approximants (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (Ω : Set M) (V : DirichletEnergySpace g f Ω) :
    ∃ W : ℕ → VectorEnergyTest g f,
      (∀ n, tsupport ((W n).field : ∀ x, TangentSpace (model 3) x) ⊆ Ω) ∧
      Tendsto (fun n => (W n).toEnergy) atTop (𝓝 (V : VectorEnergySpace g f)) := by
  obtain ⟨z, hz, ht⟩ := mem_closure_iff_seq_limit.mp V.property
  have hex : ∀ n, ∃ W : VectorEnergyTest g f,
      tsupport (W.field : ∀ x, TangentSpace (model 3) x) ⊆ Ω ∧ W.toEnergy = z n := by
    intro n
    exact hz n
  choose W hW he using hex
  refine ⟨W, hW, ?_⟩
  simpa only [he] using ht

end BryantVerification.VectorTransport
