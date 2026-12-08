import BryantSymmetry.FlowedCommonLimit
import BryantSymmetry.FlowedTensorNormBound
import BryantSymmetry.SteadyCGHTensor
import BryantSymmetry.SteadyAxisEnergy
import BryantSymmetry.ScalarLimitGeometry
import BryantSymmetry.ScalarPotentialComparison
import BryantSymmetry.SolitonTensorAxialShift

/-! The product of the scalar curvature and the potential tends to Hamilton's constant.

On a steady soliton with `R + |∇f|² = C` and `a/u ≤ R ≤ b/u` for the shifted potential `u`,
the accepted tree has only the two-sided bound for `R u`. Here `R u → C` at infinity, and
therefore the ratio `(r/C) R(y)` of the normalization by the level and the normalization by
the scalar curvature at the flowed marked points of Part 33 tends to `1/(1 - Tend)` along the
whole sequence.

* `tendsto_monotone_family_moving`: monotone functions converging pointwise near `s₀` to a
  function continuous at `s₀` converge at moving points `s k → s₀`;
* `steady_scalar_monotone_along_flow`: `t ↦ R(φ_t y)` is monotone (its derivative is
  `2 Ric(∇f, ∇f) ≥ 0`);
* `scalarProfile flow y s = R(y)⁻¹ R(φ_{s/R(y)} y)`, `scalarProfile_monotone`,
  `scalarProfile_flow_back`;
* `steadyNormalizedSeq_scalar`: the scalar curvature of a term of the accepted sequence at
  the time `t` is the profile of its base point;
* `halfLine_scalar_tendsto`, `halfLine_scalar_base_tendsto`: the scalar curvature of the
  terms at the images of a point converges to that of the half-line limit, at every time
  `t ≤ 0`;
* **`scalarProfile_tendsto`**: for accepted data over base points `y` whose limit is
  identified with the scalar-one shrinking cylinder, `scalarProfile (y k) s → 1/(1 - s)` for
  every `s ≤ 0`, along the subsequence of the data;
* `scalar_mul_potential_subsequence`: for `u(x n) → ∞` and `δ ∈ (0, 1/4]` a subsequence of
  `R(x n) u(x n)` converges to a number within `(4C + 6C²/a) δ` of `C` (the base points are
  the images of `x n` under the flow by the level time `1/2 - δ`; the points `x n` are their
  images at the accepted times `-(1/2 - δ) c n`, which converge);
* **`steady_scalar_mul_potential_tendsto`**: `R(x n) u(x n) → C` whenever `u(x n) → ∞`;
* **`flowed_points_ratio_tendsto`**: `(r n/C) R(y n) → 1/(1 - Tend)` for the flowed marked
  points `y n` of Part 33, along the whole sequence. -/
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

