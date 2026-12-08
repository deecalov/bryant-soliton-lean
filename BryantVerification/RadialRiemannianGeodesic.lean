import BryantVerification.RadialRiemannianChartEnergy
import BryantVerification.RadialGeodesicEndpoint

/-! # Intrinsic speed conservation from the actual chart geodesic equations

`IsRiemannianGeodesicOn` spells out the affine Levi-Civita equations in the
atlas of the given manifold. It supplies neither energy conservation, a
speed bound, an endpoint, nor a complete normal family.
-/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle ENNReal NNReal

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

def IsRiemannianGeodesicOn (γ : ℝ → M) (U : Set ℝ) : Prop :=
  ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) 1 γ U ∧
  ∀ t ∈ U, ∀ p : M, γ t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source →
    ∃ a b : ℝ, a < t ∧ t < b ∧ Ioo a b ⊆ U ∧
      ∃ velocity : ℝ → (Fin N → ℝ), ∀ s ∈ Ioo a b,
        γ s ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source ∧
        HasDerivAt (fun r => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ r)) (velocity s) s ∧
        HasDerivAt velocity
          (geodesicAcceleration (riemannianChartMetric p) (riemannianChartInverse p)
            (extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ s)) (velocity s)) s

theorem IsRiemannianGeodesicOn.hasDerivAt_speed_sq_zero
    {γ : ℝ → M} {U : Set ℝ} (h : IsRiemannianGeodesicOn (N := N) γ U)
    (hU : IsOpen U) {t : ℝ} (ht : t ∈ U) :
    HasDerivAt (fun s => ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ s 1‖ ^ 2) 0 t := by
  let p := γ t
  obtain ⟨a, b, hat, htb, hab, velocity, hv⟩ :=
    h.2 t ht p (mem_extChartAt_source p)
  have ht' : t ∈ Ioo a b := ⟨hat, htb⟩
  have hc := (extChartAt 𝓘(ℝ, Fin N → ℝ) p).map_source (hv t ht').1
  have hd := hasDerivAt_geodesic_energy_zero
    (riemannianChartMetric_symm p) (riemannianChartInverse_symm p hc)
    (riemannianChartInverse_identity p hc)
    (fun i j => (riemannianChartMetric_contDiffAt p hc i j).differentiableAt (by simp))
    (hv t ht').2.1 (hv t ht').2.2
  apply hd.congr_of_eventuallyEq
  filter_upwards [isOpen_Ioo.mem_nhds ht'] with s hs
  have hsγ := (h.1 s (hab hs)).contMDiffAt (hU.mem_nhds (hab hs))
    |>.mdifferentiableAt (by simp)
  exact (riemannianChartMetric_curve_energy p (hv s hs).1 hsγ (hv s hs).2.1).symm

theorem IsRiemannianGeodesicOn.speed_sq_constant
    {γ : ℝ → M} {U : Set ℝ} (h : IsRiemannianGeodesicOn (N := N) γ U)
    (hU : IsOpen U) (hconnected : IsPreconnected U) {s t : ℝ}
    (hs : s ∈ U) (ht : t ∈ U) :
    ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ s 1‖ ^ 2 =
      ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t 1‖ ^ 2 := by
  have hd := fun (r : ℝ) (hr : r ∈ U) => h.hasDerivAt_speed_sq_zero hU hr
  exact hU.is_const_of_deriv_eq_zero hconnected
    (fun r hr => (hd r hr).differentiableAt.differentiableWithinAt)
    (fun r hr => (hd r hr).deriv) hs ht

theorem IsRiemannianGeodesicOn.speed_constant
    {γ : ℝ → M} {U : Set ℝ} (h : IsRiemannianGeodesicOn (N := N) γ U)
    (hU : IsOpen U) (hconnected : IsPreconnected U) {s t : ℝ}
    (hs : s ∈ U) (ht : t ∈ U) :
    ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ s 1‖ =
      ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t 1‖ := by
  have heq := h.speed_sq_constant hU hconnected hs ht
  nlinarith [norm_nonneg (mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ s 1),
    norm_nonneg (mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t 1)]

omit [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
  (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem IsRiemannianGeodesicOn.coordinate_derivatives
    {γ : ℝ → M} {U : Set ℝ} (h : IsRiemannianGeodesicOn (N := N) γ U)
    {t : ℝ} (ht : t ∈ U) (p : M)
    (hp : γ t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) :
    HasDerivAt (fun r => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ r))
      (deriv (fun r => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ r)) t) t ∧
    HasDerivAt (deriv (fun r => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ r)))
      (geodesicAcceleration (riemannianChartMetric p) (riemannianChartInverse p)
        (extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ t))
        (deriv (fun r => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ r)) t)) t := by
  obtain ⟨a, b, hat, htb, _, velocity, hv⟩ := h.2 t ht p hp
  have ht' : t ∈ Ioo a b := ⟨hat, htb⟩
  have heq : (deriv (fun r => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ r))) =ᶠ[𝓝 t] velocity := by
    filter_upwards [isOpen_Ioo.mem_nhds ht'] with s hs
    exact (hv s hs).2.1.deriv
  refine ⟨?_, ?_⟩
  · simpa only [(hv t ht').2.1.deriv] using (hv t ht').2.1
  · rw [(hv t ht').2.1.deriv]
    exact (hv t ht').2.2.congr_of_eventuallyEq heq

end BryantVerification.GlobalRadialChart
