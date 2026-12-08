import BryantSymmetry.ScalarEquationTrace

/-! The Hessian of the scalar curvature of the soliton with the gradient of the potential
in a slot, in the Euclidean charts: `|(∇dR)(D, N)| ≤ K R² √R |D|`.

The equation `dR(N) = tr(∇dR) + 2 |Ric|²` is differentiated in a direction `D`:
`(∇dR)(D, N) + dR(∇_D N) = d(tr ∇dR)(D) + 2 d(|Ric|²)(D)`. The first term on the right is
a third derivative of the scalar curvature, the second is at most `4 |Ric| |∇Ric| |D|`, and
`dR(∇_D N)` is at most `K R^(3/2) · K R |D|`. In particular `(∇dR)(N, N)` is of the order
`R^(5/2)`, while the Hessian of the scalar curvature is of the order `R²`. -/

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

/-- The sum of the three bounds for `(∇dR)(D, N)`. -/
theorem hessian_gradient_real {T l u w KL KU KG KV R σ d v : ℝ} (hKG : 0 ≤ KG) (hR : 0 ≤ R)
    (hσ : 0 ≤ σ) (hT : T = l + 2 * u - w) (h1 : |l| ≤ KL * (R ^ 2 * σ) * d)
    (h2 : |u| ≤ KU * (R ^ 2 * σ) * d) (h3 : |w| ≤ 2 * (KG * (R * σ) * v))
    (h4 : v ≤ KV * R * d) :
    |T| ≤ (KL + 2 * KU + 2 * KG * KV) * (R ^ 2 * σ) * d := by
  have h3' : |w| ≤ 2 * (KG * (R * σ) * (KV * R * d)) :=
    h3.trans (mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_left h4 (mul_nonneg hKG (mul_nonneg hR hσ))) (by norm_num))
  have t1 := abs_sub (l + 2 * u) w
  have t2 := abs_add_le l (2 * u)
  have e : |2 * u| = 2 * |u| := by rw [abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2)]
  rw [hT]
  calc |l + 2 * u - w| ≤ |l + 2 * u| + |w| := t1
    _ ≤ |l| + 2 * |u| + |w| := by rw [← e]; linarith
    _ ≤ KL * (R ^ 2 * σ) * d + 2 * (KU * (R ^ 2 * σ) * d) +
        2 * (KG * (R * σ) * (KV * R * d)) := by linarith
    _ = (KL + 2 * KU + 2 * KG * KV) * (R ^ 2 * σ) * d := by ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩
