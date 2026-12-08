import BryantSymmetry.EvolvingFamilyBounds
import BryantSymmetry.TensorAlongMap
import DifferentialGeometry.Geometry.Metric.Convergence.CovariantDerivative.TimeRegularity
import DifferentialGeometry.Geometry.Metric.Convergence.CovariantDerivative.Norm.Parameter

/-!
# Smooth families of metrics: the derivative in the parameter and the continuity of the norms

Let `γ_s` be a family of Riemannian metrics which is jointly smooth in the parameter and the point
(on smooth vector fields) for the parameters in a set `T`.

* The derivative in the parameter is a smooth tensor field
  (`exists_derivField_of_smooth_family`): there are `(0, 2)` tensor fields `B_t` with
  `∂_s γ_s(v, w) = B_t(v, w)` at `s = t ∈ T`.  (Pointwise the tensors are differentiable in the
  parameter, and the derivative in the parameter of a jointly smooth function is smooth in the
  point, `contMDiffAt_deriv_of_joint`.)
* For `T` open, every reference metric and every order the derivative in the parameter commutes
  with the covariant derivatives (`hasDerivAt_metricCovDeriv_of_smooth_family`):
  `∂_s (∇_ref^a γ_s)(x)(v) = (∇_ref^a B_t)(x)(v)` at `s = t` (library
  `covDerivOfField_eval_hasDerivWithinAt`, `covDerivOfField_swapRegularity`).
* The reference norms `|∇_ref^a (γ_s - g₀)|_ref (x)` are jointly continuous in `(s, x)` on
  `T × N` (`metricDerivNorm_joint_continuousOn_of_smooth_family`, from the library theorem in
  charts `tensor02CovDerivNormWith_joint_continuousOn`).

Together (`evolving_data_of_smooth_family`): a jointly smooth family has the first two hypotheses
of the bootstrap of Parts 79-80.
-/

set_option autoImplicit false
noncomputable section
open Set Bundle Manifold Filter DifferentialGeometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Tensor.Coordinates BryantVerification.TensorPullback
open scoped Manifold ContDiff BigOperators Topology

namespace BryantVerification.MetricLimit

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E] [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N] [T2Space N] [SigmaCompactSpace N]
  [IsManifold I 1 N] [IsManifold I 2 N]

omit [SigmaCompactSpace N] in
/-- **The derivative in the parameter commutes with the reference covariant derivatives** of a
jointly smooth family of metrics. -/
theorem hasDerivAt_metricCovDeriv_of_smooth_family
    (γ : ℝ → SmoothRiemannianMetric I N) (B : ℝ → Tensor0SField (I := I) (M := N) ∞ 2)
    {T : Set ℝ} (hT : IsOpen T)
    (hbase : ∀ t ∈ T, ∀ x : N, ∀ v : Fin 2 → TangentSpace I x,
      HasDerivAt (fun r : ℝ => (metricTensorField (γ r)) x v) ((B t) x v) t)
    (hsmooth : ∀ V : Fin 2 → ContMDiffSection I E ∞ (TangentSpace I : N → Type _),
      ∀ t ∈ T, ∀ x : N,
      ContMDiffAt (𝓘(ℝ, ℝ).prod I) 𝓘(ℝ, ℝ) ∞
        (fun q : ℝ × N => (metricTensorField (γ q.1)) q.2 (fun a : Fin 2 => V a q.2)) (t, x))
    (gRef : SmoothRiemannianMetric I N) (a : ℕ) (x : N) {s : ℝ} (hs : s ∈ T)
    (v : Fin (a + 2) → TangentSpace I x) :
    HasDerivAt (fun r : ℝ => metricCovDeriv (I := I) (γ r) gRef a x v)
      ((covDerivOfField (I := I) gRef (B s) a) x v) s := by
  have hbaseW : ∀ t ∈ T, ∀ y : N, ∀ w : Fin 2 → TangentSpace I y,
      HasDerivWithinAt (fun r : ℝ => (metricTensorField (γ r)) y w) ((B t) y w) T t :=
    fun t ht y w => (hbase t ht y w).hasDerivWithinAt
  have hswap := covDerivOfField_swapRegularity (I := I) gRef
    (fun r => metricTensorField (γ r)) B T T subset_rfl (fun {t} ht => hT.mem_nhds ht) a hbaseW
    (fun p _ V t ht y => (covDerivOfField_eval_contMDiffAt (I := I) gRef
      (fun r => metricTensorField (γ r)) (fun W => hsmooth W t ht y) p V).of_le (by decide))
    (fun p _ V r _ y => covDerivOfField_eval_mdiffAt (I := I) gRef (metricTensorField (γ r)) p V y)
    (fun p _ V t _ y => covDerivOfField_eval_mdiffAt (I := I) gRef (B t) p V y)
  have h := covDerivOfField_eval_hasDerivWithinAt (I := I) gRef
    (fun r => metricTensorField (γ r)) B T T a hbaseW hswap a le_rfl s hs x v
  exact h.hasDerivAt (hT.mem_nhds hs)

