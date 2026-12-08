import BryantSymmetry.ShrinkingCylinderOperator
import BryantSymmetry.InteriorShrinkingHeat

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular BryantVerification.CylinderHeat

set_option maxHeartbeats 1800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

/-- The equation is the true rough-Laplacian-plus-Ricci vector equation. -/
def ShrinkingVectorPDE (W : ℝ → SphereVector)
    (u : ℝ → C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) : Prop :=
  ∀ t (ht : t ∈ Ioo (0:ℝ) 1), ∀ x : SpatialNeckCylinder,
    HasDerivAt (fun s => splitField (W s) (u s) x)
      (rawBundleConnLap (shrinkingCylinderMetric t ht.2) (LeviCivita (shrinkingCylinderMetric t ht.2))
          (splitField (W t) (u t)) x+
        ricciSharp (shrinkingCylinderMetric t ht.2) x (splitField (W t) (u t) x)) t

theorem shrinking_vector_pde_components (W : ℝ → SphereVector)
    (u : ℝ → C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) :
    ShrinkingVectorPDE W u ↔
      (∀ t ∈ Ioo (0:ℝ) 1, ∀ y : SpatialNeckSphere,
        HasDerivAt (fun s => W s y)
          ((2*(1-t))⁻¹ • (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric) (W t) y+W t y)) t) ∧
      (∀ t ∈ Ioo (0:ℝ) 1, ∀ y : SpatialNeckSphere,
        HasDerivAt (fun s => u s y) (ΔG roundAngularMetric (u t) y/(2*(1-t))) t) := by
  constructor
  · intro hpde
    have hpair (t : ℝ) (ht : t ∈ Ioo (0:ℝ) 1) (y : SpatialNeckSphere) :
        HasDerivAt (fun s => (W s y,u s y) : ℝ → TangentSpace (𝓡 2) y × ℝ)
          ((2*(1-t))⁻¹ • (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric) (W t) y+W t y),
            ΔG roundAngularMetric (u t) y/(2*(1-t))) t := by
      have hh := hpde t ht (y,0)
      rw [shrinking_vector_operator_split] at hh
      simpa only [splitField_apply] using hh
    exact ⟨fun t ht y => (hpair t ht y).fst,fun t ht y => (hpair t ht y).snd⟩
  · rintro ⟨hW,hu⟩ t ht x
    rw [shrinking_vector_operator_split]
    simpa only [splitField_apply] using (hW t ht x.1).prodMk (hu t ht x.1)

/-- The axial estimate is a consequence of the actual vector PDE, not an
additional scalar equation supplied by the caller. -/
theorem shrinking_vector_axial_oscillation (W : ℝ → SphereVector)
    (u : ℝ → C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (hpde : ShrinkingVectorPDE W u)
    (hu : ContMDiffOn (𝓘(ℝ,ℝ).prod (𝓡 2)) 𝓘(ℝ,ℝ) ∞
      (fun p : ℝ × SpatialNeckSphere => u p.1 p.2) (Ioo 0 1 ×ˢ univ))
    {B : ℝ} (hB : 0≤B) (hearly : ∀ s ∈ Ioc (0:ℝ) (1/2), ∀ y, (u s y)^2≤B) :
    ∀ t ∈ Ico (1/2:ℝ) 1, ∀ p q : SpatialNeckSphere,
      |u t q-u t p|≤3*Real.pi*Real.sqrt B*Real.sqrt (1-t) := by
  apply roundSphere_interior_heat_oscillation (fun t y => u t y) hu hB
  · intro s hs y
    have hh := (shrinking_vector_pde_components W u).mp hpde |>.2 s hs y
    exact hh
  · exact hearly

end BryantVerification.CylinderVector
