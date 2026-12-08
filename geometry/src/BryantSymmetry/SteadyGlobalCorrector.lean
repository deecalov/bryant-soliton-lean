import BryantSymmetry.SteadyUniformSublevelBound

/-! The global corrector from solutions on the sublevels.

Let `u` be the shifted potential of the soliton and `U` a field whose drift is at most
`B u^{-9/16}`. The module reduces the existence of a field `V` with

    drift V = drift U   on the whole manifold,      |V| ≤ K u^{15/32},

to two analytic inputs, both stated as explicit hypotheses:

* `SublevelDriftSolvable`: on every large sublevel `{u ≤ R}` the equation
  `drift V = drift U` has a smooth solution which on the boundary level `{u = R}` is, modulo
  a multiple of the gradient of the potential, at most `E R^{15/32}` (in particular a
  solution of the Dirichlet problem with zero boundary values);
* `HarmonicFieldCompactness`: a sequence of fields with zero drift on growing sublevels,
  bounded uniformly on every fixed sublevel, has a subsequence converging pointwise to a
  smooth field with zero drift.

The uniform bound `steady_normalized_uniform_bound` makes the normalized solutions bounded by
`K u^{15/32}` uniformly in the sublevel, the compactness is applied to `U - V̂_m`, and the bound
passes to the limit pointwise (`steady_global_corrector`). Neither input is proved here. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.Geometry.Riemannian
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.Killing BryantVerification.CylinderVector
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]

/-- **Solvability on the sublevels** (analytic input): on every large sublevel of the shifted
potential there is a smooth field with the drift of `U` which on the boundary level is, modulo
a multiple of the gradient of the potential, at most `E R^{15/32}`. -/
def SublevelDriftSolvable (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3,M;ℝ⟯)
    (p₀ : M) (U : SmoothVectorField M) : Prop :=
  ∃ E : ℝ, 0 ≤ E ∧ ∃ R₀ : ℝ, ∀ R : ℝ, R₀ ≤ R → ∃ V : SmoothVectorField M,
    (∀ x : M, shiftedPotential f p₀ x ≤ R → vectorDrift g f V x = vectorDrift g f U x) ∧
    ∃ ell : ℝ, ∀ x : M, shiftedPotential f p₀ x = R →
      metricFieldNorm g (V - ell • potentialGradientSection g f) x ≤ E * R^(15/32:ℝ)

