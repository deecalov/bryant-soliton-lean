import BryantSymmetry.LevelGauss

/-!
The gradient and the Hessian of the restriction of a function to an isometrically immersed
submanifold, and to a regular level of another function.
-/

noncomputable section
open Bundle Filter Manifold Set
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
namespace BryantVerification.LevelGeometry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.Geometry.Riemannian.CovariantDerivativeAlong
open DifferentialGeometry.Geometry.Riemannian.AlongCurve
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  {EN : Type*} [NormedAddCommGroup EN] [NormedSpace ℝ EN] [FiniteDimensional ℝ EN]
  {HN : Type*} [TopologicalSpace HN] {IN : ModelWithCorners ℝ EN HN} [IN.Boundaryless]
  {N : Type*} [TopologicalSpace N] [ChartedSpace HN N] [IsManifold IN ∞ N] [T2Space N]

omit [I.Boundaryless] [T2Space M] [IN.Boundaryless] [T2Space N] in
/-- The gradient of the restriction is the tangential part of the ambient gradient. -/
theorem restriction_gradient_inner
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    {ψ : M → ℝ} (hψ : ContMDiff I 𝓘(ℝ, ℝ) ∞ ψ) (y : N) (w : TangentSpace IN y) :
    gN.inner y (gradFun gN (ψ ∘ ι) y) w =
      gM.inner (ι y) (gradFun gM ψ (ι y)) (mfderiv IN I ι y w) := by
  rw [inner_gradFun, inner_gradFun, ← ContinuousLinearMap.comp_apply,
    ← mfderiv_comp y (hψ.mdifferentiable (by simp) _) (hι.mdifferentiable (by simp) _)]
  rfl

/-- The Hessian of the restriction on the diagonal: the ambient Hessian and the ambient
gradient on the second fundamental form. -/
theorem restriction_hessian_diagonal
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    {ψ : M → ℝ} (hψ : ContMDiff I 𝓘(ℝ, ℝ) ∞ ψ) (y : N) (v : TangentSpace IN y) :
    hessFun gN (ψ ∘ ι) y v v =
      hessFun gM ψ (ι y) (mfderiv IN I ι y v) (mfderiv IN I ι y v) +
        gM.inner (ι y) (gradFun gM ψ (ι y))
          (secondFundamentalFormAmbientAt gN gM ι y v v) := by
  obtain ⟨γ, hγ, _hγuniv, hγ0, hγv⟩ :=
    Variation.exists_smooth_curve (I := IN) y v univ isOpen_univ (mem_univ y)
  subst y
  have hM := deriv2_comp_hess_acceleration gM hψ (hι.comp hγ) 0
  have hN := deriv2_comp_hess_acceleration gN (hψ.comp hι) hγ 0
  have hvel := mfderiv_comp (I := 𝓘(ℝ, ℝ)) (I' := IN) (I'' := I) 0
    (hι.mdifferentiable (by simp) (γ 0)) (hγ.mdifferentiable (by simp) 0)
  rw [hvel] at hM
  change (deriv^[2] ((ψ ∘ ι) ∘ γ)) 0 = hessFun gM ψ (ι (γ 0))
    (mfderiv IN I ι (γ 0) (mfderiv 𝓘(ℝ, ℝ) IN γ 0 1))
    (mfderiv IN I ι (γ 0) (mfderiv 𝓘(ℝ, ℝ) IN γ 0 1)) +
    gM.inner (ι (γ 0)) (gradFun gM ψ (ι (γ 0)))
      (covariantAcceleration gM (fun s => ι (γ s)) 0) at hM
  rw [hγv] at hM hN
  have hB := secondFundamentalFormAmbientAt_diagonal_along_curve gN gM hι γ hγ 0
  rw [hγv] at hB
  have hinner := congrArg (fun w => gM.inner (ι (γ 0)) (gradFun gM ψ (ι (γ 0))) w) hB
  rw [secondFundamentalFormDiagonalAlongCurve_def, map_sub] at hinner
  have hgrad := restriction_gradient_inner gN gM hι hψ (γ 0) (covariantAcceleration gN γ 0)
  change gM.inner (ι (γ 0)) (gradFun gM ψ (ι (γ 0)))
      (secondFundamentalFormAmbientAt gN gM ι (γ 0) v v) =
    gM.inner (ι (γ 0)) (gradFun gM ψ (ι (γ 0)))
      (covariantAcceleration gM (fun s => ι (γ s)) 0) -
    gM.inner (ι (γ 0)) (gradFun gM ψ (ι (γ 0)))
      (mfderiv IN I ι (γ 0) (covariantAcceleration gN γ 0)) at hinner
  linarith

/-- The Hessian of the restriction of a function to an immersed submanifold. -/
theorem restriction_hessian
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    {ψ : M → ℝ} (hψ : ContMDiff I 𝓘(ℝ, ℝ) ∞ ψ) (y : N) (v w : TangentSpace IN y) :
    hessFun gN (ψ ∘ ι) y v w =
      hessFun gM ψ (ι y) (mfderiv IN I ι y v) (mfderiv IN I ι y w) +
        gM.inner (ι y) (gradFun gM ψ (ι y))
          (secondFundamentalFormAmbientAt gN gM ι y v w) := by
  have hv := restriction_hessian_diagonal gN gM hι hψ y v
  have hw := restriction_hessian_diagonal gN gM hι hψ y w
  have hvw := restriction_hessian_diagonal gN gM hι hψ y (v + w)
  have hB := secondFundamentalFormAmbientAt_symmetric gN gM
    (hι.contMDiffAt.of_le (ENat.natCast_le_of_coe_top_le_withTop le_rfl 2)) v w
  have hH := hessFun_symm_of_boundaryless gM hψ (ι y) (mfderiv IN I ι y v) (mfderiv IN I ι y w)
  have hHN := hessFun_symm_of_boundaryless gN (hψ.comp hι) y v w
  simp only [map_add, add_apply, LinearMap.add_apply] at hvw
  rw [hB, hH, hHN] at hvw
  rw [hB, hH, hHN]
  linarith

section Level
variable [NeZero (Module.finrank ℝ E)] [NeZero (Module.finrank ℝ EN)]

/-- The Hessian of the restriction of a function to a regular level of `F`. -/
theorem level_restriction_hessian
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    (hmetric : ∀ y : N, ∀ u v : TangentSpace IN y,
      gM.inner (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y v) = gN.inner y u v)
    {F : M → ℝ} (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    {c : ℝ} (hlevel : ∀ z : N, F (ι z) = c) (y : N)
    (hgrad : gradFun gM F (ι y) ≠ 0)
    (hker : ∀ z : TangentSpace I (ι y), mfderiv I 𝓘(ℝ, ℝ) F (ι y) z = 0 →
      ∃ w : TangentSpace IN y, mfderiv IN I ι y w = z)
    {ψ : M → ℝ} (hψ : ContMDiff I 𝓘(ℝ, ℝ) ∞ ψ) (u v : TangentSpace IN y) :
    hessFun gN (ψ ∘ ι) y u v =
      hessFun gM ψ (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y v) -
        hessFun gM F (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y v) *
          gM.inner (ι y) (gradFun gM ψ (ι y)) (gradFun gM F (ι y)) /
          gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)) := by
  rw [restriction_hessian gN gM hι hψ y u v,
    level_secondFundamentalForm_formula gN gM hι hmetric hF hlevel y hgrad hker, map_smul,
    smul_eq_mul]
  ring

end Level
end BryantVerification.LevelGeometry
