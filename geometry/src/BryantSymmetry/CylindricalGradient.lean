import BryantSymmetry.OrientedNeckGradient

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow BryantVerification.CylinderGradient
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- F=-f in the Euclidean charts; the function on M is unchanged. -/
def threePaperPotential (f : C^∞⟮model 3, M; ℝ⟯) : C^∞⟮𝓡 3, M; ℝ⟯ :=
  -(r17ThreePotential f)

omit [SigmaCompactSpace M] in
theorem threePaperPotential_gradient (x : M) :
    r17EuclideanEquiv.symm (gradFun (r17ThreeMetric g) (threePaperPotential f) x) =
      gradFun g (paperPotential f) x := by
  rw [show gradFun (r17ThreeMetric g) (threePaperPotential f) x =
      -gradFun (r17ThreeMetric g) (r17ThreePotential f) x from
    gradientFun_neg _ ((r17ThreePotential f).contMDiff.mdifferentiable (by simp) x)]
  rw [map_neg, r17Three_gradient, paperPotential_gradient]

theorem steady_uniform_spatial_necks (h : SteadyNoncollapsed3 g f kappa)
    {ε : ℝ} (hε : 0 < ε) (hε1 : ε < 1) :
    ∃ a : ℝ, ∀ p : M, a ≤ paperPotential f p →
      ∃ mark : SpatialNeckSphere, Nonempty (SpatialNeckWitness (r17ThreeMetric g) mark p ε) := by
  obtain ⟨a, ha⟩ := steady_uniform_necks_on_high_potential h hε hε1 hε
  refine ⟨a, fun p hp => ?_⟩
  obtain ⟨mark, _W, V, _hmatch⟩ := ha p hp
  refine ⟨mark, ?_⟩
  have heq : (steadyPointed h p).S.base.metric 0 = r17ThreeMetric g := steadyPointed_metric_zero h p
  exact heq ▸ Nonempty.intro V

/-- The chart metric is (R(p)/2)g. The sign is constant on the entire core. -/
theorem steady_cylindrical_gradient_estimate (h : SteadyNoncollapsed3 g f kappa) :
    ∃ C η : ℝ, 0 < C ∧ 1 ≤ η ∧
      (∀ x : M, metricScalarAt g x +
        g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C) ∧
      ∀ ε : ℝ, 0 < ε → ε ≤ 1 / 10000 → ∃ a : ℝ, ∀ p : M,
        a ≤ paperPotential f p → ∃ mark : SpatialNeckSphere,
        ∃ V : SpatialNeckWitness (r17ThreeMetric g) mark p ε,
        ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ ∀ x ∈ spatialNeckClosedCore ε,
          (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
            (neckPotentialGradient V (threePaperPotential f) C x -
              σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
            (neckPotentialGradient V (threePaperPotential f) C x -
              σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤
          (2 + 8 * η) * metricScalarAt g p / C + 5186 * ε := by
  obtain ⟨C, hC, hid, _hdecay⟩ := steady_potential_gradient_energy h
  obtain ⟨η, hη, hRic⟩ := steady_scalar_time_control h
  have hid3 (x : M) : metricScalarAt (r17ThreeMetric g) x +
      (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (threePaperPotential f) x)
        (gradFun (r17ThreeMetric g) (threePaperPotential f) x) = C := by
    rw [r17ThreeMetric_scalar, r17ThreeMetric_inner, threePaperPotential_gradient]
    exact hid x
  have hRic3 (x : M) : 2 * ricciTensor (r17ThreeMetric g) x
      (gradFun (r17ThreeMetric g) (threePaperPotential f) x)
      (gradFun (r17ThreeMetric g) (threePaperPotential f) x) ≤
        η * metricScalarAt (r17ThreeMetric g) x ^ 2 := by
    rw [ricciTensor_cross, r17ThreeEquiv_mfderiv, r17ThreeMetric_scalar]
    change 2 * ricciTensor g x (r17EuclideanEquiv.symm _) (r17EuclideanEquiv.symm _) ≤ _
    rw [threePaperPotential_gradient]
    exact (hRic x).2
  refine ⟨C, η, hC, hη, hid, fun ε hε hεsmall => ?_⟩
  have hA : 0 < 2 + 8 * η := by linarith
  obtain ⟨aN, haN⟩ := steady_uniform_spatial_necks h hε (by linarith)
  obtain ⟨aR, haR⟩ := steady_scalar_small_on_high_potential h
    (show 0 < C / (4 * (2 + 8 * η)) by positivity)
  refine ⟨max aN aR, fun p hp => ?_⟩
  obtain ⟨mark, ⟨V⟩⟩ := haN p ((le_max_left _ _).trans hp)
  have hsmall : (2 + 8 * η) * metricScalarAt (r17ThreeMetric g) p / C + 5186 * ε < 1 := by
    rw [r17ThreeMetric_scalar]
    have hr := haR p ((le_max_right _ _).trans hp)
    have hr' := (le_div_iff₀ (show 0 < 4 * (2 + 8 * η) by positivity)).mp hr
    have hquarter : (2 + 8 * η) * metricScalarAt g p / C ≤ 1 / 4 :=
      (div_le_iff₀ hC).mpr (by nlinarith)
    linarith
  obtain ⟨σ, hσ, he⟩ := neck_gradient_oriented_estimate V hεsmall
    (threePaperPotential f) (threePaperPotential f).contMDiff hC hη hid3
    (fun y => by rw [r17ThreeMetric_scalar]; exact (steady_scalar_positive h y).le) hRic3 hsmall
  refine ⟨mark, V, σ, hσ, ?_⟩
  simpa only [r17ThreeMetric_scalar] using he

end BryantVerification.Symmetry
