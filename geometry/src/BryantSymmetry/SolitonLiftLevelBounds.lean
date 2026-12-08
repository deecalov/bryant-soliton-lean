import BryantSymmetry.KillingFamilyBounds
import BryantSymmetry.LiftSecondDerivative
import BryantSymmetry.SolitonLevelDerivativeBounds
import BryantSymmetry.SolitonLevelFrame
import BryantSymmetry.SolitonLevelFamilyBounds

/-!
# The lifted Killing fields on the levels: the components tangent to the levels

Let `U` be the lift of a vector field `Ū` of the level `{F = r}` of the steady soliton along the
transport flow, `ι_s` the embedding onto the level `{F = r + s}`, `G_s = ι_s^* g` and
`γ_s = G_s / (c u_s)` the rescaled level metrics.  Above the cut-off of the lift:

* `ι_s^* (g(U, ·)) = G_s(Ū, ·)` and `ι_s^* (L_U g) = L_Ū G_s` as tensor fields
  (`steady_lift_pullback_flat`, `steady_lift_pullback_lie`);
* by the Gauss formula of Part 82, whose corrections vanish because `g(U, ∇F) = 0` and
  `(L_U g)(∇F, T) = 0` for `T` tangent to the level,

  `g(D_{dι a} U, dι b) = (∇^{G_s} G_s(Ū, ·))(a, b)`,
  `(∇ L_U g)(dι a, dι b, dι e) = (∇^{G_s} L_Ū G_s)(a, b, e)`

  (`steady_lift_nabla_flat_tangent`, `steady_lift_nabla_lie_tangent`).

If `γ_s` converges in `C¹` with the rate `s^(-1/8)` to a metric `γ̄`, is bounded in every `C^q`
and `Ū` is a Killing field of `γ̄`, then for all large `s` and all vectors tangent to the level
`{F = r + s}` (`steady_lift_tangential_bounds`, from the estimates of the family and the
rescaling):

  `|U|² ≤ C c u_s`,  `|g(D_a U, b)| ≤ C |a| |b|`,
  `|(∇ L_U g)(a, b, e)| ≤ C s^(-1/16) (c u_s)^(-1/2) |a| |b| |e|`.

The last one is the rate `u^(-9/16)` of the proof of Proposition 3.2 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) on the tangential components.
-/

set_option autoImplicit false
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Analysis.ODE DifferentialGeometry.Topology.Morse
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Geometry.Tensor
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Roundness BryantVerification.LevelGeometry BryantVerification.MetricLimit
open BryantVerification.TensorPullback
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

/-! ### The pullbacks of the dual form and of the Lie derivative -/

