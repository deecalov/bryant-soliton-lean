import BryantSymmetry.LevelTangentLie
import BryantSymmetry.GradientDriftCommutation
import BryantSymmetry.SolitonLevelDecay
import BryantSymmetry.ReferenceLie
import BryantSymmetry.EvolvingBootstrap

/-!
# The derivative of the Lie derivative of the metric with a slot along the gradient

On the steady soliton let `X = ∇F` (`D X = Ric`) and let `U` be a smooth vector field which near
a point `x` is tangent to the levels of `F` and satisfies `[U, X] ∥ X` (the lifted fields of
Section 3 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264)).  Put `h = L_U g`,
`η = g(U, ·)` and let `σ` be a one-form with `σ |X|² = -2 Ric(X, ·)` near `x`.  Then near `x`

  `g(D_X U, w) = Ric(U, w) + σ(U) g(X, w)`,  `h(X, w) = σ(U) g(X, w)`

(`flat_nabla_gradient_first`, `lie_gradient_first`), and the covariant derivatives of these
identities give all components of `∇h` with a slot equal to `X`:

* `(∇_a h)(X, e) = d(σ(U))(a) g(X, e) + σ(U) Ric(a, e) - h(D_a X, e)`
  (`nabla_lie_gradient_second`);
* `(∇²η)(b, X, e) = (∇_b Ric)(U, e) + Ric(D_b U, e) + d(σ(U))(b) g(X, e) + σ(U) Ric(b, e)
  - g(D_{D_b X} U, e)` (`nabla_flat_gradient_second`);
* `(∇²η)(X, b, e) = (∇²η)(b, X, e) - Rm(X, b, e, U)` (the Ricci identity `flat_second_comm`) and
  `Rm(X, b, e, u) = (∇_e Ric)(u, b) - (∇_u Ric)(e, b)` (the same identity for `dF`,
  `rm_gradient_first`).

Hence, when `|Ric| ≤ R₁`, `|∇Ric| ≤ R₂`, `|σ| ≤ S₀`, `|∇σ| ≤ S₁`, `|X| ≤ B`, `|U| ≤ C₀` and
`|DU| ≤ C₁` at `x`, every component of `∇h` at `x` with a slot equal to `X` is bounded by an
explicit polynomial `Q` of these constants (`nabla_lie_gradient_bounds`).  With the weights of
Part 84 and `|U| ≤ C √u`, `|DU| ≤ C` this is `O(u⁻¹)`: only the components of `∇(L_U g)`
tangent to the levels have the rate `u^(-9/16)` of the proof of Proposition 3.2.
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
open DifferentialGeometry.Tensor.RicciIdentity
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Roundness BryantVerification.LevelGeometry BryantVerification.MetricLimit
open BryantVerification.TensorPullback
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

/-! ### Slots -/

omit [IsManifold (model 3) ∞ M] [T2Space M] in
theorem cons_single_eq_vec2 {x : M} (a b : TangentSpace (model 3) x) :
    (Fin.cons a (fun _ : Fin 1 => b) : Fin 2 → TangentSpace (model 3) x) = vec2 a b := by
  funext i
  fin_cases i <;> rfl

