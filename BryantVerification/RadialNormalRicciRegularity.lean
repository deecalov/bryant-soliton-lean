import BryantVerification.RadialNormalChartCurvature
import BryantVerification.RadialTensorPullbackEvaluation
import BryantVerification.CoordinateSmooth

/-! # The actual normal Ricci tensor is smooth and is the ambient Ricci pullback -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold CartesianChart Matrix
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

omit [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem normalPullbackMetric_posDef (Φ : (Fin N → ℝ) → M) (x : Fin N → ℝ)
    (hd : Function.Injective (normalDifferential Φ x)) : Matrix.PosDef (normalPullbackMetric Φ x) := by
  let L : (Fin N → ℝ) →ₗ[ℝ] TangentSpace 𝓘(ℝ, Fin N → ℝ) (Φ x) :=
    (normalDifferential (E := Fin N → ℝ) Φ x).toLinearMap
  have hli := (Pi.basisFun ℝ (Fin N)).linearIndependent.map' L (LinearMap.ker_eq_bot.mpr hd)
  convert! Matrix.posDef_gram_of_linearIndependent hli using 1
  ext i j
  simp only [normalPullbackMetric, Matrix.gram_apply, Function.comp_apply, Pi.basisFun_apply, L]
  rfl

theorem normalPullbackInverse_contDiff {Φ : (Fin N → ℝ) → M}
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ)
    (hd : ∀ x, Function.Injective (normalDifferential Φ x)) (i j : Fin N) :
    ContDiff ℝ ∞ (fun x => (normalPullbackMetric Φ x)⁻¹ i j) := by
  apply contDiff_iff_contDiffAt.mpr
  intro x
  exact matrix_inverse_contDiffAt (fun a b => (normalPullbackMetric_contDiff hΦ a b).contDiffAt)
    ((Matrix.isUnit_iff_isUnit_det _).mp (normalPullbackMetric_posDef Φ x (hd x)).isUnit).ne_zero i j

theorem normalPullbackRicci_contDiff {Φ : (Fin N → ℝ) → M}
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ)
    (hd : ∀ x, Function.Injective (normalDifferential Φ x)) (i j : Fin N) :
    ContDiff ℝ ∞ (fun x => ricci (normalPullbackMetric Φ) (fun y => (normalPullbackMetric Φ y)⁻¹) x i j) :=
  ricci_contDiff (normalPullbackMetric_contDiff hΦ) (normalPullbackInverse_contDiff hΦ hd) i j

noncomputable def riemannianRicciTensor (q : M) : Matrix (Fin N) (Fin N) ℝ :=
  fun i j => ricci (riemannianChartMetric q) (riemannianChartInverse q)
    (extChartAt 𝓘(ℝ, Fin N → ℝ) q q) i j

theorem normalPullbackRicci_form {Φ : (Fin N → ℝ) → M}
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ)
    {x : Fin N → ℝ} (hd : Function.Injective (normalDifferential Φ x)) (v w : Fin N → ℝ) :
    tensorEvaluation (fun i j => ricci (normalPullbackMetric Φ)
      (fun y => (normalPullbackMetric Φ y)⁻¹) x i j) v w =
        tensorEvaluation (riemannianRicciTensor (Φ x)) (normalDifferential Φ x v)
          (normalDifferential Φ x w) := by
  let p := Φ x
  let ψ := normalMapChart Φ p
  let J := coordinateJacobian ψ
  let R := fun y i j => ricci (riemannianChartMetric (N := N) p) (riemannianChartInverse (N := N) p) y i j
  have hx : Φ x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source := mem_extChartAt_source p
  have hmat : (fun i j => ricci (normalPullbackMetric Φ)
      (fun y => (normalPullbackMetric Φ y)⁻¹) x i j) = pullbackMetric R ψ J x := by
    ext i j
    rw [normalMapChart_ricci hΦ p hx hd i j]
    unfold pullbackMetric
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => by
      dsimp only [R, ψ, J]
      ring
  have hJ (u : Fin N → ℝ) : J x *ᵥ u = normalDifferential Φ x u := by
    change (LinearMap.toMatrix' (fderiv ℝ ψ x).toLinearMap) *ᵥ u = _
    rw [LinearMap.toMatrix'_mulVec]
    exact congrArg (fun L : (Fin N → ℝ) →L[ℝ] (Fin N → ℝ) => L u) (coordinate_hasFDerivAt hΦ x).fderiv
  rw [hmat, tensorEvaluation_pullbackMetric, hJ, hJ]
  rfl

end BryantVerification.GlobalRadialChart
