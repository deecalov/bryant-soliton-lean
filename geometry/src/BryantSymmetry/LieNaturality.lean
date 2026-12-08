import BryantSymmetry.LevelLift
import DifferentialGeometry.Geometry.Metric.LieDerivative.Flow

/-!
# Naturality of the Lie derivative of the metric under isometric immersions

Let `φ : N → M` be a smooth isometric immersion (`g_M(dφ u, dφ v) = g_N(u, v)`), and let `V` on
`N` and `W` on `M` be complete smooth vector fields related by `φ` (`dφ(V) = W ∘ φ`).  Then

  `L_V g_N (a, b) = L_W g_M (dφ a, dφ b)`  (`lieDerivMetric_natural`).

The flows are related (`φ ∘ Φ^V_t = Φ^W_t ∘ φ`, uniqueness of integral curves), so the functions
`t ↦ g_N(dΦ^V_t a, dΦ^V_t b)` and `t ↦ g_M(dΦ^W_t dφ a, dΦ^W_t dφ b)` coincide; their derivatives
are the Lie derivatives (library `flow_metric_pairing_hasDerivWithinAt`, used at time one).

This is the step from the Lie derivative of the rescaled level metrics along the Killing fields of
the limit metric to the tangential components of `L_{U_a} g` on the soliton (equation (12) of
Section 3 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264)).
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Analysis.ODE
open DifferentialGeometry.Geometry.Riemannian.Variation
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  {EN : Type*} [NormedAddCommGroup EN] [NormedSpace ℝ EN] [FiniteDimensional ℝ EN]
  {HN : Type*} [TopologicalSpace HN] {IN : ModelWithCorners ℝ EN HN} [IN.Boundaryless]
  {N : Type*} [TopologicalSpace N] [ChartedSpace HN N] [IsManifold IN ∞ N] [T2Space N]

omit [FiniteDimensional ℝ E] [I.Boundaryless] [IsManifold I ∞ M] [T2Space M]
  [FiniteDimensional ℝ EN] [IN.Boundaryless] [IsManifold IN ∞ N] [T2Space N] in
/-- The image of an integral curve under a map relating the fields (as in the library
`IsMIntegralCurveOn.map`). -/
theorem integralCurve_map {γ : ℝ → N} {V : (x : N) → TangentSpace IN x} {s : Set ℝ}
    (hγ : IsMIntegralCurveOn γ V s) {f : N → M} {W : (x : M) → TangentSpace I x}
    (hf : ∀ t ∈ s, MDifferentiableAt IN I f (γ t))
    (hrelated : ∀ t ∈ s, mfderiv IN I f (γ t) (V (γ t)) = W (f (γ t))) :
    IsMIntegralCurveOn (f ∘ γ) W s := by
  intro t ht
  have h := (hf t ht).hasMFDerivAt.comp_hasMFDerivWithinAt t (hγ t ht)
  have hD : (mfderiv IN I f (γ t)).comp ((1 : ℝ →L[ℝ] ℝ).smulRight (V (γ t))) =
      (1 : ℝ →L[ℝ] ℝ).smulRight (W (f (γ t))) := by
    apply ContinuousLinearMap.ext
    intro r
    simp only [ContinuousLinearMap.comp_apply, ContinuousLinearMap.smulRight_apply,
      one_apply_eq_self, map_smul, hrelated t ht]
  exact hD ▸ h

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ EN] [IN.Boundaryless] [T2Space N] in
/-- **Related fields have related flows.** -/
theorem curveAt_related (φ : N → M) (hφ : ContMDiff IN I ∞ φ)
    (V : Cₛ^∞⟮IN; EN, (TangentSpace IN : N → Type _)⟯)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (hrel : ∀ y : N, mfderiv IN I φ y (V y) = W (φ y))
    (hcV : ∀ y : N, ∃ γ : ℝ → N, γ 0 = y ∧ IsMIntegralCurve γ (fun z : N ↦ V z))
    (hcW : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun z : M ↦ W z))
    (y : N) (t : ℝ) :
    φ (curveAt (fun z : N ↦ V z) hcV y t) = curveAt (fun z : M ↦ W z) hcW (φ y) t := by
  have hγ : IsMIntegralCurve (φ ∘ fun s ↦ curveAt (fun z : N ↦ V z) hcV y s)
      (fun z : M ↦ W z) := by
    have h := (curveAt_integralCurve (fun z : N ↦ V z) hcV y).isMIntegralCurveOn univ
    rw [isMIntegralCurve_iff_isMIntegralCurveOn]
    exact integralCurve_map h (fun s _ ↦ (hφ _).mdifferentiableAt (by simp)) (fun s _ ↦ hrel _)
  have h0 : (φ ∘ fun s ↦ curveAt (fun z : N ↦ V z) hcV y s) 0 =
      curveAt (fun z : M ↦ W z) hcW (φ y) 0 := by
    simp only [Function.comp_apply, curveAt_zero]
  have heq := isMIntegralCurve_eq_of_contMDiff (fun _ ↦ BoundarylessManifold.isInteriorPoint)
    (W.contMDiff.of_le (by simp)) hγ (curveAt_integralCurve (fun z : M ↦ W z) hcW (φ y)) h0
  exact congrFun heq t

