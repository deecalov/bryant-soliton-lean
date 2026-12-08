import BryantSymmetry.SolitonTensorBaseTime
import BryantSymmetry.TensorFamilySmooth

/-! The parabolic soliton tensors on the source domains of the accepted
Cheeger–Gromov–Hamilton maps.

The accepted sequence `steadyNormalizedSeq h p x` is the steady flow in the Euclidean charts,
rescaled by the scalar curvature at `x i` and pointed at `x i`; its metric at the time `t` is
`scaleMetric r⁻¹ (flow (r t))` with `r = R(x i)⁻¹`. As for the vector fields
(`steadyNativeVector`, `steady_cgh_vector_PDE`), the tensor with the same parabolic scale is
transported:

* `steadyNativeTensor h r H t`: `parabolicSolitonTensor (tensorSequenceFlow h) r H t` in the
  Euclidean charts;
* `tensorSequenceFlow_solution`, `tensorSequenceFlow_native_metric`: the flow of Part 20 has
  the metrics of the flow used by the accepted sequence;
* `steadyNativeTensor_heat_family`: the tensor heat equation in the Euclidean charts, for
  `H` in the kernel of the drift operator;
* **`steady_cgh_tensor_PDE`**: the transported tensors
  `cghSupTensor Phi k (steadyNativeTensor h r (H k) t)` solve the tensor heat equation of
  the source metrics `supMetric (sourceMetric Phi hsrc htgt k t)` at every time;
* **`steady_cgh_tensor_norm`**: their norms are the norms of `H k` at the flowed image
  points;
* `steady_cgh_tensor_symm`: they are symmetric when `H k` is;
* `steadyCGHTensor_frame_contMDiffAt`: on two coordinate vector fields of a chart of the
  source domain they are smooth functions of the time and the point;
* **`steady_cgh_tensor_component_smooth`**: their components in a chart are smooth functions
  on space-time over the chart — the hypothesis `hsm` of
  `tensorComponent_jet_bounds_transfer` (Part 30). -/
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
open BryantVerification.CGHCoordinates
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "J" => Fin 3 × Fin 3
local notation "e" => localModelBasis
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}
local notation "T₂" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2

section Native
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- The parabolic soliton tensor of Part 20 in the Euclidean charts. -/
def steadyNativeTensor (h : SteadyNoncollapsed3 g f κ) (r : ℝ) (H : T₂) (t : ℝ) :
    Tensor0SField (I := I3) (M := M) (n := ∞) 2 :=
  pullbackTensor02FieldCross (r17ThreeEquiv M) (parabolicSolitonTensor (tensorSequenceFlow h) r H t)

