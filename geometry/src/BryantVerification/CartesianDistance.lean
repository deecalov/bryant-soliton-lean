import BryantVerification.CartesianPathLength

/-!
# The Riemannian distance of the chart, and its completeness

With the bridge and the dictionary in place, the two comparisons with the
Euclidean metric are proved by hand:

* **below**, `riemannianEDist x y ≥ |x| − |y|`, because the radial coordinate
  is arclength.  Any competing path is `C¹` on the whole line by
  `exists_lt_locally_constant_of_riemannianEDist_lt`, so the length bound of
  `CartesianComplete` applies verbatim;
* **above**, `riemannianEDist x y ≤ √M · |y − x|` along the straight segment,
  where `M` bounds `max 1 A` on the segment.

Completeness follows: a Cauchy sequence is bounded below by the first
comparison, hence Euclidean-bounded, hence has a Euclidean-convergent
subsequence by Heine–Borel; the second comparison turns that into
convergence for the Riemannian distance, and a Cauchy sequence with a
convergent subsequence converges.
-/

namespace BryantVerification
namespace CartesianChart

open Set Finset Bundle MeasureTheory Filter
open scoped Manifold ENNReal Topology

variable {N : ℕ} {A B : ℝ → ℝ}

section Dist

variable [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)]

/-! ## Velocity data of a globally `C¹` path -/

omit [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)] in
lemma hasDerivAt_of_contDiff {γ : ℝ → (Fin N → ℝ)} (hγ : ContDiff ℝ 1 γ) (t : ℝ)
    (i : Fin N) : HasDerivAt (fun u => γ u i) (deriv γ t i) t := by
  have hD : HasDerivAt γ (deriv γ t) t :=
    (hγ.differentiable one_ne_zero t).hasDerivAt
  exact (hasDerivAt_pi.mp hD) i

omit [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)] in
lemma continuous_velocity {γ : ℝ → (Fin N → ℝ)} (hγ : ContDiff ℝ 1 γ) (i : Fin N) :
    Continuous (fun t => deriv γ t i) :=
  (continuous_apply i).comp (hγ.continuous_deriv le_rfl)

/-! ## The lower comparison -/

/-- **The radial lower bound for the Riemannian distance.** -/
theorem ofReal_radial_le_riemannianEDist (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B)
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w)
    (x y : Fin N → ℝ) :
    ENNReal.ofReal (Real.sqrt (sq y) - Real.sqrt (sq x))
      ≤ Manifold.riemannianEDist 𝓘(ℝ, Fin N → ℝ) x y := by
  by_contra hcon
  push Not at hcon
  obtain ⟨γ, hγa, hγb, hsm, hlt, -, -⟩ :=
    Manifold.exists_lt_locally_constant_of_riemannianEDist_lt hcon zero_lt_one
  have hcd : ContDiff ℝ 1 γ := contMDiff_iff_contDiff.mp hsm
  set V : ℝ → (Fin N → ℝ) := fun t => deriv γ t with hV
  have hd : ∀ t ∈ Icc (0:ℝ) 1, ∀ i, HasDerivAt (fun u => γ u i) (V t i) t :=
    fun t _ i => hasDerivAt_of_contDiff hcd t i
  have hVc : ∀ i, ContinuousOn (fun t => V t i) (Icc (0:ℝ) 1) :=
    fun i => (continuous_velocity hcd i).continuousOn
  have hγc : ∀ i, ContinuousOn (fun t => γ t i) (Icc (0:ℝ) 1) := fun i t ht =>
    ((hd t ht i).continuousAt).continuousWithinAt
  have hspeed : ContinuousOn (cartSpeed A B γ V) (Icc (0:ℝ) 1) :=
    continuousOn_curveSpeed hAc hBc hγc hVc
  have hlen := curve_length_ge_radial_increment hApos hnorm hAc hBc
    (zero_le_one : (0:ℝ) ≤ 1) hd hVc
  rw [hγa, hγb] at hlen
  have hdict := pathELength_eq_ofReal_integral hinner (zero_lt_one : (0:ℝ) < 1) hd hspeed
  rw [hdict] at hlt
  have hge : ENNReal.ofReal (Real.sqrt (sq y) - Real.sqrt (sq x))
      ≤ ENNReal.ofReal (∫ t in (0:ℝ)..1, cartSpeed A B γ V t) :=
    ENNReal.ofReal_le_ofReal hlen
  exact absurd hlt (not_lt.mpr hge)

/-! ## The upper comparison along a segment -/

/-- The straight segment from `x` to `y`. -/
noncomputable def seg (x y : Fin N → ℝ) (t : ℝ) : Fin N → ℝ := x + t • (y - x)

omit [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)] in
lemma seg_zero (x y : Fin N → ℝ) : seg x y 0 = x := by simp [seg]

omit [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)] in
lemma seg_one (x y : Fin N → ℝ) : seg x y 1 = y := by simp [seg]

