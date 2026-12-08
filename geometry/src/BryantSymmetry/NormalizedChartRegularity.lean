import BryantSymmetry.NormalizedChartSourceDecay

noncomputable section
open Bundle Manifold MeasureTheory Set
open scoped Manifold ContDiff
namespace BryantVerification.ParabolicLp
open DifferentialGeometry BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Killing BryantVerification.EternalFlow BryantVerification.VectorTransport
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

def normalizedChartVector (flow : EternalRicciFlow g f) (r d : ℝ) (V : SmoothVectorField M)
    (chart : ST3 → M) (coord : Fin 3 → ∀ z : ST3, TangentSpace (model 3) (chart z) →L[ℝ] ℝ)
    (k : Fin 3) (z : ST3) : ℂ :=
  (coord k z (normalizedSolitonVector flow r d V z.fst (chart z)) : ℂ)

theorem normalizedChartVector_smooth (flow : EternalRicciFlow g f) (r d : ℝ) (V : SmoothVectorField M)
    (chart : ST3 → M) (coord : Fin 3 → ∀ x : M, TangentSpace (model 3) x →L[ℝ] ℝ)
    (Ω : Set ST3) (hchart : ContMDiffOn 𝓘(ℝ,ST3) (model 3) ∞ chart Ω)
    (hcoord : ∀ k, ContMDiff (model 3).tangent 𝓘(ℝ) ∞
      (fun v : TangentBundle (model 3) M => coord k v.proj v.snd)) (k : Fin 3) :
    ContDiffOn ℝ ∞ (normalizedChartVector flow r d V chart (fun k z => coord k (chart z)) k) Ω := by
  have ht : ContMDiffOn 𝓘(ℝ,ST3) 𝓘(ℝ) ∞ (fun z : ST3 => z.fst) Ω :=
    (contMDiff_iff_contDiff.mpr (heatFstMap (V := E3)).contDiff).contMDiffOn
  have hfam := (normalizedSolitonVector_family_smooth flow V r d).comp_contMDiffOn (ht.prodMk hchart)
  have hp := (hcoord k).comp_contMDiffOn hfam
  have hreal : ContDiffOn ℝ ∞ (fun z : ST3 => coord k (chart z) (normalizedSolitonVector flow r d V z.fst (chart z))) Ω := by
    simpa only [Function.comp_def] using contMDiffOn_iff_contDiffOn.mp hp
  change ContDiffOn ℝ ∞ (fun z : ST3 => ((coord k (chart z) (normalizedSolitonVector flow r d V z.fst (chart z)) : ℝ) : ℂ)) Ω
  exact Complex.ofRealCLM.contDiff.comp_contDiffOn hreal

theorem normalizedChartSource_smooth (flow : EternalRicciFlow g f) (r d : ℝ) (V : SmoothVectorField M)
    (chart : ST3 → M) (coord : Fin 3 → ∀ x : M, TangentSpace (model 3) x →L[ℝ] ℝ)
    (Ω : Set ST3) (hchart : ContMDiffOn 𝓘(ℝ,ST3) (model 3) ∞ chart Ω)
    (hcoord : ∀ k, ContMDiff (model 3).tangent 𝓘(ℝ) ∞
      (fun v : TangentBundle (model 3) M => coord k v.proj v.snd)) (k : Fin 3) :
    ContDiffOn ℝ ∞ (normalizedChartSource flow r d V chart (fun k z => coord k (chart z)) k) Ω := by
  have ht : ContMDiffOn 𝓘(ℝ,ST3) 𝓘(ℝ) ∞ (fun z : ST3 => z.fst) Ω :=
    (contMDiff_iff_contDiff.mpr (heatFstMap (V := E3)).contDiff).contMDiffOn
  have hfam := (normalizedSolitonSource_family_smooth flow V r d).comp_contMDiffOn (ht.prodMk hchart)
  have hp := (hcoord k).comp_contMDiffOn hfam
  have hreal : ContDiffOn ℝ ∞ (fun z : ST3 => coord k (chart z) (normalizedSolitonSource flow r d V z.fst (chart z))) Ω := by
    simpa only [Function.comp_def] using contMDiffOn_iff_contDiffOn.mp hp
  change ContDiffOn ℝ ∞ (fun z : ST3 => ((coord k (chart z) (normalizedSolitonSource flow r d V z.fst (chart z)) : ℝ) : ℂ)) Ω
  exact Complex.ofRealCLM.contDiff.comp_contDiffOn hreal

theorem normalizedChartSource_memLp (flow : EternalRicciFlow g f) (r d : ℝ) (V : SmoothVectorField M)
    (chart : ST3 → M) (coord : Fin 3 → ∀ x : M, TangentSpace (model 3) x →L[ℝ] ℝ)
    {R s : ℝ} (hR : 0 ≤ R) (hRs : R < s)
    (hchart : ContMDiffOn 𝓘(ℝ,ST3) (model 3) ∞ chart (parabolicCylinder s))
    (hcoord : ∀ k, ContMDiff (model 3).tangent 𝓘(ℝ) ∞
      (fun v : TangentBundle (model 3) M => coord k v.proj v.snd)) (k : Fin 3) :
    MemLp ((parabolicCylinder R).indicator (normalizedChartSource flow r d V chart (fun k z => coord k (chart z)) k)) 6 volume :=
  (local_smooth_memLp hR hRs _ (normalizedChartSource_smooth flow r d V chart coord _ hchart hcoord k)).1

theorem normalizedChartVector_memLp (flow : EternalRicciFlow g f) (r d : ℝ) (V : SmoothVectorField M)
    (chart : ST3 → M) (coord : Fin 3 → ∀ x : M, TangentSpace (model 3) x →L[ℝ] ℝ)
    {R s : ℝ} (hR : 0 ≤ R) (hRs : R < s)
    (hchart : ContMDiffOn 𝓘(ℝ,ST3) (model 3) ∞ chart (parabolicCylinder s))
    (hcoord : ∀ k, ContMDiff (model 3).tangent 𝓘(ℝ) ∞
      (fun v : TangentBundle (model 3) M => coord k v.proj v.snd)) (k : Fin 3) :
    MemLp ((parabolicCylinder R).indicator (normalizedChartVector flow r d V chart (fun k z => coord k (chart z)) k)) 6 volume :=
  (local_smooth_memLp hR hRs _ (normalizedChartVector_smooth flow r d V chart coord _ hchart hcoord k)).1

end BryantVerification.ParabolicLp
