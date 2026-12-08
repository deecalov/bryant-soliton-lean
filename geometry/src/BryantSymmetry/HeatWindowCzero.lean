import BryantSymmetry.LocalVectorLp

noncomputable section
open MeasureTheory Set
open scoped ENNReal
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

theorem parabolicCylinder_volume_finite (R : ℝ) : volume (parabolicCylinder (V := E3) R) < ∞ := by
  apply lt_of_le_of_lt (measure_mono ?_) (closedParabolicCylinder_compact (V := E3) R).measure_lt_top
  intro z hz
  change z.fst ∈ Icc (-R^2) (R^2) ∧ z.snd ∈ Metric.closedBall (0:E3) R
  exact ⟨abs_le.mp hz.1.le, by simpa only [Metric.mem_closedBall, dist_zero_right] using hz.2.le⟩

def heatCylinderVolumeFactor (R : ℝ) : ℝ := lpNorm ((parabolicCylinder (V := E3) R).indicator (fun _ => (1:ℂ))) 6 volume

theorem heatCylinderVolumeFactor_nonneg (R : ℝ) : 0 ≤ heatCylinderVolumeFactor R := lpNorm_nonneg

theorem heatCylinderVolumeFactor_mono {r R : ℝ} (hr : 0 ≤ r) (hrR : r ≤ R) :
    heatCylinderVolumeFactor r ≤ heatCylinderVolumeFactor R := by
  exact (restricted_lpNorm_mono (memLp_indicator_const 6 (parabolicCylinder_open R).measurableSet (1:ℂ)
    (Or.inr (parabolicCylinder_volume_finite R).ne)) (parabolicCylinder_open r).measurableSet
      (parabolicCylinder_mono hr hrR)).2

theorem cylinder_czero_Lsix (q : ST3 → ℂ) (R : ℝ) {B : ℝ} (hB : 0 ≤ B)
    (hm : AEStronglyMeasurable ((parabolicCylinder R).indicator q) volume)
    (hb : ∀ z ∈ parabolicCylinder R, ‖q z‖ ≤ B) :
    MemLp ((parabolicCylinder R).indicator q) 6 volume ∧
      lpNorm ((parabolicCylinder R).indicator q) 6 volume ≤ B*heatCylinderVolumeFactor R := by
  classical
  let c : ST3 → ℂ := (parabolicCylinder R).indicator (fun _ => (1:ℂ))
  have hc : MemLp c 6 volume := memLp_indicator_const 6 (parabolicCylinder_open R).measurableSet (1:ℂ)
    (Or.inr (parabolicCylinder_volume_finite R).ne)
  have hp (z : ST3) : ‖(parabolicCylinder R).indicator q z‖ ≤ ‖B • c z‖ := by
    by_cases hz : z ∈ parabolicCylinder R
    · simpa only [c, indicator_of_mem hz, norm_smul, Real.norm_of_nonneg hB, norm_one, mul_one] using hb z hz
    · simp only [c, indicator_of_notMem hz, smul_zero, norm_zero, le_refl]
  have hBc := hc.const_smul B
  refine ⟨hBc.mono hm (Filter.Eventually.of_forall hp), ?_⟩
  have hh := lpNorm_mono_norm_real hm hBc hp
  rw [lpNorm_const_smul] at hh
  simpa only [coe_nnnorm, Real.norm_eq_abs, abs_of_nonneg hB, c, heatCylinderVolumeFactor] using hh

theorem heatSystemValueNorm_czero (q : Fin 3 → ST3 → ℂ) {R B : ℝ} (hR : 0 ≤ R) (hR1 : R ≤ 1)
    (hB : 0 ≤ B) (hm : ∀ k, AEStronglyMeasurable ((parabolicCylinder R).indicator (q k)) volume)
    (hb : ∀ k z, z ∈ parabolicCylinder R → ‖q k z‖ ≤ B) :
    (∀ k, MemLp ((parabolicCylinder R).indicator (q k)) 6 volume) ∧
      heatSystemValueNorm q (parabolicCylinder R) ≤ (3*heatCylinderVolumeFactor 1)*B := by
  have hh (k : Fin 3) := cylinder_czero_Lsix (q k) R hB (hm k) (hb k)
  refine ⟨fun k => (hh k).1, ?_⟩
  have hs := Finset.sum_le_sum (s := Finset.univ) (fun k hk => (hh k).2)
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_ofNat] at hs
  have hV := heatCylinderVolumeFactor_mono hR hR1
  calc
    _ ≤ 3*(B*heatCylinderVolumeFactor R) := hs
    _ ≤ 3*(B*heatCylinderVolumeFactor 1) := by gcongr
    _ = _ := by ring

end BryantVerification.ParabolicLp
