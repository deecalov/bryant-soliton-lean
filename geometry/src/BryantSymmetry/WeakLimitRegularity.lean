import BryantSymmetry.EllipticSystemRegularity
import DifferentialGeometry.Analysis.Elliptic.Euclidean.WeakFormulation
import DifferentialGeometry.Analysis.Elliptic.Coefficients.Extension
import DifferentialGeometry.Analysis.Sobolev.Euclidean.WeakDerivative.Classical

/-! Functions of class `C¹` which satisfy a linear elliptic system weakly are smooth.

Let `a` be a smooth field of positive definite matrices and `β`, `γ` smooth coefficients on
an open set `U`, and let `w_k`, `k ∈ ι`, be functions of class `C¹` on `U` such that on a
ball `B` with closure in `U` the fields `a ∇w_k` have the weak divergence

    div (a ∇w_k) = - (Σ_{l,i} β_{k l i} ∂_i w_l + Σ_l γ_{k l} w_l)

(tested against smooth functions with compact support in the ball). Then all `w_k` are smooth
on the ball (`contDiffOn_of_c1_weak_system`).

This is the form in which the limit of a sequence of classical solutions converging in `C¹`
is obtained. The proof passes to the weak formulation of the library: the witnesses of
`W^{1,2}` with the classical gradient, the extension of the coefficients to a global smooth
elliptic form, the equivalence of the weak divergence with the weak identity for all test
functions of `H¹₀`, and `contDiffOn_of_weak_system`. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open DifferentialGeometry.Analysis DifferentialGeometry.Analysis.Sobolev
open DifferentialGeometry.Analysis.Sobolev.Euclidean
open DifferentialGeometry.Analysis.Sobolev.NirenbergEuclidean DeGiorgi
open DifferentialGeometry.Analysis.Laplacian.MetricExtension
open scoped ENNReal ContDiff Topology

namespace BryantVerification.EllipticSystem

variable {d : ℕ} [NeZero d] {ι : Type*} [Fintype ι]
local notation "E" => EuclideanSpace ℝ (Fin d)

/-- The lower order terms of the system with the classical derivatives. -/
def classicalSource (β : ι → ι → Fin d → E → ℝ) (γ : ι → ι → E → ℝ) (w : ι → E → ℝ)
    (k : ι) (x : E) : ℝ :=
  ∑ l, ∑ i, β k l i x * fderiv ℝ (w l) x (EuclideanSpace.single i 1) + ∑ l, γ k l x * w l x

omit [NeZero d] in
/-- The lower order terms with the classical derivatives are continuous. -/
theorem classicalSource_continuousOn {U : Set E} (hU : IsOpen U)
    (β : ι → ι → Fin d → E → ℝ) (γ : ι → ι → E → ℝ)
    (hβ : ∀ k l i, ContinuousOn (β k l i) U) (hγ : ∀ k l, ContinuousOn (γ k l) U)
    (w : ι → E → ℝ) (hw : ∀ k, ContDiffOn ℝ 1 (w k) U) (k : ι) :
    ContinuousOn (classicalSource β γ w k) U := by
  change ContinuousOn (fun x => ∑ l, ∑ i, β k l i x *
    fderiv ℝ (w l) x (EuclideanSpace.single i 1) + ∑ l, γ k l x * w l x) U
  exact (continuousOn_finsetSum _ fun l _ => continuousOn_finsetSum _ fun i _ =>
    (hβ k l i).mul (((hw l).continuousOn_fderiv_of_isOpen hU le_rfl).clm_apply
      continuousOn_const)).add
    (continuousOn_finsetSum _ fun l _ => (hγ k l).mul (hw l).continuousOn)