omit [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)] in
lemma hasDerivAt_seg (x y : Fin N → ℝ) (t : ℝ) (i : Fin N) :
    HasDerivAt (fun u => seg x y u i) ((y - x) i) t := by
  have h : HasDerivAt (fun u : ℝ => x i + u * (y - x) i) ((y - x) i) t := by
    simpa using ((hasDerivAt_id' (x := t)).mul_const ((y - x) i)).const_add (x i)
  exact h.congr_deriv rfl

omit [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)] in
lemma contDiff_seg (x y : Fin N → ℝ) : ContDiff ℝ 1 (seg x y) := by
  unfold seg
  fun_prop

omit [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)] in
/-- The segment between two points of a ball stays in the ball. -/
lemma seg_mem_closedBall {x y : Fin N → ℝ} {R : ℝ}
    (hx : x ∈ Metric.closedBall (0 : Fin N → ℝ) R)
    (hy : y ∈ Metric.closedBall (0 : Fin N → ℝ) R) {t : ℝ} (ht : t ∈ Icc (0:ℝ) 1) :
    seg x y t ∈ Metric.closedBall (0 : Fin N → ℝ) R := by
  have hcv := (convex_closedBall (0 : Fin N → ℝ) R) hx hy
    (by linarith [ht.2] : (0:ℝ) ≤ 1 - t) ht.1 (by ring)
  have he : (1 - t) • x + t • y = seg x y t := by
    unfold seg
    module
  rwa [he] at hcv

/-- **The upper comparison.**  Along the straight segment, the Riemannian
distance is at most `√M` times the Euclidean one. -/
theorem riemannianEDist_le_segment (_hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B)
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w)
    (x y : Fin N → ℝ) {M : ℝ} (hM0 : 0 ≤ M)
    (hMbd : ∀ t ∈ Icc (0:ℝ) 1, max 1 (A (sq (seg x y t))) ≤ M) :
    Manifold.riemannianEDist 𝓘(ℝ, Fin N → ℝ) x y
      ≤ ENNReal.ofReal (Real.sqrt M * Real.sqrt (sq (y - x))) := by
  set V : ℝ → (Fin N → ℝ) := fun _ => y - x with hVdef
  have hd : ∀ t ∈ Icc (0:ℝ) 1, ∀ i, HasDerivAt (fun u => seg x y u i) (V t i) t :=
    fun t _ i => hasDerivAt_seg x y t i
  have hVc : ∀ i, ContinuousOn (fun t => V t i) (Icc (0:ℝ) 1) :=
    fun i => continuousOn_const
  have hγc : ∀ i, ContinuousOn (fun t => seg x y t i) (Icc (0:ℝ) 1) := fun i t ht =>
    ((hd t ht i).continuousAt).continuousWithinAt
  have hspeed : ContinuousOn (cartSpeed A B (seg x y) V) (Icc (0:ℝ) 1) :=
    continuousOn_curveSpeed hAc hBc hγc hVc
  -- the length of the segment
  have hle : Manifold.riemannianEDist 𝓘(ℝ, Fin N → ℝ) x y
      ≤ Manifold.pathELength 𝓘(ℝ, Fin N → ℝ) (seg x y) 0 1 := by
    refine Manifold.riemannianEDist_le_pathELength ?_ (seg_zero x y) (seg_one x y)
      zero_le_one
    exact (contMDiff_iff_contDiff.mpr (contDiff_seg x y)).contMDiffOn
  refine le_trans hle ?_
  rw [pathELength_eq_ofReal_integral hinner (zero_lt_one : (0:ℝ) < 1) hd hspeed]
  refine ENNReal.ofReal_le_ofReal ?_
  -- the pointwise bound on the speed
  have hpt : ∀ t ∈ Icc (0:ℝ) 1,
      cartSpeed A B (seg x y) V t ≤ Real.sqrt M * Real.sqrt (sq (y - x)) := by
    intro t ht
    have hup := (gCart_quadratic_bounds hnorm (seg x y t) (V t)).2
    have hbd : ∑ i, ∑ j, gCart A B (seg x y t) i j * V t i * V t j
        ≤ M * sq (y - x) := by
      refine le_trans hup ?_
      exact mul_le_mul_of_nonneg_right (hMbd t ht) (sq_nonneg' _)
    unfold cartSpeed
    rw [← Real.sqrt_mul hM0]
    exact Real.sqrt_le_sqrt hbd
  have hconst : IntervalIntegrable
      (fun _ : ℝ => Real.sqrt M * Real.sqrt (sq (y - x))) volume 0 1 :=
    intervalIntegrable_const
  have hsint : IntervalIntegrable (cartSpeed A B (seg x y) V) volume 0 1 := by
    refine ContinuousOn.intervalIntegrable ?_
    rw [uIcc_of_le (zero_le_one : (0:ℝ) ≤ 1)]
    exact hspeed
  have hmono := intervalIntegral.integral_mono_on
    (zero_le_one : (0:ℝ) ≤ 1) hsint hconst hpt
  rw [intervalIntegral.integral_const] at hmono
  simpa using hmono

/-! ## Completeness -/

omit [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)] in
lemma continuous_sq : Continuous (fun z : Fin N → ℝ => sq z) := by
  unfold sq
  fun_prop

omit [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)] in
/-- A uniform bound for the tangential eigenvalue on a ball. -/
lemma exists_ball_bound (hAc : Continuous A) (R : ℝ) :
    ∃ M : ℝ, 1 ≤ M ∧ ∀ z ∈ Metric.closedBall (0 : Fin N → ℝ) R,
      max 1 (A (sq z)) ≤ M := by
  rcases lt_or_ge R 0 with hR | hR
  · refine ⟨1, le_rfl, fun z hz => ?_⟩
    rw [Metric.closedBall_eq_empty.mpr hR] at hz
    simp at hz
  · have hcomp : IsCompact (Metric.closedBall (0 : Fin N → ℝ) R) :=
      isCompact_closedBall _ _
    have hne : (Metric.closedBall (0 : Fin N → ℝ) R).Nonempty := ⟨0, by simpa using hR⟩
    have hcont : ContinuousOn (fun z : Fin N → ℝ => max 1 (A (sq z)))
        (Metric.closedBall 0 R) :=
      (continuous_const.max (hAc.comp continuous_sq)).continuousOn
    obtain ⟨z₀, _, hmax⟩ := hcomp.exists_isMaxOn hne hcont
    exact ⟨max 1 (A (sq z₀)), le_max_left _ _, fun z hz => hmax hz⟩

