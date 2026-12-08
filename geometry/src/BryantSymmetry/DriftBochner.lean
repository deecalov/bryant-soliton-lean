import BryantSymmetry.KillingBochner
import BryantSymmetry.RicciRoundnessEstimate

/-!
# The Bochner identity for the drift operator

For any smooth vector field `W` on the steady soliton, with `h = L_W g` (`metricLieTensor`),
`P W = ΔW + D_{∇F} W` (`vectorDrift`) and an orthonormal basis `e_i` of `T_xM`,

  `g(P W, Y) = Σ_i (∇h)(e_i, e_i, Y) - ½ Σ_i (∇h)(Y, e_i, e_i) - g([W, ∇F], Y)`.

Indeed `∇h(a, b, c) = ∇∇W♭(a, b, c) + ∇∇W♭(a, c, b)`; the first trace is the rough Laplacian,
the Ricci identity turns `Σ_i ∇∇W♭(e_i, Y, e_i)` into `Σ_i ∇∇W♭(Y, e_i, e_i) + Ric(Y, W)`, and
`D_{∇F} W = D_W ∇F - [W, ∇F]` with `D²F = Ric` (the steady soliton).  This is the identity
`ΔW + Ric(W) = div h - ½ ∇ tr h` of the proof of Proposition 3.2 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264), together with
`Ric(W) - D_{∇F} W = [W, ∇F]`.  Consequently a trilinear bound `|∇h| ≤ K` gives
`|P W| ≤ 9/2 K + |[W, ∇F]|`.
-/

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

