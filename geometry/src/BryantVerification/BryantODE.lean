import BryantVerification.Geometry
import BryantVerification.ODEBridge

/-!
# The concrete Bryant phase-space ODE away from its singular set

We rewrite the scalar second-order equation as an autonomous first-order
system in `(ξ, h, hξ)`, with `dξ/dt = 1`.  Division by `ξ² h` makes the chart
singular at `ξ = 0` or `h = 0`; all analytic statements below expose these
conditions explicitly.
-/

namespace BryantVerification

/-- Phase coordinates `(ξ, h, hξ)`. -/
abbrev BryantPhaseSpace := ℝ × ℝ × ℝ

/-- The acceleration obtained by solving `familyResidual = 0` for `hξξ`. -/
noncomputable def bryantAcceleration (n ξ h hξ : ℝ) : ℝ :=
  ((n - 2) * h * (h - 1) + ξ * hξ * (ξ * hξ - (n - 2))) /
    (2 * ξ ^ 2 * h)

/-- Substitution of the solved acceleration satisfies the original residual
exactly wherever its denominator is nonzero. -/
theorem familyResidual_bryantAcceleration
    {n ξ h hξ : ℝ} (hξ0 : ξ ≠ 0) (hh0 : h ≠ 0) :
    familyResidual n ξ h hξ (bryantAcceleration n ξ h hξ) = 0 := by
  have hden : 2 * ξ ^ 2 * h ≠ 0 :=
    mul_ne_zero (mul_ne_zero (by norm_num) (pow_ne_zero 2 hξ0)) hh0
  have hmul :
      2 * ξ ^ 2 * h * bryantAcceleration n ξ h hξ =
        (n - 2) * h * (h - 1) + ξ * hξ * (ξ * hξ - (n - 2)) := by
    rw [bryantAcceleration]
    exact mul_div_cancel₀ _ hden
  rw [familyResidual, hmul]
  ring

/-- Autonomous phase-space vector field: `(ξ', h', hξ') = (1, hξ, hξξ)`. -/
noncomputable def bryantVectorField (n : ℝ) : BryantPhaseSpace → BryantPhaseSpace :=
  fun x => (1, x.2.2, bryantAcceleration n x.1 x.2.1 x.2.2)

/-- The acceleration component of the vector field obeys the scalar Bryant
equation at every nonsingular phase point. -/
theorem bryantVectorField_residual (n : ℝ) (x : BryantPhaseSpace)
    (hξ0 : x.1 ≠ 0) (hh0 : x.2.1 ≠ 0) :
    familyResidual n x.1 x.2.1 x.2.2 (bryantVectorField n x).2.2 = 0 := by
  simpa [bryantVectorField] using
    (familyResidual_bryantAcceleration (n := n) (ξ := x.1)
      (h := x.2.1) (hξ := x.2.2) hξ0 hh0)

/-- The solved acceleration is `C¹` at every nonsingular phase point. -/
theorem bryantAcceleration_contDiffAt (n : ℝ) (x : BryantPhaseSpace)
    (hξ0 : x.1 ≠ 0) (hh0 : x.2.1 ≠ 0) :
    ContDiffAt ℝ 1
      (fun y : BryantPhaseSpace => bryantAcceleration n y.1 y.2.1 y.2.2) x := by
  unfold bryantAcceleration
  have hden : 2 * x.1 ^ 2 * x.2.1 ≠ 0 :=
    mul_ne_zero (mul_ne_zero (by norm_num) (pow_ne_zero 2 hξ0)) hh0
  apply ContDiffAt.div
  · fun_prop
  · fun_prop
  · exact hden

/-- Consequently the full Bryant vector field is `C¹` away from `ξ h = 0`. -/
theorem bryantVectorField_contDiffAt (n : ℝ) (x : BryantPhaseSpace)
    (hξ0 : x.1 ≠ 0) (hh0 : x.2.1 ≠ 0) :
    ContDiffAt ℝ 1 (bryantVectorField n) x := by
  unfold bryantVectorField
  exact contDiffAt_const.prodMk
    (contDiffAt_snd.snd.prodMk (bryantAcceleration_contDiffAt n x hξ0 hh0))

/-- Mathlib now supplies a local exact trajectory of the concrete Bryant
phase-space system through every nonsingular initial state. -/
theorem bryantODE_local_exists (n : ℝ) (x₀ : BryantPhaseSpace)
    (hξ0 : x₀.1 ≠ 0) (hh0 : x₀.2.1 ≠ 0) (t₀ : ℝ) :
    ∃ α : ℝ → BryantPhaseSpace, α t₀ = x₀ ∧ ∃ ε > (0 : ℝ),
      ∀ t ∈ Set.Ioo (t₀ - ε) (t₀ + ε),
        HasDerivAt α (bryantVectorField n (α t)) t :=
  autonomousODE_local_exists (bryantVectorField_contDiffAt n x₀ hξ0 hh0) t₀

/-- Any two global trajectories through the same nonsingular phase point agree
locally. -/
theorem bryantODE_local_unique (n : ℝ) (x₀ : BryantPhaseSpace)
    (hξ0 : x₀.1 ≠ 0) (hh0 : x₀.2.1 ≠ 0)
    {f g : ℝ → BryantPhaseSpace} {t₀ : ℝ}
    (hf₀ : f t₀ = x₀) (hg₀ : g t₀ = x₀)
    (hf : ∀ᶠ t in nhds t₀, HasDerivAt f (bryantVectorField n (f t)) t)
    (hg : ∀ᶠ t in nhds t₀, HasDerivAt g (bryantVectorField n (g t)) t) :
    f =ᶠ[nhds t₀] g :=
  autonomousODE_local_unique (bryantVectorField_contDiffAt n x₀ hξ0 hh0)
    hf₀ hg₀ hf hg

end BryantVerification
