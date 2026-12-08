import BryantSymmetry.FlowedPointsLimit
import BryantSymmetry.SteadyCGHFields
import DifferentialGeometry.Geometry.Flow.RicciFlow.Compactness.Fields.PointedDistanceBounds

/-! The bound for the norms of the kernel tensors at the flowed images of compact sets of the
limit manifold.

The hypothesis of `steady_cgh_tensor_jet_bounds` (Part 33) asks for a bound of
`metricTensorNorm g (H i) (flow.phi (R(y i)⁻¹ t') (Phi.map k x'))` for `x'` in a compact subset
of the limit manifold and negative accepted times `t'`. The slab bound of Part 32
(`parabolicSolitonTensor_slab_bound_near_level`) bounds `metricTensorNorm g (H i)` at
`flow.phi ((r i/C)(t - (1 - σ))) x` for `x` in the `g`-ball of radius `D √(r i/C)` around
`y i`. The two are matched by:

* `halfLine_edist_map_zero_le_on_compact`: for half-line data over a complete reference
  metric on a connected limit, the distance at the time zero from the base point of the term
  to the image of a compact set under the maps is eventually bounded (the library theorem
  `FlowMetricConvergenceData.exists_eventually_edist_map_le_on_compact` on the window
  `[-1, 0]`);
* `steadyNormalizedSeq_edist_zero`: the distance of the `i`-th term of the accepted sequence
  at the time zero is `√R(x i)` times the distance of `g`;
* `steady_cgh_edist_map_le`: hence `√R(x i) d_g(x i, Phi.map k x') ≤ B` eventually;
* **`steady_cgh_tensor_norm_bound_of_levels`**: for points `y n` with levels `σ r n` up to a
  constant and ratios `(r n/C) R(y n) ≥ clo > 0` eventually, tensors with
  `|H n| ≤ B r n/u` on `{u ≤ r n}`, and half-line data of `steadyNormalizedSeq h p y`:
  eventually `metricTensorNorm g (H i) (flow.phi (R(y i)⁻¹ t') (Phi.map k x')) ≤ 2B/σ` for
  `x'` in a compact set and `t' ∈ [-clo ((1 - σ) - δ), 0]` (the level time is
  `t = (1 - σ) + t'/c i ∈ [δ, 1 - σ]`, `c i = (r i/C) R(y i)`, and the radius is
  `B/√clo`);
* `flowed_points_limit_data`: the accepted data at the flowed marked points together with
  the completeness of the reference metric (`steady_normalized_metric_extensions` and
  `steady_halfLine_limit_cylinder`). -/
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

