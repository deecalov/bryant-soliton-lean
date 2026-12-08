import BryantSymmetry.LevelTransportField
import DifferentialGeometry.Geometry.Metric.LieDerivative.Flow

/-!
The flow of the transport field `X = η(F) ∇F / |∇F|²` (with `η = 1` above `a₁`).

* Along an integral curve `d/ds F = η(F) ∈ [0, 1]`, so `F` does not decrease and, from a point
  with `F ≥ a₁`, `F(Φ_s x) = F(x) + s` for `s ≥ 0`: the flow maps the level `{F = c}` onto
  `{F = c + s}`.
* On the open set `{F > a₁}`, `F ∘ Φ_s = F + s`, so `dΦ_s` maps the tangent planes of the
  levels to tangent planes of the levels.
* On vectors `a, b` tangent to a level above `a₁`,
  `L_X g(a, b) = 2 D²F(a, b) / |∇F|²` (Cartan's formula and the Leibniz rule; the derivative
  of the coefficient pairs with `⟨∇F, b⟩ = 0`).
* `d/ds g(dΦ_s v, dΦ_s w) = L_X g(dΦ_s v, dΦ_s w)` (library
  `flow_metric_pairing_hasDerivWithinAt`).
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Analysis.ODE
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Topology.Morse
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

