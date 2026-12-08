import BryantSymmetry.ShrinkingHeatGradient
import DifferentialGeometry.Geometry.Operator.WeightedLaplacianTensorNorm
import DifferentialGeometry.Geometry.Metric.TensorInner.Tensor0S.Coordinates.MetricComparison
import DifferentialGeometry.Geometry.Metric.TensorInner.FiberMetric.Tensor0SMetricIneq
import DifferentialGeometry.Geometry.Metric.TensorInner.Tensor0S.Scaling

/-! Maximum estimates for the damped tensor heat equations of the cylinder components. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators Topology

namespace BryantVerification.CylinderHeat
open DifferentialGeometry DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {F : Type*} [TopologicalSpace F] {I : ModelWithCorners ℝ E F}
  {M : Type*} [TopologicalSpace M] [ChartedSpace F M] [IsManifold I ∞ M]

/-- Time derivative of the squared norm with a fixed metric, given derivatives
of the evaluations on fixed tangent vectors. -/
theorem fixed_tensor_normSq_hasDerivAt (g : SmoothRiemannianMetric I M) (x : M)
    {k : ℕ} (A : ℝ → Tensor0SSpace k I x) (D : Tensor0SSpace k I x) (t : ℝ)
    (h : ∀ v, HasDerivAt (fun z => A z v) (D v) t) :
    HasDerivAt (fun z => normSq0S g x k (A z)) (2 * inner0S g x k D (A t)) t := by
  classical
  obtain ⟨b, hb⟩ := exists_orthonormal_basis g x
  have hI := metricInverseInBasis_identity_of_orthonormal g b hb
  simp only [normSq0S_identity_eq_sum_sq g x k b hI, inner0S_eq_coord g x k b _ hI,
    coordInner0S_identity_eq_sum, Finset.mul_sum]
  apply HasDerivAt.fun_sum
  intro i _
  have hd := (h (fun j => b (i j))).pow 2
  convert hd using 1 <;> first | rfl | (simp only [tensor0SComponent, Nat.cast_ofNat]; ring)

variable [I.Boundaryless] [T2Space M] [CompactSpace M]
local notation "Tk" k => Tensor0SField (I := I) (M := M) (n := ∞) k

