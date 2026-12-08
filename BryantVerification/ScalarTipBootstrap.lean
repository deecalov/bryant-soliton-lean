import BryantVerification.DyadicCellWitness

/-!
# Scalar shadowing across the singular tip cell

The four starting cells of the invariant tube have `xiLower = 0`, where the
scalar field `unitFirstIntegralSlope` is singular: its defining expression
divides by `ξ`, so neither the slope identity for the exact solution nor the
atlas defect bound is available at the left endpoint.  `scalarTubeCellStep`
therefore requires `0 < xiLower` and cannot cover these cells.

This module closes the gap.  The key observations are:

* the exact solution and the tip-chart atlas agree *exactly* at `ξ = 0`
  (both heights equal `1` by the tip normalization), so the entry energy is
  zero rather than merely small;
* every analytic hypothesis (derivative, field identity, defect bound,
  contraction) is available on the *open* interval, and the negative-Grönwall
  relaxation started from zero energy is continuous in the starting point.

`sq_error_le_of_tip_bootstrap` runs the bootstrapped first-crossing argument
of `sq_error_le_of_bootstrap` with hypotheses only on `Ioo a b`: on any
prefix the classical estimate applies on `[s, c] ⊂ (a, b]`, and letting
`s → a⁺` transports the bound to the closed cell through the closed form of
the Grönwall relaxation.  `scalarTipCellStep` then specializes it to a valid
starting recurrence cell with `radiusAtEntry = 0`.
-/

namespace BryantVerification

open Set Filter Topology

/-! ## Closed-form limit of the Grönwall relaxation in its starting data -/

/-- On a prefix `[s, c]` with hypotheses only inside `(a, b)`, the classical
strong-contraction estimate bounds the terminal energy by the relaxation
started at `s`. -/
theorem tip_prefix_estimate
    {exact approx exactVelocity approxVelocity : ℝ → ℝ}
    {field : ℝ → ℝ → ℝ} {a b lam defect : ℝ}
    (hlam : 0 < lam) (hdefect : 0 ≤ defect)
    (hexactCont : ContinuousOn exact (Icc a b))
    (happroxCont : ContinuousOn approx (Icc a b))
    (hexact : ∀ t ∈ Ioo a b,
      HasDerivWithinAt exact (exactVelocity t) (Ici t) t)
    (happrox : ∀ t ∈ Ioo a b,
      HasDerivWithinAt approx (approxVelocity t) (Ici t) t)
    (hexactField : ∀ t ∈ Ioo a b, exactVelocity t = field t (exact t))
    (happroxDefect : ∀ t ∈ Ioo a b,
      |approxVelocity t - field t (approx t)| ≤ defect)
    {s c : ℝ}
    (hcontractPrefix : ∀ t ∈ Ico s c,
      (exact t - approx t) *
          (field t (exact t) - field t (approx t)) ≤
        -lam * (exact t - approx t) ^ 2)
    (has : a < s) (hsc : s ≤ c) (hcb : c ≤ b) :
    (exact c - approx c) ^ 2 ≤
      gronwallBound ((exact s - approx s) ^ 2) (-lam)
        (defect ^ 2 / lam) (c - s) := by
  have hsub : Icc s c ⊆ Icc a b :=
    Icc_subset_Icc (le_of_lt has) hcb
  have hsubIco : Ico s c ⊆ Ioo a b := fun t ht =>
    ⟨lt_of_lt_of_le has ht.1, lt_of_lt_of_le ht.2 hcb⟩
  exact sq_error_le_gronwall_of_strong_contraction hlam hdefect
    (hexactCont.mono hsub) (happroxCont.mono hsub)
    (fun t ht => hexact t (hsubIco ht))
    (fun t ht => happrox t (hsubIco ht))
    (fun t ht => hexactField t (hsubIco ht))
    (fun t ht => happroxDefect t (hsubIco ht))
    hcontractPrefix
    le_rfl c (right_mem_Icc.mpr hsc)

