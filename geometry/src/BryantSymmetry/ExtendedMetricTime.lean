import BryantSymmetry.NormalizedMetricExtensions
import DifferentialGeometry.Geometry.Flow.RicciFlow.Compactness.Fields.Equation
import DifferentialGeometry.Geometry.Connection.ChartBridge.Curvature.BasisIdentityOffCenter
import Mathlib.Analysis.Calculus.MeanValue

noncomputable section
set_option autoImplicit false
open Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.Symmetry
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)

/-- This is the evolution of the actual metric extension, on the region where
the bump is one. The spatial frame does not depend on time. -/
theorem extended_chartGram_time_derivative (k : ℕ) (a b t : ℝ)
    (hwin : Icc a b ⊆ X.D.regular) (ht : t ∈ Icc a b) (α : P.M)
    (y : ThreeSpace) (hy : y ∈ (extChartAt I3 α).target)
    (hgrow : (extChartAt I3 α).symm y ∈ bf.grow k)
    (i j : Fin (Module.finrank ℝ ThreeSpace)) :
    HasDerivWithinAt (fun s => chartGramOnE (gSeqExt Phi R bf hsrc htgt k s) α i j y)
      (-2 * chartRicciTensor (gSeqExt Phi R bf hsrc htgt k t) α i j y) (Icc a b) t := by
  let x := (extChartAt I3 α).symm y
  have hx : x ∈ (extChartAt I3 α).source := (extChartAt I3 α).map_target hy
  have hd := gSeqExt_pde Phi R bf hsrc htgt k a b t hwin ht x hgrow
    (chartBasisVecFiber (I := I3) α i x) (chartBasisVecFiber (I := I3) α j x)
  have hgood : x ∈ chartLeviCivitaGoodSet (I := I3) α := by
    rwa [chartLeviCivitaGoodSet_eq_extChartAt_source]
  rw [ricciTensor_chartBasisVec_alpha_eq _ α i j hgood, (extChartAt I3 α).right_inv hy] at hd
  exact hd

theorem extended_chartGram_time_bound (k : ℕ) {a b S : ℝ}
    (hwin : Icc a b ⊆ X.D.regular) (α : P.M)
    (y : ThreeSpace) (hy : y ∈ (extChartAt I3 α).target)
    (hgrow : (extChartAt I3 α).symm y ∈ bf.grow k)
    (hRic : ∀ t ∈ Icc a b, ∀ i j : Fin (Module.finrank ℝ ThreeSpace),
      |chartRicciTensor (gSeqExt Phi R bf hsrc htgt k t) α i j y| ≤ S)
    {s t : ℝ} (hs : s ∈ Icc a b) (ht : t ∈ Icc a b)
    (i j : Fin (Module.finrank ℝ ThreeSpace)) :
    |chartGramOnE (gSeqExt Phi R bf hsrc htgt k t) α i j y -
      chartGramOnE (gSeqExt Phi R bf hsrc htgt k s) α i j y| ≤ 2*S*|t-s| := by
  have hd := fun u hu => extended_chartGram_time_derivative Phi R bf hsrc htgt k a b u hwin hu α y hy hgrow i j
  have hb (u : ℝ) (hu : u ∈ Icc a b) :
      ‖-2 * chartRicciTensor (gSeqExt Phi R bf hsrc htgt k u) α i j y‖ ≤ 2*S := by
    rw [norm_mul, Real.norm_eq_abs, show |(-2:ℝ)| = 2 by norm_num, Real.norm_eq_abs]
    exact mul_le_mul_of_nonneg_left (hRic u hu i j) (by norm_num)
  simpa only [Real.norm_eq_abs] using
    Convex.norm_image_sub_le_of_norm_hasDerivWithin_le hd hb (convex_Icc a b) hs ht

end BryantVerification.Symmetry
