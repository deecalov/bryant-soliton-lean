import BryantSymmetry.TensorAlongMap
import BryantSymmetry.TensorAlongCurve
import BryantSymmetry.LevelGauss
import DifferentialGeometry.Geometry.Comparison.Variation.Curve.PrescribedTangentInOpenSet

/-!
# The covariant derivative of a pulled-back tensor field

Let `ι : N → M` be a smooth map between Riemannian manifolds `(N, g_N)`, `(M, g_M)` and let
`B = ∇dι` be its second fundamental form (library `secondFundamentalFormAmbientAt`, in charts
`D²ι(u, v) + Γ^M(dι u, dι v) - dι Γ^N(u, v)`).

* The Gauss formula for vector fields along a curve (`covDerivAlong_map`): for a curve `γ` in `N`
  and a vector field `V` along `γ`,
  `D^M_t (dι V) = dι (D^N_t V) + B(γ', V)`.
  The library has the case `V = γ'`.
* The chain rule for the pullback of tensor fields (`metricNabla0S_pullback`): for a smooth
  `(0, k)` tensor field `S` on `M`,
  `∇^N (ι^* S)(u, v_1, …, v_k) = (∇^M S)(dι u, dι v_1, …, dι v_k) + Σ_a S(…, B(u, v_a), …)`.
  (The derivative of `S` along `ι ∘ γ` on fields `dι V_a`, computed on `N` and on `M` by the
  product rule along curves of Part 64.)
* For an isometric immersion into a level of a function `F` (`metricNabla0S_pullback_level`),
  with the accepted formula `B(u, v) = -(D²F(dι u, dι v) / |∇F|²) ∇F`:
  `∇^N (ι^* S)(u, v) = (∇^M S)(dι u, dι v) - Σ_a (D²F(dι u, dι v_a) / |∇F|²) S(…, ∇F, …)`.

This is the Gauss formula for the tensors on the levels of the soliton, the third step of the
proof of Proposition 3.1 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) in all
orders.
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
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.Geometry.Riemannian.Geodesic
open DifferentialGeometry.Geometry.Riemannian.AlongCurve
open DifferentialGeometry.Geometry.Riemannian.CovariantDerivativeAlong
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.TensorLieDeriv
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.Interpolation BryantVerification.LevelGeometry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

open private gaussDefectModelValue secondFundamentalFormAmbientAt_apply from
  DifferentialGeometry.Geometry.Submanifold.SecondFundamentalForm.Pointwise

variable {EN HN N E H M : Type*}
  [NormedAddCommGroup EN] [NormedSpace ℝ EN] [FiniteDimensional ℝ EN]
  [NeZero (Module.finrank ℝ EN)]
  [TopologicalSpace HN] {IN : ModelWithCorners ℝ EN HN} [IN.Boundaryless]
  [TopologicalSpace N] [ChartedSpace HN N] [IsManifold IN ∞ N] [T2Space N]
  [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]