/-- **The distance at the time zero from the base point of the term to the image of a compact
set is eventually bounded.** -/
theorem halfLine_edist_map_zero_le_on_compact {X : PointedFlowSeq.{u,0,0} (I := I3)}
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi)
    (R : SmoothRiemannianMetric I3 P.M) (hR : RiemannianMetricComplete R)
    (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt) (hD : X.D = ancientTimeInterval)
    (hconn : ConnectedSpace P.M) {K : Set P.M} (hK : IsCompact K) :
    ∃ B : ℝ, 0 < B ∧ ∀ᶠ k in atTop, ∀ x ∈ K,
      riemannianEDistOf ((X.term (phi (co.φ k))).S.base.metric 0)
        (X.term (phi (co.φ k))).basepoint (Phi.map (co.φ k) x) ≤ ENNReal.ofReal B := by
  have : ConnectedSpace P.M := hconn
  have : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hcarrier : X.D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hg := co.metricSmooth Phi hcarrier hreg
  have hsub : Icc (-((1:ℕ):ℝ)) 0 ⊆ X.D.carrier := by
    rw [hcarrier]
    exact Icc_subset_Iic_self
  obtain ⟨B, hB, N, hN⟩ :=
    (HalfLineMetricConvergenceData.atWindow Phi co 1).exists_eventually_edist_map_le_on_compact
      Phi R hR bf hsrc htgt (metricTensor_cont_restrict_of_metricFamilySmoothOn co.gInf hg hsub)
      hK
  exact ⟨B, hB, eventually_atTop.mpr ⟨N, fun k hk x hx =>
    hN k hk 0 ⟨by norm_num, le_rfl⟩ x hx⟩⟩

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
local notation "T₂" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- The distance of a term of the accepted sequence at the time zero. -/
theorem steadyNormalizedSeq_edist_zero (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    (i : ℕ) (y z : M) :
    riemannianEDistOf (((steadyNormalizedSeq h p x).term i).S.base.metric 0) y z =
      ENNReal.ofReal (Real.sqrt (metricScalarAt g (x i))) * riemannianEDistOf g y z := by
  rw [steadyNormalizedSeq_metric_all_time, mul_zero, edistOf_scale, steadyPointed_scalar,
    (r17ThreeFlow h).initial]
  congr 1
  exact DifferentialGeometry.riemannianEDistOf_pullbackMetricCross g (r17ThreeEquiv M) y z

/-- **The scaled distance in the soliton from the base points to the images of a compact set
is eventually bounded.** -/
theorem steady_cgh_edist_map_le (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (hR : RiemannianMetricComplete R)
    (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt) (hconn : ConnectedSpace P.M)
    {K : Set P.M} (hK : IsCompact K) :
    ∃ B : ℝ, 0 < B ∧ ∀ᶠ k in atTop, ∀ x' ∈ K,
      ENNReal.ofReal (Real.sqrt (metricScalarAt g (x (phi (co.φ k))))) *
        riemannianEDistOf g (x (phi (co.φ k))) (Phi.map (co.φ k) x') ≤ ENNReal.ofReal B := by
  obtain ⟨B, hB, hev⟩ :=
    halfLine_edist_map_zero_le_on_compact Phi R hR bf hsrc htgt co rfl hconn hK
  refine ⟨B, hB, hev.mono fun k hk x' hx' => ?_⟩
  have h1 := hk x' hx'
  rw [steadyNormalizedSeq_edist_zero] at h1
  exact h1

/-- **The norms of the kernel tensors at the flowed images of a compact set are eventually
bounded**, for points with levels `σ r n` up to a constant and ratios bounded below. -/
theorem steady_cgh_tensor_norm_bound_of_levels (h : SteadyNoncollapsed3 g f κ) (p : M)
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
          (Phi.map (co.φ m) x')) ≤ 2*B/σ := by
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
  refine hs.trans ?_
  exact div_le_div_of_nonneg_left (by positivity) hσ.1 (by linarith)

/-- **The accepted data at the flowed marked points, with the completeness of the reference
metric.** -/
theorem flowed_points_limit_data (h : SteadyNoncollapsed3 g f κ)
    (flow : EternalRicciFlow g f) (p : M) {C b τ Tend : ℝ} (hC : 0<C) (hb : 0≤b)
    (hτ : τ ∈ Ioo (0:ℝ) 1) (hT : Tend ∈ Ico (0:ℝ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (q : ℕ → M)
    (hq : ∀ n, shiftedPotential f p (q n) = τ*r n) :
    ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps
          (steadyNormalizedSeq h p (fun n => flow.phi ((r n/C)*(Tend-(1-τ))) (q n))) P phi)
        (R : SmoothRiemannianMetric I3 P.M), RiemannianMetricComplete R ∧
        ∃ (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi)
          (htgt : TargetIsSigmaCompact Phi)
          (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt),
          ConnectedSpace P.M ∧
          (∀ t : ℝ, t ≤ 0 → MetricComplete
            ({ P with metric := co.gInf t } : PointedRiemannianManifold I3)) ∧
          ∃ (mark : SpatialNeckSphere)
            (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M),
            e (mark, 0) = P.basepoint ∧
            ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
              scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)) := by
  obtain ⟨P, phi, hphi, Phi, R, _hR, hcompleteR, bf, hsrc, htgt, co, hconn, hcomp⟩ :=
    steady_normalized_metric_extensions h p
      (fun n => flow.phi ((r n/C)*(Tend-(1-τ))) (q n))
  exact ⟨P, phi, hphi, Phi, R, hcompleteR, bf, hsrc, htgt, co, hconn, hcomp,
    steady_halfLine_limit_cylinder h p _
      (flowed_points_escape h flow p hC hb hτ hT hid hR hr hp q hq) hphi Phi co hconn hcomp⟩

end BryantVerification.TensorChart
