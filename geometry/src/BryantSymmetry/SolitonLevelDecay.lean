import BryantSymmetry.SolitonLevelGauss
import BryantSymmetry.SolitonRicciDecay

/-!
# The bounds of the iterated Gauss operator on the soliton

On the steady soliton let `F` be the potential (`D²F = Ric`), `u = F + 1 - F(p)` the potential
shifted at its critical point `p`, `Y = η(F) ∇F / |∇F|²` the transport field of Part 54 and
`Ω = {F > a₁}` the region above the cut-off.  The inputs of the weight calculus of Part 83 are

* `Ric` has weight `1` on the whole soliton (`steady_ricci_decay`, from the accepted derivative
  estimates of the curvature);
* `dF` has weight `0`: `|dF| = |∇F|` is bounded and `∇dF = Ric` (`potentialDiff_nabla`,
  `potentialDiff_decay`);
* `1/|∇F|²` has weight `0` on `Ω`: `d(1/|∇F|²) = -2 |∇F|⁻⁴ Ric(∇F, ·)`
  (`transportCoeff_mvfderiv`) and the Riccati lemma of `TensorDecayLocal`
  (`transportCoeff_decay`); hence the metric dual `η` of `Y` has weight `0` on `Ω`
  (`transportDual_decay`);
* `1/u` has weight `1`: `d(1/u) = -u⁻² dF` (`shiftedPotential_inv_decay`).

The derivative of the rescaled level metrics (Part 81) is the pullback of the ambient tensor
`T = 2 Ric / |∇F|² - g / u` (`levelDerivTensor`, `levelDerivTensor_apply`), which has weight `1`
on `Ω` (`levelDerivTensor_decay`); on a surface in a level its values are those of the
derivative of Part 81 (`levelDerivTensor_on_level`).  Hence the iterates of the Gauss operator
of Part 82 satisfy

  `|𝒟^a T| ≤ K u^(-1 - a/2)`  on `Ω`

(`steady_gaussIter_bound`; `steady_gaussIter_bound_of_noncollapsed` for a noncollapsed steady
soliton, where `|∇F|²` is bounded below far out, `steady_normGradSq_lower`).  With Part 82 these
are the ambient tensors whose pullbacks are the covariant derivatives of all orders on the levels
(`levelDerivTensor_covDeriv_pullback`): the fourth step of the proof of Proposition 3.1 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264).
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

/-! ### The Ricci tensor and the differential of the potential -/

