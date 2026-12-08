import BryantSymmetry.LimitTensorAssembly
import BryantSymmetry.FlowedCommonLimit

/-! The limit tensor field at the flowed marked points of the sequence of Part 20.

For the sequence of Part 20 (`u(q n) = τ r n`, `r n → ∞`, the scalar curvature between `a/u`
and `b/u`, symmetric kernel tensors `H n` with `|H n| ≤ B r n/u` on `{u ≤ r n}`) and a base
time `Tend ∈ (0, 1)`:

* `flowedMarkedPoints h r q C τ Tend ν n`: the image of the marked point `q (ν n)` under the
  soliton flow by the time `(r (ν n)/C)(Tend - (1 - τ))`;
* **`flowed_cgh_limit_tensor`**: along a subsequence `ν` the ratios of the two normalizations
  at these points converge to `c`, the accepted limit data exist (as in Part 35), and for
  these data there are windows covering the limit manifold over the accepted times
  `(-c Tend, 0)`, a subsequence `s` of the indices of the data and a family `A t` of smooth
  two-tensor fields on the limit manifold which is jointly smooth on `(-c Tend, 0) × P.M`,
  symmetric, solves `∂_t A = Δ_L A` for the limit metrics, is the limit of the transported
  kernel tensors (components in `C^∞` on the compact subsets of the windows, values on all
  vectors pointwise, norms pointwise), and satisfies
  `|A t| ≤ 2B/(1 - (Tend + t/c))`.

The accepted time `t` is the level time `s = Tend + t/c` in the limit, so the bound is
`2B/(1 - s)` for all `s ∈ (0, Tend)`, and it does not depend on `Tend` or `τ`. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport BryantVerification.Killing
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
open BryantVerification.CGHCoordinates BryantVerification.CylinderTensor
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "J" => Fin 3 × Fin 3
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- The flowed marked points of the sequence of Part 20 along a subsequence `ν`: the images
of the marked points `q (ν n)` under the soliton flow by the time
`(r (ν n)/C)(Tend - (1 - τ))`. -/
def flowedMarkedPoints (h : SteadyNoncollapsed3 g f κ) (r : ℕ → ℝ) (q : ℕ → M)
    (C τ Tend : ℝ) (ν : ℕ → ℕ) (n : ℕ) : M :=
  (tensorSequenceFlow h).phi ((r (ν n)/C)*(Tend-(1-τ))) (q (ν n))

