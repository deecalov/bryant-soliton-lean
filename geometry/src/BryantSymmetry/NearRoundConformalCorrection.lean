import BryantSymmetry.ConformalFieldsFromSolvability
import BryantSymmetry.NearRoundLevelMaps

/-!
# Exact conformal fields on a nearly round sphere from the solvability of `S(div T) = S Y`

On the unit sphere with a metric `γ` whose Gauss curvature is close to `1 / ρ²` and whose
coordinate functions have nearly round Hessians,
`|ρ² Hess^γ x_j (v, v) + x_j γ(v, v)| ≤ δ γ(v, v)` (on the round sphere of radius `ρ` this is an
identity with `δ = 0`), the gradient fields `Y_j = ∇^γ (ρ² x_j)` of the metric `γ` itself satisfy

* `γ(∇^γ_v Y_j, u) = ρ² Hess^γ x_j (v, u)` (`inner_leviCivita_grad`), hence the conformal strain
  `S_γ Y_j` is the trace-free part and `div_γ Y_j` the trace of `ρ² Hess^γ x_j`, and
* `|S_γ Y_j|²_γ ≤ (2δ)²` and `(div_γ Y_j + 2 x_j)² ≤ (2δ)²` (`strain_div_grad_le`).

No derivative of the metric `γ` beyond its Hessians of functions enters.

* `ConformalKillingSolvable` (the new hypothesis): for every metric `γ` on the unit sphere with
  positive Gauss curvature and every smooth vector field `Y`, the equation `S_γ(div T) = S_γ Y` has
  a smooth trace-free symmetric solution `T`. It is a standard linear elliptic statement: the
  operator `T ↦ S(div T)` on trace-free symmetric tensors is self-adjoint up to sign, elliptic and,
  by the Weitzenböck coercivity of Part 102, injective.
* `ApproxConformalFieldsH`: the analogue of `ApproxConformalFields` (Part 100) in which the `C⁰`
  closeness is replaced by the closeness of the Hessians of the coordinate functions.
* **`approxConformalFieldsH_of_solvable`**: `ConformalKillingSolvable` implies
  `ApproxConformalFieldsH` (Part 103 applied to `Y_j`, with `κ = (1 - δ)/ρ²`, `K₁ = (1 + δ)/ρ²`).
-/

noncomputable section
open Bundle Manifold Set MeasureTheory Filter
open scoped Manifold ContDiff BigOperators InnerProductSpace RealInnerProductSpace
namespace BryantVerification.ConformalFields
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.Integral.DivergenceTheorem DifferentialGeometry.Integral.Measure
open DifferentialGeometry.Analysis.Elliptic DifferentialGeometry.Geometry.Metric
open BryantVerification.Killing BryantVerification.Angular BryantVerification.RoundSphere

set_option maxHeartbeats 4000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

local notation "x[" w "]" => innerCoordFun (E := E3) (n := 2) w
local notation "vol[" γ "]" => riemannianVolumeMeasure (I := 𝓡 2) (M := S2) γ

private local instance : MeasurableSpace S2 := borel S2
private local instance : BorelSpace S2 := ⟨rfl⟩

theorem finrank_sphereModel : Module.finrank ℝ (EuclideanSpace ℝ (Fin 2)) = 2 := by simp

/-- The covariant derivative of a gradient field is the Hessian:
`γ(∇^γ_v ∇^γ f, u) = Hess^γ f (v, u)`. -/
theorem inner_leviCivita_grad (γ : SmoothRiemannianMetric (𝓡 2) S2) (f : C^∞⟮𝓡 2, S2; ℝ⟯)
    (x : S2) (v u : TangentSpace (𝓡 2) x) :
    γ.inner x (LeviCivita γ (gradG γ f) x v) u = hessFun γ f x v u := by
  rw [hessFun_eq_cov_grad γ f.contMDiff x v u]
  rfl