omit [SigmaCompactSpace M] in
private theorem reindex_solution {g' : SmoothRiemannianMetric (model 3) M}
    {f' : C^∞⟮model 3,M;ℝ⟯} (hg : g' = g) (hf : f' = f) (F : EternalRicciFlow g' f') :
    (show EternalRicciFlow g f by rwa [hg,hf] at F).solution = F.solution := by
  subst g; subst f; rfl

/-- The flow of Part 20 has the solution of the flow conjugated from the Euclidean charts. -/
theorem tensorSequenceFlow_solution (h : SteadyNoncollapsed3 g f κ) :
    (tensorSequenceFlow h).solution = (compatibleSteadyFlow h).solution :=
  reindex_solution compatibleSteadyMetric_eq compatibleSteadyPotential_eq (compatibleSteadyFlow h)

/-- The normalized metrics of the flow of Part 20 in the Euclidean charts. -/
theorem tensorSequenceFlow_native_metric (h : SteadyNoncollapsed3 g f κ) (r : ℝ) (hr : 0 < r)
    (t : ℝ) :
    Diffeomorph.pullbackMetricCross (normalizedSolitonMetric (tensorSequenceFlow h) r hr t)
        (r17ThreeEquiv M) =
      scaleMetric r⁻¹ (inv_pos.mpr hr) ((r17ThreeFlow h).solution.base.metric (r*t)) := by
  rw [← compatibleSteadyFlow_metric h r hr t]
  unfold normalizedSolitonMetric
  rw [tensorSequenceFlow_solution]

/-- **The tensor heat equation of the soliton tensor in the Euclidean charts.** -/
theorem steadyNativeTensor_heat_family (h : SteadyNoncollapsed3 g f κ) (H : T₂)
    (hH : tensorDriftField g f H = 0) (r : ℝ) (hr : 0 < r) (t : ℝ) (x : M)
    (v w : TangentSpace I3 x) :
    HasDerivAt (fun s => steadyNativeTensor h r H s x (vec2 v w))
      (tensorLichnerowiczGen
        (scaleMetric r⁻¹ (inv_pos.mpr hr) ((r17ThreeFlow h).solution.base.metric (r*t)))
        (steadyNativeTensor h r H t) x v w) t := by
  have hh := tensor_heat_pullbackCross
    (fun s => normalizedSolitonMetric (tensorSequenceFlow h) r hr s)
    (fun s => parabolicSolitonTensor (tensorSequenceFlow h) r H s) (r17ThreeEquiv M)
    (t := t) (x := x)
    (fun v w => parabolicSolitonTensor_heat (tensorSequenceFlow h) h.steady H hH hr t _ v w) v w
  rwa [tensorSequenceFlow_native_metric] at hh

/-- The norm of the soliton tensor in the Euclidean charts. -/
theorem steadyNativeTensor_norm (h : SteadyNoncollapsed3 g f κ) (H : T₂) (r : ℝ) (hr : 0 < r)
    (t : ℝ) (x : M) :
    metricTensorNorm
        (scaleMetric r⁻¹ (inv_pos.mpr hr) ((r17ThreeFlow h).solution.base.metric (r*t)))
        (steadyNativeTensor h r H t) x =
      metricTensorNorm g H ((tensorSequenceFlow h).phi (r*t) x) := by
  rw [← tensorSequenceFlow_native_metric h r hr t]
  unfold steadyNativeTensor
  rw [metricTensorNorm_pullbackCross, parabolicSolitonTensor_norm (tensorSequenceFlow h) hr]
  rfl

/-- The value of the soliton tensor in the Euclidean charts on two vectors. -/
theorem steadyNativeTensor_apply (h : SteadyNoncollapsed3 g f κ) (r : ℝ) (H : T₂) (t : ℝ)
    (x : M) (v w : TangentSpace I3 x) :
    steadyNativeTensor h r H t x (vec2 v w) =
      r⁻¹ * H ((tensorSequenceFlow h).phi (r*t) x)
        (vec2 (mfderiv (model 3) (model 3) ((tensorSequenceFlow h).phi (r*t)) x
            (mfderiv I3 (model 3) (r17ThreeEquiv M) x v))
          (mfderiv (model 3) (model 3) ((tensorSequenceFlow h).phi (r*t)) x
            (mfderiv I3 (model 3) (r17ThreeEquiv M) x w))) := by
  unfold steadyNativeTensor parabolicSolitonTensor
  rw [pullbackTensorCross_pair]
  change r⁻¹ * pullbackTensor02FieldCross ((tensorSequenceFlow h).phi (r*t)) H _ (vec2 _ _) = _
  rw [pullbackTensorCross_pair]
  rfl

/-- The soliton tensor in the Euclidean charts is symmetric when the tensor is. -/
theorem steadyNativeTensor_symm (h : SteadyNoncollapsed3 g f κ) (H : T₂)
    (hH : ∀ (y : M) (v w : TangentSpace (model 3) y), H y (vec2 v w) = H y (vec2 w v))
    (r t : ℝ) (x : M) (v w : TangentSpace I3 x) :
    steadyNativeTensor h r H t x (vec2 v w) = steadyNativeTensor h r H t x (vec2 w v) := by
  rw [steadyNativeTensor_apply, steadyNativeTensor_apply, hH]

/-- **The soliton tensor in the Euclidean charts evaluated on two smooth maps into the
tangent bundle, at smoothly varying times, is a smooth function.** -/
theorem steadyNativeTensor_eval_contMDiffAt (h : SteadyNoncollapsed3 g f κ) (H : T₂) (r : ℝ)
    {EP HP P' : Type*} [NormedAddCommGroup EP] [NormedSpace ℝ EP] [TopologicalSpace HP]
    {IP : ModelWithCorners ℝ EP HP} [TopologicalSpace P'] [ChartedSpace HP P']
    [IsManifold IP 1 P'] {τ : P' → ℝ} {b : P' → M}
    {ξ η : (q : P') → TangentSpace I3 (b q)} {q₀ : P'}
    (hτ : ContMDiffAt IP 𝓘(ℝ, ℝ) ∞ τ q₀)
    (hξ : ContMDiffAt IP I3.tangent ∞ (fun q => (⟨b q, ξ q⟩ : TangentBundle I3 M)) q₀)
    (hη : ContMDiffAt IP I3.tangent ∞ (fun q => (⟨b q, η q⟩ : TangentBundle I3 M)) q₀) :
    ContMDiffAt IP 𝓘(ℝ, ℝ) ∞
      (fun q => steadyNativeTensor h r H (τ q) (b q) (vec2 (ξ q) (η q))) q₀ := by
  have hstage : ∀ ζ : (q : P') → TangentSpace I3 (b q),
      ContMDiffAt IP I3.tangent ∞ (fun q => (⟨b q, ζ q⟩ : TangentBundle I3 M)) q₀ →
      ContMDiffAt IP (model 3).tangent ∞
        (fun q => (⟨(tensorSequenceFlow h).phi (r*τ q) (b q),
          mfderiv (model 3) (model 3) ((tensorSequenceFlow h).phi (r*τ q)) (b q)
            (mfderiv I3 (model 3) (r17ThreeEquiv M) (b q) (ζ q))⟩ :
          TangentBundle (model 3) M)) q₀ := by
    intro ζ hζ
    have h4 := tangentFixed_contMDiffAt (r17ThreeEquiv M).contMDiff hζ
    exact tangentFamily_contMDiffAt (Φ := fun s => ((tensorSequenceFlow h).phi s : M → M))
      (τ := fun q : P' => r*τ q)
      ((tensorSequenceFlow h).phi_smooth _) (contMDiffAt_const.mul hτ) h4
  have hev := (contMDiffAt_const (c := r⁻¹)).mul
    (tensor_eval_contMDiffAt H (hstage ξ hξ) (hstage η hη))
  refine hev.congr_of_eventuallyEq (Eventually.of_forall fun q => ?_)
  exact steadyNativeTensor_apply h r H (τ q) (b q) (ξ q) (η q)

end Native

section CGH
attribute [local instance] cghSupCharted cghSup_isManifold
variable (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
  (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)

/-- **The transported soliton tensors solve the tensor heat equation of the source
metrics.** -/
theorem steady_cgh_tensor_PDE (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (H : ℕ → T₂) (hH : ∀ k, tensorDriftField g f (H k) = 0) (k : ℕ) (t : ℝ)
    (z : SourceDomain Phi k) (v w : TangentSpace (model 3) z) :
    let r := (metricScalarAt g (x (phi k)))⁻¹
    HasDerivAt (fun s => cghSupTensor Phi k (steadyNativeTensor (M := M) h r (H k) s) z (vec2 v w))
      (tensorLichnerowiczAt (supMetric (sourceMetric Phi hsrc htgt k t))
        (cghSupTensor Phi k (steadyNativeTensor (M := M) h r (H k) t)) z v w) t := by
  dsimp only
  rw [← steadyPointed_scalar h p (x (phi k))]
  apply cghSupTensor_heat_family Phi hsrc htgt k
  intro v w
  rw [steadyNormalizedSeq_metric_all_time]
  have hh := steadyNativeTensor_heat_family h (H k) (hH k) _
    (inv_pos.mpr (steadyPointed_scalar_pos h p (x (phi k)))) t (Phi.map k (z : P.M)) v w
  simp only [inv_inv] at hh
  exact hh

/-- **The norms of the transported soliton tensors.** -/
theorem steady_cgh_tensor_norm (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (H : T₂) (k : ℕ) (t : ℝ) (z : SourceDomain Phi k) :
    let r := (metricScalarAt g (x (phi k)))⁻¹
    metricTensorNorm (supMetric (sourceMetric Phi hsrc htgt k t))
        (cghSupTensor Phi k (steadyNativeTensor (M := M) h r H t)) z =
      metricTensorNorm g H ((tensorSequenceFlow h).phi (r*t) (Phi.map k (z : P.M))) := by
  dsimp only
  rw [← steadyPointed_scalar h p (x (phi k)), cghSupTensor_norm,
    steadyNormalizedSeq_metric_all_time]
  have hh := steadyNativeTensor_norm h H _
    (inv_pos.mpr (steadyPointed_scalar_pos h p (x (phi k)))) t (Phi.map k (z : P.M))
  simp only [inv_inv] at hh
  exact hh

/-- The transported soliton tensors are symmetric when the tensor is. -/
theorem steady_cgh_tensor_symm (H : T₂) (hH : ∀ (y : M) (v w : TangentSpace (model 3) y),
      H y (vec2 v w) = H y (vec2 w v)) (r : ℝ) (k : ℕ) (t : ℝ)
    (z : SourceDomain Phi k) (v w : TangentSpace (model 3) z) :
    cghSupTensor Phi k (steadyNativeTensor (M := M) h r H t) z (vec2 v w) =
      cghSupTensor Phi k (steadyNativeTensor (M := M) h r H t) z (vec2 w v) :=
  cghSupTensor_symm Phi k _ (steadyNativeTensor_symm (M := M) h H hH r t) z v w

private local instance sourceSupC1 (k : ℕ) : IsManifold (model 3) 1 (SourceDomain Phi k) :=
  IsManifold.of_le (n := ∞) (by decide)

/-- **The transported soliton tensors on two coordinate vector fields are smooth functions of
the time and the point.** -/
theorem steadyCGHTensor_frame_contMDiffAt (k : ℕ) (H : T₂) (r : ℝ) (β : SourceDomain Phi k)
    (a b : Model 3) {q₀ : ℝ × SourceDomain Phi k}
    (hq₀ : q₀.2 ∈ (trivializationAt (Model 3)
      (TangentSpace (model 3) : SourceDomain Phi k → Type _) β).baseSet) :
    ContMDiffAt (𝓘(ℝ, ℝ).prod (model 3)) 𝓘(ℝ, ℝ) ∞
      (fun q : ℝ × SourceDomain Phi k =>
        cghSupTensor Phi k (steadyNativeTensor (M := M) h r H q.1) q.2
          (vec2 (trivFromE (model 3) β q.2 a) (trivFromE (model 3) β q.2 b))) q₀ := by
  have hstage : ∀ c : Model 3, ContMDiffAt (𝓘(ℝ, ℝ).prod (model 3)) I3.tangent ∞
      (fun q : ℝ × SourceDomain Phi k =>
        (⟨Phi.map k (q.2 : P.M),
          mfderiv I3 I3 (sourceTargetDiff Phi k) q.2
            (mfderiv (model 3) I3 (cghSupEquiv (SourceDomain Phi k)) q.2
              (trivFromE (model 3) β q.2 c))⟩ :
          TangentBundle I3 ((steadyNormalizedSeq h p x).term (phi k)).M)) q₀ := by
    intro c
    have h0 : ContMDiffAt (𝓘(ℝ, ℝ).prod (model 3)) (model 3).tangent ∞
        (fun q : ℝ × SourceDomain Phi k =>
          (⟨q.2, trivFromE (model 3) β q.2 c⟩ : TangentBundle (model 3) (SourceDomain Phi k)))
        q₀ :=
      (frameField_contMDiffAt β c hq₀).comp q₀ contMDiffAt_snd
    have h1 := tangentFixed_contMDiffAt (cghSupEquiv (SourceDomain Phi k)).contMDiff h0
    have h2 := tangentFixed_contMDiffAt (sourceTargetDiff Phi k).contMDiff h1
    have h3 := tangentFixed_contMDiffAt
      (contMDiff_subtype_val (I := I3) (U := targetOpen Phi k) (n := ∞)) h2
    simp only [mfderiv_subtype_val_apply] at h3
    exact h3
  have hev := steadyNativeTensor_eval_contMDiffAt (M := M) h H r
    (τ := fun q : ℝ × SourceDomain Phi k => q.1) contMDiffAt_fst (hstage a) (hstage b)
  refine hev.congr_of_eventuallyEq (Eventually.of_forall fun q => ?_)
  exact cghSupTensor_apply Phi k _ q.2 _ _

/-- **The components of the transported soliton tensors in a chart of the source domain are
smooth functions on space-time over the chart.** -/
theorem steady_cgh_tensor_component_smooth (k : ℕ) (H : T₂) (r : ℝ) (β : SourceDomain Phi k)
    {U : Set ST3} (hU : ∀ z ∈ U, (stCoord z).2 ∈ (extChartAt (model 3) β).target) (ab : J) :
    ContDiffOn ℝ ∞ (tensorComponent β
      (fun t => cghSupTensor Phi k (steadyNativeTensor (M := M) h r H t)) ab) U := by
  apply lift_contDiffOn_of_contDiffAt
  intro z hz
  have hy := hU z hz
  have hsrc : (extChartAt (model 3) β).symm (stCoord z).2 ∈
      (trivializationAt (Model 3) (TangentSpace (model 3) : SourceDomain Phi k → Type _)
        β).baseSet := by
    have h1 := (extChartAt (model 3) β).map_target hy
    rwa [extChartAt_source] at h1
  have hQ := steadyCGHTensor_frame_contMDiffAt h p x Phi k H r β (e ab.1) (e ab.2)
    (q₀ := ((stCoord z).1, (extChartAt (model 3) β).symm (stCoord z).2)) hsrc
  have hg : ContMDiffAt 𝓘(ℝ, ℝ × Model 3) (𝓘(ℝ, ℝ).prod (model 3)) ∞
      (fun w : ℝ × Model 3 => (w.1, (extChartAt (model 3) β).symm w.2)) (stCoord z) :=
    ((ContinuousLinearMap.fst ℝ ℝ (Model 3)).contMDiff.contMDiffAt).prodMk
      (((contMDiffOn_extChartAt_symm β).contMDiffAt
        ((isOpen_extChartAt_target β).mem_nhds hy)).comp (stCoord z)
        ((ContinuousLinearMap.snd ℝ ℝ (Model 3)).contMDiff.contMDiffAt))
  have hF := hQ.comp (stCoord z) hg
  refine (contMDiffAt_iff_contDiffAt.mp hF).congr_of_eventuallyEq
    (Eventually.of_forall fun w => ?_)
  exact chartMatrix_eq_vec2 β _ w.2 ab.1 ab.2

end CGH

end BryantVerification.TensorChart
