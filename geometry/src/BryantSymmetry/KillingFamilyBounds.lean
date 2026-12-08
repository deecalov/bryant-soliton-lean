import BryantSymmetry.ReferenceLie
import BryantSymmetry.CompactInterpolation
import BryantSymmetry.EvolvingBootstrap
import BryantSymmetry.EvolvingFamilyBounds
import BryantSymmetry.ReferenceBoundOfEvolving

/-!
# A Killing field of the limit metric along a converging family of metrics

Let `γ_s` be a family of Riemannian metrics on a compact manifold which converges to a metric
`γ̄` in `C¹` with the rate `s^(-ε)` and is bounded in every `C^q` (with respect to `γ̄`), and let
`W` be a Killing field of `γ̄`.  Then for all large `s`, in the norms and with the Levi-Civita
connections of the metrics `γ_s` themselves (`killing_family_bounds`):

* `γ̄ / 2 ≤ γ_s ≤ 2 γ̄`;
* `|∇(L_W γ_s)| ≤ C s^(-ε/2)`;
* `|γ_s(∇_a W, b)| ≤ C |a| |b|` and `γ_s(W, W) ≤ C`.

The first derivative of the Lie derivative has only half of the rate: the second derivatives of
`γ_s - γ̄` are controlled by the interpolation between the first (rate `ε`) and the third
(bounded) of Part 86, the Lie derivative is the linear operator `refLie` of the difference
`γ_s - γ̄` (because `L_W γ̄ = 0`), and the norms of `γ̄` are changed to the norms of `γ_s` by the
reference change of the library.  The covariant derivative of `W` is controlled through the
Koszul formula `2 γ(∇_a W, b) = (L_W γ)(a, b) + dθ(a, b)`, `θ = γ(W, ·)`, in which the exterior
derivative does not depend on the metric (`covStep_one_antisymm`, `covStep_flat_eq_half`).

These are the intrinsic estimates on the level surfaces behind the bound
`sup |D(L_U g)| ≤ O(r^(-9/16))` in the proof of Proposition 3.2 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264).
-/

set_option autoImplicit false
noncomputable section
open Bundle Manifold Set Filter Function
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.TensorPullback
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.TensorLieDeriv DifferentialGeometry.PDE.DeTurck
open DifferentialGeometry.PDE.RicciFlow.Pullback DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Geometry.Tensor
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open BryantVerification.Killing BryantVerification.MetricLimit BryantVerification.Interpolation
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E] [NeZero (Module.finrank ℝ E)]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {N : Type*} [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N] [T2Space N]
  [IsManifold I 1 N] [IsManifold I 2 N]

/-! ### Values and norms -/

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [IsManifold I 2 N] in
/-- The value of a tensor field is bounded by its norm. -/
theorem abs_apply_le_pnorm (g : SmoothRiemannianMetric I N) {r : ℕ}
    (T : Tensor0SField (I := I) (M := N) (n := ∞) r) (y : N) (v : Fin r → TangentSpace I y) :
    |T y v| ≤ pnorm g T 0 y * ∏ a : Fin r, Real.sqrt (g.inner y (v a) (v a)) := by
  classical
  obtain ⟨basis, hON⟩ := exists_orthonormal_basis (I := I) g y
  exact abs_apply_le_sqrt_normSq0S (I := I) g y r basis hON (T y) v

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [IsManifold I 2 N] in
/-- The value of the covariant derivative is bounded by the norm of the first order. -/
theorem abs_covStep_le_pnorm (g : SmoothRiemannianMetric I N) {r : ℕ}
    (T : Tensor0SField (I := I) (M := N) (n := ∞) r) (y : N)
    (v : Fin (r + 1) → TangentSpace I y) :
    |covStep (I := I) g r T y v| ≤
      pnorm g T 1 y * ∏ a : Fin (r + 1), Real.sqrt (g.inner y (v a) (v a)) := by
  rw [← pnorm_covStep]
  exact abs_apply_le_pnorm g (covStep (I := I) g r T) y v

omit [FiniteDimensional ℝ E] [CompleteSpace E] [NeZero (Module.finrank ℝ E)] [I.Boundaryless]
  [T2Space N] [IsManifold I 1 N] [IsManifold I 2 N] in
/-- The product of the lengths of two vectors. -/
theorem prod_sqrt_pair (g : SmoothRiemannianMetric I N) (y : N) (a b : TangentSpace I y) :
    ∏ i : Fin 2, Real.sqrt (g.inner y ((![a, b] : Fin 2 → TangentSpace I y) i)
        ((![a, b] : Fin 2 → TangentSpace I y) i)) =
      Real.sqrt (g.inner y a a) * Real.sqrt (g.inner y b b) := by
  rw [Fin.prod_univ_two]
  rfl

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [IsManifold I 2 N] in
/-- **Metrics which are close in `C⁰` are uniformly equivalent.** -/
theorem metric_equiv_of_diff_norm (γ γbar : SmoothRiemannianMetric I N) (y : N) {δ : ℝ}
    (hδ : tensor02CovDerivNormWith (I := I) 0
      (metricTensorField (I := I) γ - metricTensorField (I := I) γbar) γbar γbar y ≤ δ)
    (hδ2 : δ ≤ 1 / 2) (v : TangentSpace I y) :
    (2 : ℝ)⁻¹ * γbar.inner y v v ≤ γ.inner y v v ∧ γ.inner y v v ≤ 2 * γbar.inner y v v := by
  rw [tensor02CovDerivNormWith_eq_pnorm] at hδ
  have h := abs_apply_le_pnorm γbar
    (metricTensorField (I := I) γ - metricTensorField (I := I) γbar) y ![v, v]
  rw [prod_sqrt_pair] at h
  have hval : (metricTensorField (I := I) γ - metricTensorField (I := I) γbar) y ![v, v] =
      γ.inner y v v - γbar.inner y v v := by
    change metricTensorField (I := I) γ y ![v, v] - metricTensorField (I := I) γbar y ![v, v] = _
    rw [metricTensorField_apply, metricTensorField_apply]
    rfl
  have ht : 0 ≤ γbar.inner y v v := metric_diag_nonneg γbar y v
  rw [hval, Real.mul_self_sqrt ht] at h
  have h2 : |γ.inner y v v - γbar.inner y v v| ≤ 1 / 2 * γbar.inner y v v :=
    h.trans (mul_le_mul_of_nonneg_right (hδ.trans hδ2) ht)
  obtain ⟨h3, h4⟩ := abs_le.mp h2
  constructor <;> linarith

