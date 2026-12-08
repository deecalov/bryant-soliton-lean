import BryantSymmetry.TensorDecayClass
import BryantSymmetry.RicciPositive

/-! The final gluing step of tensor rigidity, with its analytic premise explicit.
Local multiples on all sufficiently large sublevels give one global constant.
The existence of those multiples is not assumed as soliton data and is not proved here.
-/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff
set_option backward.isDefEq.respectTransparency false

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- Ricci is nonzero at every anchor; this follows from the original soliton hypotheses. -/
theorem steady_ricci_ne_zero_at (h : SteadyNoncollapsed3 g f kappa) (q : M) :
    metricRicci g q ≠ 0 := by
  let v : TangentSpace (model 3) q := Pi.single (0 : Fin 3) (1 : ℝ)
  have hv : v ≠ 0 := by
    intro he
    have he0 := congrFun he (0 : Fin 3)
    change (1 : ℝ) = 0 at he0
    norm_num at he0
  have hp := steady_ricci_positive h q v hv
  rw [← metricRicci_apply] at hp
  intro he
  rw [he] at hp
  exact (lt_irrefl 0) hp

omit [SigmaCompactSpace M] in
/-- The coefficient is a single real number determined at one fixed point. -/
def ricciAnchorCoefficient (g : SmoothRiemannianMetric (model 3) M) (q : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) : ℝ :=
  inner0S g q 2 (A q) (metricRicci g q) / normSq0S g q 2 (metricRicci g q)

theorem steady_ricciAnchorCoefficient_of_value (h : SteadyNoncollapsed3 g f kappa)
    (q : M) (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (a : ℝ)
    (hA : A q = a • metricRicci g q) : ricciAnchorCoefficient g q A = a := by
  have hn : normSq0S g q 2 (metricRicci g q) ≠ 0 := by
    intro he
    exact steady_ricci_ne_zero_at h q ((normSq0S_eq_zero_iff g q 2 _).mp he)
  unfold ricciAnchorCoefficient
  rw [hA, _root_.Tensor0SBundle.inner0S_smul_left, ← normSq0S_eq_inner]
  exact mul_div_cancel_right₀ a hn

/-- Uniqueness needs only one point, rather than connectedness or a PDE assertion. -/
theorem steady_ricci_multiple_unique (h : SteadyNoncollapsed3 g f kappa) (q : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) {a b : ℝ}
    (ha : A = a • metricRicci g) (hb : A = b • metricRicci g) : a = b := by
  have hca := steady_ricciAnchorCoefficient_of_value h q A a (DFunLike.congr_fun ha q)
  have hcb := steady_ricciAnchorCoefficient_of_value h q A b (DFunLike.congr_fun hb q)
  exact hca.symm.trans hcb

/-- Conditional terminal step: a cofinal family of exact local multiples glues
to a unique global multiple. The analytic local-multiple premise remains explicit. -/
theorem steady_global_ricci_multiple_of_sublevel_multiples
    (h : SteadyNoncollapsed3 g f kappa) (q : M) (u : M → ℝ)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (r0 : ℝ)
    (hlocal : ∀ r : ℝ, r0 ≤ r → ∃ a : ℝ,
      ∀ x : M, u x ≤ r → A x = a • metricRicci g x) :
    ∃! a : ℝ, A = a • metricRicci g := by
  have hglobal : A = ricciAnchorCoefficient g q A • metricRicci g := by
    apply DFunLike.ext
    intro x
    let r := max r0 (max (u q) (u x))
    obtain ⟨a, ha⟩ := hlocal r (le_max_left _ _)
    have hq : u q ≤ r := (le_max_left _ _).trans (le_max_right _ _)
    have hx : u x ≤ r := (le_max_right _ _).trans (le_max_right _ _)
    have hc := steady_ricciAnchorCoefficient_of_value h q A a (ha q hq)
    change A x = ricciAnchorCoefficient g q A • metricRicci g x
    rw [hc]
    exact ha x hx
  refine ⟨ricciAnchorCoefficient g q A, hglobal, fun a ha => ?_⟩
  exact steady_ricci_multiple_unique h q A ha hglobal

end BryantVerification.Killing
