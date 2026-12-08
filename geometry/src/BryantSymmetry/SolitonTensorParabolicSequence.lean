import BryantSymmetry.SolitonTensorFlowEquation
import BryantSymmetry.SolitonTensorPotentialClock
import BryantSymmetry.SolitonMetricTime
import BryantSymmetry.SteadyAxisEnergy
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

open DifferentialGeometry.Geometry.Riemannian

private theorem absorb_sqrt_on_sequence {r : ℕ → ℝ} (hr : Tendsto r atTop atTop)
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
/-- Every compact interior time slab and every fixed-radius ball at the marked
slice eventually obey the same estimate. The index may depend on the slab,
the ball, and τ. The constant 2B is independent of all three. -/
theorem parabolicSolitonTensor_slab_bound (flow : EternalRicciFlow g f) (p : M)
    {C b B τ : ℝ} (hC : 0<C) (hb : 0≤b) (hB : 0≤B) (hτ : τ ∈ Ioo (0:ℝ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n)
    (q : ℕ → M) (hq : ∀ n, shiftedPotential f p (q n) = τ*r n) (H : ℕ → T₂)
    (hH : ∀ n y, shiftedPotential f p y ≤ r n →
      metricTensorNorm g (H n) y ≤ B*r n/shiftedPotential f p y)
    {δ T D : ℝ} (hδ : 0<δ) (hT : T<1) (hD : 0≤D) :
    ∀ᶠ n in atTop, ∀ t ∈ Icc δ T, ∀ x : M,
      riemannianEDistOf g (q n) x ≤ ENNReal.ofReal (D*Real.sqrt (r n/C)) →
      metricTensorNorm (normalizedSolitonMetric flow (r n/C) (div_pos (hp n) hC) (t-(1-τ)))
        (parabolicSolitonTensor flow (r n/C) (H n) (t-(1-τ))) x ≤ 2*B/(1-t) := by
  let m := min τ (1-T)
  have hm : 0 < m := lt_min hτ.1 (sub_pos.mpr hT)
  let η := min δ (m/2)
  have hη : 0<η := lt_min hδ (half_pos hm)
  let k := 2*b/(C*m)
  have hk : 0≤k := by dsimp [k]; positivity
  have henergy (z : M) : g.inner z (gradFun g f z) (gradFun g f z) ≤ C := by linarith [hid z,(hR z).1]
  filter_upwards [absorb_sqrt_on_sequence hr hp D k hη] with n hn
  intro t ht x hx
  have hsp := shiftedPotential_ball_oscillation (g := g) (f := f) p (q n) x
    (mul_nonneg hD (Real.sqrt_nonneg _)) henergy hx
  rw [hq,Real.sqrt_div (hp n).le] at hsp
  have hroot : 0 < Real.sqrt C := Real.sqrt_pos.mpr hC
  rw [show Real.sqrt C*(D*(Real.sqrt (r n)/Real.sqrt C))=D*Real.sqrt (r n) by field_simp] at hsp
  have hδn := mul_le_mul_of_nonneg_right (min_le_left δ (m/2)) (hp n).le
  have hmn := mul_le_mul_of_nonneg_right (min_le_right δ (m/2)) (hp n).le
  have htm : m ≤ 1-t := (min_le_right τ (1-T)).trans (by linarith [ht.2])
  have ht' : t ∈ Ico (0:ℝ) 1 := ⟨hδ.le.trans ht.1, ht.2.trans_lt hT⟩
  have hsmall : D*Real.sqrt (r n) ≤ m*r n/2 := by change _ ≤ _ at hn; dsimp only [η] at hn; linarith
  have he := solitonTensor_potential_clock flow p x (hp n) hC hb hτ ht' hm (min_le_left _ _)
    htm hsp hsmall hid hR
  let y := flow.phi ((r n/C)*(t-(1-τ))) x
  let u := shiftedPotential f p y
  change |u-r n*(1-t)| ≤ D*Real.sqrt (r n)+k at he
  have hscaled : D*Real.sqrt (r n)+k ≤ min δ (m/2)*r n := hn
  have hlo : r n*(1-t)/2 ≤ u := by
    nlinarith [(abs_le.mp he).1,mul_le_mul_of_nonneg_right htm (hp n).le]
  have hhi : u≤r n := by
    nlinarith [(abs_le.mp he).2,mul_le_mul_of_nonneg_right ht.1 (hp n).le]
  have htpos : 0<1-t := sub_pos.mpr ht'.2
  have hu : 0<u := (by exact div_pos (mul_pos (hp n) htpos) (by norm_num) : 0<r n*(1-t)/2).trans_le hlo
  rw [parabolicSolitonTensor_norm flow (div_pos (hp n) hC)]
  apply (hH n y hhi).trans
  change B*r n/u ≤ 2*B/(1-t)
  apply (div_le_div_iff₀ hu htpos).mpr
  nlinarith [mul_le_mul_of_nonneg_left hlo hB]

/-- The minimized representative of Part 17 before transport. -/
def normalizedKernelRepresentative (g : SmoothRiemannianMetric I₃ M) (u : M → ℝ)
    (A : T₂) (r a : ℝ) : T₂ :=
  (levelRicciDeviation g u A r)⁻¹ • (A-a • metricRicci g)

/-- The CGH-compatible eternal flow, expressed with its original initial
metric and potential. Reindexing the initial data preserves its maps. -/
def tensorSequenceFlow {κ : ℝ} (h : SteadyNoncollapsed3 g f κ) : EternalRicciFlow g f := by
  have F := compatibleSteadyFlow h
  rwa [compatibleSteadyMetric_eq,compatibleSteadyPotential_eq] at F

omit [SigmaCompactSpace M] in
private theorem reindex_phi {g' : SmoothRiemannianMetric I₃ M} {f' : C^∞⟮I₃,M;ℝ⟯}
    (hg : g' = g) (hf : f' = f) (F : EternalRicciFlow g' f') :
    (show EternalRicciFlow g f by rwa [hg,hf] at F).phi = F.phi := by
  subst g; subst f; rfl

theorem tensorSequenceFlow_phi {κ : ℝ} (h : SteadyNoncollapsed3 g f κ) :
    (tensorSequenceFlow h).phi = (compatibleSteadyFlow h).phi :=
  reindex_phi compatibleSteadyMetric_eq compatibleSteadyPotential_eq (compatibleSteadyFlow h)

omit [SigmaCompactSpace M] in
/-- On the marked slice t=1−τ the flow map is the identity. A coefficient
in the rescaled metric corresponds exactly to L times that coefficient in g. -/
theorem parabolicSolitonTensor_marked_error (flow : EternalRicciFlow g f) {L : ℝ} (hL : 0<L)
    (H : T₂) (a τ : ℝ) (x : M) :
    let s := (1-τ)-(1-τ)
    metricTensorNorm (normalizedSolitonMetric flow L hL s)
      (parabolicSolitonTensor flow L H s - a • metricRicci (normalizedSolitonMetric flow L hL s)) x =
        metricTensorNorm g (H - (L*a) • metricRicci g) x := by
  dsimp only
  rw [parabolicSolitonTensor_ricci_difference,parabolicSolitonTensor_norm flow hL,
    sub_self,mul_zero,flow.phi_zero]
  rfl

/-- Hamilton's constant and the estimate constant are chosen before the
decay exponent, tensor, or inner level. The normalized representative and its
large inner deviation are the same ones used for the parabolic equation. -/
theorem steady_nonricci_parabolic_tensor_sequence {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (p : M) (hu : ∀ z, 1 ≤ shiftedPotential f p z) :
    ∃ C > (0:ℝ), ∃ K > (0:ℝ),
      (∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C) ∧
      ∀ {ε : ℝ}, ε ≤ 1 → ∀ A : T₂, A ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) ε →
      (¬ ∃ a : ℝ, A = a • metricRicci g) → ∀ {τ : ℝ}, τ ∈ Ioo (0:ℝ) 1 →
        ∃ (r a : ℕ → ℝ) (q : ℕ → M) (hp : ∀ n, 0<r n/C),
        let H := fun n => normalizedKernelRepresentative g (shiftedPotential f p) A (r n) (a n)
        let flow := tensorSequenceFlow h
        let G := fun n t => normalizedSolitonMetric flow (r n/C) (hp n) (t-(1-τ))
        let P := fun n t => parabolicSolitonTensor flow (r n/C) (H n) (t-(1-τ))
        Tendsto r atTop atTop ∧
        (∀ n, shiftedPotential f p (q n) = τ*r n ∧
          levelRicciDeviation g (shiftedPotential f p) (H n) (r n) = 1 ∧
          (2*τ^ε)⁻¹ ≤ levelRicciDeviation g (shiftedPotential f p) (H n) (τ*r n)) ∧
        (∀ n t x v w, P n t x (vec2 v w) = P n t x (vec2 w v)) ∧
        (∀ n t x v w, HasDerivAt (fun s => (G n s).inner x v w)
          (-2*ricciTensor (G n t) x v w) t) ∧
        (∀ n t x v w, HasDerivAt (fun s => P n s x (vec2 v w))
          (tensorLichnerowiczAt (G n t) (P n t) x v w) t) ∧
        (∀ {δ T D : ℝ}, 0<δ → T<1 → 0≤D → ∀ᶠ n in atTop, ∀ t ∈ Icc δ T, ∀ x : M,
          riemannianEDistOf g (q n) x ≤ ENNReal.ofReal (D*Real.sqrt (r n/C)) →
          metricTensorNorm (G n t) (P n t) x ≤ K/(1-t)) := by
  obtain ⟨C,hC,hid⟩ := hamilton_constant_positive h
  obtain ⟨_,b,_,hb,hcmp⟩ := steady_scalar_comparison_at_minimum h p hu
  obtain ⟨B,hB,hseq⟩ := steady_nonricci_normalized_tensor_sequence h p hu
  refine ⟨C,hC,2*B,by positivity,hid,?_⟩
  intro ε hε A hA hnon τ hτ
  obtain ⟨r,a,q,hr,hdata⟩ := hseq hε A hA hnon hτ.1 hτ.2
  have hp (n) : 0 < r n := pos_of_mul_pos_right (by linarith [(hdata n).1] : 0<τ*r n) hτ.1.le
  refine ⟨r,a,q,fun n => div_pos (hp n) hC,hr,?_,?_,?_,?_,?_⟩
  · exact fun n => ⟨(hdata n).2.1,(hdata n).2.2.2.2.2.1,(hdata n).2.2.2.2.2.2.2⟩
  · intro n t x v w
    let H := normalizedKernelRepresentative g (shiftedPotential f p) A (r n) (a n)
    have hsym := ((mem_decayingSymmetricTensorKernel_iff g f (shiftedPotential f p) ε H).mp
      (hdata n).2.2.2.1).2.1
    let φ := (tensorSequenceFlow h).phi ((r n/C)*(t-(1-τ)))
    change (r n/C)⁻¹ * pullbackTensor02FieldCross φ H x (vec2 v w) =
      (r n/C)⁻¹ * pullbackTensor02FieldCross φ H x (vec2 w v)
    rw [pullbackTensor_pair,pullbackTensor_pair,hsym (φ x)]
  · intro n t x v w
    have hd := (normalizedSolitonMetric_hasDerivAt (tensorSequenceFlow h) (div_pos (hp n) hC)
      (t-(1-τ)) x v w).comp t ((hasDerivAt_id t).sub_const (1-τ))
    simpa only [Function.comp_def,id_eq,mul_one] using hd
  · intro n t x v w
    let H := normalizedKernelRepresentative g (shiftedPotential f p) A (r n) (a n)
    have hk := ((mem_decayingSymmetricTensorKernel_iff g f (shiftedPotential f p) ε H).mp
      (hdata n).2.2.2.1).1
    have hd := (parabolicSolitonTensor_heat (tensorSequenceFlow h) h.steady H hk
      (div_pos (hp n) hC) (t-(1-τ)) x v w).comp t ((hasDerivAt_id t).sub_const (1-τ))
    simpa only [Function.comp_def,id_eq,mul_one] using hd
  · intro δ T D hδ hT hD
    exact parabolicSolitonTensor_slab_bound (tensorSequenceFlow h) p hC hb.le hB.le hτ hid
      (fun z => ⟨(steady_scalar_positive h z).le,(hcmp z).2⟩) hr hp q (fun n => (hdata n).2.1)
      _ (fun n => (hdata n).2.2.2.2.2.2.1) hδ hT hD

end BryantVerification.Killing
