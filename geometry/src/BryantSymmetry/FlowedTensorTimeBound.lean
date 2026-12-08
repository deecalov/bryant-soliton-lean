import BryantSymmetry.FlowedTensorNormBound

/-! The bound for the norms of the kernel tensors at the flowed images, with its dependence on
the time.

`steady_cgh_tensor_norm_bound_of_levels` (Part 34) bounds the norms by `2B/σ` on a window of
accepted times. The slab bound of Part 32 is `2B/(1 - t)` at the level time `t`, and the
accepted time `t'` of the term `m` is the level time `t = (1 - σ) + t'/c m`,
`c m = (r m/C) R(y m)`:

* **`steady_cgh_tensor_norm_bound_at_times`**: for points `y n` with levels `σ r n` up to a
  constant and ratios `c n ≥ clo > 0` eventually, eventually
  `metricTensorNorm g (H i) (flow.phi (R(y i)⁻¹ t') (Phi.map k x')) ≤
  2B/(1 - ((1 - σ) + t'/c i))` for `x'` in a compact set and `t' ∈ [-clo ((1 - σ) - δ), 0]`.

The bound does not degenerate as `σ → 0` for early level times, which is what the early
bound of the limit needs. The proof is that of Part 34 without its last step. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Riemannian DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.Killing BryantVerification.VectorTransport
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
  PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
