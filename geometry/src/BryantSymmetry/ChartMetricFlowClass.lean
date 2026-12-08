import BryantSymmetry.TensorChartSystem
import BryantSymmetry.MetricCoefficientClass
import BryantSymmetry.BasisOperatorCoordinates
import BryantSymmetry.BasisRicciBounds

/-! The coordinate functions of a sequence of Ricci flows in a chart are coefficient
sequences.

For metrics `G n t` and a chart `α`, `gramL`, `invL`, `chrL`, `riemL`, `ricL` are the lifts
to space-time of the coordinate functions of the library: the Gram matrix of the chart, its
inverse, the Christoffel symbols, the Riemann and the Ricci tensor.

`ChartMetricFlow U G α` collects the hypotheses on an open set `U` of space-time over the
chart: smoothness of the Gram matrices and of their inverses in time and space, eventual
local bounds for the **space** derivatives of all orders of the Gram matrices and for the
inverses (what the convergence of the metrics gives), and the Ricci flow equation
`∂_t g_ij = -2 Ric_ij` for the components.

`ChartMetricFlow.coef`: every polynomial in the inverse Gram matrix and the space
derivatives of the Gram matrix is a coefficient sequence, i.e. **all its mixed derivatives,
including the time derivatives, are eventually bounded near every point**. The Christoffel
symbols, the Riemann tensor and the Ricci tensor are such polynomials by their definitions
(`chr_poly`, `riem_poly`, `ric_poly`); the time derivative of the metric is one by the
equation (`gram_tdiff`). -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
set_option autoImplicit false
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "Idx" => Fin (Module.finrank ℝ (Model 3))
local notation "e" => localModelBasis
local notation "cmb" => chartModelBasis (Model 3)
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

/-- The directions of space-time along the basis of the model space used by the library. -/
def ndir (i : Idx) : ST3 := stCoord.symm (0, cmb i)

theorem stCoord_ndir (i : Idx) : stCoord (ndir i) = (0, cmb i) := stCoord.apply_symm_apply _

theorem ndir_eq_sum (i : Idx) : ndir i = ∑ k, (cmb i k) • sdir k := by
  apply stCoord.injective
  rw [stCoord_ndir, map_sum]
  simp only [map_smul, stCoord_sdir]
  refine Prod.ext ?_ ?_
  · rw [Prod.fst_sum]
    simp only [Prod.smul_fst, smul_zero, Finset.sum_const_zero]
  · rw [Prod.snd_sum]
    simp only [Prod.smul_snd]
    exact (localModelBasis_sum _).symm

theorem dv_ndir (i : Idx) (f : ST3 → ℂ) (z : ST3) :
    dv (ndir i) f z = ∑ k, ((cmb i k : ℝ) : ℂ) * dv (sdir k) f z := by
  unfold dv
  rw [ndir_eq_sum, map_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [map_smul, Complex.real_smul]

/-- The derivative of a lift along a direction of the basis of the library. -/
theorem lift_dv_ndir {U : Set ST3} (hU : IsOpen U) {F : ℝ × Model 3 → ℝ}
    (hF : ContDiffOn ℝ ∞ (lift F) U) {z : ST3} (hz : z ∈ U) (i : Idx) :
    dv (ndir i) (lift F) z = lift (fun p => partialDeriv i (fun y' => F (p.1, y')) p.2) z := by
  have hd := differentiableAt_of_lift hU hF hz
  rw [lift_dv hd, stCoord_ndir]
  exact congrArg (fun r : ℝ => (r : ℂ))
    (fderiv_slice_space (t := (stCoord z).1) (y := (stCoord z).2) hd _)

