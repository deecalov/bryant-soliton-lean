import BryantSymmetry.Pointed
import DifferentialGeometry.Geometry.Operator.Laplacian.Minimum
import DifferentialGeometry.Geometry.Operator.Laplacian.LeviCivitaIdentification

/-! Noncompactness is a conclusion of the original nonsymmetric class. -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

theorem steady_noncompact {kappa : ℝ} (h : SteadyNoncollapsed3 g f kappa) : NoncompactSpace M := by
  let : ConnectedSpace M := h.connected
  constructor
  intro hcompact
  obtain ⟨x, _, hmin⟩ := hcompact.exists_isMinOn Set.univ_nonempty f.contMDiff.continuous.continuousOn
  have hlocal : IsLocalMin (f : M → ℝ) x := hmin.isLocalMin (by simp)
  have hgrad : MDifferentiableAt (model 3) ((model 3).prod (model 3))
      (fun y : M => (⟨y, gradientFun g f y⟩ : TangentBundle (model 3) M)) x :=
    (gradFun_contMDiff_total_section g f.contMDiff).mdifferentiableAt (by decide)
  have hΔ := laplacian_nonneg_at_spatial_min_of_metricCompatible (LeviCivita g) g
    (LeviCivita_isMetricCompatible g) hlocal
    (f.contMDiff.mdifferentiableAt (by decide))
    (Filter.Eventually.of_forall (fun y => f.contMDiff.mdifferentiableAt (by decide))) hgrad
  rw [laplacian_levi_eq g f.contMDiff x] at hΔ
  change 0 ≤ ΔG g f x at hΔ
  have htrace := gradientRicciSoliton_trace h.steady x
  have hpos := steady_scalar_positive h x
  simp only [mul_zero, zero_div] at htrace
  linarith

end BryantVerification.Symmetry
