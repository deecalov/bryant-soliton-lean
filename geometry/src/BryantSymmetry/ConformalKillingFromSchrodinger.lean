import BryantSymmetry.TensorTraceFreePart
import BryantSymmetry.NearRoundLevelHessian

/-!
# The solvability of `S(div T) = S Y` from a weak tensor Schrödinger equation

* `TensorSchrodingerSolvable` (the new hypothesis): for every metric `γ` on the unit sphere, every
  smooth positive function `V` and every smooth covariant two-tensor field `F`, there is a smooth
  two-tensor field `T` with `∫ ⟨∇T, ∇T'⟩ + ∫ V ⟨T, T'⟩ = ∫ ⟨F, T'⟩` for every smooth two-tensor
  field `T'` (a weak solution of `∇*∇T + V T = F`).
* `eq_zero_of_integral_normSq`: a smooth two-tensor field with `∫ |D|² = 0` vanishes.
* **`conformalKillingSolvable_of_schrodinger`**: `TensorSchrodingerSolvable` implies
  `ConformalKillingSolvable` (Part 104). Take `V = R > 0` and `F = -2 S Y`; the trace-free symmetric
  part `T₀` of the solution (Part 108) is a weak solution against trace-free symmetric tensors. For
  `D = S(div T₀) - S Y`, which is trace-free symmetric, `S* = -div` (Part 101) and the polarised
  Weitzenböck identity (Part 108) give `∫ ⟨S(div T₀), D⟩ = -∫ ⟨div T₀, div D⟩
  = -½ (∫ ⟨∇T₀, ∇D⟩ + ∫ R ⟨T₀, D⟩) = -½ ∫ ⟨F, D⟩ = ∫ ⟨S Y, D⟩`, so `∫ |D|² = 0` and `D = 0`.
* **`rotationalSymmetryGoal_of_tensorSchrodinger`**: the goal of the program from
  `TensorSchrodingerSolvable` alone.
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

local notation "vol[" γ "]" => riemannianVolumeMeasure (I := 𝓡 2) (M := S2) γ

private local instance : MeasurableSpace S2 := borel S2
private local instance : BorelSpace S2 := ⟨rfl⟩

