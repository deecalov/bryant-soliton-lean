import Mathlib

/-!
# Three general analytic bricks for the tip reconstruction

Mathlib supplies the analytic inverse function theorem
(`AnalyticAt.analyticAt_localInverse`) and division of an analytic function by
its vanishing point (`dslope` together with `has_fpower_series_dslope_fslope`),
but three small pieces of the tip argument are missing.  They are proved here
without any Bryant-specific content.

* `analyticAt_sqrt` — the real square root is analytic at every positive
  point: it agrees near `a > 0` with the analytic local inverse of the square
  map at `√a`.

* `analyticAt_zero_of_hasDerivAt_analyticAt` — a primitive of a function
  analytic at `0` is analytic at `0`.  The integrated power series is summed
  through `FormalMultilinearSeries.ofScalars`; its sum has the original
  series as derivative (through `derivSeries` and `derivSeries_coeff_one`),
  so the primitive differs from it by a constant on a ball.

* `exists_analyticAt_comp_sq_of_even` — an even function analytic at `0` is
  an analytic function of the square.  Evenness kills the odd coefficients
  (by uniqueness of one-dimensional power series against the composition
  with `-1`), and the surviving ones are resummed in the variable `w²`.

All statements are at the point `0`, which is the only point where they are
used: the tip of the soliton.
-/

namespace BryantVerification

open Filter FormalMultilinearSeries

/-! ## The square root is analytic at positive points -/

