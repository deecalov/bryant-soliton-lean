import BryantSymmetry.RestrictionHessian
import BryantSymmetry.LevelTangency
import DifferentialGeometry.Geometry.Operator.OrthonormalTrace
import DifferentialGeometry.Geometry.Metric.TensorInner.Tensor0S.Coordinates.MetricComparison

/-!
The Laplacian of the restriction of a function to a regular level of another function.
-/

noncomputable section
open Bundle Filter Manifold Set
open scoped Manifold Topology ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
namespace BryantVerification.LevelGeometry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Tensor0SBundle
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The algebra of the trace: the tangential trace is the full trace without the normal
term. -/
theorem restriction_laplacian_real {LN A B hψ hF Lψ LF p s Hψ HF : ℝ} (hs : 0 < s)
    (hLψ : Lψ = hψ + A) (hLF : LF = hF + B) (hhψ : hψ = Hψ / s) (hhF : hF = HF / s)
    (hLN : LN = A - B * p / s) :
    LN = Lψ - Hψ / s - (LF - HF / s) * p / s := by
  rw [hLN, hLψ, hLF, hhψ, hhF]
  field_simp
  ring

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]

omit [FiniteDimensional ℝ E] in
/-- A family which is orthonormal for the metric is linearly independent. -/
theorem linearIndependent_of_metric_orthonormal
    (g : SmoothRiemannianMetric I M) (x : M) {n : ℕ} (v : Fin n → TangentSpace I x)
    (hv : ∀ i j, g.inner x (v i) (v j) = if i = j then (1 : ℝ) else 0) :
    LinearIndependent ℝ v := by
  classical
  rw [Fintype.linearIndependent_iff]
  intro c hc i
  have h := congrArg (fun w => g.inner x (v i) w) hc
  simp only [map_sum, map_smul, smul_eq_mul, map_zero] at h
  simp only [hv, mul_ite, mul_one, mul_zero, Finset.sum_ite_eq, Finset.mem_univ, if_true] at h
  exact h

variable [I.Boundaryless] [T2Space M] [NeZero (Module.finrank ℝ E)]
  {EN : Type*} [NormedAddCommGroup EN] [NormedSpace ℝ EN] [FiniteDimensional ℝ EN]
  [NeZero (Module.finrank ℝ EN)]
  {HN : Type*} [TopologicalSpace HN] {IN : ModelWithCorners ℝ EN HN} [IN.Boundaryless]
  {N : Type*} [TopologicalSpace N] [ChartedSpace HN N] [IsManifold IN ∞ N] [T2Space N]