private local instance : IsManifold (𝓡 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance : IsManifold (𝓡 3) 2 M := IsManifold.of_le (n := ∞) (by decide)

/-- The covariant derivative of a field of one-forms with a vector field in its slot. -/
theorem nabla_partialEval_zero_apply (G : SmoothRiemannianMetric (𝓡 3) M)
    (A : Tensor0SField (I := 𝓡 3) (M := M) (n := ∞) 1)
    (Y : ContMDiffSection (𝓡 3) (EuclideanSpace ℝ (Fin 3)) ∞
      (TangentSpace (𝓡 3) : M → Type _)) (x : M) (a : TangentSpace (𝓡 3) x) :
    metricNabla0S G (partialEval0SField A Y) x (fun _ : Fin 1 => a) =
      metricNabla0S G A x (vec2 a (Y x)) + A x (fun _ : Fin 1 => LeviCivita G Y x a) := by
  obtain ⟨asec, hasec⟩ := ContMDiffSection.exists_eq_at
    (I := 𝓡 3) (F := EuclideanSpace ℝ (Fin 3)) (V := TangentSpace (𝓡 3)) (n := (⊤ : ℕ∞)) x a
  have hA : TotalNabla0SRealizes 1 (metricCov G) A (metricNabla0S G A) :=
    totalNabla0S_realizes _ _ _ _
  have hI : TotalNabla0SRealizes 0 (metricCov G) (partialEval0SField A Y)
      (metricNabla0S G (partialEval0SField A Y)) := totalNabla0S_realizes _ _ _ _
  have hleft := hI asec x (Fin.elim0 : Fin 0 → TangentSpace (𝓡 3) x)
  rw [hasec] at hleft
  have hcons : (Fin.cons a (Fin.elim0 : Fin 0 → TangentSpace (𝓡 3) x) :
      Fin 1 → TangentSpace (𝓡 3) x) = fun _ : Fin 1 => a := by
    funext i
    fin_cases i
    rfl
  rw [hcons] at hleft
  have hright := congrArg (fun T => T (Fin.elim0 : Fin 0 → TangentSpace (𝓡 3) x))
    (nabla_partialEval0S (metricCov G) A (metricNabla0S G A) hA asec Y x)
  rw [Tensor0SSpace.add_apply, freezeFirstTwoArgs0S_apply, tensor0S_curry_apply_cons,
    hasec] at hright
  have hfirst : metricTraceInput a (Y x) (Fin.elim0 : Fin 0 → TangentSpace (𝓡 3) x) =
      vec2 a (Y x) := by
    funext q
    fin_cases q <;> rfl
  have hsecond : (Fin.cons ((metricCov G (fun y : M => Y y) x) a)
      (Fin.elim0 : Fin 0 → TangentSpace (𝓡 3) x) : Fin 1 → TangentSpace (𝓡 3) x) =
      fun _ : Fin 1 => (metricCov G (fun y : M => Y y) x) a := by
    funext i
    fin_cases i
    rfl
  rw [hfirst, hsecond] at hright
  rw [hleft]
  exact hright

/-- The Hessian of the scalar curvature of a steady gradient soliton with the gradient of
the potential in its second slot. -/
theorem soliton_scalarHess_gradient {G : SmoothRiemannianMetric (𝓡 3) M}
    {φ : C^∞⟮𝓡 3, M; ℝ⟯} (hs : gradientRicciSoliton G φ 0) (x : M)
    (D : TangentSpace (𝓡 3) x) :
    scalarHess G x (vec2 D (gradFun G φ x)) =
      metricNabla0S G (scalarLapField G) x (fun _ : Fin 1 => D) +
        2 * duSec (fun y : M => normSq0S G y 2 (metricRicci G y)) (ricciNorm_smooth hs) x
          (fun _ : Fin 1 => D) -
        scalarDu G x (fun _ : Fin 1 => LeviCivita G (gradSection G φ) x D) := by
  obtain ⟨Dsec, hDsec⟩ := ContMDiffSection.exists_eq_at
    (I := 𝓡 3) (F := EuclideanSpace ℝ (Fin 3)) (V := TangentSpace (𝓡 3)) (n := (⊤ : ℕ∞)) x D
  have hleib : metricNabla0S G (scalarGradField G φ) x (fun _ : Fin 1 => D) =
      scalarHess G x (vec2 D (gradFun G φ x)) +
        scalarDu G x (fun _ : Fin 1 => LeviCivita G (gradSection G φ) x D) :=
    nabla_partialEval_zero_apply G (scalarDu G) (gradSection G φ) x D
  have h1 : TotalNabla0SRealizes 0 (metricCov G) (scalarGradField G φ)
      (metricNabla0S G (scalarGradField G φ)) := totalNabla0S_realizes _ _ _ _
  have h2 : TotalNabla0SRealizes 0 (metricCov G) (scalarLapField G)
      (metricNabla0S G (scalarLapField G)) := totalNabla0S_realizes _ _ _ _
  have h3 : TotalNabla0SRealizes 0 (metricCov G) (ricciNormField G φ)
      (metricNabla0S G (ricciNormField G φ)) := totalNabla0S_realizes _ _ _ _
  have hcons : (Fin.cons D (Fin.elim0 : Fin 0 → TangentSpace (𝓡 3) x) :
      Fin 1 → TangentSpace (𝓡 3) x) = fun _ : Fin 1 => D := by
    funext i
    fin_cases i
    rfl
  have e1 := h1 Dsec x (Fin.elim0 : Fin 0 → TangentSpace (𝓡 3) x)
  have e2 := h2 Dsec x (Fin.elim0 : Fin 0 → TangentSpace (𝓡 3) x)
  have e3 := h3 Dsec x (Fin.elim0 : Fin 0 → TangentSpace (𝓡 3) x)
  rw [hDsec, hcons] at e1 e2 e3
  have elin : nabla0SFun 0 (metricCov G) Dsec (ricciNormField G φ) x =
      (1 / 2 : ℝ) • (nabla0SFun 0 (metricCov G) Dsec (scalarGradField G φ) x +
        (-1 : ℝ) • nabla0SFun 0 (metricCov G) Dsec (scalarLapField G) x) := by
    rw [ricciNormField, nabla0SFun_smul, nabla0SFun_add, nabla0SFun_smul]
  rw [elin, Tensor0SSpace.smul_apply, Tensor0SSpace.add_apply, Tensor0SSpace.smul_apply,
    ← e1, ← e2, ricciNormField_nabla hs] at e3
  simp only [smul_eq_mul] at e3
  rw [hleib] at e3
  linarith

variable [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- The norm of the Ricci tensor of the soliton, in the Euclidean charts, is at most
`C R`. -/
theorem steady_three_ricci_norm_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ C : ℝ, 0 < C ∧ ∀ x : M,
      Real.sqrt (normSq0S (r17ThreeMetric g) x 2 (metricRicci (r17ThreeMetric g) x)) ≤
        C * metricScalarAt g x := by
  obtain ⟨C₀, hC₀, hnorm⟩ := steady_three_rm04_normSq_bound h
  refine ⟨9 * C₀, by positivity, fun x => ?_⟩
  have hric : normSq0S (r17ThreeMetric g) x 2 (metricRicciAt (r17ThreeMetric g) x) ≤
      (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) : ℝ) ^ 4 *
        normSq0S (r17ThreeMetric g) x 4 (metricRm04 (r17ThreeMetric g) x) :=
    ricciSq_le_rm04 (r17ThreeMetric g) (r17ThreeMetric g) x
  have hn : (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) : ℝ) = 3 := by simp
  rw [hn] at hric
  have hq0 := Real.sqrt_nonneg (normSq0S (r17ThreeMetric g) x 4
    (metricRm04 (r17ThreeMetric g) x))
  have hle : normSq0S (r17ThreeMetric g) x 2 (metricRicci (r17ThreeMetric g) x) ≤
      (9 : ℝ) ^ 2 * Real.sqrt (normSq0S (r17ThreeMetric g) x 4
        (metricRm04 (r17ThreeMetric g) x)) ^ 2 := by
    rw [Real.sq_sqrt (normSq0S_nonneg _ _ _ _), metricRicci_apply]
    exact hric.trans (le_of_eq (by norm_num))
  calc _ ≤ 9 * Real.sqrt (normSq0S (r17ThreeMetric g) x 4
        (metricRm04 (r17ThreeMetric g) x)) := sqrt_le_of_le_sq (by norm_num) hq0 hle
    _ ≤ 9 * (C₀ * metricScalarAt g x) := mul_le_mul_of_nonneg_left (hnorm x) (by norm_num)
    _ = _ := by ring