/-- The Ricci tensor field on a pair of vectors. -/
theorem metricRicci_vec2 (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (a b : TangentSpace (model 3) x) : metricRicci g x (vec2 a b) = ricciTensor g x a b := by
  rw [metricRicci_apply, metricRicciAt_apply_eq_ricciTensor]

/-! ### The Ricci identity for the dual one-form of a vector field -/

/-- **The Ricci identity**: `(∇²η)(a, b, e) - (∇²η)(b, a, e) = -Rm(a, b, e, W)` for
`η = g(W, ·)`. -/
theorem flat_second_comm (g : SmoothRiemannianMetric (model 3) M) (W : SmoothVectorField M)
    (x : M) (a b e : TangentSpace (model 3) x) :
    metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x (vec3 a b e) -
        metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x (vec3 b a e) =
      -(metricRm04 g x (vec4 a b e (W x))) := by
  classical
  obtain ⟨basis, horth⟩ := exists_orthonormal_basis (I := model 3) g x
  have hinv := metricInverseInBasis_identity_of_orthonormal g basis horth
  have h0 : TotalNabla0SRealizes 1 (metricCov g) (metricFlatTensor g W)
      (metricNabla0S g (metricFlatTensor g W)) := totalNabla0S_realizes _ _ _ _
  have h1 : TotalNabla0SRealizes 2 (metricCov g) (metricNabla0S g (metricFlatTensor g W))
      (metricNabla0S g (metricNabla0S g (metricFlatTensor g W))) := totalNabla0S_realizes _ _ _ _
  have hr : Nabla20SRealizesAt 1 (metricCov g) (metricFlatTensor g W)
      (metricNabla0S g (metricFlatTensor g W)) x
      (metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x) :=
    ⟨fun y X slots => h0 X y slots, fun X slots => h1 X x slots⟩
  have hc := tensor0S_ricciIdentity_of_leviCivita g (metricRm13 g)
    (metricFlatTensor g W) (metricNabla0S g (metricFlatTensor g W)) (metricFlatTensor g W x)
    (metricNabla0S g (metricFlatTensor g W) x)
    (metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x)
    (metricCurvatureSections g).rm13Realizes rfl rfl hr
  have hLower : Rm04LowersRm13At g x (metricRm13 g x) (metricRm04 g x) :=
    rm04LowersRm13At_of_realizes g (metricCov g) (metricRm13 g) (metricRm04 g)
      (metricCurvatureSections g).rm13Realizes (metricCurvatureSections g).rm04Realizes x
  have hform (β : Tensor0SSpace 1 (model 3) x) (P Q R : TangentSpace (model 3) x) :
      metricRm13 g x β (vec3 P Q R) =
        ∑ k, β (fun _ : Fin 1 => basis k) * metricRm04 g x (vec4 P Q R (basis k)) := by
    rw [rm13_oneForm_apply_eq_sum_inv_flat g basis identityInvMetric hinv
      (metricRm13 g x) β P Q R]
    apply Finset.sum_congr rfl
    intro p _
    rw [hLower P Q R (basis p)]
    congr 1
    rw [Finset.sum_eq_single p]
    · simp [identityInvMetric, diagonalInvMetric]
    · intro q _ hqp
      simp [identityInvMetric, diagonalInvMetric, Ne.symm hqp]
    · simp
  have hh := hc a b (fun _ : Fin 1 => e)
  have hleft : metricTraceInput a b (fun _ : Fin 1 => e) = vec3 a b e := by
    funext q
    fin_cases q <;> rfl
  have hright : metricTraceInput b a (fun _ : Fin 1 => e) = vec3 b a e := by
    funext q
    fin_cases q <;> rfl
  rw [hleft, hright] at hh
  unfold curvatureAction0SAt at hh
  rw [Fin.sum_univ_one, hform] at hh
  have hu (k : Fin (Module.finrank ℝ (TangentSpace (model 3) x))) :
      oneFormAtSlot0S (metricFlatTensor g W x) (fun _ : Fin 1 => e) 0
        (fun _ : Fin 1 => basis k) = g.inner x (W x) (basis k) := by
    rw [oneFormAtSlot0S_apply, metricFlatTensor_apply, Function.update_self]
  simp only [hu] at hh
  rw [hh, vec4_last_expand g basis horth (metricRm04 g x) a b e (W x)]

/-- **On the soliton the covariant derivative of `dF` is the Ricci tensor field.** -/
theorem flat_gradient_nabla (hs : gradientRicciSoliton g f 0) :
    metricNabla0S g (metricFlatTensor g (potentialGradientSection g f)) = metricRicci g := by
  refine DFunLike.ext _ _ (fun x => ?_)
  refine tensor0SSpace_ext (I := model 3) 2 x (fun v => ?_)
  have hv : v = vec2 (v 0) (v 1) := by
    funext i
    fin_cases i <;> rfl
  rw [hv, metricNabla_flat_apply, cov_gradient_inner g f hs, metricRicci_vec2]

/-- **The curvature with the gradient in the last slot** is an antisymmetrised derivative of the
Ricci tensor: `Rm(a, b, e, X) = -((∇_a Ric)(b, e) - (∇_b Ric)(a, e))`. -/
theorem rm_gradient_last (hs : gradientRicciSoliton g f 0) (x : M)
    (a b e : TangentSpace (model 3) x) :
    metricRm04 g x (vec4 a b e (potentialGradientSection g f x)) =
      -(metricNabla0S g (metricRicci g) x (vec3 a b e) -
        metricNabla0S g (metricRicci g) x (vec3 b a e)) := by
  have h := flat_second_comm g (potentialGradientSection g f) x a b e
  rw [flat_gradient_nabla hs] at h
  linarith

/-- **The curvature with the gradient in the first slot**:
`Rm(X, b, e, u) = (∇_e Ric)(u, b) - (∇_u Ric)(e, b)`. -/
theorem rm_gradient_first (hs : gradientRicciSoliton g f 0) (x : M)
    (b e u : TangentSpace (model 3) x) :
    metricRm04 g x (vec4 (potentialGradientSection g f x) b e u) =
      metricNabla0S g (metricRicci g) x (vec3 e u b) -
        metricNabla0S g (metricRicci g) x (vec3 u e b) := by
  have hRm04 : rm04RealizesConnection g (leviCivitaConnectionOfMetric g) (metricRm04 g) :=
    (metricCurvatureSections g).rm04Realizes
  have hPair : ∀ P Q R S : TangentSpace (model 3) x,
      metricRm04 g x (vec4 P Q R S) = metricRm04 g x (vec4 R S P Q) :=
    rm04PairSymmAt_of_leviCivita_realizes g (metricRm04 g) hRm04 (x := x)
  have hOutput : ∀ P Q R S : TangentSpace (model 3) x,
      metricRm04 g x (vec4 P Q R S) = -metricRm04 g x (vec4 P Q S R) :=
    rm04OutputSkewAt_of_leviCivita_realizes g (metricRm04 g) hRm04 (x := x)
  rw [hPair (potentialGradientSection g f x) b e u,
    hOutput e u (potentialGradientSection g f x) b, rm_gradient_last hs x e u b]
  ring

/-! ### The identities near a point where the field is tangent to the levels -/

/-- **The covariant derivative along the gradient**:
`g(D_X U, w) = Ric(U, w) + σ(U) g(X, w)`. -/
theorem flat_nabla_gradient_first (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M)
    (σ : Tensor0SField (I := model 3) (M := M) (n := ∞) 1) {y : M}
    (hU : (fun z => g.inner z (U z) (potentialGradientSection g f z)) =ᶠ[𝓝 y]
      fun _ => (0 : ℝ))
    (hbr : ∃ φ : ℝ, VectorField.mlieBracket (model 3) U (potentialGradientSection g f) y =
      φ • potentialGradientSection g f y)
    (hσ : ∀ v : TangentSpace (model 3) y, σ y (fun _ : Fin 1 => v) *
      g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) =
        -2 * ricciTensor g y (potentialGradientSection g f y) v)
    (hN : g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) ≠ 0)
    (w : TangentSpace (model 3) y) :
    g.inner y (LeviCivita g U y (potentialGradientSection g f y)) w =
      ricciTensor g y (U y) w +
        σ y (fun _ : Fin 1 => U y) * g.inner y (potentialGradientSection g f y) w := by
  obtain ⟨φ, hφ⟩ := hbr
  have h1 := cov_along_gradient g f hs U y w
  have h2 := bracket_inner_gradient g f hs U hU
  rw [hφ] at h1 h2
  simp only [map_smul, smul_apply, smul_eq_mul] at h1 h2
  have h3 := hσ (U y)
  rw [ricciTensor_symm g y (potentialGradientSection g f y) (U y)] at h3
  have hφσ : φ = -σ y (fun _ : Fin 1 => U y) := by
    apply mul_right_cancel₀ hN
    linarith
  rw [h1, hφσ]
  ring

