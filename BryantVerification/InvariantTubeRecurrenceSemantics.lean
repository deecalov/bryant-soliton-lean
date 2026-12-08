import BryantVerification.Generated.InvariantTubeRecurrence

/-!
# Real Grönwall semantics of the generated invariant-tube recurrence

`InvariantTubeRecurrenceCellQ.Valid` checks the rational radius recurrence.
This module connects that recurrence to the real negative-Grönwall bounds used
by scalar invariant shadowing.  It deliberately does not manufacture an atlas
curve, its derivatives, or an exact trajectory.
-/

namespace BryantVerification

open InvariantTubeRecurrenceCellQ

/-- The exact-rational recurrence is an upper bound for the corresponding
real negative-Grönwall step. -/
theorem InvariantTubeRecurrenceCellQ.Valid.gronwallBound_le_radiusAfter_sq
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ}
    (hvalid : cell.Valid n) :
    gronwallBound (cell.initialEnergy : ℝ) (-(cell.contraction : ℝ))
        ((cell.defect : ℝ) ^ 2 / (cell.contraction : ℝ))
        (cell.dt : ℝ) ≤
      (cell.radiusAfter : ℝ) ^ 2 := by
  have hxi : cell.xiLower < cell.xiUpper := by
    unfold Valid at hvalid
    aesop
  have hdtQ : (0 : ℚ) ≤ cell.dt := by
    unfold dt
    linarith
  have hdt : (0 : ℝ) ≤ (cell.dt : ℝ) := by exact_mod_cast hdtQ
  have hlamQ : (0 : ℚ) < cell.contraction := by
    unfold Valid at hvalid
    aesop
  have hlam : (0 : ℝ) < (cell.contraction : ℝ) := by
    exact_mod_cast hlamQ
  have hdefectQ : (0 : ℚ) ≤ cell.defect := by
    unfold Valid at hvalid
    aesop
  have hdefect : (0 : ℝ) ≤ (cell.defect : ℝ) := by
    exact_mod_cast hdefectQ
  have hinitialEqQ : cell.initialEnergy = cell.radiusAtEntry ^ 2 := by
    unfold Valid at hvalid
    aesop
  have hinitialQ : (0 : ℚ) ≤ cell.initialEnergy := by
    rw [hinitialEqQ]
    positivity
  have hinitial : (0 : ℝ) ≤ (cell.initialEnergy : ℝ) := by
    exact_mod_cast hinitialQ
  have hforcingEqQ :
      cell.contraction * cell.forcingEnergy = cell.defect ^ 2 := by
    unfold Valid at hvalid
    aesop
  have hforcingEqR :
      (cell.contraction : ℝ) * (cell.forcingEnergy : ℝ) =
        (cell.defect : ℝ) ^ 2 := by
    exact_mod_cast hforcingEqQ
  have hforcing :
      (cell.forcingEnergy : ℝ) =
        (cell.defect : ℝ) ^ 2 / (cell.contraction : ℝ) := by
    apply (eq_div_iff (ne_of_gt hlam)).2
    nlinarith [hforcingEqR]
  have hequilibriumEqQ :
      cell.contraction ^ 2 * cell.equilibriumEnergy = cell.defect ^ 2 := by
    unfold Valid at hvalid
    aesop
  have hequilibriumEqR :
      (cell.contraction : ℝ) ^ 2 * (cell.equilibriumEnergy : ℝ) =
        (cell.defect : ℝ) ^ 2 := by
    exact_mod_cast hequilibriumEqQ
  have hequilibrium :
      (cell.equilibriumEnergy : ℝ) =
        (cell.defect : ℝ) ^ 2 / (cell.contraction : ℝ) ^ 2 := by
    apply (eq_div_iff (pow_ne_zero 2 (ne_of_gt hlam))).2
    nlinarith [hequilibriumEqR]
  have hbranch :
      cell.belowEquilibrium =
        decide (cell.initialEnergy ≤ cell.equilibriumEnergy) := by
    unfold Valid at hvalid
    aesop
  have henergyEqQ : cell.energyAfterRaw = cell.energyRecurrence := by
    unfold Valid at hvalid
    aesop
  have hstep :
      gronwallBound (cell.initialEnergy : ℝ) (-(cell.contraction : ℝ))
          ((cell.defect : ℝ) ^ 2 / (cell.contraction : ℝ))
          (cell.dt : ℝ) ≤
        (cell.energyAfterRaw : ℝ) := by
    by_cases hbelowQ : cell.initialEnergy ≤ cell.equilibriumEnergy
    · have hbelow : cell.belowEquilibrium = true := by
        rw [hbranch]
        simp [hbelowQ]
      have henergyQ :
          cell.energyAfterRaw =
            min (cell.initialEnergy + cell.forcingEnergy * cell.dt)
              cell.equilibriumEnergy := by
        simpa [energyRecurrence, hbelow] using henergyEqQ
      have henergy :
          (cell.energyAfterRaw : ℝ) =
            min ((cell.initialEnergy : ℝ) +
                (cell.forcingEnergy : ℝ) * (cell.dt : ℝ))
              (cell.equilibriumEnergy : ℝ) := by
        exact_mod_cast henergyQ
      have hbelow :
          (cell.initialEnergy : ℝ) ≤
            (cell.defect : ℝ) ^ 2 / (cell.contraction : ℝ) ^ 2 := by
        rw [← hequilibrium]
        exact_mod_cast hbelowQ
      have hlinear := gronwallBound_neg_le_linear_step
        hlam hdefect hdt hinitial hbelow
      have heq := gronwallBound_neg_le_equilibrium
        hlam hdefect hdt hinitial hbelow
      rw [henergy, hforcing, hequilibrium]
      exact le_min hlinear heq
    · have haboveQ : cell.equilibriumEnergy ≤ cell.initialEnergy :=
        le_of_lt (lt_of_not_ge hbelowQ)
      have habove : cell.belowEquilibrium = false := by
        rw [hbranch]
        simp [hbelowQ]
      have henergyQ :
          cell.energyAfterRaw = cell.equilibriumEnergy +
            (cell.initialEnergy - cell.equilibriumEnergy) /
              (1 + cell.contraction * cell.dt) := by
        simpa [energyRecurrence, habove] using henergyEqQ
      have henergy :
          (cell.energyAfterRaw : ℝ) = (cell.equilibriumEnergy : ℝ) +
            ((cell.initialEnergy : ℝ) - (cell.equilibriumEnergy : ℝ)) /
              (1 + (cell.contraction : ℝ) * (cell.dt : ℝ)) := by
        exact_mod_cast henergyQ
      have habove :
          (cell.defect : ℝ) ^ 2 / (cell.contraction : ℝ) ^ 2 ≤
            (cell.initialEnergy : ℝ) := by
        rw [← hequilibrium]
        exact_mod_cast haboveQ
      have hbound := gronwallBound_neg_le_rational_of_equilibrium_le
        hlam hdefect hdt habove
      rw [henergy, hequilibrium]
      exact hbound
  have hradiusQ : cell.energyAfterRaw ≤ cell.radiusAfter ^ 2 := by
    unfold Valid at hvalid
    aesop
  have hradius :
      (cell.energyAfterRaw : ℝ) ≤ (cell.radiusAfter : ℝ) ^ 2 := by
    exact_mod_cast hradiusQ
  exact hstep.trans hradius