/-- **Functions of class `C¹` satisfying the system weakly are smooth.** -/
theorem contDiffOn_of_c1_weak_system {U : Set E} (hU : IsOpen U) {c : E} {R : ℝ}
    (hball : Metric.closedBall c R ⊆ U)
    (a : E → Matrix (Fin d) (Fin d) ℝ) (ha : ∀ i j, ContDiffOn ℝ ∞ (fun x => a x i j) U)
    (hpos : ∀ x ∈ U, (a x).PosDef)
    (β : ι → ι → Fin d → E → ℝ) (γ : ι → ι → E → ℝ)
    (hβ : ∀ k l i, ContDiffOn ℝ ∞ (β k l i) U) (hγ : ∀ k l, ContDiffOn ℝ ∞ (γ k l) U)
    (w : ι → E → ℝ) (hw : ∀ k, ContDiffOn ℝ 1 (w k) U)
    (hdiv : ∀ k, HasWeakDiv (fun x => -classicalSource β γ w k x)
      (fun x => matMulE (a x) (smoothGradField (w k) x)) (Metric.ball c R)) (k : ι) :
    ContDiffOn ℝ ∞ (w k) (Metric.ball c R) := by
  classical
  have hp : (1 : ℝ≥0∞) ≤ 2 := by norm_num
  have hopen : IsOpen (Metric.ball c R) := Metric.isOpen_ball
  have hsub : Metric.ball c R ⊆ U := Metric.ball_subset_closedBall.trans hball
  -- the witnesses with the classical gradient
  choose hW hWgrad using fun l =>
    exists_memW1pWitness_of_contDiffOn_closedBall hU (hw l) hball (2 : ℝ≥0∞)
  -- the global elliptic form and the coefficient on the ball
  obtain ⟨B, hBa, hBpos, -⟩ := exists_smoothEllipticBilinearForm_extension hU
    (isCompact_closedBall c R) hball a ha hpos
  obtain ⟨A, hA⟩ := ellipticCoeff_of_continuous_posDef_on_compact hopen.measurableSet
    Metric.ball_subset_closedBall (isCompact_closedBall c R) B.a
    (fun i j => (B.smooth_a i j).continuous.measurable)
    (fun i j => (B.smooth_a i j).continuous.continuousOn) (fun x _ => hBpos x)
  have hcoeff : ∀ x ∈ Metric.ball c R, ∀ i j : Fin d, A.a x i j = 1 * B.a x i j :=
    fun x _ i j => by rw [hA, one_mul]
  -- the chosen weak partial derivatives are the classical ones
  have hae : ∀ᵐ x ∂(volume.restrict (Metric.ball c R)), ∀ l i,
      chosenWeakPartialOrZero 2 i (w l) (Metric.ball c R) x =
        fderiv ℝ (w l) x (EuclideanSpace.single i 1) := by
    refine ae_all_iff.mpr fun l => ae_all_iff.mpr fun i => ?_
    have h1 := chosenWeakPartialOrZero_isWeakPartial_of_mem (hW l).memW1p i
    have e : (fun x => (hW l).weakGrad x i) =
        fun x => fderiv ℝ (w l) x (EuclideanSpace.single i 1) := funext fun x => hWgrad l x i
    have h2 : HasWeakPartialDeriv i (fun x => fderiv ℝ (w l) x (EuclideanSpace.single i 1))
        (w l) (Metric.ball c R) := by
      have h3 := (hW l).isWeakGrad i
      rwa [e] at h3
    have hL2 : MemLp (fun x => fderiv ℝ (w l) x (EuclideanSpace.single i 1)) 2
        (volume.restrict (Metric.ball c R)) := by
      have h3 := (hW l).weakGrad_component_memLp i
      rwa [e] at h3
    exact HasWeakPartialDeriv.ae_eq hopen h1 h2
      ((chosenWeakPartialOrZero_memLp_of_mem (hW l).memW1p i).locallyIntegrable hp)
      (hL2.locallyIntegrable hp)
  have hsrc_ae : ∀ k', systemSource β γ (fun _ _ => 0) w (Metric.ball c R) k'
      =ᵐ[volume.restrict (Metric.ball c R)] classicalSource β γ w k' := fun k' => by
    filter_upwards [hae] with x hx
    simp only [systemSource, classicalSource, hx, add_zero]
  -- the lower order terms are square integrable
  have hLp : ∀ {f : E → ℝ}, ContinuousOn f (Metric.closedBall c R) →
      MemLp f 2 (volume.restrict (Metric.ball c R)) := by
    intro f hf
    obtain ⟨Bd, hBd⟩ := (isCompact_closedBall c R).exists_bound_of_continuousOn hf
    have : IsFiniteMeasure (volume.restrict (Metric.ball c R)) :=
      isFiniteMeasure_restrict.mpr measure_ball_lt_top.ne
    apply MemLp.of_bound ((hf.mono Metric.ball_subset_closedBall).aestronglyMeasurable
      hopen.measurableSet) Bd
    filter_upwards [ae_restrict_mem hopen.measurableSet] with x hx
    exact hBd x (Metric.ball_subset_closedBall hx)
  have hcs : ∀ k', ContinuousOn (classicalSource β γ w k') (Metric.closedBall c R) :=
    fun k' => (classicalSource_continuousOn hU β γ (fun k l i => (hβ k l i).continuousOn)
      (fun k l => (hγ k l).continuousOn) w hw k').mono hball
  -- the weak identity for all test functions
  have hweak : ∀ k' v, MemH01 v (Metric.ball c R) →
      ∀ hv : MemW1pWitness 2 v (Metric.ball c R),
        bilinFormOfCoeff A (hW k') hv = ∫ x in Metric.ball c R,
          systemSource β γ (fun _ _ => 0) w (Metric.ball c R) k' x * v x
            ∂(volume : Measure E) := by
    intro k'
    have hf : MemLp (systemSource β γ (fun _ _ => 0) w (Metric.ball c R) k') 2
        (volume.restrict (Metric.ball c R)) := (hLp (hcs k')).ae_eq (hsrc_ae k').symm
    refine (bilinFormOfCoeff_eq_integral_iff_hasWeakDiv hopen (hW k') hf).mpr ?_
    refine (hdiv k').congr_ae ?_ ?_
    · filter_upwards [hsrc_ae k'] with x hx
      exact congrArg Neg.neg hx.symm
    · filter_upwards [ae_restrict_mem hopen.measurableSet] with x hx
      have h1 : A.a x = a x := by
        rw [hA]
        exact hBa x (Metric.ball_subset_closedBall hx)
      have h2 : (hW k').weakGrad x = smoothGradField (w k') x := by
        ext j
        exact hWgrad k' x j
      change matMulE (a x) (smoothGradField (w k') x) = matMulE (A.a x) ((hW k').weakGrad x)
      rw [h1, h2]
  exact contDiffOn_of_weak_system hopen B one_ne_zero hcoeff w hW
    (fun l => (hw l).continuousOn.mono hsub) β γ (fun _ _ => 0)
    (fun k' l i => (hβ k' l i).mono hsub) (fun k' l => (hγ k' l).mono hsub)
    (fun _ => contDiffOn_const) hweak k

end BryantVerification.EllipticSystem
