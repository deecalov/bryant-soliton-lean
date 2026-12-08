import BryantSymmetry.NablaRmThreeFormula

/-! The roundness of the covariant derivative of the Ricci tensor on the levels of the
potential, in the Euclidean charts.

For `N = ∇φ`, a direction `D` and vectors `a, b` orthogonal to `N`
`|N|² ((∇_D Ric)(a, b) - (τ_D/2) g(a, b)) + (∇_D Ric)(N, N) g(a, b)`
is `(∇_D Rm)(N, a, b, N)`, which by the derivative of the commutation identity is
`(∇²Ric)(D, N, a, b) - (∇²Ric)(D, a, N, b) - Rm(N, a, b, ∇_D N)`, of the order `R²`.
Here `τ_D` is the trace of `∇_D Ric`. So the part of `∇_D Ric` on the tangent plane of the
level which is not a multiple of the metric is `O(R²)`, while `∇Ric` itself is of the order
`R^(3/2)`. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- From `v² ≤ c d v` and `v ≥ 0`: `v ≤ c d`. -/
theorem sqrt_bound_real {v q c d : ℝ} (hv : 0 ≤ v) (hss : v * v = q) (hle : q ≤ c * (d * v))
    (hc : 0 ≤ c * d) : v ≤ c * d := by
  rcases hv.lt_or_eq with hpos | hzero
  · have h1 : v * v ≤ c * d * v := by
      rw [hss]
      calc q ≤ c * (d * v) := hle
        _ = c * d * v := by ring
    exact le_of_mul_le_mul_right h1 hpos
  · rw [← hzero]
    exact hc

/-- The sum of the three bounds in the roundness of the derivative. -/
theorem nabla_roundness_real {T1 T2 Rm K₂ K₀ KV R n d a b v : ℝ} (hK₀ : 0 ≤ K₀) (hR : 0 ≤ R)
    (hn : 0 ≤ n) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (b1 : |T1| ≤ K₂ * R ^ 2 * (d * n * a * b)) (b2 : |T2| ≤ K₂ * R ^ 2 * (d * a * n * b))
    (b3 : |Rm| ≤ K₀ * R * (n * a * b * v)) (b4 : v ≤ KV * R * d) :
    |T1 - T2 - Rm| ≤ (2 * K₂ + K₀ * KV) * R ^ 2 * (n * d * a * b) := by
  have h3 : |Rm| ≤ K₀ * R * (n * a * b) * (KV * R * d) := by
    have hnn : 0 ≤ K₀ * R * (n * a * b) := by positivity
    calc |Rm| ≤ K₀ * R * (n * a * b * v) := b3
      _ = K₀ * R * (n * a * b) * v := by ring
      _ ≤ K₀ * R * (n * a * b) * (KV * R * d) := mul_le_mul_of_nonneg_left b4 hnn
  have t1 := abs_sub (T1 - T2) Rm
  have t2 := abs_sub T1 T2
  calc |T1 - T2 - Rm| ≤ |T1 - T2| + |Rm| := t1
    _ ≤ |T1| + |T2| + |Rm| := by linarith
    _ ≤ K₂ * R ^ 2 * (d * n * a * b) + K₂ * R ^ 2 * (d * a * n * b) +
        K₀ * R * (n * a * b) * (KV * R * d) := by linarith
    _ = (2 * K₂ + K₀ * KV) * R ^ 2 * (n * d * a * b) := by ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩

/-- The norm of the curvature tensor of the soliton flow is the jet norm of order zero of
the library. -/
theorem steadyPointed_mixed_zero_zero (h : SteadyNoncollapsed3 g f kappa) (p : M) (t : ℝ)
    (x : M) :
    mixedCurvatureNorm (steadyPointed h p).S 0 0 t x =
      Real.sqrt (normSq0S ((steadyPointed h p).S.base.metric t) x 4
        (metricRm04 ((steadyPointed h p).S.base.metric t) x)) := rfl

/-- The square of the norm of the curvature tensor of the soliton, in the Euclidean charts,
is at most `C₀² R²`. -/
theorem steady_three_rm04_normSq_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ C₀ : ℝ, 0 < C₀ ∧ ∀ x : M,
      Real.sqrt (normSq0S (r17ThreeMetric g) x 4 (metricRm04 (r17ThreeMetric g) x)) ≤
        C₀ * metricScalarAt g x := by
  obtain ⟨C₀, hC₀, hjet⟩ := exists_universal_mixed_jet_bound_unconditional 0 0
  refine ⟨C₀, hC₀, fun x => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hmix := hjet kappa (steadyPointed h x) (steady_three_kappa h x) 0 le_rfl x
  have hw : mixedCurvatureWeight 0 0 = 1 := by
    simp only [mixedCurvatureWeight]; norm_num
  rw [steadyPointed_scalar, hw, Real.rpow_one] at hmix
  have he := steadyPointed_mixed_zero_zero h x 0 x
  rw [steadyPointed_metric_zero] at he
  rw [← he]
  exact hmix