/-- The algebra of a pair of matrix fields is closed under the derivatives along the
directions of the basis of the library. -/
theorem poly_ndiff {U : Set ST3} (hU : IsOpen U) {g h : ℕ → Idx → Idx → ST3 → ℂ}
    (MD : MetricData U g h) {f : ℕ → ST3 → ℂ} (hf : PolyGen U (metricGen g h) f) (i : Idx) :
    PolyGen U (metricGen g h) (fun n => dv (ndir i) (f n)) :=
  PolyGen.congr (PolyGen.sum Finset.univ fun k _ =>
    PolyGen.mul (PolyGen.const ((cmb i k : ℝ) : ℂ)) (MD.poly_sdiff hU hf k))
    fun n z _ => dv_ndir i (f n) z

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))
variable (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (α : M)

/-- The Gram matrix of the chart on space-time. -/
def gramL (n : ℕ) (i j : Idx) : ST3 → ℂ := lift (fun p => chartGramOnE (G n p.1) α i j p.2)

/-- The inverse Gram matrix of the chart on space-time. -/
def invL (n : ℕ) (i j : Idx) : ST3 → ℂ := lift (fun p => chartInvGramOnE (G n p.1) α i j p.2)

/-- The Christoffel symbols of the chart on space-time. -/
def chrL (n : ℕ) (i j k : Idx) : ST3 → ℂ :=
  lift (fun p => chartChristoffel (G n p.1) α i j k p.2)

/-- The Riemann tensor of the chart on space-time. -/
def riemL (n : ℕ) (i j k l : Idx) : ST3 → ℂ :=
  lift (fun p => chartRiemannTensor (G n p.1) α i j k l p.2)

/-- The Ricci tensor of the chart on space-time. -/
def ricL (n : ℕ) (i j : Idx) : ST3 → ℂ := lift (fun p => chartRicciTensor (G n p.1) α i j p.2)

/-- A sequence of Ricci flows in a chart over an open set of space-time, with eventually
locally bounded space derivatives of the metric components and eventually locally bounded
inverse metric components. -/
structure ChartMetricFlow (U : Set ST3) (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M)
    (α : M) : Prop where
  target : ∀ z ∈ U, (stCoord z).2 ∈ (extChartAt (model 3) α).target
  gram_smooth : ∀ n i j, ContDiffOn ℝ ∞ (gramL G α n i j) U
  inv_smooth : ∀ n i j, ContDiffOn ℝ ∞ (invL G α n i j) U
  gram_bdd : ∀ i j (σ : List (Fin 3)), LocBdd U (fun n => Dl (σ.map sdir) (gramL G α n i j))
  inv_bdd : ∀ i j, LocBdd U (fun n => invL G α n i j)
  flow : ∀ n i j, ∀ z ∈ U, HasDerivAt (fun s => chartGramOnE (G n s) α i j (stCoord z).2)
    (-2 * chartRicciTensor (G n (stCoord z).1) α i j (stCoord z).2) (stCoord z).1

namespace ChartMetricFlow
variable {G α} {U : Set ST3} (D : ChartMetricFlow U G α)
include D

omit [T2Space M] in
theorem base {z : ST3} (hz : z ∈ U) : (extChartAt (model 3) α).symm (stCoord z).2 ∈
    (trivializationAt (Model 3) (TangentSpace (model 3)) α).baseSet :=
  chartLeviCivitaGoodSet_mem_baseSet
    ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr
      ((extChartAt (model 3) α).map_target (D.target z hz)))

omit [T2Space M] in
/-- The Gram matrices and their inverses form metric data. -/
theorem metricData : MetricData U (gramL G α) (invL G α) where
  g_smooth := D.gram_smooth
  h_smooth := D.inv_smooth
  g_bdd := D.gram_bdd
  h_bdd := D.inv_bdd
  gh := by
    intro n z hz i j
    have h := congrFun (congrFun
      (chartGramMatrix_mul_chartInvGramMatrix (G n (stCoord z).1) α (D.base hz)) i) j
    rw [Matrix.mul_apply, Matrix.one_apply] at h
    have hc := congrArg (fun r : ℝ => (r : ℂ)) h
    simp only [Complex.ofReal_sum, Complex.ofReal_mul] at hc
    refine hc.trans ?_
    split_ifs <;> simp
  hg := by
    intro n z hz i j
    have h := congrFun (congrFun
      (chartInvGramMatrix_mul_chartGramMatrix (G n (stCoord z).1) α (D.base hz)) i) j
    rw [Matrix.mul_apply, Matrix.one_apply] at h
    have hc := congrArg (fun r : ℝ => (r : ℂ)) h
    simp only [Complex.ofReal_sum, Complex.ofReal_mul] at hc
    refine hc.trans ?_
    split_ifs <;> simp

