import BryantSymmetry.GaussOperator
import BryantSymmetry.LevelTangency
import BryantSymmetry.SolitonLevelRates

/-!
# The Gauss formula in all orders on the levels of the soliton

On the steady soliton let `Y = η(F) ∇F / |∇F|²` be the transport field of Part 54 (`η = 1` above
`a₁`) and let `H` be a smooth `(0, 2)` tensor field which equals the Hessian `D²F` of the
potential above `a₁`.  For a surface `(N, g_N)` isometrically immersed by `ι` in a level
`{F = c}`, `c ≥ a₁`:

* the second fundamental form is `B(u, v) = -H(dι u, dι v) Y`
  (`steady_level_secondFundamentalForm`, from the accepted formula for the levels);
* `∇^N (ι^* S) = ι^* (𝒟S)` for every `(0, k)` tensor field `S` on the soliton
  (`steady_level_nabla_pullback`), with the Gauss operator
  `𝒟S(a, b) = (∇S)(a, b) - Σ_i H(a, b_i) S(…, Y, …)` (`gaussOp`);
* `(∇^N)^a (ι^* T) = ι^* (𝒟^a T)` for every `(0, 2)` tensor field `T` and every order `a`
  (`steady_level_covDeriv_pullback`).

In particular (`levelMetric_covDeriv_pullback`) for the embeddings `ι_s` of the level `{F = r}`
onto the level `{F = r + s}` and the transported level metrics `G_s = ι_s^* g` of Part 70:
`∇_{G_s}^a (ι_s^* T) = ι_s^* (𝒟^a T)`.  This is equation (8) of Section 3 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) in all orders, as an identity: the
intrinsic derivatives of the derivative `ι_s^* T / (c u_s)` of the rescaled level metrics
(Part 81) are the pullbacks of ambient tensors.
-/

set_option autoImplicit false
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Analysis.ODE DifferentialGeometry.Topology.Morse
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor0SBundle
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Roundness BryantVerification.LevelGeometry BryantVerification.MetricLimit
open BryantVerification.TensorPullback
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

/-- **The second fundamental form of a surface in a level of the soliton**:
`B(u, v) = -H(dι u, dι v) Y`, with `Y` the transport field and `H` the Hessian of the potential
above `a₁`. -/
theorem steady_level_secondFundamentalForm {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (Hf : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hHf : ∀ x : M, a₁ ≤ paperPotential f x → ∀ a b : TangentSpace (model 3) x,
      Hf x ![a, b] = hessFun g (paperPotential f) x a b)
    {c : ℝ} (hc : a₁ ≤ c)
    {N : Type*} [TopologicalSpace N] [ChartedSpace (MorseModel 2) N]
    [IsManifold 𝓘(ℝ, MorseModel 2) ∞ N] [T2Space N]
    (gN : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) N) {ι : N → M}
    (hι : ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞ ι)
    (hmetric : ∀ (y : N) (u v : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      g.inner (ι y) (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y u)
        (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y v) = gN.inner y u v)
    (hlevel : ∀ z : N, paperPotential f (ι z) = c)
    (y : N) (u v : TangentSpace 𝓘(ℝ, MorseModel 2) y) :
    secondFundamentalFormAmbientAt gN g ι y u v =
      -(Hf (ι y) ![mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y u,
          mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y v]) •
        (transportSection (g := g) hcrit hp h01) (ι y) := by
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let _ : NeZero (Module.finrank ℝ (MorseModel 2)) := ⟨by simp [MorseModel]⟩
  have hne : ∀ z : N, ι z ≠ p := by
    intro z hz
    have h1 := hlevel z
    rw [hz] at h1
    linarith
  have hgrad : ∀ z : N, gradFun g (paperPotential f) (ι z) ≠ 0 := by
    intro z hz
    apply normGradSq_ne_zero_of_ne (g := g) hcrit (hne z)
    change g.inner (ι z) (gradFun g (paperPotential f) (ι z))
      (gradFun g (paperPotential f) (ι z)) = 0
    rw [hz]
    simp
  have hker : ∀ (z : N) (w : TangentSpace (model 3) (ι z)),
      mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) (ι z) w = 0 →
      ∃ w' : TangentSpace 𝓘(ℝ, MorseModel 2) z,
        mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι z w' = w :=
    fun z => level_kernel_is_tangent_range gN g hι hmetric (paperPotential f).contMDiff
      hlevel (by simp [Model, MorseModel]) z (hgrad z)
  refine secondFundamentalForm_level_eq gN g hι hmetric (paperPotential f).contMDiff hlevel
    hgrad hker Hf (transportSection (g := g) hcrit hp h01) (fun z a b => ?_) y u v
  have hz : a₁ ≤ paperPotential f (ι z) := by
    rw [hlevel z]
    exact hc
  rw [hHf (ι z) hz a b]
  change hessFun g (paperPotential f) (ι z) a b •
    (transportCoeff g f a₀ a₁ (ι z) • gradFun g (paperPotential f) (ι z)) = _
  have hcoef : transportCoeff g f a₀ a₁ (ι z) =
      1 / normGradSqFun g (paperPotential f) (ι z) := by
    unfold transportCoeff
    rw [levelCutoff_eq_one h01 hz]
  rw [hcoef, smul_smul, mul_one_div]
  rfl

