import BryantSymmetry.MinimumChart

noncomputable section
open Set
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0
namespace BryantVerification.PotentialTopology
open DifferentialGeometry.Topology.Morse

def sphere_scale_homeomorph {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {r : ℝ} (hr : 0 < r) :
    Metric.sphere (0 : E) 1 ≃ₜ Metric.sphere (0 : E) r where
  toFun y := ⟨r • y.1, by
    have hy : ‖y.1‖ = 1 := by simpa only [Metric.mem_sphere, dist_zero_right] using y.2
    rw [Metric.mem_sphere, dist_zero_right]
    simp [norm_smul, Real.norm_eq_abs,
      abs_of_pos hr, hy]⟩
  invFun y := ⟨r⁻¹ • y.1, by
    have hy : ‖y.1‖ = r := by simpa only [Metric.mem_sphere, dist_zero_right] using y.2
    rw [Metric.mem_sphere, dist_zero_right]
    simp [norm_smul, Real.norm_eq_abs, abs_of_pos hr, hy, hr.ne']⟩
  left_inv y := by apply Subtype.ext; simp [smul_smul, hr.ne']
  right_inv y := by apply Subtype.ext; simp [smul_smul, hr.ne']
  continuous_toFun := (continuous_const.smul continuous_subtype_val).subtype_mk _
  continuous_invFun := (continuous_const.smul continuous_subtype_val).subtype_mk _

theorem exists_small_spherical_level
    {n : ℕ} {H : Type*} [TopologicalSpace H] {M : Type*} [TopologicalSpace M]
    [ChartedSpace H M] {I : ModelWithCorners ℝ (MorseModel n) H} [I.Boundaryless]
    [IsManifold I ∞ M] [T2Space M] {F : M → ℝ} {p : M}
    (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hcompact : ∀ a, IsCompact {x | F x ≤ a})
    (hnd : IsNondegenerateCriticalPointAt I F p)
    (hmin : ∀ x, x ≠ p → F p < F x) :
    ∃ b : ℝ, F p < b ∧
      Nonempty (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1 ≃ₜ {x : M | F x = b}) := by
  classical
  have hle : ∀ x, F p ≤ F x := by
    intro x
    by_cases hx : x = p
    · simp [hx]
    · exact (hmin x hx).le
  obtain ⟨R, hR, Φ, hsource, hΦ0, hnormal⟩ :=
    exists_positive_minimum_chart hF hnd hle
  have hp : p ∈ Φ.target := by
    rw [← hΦ0]
    exact Φ.map_source' (hsource ▸ Metric.mem_ball_self hR)
  obtain ⟨ε, hε, hsmall⟩ := proper_unique_minimum_small_sublevel
    hF.continuous hcompact hmin Φ.open_target hp
  let r := min R (Real.sqrt (2 * ε)) / 2
  have hsqrt : 0 < Real.sqrt (2 * ε) := Real.sqrt_pos.mpr (by positivity)
  have hr : 0 < r := by dsimp [r]; positivity
  have hrR : r < R := by
    have hbound := min_le_left R (Real.sqrt (2 * ε))
    dsimp [r]
    linarith
  have hrsqrt : r < Real.sqrt (2 * ε) := by
    have hbound := min_le_right R (Real.sqrt (2 * ε))
    dsimp [r]
    linarith
  have hreps : r ^ 2 / 2 ≤ ε := by
    have hsq := Real.sq_sqrt (show 0 ≤ 2 * ε by positivity)
    nlinarith
  have hsub : Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) r ⊆ Φ.source := by
    intro y hy
    have hnorm : ‖y‖ = r := by simpa [Metric.mem_sphere, dist_zero_right] using hy
    rw [hsource, Metric.mem_ball, dist_zero_right, hnorm]
    exact hrR
  have himage : Φ '' Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) r =
      {x : M | F x = F p + r ^ 2 / 2} := by
    ext x
    constructor
    · rintro ⟨y, hy, rfl⟩
      have hnorm : ‖y‖ = r := by simpa [Metric.mem_sphere, dist_zero_right] using hy
      simpa [hnorm] using hnormal y (hsub hy)
    · intro hx
      have hxt : x ∈ Φ.target := hsmall (by change F x ≤ F p + ε; change F x = _ at hx; linarith)
      have hy := Φ.map_target hxt
      have hid := Φ.right_inv hxt
      have hn := hnormal (Φ.symm x) hy
      erw [hid] at hn
      have hnorm : ‖Φ.symm x‖ = r := by
        change F x = F p + r ^ 2 / 2 at hx
        nlinarith [norm_nonneg (Φ.symm x)]
      exact ⟨Φ.symm x, by simpa [Metric.mem_sphere, dist_zero_right, hnorm], hid⟩
  refine ⟨F p + r ^ 2 / 2, by nlinarith [sq_pos_of_pos hr], ?_⟩
  exact ⟨(sphere_scale_homeomorph hr).trans
    (Φ.toOpenPartialHomeomorph.homeomorphOfImageSubsetSource hsub himage)⟩

end BryantVerification.PotentialTopology

