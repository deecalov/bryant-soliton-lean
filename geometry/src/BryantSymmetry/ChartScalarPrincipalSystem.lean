import BryantSymmetry.WeakConnectionChartPDE
import BryantSymmetry.WeakFirstOrderDivergence
import DifferentialGeometry.Analysis.Sobolev.Euclidean.WeakDerivative.Integrability
import DifferentialGeometry.Analysis.Sobolev.Euclidean.WitnessCongruence

/-! The covariant weak chart system as a system with a scalar principal part, and the smooth
local representatives of the variational solutions.

The covariant divergence-form identity of `WeakConnectionChartPDE` is tested against the
vector fields `ψ = φ w_k`, where `φ` is a scalar test function and `w_k = (ρ G)⁻¹ e_k` near
the closure of the domain (`ρ` the weight, `G` the metric of the vector trivialization). The
derivative of `φ` then meets the principal part only through the component `k`:

    ρ g^{ij} G_{ab} (D_i v)^a (D_j (φ w_k))^b
      = φ ρ g^{ij} G_{ab} (D_i v)^a (D_j w_k)^b + g^{ij} (D_i v)^k ∂_j φ

(`chartWeakEnergyDensity_inverse_weight_test`). In the Euclidean coordinates the second term is
`Σ_n ∂_n φ (Σ_m a_{nm} ∂_m v^k + Σ_l T^k_{l n} v^l)` with the positive definite matrix
`a = βᵀ g⁻¹ β` (`chartPrincipalMatrix`), the same for all components. This is the first
order identity of `WeakFirstOrderDivergence`, applied to the difference of the energy
representative and the smooth source field, and the representative is smooth after a change on
a null set (`variational_solution_smooth_chart_representative`). Its weak partial derivatives
are then the classical ones almost everywhere, and the smooth representative satisfies the same
covariant weak system with classical derivatives (`variational_solution_smooth_chart_pde`). -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators Matrix ENNReal RealInnerProductSpace
  InnerProductSpace

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.Analysis.Sobolev.Euclidean DeGiorgi
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.EllipticSystem
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1000000

local notation "Base" => Model 3
local notation "Dim" => Module.finrank ℝ Base
local notation "Euc" => EuclideanSpace ℝ (Fin Dim)

/-- A triple finite sum with the last index moved to the front. -/
theorem sum_rotate {I J K : Type*} [Fintype I] [Fintype J] [Fintype K] (F : I → J → K → ℝ) :
    (∑ i, ∑ j, ∑ k, F i j k) = ∑ k, ∑ i, ∑ j, F i j k :=
  (Finset.sum_congr rfl fun _ _ => Finset.sum_comm).trans Finset.sum_comm

/-- The energy form on a test jet of the form `s Q_j + t_j v`. -/
theorem localEnergyForm_test_split (G a : Matrix (Fin 3) (Fin 3) ℝ) (P Q : Fin 3 → Base)
    (s : ℝ) (t : Fin 3 → ℝ) (v : Base) :
    localEnergyForm G a P (fun j => s • Q j + t j • v) =
      s * localEnergyForm G a P Q +
        ∑ i, ∑ j, a i j * t j * ∑ c, (∑ l, G c l * v l) * P i c := by
  unfold localEnergyForm
  simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, Finset.mul_sum, Finset.sum_mul,
    ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ =>
    Finset.sum_congr rfl fun c _ => Finset.sum_congr rfl fun l _ => ?_
  ring

/-- **The substitution of the inverse weight.** For the vector `v = (ρ G)⁻¹ e_k` the part
of the weighted energy form which contains the derivative of the scalar factor sees only the
component `k` of the first jet, with the inverse metric alone. -/
theorem localEnergyForm_inverse_weight_test (ρ : ℝ) (hρ : ρ ≠ 0)
    (G : Matrix (Fin 3) (Fin 3) ℝ) (hG : IsUnit G.det) (P Q : Fin 3 → Base) (s : ℝ)
    (t : Fin 3 → ℝ) (k : Fin 3) :
    ρ * localEnergyForm G G⁻¹ P (fun j => s • Q j + t j • (fun b => ρ⁻¹ * G⁻¹ b k : Base)) =
      s * (ρ * localEnergyForm G G⁻¹ P Q) + ∑ i, ∑ j, G⁻¹ i j * t j * P i k := by
  have hv : ∀ c, (∑ l, G c l * (ρ⁻¹ * G⁻¹ l k)) =
      ρ⁻¹ * (1 : Matrix (Fin 3) (Fin 3) ℝ) c k := by
    intro c
    rw [← Matrix.mul_nonsing_inv G hG, Matrix.mul_apply, Finset.mul_sum]
    exact Finset.sum_congr rfl fun l _ => by ring
  have hk : ∀ i, (∑ c, (∑ l, G c l * (ρ⁻¹ * G⁻¹ l k)) * P i c) = ρ⁻¹ * P i k := by
    intro i
    rw [Finset.sum_eq_single k]
    · rw [hv, Matrix.one_apply_eq, mul_one]
    · intro c _ hc
      rw [hv, Matrix.one_apply_ne hc, mul_zero, zero_mul]
    · intro hn
      exact absurd (Finset.mem_univ k) hn
  have hsum : (∑ i, ∑ j, G⁻¹ i j * t j * ∑ c, (∑ l, G c l * (ρ⁻¹ * G⁻¹ l k)) * P i c) =
      ρ⁻¹ * ∑ i, ∑ j, G⁻¹ i j * t j * P i k := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.mul_sum, hk i]
    exact Finset.sum_congr rfl fun j _ => by ring
  rw [localEnergyForm_test_split, hsum, mul_add, ← mul_assoc ρ ρ⁻¹, mul_inv_cancel₀ hρ, one_mul]
  ring

