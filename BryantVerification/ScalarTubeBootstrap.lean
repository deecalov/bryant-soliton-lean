import BryantVerification.InvariantTubeRecurrenceSemantics
import BryantVerification.InvariantTubeEndpointAttachment
import BryantVerification.ConcretePositiveAtlasTrajectory

/-!
# Bootstrapped scalar invariant-tube shadowing

`InvariantShadowingContraction` proves the one-sided contraction estimate on a
*fixed* height box, and `sq_error_le_gronwall_of_strong_contraction` turns it
into a negative-Grönwall energy bound.  Applying either to a concrete tube cell
has a genuine circularity: the contraction certificate is only valid while the
exact height stays inside the bootstrap-expanded box
`[atlasHLower - bootstrapRadius, atlasHUpper + bootstrapRadius]`, and that is
precisely what the estimate is supposed to prove.

This module removes the circularity.  The key observation is that the negative
Grönwall bound is *strictly* below the bootstrap radius at every interior time:

* above the forced equilibrium it decreases, so it never exceeds the entry
  energy, which the generated certificates keep strictly below
  `bootstrapRadius ^ 2`;
* below the forced equilibrium it increases strictly, so before the right
  endpoint it stays strictly under its own terminal value, which the recurrence
  certificate bounds by `radiusAfter ^ 2 ≤ cellRadius ^ 2 ≤ bootstrapRadius ^ 2`.

A first-crossing argument then shows the error never reaches the bootstrap
radius on the half-open cell, so the contraction hypothesis is available
everywhere and the estimate closes.  In particular the generated cells whose
`cellRadius` equals `bootstrapRadius` are covered without weakening anything:
the strictness comes from the time direction, not from a numerical gap.

Nothing in this file constructs an atlas function, its derivative, or an exact
trajectory.  It is the analytic glue between an already certified recurrence
cell and an already constructed exact solution.
-/

namespace BryantVerification

open Set

/-! ## Elementary square/absolute-value bridge -/

theorem abs_le_of_sq_le_sq_of_nonneg {x b : ℝ} (h : x ^ 2 ≤ b ^ 2)
    (hb : 0 ≤ b) : |x| ≤ b := by
  rw [abs_le]
  constructor <;> nlinarith [sq_nonneg (x + b), sq_nonneg (x - b)]

/-! ## Closed form of the negative Grönwall bound -/

/-- The negative-coefficient Grönwall bound of the scalar energy estimate is an
exponential relaxation towards the forced equilibrium `defect ^ 2 / lam ^ 2`. -/
theorem gronwallBound_neg_eq {energy lam defect tau : ℝ} (hlam : 0 < lam) :
    gronwallBound energy (-lam) (defect ^ 2 / lam) tau =
      defect ^ 2 / lam ^ 2 +
        (energy - defect ^ 2 / lam ^ 2) * Real.exp (-(lam * tau)) := by
  have hlam0 : -lam ≠ 0 := neg_ne_zero.mpr (ne_of_gt hlam)
  rw [gronwallBound_of_K_ne_0 hlam0]
  change energy * Real.exp (-lam * tau) +
      (defect ^ 2 / lam) / -lam * (Real.exp (-lam * tau) - 1) = _
  field_simp [ne_of_gt hlam]
  ring

/-- Time envelope: on `[0, dt]` the relaxation never exceeds the larger of its
initial and terminal values.  Above equilibrium it decreases, below equilibrium
it increases. -/
theorem gronwallBound_neg_le_max_endpoints
    {energy lam defect tau dt : ℝ} (hlam : 0 < lam)
    (htau : 0 ≤ tau) (htaudt : tau ≤ dt) :
    gronwallBound energy (-lam) (defect ^ 2 / lam) tau ≤
      max energy (gronwallBound energy (-lam) (defect ^ 2 / lam) dt) := by
  rw [gronwallBound_neg_eq hlam, gronwallBound_neg_eq hlam]
  rcases le_or_gt (defect ^ 2 / lam ^ 2) energy with hge | hlt
  · refine le_trans ?_ (le_max_left _ _)
    have hcoeff : 0 ≤ energy - defect ^ 2 / lam ^ 2 := sub_nonneg.mpr hge
    have hexp : Real.exp (-(lam * tau)) ≤ 1 := by
      apply Real.exp_le_one_iff.mpr
      nlinarith
    nlinarith
  · refine le_trans ?_ (le_max_right _ _)
    have hcoeff : energy - defect ^ 2 / lam ^ 2 < 0 := sub_neg.mpr hlt
    have hexp : Real.exp (-(lam * dt)) ≤ Real.exp (-(lam * tau)) := by
      apply Real.exp_le_exp.mpr
      nlinarith
    nlinarith

