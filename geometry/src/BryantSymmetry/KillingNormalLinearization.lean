import BryantSymmetry.KillingFlowIsometry
import BryantSymmetry.RotationInvariance
import BryantVerification.RadialFramedIsometry
import BryantVerification.RadialNormalMetricRepresentation
import BryantUpstreamAdapter.Metric

/-!
# Killing fields in the normal coordinates at the critical point

On the steady soliton (in the setting of the goal: the metric `smoothMetric` of the Riemannian
bundle), let `W` be a Killing field with `dF(W) = 0` and `p` the critical point.  The flow
`Φ_t` of `W` (Part 57) consists of isometries fixing `p`.  Write `L(t)` for the matrix of
`dΦ_t(p)` in the orthonormal frame of the normal map `framedNormalMap p` (the exponential map
of the accepted tree) and `B = L'(0)` (`normalGenerator`).

* `Φ_t ∘ exp_p = exp_p ∘ L(t)` (accepted `framedNormalMap_equivariant`), so the metric in normal
  coordinates (`normalPullbackMetric`) and the potential in normal coordinates are invariant
  under `L(t)` (accepted `framedNormalMap_metric_invariant`).
* `B` is skew, so `B u = vee B × u` (Part 58), and differentiating the invariance at `t = 0`
  shows that `vee B` is an infinitesimal symmetry of the metric and the potential in normal
  coordinates (`IsInfinitesimalSymmetry`).
* Differentiating `Φ_t(exp_p x) = exp_p(L(t) x)` gives `W(exp_p x) = d(exp_p)_x (B x)`.
* `d(exp_p)_x` is injective near `0` (the determinant of the metric in normal coordinates is
  `1` at the origin), hence `W ↦ B` is linear: a linear relation between Killing fields gives
  the same relation between their generators.
-/

