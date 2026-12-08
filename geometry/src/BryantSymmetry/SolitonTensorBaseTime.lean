import BryantSymmetry.CGHTensorTransport
import BryantSymmetry.SolitonTensorParabolicSequence

/-! The parabolic sequence of Part 20 with another base time.

The sequence of Part 20 is `G t = normalizedSolitonMetric flow L (t - (1 - τ))`,
`P t = parabolicSolitonTensor flow L H (t - (1 - τ))` with `L = r/C`; its flow maps are the
identity at the parabolic time `1 - τ`, and the marked points `q` have the level `τ r`.
The accepted Cheeger–Gromov–Hamilton data converge only backwards from their base time, so a
limit on `(0, Tend)` with `Tend > 1 - τ` needs the base time `Tend`. Here:

* `pullbackTensorCross_trans`: the pullback by a composition;
* `normalizedSolitonMetric_add`, `parabolicSolitonTensor_add`: **the metric and the tensor at
  the time `s + t` are the pullbacks of the metric and the tensor at the time `t` by the
  flow map `flow.phi (L s)`**;
* `normalizedSolitonMetric_rebase`, `parabolicSolitonTensor_rebase`: the sequence of Part 20
  is the pullback of the sequence with the base time `Tend`,
  `normalizedSolitonMetric flow L (t - Tend)`, `parabolicSolitonTensor flow L H (t - Tend)`,
  by the flow map `ψ = flow.phi (L (Tend - (1 - τ)))`; `parabolicSolitonTensor_rebase_norm`:
  the norms correspond under `ψ`;
* `flowed_point_level`: the flowed marked point `ψ q` has the level `(1 - Tend) r` up to the
  constant `2b/(C min τ (1 - Tend))`;
* `parabolicSolitonTensor_slab_bound_near_level`: the slab bound of Part 20 for marked
  points whose levels are `σ r n` up to a constant — in particular for the flowed marked
  points and the sequence with the base time `Tend` (`σ = 1 - Tend`);
* `parabolicSolitonTensor_rescale`, `normalizedSolitonMetric_rescale`: the change of the
  parabolic scale `L` to `L/c` multiplies the tensor and the metric by `c` and the time by
  `c` — the passage between the normalization by the level (Part 20) and by the scalar
  curvature at the base point (the accepted Cheeger–Gromov–Hamilton sequence);
* `level_scalar_ratio_bounds`: the ratio `c = (r/C) R(y)` of the two normalizations at a
  point of level about `σ r` lies between two positive constants. -/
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
open DifferentialGeometry.Geometry.Riemannian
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

omit [SigmaCompactSpace M] in
/-- The pullback of a two-tensor field by a composition of diffeomorphisms. -/
theorem pullbackTensorCross_trans (φ ψ : M ≃ₘ⟮I₃,I₃⟯ M) (H : T₂) :
    pullbackTensor02FieldCross (φ.trans ψ) H =
      pullbackTensor02FieldCross φ (pullbackTensor02FieldCross ψ H) := by
  apply DFunLike.ext
  intro x
  apply ContinuousMultilinearMap.ext
  intro v
  have hd : mfderiv I₃ I₃ (φ.trans ψ) x = (mfderiv I₃ I₃ ψ (φ x)).comp (mfderiv I₃ I₃ φ x) :=
    mfderiv_comp x (ψ.mdifferentiable (by simp) (φ x)) (φ.mdifferentiable (by simp) x)
  rw [pullbackTensor02FieldCross_apply, pullbackTensor02FieldCross_apply,
    pullbackTensor02FieldCross_apply, hd]
  rfl

omit [SigmaCompactSpace M] in
/-- **Time translation of the normalized metrics.** -/
theorem normalizedSolitonMetric_add (flow : EternalRicciFlow g f) {L : ℝ} (hl : 0<L) (s t : ℝ) :
    normalizedSolitonMetric flow L hl (s + t) =
      Diffeomorph.pullbackMetricCross (normalizedSolitonMetric flow L hl t) (flow.phi (L*s)) := by
  unfold normalizedSolitonMetric
  rw [Diffeomorph.pullbackMetricCross_scaleMetric, mul_add,
    TensorChart.eternal_metric_add flow (L*s) (L*t),
    Diffeomorph.pullbackMetricCross_eq_pullbackMetric]

