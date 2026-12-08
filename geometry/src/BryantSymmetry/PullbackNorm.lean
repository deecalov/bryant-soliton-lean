import BryantSymmetry.TensorAlongMap
import BryantSymmetry.TensorDecay
import DifferentialGeometry.Geometry.Metric.TensorInner.Tensor0S.Coordinates.MetricComparison
import DifferentialGeometry.Geometry.Metric.Convergence.CovariantDerivative.Norm.CovariantTwoTensor

/-!
# The norm of the pullback of a tensor field by an isometric immersion

For a smooth map `φ : N → M` with `φ^* g_M = g_N` and a `(0, k)` tensor field `S` on `M`,

  `|φ^* S|_{g_N}(y) ≤ (dim N)^(k/2) |S|_{g_M}(φ(y))`

(`sqrt_normSq0S_pullback_le`): the images of an orthonormal basis of `T_y N` are unit vectors of
`T_{φ(y)} M`, on which `S` is bounded by its norm.  If the covariant derivative of order `a` of
`φ^* T` is the pullback of an ambient tensor `Q`, its norm is bounded by that of `Q`
(`tensor02CovDerivNormWith_pullback_le`).

The module also records the scaling of the norms of the covariant derivatives of a `(0, 2)`
tensor field under a constant rescaling of the metric and of the field:

  `|∇^a (λ A)|_{λ G} = λ^(-a/2) |∇^a A|_G`

(`tensor02CovDerivNormWith_scale`; the connection does not change, a `(0, a + 2)` tensor scales
by `λ^(-(a+2)/2)`).
-/

set_option autoImplicit false
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators

namespace BryantVerification.TensorPullback
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Geometry.Tensor

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F]
  {G : Type*} [TopologicalSpace G] {J : ModelWithCorners ℝ F G}
  {N : Type*} [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N] [T2Space N]

/-- **The norm of the pullback by an isometric immersion**:
`|φ^* S|_{g_N} ≤ (dim N)^(k/2) |S|_{g_M}`. -/
theorem sqrt_normSq0S_pullback_le (gN : SmoothRiemannianMetric J N)
    (gM : SmoothRiemannianMetric I M) {φ : N → M} (hφ : ContMDiff J I ∞ φ)
    (hmetric : ∀ (y : N) (u v : TangentSpace J y),
      gM.inner (φ y) (mfderiv J I φ y u) (mfderiv J I φ y v) = gN.inner y u v)
    {k : ℕ} (S : Tensor0SField (I := I) (M := M) (n := ∞) k) (y : N) :
    Real.sqrt (normSq0S (I := J) gN y k (pullbackTensorField φ hφ S y)) ≤
      Real.sqrt ((Module.finrank ℝ F : ℝ) ^ k) *
        Real.sqrt (normSq0S (I := I) gM (φ y) k (S (φ y))) := by
  classical
  obtain ⟨bN, hONN⟩ := exists_orthonormal_basis (I := J) gN y
  have hinvN := metricInverseInBasis_identity_of_orthonormal (I := J) gN bN hONN
  obtain ⟨bM, hONM⟩ := exists_orthonormal_basis (I := I) gM (φ y)
  rw [normSq0S_identity_eq_sum_sq (I := J) gN y k bN hinvN]
  have hterm : ∀ slots : Fin k → Fin (Module.finrank ℝ (TangentSpace J y)),
      component0S (I := J) bN (pullbackTensorField φ hφ S y) slots ^ 2 ≤
        normSq0S (I := I) gM (φ y) k (S (φ y)) := by
    intro slots
    rw [component0S_apply, pullbackTensorField_apply]
    have habs := abs_apply_le_sqrt_normSq0S (I := I) gM (φ y) k bM hONM (S (φ y))
      (fun j => mfderiv J I φ y (bN (slots j)))
    have hprod : ∏ a : Fin k, Real.sqrt (gM.inner (φ y) (mfderiv J I φ y (bN (slots a)))
        (mfderiv J I φ y (bN (slots a)))) = 1 := by
      refine Finset.prod_eq_one fun a _ => ?_
      rw [hmetric, hONN, if_pos rfl, Real.sqrt_one]
    rw [hprod, mul_one] at habs
    calc S (φ y) (fun j => mfderiv J I φ y (bN (slots j))) ^ 2
        = |S (φ y) (fun j => mfderiv J I φ y (bN (slots j)))| ^ 2 := (sq_abs _).symm
      _ ≤ Real.sqrt (normSq0S (I := I) gM (φ y) k (S (φ y))) ^ 2 :=
          pow_le_pow_left₀ (abs_nonneg _) habs 2
      _ = normSq0S (I := I) gM (φ y) k (S (φ y)) := Real.sq_sqrt (normSq0S_nonneg gM _ _ _)
  have hcard : (∑ _slots : Fin k → Fin (Module.finrank ℝ (TangentSpace J y)),
      normSq0S (I := I) gM (φ y) k (S (φ y))) =
      (Module.finrank ℝ F : ℝ) ^ k * normSq0S (I := I) gM (φ y) k (S (φ y)) := by
    rw [Finset.sum_const, Finset.card_univ, Fintype.card_fun, Fintype.card_fin, Fintype.card_fin,
      nsmul_eq_mul]
    push_cast
    rfl
  calc Real.sqrt (∑ slots : Fin k → Fin (Module.finrank ℝ (TangentSpace J y)),
        component0S (I := J) bN (pullbackTensorField φ hφ S y) slots ^ 2)
      ≤ Real.sqrt ((Module.finrank ℝ F : ℝ) ^ k * normSq0S (I := I) gM (φ y) k (S (φ y))) :=
        Real.sqrt_le_sqrt ((Finset.sum_le_sum fun slots _ => hterm slots).trans_eq hcard)
    _ = Real.sqrt ((Module.finrank ℝ F : ℝ) ^ k) *
        Real.sqrt (normSq0S (I := I) gM (φ y) k (S (φ y))) :=
        Real.sqrt_mul (by positivity) _