/-- Collection of the terms with the derivative of the scalar test function: the principal
matrix and the transport coefficients. -/
theorem covariant_symbol_collect {κ : Type*} [Fintype κ] (h : Fin 3 → Fin 3 → ℝ)
    (β : Fin 3 → κ → ℝ) (γ : Fin 3 → Fin 3 → ℝ) (dφ pk : κ → ℝ) (u : Fin 3 → ℝ) :
    (∑ i, ∑ j, h i j * (∑ n, β j n * dφ n) * ((∑ m, β i m * pk m) + ∑ l, u l * γ i l)) =
      ∑ n, dφ n * ((∑ l, u l * ∑ i, ∑ j, h i j * β j n * γ i l) +
        ∑ m, (∑ i, ∑ j, h i j * β j n * β i m) * pk m) := by
  have s2 : ∀ n, (∑ l, u l * ∑ i, ∑ j, h i j * β j n * γ i l) =
      ∑ i, ∑ j, h i j * β j n * ∑ l, u l * γ i l := by
    intro n
    calc (∑ l, u l * ∑ i, ∑ j, h i j * β j n * γ i l)
        = ∑ l, ∑ i, ∑ j, h i j * β j n * (u l * γ i l) := by
          refine Finset.sum_congr rfl fun l _ => ?_
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [Finset.mul_sum]
          exact Finset.sum_congr rfl fun j _ => by ring
      _ = ∑ i, ∑ j, ∑ l, h i j * β j n * (u l * γ i l) :=
          (sum_rotate fun i j l => h i j * β j n * (u l * γ i l)).symm
      _ = _ := by
          refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
          rw [Finset.mul_sum]
  have s3 : ∀ n, (∑ m, (∑ i, ∑ j, h i j * β j n * β i m) * pk m) =
      ∑ i, ∑ j, h i j * β j n * ∑ m, β i m * pk m := by
    intro n
    calc (∑ m, (∑ i, ∑ j, h i j * β j n * β i m) * pk m)
        = ∑ m, ∑ i, ∑ j, h i j * β j n * (β i m * pk m) := by
          refine Finset.sum_congr rfl fun m _ => ?_
          rw [Finset.sum_mul]
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [Finset.sum_mul]
          exact Finset.sum_congr rfl fun j _ => by ring
      _ = ∑ i, ∑ j, ∑ m, h i j * β j n * (β i m * pk m) :=
          (sum_rotate fun i j m => h i j * β j n * (β i m * pk m)).symm
      _ = _ := by
          refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
          rw [Finset.mul_sum]
  calc (∑ i, ∑ j, h i j * (∑ n, β j n * dφ n) * ((∑ m, β i m * pk m) + ∑ l, u l * γ i l))
      = ∑ i, ∑ j, ∑ n, dφ n *
          (h i j * β j n * ((∑ m, β i m * pk m) + ∑ l, u l * γ i l)) := by
        refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
        rw [Finset.mul_sum, Finset.sum_mul]
        exact Finset.sum_congr rfl fun n _ => by ring
    _ = ∑ n, ∑ i, ∑ j, dφ n *
          (h i j * β j n * ((∑ m, β i m * pk m) + ∑ l, u l * γ i l)) :=
        sum_rotate fun i j n => dφ n *
          (h i j * β j n * ((∑ m, β i m * pk m) + ∑ l, u l * γ i l))
    _ = _ := by
        refine Finset.sum_congr rfl fun n _ => ?_
        rw [s2 n, s3 n, ← Finset.sum_add_distrib, Finset.mul_sum]
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [← Finset.sum_add_distrib, Finset.mul_sum]
        exact Finset.sum_congr rfl fun j _ => by ring

/-- The Euclidean components of the coordinate directions of the model basis. -/
def chartFrameMatrix : Matrix (Fin 3) (Fin Dim) ℝ :=
  fun i n => toEuclidean (E := Base) (localModelBasis i) n

