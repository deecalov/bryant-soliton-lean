import BryantSymmetry.NormalizedChartSourceLp

noncomputable section
open Bundle Manifold MeasureTheory Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.ParabolicLp
open DifferentialGeometry BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Killing BryantVerification.EternalFlow BryantVerification.VectorTransport
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

/-- The actual normalized geometric sources, represented in common
space-time coordinates, tend to zero in L6. Inputs are geometric source
decay, a common coordinate norm comparison and measurability, not Lp data. -/
theorem normalizedChartSource_Lsix_vanishes (flow : EternalRicciFlow g f) (p : M)
    (r d : ℕ → ℝ) (V : ℕ → SmoothVectorField M) (chart : ℕ → ST3 → M)
    (coord : ∀ m, Fin 3 → ∀ z : ST3, TangentSpace (model 3) (chart m z) →L[ℝ] ℝ)
    {R κ B K : ℝ} (hR : 0 ≤ R) (hR1 : R ≤ 1) (hr : ∀ m, 1 ≤ r m)
    (hrinf : Tendsto r atTop atTop) (hκ : 0 < κ) (hB : 0 ≤ B) (hK : 0 ≤ K)
    (hd : ∀ m, (r m)^(15/32:ℝ) ≤ d m)
    (hm : ∀ m k, AEStronglyMeasurable ((parabolicCylinder R).indicator
      (normalizedChartSource flow (r m) (d m) (V m) (chart m) (coord m) k)) volume)
    (hwindow : ∀ m z, z ∈ parabolicCylinder R → κ*r m ≤ shiftedPotential f p (flow.phi (r m*z.fst) (chart m z)))
    (hsource : ∀ m z, z ∈ parabolicCylinder R →
      Real.sqrt (g.inner (flow.phi (r m*z.fst) (chart m z))
        (vectorDrift g f (V m) (flow.phi (r m*z.fst) (chart m z)))
        (vectorDrift g f (V m) (flow.phi (r m*z.fst) (chart m z)))) ≤
      B*(shiftedPotential f p (flow.phi (r m*z.fst) (chart m z)))^(-(9/16:ℝ)))
    (hcoord : ∀ m k z, z ∈ parabolicCylinder R → ∀ v,
      |coord m k z v| ≤ K*Real.sqrt ((normalizedSolitonMetric flow (r m) (by linarith [hr m]) z.fst).inner (chart m z) v v)) :
    (∀ m k, MemLp ((parabolicCylinder R).indicator
      (normalizedChartSource flow (r m) (d m) (V m) (chart m) (coord m) k)) 6 volume) ∧
    Tendsto (fun m => heatSystemValueNorm
      (normalizedChartSource flow (r m) (d m) (V m) (chart m) (coord m)) (parabolicCylinder R)) atTop (𝓝 0) := by
  have hh (m : ℕ) := normalizedChartSource_Lsix flow p (r m) (d m) (V m) (chart m) (coord m)
    hR hR1 (hr m) hκ hB hK (hd m) (hm m) (hwindow m) (hsource m) (hcoord m)
  refine ⟨fun m => (hh m).1, ?_⟩
  have hlim : Tendsto (fun m => (3*heatCylinderVolumeFactor 1*K*B*κ^(-(9/16:ℝ)))*(r m)^(-(1/32:ℝ))) atTop (𝓝 0) := by
    simpa only [mul_zero, Function.comp_apply] using ((tendsto_rpow_neg_atTop (by norm_num : (0:ℝ) < 1/32)).comp hrinf).const_mul
      (3*heatCylinderVolumeFactor 1*K*B*κ^(-(9/16:ℝ)))
  exact squeeze_zero (fun m => heatSystemValueNorm_nonneg _ _) (fun m => (hh m).2) hlim

end BryantVerification.ParabolicLp
