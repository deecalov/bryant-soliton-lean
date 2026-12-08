import BryantSymmetry.KillingIntegrationPrerequisites
import DifferentialGeometry.Geometry.Metric.LieDerivative.Flow

/-!
# Flows of Killing fields that preserve the potential

Let `W` be a smooth vector field on the steady soliton with `dF(W) = 0` (`potentialAction`).
By Parts 1-39 (`steady_complete_of_preserves_potential`) it is complete; its flow
`killingFlow` consists of smooth diffeomorphisms forming a one-parameter group, jointly smooth
in time and space (library `contMDiff_curveAt`), and preserving the potential, hence fixing the
critical point.

* If `W` is a Killing field, every `Φ_t` is an isometry.  For `s > 0`,
  `d/ds g(dΦ_s v, dΦ_s w) = L_W g(dΦ_s v, dΦ_s w) = 0` (library
  `flow_metric_pairing_hasDerivWithinAt`), so `Φ_{2t}` and `Φ_t` pull back the metric in the
  same way; since `Φ_{2t} = Φ_t ∘ Φ_t` and `dΦ_t` is onto, `Φ_t` is an isometry for `t > 0`,
  and `Φ_{-t} ∘ Φ_t = id` gives the negative times.
* At a fixed point `p` the differentials `D(t) = dΦ_t(p)` form a one-parameter group of linear
  maps, smooth in `t` (Mathlib `ContMDiffAt.mfderiv` with the joint smoothness of the flow; the
  coordinate changes at the fixed point are the identity).  Its generator `A = D'(0)` satisfies
  `D'(t) = D(t) A`, is skew for `g_p` when `W` is a Killing field, and `A = 0` forces
  `D(t) = id` for all `t`.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Analysis.ODE DifferentialGeometry.Geometry.Curvature DifferentialGeometry.PDE.DeTurck
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

omit [T2Space M] [SigmaCompactSpace M] in
/-- The metric at two equal points, on vectors of the model space. -/
theorem inner_point_congr {x y : M} (hxy : x = y) (a b : Model 3) :
    g.inner x a b = g.inner y a b := by
  subst hxy
  rfl

/-- The flow of a smooth vector field preserving the potential (complete by Parts 1-39). -/
def killingFlow (h : SteadyNoncollapsed3 g f kappa) (W : SmoothVectorField M)
    (hF : potentialAction f W = 0) (t : ℝ) : M ≃ₘ⟮model 3, model 3⟯ M :=
  curveAtDiffeomorph W W.contMDiff (steady_complete_of_preserves_potential h W hF) t

variable (h : SteadyNoncollapsed3 g f kappa) (W : SmoothVectorField M)
  (hF : potentialAction f W = 0)

theorem killingFlow_zero (x : M) : killingFlow h W hF 0 x = x :=
  curveAt_zero W _ x

theorem killingFlow_add (s t : ℝ) (x : M) :
    killingFlow h W hF (s + t) x = killingFlow h W hF t (killingFlow h W hF s x) :=
  congrArg (fun e : M ≃ₘ⟮model 3, model 3⟯ M => e x)
    (curveAtDiffeomorph_add W W.contMDiff (steady_complete_of_preserves_potential h W hF) s t)

theorem killingFlow_integralCurve (x : M) :
    IsMIntegralCurve (fun t => killingFlow h W hF t x) W :=
  curveAt_integralCurve W _ x

theorem killingFlow_joint_smooth :
    ContMDiff (𝓘(ℝ, ℝ).prod (model 3)) (model 3) ∞
      (fun q : ℝ × M => killingFlow h W hF q.1 q.2) :=
  contMDiff_curveAt W W.contMDiff _

theorem killingFlow_preserves_potential (t : ℝ) (q : M) :
    paperPotential f (killingFlow h W hF t q) = paperPotential f q := by
  have hF' : ∀ x, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) x (W x) = 0 :=
    fun x => DFunLike.congr_fun hF x
  exact (firstIntegral_constant_along_curve (paperPotential f) W hF'
    (curveAt_integralCurve W _ q) t).trans
      (congrArg (paperPotential f) (curveAt_zero W _ q))

/-- The flow fixes the critical point of the potential. -/
theorem killingFlow_fixes_critical {p : M}
    (hp : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0) (t : ℝ) :
    killingFlow h W hF t p = p :=
  potential_preserving_map_fixes_critical h hp _ (killingFlow_preserves_potential h W hF t)

