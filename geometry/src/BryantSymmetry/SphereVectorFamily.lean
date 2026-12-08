import BryantSymmetry.AngularTensorRealization
import BryantSymmetry.CylinderVectorConnection
import DifferentialGeometry.Analysis.Calculus.Cutoff.Clamp.Smooth
import DifferentialGeometry.Analysis.Integration.L2.Parametric.FiberInnerSmoothness

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular

set_option maxHeartbeats 1800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩

def SphereFamilySmooth (W : ℝ → SphereVector) : Prop :=
  ContMDiff SpatialNeckCylinderModel ((𝓡 2).prod 𝓘(ℝ,EuclideanSpace ℝ (Fin 2))) ∞
    (fun p : SpatialNeckSphere × ℝ => TotalSpace.mk' (EuclideanSpace ℝ (Fin 2)) p.1 (W p.2 p.1))

def SphereFamilySmoothOn (W : ℝ → SphereVector) (U : Set ℝ) : Prop :=
  ContMDiffOn SpatialNeckCylinderModel ((𝓡 2).prod 𝓘(ℝ,EuclideanSpace ℝ (Fin 2))) ∞
    (fun p : SpatialNeckSphere × ℝ => TotalSpace.mk' (EuclideanSpace ℝ (Fin 2)) p.1 (W p.2 p.1))
    (univ ×ˢ U)

theorem vectorFamily_extend_time_slab (W : ℝ → SphereVector) {U : Set ℝ}
    (hW : SphereFamilySmoothOn W U) (hU : IsOpen U) {a b : ℝ}
    (hab : a<b) (hsub : Icc a b ⊆ U) :
    ∃ V : ℝ → SphereVector, SphereFamilySmooth V ∧
      (∀ t ∈ Icc a b, V t=W t) ∧
      ∀ t ∈ Icc a b, V =ᶠ[𝓝 t] W := by
  obtain ⟨ρ,lo,hi,hlo,hhi,hρ,hid,_hslab,hrange⟩ :=
    exists_smooth_time_clamp_range_subset hU hab hsub
  let V : ℝ → SphereVector := fun t => W (ρ t)
  have hV : SphereFamilySmooth V :=
    hW.comp_contMDiff (contMDiff_fst.prodMk (hρ.contMDiff.comp contMDiff_snd))
      (fun p => ⟨mem_univ p.1,hrange p.2⟩)
  have he (t : ℝ) (ht : t ∈ Icc a b) : ρ t=t :=
    hid ⟨hlo.le.trans ht.1,ht.2.trans hhi.le⟩
  refine ⟨V,hV,fun t ht => by dsimp [V]; rw [he t ht],?_⟩
  intro t ht
  filter_upwards [isOpen_Ioo.mem_nhds (show t ∈ Ioo lo hi from
    ⟨hlo.trans_le ht.1,ht.2.trans_lt hhi⟩)] with s hs
  change W (ρ s)=W s
  rw [hid ⟨hs.1.le,hs.2.le⟩]
  rfl

/-- Use the extra real coordinate only to realize joint smoothness as a true
smooth horizontal section of a product tangent bundle. -/
def sphereTimeLift (W : ℝ → SphereVector) (hW : SphereFamilySmooth W) : CylinderSection :=
  ⟨fun p => (W p.2 p.1,0), by
    have hfirst : ContMDiff SpatialNeckCylinderModel ((𝓡 2).prod 𝓘(ℝ,EuclideanSpace ℝ (Fin 2))) ∞
        (fun p : SpatialNeckSphere × ℝ => TotalSpace.mk' (EuclideanSpace ℝ (Fin 2)) p.1 (W p.2 p.1)) := hW
    have hsecond : ContMDiff SpatialNeckCylinderModel (𝓘(ℝ).prod 𝓘(ℝ,ℝ)) ∞
        (fun p : SpatialNeckSphere × ℝ => (TotalSpace.mk' ℝ p.2 (0:ℝ) : TangentBundle 𝓘(ℝ) ℝ)) := by
      have hz : ContMDiff 𝓘(ℝ) (𝓘(ℝ).prod 𝓘(ℝ,ℝ)) ∞
          (fun t : ℝ => (TotalSpace.mk' ℝ t (0:ℝ) : TangentBundle 𝓘(ℝ) ℝ)) :=
        contMDiff_zeroSection ℝ (TangentSpace 𝓘(ℝ))
      exact hz.comp contMDiff_snd
    exact (contMDiff_equivTangentBundleProd_symm (I := 𝓡 2) (I' := 𝓘(ℝ))
      (M := SpatialNeckSphere) (M' := ℝ)).comp (hfirst.prodMk hsecond)⟩

theorem sphere_family_pairing_smooth
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : ℝ → SphereVector) (hW : SphereFamilySmooth W) (Y : SphereVector) :
    ContMDiff SpatialNeckCylinderModel 𝓘(ℝ,ℝ) ∞
      (fun p : SpatialNeckSphere × ℝ => g.inner p.1 (W p.2 p.1) (Y p.1)) := by
  have hh := Metric.contMDiff_metric_inner (cylinderMetric g) (sphereTimeLift W hW) (horizontalLift Y)
  apply hh.congr
  intro p
  rw [cylinderMetric_inner]
  change g.inner p.1 (W p.2 p.1) (Y p.1)=g.inner p.1 (W p.2 p.1) (Y p.1)+0*0
  ring

end BryantVerification.CylinderVector
