import BryantVerification.ReconstructionPotential
import BryantVerification.CartesianPositive
import BryantVerification.BryantSolitonCapstone

/-!
# The constructive capstone: a Bryant soliton metric on all of `ℝⁿ`

Stage D8.  Everything built so far is joined into one theorem: for each
certified dimension the scalar solution of half I produces a metric

`g = A(|x|²)·δ + B(|x|²)·x xᵀ`,  `A(0) = 1`,  `A > 0`,  `A + |x|²B = 1`,

and a potential `F(|x|²)` with `Ric[g] + Hess_g F = 0` at **every** point of
`ℝⁿ`, the tip included.

The profile enters through the arclength substitution
`φ(t) = t·√(A(t²))`, `φ'(t) = √(h(ξ))`, `φ''(t) = φ(t)·p(ξ)` with
`ξ = t²·A(t²)` the reconstructed scalar variable.  The seven division-free
obligations of `soliton_everywhere_of_profileData` are then consequences of
exactly four relations: the two structural relations of the coefficient
`A` (`hR1`, `hR3` of stage D6) and the two normalisation relations
(`A + sB = 1` and its derivative).  The two warped residuals come from the
converse reduction, with the potential slope supplied by stage D7.

Two public forms are exported.  `exists_bryantCartesianSoliton_data` keeps
every witness: the profile `h, p` it starts from, the relation
`reconInv h t = t²·A(t²)` that defines `A` from the profile, the potential
slope, the fact that the metric is **not flat** (`A` is not identically
`1`), and that it is **curved**: at an axis point the tangential Ricci
component is nonzero.  The last fact comes from the soliton equation itself:
`Ric_aa = -Hess_aa F` there, and the axis Hessian is
`2·F₁(s)·√A(s)·√h(ξ)` by the closed form of the connection and the first
structural relation of `A`, while `F₁ ≠ 0` at the radius where `ξ = 1`
because the spherical identity makes `2s√A√h·F₁ = ξp + (n-2)(h-1) < 0`
(`p ≤ -10⁻⁶` and `h ≤ 1` there).  `exists_bryantCartesianSoliton` is the
metric-only projection kept for compatibility.
-/

namespace BryantVerification

open Set Filter CartesianChart

/-! ## The profile in the Cartesian variable -/

/-- The warp factor along the axis: `φ(t) = t·√(A(t²))`. -/
noncomputable def cartPhi (A : ℝ → ℝ) (t : ℝ) : ℝ := t * Real.sqrt (A (t * t))

/-- Its derivative: `φ'(t) = √(h(ξ))`. -/
noncomputable def cartPhi1 (h A : ℝ → ℝ) (t : ℝ) : ℝ :=
  Real.sqrt (h (t * t * A (t * t)))

/-- Its second derivative: `φ''(t) = φ(t)·p(ξ)`. -/
noncomputable def cartPhi2 (p A : ℝ → ℝ) (t : ℝ) : ℝ :=
  cartPhi A t * p (t * t * A (t * t))

/-- The potential slope along the axis. -/
noncomputable def cartf1 (F1 : ℝ → ℝ) (t : ℝ) : ℝ := 2 * t * F1 (t * t)

/-- Its derivative. -/
noncomputable def cartf2 (F1 F2 : ℝ → ℝ) (t : ℝ) : ℝ :=
  2 * F1 (t * t) + 4 * (t * t) * F2 (t * t)

/-! ## The derivative of the normalisation -/