/-- **Monotone functions at moving points.** If the monotone functions `F k` converge
pointwise on a neighbourhood of `s₀` to a function continuous at `s₀`, then
`F k (s k) → G s₀` for every sequence `s k → s₀`. -/
theorem tendsto_monotone_family_moving {F : ℕ → ℝ → ℝ} {G : ℝ → ℝ} {s : ℕ → ℝ} {s₀ : ℝ}
    {I : Set ℝ} (hI : I ∈ 𝓝 s₀) (hF : ∀ k, Monotone (F k))
    (hlim : ∀ t ∈ I, Tendsto (fun k => F k t) atTop (𝓝 (G t)))
    (hG : ContinuousAt G s₀) (hs : Tendsto s atTop (𝓝 s₀)) :
    Tendsto (fun k => F k (s k)) atTop (𝓝 (G s₀)) := by
  refine tendsto_order.2 ⟨fun a' ha' => ?_, fun b' hb' => ?_⟩
  · have h1 : ∀ᶠ t in 𝓝 s₀, t ∈ I ∧ a' < G t :=
      (eventually_mem_set.mpr hI).and (hG.eventually (lt_mem_nhds ha'))
    obtain ⟨t, ⟨htI, hGt⟩, hts⟩ :=
      ((h1.filter_mono nhdsWithin_le_nhds).and
        (eventually_mem_nhdsWithin (s := Iio s₀) (a := s₀))).exists
    have hts' : t < s₀ := hts
    filter_upwards [hs.eventually (lt_mem_nhds hts'),
      (hlim t htI).eventually (lt_mem_nhds hGt)] with k hk1 hk2
    exact hk2.trans_le (hF k hk1.le)
  · have h1 : ∀ᶠ t in 𝓝 s₀, t ∈ I ∧ G t < b' :=
      (eventually_mem_set.mpr hI).and (hG.eventually (gt_mem_nhds hb'))
    obtain ⟨t, ⟨htI, hGt⟩, hts⟩ :=
      ((h1.filter_mono nhdsWithin_le_nhds).and
        (eventually_mem_nhdsWithin (s := Ioi s₀) (a := s₀))).exists
    have hts' : s₀ < t := hts
    filter_upwards [hs.eventually (gt_mem_nhds hts'),
      (hlim t htI).eventually (gt_mem_nhds hGt)] with k hk1 hk2
    exact lt_of_le_of_lt (hF k hk1.le) hk2

/-- The scalar curvature of the terms at the images of a point converges to the scalar
curvature of the half-line limit, at every time `t ≤ 0`. -/
theorem halfLine_scalar_tendsto {X : PointedFlowSeq.{u,0,0} (I := I3)}
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi)
    {R₀ : SmoothRiemannianMetric I3 P.M} {bf : BumpFamily Phi}
    {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
    (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) (hD : X.D = ancientTimeInterval)
    {t : ℝ} (ht : t ≤ 0) (x : P.M) :
    Tendsto (fun k => metricScalarAt ((X.term (phi (co.φ k))).S.base.metric t)
        (Phi.map (co.φ k) x)) atTop (𝓝 (metricScalarAt (co.gInf t) x)) := by
  have htc : t ∈ X.D.carrier := by
    rw [hD, ancientTimeInterval_carrier]
    exact ht
  obtain ⟨Ct, hct⟩ := halfLine_canonical_convergence Phi co hD t htc
  exact pointedScalar_tendsto_of_metricCG_canonical_domains Ct hct x

/-- The scalar curvature of the terms at their base points converges to the scalar curvature
of the half-line limit at its base point, at every time `t ≤ 0`. -/
theorem halfLine_scalar_base_tendsto {X : PointedFlowSeq.{u,0,0} (I := I3)}
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi)
    {R₀ : SmoothRiemannianMetric I3 P.M} {bf : BumpFamily Phi}
    {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
    (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) (hD : X.D = ancientTimeInterval)
    {t : ℝ} (ht : t ≤ 0) :
    Tendsto (fun k => metricScalarAt ((X.term (phi (co.φ k))).S.base.metric t)
        (X.term (phi (co.φ k))).basepoint) atTop
      (𝓝 (metricScalarAt (co.gInf t) P.basepoint)) := by
  refine (halfLine_scalar_tendsto Phi co hD ht P.basepoint).congr fun k => ?_
  have hmap : Phi.map (co.φ k) P.basepoint = (X.term (phi (co.φ k))).basepoint :=
    Phi.basepoint_map (co.φ k)
  rw [hmap]

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}

/-- **The scalar curvature is monotone along the flow lines of the potential.** -/
theorem steady_scalar_monotone_along_flow (h : SteadyNoncollapsed3 g f κ)
    (flow : EternalRicciFlow g f) (y : M) :
    Monotone (fun s : ℝ => metricScalarAt g (flow.phi s y)) := by
  obtain ⟨η, -, hη⟩ := steady_scalar_time_control h
  have hd := fun s : ℝ => flow.initialScalar_along_flow_hasDerivAt h.steady y s
  refine monotone_of_deriv_nonneg (fun s => (hd s).differentiableAt) fun s => ?_
  rw [(hd s).deriv]
  have h1 : 0 ≤ ricciTensor g (flow.phi s y) (gradFun g f (flow.phi s y))
      (gradFun g f (flow.phi s y)) := by
    simpa only [paperPotential_gradient, map_neg, neg_apply, neg_neg] using
      (hη (flow.phi s y)).1
  linarith

/-- The scalar curvature along the flow line of `y`, in the normalization by the scalar
curvature at `y`: `s ↦ R(y)⁻¹ R(φ_{s/R(y)} y)`. -/
def scalarProfile (flow : EternalRicciFlow g f) (y : M) (s : ℝ) : ℝ :=
  (metricScalarAt g y)⁻¹ * metricScalarAt g (flow.phi ((metricScalarAt g y)⁻¹ * s) y)

/-- The profile is monotone in the time. -/
theorem scalarProfile_monotone (h : SteadyNoncollapsed3 g f κ) (flow : EternalRicciFlow g f)
    (y : M) : Monotone (scalarProfile flow y) := by
  have hρ : 0 < (metricScalarAt g y)⁻¹ := inv_pos.mpr (steady_scalar_positive h y)
  exact ((steady_scalar_monotone_along_flow h flow y).comp
    (monotone_id.const_mul hρ.le)).const_mul hρ.le

/-- **The profile of a flowed point at the time which takes it back.** For `y = φ_T x` the
profile of `y` at the time `-(T R(y))` is `R(y)⁻¹ R(x)`. -/
theorem scalarProfile_flow_back (h : SteadyNoncollapsed3 g f κ) (flow : EternalRicciFlow g f)
    (x : M) (T : ℝ) :
    scalarProfile flow (flow.phi T x) (-(T * metricScalarAt g (flow.phi T x))) =
      (metricScalarAt g (flow.phi T x))⁻¹ * metricScalarAt g x := by
  have hρ : metricScalarAt g (flow.phi T x) ≠ 0 := (steady_scalar_positive h _).ne'
  have ht : (metricScalarAt g (flow.phi T x))⁻¹ * -(T * metricScalarAt g (flow.phi T x)) =
      -T := by
    field_simp
  unfold scalarProfile
  rw [ht, ← flow.phi_symm T, (flow.phi T).symm_apply_apply x]

section Native
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- **The scalar curvature of a term of the accepted sequence**, at every time and point. -/
theorem steadyNormalizedSeq_scalar (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    (i : ℕ) (t : ℝ) (z : M) :
    metricScalarAt (((steadyNormalizedSeq h p x).term i).S.base.metric t) z =
      (metricScalarAt g (x i))⁻¹ * metricScalarAt g
        ((tensorSequenceFlow h).phi ((metricScalarAt g (x i))⁻¹ * t) z) := by
  have hr : 0 < (metricScalarAt g (x i))⁻¹ := inv_pos.mpr (steady_scalar_positive h _)
  have hn := tensorSequenceFlow_native_metric h _ hr t
  simp only [inv_inv] at hn
  have hm : ((steadyNormalizedSeq h p x).term i).S.base.metric t =
      Diffeomorph.pullbackMetricCross
        (normalizedSolitonMetric (tensorSequenceFlow h) _ hr t) (r17ThreeEquiv M) :=
    (steadyNormalizedSeq_metric_scalar h p x i t).trans hn.symm
  rw [hm, metricScalar_cross, normalizedSolitonMetric_scalar (tensorSequenceFlow h) hr]
  rfl

/-- **The limit of the scalar profiles of the base points.** For accepted data over base
points `y` whose half-line limit is identified with the scalar-one shrinking cylinder, the
profiles of the base points converge to `1/(1 - s)` at every time `s ≤ 0`, along the
subsequence of the data. -/
theorem scalarProfile_tendsto (h : SteadyNoncollapsed3 g f κ) (p : M) (y : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p y) P phi)
    {R₀ : SmoothRiemannianMetric I3 P.M} {bf : BumpFamily Phi}
    {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
    (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M)
    (hcyl : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    {s : ℝ} (hs : s ≤ 0) :
    Tendsto (fun k => scalarProfile (tensorSequenceFlow h) (y (phi (co.φ k))) s) atTop
      (𝓝 (1/(1-s))) := by
  have h1 := halfLine_scalar_base_tendsto Phi co rfl hs
  rw [normalized_cylinder_scalar co.gInf e hcyl s hs P.basepoint] at h1
  refine h1.congr fun k => ?_
  exact steadyNormalizedSeq_scalar h p y (phi (co.φ k)) s (y (phi (co.φ k)))

/-- **A subsequence of `R u` close to Hamilton's constant.** For points with `u(x n) → ∞` and
`δ ∈ (0, 1/4]` a subsequence of `R(x n) u(x n)` converges to a number within
`(4C + 6C²/a) δ` of `C`. -/
theorem scalar_mul_potential_subsequence (h : SteadyNoncollapsed3 g f κ) (p : M)
    {a b C δ : ℝ} (ha : 0<a) (hb : 0≤b) (hC : 0<C) (hδ : 0<δ) (hδ4 : δ ≤ 1/4)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hRl : ∀ z, a/shiftedPotential f p z ≤ metricScalarAt g z)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    (x : ℕ → M) (hx : Tendsto (fun n => shiftedPotential f p (x n)) atTop atTop) :
    ∃ (ms : ℕ → ℕ) (Λ : ℝ), StrictMono ms ∧ |Λ - C| ≤ (4*C + 6*C ^ 2/a)*δ ∧
      Tendsto (fun n => metricScalarAt g (x (ms n)) * shiftedPotential f p (x (ms n)))
        atTop (𝓝 Λ) := by
  have hupos : ∀ z, 0 < shiftedPotential f p z := by
    intro z
    by_contra hn
    have h1 := steady_scalar_positive h z
    have h2 := (hR z).2
    have h3 : b/shiftedPotential f p z ≤ 0 := div_nonpos_of_nonneg_of_nonpos hb (not_lt.mp hn)
    linarith
  obtain ⟨r, hrdef⟩ : ∃ r : ℕ → ℝ, ∀ n, r n = 2*shiftedPotential f p (x n) :=
    ⟨_, fun _ => rfl⟩
  have hp : ∀ n, 0 < r n := fun n => by
    rw [hrdef]
    linarith [hupos (x n)]
  have hr : Tendsto r atTop atTop :=
    (hx.const_mul_atTop (show (0:ℝ) < 2 by norm_num)).congr fun n => (hrdef n).symm
  have hq : ∀ n, shiftedPotential f p (x n) = (1/2:ℝ)*r n := fun n => by
    rw [hrdef]
    ring
  have hτ : (1/2:ℝ) ∈ Ioo (0:ℝ) 1 := ⟨by norm_num, by norm_num⟩
  have hT : (1-δ) ∈ Ico (0:ℝ) 1 := ⟨by linarith, by linarith⟩
  obtain ⟨ν, c, hν, hclo, -, hratio⟩ := flowed_points_ratio_subsequence
    (tensorSequenceFlow h) p ha.le hC hb hτ hT hid hRl hR hr hp x hq
  have hr' : Tendsto (fun n => r (ν n)) atTop atTop := hr.comp hν.tendsto_atTop
  obtain ⟨P, phi, hphi, Phi, R₀, -, bf, hsrc, htgt, co, -, -, mark, e, -, hcyl⟩ :=
    flowed_points_limit_data h (tensorSequenceFlow h) p hC hb hτ hT hid hR hr'
      (fun n => hp (ν n)) (fun n => x (ν n)) (fun n => hq (ν n))
  have hidx : StrictMono (fun k => phi (co.φ k)) := hphi.comp co.strictMono
  -- the constant `c` is positive and bounded below
  have hδ' : (1:ℝ)-(1-δ) = δ := by ring
  rw [hδ'] at hclo
  have hc0 : 0 < c := lt_of_lt_of_le (by positivity) hclo
  have hclo' : 2*a ≤ c*(3*C*δ) := (div_le_iff₀ (by positivity)).mp hclo
  have hθ0 : (0:ℝ) < 1/2-δ := by linarith
  -- the ratios along the indices of the data
  have hcK : Tendsto (fun k => r (ν (phi (co.φ k)))/C * metricScalarAt g
      ((tensorSequenceFlow h).phi ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
        (x (ν (phi (co.φ k)))))) atTop (𝓝 c) := hratio.comp hidx.tendsto_atTop
  -- the accepted times which take the base points back to `x`
  have hs : Tendsto (fun k => -((1/2-δ) * (r (ν (phi (co.φ k)))/C * metricScalarAt g
      ((tensorSequenceFlow h).phi ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
        (x (ν (phi (co.φ k)))))))) atTop (𝓝 (-((1/2-δ)*c))) := (hcK.const_mul (1/2-δ)).neg
  have hs0 : -((1/2-δ)*c) < 0 := by
    have := mul_pos hθ0 hc0
    linarith
  have hG : ContinuousAt (fun t : ℝ => 1/(1-t)) (-((1/2-δ)*c)) :=
    continuousAt_const.div (continuousAt_const.sub continuousAt_id) (by linarith)
  have hprof := tendsto_monotone_family_moving (Iic_mem_nhds hs0)
    (fun k => scalarProfile_monotone h (tensorSequenceFlow h)
      ((tensorSequenceFlow h).phi ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
        (x (ν (phi (co.φ k))))))
    (fun t (ht : t ∈ Iic (0:ℝ)) => scalarProfile_tendsto h p _ Phi co e hcyl (mem_Iic.mp ht))
    hG hs
  have hfinal := (hcK.const_mul (C/2)).mul hprof
  refine ⟨fun k => ν (phi (co.φ k)), _, hν.comp hidx, ?_, hfinal.congr fun k => ?_⟩
  · -- the distance of the limit to `C`
    obtain ⟨D, hD⟩ : ∃ D : ℝ, D = 1+(1/2-δ)*c := ⟨_, rfl⟩
    have hD' : 1-(-((1/2-δ)*c)) = D := by rw [hD]; ring
    have hD0 : 0 < D := by
      have := mul_pos hθ0 hc0
      rw [hD]
      linarith
    have hDc : c/4 ≤ D := by
      rw [hD]
      nlinarith [mul_nonneg (show (0:ℝ) ≤ 1/4-δ by linarith) hc0.le]
    have hK2 : 0 ≤ 6*C ^ 2/a*δ := by positivity
    have hkey : C ≤ 6*C ^ 2/a*δ*(c/4) := by
      have h1 : 6*C ^ 2/a*δ*(c/4) = C*(c*(3*C*δ))/(2*a) := by
        field_simp
        ring
      rw [h1, le_div_iff₀ (by positivity)]
      exact mul_le_mul_of_nonneg_left hclo' hC.le
    have hΛ : C/2*c*(1/(1-(-((1/2-δ)*c)))) - C = C*(δ*c-1)/D := by
      rw [hD']
      have hDne : D ≠ 0 := hD0.ne'
      have hc2 : C/2*c*(1/D) - C = C*(c/2-D)/D := by
        field_simp
      rw [hc2, hD]
      congr 1
      ring
    rw [hΛ, abs_le]
    have h1 : C ≤ 6*C ^ 2/a*δ*D := hkey.trans (mul_le_mul_of_nonneg_left hDc hK2)
    have h2 : 0 ≤ 4*C*δ*D := mul_nonneg (by positivity) hD0.le
    have h3 : 0 ≤ C*(δ*c) := by positivity
    have h4 : C*(δ*c) ≤ 4*C*δ*D := by
      have := mul_le_mul_of_nonneg_left hDc (show 0 ≤ 4*C*δ by positivity)
      linarith
    have h5 : 0 ≤ 6*C ^ 2/a*δ*D := mul_nonneg hK2 hD0.le
    constructor
    · rw [le_div_iff₀ hD0]
      linarith
    · rw [div_le_iff₀ hD0]
      linarith
  · -- the terms
    have hρ : 0 < metricScalarAt g
        ((tensorSequenceFlow h).phi ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
          (x (ν (phi (co.φ k))))) := steady_scalar_positive h _
    have hback := scalarProfile_flow_back h (tensorSequenceFlow h) (x (ν (phi (co.φ k))))
      ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
    have htime : -((1/2-δ) * (r (ν (phi (co.φ k)))/C * metricScalarAt g
        ((tensorSequenceFlow h).phi ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
          (x (ν (phi (co.φ k))))))) =
        -((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)) * metricScalarAt g
          ((tensorSequenceFlow h).phi ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
            (x (ν (phi (co.φ k)))))) := by
      ring
    have hprofile : scalarProfile (tensorSequenceFlow h)
        ((tensorSequenceFlow h).phi ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
          (x (ν (phi (co.φ k)))))
        (-((1/2-δ) * (r (ν (phi (co.φ k)))/C * metricScalarAt g
          ((tensorSequenceFlow h).phi ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
            (x (ν (phi (co.φ k)))))))) =
        (metricScalarAt g
          ((tensorSequenceFlow h).phi ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
            (x (ν (phi (co.φ k))))))⁻¹ * metricScalarAt g (x (ν (phi (co.φ k)))) := by
      rw [htime]
      exact hback
    rw [hprofile, hq (ν (phi (co.φ k)))]
    have hinv := mul_inv_cancel₀ hρ.ne'
    have hCC := div_self hC.ne'
    calc C/2 * (r (ν (phi (co.φ k)))/C * metricScalarAt g
          ((tensorSequenceFlow h).phi ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
            (x (ν (phi (co.φ k)))))) *
          ((metricScalarAt g
            ((tensorSequenceFlow h).phi ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
              (x (ν (phi (co.φ k))))))⁻¹ * metricScalarAt g (x (ν (phi (co.φ k)))))
        = (C/C) * (metricScalarAt g
            ((tensorSequenceFlow h).phi ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
              (x (ν (phi (co.φ k))))) *
            (metricScalarAt g
              ((tensorSequenceFlow h).phi ((r (ν (phi (co.φ k)))/C)*((1-δ)-(1-1/2)))
                (x (ν (phi (co.φ k))))))⁻¹) *
            (metricScalarAt g (x (ν (phi (co.φ k)))) * (1/2*r (ν (phi (co.φ k))))) := by ring
      _ = metricScalarAt g (x (ν (phi (co.φ k)))) * (1/2*r (ν (phi (co.φ k)))) := by
        rw [hinv, hCC, one_mul, one_mul]

/-- **`R u → C` at infinity.** On a steady soliton with `R + |∇f|² = C` and
`a/u ≤ R ≤ b/u`, `a > 0`, the product of the scalar curvature and the shifted potential tends
to Hamilton's constant along every sequence of points with `u → ∞`. -/
theorem steady_scalar_mul_potential_tendsto (h : SteadyNoncollapsed3 g f κ) (p : M)
    {a b C : ℝ} (ha : 0<a) (hb : 0≤b) (hC : 0<C)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hRl : ∀ z, a/shiftedPotential f p z ≤ metricScalarAt g z)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    (x : ℕ → M) (hx : Tendsto (fun n => shiftedPotential f p (x n)) atTop atTop) :
    Tendsto (fun n => metricScalarAt g (x n) * shiftedPotential f p (x n)) atTop (𝓝 C) := by
  rw [Metric.tendsto_atTop]
  by_contra hcon
  push Not at hcon
  obtain ⟨ε, hε, hfreq⟩ := hcon
  obtain ⟨ns, hns, hbad⟩ := extraction_of_frequently_atTop
    (frequently_atTop.mpr fun N => (hfreq N))
  have hK : 0 < 4*C + 6*C ^ 2/a := by positivity
  obtain ⟨δ, hδ, hδ4, hδε⟩ : ∃ δ : ℝ, 0 < δ ∧ δ ≤ 1/4 ∧ (4*C + 6*C ^ 2/a)*δ ≤ ε/2 := by
    refine ⟨min (1/4) (ε/(2*(4*C + 6*C ^ 2/a))), lt_min (by norm_num) (by positivity),
      min_le_left _ _, ?_⟩
    have h1 := mul_le_mul_of_nonneg_left
      (min_le_right (1/4:ℝ) (ε/(2*(4*C + 6*C ^ 2/a)))) hK.le
    have h2 : (4*C + 6*C ^ 2/a)*(ε/(2*(4*C + 6*C ^ 2/a))) = ε/2 := by
      rw [mul_div_assoc', mul_comm (4*C + 6*C ^ 2/a) ε, mul_div_mul_right _ _ hK.ne']
    linarith
  obtain ⟨ms, Λ, -, hΛ, hlim⟩ := scalar_mul_potential_subsequence h p ha hb hC hδ hδ4 hid hRl
    hR (fun n => x (ns n)) (hx.comp hns.tendsto_atTop)
  have hdist : Tendsto (fun n => dist (metricScalarAt g (x (ns (ms n))) *
      shiftedPotential f p (x (ns (ms n)))) C) atTop (𝓝 (dist Λ C)) :=
    (continuous_id.dist continuous_const).continuousAt.tendsto.comp hlim
  have hge : ε ≤ dist Λ C := ge_of_tendsto' hdist fun n => hbad (ms n)
  rw [Real.dist_eq] at hge
  linarith

end Native

omit [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M] in
/-- The levels of points with levels `σ r n` up to a constant tend to infinity. -/
theorem level_potential_tendsto (p : M) {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (y : ℕ → M)
    {σ k₀ : ℝ} (hσ : 0 < σ) (hy : ∀ n, |shiftedPotential f p (y n) - σ*r n| ≤ k₀) :
    Tendsto (fun n => shiftedPotential f p (y n)) atTop atTop := by
  have hlow : ∀ n, σ*r n + (-k₀) ≤ shiftedPotential f p (y n) := fun n => by
    have h1 := (abs_le.mp (hy n)).1
    linarith
  exact tendsto_atTop_mono hlow ((hr.const_mul_atTop hσ).atTop_add tendsto_const_nhds)

/-- **The ratio of the two normalizations at the flowed marked points tends to
`1/(1 - Tend)`**, along the whole sequence. -/
theorem flowed_points_ratio_tendsto (h : SteadyNoncollapsed3 g f κ)
    (flow : EternalRicciFlow g f) (p : M)
    {a b C τ Tend : ℝ} (ha : 0<a) (hb : 0≤b) (hC : 0<C) (hτ : τ ∈ Ioo (0:ℝ) 1)
    (hT : Tend ∈ Ico (0:ℝ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hRl : ∀ z, a/shiftedPotential f p z ≤ metricScalarAt g z)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (q : ℕ → M)
    (hq : ∀ n, shiftedPotential f p (q n) = τ*r n) :
    Tendsto (fun n => r n/C*metricScalarAt g (flow.phi ((r n/C)*(Tend-(1-τ))) (q n)))
      atTop (𝓝 (1/(1-Tend))) := by
  have hσ : 0 < 1-Tend := sub_pos.mpr hT.2
  have hupos : ∀ z, 0 < shiftedPotential f p z := by
    intro z
    by_contra hn
    have h1 := steady_scalar_positive h z
    have h2 := (hR z).2
    have h3 : b/shiftedPotential f p z ≤ 0 := div_nonpos_of_nonneg_of_nonpos hb (not_lt.mp hn)
    linarith
  have hlev : ∀ n, |shiftedPotential f p (flow.phi ((r n/C)*(Tend-(1-τ))) (q n)) -
      (1-Tend)*r n| ≤ 2*b/(C*min τ (1-Tend)) := fun n =>
    flowed_point_level flow p (q n) (hp n) hC hb hτ hT (hq n) hid hR
  have hu := level_potential_tendsto p hr _ hσ hlev
  have hRu := steady_scalar_mul_potential_tendsto h p ha hb hC hid hRl hR _ hu
  have hquot := solitonTensor_scale_ratio (r := fun n => (1-Tend)*r n)
    (u := fun n => shiftedPotential f p (flow.phi ((r n/C)*(Tend-(1-τ))) (q n)))
    (hr.const_mul_atTop hσ) (Eventually.of_forall hlev)
  have hall := ((hRu.div_const C).mul (hquot.inv₀ one_ne_zero)).mul_const (1/(1-Tend))
  have hl : C/C*(1:ℝ)⁻¹*(1/(1-Tend)) = 1/(1-Tend) := by
    rw [div_self hC.ne', inv_one, one_mul, one_mul]
  rw [hl] at hall
  refine hall.congr fun n => ?_
  have hun := (hupos (flow.phi ((r n/C)*(Tend-(1-τ))) (q n))).ne'
  have hrn := (hp n).ne'
  have hσn := hσ.ne'
  rw [inv_div]
  generalize metricScalarAt g (flow.phi ((r n/C)*(Tend-(1-τ))) (q n)) = Rv
  generalize shiftedPotential f p (flow.phi ((r n/C)*(Tend-(1-τ))) (q n)) = uv at hun ⊢
  calc Rv*uv/C*((1-Tend)*r n/uv)*(1/(1-Tend)) = (r n/C*Rv)*(uv/uv)*((1-Tend)/(1-Tend)) := by ring
    _ = r n/C*Rv := by rw [div_self hun, div_self hσn, mul_one, mul_one]

end BryantVerification.TensorChart
