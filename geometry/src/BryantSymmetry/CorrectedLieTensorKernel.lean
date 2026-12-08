import BryantSymmetry.LieTensorBernstein
import BryantSymmetry.WeakBoundaryComparison

/-! The consumer of the global corrector.

Brendle's argument continues after the corrector as follows. Let `U` be a smooth field with
`|P U| ≤ B u^(-9/16)` and `|L_U g| = O(u^(-1/32))` (an approximate Killing field) and let `V`
be the global corrector: `P V = P U`, `|V| ≤ K u^(15/32)`. Then `W = U - V` has `P W = 0`,
the tensor `h = L_W g` satisfies `T h = 0` and `|h| = O(u^(-1/32))`.

`steady_corrected_lie_tensor_mem_decaying_kernel` is this statement: `h` is an element of
`decayingSymmetricTensorKernel g f u (1/32)`, the class whose equality with the multiples of
the Ricci tensor is the remaining rigidity obligation. It combines

* the unconditional global corrector (`steady_global_corrector_unconditional`),
* Brendle's intertwining identity `T (L_W g) = L_{P W} g` (`steady_tensorDrift_lie`),
* the Bernstein estimate `steady_lie_defect_decay`, which replaces the interior parabolic
  estimate `|∇V| = O(u^(-1/32))` of the paper: the decay of `h` is obtained directly from
  `T h = 0`, the bound of `V` and the decay of `L_U g`. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.DeTurck
open DifferentialGeometry.PDE.RicciFlow.Pullback
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1000000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

/-- **The corrected field gives a decaying symmetric element of the kernel of `T`.**
On a steady noncollapsed soliton, for every smooth field `U` whose vector drift is at most
`B u^(-9/16)` and whose Lie derivative tensor decays like `u^(-1/32)`, there is a smooth
field `V` with the same drift and `|V| ≤ K u^(15/32)` such that the Lie derivative tensor of
`U - V` is symmetric, lies in the kernel of `T` and decays like `u^(-1/32)`. -/
theorem steady_corrected_lie_tensor_mem_decaying_kernel
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) :
    ∃ p₀ : M, (∀ x : M, 1 ≤ shiftedPotential f p₀ x) ∧
      ∀ (U : SmoothVectorField M) (B : ℝ), 0 ≤ B →
        (∀ x : M, Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
          B * (shiftedPotential f p₀ x) ^ (-(9 / 16 : ℝ))) →
        TensorPowerDecay g (shiftedPotential f p₀) (1 / 32) (metricLieTensor g U) →
        ∃ (V : SmoothVectorField M) (K : ℝ),
          (∀ x : M, vectorDrift g f V x = vectorDrift g f U x) ∧
          (∀ x : M, metricFieldNorm g V x ≤ K * (shiftedPotential f p₀ x) ^ (15 / 32 : ℝ)) ∧
          metricLieTensor g (U - V) ∈
            decayingSymmetricTensorKernel g f (shiftedPotential f p₀) (1 / 32) := by
  obtain ⟨p₀, hu, Hc⟩ := steady_global_corrector_unconditional h
  refine ⟨p₀, hu, fun U B hB hQ hLU => ?_⟩
  obtain ⟨V, K, hPV, hV⟩ := Hc U B hB hQ
  obtain ⟨H, -, hH⟩ := hLU
  refine ⟨V, K, hPV, hV, ?_⟩
  rw [mem_decayingSymmetricTensorKernel_iff]
  exact ⟨steady_tensorDrift_lie_eq_zero h.steady (U - V)
      (vector_correction_homogeneous g f U V hPV),
    fun x v w => metricLieTensor_symm g (U - V) x v w,
    steady_lie_defect_decay h p₀ hu U V B K H hPV hQ hV hH⟩

/-- The same field in the form used by the exact correction: if the decaying kernel consists
of the multiples of the Ricci tensor, the corrected rotation is a Killing field. The
hypothesis `hrigid` is the open rigidity statement; it is not proved here. -/
theorem steady_corrected_rotation_isKilling_of_kernel_rigidity
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) :
    ∃ p₀ : M, (∀ x : M, 1 ≤ shiftedPotential f p₀ x) ∧
      ((∀ A ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p₀) (1 / 32),
          ∃ a : ℝ, A = a • metricRicci g) →
        ∀ (U : SmoothVectorField M) (B : ℝ), 0 ≤ B →
          (∀ x : M, Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
            B * (shiftedPotential f p₀ x) ^ (-(9 / 16 : ℝ))) →
          TensorPowerDecay g (shiftedPotential f p₀) (1 / 32) (metricLieTensor g U) →
          ∃ (V : SmoothVectorField M) (K a : ℝ),
            (∀ x : M, metricFieldNorm g V x ≤
              K * (shiftedPotential f p₀ x) ^ (15 / 32 : ℝ)) ∧
            correctedRotation g f U V a ∈ killingFields g) := by
  obtain ⟨p₀, hu, Hc⟩ := steady_corrected_lie_tensor_mem_decaying_kernel h
  refine ⟨p₀, hu, fun hrigid U B hB hQ hLU => ?_⟩
  obtain ⟨V, K, hPV, hV, hmem⟩ := Hc U B hB hQ hLU
  obtain ⟨a, ha⟩ := hrigid _ hmem
  refine ⟨V, K, a, hV, correctedRotation_isKilling g f h.steady U V a ?_⟩
  intro x v w
  have hx := congrArg (fun A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2 =>
    A x (vec2 v w)) ha
  change metricLieTensor g (U - V) x (vec2 v w) = a * metricRicci g x (vec2 v w) at hx
  rw [metricLieTensor_apply, metricRicci_apply, metricRicciAt_apply_eq_ricciTensor] at hx
  have hUV : U - V = U + (-1 : ℝ) • V := by
    rw [neg_one_smul, sub_eq_add_neg]
  rw [hUV, lieDerivMetric_add_vectorField, lieDerivMetric_smul_vectorField] at hx
  linarith

end BryantVerification.VectorTransport