/-- Letting the prefix start tend to the singular left endpoint transports the
prefix estimate to a relaxation started from zero energy, using that the two
heights agree at `a`. -/
theorem tip_limit_estimate
    {exact approx : ℝ → ℝ} {a b lam defect : ℝ}
    (hlam : 0 < lam)
    (hexactCont : ContinuousOn exact (Icc a b))
    (happroxCont : ContinuousOn approx (Icc a b))
    (hzero : exact a = approx a)
    {c : ℝ} (hac : a < c) (hcb : c ≤ b)
    (hprefix : ∀ s ∈ Ioo a c,
      (exact c - approx c) ^ 2 ≤
        gronwallBound ((exact s - approx s) ^ 2) (-lam)
          (defect ^ 2 / lam) (c - s)) :
    (exact c - approx c) ^ 2 ≤
      gronwallBound 0 (-lam) (defect ^ 2 / lam) (c - a) := by
  set D : ℝ := defect ^ 2 / lam ^ 2 with hD
  set energy : ℝ → ℝ := fun t => (exact t - approx t) ^ 2 with henergyDef
  -- The approach filter along the open prefix starts is nontrivial.
  have hneBot : (𝓝[Ioo a c] a).NeBot := by
    refine mem_closure_iff_nhdsWithin_neBot.mp ?_
    rw [closure_Ioo (ne_of_lt hac)]
    exact ⟨le_rfl, le_of_lt hac⟩
  -- The energy tends to zero at the left endpoint.
  have hIooSub : Ioo a c ⊆ Icc a b := fun t ht =>
    ⟨le_of_lt ht.1, le_of_lt (lt_of_lt_of_le ht.2 hcb)⟩
  have haMem : a ∈ Icc a b := ⟨le_rfl, le_of_lt (lt_of_lt_of_le hac hcb)⟩
  have henergyCont : ContinuousOn energy (Icc a b) :=
    (hexactCont.sub happroxCont).pow 2
  have henergyZero : energy a = 0 := by
    simp [henergyDef, hzero]
  have hEtend : Tendsto energy (𝓝[Ioo a c] a) (𝓝 0) := by
    have := (henergyCont a haMem).mono hIooSub
    rw [ContinuousWithinAt, henergyZero] at this
    exact this
  -- The exponential factor tends to its value at `a`.
  have hexpTend : Tendsto (fun s : ℝ => Real.exp (-(lam * (c - s))))
      (𝓝[Ioo a c] a) (𝓝 (Real.exp (-(lam * (c - a))))) := by
    have hcont : Continuous fun s : ℝ => Real.exp (-(lam * (c - s))) := by
      fun_prop
    exact (hcont.tendsto a).mono_left nhdsWithin_le_nhds
  -- The composed relaxation value tends to the zero-energy relaxation.
  have hgTend : Tendsto
      (fun s : ℝ => D + (energy s - D) * Real.exp (-(lam * (c - s))))
      (𝓝[Ioo a c] a)
      (𝓝 (D + (0 - D) * Real.exp (-(lam * (c - a))))) :=
    tendsto_const_nhds.add ((hEtend.sub tendsto_const_nhds).mul hexpTend)
  -- The prefix estimates hold along the filter.
  have hev : ∀ᶠ s in 𝓝[Ioo a c] a,
      energy c ≤ D + (energy s - D) * Real.exp (-(lam * (c - s))) := by
    filter_upwards [self_mem_nhdsWithin] with s hs
    have := hprefix s hs
    rwa [gronwallBound_neg_eq hlam] at this
  have hlimit := ge_of_tendsto hgTend hev
  rw [gronwallBound_neg_eq hlam]
  exact hlimit

/-- **Bootstrapped estimate across the singular left endpoint.**

