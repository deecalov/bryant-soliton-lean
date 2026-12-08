import BryantSymmetry.EnergySolutionGluing
import BryantSymmetry.SmoothPositivePart

/-! Pointwise calculus for the Kato test field.

For a smooth vector field `W` and `ε > 0` let `s = √(|W|² + ε²)` (`regNorm`). For a smooth
function `ψ ≥ 0` put `θ = ψ / s` (`katoWeight`) and `Φ = θ W`. Then, pointwise,

* `⟨∇W, ∇Φ⟩ ≥ ⟨∇ψ, ∇s⟩` (`kato_energy_lower`): Kato's inequality in energy form;
* `|∇Φ|² ≤ |∇W|² + |∇ψ|²` when `θ ≤ 1` (`kato_frobenius_upper`);
* `-⟨Q, Φ⟩ ≤ B ψ` when `|Q| ≤ B` (`kato_drift_pairing`).

If `ψ = Θ(s - b) ζ` with the smooth positive part `Θ` and `ζ = 1` near the point, then
`|∇ψ|² ≤ ⟨∇ψ, ∇s⟩ - ⟨∇ψ, ∇b⟩` (`kato_test_gradient`), because `0 ≤ Θ' ≤ 1`. All derivatives
are obtained from the product rule, the chain rule for one real function, the Leibniz rule of
the Levi-Civita connection and the metric compatibility. -/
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
open BryantVerification.SmoothTruncation
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1000000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

omit [T2Space M] [SigmaCompactSpace M] in
/-- The gradient is the metric dual of the differential. -/
theorem inner_gradFun_mv (g : SmoothRiemannianMetric (model 3) M) (φ : M → ℝ) (x : M)
    (v : TangentSpace (model 3) x) :
    g.inner x (gradFun g φ x) v = mvfderiv (I := model 3) φ x v :=
  inner_gradFun g φ x v

omit [T2Space M] [SigmaCompactSpace M] in
/-- A linear relation between differentials gives the same relation between gradients. -/
theorem gradFun_add_of_mvfderiv (g : SmoothRiemannianMetric (model 3) M) {φ φ₁ φ₂ : M → ℝ}
    {x : M} {c₁ c₂ : ℝ}
    (hφ : ∀ v : TangentSpace (model 3) x, mvfderiv (I := model 3) φ x v =
      c₁ * mvfderiv (I := model 3) φ₁ x v + c₂ * mvfderiv (I := model 3) φ₂ x v) :
    gradFun g φ x = c₁ • gradFun g φ₁ x + c₂ • gradFun g φ₂ x := by
  apply metricFlatLinear_injective g x
  ext v
  rw [metricFlatLinear_apply, inner_gradFun_mv, hφ v, map_add, map_smul, map_smul]
  simp only [LinearMap.add_apply, LinearMap.smul_apply, metricFlatLinear_apply,
    inner_gradFun_mv, smul_eq_mul]

omit [T2Space M] [SigmaCompactSpace M] in
theorem gradFun_smul_of_mvfderiv (g : SmoothRiemannianMetric (model 3) M) {φ φ₁ : M → ℝ}
    {x : M} {c : ℝ}
    (hφ : ∀ v : TangentSpace (model 3) x, mvfderiv (I := model 3) φ x v =
      c * mvfderiv (I := model 3) φ₁ x v) :
    gradFun g φ x = c • gradFun g φ₁ x := by
  have h := gradFun_add_of_mvfderiv g (φ := φ) (φ₁ := φ₁) (φ₂ := φ₁) (c₁ := c) (c₂ := 0)
    (fun v => by rw [hφ v]; ring)
  rw [h, zero_smul, add_zero]