/-- Strict interior bound.  If the entry energy is strictly below a threshold
and the terminal relaxation value stays below it, then every interior time is
strictly below it as well.  This is what makes the bootstrap open on the right
even when the terminal certificate is saturated. -/
theorem gronwallBound_neg_lt_of_lt_dt
    {energy lam defect tau dt bound : ℝ} (hlam : 0 < lam)
    (htau : 0 ≤ tau) (htaudt : tau < dt)
    (hinit : energy < bound)
    (hterm : gronwallBound energy (-lam) (defect ^ 2 / lam) dt ≤ bound) :
    gronwallBound energy (-lam) (defect ^ 2 / lam) tau < bound := by
  rw [gronwallBound_neg_eq hlam] at hterm ⊢
  rcases le_or_gt (defect ^ 2 / lam ^ 2) energy with hge | hlt
  · have hcoeff : 0 ≤ energy - defect ^ 2 / lam ^ 2 := sub_nonneg.mpr hge
    have hexp : Real.exp (-(lam * tau)) ≤ 1 := by
      apply Real.exp_le_one_iff.mpr
      nlinarith
    nlinarith
  · have hcoeff : energy - defect ^ 2 / lam ^ 2 < 0 := sub_neg.mpr hlt
    have hexp : Real.exp (-(lam * dt)) < Real.exp (-(lam * tau)) := by
      apply Real.exp_lt_exp.mpr
      nlinarith
    nlinarith

/-! ## The bootstrapped energy estimate -/

/-- **Bootstrapped one-sided contraction estimate.**

Unlike `sq_error_le_gronwall_of_strong_contraction`, the contraction inequality
is assumed only while the squared error stays inside `bootstrap ^ 2`.  A
first-crossing argument, together with the strict interior bound `hstrict`,
shows that this restriction is never active, so the conclusion holds on the
whole closed cell.