/-- **The Lie derivative with a slot along the gradient**: `h(X, w) = σ(U) g(X, w)`. -/
theorem lie_gradient_first (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M)
    (σ : Tensor0SField (I := model 3) (M := M) (n := ∞) 1) {y : M}
    (hU : (fun z => g.inner z (U z) (potentialGradientSection g f z)) =ᶠ[𝓝 y]
      fun _ => (0 : ℝ))
    (hbr : ∃ φ : ℝ, VectorField.mlieBracket (model 3) U (potentialGradientSection g f) y =
      φ • potentialGradientSection g f y)
    (hσ : ∀ v : TangentSpace (model 3) y, σ y (fun _ : Fin 1 => v) *
      g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) =
        -2 * ricciTensor g y (potentialGradientSection g f y) v)
    (hN : g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) ≠ 0)
    (w : TangentSpace (model 3) y) :
    lieDerivMetric g U y (potentialGradientSection g f y) w =
      σ y (fun _ : Fin 1 => U y) * g.inner y (potentialGradientSection g f y) w := by
  rw [cartan_formula_for_lie_deriv_metric]
  have h1 := flat_nabla_gradient_first hs U σ hU hbr hσ hN w
  have h2 := tangent_cov_gradient g f hs U hU w
  have h3 := g.symm y (potentialGradientSection g f y) (LeviCivita g U y w)
  have h4 := ricciTensor_symm g y w (U y)
  change g.inner y (LeviCivita g U y (potentialGradientSection g f y)) w +
    g.inner y (potentialGradientSection g f y) (LeviCivita g U y w) = _
  rw [h1, h3, h2, h4]
  ring

/-- The hypotheses hold in the form used at the nearby points. -/
theorem eventually_tangent_data (U : SmoothVectorField M)
    (σ : Tensor0SField (I := model 3) (M := M) (n := ∞) 1) {x : M}
    (hU : (fun z => g.inner z (U z) (potentialGradientSection g f z)) =ᶠ[𝓝 x]
      fun _ => (0 : ℝ))
    (hbr : ∀ᶠ y in 𝓝 x, ∃ φ : ℝ,
      VectorField.mlieBracket (model 3) U (potentialGradientSection g f) y =
        φ • potentialGradientSection g f y)
    (hσ : ∀ᶠ y in 𝓝 x, ∀ v : TangentSpace (model 3) y, σ y (fun _ : Fin 1 => v) *
      g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) =
        -2 * ricciTensor g y (potentialGradientSection g f y) v)
    (hN : ∀ᶠ y in 𝓝 x,
      g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) ≠ 0) :
    ∀ᶠ y in 𝓝 x,
      ((fun z => g.inner z (U z) (potentialGradientSection g f z)) =ᶠ[𝓝 y] fun _ => (0 : ℝ)) ∧
      (∃ φ : ℝ, VectorField.mlieBracket (model 3) U (potentialGradientSection g f) y =
        φ • potentialGradientSection g f y) ∧
      (∀ v : TangentSpace (model 3) y, σ y (fun _ : Fin 1 => v) *
        g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) =
          -2 * ricciTensor g y (potentialGradientSection g f y) v) ∧
      g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) ≠ 0 := by
  filter_upwards [hU.eventually_nhds, hbr, hσ, hN] with y h1 h2 h3 h4
  exact ⟨h1, h2, h3, h4⟩

