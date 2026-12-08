import BryantVerification.TipFiniteHorizon
import BryantVerification.BryantTailAsymptotics

/-!
# A single exact physical continuation on the positive ray

Finite-horizon existence is first packaged with one fixed point of the
normalized analytic tip germ.  Uniqueness in positive phase boxes makes all
such finite-horizon solutions agree on overlaps.  A direct-limit curve is
then obtained by evaluating an arbitrary chosen finite continuation whose
horizon lies strictly to the right of the evaluation point.  Overlap
uniqueness makes this definition locally equal to one fixed classical
continuation, so it solves the original Bryant phase ODE on the whole ray.
-/

namespace BryantVerification

open Set Filter
open scoped NNReal Topology

/-! ## Uniqueness for solutions supplied on closed intervals -/

/-- A version of positive-box uniqueness adapted to the
`HasDerivWithinAt ... (Icc δ T)` output of Picard--Lindelöf. -/
theorem bryantPhase_unique_on_positiveBox_within
    {n δ T η H P : ℝ} (hδ : 0 < δ) (_hδT : δ < T) (hη : 0 < η)
    {f g : ℝ → BryantPhaseSpace}
    (hf : ∀ t ∈ Icc δ T,
      HasDerivWithinAt f (bryantVectorField n (f t)) (Icc δ T) t)
    (hg : ∀ t ∈ Icc δ T,
      HasDerivWithinAt g (bryantVectorField n (g t)) (Icc δ T) t)
    (hfs : ∀ t ∈ Icc δ T, f t ∈ positiveBryantBox δ T η H P)
    (hgs : ∀ t ∈ Icc δ T, g t ∈ positiveBryantBox δ T η H P)
    (heq : f δ = g δ) :
    EqOn f g (Icc δ T) := by
  obtain ⟨K, hLip⟩ :=
    bryantVectorField_lipschitzOn_positiveBox n δ T η H P hδ hη
  apply ODE_solution_unique_of_mem_Icc_right
    (v := fun _ => bryantVectorField n)
    (s := fun _ => positiveBryantBox δ T η H P) (K := K)
    (fun _ _ => hLip)
  · intro t ht
    exact (hf t ht).continuousWithinAt
  · intro t ht
    have ht' : t ∈ Icc δ T := ⟨ht.1, ht.2.le⟩
    apply ((hf t ht').mono inter_subset_left).congr_set
    filter_upwards [Iio_mem_nhds ht.2] with s hs
    apply propext
    constructor
    · intro hsInter
      exact hsInter.2
    · intro hsIci
      exact ⟨⟨ht.1.trans hsIci, hs.le⟩, hsIci⟩
  · intro t ht
    exact hfs t ⟨ht.1, ht.2.le⟩
  · intro t ht
    exact (hg t ht).continuousWithinAt
  · intro t ht
    have ht' : t ∈ Icc δ T := ⟨ht.1, ht.2.le⟩
    apply ((hg t ht').mono inter_subset_left).congr_set
    filter_upwards [Iio_mem_nhds ht.2] with s hs
    apply propext
    constructor
    · intro hsInter
      exact hsInter.2
    · intro hsIci
      exact ⟨⟨ht.1.trans hsIci, hs.le⟩, hsIci⟩
  · intro t ht
    exact hgs t ⟨ht.1, ht.2.le⟩
  · exact heq

/-- The phase time coordinate is synchronized with the independent variable
for a closed-interval solution of the original (unclipped) vector field. -/
theorem bryantPhase_time_eq_on_Icc
    {n δ T : ℝ} (hδT : δ < T)
    {xδ : BryantPhaseSpace} {α : ℝ → BryantPhaseSpace}
    (hxδ : xδ.1 = δ) (hαδ : α δ = xδ)
    (hα : ∀ t ∈ Icc δ T,
      HasDerivWithinAt α (bryantVectorField n (α t)) (Icc δ T) t) :
    ∀ t ∈ Icc δ T, (α t).1 = t := by
  let ξα : ℝ → ℝ := fun t => (α t).1
  have hξDeriv : ∀ t ∈ Icc δ T,
      HasDerivWithinAt ξα 1 (Icc δ T) t := by
    intro t ht
    have hf := (hα t ht).hasFDerivWithinAt.fst.hasDerivWithinAt
    simpa [ξα, bryantVectorField] using hf
  have hξDiff : DifferentiableOn ℝ ξα (Icc δ T) := by
    intro t ht
    exact (hξDeriv t ht).differentiableWithinAt
  have hIdDiff : DifferentiableOn ℝ id (Icc δ T) :=
    differentiable_id.differentiableOn
  have hud : UniqueDiffOn ℝ (Icc δ T) := uniqueDiffOn_Icc hδT
  have hFDerivEq : Set.EqOn
      (fderivWithin ℝ ξα (Icc δ T))
      (fderivWithin ℝ id (Icc δ T)) (Icc δ T) := by
    intro t ht
    have hut := hud t ht
    rw [(hξDeriv t ht).hasFDerivWithinAt.fderivWithin hut,
      (hasDerivAt_id t).hasDerivWithinAt.hasFDerivWithinAt.fderivWithin hut]
  have hinitial : ξα δ = id δ := by
    simp [ξα, hαδ, hxδ]
  exact (convex_Icc δ T).eqOn_of_fderivWithin_eq
    hξDiff hIdDiff hud hFDerivEq (left_mem_Icc.mpr hδT.le) hinitial

/-! ## One fixed analytic seed and compatible finite continuations -/

/-- An exact physical continuation of the fixed normalized tip state on one
closed horizon. -/
structure NormalizedTipFiniteContinuation (n δ T : ℝ) where
  curve : ℝ → BryantPhaseSpace
  initial : curve δ = normalizedTipPhaseState n δ
  physical : ∀ t ∈ Icc δ T,
    0 < (curve t).2.1 ∧ (curve t).2.1 ≤ 1 ∧ (curve t).2.2 ≤ 0 ∧
      bryantFirstIntegral n t (curve t).2.1 (curve t).2.2 = 1
  inBox : ∀ t ∈ Icc δ T,
    curve t ∈ positiveBryantBox δ T (1 / (T + 2)) 1
      ((n - 2) ^ 2 / (2 * (n - 1)))
  exact : ∀ t ∈ Icc δ T,
    HasDerivWithinAt curve (bryantVectorField n (curve t)) (Icc δ T) t

/-- A single sufficiently small positive point of the normalized analytic
germ initializes exact physical solutions on every later finite horizon. -/
theorem exists_fixed_normalizedTip_seed_all_finite_horizons
    {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∃ δ > 0,
      0 < (normalizedTipPhaseState n δ).2.1 ∧
      (normalizedTipPhaseState n δ).2.1 < 1 ∧
      (normalizedTipPhaseState n δ).2.2 < 0 ∧
      bryantFirstIntegral n δ
        (normalizedTipPhaseState n δ).2.1
        (normalizedTipPhaseState n δ).2.2 = 1 ∧
      (∃ ρ > δ, ∃ germ : NormalizedTipFiniteContinuation n δ ρ,
        germ.curve = normalizedTipPhaseState n) ∧
      (∀ T, δ < T → Nonempty (NormalizedTipFiniteContinuation n δ T)) ∧
      ∀ ξ ∈ Ioo (0 : ℝ) (2 * δ),
        0 < tipAnalyticSolution n (normalizedTipSlope n) ξ ∧
        tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ < 0 ∧
        bryantFirstIntegral n ξ
            (tipAnalyticSolution n (normalizedTipSlope n) ξ)
            (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ) = 1 ∧
        HasDerivAt (tipAnalyticSolution n (normalizedTipSlope n))
          (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ) ξ ∧
        HasDerivAt (tipAnalyticSolutionD1 n (normalizedTipSlope n))
          (tipAnalyticSolutionD2 n (normalizedTipSlope n) ξ) ξ ∧
        familyResidual n ξ
            (tipAnalyticSolution n (normalizedTipSlope n) ξ)
            (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ)
            (tipAnalyticSolutionD2 n (normalizedTipSlope n) ξ) = 0 := by
  obtain ⟨r, hr, hgerm⟩ := exists_normalizedTip_physical_germ hn3 hn6
  let δ := r / 2
  let ρ := 3 * r / 4
  have hδ : 0 < δ := half_pos hr
  have hδr : δ < r := half_lt_self hr
  have hδρ : δ < ρ := by dsimp [δ, ρ]; nlinarith
  have hρr : ρ < r := by dsimp [ρ]; nlinarith
  obtain ⟨hh, hh1, hp, hI, _hhDeriv, _hpDeriv, _hres⟩ :=
    hgerm δ ⟨hδ, hδr⟩
  refine ⟨δ, hδ, by simpa using hh, by simpa using hh1,
    by simpa using hp, by simpa using hI, ?_, ?_, ?_⟩
  case refine_3 =>
    intro ξ hξ
    have hξr : ξ < r := by
      have h2δ : 2 * δ = r := by dsimp [δ]; ring
      rw [h2δ] at hξ
      exact hξ.2
    obtain ⟨hhξ, -, hpξ, hIξ, hdξ, hd2ξ, hresξ⟩ := hgerm ξ ⟨hξ.1, hξr⟩
    exact ⟨hhξ, hpξ, hIξ, hdξ, hd2ξ, hresξ⟩
  · let germCurve : ℝ → BryantPhaseSpace := normalizedTipPhaseState n
    have hphysical : ∀ t ∈ Icc δ ρ,
        0 < (germCurve t).2.1 ∧ (germCurve t).2.1 ≤ 1 ∧
          (germCurve t).2.2 ≤ 0 ∧
          bryantFirstIntegral n t (germCurve t).2.1 (germCurve t).2.2 = 1 := by
      intro t ht
      have htpos : 0 < t := hδ.trans_le ht.1
      have htr : t < r := ht.2.trans_lt hρr
      obtain ⟨hht, hht1, hpt, hIt, _hdh, _hdp, _hres⟩ :=
        hgerm t ⟨htpos, htr⟩
      simpa [germCurve] using And.intro hht
        (And.intro hht1.le (And.intro hpt.le hIt))
    have hbox : ∀ t ∈ Icc δ ρ,
        germCurve t ∈ positiveBryantBox δ ρ (1 / (ρ + 2)) 1
          ((n - 2) ^ 2 / (2 * (n - 1))) := by
      intro t ht
      obtain ⟨hht, hht1, hpt, hIt⟩ := hphysical t ht
      have hb := unitFirstIntegral_phase_mem_finiteHorizonBox hn3
        ht.1 ht.2 (hδ.trans_le ht.1) hht hht1 hpt hIt
      simpa [germCurve, normalizedTipPhaseState] using hb
    have hexact : ∀ t ∈ Icc δ ρ,
        HasDerivWithinAt germCurve (bryantVectorField n (germCurve t))
          (Icc δ ρ) t := by
      intro t ht
      have htpos : 0 < t := hδ.trans_le ht.1
      have htr : t < r := ht.2.trans_lt hρr
      obtain ⟨hht, _hht1, _hpt, _hIt, hdh, hdp, hres⟩ :=
        hgerm t ⟨htpos, htr⟩
      have hphase := scalarBryantSolution_hasDerivAt_phase
        (n := n) (ξ := t)
        (h := tipAnalyticSolution n (normalizedTipSlope n))
        (h₁ := tipAnalyticSolutionD1 n (normalizedTipSlope n))
        (h₂ := tipAnalyticSolutionD2 n (normalizedTipSlope n))
        (ne_of_gt htpos) (ne_of_gt hht) hdh hdp hres
      dsimp [germCurve, normalizedTipPhaseState]
      exact hphase.hasDerivWithinAt
    let germ : NormalizedTipFiniteContinuation n δ ρ :=
      ⟨germCurve, rfl, hphysical, hbox, hexact⟩
    exact ⟨ρ, hδρ, germ, rfl⟩
  intro T hδT
  obtain ⟨α, hαδ, hphysical, hbox, hexact⟩ :=
    bryantPhase_exists_on_unitFirstIntegralBox_with_physical_phase
      hn3 hδ hδT (normalizedTipPhaseState n δ)
      (normalizedTipPhaseState_time n δ)
      (by simpa using hh) (by simpa using hh1)
      (by simpa using hp) (by simpa using hI)
  exact ⟨⟨α, hαδ, hphysical, hbox, hexact⟩⟩

/-- Any two fixed-seed finite continuations agree throughout their common
horizon.  Thus no compatibility choice is hidden in the later gluing. -/
theorem NormalizedTipFiniteContinuation.eqOn_common
    {n δ T U : ℝ} (_hn3 : 3 ≤ n) (hδ : 0 < δ)
    (hδT : δ < T) (hδU : δ < U)
    (f : NormalizedTipFiniteContinuation n δ T)
    (g : NormalizedTipFiniteContinuation n δ U) :
    EqOn f.curve g.curve (Icc δ (min T U)) := by
  let R := min T U
  let η := min (1 / (T + 2)) (1 / (U + 2))
  let P := (n - 2) ^ 2 / (2 * (n - 1))
  have hδR : δ < R := lt_min hδT hδU
  have hTpos : 0 < T := hδ.trans hδT
  have hUpos : 0 < U := hδ.trans hδU
  have hηT : 0 < 1 / (T + 2) := by positivity
  have hηU : 0 < 1 / (U + 2) := by positivity
  have hη : 0 < η := lt_min hηT hηU
  have hRT : R ≤ T := min_le_left _ _
  have hRU : R ≤ U := min_le_right _ _
  have hfTime := bryantPhase_time_eq_on_Icc hδT
    (normalizedTipPhaseState_time n δ) f.initial f.exact
  have hgTime := bryantPhase_time_eq_on_Icc hδU
    (normalizedTipPhaseState_time n δ) g.initial g.exact
  have hfExact : ∀ t ∈ Icc δ R,
      HasDerivWithinAt f.curve (bryantVectorField n (f.curve t)) (Icc δ R) t := by
    intro t ht
    exact (f.exact t ⟨ht.1, ht.2.trans hRT⟩).mono
      (Icc_subset_Icc_right hRT)
  have hgExact : ∀ t ∈ Icc δ R,
      HasDerivWithinAt g.curve (bryantVectorField n (g.curve t)) (Icc δ R) t := by
    intro t ht
    exact (g.exact t ⟨ht.1, ht.2.trans hRU⟩).mono
      (Icc_subset_Icc_right hRU)
  have hfBox : ∀ t ∈ Icc δ R,
      f.curve t ∈ positiveBryantBox δ R η 1 P := by
    intro t ht
    have htT : t ∈ Icc δ T := ⟨ht.1, ht.2.trans hRT⟩
    have hb := f.inBox t htT
    rw [positiveBryantBox] at hb ⊢
    refine ⟨?_, ⟨⟨?_, hb.2.1.2⟩, hb.2.2⟩⟩
    · simpa only [hfTime t htT] using ht
    · exact (min_le_left _ _).trans hb.2.1.1
  have hgBox : ∀ t ∈ Icc δ R,
      g.curve t ∈ positiveBryantBox δ R η 1 P := by
    intro t ht
    have htU : t ∈ Icc δ U := ⟨ht.1, ht.2.trans hRU⟩
    have hb := g.inBox t htU
    rw [positiveBryantBox] at hb ⊢
    refine ⟨?_, ⟨⟨?_, hb.2.1.2⟩, hb.2.2⟩⟩
    · simpa only [hgTime t htU] using ht
    · exact (min_le_right _ _).trans hb.2.1.1
  exact bryantPhase_unique_on_positiveBox_within hδ hδR hη
    hfExact hgExact hfBox hgBox (f.initial.trans g.initial.symm)

/-! ## Direct-limit gluing on the whole positive ray -/

/-- A coherent nested-horizon family, chosen from finite-horizon existence.
Every two members agree on their common domain. -/
theorem exists_coherent_normalizedTip_continuation_family
    {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∃ δ > 0,
      ∃ ρ > δ, ∃ germ : NormalizedTipFiniteContinuation n δ ρ,
        germ.curve = normalizedTipPhaseState n ∧
        ∃ A : (T : ℝ) → δ < T → NormalizedTipFiniteContinuation n δ T,
          (∀ T U (hT : δ < T) (hU : δ < U),
            EqOn (A T hT).curve (A U hU).curve (Icc δ (min T U))) ∧
          ∀ ξ ∈ Ioo (0 : ℝ) (2 * δ),
            0 < tipAnalyticSolution n (normalizedTipSlope n) ξ ∧
            tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ < 0 ∧
            bryantFirstIntegral n ξ
                (tipAnalyticSolution n (normalizedTipSlope n) ξ)
                (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ) = 1 ∧
            HasDerivAt (tipAnalyticSolution n (normalizedTipSlope n))
              (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ) ξ ∧
            HasDerivAt (tipAnalyticSolutionD1 n (normalizedTipSlope n))
              (tipAnalyticSolutionD2 n (normalizedTipSlope n) ξ) ξ ∧
            familyResidual n ξ
                (tipAnalyticSolution n (normalizedTipSlope n) ξ)
                (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ)
                (tipAnalyticSolutionD2 n (normalizedTipSlope n) ξ) = 0 := by
  obtain ⟨δ, hδ, _hh, _hh1, _hp, _hI,
      ⟨ρ, hδρ, germ, hgerm⟩, hall, hgermBelow⟩ :=
    exists_fixed_normalizedTip_seed_all_finite_horizons hn3 hn6
  let A : (T : ℝ) → δ < T → NormalizedTipFiniteContinuation n δ T :=
    fun T hT => Classical.choice (hall T hT)
  refine ⟨δ, hδ, ρ, hδρ, germ, hgerm, A, ?_, hgermBelow⟩
  intro T U hT hU
  exact NormalizedTipFiniteContinuation.eqOn_common hn3 hδ hT hU
    (A T hT) (A U hU)

/-- **Global exact physical Bryant trajectory from the normalized tip.**
For `3 ≤ n ≤ 6`, there is one phase curve on `Ici δ` which starts at an
exact point of the normalized analytic germ, satisfies the original Bryant
ODE, and preserves `0 < h ≤ 1`, `p ≤ 0`, and `I = 1` at every point of the
ray.  At the left endpoint the derivative is understood within `Ici δ`; at
every later point it is an ordinary two-sided derivative. -/
theorem exists_normalizedTip_exact_physical_on_Ici
    {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∃ δ > 0, ∃ α : ℝ → BryantPhaseSpace,
      α δ = normalizedTipPhaseState n δ ∧
      (∃ ρ > δ, EqOn α (normalizedTipPhaseState n) (Icc δ ρ)) ∧
      (∀ t ∈ Ici δ, (α t).1 = t) ∧
      (∀ t ∈ Ici δ,
        0 < (α t).2.1 ∧ (α t).2.1 ≤ 1 ∧ (α t).2.2 ≤ 0 ∧
          bryantFirstIntegral n t (α t).2.1 (α t).2.2 = 1) ∧
      (∀ t ∈ Ici δ,
        HasDerivWithinAt α (bryantVectorField n (α t)) (Ici δ) t) ∧
      (∀ t, δ < t → HasDerivAt α (bryantVectorField n (α t)) t) ∧
      ∀ ξ ∈ Ioo (0 : ℝ) (2 * δ),
        0 < tipAnalyticSolution n (normalizedTipSlope n) ξ ∧
        tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ < 0 ∧
        bryantFirstIntegral n ξ
            (tipAnalyticSolution n (normalizedTipSlope n) ξ)
            (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ) = 1 ∧
        HasDerivAt (tipAnalyticSolution n (normalizedTipSlope n))
          (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ) ξ ∧
        HasDerivAt (tipAnalyticSolutionD1 n (normalizedTipSlope n))
          (tipAnalyticSolutionD2 n (normalizedTipSlope n) ξ) ξ ∧
        familyResidual n ξ
            (tipAnalyticSolution n (normalizedTipSlope n) ξ)
            (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ)
            (tipAnalyticSolutionD2 n (normalizedTipSlope n) ξ) = 0 := by
  obtain ⟨δ, hδ, ρ, hδρ, germ, hgerm, A, hcompat, hgermBelow⟩ :=
    exists_coherent_normalizedTip_continuation_family hn3 hn6
  let horizon : ℝ → ℝ := fun t => max (δ + 1) (t + 1)
  have hhorizon (t : ℝ) : δ < horizon t := by
    dsimp [horizon]
    exact lt_of_lt_of_le (by linarith) (le_max_left _ _)
  have ht_horizon (t : ℝ) : t < horizon t := by
    dsimp [horizon]
    exact lt_of_lt_of_le (by linarith) (le_max_right _ _)
  let α : ℝ → BryantPhaseSpace := fun t => (A (horizon t) (hhorizon t)).curve t
  have hlocal (t : ℝ) (ht : t ∈ Ici δ) :
      ∃ U, ∃ hδU : δ < U, t < U ∧
        α =ᶠ[𝓝[Ici δ] t] (A U hδU).curve := by
    let U := horizon t + 1
    have hδU : δ < U := (hhorizon t).trans (by dsimp [U]; linarith)
    have htU : t < U := (ht_horizon t).trans (by dsimp [U]; linarith)
    refine ⟨U, hδU, htU, ?_⟩
    have hUnhds : ∀ᶠ s in 𝓝 t, s ∈ Iio U := Iio_mem_nhds htU
    have hUwithin : ∀ᶠ s in 𝓝[Ici δ] t, s ∈ Iio U :=
      hUnhds.filter_mono inf_le_left
    filter_upwards [hUwithin, self_mem_nhdsWithin] with s hsU hsδ
    change (A (horizon s) (hhorizon s)).curve s = (A U hδU).curve s
    apply hcompat (horizon s) U (hhorizon s) hδU
    exact ⟨hsδ, le_min (ht_horizon s).le hsU.le⟩
  have hαδ : α δ = normalizedTipPhaseState n δ := by
    exact (A (horizon δ) (hhorizon δ)).initial
  have hagreeGerm : EqOn α (normalizedTipPhaseState n) (Icc δ ρ) := by
    intro t ht
    rw [← hgerm]
    have hAρgerm := NormalizedTipFiniteContinuation.eqOn_common
      hn3 hδ hδρ hδρ (A ρ hδρ) germ
    have htρ : t ∈ Icc δ (min ρ ρ) := by simpa using ht
    exact (hcompat (horizon t) ρ (hhorizon t) hδρ
      ⟨ht.1, le_min (ht_horizon t).le ht.2⟩).trans (hAρgerm htρ)
  have htime : ∀ t ∈ Ici δ, (α t).1 = t := by
    intro t ht
    have htIcc : t ∈ Icc δ (horizon t) := ⟨ht, (ht_horizon t).le⟩
    exact bryantPhase_time_eq_on_Icc (hhorizon t)
      (normalizedTipPhaseState_time n δ)
      (A (horizon t) (hhorizon t)).initial
      (A (horizon t) (hhorizon t)).exact t htIcc
  have hphysical : ∀ t ∈ Ici δ,
      0 < (α t).2.1 ∧ (α t).2.1 ≤ 1 ∧ (α t).2.2 ≤ 0 ∧
        bryantFirstIntegral n t (α t).2.1 (α t).2.2 = 1 := by
    intro t ht
    exact (A (horizon t) (hhorizon t)).physical t
      ⟨ht, (ht_horizon t).le⟩
  have hexactWithin : ∀ t ∈ Ici δ,
      HasDerivWithinAt α (bryantVectorField n (α t)) (Ici δ) t := by
    intro t ht
    obtain ⟨U, hδU, htU, heq⟩ := hlocal t ht
    have htIcc : t ∈ Icc δ U := ⟨ht, htU.le⟩
    have hAU := (A U hδU).exact t htIcc
    have hsets : Icc δ U =ᶠ[𝓝 t] Ici δ := by
      filter_upwards [Iio_mem_nhds htU] with s hs
      apply propext
      constructor
      · intro hsIcc
        exact hsIcc.1
      · intro hsIci
        exact ⟨hsIci, hs.le⟩
    have hAU' : HasDerivWithinAt (A U hδU).curve
        (bryantVectorField n ((A U hδU).curve t)) (Ici δ) t :=
      hAU.congr_set hsets
    have heqAt : α t = (A U hδU).curve t :=
      heq.self_of_nhdsWithin ht
    rw [heqAt]
    exact hAU'.congr_of_eventuallyEq heq heqAt
  refine ⟨δ, hδ, α, hαδ, ⟨ρ, hδρ, hagreeGerm⟩,
    htime, hphysical, hexactWithin, ?_, hgermBelow⟩
  intro t ht
  exact (hexactWithin t ht.le).hasDerivAt (Ici_mem_nhds ht)

/-- Scalar projection of the global phase trajectory, together with the
complete first-order tail package.  In particular, the exact global
trajectory constructed above satisfies `h → 0`, `ξ p → 0`, `ξ h → 1`, and
the displayed strict pointwise remainder estimate eventually. -/
theorem exists_normalizedTip_exact_physical_with_tail
    {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∃ δ > 0, ∃ α : ℝ → BryantPhaseSpace,
      α δ = normalizedTipPhaseState n δ ∧
      (∃ ρ > δ, EqOn α (normalizedTipPhaseState n) (Icc δ ρ)) ∧
      (∀ t ∈ Ici δ, (α t).1 = t) ∧
      (∀ t ∈ Ici δ,
        0 < (α t).2.1 ∧ (α t).2.1 ≤ 1 ∧ (α t).2.2 ≤ 0 ∧
          bryantFirstIntegral n t (α t).2.1 (α t).2.2 = 1) ∧
      (∀ t, δ < t → HasDerivAt α (bryantVectorField n (α t)) t) ∧
      (∀ ξ ∈ Ioo (0 : ℝ) (2 * δ),
        0 < tipAnalyticSolution n (normalizedTipSlope n) ξ ∧
        tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ < 0 ∧
        bryantFirstIntegral n ξ
            (tipAnalyticSolution n (normalizedTipSlope n) ξ)
            (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ) = 1 ∧
        HasDerivAt (tipAnalyticSolution n (normalizedTipSlope n))
          (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ) ξ ∧
        HasDerivAt (tipAnalyticSolutionD1 n (normalizedTipSlope n))
          (tipAnalyticSolutionD2 n (normalizedTipSlope n) ξ) ξ ∧
        familyResidual n ξ
            (tipAnalyticSolution n (normalizedTipSlope n) ξ)
            (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ)
            (tipAnalyticSolutionD2 n (normalizedTipSlope n) ξ) = 0) ∧
      let h : ℝ → ℝ := fun t => (α t).2.1
      let p : ℝ → ℝ := fun t => (α t).2.2
      Filter.Tendsto h Filter.atTop (nhds 0) ∧
        Filter.Tendsto (fun ξ => ξ * p ξ) Filter.atTop (nhds 0) ∧
        Filter.Tendsto (fun ξ => ξ * h ξ) Filter.atTop (nhds 1) ∧
        (∀ᶠ ξ : ℝ in Filter.atTop,
          |ξ * h ξ - 1| ≤ h ξ +
            ((ξ * p ξ) ^ 2 + 2 * (n - 1) * |ξ * p ξ|) / (n - 2) ^ 2) := by
  obtain ⟨δ, hδ, α, hαδ, hagreeGerm, htime, hphysical,
      _hexactWithin, hexact, hgermBelow⟩ :=
    exists_normalizedTip_exact_physical_on_Ici hn3 hn6
  let h : ℝ → ℝ := fun t => (α t).2.1
  let p : ℝ → ℝ := fun t => (α t).2.2
  let R : ℝ := δ + 1
  have hR : 0 < R := by dsimp [R]; linarith
  have hδR : δ < R := by dsimp [R]; linarith
  have hh : ∀ ξ, R ≤ ξ → 0 < h ξ := by
    intro ξ hξ
    exact (hphysical ξ (hδR.le.trans hξ)).1
  have hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1 := by
    intro ξ hξ
    exact (hphysical ξ (hδR.le.trans hξ)).2.1
  have hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0 := by
    intro ξ hξ
    exact (hphysical ξ (hδR.le.trans hξ)).2.2.1
  have hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1 := by
    intro ξ hξ
    exact (hphysical ξ (hδR.le.trans hξ)).2.2.2
  have hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ := by
    intro ξ hξ
    have hphase := hexact ξ (hδR.trans_le hξ)
    have hd := ((hphase.hasFDerivAt.snd).fst).hasDerivAt
    simpa [h, p, bryantVectorField] using hd
  have htail := bryantFirstIntegral_one_tailAsymptotics_of_physicalDerivative
    hn3 hR hh hh1 hp hI hhp
  exact ⟨δ, hδ, α, hαδ, hagreeGerm, htime, hphysical, hexact, hgermBelow, by
    simpa [h, p] using htail⟩

end BryantVerification