All analytic hypotheses are required only on the open interval `(a, b)`; at
the left endpoint the exact and approximate heights agree exactly.  The
first-crossing argument of `sq_error_le_of_bootstrap` is rerun with the
prefix start strictly inside the interval and then passed to the limit. -/
theorem sq_error_le_of_tip_bootstrap
    {exact approx exactVelocity approxVelocity : ℝ → ℝ}
    {field : ℝ → ℝ → ℝ}
    {a b lam defect bootstrap : ℝ}
    (hlam : 0 < lam) (hdefect : 0 ≤ defect) (hboot : 0 < bootstrap)
    (hexactCont : ContinuousOn exact (Icc a b))
    (happroxCont : ContinuousOn approx (Icc a b))
    (hzero : exact a = approx a)
    (hexact : ∀ t ∈ Ioo a b,
      HasDerivWithinAt exact (exactVelocity t) (Ici t) t)
    (happrox : ∀ t ∈ Ioo a b,
      HasDerivWithinAt approx (approxVelocity t) (Ici t) t)
    (hexactField : ∀ t ∈ Ioo a b, exactVelocity t = field t (exact t))
    (happroxDefect : ∀ t ∈ Ioo a b,
      |approxVelocity t - field t (approx t)| ≤ defect)
    (hcontract : ∀ t ∈ Ioo a b,
      (exact t - approx t) ^ 2 ≤ bootstrap ^ 2 →
      (exact t - approx t) *
          (field t (exact t) - field t (approx t)) ≤
        -lam * (exact t - approx t) ^ 2)
    (hstrict : ∀ tau ∈ Ico 0 (b - a),
      gronwallBound 0 (-lam) (defect ^ 2 / lam) tau < bootstrap ^ 2) :
    ∀ t ∈ Icc a b,
      (exact t - approx t) ^ 2 ≤
        gronwallBound 0 (-lam) (defect ^ 2 / lam) (t - a) := by
  set energy : ℝ → ℝ := fun t => (exact t - approx t) ^ 2 with henergyDef
  have henergyCont : ContinuousOn energy (Icc a b) :=
    (hexactCont.sub happroxCont).pow 2
  have henergyZero : energy a = 0 := by simp [henergyDef, hzero]
  -- Conditional closed-cell estimate: as long as a prefix stays inside the
  -- bootstrap box, the limit of the classical estimates bounds its endpoint.
  have hclosed : ∀ c, a < c → c ≤ b →
      (∀ t ∈ Ico a c, energy t ≤ bootstrap ^ 2) →
      energy c ≤ gronwallBound 0 (-lam) (defect ^ 2 / lam) (c - a) := by
    intro c hac hcb hbox
    refine tip_limit_estimate hlam hexactCont happroxCont hzero hac hcb ?_
    intro s hs
    refine tip_prefix_estimate hlam hdefect hexactCont happroxCont
      hexact happrox hexactField happroxDefect ?_ hs.1 (le_of_lt hs.2) hcb
    intro t ht
    have htIoo : t ∈ Ioo a b :=
      ⟨lt_of_lt_of_le hs.1 ht.1, lt_of_lt_of_le ht.2 hcb⟩
    exact hcontract t htIoo
      (hbox t ⟨le_of_lt htIoo.1, ht.2⟩)
  -- First crossing: the energy never reaches the bootstrap threshold on
  -- the half-open cell.
  have key : ∀ t ∈ Ico a b, energy t ≤ bootstrap ^ 2 := by
    intro t₀ ht₀
    by_contra hbad
    have ht₀bad : bootstrap ^ 2 < energy t₀ := not_le.mp hbad
    have hat₀ : a ≤ t₀ := ht₀.1
    have hfCont : ContinuousOn
        (fun t => bootstrap ^ 2 - energy t) (Icc a t₀) := by
      apply continuousOn_const.sub
      exact henergyCont.mono (Icc_subset_Icc_right (le_of_lt ht₀.2))
    have hstart : 0 < bootstrap ^ 2 - energy a := by
      rw [henergyZero]
      simpa using pow_pos hboot 2
    obtain ⟨c, hcIcc, hcZero, hcBefore⟩ :=
      exists_first_zero_of_pos_of_nonpos
        (f := fun t => bootstrap ^ 2 - energy t)
        hat₀ hfCont hstart
        (by simpa using le_of_lt (sub_neg.mpr ht₀bad))
    have hcz : energy c = bootstrap ^ 2 := by
      have : bootstrap ^ 2 - energy c = 0 := hcZero
      linarith
    have hac : a < c := by
      rcases lt_or_eq_of_le hcIcc.1 with h | h
      · exact h
      · exfalso
        rw [← h, henergyZero] at hcz
        nlinarith [pow_pos hboot 2]
    have hcb : c ≤ b := hcIcc.2.trans (le_of_lt ht₀.2)
    have hbox : ∀ t ∈ Ico a c, energy t ≤ bootstrap ^ 2 := by
      intro t ht
      have := hcBefore t ht
      linarith
    have hgc := hclosed c hac hcb hbox
    have hcIco : c - a ∈ Ico 0 (b - a) := by
      refine ⟨by linarith, ?_⟩
      have : c < b := lt_of_le_of_lt hcIcc.2 ht₀.2
      linarith
    have := hstrict (c - a) hcIco
    rw [hcz] at hgc
    linarith
  -- Close the estimate on the whole cell.
  intro t ht
  rcases eq_or_lt_of_le ht.1 with h | h
  · rw [← h, hzero, sub_self, sub_self, gronwallBound_x0]
    norm_num
  · exact hclosed t h ht.2 (fun s hs => key s ⟨hs.1, lt_of_lt_of_le hs.2 ht.2⟩)

/-! ## Atlas data required on the singular starting cell -/

