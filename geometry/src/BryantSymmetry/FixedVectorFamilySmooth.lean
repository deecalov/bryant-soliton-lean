import BryantSymmetry.VectorHeatFamilyTransport
import DifferentialGeometry.Bundle.PartialMfderiv.Parameter

noncomputable section
set_option autoImplicit false
open Bundle Manifold
open scoped Manifold ContDiff
namespace BryantVerification.VectorTransport
open DifferentialGeometry
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F] [CompleteSpace F]
  {H G : Type*} [TopologicalSpace H] [TopologicalSpace G]
  {I : ModelWithCorners ℝ E H} {J : ModelWithCorners ℝ F G}
  {M N : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N]

omit [FiniteDimensional ℝ E] [CompleteSpace E] [FiniteDimensional ℝ F] [CompleteSpace F]
  [IsManifold I ∞ M] [IsManifold J ∞ N] in
theorem diffeomorph_self_symm_derivative_cross (D : M ≃ₘ⟮I,J⟯ N) (x : M) (v : TangentSpace J (D x)) :
    mfderiv I J D x (mfderiv J I D.symm (D x) v) = v := by
  have hid : (D : M → N) ∘ D.symm = id := funext D.apply_symm_apply
  have hD : MDifferentiableAt I J D (D.symm (D x)) := D.mdifferentiable (by simp) _
  have hh := mfderiv_comp (D x) hD (D.symm.mdifferentiable (by simp) (D x))
  rw [hid,mfderiv_id,D.symm_apply_apply] at hh
  exact (congrArg (fun L : TangentSpace J (D x) →L[ℝ] _ => L v) hh).symm

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] [CompleteSpace F] in
theorem pullbackVector_inverse_derivative_cross (D : M ≃ₘ⟮I,J⟯ N) (V : VectorSection J N) (x : M) :
    pullbackVector D V x = mfderiv J I D.symm (D x) (V (D x)) := by
  apply (D.mfderivToContinuousLinearEquiv (by simp : (∞ : WithTop ℕ∞) ≠ 0) x).injective
  change mfderiv I J D x _ = mfderiv I J D x _
  rw [pullbackVector_transport,diffeomorph_self_symm_derivative_cross]

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] [CompleteSpace F] in
theorem fixed_pullbackVector_family_smooth (D : M ≃ₘ⟮I,J⟯ N) (U : ℝ → VectorSection J N)
    (hU : ContMDiff (𝓘(ℝ).prod J) J.tangent ∞
      (fun p : ℝ × N => (TotalSpace.mk' F p.2 (U p.1 p.2) : TangentBundle J N))) :
    ContMDiff (𝓘(ℝ).prod I) I.tangent ∞
      (fun p : ℝ × M => (TotalSpace.mk' E p.2 (pullbackVector D (U p.1) p.2) : TangentBundle I M)) := by
  have hd : ContMDiff (𝓘(ℝ).prod J) I.tangent ∞
      (fun p : ℝ × N => (TotalSpace.mk' E (D.symm p.2)
        (mfderiv J I D.symm p.2 (U p.1 p.2)) : TangentBundle I M)) := by
    intro p
    exact ContMDiffAt.partial_mfderiv_apply (Φ := fun (_ : ℝ) y => D.symm y)
      (w := fun p => U p.1 p.2) (p₀ := p) (m := ∞) (n := ∞)
      ((D.symm.contMDiff.comp contMDiff_snd) p) (hU p) (by simp)
  have hh := hd.comp (contMDiff_fst.prodMk (D.contMDiff.comp contMDiff_snd))
  apply hh.congr
  rintro ⟨t,x⟩
  dsimp only [Function.comp_apply]
  apply TotalSpace.ext
  · exact (D.symm_apply_apply x).symm
  · exact heq_of_eq (pullbackVector_inverse_derivative_cross D (U t) x)

end BryantVerification.VectorTransport