/-! ### The exterior derivative of a one-form and the Koszul formula -/

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [IsManifold I 2 N] in
/-- **The antisymmetric part of the covariant derivative of a one-form does not depend on the
metric** (it is the exterior derivative; torsion freeness). -/
theorem covStep_one_antisymm (g₁ g₂ : SmoothRiemannianMetric I N)
    (θ : Tensor0SField (I := I) (M := N) (n := ∞) 1) (x : N) (a b : TangentSpace I x) :
    covStep (I := I) g₁ 1 θ x ![a, b] - covStep (I := I) g₁ 1 θ x ![b, a] =
      covStep (I := I) g₂ 1 θ x ![a, b] - covStep (I := I) g₂ 1 θ x ![b, a] := by
  classical
  obtain ⟨X, hX⟩ := ContMDiffSection.exists_eq_at
    (I := I) (F := E) (V := TangentSpace I) (n := (⊤ : ℕ∞)) x a
  obtain ⟨Z, hZ⟩ := ContMDiffSection.exists_eq_at
    (I := I) (F := E) (V := TangentSpace I) (n := (⊤ : ℕ∞)) x b
  have hupd : ∀ (c w : TangentSpace I x),
      Function.update (fun _ : Fin 1 => c) 0 w = fun _ : Fin 1 => w := by
    intro c w
    funext i
    rw [Subsingleton.elim i 0, Function.update_self]
  have hadd : ∀ u w : TangentSpace I x,
      θ x (fun _ : Fin 1 => u + w) = θ x (fun _ : Fin 1 => u) + θ x (fun _ : Fin 1 => w) := by
    intro u w
    have h := (θ x).toMultilinearMap.map_update_add
      (fun _ : Fin 1 => (0 : TangentSpace I x)) 0 u w
    rw [hupd, hupd, hupd] at h
    exact h
  have key : ∀ g : SmoothRiemannianMetric I N,
      covStep (I := I) g 1 θ x ![a, b] - covStep (I := I) g 1 θ x ![b, a] =
        mvfderiv (I := I) (fun y : N => θ y (fun _ : Fin 1 => Z y)) x a -
          mvfderiv (I := I) (fun y : N => θ y (fun _ : Fin 1 => X y)) x b -
          θ x (fun _ : Fin 1 =>
            VectorField.mlieBracket I (fun y : N => X y) (fun y : N => Z y) x) := by
    intro g
    have h1 := covStep_eval_smooth_slots g 1 θ X (fun _ : Fin 1 => Z) x
    have h2 := covStep_eval_smooth_slots g 1 θ Z (fun _ : Fin 1 => X) x
    rw [Fin.sum_univ_one] at h1 h2
    have e1 : (Fin.cons (X x) (fun _ : Fin 1 => Z x) : Fin (1 + 1) → TangentSpace I x) =
        ![a, b] := by
      funext i
      fin_cases i
      · exact hX
      · exact hZ
    have e2 : (Fin.cons (Z x) (fun _ : Fin 1 => X x) : Fin (1 + 1) → TangentSpace I x) =
        ![b, a] := by
      funext i
      fin_cases i
      · exact hZ
      · exact hX
    rw [e1, hupd] at h1
    rw [e2, hupd] at h2
    have htor0 : (leviCivitaConnectionOfMetric (I := I) g).torsion = 0 :=
      funext fun y => leviCivitaConnectionOfMetric_isTorsionFree (I := I) g y
    have ht := (CovariantDerivative.torsion_eq_zero_iff
      (leviCivitaConnectionOfMetric (I := I) g)).mp htor0
      (X := fun y : N => X y) (Y := fun y : N => Z y) (x := x)
      X.mdifferentiableAt Z.mdifferentiableAt
    have hsplit : ((leviCivitaConnectionOfMetric (I := I) g) (fun y : N => Z y) x) (X x) =
        ((leviCivitaConnectionOfMetric (I := I) g) (fun y : N => X y) x) (Z x) +
          VectorField.mlieBracket I (fun y : N => X y) (fun y : N => Z y) x := by
      rw [← ht]
      abel
    rw [hsplit, hadd] at h1
    rw [h1, h2, hX, hZ]
    ring
  rw [key g₁, key g₂]

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [IsManifold I 2 N] in
/-- **The Koszul formula through a reference connection**:
`2 γ(∇_a W, b) = (L_W γ)(a, b) + dθ(a, b)` with `θ = γ(W, ·)` and the exterior derivative
computed with any metric. -/
theorem covStep_flat_eq_half (g gRef : SmoothRiemannianMetric I N)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : N → Type _)⟯) (x : N) (a b : TangentSpace I x) :
    covStep (I := I) g 1 (metricFlatTensor g W) x ![a, b] =
      (1 / 2 : ℝ) * (metricLieTensor g W x ![a, b] +
        (covStep (I := I) gRef 1 (metricFlatTensor g W) x ![a, b] -
          covStep (I := I) gRef 1 (metricFlatTensor g W) x ![b, a])) := by
  have hL : metricLieTensor g W x ![a, b] =
      covStep (I := I) g 1 (metricFlatTensor g W) x ![a, b] +
        covStep (I := I) g 1 (metricFlatTensor g W) x ![b, a] := by
    change metricNabla0S g (metricFlatTensor g W) x ![a, b] +
      metricNabla0S g (metricFlatTensor g W) x
        (fun i => (![a, b] : Fin 2 → TangentSpace I x) ((Equiv.swap 0 1) i)) = _
    have hv : (fun i : Fin 2 => (![a, b] : Fin 2 → TangentSpace I x) ((Equiv.swap 0 1) i)) =
        ![b, a] := by
      funext i
      fin_cases i <;> rfl
    rw [hv]
    rfl
  rw [hL, ← covStep_one_antisymm g gRef (metricFlatTensor g W) x a b]
  ring