omit [T2Space M] in
/-- The Christoffel symbols through the inverse and the derivatives of the Gram matrix. -/
theorem chr_eq (hU : IsOpen U) (n : ℕ) {z : ST3} (hz : z ∈ U) (i j k : Idx) :
    chrL G α n i j k z = ((1/2 : ℝ) : ℂ) * ∑ l, invL G α n k l z *
      (dv (ndir i) (gramL G α n l j) z + dv (ndir j) (gramL G α n l i) z -
        dv (ndir l) (gramL G α n i j) z) := by
  have he : ∀ a b c, dv (ndir a) (gramL G α n b c) z =
      ((partialDeriv a (chartGramOnE (G n (stCoord z).1) α b c) (stCoord z).2 : ℝ) : ℂ) :=
    fun a b c => lift_dv_ndir hU (D.gram_smooth n b c) hz a
  simp only [he]
  simp only [chrL, invL, lift, chartChristoffel_def, Complex.ofReal_mul, Complex.ofReal_sum,
    Complex.ofReal_add, Complex.ofReal_sub]
  rfl

omit [T2Space M] in
theorem chr_poly (hU : IsOpen U) (i j k : Idx) :
    PolyGen U (metricGen (gramL G α) (invL G α)) (fun n => chrL G α n i j k) := by
  have MD := D.metricData
  have hg : ∀ a b, PolyGen U (metricGen (gramL G α) (invL G α)) (fun n => gramL G α n a b) :=
    fun a b => metricGen_g U (gramL G α) (invL G α) a b []
  have hP : PolyGen U (metricGen (gramL G α) (invL G α))
      (fun n z => ((1/2 : ℝ) : ℂ) * ∑ l, invL G α n k l z *
        (dv (ndir i) (gramL G α n l j) z + dv (ndir j) (gramL G α n l i) z -
          dv (ndir l) (gramL G α n i j) z)) :=
    PolyGen.mul (PolyGen.const _) (PolyGen.sum Finset.univ fun l _ =>
      PolyGen.mul (metricGen_h U (gramL G α) (invL G α) k l)
        (PolyGen.sub (PolyGen.add (poly_ndiff hU MD (hg l j) i) (poly_ndiff hU MD (hg l i) j))
          (poly_ndiff hU MD (hg i j) l)))
  exact PolyGen.congr hP fun n z hz => D.chr_eq hU n hz i j k

omit [T2Space M] in
/-- The Riemann tensor through the Christoffel symbols. -/
theorem riem_eq (hU : IsOpen U) (n : ℕ) {z : ST3} (hz : z ∈ U) (i j k l : Idx) :
    riemL G α n i j k l z =
      dv (ndir j) (chrL G α n i k l) z - dv (ndir k) (chrL G α n i j l) z +
        ∑ m, (chrL G α n j m l z * chrL G α n i k m z -
          chrL G α n k m l z * chrL G α n i j m z) := by
  have hs : ∀ a b c, ContDiffOn ℝ ∞ (chrL G α n a b c) U := fun a b c =>
    PolyGen.smooth (D.metricData.gen_smooth hU) (D.chr_poly hU a b c) n
  have he : ∀ a b c d, dv (ndir a) (chrL G α n b c d) z =
      ((partialDeriv a (chartChristoffel (G n (stCoord z).1) α b c d) (stCoord z).2 : ℝ) : ℂ) :=
    fun a b c d => lift_dv_ndir hU (hs b c d) hz a
  simp only [he]
  simp only [riemL, chrL, lift, chartRiemannTensor_def, Complex.ofReal_mul, Complex.ofReal_sum,
    Complex.ofReal_add, Complex.ofReal_sub]

