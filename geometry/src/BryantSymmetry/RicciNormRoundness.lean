import BryantSymmetry.RicciRoundnessEstimate
import DifferentialGeometry.Geometry.Curvature.DimensionThree.Reconstruction.RicciControlsRiemann

/-! The norm of the Ricci tensor and the equation of the scalar curvature, with a rate.

From the roundness of the Ricci tensor (Part 40) the square of the norm of the Ricci tensor
is `R²/2` up to `O(u^(-3))`, so the equation `ΔR + ⟨∇F, ∇R⟩ = -2 |Ric|²` of the soliton
becomes `ΔR + ⟨∇F, ∇R⟩ + R² = O(u^(-3))`. This is the main term of Lemma 2.9 of Brendle's
paper; the terms of the level (`D²R(ν, ν)` and `H ⟨ν, ∇R⟩`) are not in this module. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor0SBundle
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.Symmetry
open BryantVerification.LevelGeometry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The sum of the squares of the components of `s (2 Ric - R g) + R ν ⊗ ν` in an
orthonormal basis of a space of dimension three. -/
theorem roundness_square_sum_identity (r γ : Fin 3 → Fin 3 → ℝ) (n : Fin 3 → ℝ) (s R ρ : ℝ)
    (hγ : ∀ a c, γ a c = if a = c then 1 else 0)
    (h1 : n 0 ^ 2 + n 1 ^ 2 + n 2 ^ 2 = s) (h2 : r 0 0 + r 1 1 + r 2 2 = R)
    (h3 : ∑ a, ∑ c, n a * n c * r a c = ρ) :
    ∑ a, ∑ c, (s * (2 * r a c - R * γ a c) + R * n a * n c) ^ 2 =
      4 * s ^ 2 * (∑ a, ∑ c, r a c ^ 2) - 2 * s ^ 2 * R ^ 2 + 4 * s * R * ρ := by
  have g00 : γ 0 0 = 1 := by rw [hγ]; exact if_pos rfl
  have g11 : γ 1 1 = 1 := by rw [hγ]; exact if_pos rfl
  have g22 : γ 2 2 = 1 := by rw [hγ]; exact if_pos rfl
  have g01 : γ 0 1 = 0 := by rw [hγ]; exact if_neg (by decide)
  have g02 : γ 0 2 = 0 := by rw [hγ]; exact if_neg (by decide)
  have g10 : γ 1 0 = 0 := by rw [hγ]; exact if_neg (by decide)
  have g12 : γ 1 2 = 0 := by rw [hγ]; exact if_neg (by decide)
  have g20 : γ 2 0 = 0 := by rw [hγ]; exact if_neg (by decide)
  have g21 : γ 2 1 = 0 := by rw [hγ]; exact if_neg (by decide)
  simp only [Fin.sum_univ_three] at h3 ⊢
  rw [g00, g11, g22, g01, g02, g10, g12, g20, g21]
  linear_combination (R ^ 2 * (n 0 ^ 2 + n 1 ^ 2 + n 2 ^ 2 + s) - 2 * s * R ^ 2) * h1 -
    4 * s ^ 2 * R * h2 + 4 * s * R * h3

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