/-- **The hypothesis**: weak solvability of the tensor Schrödinger equation `∇*∇T + V T = F` for a
smooth positive potential `V` on every metric of the unit sphere. -/
def TensorSchrodingerSolvable : Prop :=
  ∀ γ : SmoothRiemannianMetric (𝓡 2) S2, ∀ V : S2 → ℝ, ContMDiff (𝓡 2) 𝓘(ℝ, ℝ) ∞ V →
    (∀ x, 0 < V x) → ∀ F : Tensor0SField (I := 𝓡 2) (M := S2) (n := ∞) 2,
      ∃ T : Tensor0SField (I := 𝓡 2) (M := S2) (n := ∞) 2,
        ∀ T' : Tensor0SField (I := 𝓡 2) (M := S2) (n := ∞) 2,
          ∫ x, inner0S γ x 3 (metricNabla0S γ T x) (metricNabla0S γ T' x) ∂vol[γ] +
              ∫ x, V x * inner0S γ x 2 (T x) (T' x) ∂vol[γ] =
            ∫ x, inner0S γ x 2 (F x) (T' x) ∂vol[γ]

/-- A smooth two-tensor field with `∫ |D|² = 0` vanishes. -/
theorem eq_zero_of_integral_normSq (γ : SmoothRiemannianMetric (𝓡 2) S2)
    (D : Tensor0SField (I := 𝓡 2) (M := S2) (n := ∞) 2)
    (h : ∫ x, normSq0S γ x 2 (D x) ∂vol[γ] = 0) : D = 0 := by
  let : (vol[γ]).IsOpenPosMeasure := riemannianVolumeMeasure_isOpenPosMeasure γ
  have hcont : Continuous fun x => normSq0S γ x 2 (D x) := (normSq0S_smooth γ D).continuous
  have hz := (integral_eq_zero_iff_of_nonneg (fun x => normSq0S_nonneg γ x 2 (D x))
    (integrable_vol γ hcont)).mp h
  have heq : (fun x => normSq0S γ x 2 (D x)) = fun _ => (0 : ℝ) :=
    (vol[γ]).eq_of_ae_eq hz hcont continuous_const
  apply DFunLike.ext
  intro x
  have hx : normSq0S γ x 2 (D x) = 0 := congrFun heq x
  exact (MetricFiberData.inner_self_eq_zero_iff (tensor0SMetricData γ x 2) (D x)).mp hx

/-- **`ConformalKillingSolvable` from the weak solvability of the tensor Schrödinger equation.** -/
theorem conformalKillingSolvable_of_schrodinger (h : TensorSchrodingerSolvable) :
    ConformalKillingSolvable := by
  intro γ hR Y
  obtain ⟨T, hT⟩ := h γ (metricScalarAt γ) (metricScalar_smooth γ) hR
    ((-2 : ℝ) • conformalStrain γ Y)
  have hT0 : IsTraceFreeSymm γ (tfPart γ T) := isTraceFreeSymm_tfPart finrank_sphereModel γ T
  refine ⟨tfPart γ T, hT0, ?_⟩
  set T0 := tfPart γ T with hT0def
  set D := conformalStrain γ (tensorDivField γ T0) - conformalStrain γ Y with hDdef
  have hD : IsTraceFreeSymm γ D :=
    isTraceFreeSymm_sub (isTraceFreeSymm_conformalStrain finrank_sphereModel γ _)
      (isTraceFreeSymm_conformalStrain finrank_sphereModel γ _)
  -- the weak equation for the trace-free symmetric part, tested with `D`
  have hw0 : ∫ x, inner0S γ x 3 (metricNabla0S γ T0 x) (metricNabla0S γ D x) ∂vol[γ] +
      ∫ x, metricScalarAt γ x * inner0S γ x 2 (T0 x) (D x) ∂vol[γ] =
      ∫ x, inner0S γ x 2 (((-2 : ℝ) • conformalStrain γ Y) x) (D x) ∂vol[γ] := by
    have e1 : ∫ x, inner0S γ x 3 (metricNabla0S γ T0 x) (metricNabla0S γ D x) ∂vol[γ] =
        ∫ x, inner0S γ x 3 (metricNabla0S γ T x) (metricNabla0S γ D x) ∂vol[γ] :=
      integral_congr_ae (Eventually.of_forall fun x =>
        (tfPart_pairing finrank_sphereModel γ T hD x).1)
    have e2 : ∫ x, metricScalarAt γ x * inner0S γ x 2 (T0 x) (D x) ∂vol[γ] =
        ∫ x, metricScalarAt γ x * inner0S γ x 2 (T x) (D x) ∂vol[γ] :=
      integral_congr_ae (Eventually.of_forall fun x => by
        beta_reduce
        rw [(tfPart_pairing finrank_sphereModel γ T hD x).2])
    rw [e1, e2]
    exact hT D
  -- the polarised Weitzenböck identity and the adjoint of the conformal strain
  have hW := integral_tensor_weitzenbock_pair finrank_sphereModel γ hT0 hD
  have hS := integral_inner_conformalStrain finrank_sphereModel γ hD (tensorDivField γ T0)
  have hg : (fun x => γ.inner x (tensorDivField γ T0 x) (tensorDivField γ D x)) =
      fun x => inner0S γ x 1 (covDiv0SField γ T0 x) (covDiv0SField γ D x) :=
    funext fun x => inner_sharpCovector γ _ _ x
  have hS' : ∫ x, inner0S γ x 2 (conformalStrain γ (tensorDivField γ T0) x) (D x) ∂vol[γ] =
      -∫ x, inner0S γ x 1 (covDiv0SField γ T0 x) (covDiv0SField γ D x) ∂vol[γ] := by
    rw [hS]
    exact congrArg (fun u => -u) (congrArg (fun F => ∫ x, F x ∂vol[γ]) hg)
  -- the right-hand side
  have hF : ∫ x, inner0S γ x 2 (((-2 : ℝ) • conformalStrain γ Y) x) (D x) ∂vol[γ] =
      -2 * ∫ x, inner0S γ x 2 (conformalStrain γ Y x) (D x) ∂vol[γ] := by
    rw [← integral_const_mul]
    exact integral_congr_ae (Eventually.of_forall fun x => inner0S_smul_left' γ x 2 (-2) _ _)
  -- `∫ |D|² = 0`
  have hc1 : Continuous fun x =>
      inner0S γ x 2 (conformalStrain γ (tensorDivField γ T0) x) (D x) :=
    (inner0S_field_smooth γ _ _).continuous
  have hc2 : Continuous fun x => inner0S γ x 2 (conformalStrain γ Y x) (D x) :=
    (inner0S_field_smooth γ _ _).continuous
  have hDD : ∫ x, normSq0S γ x 2 (D x) ∂vol[γ] = 0 := by
    have hsplit : ∀ x, normSq0S γ x 2 (D x) =
        inner0S γ x 2 (conformalStrain γ (tensorDivField γ T0) x) (D x) -
          inner0S γ x 2 (conformalStrain γ Y x) (D x) := fun x => by
      change inner0S γ x 2 (conformalStrain γ (tensorDivField γ T0) x - conformalStrain γ Y x)
        (D x) = _
      rw [inner0S_sub_left]
    rw [integral_congr_ae (Eventually.of_forall hsplit),
      integral_sub (integrable_vol γ hc1) (integrable_vol γ hc2)]
    linarith
  exact sub_eq_zero.mp (eq_zero_of_integral_normSq γ D hDD)

end BryantVerification.ConformalFields

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.Roundness BryantVerification.UpstreamAdapter
open BryantVerification.ConformalFields
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [SigmaCompactSpace M]

/-- **The goal of the program from the weak solvability of the tensor Schrödinger equation**:
on every three-manifold, `RotationalSymmetryGoal f kappa`, assuming only
`TensorSchrodingerSolvable`. -/
theorem rotationalSymmetryGoal_of_tensorSchrodinger (h : TensorSchrodingerSolvable)
    (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ) : RotationalSymmetryGoal f kappa :=
  rotationalSymmetryGoal_of_conformalKillingSolvable (conformalKillingSolvable_of_schrodinger h)
    f kappa

end BryantVerification.Symmetry