/-- The semantic obligations of the frozen atlas on a starting tube cell.
Compared with `ScalarAtlasCellData`, the derivative and defect facts are
required only on the open interval (the scalar slope is singular at
`ξ = 0`), and the exact tip normalization `atlasH xiLower = 1` replaces the
entry-radius bookkeeping. -/
structure TipScalarAtlasCellData (n : ℝ) (cell : InvariantTubeRecurrenceCellQ)
    where
  /-- The atlas height along this cell. -/
  atlasH : ℝ → ℝ
  /-- The atlas slope along this cell. -/
  atlasP : ℝ → ℝ
  contAtlasH : ContinuousOn atlasH (Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ))
  derivAtlasH : ∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
    HasDerivWithinAt atlasH (atlasP t) (Ici t) t
  atlasH_lower : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
    (cell.atlasHLower : ℝ) ≤ atlasH t
  atlasH_upper : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
    atlasH t ≤ (cell.atlasHUpper : ℝ)
  atlasP_upper : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
    atlasP t ≤ (cell.atlasPUpper : ℝ)
  defect_le : ∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
    |atlasP t - unitFirstIntegralSlope n t (atlasH t)| ≤ (cell.defect : ℝ)
  atlasH_start : atlasH (cell.xiLower : ℝ) = 1

/-! ## The unconditional starting-cell shadowing step -/

/-- **The certified starting cell shadows the exact trajectory from the tip.**

