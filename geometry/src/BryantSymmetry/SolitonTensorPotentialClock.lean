import BryantSymmetry.SolitonTensorPullback
import BryantSymmetry.SteadyPotentialTime
import DifferentialGeometry.Geometry.Metric.SmoothLipschitz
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

open BryantVerification.VectorTransport DifferentialGeometry.Geometry.Riemannian

omit [T2Space M] [SigmaCompactSpace M] in
/-- On a ball of the soliton metric the shifted potential varies by at most
the square root of the Hamilton constant times the radius. -/
theorem shiftedPotential_ball_oscillation (p q x : M) {C R : ℝ} (hR : 0≤R)
    (hg : ∀ y, g.inner y (gradFun g f y) (gradFun g f y) ≤ C)
    (hx : riemannianEDistOf g q x ≤ ENNReal.ofReal R) :
    |shiftedPotential f p x - shiftedPotential f p q| ≤ Real.sqrt C * R := by
  let u := shiftedPotential f p
  apply abs_sub_le_mul_of_mfderiv_bound_on_ball g (f := fun y => u y)
    (u.contMDiff.of_le (by simp)) q (ρ := R+1) (Real.sqrt_nonneg C) _ hR (by linarith) hx
  intro z _ v
  have he := abs_inner_le_sqrt_mul_sqrt g z (gradFun g u z) v
  have hu : gradFun g u z = -gradFun g f z := (shiftedPotential_gradient p z).trans (paperPotential_gradient z)
  have hn : g.inner z (gradFun g u z) (gradFun g u z) ≤ C := by rw [hu]; simpa only [map_neg,neg_apply,neg_neg] using hg z
  have hv : (show ℝ from mfderiv I₃ 𝓘(ℝ) u z v) = g.inner z (gradFun g u z) v := by
    exact (inner_gradientFun g u z v).symm
  rw [hv]
  exact he.trans (mul_le_mul_of_nonneg_right (Real.sqrt_le_sqrt hn) (Real.sqrt_nonneg _))

omit [SigmaCompactSpace M] in
/-- At parabolic time 1−τ the spatial map is the identity. The clock has
speed r/C, where C = R + |∇f|². Quantitative error at an individual point
for any time on an interior slab. -/
theorem solitonTensor_potential_clock (flow : EternalRicciFlow g f) (p y : M)
    {r C b τ t m E : ℝ} (hr : 0<r) (hC : 0<C) (hb : 0≤b)
    (hτ : τ ∈ Ioo (0:ℝ) 1) (ht : t ∈ Ico (0:ℝ) 1)
    (hm : 0 < m) (hmτ : m≤τ) (hmt : m≤1-t)
    (he : |shiftedPotential f p y - τ*r| ≤ E) (hsmall : E ≤ m*r/2)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z) :
    |shiftedPotential f p (flow.phi ((r/C)*(t-(1-τ))) y) - r*(1-t)| ≤ E+2*b/(C*m) := by
  let L := r/C
  let s := t-(1-τ)
  let γ := fun a : ℝ => flow.phi (L*a) y
  let U := fun a => shiftedPotential f p (γ a)
  let F := fun a => U a - r*(τ-a)
  have hL : 0<L := div_pos hr hC
  have hLC : L*C=r := div_mul_cancel₀ r hC.ne'
  have henergy (z : M) : g.inner z (gradFun g f z) (gradFun g f z) ≤ C := by linarith [hid z,(hR z).1]
  have hU : U 0 = shiftedPotential f p y := by simp only [U,γ,mul_zero,flow.phi_zero]; rfl
  have hF0 : |F 0| ≤ E := by simpa only [F,hU,sub_zero,mul_comm r τ] using he
  have hder (a : ℝ) : HasDerivAt F (L*metricScalarAt g (γ a)) a := by
    have h := (scaled_shiftedPotential_hasDerivAt flow p y L a).sub
      (((hasDerivAt_const a τ).sub (hasDerivAt_id a)).const_mul r)
    apply h.congr_deriv
    change -L*g.inner (γ a) (gradFun g f (γ a)) (gradFun g f (γ a))-r*(0-1) = _
    nlinarith [congrArg (fun k : ℝ => L*k) (hid (γ a))]
  have hlow (a : ℝ) (ha : a ∈ uIcc 0 s) : m*r/2 ≤ U a := by
    have h0 := (abs_le.mp he).1
    by_cases h : a≤0
    · have hh := (VectorTransport.flow_potential_between flow p y hL.le henergy h).1
      change U 0 ≤ U a at hh
      rw [hU] at hh
      nlinarith [mul_le_mul_of_nonneg_right hmτ hr.le]
    · have hh := (VectorTransport.flow_potential_between flow p y hL.le henergy (le_of_not_ge h)).2
      change U 0 ≤ U a + C*L*(a-0) at hh
      rw [hU,mul_comm C L,hLC,sub_zero] at hh
      have hle : a ≤ s := by
        have hma : a ≤ max 0 s := ha.2
        exact (le_max_iff.mp hma).resolve_left h
      have hfrac : m≤τ-a := by dsimp [s] at hle; linarith
      nlinarith [mul_le_mul_of_nonneg_right hfrac hr.le]
  have bound (a : ℝ) (ha : a ∈ uIcc 0 s) : ‖L*metricScalarAt g (γ a)‖ ≤ 2*b/(C*m) := by
    rw [Real.norm_eq_abs,abs_of_nonneg (mul_nonneg hL.le (hR _).1)]
    have hpos : 0<U a := lt_of_lt_of_le (by positivity : 0 < m*r/2) (hlow a ha)
    have hb' := (le_div_iff₀ hpos).mp (hR (γ a)).2
    apply (le_div_iff₀ (mul_pos hC hm)).mpr
    nlinarith [mul_le_mul_of_nonneg_left (hlow a ha) (hR (γ a)).1,
      show L * metricScalarAt g (γ a) * (C*m) = metricScalarAt g (γ a)*(L*C)*m by ring,
      show metricScalarAt g (γ a)*(L*C)*m = metricScalarAt g (γ a)*r*m by rw [hLC]]
  have hdiff := Convex.norm_image_sub_le_of_norm_hasDerivWithin_le
    (fun a (_ : a ∈ uIcc 0 s) => (hder a).hasDerivWithinAt) bound (convex_uIcc 0 s)
    left_mem_uIcc right_mem_uIcc
  rw [Real.norm_eq_abs,Real.norm_eq_abs,sub_zero] at hdiff
  have hs : |s|≤1 := by dsimp [s]; apply abs_le.mpr; constructor <;> linarith [hτ.1,hτ.2,ht.1,ht.2]
  have hinc := hdiff.trans (mul_le_mul_of_nonneg_left hs (by positivity))
  rw [mul_one] at hinc
  have htotal := abs_add_le (F s - F 0) (F 0)
  rw [sub_add_cancel] at htotal
  change |U s - r*(1-t)| ≤ _
  rw [show 1-t=τ-s by dsimp [s]; ring]
  exact htotal.trans (by linarith)

end BryantVerification.Killing
