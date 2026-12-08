import BryantSymmetry.SolitonTensorBaseTime
import BryantSymmetry.SteadyHalfLineCylinder
import BryantSymmetry.UniformNecks

/-! The accepted limit data at the flowed marked points.

The sequence with the base time `Tend` (Part 32) is pointed at the flowed marked points
`y n = flow.phi ((r n/C) (Tend - (1 - τ))) (q n)`, whose levels are `(1 - Tend) r n` up to a
constant (`flowed_point_level`). The accepted limit theorem for the normalized steady flows
(`steady_normalized_cylindrical_extensions`) needs only that the points escape to infinity:

* `escape_of_level_tendsto`: points whose levels are `σ r n` up to a constant, `σ > 0`,
  `r n → ∞`, escape to infinity (accepted `steady_escape_of_potential_tendsto`);
* `flowed_points_escape`: the flowed marked points escape to infinity;
* **`flowed_points_cylindrical_extensions`**: the accepted data at the flowed marked points —
  Cheeger–Gromov–Hamilton maps of `steadyNormalizedSeq h p y`, the metric extensions, the
  half-line convergence data, and the identification of the limit with the scalar-one
  shrinking round cylinder;
* `flowed_points_ratio_bounds`: the ratio `c n = (r n/C) R(y n)` of the normalization by the
  level and the normalization by the scalar curvature is eventually between two positive
  constants;
* `exists_convergent_subsequence_of_eventually_bounded`: a subsequence of an eventually
  bounded real sequence converges, with the limit between the bounds. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Riemannian DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.Killing
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
  PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact

/-- A subsequence of an eventually bounded real sequence converges. -/
theorem exists_convergent_subsequence_of_eventually_bounded {c : ℕ → ℝ} {lo hi : ℝ}
    (hc : ∀ᶠ n in atTop, lo ≤ c n ∧ c n ≤ hi) :
    ∃ (σ : ℕ → ℕ) (c' : ℝ), StrictMono σ ∧ lo ≤ c' ∧ c' ≤ hi ∧
      Tendsto (fun n => c (σ n)) atTop (𝓝 c') := by
  obtain ⟨N, hN⟩ := eventually_atTop.mp hc
  obtain ⟨c', hc', φ, hφ, hlim⟩ := isCompact_Icc.tendsto_subseq
    (x := fun n => c (N + n)) (fun n => hN (N + n) (Nat.le_add_right N n))
  exact ⟨fun n => N + φ n, c', fun m n hmn => Nat.add_lt_add_left (hφ hmn) N, hc'.1, hc'.2,
    hlim⟩

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- **Points with levels `σ r n` up to a constant escape to infinity.** -/
theorem escape_of_level_tendsto (h : SteadyNoncollapsed3 g f κ) (p : M) {r : ℕ → ℝ}
    (hr : Tendsto r atTop atTop) (y : ℕ → M) {σ k₀ : ℝ} (hσ : 0 < σ)
    (hy : ∀ n, |shiftedPotential f p (y n) - σ*r n| ≤ k₀) :
    Tendsto (fun i => (riemannianEDistOf g p (y i)).toReal) atTop atTop := by
  apply steady_escape_of_potential_tendsto h p y
  have he : ∀ z, shiftedPotential f p z = paperPotential f z + (1 - paperPotential f p) :=
    fun z => rfl
  have hlow : ∀ n, σ*r n + (-k₀ - (1 - paperPotential f p)) ≤ paperPotential f (y n) := by
    intro n
    have h1 := (abs_le.mp (hy n)).1
    rw [he] at h1
    linarith
  exact tendsto_atTop_mono hlow ((hr.const_mul_atTop hσ).atTop_add tendsto_const_nhds)

/-- **The flowed marked points escape to infinity.** -/
theorem flowed_points_escape (h : SteadyNoncollapsed3 g f κ) (flow : EternalRicciFlow g f)
    (p : M) {C b τ Tend : ℝ} (hC : 0<C) (hb : 0≤b) (hτ : τ ∈ Ioo (0:ℝ) 1)
    (hT : Tend ∈ Ico (0:ℝ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (q : ℕ → M)
    (hq : ∀ n, shiftedPotential f p (q n) = τ*r n) :
    Tendsto (fun i => (riemannianEDistOf g p
      (flow.phi ((r i/C)*(Tend-(1-τ))) (q i))).toReal) atTop atTop :=
  escape_of_level_tendsto h p hr _ (sub_pos.mpr hT.2)
    (fun n => flowed_point_level flow p (q n) (hp n) hC hb hτ hT (hq n) hid hR)

/-- **The accepted limit data at the flowed marked points.** -/
theorem flowed_points_cylindrical_extensions (h : SteadyNoncollapsed3 g f κ)
    (flow : EternalRicciFlow g f) (p : M) {C b τ Tend : ℝ} (hC : 0<C) (hb : 0≤b)
    (hτ : τ ∈ Ioo (0:ℝ) 1) (hT : Tend ∈ Ico (0:ℝ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (q : ℕ → M)
    (hq : ∀ n, shiftedPotential f p (q n) = τ*r n) :
    ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps
          (steadyNormalizedSeq h p (fun n => flow.phi ((r n/C)*(Tend-(1-τ))) (q n))) P phi)
        (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
        (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
        (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt),
        ConnectedSpace P.M ∧
        (∀ t : ℝ, t ≤ 0 → MetricComplete
          ({ P with metric := co.gInf t } : PointedRiemannianManifold I3)) ∧
        ∃ (mark : SpatialNeckSphere)
          (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M),
          e (mark, 0) = P.basepoint ∧
          ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
            scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)) :=
  steady_normalized_cylindrical_extensions h p _
    (flowed_points_escape h flow p hC hb hτ hT hid hR hr hp q hq)

omit [SigmaCompactSpace M] in
/-- **The ratio of the two normalizations at the flowed marked points is eventually between
two positive constants.** -/
theorem flowed_points_ratio_bounds (flow : EternalRicciFlow g f) (p : M)
    {a b C τ Tend : ℝ} (ha : 0≤a) (hC : 0<C) (hb : 0≤b) (hτ : τ ∈ Ioo (0:ℝ) 1)
    (hT : Tend ∈ Ico (0:ℝ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hRl : ∀ z, a/shiftedPotential f p z ≤ metricScalarAt g z)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (q : ℕ → M)
    (hq : ∀ n, shiftedPotential f p (q n) = τ*r n) :
    ∀ᶠ n in atTop,
      2*a/(3*C*(1-Tend)) ≤
          r n/C*metricScalarAt g (flow.phi ((r n/C)*(Tend-(1-τ))) (q n)) ∧
        r n/C*metricScalarAt g (flow.phi ((r n/C)*(Tend-(1-τ))) (q n)) ≤
          2*b/(C*(1-Tend)) := by
  have hσ : 0 < 1-Tend := sub_pos.mpr hT.2
  filter_upwards [hr.eventually_ge_atTop (2*(2*b/(C*min τ (1-Tend)))/(1-Tend))] with n hn
  have hk : 2*b/(C*min τ (1-Tend)) ≤ (1-Tend)*r n/2 := by
    have h1 := (div_le_iff₀ hσ).mp hn
    linarith
  exact level_scalar_ratio_bounds (u := fun z => shiftedPotential f p z)
    (R := fun z => metricScalarAt g z) _ ha hb hC hσ (hp n)
    (flowed_point_level flow p (q n) (hp n) hC hb hτ hT (hq n) hid hR) hk
    ⟨hRl _, (hR _).2⟩

end BryantVerification.TensorChart
