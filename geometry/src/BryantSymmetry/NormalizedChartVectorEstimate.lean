import BryantSymmetry.NormalizedChartRegularity

noncomputable section
open Bundle Manifold MeasureTheory Set
open scoped Manifold ContDiff
namespace BryantVerification.ParabolicLp
open DifferentialGeometry BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Killing BryantVerification.EternalFlow BryantVerification.VectorTransport
set_option maxHeartbeats 2400000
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

/-- Application to the actual normalized field and actual normalized
source. The coordinate PDE identification and standard common coefficient
data remain explicit geometric hypotheses; no analytic estimate is assumed. -/
theorem normalizedChartVector_interior_Wsix (S : HeatSystemCoefficients) (flow : EternalRicciFlow g f) (p : M)
    (r d : ℝ) (V : SmoothVectorField M) (chart : ST3 → M)
    (coord : Fin 3 → ∀ x : M, TangentSpace (model 3) x →L[ℝ] ℝ)
    {s innerRadius κ B K U : ℝ} (hs : S.radius < s) (hr : 1 ≤ r) (hκ : 0 < κ)
    (hB : 0 ≤ B) (hK : 0 ≤ K) (hU : 0 ≤ U) (hd : r^(15/32:ℝ) ≤ d)
    (hchart : ContMDiffOn 𝓘(ℝ,ST3) (model 3) ∞ chart (parabolicCylinder s))
    (hcoordSmooth : ∀ k, ContMDiff (model 3).tangent 𝓘(ℝ) ∞
      (fun v : TangentBundle (model 3) M => coord k v.proj v.snd))
    (hcoord : ∀ k z, z ∈ parabolicCylinder S.radius → ∀ v,
      |coord k (chart z) v| ≤ K*Real.sqrt ((normalizedSolitonMetric flow r (by linarith) z.fst).inner (chart z) v v))
    (hAmp : ∀ z ∈ parabolicCylinder S.radius, metricFieldNorm g V (flow.phi (r*z.fst) (chart z))/d ≤ U)
    (hwindow : ∀ z ∈ parabolicCylinder S.radius, κ*r ≤ shiftedPotential f p (flow.phi (r*z.fst) (chart z)))
    (hsource : ∀ z ∈ parabolicCylinder S.radius,
      Real.sqrt (g.inner (flow.phi (r*z.fst) (chart z))
        (vectorDrift g f V (flow.phi (r*z.fst) (chart z))) (vectorDrift g f V (flow.phi (r*z.fst) (chart z)))) ≤
        B*(shiftedPotential f p (flow.phi (r*z.fst) (chart z)))^(-(9/16:ℝ)))
    (hpde : ∀ k z, z ∈ parabolicCylinder S.radius →
      rawHeatSystemOperator S.frame S.principal S.first S.zeroth
        (normalizedChartVector flow r d V chart (fun k z => coord k (chart z))) k z =
      -normalizedChartSource flow r d V chart (fun k z => coord k (chart z)) k z)
    (hi : 0 ≤ innerRadius) (hiR : innerRadius < S.radius) :
    let u := normalizedChartVector flow r d V chart (fun k z => coord k (chart z))
    (S.radius-innerRadius)^2*(rawSystemT u (parabolicCylinder innerRadius)+rawSystemH S.frame u (parabolicCylinder innerRadius))+
      (S.radius-innerRadius)*rawSystemG S.frame u (parabolicCylinder innerRadius)+heatSystemValueNorm u (parabolicCylinder innerRadius) ≤
      (S.boundConstant*(3*heatCylinderVolumeFactor 1)*K)*
        (U+(S.radius-innerRadius)^2*(B*κ^(-(9/16:ℝ))*r^(-(1/32:ℝ)))) := by
  let u := normalizedChartVector flow r d V chart (fun k z => coord k (chart z))
  let q : Fin 3 → ST3 → ℂ := fun k z => -normalizedChartSource flow r d V chart (fun k z => coord k (chart z)) k z
  have hr0 : 0 < r := by linarith
  have hd0 : 0 < d := (Real.rpow_pos_of_pos hr0 (15/32:ℝ)).trans_le hd
  have hu (k : Fin 3) : ContDiffOn ℝ ∞ (u k) (parabolicCylinder s) :=
    normalizedChartVector_smooth flow r d V chart coord _ hchart hcoordSmooth k
  have hqm (k : Fin 3) := (normalizedChartSource_memLp flow r d V chart coord S.radius_pos.le hs hchart hcoordSmooth k).aestronglyMeasurable
  have hq := normalizedChartSource_Lsix flow p r d V chart (fun k z => coord k (chart z))
    S.radius_pos.le S.radius_le_one hr hκ hB hK hd hqm hwindow hsource hcoord
  have hneg (k : Fin 3) : (parabolicCylinder S.radius).indicator (q k) =
      -((parabolicCylinder S.radius).indicator
        (normalizedChartSource flow r d V chart (fun k z => coord k (chart z)) k)) := by
    funext z
    simp only [q, Set.indicator_neg, Pi.neg_apply]
  have hqmem (k : Fin 3) : MemLp ((parabolicCylinder S.radius).indicator (q k)) 6 volume := by
    rw [hneg]
    exact (hq.1 k).neg
  have hqnorm : heatSystemValueNorm q (parabolicCylinder S.radius) =
      heatSystemValueNorm (normalizedChartSource flow r d V chart (fun k z => coord k (chart z))) (parabolicCylinder S.radius) := by
    unfold heatSystemValueNorm
    apply Finset.sum_congr rfl
    intro k hk
    rw [hneg, lpNorm_neg]
  have hub (k : Fin 3) (z : ST3) (hz : z ∈ parabolicCylinder S.radius) : ‖u k z‖ ≤ K*U := by
    change ‖((coord k (chart z) (normalizedSolitonVector flow r d V z.fst (chart z)) : ℝ) : ℂ)‖ ≤ _
    rw [Complex.norm_real, Real.norm_eq_abs]
    have hnorm := normalizedSolitonVector_norm flow hr0 hd0 V z.fst (chart z)
    have hh := hcoord k z hz (normalizedSolitonVector flow r d V z.fst (chart z))
    rw [hnorm] at hh
    exact hh.trans (mul_le_mul_of_nonneg_left (hAmp z hz) hK)
  have hum (k : Fin 3) := (local_smooth_memLp S.radius_pos.le hs (u k) (hu k)).1
  have hUN := (heatSystemValueNorm_czero u S.radius_pos.le S.radius_le_one (mul_nonneg hK hU)
    (fun k => (hum k).aestronglyMeasurable) hub).2
  have hh := local_vector_interior_Wsix S u q hs hu hqmem hpde hi hiR
  rw [hqnorm] at hh
  have he := mul_le_mul_of_nonneg_left (add_le_add hUN
    (mul_le_mul_of_nonneg_left hq.2 (sq_nonneg (S.radius-innerRadius)))) S.boundConstant_pos.le
  exact (hh.trans he).trans_eq (by ring)

end BryantVerification.ParabolicLp
