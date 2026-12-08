import BryantVerification.FiniteHorizonExistence
import Mathlib.Analysis.Calculus.LocalExtr.Basic

/-!
# Physical invariance for the clipped Bryant flow

This file records the exact obstruction in the original formulation of
`BryantClippedPreservesUnitPhase` and develops the forward-invariance lemmas
needed by the corrected formulation with physical unit-level initial data.
-/

namespace BryantVerification

open Set
open scoped Topology

/-- The unrestricted predicate from `FiniteHorizonExistence` cannot hold for
arbitrary initial data.  The flat clipped trajectory is an exact solution,
but its normalized first integral is zero rather than one. -/
theorem not_bryantClippedPreservesUnitPhase_flat
    {n δ T : ℝ} (hδT : δ ≤ T) (hη1 : 1 / (T + 2) ≤ 1)
    (hP : 0 ≤ (n - 2) ^ 2 / (2 * (n - 1))) :
    ¬ BryantClippedPreservesUnitPhase n δ T hδT hη1 hP (δ, 1, 0) := by
  intro hpreserves
  let α : ℝ → BryantPhaseSpace := fun t ↦ (t, 1, 0)
  have hαδ : α δ = (δ, 1, 0) := rfl
  have hα : ∀ t ∈ Icc δ T,
      HasDerivWithinAt α
        (clippedBryantVectorField n δ T (1 / (T + 2)) 1
          ((n - 2) ^ 2 / (2 * (n - 1))) hδT hη1 hP (α t))
        (Icc δ T) t := by
    intro t ht
    have hmem : α t ∈ positiveBryantBox δ T (1 / (T + 2)) 1
        ((n - 2) ^ 2 / (2 * (n - 1))) := by
      exact ⟨ht, ⟨⟨hη1, le_rfl⟩, ⟨by linarith, hP⟩⟩⟩
    rw [clippedBryantVectorField_eq_of_mem hδT hη1 hP hmem]
    have hderiv : HasDerivAt α (1, 0, 0) t := by
      exact (hasDerivAt_id t).prodMk
        ((hasDerivAt_const t (1 : ℝ)).prodMk (hasDerivAt_const t (0 : ℝ)))
    simpa [α, bryantVectorField, bryantAcceleration] using hderiv.hasDerivWithinAt
  have hphase := hpreserves α hαδ hα δ (left_mem_Icc.mpr hδT)
  have hI := hphase.2.2.2
  simp [α] at hI

/-! ## The upper physical signs -/

theorem clipReal_nonneg_of_nonneg
    {P x : ℝ} (hP : 0 ≤ P) (hx : 0 ≤ x) :
    0 ≤ clipReal (-P) P (by linarith) x := by
  change 0 ≤ max (-P) (min P x)
  exact (le_min hP hx).trans (le_max_right _ _)

theorem clipReal_le_self_of_nonneg
    {P x : ℝ} (hP : 0 ≤ P) (hx : 0 ≤ x) :
    clipReal (-P) P (by linarith) x ≤ x := by
  change max (-P) (min P x) ≤ x
  apply max_le
  · linarith
  · exact min_le_right _ _

theorem clipReal_nonpos_of_nonpos
    {P x : ℝ} (hP : 0 ≤ P) (hx : x ≤ 0) :
    clipReal (-P) P (by linarith) x ≤ 0 := by
  change max (-P) (min P x) ≤ 0
  exact max_le (by linarith) ((min_le_right P x).trans hx)

/-- On the clipped positive box, positive slopes satisfy a scalar linear
upper bound for the Bryant acceleration.  This is the quantitative barrier
estimate used with an integrating factor below. -/
theorem bryantAcceleration_le_of_nonnegative_slope
    {n ξ η h p P : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hη : 0 < η)
    (hηh : η ≤ h) (hh1 : h ≤ 1)
    (hp : 0 ≤ p) (hpP : p ≤ P) :
    bryantAcceleration n ξ h p ≤ P / (2 * η) * p := by
  have hh : 0 < h := hη.trans_le hηh
  have hm : 0 ≤ n - 2 := by linarith
  have hterm₁ : (n - 2) * h * (h - 1) ≤ 0 := by
    exact mul_nonpos_of_nonneg_of_nonpos
      (mul_nonneg hm hh.le) (sub_nonpos.mpr hh1)
  have hterm₂ : 0 ≤ (n - 2) * ξ * p := by positivity
  have hnum :
      (n - 2) * h * (h - 1) + ξ * p * (ξ * p - (n - 2)) ≤
        ξ ^ 2 * p ^ 2 := by
    nlinarith
  let C : ℝ := P / (2 * η)
  have hP : 0 ≤ P := hp.trans hpP
  have hηp : η * p ≤ P * h := by
    calc
      η * p ≤ η * P := mul_le_mul_of_nonneg_left hpP hη.le
      _ ≤ h * P := mul_le_mul_of_nonneg_right hηh hP
      _ = P * h := by ring
  have hCid : 2 * C * η = P := by
    dsimp [C]
    field_simp
  have hpC : p ≤ 2 * C * h := by
    have hmul : η * p ≤ η * (2 * C * h) := by
      calc
        η * p ≤ P * h := hηp
        _ = η * (2 * C * h) := by rw [← hCid]; ring
    exact le_of_mul_le_mul_left hmul hη
  have hscale : ξ ^ 2 * p ^ 2 ≤ C * p * (2 * ξ ^ 2 * h) := by
    have := mul_le_mul_of_nonneg_left hpC
      (mul_nonneg (sq_nonneg ξ) hp)
    nlinarith
  rw [bryantAcceleration]
  apply (div_le_iff₀ (by positivity : 0 < 2 * ξ ^ 2 * h)).2
  change
    (n - 2) * h * (h - 1) + ξ * p * (ξ * p - (n - 2)) ≤
      (P / (2 * η) * p) * (2 * ξ ^ 2 * h)
  exact hnum.trans (by simpa [C] using hscale)

