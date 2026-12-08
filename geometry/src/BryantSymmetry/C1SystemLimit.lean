import BryantSymmetry.StaticSystemCompactness
import Mathlib.Analysis.Calculus.UniformLimitsDeriv
import Mathlib.Analysis.Calculus.ContDiff.FiniteDimension

/-! A uniform limit of values and frame derivatives is genuinely of class `C¹`.
The frame derivatives are assembled into the full Fréchet derivative before applying
the uniform derivative limit theorem. -/
noncomputable section
set_option autoImplicit false
open Set Filter
open scoped Topology ContDiff

namespace BryantVerification.EllipticSystem

variable {d : ℕ}
local notation "E" => EuclideanSpace ℝ (Fin d)

/-- Reconstruct a scalar linear functional from its values on an orthonormal frame. -/
def frameDerivative (b : OrthonormalBasis (Fin d) ℝ E) (v : Fin d → ℝ) : E →L[ℝ] ℝ :=
  ∑ i, v i • innerSL ℝ (b i)

theorem frameDerivative_apply (b : OrthonormalBasis (Fin d) ℝ E)
    (L : E →L[ℝ] ℝ) : frameDerivative b (fun i => L (b i)) = L := by
  ext x
  change (∑ i, L (b i) • innerSL ℝ (b i)) x = L x
  rw [sum_apply]
  simp only [smul_apply, smul_eq_mul, innerSL_apply_apply]
  conv_rhs => rw [← b.sum_repr' x, map_sum]
  simp only [map_smul, smul_eq_mul, mul_comm]

theorem norm_frameDerivative_le (b : OrthonormalBasis (Fin d) ℝ E) (v : Fin d → ℝ) :
    ‖frameDerivative b v‖ ≤ ∑ i, |v i| := by
  refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun i _ => ?_)
  rw [norm_smul, innerSL_apply_norm, b.norm_eq_one, mul_one, Real.norm_eq_abs]

theorem frameDerivative_sub (b : OrthonormalBasis (Fin d) ℝ E) (v w : Fin d → ℝ) :
    frameDerivative b v - frameDerivative b w = frameDerivative b (fun i => v i - w i) := by
  simp only [frameDerivative, sub_smul, Finset.sum_sub_distrib]

/-- Uniform convergence of all frame components implies uniform convergence in operator norm. -/
theorem tendstoUniformlyOn_frameDerivative {K : Set E}
    (b : OrthonormalBasis (Fin d) ℝ E) (v : ℕ → Fin d → E → ℝ) (w : Fin d → E → ℝ)
    (hv : ∀ i, TendstoUniformlyOn (fun n x => v n i x) (w i) atTop K) :
    TendstoUniformlyOn (fun n x => frameDerivative b (fun i => v n i x))
      (fun x => frameDerivative b (fun i => w i x)) atTop K := by
  rw [Metric.tendstoUniformlyOn_iff]
  intro ε hε
  have hδ : 0 < ε / ((d : ℝ) + 1) := div_pos hε (by positivity)
  have h : ∀ᶠ n in atTop, ∀ i, ∀ x ∈ K, dist (w i x) (v n i x) < ε / ((d : ℝ) + 1) :=
    eventually_all.mpr fun i => (Metric.tendstoUniformlyOn_iff.mp (hv i)) _ hδ
  filter_upwards [h] with n hn x hx
  rw [dist_eq_norm, frameDerivative_sub]
  calc
    ‖frameDerivative b (fun i => w i x - v n i x)‖ ≤ ∑ i, |w i x - v n i x| :=
      norm_frameDerivative_le _ _
    _ ≤ ∑ _i : Fin d, ε / ((d : ℝ) + 1) := Finset.sum_le_sum fun i _ => (hn i x hx).le
    _ = (d : ℝ) * (ε / ((d : ℝ) + 1)) := by simp
    _ < ε := by
      have hpos : 0 < (d : ℝ) + 1 := by positivity
      nlinarith [(div_mul_cancel₀ ε hpos.ne')]

/-- The values and first frame derivatives determine a `C¹` limit on the open ball. -/
theorem contDiffOn_one_of_uniform_frame_limits (b : OrthonormalBasis (Fin d) ℝ E)
    {c : E} {r : ℝ} (v : ℕ → E → ℝ) (w : E → ℝ) (D : Fin d → E → ℝ)
    (hv : ∀ n, ContDiffOn ℝ 1 (v n) (Metric.ball c r))
    (hval : TendstoUniformlyOn v w atTop (Metric.ball c r))
    (hder : ∀ i, TendstoUniformlyOn (fun n x => fderiv ℝ (v n) x (b i)) (D i)
      atTop (Metric.ball c r)) :
    ContDiffOn ℝ 1 w (Metric.ball c r) ∧
      ∀ i x, x ∈ Metric.ball c r → fderiv ℝ w x (b i) = D i x := by
  have hfull := tendstoUniformlyOn_frameDerivative b _ D hder
  simp_rw [frameDerivative_apply] at hfull
  have hd : ∀ x ∈ Metric.ball c r,
      HasFDerivAt w (frameDerivative b (fun i => D i x)) x := by
    intro x hx
    refine hasFDerivAt_of_tendstoUniformlyOn (f := v) (g := w) Metric.isOpen_ball
      hfull ?_ (fun y hy => hval.tendsto_at hy) hx
    intro n y hy
    exact ((hv n).contDiffAt (Metric.isOpen_ball.mem_nhds hy)).differentiableAt
      (by norm_num) |>.hasFDerivAt
  have hcont : ContinuousOn (fun x => frameDerivative b (fun i => D i x)) (Metric.ball c r) :=
    hfull.continuousOn (Eventually.frequently (Eventually.of_forall fun n =>
      (hv n).continuousOn_fderiv_of_isOpen Metric.isOpen_ball le_rfl))
  have heq : EqOn (fderiv ℝ w) (fun x => frameDerivative b (fun i => D i x))
      (Metric.ball c r) := fun x hx => (hd x hx).fderiv
  constructor
  · rw [show (1 : WithTop ℕ∞) = 0 + 1 by norm_num,
      contDiffOn_succ_iff_fderiv_of_isOpen Metric.isOpen_ball]
    exact ⟨fun x hx => (hd x hx).differentiableAt.differentiableWithinAt,
      by simp, contDiffOn_zero.mpr (hcont.congr heq)⟩
  · intro i x hx
    have hlim := (hder i).tendsto_at hx
    have hlim' := ((ContinuousLinearMap.apply ℝ ℝ (b i)).continuous.tendsto _).comp
      (hfull.tendsto_at hx)
    rw [← (hd x hx).fderiv] at hlim'
    exact tendsto_nhds_unique hlim' hlim

end BryantVerification.EllipticSystem
