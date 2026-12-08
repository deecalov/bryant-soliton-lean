import BryantSymmetry.RicciGradientSlotNabla
import BryantSymmetry.RicciRoundnessEstimate
import DifferentialGeometry.Geometry.Connection.MetricTrace.CovariantTwoTensor

/-! The roundness of the covariant derivative of the Ricci tensor, with the trace identified
(the second half of Lemma 2.8 of Brendle's paper, in the Euclidean charts).

For `N = ∇φ`, every direction `D` and `a, b` orthogonal to `N`
`|N|² |(∇_D Ric)(a, b) - (1/2) dR(D) g(a, b)| ≤ K R² |N| |D| |a| |b|`,
and `|(∇_D Ric)(N, Y)| ≤ K R² |D| |Y|` for all `D, Y`. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The bound of `s |Δ|` from the bound of `s Δ + ρ γ` and the bounds of `ρ` and `γ`. -/
theorem nabla_trace_real {s Δ ρ γ K₁ K₅ R n d α β : ℝ} (hs : 0 ≤ s)
    (h1 : |s * Δ + ρ * γ| ≤ K₁ * R ^ 2 * (n * d * α * β))
    (h5 : |ρ| ≤ K₅ * R ^ 2 * (d * n)) (hγ : |γ| ≤ α * β) :
    s * |Δ| ≤ (K₁ + K₅) * R ^ 2 * (n * d * α * β) := by
  have h0 : s * |Δ| = |s * Δ| := by rw [abs_mul, abs_of_nonneg hs]
  have t : |s * Δ| ≤ |s * Δ + ρ * γ| + |ρ * γ| := by
    have h := abs_sub (s * Δ + ρ * γ) (ρ * γ)
    rwa [add_sub_cancel_right] at h
  have h2 : |ρ * γ| ≤ K₅ * R ^ 2 * (d * n) * (α * β) := by
    rw [abs_mul]
    exact mul_le_mul h5 hγ (abs_nonneg _) ((abs_nonneg _).trans h5)
  calc s * |Δ| = |s * Δ| := h0
    _ ≤ |s * Δ + ρ * γ| + |ρ * γ| := t
    _ ≤ K₁ * R ^ 2 * (n * d * α * β) + K₅ * R ^ 2 * (d * n) * (α * β) := add_le_add h1 h2
    _ = (K₁ + K₅) * R ^ 2 * (n * d * α * β) := by ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩
private local instance : IsManifold (𝓡 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance : IsManifold (𝓡 3) 2 M := IsManifold.of_le (n := ∞) (by decide)
private local instance : IsManifold (𝓡 3) ((∞ : WithTop ℕ∞) + 1) M := by
  change IsManifold (𝓡 3) ∞ M
  infer_instance

omit [SigmaCompactSpace M] in
/-- The inequality of Cauchy and Schwarz for the metric of the Euclidean charts. -/
theorem r17_abs_inner_le (x : M) (a b : TangentSpace (𝓡 3) x) :
    |(r17ThreeMetric g).inner x a b| ≤
      Real.sqrt ((r17ThreeMetric g).inner x a a) *
        Real.sqrt ((r17ThreeMetric g).inner x b b) := by
  rw [r17ThreeMetric_inner, r17ThreeMetric_inner, r17ThreeMetric_inner]
  exact abs_metric_inner_le g x _ _

omit [SigmaCompactSpace M] in
/-- The trace of `∇_D Ric` in an orthonormal basis is the differential of the scalar
curvature on `D`. -/
theorem nablaRicTrace_eq_differential (G : SmoothRiemannianMetric (𝓡 3) M) (x : M)
    (basis : Module.Basis (Fin 3) ℝ (TangentSpace (𝓡 3) x))
    (horth : OrthonormalBasisAt G x basis) (D : TangentSpace (𝓡 3) x) :
    nablaRicTrace G x basis D =
      differential1FormFun (fun y : M => metricScalarAt G y) x (fun _ : Fin 1 => D) := by
  have hON : ∀ i j, G.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0 :=
    fun i j => horth i j
  have hinv := metricInverseInBasis_identity_of_orthonormal G basis hON
  have hmc : IsMetricCompatible (metricCov G) G :=
    leviCivitaConnectionOfMetric_isMetricCompatible G
  have hd := differential_metricTrace_eq_trace_totalNabla_inBasis (metricCov G) G hmc
    (metricRicci G) basis identityInvMetric hinv D
  have hd' : differential1FormFun (fun y : M => metricScalarAt G y) x (fun _ : Fin 1 => D) =
      ∑ i, ∑ j, identityInvMetric i j *
        metricNabla0S G (metricRicci G) x (vec3 D (basis i) (basis j)) := hd
  rw [hd', sum_identityInvMetric]
  rfl

/-- The norm of the second covariant derivative of the Ricci tensor of the soliton, in the
Euclidean charts, is at most `C R²`. -/
theorem steady_three_nabla2Ric_norm_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ C : ℝ, 0 < C ∧ ∀ x : M,
      Real.sqrt (normSq0S (r17ThreeMetric g) x 4
        (metricNabla0S (r17ThreeMetric g)
          (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g))) x)) ≤
        C * metricScalarAt g x ^ 2 := by
  obtain ⟨C₂, hC₂, hjet⟩ := exists_universal_mixed_jet_bound_unconditional 2 0
  refine ⟨27 * C₂, by positivity, fun x => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hmix := hjet kappa (steadyPointed h x) (steady_three_kappa h x) 0 le_rfl x
  have hw : mixedCurvatureWeight 2 0 = ((2 : ℕ) : ℝ) := by
    simp only [mixedCurvatureWeight]; norm_num
  rw [steadyPointed_scalar, hw, Real.rpow_natCast] at hmix
  have hmix0 : 0 ≤ mixedCurvatureNorm (steadyPointed h x).S 2 0 0 x := Real.sqrt_nonneg _
  have hsq := steadyPointed_nabla2Ric_normSq_le h x 0 x
  rw [steadyPointed_metric_zero] at hsq
  have h27 : (3 : ℝ) ^ 6 * mixedCurvatureNorm (steadyPointed h x).S 2 0 0 x ^ 2 =
      (27 * mixedCurvatureNorm (steadyPointed h x).S 2 0 0 x) ^ 2 := by ring
  rw [h27] at hsq
  have h1 := Real.sqrt_le_sqrt hsq
  rw [Real.sqrt_sq (by positivity)] at h1
  calc _ ≤ 27 * mixedCurvatureNorm (steadyPointed h x).S 2 0 0 x := h1
    _ ≤ 27 * (C₂ * metricScalarAt g x ^ 2) := mul_le_mul_of_nonneg_left hmix (by norm_num)
    _ = 27 * C₂ * metricScalarAt g x ^ 2 := by ring

/-- The Hessian of the scalar curvature of the soliton, in the Euclidean charts:
`|(∇dR)(D, Y)| ≤ K R² |D| |Y|`. -/
theorem steady_three_scalar_hessian_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (D Y : TangentSpace (𝓡 3) x),
      |metricNabla0S (r17ThreeMetric g)
          (duSec (fun y : M => metricScalarAt (r17ThreeMetric g) y)
            (metricScalar_smooth (r17ThreeMetric g))) x (vec2 D Y)| ≤
        K * metricScalarAt g x ^ 2 *
          (Real.sqrt ((r17ThreeMetric g).inner x D D) *
            Real.sqrt ((r17ThreeMetric g).inner x Y Y)) := by
  obtain ⟨C, hC, hn2⟩ := steady_three_nabla2Ric_norm_bound h
  refine ⟨9 * C, by positivity, fun x D Y => ?_⟩
  have hA0 : ∀ y : M, metricTraceFirstTwoField (r17ThreeMetric g)
      (metricRicci (r17ThreeMetric g)) y Fin.elim0 = metricScalarAt (r17ThreeMetric g) y := by
    intro y
    rw [metricTraceFirstTwoField_apply, metricTraceFirstTwo0STensor_apply,
      traceFirstTwo_elim0, metricRicci_apply, metricScalarAt_def]
  have h1 := iterCov_zeroTensor_one_eq_duSec (r17ThreeMetric g)
    (metricTraceFirstTwoField (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)))
    (fun y : M => metricScalarAt (r17ThreeMetric g) y)
    (metricScalar_smooth (r17ThreeMetric g)) hA0
  have h2 : iterCov (r17ThreeMetric g) 0
      (metricTraceFirstTwoField (r17ThreeMetric g) (metricRicci (r17ThreeMetric g))) 2 =
      metricNabla0S (r17ThreeMetric g)
        (duSec (fun y : M => metricScalarAt (r17ThreeMetric g) y)
          (metricScalar_smooth (r17ThreeMetric g))) := by
    rw [iterCov_succ, h1]
    rfl
  have hb := iterCov_metricTrace_normSq_le (r17ThreeMetric g)
    (metricRicci (r17ThreeMetric g)) 2 x
  have hn : (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) : ℝ) = 3 := by simp
  rw [hn] at hb
  have hb' : normSq0S (r17ThreeMetric g) x 2
      (metricNabla0S (r17ThreeMetric g)
        (duSec (fun y : M => metricScalarAt (r17ThreeMetric g) y)
          (metricScalar_smooth (r17ThreeMetric g))) x) ≤
      (3 : ℝ) ^ 4 * normSq0S (r17ThreeMetric g) x 4
        (metricNabla0S (r17ThreeMetric g)
          (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g))) x) := by
    rw [← h2]
    exact hb
  have e : (3 : ℝ) ^ 4 * normSq0S (r17ThreeMetric g) x 4
      (metricNabla0S (r17ThreeMetric g)
        (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g))) x) =
      (9 * Real.sqrt (normSq0S (r17ThreeMetric g) x 4
        (metricNabla0S (r17ThreeMetric g)
          (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g))) x))) ^ 2 := by
    rw [mul_pow, Real.sq_sqrt (normSq0S_nonneg _ _ _ _)]
    norm_num
  have h3 := Real.sqrt_le_sqrt hb'
  rw [e, Real.sqrt_sq (by positivity)] at h3
  have hsqrt := h3.trans (mul_le_mul_of_nonneg_left (hn2 x) (by norm_num : (0:ℝ) ≤ 9))
  obtain ⟨basis, hON⟩ := exists_orthonormal_basis (I := 𝓡 3) (r17ThreeMetric g) x
  have habs := abs_apply_le_sqrt_normSq0S (r17ThreeMetric g) x 2 basis hON
    (metricNabla0S (r17ThreeMetric g)
      (duSec (fun y : M => metricScalarAt (r17ThreeMetric g) y)
        (metricScalar_smooth (r17ThreeMetric g))) x) (vec2 D Y)
  have hprod : (∏ c : Fin 2,
      Real.sqrt ((r17ThreeMetric g).inner x (vec2 D Y c) (vec2 D Y c))) =
      Real.sqrt ((r17ThreeMetric g).inner x D D) *
        Real.sqrt ((r17ThreeMetric g).inner x Y Y) := by
    rw [Fin.prod_univ_two]
    rfl
  rw [hprod] at habs
  exact (habs.trans (mul_le_mul_of_nonneg_right hsqrt (by positivity))).trans
    (le_of_eq (by ring))

