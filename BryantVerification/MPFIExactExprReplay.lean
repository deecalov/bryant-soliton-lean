import BryantVerification.MPFIExactTaylor

/-! Validated second derivatives and centered ranges for the exact rational expression tree. -/

namespace BryantVerification.MPFIKernel.MPFICompactCertificate
open MPFIEvaluator MPFIFixedCentered

def fixedRationalRange (q : ℚ) : Interval :=
  ⟨⌊q * (denominator : ℚ)⌋, ⌈q * (denominator : ℚ)⌉⟩

private theorem fixedRationalRange_contains (q : ℚ) : (toRat (fixedRationalRange q)).Contains q := by
  have hd : (0 : ℚ) < denominator := by norm_num [denominator, scale, scaleNat, precision]
  constructor
  · have h := (div_le_iff₀ hd).mpr (Int.floor_le (q * (denominator : ℚ)))
    change (((⌊q * (denominator : ℚ)⌋ : ℚ) / denominator : ℚ) : ℝ) ≤ q
    exact_mod_cast h
  · have h := (le_div_iff₀ hd).mpr (Int.le_ceil (q * (denominator : ℚ)))
    change (q : ℝ) ≤ (((⌈q * (denominator : ℚ)⌉ : ℚ) / denominator : ℚ) : ℝ)
    exact_mod_cast h

private theorem zero_contains : (toRat Interval.zero).Contains 0 := by
  norm_num [toRat, RatInterval.Contains, Interval.zero, Interval.pointRaw]
private theorem one_contains : (toRat Interval.one).Contains 1 := by
  norm_num [toRat, RatInterval.Contains, Interval.one, Interval.pointRaw, denominator, scale, scaleNat, precision]

private theorem reciprocal_nonzero {d out : AD2} {x : ℝ} (h : d.inv? = some out)
    (hx : (toRat d.v).Contains x) : x ≠ 0 := by
  intro hz
  subst x
  have hd : (0 : ℝ) < denominator := by norm_num [denominator, scale, scaleNat, precision]
  simp only [RatInterval.Contains, toRat, Rat.cast_div, Rat.cast_intCast] at hx
  have hl : d.v.lower ≤ 0 := by
    have hh := (div_le_iff₀ hd).mp hx.1
    simp only [zero_mul] at hh
    exact_mod_cast hh
  have hu : 0 ≤ d.v.upper := by
    have hh := (le_div_iff₀ hd).mp hx.2
    simp only [zero_mul] at hh
    exact_mod_cast hh
  simp [AD2.inv?, Interval.inv?, not_lt.mpr hl, not_lt.mpr hu] at h

/-- Execute the exact expression tree on the fixed second jets. -/
def fixedExprJet? (n c : Interval) : ExactExpr → Option AD2
  | .const q => some (AD2.constRaw (fixedRationalRange q))
  | .n => some ⟨n, Interval.one, Interval.zero, Interval.zero, Interval.zero, Interval.zero⟩
  | .coordinate => some ⟨c, Interval.zero, Interval.one, Interval.zero, Interval.zero, Interval.zero⟩
  | .add a b => return AD2.add (← fixedExprJet? n c a) (← fixedExprJet? n c b)
  | .neg a => return AD2.neg (← fixedExprJet? n c a)
  | .mul a b => return AD2.mul (← fixedExprJet? n c a) (← fixedExprJet? n c b)
  | .inv a => do (← fixedExprJet? n c a).inv?

private noncomputable abbrev sampled (t : ℝ) (j : ExactAD2 ℝ) : ExactAD2 Unit :=
  ⟨fun _ => j.v t, fun _ => j.n t, fun _ => j.x t,
   fun _ => j.nn t, fun _ => j.nx t, fun _ => j.xx t⟩

private abbrev EnclosesJet (out : AD2) (t : ℝ) (j : ExactAD2 ℝ) : Prop :=
  ∃ cert : CertifiedAD2 (sampled t j), cert.intervals = out