/-- The upper slope barrier is forward invariant for every clipped Bryant
trajectory.  The proof maximizes `exp (-K t) p(t)`; at a positive maximum the
clipped acceleration is strictly smaller than `K p`, contradicting the
one-sided derivative condition at that maximum. -/
theorem clippedBryantPhase_slope_nonpos
    {n δ T η H P : ℝ}
    (hn : 3 ≤ n) (hδ : 0 < δ) (hδT : δ ≤ T)
    (hη : 0 < η) (hηH : η ≤ H) (hH1 : H ≤ 1) (hP : 0 ≤ P)
    {α : ℝ → BryantPhaseSpace}
    (hpδ : (α δ).2.2 < 0)
    (hα : ∀ t ∈ Icc δ T,
      HasDerivWithinAt α
        (clippedBryantVectorField n δ T η H P hδT hηH hP (α t))
        (Icc δ T) t) :
    ∀ t ∈ Icc δ T, (α t).2.2 ≤ 0 := by
  intro t ht
  by_contra hpt
  have hptpos : 0 < (α t).2.2 := lt_of_not_ge hpt
  have hδt : δ ≤ t := ht.1
  let pfun : ℝ → ℝ := fun s ↦ (α s).2.2
  let K : ℝ := P / (2 * η) + 1
  let weighted : ℝ → ℝ := fun s ↦ Real.exp (-K * s) * pfun s
  have hpcont : ContinuousOn pfun (Icc δ t) := by
    intro s hs
    have hsT : s ∈ Icc δ T := ⟨hs.1, hs.2.trans ht.2⟩
    exact (((hα s hsT).continuousWithinAt.snd).snd).mono
      (Icc_subset_Icc_right ht.2)
  have hwcont : ContinuousOn weighted (Icc δ t) := by
    exact (Real.continuous_exp.comp
      (continuous_const.mul continuous_id)).continuousOn.mul hpcont
  obtain ⟨s, hs, hmax⟩ := isCompact_Icc.exists_isMaxOn
    ⟨δ, left_mem_Icc.mpr hδt⟩ hwcont
  have hweighted_t : 0 < weighted t := by
    exact mul_pos (Real.exp_pos _) hptpos
  have hweighted_s : 0 < weighted s :=
    hweighted_t.trans_le (hmax (right_mem_Icc.mpr hδt))
  have hps : 0 < pfun s := by
    by_contra hps'
    have hwle : weighted s ≤ 0 :=
      mul_nonpos_of_nonneg_of_nonpos (Real.exp_nonneg _) (le_of_not_gt hps')
    linarith
  have hδs : δ < s := by
    rcases hs with ⟨hδs, _⟩
    exact lt_of_le_of_ne hδs (fun hsd ↦ by
      subst s
      exact (not_lt_of_ge (mul_nonpos_of_nonneg_of_nonpos
        (Real.exp_nonneg _) hpδ.le)) hweighted_s)
  have hsT : s ∈ Icc δ T := ⟨hs.1, hs.2.trans ht.2⟩
  have hlocal : IsLocalMaxOn weighted (Icc δ t) s := by
    filter_upwards [self_mem_nhdsWithin] with z hz
    exact hmax hz
  have hdir : δ - s ∈ posTangentConeAt (Icc δ t) s := by
    apply mem_posTangentConeAt_of_segment_subset
    simpa using (convex_Icc δ t).segment_subset hs
      (left_mem_Icc.mpr hδt)
  let y : BryantPhaseSpace := clipBryantPhase δ T η H P hδT hηH hP (α s)
  have hymem : y ∈ positiveBryantBox δ T η H P := by
    exact clipBryantPhase_mem δ T η H P hδT hηH hP (α s)
  have hyξ : 0 < y.1 := hδ.trans_le hymem.1.1
  have hyh : 0 < y.2.1 := hη.trans_le hymem.2.1.1
  have hyp : 0 ≤ y.2.2 := by
    exact clipReal_nonneg_of_nonneg hP hps.le
  have hyp_actual : y.2.2 ≤ pfun s := by
    exact clipReal_le_self_of_nonneg hP hps.le
  have hacc : bryantAcceleration n y.1 y.2.1 y.2.2 ≤
      P / (2 * η) * pfun s := by
    have hbase := bryantAcceleration_le_of_nonnegative_slope hn hyξ hη
      hymem.2.1.1 (hymem.2.1.2.trans hH1) hyp hymem.2.2.2
    exact hbase.trans (mul_le_mul_of_nonneg_left hyp_actual (by positivity))
  have hacc_strict : bryantAcceleration n y.1 y.2.1 y.2.2 < K * pfun s := by
    dsimp [K]
    nlinarith
  have hpderiv : HasDerivWithinAt pfun
      (bryantAcceleration n y.1 y.2.1 y.2.2) (Icc δ t) s := by
    have hd := (((hα s hsT).hasFDerivWithinAt.snd).snd).hasDerivWithinAt
    have hd' := hd.mono (Icc_subset_Icc_right ht.2)
    simpa [pfun, clippedBryantVectorField, bryantVectorField, y] using hd'
  have hexp : HasDerivAt (fun z : ℝ ↦ Real.exp (-K * z))
      (-K * Real.exp (-K * s)) s := by
    have hinner : HasDerivAt (fun z : ℝ ↦ -K * z) (-K) s := by
      simpa using (hasDerivAt_id s).const_mul (-K)
    simpa [Function.comp_def, mul_comm] using
      (Real.hasDerivAt_exp (-K * s)).comp s hinner
  have hwderiv : HasDerivWithinAt weighted
      (Real.exp (-K * s) *
        (bryantAcceleration n y.1 y.2.1 y.2.2 - K * pfun s))
      (Icc δ t) s := by
    have hd := hexp.hasDerivWithinAt.mul hpderiv
    change HasDerivWithinAt
      (fun z ↦ Real.exp (-K * z) * pfun z)
      (Real.exp (-K * s) *
        (bryantAcceleration n y.1 y.2.1 y.2.2 - K * pfun s))
      (Icc δ t) s
    apply hd.congr_deriv
    ring
  have hslope : 0 ≤
      Real.exp (-K * s) *
        (bryantAcceleration n y.1 y.2.1 y.2.2 - K * pfun s) := by
    have hnonpos := hlocal.hasFDerivWithinAt_nonpos
      hwderiv.hasFDerivWithinAt hdir
    have hprod :
        (δ - s) *
          (Real.exp (-K * s) *
            (bryantAcceleration n y.1 y.2.1 y.2.2 - K * pfun s)) ≤ 0 := by
      simpa [smul_eq_mul, mul_comm] using hnonpos
    have hprod' :
        (Real.exp (-K * s) *
          (bryantAcceleration n y.1 y.2.1 y.2.2 - K * pfun s)) *
            (δ - s) ≤ 0 := by
      simpa [mul_comm] using hprod
    exact nonneg_of_mul_nonpos_left hprod' (sub_neg.mpr hδs)
  have hnegative :
      Real.exp (-K * s) *
        (bryantAcceleration n y.1 y.2.1 y.2.2 - K * pfun s) < 0 := by
    exact mul_neg_of_pos_of_neg (Real.exp_pos _) (sub_neg.mpr hacc_strict)
  linarith

/-- Once the slope is nonpositive, the clipped height is antitone.  Notice
that this statement uses only the second component of the clipped system. -/
theorem clippedBryantPhase_height_antitone
    {n δ T η H P : ℝ}
    (hδT : δ ≤ T) (hηH : η ≤ H) (hP : 0 ≤ P)
    {α : ℝ → BryantPhaseSpace}
    (hα : ∀ t ∈ Icc δ T,
      HasDerivWithinAt α
        (clippedBryantVectorField n δ T η H P hδT hηH hP (α t))
        (Icc δ T) t)
    (hp : ∀ t ∈ Icc δ T, (α t).2.2 ≤ 0) :
    AntitoneOn (fun t ↦ (α t).2.1) (Icc δ T) := by
  let hfun : ℝ → ℝ := fun t ↦ (α t).2.1
  have hhcont : ContinuousOn hfun (Icc δ T) := by
    intro t ht
    exact (((hα t ht).continuousWithinAt.snd).fst)
  apply antitoneOn_of_hasDerivWithinAt_nonpos (convex_Icc δ T) hhcont
  · intro t ht
    have ht' : t ∈ Icc δ T := interior_subset ht
    have hd := (((hα t ht').hasFDerivWithinAt.snd).fst).hasDerivWithinAt
    have hd' := hd.mono interior_subset
    simpa [hfun, clippedBryantVectorField, bryantVectorField,
      clipBryantPhase] using hd'
  · intro t ht
    have ht' : t ∈ Icc δ T := interior_subset ht
    exact clipReal_nonpos_of_nonpos hP (hp t ht')

theorem clippedBryantPhase_height_lt_one
    {n δ T η H P : ℝ}
    (hδT : δ ≤ T) (hηH : η ≤ H) (hP : 0 ≤ P)
    {α : ℝ → BryantPhaseSpace}
    (hhδ : (α δ).2.1 < 1)
    (hα : ∀ t ∈ Icc δ T,
      HasDerivWithinAt α
        (clippedBryantVectorField n δ T η H P hδT hηH hP (α t))
        (Icc δ T) t)
    (hp : ∀ t ∈ Icc δ T, (α t).2.2 ≤ 0) :
    ∀ t ∈ Icc δ T, (α t).2.1 < 1 := by
  have hanti := clippedBryantPhase_height_antitone hδT hηH hP hα hp
  intro t ht
  exact (hanti (left_mem_Icc.mpr hδT) ht ht.1).trans_lt hhδ

/-! ## A first-contact lemma -/

/-- A continuous scalar function which starts positive and later becomes
nonpositive has a first zero, and is strictly positive before that zero. -/
theorem exists_first_zero_of_pos_of_nonpos
    {a b : ℝ} {f : ℝ → ℝ} (hab : a ≤ b)
    (hf : ContinuousOn f (Icc a b)) (hfa : 0 < f a) (hfb : f b ≤ 0) :
    ∃ c ∈ Icc a b, f c = 0 ∧ ∀ x ∈ Ico a c, 0 < f x := by
  have hzimage : 0 ∈ f '' Icc a b :=
    intermediate_value_Icc' hab hf ⟨hfb, hfa.le⟩
  obtain ⟨z, hz, hfz⟩ := hzimage
  let K : Set ℝ := Icc a b
  let g : K → ℝ := fun x ↦ f x
  let Z : Set K := {x | g x = 0}
  have hg : Continuous g := by
    exact hf.domRestrict
  have hZclosed : IsClosed Z := by
    change IsClosed (g ⁻¹' {0})
    exact IsClosed.preimage hg isClosed_singleton
  have hZcompact : IsCompact Z := hZclosed.isCompact
  have hZne : Z.Nonempty := by
    refine ⟨⟨z, hz⟩, ?_⟩
    exact hfz
  obtain ⟨c, hcZ, hcmin⟩ := hZcompact.exists_isMinOn hZne
    continuous_subtype_val.continuousOn
  refine ⟨c, c.property, hcZ, ?_⟩
  intro x hx
  by_contra hfx
  have hxIcc : x ∈ Icc a b := ⟨hx.1, hx.2.le.trans c.property.2⟩
  have hfsub : ContinuousOn f (Icc a x) :=
    hf.mono (Icc_subset_Icc_right hxIcc.2)
  have hzimage' : 0 ∈ f '' Icc a x :=
    intermediate_value_Icc' hx.1 hfsub ⟨le_of_not_gt hfx, hfa.le⟩
  obtain ⟨w, hw, hfw⟩ := hzimage'
  have hwZ : (⟨w, ⟨hw.1, hw.2.trans hxIcc.2⟩⟩ : K) ∈ Z := hfw
  have hc_le_w := hcmin hwZ
  change (c : ℝ) ≤ w at hc_le_w
  exact (not_lt_of_ge (hc_le_w.trans hw.2)) hx.2

/-! ## Strict algebraic margins on the unit level -/

/-- The lower slope bound on the physical unit level is in fact strict. -/
theorem bryantFirstIntegral_one_slopeLowerBound_strict
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h) (hh1 : h ≤ 1)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    -((n - 2) ^ 2 / (2 * (n - 1))) < p := by
  by_contra hp'
  have hp : p ≤ -((n - 2) ^ 2 / (2 * (n - 1))) := le_of_not_gt hp'
  have hm : 0 < n - 2 := by linarith
  have hn1 : 0 < n - 1 := by linarith
  let P : ℝ := (n - 2) ^ 2 / (2 * (n - 1))
  have hP : 0 < P := by
    dsimp [P]
    positivity
  have hratio : 0 ≤ (n - 2) * (1 - h) / ξ := by positivity
  have hlin : 2 * P ≤ -2 * p + (n - 2) * (1 - h) / ξ := by
    dsimp [P] at hp ⊢
    nlinarith
  have hnormalize : (n - 1) / (n - 2) ^ 2 * (2 * P) = 1 := by
    dsimp [P]
    field_simp
  have hfirst :
      1 ≤ (n - 1) / (n - 2) ^ 2 *
        (-2 * p + (n - 2) * (1 - h) / ξ) := by
    calc
      1 = (n - 1) / (n - 2) ^ 2 * (2 * P) := hnormalize.symm
      _ ≤ (n - 1) / (n - 2) ^ 2 *
          (-2 * p + (n - 2) * (1 - h) / ξ) :=
        mul_le_mul_of_nonneg_left hlin (by positivity)
  have hnum : 0 < (n - 2) * (1 - h) - ξ * p := by
    have hxP : 0 < ξ * P := mul_pos hξ hP
    have hxp : ξ * P ≤ -ξ * p := by
      have hpP : p ≤ -P := by simpa [P] using hp
      have := mul_le_mul_of_nonneg_left hpP hξ.le
      nlinarith
    have hbase : 0 ≤ (n - 2) * (1 - h) := by positivity
    nlinarith
  have hden : 0 < (n - 2) ^ 2 * ξ * h := by positivity
  have hsecond :
      0 < ((n - 2) * (1 - h) - ξ * p) ^ 2 /
        ((n - 2) ^ 2 * ξ * h) := by positivity
  rw [bryantFirstIntegral] at hI
  linarith

/-- On a strict finite horizon the first-integral lower bound for the height
also has a strict margin over the canonical clipped lower face. -/
theorem bryantFirstIntegral_one_finiteHorizonLowerBound_strict
    {n ξ T h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hξT : ξ < T)
    (hh : 0 < h) (hh1 : h ≤ 1) (hp : p ≤ 0)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    1 / (T + 2) < h := by
  have hlocal := bryantFirstIntegral_one_hLowerBound hn hξ hh hh1 hp hI
  have hrecip : 1 / (T + 2) < 1 / (ξ + 2) := by
    exact one_div_lt_one_div_of_lt (by linarith) (by linarith)
  exact hrecip.trans_le hlocal

/-! ## Conservation on a no-clipping prefix -/

/-- While a clipped trajectory stays in the retraction box and its clock is
synchronized, it is an exact Bryant trajectory and the rational first
integral is constant, including at both endpoints of the closed prefix. -/
theorem bryantFirstIntegral_eq_initial_of_clipped_stays_box
    {n δ T η H P τ : ℝ}
    (hn2 : n ≠ 2) (hδ : 0 < δ) (hδT : δ ≤ T)
    (hη : 0 < η) (hηH : η ≤ H) (hP : 0 ≤ P)
    (hδτ : δ ≤ τ) (hτT : τ ≤ T)
    {α : ℝ → BryantPhaseSpace}
    (hα : ∀ t ∈ Icc δ T,
      HasDerivWithinAt α
        (clippedBryantVectorField n δ T η H P hδT hηH hP (α t))
        (Icc δ T) t)
    (htime : ∀ t ∈ Icc δ τ, (α t).1 = t)
    (hstay : ∀ t ∈ Icc δ τ,
      α t ∈ positiveBryantBox δ T η H P) :
    bryantFirstIntegral n τ (α τ).2.1 (α τ).2.2 =
      bryantFirstIntegral n δ (α δ).2.1 (α δ).2.2 := by
  rcases hδτ.eq_or_lt with rfl | hδτ'
  · rfl
  let hfun : ℝ → ℝ := fun t ↦ (α t).2.1
  let pfun : ℝ → ℝ := fun t ↦ (α t).2.2
  let F : ℝ → ℝ := fun t ↦ bryantFirstIntegral n t (hfun t) (pfun t)
  have hFderiv : ∀ t ∈ interior (Icc δ τ), HasDerivAt F 0 t := by
    intro t ht
    rw [interior_Icc] at ht
    have htT : t < T := ht.2.trans_le hτT
    have htBig : t ∈ Icc δ T := ⟨ht.1.le, htT.le⟩
    have hbox := hstay t ⟨ht.1.le, ht.2.le⟩
    have hαexact := hα t htBig
    rw [clippedBryantVectorField_eq_of_mem hδT hηH hP hbox] at hαexact
    have hnhds : Icc δ T ∈ 𝓝 t := Icc_mem_nhds ht.1 htT
    have hαat : HasDerivAt α (bryantVectorField n (α t)) t :=
      hαexact.hasDerivAt hnhds
    have hhderiv : HasDerivAt hfun (pfun t) t := by
      have hd := ((hαat.hasFDerivAt.snd).fst).hasDerivAt
      simpa [hfun, pfun, bryantVectorField] using hd
    have hpderiv : HasDerivAt pfun
        (bryantAcceleration n t (hfun t) (pfun t)) t := by
      have hd := ((hαat.hasFDerivAt.snd).snd).hasDerivAt
      simpa [hfun, pfun, bryantVectorField, htime t ⟨ht.1.le, ht.2.le⟩] using hd
    have ht0 : t ≠ 0 := ne_of_gt (hδ.trans ht.1)
    have hh0 : hfun t ≠ 0 := by
      have := hbox.2.1.1
      exact ne_of_gt (hη.trans_le this)
    have hres : familyResidual n t (hfun t) (pfun t)
        (bryantAcceleration n t (hfun t) (pfun t)) = 0 :=
      familyResidual_bryantAcceleration ht0 hh0
    exact bryantFirstIntegral_hasDerivAt_zero hn2 ht0 hh0
      hhderiv hpderiv hres
  have hFcont : ContinuousOn F (Icc δ τ) := by
    intro t ht
    have ht0 : t ≠ 0 := ne_of_gt (hδ.trans_le ht.1)
    have hbox := hstay t ht
    have hh0 : hfun t ≠ 0 := by
      exact ne_of_gt (hη.trans_le hbox.2.1.1)
    have hαcont := (hα t ⟨ht.1, ht.2.trans hτT⟩).continuousWithinAt
    have hhcont : ContinuousWithinAt hfun (Icc δ τ) t := by
      exact ((hαcont.snd).fst).mono (Icc_subset_Icc_right hτT)
    have hpcont : ContinuousWithinAt pfun (Icc δ τ) t := by
      exact ((hαcont.snd).snd).mono (Icc_subset_Icc_right hτT)
    have honeSub : ContinuousWithinAt (fun x ↦ 1 - hfun x) (Icc δ τ) t :=
      continuousWithinAt_const.sub hhcont
    have hlin : ContinuousWithinAt
        (fun x ↦ -2 * pfun x + (n - 2) * (1 - hfun x) / x)
        (Icc δ τ) t :=
      (hpcont.const_mul (-2)).add
        ((honeSub.const_mul (n - 2)).div continuousWithinAt_id ht0)
    have hnum : ContinuousWithinAt
        (fun x ↦ (n - 2) * (1 - hfun x) - x * pfun x)
        (Icc δ τ) t :=
      (honeSub.const_mul (n - 2)).sub (continuousWithinAt_id.mul hpcont)
    have hden : ContinuousWithinAt
        (fun x ↦ (n - 2) ^ 2 * x * hfun x) (Icc δ τ) t :=
      ((continuousWithinAt_const.mul continuousWithinAt_id).mul hhcont)
    have hden0 : (n - 2) ^ 2 * t * hfun t ≠ 0 := by
      have hm : n - 2 ≠ 0 := sub_ne_zero.mpr hn2
      positivity
    exact (hlin.const_mul ((n - 1) / (n - 2) ^ 2)).add
      ((hnum.pow 2).div hden hden0)
  have hFdiff : DifferentiableOn ℝ F (interior (Icc δ τ)) := by
    intro t ht
    exact (hFderiv t ht).differentiableAt.differentiableWithinAt
  have hFzero : ∀ t ∈ interior (Icc δ τ), deriv F t = 0 := by
    intro t ht
    exact (hFderiv t ht).deriv
  have hmono : MonotoneOn F (Icc δ τ) :=
    monotoneOn_of_deriv_nonneg (convex_Icc δ τ) hFcont hFdiff
      (fun t ht ↦ by rw [hFzero t ht])
  have hanti : AntitoneOn F (Icc δ τ) :=
    antitoneOn_of_deriv_nonpos (convex_Icc δ τ) hFcont hFdiff
      (fun t ht ↦ by rw [hFzero t ht])
  have hle := hmono (left_mem_Icc.mpr hδτ'.le)
    (right_mem_Icc.mpr hδτ'.le) hδτ'.le
  have hge := hanti (left_mem_Icc.mpr hδτ'.le)
    (right_mem_Icc.mpr hδτ'.le) hδτ'.le
  exact le_antisymm hge hle

/-! ## Corrected physical-invariance theorem -/

/-- The corrected form of `BryantClippedPreservesUnitPhase`.  Strict physical
unit-level initial data are necessary (the flat counterexample above shows
that arbitrary `xδ` is impossible), and they are sufficient: every clipped
solution preserves `0 < h < 1`, `p ≤ 0`, and `I = 1` on the whole prescribed
finite horizon. -/
theorem bryantClippedPreservesUnitPhase_of_strict_physical_initial
    {n δ T : ℝ} (hn : 3 ≤ n) (hδ : 0 < δ) (hδT : δ < T)
    (xδ : BryantPhaseSpace)
    (hxδtime : xδ.1 = δ)
    (hxδhpos : 0 < xδ.2.1) (hxδh1 : xδ.2.1 < 1)
    (hxδp : xδ.2.2 < 0)
    (hxδI : bryantFirstIntegral n δ xδ.2.1 xδ.2.2 = 1) :
    BryantClippedPreservesUnitPhase n δ T hδT.le
      (by
        apply (div_le_iff₀ (by linarith : 0 < T + 2)).2
        linarith)
      (unitFirstIntegral_slopeBound_nonneg hn) xδ := by
  let η : ℝ := 1 / (T + 2)
  let P : ℝ := (n - 2) ^ 2 / (2 * (n - 1))
  have hT : 0 < T := hδ.trans hδT
  have hη : 0 < η := by dsimp [η]; positivity
  have hη1 : η ≤ 1 := by
    dsimp [η]
    apply (div_le_iff₀ (by linarith : 0 < T + 2)).2
    linarith
  have hP : 0 ≤ P := by
    dsimp [P]
    exact unitFirstIntegral_slopeBound_nonneg hn
  intro α hαδ hα
  have hpαδ : (α δ).2.2 < 0 := by rw [hαδ]; exact hxδp
  have hhαδ : (α δ).2.1 < 1 := by rw [hαδ]; exact hxδh1
  have hp : ∀ t ∈ Icc δ T, (α t).2.2 ≤ 0 := by
    exact clippedBryantPhase_slope_nonpos hn hδ hδT.le hη hη1 le_rfl hP
      hpαδ (by simpa [η, P] using hα)
  have hh1strict : ∀ t ∈ Icc δ T, (α t).2.1 < 1 := by
    exact clippedBryantPhase_height_lt_one hδT.le hη1 hP hhαδ
      (by simpa [η, P] using hα) hp
  have htime : ∀ t ∈ Icc δ T, (α t).1 = t := by
    exact clippedBryantPhase_time_eq hδT hη1 hP hxδtime hαδ
      (by simpa [η, P] using hα)
  let margin : ℝ → ℝ := fun t ↦
    min ((α t).2.1 - η) ((α t).2.2 + P)
  have hhδmargin : η < (α δ).2.1 := by
    rw [hαδ]
    dsimp [η]
    exact bryantFirstIntegral_one_finiteHorizonLowerBound_strict
      hn hδ hδT hxδhpos hxδh1.le hxδp.le hxδI
  have hpδmargin : -P < (α δ).2.2 := by
    rw [hαδ]
    dsimp [P]
    exact bryantFirstIntegral_one_slopeLowerBound_strict
      hn hδ hxδhpos hxδh1.le hxδI
  have hmarginδ : 0 < margin δ := by
    change 0 < min ((α δ).2.1 - η) ((α δ).2.2 + P)
    exact lt_min (sub_pos.mpr hhδmargin) (by linarith)
  have hmargin : ∀ t ∈ Icc δ T, 0 ≤ margin t := by
    intro t ht
    by_contra hmt'
    have hmt : margin t < 0 := lt_of_not_ge hmt'
    have hmargincont : ContinuousOn margin (Icc δ t) := by
      have hαcont : ContinuousOn α (Icc δ t) := by
        intro s hs
        have hsT : s ∈ Icc δ T := ⟨hs.1, hs.2.trans ht.2⟩
        exact (hα s hsT).continuousWithinAt.mono
          (Icc_subset_Icc_right ht.2)
      have hhcont : ContinuousOn (fun s ↦ (α s).2.1) (Icc δ t) :=
        (hαcont.snd).fst
      have hpcont : ContinuousOn (fun s ↦ (α s).2.2) (Icc δ t) :=
        (hαcont.snd).snd
      intro s hs
      exact ((hhcont s hs).sub continuousWithinAt_const).min
        ((hpcont s hs).add continuousWithinAt_const)
    obtain ⟨τ, hτ, hmarginτ, hbefore⟩ :=
      exists_first_zero_of_pos_of_nonpos ht.1 hmargincont hmarginδ hmt.le
    have hτt : τ < t := by
      apply lt_of_le_of_ne hτ.2
      intro hτeq
      subst t
      linarith
    have hlower : ∀ s ∈ Icc δ τ,
        η ≤ (α s).2.1 ∧ -P ≤ (α s).2.2 := by
      intro s hs
      by_cases hsτ : s = τ
      · subst s
        have hmnonneg : 0 ≤ margin τ := hmarginτ.ge
        change 0 ≤ min ((α τ).2.1 - η) ((α τ).2.2 + P) at hmnonneg
        have hb := le_min_iff.mp hmnonneg
        exact ⟨by linarith, by linarith⟩
      · have hslt : s < τ := lt_of_le_of_ne hs.2 hsτ
        have hmpos := hbefore s ⟨hs.1, hslt⟩
        change 0 < min ((α s).2.1 - η) ((α s).2.2 + P) at hmpos
        have hb := lt_min_iff.mp hmpos
        exact ⟨by linarith, by linarith⟩
    have hstayτ : ∀ s ∈ Icc δ τ,
        α s ∈ positiveBryantBox δ T η 1 P := by
      intro s hs
      have hsT : s ∈ Icc δ T := ⟨hs.1, hs.2.trans hτ.2 |>.trans ht.2⟩
      have hlo := hlower s hs
      exact ⟨by simpa [htime s hsT] using hsT,
        ⟨⟨hlo.1, (hh1strict s hsT).le⟩,
          ⟨hlo.2, (hp s hsT).trans hP⟩⟩⟩
    have hIτ : bryantFirstIntegral n τ (α τ).2.1 (α τ).2.2 = 1 := by
      have hconst := bryantFirstIntegral_eq_initial_of_clipped_stays_box
        (n := n) (δ := δ) (T := T) (η := η) (H := 1) (P := P)
        (τ := τ) (by linarith) hδ hδT.le hη hη1 hP hτ.1
        (hτ.2.trans ht.2) (by simpa [η, P] using hα)
        (fun s hs ↦ htime s ⟨hs.1, hs.2.trans (hτ.2.trans ht.2)⟩) hstayτ
      rw [hconst, hαδ]
      exact hxδI
    have hτBig : τ ∈ Icc δ T := ⟨hτ.1, hτ.2.trans ht.2⟩
    have hhτpos : 0 < (α τ).2.1 :=
      hη.trans_le (hlower τ ⟨hτ.1, le_rfl⟩).1
    have hhτ1 : (α τ).2.1 ≤ 1 := (hh1strict τ hτBig).le
    have hpτ : (α τ).2.2 ≤ 0 := hp τ hτBig
    have hhτmargin : η < (α τ).2.1 := by
      dsimp [η]
      exact bryantFirstIntegral_one_finiteHorizonLowerBound_strict hn
        (hδ.trans_le hτ.1) (hτt.trans_le ht.2) hhτpos hhτ1 hpτ hIτ
    have hpτmargin : -P < (α τ).2.2 := by
      dsimp [P]
      exact bryantFirstIntegral_one_slopeLowerBound_strict hn
        (hδ.trans_le hτ.1) hhτpos hhτ1 hIτ
    have hmpos : 0 < margin τ := by
      change 0 < min ((α τ).2.1 - η) ((α τ).2.2 + P)
      exact lt_min (sub_pos.mpr hhτmargin) (by linarith)
    linarith
  have hstay : ∀ t ∈ Icc δ T,
      α t ∈ positiveBryantBox δ T η 1 P := by
    intro t ht
    have hm := hmargin t ht
    change 0 ≤ min ((α t).2.1 - η) ((α t).2.2 + P) at hm
    have hlo := le_min_iff.mp hm
    exact ⟨by simpa [htime t ht] using ht,
      ⟨⟨by linarith, (hh1strict t ht).le⟩,
        ⟨by linarith, (hp t ht).trans hP⟩⟩⟩
  intro t ht
  have hlo := (hstay t ht).2.1.1
  have hhpos : 0 < (α t).2.1 := hη.trans_le hlo
  have hIt : bryantFirstIntegral n t (α t).2.1 (α t).2.2 = 1 := by
    have hconst := bryantFirstIntegral_eq_initial_of_clipped_stays_box
      (n := n) (δ := δ) (T := T) (η := η) (H := 1) (P := P)
      (τ := t) (by linarith) hδ hδT.le hη hη1 hP ht.1 ht.2
      (by simpa [η, P] using hα)
      (fun s hs ↦ htime s ⟨hs.1, hs.2.trans ht.2⟩)
      (fun s hs ↦ hstay s ⟨hs.1, hs.2.trans ht.2⟩)
    rw [hconst, hαδ]
    exact hxδI
  exact ⟨hhpos, (hh1strict t ht).le, hp t ht, hIt⟩

/-- Direct finite-horizon exact existence from strict physical unit-level
seed data.  This is the form consumed by a local analytic tip seed. -/
theorem bryantPhase_exists_on_unitFirstIntegralBox_of_strict_physical_initial
    {n δ T : ℝ} (hn : 3 ≤ n) (hδ : 0 < δ) (hδT : δ < T)
    (xδ : BryantPhaseSpace)
    (hxδtime : xδ.1 = δ)
    (hxδhpos : 0 < xδ.2.1) (hxδh1 : xδ.2.1 < 1)
    (hxδp : xδ.2.2 < 0)
    (hxδI : bryantFirstIntegral n δ xδ.2.1 xδ.2.2 = 1) :
    ∃ α : ℝ → BryantPhaseSpace,
      α δ = xδ ∧
      (∀ t ∈ Icc δ T,
        α t ∈ positiveBryantBox δ T (1 / (T + 2)) 1
          ((n - 2) ^ 2 / (2 * (n - 1)))) ∧
      ∀ t ∈ Icc δ T,
        HasDerivWithinAt α (bryantVectorField n (α t)) (Icc δ T) t := by
  apply bryantPhase_exists_on_unitFirstIntegralBox_of_physicalInvariant
    hn hδ hδT xδ hxδtime
  exact bryantClippedPreservesUnitPhase_of_strict_physical_initial
    hn hδ hδT xδ hxδtime hxδhpos hxδh1 hxδp hxδI

/-- The same finite-horizon solution, retaining the pointwise physical
invariant in the result for direct use by continuation and tail theorems. -/
theorem bryantPhase_exists_on_unitFirstIntegralBox_with_physical_phase
    {n δ T : ℝ} (hn : 3 ≤ n) (hδ : 0 < δ) (hδT : δ < T)
    (xδ : BryantPhaseSpace)
    (hxδtime : xδ.1 = δ)
    (hxδhpos : 0 < xδ.2.1) (hxδh1 : xδ.2.1 < 1)
    (hxδp : xδ.2.2 < 0)
    (hxδI : bryantFirstIntegral n δ xδ.2.1 xδ.2.2 = 1) :
    ∃ α : ℝ → BryantPhaseSpace,
      α δ = xδ ∧
      (∀ t ∈ Icc δ T,
        0 < (α t).2.1 ∧ (α t).2.1 ≤ 1 ∧ (α t).2.2 ≤ 0 ∧
          bryantFirstIntegral n t (α t).2.1 (α t).2.2 = 1) ∧
      (∀ t ∈ Icc δ T,
        α t ∈ positiveBryantBox δ T (1 / (T + 2)) 1
          ((n - 2) ^ 2 / (2 * (n - 1)))) ∧
      ∀ t ∈ Icc δ T,
        HasDerivWithinAt α (bryantVectorField n (α t)) (Icc δ T) t := by
  obtain ⟨α, hαδ, hbox, hexact⟩ :=
    bryantPhase_exists_on_unitFirstIntegralBox_of_strict_physical_initial
      hn hδ hδT xδ hxδtime hxδhpos hxδh1 hxδp hxδI
  have hη1 : 1 / (T + 2) ≤ 1 := by
    apply (div_le_iff₀ (by linarith : 0 < T + 2)).2
    linarith
  have hP : 0 ≤ (n - 2) ^ 2 / (2 * (n - 1)) :=
    unitFirstIntegral_slopeBound_nonneg hn
  have hclipped : ∀ t ∈ Icc δ T,
      HasDerivWithinAt α
        (clippedBryantVectorField n δ T (1 / (T + 2)) 1
          ((n - 2) ^ 2 / (2 * (n - 1))) hδT.le hη1 hP (α t))
        (Icc δ T) t := by
    intro t ht
    rw [clippedBryantVectorField_eq_of_mem hδT.le hη1 hP (hbox t ht)]
    exact hexact t ht
  have hphysical :=
    (bryantClippedPreservesUnitPhase_of_strict_physical_initial
      hn hδ hδT xδ hxδtime hxδhpos hxδh1 hxδp hxδI) α hαδ hclipped
  exact ⟨α, hαδ, hphysical, hbox, hexact⟩

end BryantVerification