/-- The Ricci tensor field on a pair of vectors. -/
theorem metricRicci_pair (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (a b : TangentSpace (model 3) x) : metricRicci g x ![a, b] = ricciTensor g x a b := by
  have h : metricRicci g x (vec2 a b) = ricciTensor g x a b := by
    rw [metricRicci_apply, metricRicciAt_apply_eq_ricciTensor]
  rw [← h]
  apply congrArg (fun sl => metricRicci g x sl)
  funext i
  fin_cases i <;> rfl

/-- **On the soliton the Ricci tensor field is the Hessian of the potential.** -/
theorem metricRicci_eq_hessian (hs : gradientRicciSoliton g f 0) (x : M)
    (a b : TangentSpace (model 3) x) :
    metricRicci g x ![a, b] = hessFun g (paperPotential f) x a b := by
  rw [metricRicci_pair, paperPotential_hessian g f hs]

/-- The differential of the potential as a tensor field. -/
def potentialDiff (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) :
    Tensor0SField (I := model 3) (M := M) (n := ∞) 1 :=
  covStep (I := model 3) g 0 (Tensor0SField.fromScalarField (I := model 3) (M := M)
    (∞ : WithTop ℕ∞) (fun x => paperPotential f x) (paperPotential f).contMDiff)

theorem potentialDiff_apply (x : M) (v : TangentSpace (model 3) x) :
    potentialDiff g f x ![v] = g.inner x (gradFun g (paperPotential f) x) v := by
  rw [potentialDiff, covStep_fromScalarField_apply]
  exact (Connection.gradFun_metricDual_mvfderiv (I := model 3) g (paperPotential f) x v).symm

/-- **The covariant derivative of the differential of the potential is the Ricci tensor.** -/
theorem potentialDiff_nabla (hs : gradientRicciSoliton g f 0) :
    covStep (I := model 3) g 1 (potentialDiff g f) = metricRicci g := by
  refine DFunLike.ext _ _ (fun x => ?_)
  refine tensor0SSpace_ext (I := model 3) 2 x (fun m => ?_)
  obtain ⟨X, hX⟩ := ContMDiffSection.exists_eq_at
    (I := model 3) (F := Model 3) (V := TangentSpace (model 3)) (n := (⊤ : ℕ∞)) x (m 0)
  obtain ⟨W, hW⟩ := ContMDiffSection.exists_eq_at
    (I := model 3) (F := Model 3) (V := TangentSpace (model 3)) (n := (⊤ : ℕ∞)) x (m 1)
  let V : Fin 1 → ContMDiffSection (model 3) (Model 3) ∞ (TangentSpace (model 3) : M → Type _) :=
    fun _ => W
  have hm : m = Fin.cons (X x) (fun q : Fin 1 => V q x) := by
    funext q
    fin_cases q
    · exact hX.symm
    · exact hW.symm
  have hF := (paperPotential f).contMDiff
  have hgrad : MDifferentiableAt (model 3) ((model 3).prod 𝓘(ℝ, Model 3))
      (fun y : M => (⟨y, gradFun g (paperPotential f) y⟩ : TangentBundle (model 3) M)) x :=
    (Connection.gradFun_contMDiff_total_section g hF x).mdifferentiableAt (by simp)
  have hWd : MDifferentiableAt (model 3) ((model 3).prod 𝓘(ℝ, Model 3))
      (fun y : M => (⟨y, W y⟩ : TangentBundle (model 3) M)) x :=
    W.contMDiff.contMDiffAt.mdifferentiableAt (by simp)
  have hmc := (LeviCivita_isMetricCompatible (I := model 3) g).apply hgrad hWd (X x)
  have hd : mvfderiv (I := model 3)
      (fun y : M => g.inner y (gradFun g (paperPotential f) y) (W y)) x (X x) =
      g.inner x ((LeviCivita (I := model 3) g).toFun
          (fun b => gradFun g (paperPotential f) b) x (X x)) (W x) +
        g.inner x (gradFun g (paperPotential f) x)
          ((LeviCivita (I := model 3) g).toFun (fun y => W y) x (X x)) := hmc
  have hfun : (fun y : M => potentialDiff g f y (fun q : Fin 1 => V q y)) =
      fun y => g.inner y (gradFun g (paperPotential f) y) (W y) := by
    funext y
    rw [← potentialDiff_apply]
    apply congrArg (fun sl => potentialDiff g f y sl)
    funext q
    fin_cases q
    rfl
  have hupd : Function.update (fun b : Fin 1 => V b x) 0
      ((leviCivitaConnectionOfMetric (I := model 3) g (fun y : M => V 0 y) x) (X x)) =
      ![(LeviCivita (I := model 3) g).toFun (fun y => W y) x (X x)] := by
    funext q
    fin_cases q
    rfl
  have hR : metricRicci g x (Fin.cons (X x) (fun q : Fin 1 => V q x)) =
      hessFun g (paperPotential f) x (X x) (W x) := by
    rw [← metricRicci_eq_hessian hs]
    apply congrArg (fun sl => metricRicci g x sl)
    funext q
    fin_cases q <;> rfl
  rw [hm, covStep_eval_smooth_slots, hfun, Fin.sum_univ_one, hupd, potentialDiff_apply, hd, hR,
    hessFun_eq_cov_grad g hF x (X x) (W x)]
  ring

/-- **The differential of the potential has weight zero** where the Ricci tensor has weight one
and the gradient is bounded. -/
theorem potentialDiff_decay (hs : gradientRicciSoliton g f 0) {u : M → ℝ} {Ω : Set M}
    (hu : ∀ x ∈ Ω, 1 ≤ u x) {B : ℝ}
    (hB : ∀ x : M, Real.sqrt (normGradSqFun g (paperPotential f) x) ≤ B)
    (hRic : Decay g u Ω 1 (metricRicci g)) : Decay g u Ω 0 (potentialDiff g f) := by
  refine decay_of_covStep ⟨B, fun x _ => ?_⟩ ?_
  · rw [neg_zero, Real.rpow_zero, mul_one,
      normSq0S_one_of_dual g (potentialDiff g f x) (gradFun g (paperPotential f) x)
        (fun v => potentialDiff_apply x v)]
    exact hB x
  · rw [potentialDiff_nabla hs]
    exact hRic.mono hu (by norm_num)

/-! ### The Ricci tensor on the gradient and the reciprocal of `|∇F|²` -/

/-- The gradient of the potential as a smooth section. -/
def gradSection (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) :
    Cₛ^∞⟮model 3; Model 3, (TangentSpace (model 3) : M → Type _)⟯ :=
  ⟨fun y => gradFun g (paperPotential f) y,
    Connection.gradFun_contMDiff_total_section g (paperPotential f).contMDiff⟩

/-- The one-form `Ric(∇F, ·)` as a tensor field. -/
def ricciGrad (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) :
    Tensor0SField (I := model 3) (M := M) (n := ∞) 1 :=
  traceInsert (s := 1) g (potentialDiff g f) (metricRicci g)

theorem ricciGrad_apply (x : M) (v : TangentSpace (model 3) x) :
    ricciGrad g f x ![v] = ricciTensor g x (gradFun g (paperPotential f) x) v := by
  rw [ricciGrad, traceInsert_apply g (potentialDiff g f) (metricRicci g) (gradSection g f)
    (fun y w => potentialDiff_apply y w) x ![v]]
  exact metricRicci_pair g x _ v

/-- `Ric(∇F, ·)` has weight one. -/
theorem ricciGrad_decay (hs : gradientRicciSoliton g f 0) {u : M → ℝ} {Ω : Set M}
    (hu : ∀ x ∈ Ω, 1 ≤ u x) {B : ℝ}
    (hB : ∀ x : M, Real.sqrt (normGradSqFun g (paperPotential f) x) ≤ B)
    (hRic : Decay g u Ω 1 (metricRicci g)) : Decay g u Ω 1 (ricciGrad g f) := by
  have h := Decay.traceInsert (s := 1) (fun x hx => lt_of_lt_of_le one_pos (hu x hx))
    (potentialDiff_decay hs hu hB hRic) hRic
  rw [zero_add] at h
  exact h

/-- **The differential of `|∇F|²`**: `d|∇F|² = 2 Ric(∇F, ·)`. -/
theorem normGradSq_mvfderiv (hs : gradientRicciSoliton g f 0) (x : M)
    (v : TangentSpace (model 3) x) :
    mvfderiv (I := model 3) (normGradSqFun g (paperPotential f)) x v =
      2 * ricciTensor g x (gradFun g (paperPotential f) x) v := by
  have hF := (paperPotential f).contMDiff
  have hgrad : MDifferentiableAt (model 3) ((model 3).prod 𝓘(ℝ, Model 3))
      (fun y : M => (⟨y, gradFun g (paperPotential f) y⟩ : TangentBundle (model 3) M)) x :=
    (Connection.gradFun_contMDiff_total_section g hF x).mdifferentiableAt (by simp)
  have hmc := (LeviCivita_isMetricCompatible (I := model 3) g).apply hgrad hgrad v
  have h1 : mvfderiv (I := model 3) (normGradSqFun g (paperPotential f)) x v =
      g.inner x ((LeviCivita (I := model 3) g).toFun
          (fun b => gradFun g (paperPotential f) b) x v) (gradFun g (paperPotential f) x) +
        g.inner x (gradFun g (paperPotential f) x)
          ((LeviCivita (I := model 3) g).toFun
            (fun b => gradFun g (paperPotential f) b) x v) := hmc
  rw [h1, g.symm x (gradFun g (paperPotential f) x),
    ← hessFun_eq_cov_grad g hF x v (gradFun g (paperPotential f) x),
    hessFun_symm_of_boundaryless g hF x v (gradFun g (paperPotential f) x),
    paperPotential_hessian g f hs]
  ring

omit [T2Space M] in
/-- Above the cut-off the coefficient of the transport field is `1/|∇F|²`. -/
theorem transportCoeff_eq_inv {a₀ a₁ : ℝ} (h01 : a₀ < a₁) {y : M}
    (hy : a₁ ≤ paperPotential f y) :
    transportCoeff g f a₀ a₁ y = 1 / normGradSqFun g (paperPotential f) y := by
  unfold transportCoeff
  rw [levelCutoff_eq_one h01 hy]

/-- **The differential of `1/|∇F|²`** above the cut-off: `-2 |∇F|⁻⁴ Ric(∇F, ·)`. -/
theorem transportCoeff_mvfderiv (hs : gradientRicciSoliton g f 0) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) {x : M}
    (hx : a₁ < paperPotential f x) (v : TangentSpace (model 3) x) :
    mvfderiv (I := model 3) (transportCoeff g f a₀ a₁) x v =
      -2 * (transportCoeff g f a₀ a₁ x * transportCoeff g f a₀ a₁ x) *
        ricciTensor g x (gradFun g (paperPotential f) x) v := by
  have hF := (paperPotential f).contMDiff
  have hne : ∀ y : M, a₁ ≤ paperPotential f y →
      normGradSqFun g (paperPotential f) y ≠ 0 := by
    intro y hy
    refine normGradSq_ne_zero_of_ne (g := g) hcrit ?_
    intro hyp
    rw [hyp] at hy
    linarith
  have hev : (fun y : M => transportCoeff g f a₀ a₁ y * normGradSqFun g (paperPotential f) y)
      =ᶠ[𝓝 x] fun _ => (1 : ℝ) := by
    filter_upwards [(isOpen_lt continuous_const hF.continuous).mem_nhds hx] with y hy
    have hy' : a₁ < paperPotential f y := hy
    rw [transportCoeff_eq_inv h01 hy'.le]
    exact one_div_mul_cancel (hne y hy'.le)
  have htd : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) (transportCoeff g f a₀ a₁) x :=
    (transportCoeff_smooth hcrit hp h01 x).mdifferentiableAt (by simp)
  have hNd : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) (normGradSqFun g (paperPotential f)) x :=
    (normGradSqFun_contMDiff g hF x).mdifferentiableAt (by simp)
  rw [mvfderiv_of_mul_eq_one htd hNd hev v, normGradSq_mvfderiv hs x v]
  ring