omit [FiniteDimensional ℝ E] [CompleteSpace E] [I.Boundaryless] [IsManifold I ∞ N] [T2Space N]
  [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- **The derivative in the parameter of a jointly smooth function is smooth in the point.** -/
theorem contMDiffAt_deriv_of_joint {F : ℝ × N → ℝ} {t : ℝ} {x₀ : N}
    (hF : ContMDiffAt (𝓘(ℝ, ℝ).prod I) 𝓘(ℝ, ℝ) ∞ F (t, x₀)) :
    ContMDiffAt I 𝓘(ℝ, ℝ) ∞ (fun x : N => deriv (fun r : ℝ => F (r, x)) t) x₀ := by
  have hsw : ContMDiffAt (I.prod 𝓘(ℝ, ℝ)) 𝓘(ℝ, ℝ) ∞
      (Function.uncurry (fun (x : N) (r : ℝ) => F (r, x))) (x₀, t) := by
    have hswap : ContMDiffAt (I.prod 𝓘(ℝ, ℝ)) (𝓘(ℝ, ℝ).prod I) ∞
        (fun p : N × ℝ => (p.2, p.1)) (x₀, t) :=
      contMDiffAt_snd.prodMk contMDiffAt_fst
    exact hF.comp (x₀, t) hswap
  have h := ContMDiffAt.mfderiv (fun (x : N) (r : ℝ) => F (r, x)) (fun _ : N => t) hsw
    contMDiffAt_const (m := ∞) le_rfl
  have e := inTangentCoordinates_model_space (I := 𝓘(ℝ, ℝ)) (I' := 𝓘(ℝ, ℝ)) (fun _ : N => t)
    (fun x : N => F (t, x))
    (fun x : N => (mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) (fun r : ℝ => F (r, x)) t : ℝ →L[ℝ] ℝ)) x₀
  have h' := (congrArg (fun φ => ContMDiffAt I 𝓘(ℝ, ℝ →L[ℝ] ℝ) ∞ φ x₀) e).mp h
  have h1 := (ContinuousLinearMap.apply ℝ ℝ (1 : ℝ)).contMDiff.contMDiffAt.comp x₀ h'
  refine h1.congr_of_eventuallyEq (Eventually.of_forall fun x => ?_)
  have hm : mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) (fun r : ℝ => F (r, x)) t =
      fderiv ℝ (fun r : ℝ => F (r, x)) t := mfderiv_eq_fderiv
  change deriv (fun r : ℝ => F (r, x)) t =
    (mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) (fun r : ℝ => F (r, x)) t) (1 : ℝ)
  rw [hm]
  rfl

omit [CompleteSpace E] [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- The tensors of a jointly smooth family of metrics at a point are differentiable in the
parameter. -/
theorem differentiableAt_toModel_of_smooth_family (γ : ℝ → SmoothRiemannianMetric I N)
    {t : ℝ} (x : N)
    (hsm : ∀ V : Fin 2 → ContMDiffSection I E ∞ (TangentSpace I : N → Type _),
      ContMDiffAt (𝓘(ℝ, ℝ).prod I) 𝓘(ℝ, ℝ) ∞
        (fun q : ℝ × N => (metricTensorField (γ q.1)) q.2 (fun a : Fin 2 => V a q.2)) (t, x)) :
    DifferentiableAt ℝ
      (fun r : ℝ => Tensor0SSpace.toModel ((metricTensorField (γ r)) x)) t := by
  have hcomp : ∀ σ : Fin 2 → Fin (Module.finrank ℝ E), DifferentiableAt ℝ
      (fun r : ℝ => eval0SCLE (E := E) 2
        (Tensor0SSpace.toModel ((metricTensorField (γ r)) x)) σ) t := by
    intro σ
    choose V hV using fun j : Fin 2 =>
      ContMDiffSection.exists_eq_at (I := I) (F := E) (V := TangentSpace I) (n := (⊤ : ℕ∞)) x
        ((tangentSpaceModelContinuousLinearEquiv (I := I) x).symm (chartModelBasis E (σ j)))
    have h2 : ContMDiffAt 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) ∞
        (fun r : ℝ => (metricTensorField (γ r)) x (fun a : Fin 2 => V a x)) t :=
      (hsm V).comp t (contMDiffAt_id.prodMk contMDiffAt_const)
    have h3 := (h2.mdifferentiableAt (by simp)).differentiableAt
    refine h3.congr_of_eventuallyEq (Eventually.of_forall fun r => ?_)
    change eval0SCLE (E := E) 2 (Tensor0SSpace.toModel ((metricTensorField (γ r)) x)) σ =
      (metricTensorField (γ r)) x (fun a : Fin 2 => V a x)
    rw [eval0SCLE_apply, Tensor0SSpace.toModel_apply_model_vector]
    apply congrArg (fun sl => (metricTensorField (γ r)) x sl)
    funext j
    exact (hV j).symm
  have hpi : DifferentiableAt ℝ (fun r : ℝ => eval0SCLE (E := E) 2
      (Tensor0SSpace.toModel ((metricTensorField (γ r)) x))) t :=
    differentiableAt_pi.mpr hcomp
  have hres := (eval0SCLE (E := E) 2).symm.differentiableAt.comp t hpi
  simpa only [Function.comp_def, ContinuousLinearEquiv.symm_apply_apply] using hres

