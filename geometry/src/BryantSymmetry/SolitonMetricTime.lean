import BryantSymmetry.SolitonNormalizedFields
import DifferentialGeometry.Geometry.Flow.RicciFlow.Scaling.Parabolic
import DifferentialGeometry.Geometry.Flow.RicciFlow.Evolution.Metric.Evolution
import Mathlib.Analysis.Calculus.MeanValue

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}

/-- The already constructed normalized metric is an actual parabolic rescaling
of the eternal solution. No new evolution equation is assumed. -/
def normalizedSolitonSolution (flow : EternalRicciFlow g f) (r : ℝ) (hr : 0<r) :=
  parabolicSolution flow.solution 0 r⁻¹ (inv_pos.mpr hr) (mem_univ 0)

theorem normalizedSolitonSolution_metric (flow : EternalRicciFlow g f)
    {r : ℝ} (hr : 0<r) (t : ℝ) :
    (normalizedSolitonSolution flow r hr).base.metric t=
      normalizedSolitonMetric flow r hr t := by
  simp [normalizedSolitonSolution,parabolicSolution_metric,parabolicTime,
    normalizedSolitonMetric,div_inv_eq_mul,mul_comm]

theorem normalizedSolitonSolution_isSolution (flow : EternalRicciFlow g f)
    {r : ℝ} (hr : 0<r) :
    IsSolutionOn (normalizedSolitonSolution flow r hr) := by
  exact parabolicSolution_isSolutionOn flow.solution flow.isSolution 0 r⁻¹
    (inv_pos.mpr hr) (mem_univ 0)

theorem normalizedSolitonMetric_hasDerivAt (flow : EternalRicciFlow g f)
    {r : ℝ} (hr : 0<r) (t : ℝ) (x : M) (v w : TangentSpace (model 3) x) :
    HasDerivAt (fun s => (normalizedSolitonMetric flow r hr s).inner x v w)
      (-2*ricciTensor (normalizedSolitonMetric flow r hr t) x v w) t := by
  have hd := ((flow.equation (r*t) x v w).comp t
    ((hasDerivAt_id t).const_mul r)).const_mul r⁻¹
  simpa [normalizedSolitonMetric,scaleMetric_inner,ricciTensor_scaleMetric,
    mul_assoc,mul_left_comm,mul_comm,ne_of_gt hr] using hd

/-- Actual inverse metric components in one fixed spatial coordinate frame. -/
def normalizedSolitonInverse (flow : EternalRicciFlow g f) (r : ℝ) (hr : 0<r)
    (p : M) := coordInv (normalizedSolitonSolution flow r hr) p

theorem normalizedSolitonInverse_hasDerivAt (flow : EternalRicciFlow g f)
    {r : ℝ} (hr : 0<r) (p : M) (t : ℝ) (x : M)
    (hx : x ∈ coordinateFrameSet (I := model 3) p)
    (i j : CoordinateIdx (Model 3)) :
    HasDerivAt (fun s => normalizedSolitonInverse flow r hr p s x i j)
      (2*raisedRicciCompInFrame (normalizedSolitonSolution flow r hr)
        (normalizedSolitonInverse flow r hr p) (coordinateFrameAt (I := model 3) p)
        t x i j) t := by
  let tt : RealTimeInterval.RegularTime
      (parabolicInterval eternalTime 0 r⁻¹ (mem_univ 0)) := ⟨t,mem_univ _⟩
  have hd := coordInvEvolution (normalizedSolitonSolution flow r hr)
    (normalizedSolitonSolution_isSolution flow hr) p tt x hx i j
  have he : (parabolicInterval eternalTime 0 r⁻¹ (mem_univ 0)).carrier=univ := rfl
  rw [he] at hd
  simpa only [inverseMetricEvolutionRHSInFrame,normalizedSolitonInverse,tt] using
    hd.hasDerivAt univ_mem

