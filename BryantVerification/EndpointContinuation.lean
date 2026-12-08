import BryantVerification.GlobalContinuation

/-!
# Finite endpoint continuation for the Bryant phase ODE

This module isolates the compactness step used after a positive phase-box
estimate.  A trajectory staying in such a box has a finite left endpoint;
the endpoint is nonsingular, admits a local Picard--Lindelöf restart, and the
restart agrees with the incoming branch by uniqueness.

The hypotheses deliberately concern an exact ODE trajectory.  Numerical
enclosures of an approximate spline do not supply those hypotheses by
themselves.
-/

namespace BryantVerification

open Set Filter
open scoped NNReal Topology

theorem bryantPhase_has_finite_left_endpoint_of_positiveBox
    {n δ T η H P : ℝ} (hδ : 0 < δ) (hη : 0 < η) (hδT : δ < T)
    {f : ℝ → BryantPhaseSpace}
    (hf : ∀ t ∈ Ioo δ T,
      HasDerivAt f (bryantVectorField n (f t)) t)
    (hfs : ∀ t ∈ Ioo δ T,
      f t ∈ positiveBryantBox δ T η H P) :
    ∃ g : ℝ → BryantPhaseSpace,
      EqOn f g (Ioo δ T) ∧
      g T ∈ positiveBryantBox δ T η H P ∧
      Tendsto f (𝓝[<] T) (𝓝 (g T)) ∧
      Continuous g ∧
      (∀ t ∈ Ioo δ T,
        HasDerivAt g (bryantVectorField n (g t)) t) ∧
      HasDerivWithinAt g (bryantVectorField n (g T)) (Iic T) T := by
  let S := positiveBryantBox δ T η H P
  let v := bryantVectorField n
  have hmid : (δ + T) / 2 ∈ Ioo δ T := by
    constructor <;> linarith
  have hSnonempty : S.Nonempty := ⟨f ((δ + T) / 2), hfs _ hmid⟩
  have hvCont : ContinuousOn v S := by
    exact (bryantVectorField_contDiffOn_positiveBox n δ T η H P hδ hη).continuousOn
  have hvNormCont : ContinuousOn (fun x => ‖v x‖₊) S := hvCont.nnnorm
  obtain ⟨xm, hxm, hmax⟩ :=
    (positiveBryantBox_compact δ T η H P).exists_isMaxOn hSnonempty hvNormCont
  let C : ℝ≥0 := ‖v xm‖₊
  have hvBound : ∀ x ∈ S, ‖v x‖₊ ≤ C := by
    intro x hx
    exact hmax hx
  have hfLip : LipschitzOnWith C f (Ioo δ T) := by
    apply (convex_Ioo δ T).lipschitzOnWith_of_nnnorm_hasDerivWithin_le
    · intro t ht
      exact (hf t ht).hasDerivWithinAt
    · intro t ht
      exact hvBound (f t) (hfs t ht)
  obtain ⟨g, hgLip, hfg⟩ := hfLip.extend_finite_dimension
  have hfgEventually : f =ᶠ[𝓝[<] T] g :=
    Filter.eventuallyEq_of_mem (Ioo_mem_nhdsLT hδT) hfg
  have hgTendsto : Tendsto g (𝓝[<] T) (𝓝 (g T)) :=
    tendsto_inf_left hgLip.continuous.continuousAt
  have hfTendsto : Tendsto f (𝓝[<] T) (𝓝 (g T)) :=
    hgTendsto.congr' hfgEventually.symm
  have hSclosed : IsClosed S := (positiveBryantBox_compact δ T η H P).isClosed
  have hfsEventually : ∀ᶠ t in 𝓝[<] T, f t ∈ S := by
    filter_upwards [Ioo_mem_nhdsLT hδT] with t ht
    exact hfs t ht
  have hgTmem : g T ∈ S := hSclosed.mem_of_tendsto hfTendsto hfsEventually
  have hfgDeriv : ∀ t ∈ Ioo δ T,
      HasDerivAt g (v (g t)) t := by
    intro t ht
    have heq : f =ᶠ[𝓝 t] g :=
      Filter.eventuallyEq_of_mem (isOpen_Ioo.mem_nhds ht) hfg
    have hgt : g t = f t := (hfg ht).symm
    simpa [hgt] using (hf t ht).congr_of_eventuallyEq heq.symm
  have hgDiff : DifferentiableOn ℝ g (Ioo δ T) := by
    intro t ht
    exact (hfgDeriv t ht).differentiableAt.differentiableWithinAt
  obtain ⟨hT0, hhT0⟩ := positiveBryantBox_nonsingular hδ hη hgTmem
  have hvT : ContinuousAt v (g T) :=
    (bryantVectorField_contDiffAt n (g T) hT0 hhT0).continuousAt
  have hvTendsto : Tendsto (fun t => v (g t)) (𝓝[<] T) (𝓝 (v (g T))) :=
    hvT.tendsto.comp hgTendsto
  have hderivEventually :
      (fun t => deriv g t) =ᶠ[𝓝[<] T] (fun t => v (g t)) := by
    filter_upwards [Ioo_mem_nhdsLT hδT] with t ht
    exact (hfgDeriv t ht).deriv
  have hderivTendsto : Tendsto (fun t => deriv g t) (𝓝[<] T) (𝓝 (v (g T))) :=
    hvTendsto.congr' hderivEventually.symm
  have hgEndpoint : HasDerivWithinAt g (v (g T)) (Iic T) T :=
    hasDerivWithinAt_Iic_of_tendsto_deriv hgDiff
      hgLip.continuous.continuousAt.continuousWithinAt
        (Ioo_mem_nhdsLT hδT) hderivTendsto
  exact ⟨g, hfg, hgTmem, hfTendsto, hgLip.continuous, hfgDeriv, hgEndpoint⟩

theorem bryantPhase_restart_agrees_at_finite_left_endpoint
    {n T : ℝ} {xT : BryantPhaseSpace}
    (hT0 : xT.1 ≠ 0) (hhT0 : xT.2.1 ≠ 0)
    {f : ℝ → BryantPhaseSpace}
    (hfT : f T = xT) (hfCont : ContinuousAt f T)
    (hfLeft : ∀ᶠ t in 𝓝[<] T,
      HasDerivAt f (bryantVectorField n (f t)) t)
    (hfEndpoint :
      HasDerivWithinAt f (bryantVectorField n xT) (Iic T) T) :
    ∃ β : ℝ → BryantPhaseSpace, ∃ ε > (0 : ℝ),
      β T = xT ∧
      (∀ t ∈ Ioo (T - ε) (T + ε),
        HasDerivAt β (bryantVectorField n (β t)) t) ∧
      EqOn f β (Icc (T - ε) T) := by
  let v := bryantVectorField n
  have hv : ContDiffAt ℝ 1 v xT := bryantVectorField_contDiffAt n xT hT0 hhT0
  obtain ⟨K, s, hs, hvLip⟩ := hv.exists_lipschitzOnWith
  obtain ⟨β, hβT, ε₀, hε₀, hβ⟩ := bryantODE_local_exists n xT hT0 hhT0 T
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