/-- The Euclidean coordinates of a model vector through the frame matrix. -/
theorem toEuclidean_frame_expand (y : Base) (n : Fin Dim) :
    toEuclidean (E := Base) y n = ∑ i, y i * chartFrameMatrix i n :=
  local_clm_basis_expand ((EuclideanSpace.proj n : Euc →L[ℝ] ℝ).comp
    ((toEuclidean (E := Base) : Base ≃L[ℝ] Euc) : Base →L[ℝ] Euc)) y

/-- The coordinate directions span the Euclidean space. -/
theorem chartFrameMatrix_mulVec_injective : Function.Injective chartFrameMatrix.mulVec := by
  have key : ∀ x : Fin Dim → ℝ, chartFrameMatrix.mulVec x = 0 → x = 0 := by
    intro x hx
    have hcomp : ∀ i, ∑ n, chartFrameMatrix i n * x n = 0 := fun i => congrFun hx i
    have h1 : toEuclidean (E := Base) ((toEuclidean (E := Base)).symm (WithLp.toLp 2 x)) =
        WithLp.toLp 2 x := (toEuclidean (E := Base)).apply_symm_apply _
    have hy : ∀ n, x n =
        ∑ i, (toEuclidean (E := Base)).symm (WithLp.toLp 2 x) i * chartFrameMatrix i n :=
      fun n => ((toEuclidean_frame_expand _ n).symm.trans
        (congrArg (fun w : Euc => w n) h1)).symm
    have hsq : ∑ n, x n * x n = 0 := by
      calc ∑ n, x n * x n
          = ∑ n, ∑ i, (toEuclidean (E := Base)).symm (WithLp.toLp 2 x) i *
              (chartFrameMatrix i n * x n) := by
            refine Finset.sum_congr rfl fun n _ => ?_
            have hn : x n * x n =
                (∑ i, (toEuclidean (E := Base)).symm (WithLp.toLp 2 x) i *
                  chartFrameMatrix i n) * x n := by rw [← hy n]
            rw [hn, Finset.sum_mul]
            exact Finset.sum_congr rfl fun i _ => by ring
        _ = ∑ i, ∑ n, (toEuclidean (E := Base)).symm (WithLp.toLp 2 x) i *
              (chartFrameMatrix i n * x n) := Finset.sum_comm
        _ = 0 := by
            refine Finset.sum_eq_zero fun i _ => ?_
            rw [← Finset.mul_sum, hcomp i, mul_zero]
    funext n
    have h0 := (Finset.sum_eq_zero_iff_of_nonneg fun n _ => mul_self_nonneg (x n)).mp hsq n
      (Finset.mem_univ n)
    exact mul_self_eq_zero.mp h0
  intro x x' hxx
  have h0 : chartFrameMatrix.mulVec (x - x') = 0 := by
    rw [Matrix.mulVec_sub, hxx, sub_self]
  exact sub_eq_zero.mp (key _ h0)

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
private local instance : NeZero Dim := ⟨by simp [Model]⟩
private local instance : IsBoundedSMul ℝ (Base →L[ℝ] Base →L[ℝ] Base) :=
  NormedSpace.toIsBoundedSMul (𝕜 := ℝ) (E := Base →L[ℝ] Base →L[ℝ] Base)

/-- The principal matrix of the scalar system: the inverse metric in the Euclidean
coordinates of the chart. -/
def chartPrincipalMatrix (g : SmoothRiemannianMetric (model 3) M) (α : M) (z : Euc) :
    Matrix (Fin Dim) (Fin Dim) ℝ :=
  fun n m => ∑ i, ∑ j, (localMetricMatrix g α ((toEuclidean (E := Base)).symm z))⁻¹ i j *
    chartFrameMatrix j n * chartFrameMatrix i m

/-- The coefficient of the value of the component `l` against the derivative `∂_n` of the
test function, in the equation of the component `k`. -/
def chartTransportCoeff (g : SmoothRiemannianMetric (model 3) M) (α : M) (k l : Fin 3)
    (n : Fin Dim) (z : Euc) : ℝ :=
  ∑ i, ∑ j, (localMetricMatrix g α ((toEuclidean (E := Base)).symm z))⁻¹ i j *
    chartFrameMatrix j n *
    localConnectionForm g α ((toEuclidean (E := Base)).symm z) (localModelBasis i)
      (localModelBasis l) k

/-- The vector `(ρ G)⁻¹ e_k` in the chart. -/
def chartInverseWeightVector (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (k : Fin 3) (z : Euc) : Base :=
  fun b => (chartEnergyWeight g f α z)⁻¹ *
    (localMetricMatrix g α ((toEuclidean (E := Base)).symm z))⁻¹ b k

omit [T2Space M] [SigmaCompactSpace M] in
theorem chartInverseMetric_smooth (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (i j : Fin 3) :
    ContDiffOn ℝ ∞ (fun z => (localMetricMatrix g α ((toEuclidean (E := Base)).symm z))⁻¹ i j)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) := by
  intro z hz
  obtain ⟨y, hy, rfl⟩ := hz
  exact ((local_inverseMetric_smoothAt g α (by simpa using hy) i j).comp _
    (toEuclidean (E := Base)).symm.contDiff.contDiffAt).contDiffWithinAt

omit [SigmaCompactSpace M] in
theorem chartConnectionCoeff_smooth (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (i l k : Fin 3) :
    ContDiffOn ℝ ∞ (fun z => localConnectionForm g α ((toEuclidean (E := Base)).symm z)
      (localModelBasis i) (localModelBasis l) k)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) := by
  intro z hz
  obtain ⟨y, hy, rfl⟩ := hz
  exact (contDiffAt_pi.mp ((((localConnectionForm_smoothAt g α (by simpa using hy)).comp _
    (toEuclidean (E := Base)).symm.contDiff.contDiffAt).clm_apply contDiffAt_const).clm_apply
      contDiffAt_const) k).contDiffWithinAt

omit [T2Space M] [SigmaCompactSpace M] in
theorem chartPrincipalMatrix_smooth (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (n m : Fin Dim) :
    ContDiffOn ℝ ∞ (fun z => chartPrincipalMatrix g α z n m)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
  ContDiffOn.sum fun i _ => ContDiffOn.sum fun j _ =>
    ((chartInverseMetric_smooth g α i j).mul contDiffOn_const).mul contDiffOn_const

omit [SigmaCompactSpace M] in
theorem chartTransportCoeff_smooth (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (k l : Fin 3) (n : Fin Dim) :
    ContDiffOn ℝ ∞ (chartTransportCoeff g α k l n)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
  ContDiffOn.sum fun i _ => ContDiffOn.sum fun j _ =>
    ((chartInverseMetric_smooth g α i j).mul contDiffOn_const).mul
      (chartConnectionCoeff_smooth g α i l k)

omit [T2Space M] [SigmaCompactSpace M] in
/-- The principal matrix is the congruence of the inverse metric by the frame matrix. -/
theorem chartPrincipalMatrix_eq (g : SmoothRiemannianMetric (model 3) M) (α : M) (z : Euc) :
    chartPrincipalMatrix g α z = chartFrameMatrixᵀ *
      ((localMetricMatrix g α ((toEuclidean (E := Base)).symm z))⁻¹)ᵀ * chartFrameMatrix := by
  ext n m
  simp only [chartPrincipalMatrix, Matrix.mul_apply, Matrix.transpose_apply, Finset.sum_mul]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

omit [T2Space M] [SigmaCompactSpace M] in
/-- **The principal matrix is positive definite** on the chart domain. -/
theorem chartPrincipalMatrix_posDef (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {z : Euc} (hz : z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    (chartPrincipalMatrix g α z).PosDef := by
  have hy : (toEuclidean (E := Base)).symm z ∈ (extChartAt (model 3) α).target := by
    obtain ⟨y, hy, rfl⟩ := hz
    simpa using hy
  have hP := (localMetricMatrix_posDef g α hy).inv.transpose.conjTranspose_mul_mul_same
    chartFrameMatrix_mulVec_injective
  rw [Matrix.conjTranspose_eq_transpose_of_trivial] at hP
  rw [chartPrincipalMatrix_eq]
  exact hP

omit [T2Space M] [SigmaCompactSpace M] in
/-- The weight of the energy is positive on the chart domain. -/
theorem chartEnergyWeight_pos (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) {z : Euc}
    (hz : z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    0 < chartEnergyWeight g f α z :=
  mul_pos (chartDensity_pos g α (chartLeviCivitaGoodSet_mem_baseSet
    ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr
      (energyChartPoint_mem_source α hz)))) (Real.exp_pos _)

omit [T2Space M] [SigmaCompactSpace M] in
theorem chartInverseWeightVector_smooth (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (k : Fin 3) :
    ContDiffOn ℝ ∞ (chartInverseWeightVector g f α k)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
  contDiffOn_pi.mpr fun b => ((chartEnergyWeight_smooth g f α).inv fun _ hz =>
    (chartEnergyWeight_pos g f α hz).ne').mul (chartInverseMetric_smooth g α b k)

omit [T2Space M] [SigmaCompactSpace M] in
/-- A globally smooth vector field equal to `(ρ G)⁻¹ e_k` on the closure of the domain. -/
theorem exists_chart_inverse_weight_test (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) {Ω : Set Euc} (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) (k : Fin 3) :
    ∃ w : Euc → Base, ContDiff ℝ ∞ w ∧
      ∀ z ∈ closure Ω, w z = chartInverseWeightVector g f α k z := by
  have hO : IsOpen (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
    (toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α)
  obtain ⟨χ, hχ, -, hχ1, hχO, -⟩ := DifferentialGeometry.Analysis.exists_bump_compact hc hO hs
  refine ⟨fun z => χ z • chartInverseWeightVector g f α k z,
    DifferentialGeometry.Analysis.contDiff_cutoff_smul hO hχ hχO
      (chartInverseWeightVector_smooth g f α k), fun z hz => ?_⟩
  have h1 : χ z = 1 := hχ1.self_of_nhdsSet hz
  show χ z • chartInverseWeightVector g f α k z = _
  rw [h1, one_smul]

omit [T2Space M] [SigmaCompactSpace M] in
/-- **The weak density on the test field `φ (ρ G)⁻¹ e_k`.** -/
theorem chartWeakEnergyDensity_inverse_weight_test (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (k : Fin 3) {φ : Euc → ℝ} {w : Euc → Base} {z : Euc}
    (hz : z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (hφ : DifferentiableAt ℝ φ z) (hw : DifferentiableAt ℝ w z)
    (hwz : w z = chartInverseWeightVector g f α k z)
    (u : Fin 3 → Euc → ℝ) (p : Fin 3 → Fin Dim → Euc → ℝ) :
    chartWeakEnergyDensity g f α (fun y => φ y • w y) u p z =
      φ z * chartWeakEnergyDensity g f α w u p z +
        ∑ n, fderiv ℝ φ z (EuclideanSpace.single n 1) *
          ((∑ l, u l z * chartTransportCoeff g α k l n z) +
            ∑ m, chartPrincipalMatrix g α z n m * p k m z) := by
  have hy : (toEuclidean (E := Base)).symm z ∈ (extChartAt (model 3) α).target := by
    obtain ⟨y, hy, rfl⟩ := hz
    simpa using hy
  have hG := localMetricMatrix_posDef g α hy
  have hρ : chartEnergyWeight g f α z ≠ 0 := (chartEnergyWeight_pos g f α hz).ne'
  have hD : chartTestCovariant g α (fun y => φ y • w y) z = fun j =>
      φ z • chartTestCovariant g α w z j +
        fderiv ℝ φ z (toEuclidean (localModelBasis j)) • chartInverseWeightVector g f α k z := by
    funext j
    simp only [chartTestCovariant]
    rw [fderiv_fun_smul hφ hw, ← hwz]
    simp only [_root_.add_apply, _root_.smul_apply,
      ContinuousLinearMap.smulRight_apply, map_smul, smul_add]
    abel
  have ht : ∀ j, fderiv ℝ φ z (toEuclidean (localModelBasis j)) =
      ∑ n, chartFrameMatrix j n * fderiv ℝ φ z (EuclideanSpace.single n 1) := fun j =>
    energy_euclidean_clm_expand (fderiv ℝ φ z) (toEuclidean (localModelBasis j))
  have hC : ∀ i, chartWeakCovariant g α u p z i k = (∑ m, chartFrameMatrix i m * p k m z) +
      ∑ l, u l z * localConnectionForm g α ((toEuclidean (E := Base)).symm z)
        (localModelBasis i) (localModelBasis l) k := by
    intro i
    show (∑ m, chartFrameMatrix i m * p k m z) +
      localConnectionForm g α ((toEuclidean (E := Base)).symm z) (localModelBasis i)
        (fun l => u l z) k = _
    congr 1
    rw [local_clm_basis_expand (localConnectionForm g α ((toEuclidean (E := Base)).symm z)
      (localModelBasis i)) (fun l => u l z)]
    simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul]
  have key := localEnergyForm_inverse_weight_test (chartEnergyWeight g f α z) hρ
    (localMetricMatrix g α ((toEuclidean (E := Base)).symm z))
    (isUnit_iff_ne_zero.mpr hG.det_pos.ne') (chartWeakCovariant g α u p z)
    (chartTestCovariant g α w z) (φ z)
    (fun j => fderiv ℝ φ z (toEuclidean (localModelBasis j))) k
  unfold chartWeakEnergyDensity
  rw [hD]
  refine key.trans ?_
  congr 1
  calc (∑ i, ∑ j, (localMetricMatrix g α ((toEuclidean (E := Base)).symm z))⁻¹ i j *
        fderiv ℝ φ z (toEuclidean (localModelBasis j)) * chartWeakCovariant g α u p z i k)
      = ∑ i, ∑ j, (localMetricMatrix g α ((toEuclidean (E := Base)).symm z))⁻¹ i j *
          (∑ n, chartFrameMatrix j n * fderiv ℝ φ z (EuclideanSpace.single n 1)) *
          ((∑ m, chartFrameMatrix i m * p k m z) +
            ∑ l, u l z * localConnectionForm g α ((toEuclidean (E := Base)).symm z)
              (localModelBasis i) (localModelBasis l) k) :=
        Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by rw [ht j, hC i]
    _ = _ := covariant_symbol_collect
        (fun i j => (localMetricMatrix g α ((toEuclidean (E := Base)).symm z))⁻¹ i j)
        (fun j n => chartFrameMatrix j n)
        (fun i l => localConnectionForm g α ((toEuclidean (E := Base)).symm z)
          (localModelBasis i) (localModelBasis l) k)
        (fun n => fderiv ℝ φ z (EuclideanSpace.single n 1)) (fun m => p k m z)
        (fun l => u l z)

omit [T2Space M] [SigmaCompactSpace M] in
/-- The weak density is linear in the values and the partial derivatives. -/
theorem chartWeakEnergyDensity_sub (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (ψ : Euc → Base) (u₁ u₂ : Fin 3 → Euc → ℝ)
    (p₁ p₂ : Fin 3 → Fin Dim → Euc → ℝ) (z : Euc) :
    chartWeakEnergyDensity g f α ψ (fun k z => u₁ k z - u₂ k z)
        (fun k m z => p₁ k m z - p₂ k m z) z =
      chartWeakEnergyDensity g f α ψ u₁ p₁ z - chartWeakEnergyDensity g f α ψ u₂ p₂ z := by
  simp only [chartWeakEnergyDensity_eq_integrand, chartEnergyIntegrand, sub_mul,
    Finset.sum_sub_distrib]
  ring

/-- **Smooth local representatives of variational solutions.** On every relatively compact
chart domain inside the domain of the variational identity, the chart components of the energy
element agree almost everywhere with smooth functions. The weak coordinate system is the one
derived from the variational identity; no continuity and no local equation is assumed. -/
theorem variational_solution_smooth_chart_representative
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) (D : Set M) (U : SmoothVectorField M)
    (V : VectorEnergySpace g f)
    (hV : ∀ φ : VectorEnergyTest g f, tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ D →
      ⟪V, φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (hD : ∀ z ∈ Ω, energyChartPoint α z ∈ D) :
    ∃ v : Fin 3 → Euc → ℝ, (∀ k, ContDiffOn ℝ ∞ (v k) Ω) ∧
      ∀ k, energyChartRepresentative h α hΩ hc hs V k =ᵐ[volume.restrict Ω] v k := by
  have hO : IsOpen (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
    (toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α)
  have hsub : Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target :=
    subset_closure.trans hs
  have hUs : ∀ k, ContDiffOn ℝ ∞ (energyChartComponent α U k)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
    energyChartComponent_smooth α U
  have hUL : ∀ k, MemLp (energyChartComponent α U k) 2 (volume.restrict Ω) :=
    fun k => chart_smooth_memLp α hΩ hc hs (hUs k)
  have hUd : ∀ k m, MemLp (fun z => fderiv ℝ (energyChartComponent α U k) z
      (EuclideanSpace.single m 1)) 2 (volume.restrict Ω) := fun k m =>
    chart_smooth_memLp α hΩ hc hs (((hUs k).fderiv_of_isOpen hO
      (by rw [ENat.coe_top_add_one])).clm_apply contDiffOn_const)
  have hU1 : ∀ k, ContDiffOn ℝ 1 (energyChartComponent α U k) Ω :=
    fun k => ((hUs k).mono hsub).of_le (by simp)
  choose w hw hwz using fun k => exists_chart_inverse_weight_test g f α hc hs k
  suffices hrep : ∃ v : Fin 3 → Euc → ℝ, (∀ k, ContDiffOn ℝ ∞ (v k) Ω) ∧
      ∀ k, (fun z => energyChartRepresentative h α hΩ hc hs V k z -
        energyChartComponent α U k z) =ᵐ[volume.restrict Ω] v k by
    obtain ⟨v, hv, hev⟩ := hrep
    refine ⟨fun k z => v k z + energyChartComponent α U k z,
      fun k => (hv k).add ((hUs k).mono hsub), fun k => ?_⟩
    filter_upwards [hev k] with z hz
    exact sub_eq_iff_eq_add.mp hz
  refine exists_smooth_representative_of_first_order_identity hΩ hO hc hs
    (fun k z => energyChartRepresentative h α hΩ hc hs V k z - energyChartComponent α U k z)
    (fun k => witnessSubSmooth hΩ (energyChartRepresentative_witness h α hΩ hc hs V k)
      (hU1 k) (hUL k) (hUd k))
    (chartPrincipalMatrix g α)
    (fun k l => chartEnergyValueCoeff g f α (w k) l)
    (fun k l m => chartEnergyDerivCoeff g f α (w k) l m)
    (fun k l n => chartTransportCoeff g α k l n)
    (chartPrincipalMatrix_smooth g α) (fun z hz => chartPrincipalMatrix_posDef g α hz)
    (fun k l => chartEnergyValueCoeff_smooth g f α (hw k) l)
    (fun k l m => chartEnergyDerivCoeff_smooth g f α (hw k) l m)
    (fun k l n => chartTransportCoeff_smooth g α k l n) ?_
  intro k φ hφ hφc hφs
  have hψ : ContDiff ℝ ∞ (fun y => φ y • w k y) := hφ.smul (hw k)
  have hψc : HasCompactSupport (fun y => φ y • w k y) := hφc.smul_right
  have hψΩ : tsupport (fun y => φ y • w k y) ⊆ Ω :=
    (tsupport_smul_subset_left φ (w k)).trans hφs
  have pde := variational_solution_covariant_chart_pde h D U V hV α hΩ hc hs hD hψ hψc hψΩ
  have i1 := chartWeakEnergyDensity_integrable g f α hΩ hc hs hψ
    (energyChartRepresentative h α hΩ hc hs V)
    (fun k m z => (energyChartRepresentative_witness h α hΩ hc hs V k).weakGrad z m)
    (fun k => (energyChartRepresentative_witness h α hΩ hc hs V k).memLp)
    (fun k m => (energyChartRepresentative_witness h α hΩ hc hs V k).weakGrad_component_memLp m)
  have i2 := chartWeakEnergyDensity_integrable g f α hΩ hc hs hψ (energyChartComponent α U)
    (fun k m z => fderiv ℝ (energyChartComponent α U k) z (EuclideanSpace.single m 1)) hUL hUd
  have hzero : ∫ z in Ω, (chartWeakEnergyDensity g f α (fun y => φ y • w k y)
      (energyChartRepresentative h α hΩ hc hs V)
      (fun k m z => (energyChartRepresentative_witness h α hΩ hc hs V k).weakGrad z m) z -
      chartWeakEnergyDensity g f α (fun y => φ y • w k y) (energyChartComponent α U)
      (fun k m z => fderiv ℝ (energyChartComponent α U k) z (EuclideanSpace.single m 1)) z) =
      0 := by
    rw [integral_sub i1 i2, pde, sub_self]
  rw [← hzero]
  refine integral_congr_ae ?_
  filter_upwards [ae_restrict_mem hΩ.measurableSet] with z hz
  have hlin := chartWeakEnergyDensity_sub g f α (fun y => φ y • w k y)
    (energyChartRepresentative h α hΩ hc hs V) (energyChartComponent α U)
    (fun k m z => (energyChartRepresentative_witness h α hΩ hc hs V k).weakGrad z m)
    (fun k m z => fderiv ℝ (energyChartComponent α U k) z (EuclideanSpace.single m 1)) z
  have htest := chartWeakEnergyDensity_inverse_weight_test g f α k (hsub hz)
    (hφ.differentiable (by simp) z) ((hw k).differentiable (by simp) z)
    (hwz k z (subset_closure hz))
    (fun k z => energyChartRepresentative h α hΩ hc hs V k z - energyChartComponent α U k z)
    (fun k m z => (energyChartRepresentative_witness h α hΩ hc hs V k).weakGrad z m -
      fderiv ℝ (energyChartComponent α U k) z (EuclideanSpace.single m 1))
  rw [← hlin, htest, chartWeakEnergyDensity_eq_integrand]
  rfl

/-- The zero-Dirichlet variational solution on a soliton sublevel, with smooth
representatives of its chart components on every relatively compact chart domain inside the
sublevel. -/
theorem steady_sublevel_dirichlet_smooth_chart_representative
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) (p : M) (U : SmoothVectorField M) (R : ℝ) :
    ∃ V : DirichletEnergySpace g f {x | shiftedPotential f p x < R},
      (∀ φ : VectorEnergyTest g f,
        tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ {x | shiftedPotential f p x < R} →
        ⟪(V : VectorEnergySpace g f), φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field) ∧
      ∀ (α : M) (Ω : Set Euc) (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
        (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target),
        (∀ z ∈ Ω, shiftedPotential f p (energyChartPoint α z) < R) →
        ∃ v : Fin 3 → Euc → ℝ, (∀ k, ContDiffOn ℝ ∞ (v k) Ω) ∧
          ∀ k, energyChartRepresentative h α hΩ hc hs (V : VectorEnergySpace g f) k
            =ᵐ[volume.restrict Ω] v k := by
  obtain ⟨V, hV, _⟩ := steady_sublevel_dirichlet_energy_solution h p U R
  exact ⟨V, hV, fun α Ω hΩ hc hs hD =>
    variational_solution_smooth_chart_representative h _ U V hV α hΩ hc hs hD⟩

/-- **The smooth representative satisfies the covariant weak system with its classical
derivatives.** The weak partial derivatives of the energy representative agree almost
everywhere with the classical partial derivatives of the smooth representative, so no Sobolev
object is left in the equation. -/
theorem variational_solution_smooth_chart_pde
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) (D : Set M) (U : SmoothVectorField M)
    (V : VectorEnergySpace g f)
    (hV : ∀ φ : VectorEnergyTest g f, tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ D →
      ⟪V, φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (hD : ∀ z ∈ Ω, energyChartPoint α z ∈ D) :
    ∃ v : Fin 3 → Euc → ℝ, (∀ k, ContDiffOn ℝ ∞ (v k) Ω) ∧
      (∀ k, energyChartRepresentative h α hΩ hc hs V k =ᵐ[volume.restrict Ω] v k) ∧
      (∀ k m, (fun z => (energyChartRepresentative_witness h α hΩ hc hs V k).weakGrad z m)
        =ᵐ[volume.restrict Ω] fun z => fderiv ℝ (v k) z (EuclideanSpace.single m 1)) ∧
      ∀ ψ : Euc → Base, ContDiff ℝ ∞ ψ → HasCompactSupport ψ → tsupport ψ ⊆ Ω →
        (∫ z in Ω, chartWeakEnergyDensity g f α ψ v
          (fun k m z => fderiv ℝ (v k) z (EuclideanSpace.single m 1)) z) =
        ∫ z in Ω, chartWeakEnergyDensity g f α ψ (energyChartComponent α U)
          (fun k m z => fderiv ℝ (energyChartComponent α U k) z (EuclideanSpace.single m 1)) z := by
  obtain ⟨v, hv, hev⟩ :=
    variational_solution_smooth_chart_representative h D U V hV α hΩ hc hs hD
  have hp2 : (1 : ℝ≥0∞) ≤ 2 := by norm_num
  have hgrad : ∀ k m,
      (fun z => (energyChartRepresentative_witness h α hΩ hc hs V k).weakGrad z m)
        =ᵐ[volume.restrict Ω] fun z => fderiv ℝ (v k) z (EuclideanSpace.single m 1) := by
    intro k m
    have hw := MemW1pWitness.weakGrad_ae_eq_smoothGradField hp2 hΩ
      ((energyChartRepresentative_witness h α hΩ hc hs V k).congr (hev k))
      ((hv k).of_le (by simp))
    filter_upwards [hw] with z hz
    exact congrArg (fun w : Euc => w m) hz
  refine ⟨v, hv, hev, hgrad, fun ψ hψ hψc hψΩ => ?_⟩
  rw [← variational_solution_covariant_chart_pde h D U V hV α hΩ hc hs hD hψ hψc hψΩ]
  refine integral_congr_ae ?_
  filter_upwards [ae_all_iff.mpr hev, ae_all_iff.mpr fun k => ae_all_iff.mpr (hgrad k)]
    with z h1 h2
  have hcov : chartWeakCovariant g α v
      (fun k m z => fderiv ℝ (v k) z (EuclideanSpace.single m 1)) z =
      chartWeakCovariant g α (energyChartRepresentative h α hΩ hc hs V)
        (fun k m z => (energyChartRepresentative_witness h α hΩ hc hs V k).weakGrad z m) z := by
    funext i
    funext k
    simp only [chartWeakCovariant, h1, h2]
  unfold chartWeakEnergyDensity
  rw [hcov]

/-- The zero-Dirichlet variational solution on a soliton sublevel: on every relatively
compact chart domain inside the sublevel its components have smooth representatives which
satisfy the covariant weak system with classical derivatives. -/
theorem steady_sublevel_dirichlet_smooth_chart_pde
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) (p : M) (U : SmoothVectorField M) (R : ℝ) :
    ∃ V : DirichletEnergySpace g f {x | shiftedPotential f p x < R},
      (∀ φ : VectorEnergyTest g f,
        tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ {x | shiftedPotential f p x < R} →
        ⟪(V : VectorEnergySpace g f), φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field) ∧
      ∀ (α : M) (Ω : Set Euc) (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
        (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target),
        (∀ z ∈ Ω, shiftedPotential f p (energyChartPoint α z) < R) →
        ∃ v : Fin 3 → Euc → ℝ, (∀ k, ContDiffOn ℝ ∞ (v k) Ω) ∧
          (∀ k, energyChartRepresentative h α hΩ hc hs (V : VectorEnergySpace g f) k
            =ᵐ[volume.restrict Ω] v k) ∧
          ∀ ψ : Euc → Base, ContDiff ℝ ∞ ψ → HasCompactSupport ψ → tsupport ψ ⊆ Ω →
            (∫ z in Ω, chartWeakEnergyDensity g f α ψ v
              (fun k m z => fderiv ℝ (v k) z (EuclideanSpace.single m 1)) z) =
            ∫ z in Ω, chartWeakEnergyDensity g f α ψ (energyChartComponent α U)
              (fun k m z => fderiv ℝ (energyChartComponent α U k) z
                (EuclideanSpace.single m 1)) z := by
  obtain ⟨V, hV, _⟩ := steady_sublevel_dirichlet_energy_solution h p U R
  refine ⟨V, hV, fun α Ω hΩ hc hs hD => ?_⟩
  obtain ⟨v, hv, hev, _, hpde⟩ :=
    variational_solution_smooth_chart_pde h _ U V hV α hΩ hc hs hD
  exact ⟨v, hv, hev, hpde⟩

end BryantVerification.VectorTransport