/-- **The Gauss formula on the levels of the soliton**: `∇^N (ι^* S) = ι^* (𝒟S)`. -/
theorem steady_level_nabla_pullback {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (Hf : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hHf : ∀ x : M, a₁ ≤ paperPotential f x → ∀ a b : TangentSpace (model 3) x,
      Hf x ![a, b] = hessFun g (paperPotential f) x a b)
    {c : ℝ} (hc : a₁ ≤ c)
    {N : Type*} [TopologicalSpace N] [ChartedSpace (MorseModel 2) N]
    [IsManifold 𝓘(ℝ, MorseModel 2) ∞ N] [T2Space N]
    (gN : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) N) {ι : N → M}
    (hι : ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞ ι)
    (hmetric : ∀ (y : N) (u v : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      g.inner (ι y) (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y u)
        (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y v) = gN.inner y u v)
    (hlevel : ∀ z : N, paperPotential f (ι z) = c)
    {k : ℕ} (S : Tensor0SField (I := model 3) (M := M) (n := ∞) k) :
    metricNabla0S gN (pullbackTensorField ι hι S) =
      pullbackTensorField ι hι
        (gaussOp g Hf (transportSection (g := g) hcrit hp h01) S) :=
  metricNabla0S_pullback_eq_gaussOp gN g hι Hf (transportSection (g := g) hcrit hp h01)
    (steady_level_secondFundamentalForm hcrit hp h01 Hf hHf hc gN hι hmetric hlevel) S

/-- **The Gauss formula in all orders on the levels of the soliton**:
`(∇^N)^a (ι^* T) = ι^* (𝒟^a T)`. -/
theorem steady_level_covDeriv_pullback {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (Hf : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hHf : ∀ x : M, a₁ ≤ paperPotential f x → ∀ a b : TangentSpace (model 3) x,
      Hf x ![a, b] = hessFun g (paperPotential f) x a b)
    {c : ℝ} (hc : a₁ ≤ c)
    {N : Type*} [TopologicalSpace N] [ChartedSpace (MorseModel 2) N]
    [IsManifold 𝓘(ℝ, MorseModel 2) ∞ N] [T2Space N]
    (gN : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) N) {ι : N → M}
    (hι : ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞ ι)
    (hmetric : ∀ (y : N) (u v : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      g.inner (ι y) (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y u)
        (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y v) = gN.inner y u v)
    (hlevel : ∀ z : N, paperPotential f (ι z) = c)
    (T : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (a : ℕ) :
    covDerivOfField (I := 𝓘(ℝ, MorseModel 2)) gN (pullbackTensorField ι hι T) a =
      pullbackTensorField ι hι
        (gaussIter g Hf (transportSection (g := g) hcrit hp h01) T a) := by
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  exact covDerivOfField_pullback gN g hι Hf (transportSection (g := g) hcrit hp h01)
    (steady_level_secondFundamentalForm hcrit hp h01 Hf hHf hc gN hι hmetric hlevel) T a

/-- **The covariant derivatives of all orders of the pullbacks to the transported level metrics**:
`∇_{G_s}^a (ι_s^* T) = ι_s^* (𝒟^a T)` for the levels above `a₁`. -/
theorem levelMetric_covDeriv_pullback {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    (Hf : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hHf : ∀ x : M, a₁ ≤ paperPotential f x → ∀ a b : TangentSpace (model 3) x,
      Hf x ![a, b] = hessFun g (paperPotential f) x a b)
    {s : ℝ} (hs : a₁ < r + s) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (T : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (a : ℕ),
      covDerivOfField (I := 𝓘(ℝ, MorseModel 2))
          (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
            (paperPotential f).contMDiff hreg s)
          (pullbackTensorField
            (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
            (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
              (paperPotential f).contMDiff hreg s) T) a =
        pullbackTensorField
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
          (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
            (paperPotential f).contMDiff hreg s)
          (gaussIter g Hf (transportSection (g := g) hcrit hp h01) T a) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro T a
  have hlevel : ∀ z : LevelSetSpace (paperPotential f) r,
      paperPotential f
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s z) = r + s := by
    intro z
    have hz : paperPotential f z.1 = r := z.2
    change paperPotential f (flow (transportSection (g := g) hcrit hp h01) hc s z.1) = r + s
    rw [transport_flow_shift hcrit hp h01 hc z.1 s (by rw [hz]; exact har)
      (by rw [hz]; exact hs), hz]
  exact steady_level_covDeriv_pullback hcrit hp h01 Hf hHf hs.le
    (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s)
    (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s)
    (fun z u v => (levelMetric_inner g (transportSection (g := g) hcrit hp h01) hc
      (paperPotential f) r (paperPotential f).contMDiff hreg s z u v).symm)
    hlevel T a

end BryantVerification.LevelLift
