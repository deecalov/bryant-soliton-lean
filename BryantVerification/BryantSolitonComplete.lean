import BryantVerification.BryantSolitonMetric
import BryantVerification.CartesianDistance
import BryantVerification.BryantProfileUniqueness

/-!
# The verified Bryant soliton, as one object

`BryantSolitonData N` packages everything the project proves about the
Bryant soliton in dimension `N` **without forgetting where it came from**:

* the verified normalized scalar profile `h, p` of half I
  (`NormalizedBryantProfile`), from the analytic tip germ through the
  certified chain to the cigar tail, with the second-order equation;
* the chart coefficient `A`, *defined* by the profile through the arclength
  inverse (`reconInv h t = t²·A(t²)`), and the potential slope `F1`, which is
  the reconstructed slope of the spherical equation;
* the metric `g = A(|x|²)δ + B(|x|²)xxᵀ` with potential `Fp(|x|²)`: regular
  at the tip, positive definite, in arclength gauge, solving the steady
  gradient Ricci soliton equation at every point of `ℝⁿ`
  (`BryantCartesianSolitonMetric`);
* **non-flatness**: `A` is not identically `1`, so the object is not
  Euclidean space, and **curvature**: some diagonal Ricci component is
  nonzero at some point;
* the Riemannian distance `cartPathInf A B` of that metric: the distance
  axioms, finiteness, separation, the radial lower bound, and completeness.

The profile is moreover unique on the whole ray
(`BryantSolitonData.profile_unique`): any continuous physical solution of the
second-order Bryant equation with `u 0 = 1` is `d.h`.

The earlier public predicate `BryantCartesianSolitonMetric` records only the
metric and is also satisfied by flat space; this structure is the statement
that pins the object down.  `flat_not_bryantSolitonData` is the kernel-level
negative control: flat data can never be a `BryantSolitonData`.

`BryantSpace N d` is `ℝⁿ` carrying that distance as an `EMetricSpace`
instance, which is complete.  It is a type synonym rather than an instance on
`Fin N → ℝ`, whose fibers already carry the sup-norm structure.
-/

namespace BryantVerification

open Set Filter CartesianChart
open scoped ENNReal Topology

/-- Everything the project proves about the Bryant soliton in dimension `N`,
tied to the profile it is built from. -/
structure BryantSolitonData (N : ℕ) where
  /-- The verified scalar profile of half I. -/
  h : ℝ → ℝ
  /-- Its derivative on the positive ray. -/
  p : ℝ → ℝ
  /-- The tangential coefficient of the chart metric. -/
  A : ℝ → ℝ
  /-- The radial correction of the chart metric. -/
  B : ℝ → ℝ
  /-- The potential, as a function of `|x|²`. -/
  Fp : ℝ → ℝ
  /-- The derivative of the potential. -/
  F1 : ℝ → ℝ
  /-- `h, p` is the verified normalized Bryant profile. -/
  profile : NormalizedBryantProfile (N : ℝ) h p
  /-- `A` is defined by the profile through the arclength inverse. -/
  radius : ∀ t, 0 < t → reconInv h t = t ^ 2 * A (t ^ 2)
  /-- `Fp` is a primitive of `F1`. -/
  potential : ∀ s, HasDerivAt Fp (F1 s) s
  /-- `F1` is the reconstructed potential slope of the spherical equation. -/
  slope : ∀ t, 0 < t → 2 * t * F1 (t * t) = reconSlope (N : ℝ) h p t
  contA : Continuous A
  contB : Continuous B
  /-- Regularity at the tip, positivity, the arclength gauge, positive
  definiteness, the soliton equation everywhere, and the radial length
  bound. -/
  metric : BryantCartesianSolitonMetric N A B Fp
  /-- The metric is not flat. -/
  nonflat : ∃ s, A s ≠ 1
  /-- The metric is curved: some diagonal Ricci component is nonzero. -/
  curved : ∃ (x : Fin N → ℝ) (σ : Fin N), ricci (gCart A B) (ginvCart A B) x σ σ ≠ 0
  dist_self : ∀ x : Fin N → ℝ, cartPathInf A B x x = 0
  dist_comm : ∀ x y : Fin N → ℝ, cartPathInf A B x y = cartPathInf A B y x
  dist_triangle : ∀ x y z : Fin N → ℝ,
    cartPathInf A B x z ≤ cartPathInf A B x y + cartPathInf A B y z
  /-- The radial coordinate is arclength: the distance dominates the
  increment of the Euclidean radius. -/
  dist_radial : ∀ x y : Fin N → ℝ,
    ENNReal.ofReal (Real.sqrt (CartesianChart.sq y) - Real.sqrt (CartesianChart.sq x))
      ≤ cartPathInf A B x y
  dist_ne_top : ∀ x y : Fin N → ℝ, cartPathInf A B x y ≠ ⊤
  dist_eq_zero : ∀ x y : Fin N → ℝ, cartPathInf A B x y = 0 → x = y
  /-- Every Cauchy sequence for the Riemannian distance converges. -/
  complete : ∀ u : ℕ → (Fin N → ℝ),
    (∀ ε : ℝ, 0 < ε → ∃ K, ∀ m ≥ K, ∀ n ≥ K,
      cartPathInf A B (u m) (u n) < ENNReal.ofReal ε) →
    ∃ x, ∀ ε : ℝ, 0 < ε → ∃ K, ∀ n ≥ K,
      cartPathInf A B (u n) x < ENNReal.ofReal ε