lemma coefficientData_norm_deriv {A A1 A2 B B1 B2 : ℝ → ℝ}
    (hD : CoefficientData A A1 A2 B B1 B2) (s : ℝ) :
    A1 s + (B s + s * B1 s) = 0 := by
  have h1 : HasDerivAt (fun x => A x + x * B x) (A1 s + (1 * B s + s * B1 s)) s :=
    (hD.hAd s).add ((hasDerivAt_id' (x := s)).mul (hD.hBd s))
  have h2 : HasDerivAt (fun x : ℝ => A x + x * B x) 0 s := by
    have hcst : (fun x : ℝ => A x + x * B x) = fun _ => (1 : ℝ) := funext hD.hnorm
    rw [hcst]
    exact hasDerivAt_const s 1
  have h3 := h1.unique h2
  linear_combination h3

/-! ## The seven obligations -/

/-- **All seven profile obligations** of the coefficient package, from the two
structural relations of `A` and the two normalisation relations. -/
theorem cart_obligations {A A1 A2 B B1 B2 h p F1 F2 : ℝ → ℝ}
    (hD : CoefficientData A A1 A2 B B1 B2)
    (hApos : ∀ s, 0 < A s)
    (hhpos : ∀ s, 0 < s → 0 < h (s * A s))
    (hR1 : ∀ s, 0 < s → A s + s * A1 s
      = Real.sqrt (A s) * Real.sqrt (h (s * A s)))
    (hR3 : ∀ s, 0 < s → 2 * s ^ 2 * A2 s
      = s * A s * p (s * A s) + h (s * A s)
        - 5 * Real.sqrt (A s) * Real.sqrt (h (s * A s)) + 4 * A s)
    (t : ℝ) (ht : t ≠ 0) :
    t ^ 2 * cartPhi A t * A1 (t * t) = (t * cartPhi1 h A t - cartPhi A t) * A (t * t)
    ∧ t ^ 3 * (B (t * t) - A1 (t * t)) = t - cartPhi A t * cartPhi1 h A t
    ∧ t ^ 5 * cartPhi A t * (A (t * t) * B1 (t * t) - 2 * A1 (t * t) * B (t * t))
        = (-(2 * t ^ 2 * cartPhi1 h A t) + t * cartPhi A t
            + cartPhi A t ^ 2 * cartPhi1 h A t) * A (t * t)
    ∧ 2 * t ^ 4 * cartPhi A t ^ 2 * (A2 (t * t) * A (t * t) - A1 (t * t) * A1 (t * t))
        = (t ^ 2 * cartPhi A t * cartPhi2 p A t - t ^ 2 * cartPhi1 h A t ^ 2
            - t * cartPhi A t * cartPhi1 h A t + 2 * cartPhi A t ^ 2) * A (t * t) ^ 2
    ∧ 2 * t ^ 5 * (B1 (t * t) - A2 (t * t))
        = -(t * (cartPhi A t * cartPhi2 p A t + cartPhi1 h A t ^ 2 + 2))
          + 3 * cartPhi A t * cartPhi1 h A t
    ∧ 2 * t * F1 (t * t) = cartf1 F1 t
    ∧ 4 * t ^ 3 * F2 (t * t) = t * cartf2 F1 F2 t - cartf1 F1 t := by
  have hs : 0 < t * t := mul_self_pos.mpr ht
  have hAs := hApos (t * t)
  have hhs := hhpos (t * t) hs
  have h1 := hR1 (t * t) hs
  have h3 := hR3 (t * t) hs
  have hn1 := hD.hnorm (t * t)
  have hn2 := coefficientData_norm_deriv hD (t * t)
  unfold cartPhi2 cartPhi cartPhi1 cartf1 cartf2
  set av := Real.sqrt (A (t * t)) with havdef
  set sh := Real.sqrt (h (t * t * A (t * t))) with hshdef
  set pv := p (t * t * A (t * t)) with hpvdef
  have hav : av ^ 2 = A (t * t) := by
    rw [havdef]; exact Real.sq_sqrt hAs.le
  have hsh : sh ^ 2 = h (t * t * A (t * t)) := by
    rw [hshdef]; exact Real.sq_sqrt hhs.le
  rw [← hsh, ← hav] at h3
  rw [← hav] at h1 hn1 ⊢
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · linear_combination (av * t) * h1
  · linear_combination (-t) * h1 + t * hn1
  · linear_combination (-(av * t ^ 2 * (2 * B (t * t) * t ^ 2 + av ^ 2))) * h1
      + (av ^ 2 * t ^ 2 * (av - 2 * sh)) * hn1 + (av ^ 3 * t ^ 4) * hn2
  · linear_combination
      (-(2 * av ^ 2 * t ^ 2 * (A1 (t * t) * t ^ 2 - av ^ 2 + av * sh))) * h1
      + (av ^ 4 * t ^ 2) * h3
  · linear_combination (-2 * t) * h1 + (-t) * h3 + (-2 * t) * hn1 + (2 * t ^ 3) * hn2
  · ring
  · ring

/-! ## The two scalar identities behind the residuals -/

variable {h p : ℝ → ℝ}

/-- The spherical identity, in the Cartesian variable. -/
lemma core_f1 {n : ℝ} {A F1 : ℝ → ℝ}
    (hc : ContinuousOn h (Ici 0)) (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    (hAΞ : ∀ t, 0 < t → reconInv h t = t ^ 2 * A (t ^ 2))
    (hslope : ∀ t, 0 < t → 2 * t * F1 (t * t) = reconSlope n h p t)
    {s : ℝ} (hs : 0 < s) :
    2 * s * Real.sqrt (A s) * Real.sqrt (h (s * A s)) * F1 s
      = s * A s * p (s * A s) + (n - 2) * (h (s * A s) - 1) := by
  obtain ⟨r, hrpos, rfl⟩ : ∃ r, 0 < r ∧ s = r ^ 2 :=
    ⟨Real.sqrt s, Real.sqrt_pos.mpr hs, (Real.sq_sqrt hs.le).symm⟩
  have hΞ : reconInv h r = r ^ 2 * A (r ^ 2) := hAΞ r hrpos
  have hξpos : 0 < reconInv h r := reconInv_pos hc hpos htail hrpos
  have hhpos : 0 < h (reconInv h r) := hpos _ hξpos.le
  have hrA : r * Real.sqrt (A (r ^ 2)) = Real.sqrt (reconInv h r) := by
    rw [hΞ, Real.sqrt_mul (sq_nonneg r), Real.sqrt_sq hrpos.le]
  have hsl : 2 * r * F1 (r ^ 2) = reconSlope n h p r := by
    have hx := hslope r hrpos
    rwa [← pow_two r] at hx
  have hqw : Real.sqrt (reconInv h r) * Real.sqrt (h (reconInv h r)) ≠ 0 := by
    have h1 := Real.sqrt_pos.mpr hξpos
    have h2 := Real.sqrt_pos.mpr hhpos
    positivity
  have hsl2 : 2 * r * F1 (r ^ 2)
      * (2 * (Real.sqrt (reconInv h r) * Real.sqrt (h (reconInv h r))))
      = 2 * (reconInv h r * p (reconInv h r)
          + (n - 2) * (h (reconInv h r) - 1)) := by
    rw [hsl]
    unfold reconSlope reconXd
    rw [Real.sqrt_mul hξpos.le]
    field_simp
  rw [← hΞ]
  linear_combination (1 / 2) * hsl2
    + (2 * r * F1 (r ^ 2) * Real.sqrt (h (reconInv h r))) * hrA

/-- The radial identity, in the Cartesian variable. -/
lemma core_f2 {n : ℝ} {A F1 F2 : ℝ → ℝ}
    (hc : ContinuousOn h (Ici 0)) (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    (hq : ∀ ξ, 0 < ξ → ∃ q : ℝ, HasDerivAt p q ξ ∧ familyResidual n ξ (h ξ) (p ξ) q = 0)
    (hAΞ : ∀ t, 0 < t → reconInv h t = t ^ 2 * A (t ^ 2))
    (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    (hslope : ∀ t, 0 < t → 2 * t * F1 (t * t) = reconSlope n h p t)
    {s : ℝ} (hs : 0 < s) :
    2 * F1 s + 4 * s * F2 s = (n - 1) * p (s * A s) := by
  obtain ⟨r, hrpos, rfl⟩ : ∃ r, 0 < r ∧ s = r ^ 2 :=
    ⟨Real.sqrt s, Real.sqrt_pos.mpr hs, (Real.sq_sqrt hs.le).symm⟩
  have hin : HasDerivAt (fun t : ℝ => t * t) (1 * r + r * 1) r :=
    (hasDerivAt_id' (x := r)).mul (hasDerivAt_id' (x := r))
  have hcomp : HasDerivAt (fun t : ℝ => F1 (t * t)) (F2 (r * r) * (1 * r + r * 1)) r :=
    HasDerivAt.comp (h := fun t : ℝ => t * t) r (hF1d (r * r)) hin
  have hG : HasDerivAt (fun t : ℝ => 2 * t * F1 (t * t))
      (2 * F1 (r * r) + 4 * (r * r) * F2 (r * r)) r := by
    have hprod := (((hasDerivAt_id' (x := r)).const_mul 2).mul hcomp)
    refine hprod.congr_deriv ?_
    ring
  have hSl : HasDerivAt (reconSlope n h p) ((n - 1) * p (reconInv h r)) r :=
    reconSlope_hasDerivAt hc hpos htail hpd hq hrpos
  have hev : (fun t : ℝ => 2 * t * F1 (t * t)) =ᶠ[nhds r] reconSlope n h p := by
    filter_upwards [Ioi_mem_nhds hrpos] with x hx
    exact hslope x hx
  have hΞeq : reconInv h r = r ^ 2 * A (r ^ 2) := hAΞ r hrpos
  have hres := hG.unique (hSl.congr_of_eventuallyEq hev)
  rw [hΞeq] at hres
  rwa [← pow_two r] at hres

/-! ## The two residuals -/

theorem cart_residuals {n : ℝ} {A F1 F2 : ℝ → ℝ}
    (hApos : ∀ s, 0 < A s) (hhpos : ∀ s, 0 < s → 0 < h (s * A s))
    (hcore1 : ∀ s, 0 < s → 2 * s * Real.sqrt (A s) * Real.sqrt (h (s * A s)) * F1 s
      = s * A s * p (s * A s) + (n - 2) * (h (s * A s) - 1))
    (hcore2 : ∀ s, 0 < s → 2 * F1 s + 4 * s * F2 s = (n - 1) * p (s * A s))
    (t : ℝ) (ht : t ≠ 0) :
    warpedRadialResidual n (cartPhi A t) (cartPhi2 p A t) (cartf2 F1 F2 t) = 0
    ∧ warpedSphericalResidual n (cartPhi A t) (cartPhi1 h A t) (cartPhi2 p A t)
        (cartf1 F1 t) = 0 := by
  have hs : 0 < t * t := mul_self_pos.mpr ht
  refine residuals_of_scalarData (dh := p (t * t * A (t * t))) rfl ?_ ?_
  · have hc1 := hcore1 (t * t) hs
    have hav : Real.sqrt (A (t * t)) ^ 2 = A (t * t) := Real.sq_sqrt (hApos _).le
    have hsh : Real.sqrt (h (t * t * A (t * t))) ^ 2 = h (t * t * A (t * t)) :=
      Real.sq_sqrt (hhpos (t * t) hs).le
    unfold cartPhi cartPhi1 cartf1
    linear_combination hc1 - t ^ 2 * p (t * t * A (t * t)) * hav
      - (n - 2) * hsh
  · unfold cartf2
    exact hcore2 (t * t) hs

/-! ## The capstone, with every witness kept -/

/-- **A Bryant soliton metric on all of `ℝⁿ`, from the scalar solution, with
the profile it is built from.**

For every kernel-certified dimension there is a verified normalized scalar
profile `h, p` and a rotationally symmetric metric in the global Cartesian
chart whose coefficient `A` is *defined* by that profile through the
arclength inverse (`reconInv h t = t²·A(t²)`), whose potential slope `F1` is
the reconstructed slope, which is regular at the tip (`A 0 = 1`, so
`g(0) = δ`), positive definite, **not flat** (`A` is not identically `1`),
which satisfies the steady gradient Ricci soliton equation at every point of
`ℝⁿ`, and whose Ricci tensor does not vanish: some diagonal component is
nonzero at some point. -/
theorem exists_bryantCartesianSoliton_data {N : ℕ} (z : Fin N)
    (hN : SupportedBryantDimension (N : ℝ)) :
    ∃ h p A B Fp F1 : ℝ → ℝ,
      NormalizedBryantProfile (N : ℝ) h p ∧
      (∀ t, 0 < t → reconInv h t = t ^ 2 * A (t ^ 2)) ∧
      (∀ s, HasDerivAt Fp (F1 s) s) ∧
      (∀ t, 0 < t → 2 * t * F1 (t * t) = reconSlope (N : ℝ) h p t) ∧
      A 0 = 1 ∧ (∀ s, 0 < A s) ∧ Continuous A ∧ Continuous B ∧
      (∀ s, A s + s * B s = 1) ∧
      (∃ s, A s ≠ 1) ∧
      (∀ x v : Fin N → ℝ, v ≠ 0 →
        0 < ∑ i, ∑ j, gCart A B x i j * v i * v j) ∧
      (∀ (x : Fin N → ℝ) (σ ν : Fin N),
        ricci (gCart A B) (ginvCart A B) x σ ν
          + hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x σ ν = 0) ∧
      ∃ (x : Fin N → ℝ) (σ : Fin N), ricci (gCart A B) (ginvCart A B) x σ σ ≠ 0 := by
  have hn3 : (3 : ℝ) ≤ (N : ℝ) := by
    rcases hN with hh | hh | hh | hh <;> rw [hh] <;> norm_num
  have hn6 : (N : ℝ) ≤ 6 := by
    rcases hN with hh | hh | hh | hh <;> rw [hh] <;> norm_num
  obtain ⟨h, p, hprof⟩ := verifiedNormalizedBryantProfile_of_supportedDimension hN
  have hcomp := hprof
  obtain ⟨hh0, -, -, ⟨δ, hδ, hgerm⟩, hcont, hpd, hqex, hsign, hh0lim, -, htail,
    -, -, hpbound⟩ := hcomp
  have hpos : ∀ η, 0 ≤ η → 0 < h η := by
    intro η hη
    rcases eq_or_lt_of_le hη with hzero | hη'
    · rw [← hzero, hh0]; norm_num
    · exact (hsign η hη').1
  have hpc : ∀ ξ, 0 < ξ → ContinuousAt p ξ := fun ξ hξ =>
    (hqex ξ hξ).choose_spec.1.continuousAt
  have hgerm' : ∀ ξ ∈ Icc (0 : ℝ) δ, h ξ = tipProfile (N : ℝ) ξ := hgerm
  obtain ⟨A, A1, A2, B, B1, B2, hD, hApos, hAan, hA0, hAΞ, hR1, hR3⟩ :=
    exists_coefficientData_of_profile hn3 hn6 hcont hpos htail hpd hpc hδ hgerm'
  obtain ⟨Fp, F1, F2, hFp, hF1d, hF2c, hslope⟩ :=
    exists_potential_of_profile hn3 hn6 hcont hpos htail hpd hpc hqex hδ hgerm'
      hAan hApos hAΞ
  have hhpos : ∀ s, 0 < s → 0 < h (s * A s) := fun s hs =>
    hpos _ (le_of_lt (mul_pos hs (hApos s)))
  have hAcont : Continuous A :=
    continuous_iff_continuousAt.mpr fun s => (hD.hAd s).continuousAt
  have hBcont : Continuous B :=
    continuous_iff_continuousAt.mpr fun s => (hD.hBd s).continuousAt
  -- non-flatness: a constant coefficient `A ≡ 1` would force `h ≡ 1` on the
  -- positive ray through the first structural relation, against the tail
  -- `h → 0`.
  have hnonflat : ∃ s, A s ≠ 1 := by
    by_contra hall
    push Not at hall
    have hA1 : ∀ s, A1 s = 0 := fun s => by
      have h1 : HasDerivAt A (A1 s) s := hD.hAd s
      have h2 : HasDerivAt A 0 s := by
        have hc : A = fun _ => (1 : ℝ) := funext hall
        rw [hc]
        exact hasDerivAt_const s (1 : ℝ)
      exact h1.unique h2
    have hh1 : ∀ s, 0 < s → h s = 1 := fun s hs => by
      have hr := hR1 s hs
      rw [hall s, hA1 s] at hr
      simp only [mul_zero, add_zero, Real.sqrt_one, one_mul, mul_one] at hr
      have hnn : 0 ≤ h s := (hpos s hs.le).le
      calc h s = Real.sqrt (h s) ^ 2 := (Real.sq_sqrt hnn).symm
        _ = 1 := by rw [← hr]; norm_num
    have hlim1 : Tendsto h atTop (nhds 1) := by
      refine tendsto_const_nhds.congr' ?_
      filter_upwards [Filter.eventually_gt_atTop 0] with ξ hξ
      exact (hh1 ξ hξ).symm
    exact one_ne_zero (tendsto_nhds_unique hlim1 hh0lim)
  -- the soliton equation at every point
  have hsol : ∀ (x : Fin N → ℝ) (σ ν : Fin N),
      ricci (gCart A B) (ginvCart A B) x σ ν
        + hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x σ ν = 0 := by
    intro x σ ν
    refine soliton_everywhere_of_profileData (φf := cartPhi A) (φ1f := cartPhi1 h A)
      (φ2f := cartPhi2 p A) (f1f := cartf1 F1) (f2f := cartf2 F1 F2)
      z hD hFp hF1d hF2c ?_ ?_ ?_ x σ ν
    · intro t ht
      unfold cartPhi
      exact mul_ne_zero ht (ne_of_gt (Real.sqrt_pos.mpr (hApos _)))
    · exact fun t ht => cart_obligations hD hApos hhpos hR1 hR3 t ht
    · intro t ht
      exact cart_residuals hApos hhpos
        (fun s hs => core_f1 hcont hpos htail hAΞ hslope hs)
        (fun s hs => core_f2 hcont hpos htail hpd hqex hAΞ hF1d hslope hs) t ht
  -- curvature: at the axis point of radius `r₀` (where `ξ = 1`) the
  -- tangential Ricci component equals `-2·F₁·√A·√h ≠ 0`.
  have hcurv : ∃ (x : Fin N → ℝ) (σ : Fin N),
      ricci (gCart A B) (ginvCart A B) x σ σ ≠ 0 := by
    have hN2 : 2 ≤ N := by
      rcases hN with hh | hh | hh | hh <;> (norm_cast at hh; omega)
    have : Nontrivial (Fin N) := Fin.nontrivial_iff_two_le.mpr hN2
    obtain ⟨a, haz⟩ := exists_ne z
    have hΓ : ClosedForm (N := N) (gCart A B) (ginvCart A B)
        (coeffP A A1) (coeffQ B A1) (coeffR A A1 B B1) :=
      fun y k i j => christoffel_gCart hD.hAd hD.hBd hD.hAne hD.hnorm
        (fun s => coeffP_rel hD s) (fun s => coeffQ_rel s) (fun s => coeffR_rel hD s) y k i j
    -- the radius at which the reconstructed variable equals `1`
    have hr₀ : 0 < reconRadius h 1 := by
      have hmono := reconRadius_strictMonoOn hcont hpos (Set.mem_Ici.mpr le_rfl)
        (Set.mem_Ici.mpr zero_le_one) zero_lt_one
      rwa [reconRadius_zero] at hmono
    set r₀ := reconRadius h 1 with hr₀def
    have hinv : reconInv h r₀ = 1 := reconInv_reconRadius hcont hpos zero_le_one
    have hΞ := hAΞ r₀ hr₀
    rw [pow_two] at hΞ
    have hs₀ : 0 < r₀ * r₀ := mul_pos hr₀ hr₀
    have hsA : r₀ * r₀ * A (r₀ * r₀) = 1 := by
      rw [← hΞ]
      exact hinv
    -- `h ≤ 1` on the ray, since `p ≤ 0`
    have hanti : AntitoneOn h (Ici 0) := by
      refine antitoneOn_of_hasDerivWithinAt_nonpos (f' := p) (convex_Ici 0) hcont ?_ ?_
      · intro ξ hξ
        rw [interior_Ici] at hξ
        exact (hpd ξ hξ).hasDerivWithinAt
      · intro ξ hξ
        rw [interior_Ici] at hξ
        exact (hsign ξ hξ).2.1
    have hh1 : h 1 ≤ 1 := by
      have hle := hanti (Set.mem_Ici.mpr le_rfl) (Set.mem_Ici.mpr zero_le_one) zero_le_one
      rwa [hh0] at hle
    have hp1 : p 1 ≤ -(1 / 1000000 : ℝ) := hpbound 1 ⟨by norm_num, by norm_num⟩
    -- `F₁ ≠ 0` there, by the spherical identity
    have hcore := core_f1 hcont hpos htail hAΞ hslope hs₀
    rw [hsA] at hcore
    have hF1 : F1 (r₀ * r₀) ≠ 0 := by
      intro hzero
      rw [hzero, mul_zero] at hcore
      have h2 : (0 : ℝ) ≤ (N : ℝ) - 2 := by linarith
      have h3 : (0 : ℝ) ≤ 1 - h 1 := by linarith
      nlinarith [mul_nonneg h2 h3, hcore, hp1]
    -- the axis Hessian
    have hR1s := hR1 (r₀ * r₀) hs₀
    rw [hsA] at hR1s
    have hnorm_s := hD.hnorm (r₀ * r₀)
    have hhess : hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) (axisPt z r₀) a a
        = 2 * F1 (r₀ * r₀) * (Real.sqrt (A (r₀ * r₀)) * Real.sqrt (h 1)) := by
      rw [hess_axis_aa hΓ hFp hF1d haz r₀]
      simp only [coeffQ]
      rw [← hR1s]
      linear_combination (-(2 * F1 (r₀ * r₀))) * hnorm_s
    have hhne : hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) (axisPt z r₀) a a ≠ 0 := by
      rw [hhess]
      have h1 : 0 < Real.sqrt (A (r₀ * r₀)) := Real.sqrt_pos.mpr (hApos _)
      have h2 : 0 < Real.sqrt (h 1) := Real.sqrt_pos.mpr (hpos 1 zero_le_one)
      exact mul_ne_zero (mul_ne_zero two_ne_zero hF1) (mul_ne_zero h1.ne' h2.ne')
    refine ⟨axisPt z r₀, a, fun hric => hhne ?_⟩
    have hpt := hsol (axisPt z r₀) a a
    rw [hric, zero_add] at hpt
    exact hpt
  exact ⟨h, p, A, B, Fp, F1, hprof, hAΞ, hFp, hslope, hA0, hApos, hAcont, hBcont,
    hD.hnorm, hnonflat, fun x v hv => gCart_posdef hApos hD.hnorm x v hv, hsol, hcurv⟩

/-! ## The metric-only projection -/

/-- **A Bryant soliton metric on all of `ℝⁿ`, from the scalar solution.**

The metric-only projection of `exists_bryantCartesianSoliton_data`, kept for
compatibility: it forgets the profile, the reconstruction relations,
non-flatness and curvature, and is therefore also satisfied by flat space. -/
theorem exists_bryantCartesianSoliton {N : ℕ} (z : Fin N)
    (hN : SupportedBryantDimension (N : ℝ)) :
    ∃ A B Fp : ℝ → ℝ,
      A 0 = 1 ∧ (∀ s, 0 < A s) ∧ Continuous A ∧ Continuous B ∧
      (∀ s, A s + s * B s = 1) ∧
      (∀ x v : Fin N → ℝ, v ≠ 0 →
        0 < ∑ i, ∑ j, gCart A B x i j * v i * v j) ∧
      ∀ (x : Fin N → ℝ) (σ ν : Fin N),
        ricci (gCart A B) (ginvCart A B) x σ ν
          + hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x σ ν = 0 := by
  obtain ⟨h, p, A, B, Fp, F1, -, -, -, -, hA0, hApos, hAc, hBc, hnorm, -, hposdef, heq, -⟩ :=
    exists_bryantCartesianSoliton_data z hN
  exact ⟨A, B, Fp, hA0, hApos, hAc, hBc, hnorm, hposdef, heq⟩

/-! ## The four certified dimensions -/

theorem bryantCartesianSoliton_dim3 :
    ∃ A B Fp : ℝ → ℝ,
      A 0 = 1 ∧ (∀ s, 0 < A s) ∧ Continuous A ∧ Continuous B ∧
      (∀ s, A s + s * B s = 1) ∧
      (∀ x v : Fin 3 → ℝ, v ≠ 0 →
        0 < ∑ i, ∑ j, gCart A B x i j * v i * v j) ∧
      ∀ (x : Fin 3 → ℝ) (σ ν : Fin 3),
        ricci (gCart A B) (ginvCart A B) x σ ν
          + hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x σ ν = 0 :=
  exists_bryantCartesianSoliton ⟨0, by norm_num⟩ (Or.inl (by norm_num))

theorem bryantCartesianSoliton_dim4 :
    ∃ A B Fp : ℝ → ℝ,
      A 0 = 1 ∧ (∀ s, 0 < A s) ∧ Continuous A ∧ Continuous B ∧
      (∀ s, A s + s * B s = 1) ∧
      (∀ x v : Fin 4 → ℝ, v ≠ 0 →
        0 < ∑ i, ∑ j, gCart A B x i j * v i * v j) ∧
      ∀ (x : Fin 4 → ℝ) (σ ν : Fin 4),
        ricci (gCart A B) (ginvCart A B) x σ ν
          + hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x σ ν = 0 :=
  exists_bryantCartesianSoliton ⟨0, by norm_num⟩ (Or.inr (Or.inl (by norm_num)))

theorem bryantCartesianSoliton_dim5 :
    ∃ A B Fp : ℝ → ℝ,
      A 0 = 1 ∧ (∀ s, 0 < A s) ∧ Continuous A ∧ Continuous B ∧
      (∀ s, A s + s * B s = 1) ∧
      (∀ x v : Fin 5 → ℝ, v ≠ 0 →
        0 < ∑ i, ∑ j, gCart A B x i j * v i * v j) ∧
      ∀ (x : Fin 5 → ℝ) (σ ν : Fin 5),
        ricci (gCart A B) (ginvCart A B) x σ ν
          + hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x σ ν = 0 :=
  exists_bryantCartesianSoliton ⟨0, by norm_num⟩ (Or.inr (Or.inr (Or.inl (by norm_num))))

theorem bryantCartesianSoliton_dim6 :
    ∃ A B Fp : ℝ → ℝ,
      A 0 = 1 ∧ (∀ s, 0 < A s) ∧ Continuous A ∧ Continuous B ∧
      (∀ s, A s + s * B s = 1) ∧
      (∀ x v : Fin 6 → ℝ, v ≠ 0 →
        0 < ∑ i, ∑ j, gCart A B x i j * v i * v j) ∧
      ∀ (x : Fin 6 → ℝ) (σ ν : Fin 6),
        ricci (gCart A B) (ginvCart A B) x σ ν
          + hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x σ ν = 0 :=
  exists_bryantCartesianSoliton ⟨0, by norm_num⟩ (Or.inr (Or.inr (Or.inr (by norm_num))))

end BryantVerification