/-- The derivative of `σ(U)`. -/
theorem mvfderiv_eval_lift (g : SmoothRiemannianMetric (model 3) M) (U : SmoothVectorField M)
    (σ : Tensor0SField (I := model 3) (M := M) (n := ∞) 1) (x : M)
    (a : TangentSpace (model 3) x) :
    mvfderiv (I := model 3) (fun y : M => σ y (fun _ : Fin 1 => U y)) x a =
      metricNabla0S g σ x (vec2 a (U x)) + σ x (fun _ : Fin 1 => LeviCivita g U x a) := by
  have h := mvfderiv_eval_section g σ U x a
  rw [cons_single_eq_vec2] at h
  exact h

/-- The covariant derivative of `σ(U) dF`. -/
theorem nabla_smul_gradient (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M)
    (σ : Tensor0SField (I := model 3) (M := M) (n := ∞) 1) (x : M)
    (a e : TangentSpace (model 3) x) :
    metricNabla0S g (tensor0SFieldSmulByFun (I := model 3) (M := M) (∞ : WithTop ℕ∞)
        (fun y : M => σ y (fun _ : Fin 1 => U y)) (eval_section_contMDiff σ U)
        (metricFlatTensor g (potentialGradientSection g f))) x (vec2 a e) =
      (metricNabla0S g σ x (vec2 a (U x)) + σ x (fun _ : Fin 1 => LeviCivita g U x a)) *
          g.inner x (potentialGradientSection g f x) e +
        σ x (fun _ : Fin 1 => U x) * ricciTensor g x a e := by
  have hleib := covStep_smulByFun_apply g (eval_section_contMDiff σ U)
    (metricFlatTensor g (potentialGradientSection g f)) x a (fun _ : Fin 1 => e)
  rw [cons_single_eq_vec2] at hleib
  have hθ1 : metricFlatTensor g (potentialGradientSection g f) x (fun _ : Fin 1 => e) =
      g.inner x (potentialGradientSection g f x) e := by
    rw [metricFlatTensor_apply]
  have hθ2 : covStep (I := model 3) g 1 (metricFlatTensor g (potentialGradientSection g f)) x
      (vec2 a e) = ricciTensor g x a e := by
    change metricNabla0S g (metricFlatTensor g (potentialGradientSection g f)) x (vec2 a e) = _
    rw [metricNabla_flat_apply, cov_gradient_inner g f hs]
  rw [hθ1, hθ2, mvfderiv_eval_lift g U σ x a] at hleib
  exact hleib

/-- **The derivative of the Lie derivative with the second slot along the gradient.** -/
theorem nabla_lie_gradient_second (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M)
    (σ : Tensor0SField (I := model 3) (M := M) (n := ∞) 1) {x : M}
    (hU : (fun z => g.inner z (U z) (potentialGradientSection g f z)) =ᶠ[𝓝 x]
      fun _ => (0 : ℝ))
    (hbr : ∀ᶠ y in 𝓝 x, ∃ φ : ℝ,
      VectorField.mlieBracket (model 3) U (potentialGradientSection g f) y =
        φ • potentialGradientSection g f y)
    (hσ : ∀ᶠ y in 𝓝 x, ∀ v : TangentSpace (model 3) y, σ y (fun _ : Fin 1 => v) *
      g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) =
        -2 * ricciTensor g y (potentialGradientSection g f y) v)
    (hN : ∀ᶠ y in 𝓝 x,
      g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) ≠ 0)
    (a e : TangentSpace (model 3) x) :
    metricNabla0S g (metricLieTensor g U) x (vec3 a (potentialGradientSection g f x) e) =
      (metricNabla0S g σ x (vec2 a (U x)) + σ x (fun _ : Fin 1 => LeviCivita g U x a)) *
          g.inner x (potentialGradientSection g f x) e +
        σ x (fun _ : Fin 1 => U x) * ricciTensor g x a e -
        lieDerivMetric g U x (LeviCivita g (potentialGradientSection g f) x a) e := by
  have hloc := eventually_tangent_data U σ hU hbr hσ hN
  have hE : ∀ᶠ y in 𝓝 x,
      tensorInsertField (metricLieTensor g U) (potentialGradientSection g f) y =
        (tensor0SFieldSmulByFun (I := model 3) (M := M) (∞ : WithTop ℕ∞)
          (fun y : M => σ y (fun _ : Fin 1 => U y)) (eval_section_contMDiff σ U)
          (metricFlatTensor g (potentialGradientSection g f))) y := by
    filter_upwards [hloc] with y hy
    obtain ⟨h1, h2, h3, h4⟩ := hy
    refine tensor0SSpace_ext (I := model 3) 1 y (fun v => ?_)
    have hv : (Fin.cons (potentialGradientSection g f y) v :
        Fin 2 → TangentSpace (model 3) y) = vec2 (potentialGradientSection g f y) (v 0) := by
      funext i
      fin_cases i <;> rfl
    rw [tensorInsertField_apply, hv, metricLieTensor_apply,
      lie_gradient_first hs U σ h1 h2 h3 h4 (v 0), tensor0SField_smulByFun_apply,
      Tensor0SSpace.smul_apply, smul_eq_mul, metricFlatTensor_apply]
  have hins := nabla_tensorInsert_apply g (metricLieTensor g U) (potentialGradientSection g f)
    x a e
  have hcongr : metricNabla0S g
      (tensorInsertField (metricLieTensor g U) (potentialGradientSection g f)) x =
      metricNabla0S g (tensor0SFieldSmulByFun (I := model 3) (M := M) (∞ : WithTop ℕ∞)
        (fun y : M => σ y (fun _ : Fin 1 => U y)) (eval_section_contMDiff σ U)
        (metricFlatTensor g (potentialGradientSection g f))) x :=
    covStep_congr_of_eventuallyEq (I := model 3) g hE
  rw [hcongr, nabla_smul_gradient hs U σ x a e, metricLieTensor_apply] at hins
  linarith