omit [SigmaCompactSpace M] in
/-- **Time translation of the parabolic tensors.** -/
theorem parabolicSolitonTensor_add (flow : EternalRicciFlow g f) (L : ℝ) (H : T₂) (s t : ℝ) :
    parabolicSolitonTensor flow L H (s + t) =
      pullbackTensor02FieldCross (flow.phi (L*s)) (parabolicSolitonTensor flow L H t) := by
  unfold parabolicSolitonTensor
  rw [mul_add, flow.phi_add, pullbackTensorCross_trans]
  apply DFunLike.ext
  intro x
  apply ContinuousMultilinearMap.ext
  intro v
  change L⁻¹ * pullbackTensor02FieldCross (flow.phi (L*s)) _ x v = _
  rw [pullbackTensor02FieldCross_apply, pullbackTensor02FieldCross_apply]
  rfl

omit [SigmaCompactSpace M] in
/-- The metrics of Part 20 are the pullbacks of the metrics with the base time `Tend`. -/
theorem normalizedSolitonMetric_rebase (flow : EternalRicciFlow g f) {L : ℝ} (hl : 0<L)
    (τ Tend t : ℝ) :
    normalizedSolitonMetric flow L hl (t-(1-τ)) =
      Diffeomorph.pullbackMetricCross (normalizedSolitonMetric flow L hl (t-Tend))
        (flow.phi (L*(Tend-(1-τ)))) := by
  rw [← normalizedSolitonMetric_add]
  congr 1
  ring

omit [SigmaCompactSpace M] in
/-- The tensors of Part 20 are the pullbacks of the tensors with the base time `Tend`. -/
theorem parabolicSolitonTensor_rebase (flow : EternalRicciFlow g f) (L : ℝ) (H : T₂)
    (τ Tend t : ℝ) :
    parabolicSolitonTensor flow L H (t-(1-τ)) =
      pullbackTensor02FieldCross (flow.phi (L*(Tend-(1-τ))))
        (parabolicSolitonTensor flow L H (t-Tend)) := by
  rw [← parabolicSolitonTensor_add]
  congr 1
  ring

/-- The norms of the two sequences correspond under the flow map. -/
theorem parabolicSolitonTensor_rebase_norm (flow : EternalRicciFlow g f) {L : ℝ} (hl : 0<L)
    (H : T₂) (τ Tend t : ℝ) (x : M) :
    metricTensorNorm (normalizedSolitonMetric flow L hl (t-(1-τ)))
        (parabolicSolitonTensor flow L H (t-(1-τ))) x =
      metricTensorNorm (normalizedSolitonMetric flow L hl (t-Tend))
        (parabolicSolitonTensor flow L H (t-Tend)) (flow.phi (L*(Tend-(1-τ))) x) := by
  rw [normalizedSolitonMetric_rebase flow hl τ Tend t,
    parabolicSolitonTensor_rebase flow L H τ Tend t, metricTensorNorm_pullbackCross]

omit [SigmaCompactSpace M] in
/-- **The level of the flowed marked point.** -/
theorem flowed_point_level (flow : EternalRicciFlow g f) (p q : M) {r C b τ Tend : ℝ}
    (hr : 0<r) (hC : 0<C) (hb : 0≤b) (hτ : τ ∈ Ioo (0:ℝ) 1) (hT : Tend ∈ Ico (0:ℝ) 1)
    (hq : shiftedPotential f p q = τ*r)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z) :
    |shiftedPotential f p (flow.phi ((r/C)*(Tend-(1-τ))) q) - (1-Tend)*r| ≤
      2*b/(C*min τ (1-Tend)) := by
  have hm : 0 < min τ (1-Tend) := lt_min hτ.1 (sub_pos.mpr hT.2)
  have h := solitonTensor_potential_clock flow p q hr hC hb hτ hT hm (min_le_left _ _)
    (min_le_right _ _) (E := 0) (by rw [hq, sub_self, abs_zero])
    (by positivity) hid hR
  rw [zero_add, mul_comm r (1-Tend)] at h
  exact h

private theorem absorb_sqrt_eventually {r : ℕ → ℝ} (hr : Tendsto r atTop atTop)
    (hp : ∀ n, 0 < r n) (D k : ℝ) {η : ℝ} (hη : 0<η) :
    ∀ᶠ n in atTop, D*Real.sqrt (r n) + k ≤ η*r n := by
  filter_upwards [(Real.tendsto_sqrt_atTop.comp hr).eventually_ge_atTop (2*D/η),
    hr.eventually_ge_atTop (2*k/η)] with n ha hb
  have h1 := (div_le_iff₀ hη).mp ha
  have h2 := (div_le_iff₀ hη).mp hb
  have h3 := mul_le_mul_of_nonneg_right h1 (Real.sqrt_nonneg (r n))
  simp only [Function.comp_apply] at h3
  rw [mul_right_comm (Real.sqrt (r n)) η,← sq,Real.sq_sqrt (hp n).le] at h3
  linarith

