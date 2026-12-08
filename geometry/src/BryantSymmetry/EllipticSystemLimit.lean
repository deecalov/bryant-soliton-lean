import BryantSymmetry.C1SystemLimit
import BryantSymmetry.WeakDivergenceLimit
import DifferentialGeometry.Analysis.Sobolev.Euclidean.WeakDerivative.Divergence.Local

/-! Closure of a smooth elliptic system under convergence in `C¹`.
The weak identity is obtained from the classical equation by integration by parts,
passed to the limit, and upgraded back to the pointwise equation after regularization. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open DifferentialGeometry.Analysis DifferentialGeometry.Analysis.Sobolev
open DifferentialGeometry.Analysis.Sobolev.Euclidean
open DeGiorgi
open scoped Topology ContDiff

namespace BryantVerification.EllipticSystem

variable {d : ℕ} [NeZero d] {ι : Type*} [Fintype ι]
local notation "E" => EuclideanSpace ℝ (Fin d)

/-- The flux for the scalar principal part. -/
def classicalFlux (a : E → Matrix (Fin d) (Fin d) ℝ) (v : E → ℝ) (x : E) : E :=
  matMulE (a x) (smoothGradField v x)

/-- The divergence-form system, with all derivatives classical. -/
def classicalSystem (a : E → Matrix (Fin d) (Fin d) ℝ)
    (β : ι → ι → Fin d → E → ℝ) (γ : ι → ι → E → ℝ) (v : ι → E → ℝ)
    (k : ι) (x : E) : ℝ :=
  (∑ i, fderiv ℝ (fun y => classicalFlux a (v k) y i) x (EuclideanSpace.single i 1)) +
    classicalSource β γ v k x

omit [NeZero d] in
theorem classicalFlux_contDiffOn {U : Set E} (hU : IsOpen U)
    (a : E → Matrix (Fin d) (Fin d) ℝ) (ha : ∀ i j, ContDiffOn ℝ ∞ (fun x => a x i j) U)
    (v : E → ℝ) (hv : ContDiffOn ℝ ∞ v U) (i : Fin d) :
    ContDiffOn ℝ ∞ (fun x => classicalFlux a v x i) U := by
  change ContDiffOn ℝ ∞ (fun x => ∑ j, a x i j *
    fderiv ℝ v x (EuclideanSpace.single j 1)) U
  exact ContDiffOn.sum fun j _ => (ha i j).mul
    ((hv.fderiv_of_isOpen hU (by rw [ENat.coe_top_add_one])).clm_apply contDiffOn_const)

omit [NeZero d] in
/-- Classical solutions satisfy the weak identity. -/
theorem hasWeakDiv_of_classicalSystem {U : Set E} (hU : IsOpen U)
    (a : E → Matrix (Fin d) (Fin d) ℝ) (ha : ∀ i j, ContDiffOn ℝ ∞ (fun x => a x i j) U)
    (β : ι → ι → Fin d → E → ℝ) (γ : ι → ι → E → ℝ) (v : ι → E → ℝ)
    (hv : ∀ k, ContDiffOn ℝ ∞ (v k) U)
    (hpde : ∀ k x, x ∈ U → classicalSystem a β γ v k x = 0) (k : ι) :
    HasWeakDiv (fun x => -classicalSource β γ v k x) (classicalFlux a (v k)) U := by
  have hd := hasWeakDiv_of_contDiffOn hU
    (fun i => (classicalFlux_contDiffOn hU a ha (v k) (hv k) i).of_le (by simp))
  refine hd.congr_ae ?_ (Eventually.of_forall fun _ => rfl)
  filter_upwards [ae_restrict_mem hU.measurableSet] with x hx
  have he := hpde k x hx
  unfold classicalSystem at he
  linarith