The hypotheses are stated with right derivatives so the theorem applies one
spline cell at a time. -/
theorem sq_error_le_of_bootstrap
    {exact approx exactVelocity approxVelocity : ℝ → ℝ}
    {field : ℝ → ℝ → ℝ}
    {a b initialEnergy lam defect bootstrap : ℝ}
    (hlam : 0 < lam) (hdefect : 0 ≤ defect)
    (hexactCont : ContinuousOn exact (Icc a b))
    (happroxCont : ContinuousOn approx (Icc a b))
    (hexact : ∀ t ∈ Ico a b,
      HasDerivWithinAt exact (exactVelocity t) (Ici t) t)
    (happrox : ∀ t ∈ Ico a b,
      HasDerivWithinAt approx (approxVelocity t) (Ici t) t)
    (hexactField : ∀ t ∈ Ico a b, exactVelocity t = field t (exact t))
    (happroxDefect : ∀ t ∈ Ico a b,
      |approxVelocity t - field t (approx t)| ≤ defect)
    (hcontract : ∀ t ∈ Ico a b,
      (exact t - approx t) ^ 2 ≤ bootstrap ^ 2 →
      (exact t - approx t) *
          (field t (exact t) - field t (approx t)) ≤
        -lam * (exact t - approx t) ^ 2)
    (hinitial : (exact a - approx a) ^ 2 ≤ initialEnergy)
    (hstrict : ∀ tau ∈ Ico 0 (b - a),
      gronwallBound initialEnergy (-lam) (defect ^ 2 / lam) tau <
        bootstrap ^ 2) :
    ∀ t ∈ Icc a b,
      (exact t - approx t) ^ 2 ≤
        gronwallBound initialEnergy (-lam) (defect ^ 2 / lam) (t - a) := by
  -- The Grönwall estimate on any prefix on which the contraction is available.
  have gron : ∀ c, c ≤ b →
      (∀ s ∈ Ico a c, (exact s - approx s) ^ 2 ≤ bootstrap ^ 2) →
      ∀ t ∈ Icc a c,
        (exact t - approx t) ^ 2 ≤
          gronwallBound initialEnergy (-lam) (defect ^ 2 / lam) (t - a) := by
    intro c hcb hprefix
    have hsub : Icc a c ⊆ Icc a b := Icc_subset_Icc_right hcb
    have hsubIco : Ico a c ⊆ Ico a b := Ico_subset_Ico_right hcb
    exact sq_error_le_gronwall_of_strong_contraction hlam hdefect
      (hexactCont.mono hsub) (happroxCont.mono hsub)
      (fun t ht => hexact t (hsubIco ht))
      (fun t ht => happrox t (hsubIco ht))
      (fun t ht => hexactField t (hsubIco ht))
      (fun t ht => happroxDefect t (hsubIco ht))
      (fun t ht => hcontract t (hsubIco ht) (hprefix t ht))
      hinitial
  -- First crossing: the error never reaches the bootstrap radius before `b`.
  have key : ∀ t ∈ Ico a b, (exact t - approx t) ^ 2 ≤ bootstrap ^ 2 := by
    intro t₀ ht₀
    by_contra hbad
    have ht₀bad : bootstrap ^ 2 < (exact t₀ - approx t₀) ^ 2 := not_le.mp hbad
    have hat₀ : a ≤ t₀ := ht₀.1
    have hab : a < b := lt_of_le_of_lt hat₀ ht₀.2
    have hgaLt : (exact a - approx a) ^ 2 < bootstrap ^ 2 := by
      have hzero : (0 : ℝ) ∈ Ico 0 (b - a) := ⟨le_rfl, by linarith⟩
      have hs := hstrict 0 hzero
      rw [gronwallBound_x0] at hs
      exact lt_of_le_of_lt hinitial hs
    have hfCont : ContinuousOn
        (fun t => bootstrap ^ 2 - (exact t - approx t) ^ 2) (Icc a t₀) := by
      apply continuousOn_const.sub
      exact ((hexactCont.sub happroxCont).pow 2).mono
        (Icc_subset_Icc_right (le_of_lt ht₀.2))
    obtain ⟨c, hcIcc, hcZero, hcBefore⟩ :=
      exists_first_zero_of_pos_of_nonpos
        (f := fun t => bootstrap ^ 2 - (exact t - approx t) ^ 2)
        hat₀ hfCont (by simpa using sub_pos.mpr hgaLt)
        (by simpa using le_of_lt (sub_neg.mpr ht₀bad))
    have hcz : bootstrap ^ 2 - (exact c - approx c) ^ 2 = 0 := hcZero
    have hcb : c ≤ b := hcIcc.2.trans (le_of_lt ht₀.2)
    have hprefix : ∀ s ∈ Ico a c, (exact s - approx s) ^ 2 ≤ bootstrap ^ 2 := by
      intro s hs
      have hpos : 0 < bootstrap ^ 2 - (exact s - approx s) ^ 2 := hcBefore s hs
      linarith
    have hgc := gron c hcb hprefix c (right_mem_Icc.mpr hcIcc.1)
    have hcIco : c - a ∈ Ico 0 (b - a) := by
      refine ⟨by linarith [hcIcc.1], ?_⟩
      have hcltb : c < b := lt_of_le_of_lt hcIcc.2 ht₀.2
      linarith
    have hstrictc := hstrict (c - a) hcIco
    linarith
  -- With the contraction available everywhere, close the estimate on `[a,b]`.
  exact gron b le_rfl (fun s hs => key s hs)

/-! ## Contraction on the bootstrap-expanded box of a recurrence cell -/

