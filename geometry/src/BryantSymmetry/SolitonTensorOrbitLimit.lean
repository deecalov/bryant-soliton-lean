import BryantSymmetry.SolitonTensorAxialShift
import BryantSymmetry.CylinderTensorRestriction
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

omit [SigmaCompactSpace M] in
/-- On a central-sphere probe, all heights are sampled along one actual soliton
orbit. These evaluations converge even when the height varies with the index. -/
theorem parabolicSolitonTensor_orbit_limit (flow : EternalRicciFlow g f)
    {L : ℕ → ℝ} (hl : ∀ n, 0 < L n) (hL : Tendsto L atTop atTop)
    (H : ℕ → T₂) (τ t : ℝ) (x : ℕ → M)
    (v w : (n : ℕ) → TangentSpace I₃ (x n))
    {s : ℕ → ℝ} {z : ℝ} (hz : Tendsto s atTop (𝓝 z))
    {U : Set ℝ} (ht : U ∈ 𝓝 t) {a : ℝ → ℝ} (ha : ContinuousWithinAt a U t)
    (hc : TendstoUniformlyOn (fun n b =>
      parabolicSolitonTensor flow (L n) (H n) (b-(1-τ)) (x n) (vec2 (v n) (w n))) a atTop U) :
    let φ := fun n => flow.phi (Real.sqrt (L n)*s n)
    Tendsto (fun n => parabolicSolitonTensor flow (L n) (H n) (t-(1-τ)) (φ n (x n))
      (vec2 (mfderiv I₃ I₃ (φ n) (x n) (v n)) (mfderiv I₃ I₃ (φ n) (x n) (w n))))
      atTop (𝓝 (a t)) := by
  intro φ
  have hzero : Tendsto (fun n => s n/Real.sqrt (L n)) atTop (𝓝 0) := by
    simpa [div_eq_mul_inv] using hz.mul (tendsto_inv_atTop_zero.comp (Real.tendsto_sqrt_atTop.comp hL))
  have htime : Tendsto (fun n => t+s n/Real.sqrt (L n)) atTop (𝓝 t) := by
    simpa using tendsto_const_nhds.add hzero
  refine (hc.tendsto_comp ha (tendsto_nhdsWithin_iff.mpr ⟨htime,htime.eventually_mem ht⟩)).congr ?_
  intro n
  have he := congrArg (fun B : T₂ => B (x n) (vec2 (v n) (w n)))
    (parabolicSolitonTensor_axialScale flow (hl n) (H n) t τ (s n))
  change pullbackTensor02FieldCross (φ n) _ _ _ = _ at he
  rw [pullbackTensor_pair] at he
  exact he.symm

local notation "S" => SpatialNeckSphere
local notation "Ic" => SpatialNeckCylinderModel

omit [SigmaCompactSpace M] in
/-- In orbit coordinates the two convergence statements are evaluations of the
same sequence of tensors. Only central evaluations require uniformity in time. -/
theorem parabolicSolitonTensor_heightInvariant (flow : EternalRicciFlow g f)
    {L : ℕ → ℝ} (hl : ∀ n, 0 < L n) (hL : Tendsto L atTop atTop)
    (H : ℕ → T₂) (τ t c : ℝ) (A : ℝ → CylinderCov 2)
    (x : ℕ → S → M)
    (V : (n : ℕ) → (y : S) → TangentSpace Ic (y,0) → TangentSpace I₃ (x n y))
    {U : Set ℝ} (ht : U ∈ 𝓝 t)
    (hcont : ∀ y (v : Fin 2 → TangentSpace Ic (y,0)),
      ContinuousWithinAt (fun b => A b (y,0) v) U t)
    (hcentral : ∀ y (v : Fin 2 → TangentSpace Ic (y,0)), TendstoUniformlyOn (fun n b =>
      parabolicSolitonTensor flow (L n) (H n) (b-(1-τ)) (x n y)
        (vec2 (V n y (v 0)) (V n y (v 1)))) (fun b => A b (y,0) v) atTop U)
    (horbit : ∀ y z (v : Fin 2 → TangentSpace Ic (y,z)),
      let φ := fun n => flow.phi (Real.sqrt (L n)*(c*z))
      Tendsto (fun n => parabolicSolitonTensor flow (L n) (H n) (t-(1-τ)) (φ n (x n y))
        (vec2 (mfderiv I₃ I₃ (φ n) (x n y) (V n y (v 0)))
          (mfderiv I₃ I₃ (φ n) (x n y) (V n y (v 1))))) atTop (𝓝 (A t (y,z) v))) :
    HeightInvariant (A t) := by
  intro y z v
  exact tendsto_nhds_unique (horbit y z v)
    (parabolicSolitonTensor_orbit_limit flow hl hL H τ t (fun n => x n y)
      (fun n => V n y (v 0)) (fun n => V n y (v 1)) (tendsto_const_nhds (x := c*z))
      ht (hcont y v) (hcentral y v))

end BryantVerification.Killing