/-! ### Rescaling of the metric -/

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [IsManifold I 2 N] in
/-- The Levi-Civita connection does not change under a constant rescaling of the metric. -/
theorem covStep_scale (g : SmoothRiemannianMetric I N) (c : ℝ) (hc : 0 < c) (r : ℕ)
    (A : Tensor0SField (I := I) (M := N) (n := ∞) r) :
    covStep (I := I) (scaleMetric c hc g) r A = covStep (I := I) g r A :=
  iterCov_scaleMetric g c hc r A 1

omit [CompleteSpace E] [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [T2Space N]
  [IsManifold I 2 N] in
/-- The dual one-form of a vector field in a rescaled metric. -/
theorem metricFlatTensor_scale (c : ℝ) (hc : 0 < c) (g : SmoothRiemannianMetric I N)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : N → Type _)⟯) :
    metricFlatTensor (scaleMetric c hc g) W = c • metricFlatTensor g W := by
  refine DFunLike.ext _ _ (fun x => ?_)
  refine tensor0SSpace_ext (I := I) 1 x (fun v => ?_)
  rw [metricFlatTensor_apply]
  change _ = c * metricFlatTensor g W x v
  rw [metricFlatTensor_apply, scaleMetric_inner]

omit [CompleteSpace E] [NeZero (Module.finrank ℝ E)] [IsManifold I 2 N] in
/-- The Lie derivative tensor of a rescaled metric. -/
theorem metricLieTensor_scale (c : ℝ) (hc : 0 < c) (g : SmoothRiemannianMetric I N)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : N → Type _)⟯) :
    metricLieTensor (scaleMetric c hc g) W = c • metricLieTensor g W := by
  refine DFunLike.ext _ _ (fun x => ?_)
  refine tensor0SSpace_ext (I := I) 2 x (fun v => ?_)
  have hv : v = vec2 (v 0) (v 1) := by
    funext i
    fin_cases i <;> rfl
  rw [hv, metricLieTensor_apply]
  change _ = c * metricLieTensor g W x (vec2 (v 0) (v 1))
  rw [metricLieTensor_apply, lieDerivMetric_scale]

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [IsManifold I 2 N] in
/-- **The covariant derivative of the dual one-form under a rescaling**: a bound in the norms of
`λ G` is the same bound in the norms of `G`. -/
theorem flat_bound_of_scale (G : SmoothRiemannianMetric I N) {lam : ℝ} (hlam : 0 < lam)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : N → Type _)⟯) (y : N) {C : ℝ}
    (h : ∀ a b : TangentSpace I y,
      |covStep (I := I) (scaleMetric lam hlam G) 1
          (metricFlatTensor (scaleMetric lam hlam G) W) y ![a, b]| ≤
        C * (Real.sqrt ((scaleMetric lam hlam G).inner y a a) *
          Real.sqrt ((scaleMetric lam hlam G).inner y b b)))
    (a b : TangentSpace I y) :
    |covStep (I := I) G 1 (metricFlatTensor G W) y ![a, b]| ≤
      C * (Real.sqrt (G.inner y a a) * Real.sqrt (G.inner y b b)) := by
  have h1 := h a b
  rw [covStep_scale, metricFlatTensor_scale, covStep_smul, scaleMetric_inner,
    scaleMetric_inner] at h1
  change |lam * covStep (I := I) G 1 (metricFlatTensor G W) y ![a, b]| ≤ _ at h1
  rw [abs_mul, abs_of_pos hlam, Real.sqrt_mul hlam.le, Real.sqrt_mul hlam.le] at h1
  have hl : Real.sqrt lam * Real.sqrt lam = lam := Real.mul_self_sqrt hlam.le
  have h2 : lam * |covStep (I := I) G 1 (metricFlatTensor G W) y ![a, b]| ≤
      lam * (C * (Real.sqrt (G.inner y a a) * Real.sqrt (G.inner y b b))) := by
    refine h1.trans_eq ?_
    rw [show C * (Real.sqrt lam * Real.sqrt (G.inner y a a) *
        (Real.sqrt lam * Real.sqrt (G.inner y b b))) =
      Real.sqrt lam * Real.sqrt lam *
        (C * (Real.sqrt (G.inner y a a) * Real.sqrt (G.inner y b b))) by ring, hl]
  exact le_of_mul_le_mul_left h2 hlam

