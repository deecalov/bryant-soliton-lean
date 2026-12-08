import BryantSymmetry.RicciKernelNormalization
import BryantSymmetry.CubicWeight
import BryantSymmetry.VectorSublevelEstimate

/-! Anderson–Chow comparison for a symmetric solution of the steady tensor equation. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

/-- At a positive contact with a strict scalar supersolution, Bochner and Kato
contradict the scalar maximum principle. The square avoids differentiating the norm at zero. -/
private theorem no_positive_contact (h : SteadyNoncollapsed3 g f κ)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hT : tensorDriftField g f A = 0) (hsym : ∀ x v w, A x (vec2 v w) = A x (vec2 w v))
    (d : C^∞⟮model 3, M; ℝ⟯) (x : M) {c : ℝ} (hc : 0 < c) (hd : 0 < d x)
    (hstrict : metricScalarAt g x * weightedLaplacian g f d x <
      -(2 * normSq0S g x 2 (metricRicci g x) * d x))
    (htouch : tensorNormSquared g A x = c * (d x)^2)
    (hmax : IsLocalMax ((tensorNormSquared g A + (-c) • (d*d)) : M → ℝ) x) : False := by
  let N := tensorNormSquared g A
  let F := N + (-c) • (d*d)
  have hgrad0 : gradFun g F x = 0 :=
    gradientFun_eq_zero_of_isLocalMax g hmax (F.contMDiff.mdifferentiable (by simp) x)
  have hd' := d.contMDiff.mdifferentiable (by simp) x
  have hmul : gradFun g (d*d : C^∞⟮model 3, M; ℝ⟯) x =
      d x • gradFun g d x + d x • gradFun g d x := gradientFun_mul g hd' hd'
  have hadd := Operator.gradFun_add g (N.contMDiff.mdifferentiable (by simp) x)
    (((d*d).contMDiff.mdifferentiable (by simp) x).const_smul (-c))
  change gradFun g F x = gradFun g N x + gradFun g ((-c) • ((d*d : C^∞⟮model 3, M; ℝ⟯) : M → ℝ)) x at hadd
  rw [hadd, Operator.gradFun_const_smul g (-c) ((d*d).contMDiff.mdifferentiable (by simp) x),
    hmul, ← add_smul, smul_smul] at hgrad0
  have hg : gradFun g N x = (2*c*d x) • gradFun g d x := by
    have he := eq_neg_of_add_eq_zero_left hgrad0
    rw [← neg_smul] at he
    convert he using 2
    ring
  let G := normSq0S g x 3 (metricNabla0S g A x)
  let E := g.inner x (gradFun g d x) (gradFun g d x)
  have hk := tensor_normSq_gradient_bound g A x
  change g.inner x (gradFun g N x) (gradFun g N x) ≤ 4 * N x * G at hk
  rw [hg] at hk
  simp only [map_smul, smul_apply, smul_eq_mul] at hk
  change (2*c*d x) * ((2*c*d x) * E) ≤ 4 * N x * G at hk
  change N x = _ at htouch
  rw [htouch] at hk
  have hGE : c * E ≤ G := by
    apply le_of_mul_le_mul_left (a := 4*c*(d x)^2) _ (by positivity)
    nlinarith only [hk]
  let Icurv := inner0S g x 2 (curvatureActionField g A x) (A x)
  let Q := normSq0S g x 2 (metricRicci g x)
  let R := metricScalarAt g x
  have hAC := steady_andersonChow_pointwise_nonneg h A hsym x
  change 0 ≤ Q * N x + R * Icurv at hAC
  rw [htouch] at hAC
  have heq : weightedRoughLaplacian0S g f A x = (2 : ℝ) • curvatureActionField g A x :=
    sub_eq_zero.mp (show tensorDriftAt g f A x = 0 from DFunLike.congr_fun hT x)
  have hLN : weightedLaplacian g f N x = 4 * Icurv + 2 * G := by
    change weightedLaplacian g f (tensorNormSquared g A) x = _
    have hbochner : weightedLaplacian g f (tensorNormSquared g A) x =
        2 * inner0S g x 2 (weightedRoughLaplacian0S g f A x) (A x) + 2 * G :=
      weightedLaplacian_normSq0S g f A x
    rw [hbochner, heq, _root_.Tensor0SBundle.inner0S_smul_left]
    dsimp only [Icurv]
    ring
  have hLF := weighted_laplacian_nonpos_at_localMax g f F hmax
  rw [show F = N + (-c) • (d*d) from rfl, weightedLaplacian_add, weightedLaplacian_const_smul,
    weightedLaplacian_mul, hLN] at hLF
  change 4*Icurv + 2*G + -c * (d x * _ + d x * _ + 2*E) ≤ 0 at hLF
  have hR : 0 < R := steady_scalar_positive h x
  have hcontact : 2 * Icurv ≤ c * d x * weightedLaplacian g f d x := by linarith
  have h1 := mul_le_mul_of_nonneg_left hcontact hR.le
  have h2 := mul_lt_mul_of_pos_left hstrict (mul_pos hc hd)
  change c * d x * (R * _) < c * d x * (-(2*Q*d x)) at h2
  nlinarith only [hAC, h1, h2]

