import BryantSymmetry.TensorKernelComparison
import BryantSymmetry.CorrectedLieTensorKernel

/-! Ricci rigidity from approximation on a cofinal sequence of potential levels. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}

/-- Arbitrarily far out, a whole potential level admits one coefficient whose error
relative to the scalar curvature is uniformly small. -/
def CofinalRicciApproximation (g : SmoothRiemannianMetric (model 3) M) (u : M → ℝ)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) : Prop :=
  ∀ η : ℝ, 0 < η → ∀ s : ℝ, ∃ r ≥ s, ∃ a : ℝ, ∀ y : M, u y = r →
    metricTensorNorm g (A - a • metricRicci g) y ≤ η * metricScalarAt g y

private theorem anchor_error (h : SteadyNoncollapsed3 g f κ) (p : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (a : ℝ) :
    |a - ricciAnchorCoefficient g p A| * metricTensorNorm g (metricRicci g) p ≤
      metricTensorNorm g (A - a • metricRicci g) p := by
  let n := metricTensorNorm g (metricRicci g) p
  have hQ : 0 < normSq0S g p 2 (metricRicci g p) :=
    lt_of_le_of_ne (normSq0S_nonneg g p 2 _) (Ne.symm (fun he =>
      steady_ricci_ne_zero_at h p ((normSq0S_eq_zero_iff g p 2 _).mp he)))
  have hn : 0 < n := Real.sqrt_pos.mpr hQ
  have hsq : n*n = normSq0S g p 2 (metricRicci g p) := Real.mul_self_sqrt hQ.le
  have he : inner0S g p 2 ((A - a • metricRicci g) p) (metricRicci g p) =
      (ricciAnchorCoefficient g p A - a) * (n*n) := by
    change inner0S g p 2 (A p - a • metricRicci g p) (metricRicci g p) = _
    rw [inner0S_sub_left, _root_.Tensor0SBundle.inner0S_smul_left, ← normSq0S_eq_inner,
      hsq, ricciAnchorCoefficient, sub_mul, div_mul_cancel₀ _ hQ.ne']
  have hcs := _root_.Tensor0SBundle.abs_inner0S_le g p 2 ((A - a • metricRicci g) p)
    (metricRicci g p)
  rw [he, abs_mul, abs_of_pos (mul_pos hn hn), abs_sub_comm, ← mul_assoc] at hcs
  exact le_of_mul_le_mul_right hcs hn

/-- If the relative error tends to zero along outer levels, the tensor is a unique
global Ricci multiple. The coefficient in each boundary estimate may depend on the level. -/
theorem steady_ricci_multiple_of_cofinal_level_approximation (h : SteadyNoncollapsed3 g f κ)
    (p : M) (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hT : tensorDriftField g f A = 0) (hsym : ∀ x v w, A x (vec2 v w) = A x (vec2 w v))
    (hlevels : CofinalRicciApproximation g (shiftedPotential f p) A) :
    ∃! a : ℝ, A = a • metricRicci g := by
  let b := ricciAnchorCoefficient g p A
  let n := metricTensorNorm g (metricRicci g) p
  have hn : 0 < n := Real.sqrt_pos.mpr (lt_of_le_of_ne (normSq0S_nonneg g p 2 _)
    (Ne.symm (fun he => steady_ricci_ne_zero_at h p ((normSq0S_eq_zero_iff g p 2 _).mp he))))
  suffices hzero : A - b • metricRicci g = 0 by
    have he := sub_eq_zero.mp hzero
    exact ⟨b, he, fun c hc => steady_ricci_multiple_unique h p A hc he⟩
  apply DFunLike.ext
  intro x
  let C := metricScalarAt g x + metricScalarAt g p / n * metricTensorNorm g (metricRicci g) x
  have hC : 0 < C := add_pos_of_pos_of_nonneg (steady_scalar_positive h x)
    (mul_nonneg (div_pos (steady_scalar_positive h p) hn).le (Real.sqrt_nonneg _))
  have hall (η : ℝ) (hη : 0 < η) :
      metricTensorNorm g (A - b • metricRicci g) x / C ≤ η := by
    let u := shiftedPotential f p
    obtain ⟨r, hr, a, ha⟩ := hlevels η hη (max (u p) (u x))
    let D := A - a • metricRicci g
    have hRic := (tensorDriftField_eq_zero_iff g f _).mp (tensorDriftField_Ricci h.steady)
    have hD := (tensorDriftKernel g f).sub_mem ((tensorDriftField_eq_zero_iff g f _).mp hT)
      ((tensorDriftKernel g f).smul_mem a hRic)
    have hDs : D ∈ symmetricTensorSubmodule := by
      have hRs : metricRicci g ∈ symmetricTensorSubmodule := fun y v w => metricRicciAt_symm g y v w
      exact symmetricTensorSubmodule.sub_mem hsym (symmetricTensorSubmodule.smul_mem a hRs)
    have hinside := steady_kernel_scalar_comparison h D ((tensorDriftField_eq_zero_iff g f D).mpr hD)
      hDs (shiftedPotential_sublevel_compact h p r) hη.le (fun y hy => ha y
        (frontier_le_subset_eq u.contMDiff.continuous continuous_const hy))
    have hp := hinside p ((le_max_left _ _).trans hr)
    have hx := hinside x ((le_max_right _ _).trans hr)
    have hab : |a-b| ≤ η * metricScalarAt g p / n :=
      (le_div_iff₀ hn).mpr ((anchor_error h p A a).trans hp)
    have he : A - b • metricRicci g = D + (a-b) • metricRicci g := by
      dsimp only [D]
      rw [sub_smul]
      abel
    rw [he]
    apply (div_le_iff₀ hC).mpr
    have hadd := metricTensorNorm_add_le g D ((a-b) • metricRicci g) x
    rw [metricTensorNorm_smul] at hadd
    have hcoeff := mul_le_mul_of_nonneg_right hab
      (show 0 ≤ metricTensorNorm g (metricRicci g) x from Real.sqrt_nonneg _)
    dsimp only [C]
    calc _ ≤ _ := hadd
      _ ≤ η * metricScalarAt g x + (η * metricScalarAt g p / n) * metricTensorNorm g (metricRicci g) x :=
        add_le_add hx hcoeff
      _ = _ := by ring
  have hz : metricTensorNorm g (A - b • metricRicci g) x / C ≤ 0 :=
    le_of_forall_pos_le_add (fun η hη => by simpa only [zero_add] using hall η hη)
  have hz' := (div_le_iff₀ hC).mp hz
  rw [zero_mul] at hz'
  exact (normSq0S_eq_zero_iff g x 2 _).mp
    ((Real.sqrt_eq_zero (normSq0S_nonneg g x 2 _)).mp (le_antisymm hz' (Real.sqrt_nonneg _)))

end BryantVerification.Killing

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle BryantVerification.Killing
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

/-- The outstanding input for the corrected rotation can be given just on outer levels. -/
theorem steady_corrected_rotation_isKilling_of_level_approximation
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      ((∀ A ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) (1 / 32),
          CofinalRicciApproximation g (shiftedPotential f p) A) →
        ∀ (U : SmoothVectorField M) (B : ℝ), 0 ≤ B →
          (∀ x : M, Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
            B * (shiftedPotential f p x) ^ (-(9 / 16 : ℝ))) →
          TensorPowerDecay g (shiftedPotential f p) (1 / 32) (metricLieTensor g U) →
          ∃ (V : SmoothVectorField M) (K a : ℝ),
            (∀ x : M, metricFieldNorm g V x ≤ K * (shiftedPotential f p x) ^ (15 / 32 : ℝ)) ∧
            correctedRotation g f U V a ∈ killingFields g) := by
  obtain ⟨p, hu, hcorrect⟩ := steady_corrected_rotation_isKilling_of_kernel_rigidity h
  refine ⟨p, hu, fun hlevels => hcorrect (fun A hA => ?_)⟩
  obtain ⟨hT, hsym, _⟩ := (mem_decayingSymmetricTensorKernel_iff g f _ _ A).mp hA
  exact (steady_ricci_multiple_of_cofinal_level_approximation h p A hT hsym (hlevels A hA)).exists

end BryantVerification.VectorTransport
