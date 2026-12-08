import BryantVerification.RadialOrthonormalNormalMap
import Mathlib.Geometry.Manifold.ContMDiffMFDeriv

/-! # The actual smooth pullback Gram tensor of the complete normal endpoint map -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

noncomputable def normalPullbackMetric (f : (Fin N → ℝ) → M) (x : Fin N → ℝ) :
    Matrix (Fin N) (Fin N) ℝ := fun i j =>
  (RiemannianBundle.g (E := fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)).inner (f x)
    (normalDifferential f x (Pi.single i 1)) (normalDifferential f x (Pi.single j 1))

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem normalDifferential_basis_contMDiff {f : (Fin N → ℝ) → M}
    (hf : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ f) (i : Fin N) :
    ContMDiff 𝓘(ℝ, Fin N → ℝ) (𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)) ∞
      (fun x => (⟨f x, normalDifferential f x (Pi.single i 1)⟩ :
        TangentBundle 𝓘(ℝ, Fin N → ℝ) M)) := by
  have hparam : ContMDiff 𝓘(ℝ, Fin N → ℝ)
      (𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)) ∞
      (fun x : Fin N → ℝ => (⟨x, Pi.single i 1⟩ : TangentBundle 𝓘(ℝ, Fin N → ℝ) (Fin N → ℝ))) := by
    intro x
    apply Bundle.contMDiffAt_totalSpace.mpr
    refine ⟨contMDiffAt_id, ?_⟩
    simpa only [trivializationAt_model_space_apply] using!
      (contMDiffAt_const : ContMDiffAt 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞
        (fun _ : Fin N → ℝ => Pi.single i 1) x)
  simpa only [normalDifferential, tangentMap, Function.comp_def] using!
    (hf.contMDiff_tangentMap (m := ∞) (by simp)).comp hparam

theorem normalPullbackMetric_contDiff {f : (Fin N → ℝ) → M}
    (hf : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ f) (i j : Fin N) :
    ContDiff ℝ ∞ (fun x => normalPullbackMetric f x i j) := by
  apply contDiff_iff_contDiffAt.mpr
  intro x
  exact (((normalDifferential_basis_contMDiff hf i) x).inner_bundle
    ((normalDifferential_basis_contMDiff hf j) x)).contDiffAt

omit [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem normalPullbackMetric_form (f : (Fin N → ℝ) → M) (x v w : Fin N → ℝ) :
    tensorEvaluation (normalPullbackMetric f x) v w =
      (RiemannianBundle.g (E := fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)).inner (f x)
        (normalDifferential f x v) (normalDifferential f x w) := by
  have hsum (z : Fin N → ℝ) : normalDifferential f x z =
      ∑ i, z i • normalDifferential f x (Pi.single i 1) := by
    have hz : z = ∑ i, z i • Pi.single i 1 := by ext i; simp [Pi.single_apply]
    calc
      _ = normalDifferential f x (∑ i, z i • Pi.single i 1) := congrArg _ hz
      _ = _ := by simp only [map_sum, map_smul]
  rw [hsum v, hsum w]
  simp only [normalPullbackMetric, tensorEvaluation, map_sum, map_smul,
    sum_apply, smul_apply, smul_eq_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  ring

end BryantVerification.GlobalRadialChart
