import BryantSymmetry.TraceFreeWeitzenbock

/-!
# Exact conformal vector fields from a solution of `S(div T) = S Y`

On a closed Riemannian surface with Gauss curvature `κ ≤ K ≤ K₁`, `κ > 0`, let `Y` be a smooth
vector field and `T` a trace-free symmetric two-tensor with `S(div T) = S Y`, where `S` is the
conformal strain (one half of the conformal Killing operator). Then (`exists_conformal_of_solution`):

* `X = Y - div T` is an exact conformal vector field;
* `∫ |div T|² ≤ (1/κ) ∫ |S Y|²` (integration by parts of Part 101, `S* T = -div T`, with the
  Weitzenböck coercivity `κ ∫ |T|² ≤ ∫ |div T|²` of Part 102);
* `∫ (div div T)² ≤ 2 (2 + K₁/κ) ∫ |S Y|²` (the accepted Korn identity
  `∫ |∇Z|² - Ric(Z, Z) = 2 ∫ |S Z|²` for `Z = div T` and `(div Z)² ≤ 2 |∇Z|²`).

So the vector field `Y` is corrected to an exact conformal field by a field which is small in `L²`
together with its divergence, by the size of `S Y`.
-/

noncomputable section
open Bundle Manifold Set MeasureTheory Filter
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.ConformalFields
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.Integral.DivergenceTheorem DifferentialGeometry.Integral.Measure
open DifferentialGeometry.Analysis.Elliptic DifferentialGeometry.Geometry.Metric
open BryantVerification.Killing BryantVerification.Angular

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H M : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M] [I.Boundaryless]

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
/-- The Levi-Civita derivative is additive in the vector field. -/
theorem leviCivita_sub_apply (g : SmoothRiemannianMetric I M)
    (Y Z : SmoothTangent (I := I) (M := M)) (x : M) (v : TangentSpace I x) :
    LeviCivita g ((Y - Z : SmoothTangent (I := I) (M := M)) : (y : M) → TangentSpace I y) x v =
      LeviCivita g Y x v - LeviCivita g Z x v := by
  have hY : MDiffAt (T% (⇑Y)) x := Y.mdifferentiableAt
  have hZ : MDiffAt (T% (⇑Z)) x := Z.mdifferentiableAt
  change (LeviCivita g) (⇑Y - ⇑Z) x v = _
  rw [sub_eq_add_neg, (LeviCivita g).isCovariantDerivativeOnUniv.add hY (mdifferentiableAt_neg_section hZ)]
  have hneg : (LeviCivita g) (-⇑Z) x = (-1 : ℝ) • (LeviCivita g) Z x := by
    simpa using (LeviCivita g).isCovariantDerivativeOnUniv.smul_const (-1 : ℝ) hZ
  rw [hneg]
  simp [sub_eq_add_neg]

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
/-- `-⟨A, B⟩ ≤ (|A|² + c² |B|²) / (2c)` for covariant two-tensors. -/
theorem neg_inner0S_le (g : SmoothRiemannianMetric I M) (x : M)
    (A B : Tensor0SSpace 2 I x) {c : ℝ} (hc : 0 < c) :
    -inner0S g x 2 A B ≤ (normSq0S g x 2 A + c ^ 2 * normSq0S g x 2 B) / (2 * c) := by
  have h := normSq0S_nonneg g x 2 (A + c • B)
  have hexp : normSq0S g x 2 (A + c • B) =
      normSq0S g x 2 A + 2 * c * inner0S g x 2 A B + c ^ 2 * normSq0S g x 2 B := by
    simp only [normSq0S, inner0S_add_left, inner0S_add_right,
      _root_.Tensor0SBundle.inner0S_smul_left, _root_.Tensor0SBundle.inner0S_smul_right,
      inner0S_symm g x B A]
    ring
  rw [hexp] at h
  rw [le_div_iff₀ (by positivity)]
  nlinarith