variable [CompleteSpace E] [CompleteSpace F]

omit [CompleteSpace E] in
/-- **The norms of the covariant derivatives of a pullback**: if `∇^a (φ^* T) = φ^* Q` for an
isometric immersion `φ`, then `|∇^a (φ^* T)|_{g_N} ≤ (dim N)^((a+2)/2) |Q|_{g_M}`. -/
theorem tensor02CovDerivNormWith_pullback_le (gN : SmoothRiemannianMetric J N)
    (gM : SmoothRiemannianMetric I M) {φ : N → M} (hφ : ContMDiff J I ∞ φ)
    (hmetric : ∀ (y : N) (u v : TangentSpace J y),
      gM.inner (φ y) (mfderiv J I φ y u) (mfderiv J I φ y v) = gN.inner y u v)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) (a : ℕ)
    (Q : Tensor0SField (I := I) (M := M) (n := ∞) (a + 2))
    (hQ : covDerivOfField (I := J) gN (pullbackTensorField φ hφ T) a = pullbackTensorField φ hφ Q)
    (y : N) :
    tensor02CovDerivNormWith (I := J) a (pullbackTensorField φ hφ T) gN gN y ≤
      Real.sqrt ((Module.finrank ℝ F : ℝ) ^ (a + 2)) *
        Real.sqrt (normSq0S (I := I) gM (φ y) (a + 2) (Q (φ y))) := by
  unfold tensor02CovDerivNormWith
  rw [tensor02_cov_deriv_eq_cov_deriv_of_field, hQ]
  exact sqrt_normSq0S_pullback_le gN gM hφ hmetric Q y

omit [FiniteDimensional ℝ E] [T2Space M] [CompleteSpace E] in
/-- The scaled metric depends only on the value of the factor. -/
theorem scaleMetric_congr {c c' : ℝ} (hc : 0 < c) (hc' : 0 < c') (h : c = c')
    (G : SmoothRiemannianMetric I M) : scaleMetric c hc G = scaleMetric c' hc' G := by
  subst h
  rfl

/-- **Scaling of the norms of the covariant derivatives**:
`|∇^a (λ A)|_{λ G} = λ^(-a/2) |∇^a A|_G`. -/
theorem tensor02CovDerivNormWith_scale (G : SmoothRiemannianMetric I M)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) {lam : ℝ} (hlam : 0 < lam) (a : ℕ) (x : M) :
    tensor02CovDerivNormWith (I := I) a (lam • A) (scaleMetric lam hlam G)
        (scaleMetric lam hlam G) x =
      Real.sqrt ((lam⁻¹) ^ a) * tensor02CovDerivNormWith (I := I) a A G G x := by
  classical
  obtain ⟨b1, h1⟩ := exists_identity_basis (scaleMetric lam hlam G) x
  obtain ⟨b2, h2⟩ := exists_identity_basis G x
  rw [tensor02CovDerivNormWith_eq_iterCov (lam • A) (scaleMetric lam hlam G) a b1 h1,
    tensor02CovDerivNormWith_eq_iterCov A G a b2 h2, iterCov_scaleMetric, iterCov_smul]
  change Real.sqrt (normSq0S (I := I) (scaleMetric lam hlam G) x (2 + a)
    (lam • iterCov (I := I) G 2 A a x)) = _
  rw [normSq0S_scale, Real.sqrt_mul (by positivity), sqrt_normSq0S_smul, abs_of_pos hlam]
  have hfac : Real.sqrt ((lam⁻¹) ^ (2 + a)) * lam = Real.sqrt ((lam⁻¹) ^ a) := by
    rw [pow_add, Real.sqrt_mul (by positivity), Real.sqrt_sq (inv_nonneg.mpr hlam.le),
      mul_right_comm, inv_mul_cancel₀ hlam.ne', one_mul]
  rw [← mul_assoc, hfac]

end BryantVerification.TensorPullback
