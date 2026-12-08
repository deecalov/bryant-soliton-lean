import BryantSymmetry.RawHeatNorms

noncomputable section
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

theorem local_vector_interior_Wsix (S : HeatSystemCoefficients) (u q : Fin 3 → ST3 → ℂ)
    {s r : ℝ} (hs : S.radius < s) (hu : ∀ k, ContDiffOn ℝ ∞ (u k) (parabolicCylinder s))
    (hq : ∀ k, MemLp ((parabolicCylinder S.radius).indicator (q k)) 6 volume)
    (hpde : ∀ k z, z ∈ parabolicCylinder S.radius →
      rawHeatSystemOperator S.frame S.principal S.first S.zeroth u k z = q k z)
    (hr : 0 ≤ r) (hrR : r < S.radius) :
    (S.radius-r)^2*(rawSystemT u (parabolicCylinder r)+rawSystemH S.frame u (parabolicCylinder r))+
      (S.radius-r)*rawSystemG S.frame u (parabolicCylinder r)+heatSystemValueNorm u (parabolicCylinder r) ≤
      S.boundConstant*(heatSystemValueNorm u (parabolicCylinder S.radius)+
        (S.radius-r)^2*heatSystemValueNorm q (parabolicCylinder S.radius)) := by
  let f : Fin 3 → SchwartzMap ST3 ℂ := fun k => localSchwartzExtension S.radius_pos.le hs (u k) (hu k)
  have he (k : Fin 3) (z : ST3) (hz : z ∈ parabolicCylinder S.radius) : f k z = u k z :=
    localSchwartzExtension_eq S.radius_pos.le hs (u k) (hu k) hz
  have hev (k : Fin 3) (z : ST3) (hz : z ∈ parabolicCylinder S.radius) : (f k : ST3 → ℂ) =ᶠ[𝓝 z] u k :=
    localSchwartzExtension_eventuallyEq S.radius_pos.le hs (u k) (hu k) hz
  have hpf : ∀ k z, z ∈ parabolicCylinder S.radius →
      heatSystemOperator S.frame S.principal S.first S.zeroth f k z = q k z := by
    intro k z hz
    rw [← rawHeatSystemOperator_schwartz]
    exact (rawHeatSystemOperator_congr S.frame S.principal S.first S.zeroth (fun l => hev l z hz) k).trans (hpde k z hz)
  have hsub := parabolicCylinder_mono (V := E3) hr hrR.le
  have hnr := rawSystemNorms_congr S.frame (fun k => f k) u (parabolicCylinder r)
    (parabolicCylinder_open r) (fun k z hz => he k z (hsub hz))
  have hnR := rawSystemNorms_congr S.frame (fun k => f k) u (parabolicCylinder S.radius)
    (parabolicCylinder_open S.radius) he
  have hh := S.interior_Wsix f q hq hpf hr hrR
  change (S.radius-r)^2*(heatSystemTimeNorm f (parabolicCylinder r)+heatSystemSecondNorm S.frame f (parabolicCylinder r))+
    (S.radius-r)*heatSystemFirstNorm S.frame f (parabolicCylinder r)+heatSystemValueNorm (fun k => f k) (parabolicCylinder r) ≤
    S.boundConstant*(heatSystemValueNorm (fun k => f k) (parabolicCylinder S.radius)+
      (S.radius-r)^2*heatSystemValueNorm q (parabolicCylinder S.radius)) at hh
  rw [← rawSystemT_schwartz, ← rawSystemH_schwartz, ← rawSystemG_schwartz,
    hnr.1, hnr.2.1, hnr.2.2.1, hnr.2.2.2, hnR.2.2.2] at hh
  exact hh

end BryantVerification.ParabolicLp
