import BryantSymmetry.CylinderTangentialEstimate
import BryantSymmetry.PotentialDrift
import DifferentialGeometry.Geometry.Metric.Family.Regularity.Gradient
import DifferentialGeometry.Geometry.Metric.Family.Stationary
import DifferentialGeometry.Geometry.Metric.TensorInner.Tensor0S.Scaling

/-! Linear decay of scalar heat oscillation on the shrinking round sphere. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology

namespace BryantVerification.CylinderHeat
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Analysis.Parabolic.Harnack DifferentialGeometry.Analysis.Elliptic
open DifferentialGeometry.Integral.L2 DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular BryantVerification.CylinderVector
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

local notation "S" => SpatialNeckSphere
local notation "g" => roundAngularMetric
local notation "Scalar" => C^∞⟮𝓡 2,S;ℝ⟯
private abbrev D := RealTimeInterval.openInterval 0 1 (1/2) (by constructor <;> norm_num)

/-- Dividing the gradient of a scalar heat solution by the remaining shrink time
changes its Ricci term to the one in the tangential vector equation. -/
theorem shrinking_heat_gradient_vector_pde (u : ℝ → Scalar)
    (hu : ContMDiffOn (𝓘(ℝ).prod (𝓡 2)) 𝓘(ℝ) ∞ (fun z : ℝ × S => u z.1 z.2) (Ioo 0 1 ×ˢ univ))
    (hpde : ∀ t ∈ Ioo (0:ℝ) 1, ∀ y, HasDerivAt (fun s => u s y) (ΔG g (u t) y/(2*(1-t))) t) :
    let W := fun t => (1-t)⁻¹ • gradG g (u t)
    SphereFamilySmoothOn W (Ioo 0 1) ∧ ShrinkingVectorPDE W u := by
  let W := fun t => (1-t)⁻¹ • gradG g (u t)
  change SphereFamilySmoothOn W (Ioo 0 1) ∧ ShrinkingVectorPDE W u
  have hcg (c : ℝ) (s : ℝ) (y : S) : gradFun g (fun x => c*u s x) y = c • gradG g (u s) y :=
    DifferentialGeometry.Geometry.Operator.gradFun_const_smul g c ((u s).contMDiff.mdifferentiable (by simp) y)
  constructor
  · have hc : ContMDiffOn (𝓘(ℝ).prod (𝓡 2)) 𝓘(ℝ) ∞
        (fun z : ℝ × S => (1-z.1)⁻¹ * u z.1 z.2) (Ioo 0 1 ×ˢ univ) :=
      ((contMDiffOn_const.sub contMDiffOn_fst).inv₀ (fun z hz => sub_ne_zero.mpr hz.1.2.ne')).mul hu
    have hG := (metricFamilySmoothOn_stationary g D).gradient_joint_contMDiffOn
      (f := fun z : ℝ × S => (1-z.1)⁻¹ * u z.1 z.2) hc
    have hrev := hG.comp (contMDiffOn_snd.prodMk contMDiffOn_fst)
      (s := (univ : Set S) ×ˢ Ioo 0 1) (fun z hz => ⟨hz.2,hz.1⟩)
    change ContMDiffOn _ _ _ (fun z : S × ℝ => TotalSpace.mk' _ z.1
      (gradientFun g (fun y => (1-z.2)⁻¹*u z.2 y) z.1)) _ at hrev
    simp only [gradient_eq_gradFun, hcg] at hrev
    with_unfolding_all exact hrev
  apply (shrinking_vector_pde_components W u).mpr
  refine ⟨fun t ht y => ?_, hpde⟩
  let X := gradG g (u t)
  let c := (2*(1-t))⁻¹
  have hc : 1-t ≠ 0 := sub_ne_zero.mpr ht.2.ne'
  have hdt := gradientFun_time_deriv (D := D) g (fun s y => u s y) hu (t := t) ht (x := y)
  have heq : (fun y => deriv (fun s => u s y) t) = c • (ΔG g (u t) : S → ℝ) := by
    funext z
    rw [(hpde t ht z).deriv]
    exact div_eq_inv_mul _ _
  simp only [gradient_eq_gradFun, heq,
    DifferentialGeometry.Geometry.Operator.gradFun_const_smul g c ((Δ_g_contMDiff g (u t)).mdifferentiable (by decide) y)] at hdt
  have hid := laplacian_grad_eq_grad_laplacian_plus_ricciSharp g (u t).contMDiff y
    (heartOfBochnerInner_holds g (u t).contMDiff y)
  rw [round_ricciSharp] at hid
  change rawBundleConnLap g (LeviCivita g) X y = gradFun g (ΔG g (u t)) y + X y at hid
  have hlc : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  have hscale := rawBundleConnLap_const_smul g (LeviCivita g) hlc X
    (X.contMDiff.of_le (by decide)) (1-t)⁻¹ y
  have hweight : HasDerivAt (fun z : ℝ => (1-z)⁻¹) ((1-t)⁻¹*(1-t)⁻¹) t := by
    have hd := (((hasDerivAt_id t).const_sub 1).inv hc)
    convert hd using 1 <;> first | rfl | (dsimp; field_simp)
  have hd := hweight.smul hdt
  change HasDerivAt (fun z => (1-z)⁻¹ • gradFun g (u z) y) _ t
  apply hd.congr_deriv
  change _ = c • (rawBundleConnLap g (LeviCivita g) (fun z => (1-t)⁻¹ • X z) y + (1-t)⁻¹ • X y)
  rw [hscale, hid]
  change _ • (c • gradFun g (ΔG g (u t)) y) + _ • X y = _
  simp only [smul_add, smul_smul]
  have hcoef : (1-t)⁻¹*(1-t)⁻¹ = c*(1-t)⁻¹ + c*(1-t)⁻¹ := by dsimp [c]; field_simp; ring
  rw [hcoef, add_smul, mul_comm (1-t)⁻¹ c]
  abel

private theorem gradient_at_quarter (u : ℝ → Scalar)
    (hu : ContMDiffOn (𝓘(ℝ).prod (𝓡 2)) 𝓘(ℝ) ∞ (fun z : ℝ × S => u z.1 z.2) (Ioo 0 1 ×ˢ univ))
    (hpde : ∀ t ∈ Ioo (0:ℝ) 1, ∀ y, HasDerivAt (fun s => u s y) (ΔG g (u t) y/(2*(1-t))) t)
    {B : ℝ} (hinit : ∀ y, (u (1/8) y)^2 ≤ B) (y : S) :
    normGradSqFun g (u (1/4)) y ≤ 8*B := by
  obtain ⟨v, hv, heq, hev⟩ := scalarFamily_extend_time_slab (fun t y => u t y) hu isOpen_Ioo
    (a := 1/8) (b := 1/4) (by norm_num)
    (by intro t ht; constructor <;> linarith [ht.1,ht.2])
  let w := fun t y => v (t+1/8) y
  have hw : SmoothScalarFamily (I := 𝓡 2) w :=
    hv.comp ((contMDiff_fst.add contMDiff_const).prodMk contMDiff_snd)
  let a := fun s : ℝ => 1/(2*(1-(s+1/8)))
  have ha (s : ℝ) (hs : s ∈ Icc (0:ℝ) (1/8)) : 1/2 ≤ a s := by
    apply (le_div_iff₀ (by linarith [hs.2] : 0 < 2*(1-(s+1/8)))).mpr
    linarith [hs.1]
  have hp (s : ℝ) (hs : s ∈ Icc (0:ℝ) (1/8)) (_ : 0 < s) (x : S) :
      HasDerivAt (fun z => w z x) (a s * ΔG g ⟨w s,scalarFamily_slice hw s⟩ x) s := by
    have hsl : s+1/8 ∈ Icc (1/8:ℝ) (1/4) := ⟨by linarith [hs.1],by linarith [hs.2]⟩
    have ht : s+1/8 ∈ Ioo (0:ℝ) 1 := ⟨by linarith [hs.1],by linarith [hs.2]⟩
    have hd := ((hpde (s+1/8) ht x).congr_of_eventuallyEq (hev _ hsl x)).comp s
      ((hasDerivAt_id s).add_const (1/8:ℝ))
    have hslice : (⟨w s,scalarFamily_slice hw s⟩ : Scalar) = u (s+1/8) := by
      ext z
      exact congrFun (heq _ hsl) z
    rw [hslice]
    convert hd using 1 <;> first | rfl | (dsimp [a]; ring)
  have hi (x : S) : (w 0 x)^2 ≤ B := by
    simp only [w,zero_add]
    rw [heq _ ⟨le_rfl,by norm_num⟩]
    exact hinit x
  have hb := heat_bernstein_gradient_bound g w hw a
    (fun x z => (roundAngular_ricci x z).symm ▸ metric_inner_self_nonneg g x z) ha hp hi
    (1/8) ⟨by norm_num,le_rfl⟩ y
  change (1/8:ℝ)*normGradSqFun g (v (1/8+1/8)) y + (v (1/8+1/8) y)^2 ≤ B at hb
  norm_num only [show (1/8:ℝ)+1/8 = 1/4 by norm_num] at hb
  rw [heq _ ⟨by norm_num, le_rfl⟩] at hb
  nlinarith [sq_nonneg (u (1/4) y)]

/-- Sharp-order oscillation of the horizontal trace. One early-time bound on the
scalar solution controls all late slices with the linear factor needed to offset
the inverse metric on the horizontal two-tensor. -/
theorem roundSphere_heat_oscillation_linear :
    ∃ N > (0:ℝ), ∀ (u : ℝ → Scalar),
      ContMDiffOn (𝓘(ℝ).prod (𝓡 2)) 𝓘(ℝ) ∞ (fun z : ℝ × S => u z.1 z.2) (Ioo 0 1 ×ˢ univ) →
      (∀ t ∈ Ioo (0:ℝ) 1, ∀ y, HasDerivAt (fun s => u s y) (ΔG g (u t) y/(2*(1-t))) t) →
      ∀ {B : ℝ}, 0 ≤ B → (∀ y, (u (1/8) y)^2 ≤ B) →
      ∀ t ∈ Ico (1/2:ℝ) 1, ∀ p q, |u t q-u t p| ≤ N*Real.sqrt B*(1-t) := by
  obtain ⟨C,hC,hbound⟩ := angularHeat_pointwise_after_delay
    (by simp : Module.finrank ℝ (EuclideanSpace ℝ (Fin 2))=2) g roundAngular_ricci
    (δ := 1/8) (by norm_num) (by norm_num)
  let K : ℝ := 1 + C ^ 2 * 16 * roundAngularVolume
  have hK : 0 < K := by have := roundAngularVolume_nonneg; dsimp [K]; positivity
  refine ⟨Real.pi*Real.sqrt K, mul_pos Real.pi_pos (Real.sqrt_pos.mpr hK),
    fun u hu hpde {B} hB hi t ht p q => ?_⟩
  let W := fun t => (1-t)⁻¹ • gradG g (u t)
  obtain ⟨hW, hWp⟩ := shrinking_heat_gradient_vector_pde u hu hpde
  have hinit (y : S) : roundAngularMetric.inner y (W (1/4) y) (W (1/4) y) ≤ 16*B := by
    have he := gradient_at_quarter u hu hpde hi y
    change roundAngularMetric.inner y (gradG g (u (1/4)) y) (gradG g (u (1/4)) y) ≤ 8*B at he
    change roundAngularMetric.inner y ((1-(1/4:ℝ))⁻¹ • gradG g (u (1/4)) y) ((1-(1/4:ℝ))⁻¹ • _) ≤ _
    simp only [map_smul, smul_apply, smul_eq_mul]
    rw [show (1-(1/4:ℝ))⁻¹ = 4/3 by norm_num]
    nlinarith
  have hL2 := vectorFlat_l2_bound (W (1/4)) hinit
  have hgrad (y : S) : Real.sqrt (normGradSqFun g (u t) y) ≤
      Real.sqrt K * Real.sqrt B * (1-t) := by
    have hpt := hbound (cylinderLogTime t) (cylinderLogTime_lower ht)
      (vectorFlatCc g (W (1/4))) (vectorFlatCc g (W t))
      (shrinking_vector_semigroup W u hW hWp ht) y
    rw [vectorFlat_fiber_norm] at hpt
    have hlim : roundAngularMetric.inner y (W t y) (W t y) ≤ K*B := hpt.trans (by
      have := mul_le_mul_of_nonneg_left hL2 (sq_nonneg C)
      dsimp [K]
      linarith)
    have hr : 0 < 1-t := sub_pos.mpr ht.2
    have hcancel : (1-t) • W t y = gradG g (u t) y := by
      change (1-t) • ((1-t)⁻¹ • gradG g (u t) y) = gradG g (u t) y
      rw [smul_smul, mul_inv_cancel₀ hr.ne', one_smul]
    apply (Real.sqrt_le_iff).mpr
    refine ⟨by positivity, ?_⟩
    change roundAngularMetric.inner y (gradG g (u t) y) (gradG g (u t) y) ≤ _
    rw [← hcancel]
    simp only [map_smul, smul_apply, smul_eq_mul, mul_pow, Real.sq_sqrt hK.le, Real.sq_sqrt hB]
    nlinarith [mul_le_mul_of_nonneg_left hlim (sq_nonneg (1-t))]
  have hh := roundSphere_oscillation_of_gradient_bound (u t) (u t).contMDiff
    (by have := ht.2; positivity) hgrad p q
  linarith

open DifferentialGeometry.Tensor0SBundle

/-- After subtracting one multiple of the unit sphere metric on each slice,
the scalar horizontal component stays bounded in the actual shrinking metric. -/
theorem roundSphere_horizontal_trace_bound :
    ∃ K > (0:ℝ), ∀ (u : ℝ → Scalar),
      ContMDiffOn (𝓘(ℝ).prod (𝓡 2)) 𝓘(ℝ) ∞ (fun z : ℝ × S => u z.1 z.2) (Ioo 0 1 ×ˢ univ) →
      (∀ t ∈ Ioo (0:ℝ) 1, ∀ y, HasDerivAt (fun s => u s y) (ΔG g (u t) y/(2*(1-t))) t) →
      ∀ {B : ℝ}, 0 ≤ B → (∀ y, (u (1/8) y)^2 ≤ B) →
      ∀ t, ∀ ht : t ∈ Ico (1/2:ℝ) 1, ∃ c : ℝ, ∀ y,
        normSq0S (scaleMetric (2*(1-t)) (by linarith [ht.2]) g) y 2
          (u t y • metricTensor0S g y - c • metricTensor0S g y) ≤ K*B := by
  obtain ⟨N, hN, hosc⟩ := roundSphere_heat_oscillation_linear
  refine ⟨N^2/2, by positivity, fun u hu hpde {B} hB hi t ht => ?_⟩
  obtain ⟨p⟩ := (inferInstance : Nonempty S)
  refine ⟨u t p, fun y => ?_⟩
  have hr : 0 < 1-t := sub_pos.mpr ht.2
  obtain ⟨b,hb⟩ := exists_orthonormal_basis g y
  have hm := normSq0S_metricTensor0S_eq_card g b _ (metricInverseInBasis_identity_of_orthonormal g b hb)
  have hmet : normSq0S g y 2 (metricTensor0S g y) = 2 := by
    simpa [TangentSpace] using hm
  rw [← sub_smul, normSq0S_scale, normSq0S_smul, hmet, inv_pow, ← div_eq_inv_mul]
  apply (div_le_iff₀ (sq_pos_of_pos (mul_pos (by norm_num) hr))).mpr
  have hos := pow_le_pow_left₀ (abs_nonneg _) (hosc u hu hpde hB hi t ht p y) 2
  rw [sq_abs, mul_pow, mul_pow, Real.sq_sqrt hB] at hos
  nlinarith

/-- The purely axial coefficient has no inverse horizontal metric factor.
Its absolute supremum on any interior slice controls all later slices. -/
theorem roundSphere_heat_axial_bound (u : ℝ → Scalar)
    (hu : ContMDiffOn (𝓘(ℝ).prod (𝓡 2)) 𝓘(ℝ) ∞ (fun z : ℝ × S => u z.1 z.2) (Ioo 0 1 ×ˢ univ))
    (hpde : ∀ t ∈ Ioo (0:ℝ) 1, ∀ y, HasDerivAt (fun s => u s y) (ΔG g (u t) y/(2*(1-t))) t)
    {a t B : ℝ} (ha : 0 < a) (hat : a ≤ t) (ht : t < 1) (hi : ∀ y, |u a y| ≤ B) :
    ∀ y, |u t y| ≤ B := by
  let k := fun s : ℝ => 1/(2*(1-(s+a)))
  have hpar (s : ℝ) (hs : s ∈ Icc 0 (t-a)) : s+a ∈ Ioo (0:ℝ) 1 :=
    ⟨by linarith [hs.1],by linarith [hs.2]⟩
  have hsign (c : ℝ) (h0 : ∀ y, c*u a y ≤ B) (y : S) : c*u t y ≤ B := by
    let v := fun s x => c*u (s+a) x
    have hv (s : ℝ) : ContMDiff (𝓡 2) 𝓘(ℝ) ∞ (v s) := contMDiff_const.mul (u (s+a)).contMDiff
    have hvc : ContinuousOn (fun z : ℝ × S => v z.1 z.2) (Icc 0 (t-a) ×ˢ univ) :=
      continuousOn_const.mul (hu.continuousOn.comp
        ((continuous_fst.add continuous_const).prodMk continuous_snd).continuousOn
        (fun z hz => ⟨hpar _ hz.1,mem_univ _⟩))
    have hd (s : ℝ) (hs : s ∈ Icc 0 (t-a)) (x : S) :
        HasDerivAt (fun z => v z x) (k s * ΔG g ⟨v s,hv s⟩ x) s := by
      have h := ((hpde (s+a) (hpar s hs) x).comp s ((hasDerivAt_id s).add_const a)).const_mul c
      have hslice : (⟨(u (s+a) : S → ℝ),(u (s+a)).contMDiff⟩ : Scalar) = u (s+a) := by ext; rfl
      rw [smooth_laplacian_const_mul g _ (u (s+a)).contMDiff, hslice]
      convert h using 1 <;> first | rfl | (dsimp only [k,id_eq]; ring)
    have hm := compact_heat_maximum g v hv k hvc (fun s hs _ x => (hd s hs x).differentiableAt)
      (fun s hs => by have := (hpar s hs).2; dsimp [k]; positivity)
      (fun s hs _ x => (hd s hs x).deriv.le)
      (fun x => by simpa only [v,zero_add] using h0 x) (t-a) ⟨sub_nonneg.mpr hat,le_rfl⟩ y
    simpa only [v,sub_add_cancel] using hm
  intro y
  have hpos := hsign 1 (fun x => by simpa only [one_mul] using (le_abs_self _).trans (hi x)) y
  have hneg := hsign (-1) (fun x => by simpa only [neg_one_mul] using (neg_le_abs _).trans (hi x)) y
  exact abs_le.mpr ⟨by linarith, by linarith⟩

end BryantVerification.CylinderHeat
