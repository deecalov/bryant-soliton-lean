import BryantVerification.ScalarTipGerm

/-! # Relative uniqueness of existing positive scalar solutions -/

namespace BryantVerification

open Set Filter
open scoped Topology

theorem ClassicalScalarTipGerm.local_unique {n a : ℝ} {h k : ℝ → ℝ}
    (hn : 3 ≤ n) (hh : ClassicalScalarTipGerm n h a)
    (hk : ClassicalScalarTipGerm n k a) :
    ∃ r > 0, EqOn h k (Icc (0 : ℝ) r) := by
  obtain ⟨R, hR, u, u₁, u₂, hu0, hu, hu₂, hhu⟩ := hh
  obtain ⟨S, hS, v, v₁, v₂, hv0, hv, hv₂, hkv⟩ := hk
  obtain ⟨r, hr, hrRS, huv⟩ := regularTipSolution_eventuallyEq_of_classical
    hn (lt_min hR hS) (hu0.trans hv0.symm)
    (fun x hx => hu x ⟨hx.1, hx.2.trans (min_le_left _ _)⟩)
    (fun x hx => hv x ⟨hx.1, hx.2.trans (min_le_right _ _)⟩) hu₂ hv₂
  refine ⟨r, hr, fun x hx => ?_⟩
  rw [hhu ⟨hx.1, hx.2.trans (hrRS.trans (min_le_left _ _))⟩,
    hkv ⟨hx.1, hx.2.trans (hrRS.trans (min_le_right _ _))⟩]
  exact congrArg (tipH x) (huv hx)

theorem positiveScalarCurves_box {δ R : ℝ} (hδR : δ ≤ R)
    {h p k q : ℝ → ℝ}
    (hh : ContinuousOn h (Icc δ R)) (hk : ContinuousOn k (Icc δ R))
    (hp : ContinuousOn p (Icc δ R)) (hq : ContinuousOn q (Icc δ R))
    (hhpos : ∀ x ∈ Icc δ R, 0 < h x) (hkpos : ∀ x ∈ Icc δ R, 0 < k x) :
    ∃ η H P, 0 < η ∧
      (∀ x ∈ Icc δ R, (x, h x, p x) ∈ positiveBryantBox δ R η H P) ∧
      (∀ x ∈ Icc δ R, (x, k x, q x) ∈ positiveBryantBox δ R η H P) := by
  have hne : (Icc δ R).Nonempty := nonempty_Icc.mpr hδR
  obtain ⟨t, ht, hmin⟩ := isCompact_Icc.exists_isMinOn hne hh
  obtain ⟨s, hs, hkmin⟩ := isCompact_Icc.exists_isMinOn hne hk
  obtain ⟨t', -, hmax⟩ := isCompact_Icc.exists_isMaxOn hne hh
  obtain ⟨s', -, hkmax⟩ := isCompact_Icc.exists_isMaxOn hne hk
  obtain ⟨m, -, hpmax⟩ := isCompact_Icc.exists_isMaxOn hne (continuous_abs.comp_continuousOn hp)
  obtain ⟨l, -, hqmax⟩ := isCompact_Icc.exists_isMaxOn hne (continuous_abs.comp_continuousOn hq)
  refine ⟨min (h t) (k s), max (h t') (k s'), max |p m| |q l|,
    lt_min (hhpos t ht) (hkpos s hs), ?_, ?_⟩
  · intro x hx
    have hb : |p x| ≤ max |p m| |q l| :=
      ((isMaxOn_iff.mp hpmax) x hx).trans (le_max_left _ _)
    exact ⟨hx, ⟨(min_le_left _ _).trans ((isMinOn_iff.mp hmin) x hx),
      ((isMaxOn_iff.mp hmax) x hx).trans (le_max_left _ _)⟩,
      (abs_le.mp hb).1, (abs_le.mp hb).2⟩
  · intro x hx
    have hb : |q x| ≤ max |p m| |q l| :=
      ((isMaxOn_iff.mp hqmax) x hx).trans (le_max_right _ _)
    exact ⟨hx, ⟨(min_le_right _ _).trans ((isMinOn_iff.mp hkmin) x hx),
      ((isMaxOn_iff.mp hkmax) x hx).trans (le_max_right _ _)⟩,
      (abs_le.mp hb).1, (abs_le.mp hb).2⟩