omit [T2Space M] [SigmaCompactSpace M] in
/-- The potential along an integral curve of the transport field: from a point with
`F ≥ a₁`, `F(γ(s)) = F(γ(0)) + s` for `s ≥ 0`. -/
theorem transport_potential_curve {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) {γ : ℝ → M}
    (hγ : IsMIntegralCurve γ (transportField g f a₀ a₁)) (h0 : a₁ ≤ paperPotential f (γ 0))
    {s : ℝ} (hs : 0 ≤ s) : paperPotential f (γ s) = paperPotential f (γ 0) + s := by
  have hd (t : ℝ) : HasDerivAt (fun t => paperPotential f (γ t))
      (levelCutoff a₀ a₁ (paperPotential f (γ t))) t := by
    have h1 := hasDerivAt_df_comp_integralCurve (paperPotential f) (paperPotential f).contMDiff
      (transportField g f a₀ a₁) hγ t
    rw [show (mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) (γ t))
        (transportField g f a₀ a₁ (γ t)) = levelCutoff a₀ a₁ (paperPotential f (γ t)) from
      transportField_potential hcrit hp h01 (γ t)] at h1
    exact h1
  -- the potential does not decrease
  have hmono : Monotone (fun t => paperPotential f (γ t)) :=
    monotone_of_deriv_nonneg (fun t => (hd t).differentiableAt)
      (fun t => by rw [(hd t).deriv]; exact levelCutoff_nonneg _ _ _)
  -- `F(γ t) - t` is constant on `[0, ∞)`
  have hd2 (t : ℝ) (ht : 0 ≤ t) : HasDerivAt (fun t => paperPotential f (γ t) - t) 0 t := by
    have h1 := (hd t).sub (hasDerivAt_id' t)
    have hη : levelCutoff a₀ a₁ (paperPotential f (γ t)) = 1 :=
      levelCutoff_eq_one h01 (h0.trans (hmono ht))
    rw [hη, sub_self] at h1
    exact h1
  have hcont : ContinuousOn (fun t => paperPotential f (γ t) - t) (Ici 0) := fun t _ =>
    ((hd t).sub (hasDerivAt_id' t)).continuousAt.continuousWithinAt
  have hm1 : MonotoneOn (fun t => paperPotential f (γ t) - t) (Ici 0) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ici 0) hcont
    · rw [interior_Ici]
      intro t ht
      exact (hd2 t (le_of_lt ht)).differentiableAt.differentiableWithinAt
    · rw [interior_Ici]
      intro t ht
      rw [(hd2 t (le_of_lt ht)).deriv]
  have hm2 : AntitoneOn (fun t => paperPotential f (γ t) - t) (Ici 0) := by
    apply antitoneOn_of_deriv_nonpos (convex_Ici 0) hcont
    · rw [interior_Ici]
      intro t ht
      exact (hd2 t (le_of_lt ht)).differentiableAt.differentiableWithinAt
    · rw [interior_Ici]
      intro t ht
      rw [(hd2 t (le_of_lt ht)).deriv]
  have e1 := hm1 (mem_Ici.mpr le_rfl) (mem_Ici.mpr hs) hs
  have e2 := hm2 (mem_Ici.mpr le_rfl) (mem_Ici.mpr hs) hs
  simp only at e1 e2
  linarith

omit [SigmaCompactSpace M] in
/-- On vectors tangent to a level above `a₁`, `L_X g(a, b) = 2 D²F(a, b) / |∇F|²`. -/
theorem transport_lie_tangent {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) {y : M}
    (hy : a₁ ≤ paperPotential f y) (a b : TangentSpace (model 3) y)
    (ha : g.inner y (gradFun g (paperPotential f) y) a = 0)
    (hb : g.inner y (gradFun g (paperPotential f) y) b = 0) :
    lieDerivMetric g ⟨fun x => transportField g f a₀ a₁ x, transportField_smooth hcrit hp h01⟩
        y a b =
      2 * hessFun g (paperPotential f) y a b / normGradSqFun g (paperPotential f) y := by
  have hφ := transportCoeff_smooth (g := g) hcrit hp h01
  have hσ := Connection.gradFun_contMDiff_total_section g (paperPotential f).contMDiff
  have hσd : MDifferentiableAt (model 3) ((model 3).prod 𝓘(ℝ, Model 3))
      (fun x : M => (⟨x, gradFun g (paperPotential f) x⟩ : TangentBundle (model 3) M)) y :=
    (hσ y).mdifferentiableAt (by simp)
  have hφd : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) (transportCoeff g f a₀ a₁) y :=
    (hφ y).mdifferentiableAt (by simp)
  have hleib := (LeviCivita g).isCovariantDerivativeOnUniv.leibniz
    (σ := fun x : M => gradFun g (paperPotential f) x) (g := transportCoeff g f a₀ a₁) hσd hφd
  have hcov (c : TangentSpace (model 3) y) :
      (LeviCivita g) (fun x => transportField g f a₀ a₁ x) y c =
        transportCoeff g f a₀ a₁ y •
            (LeviCivita g) (fun x => gradFun g (paperPotential f) x) y c +
          (mvfderiv (model 3) (transportCoeff g f a₀ a₁) y c) •
            gradFun g (paperPotential f) y := by
    have hfun : (fun x => transportField g f a₀ a₁ x) =
        (transportCoeff g f a₀ a₁ • fun x => gradFun g (paperPotential f) x) := rfl
    rw [hfun]
    have happ := congrArg (fun D => D c) hleib
    simpa only [add_apply, smul_apply, ContinuousLinearMap.smulRight_apply] using happ
  have hN0 : normGradSqFun g (paperPotential f) y ≠ 0 := by
    have hyp : y ≠ p := by
      intro hyp
      rw [hyp] at hy
      linarith
    exact normGradSq_ne_zero_of_ne hcrit hyp
  have hcoef : transportCoeff g f a₀ a₁ y = 1 / normGradSqFun g (paperPotential f) y := by
    unfold transportCoeff
    rw [levelCutoff_eq_one h01 hy]
  rw [cartan_formula_for_lie_deriv_metric]
  change g.inner y ((LeviCivita g) (fun x => transportField g f a₀ a₁ x) y a) b +
    g.inner y a ((LeviCivita g) (fun x => transportField g f a₀ a₁ x) y b) = _
  rw [hcov a, hcov b]
  simp only [map_add, map_smul, add_apply, smul_apply, smul_eq_mul]
  have h1 : g.inner y ((LeviCivita g) (fun x => gradFun g (paperPotential f) x) y a) b =
      hessFun g (paperPotential f) y a b :=
    (hessFun_eq_cov_grad g (paperPotential f).contMDiff y a b).symm
  have h2 : g.inner y a ((LeviCivita g) (fun x => gradFun g (paperPotential f) x) y b) =
      hessFun g (paperPotential f) y a b := by
    rw [g.symm, ← hessFun_eq_cov_grad g (paperPotential f).contMDiff y b a,
      hessFun_symm_of_boundaryless g (paperPotential f).contMDiff y b a]
  have h3 : g.inner y a (gradFun g (paperPotential f) y) = 0 := by
    rw [g.symm]
    exact ha
  rw [h1, h2, hb, h3, hcoef]
  field_simp
  ring

omit [SigmaCompactSpace M] in
/-- The flow of the transport field maps vectors tangent to a level above `a₁` to vectors
tangent to a level. -/
theorem transport_flow_tangent {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (hv : ContMDiff (model 3) (model 3).tangent ∞
      (fun x : M => (⟨x, transportField g f a₀ a₁ x⟩ : TangentBundle (model 3) M)))
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (transportField g f a₀ a₁))
    {x : M} (hx : a₁ < paperPotential f x) {s : ℝ} (hs : 0 ≤ s)
    (v : TangentSpace (model 3) x) (hvt : g.inner x (gradFun g (paperPotential f) x) v = 0) :
    g.inner (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s x)
        (gradFun g (paperPotential f) (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s x))
        (mfderiv (model 3) (model 3)
          (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s : M → M) x v) = 0 := by
  set Φ := curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s with hΦdef
  have hF := (paperPotential f).contMDiff
  -- `F ∘ Φ = F + s` near `x`
  have heq : (fun y => paperPotential f (Φ y)) =ᶠ[𝓝 x] fun y => paperPotential f y + s := by
    filter_upwards [(isOpen_lt continuous_const hF.continuous).mem_nhds hx] with y hy
    have hy' : a₁ < paperPotential f y := hy
    have h1 := transport_potential_curve hcrit hp h01 (curveAt_integralCurve _ hc y)
      (by rw [curveAt_zero]; exact hy'.le) hs
    rw [curveAt_zero] at h1
    exact h1
  have hFd : HasMFDerivAt (model 3) 𝓘(ℝ, ℝ) (paperPotential f) (Φ x)
      (mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) (Φ x)) :=
    (hF (Φ x)).mdifferentiableAt (by simp) |>.hasMFDerivAt
  have hΦd : HasMFDerivAt (model 3) (model 3) (Φ : M → M) x
      (mfderiv (model 3) (model 3) (Φ : M → M) x) :=
    (Φ.contMDiff x).mdifferentiableAt (by simp) |>.hasMFDerivAt
  have hcomp := hFd.comp x hΦd
  have hFx : HasMFDerivAt (model 3) 𝓘(ℝ, ℝ) (paperPotential f) x
      (mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) x) :=
    (hF x).mdifferentiableAt (by simp) |>.hasMFDerivAt
  have hshift : HasMFDerivAt 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) (fun r : ℝ => r + s) (paperPotential f x)
      (ContinuousLinearMap.id ℝ ℝ) :=
    hasMFDerivAt_iff_hasFDerivAt.mpr (HasFDerivAt.add_const s (hasFDerivAt_id (paperPotential f x)))
  have h1 := hcomp.mfderiv
  have h2 : mfderiv (model 3) 𝓘(ℝ, ℝ) ((paperPotential f) ∘ (Φ : M → M)) x =
      mfderiv (model 3) 𝓘(ℝ, ℝ) ((fun r : ℝ => r + s) ∘ (paperPotential f)) x :=
    heq.mfderiv_eq
  have h3 := (hshift.comp x hFx).mfderiv
  have hval : ((mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) (Φ x))
      ((mfderiv (model 3) (model 3) (Φ : M → M) x) v) : ℝ) =
      (mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) x v : ℝ) := by
    have := congrArg (fun L => L v) (h1.symm.trans (h2.trans h3))
    exact this
  have hzero : (mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) x v : ℝ) = 0 := by
    rw [← inner_gradFun]
    exact hvt
  rw [inner_gradFun]
  exact hval.trans hzero