/-- For `s > 0`: `d/ds g(dΦ_s v, dΦ_s w) = L_W g(dΦ_s v, dΦ_s w)`. -/
theorem killingFlow_metric_hasDerivAt (x : M) (v w : TangentSpace (model 3) x) {t : ℝ}
    (ht : 0 < t) :
    HasDerivAt (fun s => g.inner (killingFlow h W hF s x)
        (mfderiv (model 3) (model 3) (killingFlow h W hF s : M → M) x v)
        (mfderiv (model 3) (model 3) (killingFlow h W hF s : M → M) x w))
      (lieDerivMetric g W (killingFlow h W hF t x)
        (mfderiv (model 3) (model 3) (killingFlow h W hF t : M → M) x v)
        (mfderiv (model 3) (model 3) (killingFlow h W hF t : M → M) x w)) t := by
  have hjoint : ContMDiffOn (𝓘(ℝ, ℝ).prod (model 3)) (model 3) ∞
      (fun q : ℝ × M => (killingFlow h W hF q.1 : M → M) q.2)
      (Set.Ioo (0 : ℝ) (t + 1) ×ˢ Set.univ) :=
    (killingFlow_joint_smooth h W hF).contMDiffOn
  have hode : ∀ y : M, ∀ s ∈ Set.Ioo (0 : ℝ) (t + 1),
      HasMFDerivWithinAt 𝓘(ℝ, ℝ) (model 3) (fun r : ℝ => (killingFlow h W hF r : M → M) y)
        (Set.Ici (0 : ℝ)) s
        ((1 : ℝ →L[ℝ] ℝ).smulRight ((fun _ : ℝ => W) s ((killingFlow h W hF s : M → M) y))) :=
    fun y s _ => ((killingFlow_integralCurve h W hF y) s).hasMFDerivWithinAt
  have hh := DifferentialGeometry.Geometry.Riemannian.Variation.flow_metric_pairing_hasDerivWithinAt
    g (fun _ => W) (t + 1) (killingFlow h W hF) hode hjoint t ⟨ht, by linarith⟩ x v w
  exact hh.hasDerivAt (Ici_mem_nhds ht)