/-- **`1/|∇F|²` has weight zero above the cut-off**, where `|∇F|²` is bounded below. -/
theorem transportCoeff_decay (hs : gradientRicciSoliton g f 0) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) {u : M → ℝ}
    (hu : ∀ x ∈ {x : M | a₁ < paperPotential f x}, 1 ≤ u x) {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x)
    (hθ : Decay g u {x : M | a₁ < paperPotential f x} 1 (ricciGrad g f)) :
    Decay g u {x : M | a₁ < paperPotential f x} 0
      (Tensor0SField.fromScalarField (I := model 3) (M := M) (∞ : WithTop ℕ∞)
        (transportCoeff g f a₀ a₁) (transportCoeff_smooth hcrit hp h01)) := by
  refine decay_of_riccati (isOpen_lt continuous_const (paperPotential f).contMDiff.continuous)
    hu (w := 0) (wθ := 1) (by norm_num) (transportCoeff_smooth hcrit hp h01) (-2)
    ⟨1 / c₀, fun x hx => ?_⟩ hθ (fun x hx => ?_)
  · have hx' : a₁ < paperPotential f x := hx
    have hNpos : 0 < normGradSqFun g (paperPotential f) x :=
      lt_of_lt_of_le hc₀ (hlow x hx'.le)
    rw [neg_zero, Real.rpow_zero, mul_one, transportCoeff_eq_inv h01 hx'.le,
      abs_of_pos (one_div_pos.mpr hNpos)]
    exact one_div_le_one_div_of_le hc₀ (hlow x hx'.le)
  · have hx' : a₁ < paperPotential f x := hx
    refine tensor0SSpace_ext (I := model 3) 1 x (fun m => ?_)
    have hm : m = ![m 0] := by
      funext i
      fin_cases i
      rfl
    rw [hm, covStep_fromScalarField_apply, transportCoeff_mvfderiv hs hcrit hp h01 hx']
    change _ = (-2 : ℝ) * ((transportCoeff g f a₀ a₁ x * transportCoeff g f a₀ a₁ x) *
      ricciGrad g f x ![m 0])
    rw [ricciGrad_apply]
    ring

/-! ### The metric dual of the transport field -/

/-- The metric dual of the transport field as a tensor field: `η(F) dF / |∇F|²`. -/
def transportDual {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) :
    Tensor0SField (I := model 3) (M := M) (n := ∞) 1 :=
  tensor0SFieldSmulByFun (I := model 3) (M := M) (∞ : WithTop ℕ∞) (transportCoeff g f a₀ a₁)
    (transportCoeff_smooth hcrit hp h01) (potentialDiff g f)

theorem transportDual_apply {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (x : M)
    (v : TangentSpace (model 3) x) :
    transportDual (g := g) hcrit hp h01 x ![v] =
      g.inner x (transportSection (g := g) hcrit hp h01 x) v := by
  change transportCoeff g f a₀ a₁ x * potentialDiff g f x ![v] =
    g.inner x (transportCoeff g f a₀ a₁ x • gradFun g (paperPotential f) x) v
  rw [potentialDiff_apply, map_smul, smul_apply, smul_eq_mul]

/-- **The metric dual of the transport field has weight zero above the cut-off.** -/
theorem transportDual_decay (hs : gradientRicciSoliton g f 0) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) {u : M → ℝ}
    (hu : ∀ x ∈ {x : M | a₁ < paperPotential f x}, 1 ≤ u x) {B : ℝ}
    (hB : ∀ x : M, Real.sqrt (normGradSqFun g (paperPotential f) x) ≤ B)
    {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x)
    (hRic : Decay g u {x : M | a₁ < paperPotential f x} 1 (metricRicci g)) :
    Decay g u {x : M | a₁ < paperPotential f x} 0 (transportDual (g := g) hcrit hp h01) := by
  have h := Decay.smulFun (transportCoeff_smooth (g := g) hcrit hp h01)
    (fun x hx => lt_of_lt_of_le one_pos (hu x hx))
    (transportCoeff_decay hs hcrit hp h01 hu hc₀ hlow (ricciGrad_decay hs hu hB hRic))
    (potentialDiff_decay hs hu hB hRic)
  rw [add_zero] at h
  exact h

/-! ### The reciprocal of the shifted potential -/

omit [IsManifold (model 3) ∞ M] [T2Space M] in
/-- The reciprocal of the shifted potential is smooth where `u ≥ 1`. -/
theorem shiftedPotential_inv_smooth {q : M} (hu : ∀ x : M, 1 ≤ shiftedPotential f q x) :
    ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ (fun x : M => (shiftedPotential f q x)⁻¹) :=
  (shiftedPotential f q).contMDiff.inv₀ fun x => (lt_of_lt_of_le one_pos (hu x)).ne'

/-- The differential of the shifted potential is the differential of the potential. -/
theorem shiftedPotential_mvfderiv (q x : M) (v : TangentSpace (model 3) x) :
    mvfderiv (I := model 3) (fun y : M => shiftedPotential f q y) x v =
      potentialDiff g f x ![v] := by
  rw [potentialDiff_apply, ← shiftedPotential_gradient (g := g) q x]
  exact (Connection.gradFun_metricDual_mvfderiv (I := model 3) g (shiftedPotential f q) x v).symm

/-- **`1/u` has weight one** on every open set, where `dF` has weight zero. -/
theorem shiftedPotential_inv_decay {q : M} (hu : ∀ x : M, 1 ≤ shiftedPotential f q x)
    {Ω : Set M} (hΩ : IsOpen Ω)
    (hdF : Decay g (fun x : M => shiftedPotential f q x) Ω 0 (potentialDiff g f)) :
    Decay g (fun x : M => shiftedPotential f q x) Ω 1
      (Tensor0SField.fromScalarField (I := model 3) (M := M) (∞ : WithTop ℕ∞)
        (fun x : M => (shiftedPotential f q x)⁻¹) (shiftedPotential_inv_smooth hu)) := by
  refine decay_of_riccati hΩ (fun x _ => hu x) (w := 1) (wθ := 0) (by norm_num)
    (shiftedPotential_inv_smooth hu) (-1) ⟨1, fun x _ => ?_⟩ hdF (fun x _ => ?_)
  · have hpos : 0 < shiftedPotential f q x := lt_of_lt_of_le one_pos (hu x)
    rw [one_mul, Real.rpow_neg_one, abs_of_pos (inv_pos.mpr hpos)]
  · have hpos : 0 < shiftedPotential f q x := lt_of_lt_of_le one_pos (hu x)
    refine tensor0SSpace_ext (I := model 3) 1 x (fun m => ?_)
    have hm : m = ![m 0] := by
      funext i
      fin_cases i
      rfl
    have hev : (fun y : M => (shiftedPotential f q y)⁻¹ * shiftedPotential f q y) =ᶠ[𝓝 x]
        fun _ => (1 : ℝ) :=
      Filter.Eventually.of_forall fun y =>
        inv_mul_cancel₀ (lt_of_lt_of_le one_pos (hu y)).ne'
    have hid : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ)
        (fun y : M => (shiftedPotential f q y)⁻¹) x :=
      (shiftedPotential_inv_smooth hu x).mdifferentiableAt (by simp)
    have hud : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) (fun y : M => shiftedPotential f q y) x :=
      ((shiftedPotential f q).contMDiff x).mdifferentiableAt (by simp)
    rw [hm, covStep_fromScalarField_apply, mvfderiv_of_mul_eq_one hid hud hev (m 0),
      shiftedPotential_mvfderiv (g := g) q x (m 0)]
    change _ = (-1 : ℝ) * (((shiftedPotential f q x)⁻¹ * (shiftedPotential f q x)⁻¹) *
      potentialDiff g f x ![m 0])
    ring

/-! ### The ambient tensor of the derivative of the rescaled level metrics -/

/-- **The ambient tensor of the derivative of the rescaled level metrics**:
`T = 2 η(F) Ric / |∇F|² - g / u`. -/
def levelDerivTensor {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) {q : M}
    (hu : ∀ x : M, 1 ≤ shiftedPotential f q x) :
    Tensor0SField (I := model 3) (M := M) (n := ∞) 2 :=
  (2 : ℝ) • tensor0SFieldSmulByFun (I := model 3) (M := M) (∞ : WithTop ℕ∞)
      (transportCoeff g f a₀ a₁) (transportCoeff_smooth hcrit hp h01) (metricRicci g) -
    tensor0SFieldSmulByFun (I := model 3) (M := M) (∞ : WithTop ℕ∞)
      (fun x : M => (shiftedPotential f q x)⁻¹) (shiftedPotential_inv_smooth hu)
      (metricTensorField (I := model 3) g)

/-- The values of the ambient tensor on pairs of vectors. -/
theorem levelDerivTensor_pair {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) {q : M}
    (hu : ∀ x : M, 1 ≤ shiftedPotential f q x) (y : M) (a b : TangentSpace (model 3) y) :
    levelDerivTensor (g := g) hcrit hp h01 hu y ![a, b] =
      2 * (transportCoeff g f a₀ a₁ y * ricciTensor g y a b) -
        (shiftedPotential f q y)⁻¹ * g.inner y a b := by
  change (2 : ℝ) * (transportCoeff g f a₀ a₁ y * metricRicci g y ![a, b]) -
    (shiftedPotential f q y)⁻¹ * metricTensorField (I := model 3) g y ![a, b] = _
  rw [metricRicci_pair, metricTensorField_apply]
  rfl

/-- **The ambient tensor on the vectors tangent to the levels** above the cut-off:
`T(a, b) = (L_Y g)(a, b) - g(a, b) / u`, the derivative of the rescaled level metrics of
Part 81. -/
theorem levelDerivTensor_apply [SigmaCompactSpace M] (hs : gradientRicciSoliton g f 0) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) {q : M}
    (hu : ∀ x : M, 1 ≤ shiftedPotential f q x) {y : M} (hy : a₁ ≤ paperPotential f y)
    (a b : TangentSpace (model 3) y)
    (ha : g.inner y (gradFun g (paperPotential f) y) a = 0)
    (hb : g.inner y (gradFun g (paperPotential f) y) b = 0) :
    levelDerivTensor (g := g) hcrit hp h01 hu y ![a, b] =
      lieDerivMetric g (transportSection (g := g) hcrit hp h01) y a b -
        1 / shiftedPotential f q y * g.inner y a b := by
  have hlie : lieDerivMetric g (transportSection (g := g) hcrit hp h01) y a b =
      2 * hessFun g (paperPotential f) y a b / normGradSqFun g (paperPotential f) y :=
    transport_lie_tangent hcrit hp h01 hy a b ha hb
  rw [levelDerivTensor_pair, hlie, transportCoeff_eq_inv h01 hy, paperPotential_hessian g f hs]
  ring