/-- **The second covariant derivative of the dual form with the second slot along the
gradient.** -/
theorem nabla_flat_gradient_second (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M)
    (σ : Tensor0SField (I := model 3) (M := M) (n := ∞) 1) {x : M}
    (hU : (fun z => g.inner z (U z) (potentialGradientSection g f z)) =ᶠ[𝓝 x]
      fun _ => (0 : ℝ))
    (hbr : ∀ᶠ y in 𝓝 x, ∃ φ : ℝ,
      VectorField.mlieBracket (model 3) U (potentialGradientSection g f) y =
        φ • potentialGradientSection g f y)
    (hσ : ∀ᶠ y in 𝓝 x, ∀ v : TangentSpace (model 3) y, σ y (fun _ : Fin 1 => v) *
      g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) =
        -2 * ricciTensor g y (potentialGradientSection g f y) v)
    (hN : ∀ᶠ y in 𝓝 x,
      g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) ≠ 0)
    (b e : TangentSpace (model 3) x) :
    metricNabla0S g (metricNabla0S g (metricFlatTensor g U)) x
        (vec3 b (potentialGradientSection g f x) e) =
      metricNabla0S g (metricRicci g) x (vec3 b (U x) e) +
        ricciTensor g x (LeviCivita g U x b) e +
        (metricNabla0S g σ x (vec2 b (U x)) + σ x (fun _ : Fin 1 => LeviCivita g U x b)) *
          g.inner x (potentialGradientSection g f x) e +
        σ x (fun _ : Fin 1 => U x) * ricciTensor g x b e -
        g.inner x (LeviCivita g U x (LeviCivita g (potentialGradientSection g f) x b)) e := by
  have hloc := eventually_tangent_data U σ hU hbr hσ hN
  have hE : ∀ᶠ y in 𝓝 x,
      tensorInsertField (metricNabla0S g (metricFlatTensor g U))
          (potentialGradientSection g f) y =
        (tensorInsertField (metricRicci g) U +
          tensor0SFieldSmulByFun (I := model 3) (M := M) (∞ : WithTop ℕ∞)
            (fun y : M => σ y (fun _ : Fin 1 => U y)) (eval_section_contMDiff σ U)
            (metricFlatTensor g (potentialGradientSection g f))) y := by
    filter_upwards [hloc] with y hy
    obtain ⟨h1, h2, h3, h4⟩ := hy
    refine tensor0SSpace_ext (I := model 3) 1 y (fun v => ?_)
    have hv : (Fin.cons (potentialGradientSection g f y) v :
        Fin 2 → TangentSpace (model 3) y) = vec2 (potentialGradientSection g f y) (v 0) := by
      funext i
      fin_cases i <;> rfl
    have hv' : (Fin.cons (U y) v : Fin 2 → TangentSpace (model 3) y) = vec2 (U y) (v 0) := by
      funext i
      fin_cases i <;> rfl
    rw [tensorInsertField_apply, hv, metricNabla_flat_apply,
      flat_nabla_gradient_first hs U σ h1 h2 h3 h4 (v 0)]
    change _ = tensorInsertField (metricRicci g) U y v +
      (tensor0SFieldSmulByFun (I := model 3) (M := M) (∞ : WithTop ℕ∞)
        (fun y : M => σ y (fun _ : Fin 1 => U y)) (eval_section_contMDiff σ U)
        (metricFlatTensor g (potentialGradientSection g f))) y v
    rw [tensorInsertField_apply, hv', metricRicci_vec2, tensor0SField_smulByFun_apply,
      Tensor0SSpace.smul_apply, smul_eq_mul, metricFlatTensor_apply]
  have hins := nabla_tensorInsert_apply g (metricNabla0S g (metricFlatTensor g U))
    (potentialGradientSection g f) x b e
  have hcongr : metricNabla0S g (tensorInsertField (metricNabla0S g (metricFlatTensor g U))
        (potentialGradientSection g f)) x =
      metricNabla0S g (tensorInsertField (metricRicci g) U +
        tensor0SFieldSmulByFun (I := model 3) (M := M) (∞ : WithTop ℕ∞)
          (fun y : M => σ y (fun _ : Fin 1 => U y)) (eval_section_contMDiff σ U)
          (metricFlatTensor g (potentialGradientSection g f))) x :=
    covStep_congr_of_eventuallyEq (I := model 3) g hE
  have hadd : metricNabla0S g (tensorInsertField (metricRicci g) U +
        tensor0SFieldSmulByFun (I := model 3) (M := M) (∞ : WithTop ℕ∞)
          (fun y : M => σ y (fun _ : Fin 1 => U y)) (eval_section_contMDiff σ U)
          (metricFlatTensor g (potentialGradientSection g f))) x (vec2 b e) =
      metricNabla0S g (tensorInsertField (metricRicci g) U) x (vec2 b e) +
        metricNabla0S g (tensor0SFieldSmulByFun (I := model 3) (M := M) (∞ : WithTop ℕ∞)
          (fun y : M => σ y (fun _ : Fin 1 => U y)) (eval_section_contMDiff σ U)
          (metricFlatTensor g (potentialGradientSection g f))) x (vec2 b e) := by
    rw [metricNabla0S_add]
    rfl
  have hric := nabla_tensorInsert_apply g (metricRicci g) U x b e
  rw [hcongr, hadd, hric, nabla_smul_gradient hs U σ x b e, metricRicci_vec2,
    metricNabla_flat_apply] at hins
  linarith