/-- The norm of the covariant derivative of the Ricci tensor of the soliton, in the
Euclidean charts, is at most `C R √R`. -/
theorem steady_three_nablaRic_norm_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ C : ℝ, 0 < C ∧ ∀ x : M,
      Real.sqrt (normSq0S (r17ThreeMetric g) x 3
        (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)) x)) ≤
        C * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) := by
  obtain ⟨C₁, hC₁, hjet⟩ := exists_universal_mixed_jet_bound_unconditional 1 0
  refine ⟨16 * C₁, by positivity, fun x => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hmix := hjet kappa (steadyPointed h x) (steady_three_kappa h x) 0 le_rfl x
  have hw : mixedCurvatureWeight 1 0 = 1 + 1 / 2 := by
    simp only [mixedCurvatureWeight]; norm_num
  rw [steadyPointed_scalar, hw, Real.rpow_add hR, Real.rpow_one, ← Real.sqrt_eq_rpow] at hmix
  have hmix0 : 0 ≤ mixedCurvatureNorm (steadyPointed h x).S 1 0 0 x := Real.sqrt_nonneg _
  have hric := ricTower_normSq_le (steadyPointed h x).S 0 1 x
  have hn : (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) : ℝ) = 3 := by simp
  rw [hn] at hric
  have hsq : normSq0S ((steadyPointed h x).S.base.metric 0) x 3
      (metricNabla0S ((steadyPointed h x).S.base.metric 0)
        (metricRicci ((steadyPointed h x).S.base.metric 0)) x) ≤
      (3 : ℝ) ^ 5 * mixedCurvatureNorm (steadyPointed h x).S 1 0 0 x ^ 2 := by
    rw [steadyPointed_mixed_one_zero, Real.sq_sqrt (normSq0S_nonneg _ _ _ _)]
    exact hric
  rw [steadyPointed_metric_zero] at hsq
  have hle : normSq0S (r17ThreeMetric g) x 3
      (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)) x) ≤
      (16 : ℝ) ^ 2 * mixedCurvatureNorm (steadyPointed h x).S 1 0 0 x ^ 2 :=
    hsq.trans (mul_le_mul_of_nonneg_right (by norm_num) (sq_nonneg _))
  calc _ ≤ 16 * mixedCurvatureNorm (steadyPointed h x).S 1 0 0 x :=
        sqrt_le_of_le_sq (by norm_num) hmix0 hle
    _ ≤ 16 * (C₁ * (metricScalarAt g x * Real.sqrt (metricScalarAt g x))) :=
        mul_le_mul_of_nonneg_left hmix (by norm_num)
    _ = _ := by ring

