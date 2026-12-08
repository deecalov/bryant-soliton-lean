import BryantSymmetry.SystemJetBounds
import BryantSymmetry.SolitonTensorChartLimit

/-! Smooth subsequential limits of solutions of a sequence of linear parabolic systems.

`SystemSeq.smooth_subsequence`: under the hypotheses of the interior estimates
(`SystemSeq.jet_bounds`) — coefficients with eventually locally bounded derivatives of all
orders, eventually locally uniform ellipticity, solutions eventually bounded near every
point — one subsequence of the solutions converges, for all components simultaneously, in
`C^∞` on the compact subsets of the open set to smooth limits.

This is the extraction `tensorChart_smooth_subsequence` of Part 23, whose hypothesis on the
local jets of all orders is discharged by the interior estimates. No candidate limit and no
bound on a derivative of the solutions is assumed. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicJets
open BryantVerification.ParabolicLp BryantVerification.CylinderTensor
open DifferentialGeometry.CheegerGromovCompactness
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

variable {U : Set ST3} {ι : Type*} [Fintype ι]

/-- **One subsequence of the solutions converges smoothly on compact sets.** -/
theorem SystemSeq.smooth_subsequence (hU : IsOpen U) (S : SystemSeq U ι)
    (u : ℕ → ι → ST3 → ℂ) (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) U)
    (hsol : S.Solves u (fun _ _ _ => 0)) (hub : ∀ k, LocBdd U (fun n => u n k)) :
    ∃ (σ : ℕ → ℕ) (v : ι → ST3 → ℂ), StrictMono σ ∧ ∀ k, ContDiffOn ℝ ∞ (v k) U ∧
      MapCInfConvergenceOnCompacts U (fun n => u (σ n) k) (v k) := by
  classical
  obtain ⟨e⟩ : Nonempty (ι ≃ Fin (Fintype.card ι)) := ⟨Fintype.equivFin ι⟩
  obtain ⟨A, hAdef⟩ : ∃ A : ℕ → ℕ → ST3 → ℂ, A = fun j n =>
      if h : j < Fintype.card ι then u n (e.symm ⟨j, h⟩) else fun _ => 0 := ⟨_, rfl⟩
  have hA1 : ∀ j (h : j < Fintype.card ι) n, A j n = u n (e.symm ⟨j, h⟩) := by
    intro j h n
    rw [hAdef]
    exact dif_pos h
  have hA0 : ∀ j, ¬ j < Fintype.card ι → ∀ n, A j n = fun _ => 0 := by
    intro j h n
    rw [hAdef]
    exact dif_neg h
  have hs : ∀ j n, ContDiffOn ℝ ∞ (A j n) U := by
    intro j n
    by_cases h : j < Fintype.card ι
    · rw [hA1 j h n]
      exact hu n _
    · rw [hA0 j h n]
      exact contDiffOn_const
  have hb : ∀ j k, ∀ K : Set ST3, IsCompact K → K ⊆ U →
      ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K, ‖iteratedFDeriv ℝ k (A j n) x‖ ≤ B := by
    intro j k K hK hKU
    by_cases h : j < Fintype.card ι
    · obtain ⟨B, hB⟩ := S.jet_bounds hU u hu hsol hub (e.symm ⟨j, h⟩) k hK hKU
      refine ⟨B, ?_⟩
      filter_upwards [hB] with n hn x hx
      rw [hA1 j h n]
      exact hn x hx
    · refine ⟨0, Eventually.of_forall fun n x _ => ?_⟩
      rw [hA0 j h n, iteratedFDeriv_fun_zero]
      simp
  obtain ⟨σ, a, hσ, ha⟩ := tensorChart_smooth_subsequence (fun _ => U) (fun _ => hU) A hs hb
  refine ⟨σ, fun k => a (e k), hσ, fun k => ?_⟩
  have hAk : (fun n => A (e k) (σ n)) = fun n => u (σ n) k := by
    funext n
    rw [hA1 (e k) (e k).isLt (σ n), Fin.eta, Equiv.symm_apply_apply]
  have h := ha (e k)
  rw [hAk] at h
  exact h

end BryantVerification.ParabolicJets