omit [CompleteSpace E] [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- **The derivative in the parameter of a jointly smooth family of metrics is a smooth tensor
field.** -/
theorem exists_derivField_of_smooth_family (γ : ℝ → SmoothRiemannianMetric I N) {T : Set ℝ}
    (hsmooth : ∀ V : Fin 2 → ContMDiffSection I E ∞ (TangentSpace I : N → Type _),
      ∀ t ∈ T, ∀ x : N,
      ContMDiffAt (𝓘(ℝ, ℝ).prod I) 𝓘(ℝ, ℝ) ∞
        (fun q : ℝ × N => (metricTensorField (γ q.1)) q.2 (fun a : Fin 2 => V a q.2)) (t, x)) :
    ∃ B : ℝ → Tensor0SField (I := I) (M := N) ∞ 2,
      ∀ t ∈ T, ∀ x : N, ∀ v : Fin 2 → TangentSpace I x,
        HasDerivAt (fun r : ℝ => (metricTensorField (γ r)) x v) ((B t) x v) t := by
  classical
  let B₀ : ℝ → (x : N) → Tensor0SSpace 2 I x := fun t x =>
    Tensor0SSpace.ofModel (I := I) (x := x)
      (deriv (fun r : ℝ => Tensor0SSpace.toModel ((metricTensorField (γ r)) x)) t)
  have hB₀ : ∀ t ∈ T, ∀ x : N, ∀ v : Fin 2 → TangentSpace I x,
      HasDerivAt (fun r : ℝ => (metricTensorField (γ r)) x v) ((B₀ t x) v) t := by
    intro t ht x v
    have hd := (differentiableAt_toModel_of_smooth_family γ x
      (fun V => hsmooth V t ht x)).hasDerivAt
    have hL := (ContinuousMultilinearMap.apply ℝ (fun _ : Fin 2 => E) ℝ
      (fun i => tangentSpaceModelContinuousLinearEquiv (I := I) x (v i))).hasFDerivAt.comp_hasDerivAt
        t hd
    exact hL.congr_of_eventuallyEq (Eventually.of_forall fun r => rfl)
  have hsm : ∀ t ∈ T, ∀ V : Fin 2 → ContMDiffSection I E ∞ (TangentSpace I : N → Type _),
      ∀ x₀ : N, ContMDiffAt I 𝓘(ℝ, ℝ) ∞ (fun x : N => B₀ t x (fun j => V j x)) x₀ := by
    intro t ht V x₀
    refine (contMDiffAt_deriv_of_joint (hsmooth V t ht x₀)).congr_of_eventuallyEq
      (Eventually.of_forall fun x => ?_)
    exact ((hB₀ t ht x (fun j => V j x)).deriv).symm
  let B : ℝ → Tensor0SField (I := I) (M := N) ∞ 2 := fun t =>
    if ht : t ∈ T then tensorFieldOfEval (B₀ t) (hsm t ht) else 0
  refine ⟨B, fun t ht x v => ?_⟩
  have hBt : B t = tensorFieldOfEval (B₀ t) (hsm t ht) := dif_pos ht
  rw [hBt]
  exact hB₀ t ht x v

omit [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- **The reference norms of a jointly smooth family of `(0, 2)` tensor fields are jointly
continuous.** -/
theorem tensor02_joint_continuousOn_of_smooth (R : SmoothRiemannianMetric I N)
    (A : ℝ → Tensor0SField (I := I) (M := N) ∞ 2) {S : Set ℝ}
    (hA : ∀ V : Fin 2 → ContMDiffSection I E ∞ (TangentSpace I : N → Type _),
      ∀ t ∈ S, ∀ x : N,
      ContMDiffAt (𝓘(ℝ, ℝ).prod I) 𝓘(ℝ, ℝ) ∞
        (fun q : ℝ × N => (A q.1) q.2 (fun a : Fin 2 => V a q.2)) (t, x)) (r : ℕ) :
    ContinuousOn (fun q : ℝ × N => tensor02CovDerivNormWith r (A q.1) R R q.2)
      (S ×ˢ (univ : Set N)) := by
  classical
  refine tensor02CovDerivNormWith_joint_continuousOn (I := I) R A (S := S) (U := univ)
    (fun x _ => ?_) r
  let eTan := trivializationAt E (TangentSpace I : N → Type _) x
  have hx : x ∈ eTan.baseSet := mem_baseSet_trivializationAt E (TangentSpace I) x
  have hframe := eTan.isLocalFrameOn_localFrame_baseSet I (∞ : WithTop ℕ∞) (chartModelBasis E)
  obtain ⟨W, hW⟩ := hframe.exists_contMDiffSection_eqOn_nhd eTan.open_baseSet hx
  obtain ⟨U₀, hU₀sub, hU₀open, hxU₀⟩ := mem_nhds_iff.mp
    (Filter.inter_mem hW (eTan.open_baseSet.mem_nhds hx))
  have hVopen : IsOpen ((extChartAt I x).target ∩ (extChartAt I x).symm ⁻¹' U₀) :=
    (continuousOn_extChartAt_symm x).isOpen_inter_preimage (isOpen_extChartAt_target x) hU₀open
  refine ⟨(extChartAt I x).target ∩ (extChartAt I x).symm ⁻¹' U₀, hVopen,
    ⟨mem_extChartAt_target x, ?_⟩, inter_subset_left, fun slots => ?_⟩
  · change (extChartAt I x).symm (extChartAt I x x) ∈ U₀
    rw [(extChartAt I x).left_inv (mem_extChartAt_source x)]
    exact hxU₀
  · intro q hq
    have hF := hA (fun j => W (slots j)) q.1 hq.1 ((extChartAt I x).symm q.2)
    have hψ : ContMDiffAt 𝓘(ℝ, ℝ × E) (𝓘(ℝ, ℝ).prod I) ∞
        (fun z : ℝ × E => (z.1, (extChartAt I x).symm z.2)) q := by
      refine ContMDiffAt.prodMk (ContinuousLinearMap.fst ℝ ℝ E).contMDiff.contMDiffAt ?_
      have hs : ContMDiffAt 𝓘(ℝ, E) I ∞ (extChartAt I x).symm q.2 :=
        (contMDiffOn_extChartAt_symm x).contMDiffAt
          ((isOpen_extChartAt_target x).mem_nhds hq.2.1)
      exact hs.comp q (ContinuousLinearMap.snd ℝ ℝ E).contMDiff.contMDiffAt
    have hcomp : ContMDiffAt 𝓘(ℝ, ℝ × E) 𝓘(ℝ, ℝ) ∞
        (fun z : ℝ × E => (A z.1) ((extChartAt I x).symm z.2)
          (fun j : Fin 2 => W (slots j) ((extChartAt I x).symm z.2))) q :=
      hF.comp q hψ
    have hev : (fun z : ℝ × E => A z.1 ((extChartAt I x).symm z.2)
          (fun j => chartBasisVecFiber (I := I) x (slots j) ((extChartAt I x).symm z.2)))
        =ᶠ[𝓝 q] (fun z : ℝ × E => (A z.1) ((extChartAt I x).symm z.2)
          (fun j : Fin 2 => W (slots j) ((extChartAt I x).symm z.2))) := by
      have hVn : (univ : Set ℝ) ×ˢ ((extChartAt I x).target ∩ (extChartAt I x).symm ⁻¹' U₀) ∈
          𝓝 q := (isOpen_univ.prod hVopen).mem_nhds ⟨mem_univ _, hq.2⟩
      filter_upwards [hVn] with z hz
      have hzU := hU₀sub hz.2.2
      apply congrArg (fun sl => (A z.1) ((extChartAt I x).symm z.2) sl)
      funext j
      change eTan.symmL ℝ ((extChartAt I x).symm z.2) (chartModelBasis E (slots j)) =
        W (slots j) ((extChartAt I x).symm z.2)
      rw [hzU.1 (slots j), Bundle.Trivialization.localFrame_apply_of_mem_baseSet (hx := hzU.2)]
      exact eTan.symmL_apply hzU.2 _
    exact (contMDiffAt_iff_contDiffAt.mp (hcomp.congr_of_eventuallyEq hev)).contDiffWithinAt

omit [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- **The reference norms of a jointly smooth family of metrics are jointly continuous.** -/
theorem metricDerivNorm_joint_continuousOn_of_smooth_family
    (γ : ℝ → SmoothRiemannianMetric I N) {S : Set ℝ}
    (hsmooth : ∀ V : Fin 2 → ContMDiffSection I E ∞ (TangentSpace I : N → Type _),
      ∀ t ∈ S, ∀ x : N,
      ContMDiffAt (𝓘(ℝ, ℝ).prod I) 𝓘(ℝ, ℝ) ∞
        (fun q : ℝ × N => (metricTensorField (γ q.1)) q.2 (fun a : Fin 2 => V a q.2)) (t, x))
    (g₀ gRef : SmoothRiemannianMetric I N) (a : ℕ) :
    ContinuousOn (fun q : ℝ × N => metricDerivNorm a (γ q.1) g₀ gRef q.2)
      (S ×ˢ (univ : Set N)) := by
  have h := tensor02_joint_continuousOn_of_smooth gRef
    (fun s => metricTensorField (γ s) - metricTensorField g₀) (S := S) (fun V t ht x => ?_) a
  · exact h.congr fun q _ => metricDerivNorm_eq_tensor02_sub _ _ _ _ _
  · have h1 := hsmooth V t ht x
    have h2 : ContMDiffAt (𝓘(ℝ, ℝ).prod I) 𝓘(ℝ, ℝ) ∞
        (fun q : ℝ × N => (metricTensorField g₀) q.2 (fun a : Fin 2 => V a q.2)) (t, x) :=
      (tensor0SField_eval_smooth_slots_contMDiffAt (metricTensorField g₀) V x).comp (t, x)
        contMDiffAt_snd
    refine (h1.sub h2).congr_of_eventuallyEq (Eventually.of_forall fun q => ?_)
    exact Tensor0SSpace.sub_apply 2 q.2 _ _ _

omit [SigmaCompactSpace N] in
/-- **A jointly smooth family of metrics has the first two hypotheses of the bootstrap**: a
derivative field `h_s` with `∂_s ∇_ref^a γ_s = ∇_ref^a h_s` for every reference metric and order,
and jointly continuous reference norms. -/
theorem evolving_data_of_smooth_family (γ : ℝ → SmoothRiemannianMetric I N) {T : Set ℝ}
    (hT : IsOpen T)
    (hsmooth : ∀ V : Fin 2 → ContMDiffSection I E ∞ (TangentSpace I : N → Type _),
      ∀ t ∈ T, ∀ x : N,
      ContMDiffAt (𝓘(ℝ, ℝ).prod I) 𝓘(ℝ, ℝ) ∞
        (fun q : ℝ × N => (metricTensorField (γ q.1)) q.2 (fun a : Fin 2 => V a q.2)) (t, x)) :
    ∃ h : ℝ → Tensor0SField (I := I) (M := N) ∞ 2,
      (∀ t ∈ T, ∀ x : N, ∀ v : Fin 2 → TangentSpace I x,
        HasDerivAt (fun r : ℝ => (metricTensorField (γ r)) x v) ((h t) x v) t) ∧
      (∀ (gRef : SmoothRiemannianMetric I N) (a : ℕ) (x : N) (s : ℝ), s ∈ T →
        ∀ v : Fin (a + 2) → TangentSpace I x,
          HasDerivAt (fun r : ℝ => metricCovDeriv (I := I) (γ r) gRef a x v)
            ((covDerivOfField (I := I) gRef (h s) a) x v) s) ∧
      ∀ (g₀ gRef : SmoothRiemannianMetric I N) (a : ℕ),
        ContinuousOn (fun q : ℝ × N => metricDerivNorm a (γ q.1) g₀ gRef q.2)
          (T ×ˢ (univ : Set N)) := by
  obtain ⟨h, hh⟩ := exists_derivField_of_smooth_family γ hsmooth
  exact ⟨h, hh,
    fun gRef a x s hs v =>
      hasDerivAt_metricCovDeriv_of_smooth_family γ h hT hh hsmooth gRef a x hs v,
    fun g₀ gRef a => metricDerivNorm_joint_continuousOn_of_smooth_family γ hsmooth g₀ gRef a⟩

end BryantVerification.MetricLimit