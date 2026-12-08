import BryantSymmetry.LevelTransportFlow

/-!
The convergence of the rescaled transported metrics of the levels (the `C⁰` part of
equations (7)-(10) of Section 3 of Brendle, arXiv 1202.1264), under Lemma 2.10 (`LevelGap`).

Let `Φ_s` be the flow of the transport field, `x` a point of a high level and `v` tangent to
the level at `x`, `G(s) = g(dΦ_s v, dΦ_s v)` and `u(s) = F(x) + s + 1 - F(p)`. By the flow
(`LevelTransportFlow`) `G' = 2 D²F(dΦ_s v, dΦ_s v) / |∇F|²`, and by Corollary 2.14 (Part 53)
`|G' - G / u| ≤ K u^σ G` with `σ = (-5 + δ) / 4`. For `γ = G / u`: `|γ'| ≤ K u^σ γ`, so
`log γ ± (K / (-σ - 1)) u^(σ + 1)` is monotone, and `log γ` has a limit `ℓ` with
`|log γ(s) - ℓ| ≤ (K / (-σ - 1)) u(s)^((-1 + δ) / 4)`: the rescaled metrics
`(Φ_s)* g / u` of the levels converge, uniformly, with this rate.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
namespace BryantVerification.LevelGeometry

/-- If `γ > 0` and `|γ'| ≤ K u^σ γ` on `(0, ∞)` with `u(s) = s + u₀`, `u₀ ≥ 1`, `σ < -1`, then
`log γ` converges, with `|log γ(s) - ℓ| ≤ (K / (-σ - 1)) u(s)^(σ + 1)`. -/
theorem log_convergence_of_deriv_bound {γ γ' : ℝ → ℝ} {u₀ K σ : ℝ} (hu₀ : 1 ≤ u₀)
    (hK : 0 ≤ K) (hσ : σ < -1) (hpos : ∀ s, 0 < s → 0 < γ s)
    (hd : ∀ s, 0 < s → HasDerivAt γ (γ' s) s)
    (hb : ∀ s, 0 < s → |γ' s| ≤ K * (s + u₀) ^ σ * γ s) :
    ∃ ℓ : ℝ, ∀ s, 0 < s →
      |Real.log (γ s) - ℓ| ≤ K / (-σ - 1) * (s + u₀) ^ (σ + 1) := by
  set B : ℝ := K / (-σ - 1) with hB
  have hB0 : 0 ≤ B := div_nonneg hK (by linarith)
  have hBσ : B * (σ + 1) = -K := by
    have hne1 : -σ - 1 ≠ 0 := (by linarith : (0 : ℝ) < -σ - 1).ne'
    rw [hB, div_mul_eq_mul_div, div_eq_iff hne1]
    ring
  -- the derivative of `u^(σ + 1)`
  have hdu (s : ℝ) (hs : 0 < s) : HasDerivAt (fun t => (t + u₀) ^ (σ + 1))
      (1 * (σ + 1) * (s + u₀) ^ (σ + 1 - 1)) s :=
    HasDerivAt.rpow_const (HasDerivAt.add_const u₀ (hasDerivAt_id' s)) (Or.inl (by linarith))
  have hlog (s : ℝ) (hs : 0 < s) : HasDerivAt (fun t => Real.log (γ t)) (γ' s / γ s) s :=
    HasDerivAt.log (hd s hs) (hpos s hs).ne'
  have hratio (s : ℝ) (hs : 0 < s) : |γ' s / γ s| ≤ K * (s + u₀) ^ σ := by
    rw [abs_div, abs_of_pos (hpos s hs), div_le_iff₀ (hpos s hs)]
    exact hb s hs
  have he (s : ℝ) : (s + u₀) ^ (σ + 1 - 1) = (s + u₀) ^ σ := by ring_nf
  -- the two monotone functions
  set ψp : ℝ → ℝ := fun t => Real.log (γ t) + B * (t + u₀) ^ (σ + 1) with hψp
  set ψm : ℝ → ℝ := fun t => Real.log (γ t) - B * (t + u₀) ^ (σ + 1) with hψm
  have hdp (s : ℝ) (hs : 0 < s) : HasDerivAt ψp
      (γ' s / γ s + B * (1 * (σ + 1) * (s + u₀) ^ (σ + 1 - 1))) s :=
    HasDerivAt.add (hlog s hs) (HasDerivAt.const_mul B (hdu s hs))
  have hdm (s : ℝ) (hs : 0 < s) : HasDerivAt ψm
      (γ' s / γ s - B * (1 * (σ + 1) * (s + u₀) ^ (σ + 1 - 1))) s :=
    HasDerivAt.sub (hlog s hs) (HasDerivAt.const_mul B (hdu s hs))
  have hanti : AntitoneOn ψp (Ioi 0) := by
    apply antitoneOn_of_deriv_nonpos (convex_Ioi 0)
    · intro t ht
      exact (hdp t ht).continuousAt.continuousWithinAt
    · rw [interior_Ioi]
      intro t ht
      exact (hdp t ht).differentiableAt.differentiableWithinAt
    · rw [interior_Ioi]
      intro t ht
      rw [(hdp t ht).deriv, he]
      have h1 := (abs_le.mp (hratio t ht)).2
      have e : B * (1 * (σ + 1) * (t + u₀) ^ σ) = -(K * (t + u₀) ^ σ) := by
        rw [show B * (1 * (σ + 1) * (t + u₀) ^ σ) = B * (σ + 1) * (t + u₀) ^ σ by ring, hBσ]
        ring
      rw [e]
      linarith
  have hmono : MonotoneOn ψm (Ioi 0) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ioi 0)
    · intro t ht
      exact (hdm t ht).continuousAt.continuousWithinAt
    · rw [interior_Ioi]
      intro t ht
      exact (hdm t ht).differentiableAt.differentiableWithinAt
    · rw [interior_Ioi]
      intro t ht
      rw [(hdm t ht).deriv, he]
      have h1 := (abs_le.mp (hratio t ht)).1
      have e : B * (1 * (σ + 1) * (t + u₀) ^ σ) = -(K * (t + u₀) ^ σ) := by
        rw [show B * (1 * (σ + 1) * (t + u₀) ^ σ) = B * (σ + 1) * (t + u₀) ^ σ by ring, hBσ]
        ring
      rw [e]
      linarith
  have hle (t : ℝ) (ht : 0 < t) : ψm t ≤ ψp t := by
    have : 0 ≤ B * (t + u₀) ^ (σ + 1) := mul_nonneg hB0 (Real.rpow_nonneg (by linarith) _)
    simp only [hψm, hψp]
    linarith
  have hlow (s t : ℝ) (hs : 0 < s) (ht : 0 < t) : ψm s ≤ ψp t := by
    rcases le_total s t with hst | hts
    · exact (hmono hs ht hst).trans (hle t ht)
    · exact (hle s hs).trans (hanti ht hs hts)
  have hne : Nonempty (Set.Ioi (0 : ℝ)) := ⟨⟨1, by norm_num⟩⟩
  have hbdd : BddBelow (Set.range (fun t : Set.Ioi (0 : ℝ) => ψp t)) := by
    refine ⟨ψm 1, ?_⟩
    rintro _ ⟨⟨t, ht⟩, rfl⟩
    exact hlow 1 t one_pos ht
  refine ⟨⨅ t : Set.Ioi (0 : ℝ), ψp t, fun s hs => ?_⟩
  have h1 : (⨅ t : Set.Ioi (0 : ℝ), ψp t) ≤ ψp s := ciInf_le hbdd ⟨s, hs⟩
  have h2 : ψm s ≤ ⨅ t : Set.Ioi (0 : ℝ), ψp t := le_ciInf (fun t => hlow s t hs t.2)
  simp only [hψm, hψp] at h1 h2
  rw [abs_le]
  constructor <;> linarith

end BryantVerification.LevelGeometry
namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Analysis.ODE
open DifferentialGeometry.Topology.Morse DifferentialGeometry.PDE.DeTurck
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- The algebra of the derivative of `G / u`. -/
theorem transport_ratio_real {G G' u K S : ℝ} (hu : 0 < u)
    (hb : |G' - G / u| ≤ K * S * G) :
    |(G' * u - G * 1) / u ^ 2| ≤ K * S * (G / u) := by
  have e : (G' * u - G * 1) / u ^ 2 = (G' - G / u) / u := by
    field_simp
  rw [e, abs_div, abs_of_pos hu, div_le_iff₀ hu]
  calc |G' - G / u| ≤ K * S * G := hb
    _ = K * S * (G / u) * u := by field_simp

/-- Section 3 of the paper at the level of `C⁰`, from Lemma 2.10: under `LevelGap`, the flow
`Φ_s` of the transport field raises the potential by `s` above `a₁`, and for every vector `v`
tangent to a level above `a₁` the rescaled transported metric
`g(dΦ_s v, dΦ_s v) / (F(x) + s + 1 - F(p))` converges as `s → ∞`, with
`|log (g(dΦ_s v, dΦ_s v) / u) - ℓ| ≤ K u^((-1 + δ) / 4)`, `K` independent of `x` and `v`. -/
theorem steady_level_transport_convergence_of_gap (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ < 1) :
    ∃ a₀ a₁ K : ℝ, paperPotential f p < a₀ ∧ a₀ < a₁ ∧ 0 ≤ K ∧
      (∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (transportField g f a₀ a₁)) ∧
      ∀ (hv : ContMDiff (model 3) (model 3).tangent ∞
          (fun x : M => (⟨x, transportField g f a₀ a₁ x⟩ : TangentBundle (model 3) M)))
        (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (transportField g f a₀ a₁)),
        (∀ x : M, a₁ ≤ paperPotential f x → ∀ s : ℝ, 0 ≤ s →
          paperPotential f (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s x) =
            paperPotential f x + s) ∧
        ∀ x : M, a₁ < paperPotential f x → ∀ v : TangentSpace (model 3) x,
          g.inner x (gradFun g (paperPotential f) x) v = 0 → v ≠ 0 →
          ∃ ℓ : ℝ, ∀ s : ℝ, 0 < s →
            |Real.log (g.inner (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s x)
                (mfderiv (model 3) (model 3)
                  (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s : M → M) x v)
                (mfderiv (model 3) (model 3)
                  (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s : M → M) x v) /
                (paperPotential f x + s + 1 - paperPotential f p)) - ℓ| ≤
              K * (paperPotential f x + s + 1 - paperPotential f p) ^ ((-1 + δ) / 4) := by
  obtain ⟨anv, Knv, hKnv, hnv⟩ := steady_level_normal_variation_of_gap h hCpos hC hcrit hgap hδ hδ1
  obtain ⟨A₁, hA₁⟩ := steady_scalar_mul_potential_uniform_at_critical h hCpos hC hcrit
    (ε := C / 2) (by positivity)
  set a₀ : ℝ := max (A₁ + paperPotential f p) (3 + paperPotential f p) with ha₀
  set a₁ : ℝ := max (a₀ + 1) (anv + paperPotential f p) with ha₁
  have hp0 : paperPotential f p < a₀ := by
    have := le_max_right (A₁ + paperPotential f p) (3 + paperPotential f p)
    linarith
  have h01 : a₀ < a₁ := by
    have := le_max_left (a₀ + 1) (anv + paperPotential f p)
    linarith
  set σ : ℝ := (-5 + δ) / 4 with hσ
  have hσ1 : σ < -1 := by rw [hσ]; linarith
  -- `|∇F|² ≥ C / 2` above `a₀`
  have hN : ∀ x : M, a₀ ≤ paperPotential f x → C / 2 ≤ normGradSqFun g (paperPotential f) x := by
    intro x hx
    have hux : shiftedPotential f p x = paperPotential f x + 1 - paperPotential f p := by
      rw [shiftedPotential_apply]
      ring
    have hu3 : 3 ≤ shiftedPotential f p x := by
      have := le_max_right (A₁ + paperPotential f p) (3 + paperPotential f p)
      rw [hux]
      linarith
    have huA : A₁ ≤ shiftedPotential f p x := by
      have := le_max_left (A₁ + paperPotential f p) (3 + paperPotential f p)
      rw [hux]
      linarith
    have hb := (abs_le.mp (hA₁ x huA)).2
    have hR0 := (steady_scalar_positive h x).le
    have hR : metricScalarAt g x ≤ C / 2 := by
      have : metricScalarAt g x * 3 ≤ metricScalarAt g x * shiftedPotential f p x :=
        mul_le_mul_of_nonneg_left hu3 hR0
      linarith
    have hx' := hC x
    change C / 2 ≤ g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x)
    linarith
  refine ⟨a₀, a₁, Knv / (-σ - 1), hp0, h01, div_nonneg hKnv (by linarith),
    transportField_complete h hcrit hCpos hp0 h01 hN, fun hv hc => ?_⟩
  -- the potential along the flow
  have hpot : ∀ x : M, a₁ ≤ paperPotential f x → ∀ s : ℝ, 0 ≤ s →
      paperPotential f (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s x) =
        paperPotential f x + s := by
    intro x hx s hs
    have h1 := transport_potential_curve hcrit hp0 h01 (curveAt_integralCurve _ hc x)
      (by rw [curveAt_zero]; exact hx) hs
    rw [curveAt_zero] at h1
    exact h1
  refine ⟨hpot, fun x hx v hvt hv0 => ?_⟩
  set u₀ : ℝ := paperPotential f x + 1 - paperPotential f p with hu₀
  have hu₀1 : 1 ≤ u₀ := by
    have := le_max_left (a₀ + 1) (anv + paperPotential f p)
    rw [hu₀]
    linarith
  set Φ : ℝ → (M ≃ₘ⟮model 3, model 3⟯ M) :=
    fun s => curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s with hΦ
  set G : ℝ → ℝ := fun s => g.inner (Φ s x) (mfderiv (model 3) (model 3) (Φ s : M → M) x v)
    (mfderiv (model 3) (model 3) (Φ s : M → M) x v) with hG
  set G' : ℝ → ℝ := fun s => lieDerivMetric g
    ⟨fun y => transportField g f a₀ a₁ y, transportField_smooth hcrit hp0 h01⟩ (Φ s x)
    (mfderiv (model 3) (model 3) (Φ s : M → M) x v)
    (mfderiv (model 3) (model 3) (Φ s : M → M) x v) with hG'
  have hGpos : ∀ s, 0 < G s := by
    intro s
    have hw : mfderiv (model 3) (model 3) (Φ s : M → M) x v ≠ 0 :=
      ((Φ s).mfderivToContinuousLinearEquiv (by simp) x).map_ne_zero_iff.mpr hv0
    exact g.pos _ _ hw
  have hGd : ∀ s, 0 < s → HasDerivAt G (G' s) s := fun s hs =>
    transport_metric_hasDerivAt hcrit hp0 h01 hv hc x v v hs
  have hbound : ∀ s, 0 < s → |G' s - G s / (s + u₀)| ≤ Knv * (s + u₀) ^ σ * G s := by
    intro s hs
    have hFy := hpot x hx.le s hs.le
    have hy1 : a₁ ≤ paperPotential f (Φ s x) := by
      change a₁ ≤ paperPotential f (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s x)
      rw [hFy]
      linarith
    have htan := transport_flow_tangent hcrit hp0 h01 hv hc hx hs.le v hvt
    have hlie := transport_lie_tangent hcrit hp0 h01 hy1
      (mfderiv (model 3) (model 3) (Φ s : M → M) x v)
      (mfderiv (model 3) (model 3) (Φ s : M → M) x v) htan htan
    have huy : shiftedPotential f p (Φ s x) = s + u₀ := by
      rw [shiftedPotential_apply]
      change paperPotential f (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s x) +
        (1 - paperPotential f p) = s + u₀
      rw [hFy, hu₀]
      ring
    have hyanv : anv ≤ shiftedPotential f p (Φ s x) := by
      rw [huy, hu₀]
      have := le_max_right (a₀ + 1) (anv + paperPotential f p)
      linarith
    have hn := hnv (Φ s x) hyanv _ _ htan htan
    rw [huy] at hn
    have hss : Real.sqrt (G s) * Real.sqrt (G s) = G s := Real.mul_self_sqrt (hGpos s).le
    change |G' s - G s / (s + u₀)| ≤ Knv * (s + u₀) ^ σ * G s
    have e1 : G' s = 2 * hessFun g (paperPotential f) (Φ s x)
        (mfderiv (model 3) (model 3) (Φ s : M → M) x v)
        (mfderiv (model 3) (model 3) (Φ s : M → M) x v) /
        g.inner (Φ s x) (gradFun g (paperPotential f) (Φ s x))
          (gradFun g (paperPotential f) (Φ s x)) := hlie
    rw [e1]
    calc _ ≤ Knv * (s + u₀) ^ σ * (Real.sqrt (G s) * Real.sqrt (G s)) := hn
      _ = Knv * (s + u₀) ^ σ * G s := by rw [hss]
  -- the ratio `G / u`
  have hγd : ∀ s, 0 < s → HasDerivAt (fun t => G t / (t + u₀))
      ((G' s * (s + u₀) - G s * 1) / (s + u₀) ^ 2) s := fun s hs =>
    HasDerivAt.div (hGd s hs) (HasDerivAt.add_const u₀ (hasDerivAt_id' s)) (by linarith)
  have hγb : ∀ s, 0 < s → |(G' s * (s + u₀) - G s * 1) / (s + u₀) ^ 2| ≤
      Knv * (s + u₀) ^ σ * (G s / (s + u₀)) := fun s hs =>
    transport_ratio_real (by linarith) (hbound s hs)
  obtain ⟨ℓ, hℓ⟩ := log_convergence_of_deriv_bound (γ := fun t => G t / (t + u₀))
    (γ' := fun s => (G' s * (s + u₀) - G s * 1) / (s + u₀) ^ 2) hu₀1 hKnv hσ1
    (fun s hs => div_pos (hGpos s) (by linarith)) hγd hγb
  refine ⟨ℓ, fun s hs => ?_⟩
  have h1 := hℓ s hs
  have e1 : s + u₀ = paperPotential f x + s + 1 - paperPotential f p := by rw [hu₀]; ring
  have e2 : σ + 1 = (-1 + δ) / 4 := by rw [hσ]; ring
  rw [e1, e2] at h1
  exact h1

end BryantVerification.Roundness