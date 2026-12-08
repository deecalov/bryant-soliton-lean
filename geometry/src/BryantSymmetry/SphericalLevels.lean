import BryantSymmetry.SmallSphericalLevel

noncomputable section
open Set Bundle Manifold
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0
namespace BryantVerification.PotentialTopology
open DifferentialGeometry.Topology.Morse

theorem ordered_regular_level_homeomorph
    {m : ℕ} {H : Type*} [TopologicalSpace H] {M : Type*} [TopologicalSpace M]
    [ChartedSpace H M] {I : ModelWithCorners ℝ (MorseModel (m + 1)) H} [I.Boundaryless]
    [IsManifold I ∞ M] [T2Space M] [SigmaCompactSpace M]
    {F : M → ℝ} {p : M}
    (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hcompact : ∀ a, IsCompact {x | F x ≤ a})
    (hunique : ∀ x, IsCriticalPointAt I F x → x = p)
    {a b : ℝ} (hpa : F p < a) (hab : a ≤ b) :
    Nonempty ({x : M | F x = a} ≃ₜ {x : M | F x = b}) := by
  have hband : IsCompact (F ⁻¹' Icc a b) :=
    (hcompact b).of_isClosed_subset (isClosed_Icc.preimage hF.continuous) (fun _ hx => hx.2)
  have hreg : ∀ x ∈ F ⁻¹' Icc a b, ¬ IsCriticalPointAt I F x := by
    intro x hx hcrit
    have hxp := hunique x hcrit
    subst x
    exact (not_le_of_gt hpa) hx.1
  obtain ⟨v, hv, hsupp, hdfOn, hrate⟩ :=
    exists_unitSpeedVectorField_on_strip I F hF a b hband hreg
  exact ⟨levelSetTransportHomeomorph I F hF hab v hv hsupp hdfOn hrate⟩

theorem regular_level_homeomorph
    {m : ℕ} {H : Type*} [TopologicalSpace H] {M : Type*} [TopologicalSpace M]
    [ChartedSpace H M] {I : ModelWithCorners ℝ (MorseModel (m + 1)) H} [I.Boundaryless]
    [IsManifold I ∞ M] [T2Space M] [SigmaCompactSpace M]
    {F : M → ℝ} {p : M}
    (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hcompact : ∀ a, IsCompact {x | F x ≤ a})
    (hunique : ∀ x, IsCriticalPointAt I F x → x = p)
    {a b : ℝ} (hpa : F p < a) (hpb : F p < b) :
    Nonempty ({x : M | F x = a} ≃ₜ {x : M | F x = b}) := by
  by_cases hab : a ≤ b
  · exact ordered_regular_level_homeomorph hF hcompact hunique hpa hab
  · obtain ⟨e⟩ := ordered_regular_level_homeomorph hF hcompact hunique hpb (le_of_not_ge hab)
    exact ⟨e.symm⟩

end BryantVerification.PotentialTopology

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.PotentialTopology
open DifferentialGeometry.Topology.Morse
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

theorem steady_spherical_potential_levels (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, IsCriticalPointAt (model 3) (paperPotential f) p ∧
      (∀ q, q ≠ p → paperPotential f p < paperPotential f q) ∧
      (∀ q, IsCriticalPointAt (model 3) (paperPotential f) q → q = p) ∧
      ∀ c : ℝ, paperPotential f p < c →
        IsCompact {x : M | paperPotential f x = c} ∧
        (∀ x, paperPotential f x = c → ¬ IsCriticalPointAt (model 3) (paperPotential f) x) ∧
        Nonempty (Metric.sphere (0 : EuclideanSpace ℝ (Fin 3)) 1 ≃ₜ
          {x : M | paperPotential f x = c}) := by
  classical
  obtain ⟨p, hpcrit, hpmin, hpunique⟩ := steady_unique_potential_minimum h
  have hnd : IsNondegenerateCriticalPointAt (model 3) (paperPotential f) p :=
    positive_hessian_nondegenerate g (paperPotential f) p hpcrit
      (fun v hv => steady_paperPotential_hessian_positive h p v hv)
  obtain ⟨b, hpb, eb⟩ := exists_small_spherical_level (n := 3) (I := model 3)
    (F := (paperPotential f : M → ℝ)) (p := p)
    (paperPotential f).contMDiff (steady_potential_sublevel_compact h) hnd hpmin
  refine ⟨p, hpcrit, hpmin, hpunique, ?_⟩
  intro c hpc
  have hcompact : IsCompact {x : M | paperPotential f x = c} :=
    (steady_potential_sublevel_compact h c).of_isClosed_subset
      (isClosed_singleton.preimage (paperPotential f).contMDiff.continuous)
      (fun _ hx => hx.le)
  have hreg : ∀ x, paperPotential f x = c →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x := by
    intro x hx hcrit
    have heq := hpunique x hcrit
    subst x
    linarith
  obtain ⟨ec⟩ := regular_level_homeomorph (m := 2) (I := model 3)
    (F := (paperPotential f : M → ℝ)) (p := p) (paperPotential f).contMDiff
    (steady_potential_sublevel_compact h) hpunique hpb hpc
  obtain ⟨eb⟩ := eb
  exact ⟨hcompact, hreg, ⟨eb.trans ec⟩⟩

end BryantVerification.Symmetry

