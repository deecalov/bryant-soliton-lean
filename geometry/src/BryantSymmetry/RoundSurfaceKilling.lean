import BryantSymmetry.SphereKillingFields
import BryantSymmetry.VectorPullbackGeometry
import BryantSymmetry.SphericalLevels
import BryantSymmetry.RegularLevelMetric
import DifferentialGeometry.Geometry.Metric.Sphere.Quotient.SimplyConnectedSpaceForm
import DifferentialGeometry.Topology.FundamentalGroup.Sphere

/-!
# Killing fields of a metric of curvature one on the levels

Section 3 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) chooses three Killing
fields `Ū_1, Ū_2, Ū_3` of the limit metric `γ̄` of curvature one on the two-sphere with
`Σ_a Ū_a ⊗ Ū_a` a multiple of the inverse metric (identity (11)).  This module proves:

* on any compact simply connected surface (any model space of dimension two) a metric of
  sectional curvature one has three Killing fields `U_k` with
  `Σ_k γ(U_k, v) γ(U_k, w) = γ(v, w)` (`killing_frame_of_curvature_one`): the library gives an
  isometry `Φ` onto the round unit sphere
  (`exists_isometry_round_sphere_of_constant_positive_sectional_curvature`), and the rotation
  fields of the sphere (Part 55) are pulled back by `Φ`; they stay Killing by the naturality of
  the Levi-Civita connection under diffeomorphisms between different manifolds
  (`pullbackVector_covariance`) and Cartan's formula, and the frame identity is transported by
  the isometry;
* the levels `{F = c}` of the potential of a steady noncollapsed soliton above its minimum are
  compact and simply connected (they are homeomorphic to the two-sphere, accepted
  `steady_spherical_potential_levels`), so every metric of curvature one on such a level has
  these fields (`steady_level_killing_frame`).
-/

noncomputable section
open Bundle Manifold Set Metric
open scoped Manifold ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.SphereKilling
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.Topology.Morse
open BryantVerification.VectorTransport
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section General
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {S : Type*} [TopologicalSpace S] [ChartedSpace H S] [IsManifold I ∞ S] [T2Space S]

private local instance factFinrankThree :
    Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin (2 + 1))) = 2 + 1) := ⟨by simp⟩

/-- The rotation fields of the round unit two-sphere as smooth sections. -/
def sphereRotation (k : Fin 3) :
    VectorSection (𝓡 2) (sphere (0 : EuclideanSpace ℝ (Fin (2 + 1))) 1) :=
  ⟨fun y => rotationField (n := 2) (axisRotation (EuclideanSpace.basisFun (Fin 3) ℝ) k) y,
    rotationField_smooth (axisRotation (EuclideanSpace.basisFun (Fin 3) ℝ) k)⟩

/-- **Killing fields of a metric of curvature one** on a compact simply connected surface, with
the frame identity `Σ_k γ(U_k, v) γ(U_k, w) = γ(v, w)`. -/
theorem killing_frame_of_curvature_one [CompactSpace S] [SimplyConnectedSpace S]
    (hdim : Module.finrank ℝ E = 2) (γ : SmoothRiemannianMetric I S)
    (hsec : ∀ x : S, ∀ X Y : TangentSpace I x,
      metricRm04StandardAt (I := I) (M := S) γ x X Y Y X =
        1 * (γ.inner x X X * γ.inner x Y Y - γ.inner x X Y * γ.inner x X Y)) :
    ∃ U : Fin 3 → VectorSection I S,
      (∀ k x (v w : TangentSpace I x), lieDerivMetric γ (U k) x v w = 0) ∧
      ∀ x (v w : TangentSpace I x),
        ∑ k, γ.inner x (U k x) v * γ.inner x (U k x) w = γ.inner x v w := by
  obtain ⟨Φ, hΦ⟩ := exists_isometry_round_sphere_of_constant_positive_sectional_curvature
    (I := I) (M := S) (by norm_num : 1 < 2) hdim γ 1 one_pos hsec
  have hγ : Diffeomorph.pullbackMetricCross
      (roundMetric (E := EuclideanSpace ℝ (Fin (2 + 1))) (n := 2)) Φ = γ := by
    apply SmoothRiemannianMetric.ext_inner
    intro x v w
    rw [Diffeomorph.pullbackMetricCross_inner, hΦ, one_mul]
  refine ⟨fun k => pullbackVector Φ (sphereRotation k), fun k x v w => ?_, fun x v w => ?_⟩
  · rw [← hγ, cartan_formula_for_lie_deriv_metric, Diffeomorph.pullbackMetricCross_inner,
      Diffeomorph.pullbackMetricCross_inner, pullbackVector_covariance,
      pullbackVector_covariance]
    have hk := sphere_rotation_killing (EuclideanSpace.basisFun (Fin 3) ℝ) k (Φ x)
      (mfderiv I (𝓡 2) Φ x v) (mfderiv I (𝓡 2) Φ x w)
    rw [cartan_formula_for_lie_deriv_metric] at hk
    exact hk
  · rw [← hγ]
    simp only [Diffeomorph.pullbackMetricCross_inner, pullbackVector_transport]
    exact sphere_rotation_frame (EuclideanSpace.basisFun (Fin 3) ℝ) (Φ x)
      (mfderiv I (𝓡 2) Φ x v) (mfderiv I (𝓡 2) Φ x w)