omit [NeZero d] in
/-- A smooth weak solution satisfies the classical system at every point. -/
theorem classicalSystem_eq_zero_of_hasWeakDiv {U : Set E} (hU : IsOpen U)
    (a : E → Matrix (Fin d) (Fin d) ℝ) (ha : ∀ i j, ContDiffOn ℝ ∞ (fun x => a x i j) U)
    (β : ι → ι → Fin d → E → ℝ) (γ : ι → ι → E → ℝ)
    (hβ : ∀ k l i, ContinuousOn (β k l i) U) (hγ : ∀ k l, ContinuousOn (γ k l) U)
    (v : ι → E → ℝ) (hv : ∀ k, ContDiffOn ℝ ∞ (v k) U)
    (hdiv : ∀ k, HasWeakDiv (fun x => -classicalSource β γ v k x)
      (classicalFlux a (v k)) U) : ∀ k x, x ∈ U → classicalSystem a β γ v k x = 0 := by
  intro k x hx
  have he := (hdiv k).eqOn_sum_fderiv hU
    (classicalSource_continuousOn hU β γ hβ hγ v (fun l => (hv l).of_le (by simp)) k).neg
    (fun i => (classicalFlux_contDiffOn hU a ha (v k) (hv k) i).of_le (by simp)) hx
  unfold classicalSystem
  linarith

/-- Localize the ball regularity theorem at each point of an open domain. -/
theorem contDiffOn_of_c1_weak_system_open {U : Set E} (hU : IsOpen U)
    (a : E → Matrix (Fin d) (Fin d) ℝ) (ha : ∀ i j, ContDiffOn ℝ ∞ (fun x => a x i j) U)
    (hpos : ∀ x ∈ U, (a x).PosDef)
    (β : ι → ι → Fin d → E → ℝ) (γ : ι → ι → E → ℝ)
    (hβ : ∀ k l i, ContDiffOn ℝ ∞ (β k l i) U) (hγ : ∀ k l, ContDiffOn ℝ ∞ (γ k l) U)
    (w : ι → E → ℝ) (hw : ∀ k, ContDiffOn ℝ 1 (w k) U)
    (hdiv : ∀ k, HasWeakDiv (fun x => -classicalSource β γ w k x)
      (classicalFlux a (w k)) U) (k : ι) : ContDiffOn ℝ ∞ (w k) U := by
  intro x hx
  obtain ⟨r, hr, hball⟩ := Metric.isOpen_iff.mp hU x hx
  have hsub : Metric.closedBall x (r / 2) ⊆ U :=
    (Metric.closedBall_subset_ball (by linarith)).trans hball
  have hs := contDiffOn_of_c1_weak_system hU hsub a ha hpos β γ hβ hγ w hw
    (fun l => (hdiv l).restrict (Metric.ball_subset_closedBall.trans hsub)) k
  exact (hs.contDiffAt (Metric.isOpen_ball.mem_nhds (Metric.mem_ball_self (by linarith)))).contDiffWithinAt

omit [NeZero d] in
/-- The lower order terms converge uniformly if values and classical partials do. -/
theorem classicalSource_uniform_limit {K : Set E} (hK : IsCompact K)
    (β : ι → ι → Fin d → E → ℝ) (γ : ι → ι → E → ℝ)
    (hβ : ∀ k l i, ContinuousOn (β k l i) K) (hγ : ∀ k l, ContinuousOn (γ k l) K)
    (v : ℕ → ι → E → ℝ) (w : ι → E → ℝ)
    (hval : ∀ k, TendstoUniformlyOn (fun n => v n k) (w k) atTop K)
    (hder : ∀ k i, TendstoUniformlyOn (fun n x => fderiv ℝ (v n k) x (EuclideanSpace.single i 1))
      (fun x => fderiv ℝ (w k) x (EuclideanSpace.single i 1)) atTop K) (k : ι) :
    TendstoUniformlyOn (fun n => classicalSource β γ (v n) k)
      (classicalSource β γ w k) atTop K := by
  exact (uniform_limit_sum Finset.univ _ _ (fun l _ =>
    uniform_limit_sum Finset.univ _ _ (fun i _ =>
      uniform_limit_mul_coefficient hK (hder l i) (hβ k l i)))).add
    (uniform_limit_sum Finset.univ _ _ (fun l _ =>
      uniform_limit_mul_coefficient hK (hval l) (hγ k l)))

omit [NeZero d] in
/-- The principal fluxes converge uniformly under convergence of the partials. -/
theorem classicalFlux_uniform_limit {K : Set E} (hK : IsCompact K)
    (a : E → Matrix (Fin d) (Fin d) ℝ) (ha : ∀ i j, ContinuousOn (fun x => a x i j) K)
    (v : ℕ → E → ℝ) (w : E → ℝ)
    (hder : ∀ i, TendstoUniformlyOn (fun n x => fderiv ℝ (v n) x (EuclideanSpace.single i 1))
      (fun x => fderiv ℝ w x (EuclideanSpace.single i 1)) atTop K) (i : Fin d) :
    TendstoUniformlyOn (fun n x => classicalFlux a (v n) x i)
      (fun x => classicalFlux a w x i) atTop K := by
  exact uniform_limit_sum Finset.univ _ _ (fun j _ =>
    uniform_limit_mul_coefficient hK (hder j) (ha i j))