omit [NeZero (Module.finrank ℝ E)] [IsManifold I 2 N] in
/-- **The covariant derivative of the Lie derivative under a rescaling**: the norm `T` in the
metric `λ G` gives the bound `T √λ` in the norms of `G`. -/
theorem lie_nabla_bound_of_scale (G : SmoothRiemannianMetric I N) {lam : ℝ} (hlam : 0 < lam)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : N → Type _)⟯) (y : N) {T : ℝ}
    (h : tensor02CovDerivNormWith (I := I) 1 (metricLieTensor (scaleMetric lam hlam G) W)
      (scaleMetric lam hlam G) (scaleMetric lam hlam G) y ≤ T)
    (a b e : TangentSpace I y) :
    |covStep (I := I) G 2 (metricLieTensor G W) y ![a, b, e]| ≤
      T * Real.sqrt lam *
        (Real.sqrt (G.inner y a a) * Real.sqrt (G.inner y b b) * Real.sqrt (G.inner y e e)) := by
  have h0 := abs_covStep_le_pnorm (scaleMetric lam hlam G)
    (metricLieTensor (scaleMetric lam hlam G) W) y ![a, b, e]
  rw [← tensor02CovDerivNormWith_eq_pnorm, Fin.prod_univ_three] at h0
  have h0' := h0.trans (mul_le_mul_of_nonneg_right h (by positivity))
  rw [covStep_scale, metricLieTensor_scale, covStep_smul] at h0'
  change |lam * covStep (I := I) G 2 (metricLieTensor G W) y ![a, b, e]| ≤
    T * (Real.sqrt ((scaleMetric lam hlam G).inner y a a) *
      Real.sqrt ((scaleMetric lam hlam G).inner y b b) *
      Real.sqrt ((scaleMetric lam hlam G).inner y e e)) at h0'
  rw [abs_mul, abs_of_pos hlam, scaleMetric_inner, scaleMetric_inner, scaleMetric_inner,
    Real.sqrt_mul hlam.le, Real.sqrt_mul hlam.le, Real.sqrt_mul hlam.le] at h0'
  have hl : Real.sqrt lam * Real.sqrt lam = lam := Real.mul_self_sqrt hlam.le
  have h2 : lam * |covStep (I := I) G 2 (metricLieTensor G W) y ![a, b, e]| ≤
      lam * (T * Real.sqrt lam * (Real.sqrt (G.inner y a a) * Real.sqrt (G.inner y b b) *
        Real.sqrt (G.inner y e e))) := by
    refine h0'.trans_eq ?_
    rw [show T * (Real.sqrt lam * Real.sqrt (G.inner y a a) *
        (Real.sqrt lam * Real.sqrt (G.inner y b b)) *
        (Real.sqrt lam * Real.sqrt (G.inner y e e))) =
      Real.sqrt lam * Real.sqrt lam * (T * Real.sqrt lam *
        (Real.sqrt (G.inner y a a) * Real.sqrt (G.inner y b b) *
          Real.sqrt (G.inner y e e))) by ring, hl]
  exact le_of_mul_le_mul_left h2 hlam

/-! ### Real inequalities for the rates -/

