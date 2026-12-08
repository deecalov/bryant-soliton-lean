import BryantVerification.CoordinateGeodesic
import Mathlib.Analysis.Calculus.FDeriv.Extend

/-! # Restart and actual extension through a finite ODE endpoint

The restart uses local uniqueness backwards from the endpoint. The incoming
velocity and its limit are not replaced by unrelated chosen continuations.
-/

namespace BryantVerification

open Set Filter
open scoped Topology NNReal ContDiff

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]

theorem ode_restart_agrees_at_left_endpoint {V : E → E} {T : ℝ} {xT : E}
    (hV : ContDiffAt ℝ 1 V xT)
    {f : ℝ → E}
    (hfT : f T = xT) (hfCont : ContinuousAt f T)
    (hfLeft : ∀ᶠ t in 𝓝[<] T,
      HasDerivAt f (V (f t)) t)
    (hfEndpoint :
      HasDerivWithinAt f (V xT) (Iic T) T) :
    ∃ β : ℝ → E, ∃ ε > (0 : ℝ),
      β T = xT ∧
      (∀ t ∈ Ioo (T - ε) (T + ε),
        HasDerivAt β (V (β t)) t) ∧
      EqOn f β (Icc (T - ε) T) := by
  let v := V
  have hv : ContDiffAt ℝ 1 v xT := hV
  obtain ⟨K, s, hs, hvLip⟩ := hv.exists_lipschitzOnWith
  obtain ⟨β, hβT, ε₀, hε₀, hβ⟩ := hv.exists_forall_mem_closedBall_exists_eq_forall_mem_Ioo_hasDerivAt₀ T
  have hxTs : xT ∈ s := mem_of_mem_nhds hs
  have hfIn : ∀ᶠ t in 𝓝[<] T, f t ∈ s := by
    have hnhds : ∀ᶠ t in 𝓝 T, f t ∈ s := by
      have hs' : s ∈ 𝓝 (f T) := by simpa only [hfT] using hs
      exact hfCont hs'
    exact hnhds.filter_mono inf_le_left
  have hβAt : HasDerivAt β (v (β T)) T := by
    exact hβ T ⟨by linarith, by linarith⟩
  have hβInNhds : ∀ᶠ t in 𝓝 T, β t ∈ s := by
    have hcont : ContinuousAt β T := hβAt.continuousAt
    have hs' : s ∈ 𝓝 (β T) := by simpa only [hβT] using hs
    exact hcont hs'
  have hβIn : ∀ᶠ t in 𝓝[<] T, β t ∈ s :=
    hβInNhds.filter_mono inf_le_left
  have hlocalNhds : Ioo (T - ε₀) (T + ε₀) ∈ 𝓝 T :=
    Ioo_mem_nhds (by linarith) (by linarith)
  have hlocalLeft : Ioo (T - ε₀) (T + ε₀) ∈ 𝓝[<] T :=
    (show ∀ᶠ t in 𝓝 T, t ∈ Ioo (T - ε₀) (T + ε₀) from hlocalNhds).filter_mono
      inf_le_left
  have hβLeft : ∀ᶠ t in 𝓝[<] T, HasDerivAt β (v (β t)) t := by
    filter_upwards [hlocalLeft] with t ht
    exact hβ t ht
  have hall : ∀ᶠ t in 𝓝[<] T,
      HasDerivAt f (v (f t)) t ∧ f t ∈ s ∧
      HasDerivAt β (v (β t)) t ∧ β t ∈ s ∧
      t ∈ Ioo (T - ε₀) (T + ε₀) := by
    filter_upwards [hfLeft, hfIn, hβLeft, hβIn, hlocalLeft] with t hft hfst hβt hβst ht
    exact ⟨hft, hfst, hβt, hβst, ht⟩
  obtain ⟨a, haT, ha⟩ := mem_nhdsLT_iff_exists_Ioo_subset.mp hall
  have haT' : a < T := haT
  let b := (a + T) / 2
  have hab : a < b := by dsimp [b]; linarith
  have hbT : b < T := by dsimp [b]; linarith
  have hbAll := ha ⟨hab, hbT⟩
  change HasDerivAt f (v (f b)) b ∧ f b ∈ s ∧
    HasDerivAt β (v (β b)) b ∧ β b ∈ s ∧
    b ∈ Ioo (T - ε₀) (T + ε₀) at hbAll
  let ε := T - b
  have hε : 0 < ε := sub_pos.mpr hbT
  have hε_lt : ε < ε₀ := by
    dsimp [ε]
    linarith [hbAll.2.2.2.2.1]
  have hε_lt' := hε_lt
  dsimp [ε] at hε_lt'
  have hβLocal : ∀ t ∈ Ioo (T - ε) (T + ε),
      HasDerivAt β (v (β t)) t := by
    intro t ht
    rcases ht with ⟨htLower, htUpper⟩
    apply hβ t
    dsimp [ε] at htLower htUpper ⊢
    constructor <;> linarith
  have hfContIcc : ContinuousOn f (Icc b T) := by
    intro t ht
    by_cases htT : t = T
    · subst t
      exact hfCont.continuousWithinAt
    · have htb : b ≤ t := ht.1
      have htlt : t < T := lt_of_le_of_ne ht.2 htT
      have hat : a < t := hab.trans_le htb
      exact (ha ⟨hat, htlt⟩).1.continuousAt.continuousWithinAt
  have hβContIcc : ContinuousOn β (Icc b T) := by
    intro t ht
    have hbt : b ≤ t := ht.1
    have htTle : t ≤ T := ht.2
    have htlocal : t ∈ Ioo (T - ε₀) (T + ε₀) := by
      have hbLower := hbAll.2.2.2.2.1
      constructor <;> linarith
    exact (hβ t htlocal).continuousAt.continuousWithinAt
  have hfDeriv : ∀ t ∈ Ioc b T,
      HasDerivWithinAt f (v (f t)) (Iic t) t := by
    intro t ht
    by_cases htT : t = T
    · subst t
      simpa only [hfT] using hfEndpoint
    · have hat : a < t := hab.trans ht.1
      have htlt : t < T := lt_of_le_of_ne ht.2 htT
      exact (ha ⟨hat, htlt⟩).1.hasDerivWithinAt
  have hβDeriv : ∀ t ∈ Ioc b T,
      HasDerivWithinAt β (v (β t)) (Iic t) t := by
    intro t ht
    have hbt : b < t := ht.1
    have htTle : t ≤ T := ht.2
    have htlocal : t ∈ Ioo (T - ε₀) (T + ε₀) := by
      have hbLower := hbAll.2.2.2.2.1
      constructor <;> linarith
    exact (hβ t htlocal).hasDerivWithinAt
  have hfMem : ∀ t ∈ Ioc b T, f t ∈ s := by
    intro t ht
    by_cases htT : t = T
    · subst t
      simpa only [hfT] using hxTs
    · have hat : a < t := hab.trans ht.1
      have htlt : t < T := lt_of_le_of_ne ht.2 htT
      exact (ha ⟨hat, htlt⟩).2.1
  have hβMem : ∀ t ∈ Ioc b T, β t ∈ s := by
    intro t ht
    by_cases htT : t = T
    · subst t
      simpa only [hβT] using hxTs
    · have hat : a < t := hab.trans ht.1
      have htlt : t < T := lt_of_le_of_ne ht.2 htT
      exact (ha ⟨hat, htlt⟩).2.2.2.1
  have heq : EqOn f β (Icc b T) := by
    apply ODE_solution_unique_of_mem_Icc_left
      (v := fun _ => v) (s := fun _ => s) (K := K)
    · intro _ _
      exact hvLip
    · exact hfContIcc
    · exact hfDeriv
    · exact hfMem
    · exact hβContIcc
    · exact hβDeriv
    · exact hβMem
    · exact hfT.trans hβT.symm
  refine ⟨β, ε, hε, hβT, hβLocal, ?_⟩
  simpa only [ε, sub_sub_cancel] using heq

end BryantVerification