/-- The algebra of the conformal strain of a gradient field in an orthonormal basis. -/
theorem strain_algebra {u00 u01 u10 u11 d00 d01 d11 c ε : ℝ}
    (h00 : u00 + u00 = d00 - 2 * c) (h01 : u01 + u10 = d01) (h11 : u11 + u11 = d11 - 2 * c)
    (b00 : |d00| ≤ ε) (b01 : |d01| ≤ ε) (b11 : |d11| ≤ ε) :
    ((u00 + u00 - (u00 + u11)) / 2) ^ 2 + ((u01 + u10) / 2) ^ 2 +
        (((u10 + u01) / 2) ^ 2 + ((u11 + u11 - (u00 + u11)) / 2) ^ 2) ≤ ε ^ 2 ∧
      (u00 + u11 + 2 * c) ^ 2 ≤ ε ^ 2 := by
  have e00 : u00 = (d00 - 2 * c) / 2 := by linarith
  have e11 : u11 = (d11 - 2 * c) / 2 := by linarith
  have e10 : u10 = d01 - u01 := by linarith
  rw [e00, e11, e10]
  have a00 := abs_le.mp b00
  have a01 := abs_le.mp b01
  have a11 := abs_le.mp b11
  constructor
  · nlinarith [mul_nonneg (sub_nonneg.mpr a00.2) (sub_nonneg.mpr a11.1),
      mul_nonneg (sub_nonneg.mpr a11.2) (sub_nonneg.mpr a00.1),
      mul_nonneg (sub_nonneg.mpr a01.2) (sub_nonneg.mpr a01.1),
      mul_nonneg (sub_nonneg.mpr a00.2) (sub_nonneg.mpr a00.1),
      mul_nonneg (sub_nonneg.mpr a11.2) (sub_nonneg.mpr a11.1)]
  · nlinarith [mul_nonneg (sub_nonneg.mpr a00.2) (sub_nonneg.mpr a11.1),
      mul_nonneg (sub_nonneg.mpr a11.2) (sub_nonneg.mpr a00.1),
      mul_nonneg (sub_nonneg.mpr a00.2) (sub_nonneg.mpr a00.1),
      mul_nonneg (sub_nonneg.mpr a11.2) (sub_nonneg.mpr a11.1)]

/-- The off-diagonal component of a symmetric bilinear form whose diagonal is `δ`-close to that of
`-c γ` is at most `δ` (polarisation with `B₀ ± B₁`). -/
theorem offdiag_le {h00 h01 h11 c δ : ℝ}
    (hp : |h00 + 2 * h01 + h11 + c * 2| ≤ δ * 2)
    (hm : |h00 - 2 * h01 + h11 + c * 2| ≤ δ * 2) : |2 * h01| ≤ 2 * δ := by
  have a := abs_le.mp hp
  have b := abs_le.mp hm
  rw [abs_le]
  constructor <;> linarith

