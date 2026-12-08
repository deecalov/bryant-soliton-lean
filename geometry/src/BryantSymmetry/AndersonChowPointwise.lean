import BryantSymmetry.AndersonChowAlgebra
import BryantSymmetry.RicciCoefficientGluing
import DifferentialGeometry.Geometry.Curvature.DimensionThree.Reconstruction.RicciControlsRiemann
import DifferentialGeometry.Geometry.Flow.RicciFlow.Preservation.Pinching.Evolution.Solution

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The contraction comparison in an arbitrary tensor eigenbasis, with the native
curvature sign. Off-diagonal Ricci entries are retained in its full norm. -/
theorem andersonChow_components_nonneg
    (R : Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℝ)
    (hR : AlgebraicCurvatureSymmetries3 R)
    (hsec : ∀ i j, 0 ≤ R i j j i) (v : Fin 3 → ℝ) :
    0 ≤ (∑ i : Fin 3, ∑ j : Fin 3, (standardRicci3 R i j) ^ 2) *
        (∑ i : Fin 3, (v i) ^ 2) +
      (-standardScalar3 R) * (∑ i : Fin 3, ∑ j : Fin 3, R i j i j * v i * v j) := by
  let a := -R 1 2 1 2
  let b := -R 0 2 0 2
  let c := -R 0 1 0 1
  have hii (i : Fin 3) : R i i i i = 0 := by linarith [hR.anti_first i i i i]
  have hswap (i j : Fin 3) : R j i j i = R i j i j := by
    linarith [hR.anti_first i j j i, hR.anti_last i j i j]
  have ha : 0 ≤ a := by dsimp [a]; linarith [hsec 1 2, hR.anti_last 1 2 1 2]
  have hb : 0 ≤ b := by dsimp [b]; linarith [hsec 0 2, hR.anti_last 0 2 0 2]
  have hc : 0 ≤ c := by dsimp [c]; linarith [hsec 0 1, hR.anti_last 0 1 0 1]
  have hd0 : standardRicci3 R 0 0 = -(b + c) := by
    dsimp [standardRicci3, b, c]
    rw [hii, hswap 0 1, hswap 0 2]
    ring
  have hd1 : standardRicci3 R 1 1 = -(a + c) := by
    dsimp [standardRicci3, a, c]
    rw [hii, hswap 1 2]
    ring
  have hd2 : standardRicci3 R 2 2 = -(a + b) := by
    dsimp [standardRicci3, a, b]
    rw [hii]
    ring
  have hs : -standardScalar3 R = 2 * (a + b + c) := by
    unfold standardScalar3
    rw [hd0, hd1, hd2]
    ring
  have hn : sectionalRicciSquare a b c ≤
      ∑ i : Fin 3, ∑ j : Fin 3, (standardRicci3 R i j) ^ 2 := by
    simp only [Fin.sum_univ_three]
    rw [hd0, hd1, hd2]
    unfold sectionalRicciSquare
    nlinarith [sq_nonneg (standardRicci3 R 0 1), sq_nonneg (standardRicci3 R 0 2),
      sq_nonneg (standardRicci3 R 1 0), sq_nonneg (standardRicci3 R 1 2),
      sq_nonneg (standardRicci3 R 2 0), sq_nonneg (standardRicci3 R 2 1)]
  have hq : (∑ i : Fin 3, ∑ j : Fin 3, R i j i j * v i * v j) =
      -2 * (c * v 0 * v 1 + b * v 0 * v 2 + a * v 1 * v 2) := by
    simp only [Fin.sum_univ_three]
    rw [hii, hii, hii, hswap 0 1, hswap 0 2, hswap 1 2]
    dsimp [a, b, c]
    ring
  have hn' := mul_le_mul_of_nonneg_right hn
    (show 0 ≤ ∑ i : Fin 3, (v i) ^ 2 by positivity)
  have hp := andersonChow_diagonal_defect_nonneg ha hb hc (v 0) (v 1) (v 2)
  rw [hs, hq]
  simp only [Fin.sum_univ_three] at hn' ⊢
  unfold andersonChowDiagonalDefect at hp
  nlinarith

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

omit [SigmaCompactSpace M] [T2Space M] in
private theorem tensor02_inner_orthonormal (g : SmoothRiemannianMetric (model 3) M)
    (x : M) (B : Module.Basis (Fin 3) ℝ (TangentSpace (model 3) x))
    (hB : OrthonormalBasisAt g x B) (A C : Tensor0SSpace 2 (model 3) x) :
    inner0S g x 2 A C = ∑ i : Fin 3, ∑ j : Fin 3,
      A (vec2 (B i) (B j)) * C (vec2 (B i) (B j)) := by
  rw [inner0S_two_eq_coord g x B delta3 (orthonormal_invBasis3 g B hB)]
  have hv (i j : Fin 3) : (fun a : Fin 2 => if a = 0 then B i else B j) =
      vec2 (B i) (B j) := by
    funext a
    fin_cases a <;> rfl
  simp_rw [hv]
  simp [delta3, Fin.sum_univ_three]