set_option maxHeartbeats 1600000 in
private theorem fixedExprJet_sound (e : ExactExpr) (n₀ c₀ dn dc t : ℝ)
    (n c : Interval) (hn : (toRat n).Contains (n₀ + t * dn))
    (hc : (toRat c).Contains (c₀ + t * dc)) {out : AD2} (h : fixedExprJet? n c e = some out) :
    EnclosesJet out t (jetOnLine n₀ c₀ dn dc e) ∧
      denominatorsNonzero (n₀ + t * dn) (c₀ + t * dc) e := by
  induction e generalizing out with
  | const q =>
    obtain rfl : _ = out := by simpa [fixedExprJet?] using h
    exact ⟨⟨⟨AD2.constRaw (fixedRationalRange q), fun _ => fixedRationalRange_contains q, fun _ => zero_contains, fun _ => zero_contains,
      fun _ => zero_contains, fun _ => zero_contains, fun _ => zero_contains⟩, rfl⟩, trivial⟩
  | n =>
    obtain rfl : _ = out := by simpa [fixedExprJet?] using h
    exact ⟨⟨⟨⟨n, Interval.one, Interval.zero, Interval.zero, Interval.zero, Interval.zero⟩, fun _ => hn, fun _ => one_contains, fun _ => zero_contains,
      fun _ => zero_contains, fun _ => zero_contains, fun _ => zero_contains⟩, rfl⟩, trivial⟩
  | coordinate =>
    obtain rfl : _ = out := by simpa [fixedExprJet?] using h
    exact ⟨⟨⟨⟨c, Interval.zero, Interval.one, Interval.zero, Interval.zero, Interval.zero⟩, fun _ => hc, fun _ => zero_contains, fun _ => one_contains,
      fun _ => zero_contains, fun _ => zero_contains, fun _ => zero_contains⟩, rfl⟩, trivial⟩
  | neg a ia =>
    cases ha : fixedExprJet? n c a with
    | none => simp [fixedExprJet?, ha] at h
    | some da =>
      obtain rfl : _ = out := by simpa [fixedExprJet?, ha] using h
      obtain ⟨⟨ca, hca⟩, reg⟩ := ia ha
      exact ⟨⟨ca.negFixed, congrArg AD2.neg hca⟩, reg⟩
  | add a b ia ib =>
    cases ha : fixedExprJet? n c a with
    | none => simp [fixedExprJet?, ha] at h
    | some da =>
      cases hb : fixedExprJet? n c b with
      | none => simp [fixedExprJet?, ha, hb] at h
      | some db =>
        obtain rfl : _ = out := by simpa [fixedExprJet?, ha, hb] using h
        obtain ⟨⟨ca, hca⟩, rega⟩ := ia ha
        obtain ⟨⟨cb, hcb⟩, regb⟩ := ib hb
        exact ⟨⟨ca.addFixed cb, congrArg₂ AD2.add hca hcb⟩, rega, regb⟩
  | mul a b ia ib =>
    cases ha : fixedExprJet? n c a with
    | none => simp [fixedExprJet?, ha] at h
    | some da =>
      cases hb : fixedExprJet? n c b with
      | none => simp [fixedExprJet?, ha, hb] at h
      | some db =>
        obtain rfl : _ = out := by simpa [fixedExprJet?, ha, hb] using h
        obtain ⟨⟨ca, hca⟩, rega⟩ := ia ha
        obtain ⟨⟨cb, hcb⟩, regb⟩ := ib hb
        exact ⟨⟨ca.mulFixed cb, congrArg₂ AD2.mul hca hcb⟩, rega, regb⟩
  | inv a ia =>
    cases ha : fixedExprJet? n c a with
    | none => simp [fixedExprJet?, ha] at h
    | some da =>
      have hinv : da.inv? = some out := by simpa [fixedExprJet?, ha] using h
      obtain ⟨⟨ca, hca⟩, reg⟩ := ia ha
      have hh : ca.intervals.inv? = some out := hca ▸ hinv
      refine ⟨⟨ca.invFixed out hh, ca.invFixed_intervals out hh⟩, reg, ?_⟩
      rw [← jetOnLine_value a n₀ c₀ dn dc t]
      exact reciprocal_nonzero hh (ca.v ())

