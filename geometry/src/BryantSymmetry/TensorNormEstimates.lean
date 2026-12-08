import BryantSymmetry.DriftLieIntertwining
import BryantSymmetry.AndersonChowPointwise
import BryantSymmetry.VectorBochner
import DifferentialGeometry.Geometry.Curvature.Naturality.Pullback.LocalCross
import DifferentialGeometry.Geometry.Operator.WeightedLaplacianTensorNorm

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

omit [T2Space M] in
/-- The squared norm of a covariant two-tensor in an orthonormal basis. -/
theorem normSq_two_orthonormal (g : SmoothRiemannianMetric (model 3) M) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (basis : Module.Basis Idx ℝ (TangentSpace (model 3) x))
    (horth : ∀ i j, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0)
    (T : Tensor0SSpace 2 (model 3) x) :
    normSq0S g x 2 T = ∑ i, ∑ j, (T (vec2 (basis i) (basis j))) ^ 2 := by
  have hinv := metricInverseInBasis_identity_of_orthonormal g basis horth
  rw [normSq0S_identity_eq_sum_sq g x 2 basis hinv, sum_fin_cons]
  apply Finset.sum_congr rfl
  intro i _
  rw [sum_fin_one_fun]
  apply Finset.sum_congr rfl
  intro j _
  rw [component0S_apply]
  congr 2
  funext a
  fin_cases a <;> rfl

/-- The squared norm of a smooth covariant two-tensor field, as a smooth function. -/
def tensorNormSquared (g : SmoothRiemannianMetric (model 3) M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) : C^∞⟮model 3, M; ℝ⟯ :=
  ⟨fun y => normSq0S g y 2 (A y), normSq0S_smooth g A⟩

/-- The squared norm of the Lie derivative tensor is at most four times the squared norm of
the covariant derivative of the field. -/
theorem lie_tensor_normSq_le_frobenius (g : SmoothRiemannianMetric (model 3) M)
    (V : SmoothVectorField M) (x : M) :
    normSq0S g x 2 (metricLieTensor g V x) ≤ 4 * frobeniusSqGradVector g V x := by
  classical
  let B := smoothOrthoFrameBasis g x
  let E : Fin (Module.finrank ℝ (Model 3)) → TangentSpace (model 3) x :=
    fun i => smoothOrthoFrame g x i x
  have hE (i j : Fin (Module.finrank ℝ (Model 3))) :
      g.inner x (E i) (E j) = if i = j then (1 : ℝ) else 0 :=
    smoothOrthoFrame_orthonormal_at_center g x i j
  have hBE (i : Fin (Module.finrank ℝ (Model 3))) : B i = E i :=
    smoothOrthoFrameBasis_apply g x i
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then (1 : ℝ) else 0 := by
    intro i j
    rw [hBE, hBE]
    exact hE i j
  let a : Fin (Module.finrank ℝ (Model 3)) → Fin (Module.finrank ℝ (Model 3)) → ℝ :=
    fun i j => g.inner x (LeviCivita g V x (E i)) (E j)
  have hL (i j : Fin (Module.finrank ℝ (Model 3))) :
      metricLieTensor g V x (vec2 (B i) (B j)) = a i j + a j i := by
    rw [metricLieTensor_apply, cartan_formula_for_lie_deriv_metric, hBE, hBE,
      g.symm x (E i)]
  have hpars (i : Fin (Module.finrank ℝ (Model 3))) :
      ∑ j, (a i j) ^ 2 =
        g.inner x (LeviCivita g V x (E i)) (LeviCivita g V x (E i)) := by
    rw [g_inner_eq_orthonormal_parseval_sum g x _ _ E hE]
    apply Finset.sum_congr rfl
    intro j _
    rw [g.symm x (E j)]
    ring
  have hfrob : frobeniusSqGradVector g V x = ∑ i, ∑ j, (a i j) ^ 2 := by
    unfold frobeniusSqGradVector
    apply Finset.sum_congr rfl
    intro i _
    exact (hpars i).symm
  have hsw : ∑ i, ∑ j, (a j i) ^ 2 = ∑ i, ∑ j, (a i j) ^ 2 := Finset.sum_comm
  rw [normSq_two_orthonormal g x B hB, hfrob]
  calc ∑ i, ∑ j, (metricLieTensor g V x (vec2 (B i) (B j))) ^ 2
      = ∑ i, ∑ j, (a i j + a j i) ^ 2 := by simp_rw [hL]
    _ ≤ ∑ i, ∑ j, (2 * (a i j) ^ 2 + 2 * (a j i) ^ 2) := by
        apply Finset.sum_le_sum
        intro i _
        apply Finset.sum_le_sum
        intro j _
        nlinarith [sq_nonneg (a i j - a j i)]
    _ = 4 * ∑ i, ∑ j, (a i j) ^ 2 := by
        simp only [Finset.sum_add_distrib, ← Finset.mul_sum]
        rw [hsw]
        ring

