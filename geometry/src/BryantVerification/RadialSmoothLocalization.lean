import BryantVerification.RadialSmoothLocalFlow
import Mathlib.Analysis.Calculus.BumpFunction.FiniteDimension

/-! # Smooth localization of a vector field defined on an open chart domain -/

namespace BryantVerification

open Set Filter Metric
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

theorem exists_smooth_global_extension_germ
    {V : E → F} {U : Set E} (hU : IsOpen U) (hV : ContDiffOn ℝ ∞ V U)
    {p : E} (hp : p ∈ U) :
    ∃ W : E → F, ContDiff ℝ ∞ W ∧ W =ᶠ[𝓝 p] V := by
  obtain ⟨r, hr, hball⟩ := Metric.nhds_basis_closedBall.mem_iff.mp (hU.mem_nhds hp)
  let b : ContDiffBump p := ⟨r / 2, r, half_pos hr, half_lt_self hr⟩
  let W := fun x => b x • V x
  refine ⟨W, contDiff_iff_contDiffAt.mpr (fun x => ?_), ?_⟩
  · by_cases hx : x ∈ tsupport b
    · have hxU : x ∈ U := hball (by simpa only [b.tsupport_eq] using hx)
      exact b.contDiffAt.smul (hV.contDiffAt (hU.mem_nhds hxU))
    · apply (contDiffAt_const (c := (0 : F))).congr_of_eventuallyEq
      filter_upwards [notMem_tsupport_iff_eventuallyEq.mp hx] with y hy
      change b y • V y = 0
      simp only [hy, Pi.zero_apply, zero_smul]
  · filter_upwards [b.eventuallyEq_one] with x hx
    change b x • V x = V x
    simp only [hx, Pi.one_apply, one_smul]

theorem exists_smooth_local_flow_on_open
    {V : E → E} {U : Set E} (hU : IsOpen U) (hV : ContDiffOn ℝ ∞ V U)
    {p : E} (hp : p ∈ U) :
    ∃ r > (0 : ℝ), ∃ ε > (0 : ℝ), ∃ Φ : E × ℝ → E,
      ContDiffOn ℝ ∞ Φ (ball p r ×ˢ Ioo (-ε) ε) ∧
      ∀ x ∈ ball p r, Φ (x, 0) = x ∧ ∀ t ∈ Ioo (-ε) ε,
        Φ (x, t) ∈ U ∧ HasDerivAt (fun s => Φ (x, s)) (V (Φ (x, t))) t := by
  obtain ⟨W, hW, heq⟩ := exists_smooth_global_extension_germ hU hV hp
  obtain ⟨R, hR, δ, hδ, Φ, hsmooth, hsol⟩ := exists_smooth_local_flow hW p
  have hpoint : (p, (0 : ℝ)) ∈ ball p R ×ˢ Ioo (-δ) δ :=
    ⟨mem_ball_self hR, by constructor <;> linarith⟩
  have hcont : ContinuousAt Φ (p, 0) :=
    hsmooth.continuousOn.continuousAt ((isOpen_ball.prod isOpen_Ioo).mem_nhds hpoint)
  have hinit := (hsol p (mem_ball_self hR)).1
  have hvalues : ∀ᶠ q in 𝓝 (p, (0 : ℝ)), Φ q ∈ U ∧ W (Φ q) = V (Φ q) := by
    have hnear : ∀ᶠ y in 𝓝 p, y ∈ U ∧ W y = V y := by
      filter_upwards [hU.mem_nhds hp, heq] with y hy he
      exact ⟨hy, he⟩
    have htend : Tendsto Φ (𝓝 (p, (0 : ℝ))) (𝓝 p) := by
      simpa only [hinit] using hcont.tendsto
    exact htend.eventually hnear
  have hgood : ∀ᶠ q in 𝓝 (p, (0 : ℝ)),
      q ∈ ball p R ×ˢ Ioo (-δ) δ ∧ Φ q ∈ U ∧ W (Φ q) = V (Φ q) := by
    filter_upwards [(isOpen_ball.prod isOpen_Ioo).mem_nhds hpoint, hvalues] with q hq hv
    exact ⟨hq, hv⟩
  obtain ⟨ρ, hρ, hρgood⟩ := Metric.mem_nhds_iff.mp hgood
  let r := ρ / 2
  let ε := ρ / 2
  have hr : 0 < r := half_pos hρ
  have hε : 0 < ε := half_pos hρ
  have hnew : ∀ q ∈ ball p r ×ˢ Ioo (-ε) ε,
      q ∈ ball p R ×ˢ Ioo (-δ) δ ∧ Φ q ∈ U ∧ W (Φ q) = V (Φ q) := by
    intro q hq
    apply hρgood
    rw [mem_ball, Prod.dist_eq, Real.dist_eq, sub_zero, max_lt_iff]
    refine ⟨hq.1.trans (by dsimp [r]; linarith), ?_⟩
    exact (abs_lt.mpr hq.2).trans (by dsimp [ε]; linarith)
  refine ⟨r, hr, ε, hε, Φ, hsmooth.mono (fun q hq => (hnew q hq).1), ?_⟩
  intro x hx
  have hx0 : (x, (0 : ℝ)) ∈ ball p r ×ˢ Ioo (-ε) ε :=
    ⟨hx, by constructor <;> linarith⟩
  refine ⟨(hsol x (hnew _ hx0).1.1).1, ?_⟩
  intro t ht
  have hqt := hnew (x, t) ⟨hx, ht⟩
  refine ⟨hqt.2.1, ?_⟩
  rw [← hqt.2.2]
  exact (hsol x hqt.1.1).2 t hqt.1.2

end BryantVerification