/-- **The ambient tensor on a surface in a level** `{F = c}`, `c ≥ a₁`:
`T(dι a, dι b) = (L_Y g)(dι a, dι b) - g(dι a, dι b) / (c + 1 - F(q))`.  For the embeddings
`ι_s` of Part 70 (`c = r + s`, `q` the critical point) these are the values which determine the
derivative of the rescaled level metrics in Part 81. -/
theorem levelDerivTensor_on_level [SigmaCompactSpace M] (hs : gradientRicciSoliton g f 0)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) {q : M}
    (hu : ∀ x : M, 1 ≤ shiftedPotential f q x)
    {N : Type*} [TopologicalSpace N] [ChartedSpace (MorseModel 2) N]
    [IsManifold 𝓘(ℝ, MorseModel 2) ∞ N] {ι : N → M}
    (hι : ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞ ι) {c : ℝ} (hc : a₁ ≤ c)
    (hlevel : ∀ z : N, paperPotential f (ι z) = c) (y : N)
    (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y) :
    levelDerivTensor (g := g) hcrit hp h01 hu (ι y)
        ![mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y a,
          mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y b] =
      lieDerivMetric g (transportSection (g := g) hcrit hp h01) (ι y)
          (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y a)
          (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y b) -
        1 / (c + (1 - paperPotential f q)) *
          g.inner (ι y) (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y a)
            (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y b) := by
  have htan : ∀ v : TangentSpace 𝓘(ℝ, MorseModel 2) y,
      g.inner (ι y) (gradFun g (paperPotential f) (ι y))
        (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y v) = 0 := by
    intro v
    have hcomp : (paperPotential f : M → ℝ) ∘ ι = fun _ : N => c := funext hlevel
    rw [inner_gradFun]
    change mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) (ι y)
      (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y v) = 0
    rw [← ContinuousLinearMap.comp_apply,
      ← mfderiv_comp y ((paperPotential f).contMDiff.mdifferentiable (by simp) _)
        (hι.mdifferentiable (by simp) _), hcomp]
    simp
  have hy : a₁ ≤ paperPotential f (ι y) := by
    rw [hlevel y]
    exact hc
  have hu' : shiftedPotential f q (ι y) = c + (1 - paperPotential f q) := by
    rw [shiftedPotential_apply, hlevel y]
  rw [levelDerivTensor_apply hs hcrit hp h01 hu hy _ _ (htan a) (htan b), hu']

/-- **The ambient tensor has weight one above the cut-off.** -/
theorem levelDerivTensor_decay (hs : gradientRicciSoliton g f 0) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) {q : M}
    (hu : ∀ x : M, 1 ≤ shiftedPotential f q x) {B : ℝ}
    (hB : ∀ x : M, Real.sqrt (normGradSqFun g (paperPotential f) x) ≤ B)
    {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x)
    (hRic : Decay g (fun x : M => shiftedPotential f q x) {x : M | a₁ < paperPotential f x} 1
      (metricRicci g)) :
    Decay g (fun x : M => shiftedPotential f q x) {x : M | a₁ < paperPotential f x} 1
      (levelDerivTensor (g := g) hcrit hp h01 hu) := by
  have hΩ : IsOpen {x : M | a₁ < paperPotential f x} :=
    isOpen_lt continuous_const (paperPotential f).contMDiff.continuous
  have hu' : ∀ x ∈ {x : M | a₁ < paperPotential f x},
      1 ≤ (fun x : M => shiftedPotential f q x) x := fun x _ => hu x
  have hpos : ∀ x ∈ {x : M | a₁ < paperPotential f x},
      0 < (fun x : M => shiftedPotential f q x) x := fun x _ => lt_of_lt_of_le one_pos (hu x)
  have h1 := Decay.smulFun (transportCoeff_smooth (g := g) hcrit hp h01) hpos
    (transportCoeff_decay hs hcrit hp h01 hu' hc₀ hlow (ricciGrad_decay hs hu' hB hRic)) hRic
  have h2 := Decay.smulFun (shiftedPotential_inv_smooth hu) hpos
    (shiftedPotential_inv_decay hu hΩ (potentialDiff_decay hs hu' hB hRic))
    (decay_metric g (fun x : M => shiftedPotential f q x) {x : M | a₁ < paperPotential f x})
  rw [zero_add] at h1
  rw [add_zero] at h2
  exact (h1.smul 2).sub h2

/-! ### The bounds of the iterated Gauss operator -/

/-- **The iterates of the Gauss operator on the soliton**: `|𝒟^a T| ≤ K u^(-1 - a/2)` above the
cut-off, for the ambient tensor `T` of the derivative of the rescaled level metrics, the Gauss
operator of the Ricci tensor and the transport field. -/
theorem steady_gaussIter_bound (hs : gradientRicciSoliton g f 0) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) {q : M}
    (hu : ∀ x : M, 1 ≤ shiftedPotential f q x) {B : ℝ}
    (hB : ∀ x : M, Real.sqrt (normGradSqFun g (paperPotential f) x) ≤ B)
    {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x)
    (hRic : Decay g (fun x : M => shiftedPotential f q x) univ 1 (metricRicci g)) (a : ℕ) :
    ∃ K : ℝ, ∀ x : M, a₁ < paperPotential f x →
      Real.sqrt (normSq0S g x (a + 2)
        (gaussIter g (metricRicci g) (transportSection (g := g) hcrit hp h01)
          (levelDerivTensor (g := g) hcrit hp h01 hu) a x)) ≤
        K * shiftedPotential f q x ^ (-(1 + (a : ℝ) / 2)) := by
  have hRicΩ : Decay g (fun x : M => shiftedPotential f q x) {x : M | a₁ < paperPotential f x} 1
      (metricRicci g) := fun j => by
    obtain ⟨K, hK⟩ := hRic j
    exact ⟨K, fun x _ => hK x (mem_univ x)⟩
  have hu' : ∀ x ∈ {x : M | a₁ < paperPotential f x},
      1 ≤ (fun x : M => shiftedPotential f q x) x := fun x _ => hu x
  obtain ⟨K, hK⟩ := gaussIter_norm_le hu' (transportDual_apply (g := g) hcrit hp h01) hRicΩ
    (transportDual_decay hs hcrit hp h01 hu' hB hc₀ hlow hRicΩ)
    (levelDerivTensor_decay hs hcrit hp h01 hu hB hc₀ hlow hRicΩ) a
  exact ⟨K, fun x hx => hK x hx⟩

/-- **The covariant derivatives of all orders on the levels are pullbacks of the iterates of the
Gauss operator of the Ricci tensor**, for the ambient tensor of the derivative of the rescaled
level metrics: `∇_{G_s}^a (ι_s^* T) = ι_s^* (𝒟^a T)`. -/
theorem levelDerivTensor_covDeriv_pullback (hsol : gradientRicciSoliton g f 0) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {q : M} (hu : ∀ x : M, 1 ≤ shiftedPotential f q x) {s : ℝ} (hs : a₁ < r + s) (a : ℕ) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    covDerivOfField (I := 𝓘(ℝ, MorseModel 2))
        (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
          (paperPotential f).contMDiff hreg s)
        (pullbackTensorField
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
          (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
            (paperPotential f).contMDiff hreg s)
          (levelDerivTensor (g := g) hcrit hp h01 hu)) a =
      pullbackTensorField
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
        (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
          (paperPotential f).contMDiff hreg s)
        (gaussIter g (metricRicci g) (transportSection (g := g) hcrit hp h01)
          (levelDerivTensor (g := g) hcrit hp h01 hu) a) :=
  levelMetric_covDeriv_pullback hcrit hp h01 har hc hreg (metricRicci g)
    (fun x _ a b => metricRicci_eq_hessian hsol x a b) hs
    (levelDerivTensor (g := g) hcrit hp h01 hu) a

omit [T2Space M] in
/-- The squared norm of the gradient of the potential `F = -f` is that of `f`. -/
theorem normGradSq_paperPotential [SigmaCompactSpace M] (x : M) :
    normGradSqFun g (paperPotential f) x = g.inner x (gradFun g f x) (gradFun g f x) := by
  change g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = _
  rw [paperPotential_gradient]
  simp

/-- **The gradient of the potential is bounded below far out**: `|∇F|² ≥ c₀ > 0` above a level
(Hamilton's identity `R + |∇F|² = C` and the decay of the scalar curvature). -/
theorem steady_normGradSq_lower [SigmaCompactSpace M] {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) :
    ∃ c₀ : ℝ, 0 < c₀ ∧ ∃ a : ℝ, ∀ x : M, a ≤ paperPotential f x →
      c₀ ≤ normGradSqFun g (paperPotential f) x := by
  obtain ⟨C, hC, hid⟩ := hamilton_constant_positive h
  obtain ⟨a, ha⟩ := steady_scalar_small_on_high_potential h (half_pos hC)
  refine ⟨C / 2, half_pos hC, a, fun x hx => ?_⟩
  rw [normGradSq_paperPotential]
  linarith [hid x, ha x hx]

/-- **The iterates of the Gauss operator on a noncollapsed steady soliton**, with `u` the
potential shifted at its critical point: `u ≥ 1` and `|𝒟^a T| ≤ K u^(-1 - a/2)` above the
cut-off, where `|∇F|²` is bounded below. -/
theorem steady_gaussIter_bound_of_noncollapsed [SigmaCompactSpace M] {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x) :
    ∃ hu : ∀ x : M, 1 ≤ shiftedPotential f p x, ∀ a : ℕ, ∃ K : ℝ, ∀ x : M,
      a₁ < paperPotential f x →
        Real.sqrt (normSq0S g x (a + 2)
          (gaussIter g (metricRicci g) (transportSection (g := g) hcrit hp h01)
            (levelDerivTensor (g := g) hcrit hp h01 hu) a x)) ≤
          K * shiftedPotential f p x ^ (-(1 + (a : ℝ) / 2)) := by
  obtain ⟨q, hu, hRic⟩ := steady_ricci_decay h
  obtain ⟨p₀, hp₀, hmin, _⟩ := steady_unique_potential_minimum h
  have hp₀p : p₀ = p := hcrit p₀ hp₀
  have hqp : q = p := by
    by_contra hne
    have h1 := hmin q (by rw [hp₀p]; exact hne)
    have h2 := hu p₀
    rw [shiftedPotential_apply] at h2
    linarith
  rw [hqp] at hu hRic
  obtain ⟨B, _hB, hgrad⟩ := steady_gradient_bounded h
  have hB : ∀ x : M, Real.sqrt (normGradSqFun g (paperPotential f) x) ≤ B := by
    intro x
    rw [normGradSq_paperPotential]
    exact hgrad x
  exact ⟨hu, fun a => steady_gaussIter_bound h.steady hcrit hp h01 hu hB hc₀ hlow hRic a⟩
end BryantVerification.LevelLift
