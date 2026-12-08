import BryantSymmetry.HeatVectorInteriorEstimate

noncomputable section
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

theorem local_cutoff_smooth (η : SchwartzMap ST3 ℂ) (u : ST3 → ℂ) (Ω : Set ST3)
    (hΩ : IsOpen Ω) (hs : tsupport η ⊆ Ω) (hu : ContDiffOn ℝ ∞ u Ω) :
    ContDiff ℝ ∞ (fun z => η z*u z) := by
  apply contDiff_iff_contDiffAt.mpr
  intro z
  by_cases hz : z ∈ tsupport η
  · exact (η.smooth (⊤ : ℕ∞)).contDiffAt.mul (hu.contDiffAt (hΩ.mem_nhds (hs hz)))
  · have he : (fun x => η x*u x) =ᶠ[𝓝 z] (fun _ => 0) := by
      filter_upwards [(isClosed_tsupport η).isOpen_compl.mem_nhds hz] with x hx
      have hη0 : η x = 0 := by
        by_contra hn
        exact hx (subset_tsupport η (Function.mem_support.mpr hn))
      rw [hη0, zero_mul]
    exact contDiffAt_const.congr_of_eventuallyEq he

theorem parabolicComplexCutoff_compact {R s : ℝ} (hR : 0 ≤ R) (hRs : R < s) :
    HasCompactSupport (parabolicComplexCutoff (V := E3) R s hR hRs) := by
  apply (closedParabolicCylinder_compact (V := E3) s).of_isClosed_subset (isClosed_tsupport _)
  intro z hz
  have hh := parabolicComplexCutoff_support hR hRs hz
  change z.fst ∈ Icc (-s^2) (s^2) ∧ z.snd ∈ Metric.closedBall (0:E3) s
  exact ⟨abs_le.mp hh.1.le, by simpa only [Metric.mem_closedBall, dist_zero_right] using hh.2.le⟩

def localSchwartzExtension {R s : ℝ} (hR : 0 ≤ R) (hRs : R < s)
    (u : ST3 → ℂ) (hu : ContDiffOn ℝ ∞ u (parabolicCylinder s)) : SchwartzMap ST3 ℂ :=
  (parabolicComplexCutoff_compact hR hRs).mul_right.toSchwartzMap
    (local_cutoff_smooth (parabolicComplexCutoff R s hR hRs) u (parabolicCylinder s)
      (parabolicCylinder_open s) (parabolicComplexCutoff_support hR hRs) hu)

theorem localSchwartzExtension_eq {R s : ℝ} (hR : 0 ≤ R) (hRs : R < s)
    (u : ST3 → ℂ) (hu : ContDiffOn ℝ ∞ u (parabolicCylinder s)) {z : ST3}
    (hz : z ∈ parabolicCylinder R) : localSchwartzExtension hR hRs u hu z = u z := by
  change parabolicComplexCutoff R s hR hRs z*u z = u z
  rw [parabolicComplexCutoff_one hR hRs hz, one_mul]

theorem localSchwartzExtension_eventuallyEq {R s : ℝ} (hR : 0 ≤ R) (hRs : R < s)
    (u : ST3 → ℂ) (hu : ContDiffOn ℝ ∞ u (parabolicCylinder s)) {z : ST3}
    (hz : z ∈ parabolicCylinder R) :
    (localSchwartzExtension hR hRs u hu : ST3 → ℂ) =ᶠ[𝓝 z] u := by
  filter_upwards [(parabolicCylinder_open R).mem_nhds hz] with x hx
  exact localSchwartzExtension_eq hR hRs u hu hx

end BryantVerification.ParabolicLp