/-- Positive times: the flow of a Killing field is an isometry. -/
theorem killingFlow_isometry_pos (hW : W ∈ killingFields g) {t : ℝ} (ht : 0 < t) (y : M)
    (v w : TangentSpace (model 3) y) :
    g.inner (killingFlow h W hF t y)
        (mfderiv (model 3) (model 3) (killingFlow h W hF t : M → M) y v)
        (mfderiv (model 3) (model 3) (killingFlow h W hF t : M → M) y w) =
      g.inner y v w := by
  have hL : ∀ z (a b : TangentSpace (model 3) z), lieDerivMetric g W z a b = 0 :=
    fun z a b => congrArg (fun B => B z a b) hW
  set Φ := killingFlow h W hF t with hΦ
  obtain ⟨x, rfl⟩ : ∃ x, Φ x = y := ⟨Φ.symm y, Φ.apply_symm_apply y⟩
  let e := Φ.mfderivToContinuousLinearEquiv (by simp) x
  have he (z : TangentSpace (model 3) x) : e z = mfderiv (model 3) (model 3) (Φ : M → M) x z :=
    congrArg (fun L : TangentSpace (model 3) x →L[ℝ] TangentSpace (model 3) (Φ x) => L z)
      (Diffeomorph.mfderivToContinuousLinearEquiv_coe (Φ := Φ) (x := x) (by simp))
  obtain ⟨v₀, rfl⟩ : ∃ v₀, mfderiv (model 3) (model 3) (Φ : M → M) x v₀ = v :=
    ⟨e.symm v, by rw [← he]; exact e.apply_symm_apply v⟩
  obtain ⟨w₀, rfl⟩ : ∃ w₀, mfderiv (model 3) (model 3) (Φ : M → M) x w₀ = w :=
    ⟨e.symm w, by rw [← he]; exact e.apply_symm_apply w⟩
  -- the pulled back pairing is constant on `[t, 2t]`
  set G : ℝ → ℝ := fun s => g.inner (killingFlow h W hF s x)
      (mfderiv (model 3) (model 3) (killingFlow h W hF s : M → M) x v₀)
      (mfderiv (model 3) (model 3) (killingFlow h W hF s : M → M) x w₀) with hG
  have hGd : ∀ s ∈ Set.Icc t (t + t), HasDerivAt G 0 s := by
    intro s hs
    have hd := killingFlow_metric_hasDerivAt h W hF x v₀ w₀ (lt_of_lt_of_le ht hs.1)
    rw [hL] at hd
    exact hd
  have hconst := constant_of_has_deriv_right_zero (f := G) (a := t) (b := t + t)
    (fun s hs => (hGd s hs).continuousAt.continuousWithinAt)
    (fun s hs => (hGd s ⟨hs.1, hs.2.le⟩).hasDerivWithinAt) (t + t) ⟨by linarith, le_rfl⟩
  -- `Φ_{2t} = Φ_t ∘ Φ_t`
  have hcomp : (killingFlow h W hF (t + t) : M → M) = (Φ : M → M) ∘ (Φ : M → M) :=
    funext fun z => killingFlow_add h W hF t t z
  have hmd : MDifferentiableAt (model 3) (model 3) (Φ : M → M) x :=
    (Φ.contMDiff x).mdifferentiableAt (by simp)
  have hmd' : MDifferentiableAt (model 3) (model 3) (Φ : M → M) (Φ x) :=
    (Φ.contMDiff (Φ x)).mdifferentiableAt (by simp)
  have hchain (z : TangentSpace (model 3) x) :
      mfderiv (model 3) (model 3) (killingFlow h W hF (t + t) : M → M) x z =
        mfderiv (model 3) (model 3) (Φ : M → M) (Φ x)
          (mfderiv (model 3) (model 3) (Φ : M → M) x z) := by
    rw [hcomp, mfderiv_comp x hmd' hmd]
    rfl
  have hpt : killingFlow h W hF (t + t) x = Φ (Φ x) := killingFlow_add h W hF t t x
  have h2 : G (t + t) = g.inner (Φ (Φ x))
      (mfderiv (model 3) (model 3) (Φ : M → M) (Φ x)
        (mfderiv (model 3) (model 3) (Φ : M → M) x v₀))
      (mfderiv (model 3) (model 3) (Φ : M → M) (Φ x)
        (mfderiv (model 3) (model 3) (Φ : M → M) x w₀)) := by
    simp only [hG]
    rw [hchain, hchain]
    exact inner_point_congr hpt _ _
  rw [← h2, hconst]

/-- The flow of a Killing field preserving the potential consists of isometries. -/
theorem killingFlow_isometry (hW : W ∈ killingFields g) (t : ℝ) (y : M)
    (v w : TangentSpace (model 3) y) :
    g.inner (killingFlow h W hF t y)
        (mfderiv (model 3) (model 3) (killingFlow h W hF t : M → M) y v)
        (mfderiv (model 3) (model 3) (killingFlow h W hF t : M → M) y w) =
      g.inner y v w := by
  rcases lt_trichotomy t 0 with ht | rfl | ht
  · set Φ := killingFlow h W hF t with hΦ
    set Ψ := killingFlow h W hF (-t) with hΨ
    have hpos := killingFlow_isometry_pos h W hF hW (neg_pos.mpr ht) (Φ y)
      (mfderiv (model 3) (model 3) (Φ : M → M) y v) (mfderiv (model 3) (model 3) (Φ : M → M) y w)
    have hback (z : M) : Ψ (Φ z) = z := by
      rw [hΨ, hΦ, ← killingFlow_add, add_neg_cancel, killingFlow_zero]
    have hid : (Ψ : M → M) ∘ (Φ : M → M) = id := funext hback
    have hmd : MDifferentiableAt (model 3) (model 3) (Φ : M → M) y :=
      (Φ.contMDiff y).mdifferentiableAt (by simp)
    have hmd' : MDifferentiableAt (model 3) (model 3) (Ψ : M → M) (Φ y) :=
      (Ψ.contMDiff (Φ y)).mdifferentiableAt (by simp)
    have hinv (z : TangentSpace (model 3) y) :
        mfderiv (model 3) (model 3) (Ψ : M → M) (Φ y)
          (mfderiv (model 3) (model 3) (Φ : M → M) y z) = z := by
      have hc := mfderiv_comp y hmd' hmd
      rw [hid, mfderiv_id] at hc
      exact (congrArg (fun L => L z) hc).symm
    rw [← hpos, hinv, hinv]
    exact inner_point_congr (hback y) _ _
  · have h0 : (killingFlow h W hF 0 : M → M) = id := funext (killingFlow_zero h W hF)
    rw [h0, mfderiv_id]
    rfl
  · exact killingFlow_isometry_pos h W hF hW ht y v w

/-- The differential of the flow at a point, as an endomorphism of the model space. -/
def killingFlowDiff (p : M) (t : ℝ) : Model 3 →L[ℝ] Model 3 :=
  mfderiv (model 3) (model 3) (killingFlow h W hF t : M → M) p

theorem killingFlowDiff_zero (p : M) :
    killingFlowDiff h W hF p 0 = ContinuousLinearMap.id ℝ (Model 3) := by
  have h0 : (killingFlow h W hF 0 : M → M) = id := funext (killingFlow_zero h W hF)
  unfold killingFlowDiff
  rw [h0, mfderiv_id]
  rfl

variable {h W hF}

/-- At a fixed point the differentials form a one-parameter group. -/
theorem killingFlowDiff_add {p : M} (hfix : ∀ t, killingFlow h W hF t p = p) (s t : ℝ) :
    killingFlowDiff h W hF p (s + t) =
      (killingFlowDiff h W hF p t).comp (killingFlowDiff h W hF p s) := by
  have hcomp : (killingFlow h W hF (s + t) : M → M) =
      (killingFlow h W hF t : M → M) ∘ (killingFlow h W hF s : M → M) :=
    funext fun z => killingFlow_add h W hF s t z
  have hmd : MDifferentiableAt (model 3) (model 3) (killingFlow h W hF s : M → M) p :=
    ((killingFlow h W hF s).contMDiff p).mdifferentiableAt (by simp)
  have hmd' : MDifferentiableAt (model 3) (model 3) (killingFlow h W hF t : M → M)
      (killingFlow h W hF s p) :=
    ((killingFlow h W hF t).contMDiff _).mdifferentiableAt (by simp)
  have hpt : ∀ y : M, y = p → (mfderiv (model 3) (model 3) (killingFlow h W hF t : M → M) y :
      Model 3 →L[ℝ] Model 3) = mfderiv (model 3) (model 3) (killingFlow h W hF t : M → M) p := by
    rintro y rfl
    rfl
  unfold killingFlowDiff
  rw [hcomp, mfderiv_comp p hmd' hmd]
  exact congrArg (fun L : Model 3 →L[ℝ] Model 3 =>
    L.comp (mfderiv (model 3) (model 3) (killingFlow h W hF s : M → M) p : Model 3 →L[ℝ] Model 3))
    (hpt _ (hfix s))

/-- At a fixed point the differential of the flow is smooth in time. -/
theorem killingFlowDiff_contDiff {p : M} (hfix : ∀ t, killingFlow h W hF t p = p) :
    ContDiff ℝ ∞ (killingFlowDiff h W hF p) := by
  rw [contDiff_iff_contDiffAt]
  intro t₀
  have hf : ContMDiffAt (𝓘(ℝ, ℝ).prod (model 3)) (model 3) ∞
      (Function.uncurry fun (t : ℝ) => (killingFlow h W hF t : M → M))
      (t₀, (fun _ : ℝ => p) t₀) :=
    killingFlow_joint_smooth h W hF _
  have hd := ContMDiffAt.mfderiv (fun t : ℝ => (killingFlow h W hF t : M → M)) (fun _ : ℝ => p)
    hf contMDiffAt_const (m := ∞) (by simp)
  have hmem : ∀ t, killingFlow h W hF t p ∈ (chartAt (Model 3) p).source := fun t => by
    rw [hfix t]
    exact mem_chart_source (Model 3) p
  have heq : inTangentCoordinates (model 3) (model 3) (fun _ : ℝ => p)
      (fun t => (killingFlow h W hF t : M → M) p)
      (fun t => mfderiv (model 3) (model 3) (killingFlow h W hF t : M → M) p) t₀ =
      killingFlowDiff h W hF p := by
    funext t
    rw [inTangentCoordinates_eq _ _ _ (mem_chart_source (Model 3) p)
      (by rw [hfix t, hfix t₀]; exact mem_chart_source (Model 3) p)]
    have h1 : achart (Model 3) (killingFlow h W hF t p) = achart (Model 3) p := by rw [hfix t]
    have h2 : achart (Model 3) (killingFlow h W hF t₀ p) = achart (Model 3) p := by rw [hfix t₀]
    rw [h1, h2]
    ext v
    simp only [ContinuousLinearMap.comp_apply]
    rw [(tangentBundleCore (model 3) M).coordChange_self (achart (Model 3) p) p
        (mem_chart_source (Model 3) p),
      (tangentBundleCore (model 3) M).coordChange_self (achart (Model 3) p) _ (hmem t)]
    rfl
  rw [heq] at hd
  exact contMDiffAt_iff_contDiffAt.mp hd

variable (h W hF) in
/-- The infinitesimal generator of the flow at a point. -/
def killingGenerator (p : M) : Model 3 →L[ℝ] Model 3 :=
  deriv (killingFlowDiff h W hF p) 0

theorem killingFlowDiff_hasDerivAt_zero {p : M} (hfix : ∀ t, killingFlow h W hF t p = p) :
    HasDerivAt (killingFlowDiff h W hF p) (killingGenerator h W hF p) 0 :=
  ((killingFlowDiff_contDiff hfix).differentiable (by simp) 0).hasDerivAt

/-- `D'(t) = D(t) A` at a fixed point. -/
theorem killingFlowDiff_hasDerivAt {p : M} (hfix : ∀ t, killingFlow h W hF t p = p) (t : ℝ) :
    HasDerivAt (killingFlowDiff h W hF p)
      ((killingFlowDiff h W hF p t).comp (killingGenerator h W hF p)) t := by
  have hD := killingFlowDiff_hasDerivAt_zero hfix
  have h1 : HasDerivAt (fun s => (killingFlowDiff h W hF p t).comp (killingFlowDiff h W hF p s))
      ((killingFlowDiff h W hF p t).comp (killingGenerator h W hF p)) 0 := by
    have hc := (hasDerivAt_const (0 : ℝ) (killingFlowDiff h W hF p t)).clm_comp hD
    simpa using hc
  have h2 : (fun s => killingFlowDiff h W hF p (s + t)) =
      fun s => (killingFlowDiff h W hF p t).comp (killingFlowDiff h W hF p s) :=
    funext fun s => killingFlowDiff_add hfix s t
  have hdiff := ((killingFlowDiff_contDiff hfix).differentiable (by simp) t).hasDerivAt
  have h3 : HasDerivAt (fun s => killingFlowDiff h W hF p (s + t))
      (deriv (killingFlowDiff h W hF p) t) 0 := by
    apply HasDerivAt.comp_add_const
    simpa using hdiff
  rw [h2] at h3
  rw [h1.unique h3]
  exact hdiff

/-- If the generator vanishes, the differential of the flow at the fixed point is the
identity at all times. -/
theorem killingFlowDiff_eq_id_of_generator {p : M} (hfix : ∀ t, killingFlow h W hF t p = p)
    (hA : killingGenerator h W hF p = 0) (t : ℝ) :
    killingFlowDiff h W hF p t = ContinuousLinearMap.id ℝ (Model 3) := by
  have hd : ∀ s, HasDerivAt (killingFlowDiff h W hF p) 0 s := fun s => by
    have hh := killingFlowDiff_hasDerivAt hfix s
    rwa [hA, ContinuousLinearMap.comp_zero] at hh
  have hc := is_const_of_deriv_eq_zero (fun s => (hd s).differentiableAt) (fun s => (hd s).deriv) t 0
  rw [hc, killingFlowDiff_zero]

/-- At a fixed point the differential of the flow of a Killing field is an isometry of
`T_pM`. -/
theorem killingFlowDiff_isometry (hW : W ∈ killingFields g) {p : M}
    (hfix : ∀ t, killingFlow h W hF t p = p) (t : ℝ) (v w : Model 3) :
    g.inner p (killingFlowDiff h W hF p t v) (killingFlowDiff h W hF p t w) = g.inner p v w := by
  have hiso := killingFlow_isometry h W hF hW t p v w
  rw [← hiso]
  exact (inner_point_congr (hfix t) _ _).symm

/-- The generator of a Killing flow at a fixed point is skew for `g_p`. -/
theorem killingGenerator_skew (hW : W ∈ killingFields g) {p : M}
    (hfix : ∀ t, killingFlow h W hF t p = p) (v w : Model 3) :
    g.inner p (killingGenerator h W hF p v) w + g.inner p v (killingGenerator h W hF p w) = 0 := by
  have hD := killingFlowDiff_hasDerivAt_zero hfix
  have hv : HasDerivAt (fun s => killingFlowDiff h W hF p s v) (killingGenerator h W hF p v) 0 := by
    simpa using hD.clm_apply (hasDerivAt_const (0 : ℝ) v)
  have hw : HasDerivAt (fun s => killingFlowDiff h W hF p s w) (killingGenerator h W hF p w) 0 := by
    simpa using hD.clm_apply (hasDerivAt_const (0 : ℝ) w)
  have hb := ContinuousLinearMap.hasDerivAt_of_bilinear (B := g.inner p) (fun _ => hv) (fun _ => hw)
  have hb' : HasDerivAt (fun _ : ℝ => g.inner p v w) _ 0 :=
    hb.congr_of_eventuallyEq (Filter.Eventually.of_forall fun s =>
      (killingFlowDiff_isometry hW hfix s v w).symm)
  have hz := hb'.unique (hasDerivAt_const (0 : ℝ) (g.inner p v w))
  rw [killingFlowDiff_zero] at hz
  simp only [ContinuousLinearMap.id_apply] at hz
  rw [add_comm]
  exact hz

end BryantVerification.Killing