/-- **The pullback of the dual one-form of the lifted field**: `ι_s^* g(U, ·) = G_s(Ū, ·)`. -/
theorem steady_lift_pullback_flat {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {a₂ a₃ : ℝ} (h2 : a₁ < a₂) (h23 : a₂ < a₃) {s : ℝ} (hs : a₃ ≤ r + s) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯),
    pullbackTensorField
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
        (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
          (paperPotential f).contMDiff hreg s)
        (metricFlatTensor g (liftField (transportSection (g := g) hcrit hp h01) hc har
          (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub)) =
      metricFlatTensor (levelMetric g (transportSection (g := g) hcrit hp h01) hc
        (paperPotential f) r (paperPotential f).contMDiff hreg s) Ub := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro Ub
  refine DFunLike.ext _ _ (fun y => ?_)
  refine tensor0SSpace_ext (I := 𝓘(ℝ, MorseModel 2)) 1 y (fun v => ?_)
  rw [pullbackTensorField_apply, metricFlatTensor_apply, metricFlatTensor_apply]
  exact liftField_inner g (transportSection (g := g) hcrit hp h01) hc har
    (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 hs Ub y (v 0)

/-- **The pullback of the Lie derivative along the lifted field**: `ι_s^* L_U g = L_Ū G_s`. -/
theorem steady_lift_pullback_lie {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {a₂ a₃ : ℝ} (h2 : a₁ < a₂) (h23 : a₂ < a₃)
    (hproper : IsProperMap (paperPotential f : M → ℝ))
    [CompactSpace (LevelSetSpace (paperPotential f) r)] {s : ℝ} (hs : a₃ ≤ r + s) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯),
    pullbackTensorField
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
        (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
          (paperPotential f).contMDiff hreg s)
        (metricLieTensor g (liftField (transportSection (g := g) hcrit hp h01) hc har
          (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub)) =
      metricLieTensor (levelMetric g (transportSection (g := g) hcrit hp h01) hc
        (paperPotential f) r (paperPotential f).contMDiff hreg s) Ub := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro Ub
  refine DFunLike.ext _ _ (fun y => ?_)
  refine tensor0SSpace_ext (I := 𝓘(ℝ, MorseModel 2)) 2 y (fun v => ?_)
  have hv : v = vec2 (v 0) (v 1) := by
    funext i
    fin_cases i <;> rfl
  have hslots : (fun j : Fin 2 => mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y
        (vec2 (v 0) (v 1) j)) =
      vec2 (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y (v 0))
        (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y (v 1)) := by
    funext j
    fin_cases j <;> rfl
  rw [hv, pullbackTensorField_apply, hslots, metricLieTensor_apply, metricLieTensor_apply]
  exact liftField_lie g (transportSection (g := g) hcrit hp h01) hc har
    (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 hs Ub
    (steady_lift_complete hcrit hp h01 har hc hreg h2 h23 hproper Ub) y (v 0) (v 1)

/-! ### The Gauss formula for the lifted field -/

/-- **The covariant derivative of the lifted field on vectors tangent to a level** is the
covariant derivative of the field of the level in the transported level metric. -/
theorem steady_lift_nabla_flat_tangent (hsol : gradientRicciSoliton g f 0) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {a₂ a₃ : ℝ} (h2 : a₁ < a₂) (h23 : a₂ < a₃) {s : ℝ} (hs : a₃ ≤ r + s) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯)
      (y : LevelSetSpace (paperPotential f) r) (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
    g.inner (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
        (LeviCivita g (liftField (transportSection (g := g) hcrit hp h01) hc har
            (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub)
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
          (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
            (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y a))
        (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y b) =
      metricNabla0S (levelMetric g (transportSection (g := g) hcrit hp h01) hc
          (paperPotential f) r (paperPotential f).contMDiff hreg s)
        (metricFlatTensor (levelMetric g (transportSection (g := g) hcrit hp h01) hc
          (paperPotential f) r (paperPotential f).contMDiff hreg s) Ub) y (vec2 a b) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro Ub y a b
  have hs1 : a₁ < r + s := by linarith
  have hgauss := steady_level_nabla_pullback hcrit hp h01 (metricRicci g)
    (fun x _ u v => metricRicci_eq_hessian hsol x u v) hs1.le
    (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s)
    (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s)
    (fun z u v => (levelMetric_inner g (transportSection (g := g) hcrit hp h01) hc
      (paperPotential f) r (paperPotential f).contMDiff hreg s z u v).symm)
    (iota_level hcrit hp h01 har hc hs1)
    (metricFlatTensor g (liftField (transportSection (g := g) hcrit hp h01) hc har
      (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub))
  rw [steady_lift_pullback_flat hcrit hp h01 har hc hreg h2 h23 hs Ub] at hgauss
  rw [hgauss, pullbackTensorField_apply]
  have hslots : (fun j : Fin 2 => mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y
        (vec2 a b j)) =
      Fin.cons (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y a)
        (fun _ : Fin 1 => mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y b) := by
    funext j
    fin_cases j <;> rfl
  rw [hslots, gaussOp_apply, Fin.sum_univ_one]
  have hupd : ∀ (x : M) (c w : TangentSpace (model 3) x),
      Function.update (fun _ : Fin 1 => c) 0 w = fun _ : Fin 1 => w := by
    intro x c w
    funext i
    rw [Subsingleton.elim i 0, Function.update_self]
  have htan := steady_lift_tangent hcrit hp h01 har hc hreg h2 h23 Ub
    (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
  have hUY : metricFlatTensor g (liftField (transportSection (g := g) hcrit hp h01) hc har
      (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub)
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
      (fun _ : Fin 1 => transportSection (g := g) hcrit hp h01
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)) = 0 := by
    rw [metricFlatTensor_apply]
    change g.inner _ _ (transportCoeff g f a₀ a₁ _ • gradFun g (paperPotential f) _) = 0
    rw [map_smul]
    change _ • g.inner _ _ (potentialGradientSection g f _) = 0
    rw [htan, smul_zero]
  rw [hupd, hUY, mul_zero, sub_zero, cons_single_eq_vec2, metricNabla_flat_apply]

/-- **The covariant derivative of the Lie derivative on vectors tangent to a level** is the
covariant derivative of the Lie derivative of the transported level metric. -/
theorem steady_lift_nabla_lie_tangent (hsol : gradientRicciSoliton g f 0) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {a₂ a₃ : ℝ} (h2 : a₁ < a₂) (h23 : a₂ < a₃)
    (hproper : IsProperMap (paperPotential f : M → ℝ))
    [CompactSpace (LevelSetSpace (paperPotential f) r)] {s : ℝ} (hs : a₃ < r + s) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯)
      (y : LevelSetSpace (paperPotential f) r) (a b e : TangentSpace 𝓘(ℝ, MorseModel 2) y),
    metricNabla0S g (metricLieTensor g (liftField (transportSection (g := g) hcrit hp h01) hc har
          (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub))
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
        (vec3
          (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
            (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y a)
          (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
            (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y b)
          (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
            (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y e)) =
      metricNabla0S (levelMetric g (transportSection (g := g) hcrit hp h01) hc
          (paperPotential f) r (paperPotential f).contMDiff hreg s)
        (metricLieTensor (levelMetric g (transportSection (g := g) hcrit hp h01) hc
          (paperPotential f) r (paperPotential f).contMDiff hreg s) Ub) y (vec3 a b e) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro Ub y a b e
  have hs1 : a₁ < r + s := by linarith
  have hlevel := iota_level (g := g) hcrit hp h01 har hc hs1
  have hgauss := steady_level_nabla_pullback hcrit hp h01 (metricRicci g)
    (fun x _ u v => metricRicci_eq_hessian hsol x u v) hs1.le
    (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s)
    (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s)
    (fun z u v => (levelMetric_inner g (transportSection (g := g) hcrit hp h01) hc
      (paperPotential f) r (paperPotential f).contMDiff hreg s z u v).symm)
    hlevel
    (metricLieTensor g (liftField (transportSection (g := g) hcrit hp h01) hc har
      (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub))
  rw [steady_lift_pullback_lie hcrit hp h01 har hc hreg h2 h23 hproper hs.le Ub] at hgauss
  rw [hgauss, pullbackTensorField_apply]
  set x := iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y with hx
  set U := liftField (transportSection (g := g) hcrit hp h01) hc har
    (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub with hUdef
  set da := mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
    (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y a with hda
  set db := mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
    (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y b with hdb
  set de := mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
    (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y e with hde
  have hslots : (fun j : Fin 3 => mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y
        (vec3 a b e j)) = Fin.cons da (vec2 db de) := by
    funext j
    fin_cases j <;> rfl
  rw [hslots, gaussOp_apply, Fin.sum_univ_two]
  -- the Lie derivative with a slot along the transport field vanishes on tangent vectors
  have hFx : paperPotential f x = r + s := hlevel y
  have hUev : (fun z => g.inner z (U z) (potentialGradientSection g f z)) =ᶠ[𝓝 x]
      fun _ => (0 : ℝ) :=
    Filter.Eventually.of_forall
      (fun z => steady_lift_tangent hcrit hp h01 har hc hreg h2 h23 Ub z)
  obtain ⟨φ, hφ⟩ := steady_lift_bracket hcrit hp h01 har hc hreg h2 h23 Ub
    (x := x) (by rw [hFx]; exact hs)
  have horth : ∀ w : TangentSpace 𝓘(ℝ, MorseModel 2) y,
      g.inner x (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y w)
        (potentialGradientSection g f x) = 0 := by
    intro w
    rw [g.symm]
    exact level_tangent_orthogonal (iota_smooth (transportSection (g := g) hcrit hp h01) hc
      (paperPotential f) r (paperPotential f).contMDiff hreg s) hlevel y w
  have hYT : ∀ w : TangentSpace 𝓘(ℝ, MorseModel 2) y,
      lieDerivMetric g U x (transportSection (g := g) hcrit hp h01 x)
        (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y w) = 0 := by
    intro w
    have h0 := lie_normal_tangent g f hsol U hUev hφ _ (horth w)
    change lieDerivMetric g U x
      (transportCoeff g f a₀ a₁ x • potentialGradientSection g f x) _ = 0
    rw [map_smul]
    change transportCoeff g f a₀ a₁ x • lieDerivMetric g U x (potentialGradientSection g f x)
      (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y w) = 0
    rw [h0, smul_zero]
  have hupd0 : Function.update (vec2 db de) 0 (transportSection (g := g) hcrit hp h01 x) =
      vec2 (transportSection (g := g) hcrit hp h01 x) de := by
    funext i
    fin_cases i <;> simp [vec2, Function.update]
  have hupd1 : Function.update (vec2 db de) 1 (transportSection (g := g) hcrit hp h01 x) =
      vec2 db (transportSection (g := g) hcrit hp h01 x) := by
    funext i
    fin_cases i <;> simp [vec2, Function.update]
  have hcons : (Fin.cons da (vec2 db de) : Fin 3 → TangentSpace (model 3) x) =
      vec3 da db de := by
    funext i
    fin_cases i <;> rfl
  rw [hupd0, hupd1, metricLieTensor_apply, metricLieTensor_apply, hYT e,
    lieDerivMetric_symm g U x db (transportSection (g := g) hcrit hp h01 x), hYT b, mul_zero,
    mul_zero, add_zero, sub_zero, hcons]

/-! ### The bounds on the vectors tangent to the levels -/

/-- **The lifted Killing fields on the tangent vectors of the far levels.**  For a Killing field
`Ū` of the limit `γ̄` of the rescaled level metrics: beyond some level, `|U|² ≤ C c u_s`,
`|g(D_a U, b)| ≤ C |a| |b|` and `|(∇ L_U g)(a, b, e)| ≤ C s^(-1/16) (c u_s)^(-1/2) |a| |b| |e|`
for the vectors tangent to the level `{F = r + s}`. -/
theorem steady_lift_tangential_bounds (hsol : gradientRicciSoliton g f 0) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    (hproper : IsProperMap (paperPotential f : M → ℝ))
    [CompactSpace (LevelSetSpace (paperPotential f) r)]
    {c s₀ : ℝ} (hc0 : 0 < c) (hs₀ : 0 < s₀) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (γbar : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r))
      (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
        (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯)
      {A : ℝ},
    (∀ (y : LevelSetSpace (paperPotential f) r) (v w : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      lieDerivMetric γbar Ub y v w = 0) →
    (∀ a : ℕ, a ≤ 1 → ∀ s, s₀ ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
      metricDerivNorm a (levelFamily g f hcrit hp h01 hc r hreg hc0 s) γbar γbar y ≤
        A * s ^ (-(1 / 8 : ℝ))) →
    (∀ q : ℕ, ∃ C : ℝ, ∀ s, s₀ ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
      metricCovDerivNorm q (levelFamily g f hcrit hp h01 hc r hreg hc0 s) γbar y ≤ C) →
    ∃ S C : ℝ, s₀ < S ∧ 1 ≤ S ∧ 0 ≤ C ∧ ∀ s, S ≤ s →
      ∀ y : LevelSetSpace (paperPotential f) r,
      g.inner (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
          (liftField (transportSection (g := g) hcrit hp h01) hc har
            (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
            (lt_add_of_pos_right r hs₀) Ub
            (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y))
          (liftField (transportSection (g := g) hcrit hp h01) hc har
            (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
            (lt_add_of_pos_right r hs₀) Ub
            (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)) ≤
        C * (c * levelScale f p r s) ∧
      (∀ a b : TangentSpace 𝓘(ℝ, MorseModel 2) y,
        |g.inner (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
            (LeviCivita g (liftField (transportSection (g := g) hcrit hp h01) hc har
                (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
                (lt_add_of_pos_right r hs₀) Ub)
              (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
              (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y a))
            (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
              (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y b)| ≤
          C * (Real.sqrt ((levelMetric g (transportSection (g := g) hcrit hp h01) hc
                (paperPotential f) r (paperPotential f).contMDiff hreg s).inner y a a) *
            Real.sqrt ((levelMetric g (transportSection (g := g) hcrit hp h01) hc
                (paperPotential f) r (paperPotential f).contMDiff hreg s).inner y b b))) ∧
      (∀ a b e : TangentSpace 𝓘(ℝ, MorseModel 2) y,
        |metricNabla0S g (metricLieTensor g (liftField (transportSection (g := g) hcrit hp h01)
              hc har (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
              (lt_add_of_pos_right r hs₀) Ub))
            (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
            (vec3
              (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y a)
              (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y b)
              (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
                (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y
                e))| ≤
          C * s ^ (-(1 / 16 : ℝ)) * Real.sqrt (1 / (c * levelScale f p r s)) *
            (Real.sqrt ((levelMetric g (transportSection (g := g) hcrit hp h01) hc
                (paperPotential f) r (paperPotential f).contMDiff hreg s).inner y a a) *
              Real.sqrt ((levelMetric g (transportSection (g := g) hcrit hp h01) hc
                (paperPotential f) r (paperPotential f).contMDiff hreg s).inner y b b) *
              Real.sqrt ((levelMetric g (transportSection (g := g) hcrit hp h01) hc
                (paperPotential f) r (paperPotential f).contMDiff hreg s).inner y e e))) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro γbar Ub A hkill hrate hbdd
  have : NeZero (Module.finrank ℝ (MorseModel 2)) := ⟨by simp [MorseModel]⟩
  obtain ⟨S, C, hS0, hS1, hC, hK⟩ := killing_family_bounds γbar Ub hkill
    (fun s => levelFamily g f hcrit hp h01 hc r hreg hc0 s) (ε := 1 / 8) (by norm_num)
    hrate hbdd
  refine ⟨S + 1, C, by linarith, by linarith, hC, fun s hs y => ?_⟩
  have hsS : S ≤ s := by linarith
  have hs₀s : s₀ < s := by linarith
  obtain ⟨-, hT1, hT2, hT3⟩ := hK s hsS y
  have hL : 0 < c * levelScale f p r s := mul_pos hc0 (levelScale_pos f p r s)
  have hlam : (0 : ℝ) < 1 / (c * levelScale f p r s) := one_div_pos.mpr hL
  have h3 : r + s₀ ≤ r + s := by linarith
  have h3' : r + s₀ < r + s := by linarith
  refine ⟨?_, fun a b => ?_, fun a b e => ?_⟩
  · -- the length of the lifted field
    rw [← liftField_related (transportSection (g := g) hcrit hp h01) hc har
      (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
      (lt_add_of_pos_right r hs₀) h3 Ub y,
      ← levelMetric_inner g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
        (paperPotential f).contMDiff hreg s y (Ub y) (Ub y)]
    rw [levelFamily_inner] at hT3
    have h1 := mul_le_mul_of_nonneg_left hT3 hL.le
    rw [← mul_assoc, mul_one_div_cancel hL.ne', one_mul] at h1
    linarith
  · rw [steady_lift_nabla_flat_tangent hsol hcrit hp h01 har hc hreg har
      (lt_add_of_pos_right r hs₀) h3 Ub y a b]
    have hv : vec2 a b = ![a, b] := by
      funext i
      fin_cases i <;> rfl
    rw [hv]
    exact flat_bound_of_scale (levelMetric g (transportSection (g := g) hcrit hp h01) hc
      (paperPotential f) r (paperPotential f).contMDiff hreg s) hlam Ub y hT2 a b
  · rw [steady_lift_nabla_lie_tangent hsol hcrit hp h01 har hc hreg har
      (lt_add_of_pos_right r hs₀) hproper h3' Ub y a b e]
    have hv : vec3 a b e = ![a, b, e] := by
      funext i
      fin_cases i <;> rfl
    have he : (-(1 / 8 / 2) : ℝ) = -(1 / 16) := by norm_num
    rw [he] at hT1
    rw [hv]
    exact lie_nabla_bound_of_scale (levelMetric g (transportSection (g := g) hcrit hp h01) hc
      (paperPotential f) r (paperPotential f).contMDiff hreg s) hlam Ub y hT1 a b e

/-- **The tangential bounds at the points of the far levels**, in terms of the point: for
`F(x) ≥ r + S` and vectors orthogonal to `∇F` at `x`. -/
theorem steady_lift_tangential_ambient (hsol : gradientRicciSoliton g f 0) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    (hproper : IsProperMap (paperPotential f : M → ℝ))
    [CompactSpace (LevelSetSpace (paperPotential f) r)]
    {c s₀ : ℝ} (hc0 : 0 < c) (hs₀ : 0 < s₀) (hκ : 1 ≤ r + s₀ + (1 - paperPotential f p)) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (γbar : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r))
      (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
        (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯)
      {A : ℝ},
    (∀ (y : LevelSetSpace (paperPotential f) r) (v w : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      lieDerivMetric γbar Ub y v w = 0) →
    (∀ a : ℕ, a ≤ 1 → ∀ s, s₀ ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
      metricDerivNorm a (levelFamily g f hcrit hp h01 hc r hreg hc0 s) γbar γbar y ≤
        A * s ^ (-(1 / 8 : ℝ))) →
    (∀ q : ℕ, ∃ C : ℝ, ∀ s, s₀ ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
      metricCovDerivNorm q (levelFamily g f hcrit hp h01 hc r hreg hc0 s) γbar y ≤ C) →
    ∃ S C : ℝ, s₀ < S ∧ 1 ≤ S ∧ 0 ≤ C ∧ ∀ x : M, r + S ≤ paperPotential f x →
      g.inner x
          (liftField (transportSection (g := g) hcrit hp h01) hc har
            (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
            (lt_add_of_pos_right r hs₀) Ub x)
          (liftField (transportSection (g := g) hcrit hp h01) hc har
            (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
            (lt_add_of_pos_right r hs₀) Ub x) ≤ C * (c * shiftedPotential f p x) ∧
      (∀ a b : TangentSpace (model 3) x,
        g.inner x a (potentialGradientSection g f x) = 0 →
        g.inner x b (potentialGradientSection g f x) = 0 →
        |g.inner x (LeviCivita g (liftField (transportSection (g := g) hcrit hp h01) hc har
            (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
            (lt_add_of_pos_right r hs₀) Ub) x a) b| ≤
          C * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b))) ∧
      (∀ a b e : TangentSpace (model 3) x,
        g.inner x a (potentialGradientSection g f x) = 0 →
        g.inner x b (potentialGradientSection g f x) = 0 →
        g.inner x e (potentialGradientSection g f x) = 0 →
        |metricNabla0S g (metricLieTensor g (liftField (transportSection (g := g) hcrit hp h01)
            hc har (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
            (lt_add_of_pos_right r hs₀) Ub)) x (vec3 a b e)| ≤
          C * (paperPotential f x - r) ^ (-(1 / 16 : ℝ)) *
            Real.sqrt (1 / (c * shiftedPotential f p x)) *
            (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) *
              Real.sqrt (g.inner x e e))) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro γbar Ub A hkill hrate hbdd
  obtain ⟨S, C, hS0, hS1, hC, hT⟩ := steady_lift_tangential_bounds hsol hcrit hp h01 har hc
    hreg hproper hc0 hs₀ γbar Ub hkill hrate hbdd
  refine ⟨S, C, hS0, hS1, hC, fun x hx => ?_⟩
  have hflow := transport_flow_shift (g := g) hcrit hp h01 hc
  have hx1 : a₁ < paperPotential f x := by linarith
  obtain ⟨s, y, hsS, hxy⟩ : ∃ (s : ℝ) (y : LevelSetSpace (paperPotential f) r), S ≤ s ∧
      iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y = x := by
    refine ⟨paperPotential f x - r,
      ⟨proj (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r x,
        proj_level _ hc har hflow hx1⟩, by linarith, ?_⟩
    change flow _ hc (paperPotential f x - r) (flow _ hc (r - paperPotential f x) x) = x
    rw [← flow_add, show r - paperPotential f x + (paperPotential f x - r) = 0 by ring,
      flow_zero]
  subst hxy
  have hs₀s : s₀ < s := by linarith
  have ha1s : a₁ < r + s := by linarith
  have hFx := iota_level (g := g) hcrit hp h01 har hc ha1s y
  have hux : shiftedPotential f p
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) =
      levelScale f p r s := by
    rw [levelScale_eq hκ hs₀s.le]
    change paperPotential f
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) +
        (1 - paperPotential f p) = _
    rw [hFx]
  obtain ⟨hTU, hTD, hTT⟩ := hT s hsS y
  have hdF : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f)
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) ≠ 0 := by
    intro h0
    have h1 := hcrit _ h0
    rw [h1] at hFx
    linarith
  have hpre : ∀ v : TangentSpace (model 3)
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y),
      g.inner _ v (potentialGradientSection g f _) = 0 →
      ∃ v' : TangentSpace 𝓘(ℝ, MorseModel 2) y, mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y v' = v := by
    intro v hv
    refine iota_surjective (transportSection (g := g) hcrit hp h01) hc har
      (paperPotential f).contMDiff hreg hflow (s := s) ha1s y hdF v ?_
    rw [g.symm] at hv
    change g.inner _ (gradFun g (paperPotential f) _) v = 0 at hv
    rwa [inner_gradFun] at hv
  rw [hux, hFx, add_sub_cancel_left]
  refine ⟨hTU, fun a b ha hb => ?_, fun a b e ha hb he => ?_⟩
  · obtain ⟨a', rfl⟩ := hpre a ha
    obtain ⟨b', rfl⟩ := hpre b hb
    have h0 := hTD a' b'
    rw [levelMetric_inner, levelMetric_inner] at h0
    exact h0
  · obtain ⟨a', rfl⟩ := hpre a ha
    obtain ⟨b', rfl⟩ := hpre b hb
    obtain ⟨e', rfl⟩ := hpre e he
    have h0 := hTT a' b' e'
    rw [levelMetric_inner, levelMetric_inner, levelMetric_inner] at h0
    exact h0

end BryantVerification.LevelLift
