import BryantSymmetry.TensorChartNabla
import BryantSymmetry.TensorJetOperator
import BryantSymmetry.LocalMetricInverse
import BryantSymmetry.LocalConnectionRegularity
import BryantSymmetry.TensorDriftIntrinsic

/-! The rough Laplacian of a covariant two-tensor field in a chart.

`chartMatrix α A y` is the matrix of the components `A(∂_i, ∂_j)` at the point with the
coordinates `y`, `chartD1` and `chartD2` are its first and second coordinate derivatives, and
`chartGamma g α y l` is the matrix `Γ^m_{l i}` of the connection form of the chart
(`chartGammaD1` its coordinate derivatives).

* `chartSlots_update_expand`: the components are linear in every slot.
* `chartSlots_trace`: the metric trace over the first two slots is the contraction with the
  inverse of the accepted metric matrix of the chart. The orthonormal frame of the library
  is expanded in the coordinate frame and the accepted identity
  `local_principal_eq_inverse_metric` is used.
* `chartSlots_nabla_matrix`, `chartSlots_hess_matrix`: the first and the second covariant
  derivative of the field are the jet operators `jetNabla` and `jetHess`. The second one is
  `chartSlots_nabla` applied to `∇A`, whose components are differentiated through the first
  formula on the open target of the chart.
* `chartMatrix_roughLap`: the components of `roughLap0SField g A` are
  `jetLaplacian G⁻¹ Γ ∂Γ A ∂A ∂²A`. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
open BryantVerification.Killing DifferentialGeometry.Tensor.RSTensor
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
local notation "e" => localModelBasis

omit [T2Space M] in
/-- The components of a tensor field are linear in every slot. -/
theorem chartSlots_update_expand {s : ℕ} (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) s) (vs : Fin s → Model 3) (a : Fin s)
    (u : Model 3) (y : Model 3) :
    chartSlots α A (Function.update vs a u) y =
      ∑ k, u k * chartSlots α A (Function.update vs a (e k)) y := by
  classical
  obtain ⟨x, hx⟩ : ∃ x : M, x = (extChartAt (model 3) α).symm y := ⟨_, rfl⟩
  have hupd : ∀ w : Model 3,
      (fun b => trivFromE (model 3) α x (Function.update vs a w b)) =
        Function.update (fun b => trivFromE (model 3) α x (vs b)) a
          (trivFromE (model 3) α x w) := by
    intro w
    funext b
    by_cases hba : b = a
    · subst hba
      simp only [Function.update_self]
    · simp only [Function.update_of_ne hba]
  let L : Model 3 →ₗ[ℝ] ℝ :=
    { toFun := fun w => A x (Function.update (fun b => trivFromE (model 3) α x (vs b)) a
        (trivFromE (model 3) α x w))
      map_add' := fun w w' => by
        rw [map_add]
        exact Tensor0SSpace.map_update_add (A x) _ a _ _
      map_smul' := fun c w => by
        rw [map_smul]
        exact Tensor0SSpace.map_update_smul (A x) _ a c _ }
  have hL : ∀ w : Model 3, chartSlots α A (Function.update vs a w) y = L w := by
    intro w
    unfold chartSlots
    rw [← hx, hupd w]
    rfl
  rw [hL u, LinearMap.pi_apply_eq_sum_univ L u]
  refine Finset.sum_congr rfl fun k _ => ?_
  have hk : (fun j => if k = j then (1 : ℝ) else 0) = e k := by
    funext j
    unfold localModelBasis
    rw [Pi.single_apply]
    by_cases h : k = j
    · rw [if_pos h, if_pos h.symm]
    · rw [if_neg h, if_neg (fun h' => h h'.symm)]
  rw [hL (e k), hk, smul_eq_mul]

omit [T2Space M] in
/-- The components of a tensor field are linear in the first slot. -/
theorem chartSlots_cons_expand {s : ℕ} (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) (s + 1)) (u : Model 3)
    (vs : Fin s → Model 3) (y : Model 3) :
    chartSlots α A (Fin.cons u vs) y = ∑ k, u k * chartSlots α A (Fin.cons (e k) vs) y := by
  have h := chartSlots_update_expand α A (Fin.cons u vs : Fin (s + 1) → Model 3) 0 u y
  simp only [Fin.update_cons_zero] at h
  exact h