/-- The differential of the square of the norm of the Ricci tensor of the soliton, in the
Euclidean charts: `|d(|Ric|²)(D)| ≤ K R² √R |D|`. -/
theorem steady_three_ricciNorm_du_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (D : TangentSpace (𝓡 3) x),
      |duSec (fun y : M => normSq0S (r17ThreeMetric g) y 2 (metricRicci (r17ThreeMetric g) y))
          (ricciNorm_smooth (steady_three_soliton h)) x (fun _ : Fin 1 => D)| ≤
        K * (metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x)) *
          Real.sqrt ((r17ThreeMetric g).inner x D D) := by
  obtain ⟨CR, hCR, hRicN⟩ := steady_three_ricci_norm_bound h
  obtain ⟨CN, hCN, hNab⟩ := steady_three_nablaRic_norm_bound h
  refine ⟨2 * (CR * CN), by positivity, fun x D => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hmc : IsMetricCompatible (metricCov (r17ThreeMetric g)) (r17ThreeMetric g) :=
    leviCivitaConnectionOfMetric_isMetricCompatible (r17ThreeMetric g)
  have hA : TotalNabla0SRealizes 2 (metricCov (r17ThreeMetric g))
      (metricRicci (r17ThreeMetric g))
      (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g))) :=
    totalNabla0S_realizes _ _ _ _
  have hdu := normSq0S_du_le (metricCov (r17ThreeMetric g)) (r17ThreeMetric g) hmc
    (metricRicci (r17ThreeMetric g))
    (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g))) hA
    (duSec (fun y : M => normSq0S (r17ThreeMetric g) y 2 (metricRicci (r17ThreeMetric g) y))
      (ricciNorm_smooth (steady_three_soliton h)))
    (duSec_realizes _ (ricciNorm_smooth (steady_three_soliton h))) x
  have ha0 := Real.sqrt_nonneg (normSq0S (r17ThreeMetric g) x 2
    (metricRicci (r17ThreeMetric g) x))
  have hb0 := Real.sqrt_nonneg (normSq0S (r17ThreeMetric g) x 3
    (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)) x))
  have hle : normSq0S (r17ThreeMetric g) x 1
      (duSec (fun y : M => normSq0S (r17ThreeMetric g) y 2 (metricRicci (r17ThreeMetric g) y))
        (ricciNorm_smooth (steady_three_soliton h)) x) ≤
      (2 : ℝ) ^ 2 * (Real.sqrt (normSq0S (r17ThreeMetric g) x 2
          (metricRicci (r17ThreeMetric g) x)) *
        Real.sqrt (normSq0S (r17ThreeMetric g) x 3
          (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)) x))) ^ 2 := by
    rw [mul_pow, Real.sq_sqrt (normSq0S_nonneg _ _ _ _), Real.sq_sqrt (normSq0S_nonneg _ _ _ _)]
    exact hdu.trans (le_of_eq (by ring))
  have hsqrt := sqrt_le_of_le_sq (by norm_num : (0:ℝ) ≤ 2) (mul_nonneg ha0 hb0) hle
  have hprod : Real.sqrt (normSq0S (r17ThreeMetric g) x 2
        (metricRicci (r17ThreeMetric g) x)) *
      Real.sqrt (normSq0S (r17ThreeMetric g) x 3
        (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)) x)) ≤
      CR * metricScalarAt g x *
        (CN * (metricScalarAt g x * Real.sqrt (metricScalarAt g x))) :=
    mul_le_mul (hRicN x) (hNab x) hb0 (mul_nonneg hCR.le hR.le)
  obtain ⟨basis, hON⟩ := exists_orthonormal_basis (I := 𝓡 3) (r17ThreeMetric g) x
  have habs := abs_apply_le_sqrt_normSq0S (r17ThreeMetric g) x 1 basis hON
    (duSec (fun y : M => normSq0S (r17ThreeMetric g) y 2 (metricRicci (r17ThreeMetric g) y))
      (ricciNorm_smooth (steady_three_soliton h)) x) (fun _ : Fin 1 => D)
  rw [Fin.prod_univ_one] at habs
  have hfin : Real.sqrt (normSq0S (r17ThreeMetric g) x 1
      (duSec (fun y : M => normSq0S (r17ThreeMetric g) y 2 (metricRicci (r17ThreeMetric g) y))
        (ricciNorm_smooth (steady_three_soliton h)) x)) ≤
      2 * (CR * CN) * (metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x)) :=
    (hsqrt.trans (mul_le_mul_of_nonneg_left hprod (by norm_num))).trans (le_of_eq (by ring))
  exact habs.trans (mul_le_mul_of_nonneg_right hfin (Real.sqrt_nonneg _))