/-- The flow metric derivative at time `t > 0`. -/
theorem flow_pairing_hasDerivAt {E' : Type*} [NormedAddCommGroup E'] [NormedSpace ℝ E']
    [FiniteDimensional ℝ E'] {H' : Type*} [TopologicalSpace H'] {J : ModelWithCorners ℝ E' H'}
    [J.Boundaryless] {P : Type*} [TopologicalSpace P] [ChartedSpace H' P] [IsManifold J ∞ P]
    [T2Space P] (g : SmoothRiemannianMetric J P)
    (V : Cₛ^∞⟮J; E', (TangentSpace J : P → Type _)⟯)
    (hc : ∀ y : P, ∃ γ : ℝ → P, γ 0 = y ∧ IsMIntegralCurve γ (fun z : P ↦ V z))
    (y : P) (a b : TangentSpace J y) {t : ℝ} (ht : 0 < t) :
    HasDerivAt (fun s ↦ g.inner (curveAtDiffeomorph (fun z : P ↦ V z) V.contMDiff hc s y)
        (mfderiv J J (curveAtDiffeomorph (fun z : P ↦ V z) V.contMDiff hc s : P → P) y a)
        (mfderiv J J (curveAtDiffeomorph (fun z : P ↦ V z) V.contMDiff hc s : P → P) y b))
      (lieDerivMetric g V (curveAtDiffeomorph (fun z : P ↦ V z) V.contMDiff hc t y)
        (mfderiv J J (curveAtDiffeomorph (fun z : P ↦ V z) V.contMDiff hc t : P → P) y a)
        (mfderiv J J (curveAtDiffeomorph (fun z : P ↦ V z) V.contMDiff hc t : P → P) y b)) t := by
  have hjoint : ContMDiffOn (𝓘(ℝ, ℝ).prod J) J ∞
      (fun q : ℝ × P ↦ (curveAtDiffeomorph (fun z : P ↦ V z) V.contMDiff hc q.1 : P → P) q.2)
      (Set.Ioo (0 : ℝ) (t + 1) ×ˢ Set.univ) :=
    (contMDiff_curveAt (fun z : P ↦ V z) V.contMDiff hc).contMDiffOn
  have hode : ∀ z : P, ∀ s ∈ Set.Ioo (0 : ℝ) (t + 1),
      HasMFDerivWithinAt 𝓘(ℝ, ℝ) J
        (fun r : ℝ ↦ (curveAtDiffeomorph (fun z : P ↦ V z) V.contMDiff hc r : P → P) z)
        (Set.Ici (0 : ℝ)) s
        ((1 : ℝ →L[ℝ] ℝ).smulRight ((fun _ : ℝ ↦ V) s
          ((curveAtDiffeomorph (fun z : P ↦ V z) V.contMDiff hc s : P → P) z))) :=
    fun z s _ ↦ ((curveAt_integralCurve (fun z : P ↦ V z) hc z) s).hasMFDerivWithinAt
  have h := flow_metric_pairing_hasDerivWithinAt g (fun _ ↦ V) (t + 1)
    (curveAtDiffeomorph (fun z : P ↦ V z) V.contMDiff hc) hode hjoint t ⟨ht, by linarith⟩ y a b
  exact h.hasDerivAt (Ici_mem_nhds ht)


omit [I.Boundaryless] [T2Space M] in
theorem lie_congr (g : SmoothRiemannianMetric I M) (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    {z z' : M} (hz : z = z') (u v : TangentSpace I z) (u' v' : TangentSpace I z')
    (hu : (u : E) = (u' : E)) (hv : (v : E) = (v' : E)) :
    lieDerivMetric g W z u v = lieDerivMetric g W z' u' v' := by
  subst hz
  change u = u' at hu
  change v = v' at hv
  rw [hu, hv]

omit [FiniteDimensional ℝ E] [I.Boundaryless] [T2Space M] in
theorem inner_congr (g : SmoothRiemannianMetric I M) {z z' : M} (hz : z = z')
    (u v : TangentSpace I z) (u' v' : TangentSpace I z')
    (hu : (u : E) = (u' : E)) (hv : (v : E) = (v' : E)) :
    g.inner z u v = g.inner z' u' v' := by
  subst hz
  change u = u' at hu
  change v = v' at hv
  rw [hu, hv]

/-- **Naturality of the Lie derivative of the metric** under an isometric immersion relating two
complete fields. -/
theorem lieDerivMetric_natural (gM : SmoothRiemannianMetric I M) (gN : SmoothRiemannianMetric IN N)
    (φ : N → M) (hφ : ContMDiff IN I ∞ φ)
    (hmetric : ∀ (y : N) (u v : TangentSpace IN y),
      gM.inner (φ y) (mfderiv IN I φ y u) (mfderiv IN I φ y v) = gN.inner y u v)
    (V : Cₛ^∞⟮IN; EN, (TangentSpace IN : N → Type _)⟯)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (hrel : ∀ y : N, mfderiv IN I φ y (V y) = W (φ y))
    (hcV : ∀ y : N, ∃ γ : ℝ → N, γ 0 = y ∧ IsMIntegralCurve γ (fun z : N ↦ V z))
    (hcW : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun z : M ↦ W z))
    (y : N) (a b : TangentSpace IN y) :
    lieDerivMetric gN V y a b =
      lieDerivMetric gM W (φ y) (mfderiv IN I φ y a) (mfderiv IN I φ y b) := by
  set ΦV : ℝ → N ≃ₘ⟮IN, IN⟯ N := curveAtDiffeomorph (fun z : N ↦ V z) V.contMDiff hcV with hΦV
  set ΦW : ℝ → M ≃ₘ⟮I, I⟯ M := curveAtDiffeomorph (fun z : M ↦ W z) W.contMDiff hcW with hΦW
  have hcomm : ∀ s, φ ∘ (ΦV s : N → N) = (ΦW s : M → M) ∘ φ := by
    intro s
    funext z
    exact curveAt_related φ hφ V W hrel hcV hcW z s
  -- the initial data at time `-1`
  set y' : N := (ΦV 1).symm y with hy'
  set a' : TangentSpace IN y' := mfderiv IN IN ((ΦV 1).symm : N → N) y a with ha'
  set b' : TangentSpace IN y' := mfderiv IN IN ((ΦV 1).symm : N → N) y b with hb'
  have hy : (ΦV 1 : N → N) y' = y := (ΦV 1).apply_symm_apply y
  have hinv : ∀ c : TangentSpace IN y,
      mfderiv IN IN (ΦV 1 : N → N) y' (mfderiv IN IN ((ΦV 1).symm : N → N) y c) = c := by
    intro c
    have h1 := mfderiv_comp (I := IN) (I' := IN) (I'' := IN) y
      (((ΦV 1).contMDiff y').mdifferentiableAt (by simp))
      (((ΦV 1).symm.contMDiff y).mdifferentiableAt (by simp))
    have h2 : (ΦV 1 : N → N) ∘ ((ΦV 1).symm : N → N) = id := by
      funext z
      exact (ΦV 1).apply_symm_apply z
    rw [h2, mfderiv_id] at h1
    exact (DFunLike.congr_fun h1 c).symm
  -- the two functions of the time agree
  have hφd : ∀ z : N, MDifferentiableAt IN I φ z := fun z ↦ (hφ z).mdifferentiableAt (by simp)
  have hfeq : (fun s ↦ gN.inner ((ΦV s : N → N) y')
      (mfderiv IN IN (ΦV s : N → N) y' a') (mfderiv IN IN (ΦV s : N → N) y' b')) =
      fun s ↦ gM.inner ((ΦW s : M → M) (φ y'))
        (mfderiv I I (ΦW s : M → M) (φ y') (mfderiv IN I φ y' a'))
        (mfderiv I I (ΦW s : M → M) (φ y') (mfderiv IN I φ y' b')) := by
    funext s
    rw [← hmetric]
    have hc1 := mfderiv_comp (I := IN) (I' := IN) (I'' := I) y' (hφd _)
      (((ΦV s).contMDiff y').mdifferentiableAt (by simp))
    have hc2 := mfderiv_comp (I := IN) (I' := I) (I'' := I) y'
      (((ΦW s).contMDiff (φ y')).mdifferentiableAt (by simp)) (hφd y')
    rw [hcomm s] at hc1
    have hvec : ∀ c : TangentSpace IN y',
        (mfderiv IN I φ ((ΦV s : N → N) y') (mfderiv IN IN (ΦV s : N → N) y' c) : E) =
          (mfderiv I I (ΦW s : M → M) (φ y') (mfderiv IN I φ y' c) : E) := by
      intro c
      have h1 := DFunLike.congr_fun hc1 c
      have h2 := DFunLike.congr_fun hc2 c
      exact h1.symm.trans h2
    exact inner_congr gM (congrFun (hcomm s) y') _ _ _ _ (hvec a') (hvec b')
  -- the derivatives at time one
  have hN := flow_pairing_hasDerivAt gN V hcV y' a' b' (t := 1) one_pos
  have hM := flow_pairing_hasDerivAt gM W hcW (φ y') (mfderiv IN I φ y' a')
    (mfderiv IN I φ y' b') (t := 1) one_pos
  have hN' : HasDerivAt (fun s ↦ gN.inner ((ΦV s : N → N) y')
      (mfderiv IN IN (ΦV s : N → N) y' a') (mfderiv IN IN (ΦV s : N → N) y' b'))
      (lieDerivMetric gN V ((ΦV 1 : N → N) y') (mfderiv IN IN (ΦV 1 : N → N) y' a')
        (mfderiv IN IN (ΦV 1 : N → N) y' b')) 1 := hN
  rw [hfeq] at hN'
  have hval := hN'.unique hM
  -- back to `y`, `a`, `b`
  have hL : lieDerivMetric gN V ((ΦV 1 : N → N) y') (mfderiv IN IN (ΦV 1 : N → N) y' a')
      (mfderiv IN IN (ΦV 1 : N → N) y' b') = lieDerivMetric gN V y a b :=
    lie_congr gN V hy _ _ _ _ (hinv a) (hinv b)
  have hpt : (ΦW 1 : M → M) (φ y') = φ y := by
    rw [← hy]
    exact (congrFun (hcomm 1) y').symm
  have hc1 := mfderiv_comp (I := IN) (I' := IN) (I'' := I) y' (hφd _)
    (((ΦV 1).contMDiff y').mdifferentiableAt (by simp))
  have hc2 := mfderiv_comp (I := IN) (I' := I) (I'' := I) y'
    (((ΦW 1).contMDiff (φ y')).mdifferentiableAt (by simp)) (hφd y')
  rw [hcomm 1] at hc1
  have hvecR : ∀ c : TangentSpace IN y,
      (mfderiv I I (ΦW 1 : M → M) (φ y') (mfderiv IN I φ y' (mfderiv IN IN ((ΦV 1).symm : N → N) y c))
        : E) = (mfderiv IN I φ y c : E) := by
    intro c
    have h1 := DFunLike.congr_fun hc1 (mfderiv IN IN ((ΦV 1).symm : N → N) y c)
    have h2 := DFunLike.congr_fun hc2 (mfderiv IN IN ((ΦV 1).symm : N → N) y c)
    have h3 : (mfderiv IN I φ ((ΦV 1 : N → N) y') (mfderiv IN IN (ΦV 1 : N → N) y'
        (mfderiv IN IN ((ΦV 1).symm : N → N) y c)) : E) = (mfderiv IN I φ y c : E) := by
      rw [hinv c]
      have hkey : ∀ z : N, z = y → (mfderiv IN I φ z c : E) = (mfderiv IN I φ y c : E) := by
        intro z hz
        subst hz
        rfl
      exact hkey _ hy
    calc _ = _ := h2.symm
      _ = _ := h1
      _ = _ := h3
  have hR : lieDerivMetric gM W ((ΦW 1 : M → M) (φ y'))
      (mfderiv I I (ΦW 1 : M → M) (φ y') (mfderiv IN I φ y' a'))
      (mfderiv I I (ΦW 1 : M → M) (φ y') (mfderiv IN I φ y' b')) =
      lieDerivMetric gM W (φ y) (mfderiv IN I φ y a) (mfderiv IN I φ y b) :=
    lie_congr gM W hpt _ _ _ _ (hvecR a) (hvecR b)
  rw [← hL, hval, hR]

end BryantVerification.LevelLift