/-- **The Riemannian distance of the chart is complete.**  Stated for
sequences, so that no metric-space instance has to be installed on `ℝⁿ`. -/
theorem riemannianEDist_complete (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B)
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w)
    (u : ℕ → (Fin N → ℝ))
    (hcau : ∀ ε : ℝ, 0 < ε → ∃ K, ∀ m ≥ K, ∀ n ≥ K,
      Manifold.riemannianEDist 𝓘(ℝ, Fin N → ℝ) (u m) (u n) < ENNReal.ofReal ε) :
    ∃ x : Fin N → ℝ, ∀ ε : ℝ, 0 < ε → ∃ K, ∀ n ≥ K,
      Manifold.riemannianEDist 𝓘(ℝ, Fin N → ℝ) (u n) x < ENNReal.ofReal ε := by
  -- the tail is bounded, by the radial lower bound
  obtain ⟨K₀, hK₀⟩ := hcau 1 one_pos
  set R := Real.sqrt (sq (u K₀)) + 1 with hR
  have hball : ∀ k : ℕ, u (K₀ + k) ∈ Metric.closedBall (0 : Fin N → ℝ) R := by
    intro k
    have h1 := ofReal_radial_le_riemannianEDist hApos hnorm hAc hBc hinner
      (u K₀) (u (K₀ + k))
    have h2 := hK₀ K₀ le_rfl (K₀ + k) (Nat.le_add_right _ _)
    have h4 : Real.sqrt (sq (u (K₀ + k))) - Real.sqrt (sq (u K₀)) < 1 := by
      by_contra hc
      push Not at hc
      exact absurd (lt_of_le_of_lt h1 h2) (not_lt.mpr (ENNReal.ofReal_le_ofReal hc))
    have h5 : ‖u (K₀ + k)‖ ≤ R := by
      have := norm_le_sqrt_sq (u (K₀ + k))
      rw [hR]
      linarith
    simpa using h5
  -- a convergent subsequence
  obtain ⟨x, hxmem, φ, hφ, hconv⟩ :=
    (isCompact_closedBall (0 : Fin N → ℝ) R).tendsto_subseq hball
  obtain ⟨M, hM1, hMbd⟩ := exists_ball_bound (N := N) hAc R
  refine ⟨x, fun ε hε => ?_⟩
  -- the subsequence converges for the Riemannian distance too
  have hupper : ∀ k : ℕ,
      Manifold.riemannianEDist 𝓘(ℝ, Fin N → ℝ) (u (K₀ + φ k)) x
        ≤ ENNReal.ofReal (Real.sqrt M * Real.sqrt (sq (x - u (K₀ + φ k)))) := by
    intro k
    refine riemannianEDist_le_segment hApos hnorm hAc hBc hinner _ _
      (le_trans zero_le_one hM1) ?_
    intro t ht
    exact hMbd _ (seg_mem_closedBall (hball (φ k)) hxmem ht)
  have hto0 : Filter.Tendsto
      (fun k => Real.sqrt M * Real.sqrt (sq (x - u (K₀ + φ k)))) atTop (nhds 0) := by
    have h1 : Filter.Tendsto (fun k => x - u (K₀ + φ k)) atTop (nhds 0) := by
      have := hconv.const_sub x
      simpa using this
    have h2 : Filter.Tendsto (fun k => Real.sqrt (sq (x - u (K₀ + φ k))))
        atTop (nhds 0) := by
      have hc : Continuous (fun z : Fin N → ℝ => Real.sqrt (sq z)) :=
        Real.continuous_sqrt.comp continuous_sq
      have h3 : Filter.Tendsto (fun k => Real.sqrt (sq (x - u (K₀ + φ k)))) atTop
          (nhds (Real.sqrt (sq (0 : Fin N → ℝ)))) := (hc.tendsto 0).comp h1
      simpa [sq] using h3
    simpa using h2.const_mul (Real.sqrt M)
  -- assemble
  obtain ⟨K, hK⟩ := hcau (ε / 2) (by linarith)
  have hev : ∀ᶠ k in atTop,
      Real.sqrt M * Real.sqrt (sq (x - u (K₀ + φ k))) < ε / 2 :=
    hto0.eventually (gt_mem_nhds (by linarith))
  obtain ⟨k₀, hk₀⟩ := (hev.and (Filter.eventually_ge_atTop K)).exists
  refine ⟨K, fun n hn => ?_⟩
  have hidx : K ≤ K₀ + φ k₀ :=
    le_trans hk₀.2 (le_trans (hφ.le_apply) (Nat.le_add_left _ _))
  have ht1 : Manifold.riemannianEDist 𝓘(ℝ, Fin N → ℝ) (u n) (u (K₀ + φ k₀))
      < ENNReal.ofReal (ε / 2) := hK n hn _ hidx
  have ht2 : Manifold.riemannianEDist 𝓘(ℝ, Fin N → ℝ) (u (K₀ + φ k₀)) x
      < ENNReal.ofReal (ε / 2) :=
    lt_of_le_of_lt (hupper k₀) (ENNReal.ofReal_lt_ofReal_iff (by linarith)|>.mpr hk₀.1)
  have htri := Manifold.riemannianEDist_triangle
    (I := 𝓘(ℝ, Fin N → ℝ)) (x := u n) (y := u (K₀ + φ k₀)) (z := x)
  refine lt_of_le_of_lt htri ?_
  have hsum : ENNReal.ofReal (ε / 2) + ENNReal.ofReal (ε / 2) = ENNReal.ofReal ε := by
    rw [← ENNReal.ofReal_add (by linarith) (by linarith)]
    congr 1
    ring
  rw [← hsum]
  exact ENNReal.add_lt_add ht1 ht2