/-- Every cell of a valid finite path carries the real one-step Grönwall
bound above. -/
theorem InvariantTubeRecurrenceCellQ.PathValid.gronwallBound_le_radiusAfter_sq
    {n : ℚ} {cells : List InvariantTubeRecurrenceCellQ}
    (hpath : PathValid n cells) {cell : InvariantTubeRecurrenceCellQ}
    (hcell : cell ∈ cells) :
    gronwallBound (cell.initialEnergy : ℝ) (-(cell.contraction : ℝ))
        ((cell.defect : ℝ) ^ 2 / (cell.contraction : ℝ))
        (cell.dt : ℝ) ≤
      (cell.radiusAfter : ℝ) ^ 2 :=
  (hpath.1 cell hcell).gronwallBound_le_radiusAfter_sq

namespace Generated.InvariantTubeRecurrence

/-- All 1,281 generated cells have real negative-Grönwall bounds matching
their certified rational radii. -/
theorem all_cells_gronwallBound_le_radiusAfter_sq :
    (∀ cell ∈ cellsN3,
      gronwallBound (cell.initialEnergy : ℝ) (-(cell.contraction : ℝ))
          ((cell.defect : ℝ) ^ 2 / (cell.contraction : ℝ))
          (cell.dt : ℝ) ≤ (cell.radiusAfter : ℝ) ^ 2) ∧
    (∀ cell ∈ cellsN4,
      gronwallBound (cell.initialEnergy : ℝ) (-(cell.contraction : ℝ))
          ((cell.defect : ℝ) ^ 2 / (cell.contraction : ℝ))
          (cell.dt : ℝ) ≤ (cell.radiusAfter : ℝ) ^ 2) ∧
    (∀ cell ∈ cellsN5,
      gronwallBound (cell.initialEnergy : ℝ) (-(cell.contraction : ℝ))
          ((cell.defect : ℝ) ^ 2 / (cell.contraction : ℝ))
          (cell.dt : ℝ) ≤ (cell.radiusAfter : ℝ) ^ 2) ∧
    ∀ cell ∈ cellsN6,
      gronwallBound (cell.initialEnergy : ℝ) (-(cell.contraction : ℝ))
          ((cell.defect : ℝ) ^ 2 / (cell.contraction : ℝ))
          (cell.dt : ℝ) ≤ (cell.radiusAfter : ℝ) ^ 2 := by
  exact ⟨fun cell hcell ↦
      cellsN3_pathValid.gronwallBound_le_radiusAfter_sq hcell,
    fun cell hcell ↦
      cellsN4_pathValid.gronwallBound_le_radiusAfter_sq hcell,
    fun cell hcell ↦
      cellsN5_pathValid.gronwallBound_le_radiusAfter_sq hcell,
    fun cell hcell ↦
      cellsN6_pathValid.gronwallBound_le_radiusAfter_sq hcell⟩

end Generated.InvariantTubeRecurrence

end BryantVerification
