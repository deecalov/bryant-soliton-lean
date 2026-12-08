import BryantSymmetry.SolitonLevelRates
import BryantSymmetry.SmoothFamilyDerivative

/-!
# The rescaled level metrics of the soliton form a smooth family

In the setting of Part 67 (a complete flow `Ψ_s`, a regular level `Σ = {F = r}`, the embeddings
`ι_s = Ψ_s ∘ ι` and the transported level metrics `G_s = ι_s^* g`), the metrics `G_s` are jointly
smooth in `(s, y) ∈ ℝ × Σ` on smooth vector fields (`levelMetric_joint_smooth`): `G_s` is the
pullback of `g` along `Θ(s, ·)`, `Θ(s, y) = Ψ_s(y)` (Part 81, `tensor_eval_family_contMDiffAt`).

On the steady soliton, with the transport field `Y` of Part 54 and `u_s = r + s + 1 - F(p)`:

* `∂_s G_s(a, b) = L_Y g(dι_s a, dι_s b)` for `s > 0` (`levelMetric_transport_hasDerivAt`, from
  Part 54);
* the rescaled level metrics `γ_s = G_s / (c u_s)` of Part 75 are jointly smooth where `u_s > 1`
  (`levelFamily_joint_smooth`), and
  `∂_s γ_s(a, b) = (L_Y g(dι_s a, dι_s b) - G_s(a, b) / u_s) / (c u_s)`
  (`levelFamily_hasDerivAt`): the pullback of `T = L_Y g - g / u` divided by `c u_s`, as in
  Section 3 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264);
* hence (`levelFamily_evolving_data`) there are smooth `(0, 2)` tensor fields `h_s` on `Σ` with
  these values such that `∂_s ∇_ref^a γ_s = ∇_ref^a h_s` for every reference metric and order,
  and the reference norms of `γ_s` are jointly continuous: the first two hypotheses of the
  bootstrap of Parts 79-80 for the level family.
-/

set_option autoImplicit false
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Analysis.ODE DifferentialGeometry.Topology.Morse
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Roundness BryantVerification.LevelGeometry BryantVerification.MetricLimit
open BryantVerification.TensorPullback
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section General

variable {m : ℕ} {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ (MorseModel (m + 1)) H}
  [I.Boundaryless] {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M]

