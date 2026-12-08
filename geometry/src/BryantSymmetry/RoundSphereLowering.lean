import BryantSymmetry.RoundSphereCoordinates
import DifferentialGeometry.Analysis.Elliptic.Regularity.Bochner.PolarisedLpSmooth
import DifferentialGeometry.Analysis.Elliptic.Regularity.LaplacianDomain.Variational.ArbitraryTest
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.SurfaceEntropySquares
import DifferentialGeometry.Geometry.Connection.ChartBridge.Metric.OrthonormalComponents
import DifferentialGeometry.Geometry.Curvature.RoundSphere

/-!
# The lowering operator of the round two-sphere

Let `ψ` be a smooth function on the round unit sphere with `Δψ = -λψ`, `λ = a (a + 1)`, and let
`x_w = ⟪w, ·⟫` be a coordinate function (Part 91: `Hess x_w = -x_w g₀`, `Δx_w = -2 x_w`). The
lowering operator

  `L_w ψ = ⟨∇x_w, ∇ψ⟩ + a x_w ψ`

satisfies `Δ(L_w ψ) = -a (a - 1) L_w ψ` (`laplacian_lowering`): by the polarised Bochner formula
of the library, `Δ⟨∇x_w, ∇ψ⟩ = ⟨∇x_w, ∇Δψ⟩ + ⟨∇ψ, ∇Δx_w⟩ + 2 ⟨Hess x_w, Hess ψ⟩ + 2 Ric(∇x_w, ∇ψ)`
with `⟨Hess x_w, Hess ψ⟩ = -x_w Δψ` and `Ric = g₀`, so `Δ⟨∇x_w, ∇ψ⟩ = -λ⟨∇x_w, ∇ψ⟩ + 2λ x_w ψ`;
and `Δ(x_w ψ) = -(λ + 2) x_w ψ + 2⟨∇x_w, ∇ψ⟩`. Moreover `Σ_i x_i L_i ψ = a ψ` for an orthonormal
basis (`sum_coord_lowering`), since `Σ_i x_i ∇x_i = 0` and `Σ_i x_i² = 1`.

This is the tool for the spectrum of the round sphere below `6` (next module): it lowers an
eigenvalue `a (a + 1)` to `(a - 1) a`.
-/

noncomputable section
open Bundle Manifold Set Metric
open scoped Manifold ContDiff InnerProductSpace RealInnerProductSpace
set_option maxHeartbeats 1600000

namespace BryantVerification.RoundSphere
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.Analysis.Laplacian DifferentialGeometry.Analysis.Laplacian.HessianPairingChart
open BryantVerification.SphereKilling

local notation "g₀" => roundMetric (E := E3) (n := 2)
local notation "x[" w "]" => innerCoordFun (E := E3) (n := 2) w