/-- **The verified Bryant soliton exists in every certified dimension.** -/
theorem exists_bryantSolitonData {N : ℕ} (z : Fin N)
    (hN : SupportedBryantDimension (N : ℝ)) :
    Nonempty (BryantSolitonData N) := by
  obtain ⟨h, p, A, B, Fp, F1, hprof, hrad, hFp, hslope, hA0, hApos, hAc, hBc, hnorm,
    hnonflat, hposdef, heq, hcurv⟩ := exists_bryantCartesianSoliton_data z hN
  have hmetric : BryantCartesianSolitonMetric N A B Fp :=
    ⟨hA0, hApos, hnorm, hposdef, heq,
      fun γ V a b hab hd hV => curve_length_ge_radial_increment hApos hnorm hAc hBc hab hd hV⟩
  obtain ⟨d1, d2, d3, d4, d5, d6, d7⟩ := cartPathInf_package (N := N) hApos hnorm hAc hBc
  exact ⟨{
    h := h
    p := p
    A := A
    B := B
    Fp := Fp
    F1 := F1
    profile := hprof
    radius := hrad
    potential := hFp
    slope := hslope
    contA := hAc
    contB := hBc
    metric := hmetric
    nonflat := hnonflat
    curved := hcurv
    dist_self := d1
    dist_comm := d2
    dist_triangle := d3
    dist_radial := d4
    dist_ne_top := d5
    dist_eq_zero := d6
    complete := d7 }⟩

theorem bryantSolitonData_dim3 : Nonempty (BryantSolitonData 3) :=
  exists_bryantSolitonData ⟨0, by norm_num⟩ (Or.inl (by norm_num))

theorem bryantSolitonData_dim4 : Nonempty (BryantSolitonData 4) :=
  exists_bryantSolitonData ⟨0, by norm_num⟩ (Or.inr (Or.inl (by norm_num)))

theorem bryantSolitonData_dim5 : Nonempty (BryantSolitonData 5) :=
  exists_bryantSolitonData ⟨0, by norm_num⟩ (Or.inr (Or.inr (Or.inl (by norm_num))))

theorem bryantSolitonData_dim6 : Nonempty (BryantSolitonData 6) :=
  exists_bryantSolitonData ⟨0, by norm_num⟩ (Or.inr (Or.inr (Or.inr (by norm_num))))

/-- **Negative control, in the kernel**: flat data is never a verified Bryant
soliton. -/
theorem flat_not_bryantSolitonData {N : ℕ} (d : BryantSolitonData N) :
    ¬ ∀ s, d.A s = 1 := fun hflat =>
  let ⟨s, hs⟩ := d.nonflat
  hs (hflat s)

/-- **The Ricci tensor of a verified soliton never vanishes identically.** -/
theorem BryantSolitonData.ricci_ne_zero {N : ℕ} (d : BryantSolitonData N) :
    ¬ ∀ (x : Fin N → ℝ) (σ : Fin N), ricci (gCart d.A d.B) (ginvCart d.A d.B) x σ σ = 0 :=
  fun hflat =>
    let ⟨x, σ, hx⟩ := d.curved
    hx (hflat x σ)