/-- **A `C¹` limit of classical solutions is smooth and solves the system pointwise.**
Convergence is required on a compact neighborhood of the domain so the actual classical
derivatives of the limit can be used, with no claim about derivatives on the boundary. -/
theorem smooth_classicalSystem_limit {U : Set E} (hU : IsOpen U) {K Ω : Set E}
    (hK : IsCompact K) (hKU : K ⊆ U) (hΩ : IsOpen Ω) (hΩK : Ω ⊆ K)
    (a : E → Matrix (Fin d) (Fin d) ℝ) (ha : ∀ i j, ContDiffOn ℝ ∞ (fun x => a x i j) U)
    (hpos : ∀ x ∈ U, (a x).PosDef)
    (β : ι → ι → Fin d → E → ℝ) (γ : ι → ι → E → ℝ)
    (hβ : ∀ k l i, ContDiffOn ℝ ∞ (β k l i) U) (hγ : ∀ k l, ContDiffOn ℝ ∞ (γ k l) U)
    (v : ℕ → ι → E → ℝ) (w : ι → E → ℝ)
    (hv : ∀ n k, ContDiffOn ℝ ∞ (v n k) U) (hw : ∀ k, ContDiffOn ℝ 1 (w k) U)
    (hval : ∀ k, TendstoUniformlyOn (fun n => v n k) (w k) atTop K)
    (hder : ∀ k i, TendstoUniformlyOn (fun n x => fderiv ℝ (v n k) x (EuclideanSpace.single i 1))
      (fun x => fderiv ℝ (w k) x (EuclideanSpace.single i 1)) atTop K)
    (hpde : ∀ n k x, x ∈ U → classicalSystem a β γ (v n) k x = 0) :
    (∀ k, ContDiffOn ℝ ∞ (w k) Ω) ∧
      ∀ k x, x ∈ Ω → classicalSystem a β γ w k x = 0 := by
  have hΩU : Ω ⊆ U := hΩK.trans hKU
  have hdiv : ∀ k, HasWeakDiv (fun x => -classicalSource β γ w k x)
      (classicalFlux a (w k)) Ω := by
    intro k
    refine hasWeakDiv_of_uniform_limits hK hΩ.measurableSet hΩK
      (fun n => classicalFlux a (v n k)) (fun n x => -classicalSource β γ (v n) k x)
      (classicalFlux a (w k)) (fun x => -classicalSource β γ w k x)
      (fun n i => (classicalFlux_contDiffOn hU a ha (v n k) (hv n k) i).continuousOn.mono hKU)
      (fun n => (classicalSource_continuousOn hU β γ
        (fun k l i => (hβ k l i).continuousOn) (fun k l => (hγ k l).continuousOn)
        (v n) (fun l => (hv n l).of_le (by simp)) k).neg.mono hKU)
      (classicalFlux_uniform_limit hK a (fun i j => (ha i j).continuousOn.mono hKU)
        _ _ (hder k))
      (classicalSource_uniform_limit hK β γ (fun k l i => (hβ k l i).continuousOn.mono hKU)
        (fun k l => (hγ k l).continuousOn.mono hKU) v w hval hder k |>.neg) ?_
    intro n
    exact (hasWeakDiv_of_classicalSystem hU a ha β γ (v n) (hv n) (hpde n) k).restrict hΩU
  have hs : ∀ k, ContDiffOn ℝ ∞ (w k) Ω :=
    contDiffOn_of_c1_weak_system_open hΩ a (fun i j => (ha i j).mono hΩU)
      (fun x hx => hpos x (hΩU hx)) β γ (fun k l i => (hβ k l i).mono hΩU)
      (fun k l => (hγ k l).mono hΩU) w (fun k => (hw k).mono hΩU) hdiv
  exact ⟨hs, classicalSystem_eq_zero_of_hasWeakDiv hΩ a (fun i j => (ha i j).mono hΩU)
    β γ (fun k l i => (hβ k l i).continuousOn.mono hΩU)
    (fun k l => (hγ k l).continuousOn.mono hΩU) w hs hdiv⟩

end BryantVerification.EllipticSystem
