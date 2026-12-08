import BryantSymmetry.KillingCorrection
import DifferentialGeometry.Analysis.ODE.Flow.Complete
import Mathlib.Analysis.Calculus.BumpFunction.FiniteDimension

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1000000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Analysis.ODE
open BryantVerification.UpstreamAdapter
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]

omit [T2Space M] in
/-- A first integral is constant along every actual integral curve. -/
theorem firstIntegral_constant_along_curve (F : C^∞⟮model 3, M; ℝ⟯)
    (W : SmoothVectorField M) (hF : ∀ x, mfderiv (model 3) 𝓘(ℝ, ℝ) F x (W x) = 0)
    {γ : ℝ → M} (hγ : IsMIntegralCurve γ W) (t : ℝ) : F (γ t) = F (γ 0) := by
  have hd (s : ℝ) : HasDerivAt (F ∘ γ) 0 s := by
    simpa only [hF] using hasDerivAt_df_comp_integralCurve F F.contMDiff W hγ s
  exact is_const_of_deriv_eq_zero (fun s => (hd s).differentiableAt)
    (fun s => (hd s).deriv) t 0

/-- A smooth vector field with a proper smooth first integral is complete.
The proof cuts off in the value of the integral, then uses its conservation
to identify the resulting global curves with curves of the original field. -/
theorem complete_of_proper_firstIntegral (F : C^∞⟮model 3, M; ℝ⟯)
    (hproper : IsProperMap (F : M → ℝ)) (W : SmoothVectorField M)
    (hF : ∀ x, mfderiv (model 3) 𝓘(ℝ, ℝ) F x (W x) = 0) :
    ∀ q : M, ∃ γ : ℝ → M, γ 0 = q ∧ IsMIntegralCurve γ W := by
  intro q
  let b : ContDiffBump (F q) := ⟨1, 2, by norm_num, by norm_num⟩
  have hb : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ (fun x : M => b (F x)) :=
    b.contDiff.contMDiff.comp F.contMDiff
  let Y : SmoothVectorField M := ⟨fun x => b (F x) • W x, hb.smul_section W.contMDiff⟩
  have hsupp : IsCompact (tsupport (fun x => Y x)) := by
    apply HasCompactSupport.of_support_subset_isCompact
      (hproper.isCompact_preimage b.hasCompactSupport)
    intro x hx
    change F x ∈ tsupport b
    apply subset_tsupport
    intro hbzero
    apply hx
    change b (F x) • W x = 0
    rw [hbzero, zero_smul]
  obtain ⟨γ, hγ0, hγ⟩ := exists_globalIntegralCurve_of_compactSupport Y Y.contMDiff hsupp q
  have hY : ∀ x, mfderiv (model 3) 𝓘(ℝ, ℝ) F x (Y x) = 0 := by
    intro x
    change mfderiv (model 3) 𝓘(ℝ, ℝ) F x (b (F x) • W x) = 0
    rw [map_smul, hF, smul_zero]
  have hvalue (t : ℝ) : F (γ t) = F q := by
    rw [firstIntegral_constant_along_curve F Y hY hγ t, hγ0]
  have hbq : b (F q) = 1 := b.one_of_mem_closedBall (by simp [b])
  refine ⟨γ, hγ0, fun t => ?_⟩
  have hYeq : Y (γ t) = W (γ t) := by
    change b (F (γ t)) • W (γ t) = W (γ t)
    rw [hvalue, hbq, one_smul]
  simpa only [hYeq] using hγ t

end BryantVerification.Killing