/-! ## The distance as an infimum of lengths -/

/-- The infimum of the lengths of globally `C¹` paths from `x` to `y`. -/
noncomputable def cartPathInf (A B : ℝ → ℝ) (x y : Fin N → ℝ) : ℝ≥0∞ :=
  ⨅ (γ : ℝ → (Fin N → ℝ)) (_ : ContDiff ℝ 1 γ) (_ : γ 0 = x) (_ : γ 1 = y),
    ENNReal.ofReal (∫ t in (0:ℝ)..1, cartSpeed A B γ (fun t => deriv γ t) t)

/-- The length of a globally `C¹` path, through the dictionary. -/
lemma pathELength_of_contDiff (hAc : Continuous A) (hBc : Continuous B)
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w)
    {γ : ℝ → (Fin N → ℝ)} (hcd : ContDiff ℝ 1 γ) :
    Manifold.pathELength 𝓘(ℝ, Fin N → ℝ) γ 0 1
      = ENNReal.ofReal (∫ t in (0:ℝ)..1, cartSpeed A B γ (fun t => deriv γ t) t) := by
  have hd : ∀ t ∈ Icc (0:ℝ) 1, ∀ i,
      HasDerivAt (fun u => γ u i) ((fun t => deriv γ t) t i) t :=
    fun t _ i => hasDerivAt_of_contDiff hcd t i
  have hVc : ∀ i, ContinuousOn (fun t => (fun t => deriv γ t) t i) (Icc (0:ℝ) 1) :=
    fun i => (continuous_velocity hcd i).continuousOn
  have hγc : ∀ i, ContinuousOn (fun t => γ t i) (Icc (0:ℝ) 1) := fun i t ht =>
    ((hd t ht i).continuousAt).continuousWithinAt
  exact pathELength_eq_ofReal_integral hinner (zero_lt_one : (0:ℝ) < 1) hd
    (continuousOn_curveSpeed hAc hBc hγc hVc)

/-- **The Riemannian distance is the infimum of the lengths of `C¹` paths**,
written entirely in coordinate terms. -/
theorem riemannianEDist_eq_cartPathInf (hAc : Continuous A) (hBc : Continuous B)
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w)
    (x y : Fin N → ℝ) :
    Manifold.riemannianEDist 𝓘(ℝ, Fin N → ℝ) x y = cartPathInf A B x y := by
  refine le_antisymm ?_ ?_
  · refine le_iInf fun γ => le_iInf fun hcd => le_iInf fun h0 => le_iInf fun h1 => ?_
    rw [← pathELength_of_contDiff hAc hBc hinner hcd]
    exact Manifold.riemannianEDist_le_pathELength
      (contMDiff_iff_contDiff.mpr hcd).contMDiffOn h0 h1 zero_le_one
  · by_contra hcon
    push Not at hcon
    obtain ⟨γ, hγa, hγb, hsm, hlt, -, -⟩ :=
      Manifold.exists_lt_locally_constant_of_riemannianEDist_lt hcon zero_lt_one
    have hcd : ContDiff ℝ 1 γ := contMDiff_iff_contDiff.mp hsm
    rw [pathELength_of_contDiff hAc hBc hinner hcd] at hlt
    have hge : cartPathInf A B x y
        ≤ ENNReal.ofReal (∫ t in (0:ℝ)..1, cartSpeed A B γ (fun t => deriv γ t) t) := by
      unfold cartPathInf
      exact iInf_le_of_le γ (iInf_le_of_le hcd (iInf_le_of_le hγa (iInf_le _ hγb)))
    exact absurd hlt (not_lt.mpr hge)

/-! ## Finiteness -/

/-- **The Riemannian distance is finite**: the straight segment between two
points has finite length. -/
theorem riemannianEDist_ne_top (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B)
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w)
    (x y : Fin N → ℝ) :
    Manifold.riemannianEDist 𝓘(ℝ, Fin N → ℝ) x y ≠ ⊤ := by
  obtain ⟨M, hM1, hMbd⟩ := exists_ball_bound (N := N) hAc (‖x‖ + ‖y‖)
  have hx : x ∈ Metric.closedBall (0 : Fin N → ℝ) (‖x‖ + ‖y‖) := by
    simp only [Metric.mem_closedBall, dist_zero_right]
    linarith [norm_nonneg y]
  have hy : y ∈ Metric.closedBall (0 : Fin N → ℝ) (‖x‖ + ‖y‖) := by
    simp only [Metric.mem_closedBall, dist_zero_right]
    linarith [norm_nonneg x]
  have hle := riemannianEDist_le_segment hApos hnorm hAc hBc hinner x y
    (le_trans zero_le_one hM1) (fun t ht => hMbd _ (seg_mem_closedBall hx hy ht))
  exact ne_top_of_le_ne_top ENNReal.ofReal_ne_top hle