/-- The two successful fixed runs enclose the mathematical expression everywhere on the segment. -/
theorem fixedExpr_centered_contains (e : ExactExpr) (n₀ c₀ dn dc : ℝ)
    (nMid cMid nBox cBox nRange cRange : Interval) {mid full : AD2}
    (hmid : fixedExprJet? nMid cMid e = some mid) (hfull : fixedExprJet? nBox cBox e = some full)
    (hmn : (toRat nMid).Contains n₀) (hmc : (toRat cMid).Contains c₀)
    (hn : ∀ t ∈ Set.Icc (0:ℝ) 1, (toRat nBox).Contains (n₀ + t * dn))
    (hc : ∀ t ∈ Set.Icc (0:ℝ) 1, (toRat cBox).Contains (c₀ + t * dc))
    (hdn : (toRat nRange).Contains dn) (hdc : (toRat cRange).Contains dc) :
    (toRat (centeredRange full mid nRange cRange (Interval.sqr nRange)
      (Interval.sqr cRange) (Interval.mul nRange cRange))).Contains (e.eval (n₀ + dn) (c₀ + dc)) := by
  obtain ⟨⟨m, hm⟩, _⟩ := fixedExprJet_sound e n₀ c₀ dn dc 0 nMid cMid
    (by simpa using hmn) (by simpa using hmc) hmid
  have allJets (t : ℝ) (ht : t ∈ Set.Icc (0:ℝ) 1) :=
    fixedExprJet_sound e n₀ c₀ dn dc t nBox cBox (hn t ht) (hc t ht) hfull
  apply exactExpr_centeredRange_contains e n₀ c₀ dn dc mid full nRange cRange
      (fun t ht => (allJets t ht).2)
  · simpa only [← hm, sampled] using m.v ()
  · simpa only [← hm, sampled] using m.n ()
  · simpa only [← hm, sampled] using m.x ()
  · intro t ht
    obtain ⟨b, hb⟩ := (allJets t ⟨ht.1.le, ht.2.le⟩).1
    rw [← hb]
    exact ⟨b.nn (), b.nx (), b.xx ()⟩
  · exact hdn
  · exact hdc

def fixedCenteredExpr? (e : ExactExpr) (nBox cBox nMid cMid : Interval) : Option Interval := do
  let full ← fixedExprJet? nBox cBox e
  let mid ← fixedExprJet? nMid cMid e
  let dn := Interval.sub nBox nMid
  let dc := Interval.sub cBox cMid
  pure (centeredRange full mid dn dc (Interval.sqr dn) (Interval.sqr dc) (Interval.mul dn dc))

private theorem contains_segment {range : RatInterval} {a b t : ℝ} (ha : range.Contains a)
    (hb : range.Contains b) (ht : t ∈ Set.Icc (0:ℝ) 1) : range.Contains (a + t * (b-a)) := by
  constructor
  · nlinarith [mul_nonneg (sub_nonneg.mpr hb.1) ht.1,
      mul_nonneg (sub_nonneg.mpr ha.1) (sub_nonneg.mpr ht.2)]
  · nlinarith [mul_nonneg (sub_nonneg.mpr hb.2) ht.1,
      mul_nonneg (sub_nonneg.mpr ha.2) (sub_nonneg.mpr ht.2)]

/-- A successful centered run on the exact spline certifies its value on the entire input box. -/
theorem fixedCenteredExpr_contains (e : ExactExpr) {nBox cBox nMid cMid out : Interval}
    (h : fixedCenteredExpr? e nBox cBox nMid cMid = some out) {n₀ c₀ n c : ℝ}
    (hn₀ : (toRat nMid).Contains n₀) (hc₀ : (toRat cMid).Contains c₀)
    (hn₀box : (toRat nBox).Contains n₀) (hc₀box : (toRat cBox).Contains c₀)
    (hn : (toRat nBox).Contains n) (hc : (toRat cBox).Contains c) :
    (toRat out).Contains (e.eval n c) := by
  cases hfull : fixedExprJet? nBox cBox e with
  | none => simp [fixedCenteredExpr?, hfull] at h
  | some full =>
    cases hmid : fixedExprJet? nMid cMid e with
    | none => simp [fixedCenteredExpr?, hfull, hmid] at h
    | some mid =>
      obtain rfl : _ = out := by simpa [fixedCenteredExpr?, hfull, hmid] using h
      have hh := fixedExpr_centered_contains e n₀ c₀ (n - n₀) (c - c₀)
        nMid cMid nBox cBox (Interval.sub nBox nMid) (Interval.sub cBox cMid)
        hmid hfull hn₀ hc₀ (fun _ ht => contains_segment hn₀box hn ht)
        (fun _ ht => contains_segment hc₀box hc ht)
        (fixed_sub_sound hn hn₀) (fixed_sub_sound hc hc₀)
      rwa [show n₀ + (n - n₀) = n by ring, show c₀ + (c - c₀) = c by ring] at hh

open MPFIRowFormat

def midpointInsideB (box mid : Interval) : Bool :=
  decide ((toRat box).lower ≤ (toRat mid).lower ∧ (toRat mid).lower ≤ (toRat box).upper ∧
    (toRat mid).lower ≤ (toRat mid).upper)

private theorem midpointInside_sound {box mid : Interval} (h : midpointInsideB box mid = true) :
    (toRat mid).Contains (toRat mid).lower ∧ (toRat box).Contains (toRat mid).lower := by
  simp only [midpointInsideB, decide_eq_true_eq] at h
  exact ⟨⟨le_rfl, by exact_mod_cast h.2.2⟩, ⟨by exact_mod_cast h.1, by exact_mod_cast h.2.1⟩⟩

