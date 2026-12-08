import BryantVerification.CoordinateGeodesicLocalVariation
import BryantVerification.RadialRiemannianGeodesic

/-! # Intrinsic first variation in actual Riemannian charts -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold GeodesicVariation
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

noncomputable def variationTimeVelocity (F : ℝ × ℝ → M) (s t : ℝ) :
    TangentSpace 𝓘(ℝ, Fin N → ℝ) (F (s, t)) :=
  mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) (fun r => F (s, r)) t 1

noncomputable def variationParameterVelocity (F : ℝ × ℝ → M) (s t : ℝ) :
    TangentSpace 𝓘(ℝ, Fin N → ℝ) (F (s, t)) :=
  mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) (fun r => F (r, t)) s 1

noncomputable def intrinsicVariationPairing (F : ℝ × ℝ → M) (t : ℝ) : ℝ :=
  inner ℝ (variationTimeVelocity (N := N) F 0 t) (variationParameterVelocity F 0 t)

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem variation_chart_contDiffAt {F : ℝ × ℝ → M}
    (hF : ContMDiff 𝓘(ℝ, ℝ × ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ F) (p : M) {s t : ℝ}
    (hp : F (s, t) ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) :
    ContDiffAt ℝ ∞ (fun z => extChartAt 𝓘(ℝ, Fin N → ℝ) p (F z)) (s, t) :=
  ((contMDiffAt_extChartAt' (by simpa only [extChartAt_source] using hp)).comp
    (s, t) (hF (s, t))).contDiffAt

omit [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
  (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem variation_chart_metric_pairing {F : ℝ × ℝ → M}
    (hF : ContMDiff 𝓘(ℝ, ℝ × ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ F) (p : M) {s t : ℝ}
    (hp : F (s, t) ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) :
    tensorEvaluation (riemannianChartMetric p (extChartAt 𝓘(ℝ, Fin N → ℝ) p (F (s, t))))
      (timePartial (fun z => extChartAt 𝓘(ℝ, Fin N → ℝ) p (F z)) (s, t))
      (parameterPartial (fun z => extChartAt 𝓘(ℝ, Fin N → ℝ) p (F z)) (s, t)) =
      inner ℝ (variationTimeVelocity (N := N) F s t) (variationParameterVelocity F s t) := by
  have hc := variation_chart_contDiffAt hF p hp
  have htime : MDifferentiableAt 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) (fun r => F (s, r)) t :=
    (hF.comp (contDiff_const.prodMk contDiff_id).contMDiff).mdifferentiable (by simp) t
  have hparam : MDifferentiableAt 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) (fun r => F (r, t)) s :=
    (hF.comp (contDiff_id.prodMk contDiff_const).contMDiff).mdifferentiable (by simp) s
  rw [riemannianChartMetric_inner_lifts p ((extChartAt _ p).map_source hp),
    (extChartAt _ p).left_inv hp,
    coordinateTangentLift_of_curve_derivative p hp htime (hasDerivAt_time_slice_local hc),
    coordinateTangentLift_of_curve_derivative p hp hparam (hasDerivAt_parameter_slice_local hc)]
  rfl

omit [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
  (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem variation_chart_energy {F : ℝ × ℝ → M}
    (hF : ContMDiff 𝓘(ℝ, ℝ × ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ F) (p : M) {s t : ℝ}
    (hp : F (s, t) ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) :
    tensorEvaluation (riemannianChartMetric p (extChartAt 𝓘(ℝ, Fin N → ℝ) p (F (s, t))))
      (timePartial (fun z => extChartAt 𝓘(ℝ, Fin N → ℝ) p (F z)) (s, t))
      (timePartial (fun z => extChartAt 𝓘(ℝ, Fin N → ℝ) p (F z)) (s, t)) =
      ‖variationTimeVelocity (N := N) F s t‖ ^ 2 := by
  have hc := variation_chart_contDiffAt hF p hp
  have htime : MDifferentiableAt 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) (fun r => F (s, r)) t :=
    (hF.comp (contDiff_const.prodMk contDiff_id).contMDiff).mdifferentiable (by simp) t
  rw [riemannianChartMetric_energy p ((extChartAt _ p).map_source hp),
    (extChartAt _ p).left_inv hp,
    coordinateTangentLift_of_curve_derivative p hp htime (hasDerivAt_time_slice_local hc)]
  rfl

theorem intrinsic_variation_pairing_hasDerivAt {F : ℝ × ℝ → M}
    (hF : ContMDiff 𝓘(ℝ, ℝ × ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ F)
    (hgeo : ∀ s, IsRiemannianGeodesicOn (N := N) (fun r => F (s, r)) univ)
    {t C : ℝ} (henergy : HasDerivAt (fun s => ‖variationTimeVelocity (N := N) F s t‖ ^ 2) C 0) :
    HasDerivAt (intrinsicVariationPairing (N := N) F) (C / 2) t := by
  let p := F (0, t)
  let c := extChartAt 𝓘(ℝ, Fin N → ℝ) p
  let f := fun z => c (F z)
  have hp : F (0, t) ∈ c.source := mem_extChartAt_source p
  have hc := variation_chart_contDiffAt hF p hp
  have htimecont : ContinuousAt (fun r => F (0, r)) t :=
    (hF.comp (contDiff_const.prodMk contDiff_id).contMDiff).continuous.continuousAt
  have hparamcont : ContinuousAt (fun s => F (s, t)) 0 :=
    (hF.comp (contDiff_id.prodMk contDiff_const).contMDiff).continuous.continuousAt
  have htimeNear := htimecont.eventually ((isOpen_extChartAt_source p).mem_nhds hp)
  have hparamNear := hparamcont.eventually ((isOpen_extChartAt_source p).mem_nhds hp)
  have hvel : (fun r => timePartial f (0, r)) =ᶠ[𝓝 t] deriv (fun r => c (F (0, r))) := by
    filter_upwards [htimeNear] with r hr
    exact (hasDerivAt_time_slice_local (variation_chart_contDiffAt hF p hr)).deriv.symm
  have hODE := (hgeo 0).coordinate_derivatives (mem_univ t) p hp
  have hacc : HasDerivAt (fun r => timePartial f (0, r))
      (geodesicAcceleration (riemannianChartMetric p) (riemannianChartInverse p)
        (f (0, t)) (timePartial f (0, t))) t := by
    rw [hvel.eq_of_nhds]
    exact hODE.2.congr_of_eventuallyEq hvel
  have he : HasDerivAt (fun s => tensorEvaluation (riemannianChartMetric p (f (s, t)))
      (timePartial f (s, t)) (timePartial f (s, t))) C 0 := by
    apply henergy.congr_of_eventuallyEq
    filter_upwards [hparamNear] with s hs
    exact variation_chart_energy hF p hs
  have hd := hasDerivAt_gauss_pairing_local (riemannianChartMetric_symm p) hc
    (fun i j => (riemannianChartMetric_contDiffAt p (c.map_source hp) i j).differentiableAt (by simp))
    (riemannianChartInverse_symm p (c.map_source hp))
    (riemannianChartInverse_identity p (c.map_source hp)) hacc he
  apply hd.congr_of_eventuallyEq
  filter_upwards [htimeNear] with r hr
  exact (variation_chart_metric_pairing hF p hr).symm

end BryantVerification.GlobalRadialChart
