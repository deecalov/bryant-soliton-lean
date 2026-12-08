import BryantSymmetry.NeckBoundBefore

/-! Consequences of kernel rigidity for measurements on potential levels and necks. -/

noncomputable section
open Bundle Manifold Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false

namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle
open BryantVerification.Killing BryantVerification.Symmetry BryantVerification.UpstreamAdapter
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
local notation "T2" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2

/-- On every level, a tensor in the decaying kernel has zero error after subtracting
its Ricci multiple. This also covers empty levels. -/
theorem levelRicciDeviation_eq_zero_of_kernel (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) (A : T2)
    (hA : A ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) (1/32:ℝ)) (r : ℝ) :
    levelRicciDeviation g (shiftedPotential f p) A r = 0 := by
  obtain ⟨a, ha⟩ := steady_decaying_kernel_rigidity h p hu A hA
  apply le_antisymm _ (levelRicciDeviation_nonneg _ _ _)
  apply levelRicciDeviation_le _ _ (a := a) le_rfl
  intro x _
  rw [ha, sub_self, metricTensorNorm_zero]

/-- After subtracting the Ricci multiple of each kernel element its norm converges uniformly
on any family of observation maps, including moving neck charts. -/
theorem kernel_residual_tendstoUniformlyOn (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) (H : ℕ → T2)
    (hH : ∀ n, H n ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) (1/32:ℝ))
    {X : Type*} (q : ℕ → X → M) (s : Set X) :
    ∃ a : ℕ → ℝ, TendstoUniformlyOn
      (fun n x => metricTensorNorm g (H n - a n • metricRicci g) (q n x))
      (fun _ => 0) atTop s := by
  choose a ha using fun n => steady_decaying_kernel_rigidity h p hu (H n) (hH n)
  refine ⟨a, ?_⟩
  simp only [ha, sub_self, metricTensorNorm_zero]
  exact tendsto_const_nhds.tendstoUniformlyOn_const s

/-- The historical neck statement requires deviation one for a kernel element. Rigidity
forces that deviation to vanish, so its normalized family cannot occur. -/
theorem neckTensorCylinderLimitBefore_of_rigidity (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) : NeckTensorCylinderLimitBefore g f p := by
  intro B hB
  refine ⟨0, le_rfl, ?_⟩
  intro τ hτ r q H δ mark W hr hδ hH
  have hz := levelRicciDeviation_eq_zero_of_kernel h p hu (H 0) (hH 0).2.1 (r 0)
  rw [(hH 0).2.2.1] at hz
  exact False.elim (one_ne_zero hz)

end BryantVerification.TensorChart
