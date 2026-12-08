import BryantVerification.RadialExponentialGauss
import BryantVerification.RadialManifoldInverse
import Mathlib.Analysis.InnerProductSpace.PiL2

/-! # A Cartesian normal endpoint map in an actually chosen orthonormal tip frame -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

local instance tangent_finiteDimensional (p : M) :
    FiniteDimensional ℝ (TangentSpace 𝓘(ℝ, Fin N → ℝ) p) := by
  change FiniteDimensional ℝ (Fin N → ℝ)
  infer_instance

omit [Nonempty (Fin N)] [CompleteSpace M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M] in
theorem finrank_tangent_at (p : M) :
    Module.finrank ℝ (TangentSpace 𝓘(ℝ, Fin N → ℝ) p) = N := by
  change Module.finrank ℝ (Fin N → ℝ) = N
  simp

noncomputable def normalOrthonormalBasis (p : M) :
    OrthonormalBasis (Fin N) ℝ (TangentSpace 𝓘(ℝ, Fin N → ℝ) p) :=
  (stdOrthonormalBasis ℝ (TangentSpace 𝓘(ℝ, Fin N → ℝ) p)).reindex (finCongr (finrank_tangent_at p))

noncomputable def normalFrameEquiv (p : M) :
    (Fin N → ℝ) ≃L[ℝ] TangentSpace 𝓘(ℝ, Fin N → ℝ) p :=
  (normalOrthonormalBasis (N := N) p).toBasis.equivFun.symm.toContinuousLinearEquiv

omit [Nonempty (Fin N)] [CompleteSpace M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M] in
theorem normalFrameEquiv_inner (p : M) (x w : Fin N → ℝ) :
    inner ℝ (normalFrameEquiv p x) (normalFrameEquiv p w) = ∑ i, x i * w i := by
  let b := normalOrthonormalBasis (N := N) p
  change inner ℝ (b.toBasis.equivFun.symm x) (b.toBasis.equivFun.symm w) = _
  rw [b.toBasis.equivFun_symm_apply, b.toBasis.equivFun_symm_apply]
  simp only [sum_inner, inner_sum, real_inner_smul_left, real_inner_smul_right,
    OrthonormalBasis.coe_toBasis, b.inner_eq_ite]
  simp [mul_comm]

noncomputable def framedNormalMap (p : M) (x : Fin N → ℝ) : M :=
  completeRiemannianExp (N := N) p (normalFrameEquiv p x)

theorem framedNormalMap_contMDiff (p : M) :
    ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ (framedNormalMap (N := N) p) := by
  have hJ : ContDiff ℝ ∞ (normalFrameEquiv (N := N) p) := (normalFrameEquiv (N := N) p).contDiff
  exact (completeRiemannianExp_contMDiff (N := N) p).comp hJ.contMDiff

theorem framedNormalMap_zero (p : M) : framedNormalMap (N := N) p 0 = p := by
  simp only [framedNormalMap, map_zero, completeRiemannianExp_zero]

theorem framedNormalMap_differential (p : M) (x v : Fin N → ℝ) :
    normalDifferential (framedNormalMap (N := N) p) x v =
      mfderiv 𝓘(ℝ, TangentSpace 𝓘(ℝ, Fin N → ℝ) p) 𝓘(ℝ, Fin N → ℝ)
        (completeRiemannianExp p) (normalFrameEquiv p x) (normalFrameEquiv p v) := by
  have hJ := (normalFrameEquiv (N := N) p).toContinuousLinearMap.hasFDerivAt (x := x)
  have hm : mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, TangentSpace 𝓘(ℝ, Fin N → ℝ) p)
      (normalFrameEquiv p) x v = normalFrameEquiv p v := by
    simpa only [mfderiv_eq_fderiv] using!
      congrArg (fun L : (Fin N → ℝ) →L[ℝ] TangentSpace 𝓘(ℝ, Fin N → ℝ) p => L v) hJ.fderiv
  have hc := mfderiv_comp_apply x
    ((completeRiemannianExp_contMDiff (N := N) p).mdifferentiable (by simp) (normalFrameEquiv p x))
    hJ.differentiableAt.mdifferentiableAt v
  rw [hm] at hc
  simpa only [normalDifferential, framedNormalMap, Function.comp_def] using! hc

theorem framedNormalMap_gauss (p : M) (x w : Fin N → ℝ) :
    (RiemannianBundle.g (E := fun q : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) q)).inner
      (framedNormalMap (N := N) p x)
      (normalDifferential (framedNormalMap p) x x) (normalDifferential (framedNormalMap p) x w) =
      ∑ i, x i * w i := by
  rw [framedNormalMap_differential, framedNormalMap_differential]
  exact (completeRiemannianExp_gauss p (normalFrameEquiv p x) (normalFrameEquiv p w)).trans
    (normalFrameEquiv_inner p x w)

theorem framedNormalMap_tip_regular (p : M) :
    Function.Bijective (normalDifferential (framedNormalMap (N := N) p) 0) := by
  have heq : normalDifferential (framedNormalMap (N := N) p) 0 =
      (normalFrameEquiv p).toContinuousLinearMap := by
    ext v
    rw [framedNormalMap_differential, map_zero, completeRiemannianExp_differential_zero]
    rfl
  rw [heq]
  exact (normalFrameEquiv p).bijective

end BryantVerification.GlobalRadialChart