omit [T2Space M] in
theorem riem_poly (hU : IsOpen U) (i j k l : Idx) :
    PolyGen U (metricGen (gramL G α) (invL G α)) (fun n => riemL G α n i j k l) := by
  have MD := D.metricData
  have hP : PolyGen U (metricGen (gramL G α) (invL G α))
      (fun n z => dv (ndir j) (chrL G α n i k l) z - dv (ndir k) (chrL G α n i j l) z +
        ∑ m, (chrL G α n j m l z * chrL G α n i k m z -
          chrL G α n k m l z * chrL G α n i j m z)) :=
    PolyGen.add (PolyGen.sub (poly_ndiff hU MD (D.chr_poly hU i k l) j)
        (poly_ndiff hU MD (D.chr_poly hU i j l) k))
      (PolyGen.sum Finset.univ fun m _ =>
        PolyGen.sub (PolyGen.mul (D.chr_poly hU j m l) (D.chr_poly hU i k m))
          (PolyGen.mul (D.chr_poly hU k m l) (D.chr_poly hU i j m)))
  exact PolyGen.congr hP fun n z hz => D.riem_eq hU n hz i j k l

omit [T2Space M] in
theorem ric_poly (hU : IsOpen U) (i k : Idx) :
    PolyGen U (metricGen (gramL G α) (invL G α)) (fun n => ricL G α n i k) := by
  refine PolyGen.congr (PolyGen.sum Finset.univ fun j _ => D.riem_poly hU i j k j)
    fun n z _ => ?_
  simp only [ricL, riemL, lift, chartRicciTensor_def, Complex.ofReal_sum]

omit [T2Space M] in
/-- **The time derivative of the metric lies in the algebra by the Ricci flow equation.** -/
theorem gram_tdiff (hU : IsOpen U) (i j : Idx) :
    PolyGen U (metricGen (gramL G α) (invL G α)) (fun n => dv tdir (gramL G α n i j)) := by
  refine PolyGen.congr (PolyGen.mul (PolyGen.const (((-2 : ℝ) : ℝ) : ℂ)) (D.ric_poly hU i j))
    fun n z hz => ?_
  have h := lift_dv_time hU (D.gram_smooth n i j) hz
  have hd : deriv (fun s => chartGramOnE (G n s) α i j (stCoord z).2) (stCoord z).1 =
      -2 * chartRicciTensor (G n (stCoord z).1) α i j (stCoord z).2 := (D.flow n i j z hz).deriv
  refine h.trans ?_
  rw [hd, Complex.ofReal_mul]
  rfl

omit [T2Space M] in
/-- **All mixed derivatives of the polynomials in the inverse Gram matrix and the space
derivatives of the Gram matrix are eventually locally bounded.** -/
theorem coef (hU : IsOpen U) {f : ℕ → ST3 → ℂ}
    (hf : PolyGen U (metricGen (gramL G α) (invL G α)) f) : CoefClass U f :=
  D.metricData.coefClass hU (D.gram_tdiff hU) hf

omit [T2Space M] in
theorem rc_gram (hU : IsOpen U) (i j : Idx) :
    RC U (fun n z => chartGramOnE (G n (stCoord z).1) α i j (stCoord z).2) :=
  D.coef hU (metricGen_g U (gramL G α) (invL G α) i j [])

omit [T2Space M] in
theorem rc_inv (hU : IsOpen U) (i j : Idx) :
    RC U (fun n z => chartInvGramOnE (G n (stCoord z).1) α i j (stCoord z).2) :=
  D.coef hU (metricGen_h U (gramL G α) (invL G α) i j)

omit [T2Space M] in
theorem rc_chr (hU : IsOpen U) (i j k : Idx) :
    RC U (fun n z => chartChristoffel (G n (stCoord z).1) α i j k (stCoord z).2) :=
  D.coef hU (D.chr_poly hU i j k)

omit [T2Space M] in
theorem rc_riem (hU : IsOpen U) (i j k l : Idx) :
    RC U (fun n z => chartRiemannTensor (G n (stCoord z).1) α i j k l (stCoord z).2) :=
  D.coef hU (D.riem_poly hU i j k l)

omit [T2Space M] in
theorem rc_ric (hU : IsOpen U) (i j : Idx) :
    RC U (fun n z => chartRicciTensor (G n (stCoord z).1) α i j (stCoord z).2) :=
  D.coef hU (D.ric_poly hU i j)

end ChartMetricFlow

end BryantVerification.TensorChart