end General

/-- The unit two-sphere is simply connected. -/
theorem sphere_two_simplyConnected :
    SimplyConnectedSpace (sphere (0 : EuclideanSpace ℝ (Fin 3)) 1) := by
  have hv : ‖(EuclideanSpace.single (0 : Fin 3) (1 : ℝ))‖ = 1 := by simp
  apply DifferentialGeometry.Topology.simplyConnectedSpace_sphere_of_orthogonal_rank_gt_one _ hv
  have : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2 + 1) := ⟨by simp⟩
  have hne : (EuclideanSpace.single (0 : Fin 3) (1 : ℝ)) ≠ 0 := by
    intro h0
    rw [h0, norm_zero] at hv
    exact zero_ne_one hv
  have hf := Submodule.finrank_orthogonal_span_singleton (𝕜 := ℝ) (n := 2) hne
  rw [← Module.finrank_eq_rank, hf]
  norm_num

section Soliton
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- The levels of the potential above its minimum are compact, regular and simply connected. -/
theorem steady_level_compact_simplyConnected (h : SteadyNoncollapsed3 g f kappa) :
    ∃ a₀ : ℝ, ∀ c : ℝ, a₀ < c →
      (∀ z : M, paperPotential f z = c → ¬ IsCriticalPointAt (model 3) (paperPotential f) z) ∧
      CompactSpace (LevelSetSpace (paperPotential f) c) ∧
      SimplyConnectedSpace (LevelSetSpace (paperPotential f) c) := by
  obtain ⟨p, -, -, -, hlev⟩ := steady_spherical_potential_levels h
  refine ⟨paperPotential f p, fun c hc => ?_⟩
  obtain ⟨hK, hreg, ⟨e⟩⟩ := hlev c hc
  refine ⟨hreg, isCompact_iff_compactSpace.mp hK, ?_⟩
  have := sphere_two_simplyConnected
  exact (e.toHomotopyEquiv.simplyConnectedSpace_iff).mp inferInstance

/-- **Killing fields of a metric of curvature one on a level of the potential.** -/
theorem steady_level_killing_frame (h : SteadyNoncollapsed3 g f kappa) :
    ∃ a₀ : ℝ, ∀ c : ℝ, a₀ < c →
      ∀ hreg : ∀ z : M, paperPotential f z = c →
          ¬ IsCriticalPointAt (model 3) (paperPotential f) z,
      letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
        (paperPotential f).contMDiff hreg
      letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
        (paperPotential f).contMDiff hreg
      ∀ γ : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) c),
        (∀ x : LevelSetSpace (paperPotential f) c,
          ∀ X Y : TangentSpace 𝓘(ℝ, MorseModel 2) x,
            metricRm04StandardAt γ x X Y Y X =
              1 * (γ.inner x X X * γ.inner x Y Y - γ.inner x X Y * γ.inner x X Y)) →
        ∃ U : Fin 3 → VectorSection 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) c),
          (∀ k x (v w : TangentSpace 𝓘(ℝ, MorseModel 2) x),
            lieDerivMetric γ (U k) x v w = 0) ∧
          ∀ x (v w : TangentSpace 𝓘(ℝ, MorseModel 2) x),
            ∑ k, γ.inner x (U k x) v * γ.inner x (U k x) w = γ.inner x v w := by
  obtain ⟨a₀, ha₀⟩ := steady_level_compact_simplyConnected h
  refine ⟨a₀, fun c hc hreg => ?_⟩
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  obtain ⟨-, hK, hS⟩ := ha₀ c hc
  intro γ hsec
  exact killing_frame_of_curvature_one (by simp [MorseModel]) γ hsec

end Soliton

end BryantVerification.SphereKilling
