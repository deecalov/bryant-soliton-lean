import BryantSymmetry.SystemJetBounds

/-! The interior estimates of all orders for sequences of caloric functions.

This is the simplest instance of `SystemSeq.jet_bounds`, and a check that its hypotheses can
be satisfied: the constant coefficient fields of the heat equation form a `SystemSeq` on
every open set of space-time (`heatSystemSeq`), so that for smooth solutions of

    ∂_t u = Σ ∂_i ∂_i u

on an open set which are eventually bounded near every point, the iterated derivatives of
every order are eventually bounded on every compact subset (`heat_jet_bounds`). -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicJets
open BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

/-- The iterated derivatives of a constant function are constant. -/
theorem Dl_const (κ : ℂ) (ℓ : List ST3) : ∃ κ' : ℂ, Dl ℓ (fun _ => κ) = fun _ => κ' := by
  induction ℓ with
  | nil => exact ⟨κ, rfl⟩
  | cons v ℓ ih =>
    obtain ⟨κ', h⟩ := ih
    refine ⟨0, ?_⟩
    rw [Dl_cons, h]
    funext z
    unfold dv
    rw [fderiv_fun_const]
    rfl

/-- Constant sequences of constant functions are coefficient sequences. -/
theorem CoefClass.const (U : Set ST3) (κ : ℂ) : CoefClass U (fun _ _ => κ) := by
  refine ⟨fun _ => contDiffOn_const, fun ℓ z₀ _ => ?_⟩
  obtain ⟨κ', h⟩ := Dl_const κ (ℓ.map dir)
  refine ⟨1, one_pos, ‖κ'‖, Eventually.of_forall fun n z _ => ?_⟩
  change ‖Dl (ℓ.map dir) (fun _ => κ) (z₀ + z)‖ ≤ ‖κ'‖
  rw [h]

/-- The identity matrix is elliptic with the constant one. -/
theorem heatEllipticLower_one : HeatEllipticLower stdFrame (1 : M3) 1 := by
  intro x
  unfold heatPrincipalLinear
  rw [Matrix.toLin_one, LinearMap.id_apply, one_mul, real_inner_self_eq_norm_sq]

/-- The constant coefficient fields of the heat equation on an open set. -/
def heatSystemSeq (U : Set ST3) : SystemSeq U (Fin 1) where
  a := fun _ _ => 1
  b := fun _ _ _ _ _ => 0
  c := fun _ _ _ _ => 0
  a_smooth := fun _ _ _ => contDiffOn_const
  b_smooth := fun _ _ _ _ => contDiffOn_const
  c_smooth := fun _ _ _ => contDiffOn_const
  a_bdd := fun i j => (CoefClass.const U (((1 : M3) i j : ℝ) : ℂ)).2
  b_bdd := fun _ _ _ => (CoefClass.const U 0).2
  c_bdd := fun _ _ => (CoefClass.const U 0).2
  elliptic := fun _ _ => ⟨1, one_pos, 1, one_pos,
    Eventually.of_forall fun _ _ _ => ⟨Matrix.PosDef.one, heatEllipticLower_one⟩⟩

/-- **Interior estimates of all orders for sequences of solutions of the heat equation.** -/
theorem heat_jet_bounds {U : Set ST3} (hU : IsOpen U) (u : ℕ → ST3 → ℂ)
    (hu : ∀ n, ContDiffOn ℝ ∞ (u n) U)
    (hheat : ∀ n, ∀ z ∈ U, dv tdir (u n) z = ∑ i, dv (sdir i) (dv (sdir i) (u n)) z)
    (hub : LocBdd U u) (j : ℕ) {K : Set ST3} (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K, ‖iteratedFDeriv ℝ j (u n) x‖ ≤ B := by
  have hsol : (heatSystemSeq U).Solves (fun n _ => u n) (fun _ _ _ => 0) := by
    intro n k z hz
    have hdiag : ∀ i : Fin 3, ∑ j : Fin 3, (((1 : M3) i j : ℝ) : ℂ) *
        dv (sdir i) (dv (sdir j) (u n)) z = dv (sdir i) (dv (sdir i) (u n)) z := by
      intro i
      rw [Finset.sum_eq_single i]
      · rw [Matrix.one_apply_eq, Complex.ofReal_one, one_mul]
      · intro j _ hji
        rw [Matrix.one_apply_ne (Ne.symm hji), Complex.ofReal_zero, zero_mul]
      · intro h
        exact absurd (Finset.mem_univ i) h
    unfold lowerTerms
    change dv tdir (u n) z - ∑ i : Fin 3, ∑ j : Fin 3, (((1 : M3) i j : ℝ) : ℂ) *
        dv (sdir i) (dv (sdir j) (u n)) z =
      (∑ i : Fin 3, ∑ l : Fin 1, (0:ℂ) * dv (sdir i) (u n) z) + (∑ l : Fin 1, (0:ℂ) * u n z) + 0
    simp only [hdiag, zero_mul, Finset.sum_const_zero, add_zero]
    rw [hheat n z hz, sub_self]
  exact (heatSystemSeq U).jet_bounds hU (fun n _ => u n) (fun n _ => hu n) hsol
    (fun _ => hub) 0 j hK hKU

end BryantVerification.ParabolicJets