theorem cartPathInf_ne_top (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B)
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w)
    (x y : Fin N → ℝ) : cartPathInf A B x y ≠ ⊤ := by
  rw [← riemannianEDist_eq_cartPathInf hAc hBc hinner]
  exact riemannianEDist_ne_top hApos hnorm hAc hBc hinner x y

/-! ## The local lower comparison, and separation

Near a point the chart form dominates a positive multiple of the Euclidean
form, because `A` is continuous and positive on a ball.  A `C¹` path from
`x` to `y ≠ x` must first travel to sup-distance `ρ` from `x`; up to that
first time the eigenvalue bound applies, and on that stretch the chart
length dominates `√m · ρ`.  Hence distinct points are at positive distance. -/

omit [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)] in
/-- A uniform positive lower bound for the eigenvalues of the chart on a
ball. -/
lemma exists_ball_lower_bound (hApos : ∀ s, 0 < A s) (hAc : Continuous A) (R : ℝ) :
    ∃ m : ℝ, 0 < m ∧ ∀ z ∈ Metric.closedBall (0 : Fin N → ℝ) R,
      m ≤ min 1 (A (sq z)) := by
  rcases lt_or_ge R 0 with hR | hR
  · refine ⟨1, one_pos, fun z hz => ?_⟩
    rw [Metric.closedBall_eq_empty.mpr hR] at hz
    simp at hz
  · have hcomp : IsCompact (Metric.closedBall (0 : Fin N → ℝ) R) :=
      isCompact_closedBall _ _
    have hne : (Metric.closedBall (0 : Fin N → ℝ) R).Nonempty := ⟨0, by simpa using hR⟩
    have hcont : ContinuousOn (fun z : Fin N → ℝ => min 1 (A (sq z)))
        (Metric.closedBall 0 R) :=
      (continuous_const.min (hAc.comp continuous_sq)).continuousOn
    obtain ⟨z₀, _, hmin⟩ := hcomp.exists_isMinOn hne hcont
    exact ⟨min 1 (A (sq z₀)), lt_min one_pos (hApos _), fun z hz => hmin hz⟩

omit [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)] in
/-- Below the eigenvalue bound, the chart speed dominates `√m` times the
sup-norm speed. -/
lemma sqrt_mul_norm_le_speed (hnorm : ∀ s, A s + s * B s = 1) {m : ℝ} (hm : 0 ≤ m)
    (z v : Fin N → ℝ) (hz : m ≤ min 1 (A (sq z))) :
    Real.sqrt m * ‖v‖ ≤ Real.sqrt (∑ i, ∑ j, gCart A B z i j * v i * v j) := by
  have hlow := (gCart_quadratic_bounds hnorm z v).1
  have hsqv : 0 ≤ sq v := sq_nonneg' v
  have hv : ‖v‖ ^ 2 ≤ sq v := by
    have h2 : ‖v‖ ^ 2 ≤ Real.sqrt (sq v) ^ 2 :=
      pow_le_pow_left₀ (norm_nonneg v) (norm_le_sqrt_sq v) 2
    rwa [Real.sq_sqrt hsqv] at h2
  have hmul : m * ‖v‖ ^ 2 ≤ ∑ i, ∑ j, gCart A B z i j * v i * v j := by
    calc m * ‖v‖ ^ 2 ≤ min 1 (A (sq z)) * sq v :=
          mul_le_mul hz hv (by positivity) (le_trans hm hz)
      _ ≤ _ := hlow
  have hleft : Real.sqrt m * ‖v‖ = Real.sqrt (m * ‖v‖ ^ 2) := by
    rw [Real.sqrt_mul hm, Real.sqrt_sq (norm_nonneg v)]
  rw [hleft]
  exact Real.sqrt_le_sqrt hmul