/-- **Uniqueness of the profile on the whole ray.**  Any continuous `u` with
`u 0 = 1` that solves the second-order Bryant equation on `(0, ∞)` and stays
physical there is the profile of `d`, with slope `d.p`. -/
theorem BryantSolitonData.profile_unique {N : ℕ} (d : BryantSolitonData N)
    {u v : ℝ → ℝ} (huc : ContinuousOn u (Ici 0))
    (hud : ∀ ξ, 0 < ξ → HasDerivAt u (v ξ) ξ)
    (huq : ∀ ξ, 0 < ξ → ∃ q : ℝ,
      HasDerivAt v q ξ ∧ familyResidual (N : ℝ) ξ (u ξ) (v ξ) q = 0)
    (huphys : ∀ ξ, 0 < ξ →
      0 < u ξ ∧ v ξ ≤ 0 ∧ bryantFirstIntegral (N : ℝ) ξ (u ξ) (v ξ) = 1)
    (hu0 : u 0 = 1) :
    (∀ ξ, 0 ≤ ξ → u ξ = d.h ξ) ∧ (∀ ξ, 0 < ξ → v ξ = d.p ξ) :=
  NormalizedBryantProfile.unique_on_Ici d.profile huc hud huq huphys hu0

/-! ## `ℝⁿ` with the Riemannian distance of a verified soliton -/

/-- `ℝⁿ` carrying the Riemannian distance of the verified soliton `d`.  A type
synonym: `Fin N → ℝ` itself already carries the sup-norm structure. -/
def BryantSpace (N : ℕ) (_d : BryantSolitonData N) : Type := Fin N → ℝ

namespace BryantSpace

variable {N : ℕ} {d : BryantSolitonData N}

/-- The underlying point of `ℝⁿ`. -/
def toPoint (x : BryantSpace N d) : Fin N → ℝ := x

/-- A point of `ℝⁿ`, viewed in the soliton space. -/
def ofPoint (x : Fin N → ℝ) : BryantSpace N d := x

noncomputable instance instEMetricSpace : EMetricSpace (BryantSpace N d) where
  edist x y := cartPathInf d.A d.B x.toPoint y.toPoint
  edist_self x := d.dist_self x.toPoint
  edist_comm x y := d.dist_comm x.toPoint y.toPoint
  edist_triangle x y z := d.dist_triangle x.toPoint y.toPoint z.toPoint
  eq_of_edist_eq_zero := fun {x y} hxy => d.dist_eq_zero x.toPoint y.toPoint hxy

theorem edist_eq (x y : BryantSpace N d) :
    edist x y = cartPathInf d.A d.B x.toPoint y.toPoint := rfl

lemma exists_ofReal_le {ε : ℝ≥0∞} (hε : 0 < ε) :
    ∃ r : ℝ, 0 < r ∧ ENNReal.ofReal r ≤ ε := by
  by_cases htop : ε = ⊤
  · exact ⟨1, one_pos, by rw [htop]; exact le_top⟩
  · exact ⟨ε.toReal, ENNReal.toReal_pos hε.ne' htop, by rw [ENNReal.ofReal_toReal htop]⟩

/-- **The soliton space is complete.** -/
instance instCompleteSpace : CompleteSpace (BryantSpace N d) := by
  refine EMetric.complete_of_cauchySeq_tendsto fun u hu => ?_
  rw [EMetric.cauchySeq_iff] at hu
  have hcau : ∀ ε : ℝ, 0 < ε → ∃ K, ∀ m ≥ K, ∀ n ≥ K,
      cartPathInf d.A d.B (u m).toPoint (u n).toPoint < ENNReal.ofReal ε := by
    intro ε hε
    obtain ⟨K, hK⟩ := hu (ENNReal.ofReal ε) (ENNReal.ofReal_pos.mpr hε)
    exact ⟨K, fun m hm n hn => hK m hm n hn⟩
  obtain ⟨x, hx⟩ := d.complete (fun n => (u n).toPoint) hcau
  refine ⟨ofPoint x, ?_⟩
  rw [EMetric.tendsto_atTop]
  intro ε hε
  obtain ⟨r, hr, hrε⟩ := exists_ofReal_le hε
  obtain ⟨K, hK⟩ := hx r hr
  exact ⟨K, fun n hn => lt_of_lt_of_le (hK n hn) hrε⟩

end BryantSpace

end BryantVerification
