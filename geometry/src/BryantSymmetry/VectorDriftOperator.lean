import BryantSymmetry.KillingCorrection
import DifferentialGeometry.Geometry.Connection.Laplacian.Map
import DifferentialGeometry.Geometry.Connection.LeviCivita.Smooth.CovariantDerivative

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]

theorem lc_roughLap_add (g : SmoothRiemannianMetric (model 3) M)
    (U V : SmoothVectorField M) (x : M) :
    rawBundleConnLap g (LeviCivita g) (U + V) x =
      rawBundleConnLap g (LeviCivita g) U x + rawBundleConnLap g (LeviCivita g) V x := by
  let cov := LeviCivita g
  have hcov : CovariantDerivative.ContMDiffCovariantDerivative cov ∞ := by
    simpa [cov, LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  have hsum (y : M) : cov (U + V) y = cov U y + cov V y :=
    cov.isCovariantDerivativeOnUniv.add (U.contMDiff.mdifferentiable (by simp) y)
      (V.contMDiff.mdifferentiable (by simp) y)
  have hfirst (Y : SmoothVectorField M) :
      (fun y => cov (U + V) y (Y y)) = (fun y => cov U y (Y y) + cov V y (Y y)) := by
    funext y
    rw [hsum]
    rfl
  have hreg (W Y : SmoothVectorField M) : ContMDiff (model 3) ((model 3).prod 𝓘(ℝ, Model 3)) 1
      (fun y => TotalSpace.mk' (Model 3) y (cov W y (Y y))) := by
    intro y
    have hW2 : ContMDiffAt (model 3) ((model 3).prod 𝓘(ℝ, Model 3)) 2
        (fun z => TotalSpace.mk' (Model 3) z (W z)) y := (W.contMDiff y).of_le (by decide)
    exact (hcov.contMDiffAt (m := 1) hW2 (by norm_num)).clm_bundle_apply
      ((Y.contMDiff y).of_le (by simp))
  unfold rawBundleConnLap
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i hi
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let Y : SmoothVectorField M := ⟨smoothOrthoFrame g x i, smoothOrthoFrame_smooth g x i⟩
  change cov (fun y => cov (U + V) y (Y y)) x (Y x) -
      cov (U + V) x (LeviCivita g Y x (Y x)) =
    (cov (fun y => cov U y (Y y)) x (Y x) - cov U x (LeviCivita g Y x (Y x))) +
      (cov (fun y => cov V y (Y y)) x (Y x) - cov V x (LeviCivita g Y x (Y x)))
  rw [hfirst Y, hsum]
  have hsecond := cov.isCovariantDerivativeOnUniv.add
    ((hreg U Y).mdifferentiable one_ne_zero x) ((hreg V Y).mdifferentiable one_ne_zero x)
  change cov (fun y => cov U y (Y y) + cov V y (Y y)) x =
    cov (fun y => cov U y (Y y)) x + cov (fun y => cov V y (Y y)) x at hsecond
  rw [hsecond]
  simp only [add_apply]
  abel

theorem lc_roughLap_smul (g : SmoothRiemannianMetric (model 3) M)
    (U : SmoothVectorField M) (c : ℝ) (x : M) :
    rawBundleConnLap g (LeviCivita g) (c • U) x = c • rawBundleConnLap g (LeviCivita g) U x := by
  have hcov : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  have hU2 : ContMDiff (model 3) ((model 3).prod 𝓘(ℝ, Model 3)) 2
      (fun y => TotalSpace.mk' (Model 3) y (U y)) := U.contMDiff.of_le (by decide)
  exact rawBundleConnLap_const_smul g (LeviCivita g) hcov U hU2 c x

/-- P(U)=trace_g nabla²U+nabla_(grad F)U, with F=-f. -/
def vectorDrift (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (U : SmoothVectorField M) (x : M) : TangentSpace (model 3) x :=
  rawBundleConnLap g (LeviCivita g) U x +
    (LeviCivita g) U x (gradFun g (paperPotential f) x)

def vectorDriftLinearMap (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) :
    SmoothVectorField M →ₗ[ℝ] (∀ x : M, TangentSpace (model 3) x) where
  toFun := vectorDrift g f
  map_add' U V := by
    funext x
    simp only [vectorDrift, ContMDiffSection.coe_add]
    rw [lc_roughLap_add]
    have hsum := (LeviCivita g).isCovariantDerivativeOnUniv.add
      (U.contMDiff.mdifferentiable (by simp) x) (V.contMDiff.mdifferentiable (by simp) x)
    rw [hsum]
    simp only [Pi.add_apply, add_apply, vectorDrift]
    abel
  map_smul' c U := by
    funext x
    simp only [vectorDrift, ContMDiffSection.coe_smul]
    rw [lc_roughLap_smul]
    have hs := (LeviCivita g).isCovariantDerivativeOnUniv.smul_const c
      (U.contMDiff.mdifferentiable (by simp) x)
    rw [hs]
    simp only [Pi.smul_apply, RingHom.id_apply, smul_apply, vectorDrift, smul_add]

theorem vector_correction_homogeneous (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (U V : SmoothVectorField M)
    (hsolve : ∀ x : M, vectorDrift g f V x = vectorDrift g f U x) :
    ∀ x : M, vectorDrift g f (U - V) x = 0 := by
  have heq : vectorDriftLinearMap g f V = vectorDriftLinearMap g f U := funext hsolve
  have hh : vectorDriftLinearMap g f (U - V) = 0 := by rw [map_sub, heq, sub_self]
  exact fun x => congrFun hh x

end BryantVerification.Killing
