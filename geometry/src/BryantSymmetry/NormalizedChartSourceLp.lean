import BryantSymmetry.UniformHeatSystemRadius
import BryantSymmetry.FlowVectorRegularity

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

/-- Actual coordinate components of the normalized geometric source in a
common space-time chart. No Lp realization is supplied as input. -/
def normalizedChartSource (flow : EternalRicciFlow g f) (r d : ℝ) (V : SmoothVectorField M)
    (chart : ST3 → M) (coord : Fin 3 → ∀ z : ST3, TangentSpace (model 3) (chart z) →L[ℝ] ℝ)
    (k : Fin 3) (z : ST3) : ℂ :=
  (coord k z (normalizedSolitonSource flow r d V z.fst (chart z)) : ℂ)

theorem normalizedChartSource_Lsix (flow : EternalRicciFlow g f) (p : M)
    (r d : ℝ) (V : SmoothVectorField M) (chart : ST3 → M)
    (coord : Fin 3 → ∀ z : ST3, TangentSpace (model 3) (chart z) →L[ℝ] ℝ)
    {R κ B K : ℝ} (hR : 0 ≤ R) (hR1 : R ≤ 1) (hr : 1 ≤ r) (hκ : 0 < κ) (hB : 0 ≤ B) (hK : 0 ≤ K)
    (hd : r^(15/32:ℝ) ≤ d)
    (hm : ∀ k, AEStronglyMeasurable ((parabolicCylinder R).indicator (normalizedChartSource flow r d V chart coord k)) volume)
    (hwindow : ∀ z ∈ parabolicCylinder R, κ*r ≤ shiftedPotential f p (flow.phi (r*z.fst) (chart z)))
    (hsource : ∀ z ∈ parabolicCylinder R,
      Real.sqrt (g.inner (flow.phi (r*z.fst) (chart z))
        (vectorDrift g f V (flow.phi (r*z.fst) (chart z))) (vectorDrift g f V (flow.phi (r*z.fst) (chart z)))) ≤
        B*(shiftedPotential f p (flow.phi (r*z.fst) (chart z)))^(-(9/16:ℝ)))
    (hcoord : ∀ k z, z ∈ parabolicCylinder R → ∀ v,
      |coord k z v| ≤ K*Real.sqrt ((normalizedSolitonMetric flow r (by linarith) z.fst).inner (chart z) v v)) :
    (∀ k, MemLp ((parabolicCylinder R).indicator (normalizedChartSource flow r d V chart coord k)) 6 volume) ∧
      heatSystemValueNorm (normalizedChartSource flow r d V chart coord) (parabolicCylinder R) ≤
        (3*heatCylinderVolumeFactor 1*K*B*κ^(-(9/16:ℝ)))*r^(-(1/32:ℝ)) := by
  have hr0 : 0 < r := by linarith
  have hb (k : Fin 3) (z : ST3) (hz : z ∈ parabolicCylinder R) :
      ‖normalizedChartSource flow r d V chart coord k z‖ ≤ K*B*κ^(-(9/16:ℝ))*r^(-(1/32:ℝ)) := by
    have hs := normalizedSolitonSource_bound flow p hr hκ hB hd V z.fst (chart z) (hwindow z hz) (hsource z hz)
    change ‖((coord k z (normalizedSolitonSource flow r d V z.fst (chart z)) : ℝ) : ℂ)‖ ≤ _
    rw [Complex.norm_real, Real.norm_eq_abs]
    exact ((hcoord k z hz _).trans (mul_le_mul_of_nonneg_left hs hK)).trans_eq (by ring)
  have ha : 0 ≤ K*B*κ^(-(9/16:ℝ))*r^(-(1/32:ℝ)) := by positivity
  have hh := heatSystemValueNorm_czero (normalizedChartSource flow r d V chart coord) hR hR1 ha hm hb
  exact ⟨hh.1, hh.2.trans_eq (by ring)⟩

end BryantVerification.ParabolicLp