omit [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)] in
/-- A lower length comparison with a constant depending only on the starting
point. The truncated displacement records the first exit from its unit ball. -/
theorem exists_uniform_length_lower_bound (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B)
    (x : Fin N → ℝ) :
    ∃ c : ℝ, 0 < c ∧ ∀ (y : Fin N → ℝ) (γ : ℝ → (Fin N → ℝ)),
      ContDiff ℝ 1 γ → γ 0 = x → γ 1 = y →
      c * min (‖y - x‖ / 2) (1 / 2) ≤
        ∫ t in (0:ℝ)..1, cartSpeed A B γ (fun t => deriv γ t) t := by
  obtain ⟨m, hm, hmbd⟩ := exists_ball_lower_bound (N := N) hApos hAc (‖x‖ + 1)
  refine ⟨Real.sqrt m, Real.sqrt_pos.mpr hm, ?_⟩
  intro y γ hcd h0 h1
  by_cases hxy : x = y
  · rw [← hxy, sub_self, norm_zero, zero_div, min_eq_left (by norm_num : (0:ℝ) ≤ 1 / 2),
      mul_zero]
    exact intervalIntegral.integral_nonneg zero_le_one (fun t _ => cartSpeed_nonneg A B γ _ t)
  have hyx : 0 < ‖y - x‖ := norm_pos_iff.mpr (sub_ne_zero.mpr (Ne.symm hxy))
  set ρ : ℝ := min (‖y - x‖ / 2) (1 / 2) with hρ
  have hρpos : 0 < ρ := lt_min (by linarith) (by norm_num)
  have hρ1 : ρ ≤ 1 / 2 := min_le_right _ _
  have hρr : ρ ≤ ‖y - x‖ / 2 := min_le_left _ _
  set V : ℝ → (Fin N → ℝ) := fun t => deriv γ t with hV
  have hγc : Continuous γ := hcd.continuous
  have hVc : Continuous V := hcd.continuous_deriv le_rfl
  have hd : ∀ t, HasDerivAt γ (V t) t :=
    fun t => (hcd.differentiable one_ne_zero t).hasDerivAt
  have hdist : Continuous (fun t => ‖γ t - x‖) :=
    continuous_norm.comp (hγc.sub continuous_const)
  -- the first time at which the path is at sup-distance `ρ` from `x`
  set S : Set ℝ := Icc (0:ℝ) 1 ∩ {t | ρ ≤ ‖γ t - x‖} with hS
  have hS_closed : IsClosed S := isClosed_Icc.inter (isClosed_le continuous_const hdist)
  have hS_ne : S.Nonempty := by
    refine ⟨1, ⟨right_mem_Icc.mpr zero_le_one, ?_⟩⟩
    show ρ ≤ ‖γ 1 - x‖
    rw [h1]
    linarith
  have hS_bdd : BddBelow S := ⟨0, fun t ht => ht.1.1⟩
  set t₁ : ℝ := sInf S with ht₁
  have ht₁S : t₁ ∈ S := hS_closed.csInf_mem hS_ne hS_bdd
  have ht₁0 : 0 ≤ t₁ := ht₁S.1.1
  have ht₁1 : t₁ ≤ 1 := ht₁S.1.2
  have hexit : ρ ≤ ‖γ t₁ - x‖ := ht₁S.2
  have ht₁pos : 0 < t₁ := by
    rcases eq_or_lt_of_le ht₁0 with h | h
    · exfalso
      rw [← h, h0, sub_self, norm_zero] at hexit
      linarith
    · exact h
  -- before that time the path stays within `ρ` of `x`
  have hbefore : ∀ t ∈ Ico (0:ℝ) t₁, ‖γ t - x‖ < ρ := by
    intro t ht
    by_contra hcon
    push Not at hcon
    have htS : t ∈ S := ⟨⟨ht.1, le_trans ht.2.le ht₁1⟩, hcon⟩
    exact absurd (csInf_le hS_bdd htS) (not_le.mpr ht.2)
  -- hence within `1` of `x` on the closed interval, by continuity
  have hclosed : Icc (0:ℝ) t₁ ⊆ {t : ℝ | ‖γ t - x‖ ≤ 1} := by
    have hT : IsClosed {t : ℝ | ‖γ t - x‖ ≤ 1} := isClosed_le hdist continuous_const
    rw [← closure_Ico (ne_of_lt ht₁pos)]
    refine hT.closure_subset_iff.mpr fun t ht => ?_
    show ‖γ t - x‖ ≤ 1
    linarith [hbefore t ht]
  -- the pointwise lower bound on `[0, t₁]`
  have hpt : ∀ t ∈ Icc (0:ℝ) t₁, Real.sqrt m * ‖V t‖ ≤ cartSpeed A B γ V t := by
    intro t ht
    have hz : γ t ∈ Metric.closedBall (0 : Fin N → ℝ) (‖x‖ + 1) := by
      simp only [Metric.mem_closedBall, dist_zero_right]
      have h1t : ‖γ t - x‖ ≤ 1 := hclosed ht
      calc ‖γ t‖ = ‖(γ t - x) + x‖ := by rw [sub_add_cancel]
        _ ≤ ‖γ t - x‖ + ‖x‖ := norm_add_le _ _
        _ ≤ ‖x‖ + 1 := by linarith
    exact sqrt_mul_norm_le_speed hnorm hm.le (γ t) (V t) (hmbd _ hz)
  -- integrability of the speeds
  have hγi : ∀ i, ContinuousOn (fun t => γ t i) (Icc (0:ℝ) 1) :=
    fun i => ((continuous_apply i).comp hγc).continuousOn
  have hVi : ∀ i, ContinuousOn (fun t => V t i) (Icc (0:ℝ) 1) :=
    fun i => ((continuous_apply i).comp hVc).continuousOn
  have hspeed : ContinuousOn (cartSpeed A B γ V) (Icc (0:ℝ) 1) :=
    continuousOn_curveSpeed hAc hBc hγi hVi
  have hint_speed1 : IntervalIntegrable (cartSpeed A B γ V) volume 0 1 := by
    refine ContinuousOn.intervalIntegrable ?_
    rw [Set.uIcc_of_le (zero_le_one : (0:ℝ) ≤ 1)]
    exact hspeed
  have hint_speed : IntervalIntegrable (cartSpeed A B γ V) volume 0 t₁ := by
    refine ContinuousOn.intervalIntegrable ?_
    rw [Set.uIcc_of_le ht₁0]
    exact hspeed.mono (Icc_subset_Icc le_rfl ht₁1)
  have hint_V : IntervalIntegrable (fun t => ‖V t‖) volume 0 t₁ :=
    hVc.norm.intervalIntegrable _ _
  -- the sup-norm chord bound on `[0, t₁]`
  have hchord : ‖γ t₁ - x‖ ≤ ∫ t in (0:ℝ)..t₁, ‖V t‖ := by
    have hftc : ∫ t in (0:ℝ)..t₁, V t = γ t₁ - γ 0 :=
      intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t _ => hd t)
        (hVc.intervalIntegrable _ _)
    rw [← h0, ← hftc]
    exact intervalIntegral.norm_integral_le_integral_norm ht₁0
  -- assemble
  have hstep1 : Real.sqrt m * ρ ≤ ∫ t in (0:ℝ)..t₁, Real.sqrt m * ‖V t‖ := by
    rw [intervalIntegral.integral_const_mul]
    exact mul_le_mul_of_nonneg_left (le_trans hexit hchord) (Real.sqrt_nonneg m)
  have hstep2 : ∫ t in (0:ℝ)..t₁, Real.sqrt m * ‖V t‖
      ≤ ∫ t in (0:ℝ)..t₁, cartSpeed A B γ V t :=
    intervalIntegral.integral_mono_on ht₁0 (hint_V.const_mul _) hint_speed hpt
  have hstep3 : ∫ t in (0:ℝ)..t₁, cartSpeed A B γ V t
      ≤ ∫ t in (0:ℝ)..1, cartSpeed A B γ V t :=
    intervalIntegral.integral_mono_interval le_rfl ht₁0 ht₁1
      (Filter.Eventually.of_forall fun t => cartSpeed_nonneg A B γ V t) hint_speed1
  exact le_trans hstep1 (le_trans hstep2 hstep3)

