import BryantSymmetry.ScalarHeatBochner

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.CylinderHeat
open DifferentialGeometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Analysis.Calculus

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M] [CompactSpace M]

/-- The scalar maximum principle with a time-dependent nonnegative diffusivity.
All differential operators are the actual metric operators. -/
theorem compact_heat_maximum (g : SmoothRiemannianMetric I M)
    (v : ℝ → M → ℝ) (hv : ∀ s, ContMDiff I 𝓘(ℝ, ℝ) ∞ (v s))
    (a : ℝ → ℝ) {T C : ℝ}
    (hcont : ContinuousOn (fun p : ℝ × M => v p.1 p.2) (Icc 0 T ×ˢ univ))
    (htime : ∀ s ∈ Icc 0 T, 0 < s → ∀ y, DifferentiableAt ℝ (fun z => v z y) s)
    (ha : ∀ s ∈ Icc 0 T, 0 ≤ a s)
    (hP : ∀ s ∈ Icc 0 T, 0 < s → ∀ y,
      deriv (fun t => v t y) s ≤ a s * ΔG g ⟨v s, hv s⟩ y)
    (hinit : ∀ y, v 0 y ≤ C) : ∀ t ∈ Icc 0 T, ∀ x, v t x ≤ C := by
  intro t ht x
  have hpen (ε : ℝ) (hε : 0 < ε) : v t x ≤ C + ε * t := by
    let w : ℝ × M → ℝ := fun p => v p.1 p.2 - C - ε * p.1
    have hw : ContinuousOn w (Icc 0 t ×ˢ univ) :=
      ((hcont.mono (fun p hp => ⟨⟨hp.1.1,hp.1.2.trans ht.2⟩,hp.2⟩)).sub
        continuous_const.continuousOn).sub (continuous_const.mul continuous_fst).continuousOn
    have hK : IsCompact (Icc 0 t ×ˢ (univ : Set M)) := isCompact_Icc.prod isCompact_univ
    obtain ⟨⟨s,y⟩, hs, hmax⟩ :=
      hK.exists_isMaxOn ⟨(t,x),⟨ht.1,le_rfl⟩,mem_univ x⟩ hw
    have hsy : w (s,y) ≤ 0 := by
      by_contra hnot
      have hpos : 0 < w (s,y) := lt_of_not_ge hnot
      have hs0 : 0 < s := by
        by_contra hbad
        have heq : s = 0 := le_antisymm (le_of_not_gt hbad) hs.1.1
        have hi := hinit y
        simp only [w,heq,mul_zero,sub_zero] at hpos
        linarith
      have hsT : s ∈ Icc 0 T := ⟨hs.1.1,hs.1.2.trans ht.2⟩
      have hspace : IsLocalMax (v s) y := by
        apply Filter.Eventually.of_forall
        intro z
        have hm := hmax (show (s,z) ∈ Icc 0 t ×ˢ (univ : Set M) from ⟨hs.1,mem_univ z⟩)
        dsimp [w] at hm
        linarith
      let G : MetricConnectionFamily (I := I) (M := M) ℝ :=
        ⟨fun _ => g, fun _ => LeviCivita g, fun _ => LeviCivita_isMetricCompatible g⟩
      have hΔ := laplacianAt_nonpos_at_spatial_max G s hspace (hv s)
      change laplacian (LeviCivita g) g (v s) y ≤ 0 at hΔ
      rw [laplacian_levi_eq g (hv s) y] at hΔ
      have hleft : ∀ᶠ z in 𝓝[≤] s, (v z y - C - ε*z) ≤ (v s y - C - ε*s) := by
        have hn : Ioi (0 : ℝ) ∈ 𝓝[≤] s := nhdsWithin_le_nhds (Ioi_mem_nhds hs0)
        filter_upwards [hn, self_mem_nhdsWithin] with z hz hzle
        exact hmax (show (z,y) ∈ Icc 0 t ×ˢ (univ : Set M) from
          ⟨⟨le_of_lt hz,hzle.trans hs.1.2⟩,mem_univ y⟩)
      have hd := ((htime s hsT hs0 y).hasDerivAt.sub_const C).sub ((hasDerivAt_id s).const_mul ε)
      simp only [id_eq, mul_one] at hd
      change HasDerivAt (fun z => v z y - C - ε*z) (deriv (fun z => v z y) s - ε) s at hd
      have hnonneg := deriv_nonneg_of_isMaxOn_left hleft hd.differentiableAt
      rw [hd.deriv] at hnonneg
      have hle := (hP s hsT hs0 y).trans (mul_nonpos_of_nonneg_of_nonpos (ha s hsT) hΔ)
      linarith
    have hm := (hmax (show (t,x) ∈ Icc 0 t ×ˢ (univ : Set M) from ⟨⟨ht.1,le_rfl⟩,mem_univ x⟩)).trans hsy
    dsimp [w] at hm
    linarith
  apply le_of_forall_pos_le_add
  intro ε hε
  have hden : 0 < t + 1 := by linarith [ht.1]
  have hh := hpen (ε/(t+1)) (div_pos hε hden)
  have hc : ε/(t+1)*(t+1) = ε := div_mul_cancel₀ ε hden.ne'
  have hp : 0 ≤ ε/(t+1) := (div_pos hε hden).le
  nlinarith

end BryantVerification.CylinderHeat