omit [T2Space M] in
/-- **The metric trace over the first two slots in the chart.** -/
theorem chartSlots_trace {s : ℕ} (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (T : Tensor0SField (I := model 3) (M := M) (n := ∞) (s + 2)) (vs : Fin s → Model 3)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    chartSlots α (metricTraceFirstTwoField g T) vs y =
      ∑ k, ∑ l, (localMetricMatrix g α y)⁻¹ k l *
        chartSlots α T (Fin.cons (e k) (Fin.cons (e l) vs)) y := by
  classical
  obtain ⟨x, hxdef⟩ : ∃ x : M, x = (extChartAt (model 3) α).symm y := ⟨_, rfl⟩
  have hxs : x ∈ (extChartAt (model 3) α).source := by
    rw [hxdef]
    exact (extChartAt (model 3) α).map_target hy
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr hxs
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  have hB : ∀ i j, g.inner x (smoothOrthoFrameBasis g x i) (smoothOrthoFrameBasis g x j) =
      if i = j then (1 : ℝ) else 0 := by
    intro i j
    simp only [smoothOrthoFrameBasis_apply]
    exact smoothOrthoFrame_orthonormal_at_center g x i j
  have h1 : chartSlots α (metricTraceFirstTwoField g T) vs y =
      ∑ i, T x (Fin.cons (smoothOrthoFrameBasis g x i) (Fin.cons (smoothOrthoFrameBasis g x i)
        (fun a => trivFromE (model 3) α x (vs a)))) := by
    unfold chartSlots
    rw [← hxdef, metricTraceFirstTwoField_apply]
    exact metricTrace_orthonormal g x (smoothOrthoFrameBasis g x) hB (T x) _
  have hf : ∀ i, smoothOrthoFrameBasis g x i =
      trivFromE (model 3) α x (localMetricFrameCoordinates g α y i) := by
    intro i
    rw [smoothOrthoFrameBasis_apply]
    unfold localMetricFrameCoordinates
    dsimp only
    rw [← hxdef, trivFromE_trivToE (model 3) α hb]
  have h2 : ∀ i, T x (Fin.cons (smoothOrthoFrameBasis g x i)
      (Fin.cons (smoothOrthoFrameBasis g x i) (fun a => trivFromE (model 3) α x (vs a)))) =
      chartSlots α T (Fin.cons (localMetricFrameCoordinates g α y i)
        (Fin.cons (localMetricFrameCoordinates g α y i) vs)) y := by
    intro i
    rw [hf i]
    unfold chartSlots
    rw [← hxdef]
    congr 1
    funext b
    refine Fin.cases ?_ (fun b => ?_) b
    · rfl
    · refine Fin.cases ?_ (fun c => ?_) b
      · rfl
      · rfl
  have h3 : ∀ i, chartSlots α T (Fin.cons (localMetricFrameCoordinates g α y i)
      (Fin.cons (localMetricFrameCoordinates g α y i) vs)) y =
      ∑ k, ∑ l, (localMetricFrameCoordinates g α y i k * localMetricFrameCoordinates g α y i l) *
        chartSlots α T (Fin.cons (e k) (Fin.cons (e l) vs)) y := by
    intro i
    rw [chartSlots_cons_expand]
    refine Finset.sum_congr rfl fun k _ => ?_
    have h := chartSlots_update_expand α T
      (Fin.cons (e k) (Fin.cons (localMetricFrameCoordinates g α y i) vs) : Fin (s + 2) → Model 3)
      1 (localMetricFrameCoordinates g α y i) y
    have hupd : ∀ w : Model 3, Function.update
        (Fin.cons (e k) (Fin.cons (localMetricFrameCoordinates g α y i) vs) :
          Fin (s + 2) → Model 3) 1 w = Fin.cons (e k) (Fin.cons w vs) := by
      intro w
      rw [show (1 : Fin (s + 2)) = Fin.succ 0 from rfl, ← Fin.cons_update, Fin.update_cons_zero]
    simp only [hupd] at h
    rw [h, Finset.mul_sum]
    exact Finset.sum_congr rfl fun l _ => by ring
  rw [h1]
  simp only [h2, h3]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun l _ => ?_
  rw [← Finset.sum_mul, ← local_principal_eq_inverse_metric g α hy]
  rfl

/-- The matrix of the components of a two-tensor field in the chart. -/
def chartMatrix (α : M) (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (y : Model 3) :
    M3 :=
  fun i j => chartSlots α A ![e i, e j] y

/-- The connection matrices `(Γ_l)_{i m} = Γ^m_{l i}` of the chart. -/
def chartGamma (g : SmoothRiemannianMetric (model 3) M) (α : M) (y : Model 3) (l : Fin 3) : M3 :=
  fun i m => localConnectionForm g α y (e l) (e i) m

/-- The first coordinate derivatives of the components. -/
def chartD1 (α : M) (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (y : Model 3)
    (l : Fin 3) : M3 :=
  fun i j => fderiv ℝ (fun y' => chartMatrix α A y' i j) y (e l)

/-- The second coordinate derivatives of the components. -/
def chartD2 (α : M) (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (y : Model 3)
    (k l : Fin 3) : M3 :=
  fun i j => fderiv ℝ (fun y' => chartD1 α A y' l i j) y (e k)

/-- The coordinate derivatives of the connection matrices. -/
def chartGammaD1 (g : SmoothRiemannianMetric (model 3) M) (α : M) (y : Model 3)
    (k l : Fin 3) : M3 :=
  fun i m => fderiv ℝ (fun y' => chartGamma g α y' l i m) y (e k)

omit [T2Space M] in
theorem chartMatrix_contDiffOn (α : M) (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (i j : Fin 3) :
    ContDiffOn ℝ ∞ (fun y => chartMatrix α A y i j) (extChartAt (model 3) α).target :=
  chartSlots_contDiffOn α A _

omit [T2Space M] in
theorem chartD1_contDiffOn (α : M) (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (l i j : Fin 3) :
    ContDiffOn ℝ ∞ (fun y => chartD1 α A y l i j) (extChartAt (model 3) α).target :=
  ((chartMatrix_contDiffOn α A i j).fderiv_of_isOpen (isOpen_extChartAt_target (I := model 3) α)
    (by rw [ENat.coe_top_add_one])).clm_apply contDiffOn_const

theorem chartGamma_contDiffAt (g : SmoothRiemannianMetric (model 3) M) (α : M) (l i m : Fin 3)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    ContDiffAt ℝ ∞ (fun y' => chartGamma g α y' l i m) y := by
  have h := ((localConnectionForm_smoothAt g α hy).clm_apply
    (contDiffAt_const (c := e l))).clm_apply (contDiffAt_const (c := e i))
  have hp : ContDiff ℝ ∞ (fun w : Fin 3 → ℝ => w m) := contDiff_apply ℝ ℝ m
  exact hp.contDiffAt.comp y h

/-- The coordinate derivative of the first covariant derivative as an operator on jets. -/
theorem jetNabla_fderiv {K0 : Model 3 → M3} {K1 Γ0 : Model 3 → Fin 3 → M3} {y : Model 3}
    (hK0 : ∀ i j, DifferentiableAt ℝ (fun y' => K0 y' i j) y)
    (hK1 : ∀ l i j, DifferentiableAt ℝ (fun y' => K1 y' l i j) y)
    (hΓ : ∀ l i m, DifferentiableAt ℝ (fun y' => Γ0 y' l i m) y) (u : Model 3) (l i j : Fin 3) :
    fderiv ℝ (fun y' => jetNabla (Γ0 y') (K0 y') (K1 y') l i j) y u =
      fderiv ℝ (fun y' => K1 y' l i j) y u -
        conAct (fun i m => fderiv ℝ (fun y' => Γ0 y' l i m) y u) (K0 y) i j -
        conAct (Γ0 y l) (fun i j => fderiv ℝ (fun y' => K0 y' i j) y u) i j := by
  have hform : (fun y' => jetNabla (Γ0 y') (K0 y') (K1 y') l i j) =
      fun y' => K1 y' l i j -
        ((∑ m, Γ0 y' l i m * K0 y' m j) + ∑ m, Γ0 y' l j m * K0 y' i m) := by
    funext y'
    unfold jetNabla
    rw [Matrix.sub_apply, conAct_apply]
  have h1 : HasFDerivAt (fun y' => ∑ m, Γ0 y' l i m * K0 y' m j)
      (∑ m, (Γ0 y l i m • fderiv ℝ (fun y' => K0 y' m j) y +
        K0 y m j • fderiv ℝ (fun y' => Γ0 y' l i m) y)) y :=
    HasFDerivAt.fun_sum fun m _ => (hΓ l i m).hasFDerivAt.mul (hK0 m j).hasFDerivAt
  have h2 : HasFDerivAt (fun y' => ∑ m, Γ0 y' l j m * K0 y' i m)
      (∑ m, (Γ0 y l j m • fderiv ℝ (fun y' => K0 y' i m) y +
        K0 y i m • fderiv ℝ (fun y' => Γ0 y' l j m) y)) y :=
    HasFDerivAt.fun_sum fun m _ => (hΓ l j m).hasFDerivAt.mul (hK0 i m).hasFDerivAt
  have h : HasFDerivAt (fun y' => K1 y' l i j -
      ((∑ m, Γ0 y' l i m * K0 y' m j) + ∑ m, Γ0 y' l j m * K0 y' i m))
      (fderiv ℝ (fun y' => K1 y' l i j) y -
        ((∑ m, (Γ0 y l i m • fderiv ℝ (fun y' => K0 y' m j) y +
          K0 y m j • fderiv ℝ (fun y' => Γ0 y' l i m) y)) +
        ∑ m, (Γ0 y l j m • fderiv ℝ (fun y' => K0 y' i m) y +
          K0 y i m • fderiv ℝ (fun y' => Γ0 y' l j m) y))) y :=
    (hK1 l i j).hasFDerivAt.sub (h1.add h2)
  rw [hform, h.fderiv, conAct_apply, conAct_apply]
  have hev : ∀ (D : Model 3 →L[ℝ] ℝ) (S₁ S₂ : Model 3 →L[ℝ] ℝ),
      (D - (S₁ + S₂)) u = D u - (S₁ u + S₂ u) := fun _ _ _ => rfl
  rw [hev]
  simp only [sum_apply, add_apply, smul_apply, smul_eq_mul, Finset.sum_add_distrib]
  have e1 : ∑ m, K0 y m j * fderiv ℝ (fun y' => Γ0 y' l i m) y u =
      ∑ m, fderiv ℝ (fun y' => Γ0 y' l i m) y u * K0 y m j :=
    Finset.sum_congr rfl fun m _ => mul_comm _ _
  have e2 : ∑ m, K0 y i m * fderiv ℝ (fun y' => Γ0 y' l j m) y u =
      ∑ m, fderiv ℝ (fun y' => Γ0 y' l j m) y u * K0 y i m :=
    Finset.sum_congr rfl fun m _ => mul_comm _ _
  rw [e1, e2]
  ring

/-- **The first covariant derivative in the chart as an operator on jets.** -/
theorem chartSlots_nabla_matrix (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (l i j : Fin 3) :
    chartSlots α (metricNabla0S g A) (Fin.cons (e l) ![e i, e j]) y =
      jetNabla (chartGamma g α y) (chartMatrix α A y) (chartD1 α A y) l i j := by
  rw [chartSlots_nabla g α A _ _ hy, Fin.sum_univ_two]
  have hu0 : ∀ w : Model 3, Function.update (![e i, e j] : Fin 2 → Model 3) 0 w = ![w, e j] := by
    intro w
    funext b
    fin_cases b <;> rfl
  have hu1 : ∀ w : Model 3, Function.update (![e i, e j] : Fin 2 → Model 3) 1 w = ![e i, w] := by
    intro w
    funext b
    fin_cases b <;> rfl
  have h0 := chartSlots_update_expand α A ![e i, e j] 0 (localConnectionForm g α y (e l) (e i)) y
  have h1 := chartSlots_update_expand α A ![e i, e j] 1 (localConnectionForm g α y (e l) (e j)) y
  simp only [hu0] at h0
  simp only [hu1] at h1
  have e0 : (![e i, e j] : Fin 2 → Model 3) 0 = e i := rfl
  have e1 : (![e i, e j] : Fin 2 → Model 3) 1 = e j := rfl
  rw [e0, e1, hu0, hu1, h0, h1]
  unfold jetNabla
  rw [Matrix.sub_apply, conAct_apply]
  rfl

/-- **The second covariant derivative in the chart as an operator on jets.** -/
theorem chartSlots_hess_matrix (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (k l i j : Fin 3) :
    chartSlots α (metricNabla0S g (metricNabla0S g A))
        (Fin.cons (e k) (Fin.cons (e l) ![e i, e j])) y =
      jetHess (chartGamma g α y) (chartGammaD1 g α y) (chartMatrix α A y) (chartD1 α A y)
        (chartD2 α A y) k l i j := by
  have hopen := isOpen_extChartAt_target (I := model 3) α
  rw [chartSlots_nabla g α (metricNabla0S g A) (e k) (Fin.cons (e l) ![e i, e j]) hy,
    Fin.sum_univ_three]
  -- the derivative of the first covariant derivative
  have hev : chartSlots α (metricNabla0S g A) (Fin.cons (e l) ![e i, e j]) =ᶠ[𝓝 y]
      fun y' => jetNabla (chartGamma g α y') (chartMatrix α A y') (chartD1 α A y') l i j := by
    filter_upwards [hopen.mem_nhds hy] with y' hy'
    exact chartSlots_nabla_matrix g α A hy' l i j
  have hK0 : ∀ i j, DifferentiableAt ℝ (fun y' => chartMatrix α A y' i j) y := fun i j =>
    ((chartMatrix_contDiffOn α A i j).contDiffAt (hopen.mem_nhds hy)).differentiableAt (by simp)
  have hK1 : ∀ l i j, DifferentiableAt ℝ (fun y' => chartD1 α A y' l i j) y := fun l i j =>
    ((chartD1_contDiffOn α A l i j).contDiffAt (hopen.mem_nhds hy)).differentiableAt (by simp)
  have hΓ : ∀ l i m, DifferentiableAt ℝ (fun y' => chartGamma g α y' l i m) y := fun l i m =>
    (chartGamma_contDiffAt g α l i m hy).differentiableAt (by simp)
  have hD : fderiv ℝ (chartSlots α (metricNabla0S g A) (Fin.cons (e l) ![e i, e j])) y (e k) =
      chartD2 α A y k l i j - conAct (chartGammaD1 g α y k l) (chartMatrix α A y) i j -
        conAct (chartGamma g α y l) (chartD1 α A y k) i j := by
    rw [hev.fderiv_eq]
    exact jetNabla_fderiv hK0 hK1 hΓ (e k) l i j
  -- the three slots
  have hs0 : chartSlots α (metricNabla0S g A)
      (Function.update (Fin.cons (e l) ![e i, e j] : Fin 3 → Model 3) 0
        (localConnectionForm g α y (e k) ((Fin.cons (e l) ![e i, e j] : Fin 3 → Model 3) 0))) y =
      ∑ m, chartGamma g α y k l m *
        jetNabla (chartGamma g α y) (chartMatrix α A y) (chartD1 α A y) m i j := by
    have h := chartSlots_cons_expand α (metricNabla0S g A)
      (localConnectionForm g α y (e k) (e l)) ![e i, e j] y
    rw [Fin.update_cons_zero]
    refine h.trans (Finset.sum_congr rfl fun m _ => ?_)
    rw [chartSlots_nabla_matrix g α A hy m i j]
    rfl
  have hu1 : ∀ w : Model 3, Function.update (Fin.cons (e l) ![e i, e j] : Fin 3 → Model 3) 1 w =
      Fin.cons (e l) ![w, e j] := by
    intro w
    funext b
    fin_cases b <;> rfl
  have hu2 : ∀ w : Model 3, Function.update (Fin.cons (e l) ![e i, e j] : Fin 3 → Model 3) 2 w =
      Fin.cons (e l) ![e i, w] := by
    intro w
    funext b
    fin_cases b <;> rfl
  have hs1 : chartSlots α (metricNabla0S g A)
      (Function.update (Fin.cons (e l) ![e i, e j] : Fin 3 → Model 3) 1
        (localConnectionForm g α y (e k) ((Fin.cons (e l) ![e i, e j] : Fin 3 → Model 3) 1))) y =
      ∑ m, chartGamma g α y k i m *
        jetNabla (chartGamma g α y) (chartMatrix α A y) (chartD1 α A y) l m j := by
    have h := chartSlots_update_expand α (metricNabla0S g A)
      (Fin.cons (e l) ![e i, e j] : Fin 3 → Model 3) 1 (localConnectionForm g α y (e k) (e i)) y
    simp only [hu1] at h
    have e1 : (Fin.cons (e l) ![e i, e j] : Fin 3 → Model 3) 1 = e i := rfl
    rw [e1, hu1]
    refine h.trans (Finset.sum_congr rfl fun m _ => ?_)
    rw [chartSlots_nabla_matrix g α A hy l m j]
    rfl
  have hs2 : chartSlots α (metricNabla0S g A)
      (Function.update (Fin.cons (e l) ![e i, e j] : Fin 3 → Model 3) 2
        (localConnectionForm g α y (e k) ((Fin.cons (e l) ![e i, e j] : Fin 3 → Model 3) 2))) y =
      ∑ m, chartGamma g α y k j m *
        jetNabla (chartGamma g α y) (chartMatrix α A y) (chartD1 α A y) l i m := by
    have h := chartSlots_update_expand α (metricNabla0S g A)
      (Fin.cons (e l) ![e i, e j] : Fin 3 → Model 3) 2 (localConnectionForm g α y (e k) (e j)) y
    simp only [hu2] at h
    have e2 : (Fin.cons (e l) ![e i, e j] : Fin 3 → Model 3) 2 = e j := rfl
    rw [e2, hu2]
    refine h.trans (Finset.sum_congr rfl fun m _ => ?_)
    rw [chartSlots_nabla_matrix g α A hy l i m]
    rfl
  rw [hD, hs0, hs1, hs2]
  unfold jetHess
  simp only [Matrix.sub_apply, Matrix.sum_apply, Matrix.smul_apply, smul_eq_mul]
  rw [conAct_apply (chartGamma g α y k)
    (jetNabla (chartGamma g α y) (chartMatrix α A y) (chartD1 α A y) l) i j]
  ring

/-- **The rough Laplacian of a two-tensor field in the chart.** -/
theorem chartMatrix_roughLap (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (i j : Fin 3) :
    chartMatrix α (roughLap0SField g A) y i j =
      jetLaplacian (localMetricMatrix g α y)⁻¹ (chartGamma g α y) (chartGammaD1 g α y)
        (chartMatrix α A y) (chartD1 α A y) (chartD2 α A y) i j := by
  have h : chartMatrix α (roughLap0SField g A) y i j =
      chartSlots α (metricTraceFirstTwoField g (metricNabla0S g (metricNabla0S g A)))
        ![e i, e j] y := rfl
  rw [h, chartSlots_trace g α _ _ hy]
  unfold jetLaplacian
  simp only [Matrix.sum_apply, Matrix.smul_apply, smul_eq_mul]
  refine Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun l _ => ?_
  rw [chartSlots_hess_matrix g α A hy k l i j]

end BryantVerification.TensorChart