/-- **`√` is analytic at every positive point.**  Near `a > 0` it agrees with
the analytic local inverse of `x ↦ x²` at `√a`. -/
theorem analyticAt_sqrt {a : ℝ} (ha : 0 < a) : AnalyticAt ℝ Real.sqrt a := by
  have hs : 0 < Real.sqrt a := Real.sqrt_pos.mpr ha
  have hsq : AnalyticAt ℝ (fun x : ℝ => x ^ 2) (Real.sqrt a) := analyticAt_id.pow 2
  have hpt : Real.sqrt a ^ 2 = a := Real.sq_sqrt ha.le
  have hd2 : deriv (fun x : ℝ => x ^ 2) (Real.sqrt a) = 2 * Real.sqrt a := by
    rw [(hasDerivAt_pow 2 (Real.sqrt a)).deriv]
    norm_num
  have hdne : deriv (fun x : ℝ => x ^ 2) (Real.sqrt a) ≠ 0 := by
    rw [hd2]; positivity
  have hloc := hsq.analyticAt_localInverse hdne
  simp only [hpt] at hloc
  have hcont : ContinuousAt (hsq.hasStrictDerivAt.localInverse _ _ _ hdne) a := by
    have h1 := hsq.hasStrictDerivAt.to_localInverse (hf' := hdne)
    have h2 := h1.hasDerivAt.continuousAt
    simpa [hpt] using h2
  have hval : hsq.hasStrictDerivAt.localInverse _ _ _ hdne a = Real.sqrt a := by
    have h := (hsq.hasStrictDerivAt.eventually_left_inverse (hf' := hdne)).self_of_nhds
    simpa [hpt] using h
  have hri := hsq.hasStrictDerivAt.eventually_right_inverse (hf' := hdne)
  rw [hpt] at hri
  have hpos : ∀ᶠ y in nhds a, 0 < hsq.hasStrictDerivAt.localInverse _ _ _ hdne y := by
    have hmem : Set.Ioi (0:ℝ) ∈ nhds (hsq.hasStrictDerivAt.localInverse _ _ _ hdne a) := by
      rw [hval]; exact Ioi_mem_nhds hs
    exact hcont.eventually_mem hmem
  refine hloc.congr ?_
  filter_upwards [hri, hpos] with y h1 h2
  conv_rhs => rw [← h1]
  rw [Real.sqrt_sq h2.le]

/-! ## A primitive of an analytic function is analytic -/

/-- **The primitive brick.**  If `F` is analytic at `0` and `G` has derivative
`F x` at every `x` near `0`, then `G` is analytic at `0`.  The integrated
series is summed with `ofScalars`; its sum has the original series as
derivative, so `G` differs from the sum by a constant on a small ball. -/
theorem analyticAt_zero_of_hasDerivAt_analyticAt {F G : ℝ → ℝ}
    (hF : AnalyticAt ℝ F 0)
    (hG : ∀ᶠ x in nhds (0:ℝ), HasDerivAt G (F x) x) :
    AnalyticAt ℝ G 0 := by
  obtain ⟨p, hp⟩ := hF
  rw [hasFPowerSeriesAt_iff] at hp
  simp only [zero_add] at hp
  -- the integrated coefficients
  set c : ℕ → ℝ := fun n => Nat.rec (G 0) (fun k _ => p.coeff k / ((k : ℝ) + 1)) n
    with hcdef
  have hcs : ∀ k : ℕ, c (k + 1) = p.coeff k / ((k : ℝ) + 1) := fun k => rfl
  set q := FormalMultilinearSeries.ofScalars ℝ c with hqdef
  -- a radius where both the sums of `p` and the derivative of `G` live
  obtain ⟨ε, hε, hball⟩ := Metric.eventually_nhds_iff.mp (hp.and hG)
  have hε2 : (0:ℝ) < ε / 2 := by linarith
  have htd : dist (ε / 2 : ℝ) (0:ℝ) < ε := by
    rw [Real.dist_eq, sub_zero, abs_of_pos hε2]; linarith
  -- summability of the integrated coefficients against `(ε/2)^n`
  have hsum0 : Summable (fun n => (ε / 2) ^ n • p.coeff n) := (hball htd).1.summable
  have hnorm : Summable (fun n => ‖p.coeff n‖ * (ε / 2) ^ n) := by
    refine (summable_abs_iff.mpr hsum0).congr fun n => ?_
    rw [smul_eq_mul, abs_mul, abs_pow, abs_of_pos hε2, Real.norm_eq_abs]
    ring
  have hcnorm : Summable (fun n => ‖c n‖ * (ε / 2) ^ n) := by
    rw [← summable_nat_add_iff 1]
    refine Summable.of_nonneg_of_le (fun n => by positivity) (fun n => ?_)
      (hnorm.mul_left (ε / 2))
    rw [hcs n, Real.norm_eq_abs, abs_div,
      abs_of_pos (by positivity : (0:ℝ) < (n : ℝ) + 1)]
    have h1 : |p.coeff n| / ((n : ℝ) + 1) ≤ |p.coeff n| :=
      div_le_self (abs_nonneg _) (by linarith [Nat.cast_nonneg (α := ℝ) n])
    calc |p.coeff n| / ((n : ℝ) + 1) * (ε / 2) ^ (n + 1)
        = |p.coeff n| / ((n : ℝ) + 1) * ((ε / 2) ^ n * (ε / 2)) := by
          rw [pow_succ]
      _ ≤ |p.coeff n| * ((ε / 2) ^ n * (ε / 2)) :=
          mul_le_mul_of_nonneg_right h1 (by positivity)
      _ = ε / 2 * (‖p.coeff n‖ * (ε / 2) ^ n) := by
          rw [Real.norm_eq_abs]; ring
  have hrad : ((ε / 2).toNNReal : ENNReal) ≤ q.radius := by
    apply q.le_radius_of_summable_norm
    simp_rw [hqdef, FormalMultilinearSeries.ofScalars_norm,
      Real.coe_toNNReal (ε / 2) hε2.le]
    exact hcnorm
  have hradpos : 0 < q.radius := by
    refine lt_of_lt_of_le ?_ hrad
    rw [ENNReal.coe_pos, Real.toNNReal_pos]
    exact hε2
  -- the sum of the integrated series and its derivative
  have hS : HasFPowerSeriesOnBall q.sum q 0 q.radius :=
    q.hasFPowerSeriesOnBall hradpos
  have hd : HasFPowerSeriesOnBall (fderiv ℝ q.sum) q.derivSeries 0 q.radius :=
    hS.fderiv
  have happ := (ContinuousLinearMap.apply ℝ ℝ (1:ℝ)).comp_hasFPowerSeriesOnBall hd
  have happat := happ.hasFPowerSeriesAt
  rw [hasFPowerSeriesAt_iff] at happat
  simp only [zero_add] at happat
  -- the composed series has exactly the original coefficients
  have hco : ∀ n, ((ContinuousLinearMap.apply ℝ ℝ (1:ℝ)).compFormalMultilinearSeries
      q.derivSeries).coeff n = p.coeff n := by
    intro n
    have e1 : ((ContinuousLinearMap.apply ℝ ℝ (1:ℝ)).compFormalMultilinearSeries
        q.derivSeries).coeff n = q.derivSeries.coeff n 1 := rfl
    rw [e1, FormalMultilinearSeries.derivSeries_coeff_one]
    have e2 : q.coeff (n + 1) = c (n + 1) := by
      rw [hqdef]; exact FormalMultilinearSeries.coeff_ofScalars
    rw [e2, hcs n, nsmul_eq_mul]
    have hne : ((n : ℝ) + 1) ≠ 0 := by positivity
    push_cast
    field_simp
  -- hence the derivative of the sum is `F` near `0`
  have hkey : ∀ᶠ z in nhds (0:ℝ), fderiv ℝ q.sum z 1 = F z := by
    filter_upwards [happat, hp] with z h1 h2
    simp only [Function.comp_apply, ContinuousLinearMap.apply_apply, hco] at h1
    exact h1.unique h2
  have hSdiff : ∀ᶠ z in nhds (0:ℝ), HasDerivAt q.sum (F z) z := by
    filter_upwards [hkey,
      Metric.isOpen_eball.eventually_mem (Metric.mem_eball_self hradpos)] with z h1 h2
    have hz : AnalyticAt ℝ q.sum z := hS.analyticAt_of_mem h2
    have h3 := hz.differentiableAt.hasDerivAt
    rwa [show deriv q.sum z = F z from h1] at h3
  -- `G` and the sum differ by a constant on a small ball
  obtain ⟨δ, hδ, hδball⟩ := Metric.eventually_nhds_iff.mp (hG.and hSdiff)
  have hconst : ∀ y, dist y (0:ℝ) < δ → G y - q.sum y = G 0 - q.sum 0 := by
    intro y hy
    have hdiff : DifferentiableOn ℝ (fun z => G z - q.sum z)
        (Metric.ball (0:ℝ) δ) := by
      intro z hz
      have h := hδball (Metric.mem_ball.mp hz)
      exact ((h.1.sub h.2).differentiableAt).differentiableWithinAt
    have hzero : ∀ z ∈ Metric.ball (0:ℝ) δ,
        fderivWithin ℝ (fun z => G z - q.sum z) (Metric.ball (0:ℝ) δ) z = 0 := by
      intro z hz
      have h := hδball (Metric.mem_ball.mp hz)
      have hD : HasDerivAt (fun z => G z - q.sum z) 0 z := by
        have h' := h.1.sub h.2
        rw [sub_self] at h'
        exact h'
      have hF := hasDerivAt_iff_hasFDerivAt.mp hD
      rw [fderivWithin_of_isOpen Metric.isOpen_ball hz, HasFDerivAt.fderiv hF]
      ext
      simp
    exact (convex_ball (0:ℝ) δ).is_const_of_fderivWithin_eq_zero hdiff hzero
      (Metric.mem_ball.mpr hy) (Metric.mem_ball_self hδ)
  have hev : ∀ᶠ y in nhds (0:ℝ), q.sum y + (G 0 - q.sum 0) = G y := by
    filter_upwards [Metric.ball_mem_nhds (0:ℝ) hδ] with y hy
    have h := hconst y (Metric.mem_ball.mp hy)
    linarith
  exact (hS.analyticAt.add analyticAt_const).congr hev

/-! ## An even analytic function is an analytic function of the square -/

/-- **The even-compression brick.**  An even function analytic at `0` is an
analytic function of `w²`.  Uniqueness of one-dimensional power series kills
the odd coefficients; the even ones are resummed in the compressed
variable. -/
theorem exists_analyticAt_comp_sq_of_even {f : ℝ → ℝ}
    (hf : AnalyticAt ℝ f 0)
    (heven : ∀ᶠ w in nhds (0:ℝ), f (-w) = f w) :
    ∃ g : ℝ → ℝ, AnalyticAt ℝ g 0 ∧ ∀ᶠ w in nhds (0:ℝ), f w = g (w ^ 2) := by
  obtain ⟨p, hpat⟩ := hf
  -- the composition with `-1` has the sign-alternated series …
  have h0 : (-(ContinuousLinearMap.id ℝ ℝ)) (0:ℝ) = 0 := by simp
  have hneg : HasFPowerSeriesAt (f ∘ (-(ContinuousLinearMap.id ℝ ℝ)))
      (p.compContinuousLinearMap (-(ContinuousLinearMap.id ℝ ℝ))) 0 :=
    HasFPowerSeriesAt.compContinuousLinearMap (by rw [h0]; exact hpat)
  -- … and evenness makes it a series for `f` itself, so the two series agree
  have hfeq : (f ∘ (-(ContinuousLinearMap.id ℝ ℝ))) =ᶠ[nhds (0:ℝ)] f := by
    filter_upwards [heven] with w hw
    simpa using hw
  have hpeq : p.compContinuousLinearMap (-(ContinuousLinearMap.id ℝ ℝ)) = p :=
    (hneg.congr hfeq).eq_formalMultilinearSeries hpat
  -- the odd coefficients vanish
  have hodd : ∀ n : ℕ, Odd n → p.coeff n = 0 := by
    intro n hn
    have h2 : (p.compContinuousLinearMap (-(ContinuousLinearMap.id ℝ ℝ))).coeff n
        = (-1 : ℝ) ^ n • p.coeff n := by
      have e : (⇑(-(ContinuousLinearMap.id ℝ ℝ)) ∘ (1 : Fin n → ℝ))
          = fun _ : Fin n => (-1 : ℝ) := by
        funext i; simp
      show (p.compContinuousLinearMap (-(ContinuousLinearMap.id ℝ ℝ))) n 1 = _
      rw [FormalMultilinearSeries.compContinuousLinearMap_apply, e]
      exact FormalMultilinearSeries.apply_eq_pow_smul_coeff
    rw [hpeq, hn.neg_one_pow, neg_smul, one_smul] at h2
    linarith [h2]
  -- the eventual sums of `p`
  rw [hasFPowerSeriesAt_iff] at hpat
  simp only [zero_add] at hpat
  obtain ⟨ε, hε, hball⟩ := Metric.eventually_nhds_iff.mp hpat
  have hε2 : (0:ℝ) < ε / 2 := by linarith
  have htd : dist (ε / 2 : ℝ) (0:ℝ) < ε := by
    rw [Real.dist_eq, sub_zero, abs_of_pos hε2]; linarith
  -- the compressed series and its radius
  set c : ℕ → ℝ := fun j => p.coeff (2 * j) with hcdef
  set q := FormalMultilinearSeries.ofScalars ℝ c with hqdef
  have hnorm : Summable (fun n => ‖p.coeff n‖ * (ε / 2) ^ n) := by
    refine (summable_abs_iff.mpr (hball htd).summable).congr fun n => ?_
    rw [smul_eq_mul, abs_mul, abs_pow, abs_of_pos hε2, Real.norm_eq_abs]
    ring
  have hcnorm : Summable (fun j => ‖c j‖ * ((ε / 2) ^ 2) ^ j) := by
    have hinj : Function.Injective (fun j : ℕ => 2 * j) := fun a b hab => by
      dsimp only at hab; omega
    refine (hnorm.comp_injective hinj).congr fun j => ?_
    simp only [Function.comp_apply, hcdef]
    rw [← pow_mul]
  have hrad : (((ε / 2) ^ 2).toNNReal : ENNReal) ≤ q.radius := by
    apply q.le_radius_of_summable_norm
    simp_rw [hqdef, FormalMultilinearSeries.ofScalars_norm,
      Real.coe_toNNReal ((ε / 2) ^ 2) (by positivity : (0:ℝ) ≤ (ε / 2) ^ 2)]
    exact hcnorm
  have hradpos : 0 < q.radius := by
    refine lt_of_lt_of_le ?_ hrad
    rw [ENNReal.coe_pos, Real.toNNReal_pos]
    positivity
  have hq : HasFPowerSeriesOnBall q.sum q 0 q.radius :=
    q.hasFPowerSeriesOnBall hradpos
  have hqat := hq.hasFPowerSeriesAt
  have hqsum := hqat
  rw [hasFPowerSeriesAt_iff] at hqsum
  simp only [zero_add] at hqsum
  -- pull the eventual sum of the compressed series back through `w ↦ w²`
  have hsq0 : Tendsto (fun w : ℝ => w ^ 2) (nhds 0) (nhds 0) := by
    have h := (continuous_pow 2).tendsto (0:ℝ)
    simpa using h
  have hqev : ∀ᶠ w in nhds (0:ℝ),
      HasSum (fun j => (w ^ 2) ^ j • q.coeff j) (q.sum (w ^ 2)) :=
    hsq0.eventually hqsum
  refine ⟨q.sum, hqat.analyticAt, ?_⟩
  filter_upwards [hpat, hqev] with w h1 h2
  -- reindex the sum of `p` along the even integers
  have hvanish : ∀ n ∉ Set.range (fun j : ℕ => 2 * j),
      (fun n => w ^ n • p.coeff n) n = 0 := by
    intro n hn
    have hno : Odd n := by
      rcases Nat.even_or_odd n with he | ho
      · obtain ⟨k, hk⟩ := he
        exact absurd ⟨k, by dsimp only; omega⟩ hn
      · exact ho
    show w ^ n • p.coeff n = 0
    rw [hodd n hno, smul_zero]
  have hinj : Function.Injective (fun j : ℕ => 2 * j) := fun a b hab => by
      dsimp only at hab; omega
  have h1' : HasSum ((fun n => w ^ n • p.coeff n) ∘ fun j : ℕ => 2 * j) (f w) :=
    (hinj.hasSum_iff hvanish).mpr h1
  have hfe : ((fun n => w ^ n • p.coeff n) ∘ fun j : ℕ => 2 * j)
      = fun j => (w ^ 2) ^ j • q.coeff j := by
    funext j
    simp only [Function.comp_apply, hqdef, FormalMultilinearSeries.coeff_ofScalars,
      hcdef]
    rw [← pow_mul]
  rw [hfe] at h1'
  exact h1'.unique h2

end BryantVerification
