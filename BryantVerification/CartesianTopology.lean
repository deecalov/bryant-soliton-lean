import BryantVerification.BryantSolitonComplete

/-!
# The soliton distance induces the Euclidean topology

Straight segments give the upper local comparison. The first-exit estimate
gives a lower comparison with a constant fixed at the starting point. Together
they make the identity on coordinates a homeomorphism. The finite distance is
also packaged as a metric, preserving the existing uniformity and completeness.
-/

namespace BryantVerification

open Set Filter CartesianChart Bundle
open scoped ENNReal Topology Manifold

namespace CartesianChart

theorem exists_uniform_cartPathInf_lower_bound {N : ℕ} {A B : ℝ → ℝ}
    (hApos : ∀ s, 0 < A s) (hnorm : ∀ s, A s + s * B s = 1)
    (hAc : Continuous A) (hBc : Continuous B) (x : Fin N → ℝ) :
    ∃ c : ℝ, 0 < c ∧ ∀ y : Fin N → ℝ,
      ENNReal.ofReal (c * min (‖y - x‖ / 2) (1 / 2)) ≤ cartPathInf A B x y := by
  obtain ⟨c, hc, hb⟩ := exists_uniform_length_lower_bound hApos hnorm hAc hBc x
  refine ⟨c, hc, fun y => ?_⟩
  unfold cartPathInf
  refine le_iInf fun γ => le_iInf fun hcd => le_iInf fun h0 => le_iInf fun h1 => ?_
  exact ENNReal.ofReal_le_ofReal (hb y γ hcd h0 h1)

theorem eventually_cartPathInf_lt {N : ℕ} {A B : ℝ → ℝ}
    (hApos : ∀ s, 0 < A s) (hnorm : ∀ s, A s + s * B s = 1)
    (hAc : Continuous A) (hBc : Continuous B) (x : Fin N → ℝ)
    {ε : ℝ≥0∞} (hε : 0 < ε) :
    ∀ᶠ y in 𝓝 x, cartPathInf A B x y < ε := by
  let _inst : RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x) :=
    ⟨cartRiemannianMetric hApos hnorm⟩
  have hinner := cart_inner_eq (N := N) hApos hnorm
  obtain ⟨r, hr, hrε⟩ := BryantSpace.exists_ofReal_le hε
  obtain ⟨M, hM, hMb⟩ := exists_ball_bound (N := N) hAc (‖x‖ + 1)
  let f : (Fin N → ℝ) → ℝ := fun y => Real.sqrt M * Real.sqrt (sq (y - x))
  have hfc : Continuous f :=
    continuous_const.mul (Real.continuous_sqrt.comp (continuous_sq.comp
      (continuous_id.sub continuous_const)))
  have hf0 : f x = 0 := by simp [f, sq]
  have hsmall : ∀ᶠ y in 𝓝 x, f y < r :=
    hfc.continuousAt (Iio_mem_nhds (by rw [hf0]; exact hr))
  have hball : ∀ᶠ y in 𝓝 x, ‖y‖ < ‖x‖ + 1 :=
    continuous_norm.continuousAt (Iio_mem_nhds (by linarith))
  filter_upwards [hsmall, hball] with y hy hyb
  have hxmem : x ∈ Metric.closedBall (0 : Fin N → ℝ) (‖x‖ + 1) := by
    simp only [Metric.mem_closedBall, dist_zero_right]
    linarith
  have hymem : y ∈ Metric.closedBall (0 : Fin N → ℝ) (‖x‖ + 1) := by
    simpa only [Metric.mem_closedBall, dist_zero_right] using hyb.le
  have hb := riemannianEDist_le_segment hApos hnorm hAc hBc hinner x y
    (zero_le_one.trans hM) (fun t ht => hMb _ (seg_mem_closedBall hxmem hymem ht))
  rw [riemannianEDist_eq_cartPathInf hAc hBc hinner] at hb
  exact lt_of_le_of_lt hb ((ENNReal.ofReal_lt_ofReal_iff hr).mpr hy |>.trans_le hrε)

end CartesianChart

namespace BryantSpace

variable {N : ℕ} {d : BryantSolitonData N}

/-- Euclidean convergence implies convergence for the soliton distance. -/
theorem continuous_ofPoint : Continuous (ofPoint (N := N) (d := d)) := by
  rw [continuous_iff_continuousAt]
  intro x
  rw [EMetric.continuousAt_iff']
  intro ε hε
  filter_upwards [eventually_cartPathInf_lt d.metric.2.1 d.metric.2.2.1
    d.contA d.contB x hε] with y hy
  change cartPathInf d.A d.B y x < ε
  rwa [d.dist_comm y x]

/-- Small soliton distance forces small Euclidean displacement. -/
theorem continuous_toPoint : Continuous (toPoint (N := N) (d := d)) := by
  rw [continuous_iff_continuousAt]
  intro x
  rw [Metric.continuousAt_iff']
  intro ε hε
  obtain ⟨c, hc, hb⟩ := exists_uniform_cartPathInf_lower_bound d.metric.2.1 d.metric.2.2.1
    d.contA d.contB x.toPoint
  have hδ : 0 < ENNReal.ofReal (c * min (ε / 2) (1 / 2)) :=
    ENNReal.ofReal_pos.mpr (mul_pos hc (lt_min (by positivity) (by norm_num)))
  have hev : ∀ᶠ y in 𝓝 x, edist y x < ENNReal.ofReal (c * min (ε / 2) (1 / 2)) :=
    Metric.eball_mem_nhds x hδ
  filter_upwards [hev] with y hy
  have hl := hb y.toPoint
  rw [← edist_eq x y, edist_comm x y] at hl
  have hlt := ENNReal.ofReal_lt_ofReal_iff
    (mul_pos hc (lt_min (by positivity) (by norm_num))) |>.mp (hl.trans_lt hy)
  have hmin : min (‖y.toPoint - x.toPoint‖ / 2) (1 / 2) < min (ε / 2) (1 / 2) :=
    (mul_lt_mul_iff_right₀ hc).mp hlt
  rw [dist_eq_norm]
  by_contra hcon
  push Not at hcon
  exact (not_lt_of_ge (min_le_min (by linarith) le_rfl)) hmin

/-- The identity on coordinates is a homeomorphism with ordinary Euclidean space. -/
def homeomorphEuclidean (d : BryantSolitonData N) : BryantSpace N d ≃ₜ (Fin N → ℝ) where
  toFun := toPoint
  invFun := ofPoint
  left_inv _ := rfl
  right_inv _ := rfl
  continuous_toFun := continuous_toPoint
  continuous_invFun := continuous_ofPoint

/-- The distance is finite, so the complete emetric structure is an ordinary metric. -/
noncomputable instance instMetricSpace : MetricSpace (BryantSpace N d) :=
  EMetricSpace.toMetricSpace (fun x y => d.dist_ne_top x.toPoint y.toPoint)

theorem dist_eq (x y : BryantSpace N d) :
    dist x y = (cartPathInf d.A d.B x.toPoint y.toPoint).toReal := rfl

end BryantSpace
end BryantVerification