/-- **The limit tensor field at the flowed marked points of the sequence of Part 20.** -/
theorem flowed_cgh_limit_tensor (h : SteadyNoncollapsed3 g f κ) (p : M)
    {a b B C τ Tend : ℝ} (ha : 0<a) (hb : 0≤b) (hB : 0≤B) (hC : 0<C) (hτ : τ ∈ Ioo (0:ℝ) 1)
    (hT : Tend ∈ Ioo (0:ℝ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hRl : ∀ z, a/shiftedPotential f p z ≤ metricScalarAt g z)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (q : ℕ → M)
    (hq : ∀ n, shiftedPotential f p (q n) = τ*r n)
    (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hH : ∀ n z, shiftedPotential f p z ≤ r n →
      metricTensorNorm g (H n) z ≤ B*r n/shiftedPotential f p z)
    (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
    (hsym : ∀ (n : ℕ) (z : M) (v w : TangentSpace (model 3) z),
      H n z (vec2 v w) = H n z (vec2 w v)) :
    ∃ (ν : ℕ → ℕ) (c : ℝ), StrictMono ν ∧ 2*a/(3*C*(1-Tend)) ≤ c ∧ c ≤ 2*b/(C*(1-Tend)) ∧
      Tendsto (fun n => r (ν n)/C*metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν n))
        atTop (𝓝 c) ∧
      ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps (steadyNormalizedSeq h p (flowedMarkedPoints h r q C τ Tend ν))
            P phi)
        (R₀ : SmoothRiemannianMetric I3 P.M), RiemannianMetricComplete R₀ ∧
        ∃ (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi)
          (htgt : TargetIsSigmaCompact Phi)
          (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt),
          ConnectedSpace P.M ∧
          (∀ t : ℝ, t ≤ 0 → MetricComplete
            ({ P with metric := co.gInf t } : PointedRiemannianManifold I3)) ∧
          (∃ (mark : SpatialNeckSphere)
            (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M),
            e (mark, 0) = P.basepoint ∧
            ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
              scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num))) ∧
          ∃ (W : ℕ → CGHTensorWindow co (-(c*Tend))) (s : ℕ → ℕ)
            (A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2), StrictMono s ∧
            (∀ x : P.M, ∃ i, x ∈ (extChartAt (model 3) (W i).α).source ∧
              ∀ z : ST3, (stCoord z).1 ∈ Ioo (-(c*Tend)) (0:ℝ) →
                (stCoord z).2 = extChartAt (model 3) (W i).α x → z ∈ (W i).U) ∧
            (∀ i ab, ContDiffOn ℝ ∞ (tensorComponent (W i).α A ab) (W i).U ∧
              MapCInfConvergenceOnCompacts (W i).U
                (fun k => windowComponent h p (flowedMarkedPoints h r q C τ Tend ν) co (W i)
                  (fun n => H (ν n)) (s k) ab)
                (tensorComponent (W i).α A ab)) ∧
            (∀ x : ℝ × P.M, x.1 ∈ Ioo (-(c*Tend)) (0:ℝ) →
              ContMDiffAt (𝓘(ℝ, ℝ).prod (model 3))
                ((model 3).prod 𝓘(ℝ, Tensor0SModel 2 ℝ (Model 3))) ∞
                (fun x : ℝ × P.M => TotalSpace.mk' (Tensor0SModel 2 ℝ (Model 3))
                  (E := fun x : P.M => Tensor0SSpace 2 (model 3) x) x.2 (A x.1 x.2)) x) ∧
            (∀ t ∈ Ioo (-(c*Tend)) (0:ℝ), ∀ (x : P.M) (v w : Model 3),
              Tendsto (fun k => dataReading h p (flowedMarkedPoints h r q C τ Tend ν) Phi
                  (fun n => H (ν n)) (co.φ (s k)) t x v w) atTop (𝓝 (A t x (vec2 v w))) ∧
                A t x (vec2 v w) = A t x (vec2 w v) ∧
                HasDerivAt (fun τ' => A τ' x (vec2 v w))
                  (tensorLichnerowiczAt (supMetric (co.gInf t)) (A t) x v w) t) ∧
            ∀ t ∈ Ioo (-(c*Tend)) (0:ℝ), ∀ x : P.M,
              Tendsto (fun k => metricTensorNorm g (H (ν (phi (co.φ (s k)))))
                  ((tensorSequenceFlow h).phi
                    ((metricScalarAt g
                      (flowedMarkedPoints h r q C τ Tend ν (phi (co.φ (s k)))))⁻¹ * t)
                    (Phi.map (co.φ (s k)) x))) atTop
                (𝓝 (metricTensorNorm (supMetric (co.gInf t)) (A t) x)) ∧
              metricTensorNorm (supMetric (co.gInf t)) (A t) x ≤
                2*B/(1 - (Tend + t/c)) := by
  have hT' : Tend ∈ Ico (0:ℝ) 1 := ⟨hT.1.le, hT.2⟩
  obtain ⟨ν, c, hν, hclo, hchi, hratio⟩ := flowed_points_ratio_subsequence
    (tensorSequenceFlow h) p ha.le hC hb hτ hT' hid hRl hR hr hp q hq
  have hr' : Tendsto (fun n => r (ν n)) atTop atTop := hr.comp hν.tendsto_atTop
  obtain ⟨P, phi, hphi, Phi, R₀, hR₀, bf, hsrc, htgt, co, hconn, hcomp, hcyl⟩ :=
    flowed_points_limit_data h (tensorSequenceFlow h) p hC hb hτ hT' hid hR hr'
      (fun n => hp (ν n)) (fun n => q (ν n)) (fun n => hq (ν n))
  have hσ : (1-Tend) ∈ Ioo (0:ℝ) 1 := ⟨by linarith [hT.2], by linarith [hT.1]⟩
  have hlev : ∀ n, |shiftedPotential f p (flowedMarkedPoints h r q C τ Tend ν n) -
      (1-Tend)*r (ν n)| ≤ 2*b/(C*min τ (1-Tend)) := fun n =>
    flowed_point_level (tensorSequenceFlow h) p (q (ν n)) (hp (ν n)) hC hb hτ hT' (hq (ν n))
      hid hR
  have hσpos : 0 < 1 - Tend := sub_pos.mpr hT.2
  have hc0 : 0 < c := lt_of_lt_of_le (by positivity) hclo
  exact ⟨ν, c, hν, hclo, hchi, hratio, P, phi, hphi, Phi, R₀, hR₀, bf, hsrc, htgt, co, hconn,
    hcomp, hcyl,
    steady_cgh_limit_tensor h p hb hB hC hσ (sub_sub_cancel 1 Tend) hc0 hid hR hr'
      (fun n => hp (ν n)) (flowedMarkedPoints h r q C τ Tend ν) hlev hratio (fun n => H (ν n))
      (fun n z hz => hH (ν n) z hz) (fun k => hH0 (ν k)) (fun n => hsym (ν n)) hphi Phi R₀ hR₀
      bf hsrc htgt co hconn⟩

end BryantVerification.TensorChart
