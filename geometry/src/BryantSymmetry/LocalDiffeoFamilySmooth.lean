import BryantSymmetry.FixedVectorFamilySmooth
import BryantSymmetry.VectorHeatOpenRestriction

noncomputable section
set_option autoImplicit false
open Bundle Manifold Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry ContinuousLinearMap
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [CompleteSpace F]
  {H G : Type*} [TopologicalSpace H] [TopologicalSpace G]
  {I : ModelWithCorners ℝ E H} {J : ModelWithCorners ℝ F G}
  {M N : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N]

omit [CompleteSpace F] in
/-- Joint regularity of inverse-differential transport through a fixed local
diffeomorphism; the time parameter is retained. -/
theorem localDiffeo_pullback_family_smooth (f : M → N) (hf : ContMDiff I J ∞ f)
    (hinv : ∀ x, (mfderiv I J f x).IsInvertible) (U : ℝ → ∀ y : N, TangentSpace J y)
    (hU : ContMDiff (𝓘(ℝ).prod J) J.tangent ∞
      (fun p : ℝ × N => (⟨p.2,U p.1 p.2⟩ : TangentBundle J N))) :
    ContMDiff (𝓘(ℝ).prod I) I.tangent ∞
      (fun p : ℝ × M => (⟨p.2,(mfderiv I J f p.2).inverse (U p.1 (f p.2))⟩ : TangentBundle I M)) := by
  intro p
  have hd := (hf p.2).mfderiv_const (m := ∞) (by simp)
  change ContMDiffAt I 𝓘(ℝ,E →L[ℝ] F) ∞ (fun x => ContinuousLinearMap.inCoordinates
    E (TangentSpace I : M → Type _) F (TangentSpace J : N → Type _)
    p.2 x (f p.2) (f x) (mfderiv I J f x)) p.2 at hd
  have hi : ContMDiffAt I 𝓘(ℝ,F →L[ℝ] E) ∞
      (ContinuousLinearMap.inverse ∘ fun x : M => ContinuousLinearMap.inCoordinates
        E (TangentSpace I : M → Type _) F (TangentSpace J : N → Type _)
        p.2 x (f p.2) (f x) (mfderiv I J f x)) p.2 := by
    apply ContMDiffAt.comp _ _ hd
    apply ContDiffAt.contMDiffAt
    apply IsInvertible.contDiffAt_map_inverse
    rw [inCoordinates_eq (FiberBundle.mem_baseSet_trivializationAt' p.2)
      (FiberBundle.mem_baseSet_trivializationAt' (f p.2))]
    exact isInvertible_equiv.comp ((hinv p.2).comp isInvertible_equiv)
  have he : (ContinuousLinearMap.inverse ∘ fun x : M => ContinuousLinearMap.inCoordinates
      E (TangentSpace I : M → Type _) F (TangentSpace J : N → Type _)
      p.2 x (f p.2) (f x) (mfderiv I J f x)) =ᶠ[𝓝 p.2]
      (fun x => ContinuousLinearMap.inCoordinates F (TangentSpace J : N → Type _) E (TangentSpace I : M → Type _)
        (f p.2) (f x) p.2 x (mfderiv I J f x).inverse) := by
    filter_upwards [
      (trivializationAt E (TangentSpace I) p.2).open_baseSet.mem_nhds (FiberBundle.mem_baseSet_trivializationAt' p.2),
      hf.continuous.continuousAt.preimage_mem_nhds
        ((trivializationAt F (TangentSpace J) (f p.2)).open_baseSet.mem_nhds
          (FiberBundle.mem_baseSet_trivializationAt' (f p.2)))] with x hx hfx
    simp only [Function.comp_apply]
    rw [inCoordinates_eq hx hfx,inCoordinates_eq hfx hx]
    simp only [inverse_equiv_comp,inverse_comp_equiv,ContinuousLinearEquiv.symm_symm,ContinuousLinearMap.comp_assoc]
  have hi' := (hi.congr_of_eventuallyEq he.symm).comp p
    (contMDiffAt_snd : ContMDiffAt (𝓘(ℝ).prod I) I ∞ (Prod.snd : ℝ × M → M) p)
  have hv := hU.comp (contMDiff_fst.prodMk (hf.comp contMDiff_snd))
  exact ContMDiffAt.clm_apply_of_inCoordinates hi' (hv p) contMDiffAt_snd

theorem openVector_family_smooth (O : TopologicalSpace.Opens M) (U : ℝ → VectorSection I M)
    (hU : ContMDiff (𝓘(ℝ).prod I) I.tangent ∞
      (fun p : ℝ × M => (⟨p.2,U p.1 p.2⟩ : TangentBundle I M))) :
    ContMDiff (𝓘(ℝ).prod I) I.tangent ∞
      (fun p : ℝ × O => (⟨p.2,openVector O (U p.1) p.2⟩ : TangentBundle I O)) := by
  exact localDiffeo_pullback_family_smooth Subtype.val contMDiff_subtype_val
    (fun x => by
      rw [mfderiv_subtype_val]
      change (ContinuousLinearMap.id ℝ E).IsInvertible
      exact ContinuousLinearMap.isInvertible_equiv (f := ContinuousLinearEquiv.refl ℝ E))
    (fun t x => U t x) hU

end BryantVerification.VectorTransport
