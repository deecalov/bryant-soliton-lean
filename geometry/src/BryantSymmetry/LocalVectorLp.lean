import BryantSymmetry.LocalVectorInterior

noncomputable section
open MeasureTheory Set Filter LineDeriv
open scoped Topology ContDiff LineDeriv
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

/-- Local smoothness gives actual finite L6 derivative norms on the smaller
cylinder; the real-valued lpNorm in the interior estimate is never used on
a non-L6 derivative. No global extension is assumed. -/
theorem local_smooth_memLp {R s : ℝ} (hR : 0 ≤ R) (hRs : R < s)
    (u : ST3 → ℂ) (hu : ContDiffOn ℝ ∞ u (parabolicCylinder s)) :
    MemLp ((parabolicCylinder R).indicator u) 6 volume ∧
      MemLp ((parabolicCylinder R).indicator (rawHeatTime u)) 6 volume ∧
      (∀ v, MemLp ((parabolicCylinder R).indicator (rawHeatFirst v u)) 6 volume) ∧
      (∀ v w, MemLp ((parabolicCylinder R).indicator (rawHeatSecond v w u)) 6 volume) := by
  let f := localSchwartzExtension hR hRs u hu
  have hev (z : ST3) (hz : z ∈ parabolicCylinder R) : (f : ST3 → ℂ) =ᶠ[𝓝 z] u :=
    localSchwartzExtension_eventuallyEq hR hRs u hu hz
  have h0 : (parabolicCylinder R).indicator u = (parabolicCylinder R).indicator (f : ST3 → ℂ) :=
    indicator_congr (fun z hz => (hev z hz).eq_of_nhds.symm)
  have ht : (parabolicCylinder R).indicator (rawHeatTime u) =
      (parabolicCylinder R).indicator (heatTimeSchwartz f) := by
    apply indicator_congr
    intro z hz
    rw [← rawHeatTime_schwartz]
    unfold rawHeatTime
    rw [(hev z hz).fderiv_eq]
  have h1 (v : E3) : (parabolicCylinder R).indicator (rawHeatFirst v u) =
      (parabolicCylinder R).indicator (∂_{heatSpaceDirection v} f : SchwartzMap ST3 ℂ) := by
    apply indicator_congr
    intro z hz
    rw [← rawHeatFirst_schwartz]
    exact rawHeatFirst_congr (hev z hz).symm v
  have h2 (v w : E3) : (parabolicCylinder R).indicator (rawHeatSecond v w u) =
      (parabolicCylinder R).indicator (spaceSecondSchwartz v w f) := by
    apply indicator_congr
    intro z hz
    rw [← rawHeatSecond_schwartz]
    exact rawHeatSecond_congr (hev z hz).symm v w
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [h0]; exact (f.memLp 6 volume).indicator (parabolicCylinder_open R).measurableSet
  · rw [ht]; exact ((heatTimeSchwartz f).memLp 6 volume).indicator (parabolicCylinder_open R).measurableSet
  · intro v
    rw [h1]
    exact ((∂_{heatSpaceDirection v} f : SchwartzMap ST3 ℂ).memLp 6 volume).indicator (parabolicCylinder_open R).measurableSet
  · intro v w
    rw [h2]
    exact ((spaceSecondSchwartz v w f).memLp 6 volume).indicator (parabolicCylinder_open R).measurableSet

end BryantVerification.ParabolicLp