/-- Beyond `(2A + 1)^(1/ε)` the rate `A s^(-ε)` is at most one half. -/
theorem rate_le_half {A ε s : ℝ} (hA : 0 ≤ A) (hε : 0 < ε)
    (hs : (2 * A + 1) ^ (1 / ε) ≤ s) : A * s ^ (-ε) ≤ 1 / 2 := by
  have hT0 : (0 : ℝ) < 2 * A + 1 := by linarith
  have hT : 0 < (2 * A + 1) ^ (1 / ε) := Real.rpow_pos_of_pos hT0 _
  have hs0 : 0 < s := lt_of_lt_of_le hT hs
  have h1 : (2 * A + 1) ≤ s ^ ε := by
    have h := Real.rpow_le_rpow hT.le hs hε.le
    rwa [← Real.rpow_mul hT0.le, one_div_mul_cancel hε.ne', Real.rpow_one] at h
  have h2 : 0 < s ^ ε := Real.rpow_pos_of_pos hs0 _
  rw [Real.rpow_neg hs0.le, ← div_eq_mul_inv, div_le_iff₀ h2]
  linarith

/-- For `s ≥ 1`: `s^(-ε) ≤ s^(-ε/2) ≤ 1`. -/
theorem rate_half_bounds {ε s : ℝ} (hε : 0 < ε) (hs : 1 ≤ s) :
    s ^ (-ε) ≤ s ^ (-(ε / 2)) ∧ s ^ (-(ε / 2)) ≤ 1 ∧ 0 < s ^ (-(ε / 2)) ∧
      s ^ (-ε) = s ^ (-(ε / 2)) * s ^ (-(ε / 2)) := by
  have hs0 : 0 < s := lt_of_lt_of_le one_pos hs
  refine ⟨Real.rpow_le_rpow_of_exponent_le hs (by linarith),
    Real.rpow_le_one_of_one_le_of_nonpos hs (by linarith), Real.rpow_pos_of_pos hs0 _, ?_⟩
  rw [← Real.rpow_add hs0]
  congr 1
  ring

/-! ### The estimates along the family -/

/-- **A Killing field of the limit along a converging family of metrics.** -/
theorem killing_family_bounds [CompactSpace N] (γbar : SmoothRiemannianMetric I N)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : N → Type _)⟯)
    (hkill : ∀ (y : N) (v w : TangentSpace I y), lieDerivMetric γbar W y v w = 0)
    (γ : ℝ → SmoothRiemannianMetric I N) {s₀ A ε : ℝ} (hε : 0 < ε)
    (hrate : ∀ a : ℕ, a ≤ 1 → ∀ s, s₀ ≤ s → ∀ y : N,
      metricDerivNorm a (γ s) γbar γbar y ≤ A * s ^ (-ε))
    (hbdd : ∀ q : ℕ, ∃ C : ℝ, ∀ s, s₀ ≤ s → ∀ y : N, metricCovDerivNorm q (γ s) γbar y ≤ C) :
    ∃ S C : ℝ, s₀ ≤ S ∧ 1 ≤ S ∧ 0 ≤ C ∧ ∀ s, S ≤ s → ∀ y : N,
      (∀ v : TangentSpace I y, (2 : ℝ)⁻¹ * γbar.inner y v v ≤ (γ s).inner y v v ∧
        (γ s).inner y v v ≤ 2 * γbar.inner y v v) ∧
      tensor02CovDerivNormWith (I := I) 1 (metricLieTensor (γ s) W) (γ s) (γ s) y ≤
        C * s ^ (-(ε / 2)) ∧
      (∀ a b : TangentSpace I y,
        |covStep (I := I) (γ s) 1 (metricFlatTensor (γ s) W) y ![a, b]| ≤
          C * (Real.sqrt ((γ s).inner y a a) * Real.sqrt ((γ s).inner y b b))) ∧
      (γ s).inner y (W y) (W y) ≤ C := by
  classical
  -- the constants
  choose Bq hBq using hbdd
  choose Kg hKg using fun j : ℕ => exists_pnorm_bound γbar (metricTensorField (I := I) γbar) j
  choose Kη hKη using fun c : ℕ => exists_pnorm_bound γbar (metricFlatTensor γbar W) c
  obtain ⟨K0, hK0, hlie0⟩ := pnorm_refLie_le γbar W 0
  obtain ⟨K1, hK1, hlie1⟩ := pnorm_refLie_le γbar W 1
  set B₁ : ℝ := |Bq 1| with hB₁
  obtain ⟨D₀, hD₀, hlib⟩ := exists_uniform_tensor02_covariant_norm_reference_bound
    (I := I) (M := N) 1 (C := 2) (B := Real.sqrt (2 ^ (2 + 1)) * B₁) one_le_two
    (mul_nonneg (Real.sqrt_nonneg _) (abs_nonneg _))
  set A' : ℝ := |A| with hA'
  have hA'0 : 0 ≤ A' := abs_nonneg A
  set B₃ : ℝ := |Bq 3| + |Kg 3| with hB₃
  have hB₃0 : 0 ≤ B₃ := add_nonneg (abs_nonneg _) (abs_nonneg _)
  set n4 : ℝ := Real.sqrt ((Module.finrank ℝ E : ℝ) ^ (1 + 1 + 2)) with hn4
  have hn40 : 0 ≤ n4 := Real.sqrt_nonneg _
  -- the second derivative of the difference
  set c₂ : ℝ := n4 * (3 * Real.sqrt (A' * B₃) + 3 * A') with hc₂
  have hc₂0 : 0 ≤ c₂ := mul_nonneg hn40 (by positivity)
  -- the first derivative of the Lie derivative in the norm of the limit
  set L1 : ℝ := K1 * (2 * A' + c₂) with hL1
  set L0 : ℝ := K0 * (2 * A') with hL0
  have hL10 : 0 ≤ L1 := mul_nonneg hK1 (by positivity)
  have hL00 : 0 ≤ L0 := mul_nonneg hK0 (by positivity)
  set C₁ : ℝ := D₀ * (L0 + L1) with hC₁
  have hC₁0 : 0 ≤ C₁ := mul_nonneg hD₀ (add_nonneg hL00 hL10)
  -- the one-form of the field in the reference connection
  set n3 : ℝ := Real.sqrt ((Module.finrank ℝ E : ℝ) ^ (1 + 1 + 2)) with hn3
  set Aη : ℝ := |Kη 0| + |Kη 1| with hAη
  set Bγ : ℝ := |Bq 0| + |Bq 1| with hBγ
  have hAη0 : 0 ≤ Aη := add_nonneg (abs_nonneg _) (abs_nonneg _)
  have hBγ0 : 0 ≤ Bγ := add_nonneg (abs_nonneg _) (abs_nonneg _)
  set Θ : ℝ := n3 * (2 ^ 1 * Aη * Bγ) with hΘ
  have hΘ0 : 0 ≤ Θ := mul_nonneg (Real.sqrt_nonneg _) (by positivity)
  set C₂ : ℝ := 1 / 2 * (C₁ + 4 * Θ) with hC₂
  have hC₂0 : 0 ≤ C₂ := by positivity
  set C₃ : ℝ := 2 * (Kη 0) ^ 2 with hC₃
  have hC₃0 : 0 ≤ C₃ := by positivity
  set S : ℝ := max (max s₀ 1) ((2 * A' + 1) ^ (1 / ε)) with hS
  refine ⟨S, C₁ + C₂ + C₃, (le_max_left _ _).trans (le_max_left _ _),
    (le_max_right _ _).trans (le_max_left _ _), by positivity, fun s hs y => ?_⟩
  have hs₀ : s₀ ≤ s := ((le_max_left _ _).trans (le_max_left _ _)).trans hs
  have hs1 : 1 ≤ s := ((le_max_right _ _).trans (le_max_left _ _)).trans hs
  have hsT : (2 * A' + 1) ^ (1 / ε) ≤ s := (le_max_right _ _).trans hs
  have hs0 : 0 < s := lt_of_lt_of_le one_pos hs1
  obtain ⟨hr1, hr2, hr3, hr4⟩ := rate_half_bounds hε hs1
  have hrate_pos : 0 < s ^ (-ε) := Real.rpow_pos_of_pos hs0 _
  have hhalf : A' * s ^ (-ε) ≤ 1 / 2 := rate_le_half hA'0 hε hsT
  set D : Tensor0SField (I := I) (M := N) (n := ∞) 2 :=
    metricTensorField (I := I) (γ s) - metricTensorField (I := I) γbar with hD
  -- the difference in the orders zero and one
  have hD01 : ∀ (j : ℕ), j ≤ 1 → ∀ z : N,
      tensor02CovDerivNormWith (I := I) j D γbar γbar z ≤ A' * s ^ (-ε) := by
    intro j hj z
    rw [← metricDerivNorm_eq_tensor02_sub]
    exact (hrate j hj s hs₀ z).trans
      (mul_le_mul_of_nonneg_right (le_abs_self A) hrate_pos.le)
  -- the covariant derivatives of the metric of the family in the reference
  have hγ : ∀ (j : ℕ) (z : N),
      pnorm γbar (metricTensorField (I := I) (γ s)) j z ≤ |Bq j| := by
    intro j z
    rw [← tensor02CovDerivNormWith_eq_pnorm, ← metricCovDerivNorm_eq_tensor02]
    exact (hBq j s hs₀ z).trans (le_abs_self _)
  -- the difference in the order three
  have hD3 : ∀ z : N, tensor02CovDerivNormWith (I := I) (1 + 2) D γbar γbar z ≤ B₃ := by
    intro z
    rw [tensor02CovDerivNormWith_eq_pnorm]
    refine (pnorm_sub_le γbar _ _ 3 z).trans (add_le_add (hγ 3 z) ?_)
    exact (hKg 3 z).trans (le_abs_self _)
  -- the difference in the order two: interpolation
  have hD2 : ∀ z : N, tensor02CovDerivNormWith (I := I) 2 D γbar γbar z ≤
      c₂ * s ^ (-(ε / 2)) := by
    intro z
    have h := tensor02CovDerivNorm_interpolation γbar D 1
      (B₀ := A' * s ^ (-ε)) (B₂ := B₃) (mul_nonneg hA'0 hrate_pos.le) hB₃0
      (fun w => hD01 1 le_rfl w) hD3 z
    refine h.trans ?_
    have hsq : Real.sqrt (A' * s ^ (-ε) * B₃) = Real.sqrt (A' * B₃) * s ^ (-(ε / 2)) := by
      rw [hr4, show A' * (s ^ (-(ε / 2)) * s ^ (-(ε / 2))) * B₃ =
        A' * B₃ * (s ^ (-(ε / 2)) * s ^ (-(ε / 2))) by ring,
        Real.sqrt_mul (mul_nonneg hA'0 hB₃0), Real.sqrt_mul_self hr3.le]
    rw [hsq, hc₂, mul_assoc]
    refine mul_le_mul_of_nonneg_left ?_ hn40
    have h3 : A' * s ^ (-ε) ≤ A' * s ^ (-(ε / 2)) := mul_le_mul_of_nonneg_left hr1 hA'0
    nlinarith [Real.sqrt_nonneg (A' * B₃)]
  -- the Lie derivative is the linear operator of the difference
  have hzero : metricLieTensor γbar W = 0 := by
    refine DFunLike.ext _ _ (fun x => ?_)
    refine tensor0SSpace_ext (I := I) 2 x (fun v => ?_)
    have hv : v = vec2 (v 0) (v 1) := by
      funext i
      fin_cases i <;> rfl
    rw [hv, metricLieTensor_apply, hkill]
    rfl
  have hop : metricLieTensor (γ s) W = refLie γbar W D := by
    rw [hD, refLie_sub, refLie_metricTensorField, refLie_metricTensorField, hzero, sub_zero]
  -- the Lie derivative in the norms of the limit
  have hp : ∀ (j : ℕ) (z : N), pnorm γbar D j z = tensor02CovDerivNormWith (I := I) j D γbar γbar z :=
    fun j z => (tensor02CovDerivNormWith_eq_pnorm γbar D j z).symm
  have hLie0 : ∀ z : N, pnorm γbar (metricLieTensor (γ s) W) 0 z ≤ L0 * s ^ (-(ε / 2)) := by
    intro z
    rw [hop]
    refine (hlie0 D z).trans ?_
    rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_zero, zero_add, hp, hp,
      hL0, mul_assoc]
    refine mul_le_mul_of_nonneg_left ?_ hK0
    have h0 := hD01 0 (Nat.zero_le _) z
    have h1 := hD01 1 le_rfl z
    have h3 : A' * s ^ (-ε) ≤ A' * s ^ (-(ε / 2)) := mul_le_mul_of_nonneg_left hr1 hA'0
    linarith
  have hLie1 : ∀ z : N, pnorm γbar (metricLieTensor (γ s) W) 1 z ≤ L1 * s ^ (-(ε / 2)) := by
    intro z
    rw [hop]
    refine (hlie1 D z).trans ?_
    rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_succ,
      Finset.sum_range_zero, zero_add, hp, hp, hp, hL1, mul_assoc]
    refine mul_le_mul_of_nonneg_left ?_ hK1
    have h0 := hD01 0 (Nat.zero_le _) z
    have h1 := hD01 1 le_rfl z
    have h2 := hD2 z
    have h3 : A' * s ^ (-ε) ≤ A' * s ^ (-(ε / 2)) := mul_le_mul_of_nonneg_left hr1 hA'0
    linarith
  -- the uniform equivalence
  have heq : ∀ (z : N) (v : TangentSpace I z),
      (2 : ℝ)⁻¹ * γbar.inner z v v ≤ (γ s).inner z v v ∧
        (γ s).inner z v v ≤ 2 * γbar.inner z v v :=
    fun z v => metric_equiv_of_diff_norm (γ s) γbar z (hD01 0 (Nat.zero_le _) z) hhalf v
  -- the change of the reference
  have hb : ∀ z ∈ (univ : Set N), ∀ i : ℕ, 1 ≤ i → i ≤ 1 →
      Real.sqrt (normSq0S (γ s) z (2 + i)
        (iterCov γbar 2 (metricTensorField (I := I) (γ s)) i z)) ≤
        Real.sqrt (2 ^ (2 + 1)) * B₁ := by
    intro z _ i hi1 hi2
    obtain rfl : i = 1 := le_antisymm hi2 hi1
    have hc := sqrt_normSq0S_le_of_metric_equiv γbar (γ s) z (2 + 1) one_le_two (heq z)
      (iterCov γbar 2 (metricTensorField (I := I) (γ s)) 1 z)
    refine hc.trans (mul_le_mul_of_nonneg_left ?_ (Real.sqrt_nonneg _))
    exact hγ 1 z
  have hchange : ∀ (r : ℕ), r ≤ 1 → ∀ z : N,
      tensor02CovDerivNormWith (I := I) r (metricLieTensor (γ s) W) (γ s) (γ s) z ≤
        C₁ * s ^ (-(ε / 2)) := by
    intro r hr z
    have h := hlib univ isOpen_univ γbar (γ s) (fun w _ v => heq w v) hb
      (metricLieTensor (γ s) W) r hr z (mem_univ z)
    refine h.trans ?_
    rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_zero, zero_add,
      tensor02CovDerivNormWith_eq_pnorm, tensor02CovDerivNormWith_eq_pnorm, hC₁, mul_assoc]
    refine mul_le_mul_of_nonneg_left ?_ hD₀
    have h0 := hLie0 z
    have h1 := hLie1 z
    linarith
  refine ⟨heq y, ?_, ?_, ?_⟩
  · refine (hchange 1 le_rfl y).trans ?_
    refine mul_le_mul_of_nonneg_right ?_ hr3.le
    linarith
  · intro a b
    -- the Koszul formula with the reference connection of the limit
    rw [covStep_flat_eq_half (γ s) γbar W y a b]
    have hLab : |metricLieTensor (γ s) W y ![a, b]| ≤
        C₁ * (Real.sqrt ((γ s).inner y a a) * Real.sqrt ((γ s).inner y b b)) := by
      have h := abs_apply_le_pnorm (γ s) (metricLieTensor (γ s) W) y ![a, b]
      rw [prod_sqrt_pair, ← tensor02CovDerivNormWith_eq_pnorm] at h
      refine h.trans (mul_le_mul_of_nonneg_right ?_
        (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)))
      refine (hchange 0 (Nat.zero_le _) y).trans ?_
      have : C₁ * s ^ (-(ε / 2)) ≤ C₁ * 1 := mul_le_mul_of_nonneg_left hr2 hC₁0
      linarith
    -- the reference covariant derivative of the one-form
    have hθ : pnorm γbar (metricFlatTensor (γ s) W) 1 y ≤ Θ := by
      have h := pnorm_tensorInsertField_le γbar (metricTensorField (I := I) (γ s)) W 1 y
      refine h.trans (mul_le_mul_of_nonneg_left ?_ (Real.sqrt_nonneg _))
      refine choose_sum_le (fun c => pnorm_nonneg γbar _ c y) (fun c => pnorm_nonneg γbar _ c y)
        (fun c hc => ?_) (fun c hc => ?_)
      · refine ((hKη c y).trans (le_abs_self _)).trans ?_
        rcases Nat.le_one_iff_eq_zero_or_eq_one.mp hc with rfl | rfl
        · linarith [abs_nonneg (Kη 1)]
        · linarith [abs_nonneg (Kη 0)]
      · refine (hγ c y).trans ?_
        rcases Nat.le_one_iff_eq_zero_or_eq_one.mp hc with rfl | rfl
        · linarith [abs_nonneg (Bq 1)]
        · linarith [abs_nonneg (Bq 0)]
    have hbar : ∀ v : TangentSpace I y,
        Real.sqrt (γbar.inner y v v) ≤ Real.sqrt 2 * Real.sqrt ((γ s).inner y v v) := by
      intro v
      rw [← Real.sqrt_mul (by norm_num)]
      refine Real.sqrt_le_sqrt ?_
      have := (heq y v).1
      linarith
    have href : ∀ u w : TangentSpace I y,
        |covStep (I := I) γbar 1 (metricFlatTensor (γ s) W) y ![u, w]| ≤
          2 * Θ * (Real.sqrt ((γ s).inner y u u) * Real.sqrt ((γ s).inner y w w)) := by
      intro u w
      have h := abs_covStep_le_pnorm γbar (metricFlatTensor (γ s) W) y ![u, w]
      rw [prod_sqrt_pair] at h
      have h2 : Real.sqrt (γbar.inner y u u) * Real.sqrt (γbar.inner y w w) ≤
          2 * (Real.sqrt ((γ s).inner y u u) * Real.sqrt ((γ s).inner y w w)) := by
        have hm := mul_le_mul (hbar u) (hbar w) (Real.sqrt_nonneg _)
          (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
        have h22 : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num)
        refine hm.trans_eq ?_
        rw [show Real.sqrt 2 * Real.sqrt ((γ s).inner y u u) *
            (Real.sqrt 2 * Real.sqrt ((γ s).inner y w w)) =
          Real.sqrt 2 * Real.sqrt 2 *
            (Real.sqrt ((γ s).inner y u u) * Real.sqrt ((γ s).inner y w w)) by ring, h22]
      calc |covStep (I := I) γbar 1 (metricFlatTensor (γ s) W) y ![u, w]|
          ≤ pnorm γbar (metricFlatTensor (γ s) W) 1 y *
            (Real.sqrt (γbar.inner y u u) * Real.sqrt (γbar.inner y w w)) := h
        _ ≤ Θ * (2 * (Real.sqrt ((γ s).inner y u u) * Real.sqrt ((γ s).inner y w w))) :=
            mul_le_mul hθ h2 (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)) hΘ0
        _ = _ := by ring
    have h1 := href a b
    have h2 := href b a
    have hP : 0 ≤ Real.sqrt ((γ s).inner y a a) * Real.sqrt ((γ s).inner y b b) :=
      mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
    rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
    have htri : |metricLieTensor (γ s) W y ![a, b] +
        (covStep (I := I) γbar 1 (metricFlatTensor (γ s) W) y ![a, b] -
          covStep (I := I) γbar 1 (metricFlatTensor (γ s) W) y ![b, a])| ≤
        (C₁ + 4 * Θ) * (Real.sqrt ((γ s).inner y a a) * Real.sqrt ((γ s).inner y b b)) := by
      refine (abs_add_le _ _).trans ?_
      refine (add_le_add hLab (abs_sub _ _)).trans ?_
      rw [mul_comm (Real.sqrt ((γ s).inner y b b))] at h2
      linarith
    have hC₂le : C₂ ≤ C₁ + C₂ + C₃ := by linarith
    calc 1 / 2 * |metricLieTensor (γ s) W y ![a, b] +
          (covStep (I := I) γbar 1 (metricFlatTensor (γ s) W) y ![a, b] -
            covStep (I := I) γbar 1 (metricFlatTensor (γ s) W) y ![b, a])|
        ≤ 1 / 2 * ((C₁ + 4 * Θ) *
            (Real.sqrt ((γ s).inner y a a) * Real.sqrt ((γ s).inner y b b))) :=
          mul_le_mul_of_nonneg_left htri (by norm_num)
      _ = C₂ * (Real.sqrt ((γ s).inner y a a) * Real.sqrt ((γ s).inner y b b)) := by
          rw [hC₂]
          ring
      _ ≤ _ := mul_le_mul_of_nonneg_right hC₂le hP
  · -- the length of the field
    have h := abs_apply_le_pnorm γbar (metricFlatTensor γbar W) y ![W y]
    rw [Fin.prod_univ_one, metricFlatTensor_apply] at h
    have ht : 0 ≤ γbar.inner y (W y) (W y) := metric_diag_nonneg γbar y (W y)
    have hval : |γbar.inner y (W y) ((![W y] : Fin 1 → TangentSpace I y) 0)| =
        γbar.inner y (W y) (W y) := abs_of_nonneg ht
    rw [hval] at h
    have hP := (hKη 0 y)
    have hP0 := pnorm_nonneg γbar (metricFlatTensor γbar W) 0 y
    have hr := Real.sqrt_nonneg (γbar.inner y (W y) (W y))
    have hsq := Real.mul_self_sqrt ht
    have hbarW : γbar.inner y (W y) (W y) ≤ (Kη 0) ^ 2 := by
      have h' : γbar.inner y (W y) (W y) ≤ Kη 0 * Real.sqrt (γbar.inner y (W y) (W y)) :=
        h.trans (mul_le_mul_of_nonneg_right hP hr)
      nlinarith [sq_nonneg (Kη 0 - Real.sqrt (γbar.inner y (W y) (W y)))]
    have h2 := (heq y (W y)).2
    linarith

end BryantVerification.TensorPullback