/-- The curvature tensor of the soliton on four vectors, in the Euclidean charts. -/
theorem steady_three_rm04_scalar_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (X Y Z W : TangentSpace (𝓡 3) x),
      |metricRm04 (r17ThreeMetric g) x (vec4 X Y Z W)| ≤
        K * metricScalarAt g x *
          (Real.sqrt ((r17ThreeMetric g).inner x X X) *
            Real.sqrt ((r17ThreeMetric g).inner x Y Y) *
            Real.sqrt ((r17ThreeMetric g).inner x Z Z) *
            Real.sqrt ((r17ThreeMetric g).inner x W W)) := by
  obtain ⟨C₀, hC₀, hnorm⟩ := steady_three_rm04_normSq_bound h
  refine ⟨C₀, hC₀, fun x X Y Z W => ?_⟩
  obtain ⟨basis, hON⟩ := exists_orthonormal_basis (I := 𝓡 3) (r17ThreeMetric g) x
  have habs := abs_apply_le_sqrt_normSq0S (r17ThreeMetric g) x 4 basis hON
    (metricRm04 (r17ThreeMetric g) x) (vec4 X Y Z W)
  have hprod : (∏ a : Fin 4,
      Real.sqrt ((r17ThreeMetric g).inner x (vec4 X Y Z W a) (vec4 X Y Z W a))) =
      Real.sqrt ((r17ThreeMetric g).inner x X X) *
        Real.sqrt ((r17ThreeMetric g).inner x Y Y) *
        Real.sqrt ((r17ThreeMetric g).inner x Z Z) *
        Real.sqrt ((r17ThreeMetric g).inner x W W) := by
    rw [Fin.prod_univ_four]
    rfl
  rw [hprod] at habs
  exact habs.trans (mul_le_mul_of_nonneg_right (hnorm x) (by positivity))

/-- The Ricci tensor of the soliton on two vectors, in the Euclidean charts. -/
theorem steady_three_ricci_operator_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (a b : TangentSpace (𝓡 3) x),
      |ricciTensor (r17ThreeMetric g) x a b| ≤
        K * metricScalarAt g x *
          (Real.sqrt ((r17ThreeMetric g).inner x a a) *
            Real.sqrt ((r17ThreeMetric g).inner x b b)) := by
  obtain ⟨C₀, hC₀, hnorm⟩ := steady_three_rm04_normSq_bound h
  refine ⟨9 * C₀, by positivity, fun x a b => ?_⟩
  obtain ⟨basis, hON⟩ := exists_orthonormal_basis (I := 𝓡 3) (r17ThreeMetric g) x
  have hric : normSq0S (r17ThreeMetric g) x 2 (metricRicciAt (r17ThreeMetric g) x) ≤
      (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) : ℝ) ^ 4 *
        normSq0S (r17ThreeMetric g) x 4 (metricRm04 (r17ThreeMetric g) x) :=
    ricciSq_le_rm04 (r17ThreeMetric g) (r17ThreeMetric g) x
  have hn : (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) : ℝ) = 3 := by simp
  rw [hn] at hric
  have hsqrt : Real.sqrt (normSq0S (r17ThreeMetric g) x 2
      (metricRicciAt (r17ThreeMetric g) x)) ≤ 9 * (C₀ * metricScalarAt g x) := by
    have h1 := Real.sqrt_le_sqrt hric
    have e : (3 : ℝ) ^ 4 * normSq0S (r17ThreeMetric g) x 4
        (metricRm04 (r17ThreeMetric g) x) =
        (9 * Real.sqrt (normSq0S (r17ThreeMetric g) x 4
          (metricRm04 (r17ThreeMetric g) x))) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt (normSq0S_nonneg _ _ _ _)]
      norm_num
    rw [e, Real.sqrt_sq (by positivity)] at h1
    exact h1.trans (mul_le_mul_of_nonneg_left (hnorm x) (by norm_num))
  have habs := abs_apply_le_sqrt_normSq0S (r17ThreeMetric g) x 2 basis hON
    (metricRicciAt (r17ThreeMetric g) x) (vec2 a b)
  have hprod : (∏ c : Fin 2,
      Real.sqrt ((r17ThreeMetric g).inner x (vec2 a b c) (vec2 a b c))) =
      Real.sqrt ((r17ThreeMetric g).inner x a a) *
        Real.sqrt ((r17ThreeMetric g).inner x b b) := by
    rw [Fin.prod_univ_two]
    rfl
  rw [hprod, metricRicciAt_apply_eq_ricciTensor] at habs
  calc _ ≤ Real.sqrt (normSq0S (r17ThreeMetric g) x 2 (metricRicciAt (r17ThreeMetric g) x)) *
        (Real.sqrt ((r17ThreeMetric g).inner x a a) *
          Real.sqrt ((r17ThreeMetric g).inner x b b)) := habs
    _ ≤ 9 * (C₀ * metricScalarAt g x) *
        (Real.sqrt ((r17ThreeMetric g).inner x a a) *
          Real.sqrt ((r17ThreeMetric g).inner x b b)) :=
      mul_le_mul_of_nonneg_right hsqrt (by positivity)
    _ = _ := by ring