/-- Two given positive classical solutions with the same regular tip agree
on the whole ray, in any dimension `n ≥ 3`. Existence of a model is unused. -/
theorem positiveScalarSolutions_unique {n a : ℝ} (hn : 3 ≤ n)
    {h p p₂ k q q₂ : ℝ → ℝ}
    (hh : ∀ x, 0 < x → HasDerivAt h (p x) x)
    (hp : ∀ x, 0 < x → HasDerivAt p (p₂ x) x)
    (hk : ∀ x, 0 < x → HasDerivAt k (q x) x)
    (hq : ∀ x, 0 < x → HasDerivAt q (q₂ x) x)
    (hhres : ∀ x, 0 < x → familyResidual n x (h x) (p x) (p₂ x) = 0)
    (hkres : ∀ x, 0 < x → familyResidual n x (k x) (q x) (q₂ x) = 0)
    (hhpos : ∀ x, 0 < x → 0 < h x) (hkpos : ∀ x, 0 < x → 0 < k x)
    (hhtip : ClassicalScalarTipGerm n h a) (hktip : ClassicalScalarTipGerm n k a) :
    EqOn h k (Ici 0) ∧ EqOn p q (Ioi 0) := by
  obtain ⟨r, hr, hlocal⟩ := hhtip.local_unique hn hktip
  let δ := r / 2
  have hδ : 0 < δ := half_pos hr
  have hδr : δ < r := half_lt_self hr
  have hevent : h =ᶠ[𝓝 δ] k := by
    filter_upwards [Ioo_mem_nhds hδ hδr] with x hx
    exact hlocal ⟨hx.1.le, hx.2.le⟩
  have hpδ : p δ = q δ := ((hh δ hδ).congr_of_eventuallyEq hevent.symm).unique (hk δ hδ)
  have hphaseδ : (δ, h δ, p δ) = (δ, k δ, q δ) := by
    rw [hlocal ⟨hδ.le, hδr.le⟩, hpδ]
  have hphase := bryantPhase_global_unique_of_positiveBoxCover (n := n) hδ
    (fun x hx => scalarBryantSolution_hasDerivAt_phase
      (hδ.trans_le hx).ne' (hhpos x (hδ.trans_le hx)).ne'
      (hh x (hδ.trans_le hx)) (hp x (hδ.trans_le hx)) (hhres x (hδ.trans_le hx)))
    (fun x hx => scalarBryantSolution_hasDerivAt_phase
      (hδ.trans_le hx).ne' (hkpos x (hδ.trans_le hx)).ne'
      (hk x (hδ.trans_le hx)) (hq x (hδ.trans_le hx)) (hkres x (hδ.trans_le hx)))
    (fun R hR => positiveScalarCurves_box hR
      (fun x hx => (hh x (hδ.trans_le hx.1)).continuousAt.continuousWithinAt)
      (fun x hx => (hk x (hδ.trans_le hx.1)).continuousAt.continuousWithinAt)
      (fun x hx => (hp x (hδ.trans_le hx.1)).continuousAt.continuousWithinAt)
      (fun x hx => (hq x (hδ.trans_le hx.1)).continuousAt.continuousWithinAt)
      (fun x hx => hhpos x (hδ.trans_le hx.1))
      (fun x hx => hkpos x (hδ.trans_le hx.1))) hphaseδ
  have hglobal : EqOn h k (Ici 0) := by
    intro x hx
    by_cases hxδ : x < δ
    · exact hlocal ⟨hx, hxδ.le.trans hδr.le⟩
    · exact congrArg (fun z : BryantPhaseSpace => z.2.1) (hphase x (le_of_not_gt hxδ))
  refine ⟨hglobal, fun x hx => ?_⟩
  have heq : h =ᶠ[𝓝 x] k := hglobal.eventuallyEq_of_mem (Ici_mem_nhds hx)
  exact ((hh x hx).congr_of_eventuallyEq heq.symm).unique (hk x hx)

end BryantVerification
