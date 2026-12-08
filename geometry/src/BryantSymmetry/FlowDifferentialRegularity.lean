import BryantSymmetry.FlowVectorRegularity
import DifferentialGeometry.Bundle.Hom.Regularity

noncomputable section
open Bundle Manifold Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} {M : Type*} [TopologicalSpace M]
  [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)

omit [CompleteSpace E] in
theorem differentialFamily_vector_smooth (Φ : ℝ → M → M)
    (hΦ : ContMDiff (𝓘(ℝ).prod I) I ∞ (Function.uncurry Φ))
    (x : M) (v : TangentSpace I x) :
    ContMDiff 𝓘(ℝ) I.tangent ∞
      (fun t => (TotalSpace.mk' E (Φ t x) (mfderiv I I (Φ t) x v) : TangentBundle I M)) := by
  obtain ⟨Y,hY⟩ := ContMDiffSection.exists_eq_at (I := I) (F := E)
    (V := TangentSpace I) (n := (⊤:ℕ∞)) x v
  have hw : ContMDiff (𝓘(ℝ).prod I) I.tangent ∞
      (fun p : ℝ × M => (TotalSpace.mk' E p.2 (Y p.2) : TangentBundle I M)) :=
    Y.contMDiff.comp contMDiff_snd
  have hd : ContMDiff (𝓘(ℝ).prod I) I.tangent ∞
      (fun p : ℝ × M => (TotalSpace.mk' E (Φ p.1 p.2)
        (mfderiv I I (Φ p.1) p.2 (Y p.2)) : TangentBundle I M)) := by
    intro p
    exact ContMDiffAt.partial_mfderiv_apply (Φ := Φ) (w := fun p => Y p.2)
      (p₀ := p) (m := ∞) (n := ∞) (hΦ p) (hw p) (by simp)
  have hc := hd.comp (contMDiff_id.prodMk (contMDiff_const (c := x)))
  apply hc.congr
  intro t
  dsimp only [Function.comp_apply]
  rw [hY]
  rfl

omit [CompleteSpace E] in
/-- The actual spatial differential is smooth as a hom-bundle along its
moving image, with its source fiber kept fixed. -/
theorem differentialFamily_hom_smooth (Φ : ℝ → M → M)
    (hΦ : ContMDiff (𝓘(ℝ).prod I) I ∞ (Function.uncurry Φ)) (x : M) :
    ContMDiff 𝓘(ℝ) (I.prod 𝓘(ℝ,TangentSpace I x →L[ℝ] E)) ∞
      (fun t => (TotalSpace.mk' (TangentSpace I x →L[ℝ] E) (Φ t x)
        (mfderiv I I (Φ t) x) :
          TotalSpace (TangentSpace I x →L[ℝ] E)
            (fun y : M => Bundle.Trivial M (TangentSpace I x) y →L[ℝ] TangentSpace I y))) := by
  intro t
  rw [contMDiffAt_hom_bundle]
  refine ⟨hΦ.contMDiffAt.comp t (contMDiffAt_id.prodMk contMDiffAt_const),?_⟩
  apply contMDiffAt_clm_of_pointwise
  intro v
  have hh := (Bundle.contMDiffAt_totalSpace.mp
    ((differentialFamily_vector_smooth Φ hΦ x v) t)).2
  let e := trivializationAt E (TangentSpace I) (Φ t x)
  have hp : ∀ᶠ s in 𝓝 t, Φ s x ∈ e.baseSet :=
    (hΦ.continuous.comp (continuous_id.prodMk continuous_const)).continuousAt
      (e.open_baseSet.mem_nhds (mem_baseSet_trivializationAt E (TangentSpace I) (Φ t x)))
  apply hh.congr_of_eventuallyEq
  filter_upwards [hp] with s hs
  rw [ContinuousLinearMap.inCoordinates_eq (by simp) hs]
  change e.continuousLinearEquivAt ℝ (Φ s x) hs
    (mfderiv I I (Φ s) x
      (((Bundle.Trivial.trivialization M (TangentSpace I x)).continuousLinearEquivAt ℝ
        (Φ s x) (by simp)).symm v))=_
  rw [Trivialization.coe_continuousLinearEquivAt_eq,
    (Bundle.Trivial.trivialization M (TangentSpace I x)).symm_continuousLinearEquivAt_eq (by simp)]
  simp only [Bundle.Trivial.symmL_trivialization,ContinuousLinearMap.id_apply]
  exact e.continuousLinearMapAt_apply_of_mem ℝ hs _

end BryantVerification.VectorTransport
