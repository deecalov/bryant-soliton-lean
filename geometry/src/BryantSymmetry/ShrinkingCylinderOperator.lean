import BryantSymmetry.CylinderVectorSplit

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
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

theorem sphere_roughLap_scaled (c : ℝ) (hc : 0<c)
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere) (W : SphereVector) (y : SpatialNeckSphere) :
    rawBundleConnLap (scaleMetric c hc g) (LeviCivita (scaleMetric c hc g)) W y =
      c⁻¹ • rawBundleConnLap g (LeviCivita g) W y := by
  have hcov : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  have hW2 : ContMDiffAt (𝓡 2) ((𝓡 2).prod 𝓘(ℝ,EuclideanSpace ℝ (Fin 2))) 2
      (fun z => TotalSpace.mk' (EuclideanSpace ℝ (Fin 2)) z (W z)) y :=
    (W.contMDiff y).of_le (by decide)
  have he : LeviCivita (scaleMetric c hc g)=LeviCivita g := lcConn_scaleMetric c hc g
  rw [he]
  exact rawBundleConnLap_scaleMetric c hc g (LeviCivita g) (σ := fun z => W z) (x := y)
    ((hcov.contMDiffAt (m := 1) hW2 (by norm_num)).mdifferentiableAt (by simp))

theorem sphere_scalarLap_scaled (c : ℝ) (hc : 0<c)
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (y : SpatialNeckSphere) :
    ΔG (scaleMetric c hc g) u y=c⁻¹*ΔG g u y := by
  let D := CovariantDerivative.trivial (𝓡 2) SpatialNeckSphere ℝ
  have hD : CovariantDerivative.ContMDiffCovariantDerivative D ∞ :=
    CovariantDerivative.trivial_contMDiff (𝓡 2) SpatialNeckSphere ℝ ∞
  have hu2 : ContMDiffAt (𝓡 2) ((𝓡 2).prod 𝓘(ℝ,ℝ)) 2
      (fun z => TotalSpace.mk' ℝ z (u z)) y :=
    (contMDiffAt_section (F := ℝ) (E := Bundle.Trivial SpatialNeckSphere ℝ) y).mpr
      ((u.contMDiff y).of_le (by decide))
  have hh := rawBundleConnLap_scaleMetric c hc g D (σ := fun z => u z) (x := y)
    ((hD.contMDiffAt (m := 1) hu2 (by norm_num)).mdifferentiableAt (by simp))
  rw [rawBundleConnLap_trivial_eq_laplacian (scaleMetric c hc g) ((u.contMDiff y).of_le (by decide)),
    rawBundleConnLap_trivial_eq_laplacian g ((u.contMDiff y).of_le (by decide)),
    laplacian_levi_eq (scaleMetric c hc g) u.contMDiff y,laplacian_levi_eq g u.contMDiff y] at hh
  exact hh

theorem sphere_ricciSharp_scaled (c : ℝ) (hc : 0<c)
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere) (y : SpatialNeckSphere)
    (v : TangentSpace (𝓡 2) y) :
    ricciSharp (scaleMetric c hc g) y v=c⁻¹ • ricciSharp g y v := by
  apply SmoothRiemannianMetric.eq_of_inner_eq (scaleMetric c hc g)
  intro w
  rw [inner_ricciSharp,ricciTensor_scaleMetric,scaleMetric_inner,map_smul,smul_apply,
    smul_eq_mul,inner_ricciSharp]
  field_simp

theorem round_ricciSharp (y : SpatialNeckSphere) (v : TangentSpace (𝓡 2) y) :
    ricciSharp roundAngularMetric y v=v := by
  apply SmoothRiemannianMetric.eq_of_inner_eq roundAngularMetric
  intro w
  rw [inner_ricciSharp]
  change ricciTensor (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) y v w = _
  rw [ricciTensor_roundSphere]
  norm_num

def shrinkingCylinderMetric (t : ℝ) (ht : t<1) :
    SmoothRiemannianMetric SpatialNeckCylinderModel SpatialNeckCylinder :=
  cylinderMetric (scaleMetric (2*(1-t)) (by linarith) roundAngularMetric)

/-- The actual shrinking-cylinder vector operator, with both components and
the Ricci term derived from the geometric connection. -/
theorem shrinking_vector_operator_split (t : ℝ) (ht : t<1)
    (W : SphereVector) (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (x : SpatialNeckCylinder) :
    rawBundleConnLap (shrinkingCylinderMetric t ht) (LeviCivita (shrinkingCylinderMetric t ht))
        (splitField W u) x+ricciSharp (shrinkingCylinderMetric t ht) x (splitField W u x) =
      ((2*(1-t))⁻¹ • (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric) W x.1+W x.1),
        ΔG roundAngularMetric u x.1/(2*(1-t))) := by
  have hc : 0<2*(1-t) := by linarith
  have hh := cylinder_vector_operator_split (scaleMetric (2*(1-t)) hc roundAngularMetric) W u x
  rw [sphere_roughLap_scaled,sphere_ricciSharp_scaled,round_ricciSharp,sphere_scalarLap_scaled] at hh
  change rawBundleConnLap (shrinkingCylinderMetric t ht) (LeviCivita (shrinkingCylinderMetric t ht))
    (splitField W u) x+ricciSharp (shrinkingCylinderMetric t ht) x (splitField W u x)=_ at hh
  rw [hh]
  apply Prod.ext
  · simp only [smul_add]
  · dsimp only
    ring

end BryantVerification.CylinderVector