/-- The covariant derivative of the gradient of the potential: `|∇_D ∇φ| ≤ K R |D|`. -/
theorem steady_three_gradient_cov_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (D : TangentSpace (𝓡 3) x),
      Real.sqrt ((r17ThreeMetric g).inner x
          (LeviCivita (r17ThreeMetric g)
            (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D)
          (LeviCivita (r17ThreeMetric g)
            (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D)) ≤
        K * metricScalarAt g x * Real.sqrt ((r17ThreeMetric g).inner x D D) := by
  obtain ⟨K, hK, hric⟩ := steady_three_ricci_operator_bound h
  refine ⟨K, hK, fun x D => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hhess := hessFun_eq_cov_grad (r17ThreeMetric g) (r17ThreePotential f).contMDiff
    (x := x) D
    (LeviCivita (r17ThreeMetric g)
      (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D)
  have hsol := (steady_three_soliton h) x D
    (LeviCivita (r17ThreeMetric g)
      (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D)
  simp only [zero_div, zero_mul] at hsol
  have hb := hric x D
    (LeviCivita (r17ThreeMetric g)
      (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D)
  have hVV : (r17ThreeMetric g).inner x
      (LeviCivita (r17ThreeMetric g)
        (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D)
      (LeviCivita (r17ThreeMetric g)
        (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D) =
      hessFun (r17ThreeMetric g) (r17ThreePotential f) x D
        (LeviCivita (r17ThreeMetric g)
          (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D) := hhess.symm
  have hVR := hVV.trans (eq_neg_of_add_eq_zero_right hsol)
  have hnn : 0 ≤ (r17ThreeMetric g).inner x
      (LeviCivita (r17ThreeMetric g)
        (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D)
      (LeviCivita (r17ThreeMetric g)
        (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D) := by
    rcases eq_or_ne (LeviCivita (r17ThreeMetric g)
      (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D) 0 with hz | hz
    · rw [hz]
      simp
    · exact ((r17ThreeMetric g).pos x _ hz).le
  have hle := (hVR.le.trans (neg_le_abs _)).trans hb
  exact sqrt_bound_real (Real.sqrt_nonneg _) (Real.mul_self_sqrt hnn) hle
    (mul_nonneg (mul_nonneg hK.le hR.le) (Real.sqrt_nonneg _))

/-- The roundness of the covariant derivative of the Ricci tensor on the plane orthogonal
to the gradient of the potential, in the Euclidean charts. -/
theorem steady_three_nabla_roundness (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M)
      (basis : Module.Basis (Fin 3) ℝ (TangentSpace (𝓡 3) x)),
      OrthonormalBasisAt (r17ThreeMetric g) x basis →
      ∀ D a b : TangentSpace (𝓡 3) x,
      (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) a = 0 →
      (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) b = 0 →
      |(r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
            (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) *
          (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)) x (vec3 D a b) -
            nablaRicTrace (r17ThreeMetric g) x basis D / 2 *
              (r17ThreeMetric g).inner x a b) +
        metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)) x
            (vec3 D (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
              (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)) *
          (r17ThreeMetric g).inner x a b| ≤
        K * metricScalarAt g x ^ 2 *
          (Real.sqrt ((r17ThreeMetric g).inner x
              (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
              (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)) *
            Real.sqrt ((r17ThreeMetric g).inner x D D) *
            Real.sqrt ((r17ThreeMetric g).inner x a a) *
            Real.sqrt ((r17ThreeMetric g).inner x b b)) := by
  obtain ⟨K₂, hK₂, h2⟩ := steady_three_nabla2Ric_scalar_bound h
  obtain ⟨K₀, hK₀, hRm⟩ := steady_three_rm04_scalar_bound h
  obtain ⟨KV, hKV, hV⟩ := steady_three_gradient_cov_bound h
  refine ⟨2 * K₂ + K₀ * KV, by positivity, fun x basis horth D a b ha hb => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hform := nablaRm04_normal_tangential (r17ThreeMetric g) x basis horth D
    (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) a b ha hb
  have hcomm := soliton_nabla2Ric_comm (steady_three_soliton h) x D
    (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) a b
  have e := eq_sub_of_add_eq hcomm.symm
  rw [← hform, e]
  exact nabla_roundness_real hK₀.le hR.le (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
    (Real.sqrt_nonneg _)
    (h2 x D (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) a b)
    (h2 x D a (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) b)
    (hRm x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) a b
      (LeviCivita (r17ThreeMetric g)
        (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D))
    (hV x D)

end BryantVerification.Roundness