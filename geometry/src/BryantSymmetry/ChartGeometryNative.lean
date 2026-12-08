import BryantSymmetry.ChartMetricFlowClass
import BryantSymmetry.BasisLinearCoordinates
import BryantSymmetry.LocalMetricPositivity
import DifferentialGeometry.Geometry.Curvature.MetricPairing

/-! The geometric data of the tensor system in a chart through the coordinate functions of
the library, and the interior estimates for the tensor heat equation along Ricci flows.

The matrices of the system of `TensorChartSystem` — the inverse metric matrix, the
connection matrices, the curvature matrices and the Ricci matrix in the standard coordinate
frame — are linear combinations with constant coefficients of the coordinate functions of
the library in its own basis of the model space:

* `geoInv_native`: the inverse metric matrix through `chartInvGramOnE` (accepted identity);
* `chartGamma_native`: the connection matrices through `chartChristoffel` (accepted identity);
* `chartRic_native`: the Ricci matrix through `chartInvGramOnE` and `chartRicciTensor`
  (accepted identity);
* `chartRm_native`: the curvature matrices through `chartRiemannTensor` and `chartGramOnE`
  (`metricRm04At_inner` and the coordinate formula of the library for the curvature
  operator).

`ChartMetricFlow.geometryClass`: for a sequence of Ricci flows with eventually locally
bounded space derivatives of the metric components and uniformly elliptic inverse metric
matrices, the geometric data are coefficient sequences.

`tensorComponent_jet_bounds_of_flow`: **all derivatives of the components of eventually
locally bounded solutions of the tensor heat equations along such flows are eventually
bounded on compact sets.** -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport BryantVerification.Killing
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
set_option autoImplicit false
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
local notation "J" => Fin 3 × Fin 3
local notation "Idx" => Fin (Module.finrank ℝ (Model 3))
local notation "e" => localModelBasis
local notation "cmb" => chartModelBasis (Model 3)
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

/-- A vector of the model space in the basis of the library. -/
theorem model_native_expand (v : Model 3) (m : Fin 3) :
    v m = ∑ i, (cmb).repr v i * cmb i m := by
  conv_lhs => rw [← (cmb).sum_repr v]
  simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul]

/-- The coordinates of a linear combination in the basis of the library. -/
theorem repr_sum_smul {κ : Type*} (s : Finset κ) (r : κ → ℝ) (X : κ → Model 3) (c : Idx) :
    (cmb).repr (∑ a ∈ s, r a • X a) c = ∑ a ∈ s, r a * (cmb).repr (X a) c := by
  rw [← Module.Basis.coord_apply, map_sum]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [map_smul, smul_eq_mul, Module.Basis.coord_apply]

/-- A linear map of the model space through its matrix in the basis of the library. -/
theorem clm_native_expand (L : Model 3 →L[ℝ] Model 3) (v : Model 3) (m : Fin 3) :
    L v m = ∑ j, ∑ i, ((cmb).repr v i * cmb j m) * (cmb).repr (L (cmb i)) j := by
  have hv : L v = ∑ i, (cmb).repr v i • L (cmb i) := by
    conv_lhs => rw [← (cmb).sum_repr v]
    rw [map_sum]
    exact Finset.sum_congr rfl fun i _ => map_smul _ _ _
  rw [model_native_expand (L v) m]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [hv, repr_sum_smul, Finset.sum_mul]
  exact Finset.sum_congr rfl fun i _ => by ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))
local notation "T₂" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2

