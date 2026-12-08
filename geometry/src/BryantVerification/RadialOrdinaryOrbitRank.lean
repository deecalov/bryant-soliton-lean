import BryantVerification.RadialOrdinaryNormalRank
import BryantVerification.RadialRotationExponential

/-! # Rank of the actual rotation orbit map

The orbit is parameterized by exp(K-Kᵀ). Its derivative is computed from
actual equivariance, so the rank assertion is about the ambient action.
-/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold CartesianChart Module
open scoped Topology Manifold ContDiff Bundle Matrix.Norms.Operator

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

namespace RotationalIsometryFamily

variable {p : M} (R : RotationalIsometryFamily (N := N) p)

noncomputable def orbitParameter (x : Fin N → ℝ) (K : Matrix (Fin N) (Fin N) ℝ) : M :=
  R.rotation (rotationExponential K) (framedNormalMap p x)

theorem orbitParameter_eq (x : Fin N → ℝ) : R.orbitParameter x =
    fun K => framedNormalMap p (orthoMap (rotationExponential K) x) := by
  funext K
  exact R.normal_equivariant _ (rotationExponential_orthogonal K) x

theorem orbitParameter_mfderiv (x : Fin N → ℝ) :
    mfderiv 𝓘(ℝ, Matrix (Fin N) (Fin N) ℝ) 𝓘(ℝ, Fin N → ℝ) (R.orbitParameter x) 0 =
      (normalDifferential (framedNormalMap p) x).comp (rotationTangent x).toContinuousLinearMap := by
  rw [R.orbitParameter_eq x]
  let Ψ := fun K : Matrix (Fin N) (Fin N) ℝ => orthoMap (rotationExponential K) x
  have hΨ : HasFDerivAt Ψ (rotationTangent x).toContinuousLinearMap 0 :=
    rotationExponential_vector_hasFDerivAt x
  have hnormal := (framedNormalMap_contMDiff (N := N) p).mdifferentiable (by simp) (Ψ 0)
  have h := mfderiv_comp (I := 𝓘(ℝ, Matrix (Fin N) (Fin N) ℝ)) 0 hnormal
    hΨ.differentiableAt.mdifferentiableAt
  have h0 : Ψ 0 = x := rotationExponential_vector_zero x
  rw [h0] at h
  simpa only [Ψ, mfderiv_eq_fderiv, hΨ.fderiv,
    normalDifferential, Function.comp_def] using! h

theorem orbit_rank {f : M → ℝ} (hsol : IsSteadyGradientRicciSoliton (N := N) f)
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q) (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)
    {x : Fin N → ℝ} (hx : x ≠ 0) :
    finrank ℝ (mfderiv 𝓘(ℝ, Matrix (Fin N) (Fin N) ℝ) 𝓘(ℝ, Fin N → ℝ)
      (R.orbitParameter x) 0).toLinearMap.range = N - 1 := by
  rw [R.orbitParameter_mfderiv x]
  exact R.normal_angular_image_rank hsol hinv hN z a haz hx

end RotationalIsometryFamily
end BryantVerification.GlobalRadialChart