omit [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)] in
/-- Every path between distinct endpoints has a positive lower length bound. -/
theorem exists_length_lower_bound (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B)
    {x y : Fin N → ℝ} (hxy : x ≠ y) :
    ∃ c : ℝ, 0 < c ∧ ∀ γ : ℝ → (Fin N → ℝ), ContDiff ℝ 1 γ → γ 0 = x → γ 1 = y →
      c ≤ ∫ t in (0:ℝ)..1, cartSpeed A B γ (fun t => deriv γ t) t := by
  obtain ⟨c, hc, hbound⟩ := exists_uniform_length_lower_bound hApos hnorm hAc hBc x
  refine ⟨c * min (‖y - x‖ / 2) (1 / 2), ?_, hbound y⟩
  exact mul_pos hc (lt_min (div_pos (norm_pos_iff.mpr (sub_ne_zero.mpr hxy.symm))
    (by norm_num)) (by norm_num))

/-- **Distinct points are at positive Riemannian distance.** -/
theorem exists_ofReal_le_riemannianEDist_of_ne (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B)
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w)
    {x y : Fin N → ℝ} (hxy : x ≠ y) :
    ∃ c : ℝ, 0 < c ∧ ENNReal.ofReal c ≤ Manifold.riemannianEDist 𝓘(ℝ, Fin N → ℝ) x y := by
  obtain ⟨c, hc, hbound⟩ := exists_length_lower_bound hApos hnorm hAc hBc hxy
  refine ⟨c, hc, ?_⟩
  by_contra hcon
  push Not at hcon
  obtain ⟨γ, hγa, hγb, hsm, hlt, -, -⟩ :=
    Manifold.exists_lt_locally_constant_of_riemannianEDist_lt hcon zero_lt_one
  have hcd : ContDiff ℝ 1 γ := contMDiff_iff_contDiff.mp hsm
  rw [pathELength_of_contDiff hAc hBc hinner hcd] at hlt
  exact absurd hlt (not_lt.mpr (ENNReal.ofReal_le_ofReal (hbound γ hcd hγa hγb)))

/-- **Separation**: the chart distance vanishes only on the diagonal. -/
theorem eq_of_cartPathInf_eq_zero (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B)
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w)
    (x y : Fin N → ℝ) (h : cartPathInf A B x y = 0) : x = y := by
  by_contra hxy
  obtain ⟨c, hc, hle⟩ :=
    exists_ofReal_le_riemannianEDist_of_ne hApos hnorm hAc hBc hinner hxy
  rw [riemannianEDist_eq_cartPathInf hAc hBc hinner, h] at hle
  exact absurd (ENNReal.ofReal_eq_zero.mp (le_antisymm hle zero_le)) (not_le.mpr hc)

/-! ## The packaged statement

All conclusions below mention only `cartPathInf`, which is defined without
any typeclass.  The Riemannian-bundle structure appears only as a hypothesis;
`cartRiemannianMetric` shows that one exists, and `cart_inner_eq` shows that
`hinner` then holds by `rfl`.

The structure is not installed as an instance here on purpose: on
`Fin N → ℝ` the fibers of the tangent bundle carry the ambient sup-norm at
instance priority 1000, while Mathlib's Riemannian-bundle norm is scoped at
priority 80, so instance synthesis would silently pick the wrong norm.  Taking
the structure as a hypothesis keeps the statement unambiguous. -/