/-- A finite coordinate contraction estimate, with no derivative assumptions. -/
theorem twice_raised_entry_bound {Idx : Type*} [Fintype Idx]
    (A R : Idx → Idx → ℝ) {L K : ℝ} (hL : 0≤L) (hK : 0≤K)
    (hA : ∀ i j, |A i j|≤L) (hR : ∀ i j, |R i j|≤K) (i j : Idx) :
    |2*∑ a, ∑ b, A i a*A j b*R a b|≤
      2*(Fintype.card Idx : ℝ)^2*L^2*K := by
  have hh : ‖∑ a, ∑ b, A i a*A j b*R a b‖≤
      (Fintype.card Idx : ℝ)^2*L^2*K := by
    calc
      ‖∑ a, ∑ b, A i a*A j b*R a b‖≤∑ a, ‖∑ b, A i a*A j b*R a b‖ :=
        norm_sum_le _ _
      _ ≤ ∑ a, ∑ b, ‖A i a*A j b*R a b‖ :=
        Finset.sum_le_sum (fun _ _ => norm_sum_le _ _)
      _ ≤ ∑ _a : Idx, ∑ _b : Idx, L*L*K := by
        apply Finset.sum_le_sum
        intro a _
        apply Finset.sum_le_sum
        intro b _
        simp only [norm_mul,Real.norm_eq_abs]
        exact (mul_le_mul_of_nonneg_left (hR a b)
          (mul_nonneg (abs_nonneg _) (abs_nonneg _))).trans
            (mul_le_mul_of_nonneg_right
              (mul_le_mul (hA i a) (hA j b) (abs_nonneg _) hL) hK)
      _ = (Fintype.card Idx : ℝ)^2*L^2*K := by simp; ring
  rw [abs_mul,abs_of_pos (by norm_num : (0:ℝ)<2)]
  rw [Real.norm_eq_abs] at hh
  nlinarith

/-- Temporal Lipschitz control of the genuine principal coefficients follows
from their Ricci-flow equation and C0 inverse-metric/curvature bounds. -/
theorem normalizedSolitonInverse_time_bound (flow : EternalRicciFlow g f)
    {r : ℝ} (hr : 0<r) (p x : M)
    (hx : x ∈ coordinateFrameSet (I := model 3) p)
    {J : Set ℝ} (hJ : Convex ℝ J) {L K : ℝ} (hL : 0≤L) (hK : 0≤K)
    (hA : ∀ t ∈ J, ∀ i j, |normalizedSolitonInverse flow r hr p t x i j|≤L)
    (hR : ∀ t ∈ J, ∀ i j,
      |ricciCompInFrame (normalizedSolitonSolution flow r hr)
        (coordinateFrameAt (I := model 3) p) t x i j|≤K)
    {s t : ℝ} (hs : s ∈ J) (ht : t ∈ J) (i j : CoordinateIdx (Model 3)) :
    |normalizedSolitonInverse flow r hr p t x i j-
      normalizedSolitonInverse flow r hr p s x i j|≤18*L^2*K*|t-s| := by
  have hd := fun u => normalizedSolitonInverse_hasDerivAt flow hr p u x hx i j
  have hb (u : ℝ) (hu : u ∈ J) :
      ‖2*raisedRicciCompInFrame (normalizedSolitonSolution flow r hr)
        (normalizedSolitonInverse flow r hr p) (coordinateFrameAt (I := model 3) p)
        u x i j‖≤18*L^2*K := by
    rw [Real.norm_eq_abs,raisedRicciCompInFrame_apply]
    have hh := twice_raised_entry_bound
      (normalizedSolitonInverse flow r hr p u x)
      (ricciCompInFrame (normalizedSolitonSolution flow r hr)
        (coordinateFrameAt (I := model 3) p) u x)
      hL hK (hA u hu) (hR u hu) i j
    have hc : Fintype.card (CoordinateIdx (𝕜 := ℝ) (Model 3))=3 := by
      norm_num [CoordinateIdx,Model]
    simpa only [hc,Nat.cast_ofNat,show (2:ℝ)*3^2=18 by norm_num,mul_assoc] using hh
  have hh := Convex.norm_image_sub_le_of_norm_hasDerivWithin_le
    (fun u _ => (hd u).hasDerivWithinAt) hb hJ hs ht
  simpa only [Real.norm_eq_abs] using hh

end BryantVerification.VectorTransport