/-- `(div W)² ≤ 2 |∇W♭|²` on a surface. -/
theorem divergenceG_sq_le (hdim : Module.finrank ℝ E = 2)
    (g : SmoothRiemannianMetric I M) (W : SmoothTangent (I := I) (M := M)) (x : M) :
    (divergenceG g W x) ^ 2 ≤ 2 * normSq0S g x 2 (metricNabla0S g (metricFlatTensor g W) x) := by
  set B := orthoBasis2 hdim g x with hBdef
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 :=
    orthoBasis2_orthonormal hdim g x
  have hd := divergence_g_eq_leviCivita_divergence_of_isInteriorPoint g W
    (x := x) BoundarylessManifold.isInteriorPoint
  rw [← LeviCivita_eq_leviCivitaConnectionOfMetric] at hd
  rw [hd, divergence_ortho_trace g W x B hB, norm_sq_two_ortho g x B hB]
  simp only [Fin.sum_univ_two]
  nlinarith [sq_nonneg (metricNabla0S g (metricFlatTensor g W) x (vec2 (B 0) (B 0)) -
      metricNabla0S g (metricFlatTensor g W) x (vec2 (B 1) (B 1))),
    sq_nonneg (metricNabla0S g (metricFlatTensor g W) x (vec2 (B 0) (B 1))),
    sq_nonneg (metricNabla0S g (metricFlatTensor g W) x (vec2 (B 1) (B 0)))]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

