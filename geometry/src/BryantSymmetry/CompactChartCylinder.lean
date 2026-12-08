import BryantSymmetry.EuclideanModelCoordinates
import BryantSymmetry.UniformPrincipalOscillation

noncomputable section
set_option autoImplicit false
open Set Filter Manifold
open scoped Topology Manifold ContDiff
namespace BryantVerification.CGHCoordinates
open BryantVerification.UpstreamAdapter BryantVerification.ParabolicLp
set_option maxHeartbeats 400000
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

/-- Every chart point has one fixed compact spacetime cylinder, centered at
a given ancient time `τ₀ < 0`. Its size is chosen before the sequence index. -/
theorem compact_ancient_chart_cylinder {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
    [IsManifold (model 3) ∞ M] {τ₀ : ℝ} (hτ₀ : τ₀ < 0) (α : M) (y₀ : Model 3)
    (hy₀ : y₀ ∈ (extChartAt (model 3) α).target)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3))) :
    ∃ s : ℝ, 0 < s ∧ s ≤ 1/2 ∧ ∃ K : Set (Model 3), IsCompact K ∧
      K ⊆ (extChartAt (model 3) α).target ∧
      ∀ z ∈ parabolicCylinder s,
        (shiftedRealCoordinates b τ₀ y₀ z).1 ∈ Icc (2*τ₀) (τ₀/2) ∧
        (shiftedRealCoordinates b τ₀ y₀ z).2 ∈ K := by
  let c := shiftedRealCoordinates b τ₀ y₀
  have hc : Continuous c := continuous_const.add (realSpaceTimeCoordinates b).continuous
  have h0 : c 0 = (τ₀,y₀) := by simp [c,shiftedRealCoordinates]
  have hn : (fun z : ST => (c z).2) ⁻¹' (extChartAt (model 3) α).target ∈ 𝓝 0 :=
    hc.snd.continuousAt.preimage_mem_nhds
      ((isOpen_extChartAt_target (I := model 3) α).mem_nhds (by simpa only [h0] using hy₀))
  obtain ⟨δ,hδ,hsub⟩ := Metric.mem_nhds_iff.mp hn
  let s := min (min (1/4:ℝ) (δ/8)) (-τ₀/2)
  have hs : 0 < s := lt_min (lt_min (by norm_num) (by positivity)) (by linarith)
  have hs4 : s ≤ 1/4 := (min_le_left _ _).trans (min_le_left _ _)
  have hs1 : s ≤ 1/2 := hs4.trans (by norm_num)
  have hsδ : s ≤ δ/8 := (min_le_left _ _).trans (min_le_right _ _)
  have hsτ : s ≤ -τ₀/2 := min_le_right _ _
  let K := (fun z : ST => (c z).2) '' Metric.closedBall 0 (δ/2)
  refine ⟨s,hs,hs1,K,(isCompact_closedBall (0 : ST) (δ/2)).image hc.snd,?_,?_⟩
  · rintro _ ⟨z,hz,rfl⟩
    apply hsub
    change dist z 0 < δ
    have := Metric.mem_closedBall.mp hz
    linarith
  · intro z hz
    have hnz : ‖z‖ < 2*s := parabolicCylinder_norm_lt hs (hs1.trans (by norm_num)) hz
    have ht : (c z).1 = τ₀+z.fst := rfl
    refine ⟨?_,mem_image_of_mem _ ?_⟩
    · rw [ht]
      have ht' := (abs_lt.mp hz.1)
      have hs2 : s^2 ≤ -τ₀/8 := by
        have h1 : s*s ≤ s*(1/4) := mul_le_mul_of_nonneg_left hs4 hs.le
        rw [sq]
        linarith
      constructor <;> linarith
    · rw [Metric.mem_closedBall,dist_zero_right]
      linarith

end BryantVerification.CGHCoordinates