omit [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [T2Space M] in
/-- At the centre of a chart the trivialisation is the identification with the model space. -/
theorem trivToE_self (x : M) (v : TangentSpace I x) :
    trivToE (I := I) x x v = tangentSpaceModelContinuousLinearEquiv (I := I) x v := by
  have h := TangentBundle.continuousLinearMapAt_trivializationAt
    (𝕜 := ℝ) (I := I) (x₀ := x) (x := x) (mem_chart_source H x)
  have h2 : (trivToE (I := I) x x : TangentSpace I x →L[ℝ] E) =
      (tangentSpaceModelContinuousLinearEquiv (I := I) x).toContinuousLinearMap := by
    rw [show (trivToE (I := I) x x : TangentSpace I x →L[ℝ] E) =
        (trivializationAt E (TangentSpace I) x).continuousLinearMapAt ℝ x from rfl, h]
    exact mfderiv_extChartAt_self (I := I) (x := x)
  rw [h2]
  rfl

omit [NeZero (Module.finrank ℝ EN)] [T2Space N] [NeZero (Module.finrank ℝ E)] [I.Boundaryless]
  [T2Space M] in
/-- **The Gauss formula for vector fields along a curve**:
`D^M_t (dι V) = dι (D^N_t V) + B(γ', V)`. -/
theorem covDerivAlong_map
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    (γ : ℝ → N) (hγ : ContMDiff 𝓘(ℝ, ℝ) IN ∞ γ) (t : ℝ)
    (V : ∀ s, TangentSpace IN (γ s))
    (hV : DifferentiableAt ℝ (chartRepAt (I := IN) γ V t) t) :
    DifferentiableAt ℝ (chartRepAt (I := I) (fun s => ι (γ s))
        (fun s => mfderiv IN I ι (γ s) (V s)) t) t ∧
      covDerivAlong (I := I) gM (fun s => ι (γ s)) (fun s => mfderiv IN I ι (γ s) (V s)) t =
        mfderiv IN I ι (γ t) (covDerivAlong (I := IN) gN γ V t) +
          secondFundamentalFormAmbientAt gN gM ι (γ t)
            ((mfderiv 𝓘(ℝ, ℝ) IN γ t : ℝ →L[ℝ] _) 1) (V t) := by
  classical
  let F : EN → E := writtenInExtChartAt IN I (γ t) ι
  let u : ℝ → EN := chartCurve (I := IN) (γ t) γ
  let rep : ℝ → EN := chartRepAt (I := IN) γ V t
  let repW : ℝ → E := chartRepAt (I := I) (fun s => ι (γ s))
    (fun s => mfderiv IN I ι (γ s) (V s)) t
  have hιd : ∀ p : N, MDifferentiableAt IN I ι p := fun p => hι.mdifferentiableAt (by simp)
  have hsrcN : ∀ᶠ s in 𝓝 t, γ s ∈ (chartAt HN (γ t)).source :=
    hγ.continuous.continuousAt.preimage_mem_nhds
      ((chartAt HN (γ t)).open_source.mem_nhds (mem_chart_source HN (γ t)))
  have hsrcM : ∀ᶠ s in 𝓝 t, ι (γ s) ∈ (chartAt H (ι (γ t))).source :=
    (hι.continuous.comp hγ.continuous).continuousAt.preimage_mem_nhds
      ((chartAt H (ι (γ t))).open_source.mem_nhds (mem_chart_source H (ι (γ t))))
  -- the representative of the image field is the derivative of `ι` in the charts
  have hrepW : repW =ᶠ[𝓝 t] fun s => fderiv ℝ F (u s) (rep s) := by
    filter_upwards [hsrcN, hsrcM] with s hs hsM
    have hb : γ s ∈ (trivializationAt EN (TangentSpace IN) (γ t)).baseSet := by
      simpa only [TangentBundle.trivializationAt_baseSet] using hs
    have hVs : trivFromE (I := IN) (γ t) (γ s) (rep s) = V s :=
      trivFromE_trivToE (I := IN) (γ t) hb (V s)
    have h := trivToE_mfderiv_trivFromE (f := ι) (γ t) (γ s) (ι (γ t)) hs hsM (hιd (γ s)) (rep s)
    rw [hVs] at h
    exact h
  -- regularity in the charts
  have hF2 : ContDiffAt ℝ 2 F (u t) := by
    have hchart := (contMDiffAt_iff.mp (hι.contMDiffAt (x := γ t))).2
    rw [ModelWithCorners.Boundaryless.range_eq_univ, contDiffWithinAt_univ] at hchart
    exact hchart.of_le (by decide : (2 : WithTop ℕ∞) ≤ ∞)
  have hu : DifferentiableAt ℝ u t :=
    (CovariantDerivativeAlong.contDiffAt_chartCurve (I := IN) (n := ∞) hγ t).differentiableAt
      (by simp)
  have hdF : DifferentiableAt ℝ (fderiv ℝ F) (u t) :=
    (hF2.fderiv_right (m := 1) (by norm_num)).differentiableAt (by norm_num)
  have h1 : HasDerivAt (fun s => fderiv ℝ F (u s))
      (fderiv ℝ (fderiv ℝ F) (u t) (deriv u t)) t :=
    hdF.hasFDerivAt.comp_hasDerivAt t hu.hasDerivAt
  have hd : HasDerivAt (fun s => fderiv ℝ F (u s) (rep s))
      (fderiv ℝ (fderiv ℝ F) (u t) (deriv u t) (rep t) + fderiv ℝ F (u t) (deriv rep t)) t :=
    h1.clm_apply hV.hasDerivAt
  have hrepWd : HasDerivAt repW
      (fderiv ℝ (fderiv ℝ F) (u t) (deriv u t) (rep t) + fderiv ℝ F (u t) (deriv rep t)) t :=
    hd.congr_of_eventuallyEq hrepW
  refine ⟨hrepWd.differentiableAt, ?_⟩
  -- the chart curve of the image
  have hcurve : chartCurve (I := I) (ι (γ t)) (fun s => ι (γ s)) =ᶠ[𝓝 t] F ∘ u := by
    filter_upwards [hsrcN] with s hs
    have hs' : γ s ∈ (extChartAt IN (γ t)).source := by simpa using hs
    change extChartAt I (ι (γ t)) (ι (γ s)) =
      extChartAt I (ι (γ t)) (ι ((extChartAt IN (γ t)).symm (extChartAt IN (γ t) (γ s))))
    rw [(extChartAt IN (γ t)).left_inv hs']
  have hFd : HasFDerivAt F (fderiv ℝ F (u t)) (u t) :=
    (hF2.differentiableAt (by norm_num)).hasFDerivAt
  have hcurved : deriv (chartCurve (I := I) (ι (γ t)) (fun s => ι (γ s))) t =
      fderiv ℝ F (u t) (deriv u t) := by
    rw [hcurve.deriv_eq]
    exact (hFd.comp_hasDerivAt t hu.hasDerivAt).deriv
  -- model coordinates at the centres
  have hb0 : γ t ∈ (trivializationAt EN (TangentSpace IN) (γ t)).baseSet :=
    FiberBundle.mem_baseSet_trivializationAt' (γ t)
  have hvel : tangentSpaceModelContinuousLinearEquiv (I := IN) (γ t)
      ((mfderiv 𝓘(ℝ, ℝ) IN γ t : ℝ →L[ℝ] _) 1) = deriv u t := by
    have h := MFDerivAlongCurve.chartCoord_mfderiv_along_curve_eq_fderiv (I := IN) hγ (γ t)
      (mem_chart_source HN (γ t))
    rw [fderiv_apply_one_eq_deriv] at h
    exact (trivToE_self (I := IN) (γ t) _).symm.trans h
  have hrep0 : tangentSpaceModelContinuousLinearEquiv (I := IN) (γ t) (V t) = rep t :=
    (trivToE_self (I := IN) (γ t) (V t)).symm
  have hdι : ∀ w : TangentSpace IN (γ t),
      trivToE (I := I) (ι (γ t)) (ι (γ t)) (mfderiv IN I ι (γ t) w) =
        fderiv ℝ F (u t) (trivToE (I := IN) (γ t) (γ t) w) := by
    intro w
    have h := trivToE_mfderiv_trivFromE (f := ι) (γ t) (γ t) (ι (γ t))
      (mem_chart_source HN (γ t)) (mem_chart_source H (ι (γ t))) (hιd (γ t))
      (trivToE (I := IN) (γ t) (γ t) w)
    rw [trivFromE_trivToE (I := IN) (γ t) hb0 w] at h
    exact h
  have hL : trivToE (I := I) (ι (γ t)) (ι (γ t))
      (covDerivAlong (I := I) gM (fun s => ι (γ s))
        (fun s => mfderiv IN I ι (γ s) (V s)) t) =
      (fderiv ℝ (fderiv ℝ F) (u t) (deriv u t) (rep t) + fderiv ℝ F (u t) (deriv rep t)) +
        chartChristoffelContraction (I := I) gM (ι (γ t)) (fderiv ℝ F (u t) (deriv u t))
          (fderiv ℝ F (u t) (rep t)) (extChartAt I (ι (γ t)) (ι (γ t))) := by
    have h := covDerivAlong_chartCoord (I := I) gM (fun s => ι (γ s))
      (fun s => mfderiv IN I ι (γ s) (V s)) t
    refine h.trans ?_
    change deriv repW t + chartChristoffelContraction (I := I) gM (ι (γ t))
      (deriv (chartCurve (I := I) (ι (γ t)) (fun s => ι (γ s))) t) (repW t)
      (extChartAt I (ι (γ t)) (ι (γ t))) = _
    rw [hrepWd.deriv, hcurved, hrepW.eq_of_nhds]
  have hNc : trivToE (I := IN) (γ t) (γ t) (covDerivAlong (I := IN) gN γ V t) =
      deriv rep t + chartChristoffelContraction (I := IN) gN (γ t) (deriv u t) (rep t)
        (extChartAt IN (γ t) (γ t)) :=
    covDerivAlong_chartCoord (I := IN) gN γ V t
  have hB : trivToE (I := I) (ι (γ t)) (ι (γ t))
      (secondFundamentalFormAmbientAt gN gM ι (γ t)
        ((mfderiv 𝓘(ℝ, ℝ) IN γ t : ℝ →L[ℝ] _) 1) (V t)) =
      fderiv ℝ (fderiv ℝ F) (u t) (deriv u t) (rep t) +
        chartChristoffelContraction (I := I) gM (ι (γ t)) (fderiv ℝ F (u t) (deriv u t))
          (fderiv ℝ F (u t) (rep t)) (extChartAt I (ι (γ t)) (ι (γ t))) -
        fderiv ℝ F (u t) (chartChristoffelContraction (I := IN) gN (γ t) (deriv u t) (rep t)
          (extChartAt IN (γ t) (γ t))) := by
    rw [trivToE_self, secondFundamentalFormAmbientAt_apply,
      ContinuousLinearEquiv.apply_symm_apply, hvel, hrep0]
    simp only [gaussDefectModelValue]
    simp_rw [tangentLinearMapToModel_mfderiv_eq_fderiv_writtenInExtChartAt
      (I := I) (IN := IN) (hιd (γ t))]
    rfl
  have hinj : Function.Injective (trivToE (I := I) (ι (γ t)) (ι (γ t))) := by
    intro a b hab
    have hbM : ι (γ t) ∈ (trivializationAt E (TangentSpace I) (ι (γ t))).baseSet :=
      FiberBundle.mem_baseSet_trivializationAt' _
    rw [← trivFromE_trivToE (I := I) (ι (γ t)) hbM a,
      ← trivFromE_trivToE (I := I) (ι (γ t)) hbM b, hab]
  apply hinj
  rw [map_add, hdι, hNc, hB, map_add]
  refine hL.trans ?_
  abel

omit [NeZero (Module.finrank ℝ EN)] [NeZero (Module.finrank ℝ E)] in
/-- **The covariant derivative of the pullback of a tensor field**:
`∇^N (ι^* S)(u, v) = (∇^M S)(dι u, dι v) + Σ_a S(…, B(u, v_a), …)`. -/
theorem metricNabla0S_pullback
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι) {k : ℕ}
    (S : Tensor0SField (I := I) (M := M) (n := ∞) k) (y : N)
    (u : TangentSpace IN y) (v : Fin k → TangentSpace IN y) :
    metricNabla0S gN (pullbackTensorField ι hι S) y (Fin.cons u v) =
      metricNabla0S gM S (ι y) (Fin.cons (mfderiv IN I ι y u) (fun a => mfderiv IN I ι y (v a))) +
        ∑ a, S (ι y) (Function.update (fun b => mfderiv IN I ι y (v b)) a
          (secondFundamentalFormAmbientAt gN gM ι y u (v a))) := by
  classical
  obtain ⟨γ, hγ, -, hγ0, hγv⟩ :=
    Variation.exists_smooth_curve (I := IN) y u univ isOpen_univ (mem_univ y)
  subst hγ0
  let e := trivializationAt EN (TangentSpace IN) (γ 0)
  have hb0 : γ 0 ∈ e.baseSet := FiberBundle.mem_baseSet_trivializationAt' (γ 0)
  -- fields along the curve which are constant in the chart at `γ 0`
  let V : Fin k → ∀ s, TangentSpace IN (γ s) := fun a s =>
    tangentConstInChart (𝕜 := ℝ) (I := IN) (γ 0) (e.continuousLinearMapAt ℝ (γ 0) (v a)) (γ s)
  have hV0 : ∀ a, V a 0 = v a := fun a => e.symmL_continuousLinearMapAt hb0 (v a)
  have hVd : ∀ a, DifferentiableAt ℝ (chartRepAt (I := IN) γ (V a) 0) 0 := fun a =>
    (differentiableAt_const _).congr_of_eventuallyEq
      (chartRep_frame_eventually (I := IN) γ 0 hγ.continuous.continuousAt _)
  have hGC := fun a => covDerivAlong_map gN gM hι γ hγ 0 (V a) (hVd a)
  have hN := tensor_hasDerivAt_along gN (pullbackTensorField ι hι S) γ 0
    (hγ.contMDiffAt.of_le (by decide)) V hVd
  have hM := tensor_hasDerivAt_along gM S (fun s => ι (γ s)) 0
    ((hι.comp hγ).contMDiffAt.of_le (by decide))
    (fun a s => mfderiv IN I ι (γ s) (V a s)) (fun a => (hGC a).1)
  have hfun : (fun s => (pullbackTensorField ι hι S) (γ s) (fun a => V a s)) =
      fun s => S (ι (γ s)) (fun a => mfderiv IN I ι (γ s) (V a s)) :=
    funext fun s => pullbackTensorField_apply ι hι S (γ s) _
  rw [hfun] at hN
  have heq := hN.unique hM
  have hvel : mfderiv 𝓘(ℝ, ℝ) I (fun s => ι (γ s)) 0 (1 : ℝ) =
      mfderiv IN I ι (γ 0) (mfderiv 𝓘(ℝ, ℝ) IN γ 0 1) := by
    have h := mfderiv_comp (I := 𝓘(ℝ, ℝ)) (I' := IN) (I'' := I) 0
      (hι.mdifferentiable (by simp) (γ 0)) (hγ.mdifferentiable (by simp) 0)
    rw [show (fun s => ι (γ s)) = ι ∘ γ from rfl, h]
    rfl
  -- the terms of the pullback are those of the ambient tensor
  have hterm : ∀ a, (pullbackTensorField ι hι S) (γ 0)
      (Function.update (fun b => V b 0) a (covDerivAlong (I := IN) gN γ (V a) 0)) =
      S (ι (γ 0)) (Function.update (fun b => mfderiv IN I ι (γ 0) (V b 0)) a
        (mfderiv IN I ι (γ 0) (covDerivAlong (I := IN) gN γ (V a) 0))) := by
    intro a
    rw [pullbackTensorField_apply]
    apply congrArg (fun sl => S (ι (γ 0)) sl)
    funext j
    by_cases hj : j = a
    · subst hj
      simp only [Function.update_self]
    · simp only [Function.update_of_ne hj]
  have hsplit : ∀ a, S (ι (γ 0)) (Function.update (fun b => mfderiv IN I ι (γ 0) (V b 0)) a
      (covDerivAlong (I := I) gM (fun s => ι (γ s))
        (fun s => mfderiv IN I ι (γ s) (V a s)) 0)) =
      S (ι (γ 0)) (Function.update (fun b => mfderiv IN I ι (γ 0) (V b 0)) a
        (mfderiv IN I ι (γ 0) (covDerivAlong (I := IN) gN γ (V a) 0))) +
      S (ι (γ 0)) (Function.update (fun b => mfderiv IN I ι (γ 0) (V b 0)) a
        (secondFundamentalFormAmbientAt gN gM ι (γ 0)
          ((mfderiv 𝓘(ℝ, ℝ) IN γ 0 : ℝ →L[ℝ] _) 1) (V a 0))) := by
    intro a
    rw [(hGC a).2]
    exact Tensor0SSpace.map_update_add (S (ι (γ 0))) _ a _ _
  rw [Finset.sum_congr rfl (fun a _ => hterm a)] at heq
  have heq2 : metricNabla0S gM S (ι (γ 0))
        (Fin.cons (mfderiv 𝓘(ℝ, ℝ) I (fun s => ι (γ s)) 0 (1 : ℝ))
          (fun a => mfderiv IN I ι (γ 0) (V a 0))) +
      ∑ a, S (ι (γ 0)) (Function.update (fun b => mfderiv IN I ι (γ 0) (V b 0)) a
        (covDerivAlong (I := I) gM (fun s => ι (γ s))
          (fun s => mfderiv IN I ι (γ s) (V a s)) 0)) =
      metricNabla0S gM S (ι (γ 0))
        (Fin.cons (mfderiv 𝓘(ℝ, ℝ) I (fun s => ι (γ s)) 0 (1 : ℝ))
          (fun a => mfderiv IN I ι (γ 0) (V a 0))) +
      (∑ a, S (ι (γ 0)) (Function.update (fun b => mfderiv IN I ι (γ 0) (V b 0)) a
        (mfderiv IN I ι (γ 0) (covDerivAlong (I := IN) gN γ (V a) 0))) +
      ∑ a, S (ι (γ 0)) (Function.update (fun b => mfderiv IN I ι (γ 0) (V b 0)) a
        (secondFundamentalFormAmbientAt gN gM ι (γ 0)
          ((mfderiv 𝓘(ℝ, ℝ) IN γ 0 : ℝ →L[ℝ] _) 1) (V a 0)))) := by
    rw [← Finset.sum_add_distrib]
    exact congrArg _ (Finset.sum_congr rfl (fun a _ => hsplit a))
  have hfin := heq.trans heq2
  rw [hvel, hγv] at hfin
  simp only [hV0] at hfin
  linarith

/-- **The Gauss formula for the tensors on a level**: for an isometric immersion `ι` into a level
of `F`,
`∇^N (ι^* S)(u, v) = (∇^M S)(dι u, dι v) - Σ_a (D²F(dι u, dι v_a) / |∇F|²) S(…, ∇F, …)`. -/
theorem metricNabla0S_pullback_level
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    (hmetric : ∀ y : N, ∀ u v : TangentSpace IN y,
      gM.inner (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y v) = gN.inner y u v)
    {F : M → ℝ} (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    {c : ℝ} (hlevel : ∀ z : N, F (ι z) = c) (y : N)
    (hgrad : gradFun gM F (ι y) ≠ 0)
    (hker : ∀ z : TangentSpace I (ι y), mfderiv I 𝓘(ℝ, ℝ) F (ι y) z = 0 →
      ∃ w : TangentSpace IN y, mfderiv IN I ι y w = z)
    {k : ℕ} (S : Tensor0SField (I := I) (M := M) (n := ∞) k)
    (u : TangentSpace IN y) (v : Fin k → TangentSpace IN y) :
    metricNabla0S gN (pullbackTensorField ι hι S) y (Fin.cons u v) =
      metricNabla0S gM S (ι y) (Fin.cons (mfderiv IN I ι y u) (fun a => mfderiv IN I ι y (v a))) -
        ∑ a, hessFun gM F (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y (v a)) /
            gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)) *
          S (ι y) (Function.update (fun b => mfderiv IN I ι y (v b)) a (gradFun gM F (ι y))) := by
  rw [metricNabla0S_pullback gN gM hι S y u v, sub_eq_add_neg, ← Finset.sum_neg_distrib]
  refine congrArg _ (Finset.sum_congr rfl fun a _ => ?_)
  rw [level_secondFundamentalForm_formula gN gM hι hmetric hF hlevel y hgrad hker u (v a),
    Tensor0SSpace.map_update_smul, smul_eq_mul]
  ring

end BryantVerification.TensorPullback