/-- **Compactness of the fields with zero drift** (analytic input): a sequence of smooth
fields with zero drift on growing sublevels, bounded uniformly on every fixed sublevel, has a
subsequence converging pointwise, in the norm of the metric, to a smooth field with zero
drift. -/
def HarmonicFieldCompactness (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3,M;ℝ⟯) : Prop :=
  ∀ (p₀ : M) (W : ℕ → SmoothVectorField M) (R : ℕ → ℝ), Tendsto R atTop atTop →
    (∀ m (x : M), shiftedPotential f p₀ x ≤ R m → vectorDrift g f (W m) x = 0) →
    (∀ r : ℝ, ∃ b : ℝ, ∀ m, r ≤ R m → ∀ x : M, shiftedPotential f p₀ x ≤ r →
      metricFieldNorm g (W m) x ≤ b) →
    ∃ (φ : ℕ → ℕ) (W' : SmoothVectorField M), StrictMono φ ∧
      (∀ x : M, vectorDrift g f W' x = 0) ∧
      ∀ x : M, Tendsto (fun j => metricFieldNorm g (W (φ j) - W') x) atTop (𝓝 0)

/-- The drift of a difference. -/
theorem vectorDrift_sub (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3,M;ℝ⟯)
    (U V : SmoothVectorField M) (x : M) :
    vectorDrift g f (U - V) x = vectorDrift g f U x - vectorDrift g f V x :=
  congrFun ((vectorDriftLinearMap g f).map_sub U V) x

omit [T2Space M] in
/-- The triangle inequality for the norm of a difference of fields. -/
theorem metricFieldNorm_sub_le (g : SmoothRiemannianMetric (model 3) M)
    (U V : SmoothVectorField M) (x : M) :
    metricFieldNorm g (U - V) x ≤ metricFieldNorm g U x + metricFieldNorm g V x := by
  have e : (U - V) x = U x + (-1:ℝ) • V x := by
    change U x - V x = U x + (-1:ℝ) • V x
    rw [neg_one_smul, sub_eq_add_neg]
  have ht := sqrt_inner_add_le g x (U x) ((-1:ℝ) • V x)
  rw [sqrt_inner_smul] at ht
  change Real.sqrt (g.inner x ((U - V) x) ((U - V) x)) ≤
    Real.sqrt (g.inner x (U x) (U x)) + Real.sqrt (g.inner x (V x) (V x))
  rw [e]
  have h1 : |(-1:ℝ)| = 1 := by norm_num
  rw [h1, one_mul] at ht
  exact ht

omit [T2Space M] in
/-- The triangle inequality for the norm of a sum of fields. -/
theorem metricFieldNorm_add_le (g : SmoothRiemannianMetric (model 3) M)
    (U V : SmoothVectorField M) (x : M) :
    metricFieldNorm g (U + V) x ≤ metricFieldNorm g U x + metricFieldNorm g V x :=
  sqrt_inner_add_le g x (U x) (V x)

variable [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- **The global corrector from solutions on the sublevels and compactness.** -/
theorem steady_global_corrector (h : SteadyNoncollapsed3 g f κ)
    (hMontel : HarmonicFieldCompactness g f) :
    ∃ p₀ : M, (∀ x : M, 1 ≤ shiftedPotential f p₀ x) ∧
      ∀ (U : SmoothVectorField M) (B : ℝ), 0 ≤ B →
        (∀ x : M, Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
          B * (shiftedPotential f p₀ x)^(-(9/16:ℝ))) →
        SublevelDriftSolvable g f p₀ U →
        ∃ (V : SmoothVectorField M) (K : ℝ),
          (∀ x : M, vectorDrift g f V x = vectorDrift g f U x) ∧
          ∀ x : M, metricFieldNorm g V x ≤ K * (shiftedPotential f p₀ x)^(15/32:ℝ) := by
  obtain ⟨p₀, q, hu, hq, Hub⟩ := steady_normalized_uniform_bound h
  refine ⟨p₀, hu, fun U B hB hQ hsolv => ?_⟩
  obtain ⟨E, hE, R₀, hsol⟩ := hsolv
  obtain ⟨K, hK, HK⟩ := Hub B E hB hE
  have huq : 1 ≤ shiftedPotential f p₀ q := hu q
  -- the sublevels and the solutions
  obtain ⟨c₀, hc₀def⟩ : ∃ c₀ : ℝ, c₀ = max R₀ (shiftedPotential f p₀ q) := ⟨_, rfl⟩
  have hc₀R : R₀ ≤ c₀ := by
    rw [hc₀def]
    exact le_max_left _ _
  have hc₀q : shiftedPotential f p₀ q ≤ c₀ := by
    rw [hc₀def]
    exact le_max_right _ _
  have hc₀0 : 0 ≤ c₀ := by linarith
  obtain ⟨R, hRdef⟩ : ∃ R : ℕ → ℝ, ∀ m, R m = c₀ + (m:ℝ) := ⟨_, fun _ => rfl⟩
  have hRc : ∀ m, c₀ ≤ R m := fun m => by
    rw [hRdef]
    have : (0:ℝ) ≤ m := Nat.cast_nonneg m
    linarith
  have hRt : Tendsto R atTop atTop := by
    have e : R = fun m : ℕ => c₀ + (m:ℝ) := funext hRdef
    rw [e]
    exact tendsto_atTop_add_const_left atTop c₀ tendsto_natCast_atTop_atTop
  choose Vs hVdrift ells hVbdry using fun m : ℕ => hsol (R m) (hc₀R.trans (hRc m))
  -- the normalized solutions and their uniform bound
  obtain ⟨Vh, hVh⟩ : ∃ Vh : ℕ → SmoothVectorField M,
      ∀ m, Vh m = gradientGaugeNormalize g f q (Vs m) := ⟨_, fun _ => rfl⟩
  have hVhdrift : ∀ m (x : M), shiftedPotential f p₀ x ≤ R m →
      vectorDrift g f (Vh m) x = vectorDrift g f U x := fun m x hx => by
    rw [hVh, gradientGaugeNormalize_preserves_source g f h.steady q (Vs m) x]
    exact hVdrift m x hx
  have hVhbound : ∀ m (x : M), shiftedPotential f p₀ x ≤ R m →
      metricFieldNorm g (Vh m) x ≤ K * (shiftedPotential f p₀ x)^(15/32:ℝ) := fun m x hx => by
    rw [hVh]
    refine HK (R m) (hc₀q.trans (hRc m)) (Vs m) (fun y hy => ?_) ⟨ells m, hVbdry m⟩ x hx
    rw [hVdrift m y hy]
    exact hQ y
  -- the fields with zero drift
  obtain ⟨W, hW⟩ : ∃ W : ℕ → SmoothVectorField M, ∀ m, W m = U - Vh m := ⟨_, fun _ => rfl⟩
  have hWdrift : ∀ m (x : M), shiftedPotential f p₀ x ≤ R m → vectorDrift g f (W m) x = 0 :=
    fun m x hx => by
      rw [hW, vectorDrift_sub, hVhdrift m x hx, sub_self]
  have hWbound : ∀ r : ℝ, ∃ b : ℝ, ∀ m, r ≤ R m → ∀ x : M, shiftedPotential f p₀ x ≤ r →
      metricFieldNorm g (W m) x ≤ b := by
    intro r
    have hKr : IsCompact {x : M | shiftedPotential f p₀ x ≤ r} :=
      shiftedPotential_sublevel_compact h p₀ r
    have hc : Continuous (fun x : M => metricFieldNorm g U x) :=
      Real.continuous_sqrt.comp (TangentBundle.continuous_g_inner_of_smooth_sections g _ _)
    obtain ⟨A₀, hA₀⟩ := hKr.exists_bound_of_continuousOn hc.continuousOn
    refine ⟨A₀ + K * (max r 1)^(15/32:ℝ), fun m hm x hx => ?_⟩
    have h1 : metricFieldNorm g U x ≤ A₀ := (Real.le_norm_self _).trans (hA₀ x hx)
    have h2 := hVhbound m x (hx.trans hm)
    have h3 : (shiftedPotential f p₀ x)^(15/32:ℝ) ≤ (max r 1)^(15/32:ℝ) :=
      Real.rpow_le_rpow (zero_le_one.trans (hu x)) (hx.trans (le_max_left _ _)) (by norm_num)
    have h4 := mul_le_mul_of_nonneg_left h3 hK
    have h5 := metricFieldNorm_sub_le g U (Vh m) x
    rw [hW]
    linarith
  -- the limit
  obtain ⟨φ, W', hφ, hW'drift, hW'lim⟩ := hMontel p₀ W R hRt hWdrift hWbound
  refine ⟨U - W', K, fun x => ?_, fun x => ?_⟩
  · rw [vectorDrift_sub, hW'drift x, sub_zero]
  · have hlim : Tendsto (fun j => K * (shiftedPotential f p₀ x)^(15/32:ℝ) +
        metricFieldNorm g (W (φ j) - W') x) atTop
        (𝓝 (K * (shiftedPotential f p₀ x)^(15/32:ℝ) + 0)) :=
      tendsto_const_nhds.add (hW'lim x)
    rw [add_zero] at hlim
    refine ge_of_tendsto hlim ?_
    obtain ⟨N, hN⟩ := exists_nat_ge (shiftedPotential f p₀ x)
    refine Filter.eventually_atTop.mpr ⟨N, fun j hj => ?_⟩
    have hjφ : j ≤ φ j := hφ.id_le j
    have hxR : shiftedPotential f p₀ x ≤ R (φ j) := by
      rw [hRdef]
      have h1 : (N:ℝ) ≤ (j:ℝ) := Nat.cast_le.mpr hj
      have h2 : (j:ℝ) ≤ (φ j:ℝ) := Nat.cast_le.mpr hjφ
      linarith
    have hb := hVhbound (φ j) x hxR
    have e : U - W' = Vh (φ j) + (W (φ j) - W') := by
      rw [hW]
      abel
    have ht := metricFieldNorm_add_le g (Vh (φ j)) (W (φ j) - W') x
    rw [← e] at ht
    linarith

end BryantVerification.VectorTransport
