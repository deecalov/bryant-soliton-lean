import BryantSymmetry.VectorHeatNaturality

noncomputable section
set_option autoImplicit false
open Bundle Manifold
open scoped Manifold ContDiff
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F] [CompleteSpace F]
  {H G : Type*} [TopologicalSpace H] [TopologicalSpace G]
  {I : ModelWithCorners ℝ E H} {J : ModelWithCorners ℝ F G}
  {M N : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N] [T2Space N]
  [BoundarylessManifold I M] [BoundarylessManifold J N]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)
private local instance : ∀ x : N, NormedAddCommGroup (TangentSpace J x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup F)
private local instance : ∀ x : N, NormedSpace ℝ (TangentSpace J x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ F)

/-- Simultaneous transport of the field, source and full vector equation.
The same fixed diffeomorphism is used in the metric and both vector fields. -/
theorem pullbackVector_heat_family [NeZero (Module.finrank ℝ F)]
    (g : ℝ → SmoothRiemannianMetric J N) (Phi : M ≃ₘ⟮I,J⟯ N)
    (U Q : ℝ → VectorSection J N) (t : ℝ) (x : M)
    (h : HasDerivAt (fun s => U s (Phi x))
      (heatVector (g t) (U t) (Phi x)-Q t (Phi x)) t) :
    HasDerivAt (fun s => pullbackVector Phi (U s) x)
      (heatVector (Diffeomorph.pullbackMetricCross (g t) Phi) (pullbackVector Phi (U t)) x -
        pullbackVector Phi (Q t) x) t := by
  have hd := (mfderiv I J Phi x).inverse.hasFDerivAt.comp_hasDerivAt t h
  change HasDerivAt (fun s => pullbackVector Phi (U s) x)
    ((mfderiv I J Phi x).inverse (heatVector (g t) (U t) (Phi x)-Q t (Phi x))) t at hd
  rw [map_sub] at hd
  have he := pullbackVector_heatVector (g t) Phi (U t) x
  have hi := congrArg (mfderiv I J Phi x).inverse he
  rw [(diffeomorph_derivative_isInvertible Phi x).inverse_apply_self] at hi
  exact hd.congr_deriv (congrArg (fun v => v-pullbackVector Phi (Q t) x) hi.symm)

end BryantVerification.VectorTransport