/-- The endpoint contraction certificate attached to a recurrence cell yields
the one-sided secant inequality on exactly the bootstrap-expanded height box of
that cell, for every positive coordinate of the cell. -/
theorem contraction_of_endpointAligned
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ}
    {endpoint : RationalizedInvariantContractionCellQ}
    (hendpoint : endpoint.Valid n) (halign : EndpointAligned cell endpoint)
    (hxi : 0 < cell.xiLower) :
    ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      ∀ h₁ ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ),
        ∀ h₂ ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ),
          (h₁ - h₂) *
              (unitFirstIntegralSlope (n : ℝ) t h₁ -
                unitFirstIntegralSlope (n : ℝ) t h₂) ≤
            -(cell.contraction : ℝ) * (h₁ - h₂) ^ 2 := by
  obtain ⟨hxiL, hxiU, hhL, hhU, _hDh, hlam⟩ := halign
  have hreal := hendpoint.toReal
  intro t ht h₁ hh₁ h₂ hh₂
  have hxiPos : (0 : ℝ) < t := by
    have hlow : (0 : ℝ) < (cell.xiLower : ℝ) := by exact_mod_cast hxi
    exact hlow.trans_le ht.1
  have htCell : t ∈ Icc endpoint.toReal.xiLower endpoint.toReal.xiUpper := by
    simp only [hxiL, hxiU]
    exact ht
  have hbox : ∀ y : ℝ,
      y ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ) →
      y ∈ Icc endpoint.toReal.hLower endpoint.toReal.hUpper := by
    intro y hy
    simp only [hhL, hhU]
    exact hy
  have hstep := hreal.strongContraction htCell hxiPos h₁ (hbox h₁ hh₁)
    h₂ (hbox h₂ hh₂)
  have hlamEq : endpoint.toReal.lambda = (cell.contraction : ℝ) := by
    simp only [hlam]
  rwa [hlamEq] at hstep

/-! ## Atlas data required on one tube cell -/

/-- The semantic obligations the frozen atlas must discharge on a single
invariant-tube cell.  Each field is a statement about an actual function of the
physical coordinate, so no enclosure, digest, or row counter can stand in for
it.  In particular `derivAtlasH` is the piecewise-differentiability fact and
`defect_le` is the exact conversion of the certified invariant-error radius
into a scalar slope defect. -/
structure ScalarAtlasCellData (n : ℝ) (cell : InvariantTubeRecurrenceCellQ)
    where
  /-- The atlas height along this cell. -/
  atlasH : ℝ → ℝ
  /-- The atlas slope along this cell. -/
  atlasP : ℝ → ℝ
  contAtlasH : ContinuousOn atlasH (Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ))
  derivAtlasH : ∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
    HasDerivWithinAt atlasH (atlasP t) (Ici t) t
  atlasH_lower : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
    (cell.atlasHLower : ℝ) ≤ atlasH t
  atlasH_upper : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
    atlasH t ≤ (cell.atlasHUpper : ℝ)
  /-- The certified upper bound of the atlas slope.  It is what turns the
  recorded `pMargin` into a statement about the exact trajectory. -/
  atlasP_upper : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
    atlasP t ≤ (cell.atlasPUpper : ℝ)
  defect_le : ∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
    |atlasP t - unitFirstIntegralSlope n t (atlasH t)| ≤ (cell.defect : ℝ)

/-! ## The unconditional one-cell shadowing step -/

/-- **One certified tube cell shadows the exact trajectory.**

Given a valid recurrence cell away from the tip, the contraction inequality on
its bootstrap-expanded box, the atlas data above, and any exact physical
solution on the unit first-integral level entering within `radiusAtEntry`, the
exact height stays within `cellRadius` of the atlas height on the whole cell.

