import BryantSymmetry.SolitonTensorOrbitLimit
import BryantSymmetry.SolitonTensorLimitGluing
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1800000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "I₃" => model 3
local notation "T₂" => Tensor0SField (I := I₃) (M := M) (n := ∞) 2
variable {g : SmoothRiemannianMetric I₃ M} {f : C^∞⟮I₃,M;ℝ⟯}

open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open BryantVerification.CylinderTensor
local notation "S" => SpatialNeckSphere
local notation "Cyl" => SpatialNeckCylinder
local notation "Ic" => SpatialNeckCylinderModel
local notation "J" => Ioo (0:ℝ) 1

/-- Evaluation in a chart made by following the soliton orbit through a central
sphere. In particular the slots are moved by the differential of the same flow. -/
def solitonOrbitReading (flow : EternalRicciFlow g f) (L : ℝ) (H : T₂)
    (τ t s : ℝ) (x : M) (v w : TangentSpace I₃ x) : ℝ :=
  let φ := flow.phi (Real.sqrt L*s)
  parabolicSolitonTensor flow L H (t-(1-τ)) (φ x)
    (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w))

omit [SigmaCompactSpace M] in
/-- From the local smooth tensor limits on a common subsequence and the
coordinate pullback identities, construct a single global jointly smooth
family and prove the exact Part 21 height invariance for every interior time. -/
theorem parabolicSolitonTensor_glue_invariant (flow : EternalRicciFlow g f)
    {L : ℕ → ℝ} (hl : ∀ n, 0 < L n) (hL : Tendsto L atTop atTop)
    (H : ℕ → T₂) (τ c : ℝ) (P : ℕ → CylinderRawTensorSection)
    (hloc : ∀ p : ℝ × Cyl, p.1 ∈ J → ∃ a : CylinderRawTensorSection,
      ContMDiffAt (𝓘(ℝ).prod Ic) ((Ic).prod 𝓘(ℝ, Tensor0SModel 2 ℝ (EuclideanSpace ℝ (Fin 2) × ℝ)))
        ∞ (cylinderTensorGraph a) p ∧ ∀ᶠ q in 𝓝 p, Tendsto (fun n => P n q) atTop (𝓝 (a q)))
    (x : ℕ → S → M)
    (V : (n : ℕ) → (y : S) → TangentSpace Ic (y,(0:ℝ)) → TangentSpace I₃ (x n y))
    (hread : ∀ t ∈ J, ∀ y z (v : Fin 2 → TangentSpace Ic (y,z)), ∀ᶠ n in atTop,
      P n (t,y,z) v = solitonOrbitReading flow (L n) (H n) τ t (c*z) (x n y)
        (V n y (v 0)) (V n y (v 1)))
    (hcenter : ∀ t ∈ J, ∀ y (v : Fin 2 → TangentSpace Ic (y,(0:ℝ))),
      ∃ (U : Set ℝ) (a : ℝ → ℝ), U ∈ 𝓝 t ∧ ContinuousWithinAt a U t ∧
        TendstoUniformlyOn (fun n b => parabolicSolitonTensor flow (L n) (H n) (b-(1-τ))
          (x n y) (vec2 (V n y (v 0)) (V n y (v 1)))) a atTop U) :
    ∃ A : ℝ → CylinderTwoTensor, CylinderJointSmooth A ∧
      (∀ p : ℝ × Cyl, p.1 ∈ J → Tendsto (fun n => P n p) atTop (𝓝 (A p.1 p.2))) ∧
      ∀ t ∈ J, HeightInvariant (A t) := by
  obtain ⟨A,hA,hlim,_⟩ := cylinderTensor_glue_local_limits P hloc
  refine ⟨A,hA,hlim,fun t ht y z v => ?_⟩
  obtain ⟨U,a,hU,ha,hc⟩ := hcenter t ht y v
  have hval (w : ℝ) : A t (y,w) v = a t := by
    have heval := (ContinuousMultilinearMap.apply ℝ
      (fun _ : Fin 2 => TangentSpace Ic (y,w)) ℝ v).continuous
    let e := tensor0SSpaceFiberContinuousLinearEquiv (I := Ic) 2 (y,w)
    have hleft := (heval.tendsto _).comp ((e.continuous.tendsto _).comp (hlim (t,y,w) ht))
    have hright := parabolicSolitonTensor_orbit_limit flow hl hL H τ t (fun n => x n y)
      (fun n => V n y (v 0)) (fun n => V n y (v 1))
      (tendsto_const_nhds (x := c*w)) hU ha hc
    exact tendsto_nhds_unique (hleft.congr' (hread t ht y w v)) hright
  exact (hval z).trans (hval 0).symm

end BryantVerification.Killing
