import BryantSymmetry.AngularInteriorSmoothing
import BryantSymmetry.CylinderPDEComponents

noncomputable section
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology RealInnerProductSpace InnerProductSpace
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Analysis.Elliptic
open DifferentialGeometry.Integral.L2 DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

def shrinkingClock (s : ℝ) : ℝ := 1-(3/4)*Real.exp (-2*s)
def cylinderLogTime (t : ℝ) : ℝ := -Real.log ((4/3)*(1-t))/2

theorem shrinkingClock_zero : shrinkingClock 0=1/4 := by norm_num [shrinkingClock]

theorem shrinkingClock_strictMono : StrictMono shrinkingClock := by
  intro a b hab
  have he := Real.exp_lt_exp.mpr (show -2*b < -2*a by linarith)
  dsimp [shrinkingClock]
  linarith

theorem shrinkingClock_hasDerivAt (s : ℝ) :
    HasDerivAt shrinkingClock (2*(1-shrinkingClock s)) s := by
  have hh := (((hasDerivAt_id s).const_mul (-2)).exp.const_mul (3/4:ℝ)).const_sub 1
  convert hh using 1 <;> first | rfl | (dsimp [shrinkingClock]; ring)

theorem shrinkingClock_logTime {t : ℝ} (ht : t<1) : shrinkingClock (cylinderLogTime t)=t := by
  have hp : 0<(4/3:ℝ)*(1-t) := by positivity
  unfold shrinkingClock cylinderLogTime
  rw [show -2*(-Real.log ((4/3)*(1-t))/2)=Real.log ((4/3)*(1-t)) by ring,Real.exp_log hp]
  ring

theorem cylinderLogTime_lower {t : ℝ} (ht : t ∈ Ico (1/2:ℝ) 1) :
    1/8<cylinderLogTime t := by
  have h1 : 0<1-t := sub_pos.mpr ht.2
  have hp : 0<(4/3:ℝ)*(1-t) := by positivity
  have hl := Real.log_le_sub_one_of_pos hp
  dsimp [cylinderLogTime]
  linarith [ht.1]

theorem shrinkingClock_slab {t : ℝ} (ht : t ∈ Ico (1/2:ℝ) 1)
    {s : ℝ} (hs : s ∈ Icc 0 (cylinderLogTime t)) : shrinkingClock s ∈ Icc (1/4:ℝ) t := by
  constructor
  · rw [← shrinkingClock_zero]
    exact shrinkingClock_strictMono.monotone hs.1
  · rw [← shrinkingClock_logTime ht.2]
    exact shrinkingClock_strictMono.monotone hs.2

/-- Physical-time PDE implies the actual shifted heat output at logarithmic time.
The family is only required to be smooth on the original open interval. -/
theorem shrinking_vector_semigroup (W : ℝ → SphereVector)
    (u : ℝ → C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯)
    (hW : SphereFamilySmoothOn W (Ioo 0 1)) (hpde : ShrinkingVectorPDE W u)
    {t : ℝ} (ht : t ∈ Ico (1/2:ℝ) 1) :
    (vectorFlatCc roundAngularMetric (W t) : TensorL2 0 1 roundAngularMetric) =
      Real.exp (cylinderLogTime t) • tensorHeatSemigroup roundAngularMetric 0 1
        (cylinderLogTime t) (vectorFlatCc roundAngularMetric (W (1/4))) := by
  obtain ⟨V,hV,hVe,hVevent⟩ := vectorFamily_extend_time_slab W hW isOpen_Ioo
    (a := 1/4) (b := t) (by linarith [ht.1])
    (fun s hs => ⟨by linarith [hs.1],hs.2.trans_lt ht.2⟩)
  let Z : ℝ → SphereVector := fun s => V (shrinkingClock s)
  have hc : ContMDiff 𝓘(ℝ) 𝓘(ℝ) ∞ shrinkingClock := by
    exact (show ContDiff ℝ ∞ shrinkingClock by unfold shrinkingClock; fun_prop).contMDiff
  have hZ : SphereFamilySmooth Z :=
    hV.comp (contMDiff_fst.prodMk (hc.comp contMDiff_snd))
  have hZp (s : ℝ) (hs : s ∈ Icc 0 (cylinderLogTime t)) (y : SpatialNeckSphere) :
      HasDerivAt (fun r => Z r y)
        (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric) (Z s) y+Z s y) s := by
    have hsl := shrinkingClock_slab ht hs
    have hsl' : shrinkingClock s ∈ Ioo (0:ℝ) 1 :=
      ⟨by linarith [hsl.1],hsl.2.trans_lt ht.2⟩
    have he : (fun r => V r y) =ᶠ[𝓝 (shrinkingClock s)] (fun r => W r y) :=
      (hVevent _ hsl).fun_comp (fun A : SphereVector => A y)
    have hd := ((shrinking_vector_pde_components W u).mp hpde |>.1 _ hsl' y).congr_of_eventuallyEq he
    rw [← hVe _ hsl] at hd
    have hh := hd.scomp s (shrinkingClock_hasDerivAt s)
    have hn : 2*(1-shrinkingClock s)≠0 := by linarith [hsl'.2]
    simp only [smul_smul,mul_inv_cancel₀ hn,one_smul] at hh
    convert hh using 1 <;> rfl
  have he := vector_pde_semigroup roundAngularMetric Z hZ hZp
    (t := cylinderLogTime t) ⟨(by linarith [cylinderLogTime_lower ht]),le_rfl⟩
  simp only [sub_zero,Z,shrinkingClock_zero,shrinkingClock_logTime ht.2] at he
  rw [hVe t ⟨by linarith [ht.1],le_rfl⟩,hVe (1/4) ⟨le_rfl,by linarith [ht.1]⟩] at he
  exact he

end BryantVerification.CylinderVector