/-! ### The bounds -/

/-- A square root bounded through itself. -/
theorem sqrt_le_of_le_mul_sqrt {t P : ℝ} (ht : 0 ≤ t) (hP : 0 ≤ P)
    (h : t ≤ P * Real.sqrt t) : Real.sqrt t ≤ P := by
  by_contra hc
  rw [not_le] at hc
  have hsq := Real.mul_self_sqrt ht
  nlinarith [mul_pos (sub_pos.mpr hc) (lt_of_le_of_lt hP hc)]

/-- **Every component of `∇(L_U g)` with a slot along the gradient** is bounded by the
curvature, the one-form `σ`, the field and its covariant derivative at the point. -/
theorem nabla_lie_gradient_bounds (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M)
    (σ : Tensor0SField (I := model 3) (M := M) (n := ∞) 1) {x : M}
    (hU : (fun z => g.inner z (U z) (potentialGradientSection g f z)) =ᶠ[𝓝 x]
      fun _ => (0 : ℝ))
    (hbr : ∀ᶠ y in 𝓝 x, ∃ φ : ℝ,
      VectorField.mlieBracket (model 3) U (potentialGradientSection g f) y =
        φ • potentialGradientSection g f y)
    (hσ : ∀ᶠ y in 𝓝 x, ∀ v : TangentSpace (model 3) y, σ y (fun _ : Fin 1 => v) *
      g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) =
        -2 * ricciTensor g y (potentialGradientSection g f y) v)
    (hN : ∀ᶠ y in 𝓝 x,
      g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) ≠ 0)
    {R1 R2 S0 S1 B C0 C1 : ℝ} (hR10 : 0 ≤ R1) (hR20 : 0 ≤ R2) (hS00 : 0 ≤ S0)
    (hS10 : 0 ≤ S1) (hB0 : 0 ≤ B) (hC00 : 0 ≤ C0) (hC10 : 0 ≤ C1)
    (hR1 : ∀ a b : TangentSpace (model 3) x, |ricciTensor g x a b| ≤
      R1 * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b)))
    (hR2 : ∀ a b c : TangentSpace (model 3) x,
      |metricNabla0S g (metricRicci g) x (vec3 a b c)| ≤
        R2 * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) *
          Real.sqrt (g.inner x c c)))
    (hS0 : ∀ a : TangentSpace (model 3) x, |σ x (fun _ : Fin 1 => a)| ≤
      S0 * Real.sqrt (g.inner x a a))
    (hS1 : ∀ a b : TangentSpace (model 3) x, |metricNabla0S g σ x (vec2 a b)| ≤
      S1 * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b)))
    (hB : Real.sqrt (g.inner x (potentialGradientSection g f x)
      (potentialGradientSection g f x)) ≤ B)
    (hC0 : Real.sqrt (g.inner x (U x) (U x)) ≤ C0)
    (hC1 : ∀ a b : TangentSpace (model 3) x, |g.inner x (LeviCivita g U x a) b| ≤
      C1 * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b)))
    (a e : TangentSpace (model 3) x) :
    |metricNabla0S g (metricLieTensor g U) x
        (vec3 a (potentialGradientSection g f x) e)| ≤
      (5 * (S1 * C0 + S0 * C1) * B + 5 * (S0 * C0 * R1) + 6 * (C1 * R1) + 6 * (R2 * C0)) *
        (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x e e)) ∧
    |metricNabla0S g (metricLieTensor g U) x
        (vec3 a e (potentialGradientSection g f x))| ≤
      (5 * (S1 * C0 + S0 * C1) * B + 5 * (S0 * C0 * R1) + 6 * (C1 * R1) + 6 * (R2 * C0)) *
        (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x e e)) ∧
    |metricNabla0S g (metricLieTensor g U) x
        (vec3 (potentialGradientSection g f x) a e)| ≤
      (5 * (S1 * C0 + S0 * C1) * B + 5 * (S0 * C0 * R1) + 6 * (C1 * R1) + 6 * (R2 * C0)) *
        (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x e e)) := by
  set X := potentialGradientSection g f with hXdef
  have hn : ∀ v : TangentSpace (model 3) x, 0 ≤ Real.sqrt (g.inner x v v) :=
    fun v => Real.sqrt_nonneg _
  -- the covariant derivatives of the field and of the gradient as vectors
  have hDU : ∀ v : TangentSpace (model 3) x,
      Real.sqrt (g.inner x (LeviCivita g U x v) (LeviCivita g U x v)) ≤
        C1 * Real.sqrt (g.inner x v v) := by
    intro v
    refine sqrt_le_of_le_mul_sqrt (metric_diag_nonneg g x _) (mul_nonneg hC10 (hn v)) ?_
    have h := hC1 v (LeviCivita g U x v)
    rw [abs_of_nonneg (metric_diag_nonneg g x _)] at h
    linarith
  have hDX : ∀ v : TangentSpace (model 3) x,
      Real.sqrt (g.inner x (LeviCivita g X x v) (LeviCivita g X x v)) ≤
        R1 * Real.sqrt (g.inner x v v) := by
    intro v
    refine sqrt_le_of_le_mul_sqrt (metric_diag_nonneg g x _) (mul_nonneg hR10 (hn v)) ?_
    have h := hR1 v (LeviCivita g X x v)
    rw [← cov_gradient_inner g f hs x v (LeviCivita g X x v),
      abs_of_nonneg (metric_diag_nonneg g x _)] at h
    linarith
  -- the Lie derivative
  have hA : ∀ u w : TangentSpace (model 3) x, |lieDerivMetric g U x u w| ≤
      2 * C1 * (Real.sqrt (g.inner x u u) * Real.sqrt (g.inner x w w)) := by
    intro u w
    rw [cartan_formula_for_lie_deriv_metric]
    change |g.inner x (LeviCivita g U x u) w + g.inner x u (LeviCivita g U x w)| ≤ _
    rw [g.symm x u (LeviCivita g U x w)]
    refine (abs_add_le _ _).trans ?_
    have h1 := hC1 u w
    have h2 := hC1 w u
    rw [mul_comm (Real.sqrt (g.inner x w w))] at h2
    linarith
  -- the function `σ(U)` and its differential
  have hh0 : |σ x (fun _ : Fin 1 => U x)| ≤ S0 * C0 :=
    (hS0 (U x)).trans (mul_le_mul_of_nonneg_left hC0 hS00)
  have hdh : ∀ v : TangentSpace (model 3) x,
      |metricNabla0S g σ x (vec2 v (U x)) + σ x (fun _ : Fin 1 => LeviCivita g U x v)| ≤
        (S1 * C0 + S0 * C1) * Real.sqrt (g.inner x v v) := by
    intro v
    refine (abs_add_le _ _).trans ?_
    have h1 := (hS1 v (U x)).trans (mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_left hC0 (hn v)) hS10)
    have h2 := (hS0 (LeviCivita g U x v)).trans (mul_le_mul_of_nonneg_left (hDU v) hS00)
    calc _ ≤ S1 * (Real.sqrt (g.inner x v v) * C0) + S0 * (C1 * Real.sqrt (g.inner x v v)) :=
          add_le_add h1 h2
      _ = _ := by ring
  have hXe : ∀ w : TangentSpace (model 3) x, |g.inner x (X x) w| ≤
      B * Real.sqrt (g.inner x w w) := by
    intro w
    exact (abs_metric_inner_le g x (X x) w).trans (mul_le_mul_of_nonneg_right hB (hn w))
  -- the term `d(σ(U)) g(X, ·)`
  have hterm1 : ∀ v w : TangentSpace (model 3) x,
      |(metricNabla0S g σ x (vec2 v (U x)) + σ x (fun _ : Fin 1 => LeviCivita g U x v)) *
        g.inner x (X x) w| ≤
        (S1 * C0 + S0 * C1) * B *
          (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
    intro v w
    rw [abs_mul]
    calc _ ≤ (S1 * C0 + S0 * C1) * Real.sqrt (g.inner x v v) *
          (B * Real.sqrt (g.inner x w w)) :=
          mul_le_mul (hdh v) (hXe w) (abs_nonneg _)
            (mul_nonneg (by positivity) (hn v))
      _ = _ := by ring
  have hterm2 : ∀ v w : TangentSpace (model 3) x,
      |σ x (fun _ : Fin 1 => U x) * ricciTensor g x v w| ≤
        S0 * C0 * R1 * (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
    intro v w
    rw [abs_mul]
    calc _ ≤ S0 * C0 * (R1 * (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w))) :=
          mul_le_mul hh0 (hR1 v w) (abs_nonneg _) (mul_nonneg hS00 hC00)
      _ = _ := by ring
  -- the second covariant derivative of the dual form with the second slot along the gradient
  have hD2 : ∀ v w : TangentSpace (model 3) x,
      |metricNabla0S g (metricNabla0S g (metricFlatTensor g U)) x (vec3 v (X x) w)| ≤
        (R2 * C0 + R1 * C1 + (S1 * C0 + S0 * C1) * B + S0 * C0 * R1 + C1 * R1) *
          (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
    intro v w
    rw [nabla_flat_gradient_second hs U σ hU hbr hσ hN v w]
    have t1 := (hR2 v (U x) w).trans (mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hC0 (hn v)) (hn w)) hR20)
    have t2 := (hR1 (LeviCivita g U x v) w).trans (mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_right (hDU v) (hn w)) hR10)
    have t3 := hterm1 v w
    have t4 := hterm2 v w
    have t5 := (hC1 (LeviCivita g X x v) w).trans (mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_right (hDX v) (hn w)) hC10)
    refine (abs_sub _ _).trans ?_
    refine (add_le_add ((abs_add_le _ _).trans (add_le_add ((abs_add_le _ _).trans
      (add_le_add ((abs_add_le _ _).trans (add_le_add t1 t2)) t3)) t4)) t5).trans_eq ?_
    ring
  -- the curvature term
  have hRm : ∀ v w : TangentSpace (model 3) x, |metricRm04 g x (vec4 (X x) v w (U x))| ≤
      2 * (R2 * C0) * (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
    intro v w
    rw [rm_gradient_first hs x v w (U x)]
    have t1 := (hR2 w (U x) v).trans (mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hC0 (hn w)) (hn v)) hR20)
    have t2 := (hR2 (U x) w v).trans (mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right hC0 (hn w)) (hn v)) hR20)
    refine (abs_sub _ _).trans ((add_le_add t1 t2).trans_eq ?_)
    ring
  -- the second covariant derivative with the first slot along the gradient
  have hD2' : ∀ v w : TangentSpace (model 3) x,
      |metricNabla0S g (metricNabla0S g (metricFlatTensor g U)) x (vec3 (X x) v w)| ≤
        (R2 * C0 + R1 * C1 + (S1 * C0 + S0 * C1) * B + S0 * C0 * R1 + C1 * R1 +
            2 * (R2 * C0)) *
          (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
    intro v w
    have hcomm := flat_second_comm g U x (X x) v w
    have h1 := hD2 v w
    have h2 := hRm v w
    have hrw : metricNabla0S g (metricNabla0S g (metricFlatTensor g U)) x (vec3 (X x) v w) =
        metricNabla0S g (metricNabla0S g (metricFlatTensor g U)) x (vec3 v (X x) w) -
          metricRm04 g x (vec4 (X x) v w (U x)) := by linarith
    rw [hrw]
    refine (abs_sub _ _).trans ((add_le_add h1 h2).trans_eq ?_)
    ring
  have hP : 0 ≤ Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x e e) :=
    mul_nonneg (hn a) (hn e)
  have hpos1 : 0 ≤ (S1 * C0 + S0 * C1) * B := by positivity
  have hpos2 : 0 ≤ S0 * C0 * R1 := by positivity
  have hpos3 : 0 ≤ C1 * R1 := by positivity
  have hpos4 : 0 ≤ R2 * C0 := by positivity
  -- the component with the second slot along the gradient
  have hsecond : ∀ v w : TangentSpace (model 3) x,
      |metricNabla0S g (metricLieTensor g U) x (vec3 v (X x) w)| ≤
        ((S1 * C0 + S0 * C1) * B + S0 * C0 * R1 + 2 * (C1 * R1)) *
          (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
    intro v w
    rw [nabla_lie_gradient_second hs U σ hU hbr hσ hN v w]
    have t1 := hterm1 v w
    have t2 := hterm2 v w
    have t3 := (hA (LeviCivita g X x v) w).trans (mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_right (hDX v) (hn w)) (by positivity : (0 : ℝ) ≤ 2 * C1))
    refine (abs_sub _ _).trans ?_
    refine (add_le_add ((abs_add_le _ _).trans (add_le_add t1 t2)) t3).trans_eq ?_
    ring
  have hle : ∀ {q : ℝ}, q ≤ 5 * (S1 * C0 + S0 * C1) * B + 5 * (S0 * C0 * R1) + 6 * (C1 * R1) +
      6 * (R2 * C0) → q * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x e e)) ≤
      (5 * (S1 * C0 + S0 * C1) * B + 5 * (S0 * C0 * R1) + 6 * (C1 * R1) + 6 * (R2 * C0)) *
        (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x e e)) :=
    fun hq => mul_le_mul_of_nonneg_right hq hP
  refine ⟨?_, ?_, ?_⟩
  · exact (hsecond a e).trans (hle (by nlinarith))
  · -- the symmetry in the last two slots
    have h1 := nabla_lieTensor_apply g U x a e (X x)
    have h2 := nabla_lieTensor_apply g U x a (X x) e
    have heq : metricNabla0S g (metricLieTensor g U) x (vec3 a e (X x)) =
        metricNabla0S g (metricLieTensor g U) x (vec3 a (X x) e) := by linarith
    rw [heq]
    exact (hsecond a e).trans (hle (by nlinarith))
  · rw [nabla_lieTensor_apply g U x (X x) a e]
    have h1 := hD2' a e
    have h2 := hD2' e a
    rw [mul_comm (Real.sqrt (g.inner x e e))] at h2
    refine (abs_add_le _ _).trans ((add_le_add h1 h2).trans ?_)
    rw [← add_mul]
    exact hle (by nlinarith)

end BryantVerification.LevelLift