/-- Kato's inequality for the squared norm of a two-tensor: the gradient of the squared norm
is controlled by the norm and by the covariant derivative. -/
theorem tensor_normSq_gradient_bound (g : SmoothRiemannianMetric (model 3) M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (x : M) :
    g.inner x (gradFun g (tensorNormSquared g A) x) (gradFun g (tensorNormSquared g A) x) ≤
      4 * tensorNormSquared g A x * normSq0S g x 3 (metricNabla0S g A x) := by
  classical
  let N := tensorNormSquared g A
  let du := duSec (N : M → ℝ) N.contMDiff
  have hmc : IsMetricCompatible (metricCov g) g :=
    leviCivitaConnectionOfMetric_isMetricCompatible g
  have hA : TotalNabla0SRealizes 2 (metricCov g) A (metricNabla0S g A) :=
    totalNabla0S_realizes _ _ _ _
  have hle := normSq0S_du_le (metricCov g) g hmc A (metricNabla0S g A) hA du
    (duSec_realizes (N : M → ℝ) N.contMDiff) x
  let B := smoothOrthoFrameBasis g x
  let E : Fin (Module.finrank ℝ (Model 3)) → TangentSpace (model 3) x :=
    fun i => smoothOrthoFrame g x i x
  have hE (i j : Fin (Module.finrank ℝ (Model 3))) :
      g.inner x (E i) (E j) = if i = j then (1 : ℝ) else 0 :=
    smoothOrthoFrame_orthonormal_at_center g x i j
  have hBE (i : Fin (Module.finrank ℝ (Model 3))) : B i = E i :=
    smoothOrthoFrameBasis_apply g x i
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then (1 : ℝ) else 0 := by
    intro i j
    rw [hBE, hBE]
    exact hE i j
  have hinv := metricInverseInBasis_identity_of_orthonormal g B hB
  have hnorm : normSq0S g x 1 (du x) = g.inner x (gradFun g N x) (gradFun g N x) := by
    rw [normSq0S_identity_eq_sum_sq g x 1 B hinv, sum_fin_one_fun,
      g_inner_eq_orthonormal_parseval_sum g x _ _ E hE]
    apply Finset.sum_congr rfl
    intro i _
    have hd : component0S B (du x) (fun _ : Fin 1 => i) =
        g.inner x (gradFun g N x) (E i) := by
      rw [component0S_apply]
      change differential1FormFun (N : M → ℝ) x (fun _ : Fin 1 => B i) = _
      rw [differential1FormFun_apply_eq_inner_gradientFun g (N : M → ℝ) x (B i), hBE]
      rfl
    rw [hd, g.symm x (E i)]
    ring
  rw [← hnorm]
  exact hle

variable [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- On a steady noncollapsed soliton the Ricci tensor is nonnegative, hence its norm is at
most the scalar curvature. -/
theorem steady_ricci_normSq_le_scalar_sq (h : SteadyNoncollapsed3 g f kappa) (x : M) :
    normSq0S g x 2 (metricRicci g x) ≤ metricScalarAt g x ^ 2 := by
  have hdim : Module.finrank ℝ (TangentSpace (model 3) x) = 3 := by
    change Module.finrank ℝ (Model 3) = 3
    simp [Model]
  have hsym : RicciSymAt (metricRicci g x) := by
    intro X Y
    rw [metricRicci_apply]
    exact metricRicciAt_symm g x X Y
  obtain ⟨B, l1, l2, l3, hB, hdiag⟩ := ricciEigen3 g (metricRicci g x) hdim hsym
  have hON : ∀ i j, g.inner x (B i) (B j) = if i = j then (1 : ℝ) else 0 := hB
  let v : Fin 3 → ℝ := ![l1, l2, l3]
  have hd (i j : Fin 3) :
      metricRicci g x (vec2 (B i) (B j)) = if i = j then v i else 0 := by
    have hh := hdiag.2 i j
    simp only [ricciCompAt_apply] at hh
    rw [hh]
    fin_cases i <;> fin_cases j <;> simp [ricciDiag3, v]
  have hval (i : Fin 3) : ricciTensor g x (B i) (B i) = v i := by
    rw [← metricRicciAt_apply_eq_ricciTensor, ← metricRicci_apply, hd i i, if_pos rfl]
  have hpos (i : Fin 3) : 0 ≤ v i := by
    rw [← hval i]
    exact (steady_ricciTensor_positive h x (B i) (B.ne_zero i)).le
  have hn : normSq0S g x 2 (metricRicci g x) = ∑ i : Fin 3, (v i) ^ 2 := by
    rw [normSq_two_orthonormal g x B hON]
    simp_rw [hd]
    simp [Fin.sum_univ_three, v]
  have hR : metricScalarAt g x = ∑ i : Fin 3, v i := by
    rw [metricScalarAt_eq_orthonormal_trace g x B hON]
    exact Finset.sum_congr rfl (fun i _ => hval i)
  rw [hn, hR, Fin.sum_univ_three, Fin.sum_univ_three]
  have h0 := hpos 0
  have h1 := hpos 1
  have h2 := hpos 2
  nlinarith [mul_nonneg h0 h1, mul_nonneg h0 h2, mul_nonneg h1 h2]

/-- For a symmetric tensor in the kernel of `T` on a steady noncollapsed soliton the pairing
of the weighted rough Laplacian with the tensor is bounded below by the scalar curvature
(Anderson--Chow). -/
theorem steady_kernel_inner_lower (h : SteadyNoncollapsed3 g f kappa)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hT : tensorDriftField g f A = 0)
    (hsym : ∀ x v w, A x (vec2 v w) = A x (vec2 w v)) (x : M) :
    -(2 * (metricScalarAt g x * normSq0S g x 2 (A x))) ≤
      inner0S g x 2 (weightedRoughLaplacian0S g f A x) (A x) := by
  have hx : tensorDriftAt g f A x = 0 := DFunLike.congr_fun hT x
  have heq : weightedRoughLaplacian0S g f A x = (2 : ℝ) • curvatureActionField g A x :=
    sub_eq_zero.mp hx
  rw [heq, _root_.Tensor0SBundle.inner0S_smul_left]
  have hac := steady_andersonChow_pointwise_nonneg h A hsym x
  have hric := steady_ricci_normSq_le_scalar_sq h x
  have hR := steady_scalar_positive h x
  have hN := normSq0S_nonneg g x 2 (A x)
  have hI : -(metricScalarAt g x * normSq0S g x 2 (A x)) ≤
      inner0S g x 2 (curvatureActionField g A x) (A x) := by
    by_contra hcon
    rw [not_le] at hcon
    have h1 : metricScalarAt g x *
        (metricScalarAt g x * normSq0S g x 2 (A x) +
          inner0S g x 2 (curvatureActionField g A x) (A x)) < 0 :=
      mul_neg_of_pos_of_neg hR (by linarith)
    have h2 := mul_le_mul_of_nonneg_right hric hN
    nlinarith
  linarith

end BryantVerification.Killing