noncomputable section
open Bundle Manifold Set Filter Matrix
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Analysis.ODE
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.GlobalRadialChart BryantVerification.Rotations
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [SigmaCompactSpace M]
  {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

omit [CompleteSpace M] [IsRiemannianManifold (model 3) M] in
/-- The flow of a Killing field consists of isometries in the sense of the accepted tree. -/
theorem killingFlow_metricIsometry
    (h : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f kappa)
    {W : SmoothVectorField M} (hF : potentialAction f W = 0)
    (hW : W ∈ killingFields (smoothMetric (N := 3) (M := M))) (t : ℝ) :
    IsRiemannianMetricIsometry (N := 3) (killingFlow h W hF t) :=
  fun q v w => killingFlow_isometry h W hF hW t q v w

/-- The differential of the flow at a point in the frame of the normal map. -/
def normalFlowMap (h : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f kappa)
    (W : SmoothVectorField M) (hF : potentialAction f W = 0) (p : M) (t : ℝ) :
    (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ) :=
  ((normalFrameEquiv (N := 3) p).symm : TangentSpace (model 3) p →L[ℝ] (Fin 3 → ℝ)).comp
    ((killingFlowDiff h W hF p t : TangentSpace (model 3) p →L[ℝ] TangentSpace (model 3) p).comp
      (normalFrameEquiv (N := 3) p : (Fin 3 → ℝ) →L[ℝ] TangentSpace (model 3) p))

/-- The generator of the flow at a point in the frame of the normal map. -/
def normalGenerator (h : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f kappa)
    (W : SmoothVectorField M) (hF : potentialAction f W = 0) (p : M) :
    (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ) :=
  ((normalFrameEquiv (N := 3) p).symm : TangentSpace (model 3) p →L[ℝ] (Fin 3 → ℝ)).comp
    ((killingGenerator h W hF p : TangentSpace (model 3) p →L[ℝ] TangentSpace (model 3) p).comp
      (normalFrameEquiv (N := 3) p : (Fin 3 → ℝ) →L[ℝ] TangentSpace (model 3) p))

variable (h : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f kappa)
  {W : SmoothVectorField M} (hF : potentialAction f W = 0)

omit [CompleteSpace M] [IsRiemannianManifold (model 3) M] in
theorem normalFlowMap_action (p : M) (t : ℝ) (x : Fin 3 → ℝ) :
    mfderiv (model 3) (model 3) (killingFlow h W hF t : M → M) p (normalFrameEquiv (N := 3) p x) =
      normalFrameEquiv (N := 3) p (normalFlowMap h W hF p t x) := by
  simp only [normalFlowMap, ContinuousLinearMap.comp_apply, ContinuousLinearEquiv.coe_coe,
    ContinuousLinearEquiv.apply_symm_apply]
  rfl

omit [CompleteSpace M] [IsRiemannianManifold (model 3) M] in
theorem generator_action (p : M) (x : Fin 3 → ℝ) :
    killingGenerator h W hF p (normalFrameEquiv (N := 3) p x) =
      normalFrameEquiv (N := 3) p (normalGenerator h W hF p x) := by
  simp only [normalGenerator, ContinuousLinearMap.comp_apply, ContinuousLinearEquiv.coe_coe,
    ContinuousLinearEquiv.apply_symm_apply]
  rfl

omit [CompleteSpace M] [IsRiemannianManifold (model 3) M] in
theorem normalFlowMap_zero (p : M) (x : Fin 3 → ℝ) : normalFlowMap h W hF p 0 x = x := by
  simp only [normalFlowMap, ContinuousLinearMap.comp_apply, killingFlowDiff_zero,
    ContinuousLinearEquiv.coe_coe]
  exact (normalFrameEquiv (N := 3) p).symm_apply_apply x

variable {h hF}

omit [CompleteSpace M] [IsRiemannianManifold (model 3) M] in
theorem normalFlowMap_hasDerivAt {p : M} (hfix : ∀ t, killingFlow h W hF t p = p) :
    HasDerivAt (normalFlowMap h W hF p) (normalGenerator h W hF p) 0 := by
  have hD := killingFlowDiff_hasDerivAt_zero hfix
  have h1 := (hasDerivAt_const (0 : ℝ)
    ((normalFrameEquiv (N := 3) p).symm : TangentSpace (model 3) p →L[ℝ] (Fin 3 → ℝ))).clm_comp
      (hD.clm_comp (hasDerivAt_const (0 : ℝ)
        (normalFrameEquiv (N := 3) p : (Fin 3 → ℝ) →L[ℝ] TangentSpace (model 3) p)))
  simp only [ContinuousLinearMap.zero_comp, ContinuousLinearMap.comp_zero, add_zero,
    zero_add] at h1
  exact h1

omit [CompleteSpace M] [IsRiemannianManifold (model 3) M] in
theorem normalFlowMap_apply_hasDerivAt {p : M} (hfix : ∀ t, killingFlow h W hF t p = p)
    (x : Fin 3 → ℝ) :
    HasDerivAt (fun t => normalFlowMap h W hF p t x) (normalGenerator h W hF p x) 0 := by
  have h1 := (normalFlowMap_hasDerivAt hfix).clm_apply (hasDerivAt_const (0 : ℝ) x)
  simpa using h1

variable (hF) (hW : W ∈ killingFields (smoothMetric (N := 3) (M := M))) {p : M}
  (hp : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0)
include hW hp

/-- The flow commutes with the normal map. -/
theorem normalFlow_equivariant (t : ℝ) (x : Fin 3 → ℝ) :
    killingFlow h W hF t (framedNormalMap (N := 3) p x) =
      framedNormalMap (N := 3) p (normalFlowMap h W hF p t x) :=
  framedNormalMap_equivariant (killingFlow h W hF t).contMDiff
    (killingFlow_metricIsometry h hF hW t) p (killingFlow_fixes_critical h W hF hp t)
    (normalFlowMap h W hF p t) (normalFlowMap_action h hF p t) x

/-- The metric in normal coordinates is invariant under the flow. -/
theorem normalFlow_metric (t : ℝ) (x v w : Fin 3 → ℝ) :
    formField (normalPullbackMetric (framedNormalMap (N := 3) p))
        (normalFlowMap h W hF p t v) (normalFlowMap h W hF p t w) (normalFlowMap h W hF p t x) =
      formField (normalPullbackMetric (framedNormalMap (N := 3) p)) v w x := by
  simp only [formField, normalPullbackMetric_form]
  exact framedNormalMap_metric_invariant (killingFlow h W hF t).contMDiff
    (killingFlow_metricIsometry h hF hW t) p (killingFlow_fixes_critical h W hF hp t)
    (normalFlowMap h W hF p t) (normalFlowMap_action h hF p t) x v w

/-- The potential in normal coordinates is invariant under the flow. -/
theorem normalFlow_potential (t : ℝ) (x : Fin 3 → ℝ) :
    paperPotential f (framedNormalMap (N := 3) p (normalFlowMap h W hF p t x)) =
      paperPotential f (framedNormalMap (N := 3) p x) := by
  rw [← normalFlow_equivariant hF hW hp t x]
  exact killingFlow_preserves_potential h W hF t _

omit [CompleteSpace M] [IsRiemannianManifold (model 3) M] in
/-- The generator in the normal frame is skew. -/
theorem normalGenerator_skew (v w : Fin 3 → ℝ) :
    normalGenerator h W hF p v ⬝ᵥ w + v ⬝ᵥ normalGenerator h W hF p w = 0 := by
  have hfix := killingFlow_fixes_critical h W hF hp
  have hs := killingGenerator_skew hW hfix (normalFrameEquiv (N := 3) p v)
    (normalFrameEquiv (N := 3) p w)
  rw [generator_action, generator_action] at hs
  have e1 := normalFrameEquiv_inner (N := 3) p (normalGenerator h W hF p v) w
  have e2 := normalFrameEquiv_inner (N := 3) p v (normalGenerator h W hF p w)
  simp only [dotProduct]
  rw [← e1, ← e2]
  exact hs

/-- The axis of the generator is an infinitesimal symmetry of the metric and of the potential
in normal coordinates. -/
theorem normal_infinitesimal_symmetry :
    IsInfinitesimalSymmetry (normalPullbackMetric (framedNormalMap (N := 3) p))
      (fun x => paperPotential f (framedNormalMap (N := 3) p x))
      (vee (normalGenerator h W hF p)) := by
  have hfix := killingFlow_fixes_critical h W hF hp
  have hB : ∀ u, normalGenerator h W hF p u = vee (normalGenerator h W hF p) ⨯₃ u :=
    skew_eq_cross _ (normalGenerator_skew hF hW hp)
  have hG : ∀ i j, ContDiff ℝ 1 (fun y => normalPullbackMetric (framedNormalMap (N := 3) p) y i j) :=
    fun i j => (normalPullbackMetric_contDiff (framedNormalMap_contMDiff p) i j).of_le (by simp)
  have hconst : ∀ Q : ℝ → ℝ, ∀ q : ℝ, (∀ t, Q t = Q 0) → HasDerivAt Q q 0 → q = 0 := by
    intro Q q hQ hd
    have hc : Q = fun _ => Q 0 := funext hQ
    rw [hc] at hd
    exact hd.unique (hasDerivAt_const 0 _)
  refine ⟨fun x v w => ?_, fun x => ?_⟩
  · have hd := formField_curve_hasDerivAt hG (normalFlowMap_apply_hasDerivAt hfix x)
      (normalFlowMap_apply_hasDerivAt hfix v) (normalFlowMap_apply_hasDerivAt hfix w)
    rw [normalFlowMap_zero, normalFlowMap_zero, normalFlowMap_zero] at hd
    have h0 := hconst _ _ (fun t => by
      rw [normalFlow_metric hF hW hp t x v w, normalFlow_metric hF hW hp 0 x v w]) hd
    rw [← hB, ← hB, ← hB]
    exact h0
  · have hV : ContDiff ℝ 1 (fun x => paperPotential f (framedNormalMap (N := 3) p x)) :=
      (contMDiff_iff_contDiff.mp ((paperPotential f).contMDiff.comp
        (framedNormalMap_contMDiff p))).of_le (by simp)
    have hd := (hV.differentiable (by simp) _).hasFDerivAt.comp_hasDerivAt (0 : ℝ)
      (normalFlowMap_apply_hasDerivAt hfix x)
    rw [normalFlowMap_zero] at hd
    have h0 := hconst _ _ (fun t => by
      simp only [Function.comp_apply]
      rw [normalFlow_potential hF hW hp t x, normalFlow_potential hF hW hp 0 x]) hd
    rw [← hB]
    exact h0

/-- `W(exp_p x) = d(exp_p)_x (B x)`. -/
theorem killing_normal_relation (x : Fin 3 → ℝ) :
    (W (framedNormalMap (N := 3) p x) : Model 3) =
      normalDifferential (framedNormalMap (N := 3) p) x (normalGenerator h W hF p x) := by
  have hfix := killingFlow_fixes_critical h W hF hp
  set y := framedNormalMap (N := 3) p x with hy
  have h1 := (killingFlow_integralCurve h W hF y) 0
  have hcurve : HasMFDerivAt 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin 3 → ℝ) (fun t => normalFlowMap h W hF p t x) 0
      ((1 : ℝ →L[ℝ] ℝ).smulRight (normalGenerator h W hF p x)) :=
    hasMFDerivAt_iff_hasFDerivAt.mpr (normalFlowMap_apply_hasDerivAt hfix x).hasFDerivAt
  have hexp : HasMFDerivAt 𝓘(ℝ, Fin 3 → ℝ) (model 3) (framedNormalMap (N := 3) p)
      (normalFlowMap h W hF p 0 x)
      (mfderiv 𝓘(ℝ, Fin 3 → ℝ) (model 3) (framedNormalMap (N := 3) p)
        (normalFlowMap h W hF p 0 x)) :=
    ((framedNormalMap_contMDiff p) _).mdifferentiableAt (by simp) |>.hasMFDerivAt
  have h2 := hexp.comp (0 : ℝ) hcurve
  have hfun : (framedNormalMap (N := 3) p ∘ fun t => normalFlowMap h W hF p t x) =
      fun t => killingFlow h W hF t y := by
    funext t
    exact (normalFlow_equivariant hF hW hp t x).symm
  rw [hfun] at h2
  have e := (HasMFDerivAt.mfderiv h1).symm.trans (HasMFDerivAt.mfderiv h2)
  have e1 : (1 : ℝ) • (W (killingFlow h W hF 0 y) : Model 3) =
      (mfderiv 𝓘(ℝ, Fin 3 → ℝ) (model 3) (framedNormalMap (N := 3) p)
        (normalFlowMap h W hF p 0 x) : (Fin 3 → ℝ) →L[ℝ] Model 3)
        ((1 : ℝ) • normalGenerator h W hF p x) :=
    congrArg (fun L : ℝ →L[ℝ] Model 3 => L 1) e
  rw [one_smul, one_smul] at e1
  have hpt : ∀ z : Fin 3 → ℝ, z = x →
      (mfderiv 𝓘(ℝ, Fin 3 → ℝ) (model 3) (framedNormalMap (N := 3) p) z : (Fin 3 → ℝ) →L[ℝ] Model 3) =
        normalDifferential (framedNormalMap (N := 3) p) x := by
    rintro z rfl
    rfl
  have hW0 : (W (killingFlow h W hF 0 y) : Model 3) = (W y : Model 3) :=
    congrArg (fun z => (W z : Model 3)) (killingFlow_zero h W hF y)
  exact hW0.symm.trans (e1.trans (congrArg (fun L : (Fin 3 → ℝ) →L[ℝ] Model 3 =>
    L (normalGenerator h W hF p x)) (hpt _ (normalFlowMap_zero h hF p x))))