/-- **The chart distance is a complete metric, and is the infimum of the
lengths of `C¹` paths.** -/
theorem cartPathInf_complete (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B)
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w) :
    (∀ x : Fin N → ℝ, cartPathInf A B x x = 0) ∧
    (∀ x y : Fin N → ℝ, cartPathInf A B x y = cartPathInf A B y x) ∧
    (∀ x y z : Fin N → ℝ,
      cartPathInf A B x z ≤ cartPathInf A B x y + cartPathInf A B y z) ∧
    (∀ x y : Fin N → ℝ,
      ENNReal.ofReal (Real.sqrt (sq y) - Real.sqrt (sq x)) ≤ cartPathInf A B x y) ∧
    (∀ u : ℕ → (Fin N → ℝ),
      (∀ ε : ℝ, 0 < ε → ∃ K, ∀ m ≥ K, ∀ n ≥ K,
        cartPathInf A B (u m) (u n) < ENNReal.ofReal ε) →
      ∃ x, ∀ ε : ℝ, 0 < ε → ∃ K, ∀ n ≥ K,
        cartPathInf A B (u n) x < ENNReal.ofReal ε) := by
  have heq := riemannianEDist_eq_cartPathInf (A := A) (B := B) hAc hBc hinner
  refine ⟨fun x => ?_, fun x y => ?_, fun x y z => ?_, fun x y => ?_, fun u hu => ?_⟩
  · rw [← heq]
    exact Manifold.riemannianEDist_self
  · rw [← heq, ← heq]
    exact Manifold.riemannianEDist_comm
  · rw [← heq, ← heq, ← heq]
    exact Manifold.riemannianEDist_triangle
  · rw [← heq]
    exact ofReal_radial_le_riemannianEDist hApos hnorm hAc hBc hinner x y
  · have hu' : ∀ ε : ℝ, 0 < ε → ∃ K, ∀ m ≥ K, ∀ n ≥ K,
        Manifold.riemannianEDist 𝓘(ℝ, Fin N → ℝ) (u m) (u n) < ENNReal.ofReal ε := by
      intro ε hε
      obtain ⟨K, hK⟩ := hu ε hε
      exact ⟨K, fun m hm n hn => by rw [heq]; exact hK m hm n hn⟩
    obtain ⟨x, hx⟩ := riemannianEDist_complete hApos hnorm hAc hBc hinner u hu'
    refine ⟨x, fun ε hε => ?_⟩
    obtain ⟨K, hK⟩ := hx ε hε
    exact ⟨K, fun n hn => by rw [← heq]; exact hK n hn⟩

/-- **The full package** under the inner-product hypothesis: the distance
axioms, the radial lower bound, finiteness, separation and completeness. -/
theorem cartPathInf_package_of_inner (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B)
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w) :
    (∀ x : Fin N → ℝ, cartPathInf A B x x = 0) ∧
    (∀ x y : Fin N → ℝ, cartPathInf A B x y = cartPathInf A B y x) ∧
    (∀ x y z : Fin N → ℝ,
      cartPathInf A B x z ≤ cartPathInf A B x y + cartPathInf A B y z) ∧
    (∀ x y : Fin N → ℝ,
      ENNReal.ofReal (Real.sqrt (sq y) - Real.sqrt (sq x)) ≤ cartPathInf A B x y) ∧
    (∀ x y : Fin N → ℝ, cartPathInf A B x y ≠ ⊤) ∧
    (∀ x y : Fin N → ℝ, cartPathInf A B x y = 0 → x = y) ∧
    (∀ u : ℕ → (Fin N → ℝ),
      (∀ ε : ℝ, 0 < ε → ∃ K, ∀ m ≥ K, ∀ n ≥ K,
        cartPathInf A B (u m) (u n) < ENNReal.ofReal ε) →
      ∃ x, ∀ ε : ℝ, 0 < ε → ∃ K, ∀ n ≥ K,
        cartPathInf A B (u n) x < ENNReal.ofReal ε) := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := cartPathInf_complete hApos hnorm hAc hBc hinner
  exact ⟨h1, h2, h3, h4, cartPathInf_ne_top hApos hnorm hAc hBc hinner,
    eq_of_cartPathInf_eq_zero hApos hnorm hAc hBc hinner, h5⟩

end Dist

set_option backward.isDefEq.respectTransparency false in
/-- **The package with the Riemannian structure discharged.**  The chart
coefficients themselves provide the `RiemannianBundle` structure through
`cartRiemannianMetric`, and `cart_inner_eq` shows that the inner-product
hypothesis then holds by `rfl`; nothing in the conclusion mentions an
instance. -/
theorem cartPathInf_package (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B) :
    (∀ x : Fin N → ℝ, cartPathInf A B x x = 0) ∧
    (∀ x y : Fin N → ℝ, cartPathInf A B x y = cartPathInf A B y x) ∧
    (∀ x y z : Fin N → ℝ,
      cartPathInf A B x z ≤ cartPathInf A B x y + cartPathInf A B y z) ∧
    (∀ x y : Fin N → ℝ,
      ENNReal.ofReal (Real.sqrt (sq y) - Real.sqrt (sq x)) ≤ cartPathInf A B x y) ∧
    (∀ x y : Fin N → ℝ, cartPathInf A B x y ≠ ⊤) ∧
    (∀ x y : Fin N → ℝ, cartPathInf A B x y = 0 → x = y) ∧
    (∀ u : ℕ → (Fin N → ℝ),
      (∀ ε : ℝ, 0 < ε → ∃ K, ∀ m ≥ K, ∀ n ≥ K,
        cartPathInf A B (u m) (u n) < ENNReal.ofReal ε) →
      ∃ x, ∀ ε : ℝ, 0 < ε → ∃ K, ∀ n ≥ K,
        cartPathInf A B (u n) x < ENNReal.ofReal ε) := by
  let _inst : RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x) :=
    ⟨cartRiemannianMetric hApos hnorm⟩
  exact cartPathInf_package_of_inner hApos hnorm hAc hBc (cart_inner_eq hApos hnorm)

end CartesianChart
end BryantVerification