/-- The covariant derivative of the Ricci tensor of the soliton with the gradient of the
potential in a slot: `|(∇_D Ric)(N, Y)| ≤ K R² |D| |Y|`. -/
theorem steady_three_nablaRic_gradient_slot_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (D Y : TangentSpace (𝓡 3) x),
      |metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)) x
          (vec3 D (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) Y)| ≤
        K * metricScalarAt g x ^ 2 *
          (Real.sqrt ((r17ThreeMetric g).inner x D D) *
            Real.sqrt ((r17ThreeMetric g).inner x Y Y)) := by
  obtain ⟨KH, hKH, hH⟩ := steady_three_scalar_hessian_bound h
  obtain ⟨KR, hKR, hRic⟩ := steady_three_ricci_operator_bound h
  obtain ⟨KV, hKV, hV⟩ := steady_three_gradient_cov_bound h
  refine ⟨KH / 2 + KR * KV, by positivity, fun x D Y => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  exact gradient_slot_real hKR.le hR.le (Real.sqrt_nonneg _)
    (soliton_nablaRic_gradient_slot (steady_three_soliton h) x D Y) (hH x D Y)
    (hRic x (LeviCivita (r17ThreeMetric g)
      (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D) Y) (hV x D)

/-- The roundness of the covariant derivative of the Ricci tensor on the plane orthogonal
to the gradient of the potential, with the trace identified: for `a, b` orthogonal to
`N = ∇φ`, `|N|² |(∇_D Ric)(a, b) - (1/2) dR(D) g(a, b)| ≤ K R² |N| |D| |a| |b|`. -/
theorem steady_three_nabla_ricci_roundness (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (D a b : TangentSpace (𝓡 3) x),
      (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) a = 0 →
      (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) b = 0 →
      (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
            (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) *
          |metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)) x (vec3 D a b) -
            differential1FormFun (fun y : M => metricScalarAt (r17ThreeMetric g) y) x
                (fun _ : Fin 1 => D) / 2 *
              (r17ThreeMetric g).inner x a b| ≤
        K * metricScalarAt g x ^ 2 *
          (Real.sqrt ((r17ThreeMetric g).inner x
              (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
              (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)) *
            Real.sqrt ((r17ThreeMetric g).inner x D D) *
            Real.sqrt ((r17ThreeMetric g).inner x a a) *
            Real.sqrt ((r17ThreeMetric g).inner x b b)) := by
  obtain ⟨K₁, hK₁, h1⟩ := steady_three_nabla_roundness h
  obtain ⟨K₅, hK₅, h5⟩ := steady_three_nablaRic_gradient_slot_bound h
  refine ⟨K₁ + K₅, by positivity, fun x D a b ha hb => ?_⟩
  have hdim : Module.finrank ℝ (TangentSpace (𝓡 3) x) = 3 := by
    change Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 3
    simp
  obtain ⟨basis, horth⟩ := exists_orthonormalBasisAt (r17ThreeMetric g) x hdim
  have hb1 := h1 x basis horth D a b ha hb
  rw [nablaRicTrace_eq_differential (r17ThreeMetric g) x basis horth D] at hb1
  have hs0 : 0 ≤ (r17ThreeMetric g).inner x
      (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
      (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) := by
    rcases eq_or_ne (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) 0 with hz | hz
    · rw [hz]
      simp
    · exact ((r17ThreeMetric g).pos x _ hz).le
  exact nabla_trace_real hs0 hb1
    (h5 x D (gradFun (r17ThreeMetric g) (r17ThreePotential f) x))
    (r17_abs_inner_le x a b)

/-- The same in terms of the shifted potential: the right side is `K / u²` times the
lengths. -/
theorem steady_three_nabla_ricci_roundness_potential (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧ ∃ K : ℝ, 0 < K ∧
      ∀ (x : M) (D a b : TangentSpace (𝓡 3) x),
      (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) a = 0 →
      (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) b = 0 →
      (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
            (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) *
          |metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)) x (vec3 D a b) -
            differential1FormFun (fun y : M => metricScalarAt (r17ThreeMetric g) y) x
                (fun _ : Fin 1 => D) / 2 *
              (r17ThreeMetric g).inner x a b| ≤
        K / shiftedPotential f p x ^ 2 *
          (Real.sqrt ((r17ThreeMetric g).inner x
              (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
              (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)) *
            Real.sqrt ((r17ThreeMetric g).inner x D D) *
            Real.sqrt ((r17ThreeMetric g).inner x a a) *
            Real.sqrt ((r17ThreeMetric g).inner x b b)) := by
  obtain ⟨p, a₀, B, _ha, hB, hu, hbR⟩ := steady_scalar_potential_comparison h
  obtain ⟨K, hK, hbound⟩ := steady_three_nabla_ricci_roundness h
  refine ⟨p, hu, K * B ^ 2, by positivity, fun x D a b ha hb => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hp : metricScalarAt g x ^ 2 ≤ (B / shiftedPotential f p x) ^ 2 :=
    pow_le_pow_left₀ hR.le (hbR x).2 2
  have hcoef : K * metricScalarAt g x ^ 2 ≤ K * B ^ 2 / shiftedPotential f p x ^ 2 := by
    calc K * metricScalarAt g x ^ 2 ≤ K * (B / shiftedPotential f p x) ^ 2 :=
          mul_le_mul_of_nonneg_left hp hK.le
      _ = K * B ^ 2 / shiftedPotential f p x ^ 2 := by rw [div_pow]; ring
  exact (hbound x D a b ha hb).trans
    (mul_le_mul_of_nonneg_right hcoef (by positivity))

end BryantVerification.Roundness
