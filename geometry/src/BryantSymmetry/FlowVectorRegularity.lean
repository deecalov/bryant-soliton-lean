import BryantSymmetry.SolitonNormalizedFields
import DifferentialGeometry.Bundle.PartialMfderiv.Parameter
import DifferentialGeometry.Bundle.VectorField.Pushforward
import DifferentialGeometry.Bundle.Section

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff
namespace BryantVerification.VectorTransport
open DifferentialGeometry
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} {M : Type*} [TopologicalSpace M]
  [ChartedSpace H M] [IsManifold I ∞ M]

private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)

omit [FiniteDimensional ℝ E] in
theorem pullbackVector_eq_inverse_derivative (Φ : M ≃ₘ⟮I,I⟯ M)
    (V : VectorSection I M) (x : M) :
    pullbackVector Φ V x=mfderiv I I Φ.symm (Φ x) (V (Φ x)) := by
  apply (Φ.mfderivToContinuousLinearEquiv (by simp : (∞ : WithTop ℕ∞)≠0) x).injective
  change mfderiv I I Φ x (pullbackVector Φ V x)=
    mfderiv I I Φ x (mfderiv I I Φ.symm (Φ x) (V (Φ x)))
  rw [pullbackVector_transport,Φ.mfderiv_self_symm]

omit [FiniteDimensional ℝ E] in
/-- Joint smoothness is derived from the genuine diffeomorphism family and
its genuine inverse family, not from an assumed smooth field realization. -/
theorem pullbackVector_family_smooth (Φ : ℝ → M ≃ₘ⟮I,I⟯ M)
    (hΦ : ContMDiff (𝓘(ℝ).prod I) I ∞ (fun p : ℝ × M => Φ p.1 p.2))
    (hΨ : ContMDiff (𝓘(ℝ).prod I) I ∞ (fun p : ℝ × M => (Φ p.1).symm p.2))
    (V : VectorSection I M) :
    ContMDiff (𝓘(ℝ).prod I) I.tangent ∞
      (fun p : ℝ × M => (TotalSpace.mk' E p.2 (pullbackVector (Φ p.1) V p.2) : TangentBundle I M)) := by
  have hw : ContMDiff (𝓘(ℝ).prod I) I.tangent ∞
      (fun p : ℝ × M => (TotalSpace.mk' E p.2 (V p.2) : TangentBundle I M)) :=
    V.contMDiff.comp contMDiff_snd
  have hd : ContMDiff (𝓘(ℝ).prod I) I.tangent ∞
      (fun p : ℝ × M => (TotalSpace.mk' E ((Φ p.1).symm p.2)
        (mfderiv I I (Φ p.1).symm p.2 (V p.2)) : TangentBundle I M)) := by
    intro p
    exact ContMDiffAt.partial_mfderiv_apply
      (Φ := fun t y => (Φ t).symm y) (w := fun p => V p.2) (p₀ := p)
      (m := ∞) (n := ∞) (hΨ p) (hw p) (by simp)
  have hh := hd.comp (contMDiff_fst.prodMk hΦ)
  apply hh.congr
  rintro ⟨t,x⟩
  dsimp only [Function.comp_apply]
  apply TotalSpace.ext
  · exact ((Φ t).symm_apply_apply x).symm
  · exact heq_of_eq (pullbackVector_eq_inverse_derivative (Φ t) V x)

omit [FiniteDimensional ℝ E] [CompleteSpace E] in
theorem vectorFamily_fixedFiber_contDiff (U : ℝ → VectorSection I M)
    (hU : ContMDiff (𝓘(ℝ).prod I) I.tangent ∞
      (fun p : ℝ × M => (TotalSpace.mk' E p.2 (U p.1 p.2) : TangentBundle I M)))
    (x : M) : ContDiff ℝ ∞ (fun t => U t x) := by
  let L := VectorBundle.continuousLinearEquivAt ℝ E (TangentSpace I) x
  have hc := hU.comp (contMDiff_id.prodMk (contMDiff_const (c := x)))
  apply contDiff_iff_contDiffAt.mpr
  intro t
  have hh := (Bundle.contMDiffAt_totalSpace.mp (hc t)).2
  change ContMDiffAt 𝓘(ℝ) 𝓘(ℝ,E) ∞ (fun s => L (U s x)) t at hh
  have hp := L.symm.contDiff.contDiffAt.comp t (contMDiffAt_iff_contDiffAt.mp hh)
  have he : (L.symm ∘ (fun s => L (U s x)))=(fun s => U s x) :=
    funext (fun s => L.symm_apply_apply (U s x))
  rw [he] at hp
  exact hp

variable [I.Boundaryless] [T2Space M] {g : SmoothRiemannianMetric I M} {f : C^∞⟮I,M;ℝ⟯}

theorem soliton_pullbackVector_family_smooth (flow : EternalRicciFlow g f)
    (V : VectorSection I M) :
    ContMDiff (𝓘(ℝ).prod I) I.tangent ∞
      (fun p : ℝ × M => (TotalSpace.mk' E p.2 (pullbackVector (flow.phi p.1) V p.2) : TangentBundle I M)) := by
  apply pullbackVector_family_smooth flow.phi flow.phi_smooth
  have hh := flow.phi_smooth.comp (contMDiff_fst.neg.prodMk contMDiff_snd)
  exact hh.congr (fun p => congrArg (fun Ψ : M ≃ₘ⟮I,I⟯ M => Ψ p.2) (flow.phi_symm p.1))

theorem soliton_pullbackVector_contDiff_time (flow : EternalRicciFlow g f)
    (V : VectorSection I M) (x : M) :
    ContDiff ℝ ∞ (fun t => pullbackVector (flow.phi t) V x) :=
  vectorFamily_fixedFiber_contDiff _ (soliton_pullbackVector_family_smooth flow V) x

section Normalized
variable {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N]
  [IsManifold (model 3) ∞ N] [T2Space N]
  {g₃ : SmoothRiemannianMetric (model 3) N} {f₃ : C^∞⟮model 3,N;ℝ⟯}

theorem normalizedSolitonVector_family_smooth (flow : EternalRicciFlow g₃ f₃)
    (V : BryantVerification.Killing.SmoothVectorField N) (r d : ℝ) :
    ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N => (TotalSpace.mk' (Model 3) p.2
        (normalizedSolitonVector flow r d V p.1 p.2) : TangentBundle (model 3) N)) := by
  have hh := (soliton_pullbackVector_family_smooth flow V).comp
    (((contMDiff_const (c := r)).mul contMDiff_fst).prodMk contMDiff_snd)
  exact (contMDiff_const (c := (d*Real.sqrt r⁻¹)⁻¹)).smul_bundle hh

theorem normalizedSolitonSource_family_smooth (flow : EternalRicciFlow g₃ f₃)
    (V : BryantVerification.Killing.SmoothVectorField N) (r d : ℝ) :
    ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N => (TotalSpace.mk' (Model 3) p.2
        (normalizedSolitonSource flow r d V p.1 p.2) : TangentBundle (model 3) N)) := by
  exact (contMDiff_const (c := r)).smul_bundle
    (normalizedSolitonVector_family_smooth flow (BryantVerification.Killing.vectorDriftField g₃ f₃ V) r d)

end Normalized

end BryantVerification.VectorTransport