Given a valid starting recurrence cell (`xiLower = 0`, zero entry radius),
the contraction inequality on its bootstrap-expanded box away from the
singular endpoint, the tip atlas data above, and any exact physical solution
on the unit first-integral level that starts at the exact tip height `1`,
the exact height stays within `cellRadius` of the atlas height on the whole
cell and exits within `radiusAfter`. -/
theorem scalarTipCellStep
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ}
    (hvalid : cell.Valid n)
    (hentryStrict : cell.radiusAtEntry < cell.bootstrapRadius)
    (hentryZero : cell.radiusAtEntry = 0)
    (hxiZero : cell.xiLower = 0)
    (hcontraction : ∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      ∀ h₁ ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ),
        ∀ h₂ ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ),
          (h₁ - h₂) *
              (unitFirstIntegralSlope (n : ℝ) t h₁ -
                unitFirstIntegralSlope (n : ℝ) t h₂) ≤
            -(cell.contraction : ℝ) * (h₁ - h₂) ^ 2)
    (data : TipScalarAtlasCellData (n : ℝ) cell)
    {h p : ℝ → ℝ}
    (hcont : ContinuousOn h (Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ)))
    (hderiv : ∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      HasDerivWithinAt h (p t) (Ici t) t)
    (hphysical : ∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      0 < h t ∧ p t ≤ 0 ∧
        bryantFirstIntegral (n : ℝ) t (h t) (p t) = 1)
    (hstart : h (cell.xiLower : ℝ) = 1) :
    (∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
        |h t - data.atlasH t| ≤ (cell.cellRadius : ℝ)) ∧
      |h (cell.xiUpper : ℝ) - data.atlasH (cell.xiUpper : ℝ)| ≤
        (cell.radiusAfter : ℝ) := by
  -- Rational facts carried by the certificate.
  have hterm := hvalid.gronwallBound_le_radiusAfter_sq
  unfold InvariantTubeRecurrenceCellQ.Valid at hvalid
  obtain ⟨hn3Q, -, hxiOrderQ, -, -, -, -, -, -, hdefectQ, -, -, hentry0Q, -, -,
    hbootQ, hexpLQ, hexpUQ, -, hlamQ, hinitEQ, -, -, -, -, -, hafter0Q, -,
    hcellEqQ, hcellLeQ, -, -, -⟩ := hvalid
  have hentryLeCellQ : cell.radiusAtEntry ≤ cell.cellRadius := by
    rw [hcellEqQ]; exact le_max_left _ _
  have hafterLeCellQ : cell.radiusAfter ≤ cell.cellRadius := by
    rw [hcellEqQ]; exact le_max_right _ _
  have hcell0Q : (0 : ℚ) ≤ cell.cellRadius := hentry0Q.trans hentryLeCellQ
  have hn3 : (3 : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn3Q
  have hdefect : (0 : ℝ) ≤ (cell.defect : ℝ) := by exact_mod_cast hdefectQ
  have hlam : (0 : ℝ) < (cell.contraction : ℝ) := by exact_mod_cast hlamQ
  have hcell0 : (0 : ℝ) ≤ (cell.cellRadius : ℝ) := by exact_mod_cast hcell0Q
  have hafter0 : (0 : ℝ) ≤ (cell.radiusAfter : ℝ) := by exact_mod_cast hafter0Q
  have hbootPosQ : (0 : ℚ) < cell.bootstrapRadius := by
    calc (0 : ℚ) ≤ cell.radiusAtEntry := hentry0Q
      _ < cell.bootstrapRadius := hentryStrict
  have hboot : (0 : ℝ) < (cell.bootstrapRadius : ℝ) := by
    exact_mod_cast hbootPosQ
  have hxiOrder : (cell.xiLower : ℝ) < (cell.xiUpper : ℝ) := by
    exact_mod_cast hxiOrderQ
  have hdtEq : ((cell.dt : ℚ) : ℝ) =
      (cell.xiUpper : ℝ) - (cell.xiLower : ℝ) := by
    rw [InvariantTubeRecurrenceCellQ.dt]; push_cast; ring
  have hexpL : (cell.expandedHLower : ℝ) =
      (cell.atlasHLower : ℝ) - (cell.bootstrapRadius : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hexpLQ
  have hexpU : (cell.expandedHUpper : ℝ) =
      (cell.atlasHUpper : ℝ) + (cell.bootstrapRadius : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hexpUQ
  -- The recurrence certificate relaxation starts from zero energy.
  have hinitZero : (cell.initialEnergy : ℝ) = 0 := by
    have hQ : cell.initialEnergy = 0 := by
      rw [hinitEQ, hentryZero]; norm_num
    exact_mod_cast hQ
  have htermZero :
      gronwallBound 0 (-(cell.contraction : ℝ))
          ((cell.defect : ℝ) ^ 2 / (cell.contraction : ℝ))
          ((cell.dt : ℚ) : ℝ) ≤ (cell.radiusAfter : ℝ) ^ 2 := by
    rw [← hinitZero]
    exact hterm
  have hafterLeBoot :
      (cell.radiusAfter : ℝ) ^ 2 ≤ (cell.bootstrapRadius : ℝ) ^ 2 := by
    have hQ : cell.radiusAfter ^ 2 ≤ cell.bootstrapRadius ^ 2 := by
      nlinarith [hafter0Q, hafterLeCellQ, hcellLeQ]
    exact_mod_cast hQ
  have hafterLeCell :
      (cell.radiusAfter : ℝ) ^ 2 ≤ (cell.cellRadius : ℝ) ^ 2 := by
    have hQ : cell.radiusAfter ^ 2 ≤ cell.cellRadius ^ 2 := by
      nlinarith [hafter0Q, hafterLeCellQ]
    exact_mod_cast hQ
  -- Membership of heights in the expanded box.
  have hexpandMem : ∀ y t : ℝ,
      t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ) →
      |y - data.atlasH t| ≤ (cell.bootstrapRadius : ℝ) →
      y ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ) := by
    intro y t ht hy
    obtain ⟨hy₁, hy₂⟩ := abs_le.mp hy
    have hlo := data.atlasH_lower t ht
    have hhi := data.atlasH_upper t ht
    exact ⟨by rw [hexpL]; linarith, by rw [hexpU]; linarith⟩
  have hatlasMem : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      data.atlasH t ∈
        Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ) := by
    intro t ht
    exact hexpandMem (data.atlasH t) t ht (by simpa using le_of_lt hboot)
  -- The strict interior bound of the zero-energy relaxation.
  have hstrict : ∀ tau ∈ Ico (0 : ℝ)
      ((cell.xiUpper : ℝ) - (cell.xiLower : ℝ)),
      gronwallBound 0 (-(cell.contraction : ℝ))
          ((cell.defect : ℝ) ^ 2 / (cell.contraction : ℝ)) tau <
        (cell.bootstrapRadius : ℝ) ^ 2 := by
    intro tau htau
    refine gronwallBound_neg_lt_of_lt_dt
      (dt := ((cell.dt : ℚ) : ℝ)) hlam htau.1 ?_ (by positivity) ?_
    · rw [hdtEq]; exact htau.2
    · exact htermZero.trans hafterLeBoot
  -- Apply the singular-endpoint bootstrap.
  have hmain := sq_error_le_of_tip_bootstrap
    (exact := h) (approx := data.atlasH) (exactVelocity := p)
    (approxVelocity := data.atlasP)
    (field := fun t y => unitFirstIntegralSlope (n : ℝ) t y)
    (a := (cell.xiLower : ℝ)) (b := (cell.xiUpper : ℝ))
    (lam := (cell.contraction : ℝ)) (defect := (cell.defect : ℝ))
    (bootstrap := (cell.bootstrapRadius : ℝ))
    hlam hdefect hboot hcont data.contAtlasH
    (by rw [hstart, data.atlasH_start])
    hderiv data.derivAtlasH
    (by
      intro t ht
      obtain ⟨hh, hp, hI⟩ := hphysical t ht
      have hxiPos : (0 : ℝ) < t := by
        have hlow : ((cell.xiLower : ℚ) : ℝ) = 0 := by
          rw [hxiZero]; norm_num
        calc (0 : ℝ) = (cell.xiLower : ℝ) := hlow.symm
          _ < t := ht.1
      exact (unitFirstIntegralSlope_eq hn3 hxiPos hh hp hI).symm)
    data.defect_le
    (by
      intro t ht hclose
      have hcloseAbs : |h t - data.atlasH t| ≤ (cell.bootstrapRadius : ℝ) :=
        abs_le_of_sq_le_sq_of_nonneg hclose (le_of_lt hboot)
      have htIcc : t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ) :=
        ⟨le_of_lt ht.1, le_of_lt ht.2⟩
      exact hcontraction t ht (h t)
        (hexpandMem (h t) t htIcc hcloseAbs) (data.atlasH t)
        (hatlasMem t htIcc))
    hstrict
  refine ⟨?_, ?_⟩
  · -- Uniform bound on the closed cell, through the time envelope.
    intro t ht
    refine abs_le_of_sq_le_sq_of_nonneg ((hmain t ht).trans ?_) hcell0
    refine (gronwallBound_neg_le_max_endpoints (dt := ((cell.dt : ℚ) : ℝ))
      hlam (by linarith [ht.1]) ?_).trans ?_
    · rw [hdtEq]; linarith [ht.2]
    · exact max_le (by nlinarith [hcell0]) (htermZero.trans hafterLeCell)
  · -- Endpoint bound, which is the entry budget of the next cell.
    refine abs_le_of_sq_le_sq_of_nonneg
      ((hmain (cell.xiUpper : ℝ)
        (right_mem_Icc.mpr (le_of_lt hxiOrder))).trans ?_) hafter0
    rw [show (cell.xiUpper : ℝ) - (cell.xiLower : ℝ) = ((cell.dt : ℚ) : ℝ) from
      hdtEq.symm]
    exact htermZero