/-- The gradient of a smooth function is a differentiable section. -/
theorem gradFun_mdifferentiableAt {f : S2 → ℝ} (hf : ContMDiff (𝓡 2) 𝓘(ℝ, ℝ) ∞ f) (x : S2) :
    MDifferentiableAt (𝓡 2) (𝓡 2).tangent
      (fun y => (TotalSpace.mk' (EuclideanSpace ℝ (Fin 2)) y (gradFun g₀ f y))) x :=
  ((Connection.gradFun_contMDiff_total_section g₀ hf) x).mdifferentiableAt (by simp)

/-- The Hessian is additive. -/
theorem hessFun_add_smooth {f h : S2 → ℝ} (hf : ContMDiff (𝓡 2) 𝓘(ℝ, ℝ) ∞ f)
    (hh : ContMDiff (𝓡 2) 𝓘(ℝ, ℝ) ∞ h) (x : S2) (v u : TangentSpace (𝓡 2) x) :
    hessFun g₀ (fun y => f y + h y) x v u = hessFun g₀ f x v u + hessFun g₀ h x v u := by
  rw [hessFun_eq_cov_grad g₀ (f := fun y => f y + h y) (hf.add hh) x v u,
    hessFun_eq_cov_grad g₀ hf x v u,
    hessFun_eq_cov_grad g₀ hh x v u]
  have hgrad : (fun b => gradFun g₀ (fun y => f y + h y) b) =
      (fun b => gradFun g₀ f b) + (fun b => gradFun g₀ h b) := by
    funext b
    exact Connection.gradFun_add g₀ ((hf b).mdifferentiableAt (by simp))
      ((hh b).mdifferentiableAt (by simp))
  rw [hgrad, (LeviCivita g₀).isCovariantDerivativeOnUniv.add (gradFun_mdifferentiableAt hf x)
    (gradFun_mdifferentiableAt hh x)]
  simp only [add_apply, map_add]

/-- The Hessian of a difference. -/
theorem hessFun_sub_smooth {f h : S2 → ℝ} (hf : ContMDiff (𝓡 2) 𝓘(ℝ, ℝ) ∞ f)
    (hh : ContMDiff (𝓡 2) 𝓘(ℝ, ℝ) ∞ h) (x : S2) (v u : TangentSpace (𝓡 2) x) :
    hessFun g₀ (fun y => f y - h y) x v u = hessFun g₀ f x v u - hessFun g₀ h x v u := by
  have hneg : ContMDiff (𝓡 2) 𝓘(ℝ, ℝ) ∞ ((-1 : ℝ) • h) :=
    ContMDiff.smul (contMDiff_const : ContMDiff (𝓡 2) 𝓘(ℝ, ℝ) ∞ (fun _ : S2 => (-1 : ℝ))) hh
  have heq : (fun y => f y - h y) = fun y => f y + ((-1 : ℝ) • h) y := by
    funext y
    simp only [Pi.smul_apply, smul_eq_mul]
    ring
  rw [heq, hessFun_add_smooth hf hneg]
  have hs : hessFun g₀ ((-1 : ℝ) • h) x v u = -(hessFun g₀ h x v u) := by
    rw [hessFun_smul, Pi.smul_apply]
    change (-1 : ℝ) * (hessFun g₀ h x v u) = _
    ring
  rw [hs]
  ring

/-- The Hessian tensor on a frame. -/
theorem hessTensorAt_frame (F : S2 → ℝ) (x : S2) (e : Fin 2 → TangentSpace (𝓡 2) x) :
    hessTensorAt g₀ F x e = hessFun g₀ F x (e 0) (e 1) := rfl

/-- A sum over the maps `Fin 2 → ι` is a double sum. -/
theorem sum_fin_two_fun {ι : Type*} [Fintype ι] (G : ι → ι → ℝ) :
    ∑ m : Fin 2 → ι, G (m 0) (m 1) = ∑ i, ∑ j, G i j := by
  rw [← Fintype.sum_prod_type']
  exact Fintype.sum_equiv (piFinTwoEquiv fun _ => ι) _ _ (fun m => rfl)

/-- The squared Frobenius norm of the Hessian in an orthonormal frame. -/
theorem chartHessFrobeniusSq_eq_frame (F : C^∞⟮𝓡 2, S2; ℝ⟯) (x : S2) {ι : Type*} [Fintype ι]
    [DecidableEq ι] (B : Module.Basis ι ℝ (TangentSpace (𝓡 2) x))
    (hB : ∀ i j, (g₀).inner x (B i) (B j) = if i = j then (1 : ℝ) else 0) :
    chartHessFrobeniusSq g₀ F x = ∑ i, ∑ j, (hessFun g₀ F x (B i) (B j)) ^ 2 := by
  rw [← PDE.RicciFlow.Perelman.KappaSolutions.surfaceEntropy_hessian_norm_eq_chart g₀ F x,
    ← compNormSqMulti_orthoBasis_eq_normSq0S g₀ B hB]
  unfold Tensor0SBundle.compNormSqMulti
  exact sum_fin_two_fun (fun i j => (hessFun g₀ F x (B i) (B j)) ^ 2)

/-- **The Hessian pairing in an orthonormal frame**:
`⟨Hess φ, Hess v⟩ = Σ_{i,j} Hess φ(e_i, e_j) Hess v(e_i, e_j)`. -/
theorem hessPairingChart_eq_frame (φ v : C^∞⟮𝓡 2, S2; ℝ⟯) (x : S2) {ι : Type*} [Fintype ι]
    [DecidableEq ι] (B : Module.Basis ι ℝ (TangentSpace (𝓡 2) x))
    (hB : ∀ i j, (g₀).inner x (B i) (B j) = if i = j then (1 : ℝ) else 0) :
    hessPairingChart g₀ φ v x =
      ∑ i, ∑ j, hessFun g₀ φ x (B i) (B j) * hessFun g₀ v x (B i) (B j) := by
  rw [HessianPairingChart.hessPairingChart_def]
  have hadd : chartHessFrobeniusSq g₀ (fun y => φ y + v y) x =
      ∑ i, ∑ j, (hessFun g₀ (fun y => φ y + v y) x (B i) (B j)) ^ 2 :=
    chartHessFrobeniusSq_eq_frame ⟨fun y => φ y + v y, φ.contMDiff.add v.contMDiff⟩ x B hB
  have hsub : chartHessFrobeniusSq g₀ (fun y => φ y - v y) x =
      ∑ i, ∑ j, (hessFun g₀ (fun y => φ y - v y) x (B i) (B j)) ^ 2 :=
    chartHessFrobeniusSq_eq_frame ⟨fun y => φ y - v y, φ.contMDiff.sub v.contMDiff⟩ x B hB
  rw [hadd, hsub]
  simp only [hessFun_add_smooth φ.contMDiff v.contMDiff,
    hessFun_sub_smooth φ.contMDiff v.contMDiff]
  rw [← Finset.sum_sub_distrib, Finset.sum_div]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← Finset.sum_sub_distrib, Finset.sum_div]
  refine Finset.sum_congr rfl fun j _ => ?_
  ring

/-- **The Hessian pairing with a coordinate function**: `⟨Hess x_w, Hess ψ⟩ = -x_w Δψ`. -/
theorem hessPairingChart_coord (w : E3) (ψ : C^∞⟮𝓡 2, S2; ℝ⟯) (x : S2) :
    hessPairingChart g₀ x[w] ψ x = -(⟪w, (x : E3)⟫ * ΔG g₀ ψ x) := by
  classical
  obtain ⟨B, hB⟩ := Tensor0SBundle.exists_orthonormal_basis (I := 𝓡 2) g₀ x
  rw [hessPairingChart_eq_frame x[w] ψ x B hB]
  simp only [hessFun_coord, hB]
  have hdiag : ∀ i, ∑ j, -(⟪w, (x : E3)⟫ * (if i = j then (1 : ℝ) else 0)) *
      hessFun g₀ ψ x (B i) (B j) = -(⟪w, (x : E3)⟫ * hessFun g₀ ψ x (B i) (B i)) := by
    intro i
    rw [Finset.sum_eq_single i]
    · simp
    · intro j _ hji
      simp [Ne.symm hji]
    · intro hi
      exact absurd (Finset.mem_univ i) hi
  rw [Finset.sum_congr rfl fun i _ => hdiag i, Finset.sum_neg_distrib, ← Finset.mul_sum,
    ← laplacian_eq_sum_hessFun g₀ _ ψ.contMDiff x B hB, laplacian_levi_eq g₀ ψ.contMDiff x]
  rfl

/-- `⟨∇x_w, ∇ψ⟩` as a smooth function. -/
def gradPair (w : E3) (ψ : C^∞⟮𝓡 2, S2; ℝ⟯) : C^∞⟮𝓡 2, S2; ℝ⟯ :=
  ⟨fun y => (g₀).inner y (gradFun g₀ x[w] y) (gradFun g₀ ψ y),
    BochnerPolarisedLpSmooth.contMDiff_g_inner_grad_phi_grad_v g₀ x[w] ψ⟩

theorem gradPair_apply (w : E3) (ψ : C^∞⟮𝓡 2, S2; ℝ⟯) (x : S2) :
    gradPair w ψ x = ⟪w, dIncl (n := 2) x (gradFun g₀ ψ x)⟫ :=
  inner_gradFun_coord w x _

/-- The gradient of a constant multiple. -/
theorem gradFun_eq_smul {f h : S2 → ℝ} {c : ℝ} (hfh : f = c • h)
    (hh : ContMDiff (𝓡 2) 𝓘(ℝ, ℝ) ∞ h) (x : S2) :
    gradFun g₀ f x = c • gradFun g₀ h x := by
  rw [hfh]
  exact Connection.gradFun_const_smul g₀ c ((hh x).mdifferentiableAt (by simp))

/-- **The Laplacian of `⟨∇x_w, ∇ψ⟩`** for an eigenfunction `Δψ = -λψ`:
`Δ⟨∇x_w, ∇ψ⟩ = -λ⟨∇x_w, ∇ψ⟩ + 2λ x_w ψ`. -/
theorem laplacian_gradPair {lam : ℝ} (w : E3) (ψ : C^∞⟮𝓡 2, S2; ℝ⟯)
    (hψ : ∀ y, ΔG g₀ ψ y = -lam * ψ y) (x : S2) :
    ΔG g₀ (gradPair w ψ) x = -lam * gradPair w ψ x + 2 * lam * (⟪w, (x : E3)⟫ * ψ x) := by
  have hB := BochnerPolarisedLpSmooth.bochner_polarised_pointwise g₀ x[w] ψ x
  change ΔG g₀ (gradPair w ψ) x = _ at hB
  have hΔψ : ΔG g₀ ψ = (-lam) • (ψ : S2 → ℝ) := by
    funext y
    rw [hψ y]
    rfl
  have hΔx : ΔG g₀ x[w] = (-2 : ℝ) • (x[w] : S2 → ℝ) := by
    funext y
    rw [laplacian_coord]
    change -(2 * ⟪w, (y : E3)⟫) = -2 * ⟪w, (y : E3)⟫
    ring
  rw [hB, gradFun_eq_smul hΔψ ψ.contMDiff, gradFun_eq_smul hΔx (x[w]).contMDiff,
    hessPairingChart_coord, hψ x, ricciTensor_roundSphere]
  simp only [map_smul, smul_eq_mul]
  rw [(roundMetric (E := E3) (n := 2)).symm x (gradFun g₀ ψ x) (gradFun g₀ x[w] x)]
  change _ = -lam * (g₀).inner x (gradFun g₀ x[w] x) (gradFun g₀ ψ x) + _
  push_cast
  ring

/-- The product `x_{a w} ψ` as a smooth function. -/
def coordMul (a : ℝ) (w : E3) (ψ : C^∞⟮𝓡 2, S2; ℝ⟯) : C^∞⟮𝓡 2, S2; ℝ⟯ :=
  ⟨(x[a • w] : S2 → ℝ) * (ψ : S2 → ℝ), (x[a • w]).contMDiff.mul ψ.contMDiff⟩

/-- **The lowering operator** `L_w ψ = ⟨∇x_w, ∇ψ⟩ + a x_w ψ`. -/
def lowering (a : ℝ) (w : E3) (ψ : C^∞⟮𝓡 2, S2; ℝ⟯) : C^∞⟮𝓡 2, S2; ℝ⟯ :=
  gradPair w ψ + coordMul a w ψ

theorem lowering_apply (a : ℝ) (w : E3) (ψ : C^∞⟮𝓡 2, S2; ℝ⟯) (x : S2) :
    lowering a w ψ x = gradPair w ψ x + a * (⟪w, (x : E3)⟫ * ψ x) := by
  change gradPair w ψ x + ⟪a • w, (x : E3)⟫ * ψ x = _
  rw [real_inner_smul_left]
  ring

/-- **The lowering identity**: if `Δψ = -λψ` with `λ = a (a + 1)`, then
`Δ(L_w ψ) = -a (a - 1) L_w ψ`. -/
theorem laplacian_lowering {lam a : ℝ} (hlam : lam = a * (a + 1)) (w : E3)
    (ψ : C^∞⟮𝓡 2, S2; ℝ⟯) (hψ : ∀ y, ΔG g₀ ψ y = -lam * ψ y) (x : S2) :
    ΔG g₀ (lowering a w ψ) x = -(a * (a - 1)) * lowering a w ψ x := by
  have hprod := LaplacianDomainVariationalLimitGeneral.Δ_g_smul_eq g₀ (x[a • w]).contMDiff
    ψ.contMDiff x
  have e1 : ΔG g₀ ⟨(ψ : S2 → ℝ), ψ.contMDiff⟩ x = -lam * ψ x := hψ x
  have e2 : ΔG g₀ ⟨(x[a • w] : S2 → ℝ), (x[a • w]).contMDiff⟩ x =
      -(2 * ⟪a • w, (x : E3)⟫) := laplacian_coord (a • w) x
  rw [e1, e2, inner_gradFun_coord] at hprod
  change ΔG g₀ (coordMul a w ψ) x = _ at hprod
  rw [lowering_apply]
  unfold lowering
  rw [Δ_g_add, hprod, laplacian_gradPair w ψ hψ x, gradPair_apply]
  have hx : (x[a • w] : S2 → ℝ) x = a * ⟪w, (x : E3)⟫ := by
    change ⟪a • w, (x : E3)⟫ = _
    rw [real_inner_smul_left]
  rw [hx]
  simp only [real_inner_smul_left]
  rw [hlam]
  ring

/-- **The sum of the lowered functions**: `Σ_i x_i L_i ψ = a ψ` for an orthonormal basis. -/
theorem sum_coord_lowering (b : OrthonormalBasis (Fin (2 + 1)) ℝ E3) (a : ℝ)
    (ψ : C^∞⟮𝓡 2, S2; ℝ⟯) (x : S2) :
    ∑ i, ⟪b i, (x : E3)⟫ * lowering a (b i) ψ x = a * ψ x := by
  simp only [lowering_apply, gradPair_apply, mul_add]
  rw [Finset.sum_add_distrib]
  have h1 : ∑ i, ⟪b i, (x : E3)⟫ * ⟪b i, dIncl (n := 2) x (gradFun g₀ ψ x)⟫ = 0 := by
    have hs := b.sum_inner_mul_inner (x : E3) (dIncl (n := 2) x (gradFun g₀ ψ x))
    rw [inner_point_dIncl] at hs
    rw [← hs]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [real_inner_comm (b i) (x : E3)]
  have h2 : ∑ i, ⟪b i, (x : E3)⟫ * (a * (⟪b i, (x : E3)⟫ * ψ x)) =
      a * ψ x * ∑ i, ⟪(x : E3), b i⟫ * ⟪b i, (x : E3)⟫ := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [real_inner_comm (b i) (x : E3)]
    ring
  rw [h1, h2, b.sum_inner_mul_inner, inner_point_self]
  ring

end BryantVerification.RoundSphere