/-- The Hessian of the scalar curvature of the soliton with the gradient of the potential
in a slot, in the Euclidean charts: `|(∇dR)(D, N)| ≤ K R² √R |D|`. -/
theorem steady_three_scalarHess_gradient_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (D : TangentSpace (𝓡 3) x),
      |scalarHess (r17ThreeMetric g) x
          (vec2 D (gradFun (r17ThreeMetric g) (r17ThreePotential f) x))| ≤
        K * (metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x)) *
          Real.sqrt ((r17ThreeMetric g).inner x D D) := by
  obtain ⟨KL, hKL, hL⟩ := steady_three_scalarLap_nabla_bound h
  obtain ⟨KU, hKU, hU⟩ := steady_three_ricciNorm_du_bound h
  obtain ⟨KG, hKG, hG⟩ := steady_three_ricci_gradient_bound h
  obtain ⟨KV, hKV, hV⟩ := steady_three_gradient_cov_bound h
  refine ⟨KL + 2 * KU + 2 * KG * KV, by positivity, fun x D => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hw : |scalarDu (r17ThreeMetric g) x
      (fun _ : Fin 1 => LeviCivita (r17ThreeMetric g)
        (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D)| ≤
      2 * (KG * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
        Real.sqrt ((r17ThreeMetric g).inner x
          (LeviCivita (r17ThreeMetric g)
            (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D)
          (LeviCivita (r17ThreeMetric g)
            (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D))) := by
    have hd := gradientRicciSoliton_differential_scalar (steady_three_soliton h) x
      (LeviCivita (r17ThreeMetric g)
        (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D)
    have hg := hG x (LeviCivita (r17ThreeMetric g)
      (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D)
    change |differential1FormFun (fun y : M => metricScalarAt (r17ThreeMetric g) y) x
      (fun _ : Fin 1 => LeviCivita (r17ThreeMetric g)
        (gradSection (r17ThreeMetric g) (r17ThreePotential f)) x D)| ≤ _
    rw [hd, abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2)]
    exact mul_le_mul_of_nonneg_left hg (by norm_num)
  exact hessian_gradient_real hKG.le hR.le (Real.sqrt_nonneg _)
    (soliton_scalarHess_gradient (steady_three_soliton h) x D) (hL x D) (hU x D) hw (hV x D)

end BryantVerification.Roundness