/-- **The conformal strain and the divergence of a gradient field** with nearly round Hessian:
if `|Hess^γ f (v, v) + c γ(v, v)| ≤ δ γ(v, v)` at `x`, then `|S_γ ∇f|²_γ ≤ (2δ)²` and
`(div_γ ∇f + 2c)² ≤ (2δ)²` at `x`. -/
theorem strain_div_grad_le (γ : SmoothRiemannianMetric (𝓡 2) S2) (f : C^∞⟮𝓡 2, S2; ℝ⟯)
    {c δ : ℝ} (x : S2)
    (hH : ∀ v : TangentSpace (𝓡 2) x, |hessFun γ f x v v + c * γ.inner x v v| ≤ δ * γ.inner x v v) :
    normSq0S γ x 2 (conformalStrain γ (gradG γ f) x) ≤ (2 * δ) ^ 2 ∧
      (divergenceG γ (gradG γ f) x + 2 * c) ^ 2 ≤ (2 * δ) ^ 2 := by
  set B := orthoBasis2 finrank_sphereModel γ x with hBdef
  have hB : ∀ i j, γ.inner x (B i) (B j) = if i = j then 1 else 0 :=
    orthoBasis2_orthonormal finrank_sphereModel γ x
  set Y := gradG γ f with hYdef
  have hU (i j : Fin 2) : γ.inner x (LeviCivita γ Y x (B i)) (B j) = hessFun γ f x (B i) (B j) :=
    inner_leviCivita_grad γ f x (B i) (B j)
  have hsym : hessFun γ f x (B 1) (B 0) = hessFun γ f x (B 0) (B 1) :=
    hessFun_symm_of_boundaryless γ f.contMDiff x (B 1) (B 0)
  have g00 : γ.inner x (B 0) (B 0) = 1 := by rw [hB]; rfl
  have g11 : γ.inner x (B 1) (B 1) = 1 := by rw [hB]; rfl
  have g01 : γ.inner x (B 0) (B 1) = 0 := by rw [hB]; rfl
  have g10 : γ.inner x (B 1) (B 0) = 0 := by rw [hB]; rfl
  -- the diagonal and the polarisation
  have k0 := hH (B 0)
  have k1 := hH (B 1)
  have kp := hH (B 0 + B 1)
  have km := hH (B 0 - B 1)
  rw [g00, mul_one, mul_one] at k0
  rw [g11, mul_one, mul_one] at k1
  simp only [map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply, add_apply, sub_apply,
    g00, g11, g01, g10, hsym] at kp km
  have kp' : |hessFun γ f x (B 0) (B 0) + 2 * hessFun γ f x (B 0) (B 1) +
      hessFun γ f x (B 1) (B 1) + c * 2| ≤ δ * 2 := by
    convert kp using 2 <;> ring
  have km' : |hessFun γ f x (B 0) (B 0) - 2 * hessFun γ f x (B 0) (B 1) +
      hessFun γ f x (B 1) (B 1) + c * 2| ≤ δ * 2 := by
    convert km using 2 <;> ring
  have b01 := offdiag_le kp' km'
  have b00 : |2 * (hessFun γ f x (B 0) (B 0) + c)| ≤ 2 * δ := by
    rw [abs_mul, abs_two]
    linarith [k0]
  have b11 : |2 * (hessFun γ f x (B 1) (B 1) + c)| ≤ 2 * δ := by
    rw [abs_mul, abs_two]
    linarith [k1]
  have h00 : γ.inner x (LeviCivita γ Y x (B 0)) (B 0) + γ.inner x (LeviCivita γ Y x (B 0)) (B 0) =
      2 * (hessFun γ f x (B 0) (B 0) + c) - 2 * c := by
    rw [hU]
    ring
  have h01 : γ.inner x (LeviCivita γ Y x (B 0)) (B 1) + γ.inner x (LeviCivita γ Y x (B 1)) (B 0) =
      2 * hessFun γ f x (B 0) (B 1) := by
    rw [hU, hU, hsym]
    ring
  have h11 : γ.inner x (LeviCivita γ Y x (B 1)) (B 1) + γ.inner x (LeviCivita γ Y x (B 1)) (B 1) =
      2 * (hessFun γ f x (B 1) (B 1) + c) - 2 * c := by
    rw [hU]
    ring
  have key := strain_algebra h00 h01 h11 b00 b01 b11
  have hdivS : divScalar γ Y x = ∑ i, γ.inner x (LeviCivita γ Y x (B i)) (B i) :=
    (divergence_ortho_trace γ Y x B hB).trans (by simp only [metricNabla_flat_apply])
  have hdivG : divergenceG γ Y x = divScalar γ Y x := by
    have hd := divergence_g_eq_leviCivita_divergence_of_isInteriorPoint γ Y
      (x := x) BoundarylessManifold.isInteriorPoint
    rw [← LeviCivita_eq_leviCivitaConnectionOfMetric] at hd
    exact hd
  have hdiv2 : divScalar γ Y x = γ.inner x (LeviCivita γ Y x (B 0)) (B 0) +
      γ.inner x (LeviCivita γ Y x (B 1)) (B 1) := by
    rw [hdivS, Fin.sum_univ_two]
  constructor
  · rw [norm_sq_two_ortho γ x B hB]
    simp only [conformalStrain_apply, Fin.sum_univ_two, hB, hdiv2]
    simpa using key.1
  · rw [hdivG, hdiv2]
    exact key.2