/-- The Laplacian of the restriction of `ψ` to a regular level of `F`: the ambient Laplacian
without the normal second derivative and without the mean curvature term. With the unit
normal `ν = ∇F / |∇F|` and the mean curvature `H = (ΔF - D²F(ν, ν)) / |∇F|` this is
`Δψ - D²ψ(ν, ν) - H ν(ψ)`. -/
theorem level_restriction_laplacian
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    (hmetric : ∀ y : N, ∀ u v : TangentSpace IN y,
      gM.inner (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y v) = gN.inner y u v)
    {F : M → ℝ} (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    {c : ℝ} (hlevel : ∀ z : N, F (ι z) = c)
    (hdim : Module.finrank ℝ E = Module.finrank ℝ EN + 1) (y : N)
    (hgrad : gradFun gM F (ι y) ≠ 0)
    {ψ : M → ℝ} (hψ : ContMDiff I 𝓘(ℝ, ℝ) ∞ ψ) :
    laplacian (LeviCivita gN) gN (ψ ∘ ι) y =
      laplacian (LeviCivita gM) gM ψ (ι y) -
        hessFun gM ψ (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)) /
          gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)) -
        (laplacian (LeviCivita gM) gM F (ι y) -
          hessFun gM F (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)) /
            gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y))) *
          gM.inner (ι y) (gradFun gM ψ (ι y)) (gradFun gM F (ι y)) /
          gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)) := by
  classical
  have hs0 : 0 < gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)) :=
    gM.pos (ι y) (gradFun gM F (ι y)) hgrad
  have hker := level_kernel_is_tangent_range gN gM hι hmetric hF hlevel hdim y hgrad
  obtain ⟨b, hb⟩ := exists_orthonormal_basis (I := IN) gN y
  let σ := Real.sqrt (gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)))
  have hσ : 0 < σ := Real.sqrt_pos.mpr hs0
  have hσ2 : σ * σ = gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)) :=
    Real.mul_self_sqrt hs0.le
  let ν : TangentSpace I (ι y) := σ⁻¹ • gradFun gM F (ι y)
  let v : Fin (Module.finrank ℝ (TangentSpace IN y) + 1) → TangentSpace I (ι y) :=
    Fin.cons ν (fun i => mfderiv IN I ι y (b i))
  have horthX (w : TangentSpace IN y) :
      gM.inner (ι y) (gradFun gM F (ι y)) (mfderiv IN I ι y w) = 0 := by
    rw [inner_gradFun, ← ContinuousLinearMap.comp_apply,
      ← mfderiv_comp y (hF.mdifferentiable (by simp) _) (hι.mdifferentiable (by simp) _)]
    have heq : F ∘ ι = fun _ => c := funext hlevel
    rw [heq]
    simp
  have hνν : gM.inner (ι y) ν ν = 1 := by
    change gM.inner (ι y) (σ⁻¹ • gradFun gM F (ι y)) (σ⁻¹ • gradFun gM F (ι y)) = 1
    simp only [map_smul, smul_apply, smul_eq_mul]
    rw [← hσ2]
    field_simp
  have hνt (w : TangentSpace IN y) : gM.inner (ι y) ν (mfderiv IN I ι y w) = 0 := by
    change gM.inner (ι y) (σ⁻¹ • gradFun gM F (ι y)) (mfderiv IN I ι y w) = 0
    simp only [map_smul, smul_apply, smul_eq_mul]
    rw [horthX w, mul_zero]
  have hv : ∀ i j, gM.inner (ι y) (v i) (v j) = if i = j then (1 : ℝ) else 0 := by
    intro i j
    induction i using Fin.cases with
    | zero =>
      induction j using Fin.cases with
      | zero => rw [if_pos rfl]; exact hνν
      | succ j =>
        rw [if_neg (Fin.succ_ne_zero j).symm]
        exact hνt (b j)
    | succ i =>
      induction j using Fin.cases with
      | zero =>
        rw [if_neg (Fin.succ_ne_zero i)]
        change gM.inner (ι y) (mfderiv IN I ι y (b i)) ν = 0
        rw [gM.symm]
        exact hνt (b i)
      | succ j =>
        change gM.inner (ι y) (mfderiv IN I ι y (b i)) (mfderiv IN I ι y (b j)) = _
        rw [hmetric y (b i) (b j), hb i j]
        simp only [Fin.succ_inj]
  have hli := linearIndependent_of_metric_orthonormal gM (ι y) v hv
  have : FiniteDimensional ℝ (TangentSpace I (ι y)) := inferInstanceAs (FiniteDimensional ℝ E)
  have hcard : Fintype.card (Fin (Module.finrank ℝ (TangentSpace IN y) + 1)) =
      Module.finrank ℝ (TangentSpace I (ι y)) := by
    rw [Fintype.card_fin]
    exact hdim.symm
  let B := basisOfLinearIndependentOfCardEqFinrank hli hcard
  have hB (i : Fin (Module.finrank ℝ (TangentSpace IN y) + 1)) : B i = v i :=
    congrFun (coe_basisOfLinearIndependentOfCardEqFinrank hli hcard) i
  have hBorth : ∀ i j, gM.inner (ι y) (B i) (B j) = if i = j then (1 : ℝ) else 0 := by
    intro i j
    rw [hB i, hB j]
    exact hv i j
  have hsum (Φ : M → ℝ) (hΦ : ContMDiff I 𝓘(ℝ, ℝ) ∞ Φ) :
      laplacian (LeviCivita gM) gM Φ (ι y) =
        hessFun gM Φ (ι y) ν ν +
          ∑ i, hessFun gM Φ (ι y) (mfderiv IN I ι y (b i)) (mfderiv IN I ι y (b i)) := by
    rw [laplacian_eq_sum_hessFun gM Φ hΦ (ι y) B hBorth, Fin.sum_univ_succ]
    simp only [hB]
    rfl
  have hνhess (Φ : M → ℝ) :
      hessFun gM Φ (ι y) ν ν =
        hessFun gM Φ (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)) /
          gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)) := by
    change hessFun gM Φ (ι y) (σ⁻¹ • gradFun gM F (ι y)) (σ⁻¹ • gradFun gM F (ι y)) = _
    simp only [map_smul, LinearMap.smul_apply, smul_eq_mul]
    rw [← hσ2]
    field_simp
  have hLN : laplacian (LeviCivita gN) gN (ψ ∘ ι) y =
      (∑ i, hessFun gM ψ (ι y) (mfderiv IN I ι y (b i)) (mfderiv IN I ι y (b i))) -
        (∑ i, hessFun gM F (ι y) (mfderiv IN I ι y (b i)) (mfderiv IN I ι y (b i))) *
          gM.inner (ι y) (gradFun gM ψ (ι y)) (gradFun gM F (ι y)) /
          gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)) := by
    rw [laplacian_eq_sum_hessFun gN (ψ ∘ ι) (hψ.comp hι) y b hb]
    simp only [level_restriction_hessian gN gM hι hmetric hF hlevel y hgrad hker hψ]
    rw [Finset.sum_sub_distrib, ← Finset.sum_div, ← Finset.sum_mul]
  exact restriction_laplacian_real hs0 (hsum ψ hψ) (hsum F hF) (hνhess ψ) (hνhess F) hLN

end BryantVerification.LevelGeometry