/-- On a compact set the boundary estimate `|A| ≤ B R` propagates to the interior,
including when the boundary bound is zero. No boundary regularity is required. -/
theorem steady_kernel_scalar_comparison (h : SteadyNoncollapsed3 g f κ)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hT : tensorDriftField g f A = 0) (hsym : ∀ x v w, A x (vec2 v w) = A x (vec2 w v))
    {K : Set M} (hK : IsCompact K) {B : ℝ} (hB : 0 ≤ B)
    (hb : ∀ y ∈ frontier K, metricTensorNorm g A y ≤ B * metricScalarAt g y) :
    ∀ x ∈ K, metricTensorNorm g A x ≤ B * metricScalarAt g x := by
  intro x hx
  let R : C^∞⟮model 3, M; ℝ⟯ := ⟨_, metricScalar_smooth g⟩
  have hR (y : M) : 0 < R y := steady_scalar_positive h y
  change metricTensorNorm g A x ≤ B * R x
  apply (div_le_iff₀ (hR x)).mp
  apply le_of_forall_pos_le_add
  intro η hη
  obtain ⟨z, _, hmin⟩ := hK.exists_isMinOn ⟨x, hx⟩ R.contMDiff.continuous.continuousOn
  let δ := η * (R z / 2)
  have hδ : 0 < δ := mul_pos hη (half_pos (hR z))
  let d : C^∞⟮model 3, M; ℝ⟯ := (B+η) • R - ContMDiffMap.const δ
  have hdval (y : M) : d y = (B+η)*R y - δ := rfl
  have hmajor (y : M) (hy : y ∈ K) : B * R y < d y := by
    rw [hdval]
    have hsmall : R z / 2 < R y := (half_lt_self (hR z)).trans_le (hmin hy)
    dsimp only [δ]
    nlinarith only [mul_lt_mul_of_pos_left hsmall hη]
  have hd (y : M) (hy : y ∈ K) : 0 < d y :=
    (mul_nonneg hB (hR y).le).trans_lt (hmajor y hy)
  let N := tensorNormSquared g A
  let ratio := fun y => N y / (d y)^2
  have hcont : ContinuousOn ratio K := N.contMDiff.continuous.continuousOn.div
    (d.contMDiff.continuous.pow 2).continuousOn (fun y hy => pow_ne_zero _ (hd y hy).ne')
  obtain ⟨y, hy, hmax⟩ := hK.exists_isMaxOn ⟨x, hx⟩ hcont
  have hcap : ratio y ≤ 1 := by
    by_contra! hlarge
    have hyi : y ∈ interior K := by
      by_contra hnot
      have hyb : y ∈ frontier K := ⟨subset_closure hy, hnot⟩
      have hnorm : metricTensorNorm g A y ≤ d y := (hb y hyb).trans (hmajor y hy).le
      have hsq := (Real.sqrt_le_iff.mp hnorm).2
      exact hlarge.not_ge ((div_le_one (sq_pos_of_pos (hd y hy))).mpr hsq)
    let c := ratio y
    have hc : 0 < c := zero_lt_one.trans hlarge
    have he : N y = c * (d y)^2 := (div_mul_cancel₀ _ (pow_ne_zero 2 (hd y hy).ne')).symm
    have hm : IsLocalMax ((N + (-c) • (d*d)) : M → ℝ) y := by
      filter_upwards [isOpen_interior.mem_nhds hyi] with w hw
      have hwK : w ∈ K := interior_subset hw
      have hwle := (div_le_iff₀ (sq_pos_of_pos (hd w hwK))).mp (hmax hwK)
      change N w + -c * (d w * d w) ≤ N y + -c * (d y * d y)
      change N w ≤ c * _ at hwle
      nlinarith only [hwle, he]
    apply no_positive_contact h A hT hsym d y hc (hd y hy) ?_ he hm
    have hLR : weightedLaplacian g f R y = -(2 * normSq0S g y 2 (metricRicci g y)) := by
      simpa only [R, metricRicci_apply, zero_mul, zero_sub] using
        gradientRicciSoliton_weightedLaplacian_scalar h.steady y
    have hQ : 0 < normSq0S g y 2 (metricRicci g y) :=
      lt_of_le_of_ne (normSq0S_nonneg g y 2 _) (Ne.symm (fun he =>
        steady_ricci_ne_zero_at h y ((normSq0S_eq_zero_iff g y 2 _).mp he)))
    change R y * weightedLaplacian g f ((B+η) • R - ContMDiffMap.const δ) y < _
    rw [weightedLaplacian_sub_const, weightedLaplacian_const_smul, hLR, hdval]
    nlinarith only [mul_pos hQ hδ]
  have hxle : N x ≤ (d x)^2 := (div_le_one (sq_pos_of_pos (hd x hx))).mp ((hmax hx).trans hcap)
  apply (div_le_iff₀ (hR x)).mpr
  exact ((Real.sqrt_le_iff).mpr ⟨(hd x hx).le, hxle⟩).trans
    (show d x ≤ (B+η)*R x by rw [hdval]; linarith)

/-- Above the inverse-potential decay rate the entire symmetric kernel vanishes. -/
theorem steady_decaying_kernel_eq_bot_of_one_lt (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) {ε : ℝ} (hε : 1 < ε) :
    decayingSymmetricTensorKernel g f (shiftedPotential f p) ε = ⊥ := by
  apply le_antisymm _ bot_le
  intro A hA
  obtain ⟨hT, hsym, C, _, hbound⟩ :=
    (mem_decayingSymmetricTensorKernel_iff g f _ ε A).mp hA
  obtain ⟨a, _, ha, _, hR⟩ := steady_scalar_comparison_at_minimum h p hu
  change A = 0
  apply DFunLike.ext
  intro x
  let u := shiftedPotential f p
  have hratio : metricTensorNorm g A x / metricScalarAt g x ≤ 0 := by
    apply le_of_forall_pos_le_add
    intro η hη
    have hlim : Tendsto (fun r : ℝ => C * r ^ (-(ε-1))) atTop (𝓝 0) := by
      simpa only [mul_zero] using
        (tendsto_const_nhds (x := C)).mul (tendsto_rpow_neg_atTop (sub_pos.mpr hε))
    obtain ⟨r, hsmall, hr⟩ := ((hlim.eventually_lt_const (mul_pos hη ha)).and
      (eventually_ge_atTop (u x))).exists
    have hcomp := steady_kernel_scalar_comparison h A hT hsym
      (shiftedPotential_sublevel_compact h p r) hη.le (fun y hy => ?_) x hr
    · simpa only [zero_add] using (div_le_iff₀ (steady_scalar_positive h x)).mpr hcomp
    have hyr : u y = r := frontier_le_subset_eq u.contMDiff.continuous continuous_const hy
    have hrpos : 0 < r := lt_of_lt_of_le zero_lt_one (hyr ▸ hu y)
    have hpow : r ^ (-ε) * r = r ^ (-(ε-1)) := by
      calc r ^ (-ε) * r = r ^ (-ε) * r ^ (1 : ℝ) := by rw [Real.rpow_one]
           _ = _ := by rw [← Real.rpow_add hrpos]; congr 1; ring
    have hybound := hbound y
    change _ ≤ C * (u y)^(-ε) at hybound
    rw [hyr] at hybound
    have hscalar := (hR y).1
    change a / u y ≤ _ at hscalar
    rw [hyr] at hscalar
    apply hybound.trans
    calc C * r^(-ε) ≤ η * a / r := (le_div_iff₀ hrpos).mpr
           (by rw [mul_assoc, hpow]; exact hsmall.le)
         _ = η * (a/r) := by ring
         _ ≤ _ := mul_le_mul_of_nonneg_left hscalar hη.le
  have hzero := (div_le_iff₀ (steady_scalar_positive h x)).mp hratio
  rw [zero_mul] at hzero
  exact (normSq0S_eq_zero_iff g x 2 _).mp
    ((Real.sqrt_eq_zero (normSq0S_nonneg g x 2 _)).mp (le_antisymm hzero (Real.sqrt_nonneg _)))

end BryantVerification.Killing