/-- The divergence is additive. -/
theorem divergenceG_sub (γ : SmoothRiemannianMetric (𝓡 2) S2) (Y Z : SphereField) (x : S2) :
    divergenceG γ (Y - Z) x = divergenceG γ Y x - divergenceG γ Z x := by
  have h (W : SphereField) : divergenceG γ W x = divergence (LeviCivita γ) W x := by
    have hd := divergence_g_eq_leviCivita_divergence_of_isInteriorPoint γ W
      (x := x) BoundarylessManifold.isInteriorPoint
    rw [← LeviCivita_eq_leviCivitaConnectionOfMetric] at hd
    exact hd
  rw [h, h, h]
  change divergence (LeviCivita γ) (⇑Y - ⇑Z) x = _
  exact divergence_sub (LeviCivita γ) Y.mdifferentiableAt Z.mdifferentiableAt

/-- The Hessian of `ρ² x_w`. -/
theorem hessFun_smul_coord (γ : SmoothRiemannianMetric (𝓡 2) S2) (ρsq : ℝ) (w : E3) (x : S2)
    (v u : TangentSpace (𝓡 2) x) :
    hessFun γ ⇑(ρsq • x[w]) x v u = ρsq * hessFun γ x[w] x v u := by
  rw [ContMDiffMap.coe_smul, hessFun_smul]
  rfl

/-- **The hypothesis**: on the unit sphere with a metric of positive Gauss curvature, the equation
`S_γ(div T) = S_γ Y` has a smooth trace-free symmetric solution `T` for every smooth vector field
`Y` (the invertibility of the positive self-adjoint elliptic operator `T ↦ -S(div T)` on
trace-free symmetric tensors). -/
def ConformalKillingSolvable : Prop :=
  ∀ γ : SmoothRiemannianMetric (𝓡 2) S2, (∀ x, 0 < metricScalarAt γ x) →
    ∀ Y : SphereField, ∃ T : Tensor0SField (I := 𝓡 2) (M := S2) (n := ∞) 2,
      IsTraceFreeSymm γ T ∧ conformalStrain γ (tensorDivField γ T) = conformalStrain γ Y

/-- **The hypothesis of Stage 3 in Hessian form.** For every `ε > 0` there is `δ > 0` such that
every metric `γ` on the unit sphere with `|ρ² Hess^γ x_j (v, v) + x_j γ(v, v)| ≤ δ γ(v, v)` and
`|ρ² R_γ / 2 - 1| ≤ δ` has three conformal vector fields `X_j` with
`∫ (div_γ X_j + 2 x_j)² dμ_γ ≤ ε² |S²|_γ`. -/
def ApproxConformalFieldsH : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ δ : ℝ, 0 < δ ∧
    ∀ (γ : SmoothRiemannianMetric (𝓡 2) S2) (ρsq : ℝ), 0 < ρsq →
      (∀ (j : Fin (2 + 1)) (x : S2) (v : TangentSpace (𝓡 2) x),
        |ρsq * hessFun γ x[e3 j] x v v + ⟪e3 j, (x : E3)⟫ * γ.inner x v v| ≤
          δ * γ.inner x v v) →
      (∀ x : S2, |ρsq * metricScalarAt γ x / 2 - 1| ≤ δ) →
      ∃ X : Fin (2 + 1) → SphereField, ∀ j, IsConformalVectorField γ (X j) ∧
        ∫ x, (divergenceG γ (X j) x + 2 * ⟪e3 j, (x : E3)⟫) ^ 2 ∂vol[γ] ≤
          ε ^ 2 * Measure.real vol[γ] univ