omit [SigmaCompactSpace M] in
/-- The square of the norm of the Ricci tensor through its components in an orthonormal
basis of three vectors. -/
theorem ricci_normSq_eq_sum (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (basis : Module.Basis (Fin 3) ℝ (TangentSpace (model 3) x))
    (hON : ∀ i j, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0) :
    normSq0S g x 2 (metricRicciAt g x) =
      ∑ a, ∑ c, ricciTensor g x (basis a) (basis c) ^ 2 := by
  have hinv := metricInverseInBasis_identity_of_orthonormal g basis hON
  rw [normSq0S_two_eq_coord g x basis identityInvMetric hinv]
  have hval : ∀ i j : Fin 3,
      metricRicciAt g x (fun a : Fin 2 => if a = 0 then basis i else basis j) =
        ricciTensor g x (basis i) (basis j) :=
    fun i j => metricRicciAt_apply_eq_ricciTensor g x (basis i) (basis j)
  simp only [hval]
  have hcol : ∀ i j : Fin 3,
      (∑ k, ∑ l, identityInvMetric i k * identityInvMetric j l *
          ricciTensor g x (basis i) (basis j) * ricciTensor g x (basis k) (basis l)) =
        ricciTensor g x (basis i) (basis j) ^ 2 := by
    intro i j
    rw [Finset.sum_eq_single i]
    · rw [Finset.sum_eq_single j]
      · rw [identityInvMetric_apply_self, identityInvMetric_apply_self]
        ring
      · intro l _ hl
        rw [identityInvMetric, diagonalInvMetric_eq_zero_of_ne (fun h => hl h.symm)]
        ring
      · intro h
        exact absurd (Finset.mem_univ j) h
    · intro k _ hk
      apply Finset.sum_eq_zero
      intro l _
      rw [identityInvMetric, diagonalInvMetric_eq_zero_of_ne (fun h => hk h.symm)]
      ring
    · intro h
      exact absurd (Finset.mem_univ i) h
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => hcol i j

/-- The square of the norm of the Ricci tensor in terms of the scalar curvature:
`|∇F|⁴ |2 |Ric|² - R²| ≤ K R³`. -/
theorem steady_ricci_normSq_scalar_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ x : M,
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) ^ 2 *
          |2 * normSq0S g x 2 (metricRicciAt g x) - metricScalarAt g x ^ 2| ≤
        K * metricScalarAt g x ^ 3 := by
  obtain ⟨C, hC, hid, _⟩ := steady_potential_gradient_energy h
  obtain ⟨η, hη, hRic⟩ := steady_scalar_time_control h
  obtain ⟨K₀, hK₀, hround⟩ := steady_ricci_roundness_scalar_bound h
  refine ⟨(9 * K₀ ^ 2 + 2 * C * η) / 2, by positivity, fun x => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hs0 := metric_self_nonneg g x (gradFun g (paperPotential f) x)
  have hsC : g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) ≤ C := by
    linarith [hid x]
  have hdim : Module.finrank ℝ (TangentSpace (model 3) x) = 3 := by
    change Module.finrank ℝ (Model 3) = 3
    simp [Model]
  obtain ⟨basis, horth⟩ := exists_orthonormalBasisAt g x hdim
  have hON : ∀ i j, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0 :=
    fun i j => horth i j
  -- the three contractions
  have hrepr : ∀ a, basis.repr (gradFun g (paperPotential f) x) a =
      g.inner x (gradFun g (paperPotential f) x) (basis a) :=
    fun a => orthonormal_repr g basis hON _ a
  have h1 : g.inner x (gradFun g (paperPotential f) x) (basis 0) ^ 2 +
      g.inner x (gradFun g (paperPotential f) x) (basis 1) ^ 2 +
      g.inner x (gradFun g (paperPotential f) x) (basis 2) ^ 2 =
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) := by
    have e := inner_eq_sum_repr3 horth (gradFun g (paperPotential f) x)
      (gradFun g (paperPotential f) x)
    rw [Fin.sum_univ_three, hrepr 0, hrepr 1, hrepr 2] at e
    rw [e]
    ring
  have h2 : ricciTensor g x (basis 0) (basis 0) + ricciTensor g x (basis 1) (basis 1) +
      ricciTensor g x (basis 2) (basis 2) = metricScalarAt g x :=
    (scalar_trace_three g x (fun i => basis i) hON).symm
  have hN : gradFun g (paperPotential f) x =
      g.inner x (gradFun g (paperPotential f) x) (basis 0) • basis 0 +
      g.inner x (gradFun g (paperPotential f) x) (basis 1) • basis 1 +
      g.inner x (gradFun g (paperPotential f) x) (basis 2) • basis 2 := by
    have e := basis.sum_repr (gradFun g (paperPotential f) x)
    rw [Fin.sum_univ_three, hrepr 0, hrepr 1, hrepr 2] at e
    exact e.symm
  have h3 : (∑ a, ∑ c, g.inner x (gradFun g (paperPotential f) x) (basis a) *
        g.inner x (gradFun g (paperPotential f) x) (basis c) *
        ricciTensor g x (basis a) (basis c)) =
      ricciTensor g x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) := by
    have e : ricciTensor g x (gradFun g (paperPotential f) x)
        (gradFun g (paperPotential f) x) =
        ricciTensor g x
          (g.inner x (gradFun g (paperPotential f) x) (basis 0) • basis 0 +
            g.inner x (gradFun g (paperPotential f) x) (basis 1) • basis 1 +
            g.inner x (gradFun g (paperPotential f) x) (basis 2) • basis 2)
          (g.inner x (gradFun g (paperPotential f) x) (basis 0) • basis 0 +
            g.inner x (gradFun g (paperPotential f) x) (basis 1) • basis 1 +
            g.inner x (gradFun g (paperPotential f) x) (basis 2) • basis 2) := by
      rw [← hN]
    rw [e]
    simp only [Fin.sum_univ_three, map_add, map_smul, add_apply, smul_apply, smul_eq_mul]
    ring
  have hident := roundness_square_sum_identity
    (fun a c => ricciTensor g x (basis a) (basis c))
    (fun a c => g.inner x (basis a) (basis c))
    (fun a => g.inner x (gradFun g (paperPotential f) x) (basis a))
    (g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x))
    (metricScalarAt g x)
    (ricciTensor g x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x))
    hON h1 h2 h3
  rw [← ricci_normSq_eq_sum g x basis hON] at hident
  -- each component is small
  have hcomp : ∀ a c : Fin 3,
      (g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
          (2 * ricciTensor g x (basis a) (basis c) -
            metricScalarAt g x * g.inner x (basis a) (basis c)) +
        metricScalarAt g x * g.inner x (gradFun g (paperPotential f) x) (basis a) *
          g.inner x (gradFun g (paperPotential f) x) (basis c)) ^ 2 ≤
        K₀ ^ 2 * metricScalarAt g x ^ 3 := by
    intro a c
    have hb := hround x (basis a) (basis c)
    rw [hON a a, hON c c, if_pos rfl, if_pos rfl, Real.sqrt_one, mul_one, mul_one] at hb
    have hsq := sq_le_sq' (abs_le.mp hb).1 (abs_le.mp hb).2
    have e : (K₀ * (metricScalarAt g x * Real.sqrt (metricScalarAt g x))) ^ 2 =
        K₀ ^ 2 * metricScalarAt g x ^ 3 := by
      have hss := Real.mul_self_sqrt hR.le
      calc (K₀ * (metricScalarAt g x * Real.sqrt (metricScalarAt g x))) ^ 2
          = K₀ ^ 2 * metricScalarAt g x ^ 2 *
              (Real.sqrt (metricScalarAt g x) * Real.sqrt (metricScalarAt g x)) := by ring
        _ = K₀ ^ 2 * metricScalarAt g x ^ 3 := by rw [hss]; ring
    rw [e] at hsq
    exact hsq
  have hsum : (∑ a : Fin 3, ∑ c : Fin 3,
      (g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
          (2 * ricciTensor g x (basis a) (basis c) -
            metricScalarAt g x * g.inner x (basis a) (basis c)) +
        metricScalarAt g x * g.inner x (gradFun g (paperPotential f) x) (basis a) *
          g.inner x (gradFun g (paperPotential f) x) (basis c)) ^ 2) ≤
      9 * (K₀ ^ 2 * metricScalarAt g x ^ 3) := by
    have hle := Finset.sum_le_sum (fun a (_ : a ∈ (Finset.univ : Finset (Fin 3))) =>
      Finset.sum_le_sum (fun c (_ : c ∈ (Finset.univ : Finset (Fin 3))) => hcomp a c))
    refine hle.trans (le_of_eq ?_)
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    ring
  have hnn : 0 ≤ ∑ a : Fin 3, ∑ c : Fin 3,
      (g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
          (2 * ricciTensor g x (basis a) (basis c) -
            metricScalarAt g x * g.inner x (basis a) (basis c)) +
        metricScalarAt g x * g.inner x (gradFun g (paperPotential f) x) (basis a) *
          g.inner x (gradFun g (paperPotential f) x) (basis c)) ^ 2 :=
    Finset.sum_nonneg fun a _ => Finset.sum_nonneg fun c _ => sq_nonneg _
  -- the term with Ric(N, N)
  have hρ : 4 * g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
      metricScalarAt g x *
      ricciTensor g x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) ≤
      2 * C * η * metricScalarAt g x ^ 3 := by
    have ha : 4 * g.inner x (gradFun g (paperPotential f) x)
        (gradFun g (paperPotential f) x) * metricScalarAt g x ≤ 4 * C * metricScalarAt g x :=
      mul_le_mul_of_nonneg_right (by linarith) hR.le
    have hb : ricciTensor g x (gradFun g (paperPotential f) x)
        (gradFun g (paperPotential f) x) ≤ η / 2 * metricScalarAt g x ^ 2 := by
      linarith [(hRic x).2]
    calc _ ≤ 4 * C * metricScalarAt g x * (η / 2 * metricScalarAt g x ^ 2) :=
          mul_le_mul ha hb (hRic x).1 (by positivity)
      _ = _ := by ring
  have hρ0 : 0 ≤ 4 * g.inner x (gradFun g (paperPotential f) x)
      (gradFun g (paperPotential f) x) * metricScalarAt g x *
      ricciTensor g x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) :=
    mul_nonneg (mul_nonneg (by linarith) hR.le) (hRic x).1
  have hR3 : 0 ≤ metricScalarAt g x ^ 3 := by positivity
  have key : |2 * (g.inner x (gradFun g (paperPotential f) x)
        (gradFun g (paperPotential f) x) ^ 2 *
      (2 * normSq0S g x 2 (metricRicciAt g x) - metricScalarAt g x ^ 2))| ≤
      (9 * K₀ ^ 2 + 2 * C * η) * metricScalarAt g x ^ 3 := by
    rw [abs_le]
    constructor <;> nlinarith [hident, hsum, hnn, hρ, hρ0, hR3]
  rw [abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2), abs_mul, abs_of_nonneg (sq_nonneg _)] at key
  linarith

