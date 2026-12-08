import BryantSymmetry.SphericalLevels

noncomputable section
open Set Filter Manifold
open scoped Manifold Topology ContDiff
namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter
open DifferentialGeometry.Topology.Morse

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

theorem steady_nonempty_regular_potential_level_sphere
    (h : SteadyNoncollapsed3 g f kappa) (c : ℝ)
    (hne : ∃ x : M, paperPotential f x = c)
    (hreg : ∀ x, paperPotential f x = c → ¬ IsCriticalPointAt (model 3) (paperPotential f) x) :
    IsCompact {x : M | paperPotential f x = c} ∧
      Nonempty (Metric.sphere (0 : EuclideanSpace ℝ (Fin 3)) 1 ≃ₜ
        {x : M | paperPotential f x = c}) := by
  obtain ⟨p, hpcrit, hpmin, _hunique, hlevels⟩ := steady_spherical_potential_levels h
  obtain ⟨x, hx⟩ := hne
  have hxp : x ≠ p := by
    intro heq
    subst x
    exact hreg p hx hpcrit
  have hpc : paperPotential f p < c := hx ▸ hpmin x hxp
  exact ⟨(hlevels c hpc).1, (hlevels c hpc).2.2⟩

theorem steady_potential_geometry (h : SteadyNoncollapsed3 g f kappa) :
    (∀ p : M, ∀ ε : ℝ, 0 < ε → ∃ D : ℝ, 0 < D ∧ ∀ x : M,
      D ≤ (riemannianEDistOf g p x).toReal → metricScalarAt g x ≤ ε) ∧
    IsProperMap (paperPotential f : M → ℝ) ∧
    ∃ p : M, IsCriticalPointAt (model 3) (paperPotential f) p ∧
      (∀ q, q ≠ p → paperPotential f p < paperPotential f q) ∧
      (∀ q, IsCriticalPointAt (model 3) (paperPotential f) q → q = p) ∧
      ∀ c : ℝ, paperPotential f p < c →
        IsCompact {x : M | paperPotential f x = c} ∧
        (∀ x, paperPotential f x = c → ¬ IsCriticalPointAt (model 3) (paperPotential f) x) ∧
        Nonempty (Metric.sphere (0 : EuclideanSpace ℝ (Fin 3)) 1 ≃ₜ
          {x : M | paperPotential f x = c}) := by
  exact ⟨fun p ε hε => steady_scalar_decay h p ε hε,
    steady_potential_isProperMap h, steady_spherical_potential_levels h⟩

end BryantVerification.Symmetry