/-- **The transported level metrics are jointly smooth** in the parameter and the point. -/
theorem levelMetric_joint_smooth (g : SmoothRiemannianMetric I M)
    (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    (F : M → ℝ) (r : ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (V : Fin 2 → Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
        (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯)
      (q₀ : ℝ × LevelSetSpace F r),
      ContMDiffAt (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) 𝓘(ℝ, ℝ) ∞
        (fun q : ℝ × LevelSetSpace F r =>
          (metricTensorField (levelMetric g Y hc F r hF hreg q.1)) q.2
            (fun a : Fin 2 => V a q.2)) q₀ := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro V q₀
  have h := tensor_eval_family_contMDiffAt (metricTensorField g)
    (fun p : ℝ × LevelSetSpace F r ↦ flow Y hc p.1 p.2.1) (theta_smooth Y hc F r hF hreg) V q₀
  refine h.congr_of_eventuallyEq (Eventually.of_forall fun q => ?_)
  change (metricTensorField (levelMetric g Y hc F r hF hreg q.1)) q.2 (fun a : Fin 2 => V a q.2) =
    (metricTensorField g) (flow Y hc q.1 q.2.1)
      (fun j => mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I
        (fun p : ℝ × LevelSetSpace F r ↦ flow Y hc p.1 p.2.1) q ((0 : ℝ), V j q.2))
  rw [metricTensorField_apply, metricTensorField_apply, levelMetric_inner,
    iota_mfderiv Y hc F r hF hreg q.1 q.2 (V 0 q.2),
    iota_mfderiv Y hc F r hF hreg q.1 q.2 (V 1 q.2)]
  rfl

end General

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

/-- **The derivative of the transported level metrics of the soliton**:
`∂_s G_s(a, b) = L_Y g(dι_s a, dι_s b)` for `s > 0`. -/
theorem levelMetric_transport_hasDerivAt {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (r : ℝ) (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (y : LevelSetSpace (paperPotential f) r) (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y)
      {t : ℝ}, 0 < t →
      HasDerivAt (fun s : ℝ =>
          (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
            (paperPotential f).contMDiff hreg s).inner y a b)
        (lieDerivMetric g (transportSection (g := g) hcrit hp h01)
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r t y)
          (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
            (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r t) y a)
          (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
            (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r t) y b)) t := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro y a b t ht
  have hι : ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞
      (fun z : LevelSetSpace (paperPotential f) r ↦ z.1) :=
    contMDiff_levelSetInclusion (model 3) (paperPotential f) r (paperPotential f).contMDiff hreg
  have hv := (transportSection (g := g) hcrit hp h01).contMDiff
  -- the chain rule for `ι_s = Ψ_s ∘ ι`
  have hch : ∀ (s : ℝ) (w : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y w =
        mfderiv (model 3) (model 3)
          (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s : M → M) y.1
          (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
            (fun z : LevelSetSpace (paperPotential f) r ↦ z.1) y w) := by
    intro s w
    have he : iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s =
        (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s : M → M) ∘
          (fun z : LevelSetSpace (paperPotential f) r ↦ z.1) := by
      funext z
      rfl
    have hcomp := mfderiv_comp y
      (((curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s).contMDiff y.1).mdifferentiableAt
        (by simp))
      ((hι y).mdifferentiableAt (by simp))
    rw [he, hcomp]
    rfl
  have h := transport_metric_hasDerivAt (g := g) hcrit hp h01 hv hc y.1
    (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
      (fun z : LevelSetSpace (paperPotential f) r ↦ z.1) y a)
    (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
      (fun z : LevelSetSpace (paperPotential f) r ↦ z.1) y b) ht
  have hfun : (fun s : ℝ =>
      (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
        (paperPotential f).contMDiff hreg s).inner y a b) =
      fun s : ℝ => g.inner (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s y.1)
        (mfderiv (model 3) (model 3)
          (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s : M → M) y.1
          (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
            (fun z : LevelSetSpace (paperPotential f) r ↦ z.1) y a))
        (mfderiv (model 3) (model 3)
          (curveAtDiffeomorph (transportField g f a₀ a₁) hv hc s : M → M) y.1
          (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
            (fun z : LevelSetSpace (paperPotential f) r ↦ z.1) y b)) := by
    funext s
    rw [levelMetric_inner, hch s a, hch s b]
    rfl
  rw [hfun, hch t a, hch t b]
  exact h

/-- **The rescaled level metrics of the soliton are jointly smooth** where `u_s > 1`. -/
theorem levelFamily_joint_smooth {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (r : ℝ) (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {c : ℝ} (hc0 : 0 < c) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (V : Fin 2 → Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
        (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯)
      (t : ℝ), 1 < r + t + (1 - paperPotential f p) →
      ∀ y : LevelSetSpace (paperPotential f) r,
      ContMDiffAt (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel 2)) 𝓘(ℝ, ℝ) ∞
        (fun q : ℝ × LevelSetSpace (paperPotential f) r =>
          (metricTensorField (levelFamily g f hcrit hp h01 hc r hreg hc0 q.1)) q.2
            (fun a : Fin 2 => V a q.2)) (t, y) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro V t ht y
  set κ := 1 - paperPotential f p with hκdef
  have hG := levelMetric_joint_smooth g (transportSection (g := g) hcrit hp h01) hc
    (paperPotential f) r (paperPotential f).contMDiff hreg V (t, y)
  have hcoef : ContMDiffAt (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel 2)) 𝓘(ℝ, ℝ) ∞
      (fun q : ℝ × LevelSetSpace (paperPotential f) r => 1 / (c * (r + q.1 + κ))) (t, y) := by
    have h1 : ContDiffAt ℝ ∞ (fun s : ℝ => 1 / (c * (r + s + κ))) t := by
      have hne : c * (r + t + κ) ≠ 0 := by
        have : 0 < r + t + κ := by linarith
        positivity
      exact contDiffAt_const.div
        (contDiffAt_const.mul ((contDiffAt_const.add contDiffAt_id).add contDiffAt_const)) hne
    have hfst : ContMDiffAt (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel 2)) 𝓘(ℝ, ℝ) ∞
        (fun q : ℝ × LevelSetSpace (paperPotential f) r => q.1) (t, y) := contMDiffAt_fst
    exact ContMDiffAt.comp (t, y)
      (f := fun q : ℝ × LevelSetSpace (paperPotential f) r => q.1)
      (g := fun s : ℝ => 1 / (c * (r + s + κ))) h1.contMDiffAt hfst
  have hev : (fun q : ℝ × LevelSetSpace (paperPotential f) r =>
        (metricTensorField (levelFamily g f hcrit hp h01 hc r hreg hc0 q.1)) q.2
          (fun a : Fin 2 => V a q.2)) =ᶠ[𝓝 (t, y)]
      fun q : ℝ × LevelSetSpace (paperPotential f) r => 1 / (c * (r + q.1 + κ)) *
        (metricTensorField (levelMetric g (transportSection (g := g) hcrit hp h01) hc
          (paperPotential f) r (paperPotential f).contMDiff hreg q.1)) q.2
          (fun a : Fin 2 => V a q.2) := by
    have hopen : {q : ℝ × LevelSetSpace (paperPotential f) r | 1 < r + q.1 + κ} ∈ 𝓝 (t, y) :=
      (isOpen_lt continuous_const
        ((continuous_const.add continuous_fst).add continuous_const)).mem_nhds ht
    filter_upwards [hopen] with q hq
    have hq' : (1 : ℝ) < r + q.1 + κ := hq
    rw [metricTensorField_apply, metricTensorField_apply,
      levelFamily_inner g f hcrit hp h01 hc r hreg hc0 q.1 q.2 _ _]
    have hsc : levelScale f p r q.1 = r + q.1 + κ := max_eq_right hq'.le
    rw [hsc]
  exact (hcoef.mul hG).congr_of_eventuallyEq hev

omit [IsManifold (model 3) ∞ M] [T2Space M] in
/-- The derivative of a function divided by `c (r + s + κ)`:
`∂_s [G(s) / (c u_s)] = (G'(s) - G(s) / u_s) / (c u_s)`, `u_s = r + s + κ`. -/
theorem hasDerivAt_rescaled {G : ℝ → ℝ} {L c r κ t : ℝ} (hc0 : 0 < c) (hu : 0 < r + t + κ)
    (hG : HasDerivAt G L t) :
    HasDerivAt (fun s : ℝ => (c * (r + s + κ))⁻¹ * G s)
      (1 / (c * (r + t + κ)) * (L - 1 / (r + t + κ) * G t)) t := by
  have hne : c * (r + t + κ) ≠ 0 := by positivity
  have h0 : HasDerivAt (fun s : ℝ => r + s + κ) 1 t :=
    ((hasDerivAt_id' t).const_add r).add_const κ
  have h1 : HasDerivAt (fun s : ℝ => c * (r + s + κ)) c t := by
    simpa using h0.const_mul c
  have hprod : HasDerivAt (fun s : ℝ => (c * (r + s + κ))⁻¹ * G s)
      (-c / (c * (r + t + κ)) ^ 2 * G t + (c * (r + t + κ))⁻¹ * L) t := (h1.inv hne).mul hG
  refine hprod.congr_deriv ?_
  have hc' : c ≠ 0 := hc0.ne'
  have hu' : r + t + κ ≠ 0 := hu.ne'
  field_simp
  ring

/-- **The derivative of the rescaled level metrics of the soliton**:
`∂_s γ_s(a, b) = (L_Y g(dι_s a, dι_s b) - G_s(a, b) / u_s) / (c u_s)`. -/
theorem levelFamily_hasDerivAt {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (r : ℝ) (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {c : ℝ} (hc0 : 0 < c) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (y : LevelSetSpace (paperPotential f) r) (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y)
      {t : ℝ}, 0 < t → 1 < r + t + (1 - paperPotential f p) →
      HasDerivAt (fun s : ℝ => (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y a b)
        (1 / (c * (r + t + (1 - paperPotential f p))) *
          (lieDerivMetric g (transportSection (g := g) hcrit hp h01)
              (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r t y)
              (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r t) y a)
              (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r t) y b) -
            1 / (r + t + (1 - paperPotential f p)) *
              (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
                (paperPotential f).contMDiff hreg t).inner y a b)) t := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro y a b t ht0 ht
  set κ := 1 - paperPotential f p with hκdef
  have hu : 0 < r + t + κ := by linarith
  have hG := levelMetric_transport_hasDerivAt (g := g) hcrit hp h01 hc r hreg y a b ht0
  have hprod := hasDerivAt_rescaled hc0 hu hG
  have hev : (fun s : ℝ => (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y a b) =ᶠ[𝓝 t]
      fun s : ℝ => (c * (r + s + κ))⁻¹ *
        (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
          (paperPotential f).contMDiff hreg s).inner y a b := by
    have hopen : {s : ℝ | 1 < r + s + κ} ∈ 𝓝 t :=
      (isOpen_lt continuous_const
        ((continuous_const.add continuous_id).add continuous_const)).mem_nhds ht
    filter_upwards [hopen] with s hs
    have hs' : (1 : ℝ) < r + s + κ := hs
    rw [levelFamily_inner g f hcrit hp h01 hc r hreg hc0 s y a b]
    have hsc : levelScale f p r s = r + s + κ := max_eq_right hs'.le
    rw [hsc, one_div]
  exact hprod.congr_of_eventuallyEq hev

/-- **The level family of the soliton has the first two hypotheses of the bootstrap of
Parts 79-80**: smooth tensor fields `h_s` on the level with the values
`∂_s γ_s = ι_s^*(L_Y g - g / u_s) / (c u_s)`, the derivative in the parameter of all the reference
covariant derivatives of `γ_s`, and the joint continuity of the reference norms.  In tensor
form: `h_s = ι_s^* T / (c u_s)` for every ambient `(0, 2)` tensor field `T` which equals
`L_Y g - g / u_s` on the vectors tangent to the level `r + s`. -/
theorem levelFamily_evolving_data {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (r : ℝ) (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {c : ℝ} (hc0 : 0 < c) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∃ h : ℝ → Tensor0SField (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) r) ∞ 2,
      (∀ s : ℝ, 0 < s → 1 < r + s + (1 - paperPotential f p) →
        ∀ (y : LevelSetSpace (paperPotential f) r) (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
          (h s) y ![a, b] =
            1 / (c * (r + s + (1 - paperPotential f p))) *
              (lieDerivMetric g (transportSection (g := g) hcrit hp h01)
                  (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
                  (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                    (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y a)
                  (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                    (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y
                    b) -
                1 / (r + s + (1 - paperPotential f p)) *
                  (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
                    (paperPotential f).contMDiff hreg s).inner y a b)) ∧
      (∀ s : ℝ, 0 < s → 1 < r + s + (1 - paperPotential f p) →
        ∀ T : Tensor0SField (I := model 3) (M := M) ∞ 2,
          (∀ (y : LevelSetSpace (paperPotential f) r)
            (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
            T (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
                ![mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                    (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y a,
                  mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                    (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y
                    b] =
              lieDerivMetric g (transportSection (g := g) hcrit hp h01)
                  (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
                  (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                    (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y a)
                  (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                    (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y
                    b) -
                1 / (r + s + (1 - paperPotential f p)) *
                  g.inner
                    (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
                    (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y
                      a)
                    (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y
                      b)) →
          h s = (1 / (c * (r + s + (1 - paperPotential f p)))) •
            pullbackTensorField
              (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
              (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
                (paperPotential f).contMDiff hreg s) T) ∧
      (∀ (gRef : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r))
        (a : ℕ) (y : LevelSetSpace (paperPotential f) r) (s : ℝ),
        1 < r + s + (1 - paperPotential f p) →
        ∀ v : Fin (a + 2) → TangentSpace 𝓘(ℝ, MorseModel 2) y,
          HasDerivAt (fun r' : ℝ => metricCovDeriv (I := 𝓘(ℝ, MorseModel 2))
              (levelFamily g f hcrit hp h01 hc r hreg hc0 r') gRef a y v)
            ((covDerivOfField (I := 𝓘(ℝ, MorseModel 2)) gRef (h s) a) y v) s) ∧
      ∀ (g₀ gRef : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2)
          (LevelSetSpace (paperPotential f) r)) (a : ℕ),
        ContinuousOn (fun q : ℝ × LevelSetSpace (paperPotential f) r =>
            metricDerivNorm a (levelFamily g f hcrit hp h01 hc r hreg hc0 q.1) g₀ gRef q.2)
          ({s : ℝ | 1 < r + s + (1 - paperPotential f p)} ×ˢ
            (univ : Set (LevelSetSpace (paperPotential f) r))) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  have hTopen : IsOpen {s : ℝ | 1 < r + s + (1 - paperPotential f p)} :=
    isOpen_lt continuous_const ((continuous_const.add continuous_id).add continuous_const)
  obtain ⟨h, hh, hd, hcn⟩ := evolving_data_of_smooth_family
    (fun s => levelFamily g f hcrit hp h01 hc r hreg hc0 s) hTopen
    (fun V t ht y => levelFamily_joint_smooth (g := g) hcrit hp h01 hc r hreg hc0 V t ht y)
  have hval : ∀ s : ℝ, 0 < s → 1 < r + s + (1 - paperPotential f p) →
      ∀ (y : LevelSetSpace (paperPotential f) r) (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
        (h s) y ![a, b] =
          1 / (c * (r + s + (1 - paperPotential f p))) *
            (lieDerivMetric g (transportSection (g := g) hcrit hp h01)
                (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
                (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                  (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y a)
                (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                  (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y
                  b) -
              1 / (r + s + (1 - paperPotential f p)) *
                (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
                  (paperPotential f).contMDiff hreg s).inner y a b) := by
    intro s hs0 hs y a b
    have h1 := hh s hs y ![a, b]
    have h2 := levelFamily_hasDerivAt (g := g) hcrit hp h01 hc r hreg hc0 y a b hs0 hs
    refine h1.unique (h2.congr_of_eventuallyEq (Eventually.of_forall fun r' => ?_))
    change (metricTensorField (levelFamily g f hcrit hp h01 hc r hreg hc0 r')) y ![a, b] =
      (levelFamily g f hcrit hp h01 hc r hreg hc0 r').inner y a b
    rw [metricTensorField_apply]
    rfl
  refine ⟨h, hval, fun s hs0 hs T hT => ?_, fun gRef a y s hs v => hd gRef a y s hs v, hcn⟩
  refine DFunLike.ext _ _ fun y => ?_
  refine ContinuousMultilinearMap.ext fun v => ?_
  obtain ⟨a, b, rfl⟩ : ∃ a b : TangentSpace 𝓘(ℝ, MorseModel 2) y, v = ![a, b] :=
    ⟨v 0, v 1, by funext i; fin_cases i <;> rfl⟩
  have hsl : (fun j : Fin 2 => mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y
        ((![a, b] : Fin 2 → TangentSpace 𝓘(ℝ, MorseModel 2) y) j)) =
      ![mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y a,
        mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y b] := by
    funext i
    fin_cases i <;> rfl
  have hpb := pullbackTensorField_apply
    (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
    (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s) T y ![a, b]
  rw [hsl, hT y a b] at hpb
  refine (hval s hs0 hs y a b).trans ?_
  change _ = 1 / (c * (r + s + (1 - paperPotential f p))) *
    (pullbackTensorField
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
      (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
        (paperPotential f).contMDiff hreg s) T) y ![a, b]
  rw [hpb, levelMetric_inner]

end BryantVerification.LevelLift