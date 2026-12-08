import BryantSymmetry.GradientNormalization
import DifferentialGeometry.Geometry.Submanifold.Gauss
import DifferentialGeometry.Geometry.Comparison.Variation.Curve.PrescribedTangentInOpenSet

noncomputable section
open Bundle Filter Manifold Set
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0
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

theorem deriv2_comp_hess_acceleration (g : SmoothRiemannianMetric I M)
    {F : M → ℝ} (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    {γ : ℝ → M} (hγ : ContMDiff 𝓘(ℝ, ℝ) I ∞ γ) (t : ℝ) :
    (deriv^[2] (F ∘ γ)) t =
      hessFun g F (γ t) (mfderiv 𝓘(ℝ, ℝ) I γ t 1) (mfderiv 𝓘(ℝ, ℝ) I γ t 1) +
      g.inner (γ t) (gradFun g F (γ t)) (covariantAcceleration g γ t) := by
  have hF2 : ContMDiffAt I 𝓘(ℝ, ℝ) 2 F (γ t) :=
    hF.contMDiffAt.of_le (ENat.natCast_le_of_coe_top_le_withTop le_rfl 2)
  have hγ2 : ContMDiffAt 𝓘(ℝ, ℝ) I 2 γ t :=
    hγ.contMDiffAt.of_le (ENat.natCast_le_of_coe_top_le_withTop le_rfl 2)
  have hσ : ContMDiffAt I (I.prod 𝓘(ℝ, ℝ)) 2 (T% F) (γ t) :=
    (contMDiffAt_section (F := ℝ) (E := Bundle.Trivial M ℝ) (γ t)).mpr hF2
  have hcov : CovariantDerivative.ContMDiffCovariantDerivative (CovariantDerivative.trivial I M ℝ) ∞ :=
    inferInstance
  have h := (CovariantDerivative.trivial I M ℝ).derivAlongWithin_derivAlongWithin_section
    hcov (LeviCivita g) (J := univ) univ_mem hγ2 hσ
  have h1 (r : ℝ) : (NormedSpace.fromTangentSpace (𝕜 := ℝ) r).symm 1 =
      (1 : TangentSpace 𝓘(ℝ, ℝ) r) := by
    apply (NormedSpace.fromTangentSpace (𝕜 := ℝ) r).injective
    simp only [ContinuousLinearEquiv.apply_symm_apply]
    rfl
  dsimp only at h
  rw [CovariantDerivative.hessian_trivial_eq_cotangentCov _ hF2] at h
  simp only [CovariantDerivative.derivAlongWithin_trivial, derivWithin_univ,
    mfderivWithin_univ, h1] at h
  have heq := derivAlongWithin_leviCivita_eq_covDerivAlong g γ
    (fun r => mfderiv 𝓘(ℝ, ℝ) I γ r 1) univ_mem
    (hγ.mdifferentiable (by simp) t) (BoundarylessManifold.isInteriorPoint (I := I))
  rw [heq] at h
  rw [hessFun_eq_abstract g hF, inner_gradFun]
  exact h

section Immersion
variable [NeZero (Module.finrank ℝ E)]
  {EN : Type*} [NormedAddCommGroup EN] [NormedSpace ℝ EN] [FiniteDimensional ℝ EN]
  [NeZero (Module.finrank ℝ EN)]
  {HN : Type*} [TopologicalSpace HN] {IN : ModelWithCorners ℝ EN HN} [IN.Boundaryless]
  {N : Type*} [TopologicalSpace N] [ChartedSpace HN N] [IsManifold IN ∞ N] [T2Space N]

omit [NeZero (Module.finrank ℝ E)] [NeZero (Module.finrank ℝ EN)] [T2Space N] in
theorem level_secondFundamentalForm_gradient_diagonal
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    {F : M → ℝ} (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    {c : ℝ} (hlevel : ∀ z : N, F (ι z) = c) (y : N) (v : TangentSpace IN y) :
    gM.inner (ι y) (gradFun gM F (ι y)) (secondFundamentalFormAmbientAt gN gM ι y v v) =
      -hessFun gM F (ι y) (mfderiv IN I ι y v) (mfderiv IN I ι y v) := by
  obtain ⟨γ, hγ, _hγuniv, hγ0, hγv⟩ :=
    Variation.exists_smooth_curve (I := IN) y v univ isOpen_univ (mem_univ y)
  subst y
  have hc : F ∘ (ι ∘ γ) = fun _ : ℝ => c := funext (fun t => hlevel (γ t))
  have hd0 : (deriv^[2] (F ∘ (ι ∘ γ))) 0 = 0 := by
    simp [hc, Function.iterate_succ_apply']
  have hh := deriv2_comp_hess_acceleration gM hF (hι.comp hγ) 0
  rw [hd0] at hh
  have hvel := mfderiv_comp (I := 𝓘(ℝ, ℝ)) (I' := IN) (I'' := I) 0
    (hι.mdifferentiable (by simp) (γ 0)) (hγ.mdifferentiable (by simp) 0)
  rw [hvel] at hh
  change 0 = hessFun gM F (ι (γ 0))
    (mfderiv IN I ι (γ 0) (mfderiv 𝓘(ℝ, ℝ) IN γ 0 1))
    (mfderiv IN I ι (γ 0) (mfderiv 𝓘(ℝ, ℝ) IN γ 0 1)) + _ at hh
  rw [hγv] at hh
  have hB := secondFundamentalFormAmbientAt_diagonal_along_curve gN gM hι γ hγ 0
  rw [hγv] at hB
  have hinner := congrArg (fun w => gM.inner (ι (γ 0)) (gradFun gM F (ι (γ 0))) w) hB
  rw [secondFundamentalFormDiagonalAlongCurve_def, map_sub] at hinner
  have hcompose : F ∘ ι = fun _ : N => c := funext hlevel
  have hzero : mfderiv I 𝓘(ℝ, ℝ) F (ι (γ 0))
      (mfderiv IN I ι (γ 0) (covariantAcceleration gN γ 0)) = 0 := by
    rw [← ContinuousLinearMap.comp_apply,
      ← mfderiv_comp (γ 0) (hF.mdifferentiable (by simp) _) (hι.mdifferentiable (by simp) _),
      hcompose]
    simp
  rw [← inner_gradFun gM F] at hzero
  change gM.inner (ι (γ 0)) (gradFun gM F (ι (γ 0)))
    (mfderiv IN I ι (γ 0) (covariantAcceleration gN γ 0)) = 0 at hzero
  rw [hzero, sub_zero] at hinner
  change 0 = hessFun gM F (ι (γ 0))
    (mfderiv IN I ι (γ 0) v) (mfderiv IN I ι (γ 0) v) +
    gM.inner (ι (γ 0)) (gradFun gM F (ι (γ 0)))
      (covariantAcceleration gM (fun s => ι (γ s)) 0) at hh
  linarith

omit [NeZero (Module.finrank ℝ E)] [NeZero (Module.finrank ℝ EN)] [T2Space N] in
theorem level_secondFundamentalForm_gradient
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    {F : M → ℝ} (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    {c : ℝ} (hlevel : ∀ z : N, F (ι z) = c) (y : N) (v w : TangentSpace IN y) :
    gM.inner (ι y) (gradFun gM F (ι y)) (secondFundamentalFormAmbientAt gN gM ι y v w) =
      -hessFun gM F (ι y) (mfderiv IN I ι y v) (mfderiv IN I ι y w) := by
  have hv := level_secondFundamentalForm_gradient_diagonal gN gM hι hF hlevel y v
  have hw := level_secondFundamentalForm_gradient_diagonal gN gM hι hF hlevel y w
  have hvw := level_secondFundamentalForm_gradient_diagonal gN gM hι hF hlevel y (v + w)
  have hB := secondFundamentalFormAmbientAt_symmetric gN gM
    (hι.contMDiffAt.of_le (ENat.natCast_le_of_coe_top_le_withTop le_rfl 2)) v w
  have hH := hessFun_symm_of_boundaryless gM hF (ι y) (mfderiv IN I ι y v) (mfderiv IN I ι y w)
  simp only [map_add, add_apply, LinearMap.add_apply] at hvw
  rw [hB, hH] at hvw
  rw [hB, hH]
  linarith

end Immersion
end BryantVerification.LevelGeometry

