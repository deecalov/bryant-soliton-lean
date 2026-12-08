import BryantSymmetry.FlowedLimitTensor
import BryantSymmetry.ScalarPotentialLimit

/-! The limit tensor field at the flowed marked points, with the value of the ratio.

In `flowed_cgh_limit_tensor` (Part 36) the ratio `c` of the normalization by the level and the
normalization by the scalar curvature is the limit of `(r/C) R(y)` along a subsequence, known
only between two bounds. By `flowed_points_ratio_tendsto` (`R u → C` at infinity) it is

    c = 1/(1 - Tend).

* `flowed_ratio_limit_eq`: every limit of the ratios at the flowed marked points along a
  subsequence is `1/(1 - Tend)`;
* **`flowed_cgh_limit_tensor_level`**: the statement of `flowed_cgh_limit_tensor` with
  `c = 1/(1 - Tend)`: the accepted times are `(-(1/(1 - Tend)) Tend, 0)`, the accepted time
  `t` is the level time `s = Tend + t/(1/(1 - Tend)) = Tend + (1 - Tend) t`, and the bound is
  `2B/(1 - s)`. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport BryantVerification.Killing
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
open BryantVerification.CGHCoordinates BryantVerification.CylinderTensor
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "J" => Fin 3 × Fin 3
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- **Every subsequential limit of the ratios at the flowed marked points is
`1/(1 - Tend)`.** -/
theorem flowed_ratio_limit_eq (h : SteadyNoncollapsed3 g f κ) (p : M)
    {a b C τ Tend : ℝ} (ha : 0<a) (hb : 0≤b) (hC : 0<C) (hτ : τ ∈ Ioo (0:ℝ) 1)
    (hT : Tend ∈ Ico (0:ℝ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hRl : ∀ z, a/shiftedPotential f p z ≤ metricScalarAt g z)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (q : ℕ → M)
    (hq : ∀ n, shiftedPotential f p (q n) = τ*r n) {ν : ℕ → ℕ} (hν : StrictMono ν) {c : ℝ}
    (hratio : Tendsto (fun n => r (ν n)/C*metricScalarAt g
      (flowedMarkedPoints h r q C τ Tend ν n)) atTop (𝓝 c)) :
    c = 1/(1-Tend) := by
  have h2 : Tendsto (fun n => r (ν n)/C*metricScalarAt g
      (flowedMarkedPoints h r q C τ Tend ν n)) atTop (𝓝 (1/(1-Tend))) :=
    (flowed_points_ratio_tendsto h (tensorSequenceFlow h) p ha hb hC hτ hT hid hRl hR hr hp
      q hq).comp hν.tendsto_atTop
  exact tendsto_nhds_unique hratio h2

/-- **The limit tensor field at the flowed marked points of the sequence of Part 20, with the
ratio `c = 1/(1 - Tend)`.** -/
theorem flowed_cgh_limit_tensor_level (h : SteadyNoncollapsed3 g f κ) (p : M)
    {a b B C τ Tend : ℝ} (ha : 0<a) (hb : 0≤b) (hB : 0≤B) (hC : 0<C) (hτ : τ ∈ Ioo (0:ℝ) 1)
    (hT : Tend ∈ Ioo (0:ℝ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hRl : ∀ z, a/shiftedPotential f p z ≤ metricScalarAt g z)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (q : ℕ → M)
    (hq : ∀ n, shiftedPotential f p (q n) = τ*r n)
    (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hH : ∀ n z, shiftedPotential f p z ≤ r n →
      metricTensorNorm g (H n) z ≤ B*r n/shiftedPotential f p z)
    (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
    (hsym : ∀ (n : ℕ) (z : M) (v w : TangentSpace (model 3) z),
      H n z (vec2 v w) = H n z (vec2 w v)) :
    ∃ (ν : ℕ → ℕ), StrictMono ν ∧
      Tendsto (fun n => r (ν n)/C*metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν n))
        atTop (𝓝 (1/(1-Tend))) ∧
      ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps (steadyNormalizedSeq h p (flowedMarkedPoints h r q C τ Tend ν))
            P phi)
        (R₀ : SmoothRiemannianMetric I3 P.M), RiemannianMetricComplete R₀ ∧
        ∃ (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi)
          (htgt : TargetIsSigmaCompact Phi)
          (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt),
          ConnectedSpace P.M ∧
          (∀ t : ℝ, t ≤ 0 → MetricComplete
            ({ P with metric := co.gInf t } : PointedRiemannianManifold I3)) ∧
          (∃ (mark : SpatialNeckSphere)
            (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M),
            e (mark, 0) = P.basepoint ∧
            ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
              scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num))) ∧
          ∃ (W : ℕ → CGHTensorWindow co (-(1/(1-Tend)*Tend))) (s : ℕ → ℕ)
            (A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2), StrictMono s ∧
            (∀ x : P.M, ∃ i, x ∈ (extChartAt (model 3) (W i).α).source ∧
              ∀ z : ST3, (stCoord z).1 ∈ Ioo (-(1/(1-Tend)*Tend)) (0:ℝ) →
                (stCoord z).2 = extChartAt (model 3) (W i).α x → z ∈ (W i).U) ∧
            (∀ i ab, ContDiffOn ℝ ∞ (tensorComponent (W i).α A ab) (W i).U ∧
              MapCInfConvergenceOnCompacts (W i).U
                (fun k => windowComponent h p (flowedMarkedPoints h r q C τ Tend ν) co (W i)
                  (fun n => H (ν n)) (s k) ab)
                (tensorComponent (W i).α A ab)) ∧
            (∀ x : ℝ × P.M, x.1 ∈ Ioo (-(1/(1-Tend)*Tend)) (0:ℝ) →
              ContMDiffAt (𝓘(ℝ, ℝ).prod (model 3))
                ((model 3).prod 𝓘(ℝ, Tensor0SModel 2 ℝ (Model 3))) ∞
                (fun x : ℝ × P.M => TotalSpace.mk' (Tensor0SModel 2 ℝ (Model 3))
                  (E := fun x : P.M => Tensor0SSpace 2 (model 3) x) x.2 (A x.1 x.2)) x) ∧
            (∀ t ∈ Ioo (-(1/(1-Tend)*Tend)) (0:ℝ), ∀ (x : P.M) (v w : Model 3),
              Tendsto (fun k => dataReading h p (flowedMarkedPoints h r q C τ Tend ν) Phi
                  (fun n => H (ν n)) (co.φ (s k)) t x v w) atTop (𝓝 (A t x (vec2 v w))) ∧
                A t x (vec2 v w) = A t x (vec2 w v) ∧
                HasDerivAt (fun τ' => A τ' x (vec2 v w))
                  (tensorLichnerowiczAt (supMetric (co.gInf t)) (A t) x v w) t) ∧
            ∀ t ∈ Ioo (-(1/(1-Tend)*Tend)) (0:ℝ), ∀ x : P.M,
              Tendsto (fun k => metricTensorNorm g (H (ν (phi (co.φ (s k)))))
                  ((tensorSequenceFlow h).phi
                    ((metricScalarAt g
                      (flowedMarkedPoints h r q C τ Tend ν (phi (co.φ (s k)))))⁻¹ * t)
                    (Phi.map (co.φ (s k)) x))) atTop
                (𝓝 (metricTensorNorm (supMetric (co.gInf t)) (A t) x)) ∧
              metricTensorNorm (supMetric (co.gInf t)) (A t) x ≤
                2*B/(1 - (Tend + t/(1/(1-Tend)))) := by
  obtain ⟨ν, c, hν, -, -, hratio, hrest⟩ := flowed_cgh_limit_tensor h p ha hb hB hC hτ hT hid
    hRl hR hr hp q hq H hH hH0 hsym
  have hc : c = 1/(1-Tend) := flowed_ratio_limit_eq h p ha hb hC hτ ⟨hT.1.le, hT.2⟩ hid hRl hR
    hr hp q hq hν hratio
  subst hc
  exact ⟨ν, hν, hratio, hrest⟩

end BryantVerification.TensorChart
