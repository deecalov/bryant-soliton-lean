import BryantSymmetry.CGHModelConvergence
import BryantSymmetry.BasisRicciBounds
import BryantSymmetry.BasisMetricBounds
import BryantSymmetry.CommonMetricSpatialJets

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.CheegerGromovCompactness
open BryantVerification.UpstreamAdapter BryantVerification.ParabolicLp
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

/-- Uniform bounds on the actual coefficients needed in the local system.
The connection derivative is the true Fréchet derivative. -/
def CommonGeometricSpatialBounds (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M)
    (α : M) (K : Set (Model 3)) (J : Set ℝ) : Prop :=
  ∃ A B D S : ℝ, 0 < A ∧ 0 < B ∧ 0 < D ∧ 0 < S ∧ ∀ᶠ n in atTop,
    ∀ t ∈ J, ∀ y ∈ K,
      (∀ i j, |localMetricMatrix (G n t) α y i j| ≤ A) ∧
      (∀ i j, |(localMetricMatrix (G n t) α y)⁻¹ i j| ≤ A) ∧
      ‖localConnectionForm (G n t) α y‖ ≤ B ∧
      (∀ v w : Model 3, ‖(fderiv ℝ (localConnectionForm (G n t) α) y v) w‖ ≤ D*‖v‖*‖w‖) ∧
      ‖localRicciEndomorphism (G n t) α y‖ ≤ S

/-- Smooth intrinsic convergence supplies the full common spatial package;
none of the coefficient bounds is an input certificate. -/
theorem common_geometric_spatial_bounds
    (R : SmoothRiemannianMetric (model 3) M) (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M)
    (g : ℝ → SmoothRiemannianMetric (model 3) M) {D : RealTimeInterval} (hg : MetricFamilySmoothOn D g)
    {J : Set ℝ} (hJreg : J ⊆ D.regular) (hJ : IsCompact J) (hJdiff : UniqueDiffOn ℝ J)
    (hconv : ∀ K : Set M, IsCompact K → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (α : M) {K : Set (Model 3)} (hK : IsCompact K) (hKt : K ⊆ (extChartAt (model 3) α).target) :
    CommonGeometricSpatialBounds G α K J := by
  obtain ⟨A,hA,hAj⟩ := eventually_bounded_metric_spatial_jets R G g hg hJreg hJ hconv α hK hKt 0
  obtain ⟨B,hB,hBj⟩ := normed_eventually_bounded_inverse_metric_entries R G g hg hJreg hJ hconv α hK hKt
  obtain ⟨C,hC,hCj⟩ := normed_eventually_bounded_connection_jets R G g hg hJreg hJ hconv α hK hKt hJdiff 0
  obtain ⟨E,hE,hEj⟩ := normed_eventually_bounded_connection_jets R G g hg hJreg hJ hconv α hK hKt hJdiff 1
  obtain ⟨S,hS,hSj⟩ := normed_eventually_bounded_Ricci_entries R G g hg hJreg hJ hconv α hK hKt
  have hD : 0 ≤ basisCoordBound := Finset.sum_nonneg fun _ _ => norm_nonneg _
  have hV : 0 ≤ basisValueBound := Finset.sum_nonneg fun _ _ => norm_nonneg _
  have hbil := basisBilinearBound_pos
  have hc : 0 < (Fintype.card (Fin (Module.finrank ℝ (Model 3))) : ℝ) := by norm_num [Model]
  let L : ℝ := (Fintype.card (Fin (Module.finrank ℝ (Model 3))) : ℝ)^2*basisMatrixBound^2
  have hL : 0 < L := mul_pos (sq_pos_of_pos hc) (sq_pos_of_pos basisMatrixBound_pos)
  refine ⟨L*(A+B),basisBilinearBound*C,basisBilinearBound*E,
    (1+basisCoordBound*basisValueBound)*(Fintype.card (Fin (Module.finrank ℝ (Model 3))) : ℝ)*B*S,
    by positivity,by positivity,by positivity,by positivity,?_⟩
  filter_upwards [hAj,hBj,hCj,hEj,hSj] with n hnA hnB hnC hnE hnS
  intro t ht y hy
  have hΓ (i j k : Fin (Module.finrank ℝ (Model 3))) : |chartChristoffel (G n t) α i j k y| ≤ C := by
    simpa only [iteratedFDeriv_zero_eq_comp,Function.comp_apply,LinearIsometryEquiv.norm_map,Real.norm_eq_abs]
      using hnC i j k t ht y hy
  have hΓd (i j k : Fin (Module.finrank ℝ (Model 3))) : ‖fderiv ℝ (chartChristoffel (G n t) α i j k) y‖ ≤ E := by
    simpa only [norm_iteratedFDeriv_one] using hnE i j k t ht y hy
  refine ⟨?_,?_,localConnectionForm_norm_of_native _ α (hKt hy) hC.le hΓ,
    localConnectionForm_derivative_bound_of_native _ α (hKt hy) hE.le hΓd,
    localRicciEndomorphism_norm_of_native _ α (hKt hy) hB.le hS.le
      (fun i j => hnB i j t ht y hy) (fun i j => hnS i j t ht y hy)⟩
  · intro i j
    have hh := localMetricMatrix_entry_bound_native (G n t) α y hA.le (by
      intro i j
      simpa only [iteratedFDeriv_zero_eq_comp,Function.comp_apply,LinearIsometryEquiv.norm_map,Real.norm_eq_abs]
        using hnA 0 le_rfl i j t ht y hy) i j
    exact hh.trans (mul_le_mul_of_nonneg_left (by linarith : A ≤ A+B) hL.le)
  · intro i j
    exact (localMetricMatrix_inverse_entry_bound_native (G n t) α (hKt hy) hB.le
      (fun i j => hnB i j t ht y hy) i j).trans
      (mul_le_mul_of_nonneg_left (by linarith : B ≤ A+B) hL.le)

end BryantVerification.VectorTransport