omit [T2Space M] in
/-- The inverse metric matrix through the inverse Gram matrix of the library. -/
theorem geoInv_native (g : SmoothRiemannianMetric (model 3) M) (α : M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (i j : Fin 3) :
    (localMetricMatrix g α y)⁻¹ i j =
      ∑ b, (∑ a, basisColumns i a * chartInvGramOnE g α a b y) * basisColumns j b := by
  rw [localMetricMatrix_inverse_native g α hy]
  simp only [Matrix.mul_apply, Matrix.transpose_apply]
  rfl

/-- The connection matrices through the Christoffel symbols of the library. -/
theorem chartGamma_native (g : SmoothRiemannianMetric (model 3) M) (α : M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (l i m : Fin 3) :
    chartGamma g α y l i m = ∑ c, ∑ b, ∑ a,
      ((cmb).repr (e i) b * cmb c m * (cmb).repr (e l) a) * chartChristoffel g α a b c y := by
  have h1 : ∀ b c, (cmb).repr (localConnectionForm g α y (e l) (cmb b)) c =
      ∑ a, (cmb).repr (e l) a * chartChristoffel g α a b c y := by
    intro b c
    have hl : localConnectionForm g α y (e l) (cmb b) =
        ∑ a, (cmb).repr (e l) a • localConnectionForm g α y (cmb a) (cmb b) := by
      conv_lhs => rw [← (cmb).sum_repr (e l)]
      rw [map_sum, sum_apply]
      exact Finset.sum_congr rfl fun a _ => by rw [map_smul, smul_apply]
    rw [hl, repr_sum_smul]
    exact Finset.sum_congr rfl fun a _ => by
      rw [localConnectionForm_native_coefficients g α hy a b c]
  unfold chartGamma
  rw [clm_native_expand (localConnectionForm g α y (e l)) (e i) m]
  refine Finset.sum_congr rfl fun c _ => Finset.sum_congr rfl fun b _ => ?_
  rw [h1 b c, Finset.mul_sum]
  exact Finset.sum_congr rfl fun a _ => by ring

/-- The Ricci matrix through the inverse Gram matrix and the Ricci tensor of the library. -/
theorem chartRic_native (g : SmoothRiemannianMetric (model 3) M) (α : M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (a m : Fin 3) :
    chartRic g α y a m = ∑ j, ∑ i, ((cmb).repr (e a) i * cmb j m) *
      ∑ b, chartInvGramOnE g α j b y * chartRicciTensor g α i b y := by
  unfold chartRic
  rw [clm_native_expand (localRicciEndomorphism g α y) (e a) m]
  refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun i _ => ?_
  rw [localRicciEndomorphism_native g α hy i j]

omit [T2Space M] in
/-- The components of a tensor field are linear in every slot, in the basis of the
library. -/
theorem chartSlots_update_native {s : ℕ} (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) s) (vs : Fin s → Model 3) (a : Fin s)
    (u : Model 3) (y : Model 3) :
    chartSlots α A (Function.update vs a u) y =
      ∑ i, (cmb).repr u i * chartSlots α A (Function.update vs a (cmb i)) y := by
  have h2 : ∀ i : Idx, chartSlots α A (Function.update vs a (cmb i)) y =
      ∑ k, cmb i k * chartSlots α A (Function.update vs a (e k)) y :=
    fun i => chartSlots_update_expand α A vs a (cmb i) y
  rw [chartSlots_update_expand]
  simp only [h2, Finset.mul_sum]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [model_native_expand u k, Finset.sum_mul]
  exact Finset.sum_congr rfl fun i _ => mul_assoc _ _ _

/-- The components of the curvature tensor in the basis of the library through the Riemann
tensor and the Gram matrix of the library. -/
theorem chartSlots_rm_native (g : SmoothRiemannianMetric (model 3) M) (α : M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (i j k l : Idx) :
    chartSlots α (metricRm04 g) ![cmb i, cmb j, cmb k, cmb l] y =
      ∑ m, chartRiemannTensor g α k i j m y * chartGramOnE g α m l y := by
  obtain ⟨x, hxdef⟩ : ∃ x : M, x = (extChartAt (model 3) α).symm y := ⟨_, rfl⟩
  have hxs : x ∈ (extChartAt (model 3) α).source := by
    rw [hxdef]
    exact (extChartAt (model 3) α).map_target hy
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr hxs
  have he : extChartAt (model 3) α x = y := by
    rw [hxdef]
    exact (extChartAt (model 3) α).right_inv hy
  have h1 : chartSlots α (metricRm04 g) ![cmb i, cmb j, cmb k, cmb l] y =
      metricRm04At g x (vec4 (chartBasisVecFiber α i x) (chartBasisVecFiber α j x)
        (chartBasisVecFiber α k x) (chartBasisVecFiber α l x)) := by
    unfold chartSlots
    rw [← hxdef, metricRm04_apply]
    congr 1
    funext c
    fin_cases c <;> rfl
  have h2 : riemannOp (LeviCivita g) x (chartBasisVecFiber α i x) (chartBasisVecFiber α j x)
      (chartBasisVecFiber α k x) =
      ∑ m, chartRiemannTensor g α k i j m (extChartAt (model 3) α x) • chartBasisVecFiber α m x :=
    riemannOp_chartBasisVec_alpha_eq g α k i j hx
  have h3 : metricRm04At g x (vec4 (chartBasisVecFiber α i x) (chartBasisVecFiber α j x)
      (chartBasisVecFiber α k x) (chartBasisVecFiber α l x)) =
      g.inner x (riemannOp (LeviCivita g) x (chartBasisVecFiber α i x)
        (chartBasisVecFiber α j x) (chartBasisVecFiber α k x)) (chartBasisVecFiber α l x) :=
    metricRm04At_inner g x _ _ _ _
  rw [h1, h3, h2, he, map_sum, sum_apply]
  refine Finset.sum_congr rfl fun m _ => ?_
  rw [map_smul, smul_apply, smul_eq_mul, hxdef]
  rfl

/-- The curvature matrices through the Riemann tensor and the Gram matrix of the library. -/
theorem chartRm_native (g : SmoothRiemannianMetric (model 3) M) (α : M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (a b p q : Fin 3) :
    chartRm g α y a b p q = ∑ i, ∑ j, ∑ k, ∑ l,
      ((cmb).repr (e a) i * (cmb).repr (e p) j * (cmb).repr (e b) k * (cmb).repr (e q) l) *
        ∑ m, chartRiemannTensor g α k i j m y * chartGramOnE g α m l y := by
  have hu0 : ∀ (v0 v1 v2 v3 w : Model 3),
      Function.update (![v0, v1, v2, v3] : Fin 4 → Model 3) 0 w = ![w, v1, v2, v3] := by
    intro v0 v1 v2 v3 w
    funext c
    fin_cases c <;> rfl
  have hu1 : ∀ (v0 v1 v2 v3 w : Model 3),
      Function.update (![v0, v1, v2, v3] : Fin 4 → Model 3) 1 w = ![v0, w, v2, v3] := by
    intro v0 v1 v2 v3 w
    funext c
    fin_cases c <;> rfl
  have hu2 : ∀ (v0 v1 v2 v3 w : Model 3),
      Function.update (![v0, v1, v2, v3] : Fin 4 → Model 3) 2 w = ![v0, v1, w, v3] := by
    intro v0 v1 v2 v3 w
    funext c
    fin_cases c <;> rfl
  have hu3 : ∀ (v0 v1 v2 v3 w : Model 3),
      Function.update (![v0, v1, v2, v3] : Fin 4 → Model 3) 3 w = ![v0, v1, v2, w] := by
    intro v0 v1 v2 v3 w
    funext c
    fin_cases c <;> rfl
  have e0 : ∀ (v1 v2 v3 : Model 3), chartSlots α (metricRm04 g) ![e a, v1, v2, v3] y =
      ∑ i, (cmb).repr (e a) i * chartSlots α (metricRm04 g) ![cmb i, v1, v2, v3] y := by
    intro v1 v2 v3
    have h := chartSlots_update_native α (metricRm04 g) ![e a, v1, v2, v3] 0 (e a) y
    simp only [hu0] at h
    exact h
  have e1 : ∀ (v0 v2 v3 : Model 3), chartSlots α (metricRm04 g) ![v0, e p, v2, v3] y =
      ∑ j, (cmb).repr (e p) j * chartSlots α (metricRm04 g) ![v0, cmb j, v2, v3] y := by
    intro v0 v2 v3
    have h := chartSlots_update_native α (metricRm04 g) ![v0, e p, v2, v3] 1 (e p) y
    simp only [hu1] at h
    exact h
  have e2 : ∀ (v0 v1 v3 : Model 3), chartSlots α (metricRm04 g) ![v0, v1, e b, v3] y =
      ∑ k, (cmb).repr (e b) k * chartSlots α (metricRm04 g) ![v0, v1, cmb k, v3] y := by
    intro v0 v1 v3
    have h := chartSlots_update_native α (metricRm04 g) ![v0, v1, e b, v3] 2 (e b) y
    simp only [hu2] at h
    exact h
  have e3 : ∀ (v0 v1 v2 : Model 3), chartSlots α (metricRm04 g) ![v0, v1, v2, e q] y =
      ∑ l, (cmb).repr (e q) l * chartSlots α (metricRm04 g) ![v0, v1, v2, cmb l] y := by
    intro v0 v1 v2
    have h := chartSlots_update_native α (metricRm04 g) ![v0, v1, v2, e q] 3 (e q) y
    simp only [hu3] at h
    exact h
  unfold chartRm
  rw [e0]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [e1, Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [e2, Finset.mul_sum, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [e3, Finset.mul_sum, Finset.mul_sum, Finset.mul_sum]
  refine Finset.sum_congr rfl fun l _ => ?_
  rw [chartSlots_rm_native g α hy i j k l]
  ring

variable {G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M} {α : M} {U : Set ST3}

/-- **The geometric data of a sequence of Ricci flows in a chart are coefficient
sequences.** -/
theorem ChartMetricFlow.geometryClass (hU : IsOpen U) (D : ChartMetricFlow U G α)
    (hell : ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ ell : ℝ, 0 < ell ∧ ∀ᶠ n in atTop,
      ∀ z ∈ parabolicCylinder ρ, HeatEllipticLower stdFrame (geoInv (G n) α (z₀ + z)) ell) :
    ChartGeometryClass U G α where
  inv := fun i j =>
    RC.congr hU (RC.sum hU Finset.univ fun b _ => RC.mul hU
      (RC.sum hU Finset.univ fun a _ => RC.mul hU (RC.const U (basisColumns i a))
        (D.rc_inv hU a b)) (RC.const U (basisColumns j b)))
      fun n z hz => geoInv_native (G n (stCoord z).1) α (D.target z hz) i j
  gamma := fun l i m =>
    RC.congr hU (RC.sum hU Finset.univ fun c _ => RC.sum hU Finset.univ fun b _ =>
      RC.sum hU Finset.univ fun a _ => RC.mul hU
        (RC.const U ((cmb).repr (e i) b * cmb c m * (cmb).repr (e l) a)) (D.rc_chr hU a b c))
      fun n z hz => chartGamma_native (G n (stCoord z).1) α (D.target z hz) l i m
  rm := fun a b p q =>
    RC.congr hU (RC.sum hU Finset.univ fun i _ => RC.sum hU Finset.univ fun j _ =>
      RC.sum hU Finset.univ fun k _ => RC.sum hU Finset.univ fun l _ => RC.mul hU
        (RC.const U ((cmb).repr (e a) i * (cmb).repr (e p) j * (cmb).repr (e b) k *
          (cmb).repr (e q) l))
        (RC.sum hU Finset.univ fun m _ => RC.mul hU (D.rc_riem hU k i j m) (D.rc_gram hU m l)))
      fun n z hz => chartRm_native (G n (stCoord z).1) α (D.target z hz) a b p q
  ric := fun a m =>
    RC.congr hU (RC.sum hU Finset.univ fun j _ => RC.sum hU Finset.univ fun i _ => RC.mul hU
        (RC.const U ((cmb).repr (e a) i * cmb j m))
        (RC.sum hU Finset.univ fun b _ => RC.mul hU (D.rc_inv hU j b) (D.rc_ric hU i b)))
      fun n z hz => chartRic_native (G n (stCoord z).1) α (D.target z hz) a m
  elliptic := by
    intro z₀ hz₀
    obtain ⟨ρ₀, hρ₀, -, hsub⟩ := exists_cylinder_subset hU hz₀
    obtain ⟨ρ, hρ, ell, hell', hev⟩ := hell z₀ hz₀
    refine ⟨min ρ ρ₀, lt_min hρ hρ₀, ell, hell', ?_⟩
    filter_upwards [hev] with n hn z hz
    have hz1 := parabolicCylinder_mono (V := E3) (lt_min hρ hρ₀).le (min_le_left ρ ρ₀) hz
    have hz2 := cylinder_bounds
      (parabolicCylinder_mono (V := E3) (lt_min hρ hρ₀).le (min_le_right ρ ρ₀) hz)
    exact ⟨(localMetricMatrix_posDef (G n (stCoord (z₀ + z)).1) α
      (D.target _ (hsub z hz2.1 hz2.2))).inv, hn z hz1⟩

/-- **Interior estimates of all orders for the tensor heat equation along a sequence of
Ricci flows in a chart.** -/
theorem tensorComponent_jet_bounds_of_flow (hU : IsOpen U)
    (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (A : ℕ → ℝ → T₂) (α : M)
    (D : ChartMetricFlow U G α)
    (hell : ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ ell : ℝ, 0 < ell ∧ ∀ᶠ n in atTop,
      ∀ z ∈ parabolicCylinder ρ, HeatEllipticLower stdFrame (geoInv (G n) α (z₀ + z)) ell)
    (hsm : ∀ n ab, ContDiffOn ℝ ∞ (tensorComponent α (A n) ab) U)
    (heq : ∀ n, ∀ z ∈ U,
      ∀ v w : TangentSpace (model 3) ((extChartAt (model 3) α).symm (stCoord z).2),
      HasDerivAt (fun s => A n s ((extChartAt (model 3) α).symm (stCoord z).2) (vec2 v w))
        (tensorLichnerowiczAt (G n (stCoord z).1) (A n (stCoord z).1)
          ((extChartAt (model 3) α).symm (stCoord z).2) v w) (stCoord z).1)
    (hbdd : ∀ ab, LocBdd U (fun n => tensorComponent α (A n) ab))
    (ab : J) (j : ℕ) {K : Set ST3} (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K,
      ‖iteratedFDeriv ℝ j (tensorComponent α (A n) ab) x‖ ≤ B :=
  tensorComponent_jet_bounds hU G A α D.target (D.geometryClass hU hell) hsm heq hbdd ab j
    hK hKU

end BryantVerification.TensorChart