/-- The square of the norm of the Ricci tensor is `R²/2` up to `O(u^(-3))`:
`|∇F|⁴ |2 |Ric|² - R²| ≤ K / u³`. -/
theorem steady_ricci_normSq_roundness (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧ ∃ K : ℝ, 0 < K ∧ ∀ x : M,
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) ^ 2 *
          |2 * normSq0S g x 2 (metricRicciAt g x) - metricScalarAt g x ^ 2| ≤
        K / shiftedPotential f p x ^ 3 := by
  obtain ⟨p, a, B, _ha, hB, hu, hb⟩ := steady_scalar_potential_comparison h
  obtain ⟨K, hK, hbound⟩ := steady_ricci_normSq_scalar_bound h
  refine ⟨p, hu, K * B ^ 3, by positivity, fun x => ?_⟩
  have hux : 0 < shiftedPotential f p x := lt_of_lt_of_le zero_lt_one (hu x)
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hp : metricScalarAt g x ^ 3 ≤ (B / shiftedPotential f p x) ^ 3 :=
    pow_le_pow_left₀ hR.le (hb x).2 3
  calc _ ≤ K * metricScalarAt g x ^ 3 := hbound x
    _ ≤ K * (B / shiftedPotential f p x) ^ 3 := mul_le_mul_of_nonneg_left hp hK.le
    _ = _ := by rw [div_pow]; ring