omit hW hp [SigmaCompactSpace M] in
/-- The differential of the normal map is injective near the origin. -/
theorem normalDifferential_injective_near (p : M) :
    ∃ ε > 0, ∀ x : Fin 3 → ℝ, ‖x‖ < ε →
      Function.Injective (normalDifferential (framedNormalMap (N := 3) p) x) := by
  set G := normalPullbackMetric (framedNormalMap (N := 3) p) with hGdef
  have hGc : Continuous G := continuous_pi fun i => continuous_pi fun j =>
    (normalPullbackMetric_contDiff (framedNormalMap_contMDiff p) i j).continuous
  have hdet : Continuous fun x => (G x).det := hGc.matrix_det
  have h0 : G 0 = 1 := by
    ext i j
    rw [hGdef, framedNormalPullback_zero, Matrix.one_apply]
  have hopen : IsOpen {x : Fin 3 → ℝ | (G x).det ≠ 0} := isOpen_ne.preimage hdet
  have hmem : (0 : Fin 3 → ℝ) ∈ {x : Fin 3 → ℝ | (G x).det ≠ 0} := by
    simp [h0]
  obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.mp hopen 0 hmem
  refine ⟨ε, hε, fun x hx => ?_⟩
  have hxd : (G x).det ≠ 0 := hball (by simpa using hx)
  have hker : ∀ u, normalDifferential (framedNormalMap (N := 3) p) x u = 0 → u = 0 := by
    intro u hu
    apply Matrix.eq_zero_of_mulVec_eq_zero hxd
    ext i
    have hform := normalPullbackMetric_form (framedNormalMap (N := 3) p) x (Pi.single i 1) u
    rw [hu, map_zero] at hform
    rw [Pi.zero_apply, ← hform]
    simp [tensorEvaluation, Matrix.mulVec, dotProduct, Pi.single_apply, hGdef]
  intro u u' huu
  have h1 : normalDifferential (framedNormalMap (N := 3) p) x (u - u') = 0 := by
    rw [map_sub, huu, sub_self]
  exact sub_eq_zero.mp (hker _ h1)

omit hW in
/-- Linear relations between Killing fields pass to the generators. -/
theorem normalGenerator_sum {ι : Type*} [Fintype ι] (U : ι → SmoothVectorField M)
    (hUF : ∀ i, potentialAction f (U i) = 0)
    (hU : ∀ i, U i ∈ killingFields (smoothMetric (N := 3) (M := M))) (c : ι → ℝ)
    (hW : W ∈ killingFields (smoothMetric (N := 3) (M := M)))
    (hsum : ∀ q, (W q : Model 3) = ∑ i, c i • (U i q : Model 3)) :
    normalGenerator h W hF p = ∑ i, c i • normalGenerator h (U i) (hUF i) p := by
  obtain ⟨ε, hε, hinj⟩ := normalDifferential_injective_near (M := M) p
  have hsmall : ∀ x : Fin 3 → ℝ, ‖x‖ < ε →
      normalGenerator h W hF p x = (∑ i, c i • normalGenerator h (U i) (hUF i) p) x := by
    intro x hx
    apply hinj x hx
    rw [← killing_normal_relation hF hW hp x, hsum]
    simp only [FunLike.coe_sum, Finset.sum_apply, FunLike.coe_smul,
      Pi.smul_apply, map_sum, map_smul]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [killing_normal_relation (hUF i) (hU i) hp x]
  ext x : 1
  set s := ε / (2 * (‖x‖ + 1)) with hs
  have hs0 : 0 < s := by positivity
  have hsx : ‖s • x‖ < ε := by
    rw [norm_smul, Real.norm_of_nonneg hs0.le, hs]
    have h1 : 0 ≤ ‖x‖ := norm_nonneg x
    rw [div_mul_eq_mul_div, div_lt_iff₀ (by positivity)]
    nlinarith
  have h1 := hsmall (s • x) hsx
  rw [map_smul, map_smul] at h1
  exact smul_right_injective _ hs0.ne' h1

end BryantVerification.Killing