The bootstrap is discharged internally: no hypothesis assumes that the exact
solution remains in the expanded box. -/
theorem scalarTubeCellStep
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ}
    (hvalid : cell.Valid n)
    (hentryStrict : cell.radiusAtEntry < cell.bootstrapRadius)
    (hxi : 0 < cell.xiLower)
    (hcontraction : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      ∀ h₁ ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ),
        ∀ h₂ ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ),
          (h₁ - h₂) *
              (unitFirstIntegralSlope (n : ℝ) t h₁ -
                unitFirstIntegralSlope (n : ℝ) t h₂) ≤
            -(cell.contraction : ℝ) * (h₁ - h₂) ^ 2)
    (data : ScalarAtlasCellData (n : ℝ) cell)
    {h p : ℝ → ℝ}
    (hcont : ContinuousOn h (Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ)))
    (hderiv : ∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      HasDerivWithinAt h (p t) (Ici t) t)
    (hphysical : ∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      0 < h t ∧ p t ≤ 0 ∧
        bryantFirstIntegral (n : ℝ) t (h t) (p t) = 1)
    (hinitial :
      |h (cell.xiLower : ℝ) - data.atlasH (cell.xiLower : ℝ)| ≤
        (cell.radiusAtEntry : ℝ)) :
    (∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
        |h t - data.atlasH t| ≤ (cell.cellRadius : ℝ)) ∧
      |h (cell.xiUpper : ℝ) - data.atlasH (cell.xiUpper : ℝ)| ≤
        (cell.radiusAfter : ℝ) := by
  -- Rational facts carried by the certificate.  The terminal Grönwall bound is
  -- taken first, because destructuring consumes `hvalid`.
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
  -- Their real images.
  have hn3 : (3 : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn3Q
  have hdefect : (0 : ℝ) ≤ (cell.defect : ℝ) := by exact_mod_cast hdefectQ
  have hboot : (0 : ℝ) ≤ (cell.bootstrapRadius : ℝ) := by exact_mod_cast hbootQ
  have hlam : (0 : ℝ) < (cell.contraction : ℝ) := by exact_mod_cast hlamQ
  have hcell0 : (0 : ℝ) ≤ (cell.cellRadius : ℝ) := by exact_mod_cast hcell0Q
  have hentry0 : (0 : ℝ) ≤ (cell.radiusAtEntry : ℝ) := by exact_mod_cast hentry0Q
  have hafter0 : (0 : ℝ) ≤ (cell.radiusAfter : ℝ) := by exact_mod_cast hafter0Q
  have hxiOrder : (cell.xiLower : ℝ) < (cell.xiUpper : ℝ) := by
    exact_mod_cast hxiOrderQ
  have hdtEq : ((cell.dt : ℚ) : ℝ) = (cell.xiUpper : ℝ) - (cell.xiLower : ℝ) := by
    rw [InvariantTubeRecurrenceCellQ.dt]; push_cast; ring
  have hexpL : (cell.expandedHLower : ℝ) =
      (cell.atlasHLower : ℝ) - (cell.bootstrapRadius : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hexpLQ
  have hexpU : (cell.expandedHUpper : ℝ) =
      (cell.atlasHUpper : ℝ) + (cell.bootstrapRadius : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hexpUQ
  have hinitE : (cell.initialEnergy : ℝ) = (cell.radiusAtEntry : ℝ) ^ 2 := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hinitEQ
  -- Entry energy is strictly inside the bootstrap radius.
  have hinitLt : (cell.initialEnergy : ℝ) < (cell.bootstrapRadius : ℝ) ^ 2 := by
    have hQ : cell.initialEnergy < cell.bootstrapRadius ^ 2 := by
      rw [hinitEQ]; nlinarith [hentry0Q, hentryStrict]
    exact_mod_cast hQ
  -- Terminal Grönwall value is inside both the cell and bootstrap radii.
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
  have hinitLeCell : (cell.initialEnergy : ℝ) ≤ (cell.cellRadius : ℝ) ^ 2 := by
    have hQ : cell.initialEnergy ≤ cell.cellRadius ^ 2 := by
      rw [hinitEQ]; nlinarith [hentry0Q, hentryLeCellQ]
    exact_mod_cast hQ
  -- Membership of the exact and atlas heights in the expanded box.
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
    exact hexpandMem (data.atlasH t) t ht (by simpa using hboot)
  -- Apply the bootstrapped estimate.
  have hmain := sq_error_le_of_bootstrap
    (exact := h) (approx := data.atlasH) (exactVelocity := p)
    (approxVelocity := data.atlasP)
    (field := fun t y => unitFirstIntegralSlope (n : ℝ) t y)
    (a := (cell.xiLower : ℝ)) (b := (cell.xiUpper : ℝ))
    (initialEnergy := (cell.initialEnergy : ℝ))
    (lam := (cell.contraction : ℝ)) (defect := (cell.defect : ℝ))
    (bootstrap := (cell.bootstrapRadius : ℝ))
    hlam hdefect hcont data.contAtlasH hderiv data.derivAtlasH
    (by
      intro t ht
      obtain ⟨hh, hp, hI⟩ := hphysical t ht
      have hxiPos : (0 : ℝ) < t := by
        have hlow : (0 : ℝ) < (cell.xiLower : ℝ) := by exact_mod_cast hxi
        exact hlow.trans_le ht.1
      exact (unitFirstIntegralSlope_eq hn3 hxiPos hh hp hI).symm)
    data.defect_le
    (by
      intro t ht hclose
      have hcloseAbs : |h t - data.atlasH t| ≤ (cell.bootstrapRadius : ℝ) :=
        abs_le_of_sq_le_sq_of_nonneg hclose hboot
      have htIcc : t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ) :=
        ⟨ht.1, le_of_lt ht.2⟩
      exact hcontraction t htIcc (h t)
        (hexpandMem (h t) t htIcc hcloseAbs) (data.atlasH t) (hatlasMem t htIcc))
    (by
      obtain ⟨hi₁, hi₂⟩ := abs_le.mp hinitial
      rw [hinitE]
      nlinarith [hi₁, hi₂, hentry0])
    (by
      intro tau htau
      refine gronwallBound_neg_lt_of_lt_dt (dt := ((cell.dt : ℚ) : ℝ)) hlam
        htau.1 ?_ hinitLt (hterm.trans hafterLeBoot)
      rw [hdtEq]; exact htau.2)
  clear hexpLQ hexpUQ hinitEQ hcellEqQ
  refine ⟨?_, ?_⟩
  · -- Uniform bound on the closed cell, through the time envelope.
    intro t ht
    refine abs_le_of_sq_le_sq_of_nonneg ((hmain t ht).trans ?_) hcell0
    refine (gronwallBound_neg_le_max_endpoints (dt := ((cell.dt : ℚ) : ℝ))
      hlam (by linarith [ht.1]) ?_).trans ?_
    · rw [hdtEq]; linarith [ht.2]
    · exact max_le hinitLeCell (hterm.trans hafterLeCell)
  · -- Endpoint bound, which is the entry budget of the next cell.
    refine abs_le_of_sq_le_sq_of_nonneg
      ((hmain (cell.xiUpper : ℝ)
        (right_mem_Icc.mpr (le_of_lt hxiOrder))).trans ?_) hafter0
    rw [show (cell.xiUpper : ℝ) - (cell.xiLower : ℝ) = ((cell.dt : ℚ) : ℝ) from
      hdtEq.symm]
    exact hterm

/-! ## Chaining the cells of one dimension -/

/-- The entry budget of a cell absorbs the radius carried in plus the state
jump charged at its left knot. -/
theorem InvariantTubeRecurrenceCellQ.Valid.entry_budget
    {n : ℚ} {c : InvariantTubeRecurrenceCellQ} (hc : c.Valid n) :
    c.radiusBeforeJump + c.enteringJump ≤ c.radiusAtEntry := by
  unfold InvariantTubeRecurrenceCellQ.Valid at hc
  aesop

/-- **The certified chain shadows the exact trajectory cell by cell.**

Starting from an entry budget on the first cell, the per-cell step and the
`Adjacent` bookkeeping propagate the bound along the whole finite chain.  The
only extra atlas obligation is `hjump`: the two atlas branches meeting at an
interior knot may disagree, and the disagreement is charged against the
certified `enteringJump` of the cell being entered.  Nothing here assumes that
the exact solution stays near the atlas; that is the conclusion. -/
theorem scalarTubeChain
    {n : ℚ} {N : ℕ} (cell : ℕ → InvariantTubeRecurrenceCellQ)
    (data : ∀ i, ScalarAtlasCellData (n : ℝ) (cell i))
    (hvalid : ∀ i, i < N → (cell i).Valid n)
    (hentryStrict : ∀ i, i < N →
      (cell i).radiusAtEntry < (cell i).bootstrapRadius)
    (hxi : ∀ i, i < N → 0 < (cell i).xiLower)
    (hcontraction : ∀ i, i < N →
      ∀ t ∈ Icc ((cell i).xiLower : ℝ) ((cell i).xiUpper : ℝ),
        ∀ h₁ ∈ Icc ((cell i).expandedHLower : ℝ) ((cell i).expandedHUpper : ℝ),
          ∀ h₂ ∈ Icc ((cell i).expandedHLower : ℝ)
            ((cell i).expandedHUpper : ℝ),
            (h₁ - h₂) *
                (unitFirstIntegralSlope (n : ℝ) t h₁ -
                  unitFirstIntegralSlope (n : ℝ) t h₂) ≤
              -((cell i).contraction : ℝ) * (h₁ - h₂) ^ 2)
    (hadjacent : ∀ i, i + 1 < N →
      InvariantTubeRecurrenceCellQ.Adjacent (cell i) (cell (i + 1)))
    (hjump : ∀ i, i + 1 < N →
      |(data i).atlasH ((cell i).xiUpper : ℝ) -
          (data (i + 1)).atlasH ((cell (i + 1)).xiLower : ℝ)| ≤
        ((cell (i + 1)).enteringJump : ℝ))
    {h p : ℝ → ℝ}
    (hcont : ∀ i, i < N →
      ContinuousOn h (Icc ((cell i).xiLower : ℝ) ((cell i).xiUpper : ℝ)))
    (hderiv : ∀ i, i < N →
      ∀ t ∈ Ico ((cell i).xiLower : ℝ) ((cell i).xiUpper : ℝ),
        HasDerivWithinAt h (p t) (Ici t) t)
    (hphysical : ∀ i, i < N →
      ∀ t ∈ Ico ((cell i).xiLower : ℝ) ((cell i).xiUpper : ℝ),
        0 < h t ∧ p t ≤ 0 ∧
          bryantFirstIntegral (n : ℝ) t (h t) (p t) = 1)
    (hinit :
      |h ((cell 0).xiLower : ℝ) - (data 0).atlasH ((cell 0).xiLower : ℝ)| ≤
        ((cell 0).radiusAtEntry : ℝ)) :
    ∀ i, i < N →
      ∀ t ∈ Icc ((cell i).xiLower : ℝ) ((cell i).xiUpper : ℝ),
        |h t - (data i).atlasH t| ≤ ((cell i).cellRadius : ℝ) := by
  have entry : ∀ i, i < N →
      |h ((cell i).xiLower : ℝ) - (data i).atlasH ((cell i).xiLower : ℝ)| ≤
        ((cell i).radiusAtEntry : ℝ) := by
    intro i
    induction i with
    | zero => intro _; exact hinit
    | succ k ih =>
      intro hk
      have hkN : k < N := Nat.lt_of_succ_lt hk
      have hend :=
        (scalarTubeCellStep (hvalid k hkN) (hentryStrict k hkN) (hxi k hkN)
          (hcontraction k hkN) (data k) (hcont k hkN) (hderiv k hkN)
          (hphysical k hkN) (ih hkN)).2
      obtain ⟨-, hxiEq, hradiusEq, -⟩ := hadjacent k hk
      have hxiEqR : ((cell (k + 1)).xiLower : ℝ) = ((cell k).xiUpper : ℝ) := by
        exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hxiEq
      have hradiusR :
          ((cell (k + 1)).radiusBeforeJump : ℝ) =
            ((cell k).radiusAfter : ℝ) := by
        exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hradiusEq
      have hbudgetR :
          ((cell (k + 1)).radiusBeforeJump : ℝ) +
              ((cell (k + 1)).enteringJump : ℝ) ≤
            ((cell (k + 1)).radiusAtEntry : ℝ) := by
        exact_mod_cast (hvalid (k + 1) hk).entry_budget
      calc
        |h ((cell (k + 1)).xiLower : ℝ) -
            (data (k + 1)).atlasH ((cell (k + 1)).xiLower : ℝ)| ≤
            |h ((cell k).xiUpper : ℝ) -
                (data k).atlasH ((cell k).xiUpper : ℝ)| +
              |(data k).atlasH ((cell k).xiUpper : ℝ) -
                (data (k + 1)).atlasH ((cell (k + 1)).xiLower : ℝ)| := by
          rw [hxiEqR]
          exact abs_sub_le _ _ _
        _ ≤ ((cell k).radiusAfter : ℝ) + ((cell (k + 1)).enteringJump : ℝ) :=
          add_le_add hend (hjump k hk)
        _ = ((cell (k + 1)).radiusBeforeJump : ℝ) +
              ((cell (k + 1)).enteringJump : ℝ) := by rw [hradiusR]
        _ ≤ ((cell (k + 1)).radiusAtEntry : ℝ) := hbudgetR
  intro i hi
  exact (scalarTubeCellStep (hvalid i hi) (hentryStrict i hi) (hxi i hi)
    (hcontraction i hi) (data i) (hcont i hi) (hderiv i hi)
    (hphysical i hi) (entry i hi)).1

end BryantVerification