/-- For the time variable shifted to start at zero, the remaining shrink time is
`R-t`. The zero-potential weighted rough Laplacian is the connection Laplacian.
The conclusion bounds the squared norm by the exact damping power. -/
theorem shrinking_damped_tensor_heat_bound (g : SmoothRiemannianMetric I M)
    {k : ℕ} (A : ℝ → Tk k) {R T μ C : ℝ} (hR : 0 < R) (hT : T < R)
    (hc : ContinuousOn (fun z : ℝ × M => normSq0S g z.2 k (A z.1 z.2)) (Icc 0 T ×ˢ univ))
    (hpde : ∀ s ∈ Icc 0 T, 0 < s → ∀ x v, HasDerivAt (fun t => A t x v)
      (((2*(R-s))⁻¹ • (weightedRoughLaplacian0S g (ContMDiffMap.const 0) (A s) x -
        μ • A s x)) v) s)
    (hi : ∀ x, normSq0S g x k (A 0 x) ≤ C) :
    ∀ s ∈ Icc 0 T, ∀ x, normSq0S g x k (A s x) ≤ (C/R^μ) * (R-s)^μ := by
  let e := fun t x => normSq0S g x k (A t x)
  let w := fun t : ℝ => (R-t)^(-μ)
  let v := fun t x => w t * e t x
  have he (s : ℝ) : ContMDiff I 𝓘(ℝ,ℝ) ∞ (e s) := normSq0S_smooth g (A s)
  have hv (s : ℝ) : ContMDiff I 𝓘(ℝ,ℝ) ∞ (v s) := contMDiff_const.mul (he s)
  have hr (s : ℝ) (hs : s ∈ Icc 0 T) : 0 < R-s := sub_pos.mpr (hs.2.trans_lt hT)
  have hwc : ContinuousOn (fun z : ℝ × M => w z.1) (Icc 0 T ×ˢ univ) :=
    (continuous_const.sub continuous_fst).continuousOn.rpow_const (fun z hz => Or.inl (hr z.1 hz.1).ne')
  have hwd (s : ℝ) (hs : s ∈ Icc 0 T) : HasDerivAt w (w s * μ/(R-s)) s := by
    have hd := ((hasDerivAt_const s R).sub (hasDerivAt_id s)).rpow_const (p := -μ) (Or.inl (hr s hs).ne')
    apply hd.congr_deriv
    change (0-1) * -μ * (R-s)^(-μ-1) = (R-s)^(-μ)*μ/(R-s)
    rw [Real.rpow_sub_one (hr s hs).ne']
    ring
  let L := fun s x => weightedRoughLaplacian0S g (ContMDiffMap.const 0) (A s) x
  have hed (s : ℝ) (hs : s ∈ Icc 0 T) (hs0 : 0 < s) (x : M) :
      HasDerivAt (fun z => e z x)
        ((2*(R-s))⁻¹ * (2*inner0S g x k (L s x) (A s x)-2*μ*e s x)) s := by
    have hd := fixed_tensor_normSq_hasDerivAt g x (fun z => A z x) _ s (hpde s hs hs0 x)
    convert hd using 1
    simp only [_root_.Tensor0SBundle.inner0S_smul_left, inner0S_sub_left]
    change _ = 2 * ((2*(R-s))⁻¹ * (inner0S g x k (L s x) (A s x) - μ * e s x))
    ring
  have hbochner (s : ℝ) (x : M) : 2*inner0S g x k (L s x) (A s x) ≤ ΔG g ⟨e s, he s⟩ x := by
    have h := weightedLaplacian_normSq0S g (ContMDiffMap.const 0) (A s) x
    rw [weightedLaplacian_apply] at h
    change ΔG g ⟨e s, he s⟩ x - g.inner x (gradFun g (fun _ : M => 0) x) _ = _ at h
    rw [DifferentialGeometry.Geometry.Operator.gradFun_const] at h
    simp only [map_zero, zero_apply, sub_zero] at h
    exact h.symm ▸ le_add_of_nonneg_right (mul_nonneg zero_le_two (normSq0S_nonneg _ _ _ _))
  have hP (s : ℝ) (hs : s ∈ Icc 0 T) (hs0 : 0 < s) (x : M) :
      deriv (fun z => v z x) s ≤ (2*(R-s))⁻¹ * ΔG g ⟨v s, hv s⟩ x := by
    change deriv (w * fun z => e z x) s ≤ (2*(R-s))⁻¹ *
      ΔG g ⟨fun y => w s * e s y, contMDiff_const.mul (he s)⟩ x
    rw [((hwd s hs).mul (hed s hs hs0 x)).deriv, smooth_laplacian_const_mul g _ (he s)]
    have hn := (hr s hs).ne'
    have hw := Real.rpow_pos_of_pos (hr s hs) (-μ)
    calc _ = ((2*(R-s))⁻¹ * w s) * (2*inner0S g x k (L s x) (A s x)) := by field_simp; ring
         _ ≤ _ := by rw [mul_assoc]; exact mul_le_mul_of_nonneg_left
                       (mul_le_mul_of_nonneg_left (hbochner s x) hw.le)
                       (inv_nonneg.mpr (mul_nonneg zero_le_two (hr s hs).le))
  have hmax := compact_heat_maximum g v hv (fun s => (2*(R-s))⁻¹) (hwc.mul hc)
    (fun s hs hpos x => ((hwd s hs).mul (hed s hs hpos x)).differentiableAt)
    (fun s hs => inv_nonneg.mpr (mul_nonneg zero_le_two (hr s hs).le)) hP
    (C := w 0 * C) (fun x => mul_le_mul_of_nonneg_left (hi x) (Real.rpow_nonneg (by linarith) _))
  intro s hs x
  have hm := hmax s hs x
  change (R-s)^(-μ) * _ ≤ (R-0)^(-μ) * C at hm
  rw [sub_zero, Real.rpow_neg (hr s hs).le, Real.rpow_neg hR.le, ← div_eq_inv_mul,
    ← div_eq_inv_mul] at hm
  exact (div_le_iff₀ (Real.rpow_pos_of_pos (hr s hs) μ)).mp hm

/-- In the shrinking metric the rank contributes one inverse scale per covariant
slot to the squared norm. Damping at least the rank compensates for every slot.
This covers the mixed one-form (rank one, damping one) and the horizontal
trace-free component (rank two, damping four) of the split cylinder equation. -/
theorem shrinking_damped_tensor_scaled_bound (g : SmoothRiemannianMetric I M)
    {k : ℕ} (A : ℝ → Tk k) {R T μ C : ℝ} (hR : 0 < R) (hT : T < R)
    (hμ : (k:ℝ) ≤ μ) (hC : 0 ≤ C)
    (hc : ContinuousOn (fun z : ℝ × M => normSq0S g z.2 k (A z.1 z.2)) (Icc 0 T ×ˢ univ))
    (hpde : ∀ s ∈ Icc 0 T, 0 < s → ∀ x v, HasDerivAt (fun t => A t x v)
      (((2*(R-s))⁻¹ • (weightedRoughLaplacian0S g (ContMDiffMap.const 0) (A s) x -
        μ • A s x)) v) s)
    (hi : ∀ x, normSq0S g x k (A 0 x) ≤ C) :
    ∀ s, ∀ hs : s ∈ Icc 0 T, ∀ x,
      normSq0S (scaleMetric (2*(R-s)) (by linarith [hs.2]) g) x k (A s x) ≤ C/(2*R)^k := by
  intro s hs x
  have hr : 0 < R-s := sub_pos.mpr (hs.2.trans_lt hT)
  have he := shrinking_damped_tensor_heat_bound g A hR hT hc hpde hi s hs x
  have hpow (a : ℝ) (ha : 0 < a) : a^μ = a^k * a^(μ-(k:ℝ)) := by
    conv_lhs => rw [show μ = (k:ℝ)+(μ-k) by ring, Real.rpow_add ha, Real.rpow_natCast]
  rw [hpow R hR, hpow (R-s) hr] at he
  have hd := Real.rpow_le_rpow hr.le (sub_le_self R hs.1) (sub_nonneg.mpr hμ)
  have hpos := Real.rpow_pos_of_pos hR (μ-k)
  rw [normSq0S_scale]
  calc _ ≤ ((2*(R-s))⁻¹)^k * (C/(R^k*R^(μ-(k:ℝ))) * ((R-s)^k * (R-s)^(μ-(k:ℝ)))) :=
           mul_le_mul_of_nonneg_left he (by positivity)
       _ ≤ ((2*(R-s))⁻¹)^k * (C/(R^k*R^(μ-(k:ℝ))) * ((R-s)^k * R^(μ-(k:ℝ)))) := by
           gcongr
       _ = _ := by rw [inv_pow, mul_pow, mul_pow]; field_simp

end BryantVerification.CylinderHeat
