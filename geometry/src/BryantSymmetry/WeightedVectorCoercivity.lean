import BryantSymmetry.WeightedCompactGreen
import BryantSymmetry.VectorDriftSmooth
import BryantSymmetry.VectorBochner

/-! A genuine weighted Poincare estimate for compactly supported vector fields.
The constant is independent of the sublevel and there is no quotient by grad F. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1200000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "dvol" g => riemannianVolumeMeasure (I := model 3) (M := M) g

omit [T2Space M] [SigmaCompactSpace M] in
/-- Pointwise Young estimate for the cross term in the weighted Green identity. -/
theorem weighted_energy_cross_bound (g : SmoothRiemannianMetric (model 3) M)
    (u N : C^∞⟮model 3, M; ℝ⟯) (D : M → ℝ) {C : ℝ} (hC : 0 ≤ C)
    (hN : ∀ x, 0 ≤ N x) (hD : ∀ x, 0 ≤ D x)
    (hu : ∀ x, g.inner x (gradFun g u x) (gradFun g u x) ≤ C)
    (hgrad : ∀ x, g.inner x (gradFun g N x) (gradFun g N x) ≤ 4 * N x * D x)
    (x : M) :
    -g.inner x (gradFun g N x) (gradFun g u x) ≤ C / 2 * N x + 2 * D x := by
  have hNx := hN x
  have hDx := hD x
  have hcs := DifferentialGeometry.Analysis.Laplacian.metric_inner_cauchy_schwarz_sq g x
    (gradFun g N x) (gradFun g u x)
  have hcs' := hcs.trans ((mul_le_mul_of_nonneg_right (hgrad x)
    (metric_inner_self_nonneg g x _)).trans
      (mul_le_mul_of_nonneg_left (hu x) (by positivity : 0 ≤ 4 * N x * D x)))
  apply le_of_sq_le_sq (b := C / 2 * N x + 2 * D x) ?_ (by positivity)
  nlinarith only [hcs', sq_nonneg (C / 2 * N x - 2 * D x)]

/-- Weighted energy estimate from a positive constant drift of an exhaustion. -/
theorem weighted_test_coercivity (g : SmoothRiemannianMetric (model 3) M)
    (f u N : C^∞⟮model 3, M; ℝ⟯) (D : M → ℝ) {C : ℝ} (hC : 0 ≤ C)
    (hNcs : HasCompactSupport (N : M → ℝ)) (hN : ∀ x, 0 ≤ N x)
    (hDcont : Continuous D) (hDcs : HasCompactSupport D) (hD : ∀ x, 0 ≤ D x)
    (hLu : ∀ x, weightedLaplacian g f u x = C)
    (hu : ∀ x, g.inner x (gradFun g u x) (gradFun g u x) ≤ C)
    (hgrad : ∀ x, g.inner x (gradFun g N x) (gradFun g N x) ≤ 4 * N x * D x) :
    C * (∫ x, N x * Real.exp (-f x) ∂(dvol g)) ≤
      4 * (∫ x, D x * Real.exp (-f x) ∂(dvol g)) := by
  let e : M → ℝ := fun x => Real.exp (-f x)
  have he : Continuous e := Real.continuous_exp.comp f.contMDiff.continuous.neg
  have hiN : Integrable (fun x => N x * e x) (dvol g) :=
    Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
      (N.contMDiff.continuous.mul he) hNcs.mul_right
  have hiD : Integrable (fun x => D x * e x) (dvol g) :=
    Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
      (hDcont.mul he) hDcs.mul_right
  let A : M → ℝ := fun x => g.inner x (gradFun g N x) (gradFun g u x)
  have hAcont : Continuous A :=
    (Metric.contMDiff_metric_inner g (gradG g N) (gradG g u)).continuous
  have hAcs : HasCompactSupport A := by
    have hg := hasCompactSupport_grad_g g N hNcs
    apply hg.mono'
    intro x hx
    by_contra hnot
    have hz : gradG g N x = 0 := image_eq_zero_of_notMem_tsupport hnot
    apply hx
    change g.inner x (gradG g N x) (gradG g u x) = 0
    rw [hz, map_zero, zero_apply]
  have hiA : Integrable (fun x => A x * e x) (dvol g) :=
    Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
      (hAcont.mul he) hAcs.mul_right
  have hzero := weighted_green_zero_of_compact_test g f N u hNcs
  simp only [hLu] at hzero
  have hsplit : (∫ x, (N x * C + A x) * e x ∂(dvol g)) =
      C * (∫ x, N x * e x ∂(dvol g)) + ∫ x, A x * e x ∂(dvol g) := by
    simp_rw [add_mul, mul_comm (N _) C, mul_assoc]
    rw [integral_add (hiN.const_mul C) hiA, integral_const_mul]
  have hz : C * (∫ x, N x * e x ∂(dvol g)) +
      ∫ x, A x * e x ∂(dvol g) = 0 := by
    rw [← hsplit]
    exact hzero
  have hbound : (∫ x, -A x * e x ∂(dvol g)) ≤
      C / 2 * (∫ x, N x * e x ∂(dvol g)) +
        2 * (∫ x, D x * e x ∂(dvol g)) := by
    have hiNeg : Integrable (fun x => -A x * e x) (dvol g) := by
      apply hiA.neg.congr
      exact Eventually.of_forall fun x => by change -(A x * e x) = -A x * e x; ring
    calc
      _ ≤ ∫ x, (C / 2 * N x + 2 * D x) * e x ∂(dvol g) := by
        apply integral_mono hiNeg ?_ (fun x => ?_)
        · simp_rw [add_mul, mul_assoc]
          exact (hiN.const_mul (C / 2)).add (hiD.const_mul 2)
        · exact mul_le_mul_of_nonneg_right
            (weighted_energy_cross_bound g u N D hC hN hD hu hgrad x) (Real.exp_pos _).le
      _ = _ := by
        simp_rw [add_mul, mul_assoc]
        rw [integral_add (hiN.const_mul (C / 2)) (hiD.const_mul 2),
          integral_const_mul, integral_const_mul]
  have hneg : (∫ x, -A x * e x ∂(dvol g)) = -∫ x, A x * e x ∂(dvol g) := by
    simp_rw [neg_mul, integral_neg]
  rw [hneg] at hbound
  dsimp only [e] at hz hbound
  linarith

omit [SigmaCompactSpace M] in
/-- The energy density of a smooth vector field is continuous. -/
theorem continuous_vector_energy (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) :
    Continuous (frobeniusSqGradVector g W) := by
  have hc := ((weightedLaplacian_contMDiff g f (vectorNormSquared g W)).continuous.sub
    ((continuous_const (y := (2 : ℝ))).mul
      (Metric.contMDiff_metric_inner g (vectorDriftField g f W) W).continuous)).div_const 2
  convert hc using 1
  funext x
  change frobeniusSqGradVector g W x =
    (weightedLaplacian g f (vectorNormSquared g W) x -
      2 * g.inner x (vectorDriftField g f W x) (W x)) / 2
  rw [vectorDriftField_apply, vector_norm_weighted_laplacian]
  ring

omit [T2Space M] [SigmaCompactSpace M] in
/-- Compact support of a field implies compact support of its energy density. -/
theorem compactSupport_vector_energy (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) (hW : HasCompactSupport (W : ∀ x, TangentSpace (model 3) x)) :
    HasCompactSupport (frobeniusSqGradVector g W) := by
  apply hW.mono'
  intro x hx
  by_contra hnot
  have he : ∀ᶠ y in 𝓝 x, W y = (0 : TangentSpace (model 3) y) :=
    notMem_tsupport_iff_eventuallyEq.mp hnot
  have hc := (LeviCivita g).isCovariantDerivativeOnUniv.congr_of_eventuallyEq
    W.mdifferentiableAt
    (mdifferentiableAt_zeroSection (𝕜 := ℝ) (F := Model 3) (E := TangentSpace (model 3))
      (IB := model 3)) Filter.univ_mem he
  have hz := congrArg (fun φ => φ x) (LeviCivita g).zero
  change (LeviCivita g) (fun y : M => (0 : TangentSpace (model 3) y)) x = 0 at hz
  apply hx
  unfold frobeniusSqGradVector
  rw [hc, hz]
  simp

/-- Uniform coercivity for compactly supported smooth vector fields. -/
theorem weighted_vector_coercivity (g : SmoothRiemannianMetric (model 3) M)
    (f u : C^∞⟮model 3, M; ℝ⟯) {C : ℝ} (hC : 0 ≤ C)
    (hLu : ∀ x, weightedLaplacian g f u x = C)
    (hu : ∀ x, g.inner x (gradFun g u x) (gradFun g u x) ≤ C)
    (W : SmoothVectorField M) (hW : HasCompactSupport (W : ∀ x, TangentSpace (model 3) x)) :
    C * (∫ x, g.inner x (W x) (W x) * Real.exp (-f x) ∂(dvol g)) ≤
      4 * (∫ x, frobeniusSqGradVector g W x * Real.exp (-f x) ∂(dvol g)) := by
  have hN : HasCompactSupport (vectorNormSquared g W : M → ℝ) := by
    apply hW.mono'
    intro x hx
    exact subset_tsupport _ (fun hz => hx (by simp [vectorNormSquared, hz]))
  exact weighted_test_coercivity g f u (vectorNormSquared g W) (frobeniusSqGradVector g W)
    hC hN (fun x => metric_inner_self_nonneg g x _)
    (continuous_vector_energy g f W) (compactSupport_vector_energy g W hW)
    (fun x => Finset.sum_nonneg fun _ _ => metric_inner_self_nonneg g x _)
    hLu hu (vector_norm_gradient_bound g W)

/-- On the soliton the positive energy constant depends only on the geometry.
This applies to tests supported in any sublevel, with the same constant. -/
theorem steady_weighted_vector_coercivity {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ) :
    ∃ C : ℝ, 0 < C ∧ ∀ W : SmoothVectorField M,
      HasCompactSupport (W : ∀ x, TangentSpace (model 3) x) →
      C * (∫ x, g.inner x (W x) (W x) * Real.exp (-f x) ∂(dvol g)) ≤
        4 * (∫ x, frobeniusSqGradVector g W x * Real.exp (-f x) ∂(dvol g)) := by
  obtain ⟨C, hC, hid⟩ := hamilton_constant_positive h
  refine ⟨C, hC, fun W hW => weighted_vector_coercivity g f (paperPotential f) hC.le ?_ ?_ W hW⟩
  · intro x
    have hp := shiftedPotential_weighted_laplacian h.steady hid x x
    simpa only [shiftedPotential, weightedLaplacian_add, weightedLaplacian_const, add_zero] using hp
  · intro x
    rw [paperPotential_gradient]
    simp only [map_neg, neg_apply, neg_neg]
    linarith [hid x, steady_scalar_positive h x]

end BryantVerification.VectorTransport