omit [SigmaCompactSpace M] in
/-- **The slab bound for marked points with approximate levels.** As
`parabolicSolitonTensor_slab_bound`, for points `y n` with
`|u (y n) - σ r n| ≤ k₀`. -/
theorem parabolicSolitonTensor_slab_bound_near_level (flow : EternalRicciFlow g f) (p : M)
    {C b B σ k₀ : ℝ} (hC : 0<C) (hb : 0≤b) (hB : 0≤B) (hσ : σ ∈ Ioo (0:ℝ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n)
    (y : ℕ → M) (hy : ∀ n, |shiftedPotential f p (y n) - σ*r n| ≤ k₀) (H : ℕ → T₂)
    (hH : ∀ n z, shiftedPotential f p z ≤ r n →
      metricTensorNorm g (H n) z ≤ B*r n/shiftedPotential f p z)
    {δ T D : ℝ} (hδ : 0<δ) (hT : T<1) (hD : 0≤D) :
    ∀ᶠ n in atTop, ∀ t ∈ Icc δ T, ∀ x : M,
      riemannianEDistOf g (y n) x ≤ ENNReal.ofReal (D*Real.sqrt (r n/C)) →
      metricTensorNorm (normalizedSolitonMetric flow (r n/C) (div_pos (hp n) hC) (t-(1-σ)))
        (parabolicSolitonTensor flow (r n/C) (H n) (t-(1-σ))) x ≤ 2*B/(1-t) := by
  let m := min σ (1-T)
  have hm : 0 < m := lt_min hσ.1 (sub_pos.mpr hT)
  let η := min δ (m/2)
  have hη : 0<η := lt_min hδ (half_pos hm)
  let k := 2*b/(C*m)
  have hk : 0≤k := by dsimp [k]; positivity
  have henergy (z : M) : g.inner z (gradFun g f z) (gradFun g f z) ≤ C := by
    linarith [hid z,(hR z).1]
  filter_upwards [absorb_sqrt_eventually hr hp D (k₀ + k) hη] with n hn
  intro t ht x hx
  have hsp := shiftedPotential_ball_oscillation (g := g) (f := f) p (y n) x
    (mul_nonneg hD (Real.sqrt_nonneg _)) henergy hx
  rw [Real.sqrt_div (hp n).le] at hsp
  have hroot : 0 < Real.sqrt C := Real.sqrt_pos.mpr hC
  rw [show Real.sqrt C*(D*(Real.sqrt (r n)/Real.sqrt C))=D*Real.sqrt (r n) by field_simp] at hsp
  have hlev : |shiftedPotential f p x - σ*r n| ≤ D*Real.sqrt (r n) + k₀ := by
    have h1 := abs_add_le (shiftedPotential f p x - shiftedPotential f p (y n))
      (shiftedPotential f p (y n) - σ*r n)
    rw [sub_add_sub_cancel] at h1
    linarith [hy n]
  have hδn := mul_le_mul_of_nonneg_right (min_le_left δ (m/2)) (hp n).le
  have hmn := mul_le_mul_of_nonneg_right (min_le_right δ (m/2)) (hp n).le
  have htm : m ≤ 1-t := (min_le_right σ (1-T)).trans (by linarith [ht.2])
  have ht' : t ∈ Ico (0:ℝ) 1 := ⟨hδ.le.trans ht.1, ht.2.trans_lt hT⟩
  have hn' : D*Real.sqrt (r n) + (k₀ + k) ≤ η*r n := hn
  have hsmall : D*Real.sqrt (r n) + k₀ ≤ m*r n/2 := by
    dsimp only [η] at hn'
    linarith
  have he := solitonTensor_potential_clock flow p x (hp n) hC hb hσ ht' hm (min_le_left _ _)
    htm hlev hsmall hid hR
  let z := flow.phi ((r n/C)*(t-(1-σ))) x
  let u := shiftedPotential f p z
  change |u-r n*(1-t)| ≤ D*Real.sqrt (r n)+k₀+k at he
  have hscaled : D*Real.sqrt (r n)+k₀+k ≤ min δ (m/2)*r n := by linarith
  have hlo : r n*(1-t)/2 ≤ u := by
    nlinarith [(abs_le.mp he).1,mul_le_mul_of_nonneg_right htm (hp n).le]
  have hhi : u≤r n := by
    nlinarith [(abs_le.mp he).2,mul_le_mul_of_nonneg_right ht.1 (hp n).le]
  have htpos : 0<1-t := sub_pos.mpr ht'.2
  have hu : 0<u :=
    (by exact div_pos (mul_pos (hp n) htpos) (by norm_num) : 0<r n*(1-t)/2).trans_le hlo
  rw [parabolicSolitonTensor_norm flow (div_pos (hp n) hC)]
  apply (hH n z hhi).trans
  change B*r n/u ≤ 2*B/(1-t)
  apply (div_le_div_iff₀ hu htpos).mpr
  nlinarith [mul_le_mul_of_nonneg_left hlo hB]

omit [SigmaCompactSpace M] in
/-- **Change of the parabolic scale of the tensors.** -/
theorem parabolicSolitonTensor_rescale (flow : EternalRicciFlow g f) {L c : ℝ} (hL : L ≠ 0)
    (hc : c ≠ 0) (H : T₂) (s : ℝ) :
    parabolicSolitonTensor flow (L/c) H (c*s) = c • parabolicSolitonTensor flow L H s := by
  unfold parabolicSolitonTensor
  rw [show L/c*(c*s) = L*s by field_simp, smul_smul]
  congr 1
  field_simp

omit [SigmaCompactSpace M] in
/-- **Change of the parabolic scale of the metrics.** -/
theorem normalizedSolitonMetric_rescale (flow : EternalRicciFlow g f) {L c : ℝ} (hl : 0<L)
    (hc : 0<c) (s : ℝ) :
    normalizedSolitonMetric flow (L/c) (div_pos hl hc) (c*s) =
      scaleMetric c hc (normalizedSolitonMetric flow L hl s) := by
  unfold normalizedSolitonMetric
  apply SmoothRiemannianMetric.ext_inner
  intro x v w
  have h1 : L/c*(c*s) = L*s := by field_simp
  have h2 : (L/c)⁻¹ = c*L⁻¹ := by field_simp
  simp only [scaleMetric_inner, h1, h2, mul_assoc]

omit [TopologicalSpace M] [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M] [T2Space M]
  [SigmaCompactSpace M] in
/-- **The ratio of the normalization by the level and the normalization by the scalar
curvature.** At a point `y` whose level is `σ r` up to `k₀ ≤ σ r/2`, with the scalar
curvature between `a/u` and `b/u`, the number `c = (r/C) R(y)` satisfies
`2a/(3Cσ) ≤ c ≤ 2b/(Cσ)`. -/
theorem level_scalar_ratio_bounds {u R : M → ℝ} {a b C σ k₀ r : ℝ} (y : M)
    (ha : 0≤a) (hb : 0≤b) (hC : 0<C) (hσ : 0<σ) (hr : 0<r)
    (hy : |u y - σ*r| ≤ k₀) (hk : k₀ ≤ σ*r/2)
    (hRy : a/u y ≤ R y ∧ R y ≤ b/u y) :
    2*a/(3*C*σ) ≤ r/C*R y ∧ r/C*R y ≤ 2*b/(C*σ) := by
  have hσr : 0 < σ*r := mul_pos hσ hr
  have hlo : σ*r/2 ≤ u y := by linarith [(abs_le.mp hy).1]
  have hhi : u y ≤ 3*(σ*r)/2 := by linarith [(abs_le.mp hy).2]
  have hu : 0 < u y := (half_pos hσr).trans_le hlo
  constructor
  · have h1 : 2*a/(3*(σ*r)) ≤ a/u y := by
      rw [div_le_div_iff₀ (by positivity) hu]
      nlinarith [mul_le_mul_of_nonneg_left hhi ha]
    have h2 : r/C*(2*a/(3*(σ*r))) ≤ r/C*R y :=
      mul_le_mul_of_nonneg_left (h1.trans hRy.1) (div_pos hr hC).le
    have h3 : r/C*(2*a/(3*(σ*r))) = 2*a/(3*C*σ) := by field_simp
    rwa [h3] at h2
  · have h1 : b/u y ≤ 2*b/(σ*r) := by
      rw [div_le_div_iff₀ hu hσr]
      nlinarith [mul_le_mul_of_nonneg_left hlo hb]
    have h2 : r/C*R y ≤ r/C*(2*b/(σ*r)) :=
      mul_le_mul_of_nonneg_left (hRy.2.trans h1) (div_pos hr hC).le
    have h3 : r/C*(2*b/(σ*r)) = 2*b/(C*σ) := by field_simp
    rwa [h3] at h2

end BryantVerification.Killing