omit [SigmaCompactSpace M] in
/-- The derivative of the transported metric: `d/ds g(dΦ_s v, dΦ_s w) = L_X g(dΦ_s v, dΦ_s w)`
for `s > 0`. -/
theorem transport_metric_hasDerivAt {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (hv : ContMDiff (model 3) (model 3).tangent ∞
      (fun x : M => (⟨x, transportField g f a₀ a₁ x⟩ : TangentBundle (model 3) M)))
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (transportField g f a₀ a₁))
    (x : M) (v w : TangentSpace (model 3) x) {t : ℝ} (ht : 0 < t) :
    HasDerivAt (fun s => g.inner (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s x)
        (mfderiv (model 3) (model 3)
          (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s : M → M) x v)
        (mfderiv (model 3) (model 3)
          (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s : M → M) x w))
      (lieDerivMetric g ⟨fun y => transportField g f a₀ a₁ y, transportField_smooth hcrit hp h01⟩
        (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc t x)
        (mfderiv (model 3) (model 3)
          (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc t : M → M) x v)
        (mfderiv (model 3) (model 3)
          (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc t : M → M) x w)) t := by
  have hjoint : ContMDiffOn (𝓘(ℝ, ℝ).prod (model 3)) (model 3) ∞
      (fun q : ℝ × M => (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc q.1 : M → M) q.2)
      (Set.Ioo (0 : ℝ) (t + 1) ×ˢ Set.univ) :=
    (contMDiff_curveAt (transportField g f a₀ a₁) hv hc).contMDiffOn
  have hode : ∀ y : M, ∀ s ∈ Set.Ioo (0 : ℝ) (t + 1),
      HasMFDerivWithinAt 𝓘(ℝ, ℝ) (model 3)
        (fun r : ℝ => (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc r : M → M) y)
        (Set.Ici (0 : ℝ)) s
        ((1 : ℝ →L[ℝ] ℝ).smulRight
          ((fun _ : ℝ => (⟨fun z => transportField g f a₀ a₁ z,
              transportField_smooth hcrit hp h01⟩ :
              Cₛ^∞⟮model 3; Model 3, (TangentSpace (model 3) : M → Type _)⟯)) s
            ((curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s : M → M) y))) :=
    fun y s _ => ((curveAt_integralCurve (transportField g f a₀ a₁) hc y) s).hasMFDerivWithinAt
  have h := DifferentialGeometry.Geometry.Riemannian.Variation.flow_metric_pairing_hasDerivWithinAt
    g (fun _ => ⟨fun z => transportField g f a₀ a₁ z, transportField_smooth hcrit hp h01⟩)
    (t + 1) (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc) hode hjoint t
    ⟨ht, by linarith⟩ x v w
  exact h.hasDerivAt (Ici_mem_nhds ht)
end BryantVerification.Roundness
