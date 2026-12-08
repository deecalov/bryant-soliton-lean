import BryantSymmetry.StrictSectional
import DifferentialGeometry.Geometry.Comparison.BonnetMyers.LengthBound
import DifferentialGeometry.Geometry.Comparison.Variation.PerpendicularFrame.Basic
import DifferentialGeometry.Geometry.Curvature.Coordinates.RiemannTensorBridge

/-! Strict Ricci positivity for the nonsymmetric steady class.

For `v ≠ 0` take a `g`-orthonormal pair `e₀, e₁` that is `g`-orthogonal to `v`.
Then `Ric(v,v) = Rm(e₀,v,v,e₀) + Rm(e₁,v,v,e₁)`, and each summand is a strict
sectional term of R18, because its Gram determinant equals `g(v,v) > 0`.
No Ricci sign is supplied as an input. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.Geometry.Riemannian.BonnetMyers
open BryantVerification.UpstreamAdapter BryantVerification.GlobalRadialChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

omit [SigmaCompactSpace M] in
/-- Ricci curvature as the sum of sectional terms over a `g`-orthonormal frame
of `v^⊥` (two vectors in dimension three). Valid for every metric on the model. -/
theorem ricci_eq_sum_sectional_perp (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (v : TangentSpace (model 3) x) (hv : 0 < g.inner x v v)
    (e : Fin (Module.finrank ℝ (Model 3) - 1) → TangentSpace (model 3) x)
    (hON : ∀ i j, g.inner x (e i) (e j) = if i = j then 1 else 0)
    (hperp : ∀ i, g.inner x (e i) v = 0) :
    ricciTensor g x v v = ∑ i, metricRm04StandardAt g x (e i) v v (e i) := by
  rw [← ricci_eq_sum_perp g x v hv e hON hperp]
  refine Finset.sum_congr rfl (fun i _ => ?_)
  rw [rm04_eq_inner_riem, g.symm]

/-- Strict Ricci positivity, derived from the original nonsymmetric input by
summing the two strict sectional terms of an orthonormal frame of `v^⊥`. -/
theorem steady_ricciTensor_positive {kappa : ℝ} (h : SteadyNoncollapsed3 g f kappa)
    (x : M) (v : TangentSpace (model 3) x) (hv : v ≠ 0) :
    0 < ricciTensor g x v v := by
  have hvv : 0 < g.inner x v v := g.pos x v hv
  obtain ⟨e, hON, hperp⟩ := exists_perp_pos g x v hvv
  rw [ricci_eq_sum_sectional_perp g x v hvv e hON hperp]
  have hn : 0 < Module.finrank ℝ (Model 3) - 1 := by simp [Model]
  refine Finset.sum_pos (fun i _ => steady_sectional_positive h x (e i) v ?_)
    (Finset.univ_nonempty_iff.mpr ⟨⟨0, hn⟩⟩)
  rw [hON i i, hperp i, if_pos rfl]
  simpa using hvv

/-- The same statement for the metric Ricci tensor that defines `metricScalarAt`;
its body is that of upstream `positiveRicciMetric`, whose definition requires an
inner product model and so is not stated for the R17 model. -/
theorem steady_ricci_positive {kappa : ℝ} (h : SteadyNoncollapsed3 g f kappa)
    (x : M) (v : TangentSpace (model 3) x) (hv : v ≠ 0) :
    0 < metricRicciAt g x (vec2 v v) := by
  rw [metricRicciAt_apply_eq_ricciTensor]
  exact steady_ricciTensor_positive h x v hv

end BryantVerification.Symmetry