/-! ## Assembling the tip cell witness from dyadic certificates -/

open MPFIKernel.MPFICompactCertificate
open MPFIKernel.DyadicCentered
open MPFIKernel.DyadicCentered.DExpr

/-- The tip-chart height program evaluates to exactly `1` at the singular
coordinate origin, for every payload: the chart is `1 + σ·x + x²·jet`. -/
theorem dTipObservables_h_eval_zero
    (payload : DyadicPayload) (nCell xCell : Nat) (n : ℝ) :
    (dTipObservables payload nCell xCell).h.eval n 0 = 1 := by
  simp [dTipObservables, dSplineJet, dCubicCoefficient, dSigma, constOf,
    dSub, dDiv, dSqr, dScaleInt, intC, DExpr.eval, dyadicReal]

/-- Symmetric-radius bound from two-sided dyadic bounds. -/
private theorem abs_le_of_dyadic_bounds' {value lo hi radius : ℝ}
    (hlo : lo ≤ value) (hhi : value ≤ hi)
    (hradlo : -radius ≤ lo) (hradhi : hi ≤ radius) : |value| ≤ radius := by
  rw [abs_le]
  exact ⟨by linarith, by linarith⟩

/-- **Pointwise-bounds constructor for `TipScalarAtlasCellData`.**

