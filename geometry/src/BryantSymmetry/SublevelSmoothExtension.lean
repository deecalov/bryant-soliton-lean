import BryantSymmetry.SteadyGlobalCorrector
import Mathlib.Geometry.Manifold.PartitionOfUnity

/-! A solution on a larger open sublevel can be made into a globally smooth field
without changing its germ at any point of a smaller closed sublevel.  No boundary
regularity at the larger level is required. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]

omit [IsManifold (model 3) ∞ M] [T2Space M] in
/-- A cutoff between two potential levels, equal to one on a neighbourhood of
each point of the smaller closed sublevel. -/
theorem exists_smooth_sublevel_cutoff (u : C^∞⟮model 3, M; ℝ⟯)
    {R T : ℝ} (hRT : R < T) :
    ∃ χ : C^∞⟮model 3, M; ℝ⟯,
      tsupport (χ : M → ℝ) ⊆ {x | u x < T} ∧
      (∀ x, u x ≤ R → (χ : M → ℝ) =ᶠ[𝓝 x] fun _ => 1) ∧
      ∀ x, χ x ∈ Icc 0 1 := by
  let S := (R + T) / 2
  have hRS : R < S := by dsimp [S]; linarith
  have hST : S < T := by dsimp [S]; linarith
  have hd : Disjoint (Ici S) (Iic R) := disjoint_left.mpr fun x hx hy => by
    exact (not_le_of_gt hRS) (hx.trans hy)
  obtain ⟨ρ, hρ0, hρ1, hρ⟩ :=
    exists_contMDiffMap_zero_one_nhds_of_isClosed 𝓘(ℝ, ℝ)
      isClosed_Ici isClosed_Iic hd (n := (⊤ : ℕ∞))
  let χ : C^∞⟮model 3, M; ℝ⟯ := ⟨fun x => ρ (u x), ρ.contMDiff.comp u.contMDiff⟩
  have hsupp : Function.support (χ : M → ℝ) ⊆ {x | u x ≤ S} := by
    intro x hx
    by_contra h
    have hS : S ≤ u x := le_of_lt (lt_of_not_ge (show ¬ u x ≤ S from h))
    have hz : ρ (u x) = 0 := hρ0.self_of_nhdsSet (u x) (show u x ∈ Ici S from hS)
    exact hx hz
  have htsupp : tsupport (χ : M → ℝ) ⊆ {x | u x ≤ S} :=
    closure_minimal hsupp (isClosed_le u.contMDiff.continuous continuous_const)
  refine ⟨χ, fun x hx => (htsupp hx).trans_lt hST, ?_, fun x => hρ (u x)⟩
  intro x hx
  have he : (ρ : ℝ → ℝ) =ᶠ[𝓝 (u x)] fun _ => 1 :=
    hρ1.filter_mono (nhds_le_nhdsSet (show u x ∈ Iic R from hx))
  exact u.contMDiff.continuous.continuousAt.tendsto.eventually he

omit [T2Space M] in
/-- Smooth extension from an open sublevel by a cutoff.  The extension agrees
locally, rather than merely pointwise, on the smaller closed sublevel. -/
theorem extend_smooth_sublevel (u : C^∞⟮model 3, M; ℝ⟯)
    {R T : ℝ} (hRT : R < T)
    (W : ∀ x : M, TangentSpace (model 3) x)
    (hW : ContMDiffOn (model 3) (model 3).tangent ∞ (T% W) {x | u x < T}) :
    ∃ V : SmoothVectorField M,
      (∀ x, u x ≤ R → ∀ᶠ y in 𝓝 x, V y = W y) ∧
      Function.support (V : ∀ x, TangentSpace (model 3) x) ⊆ {x | u x < T} := by
  obtain ⟨χ, hχ, hχ1, -⟩ := exists_smooth_sublevel_cutoff u hRT
  have hΩ : IsOpen {x : M | u x < T} := isOpen_lt u.contMDiff.continuous continuous_const
  let V : SmoothVectorField M := ⟨fun x => χ x • W x,
    ContMDiffOn.smul_section_of_tsupport χ.contMDiff.contMDiffOn hΩ hχ hW⟩
  refine ⟨V, ?_, ?_⟩
  · intro x hx
    filter_upwards [hχ1 x hx] with y hy
    change χ y • W y = W y
    rw [hy, one_smul]
  · intro x hx
    apply hχ
    apply subset_tsupport
    intro hz
    apply hx
    change χ x • W x = 0
    rw [hz, zero_smul]

end BryantVerification.VectorTransport