/-- The covariant derivative of the Lie tensor through the second covariant derivative of the
dual form. -/
theorem nabla_lieTensor_apply (g : SmoothRiemannianMetric (model 3) M) (W : SmoothVectorField M)
    (x : M) (a b c : TangentSpace (model 3) x) :
    metricNabla0S g (metricLieTensor g W) x (vec3 a b c) =
      metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x (vec3 a b c) +
        metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x (vec3 a c b) := by
  let A := metricNabla0S g (metricFlatTensor g W)
  let e := Equiv.swap (0 : Fin 2) 1
  have hn := totalNabla0SFun_domDomCongr (metricCov g) e A x
  have hn' : metricNabla0S g (Tensor0SField.domDomCongr ∞ e A) x =
      (metricNabla0S g A x).domDomCongr (frontExtendEquiv e) := hn
  have hsum : metricNabla0S g (metricLieTensor g W) =
      metricNabla0S g A + metricNabla0S g (Tensor0SField.domDomCongr ∞ e A) :=
    metricNabla0S_add g A (Tensor0SField.domDomCongr ∞ e A)
  rw [hsum]
  change metricNabla0S g A x (vec3 a b c) +
    metricNabla0S g (Tensor0SField.domDomCongr ∞ e A) x (vec3 a b c) = _
  rw [hn', Tensor0SSpace.domDomCongr_apply]
  have he : (fun i => vec3 a b c (frontExtendEquiv e i)) = vec3 a c b := by
    funext i
    fin_cases i <;> rfl
  rw [he]

/-- **The Bochner identity for the drift operator.** -/
theorem drift_bochner (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (hs : gradientRicciSoliton g f 0) (W : SmoothVectorField M) (x : M)
    (Y : TangentSpace (model 3) x) :
    g.inner x (vectorDrift g f W x) Y =
      ∑ i, metricNabla0S g (metricLieTensor g W) x
          (vec3 (smoothOrthoFrameBasis g x i) (smoothOrthoFrameBasis g x i) Y) -
        (1 / 2) * ∑ i, metricNabla0S g (metricLieTensor g W) x
          (vec3 Y (smoothOrthoFrameBasis g x i) (smoothOrthoFrameBasis g x i)) -
        g.inner x (VectorField.mlieBracket (model 3) W (potentialGradientSection g f) x) Y := by
  let A := metricFlatTensor g W
  let nA := metricNabla0S g A
  let nnA := metricNabla0S g nA
  let B := smoothOrthoFrameBasis g x
  let X := potentialGradientSection g f
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 := by
    intro i j
    simp only [B, smoothOrthoFrameBasis_apply]
    exact smoothOrthoFrame_orthonormal_at_center g x i j
  -- the rough Laplacian as a trace
  have hlap : g.inner x (rawBundleConnLap g (LeviCivita g) W x) Y =
      ∑ i, nnA x (vec3 (B i) (B i) Y) := by
    rw [← roughLap_flat_apply g W x Y]
    change metricTraceFirstTwo0STensor g (nnA x) (fun _ : Fin 1 => Y) = _
    rw [metricTrace_orthonormal g x B hB]
    have hcons (U V Z : TangentSpace (model 3) x) :
        Fin.cons U (Fin.cons V (fun _ : Fin 1 => Z)) = vec3 U V Z := by
      funext i
      fin_cases i <;> rfl
    simp_rw [hcons]
  -- the Ricci identity
  have h1 : TotalNabla0SRealizes 1 (metricCov g) A nA := totalNabla0S_realizes _ _ _ _
  have h2 : TotalNabla0SRealizes 2 (metricCov g) nA nnA := totalNabla0S_realizes _ _ _ _
  have hr : Nabla20SRealizesAt 1 (metricCov g) A nA x (nnA x) :=
    ⟨fun y X slots => h1 X y slots, fun X slots => h2 X x slots⟩
  have hc := tensor0S_ricciIdentity_of_leviCivita g (metricRm13 g)
    A nA (A x) (nA x) (nnA x) (metricCurvatureSections g).rm13Realizes rfl rfl hr
  have hslot (Z : TangentSpace (model 3) x) :
      oneFormAtSlot0S (A x) (fun _ : Fin 1 => Z) 0 = A x := by
    apply tensor0SSpace_ext 1
    intro slots
    have hv : slots = fun _ : Fin 1 => slots 0 := by funext i; fin_cases i; rfl
    rw [hv, oneFormAtSlot0S_apply]
    congr 1
    funext i
    fin_cases i
    rfl
  have hcurv (E : TangentSpace (model 3) x) :
      metricRm13 g x (A x) (vec3 E Y E) =
        -g.inner x (riemannOp (LeviCivita g) x E Y (W x)) E := by
    rw [metricRm13_apply, metricRm13At_eq_riemannCurvatureAt,
      DifferentialGeometry.Geometry.Curvature.CovariantDerivative.riemannCurvatureAt_apply_const,
      connectionRiemannCurvatureField_tangentConst_eq_riemannOp
        (hcov := leviCivita_contMDiffCovariantDerivativeLocally g)]
    change g.inner x (W x) (riemannOp (LeviCivita g) x E Y E) = _
    have hout := rm04OutputSkewAt_of_leviCivita_realizes g (metricRm04 g)
      (metricCurvatureSections g).rm04Realizes (x := x) E Y E (W x)
    change metricRm04StandardAt g x E Y E (W x) = -metricRm04StandardAt g x E Y (W x) E at hout
    rw [rm04_eq_inner_riem, rm04_eq_inner_riem, g.symm x E] at hout
    exact hout
  have hric (E : TangentSpace (model 3) x) :
      nnA x (vec3 E Y E) = nnA x (vec3 Y E E) - metricRm13 g x (A x) (vec3 E Y E) := by
    have hh := hc E Y (fun _ : Fin 1 => E)
    rw [metricTraceInput_one_eq_vec3, metricTraceInput_one_eq_vec3] at hh
    simp only [curvatureAction0SAt, Fin.sum_univ_one, hslot] at hh
    linarith
  have htrace : ∑ i, nnA x (vec3 (B i) Y (B i)) =
      ∑ i, nnA x (vec3 Y (B i) (B i)) + ricciTensor g x Y (W x) := by
    simp_rw [hric, hcurv, sub_neg_eq_add]
    rw [Finset.sum_add_distrib, ricciTensor_eq_orthonormal_trace g x Y (W x) B hB]
  -- the drift through the bracket
  have hdrift : g.inner x (vectorDrift g f W x) Y =
      g.inner x (rawBundleConnLap g (LeviCivita g) W x) Y + ricciTensor g x Y (W x) -
        g.inner x (VectorField.mlieBracket (model 3) W X x) Y := by
    have ht := (CovariantDerivative.torsion_eq_zero_iff (LeviCivita g)).mp
      (LeviCivita_torsion_eq_zero g) (x := x) W.mdifferentiableAt X.mdifferentiableAt
    have hh := paperPotential_hessian g f hs x (W x) Y
    rw [hessFun_eq_cov_grad g (paperPotential f).contMDiff] at hh
    change g.inner x (LeviCivita g X x (W x)) Y = ricciTensor g x (W x) Y at hh
    have hsym : ricciTensor g x (W x) Y = ricciTensor g x Y (W x) := by
      rw [← metricRicciAt_apply_eq_ricciTensor, ← metricRicciAt_apply_eq_ricciTensor]
      exact metricRicciAt_symm g x (W x) Y
    change g.inner x (rawBundleConnLap g (LeviCivita g) W x + LeviCivita g W x (X x)) Y = _
    rw [← ht]
    simp only [map_add, map_sub, add_apply, sub_apply]
    linarith
  rw [hdrift, hlap]
  simp only [nabla_lieTensor_apply, Finset.sum_add_distrib]
  change ∑ i, nnA x (vec3 (B i) (B i) Y) + ricciTensor g x Y (W x) -
      g.inner x (VectorField.mlieBracket (model 3) W X x) Y =
    ∑ i, nnA x (vec3 (B i) (B i) Y) + ∑ i, nnA x (vec3 (B i) Y (B i)) -
      (1 / 2) * (∑ i, nnA x (vec3 Y (B i) (B i)) + ∑ i, nnA x (vec3 Y (B i) (B i))) -
      g.inner x (VectorField.mlieBracket (model 3) W X x) Y
  rw [htrace]
  ring

/-- **The drift is controlled by the derivative of the Lie tensor and the bracket with the
gradient.** -/
theorem drift_norm_le (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (hs : gradientRicciSoliton g f 0) (W : SmoothVectorField M) (x : M) {K : ℝ}
    (hK : ∀ a b c : TangentSpace (model 3) x,
      |metricNabla0S g (metricLieTensor g W) x (vec3 a b c)| ≤
        K * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) * Real.sqrt (g.inner x c c))) :
    Real.sqrt (g.inner x (vectorDrift g f W x) (vectorDrift g f W x)) ≤
      9 / 2 * K + Real.sqrt (g.inner x
        (VectorField.mlieBracket (model 3) W (potentialGradientSection g f) x)
        (VectorField.mlieBracket (model 3) W (potentialGradientSection g f) x)) := by
  set P := vectorDrift g f W x with hP
  set b := VectorField.mlieBracket (model 3) W (potentialGradientSection g f) x with hb
  set B := smoothOrthoFrameBasis g x
  have hB : ∀ i, g.inner x (B i) (B i) = 1 := by
    intro i
    have h := smoothOrthoFrame_orthonormal_at_center g x i i
    simp only [B, smoothOrthoFrameBasis_apply]
    simpa using h
  have hP0 : 0 ≤ g.inner x P P := Roundness.metric_self_nonneg g x P
  have hb0 : 0 ≤ g.inner x b b := Roundness.metric_self_nonneg g x b
  have hK0 : 0 ≤ K := by
    have h := hK 0 0 0
    simp only [map_zero, Real.sqrt_zero, mul_zero, abs_nonpos_iff] at h
    by_contra hneg
    push Not at hneg
    have h1 := hK (B 0) (B 0) (B 0)
    rw [hB, Real.sqrt_one] at h1
    have h2 := abs_nonneg (metricNabla0S g (metricLieTensor g W) x (vec3 (B 0) (B 0) (B 0)))
    linarith
  set s := Real.sqrt (g.inner x P P) with hs'
  have hss : s * s = g.inner x P P := Real.mul_self_sqrt hP0
  have hs0 : 0 ≤ s := Real.sqrt_nonneg _
  -- Cauchy-Schwarz for the bracket term
  have hcs : |g.inner x b P| ≤ Real.sqrt (g.inner x b b) * s := by
    have h := Roundness.abs_metric_inner_le g x b P
    simpa [hs'] using h
  have hbound := drift_bochner g f hs W x P
  rw [← hP] at hbound
  have hsum1 : |∑ i, metricNabla0S g (metricLieTensor g W) x (vec3 (B i) (B i) P)| ≤ 3 * (K * s) := by
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    have hterm : ∀ i ∈ Finset.univ, |metricNabla0S g (metricLieTensor g W) x (vec3 (B i) (B i) P)| ≤
        K * s := by
      intro i _
      have h := hK (B i) (B i) P
      rw [hB, Real.sqrt_one, one_mul, one_mul] at h
      exact h
    refine (Finset.sum_le_sum hterm).trans ?_
    simp
  have hsum2 : |∑ i, metricNabla0S g (metricLieTensor g W) x (vec3 P (B i) (B i))| ≤ 3 * (K * s) := by
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    have hterm : ∀ i ∈ Finset.univ, |metricNabla0S g (metricLieTensor g W) x (vec3 P (B i) (B i))| ≤
        K * s := by
      intro i _
      have h := hK P (B i) (B i)
      rw [hB, Real.sqrt_one, mul_one, mul_one] at h
      exact h
    refine (Finset.sum_le_sum hterm).trans ?_
    simp
  have hbP : g.inner x b P = g.inner x P b := g.symm x b P
  have hmain : s * s ≤ (9 / 2 * K + Real.sqrt (g.inner x b b)) * s := by
    rw [hss, hbound]
    have e1 := (abs_le.mp hsum1).2
    have e2 := (abs_le.mp hsum2).1
    have e3 := (abs_le.mp hcs).1
    nlinarith
  rcases hs0.lt_or_eq with hpos | hzero
  · exact le_of_mul_le_mul_right hmain hpos
  · rw [← hzero]
    positivity

end BryantVerification.Killing