def exactExprFitsB (e : ExactExpr) (nBox cBox nMid cMid : Interval) (lo hi : Nat) : Bool :=
  supportedBinary64B lo && supportedBinary64B hi &&
    match fixedCenteredExpr? e nBox cBox nMid cMid with
    | none => false
    | some out => intervalFitsBitsB out lo hi

theorem exactExprFitsB_contains {e : ExactExpr} {nBox cBox nMid cMid : Interval} {lo hi : Nat}
    (h : exactExprFitsB e nBox cBox nMid cMid lo hi = true)
    (hn₀ : midpointInsideB nBox nMid = true) (hc₀ : midpointInsideB cBox cMid = true)
    {n c : ℝ} (hn : (toRat nBox).Contains n) (hc : (toRat cBox).Contains c) :
    (⟨binary64Rat lo, binary64Rat hi⟩ : RatInterval).Contains (e.eval n c) := by
  cases hout : fixedCenteredExpr? e nBox cBox nMid cMid with
  | none => simp [exactExprFitsB, hout] at h
  | some out =>
    simp only [exactExprFitsB, hout, Bool.and_eq_true, supportedBinary64B, decide_eq_true_eq] at h
    obtain ⟨hmn, hbn⟩ := midpointInside_sound hn₀
    obtain ⟨hmc, hbc⟩ := midpointInside_sound hc₀
    exact intervalFitsBitsB_contains h.1.1 h.1.2 h.2 (fixedCenteredExpr_contains e hout hmn hmc hbn hbc hn hc)

def exactProgramFitsB (p : ExactSplineProgram.ObservableExprs) (row : RawRow)
    (nBox cBox nMid cMid : Interval) : Bool :=
  let check := fun e => exactExprFitsB e nBox cBox nMid cMid
  midpointInsideB nBox nMid && (midpointInsideB cBox cMid &&
    (check p.residual row.residualLowerBits row.residualUpperBits &&
    (check p.invariantError row.invariantLowerBits row.invariantUpperBits &&
    (check p.h row.hLowerBits row.hUpperBits && (check p.hXi row.hXiLowerBits row.hXiUpperBits &&
    (check p.kRad row.kRadLowerBits row.kRadUpperBits && check p.kOrb row.kOrbLowerBits row.kOrbUpperBits))))))

/-- The Boolean certificate for a cell proves all six real bounds on the checked rectangle. -/
theorem exactProgramFitsB_encloses {p : ExactSplineProgram.ObservableExprs} {row : RawRow}
    {nBox cBox nMid cMid : Interval} (h : exactProgramFitsB p row nBox cBox nMid cMid = true)
    {point : FrozenAtlasPoint} (hn : (toRat nBox).Contains point.n)
    (hc : (toRat cBox).Contains point.coordinate) :
    row.toBox.Encloses ⟨p.observables⟩ point := by
  simp only [exactProgramFitsB, Bool.and_eq_true] at h
  obtain ⟨hn₀, hc₀, hr, hi, hh, hp, hk, ho⟩ := h
  exact ⟨exactExprFitsB_contains hr hn₀ hc₀ hn hc, exactExprFitsB_contains hi hn₀ hc₀ hn hc,
    exactExprFitsB_contains hh hn₀ hc₀ hn hc, exactExprFitsB_contains hp hn₀ hc₀ hn hc,
    exactExprFitsB_contains hk hn₀ hc₀ hn hc, exactExprFitsB_contains ho hn₀ hc₀ hn hc⟩

/-- The arithmetic witness is tied to both exact input intervals of its selector rectangle. -/
def ExactProgramCertificate (p : ExactSplineProgram.ObservableExprs) (row : RawRow)
    (domain : MPFIChart) : Prop :=
  ∃ nBox cBox nMid cMid, toRat nBox = domain.nRange ∧ toRat cBox = domain.coordinateRange ∧
    exactProgramFitsB p row nBox cBox nMid cMid = true

theorem ExactProgramCertificate.encloses {p : ExactSplineProgram.ObservableExprs}
    {row : RawRow} {domain : MPFIChart} (cert : ExactProgramCertificate p row domain)
    {point : FrozenAtlasPoint} (hn : domain.nRange.Contains point.n)
    (hc : domain.coordinateRange.Contains point.coordinate) :
    row.toBox.Encloses ⟨p.observables⟩ point := by
  obtain ⟨nBox, cBox, nMid, cMid, hnBox, hcBox, hfit⟩ := cert
  exact exactProgramFitsB_encloses hfit (hnBox ▸ hn) (hcBox ▸ hc)

end BryantVerification.MPFIKernel.MPFICompactCertificate