/-- The equation of the scalar curvature with a rate (the main term of Lemma 2.9 of the
paper): `|∇F|⁴ |ΔR + ⟨∇F, ∇R⟩ + R²| ≤ K / u³`. The weighted Laplacian of the library is
taken with the potential `f = -F` of the soliton. -/
theorem steady_scalar_equation_roundness (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧ ∃ K : ℝ, 0 < K ∧ ∀ x : M,
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) ^ 2 *
          |weightedLaplacian g f
              ⟨(fun b : M => metricScalarAt g b), metricScalar_smooth g⟩ x +
            metricScalarAt g x ^ 2| ≤
        K / shiftedPotential f p x ^ 3 := by
  obtain ⟨p, hu, K, hK, hbound⟩ := steady_ricci_normSq_roundness h
  refine ⟨p, hu, K, hK, fun x => ?_⟩
  have hw := gradientRicciSoliton_weightedLaplacian_scalar h.steady x
  rw [hw, zero_mul, zero_sub]
  have e : -(2 * normSq0S g x 2 (metricRicciAt g x)) + metricScalarAt g x ^ 2 =
      -(2 * normSq0S g x 2 (metricRicciAt g x) - metricScalarAt g x ^ 2) := by ring
  rw [e, abs_neg]
  exact hbound x

end BryantVerification.Roundness