/-- **Exact conformal fields from a solution of `S(div T) = S Y`**: `X = Y - div T` is conformal,
with `∫ |div T|² ≤ (1/κ) ∫ |S Y|²` and `∫ (div div T)² ≤ 2 (2 + K₁/κ) ∫ |S Y|²`. -/
theorem exists_conformal_of_solution [CompactSpace M] (hdim : Module.finrank ℝ E = 2)
    (g : SmoothRiemannianMetric I M) {κ K₁ : ℝ} (hκ : 0 < κ) (hK₁0 : 0 ≤ K₁)
    (hK : ∀ x, κ ≤ metricScalarAt g x / 2) (hK₁ : ∀ x, metricScalarAt g x / 2 ≤ K₁)
    (Y : SmoothTangent (I := I) (M := M)) {T : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    (hT : IsTraceFreeSymm g T)
    (hsolve : conformalStrain g (tensorDivField g T) = conformalStrain g Y) :
    IsConformalVectorField g (Y - tensorDivField g T) ∧
      ∫ x, g.inner x (tensorDivField g T x) (tensorDivField g T x)
          ∂(riemannianVolumeMeasure (I := I) (M := M) g) ≤
        (1 / κ) * ∫ x, normSq0S g x 2 (conformalStrain g Y x)
          ∂(riemannianVolumeMeasure (I := I) (M := M) g) ∧
      ∫ x, (divergenceG g (tensorDivField g T) x) ^ 2
          ∂(riemannianVolumeMeasure (I := I) (M := M) g) ≤
        2 * (2 + K₁ / κ) * ∫ x, normSq0S g x 2 (conformalStrain g Y x)
          ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
  set Z := tensorDivField g T with hZdef
  have hint {F : M → ℝ} (hF : Continuous F) :
      Integrable F (riemannianVolumeMeasure (I := I) (M := M) g) :=
    hF.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
      (HasCompactSupport.of_compactSpace _)
  have hZnorm (x : M) : g.inner x (Z x) (Z x) = normSq0S g x 1 (covDiv0SField g T x) :=
    sharpCovector_norm g _ x
  have hcZ : Continuous fun x => g.inner x (Z x) (Z x) := by
    simp only [hZnorm]
    exact normSq0S_cont g _
  have hcSY : Continuous fun x => normSq0S g x 2 (conformalStrain g Y x) := normSq0S_cont g _
  have hcT : Continuous fun x => normSq0S g x 2 (T x) := normSq0S_cont g _
  -- the conformal field
  have hconf : IsConformalVectorField g (Y - Z) := by
    refine ⟨fun x => divScalar g Y x - divScalar g Z x, fun x v w => ?_⟩
    have h1 : conformalStrain g Z x (vec2 v w) = conformalStrain g Y x (vec2 v w) := by
      rw [hZdef, hsolve]
    rw [conformalStrain_apply, conformalStrain_apply] at h1
    rw [leviCivita_sub_apply, leviCivita_sub_apply, map_sub, sub_apply, map_sub,
      g.symm x v (LeviCivita g Y x w), g.symm x v (LeviCivita g Z x w)]
    linarith
  -- the integration by parts and the Weitzenböck coercivity
  have hIBP := integral_inner_conformalStrain hdim g hT Z
  rw [hsolve] at hIBP
  have hW := integral_tensorDiv_sq_ge hdim g hT hK
  have hAM : -∫ x, inner0S g x 2 (conformalStrain g Y x) (T x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) ≤
      ∫ x, (normSq0S g x 2 (conformalStrain g Y x) + κ ^ 2 * normSq0S g x 2 (T x)) / (2 * κ)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
    rw [← integral_neg]
    exact integral_mono (hint ((inner0S_contMDiff g _ _).continuous.neg))
      (hint ((hcSY.add (continuous_const.mul hcT)).div_const _))
      (fun x => neg_inner0S_le g x _ _ hκ)
  have hsplit : ∫ x, (normSq0S g x 2 (conformalStrain g Y x) + κ ^ 2 * normSq0S g x 2 (T x)) /
        (2 * κ) ∂(riemannianVolumeMeasure (I := I) (M := M) g) =
      (∫ x, normSq0S g x 2 (conformalStrain g Y x) ∂(riemannianVolumeMeasure (I := I) (M := M) g) +
        κ ^ 2 * ∫ x, normSq0S g x 2 (T x) ∂(riemannianVolumeMeasure (I := I) (M := M) g)) /
          (2 * κ) := by
    have i2 : Integrable (fun x => κ ^ 2 * normSq0S g x 2 (T x))
        (riemannianVolumeMeasure (I := I) (M := M) g) := hint (continuous_const.mul hcT)
    rw [integral_div, integral_add (hint hcSY) i2, integral_const_mul]
  rw [hsplit] at hAM
  have hZZ : ∫ x, g.inner x (Z x) (Z x) ∂(riemannianVolumeMeasure (I := I) (M := M) g) ≤
      (1 / κ) * ∫ x, normSq0S g x 2 (conformalStrain g Y x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
    have hZT := hIBP
    rw [hIBP] at hAM
    rw [neg_neg] at hAM
    rw [le_div_iff₀ (by positivity)] at hAM
    rw [div_mul_eq_mul_div, one_mul, le_div_iff₀ hκ]
    nlinarith
  -- the Korn identity
  have hKorn := integral_conformal_korn hdim g Z
  rw [hsolve] at hKorn
  have hRic (x : M) : ricciTensor g x (Z x) (Z x) = metricScalarAt g x / 2 * g.inner x (Z x) (Z x) :=
    ricciTensor_eq_half_metricScalarAt_mul_inner_of_finrank_eq_two g hdim x _ _
  have hcN : Continuous fun x => normSq0S g x 2 (metricNabla0S g (metricFlatTensor g Z) x) :=
    normSq0S_cont g _
  have hcR : Continuous fun x => metricScalarAt g x / 2 * g.inner x (Z x) (Z x) :=
    ((metricScalar_smooth g).continuous.div_const 2).mul hcZ
  simp only [hRic] at hKorn
  rw [integral_sub (hint hcN) (hint hcR)] at hKorn
  have hRle : ∫ x, metricScalarAt g x / 2 * g.inner x (Z x) (Z x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) ≤
      K₁ * ∫ x, g.inner x (Z x) (Z x) ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
    rw [← integral_const_mul]
    exact integral_mono (hint hcR) (hint (continuous_const.mul hcZ))
      (fun x => mul_le_mul_of_nonneg_right (hK₁ x) (metric_inner_self_nonneg g x _))
  have hdiv : ∫ x, (divergenceG g Z x) ^ 2 ∂(riemannianVolumeMeasure (I := I) (M := M) g) ≤
      2 * ∫ x, normSq0S g x 2 (metricNabla0S g (metricFlatTensor g Z) x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
    rw [← integral_const_mul]
    exact integral_mono (hint ((divergence_g_contMDiff g Z).continuous.pow 2))
      (hint (continuous_const.mul hcN)) (fun x => divergenceG_sq_le hdim g Z x)
  refine ⟨hconf, hZZ, ?_⟩
  have hA0 : 0 ≤ ∫ x, normSq0S g x 2 (conformalStrain g Y x)
      ∂(riemannianVolumeMeasure (I := I) (M := M) g) :=
    integral_nonneg fun x => normSq0S_nonneg g x 2 _
  have hK1Z := mul_le_mul_of_nonneg_left hZZ hK₁0
  have hfrac : K₁ * ((1 / κ) * ∫ x, normSq0S g x 2 (conformalStrain g Y x)
      ∂(riemannianVolumeMeasure (I := I) (M := M) g)) =
      K₁ / κ * ∫ x, normSq0S g x 2 (conformalStrain g Y x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by ring
  nlinarith

end BryantVerification.ConformalFields
