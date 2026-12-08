import BryantSymmetry.SolitonNormalizedFields

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Killing BryantVerification.EternalFlow

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}

theorem scaled_shiftedPotential_hasDerivAt (flow : EternalRicciFlow g f)
    (p x : M) (r t : ℝ) :
    HasDerivAt (fun s => shiftedPotential f p (flow.phi (r*s) x))
      (-r*g.inner (flow.phi (r*t) x) (gradFun g f (flow.phi (r*t) x))
        (gradFun g f (flow.phi (r*t) x))) t := by
  have hh := (((flow.potential_hasDerivAt x (r*t)).neg).add_const
    (1-paperPotential f p)).comp t ((hasDerivAt_id t).const_mul r)
  convert hh using 1 <;> first | rfl | ring

/-- Common time windows lie in concrete potential ranges, using only the
actual gradient-speed bound. This does not assume a limiting time scale. -/
theorem soliton_flow_potential_window (flow : EternalRicciFlow g f)
    {C r : ℝ} (hr : 0≤r)
    (henergy : ∀ y, g.inner y (gradFun g f y) (gradFun g f y)≤C)
    (p x : M) (t : ℝ) :
    shiftedPotential f p x-C*r*|t| ≤ shiftedPotential f p (flow.phi (r*t) x) ∧
      shiftedPotential f p (flow.phi (r*t) x) ≤ shiftedPotential f p x+C*r*|t| := by
  let u : ℝ → ℝ := fun s => shiftedPotential f p (flow.phi (r*s) x)
  have hd := scaled_shiftedPotential_hasDerivAt flow p x r
  have hzero : u 0=shiftedPotential f p x := by
    dsimp only [u]
    rw [mul_zero,flow.phi_zero]
    rfl
  have ha : Antitone u := by
    apply antitone_of_deriv_nonpos (fun s => (hd s).differentiableAt)
    intro s
    rw [(hd s).deriv]
    have he := metric_inner_self_nonneg g (flow.phi (r*s) x) (gradFun g f (flow.phi (r*s) x))
    nlinarith
  have hb : Monotone (fun s => u s+r*C*s) := by
    have hh (s : ℝ) := (hd s).add ((hasDerivAt_id s).const_mul (r*C))
    apply monotone_of_deriv_nonneg (fun s => (hh s).differentiableAt)
    intro s
    rw [(hh s).deriv]
    have he := henergy (flow.phi (r*s) x)
    nlinarith
  by_cases ht : 0≤t
  · have ha' := ha ht
    have hb' := hb ht
    change u 0+r*C*0≤u t+r*C*t at hb'
    rw [hzero] at ha' hb'
    rw [abs_of_nonneg ht]
    dsimp only [u] at ha' hb' ⊢
    have hC : 0≤C := (metric_inner_self_nonneg g x (gradFun g f x)).trans (henergy x)
    constructor <;> nlinarith
  · have ht' : t≤0 := le_of_not_ge ht
    have ha' := ha ht'
    have hb' := hb ht'
    change u t+r*C*t≤u 0+r*C*0 at hb'
    rw [hzero] at ha' hb'
    rw [abs_of_nonpos ht']
    dsimp only [u] at ha' hb' ⊢
    have hC : 0≤C := (metric_inner_self_nonneg g x (gradFun g f x)).trans (henergy x)
    constructor <;> nlinarith

theorem soliton_flow_sublevel_window (flow : EternalRicciFlow g f)
    {C r T a b : ℝ} (hr : 0≤r)
    (henergy : ∀ y, g.inner y (gradFun g f y) (gradFun g f y)≤C)
    (p x : M) (hx : a+C*r*T ≤ shiftedPotential f p x ∧ shiftedPotential f p x≤b-C*r*T)
    {t : ℝ} (ht : |t|≤T) :
    a ≤ shiftedPotential f p (flow.phi (r*t) x) ∧ shiftedPotential f p (flow.phi (r*t) x)≤b := by
  have hw := soliton_flow_potential_window flow hr henergy p x t
  have hC : 0≤C := (metric_inner_self_nonneg g x (gradFun g f x)).trans (henergy x)
  have hh := mul_le_mul_of_nonneg_left ht (mul_nonneg hC hr)
  constructor <;> nlinarith [hx.1,hx.2,hw.1,hw.2]

/-- The speed constant is derived from the unchanged nonsymmetric soliton input. -/
theorem steady_flow_potential_windows [SigmaCompactSpace M] {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) :
    ∃ C : ℝ, 0<C ∧ ∀ (flow : EternalRicciFlow g f) (p x : M)
      (r t : ℝ), 0≤r →
      shiftedPotential f p x-C*r*|t| ≤ shiftedPotential f p (flow.phi (r*t) x) ∧
      shiftedPotential f p (flow.phi (r*t) x) ≤ shiftedPotential f p x+C*r*|t| := by
  obtain ⟨C,hC,hid⟩ := hamilton_constant_positive h
  have he (y : M) : g.inner y (gradFun g f y) (gradFun g f y)≤C := by
    linarith [hid y,steady_scalar_positive h y]
  exact ⟨C,hC,fun flow p x r t hr => soliton_flow_potential_window flow hr he p x t⟩

end BryantVerification.VectorTransport