The starting-cell analogue of `ScalarAtlasCellData.ofPointwiseBounds`: the
slope-defect conversion is available only away from the singular origin, and
the exact start value `atlasH xiLower = 1` replaces nothing — it is a new
obligation discharged by the tip normalization of the chart program. -/
def TipScalarAtlasCellData.ofPointwiseBounds
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ}
    (hvalid : cell.Valid n) (hxiZero : cell.xiLower = 0)
    (hbranchEq : cell.branchLower =
      (n - 2) + cell.atlasHLower - cell.xiLower * cell.atlasPUpper)
    (atlasH atlasP : ℝ → ℝ)
    (hcont : ContinuousOn atlasH
      (Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ)))
    (hderiv : ∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      HasDerivWithinAt atlasH (atlasP t) (Ici t) t)
    (hlower : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      (cell.atlasHLower : ℝ) ≤ atlasH t)
    (hupper : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      atlasH t ≤ (cell.atlasHUpper : ℝ))
    (hpupper : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      atlasP t ≤ (cell.atlasPUpper : ℝ))
    (hinv : ∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      |bryantFirstIntegral (n : ℝ) t (atlasH t) (atlasP t) - 1| ≤
        (cell.invariantRadius : ℝ))
    (hstart : atlasH (cell.xiLower : ℝ) = 1) :
    TipScalarAtlasCellData (n : ℝ) cell := by
  unfold InvariantTubeRecurrenceCellQ.Valid at hvalid
  obtain ⟨hn3Q, -, -, -, -, hHLo0Q, -, hPUp0Q, hbl0Q, -, hdefectEqQ, -⟩ :=
    hvalid
  refine
    { atlasH := atlasH
      atlasP := atlasP
      contAtlasH := hcont
      derivAtlasH := fun t ht => hderiv t ⟨le_of_lt ht.1, ht.2⟩
      atlasH_lower := hlower
      atlasH_upper := hupper
      atlasP_upper := hpupper
      defect_le := ?_
      atlasH_start := hstart }
  intro t ht
  have htIcc : t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ) :=
    ⟨le_of_lt ht.1, le_of_lt ht.2⟩
  have hn3 : (3 : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn3Q
  have hxiR : ((cell.xiLower : ℚ) : ℝ) = 0 := by rw [hxiZero]; norm_num
  have htpos : (0 : ℝ) < t := by rw [← hxiR]; exact ht.1
  have hHLo0 : (0 : ℝ) < (cell.atlasHLower : ℝ) := by exact_mod_cast hHLo0Q
  have hPUp0 : (cell.atlasPUpper : ℝ) < 0 := by exact_mod_cast hPUp0Q
  have hbl0 : (0 : ℝ) < (cell.branchLower : ℝ) := by exact_mod_cast hbl0Q
  have hhpos : 0 < atlasH t := hHLo0.trans_le (hlower t htIcc)
  have hbranchEqR : (cell.branchLower : ℝ) =
      ((n : ℝ) - 2) + (cell.atlasHLower : ℝ) -
        (cell.xiLower : ℝ) * (cell.atlasPUpper : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hbranchEq
  have hdefectEqR : (cell.defect : ℝ) * (cell.branchLower : ℝ) =
      (cell.atlasHUpper : ℝ) * ((n : ℝ) - 2) ^ 2 *
        (cell.invariantRadius : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hdefectEqQ
  have hbranch : (cell.branchLower : ℝ) ≤
      ((n : ℝ) - 2) + atlasH t - t * atlasP t := by
    have hplarger : t * atlasP t ≤
        (cell.xiLower : ℝ) * (cell.atlasPUpper : ℝ) := by
      have h1 : t * atlasP t ≤ t * (cell.atlasPUpper : ℝ) :=
        mul_le_mul_of_nonneg_left (hpupper t htIcc) htpos.le
      have h2 : (t - (cell.xiLower : ℝ)) * (-(cell.atlasPUpper : ℝ)) ≥ 0 :=
        mul_nonneg (sub_nonneg.mpr (le_of_lt ht.1)) (by linarith)
      nlinarith
    rw [hbranchEqR]
    have hlo := hlower t htIcc
    linarith
  exact abs_sub_unitSlope_le_of_invariant_bound hn3 htpos hhpos
    (hupper t htIcc) hbranch hbl0 (hinv t ht) hdefectEqR

/-- **Dyadic assembler for the starting tip cell.**  Mirrors
`scalarAtlasCellData_of_direct`; the invariant identity is used only away
from the singular origin, and the tip normalization discharges the exact
start value. -/
noncomputable def tipScalarAtlasCellData_of_direct
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ} (obs : DObservables)
    (hvalid : cell.Valid n) (hxiZero : cell.xiLower = 0)
    (hbranchEq : cell.branchLower =
      (n - 2) + cell.atlasHLower - cell.xiLower * cell.atlasPUpper)
    (hderivId : ∀ x : ℝ,
      (obs.h.dCoord).eval (n : ℝ) x = obs.hXi.eval (n : ℝ) x)
    (hinvId : ∀ x : ℝ, x ≠ 0 → obs.h.eval (n : ℝ) x ≠ 0 →
      obs.invariantError.eval (n : ℝ) x =
        bryantFirstIntegral (n : ℝ) x (obs.h.eval (n : ℝ) x)
          (obs.hXi.eval (n : ℝ) x) - 1)
    (hstartId : obs.h.eval (n : ℝ) 0 = 1)
    {nRange cellRange : MPFIKernel.MPFIFixedCentered.Interval} {center : Int}
    {hLoM hHiM pLoM pHiM iLoM iHiM : Int}
    {hLoE hHiE pLoE pHiE iLoE iHiE : Nat}
    (hfitsH : dCenteredFitsB nRange cellRange center obs.h
      hLoM hLoE hHiM hHiE = true)
    (hfitsP : dCenteredFitsB nRange cellRange center obs.hXi
      pLoM pLoE pHiM pHiE = true)
    (hfitsI : dCenteredFitsB nRange cellRange center obs.invariantError
      iLoM iLoE iHiM iHiE = true)
    (hnContains : (toRat nRange).Contains ((n : ℚ) : ℝ))
    (hHullLo : scaledReal cellRange.lower ≤ (cell.xiLower : ℝ))
    (hHullHi : (cell.xiUpper : ℝ) ≤ scaledReal cellRange.upper)
    (hCa : (cell.xiLower : ℝ) ≤ scaledReal center)
    (hCb : scaledReal center ≤ (cell.xiUpper : ℝ))
    (hLoEq : dyadicReal hLoM hLoE = (cell.atlasHLower : ℝ))
    (hHiEq : dyadicReal hHiM hHiE = (cell.atlasHUpper : ℝ))
    (hpHiEq : dyadicReal pHiM pHiE = (cell.atlasPUpper : ℝ))
    (hiLo : -(cell.invariantRadius : ℝ) ≤ dyadicReal iLoM iLoE)
    (hiHi : dyadicReal iHiM iHiE ≤ (cell.invariantRadius : ℝ)) :
    TipScalarAtlasCellData (n : ℝ) cell := by
  have hvalid' := hvalid
  unfold InvariantTubeRecurrenceCellQ.Valid at hvalid'
  obtain ⟨hn3Q, -, -, -, -, hHLo0Q, -⟩ := hvalid'
  have hHLo0 : (0 : ℝ) < (cell.atlasHLower : ℝ) := by exact_mod_cast hHLo0Q
  have hxiR : ((cell.xiLower : ℚ) : ℝ) = 0 := by rw [hxiZero]; norm_num
  have hcell := cell_hull_contains (a := (cell.xiLower : ℝ))
    (b := (cell.xiUpper : ℝ)) hHullLo hHullHi
  have hboundsH := le_of_dCenteredFitsB hfitsH hnContains hcell hCa hCb
  have hboundsP := le_of_dCenteredFitsB hfitsP hnContains hcell hCa hCb
  have hboundsI := le_of_dCenteredFitsB hfitsI hnContains hcell hCa hCb
  have hderiv : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      HasDerivAt (fun y => obs.h.eval (n : ℝ) y)
        (obs.hXi.eval (n : ℝ) t) t := by
    intro t ht
    have hsafe := invSafe_of_fixedEval_isSome hnContains (hcell t ht)
      obs.h (fixedEval_isSome_of_dCenteredFitsB hfitsH)
    exact (hasDerivAt_eval_dCoord obs.h hsafe).congr_deriv (hderivId t)
  exact TipScalarAtlasCellData.ofPointwiseBounds hvalid hxiZero hbranchEq
    (fun t => obs.h.eval (n : ℝ) t) (fun t => obs.hXi.eval (n : ℝ) t)
    (fun t ht => (hderiv t ht).continuousAt.continuousWithinAt)
    (fun t ht => (hderiv t ⟨ht.1, ht.2.le⟩).hasDerivWithinAt)
    (fun t ht => hLoEq ▸ (hboundsH t ht).1)
    (fun t ht => hHiEq ▸ (hboundsH t ht).2)
    (fun t ht => hpHiEq ▸ (hboundsP t ht).2)
    (by
      intro t ht
      have htpos : (0 : ℝ) < t := by rw [← hxiR]; exact ht.1
      have htIcc : t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ) :=
        ⟨le_of_lt ht.1, le_of_lt ht.2⟩
      have hhpos : (0 : ℝ) < obs.h.eval (n : ℝ) t := by
        have hlow := (hboundsH t htIcc).1
        rw [hLoEq] at hlow
        linarith
      rw [← hinvId t (ne_of_gt htpos) (ne_of_gt hhpos)]
      exact abs_le_of_dyadic_bounds' (hboundsI t htIcc).1
        (hboundsI t htIcc).2 hiLo hiHi)
    (by rw [hxiR, hstartId])

end BryantVerification