omit [SigmaCompactSpace M] in
/-- The product rule for the differential of real functions. -/
theorem mvfderiv_mul_apply (a b : C^∞⟮model 3, M; ℝ⟯) (x : M)
    (v : TangentSpace (model 3) x) :
    mvfderiv (I := model 3) (fun y => a y * b y) x v =
      mvfderiv (I := model 3) a x v * b x + a x * mvfderiv (I := model 3) b x v := by
  obtain ⟨Z, hZ⟩ := ContMDiffSection.exists_eq_at
    (I := model 3) (F := Model 3) (V := TangentSpace (model 3)) (n := (⊤ : ℕ∞)) x v
  subst hZ
  exact tangentSectionAction_mul (I := model 3) Z a.contMDiff b.contMDiff x

omit [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M] in
/-- The chain rule for a real function of a real function on the manifold. -/
theorem mvfderiv_comp_real {Λ : ℝ → ℝ} {Λ' : ℝ} {φ : M → ℝ} {x : M}
    (hΛ : HasDerivAt Λ Λ' (φ x)) (hφ : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) φ x)
    (v : TangentSpace (model 3) x) :
    mvfderiv (I := model 3) (fun y => Λ (φ y)) x v = Λ' * mvfderiv (I := model 3) φ x v := by
  have h1 := (hΛ.hasFDerivAt.hasMFDerivAt).comp x hφ.hasMFDerivAt
  have h2 := h1.mfderiv
  have h3 : mvfderiv (I := model 3) (fun y => Λ (φ y)) x v =
      (ContinuousLinearMap.smulRight (1 : ℝ →L[ℝ] ℝ) Λ')
        (mvfderiv (I := model 3) φ x v) := congrArg (fun L => L v) h2
  rw [h3, ContinuousLinearMap.smulRight_apply]
  show mvfderiv (I := model 3) φ x v • Λ' = Λ' * mvfderiv (I := model 3) φ x v
  rw [smul_eq_mul, mul_comm]

omit [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M] in
/-- The differential of a difference. -/
theorem mvfderiv_sub_apply (a b : C^∞⟮model 3, M; ℝ⟯) (x : M)
    (v : TangentSpace (model 3) x) :
    mvfderiv (I := model 3) (fun y => a y - b y) x v =
      mvfderiv (I := model 3) a x v - mvfderiv (I := model 3) b x v := by
  have h := mfderiv_sub (I := model 3)
    (a.contMDiff.mdifferentiableAt (by simp) : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) (a : M → ℝ) x)
    (b.contMDiff.mdifferentiableAt (by simp) : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) (b : M → ℝ) x)
  exact congrArg (fun L => L v) h

omit [T2Space M] [SigmaCompactSpace M] in
/-- The differential of a function which vanishes near the point. -/
theorem gradFun_eq_zero_of_eventuallyEq_zero (g : SmoothRiemannianMetric (model 3) M)
    {φ : M → ℝ} {x : M} (hφ : φ =ᶠ[𝓝 x] fun _ => 0) : gradFun g φ x = 0 := by
  apply metricFlatLinear_injective g x
  ext v
  rw [metricFlatLinear_apply, inner_gradFun, hφ.mfderiv_eq, mfderiv_const, map_zero]
  rfl

/-- The regularized norm `√(|W|² + ε²)`. -/
def regNorm (g : SmoothRiemannianMetric (model 3) M) (W : SmoothVectorField M) (ε : ℝ)
    (hε : 0 < ε) : C^∞⟮model 3, M; ℝ⟯ :=
  ⟨fun x => Real.sqrt (vectorNormSquared g W x + ε ^ 2), fun x =>
    ((Real.contDiffAt_sqrt
      (add_pos_of_nonneg_of_pos (metric_inner_self_nonneg g x (W x)) (pow_pos hε 2)).ne').contMDiffAt).comp
      x (((vectorNormSquared g W).contMDiff.add contMDiff_const) x)⟩

omit [T2Space M] [SigmaCompactSpace M] in
theorem regNorm_sq (g : SmoothRiemannianMetric (model 3) M) (W : SmoothVectorField M) (ε : ℝ)
    (hε : 0 < ε) (x : M) : regNorm g W ε hε x ^ 2 = vectorNormSquared g W x + ε ^ 2 :=
  Real.sq_sqrt (add_pos_of_nonneg_of_pos (metric_inner_self_nonneg g x (W x)) (pow_pos hε 2)).le

omit [T2Space M] [SigmaCompactSpace M] in
theorem regNorm_pos (g : SmoothRiemannianMetric (model 3) M) (W : SmoothVectorField M) (ε : ℝ)
    (hε : 0 < ε) (x : M) : 0 < regNorm g W ε hε x :=
  Real.sqrt_pos.mpr (add_pos_of_nonneg_of_pos (metric_inner_self_nonneg g x (W x)) (pow_pos hε 2))

omit [T2Space M] [SigmaCompactSpace M] in
/-- `∇|W|² = 2 s ∇s`. -/
theorem regNorm_grad (g : SmoothRiemannianMetric (model 3) M) (W : SmoothVectorField M) (ε : ℝ)
    (hε : 0 < ε) (x : M) :
    gradFun g (vectorNormSquared g W) x =
      (2 * regNorm g W ε hε x) • gradFun g (regNorm g W ε hε) x := by
  apply gradFun_smul_of_mvfderiv
  intro v
  have hne : vectorNormSquared g W x + ε ^ 2 ≠ 0 :=
    (add_pos_of_nonneg_of_pos (metric_inner_self_nonneg g x (W x)) (pow_pos hε 2)).ne'
  have hΛ : HasDerivAt (fun t : ℝ => Real.sqrt (t + ε ^ 2))
      (1 / (2 * Real.sqrt (vectorNormSquared g W x + ε ^ 2)) * 1) (vectorNormSquared g W x) :=
    (Real.hasDerivAt_sqrt hne).comp (vectorNormSquared g W x)
      ((hasDerivAt_id (vectorNormSquared g W x)).add_const (ε ^ 2))
  have h := mvfderiv_comp_real hΛ
    ((vectorNormSquared g W).contMDiff.mdifferentiableAt (by simp)) v
  have hs0 := (regNorm_pos g W ε hε x).ne'
  have h' : mvfderiv (I := model 3) (regNorm g W ε hε) x v =
      1 / (2 * regNorm g W ε hε x) * 1 * mvfderiv (I := model 3) (vectorNormSquared g W) x v := h
  rw [h']
  field_simp

omit [SigmaCompactSpace M] in
/-- **Kato's inequality** for the regularized norm. -/
theorem regNorm_grad_sq_le (g : SmoothRiemannianMetric (model 3) M) (W : SmoothVectorField M)
    (ε : ℝ) (hε : 0 < ε) (x : M) :
    g.inner x (gradFun g (regNorm g W ε hε) x) (gradFun g (regNorm g W ε hε) x) ≤
      frobeniusSqGradVector g W x := by
  have h1 := vector_norm_gradient_bound g W x
  rw [regNorm_grad g W ε hε x] at h1
  simp only [map_smul, smul_apply, smul_eq_mul] at h1
  have hs := regNorm_sq g W ε hε x
  have hpos := regNorm_pos g W ε hε x
  have hF : 0 ≤ frobeniusSqGradVector g W x :=
    Finset.sum_nonneg fun _ _ => metric_inner_self_nonneg g x _
  have hN0 : 0 ≤ vectorNormSquared g W x := metric_inner_self_nonneg g x (W x)
  have hle : regNorm g W ε hε x ^ 2 * g.inner x (gradFun g (regNorm g W ε hε) x)
      (gradFun g (regNorm g W ε hε) x) ≤ regNorm g W ε hε x ^ 2 * frobeniusSqGradVector g W x := by
    nlinarith [mul_nonneg (sq_nonneg ε) hF]
  exact le_of_mul_le_mul_left hle (by positivity)

/-- The weight `θ = ψ / s`. -/
def katoWeight (g : SmoothRiemannianMetric (model 3) M) (W : SmoothVectorField M) (ε : ℝ)
    (hε : 0 < ε) (ψ : C^∞⟮model 3, M; ℝ⟯) : C^∞⟮model 3, M; ℝ⟯ :=
  ⟨fun x => ψ x * (regNorm g W ε hε x)⁻¹,
    ψ.contMDiff.mul ((regNorm g W ε hε).contMDiff.inv₀ fun x => (regNorm_pos g W ε hε x).ne')⟩

omit [T2Space M] [SigmaCompactSpace M] in
theorem katoWeight_mul (g : SmoothRiemannianMetric (model 3) M) (W : SmoothVectorField M)
    (ε : ℝ) (hε : 0 < ε) (ψ : C^∞⟮model 3, M; ℝ⟯) (x : M) :
    katoWeight g W ε hε ψ x * regNorm g W ε hε x = ψ x := by
  show ψ x * (regNorm g W ε hε x)⁻¹ * regNorm g W ε hε x = ψ x
  rw [mul_assoc, inv_mul_cancel₀ (regNorm_pos g W ε hε x).ne', mul_one]

omit [SigmaCompactSpace M] in
/-- `∇ψ = s ∇θ + θ ∇s`. -/
theorem katoWeight_grad (g : SmoothRiemannianMetric (model 3) M) (W : SmoothVectorField M)
    (ε : ℝ) (hε : 0 < ε) (ψ : C^∞⟮model 3, M; ℝ⟯) (x : M) :
    gradFun g ψ x = regNorm g W ε hε x • gradFun g (katoWeight g W ε hε ψ) x +
      katoWeight g W ε hε ψ x • gradFun g (regNorm g W ε hε) x := by
  apply gradFun_add_of_mvfderiv
  intro v
  have hfun : (ψ : M → ℝ) = fun y => katoWeight g W ε hε ψ y * regNorm g W ε hε y :=
    funext fun y => (katoWeight_mul g W ε hε ψ y).symm
  have h := mvfderiv_mul_apply (katoWeight g W ε hε ψ) (regNorm g W ε hε) x v
  rw [← hfun] at h
  rw [h]
  ring

omit [T2Space M] [SigmaCompactSpace M] in
/-- The Leibniz rule of the Levi-Civita connection for a scalar multiple. -/
theorem leviCivita_smoothSmul (g : SmoothRiemannianMetric (model 3) M)
    (θ : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) (x : M)
    (v : TangentSpace (model 3) x) :
    (LeviCivita g) (smoothSmul (I := model 3) θ θ.contMDiff W) x v =
      θ x • (LeviCivita g) W x v + mvfderiv (I := model 3) θ x v • W x := by
  have h : (LeviCivita g) ((θ : M → ℝ) • (W : ∀ y, TangentSpace (model 3) y)) x =
      θ x • (LeviCivita g) W x + (mvfderiv (I := model 3) θ x).smulRight (W x) :=
    (LeviCivita g).isCovariantDerivativeOnUniv.leibniz (W.mdifferentiableAt (x := x))
      (θ.contMDiff.mdifferentiableAt (by simp))
  show (LeviCivita g) ((θ : M → ℝ) • (W : ∀ y, TangentSpace (model 3) y)) x v = _
  rw [h]
  simp only [add_apply, smul_apply, ContinuousLinearMap.smulRight_apply]

omit [SigmaCompactSpace M] in
/-- The energy density of `W` against `θ W`. -/
theorem vectorEnergyDensity_smoothSmul_right (g : SmoothRiemannianMetric (model 3) M)
    (θ : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) (x : M) :
    vectorEnergyDensity g W (smoothSmul (I := model 3) θ θ.contMDiff W) x =
      θ x * frobeniusSqGradVector g W x +
        1 / 2 * g.inner x (gradFun g θ x) (gradFun g (vectorNormSquared g W) x) := by
  classical
  have hB : ∀ i j, g.inner x (smoothOrthoFrame g x i x) (smoothOrthoFrame g x j x) =
      if i = j then (1 : ℝ) else 0 := fun i j => smoothOrthoFrame_orthonormal_at_center g x i j
  rw [g_inner_eq_orthonormal_parseval_sum g x (gradFun g θ x)
    (gradFun g (vectorNormSquared g W) x) (fun i => smoothOrthoFrame g x i x) hB]
  unfold vectorEnergyDensity frobeniusSqGradVector
  rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  have h1 : g.inner x (gradFun g θ x) (smoothOrthoFrame g x i x) =
      mvfderiv (I := model 3) θ x (smoothOrthoFrame g x i x) := inner_gradFun_mv g θ x _
  have h2 : g.inner x (smoothOrthoFrame g x i x) (gradFun g (vectorNormSquared g W) x) =
      2 * g.inner x ((LeviCivita g) W x (smoothOrthoFrame g x i x)) (W x) := by
    rw [g.symm x (smoothOrthoFrame g x i x), inner_gradFun]
    exact mvfderiv_inner_self g W.contMDiff x (smoothOrthoFrame g x i x)
  rw [leviCivita_smoothSmul, h1, h2, map_add, map_smul, map_smul]
  simp only [smul_eq_mul]
  ring

omit [SigmaCompactSpace M] in
/-- The squared norm of the gradient of `θ W`. -/
theorem frobeniusSq_smoothSmul (g : SmoothRiemannianMetric (model 3) M)
    (θ : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) (x : M) :
    frobeniusSqGradVector g (smoothSmul (I := model 3) θ θ.contMDiff W) x =
      θ x ^ 2 * frobeniusSqGradVector g W x +
        θ x * g.inner x (gradFun g θ x) (gradFun g (vectorNormSquared g W) x) +
        vectorNormSquared g W x * g.inner x (gradFun g θ x) (gradFun g θ x) := by
  classical
  have hB : ∀ i j, g.inner x (smoothOrthoFrame g x i x) (smoothOrthoFrame g x j x) =
      if i = j then (1 : ℝ) else 0 := fun i j => smoothOrthoFrame_orthonormal_at_center g x i j
  rw [g_inner_eq_orthonormal_parseval_sum g x (gradFun g θ x)
    (gradFun g (vectorNormSquared g W) x) (fun i => smoothOrthoFrame g x i x) hB,
    g_inner_eq_orthonormal_parseval_sum g x (gradFun g θ x) (gradFun g θ x)
      (fun i => smoothOrthoFrame g x i x) hB]
  unfold frobeniusSqGradVector
  rw [Finset.mul_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib,
    ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  have h1 : g.inner x (gradFun g θ x) (smoothOrthoFrame g x i x) =
      mvfderiv (I := model 3) θ x (smoothOrthoFrame g x i x) := inner_gradFun_mv g θ x _
  have h1' : g.inner x (smoothOrthoFrame g x i x) (gradFun g θ x) =
      mvfderiv (I := model 3) θ x (smoothOrthoFrame g x i x) := by
    rw [g.symm x (smoothOrthoFrame g x i x)]
    exact inner_gradFun_mv g θ x _
  have h2 : g.inner x (smoothOrthoFrame g x i x) (gradFun g (vectorNormSquared g W) x) =
      2 * g.inner x ((LeviCivita g) W x (smoothOrthoFrame g x i x)) (W x) := by
    rw [g.symm x (smoothOrthoFrame g x i x), inner_gradFun]
    exact mvfderiv_inner_self g W.contMDiff x (smoothOrthoFrame g x i x)
  have h3 : (LeviCivita g).toFun (smoothSmul (I := model 3) θ θ.contMDiff W) x
      (smoothOrthoFrame g x i x) =
      θ x • (LeviCivita g) W x (smoothOrthoFrame g x i x) +
        mvfderiv (I := model 3) θ x (smoothOrthoFrame g x i x) • W x :=
    leviCivita_smoothSmul g θ W x _
  rw [h3, h1, h1', h2]
  simp only [map_add, map_smul, add_apply, smul_apply, smul_eq_mul]
  rw [g.symm x (W x) ((LeviCivita g) W x (smoothOrthoFrame g x i x))]
  show _ = _ + _ + g.inner x (W x) (W x) * _
  ring

omit [SigmaCompactSpace M] in
/-- **Kato's inequality in energy form.** -/
theorem kato_energy_lower (g : SmoothRiemannianMetric (model 3) M) (W : SmoothVectorField M)
    (ε : ℝ) (hε : 0 < ε) (ψ : C^∞⟮model 3, M; ℝ⟯) (x : M) (hψ : 0 ≤ ψ x) :
    g.inner x (gradFun g ψ x) (gradFun g (regNorm g W ε hε) x) ≤
      vectorEnergyDensity g W (smoothSmul (I := model 3) (katoWeight g W ε hε ψ)
        (katoWeight g W ε hε ψ).contMDiff W) x := by
  have hpos := regNorm_pos g W ε hε x
  have hθ : 0 ≤ katoWeight g W ε hε ψ x := mul_nonneg hψ (inv_pos.mpr hpos).le
  have hk := regNorm_grad_sq_le g W ε hε x
  rw [vectorEnergyDensity_smoothSmul_right, regNorm_grad g W ε hε x,
    katoWeight_grad g W ε hε ψ x]
  simp only [map_add, map_smul, add_apply, smul_apply, smul_eq_mul]
  nlinarith [mul_nonneg hθ (sub_nonneg.mpr hk)]

omit [SigmaCompactSpace M] in
/-- The energy density of the Kato test field. -/
theorem kato_frobenius_upper (g : SmoothRiemannianMetric (model 3) M) (W : SmoothVectorField M)
    (ε : ℝ) (hε : 0 < ε) (ψ : C^∞⟮model 3, M; ℝ⟯) (x : M) (hψ : 0 ≤ ψ x)
    (hθ1 : katoWeight g W ε hε ψ x ≤ 1) :
    frobeniusSqGradVector g (smoothSmul (I := model 3) (katoWeight g W ε hε ψ)
        (katoWeight g W ε hε ψ).contMDiff W) x ≤
      frobeniusSqGradVector g W x + g.inner x (gradFun g ψ x) (gradFun g ψ x) := by
  have hpos := regNorm_pos g W ε hε x
  have hθ : 0 ≤ katoWeight g W ε hε ψ x := mul_nonneg hψ (inv_pos.mpr hpos).le
  have hs := regNorm_sq g W ε hε x
  have hF : 0 ≤ frobeniusSqGradVector g W x :=
    Finset.sum_nonneg fun _ _ => metric_inner_self_nonneg g x _
  have hgθ := metric_inner_self_nonneg g x (gradFun g (katoWeight g W ε hε ψ) x)
  have hgs := metric_inner_self_nonneg g x (gradFun g (regNorm g W ε hε) x)
  rw [frobeniusSq_smoothSmul, regNorm_grad g W ε hε x, katoWeight_grad g W ε hε ψ x]
  simp only [map_add, map_smul, add_apply, smul_apply, smul_eq_mul]
  rw [g.symm x (gradFun g (regNorm g W ε hε) x) (gradFun g (katoWeight g W ε hε ψ) x)]
  nlinarith [mul_nonneg (sq_nonneg ε) hgθ, mul_nonneg (sq_nonneg (katoWeight g W ε hε ψ x)) hgs,
    mul_nonneg (mul_nonneg hθ (sub_nonneg.mpr hθ1)) hF, mul_nonneg hθ hF]

omit [T2Space M] [SigmaCompactSpace M] in
/-- The pairing of a bounded vector with the Kato test field. -/
theorem kato_drift_pairing (g : SmoothRiemannianMetric (model 3) M) (W : SmoothVectorField M)
    (ε : ℝ) (hε : 0 < ε) (ψ : C^∞⟮model 3, M; ℝ⟯) (x : M) (hψ : 0 ≤ ψ x)
    (Q : TangentSpace (model 3) x) {B : ℝ} (hB : 0 ≤ B) (hQ : g.inner x Q Q ≤ B ^ 2) :
    -g.inner x Q (smoothSmul (I := model 3) (katoWeight g W ε hε ψ)
        (katoWeight g W ε hε ψ).contMDiff W x) ≤ B * ψ x := by
  have hpos := regNorm_pos g W ε hε x
  have hθ : 0 ≤ katoWeight g W ε hε ψ x := mul_nonneg hψ (inv_pos.mpr hpos).le
  have hs := regNorm_sq g W ε hε x
  have hmul := katoWeight_mul g W ε hε ψ x
  have hcs := DifferentialGeometry.Analysis.Laplacian.metric_inner_cauchy_schwarz_sq g x Q (W x)
  have hN0 : 0 ≤ g.inner x (W x) (W x) := metric_inner_self_nonneg g x (W x)
  have hQ0 : 0 ≤ g.inner x Q Q := metric_inner_self_nonneg g x Q
  have hle : -g.inner x Q (W x) ≤ B * regNorm g W ε hε x := by
    refine le_of_sq_le_sq ?_ (mul_nonneg hB hpos.le)
    have hs' : regNorm g W ε hε x ^ 2 = g.inner x (W x) (W x) + ε ^ 2 := hs
    nlinarith [mul_nonneg (sq_nonneg B) (sq_nonneg ε), mul_le_mul_of_nonneg_right hQ hN0]
  rw [smoothSmul_apply, map_smul, smul_eq_mul]
  nlinarith [mul_le_mul_of_nonneg_left hle hθ]

omit [T2Space M] [SigmaCompactSpace M] in
/-- **The gradient of the truncated test function** where the cutoff is one near the point. -/
theorem kato_test_gradient (g : SmoothRiemannianMetric (model 3) M) (s b ζ ψ : C^∞⟮model 3, M; ℝ⟯)
    (x : M) (hψ : ∀ y, ψ y = smoothPos (s y - b y) * ζ y) (hζ : (ζ : M → ℝ) =ᶠ[𝓝 x] fun _ => 1) :
    g.inner x (gradFun g ψ x) (gradFun g ψ x) ≤
      g.inner x (gradFun g ψ x) (gradFun g s x) - g.inner x (gradFun g ψ x) (gradFun g b x) := by
  have hgrad : gradFun g ψ x = Real.smoothTransition (s x - b x) • gradFun g s x +
      (-Real.smoothTransition (s x - b x)) • gradFun g b x := by
    apply gradFun_add_of_mvfderiv
    intro v
    have he : (ψ : M → ℝ) =ᶠ[𝓝 x] fun y => smoothPos (s y - b y) := by
      filter_upwards [hζ] with y hy
      rw [hψ y, hy, mul_one]
    have h0 : (mfderiv (model 3) 𝓘(ℝ, ℝ) (ψ : M → ℝ) x : TangentSpace (model 3) x →L[ℝ] ℝ) =
        mfderiv (model 3) 𝓘(ℝ, ℝ) (fun y => smoothPos (s y - b y)) x := he.mfderiv_eq
    have h1 : mvfderiv (I := model 3) ψ x v =
        mvfderiv (I := model 3) (fun y => smoothPos (s y - b y)) x v :=
      congrArg (fun L : TangentSpace (model 3) x →L[ℝ] ℝ => L v) h0
    have hd : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) (fun y => s y - b y) x :=
      (s.contMDiff.sub b.contMDiff).mdifferentiableAt (by simp)
    rw [h1, mvfderiv_comp_real (φ := fun y => s y - b y) (x := x)
      (smoothPos_hasDerivAt (s x - b x)) hd v, mvfderiv_sub_apply s b x v]
    ring
  have h0 := Real.smoothTransition.nonneg (s x - b x)
  have h1 := Real.smoothTransition.le_one (s x - b x)
  have hq := metric_inner_self_nonneg g x (gradFun g s x - gradFun g b x)
  simp only [map_sub, sub_apply] at hq
  rw [hgrad]
  simp only [map_add, map_smul, add_apply, smul_apply, smul_eq_mul]
  rw [g.symm x (gradFun g b x) (gradFun g s x)] at hq ⊢
  nlinarith [mul_nonneg (mul_nonneg h0 (sub_nonneg.mpr h1)) hq]

end BryantVerification.VectorTransport