/-- **Approximate conformal fields on nearly round spheres from the solvability of
`S(div T) = S Y`.** -/
theorem approxConformalFieldsH_of_solvable (hsolv : ConformalKillingSolvable) :
    ApproxConformalFieldsH := by
  intro ε hε
  have hδ0 : 0 < min (1 / 2 : ℝ) (ε / 10) := lt_min (by norm_num) (by positivity)
  refine ⟨min (1 / 2) (ε / 10), hδ0, fun γ ρsq hρ hhess hcurv => ?_⟩
  set δ := min (1 / 2 : ℝ) (ε / 10) with hδdef
  have hδh : δ ≤ 1 / 2 := min_le_left _ _
  have hδε : δ ≤ ε / 10 := min_le_right _ _
  have := riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace (I := 𝓡 2) (M := S2) γ
  have hκ : 0 < (1 - δ) / ρsq := div_pos (by linarith) hρ
  have hK₁0 : 0 ≤ (1 + δ) / ρsq := div_nonneg (by linarith) hρ.le
  have hK (x : S2) : (1 - δ) / ρsq ≤ metricScalarAt γ x / 2 := by
    have h := (abs_le.mp (hcurv x)).1
    rw [div_le_iff₀ hρ]
    nlinarith
  have hK₁ (x : S2) : metricScalarAt γ x / 2 ≤ (1 + δ) / ρsq := by
    have h := (abs_le.mp (hcurv x)).2
    rw [le_div_iff₀ hρ]
    nlinarith
  have hRpos (x : S2) : 0 < metricScalarAt γ x := by
    have := hK x
    linarith
  have hratio : (1 + δ) / ρsq / ((1 - δ) / ρsq) ≤ 3 := by
    rw [div_div_div_cancel_right₀ hρ.ne', div_le_iff₀ (by linarith)]
    linarith
  have hε'le : 2 * δ ≤ ε / 5 := by linarith
  have hε'0 : 0 ≤ 2 * δ := by linarith
  refine ⟨fun j => gradG γ (ρsq • x[e3 j]) - tensorDivField γ
    (Classical.choose (hsolv γ hRpos (gradG γ (ρsq • x[e3 j])))), fun j => ?_⟩
  obtain ⟨hT, hS⟩ := Classical.choose_spec (hsolv γ hRpos (gradG γ (ρsq • x[e3 j])))
  obtain ⟨hconf, _hZ, hdivZ⟩ := exists_conformal_of_solution finrank_sphereModel γ hκ hK₁0 hK
    hK₁ _ hT hS
  refine ⟨hconf, ?_⟩
  have hpt (x : S2) := strain_div_grad_le γ (ρsq • x[e3 j]) (c := ⟪e3 j, (x : E3)⟫) (δ := δ) x
    (fun v => by rw [hessFun_smul_coord]; exact hhess j x v)
  have hA0 : 0 ≤ Measure.real vol[γ] univ := measureReal_nonneg
  set Y := gradG γ (ρsq • x[e3 j]) with hYdef
  have hcY : Continuous fun x => divergenceG γ Y x + 2 * ⟪e3 j, (x : E3)⟫ :=
    (divergence_g_contMDiff γ _).continuous.add
      (continuous_const.mul (continuous_const.inner continuous_subtype_val))
  have hSY : ∫ x, normSq0S γ x 2 (conformalStrain γ Y x) ∂vol[γ] ≤
      (2 * δ) ^ 2 * Measure.real vol[γ] univ := by
    calc _ ≤ ∫ _x, (2 * δ) ^ 2 ∂vol[γ] :=
          integral_mono (integrable_vol γ (normSq0S_cont γ _)) (integrable_const _)
            (fun x => (hpt x).1)
      _ = (2 * δ) ^ 2 * Measure.real vol[γ] univ := by
          rw [integral_const, smul_eq_mul, mul_comm]
  set Z := tensorDivField γ (Classical.choose (hsolv γ hRpos Y)) with hZdef
  have hcZ : Continuous fun x => divergenceG γ Z x := (divergence_g_contMDiff γ Z).continuous
  have i1 : Integrable (fun x => 2 * (divergenceG γ Y x + 2 * ⟪e3 j, (x : E3)⟫) ^ 2) vol[γ] :=
    integrable_vol γ (continuous_const.mul (hcY.pow 2))
  have i2 : Integrable (fun x => 2 * (divergenceG γ Z x) ^ 2) vol[γ] :=
    integrable_vol γ (continuous_const.mul (hcZ.pow 2))
  have hpoint (x : S2) : (divergenceG γ (Y - Z) x + 2 * ⟪e3 j, (x : E3)⟫) ^ 2 ≤
      2 * (divergenceG γ Y x + 2 * ⟪e3 j, (x : E3)⟫) ^ 2 + 2 * (divergenceG γ Z x) ^ 2 := by
    rw [divergenceG_sub]
    nlinarith [sq_nonneg (divergenceG γ Y x + 2 * ⟪e3 j, (x : E3)⟫ + divergenceG γ Z x)]
  have hX : Continuous fun x => (divergenceG γ (Y - Z) x + 2 * ⟪e3 j, (x : E3)⟫) ^ 2 :=
    ((divergence_g_contMDiff γ _).continuous.add
      (continuous_const.mul (continuous_const.inner continuous_subtype_val))).pow 2
  have hint : ∫ x, (divergenceG γ (Y - Z) x + 2 * ⟪e3 j, (x : E3)⟫) ^ 2 ∂vol[γ] ≤
      ∫ x, (2 * (divergenceG γ Y x + 2 * ⟪e3 j, (x : E3)⟫) ^ 2 +
        2 * (divergenceG γ Z x) ^ 2) ∂vol[γ] :=
    integral_mono (integrable_vol γ hX) (i1.add i2) hpoint
  rw [integral_add i1 i2, integral_const_mul, integral_const_mul] at hint
  change ∫ x, (divergenceG γ (Y - Z) x + 2 * ⟪e3 j, (x : E3)⟫) ^ 2 ∂vol[γ] ≤ _
  have hDY : ∫ x, (divergenceG γ Y x + 2 * ⟪e3 j, (x : E3)⟫) ^ 2 ∂vol[γ] ≤
      (2 * δ) ^ 2 * Measure.real vol[γ] univ := by
    calc _ ≤ ∫ _x, (2 * δ) ^ 2 ∂vol[γ] :=
          integral_mono (integrable_vol γ (hcY.pow 2)) (integrable_const _)
            (fun x => (hpt x).2)
      _ = (2 * δ) ^ 2 * Measure.real vol[γ] univ := by
          rw [integral_const, smul_eq_mul, mul_comm]
  have hdivZ' : ∫ x, (divergenceG γ Z x) ^ 2 ∂vol[γ] ≤
      2 * (2 + 3) * ((2 * δ) ^ 2 * Measure.real vol[γ] univ) := by
    refine hdivZ.trans ?_
    have hSY0 : 0 ≤ ∫ x, normSq0S γ x 2 (conformalStrain γ Y x) ∂vol[γ] :=
      integral_nonneg fun x => normSq0S_nonneg γ x 2 _
    calc 2 * (2 + (1 + δ) / ρsq / ((1 - δ) / ρsq)) *
          ∫ x, normSq0S γ x 2 (conformalStrain γ Y x) ∂vol[γ] ≤
        2 * (2 + 3) * ∫ x, normSq0S γ x 2 (conformalStrain γ Y x) ∂vol[γ] :=
          mul_le_mul_of_nonneg_right (by linarith) hSY0
      _ ≤ 2 * (2 + 3) * ((2 * δ) ^ 2 * Measure.real vol[γ] univ) :=
          mul_le_mul_of_nonneg_left hSY (by norm_num)
  have hsq : (2 * δ) ^ 2 ≤ (ε / 5) ^ 2 := pow_le_pow_left₀ hε'0 hε'le 2
  have hfin : 22 * ((2 * δ) ^ 2 * Measure.real vol[γ] univ) ≤
      ε ^ 2 * Measure.real vol[γ] univ := by
    have := mul_le_mul_of_nonneg_right hsq hA0
    nlinarith
  linarith

end BryantVerification.ConformalFields