omit [SigmaCompactSpace M] in
/-- Actual pointwise Anderson--Chow curvature comparison for every symmetric
smooth two-tensor on a three-manifold of nonnegative sectional curvature.
The curvature action is the same intrinsic action used in `tensorDriftField`. -/
theorem andersonChow_pointwise_nonneg
    (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (hsec : ∀ v w : TangentSpace (model 3) x, 0 ≤ metricRm04StandardAt g x v w w v)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hA : ∀ v w, A x (vec2 v w) = A x (vec2 w v)) :
    0 ≤ normSq0S g x 2 (metricRicci g x) * normSq0S g x 2 (A x) +
      metricScalarAt g x * inner0S g x 2 (curvatureActionField g A x) (A x) := by
  have hdim : Module.finrank ℝ (TangentSpace (model 3) x) = 3 := by
    change Module.finrank ℝ (Model 3) = 3
    simp [Model]
  obtain ⟨B, l1, l2, l3, hB, hdiag⟩ := ricciEigen3 g (A x) hdim hA
  let v : Fin 3 → ℝ := ![l1, l2, l3]
  have hAd (i j : Fin 3) : A x (vec2 (B i) (B j)) = if i = j then v i else 0 := by
    have hh := hdiag.2 i j
    simp only [ricciCompAt_apply] at hh
    rw [hh]
    fin_cases i <;> fin_cases j <;> simp [ricciDiag3, v]
  let S : SolutionOn (I := model 3) (M := M) (RealTimeInterval.closed 0 0 le_rfl) :=
    { base := { metric := fun _ => g } }
  have ht := riemann_from_ricci_trace S (t := 0) hB
  let R := standardRmCompAt B (metricRm04 g x)
  have hR : AlgebraicCurvatureSymmetries3 R := ht.curvature_symmetries
  have hsd (i j : Fin 3) : metricRicci g x (vec2 (B i) (B j)) = -standardRicci3 R i j := by
    have hh := ht.ricci_trace i j
    change ricciCompAt B (-(metricRicci g x)) i j = standardRicci3 R i j at hh
    simp only [ricciCompAt_apply, Tensor0SSpace.neg_apply] at hh
    linarith
  have hsc : metricScalarAt g x = -standardScalar3 R := by
    have hh := ht.scalar_trace
    change -metricScalarAt g x = standardScalar3 R at hh
    linarith
  have hRn (i j : Fin 3) : 0 ≤ R i j j i := by
    exact hsec (B i) (B j)
  have hnr : normSq0S g x 2 (metricRicci g x) =
      ∑ i : Fin 3, ∑ j : Fin 3, (standardRicci3 R i j) ^ 2 := by
    rw [normSq0S_eq_inner, tensor02_inner_orthonormal g x B hB]
    simp_rw [hsd]
    simp only [neg_mul_neg, pow_two]
  have hna : normSq0S g x 2 (A x) = ∑ i : Fin 3, (v i) ^ 2 := by
    rw [normSq0S_eq_inner, tensor02_inner_orthonormal g x B hB]
    simp [hAd, Fin.sum_univ_three, pow_two]
  have hON : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 := hB
  have hv0 (a b : TangentSpace (model 3) x) : vec2 a b 0 = a := rfl
  have hv1 (a b : TangentSpace (model 3) x) : vec2 a b 1 = b := rfl
  have hac : inner0S g x 2 (curvatureActionField g A x) (A x) =
      ∑ i : Fin 3, ∑ j : Fin 3, R i j i j * v i * v j := by
    rw [tensor02_inner_orthonormal g x B hB]
    simp_rw [curvatureActionField_apply g A x B hON, hAd]
    simp [R, rm04CompAt_apply, Fin.sum_univ_three, hv0, hv1]
    ring
  rw [hnr, hna, hsc, hac]
  exact andersonChow_components_nonneg R hR hRn v

/-- The curvature hypothesis is derived from the unchanged steady soliton input. -/
theorem steady_andersonChow_pointwise_nonneg (h : SteadyNoncollapsed3 g f kappa)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hA : ∀ x v w, A x (vec2 v w) = A x (vec2 w v)) (x : M) :
    0 ≤ normSq0S g x 2 (metricRicci g x) * normSq0S g x 2 (A x) +
      metricScalarAt g x * inner0S g x 2 (curvatureActionField g A x) (A x) := by
  apply andersonChow_pointwise_nonneg g x ?_ A (hA x)
  obtain ⟨F, _⟩ := nonsymmetric_steady_kappa_model h
  exact (metricAlgebraicCurvatureTensorAt_mem_curvatureOperatorNonnegativeCone_iff_sectional
    g x (by simp [Model])).mp (initial_operator_nonnegative F x)

end BryantVerification.Killing
