import BryantSymmetry.HeatLocalization

noncomputable section
open MeasureTheory FourierTransform
open scoped ENNReal LineDeriv ContDiff
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

/-- Identification also for the bounded operator on the full L6 space. -/
theorem heatHessianLsix_heatTestOperator (b : OrthonormalBasis (Fin 3) ℝ E3)
    (v w : E3) (f : SchwartzMap ST3 ℂ) :
    heatHessianLsixOperator v w ((heatTestOperator b f).toLp 6 volume) =
      (spaceSecondSchwartz v w f).toLp 6 volume := by
  let q := heatTestOperator b f
  have hq : MemLp (fun z => q.toLp 6 volume z) 2 volume :=
    (q.memLp 2 volume).ae_eq (q.coeFn_toLp 6 volume).symm
  have he : hq.toLp (fun z => q.toLp 6 volume z) = q.toLp 2 volume := by
    apply Lp.ext
    exact hq.coeFn_toLp.trans ((q.coeFn_toLp 6 volume).trans (q.coeFn_toLp 2 volume).symm)
  apply Lp.ext
  have hh := heatHessianLsixOperator_agrees v w (q.toLp 6 volume) hq
  rw [he, show q = heatTestOperator b f from rfl, heatHessianL2_heatTestOperator] at hh
  exact hh.trans ((spaceSecondSchwartz v w f).coeFn_toLp 2 volume |>.trans
    ((spaceSecondSchwartz v w f).coeFn_toLp 6 volume).symm)

def compactHeatTest (φ : ST3 → ℂ) (hφ : ContDiff ℝ ∞ φ) (hc : HasCompactSupport φ) :
    SchwartzMap ST3 ℂ := hc.toSchwartzMap hφ

@[simp] theorem compactHeatTest_apply (φ : ST3 → ℂ) (hφ : ContDiff ℝ ∞ φ)
    (hc : HasCompactSupport φ) (z : ST3) : compactHeatTest φ hφ hc z = φ z := rfl

/-- The right side is the actual second Frechet derivative of the original
compact smooth test, rather than an unrelated abstract input. -/
theorem compactHeatTest_second (φ : ST3 → ℂ) (hφ : ContDiff ℝ ∞ φ)
    (hc : HasCompactSupport φ) (v w : E3) (z : ST3) :
    spaceSecondSchwartz v w (compactHeatTest φ hφ hc) z =
      fderiv ℝ (fun x => fderiv ℝ φ x (heatSpaceDirection w)) z (heatSpaceDirection v) := by
  exact spaceSecondSchwartz_apply v w (compactHeatTest φ hφ hc) z

theorem compact_heat_test_identification (b : OrthonormalBasis (Fin 3) ℝ E3)
    (φ : ST3 → ℂ) (hφ : ContDiff ℝ ∞ φ) (hc : HasCompactSupport φ) (v w : E3) :
    heatHessianLsixOperator v w ((heatTestOperator b (compactHeatTest φ hφ hc)).toLp 6 volume) =
      (spaceSecondSchwartz v w (compactHeatTest φ hφ hc)).toLp 6 volume :=
  heatHessianLsix_heatTestOperator b v w (compactHeatTest φ hφ hc)

end BryantVerification.ParabolicLp