local notation "T₂" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- **The bound `2B/(1 - t)` at the level time `t = (1 - σ) + t'/c m` for the norms of the
kernel tensors at the flowed images of a compact set**, for points with levels `σ r n` up to
a constant and ratios `c n = (r n/C) R(y n)` bounded below. -/
theorem steady_cgh_tensor_norm_bound_at_times (h : SteadyNoncollapsed3 g f κ) (p : M)
    {b B C σ k₀ clo δ : ℝ} (hb : 0≤b) (hB : 0≤B) (hC : 0<C) (hσ : σ ∈ Ioo (0:ℝ) 1)
    (hclo : 0 < clo) (hδ : 0 < δ)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (y : ℕ → M)
    (hlev : ∀ n, |shiftedPotential f p (y n) - σ*r n| ≤ k₀)
    (hratio : ∀ᶠ n in atTop, clo ≤ r n/C*metricScalarAt g (y n))
    (H : ℕ → T₂)
    (hH : ∀ n z, shiftedPotential f p z ≤ r n →
      metricTensorNorm g (H n) z ≤ B*r n/shiftedPotential f p z)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p y) P phi)
    (R₀ : SmoothRiemannianMetric I3 P.M) (hR₀ : RiemannianMetricComplete R₀)
    (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) (hconn : ConnectedSpace P.M)
    {K : Set P.M} (hK : IsCompact K) :
    ∀ᶠ m in atTop, ∀ t' ∈ Icc (-(clo*((1-σ)-δ))) 0, ∀ x' ∈ K,
      metricTensorNorm g (H (phi (co.φ m)))
        ((tensorSequenceFlow h).phi ((metricScalarAt g (y (phi (co.φ m))))⁻¹ * t')
          (Phi.map (co.φ m) x')) ≤
        2*B/(1 - ((1-σ) +
          t'/(r (phi (co.φ m))/C*metricScalarAt g (y (phi (co.φ m)))))) := by
  obtain ⟨Bd, hBd, hdist⟩ := steady_cgh_edist_map_le h p y Phi R₀ hR₀ bf hsrc htgt co hconn hK
  have hsc : 0 < Real.sqrt clo := Real.sqrt_pos.mpr hclo
  have hslab := parabolicSolitonTensor_slab_bound_near_level (tensorSequenceFlow h) p hC hb hB
    hσ hid hR hr hp y hlev H hH hδ (show 1-σ < 1 by linarith [hσ.1])
    (show 0 ≤ Bd/Real.sqrt clo by positivity)
  have hidx : Tendsto (fun m => phi (co.φ m)) atTop atTop :=
    hphi.tendsto_atTop.comp co.strictMono.tendsto_atTop
  filter_upwards [hdist, hidx.eventually hslab, hidx.eventually hratio]
    with m hm hsl hci t' ht' x' hx'
  have hρ : 0 < metricScalarAt g (y (phi (co.φ m))) := steady_scalar_positive h _
  have hL : 0 < r (phi (co.φ m))/C := div_pos (hp _) hC
  have hc0 : 0 < r (phi (co.φ m))/C*metricScalarAt g (y (phi (co.φ m))) := mul_pos hL hρ
  have hsρ : 0 < Real.sqrt (metricScalarAt g (y (phi (co.φ m)))) := Real.sqrt_pos.mpr hρ
  have hd : riemannianEDistOf g (y (phi (co.φ m))) (Phi.map (co.φ m) x') ≤
      ENNReal.ofReal (Bd/Real.sqrt clo*Real.sqrt (r (phi (co.φ m))/C)) := by
    have h1 := hm x' hx'
    have h2 : riemannianEDistOf g (y (phi (co.φ m))) (Phi.map (co.φ m) x') ≤
        ENNReal.ofReal (Bd/Real.sqrt (metricScalarAt g (y (phi (co.φ m))))) := by
      rw [div_eq_inv_mul, ENNReal.ofReal_mul (inv_nonneg.mpr hsρ.le),
        ENNReal.ofReal_inv_of_pos hsρ]
      exact (ENNReal.mul_le_iff_le_inv (ENNReal.ofReal_pos.mpr hsρ).ne'
        ENNReal.ofReal_ne_top).mp h1
    refine h2.trans (ENNReal.ofReal_le_ofReal ?_)
    have h3 : Real.sqrt clo ≤ Real.sqrt (r (phi (co.φ m))/C) *
        Real.sqrt (metricScalarAt g (y (phi (co.φ m)))) := by
      rw [← Real.sqrt_mul hL.le]
      exact Real.sqrt_le_sqrt hci
    rw [div_le_iff₀ hsρ]
    calc Bd = Bd/Real.sqrt clo * Real.sqrt clo := by field_simp
      _ ≤ Bd/Real.sqrt clo * (Real.sqrt (r (phi (co.φ m))/C) *
          Real.sqrt (metricScalarAt g (y (phi (co.φ m))))) :=
        mul_le_mul_of_nonneg_left h3 (by positivity)
      _ = Bd/Real.sqrt clo * Real.sqrt (r (phi (co.φ m))/C) *
          Real.sqrt (metricScalarAt g (y (phi (co.φ m)))) := by ring
  have htle : (1-σ) + t'/(r (phi (co.φ m))/C*metricScalarAt g (y (phi (co.φ m)))) ≤ 1-σ := by
    have h1 := div_nonpos_of_nonpos_of_nonneg ht'.2 hc0.le
    linarith
  have htge : δ ≤ (1-σ) + t'/(r (phi (co.φ m))/C*metricScalarAt g (y (phi (co.φ m)))) := by
    have h1 : -((1-σ)-δ) ≤ t'/clo := by
      rw [le_div_iff₀ hclo]
      linarith [ht'.1]
    have h2 : t'/clo ≤ t'/(r (phi (co.φ m))/C*metricScalarAt g (y (phi (co.φ m)))) := by
      rw [div_le_div_iff₀ hclo hc0]
      nlinarith [ht'.2, hci]
    linarith
  have hs := hsl _ ⟨htge, htle⟩ (Phi.map (co.φ m) x') hd
  rw [parabolicSolitonTensor_norm (tensorSequenceFlow h) hL] at hs
  have htime : r (phi (co.φ m))/C*((1-σ) +
      t'/(r (phi (co.φ m))/C*metricScalarAt g (y (phi (co.φ m)))) - (1-σ)) =
      (metricScalarAt g (y (phi (co.φ m))))⁻¹ * t' := by
    rw [add_sub_cancel_left, mul_div_assoc', mul_div_mul_left _ _ hL.ne', div_eq_inv_mul]
  rw [htime] at hs
  exact hs

end BryantVerification.TensorChart
