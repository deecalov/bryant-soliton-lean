import BryantSymmetry.CGHWeakBracketLimit
import BryantSymmetry.CylinderVectorConnection
import BryantSymmetry.ShrinkingCylinderOperator
import BryantSymmetry.LocalConnectionRegularity

/-! Parallelism of the classified axis in chart coordinates, and the weak Lie identity.

The axial field `axisSection = ∂z` of the cylinder vector estimate is parallel for the
product metric (`cylinder_cov_axis`). The classified R21 metric is that product metric and
equals the `shrinkingCylinderMetric` of the cylinder vector estimate. The image of `∂z`
under the identification `e` of the classified cylinder is therefore parallel for every
metric `co.gInf s`, `s ≤ 0`, and so is the same field in the supnorm model. In the
coordinates `A` of any chart this reads `∂_w A = -Γ(w, A)`; `A` is smooth and does not
depend on time. The Christoffel symbols of a chart are symmetric.

On a connected compact set of the working cylinder the identified limit axis is
`W = τ√C·A` with one sign `τ`. Inserting this into the weak bracket identity of
`CGHWeakBracketLimit` removes the connection: the limit field satisfies
`∫ weakLieIntegrand(v, A, DA, φ, ∇φ) = 0`, the weak form of `L_A v = [A, v] = 0`. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

section Algebra
local notation "Idx" => Fin (Module.finrank ℝ (Model 3))

/-- A bilinear map whose coefficients are symmetric in the two lower indices is symmetric. -/
theorem basisBilinear_symm (A : Idx → Idx → Idx → ℝ) (hA : ∀ i j k, A i j k = A j i k)
    (v w : Model 3) : basisBilinear A v w = basisBilinear A w v := by
  simp only [basisBilinear, _root_.sum_apply, _root_.smul_apply, basisBilinearTerm_apply]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ =>
    Finset.sum_congr rfl fun k _ => ?_
  rw [hA j i k, mul_comm ((chartModelBasis (Model 3)).repr v j)]

/-- The connection form of a chart is symmetric (vanishing torsion). -/
theorem localConnectionForm_symm {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
    [IsManifold (model 3) ∞ M] [T2Space M] (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (v w : Model 3) :
    localConnectionForm g α y v w = localConnectionForm g α y w v := by
  rw [localConnectionForm_eq_basisBilinear g α hy]
  exact basisBilinear_symm _ (fun i j k => chartChristoffel_symm g α i j k y) v w

/-- The main part of the weak bracket integrand is linear in the axis. -/
theorem weakBracketMain_smul (u w : Model 3) (cf : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (φ : ℝ) (dφ : Fin 3 → ℝ) (k : Fin 3) (c : ℝ) :
    weakBracketMain u (c • w) cf φ dφ k = c * weakBracketMain u w cf φ dφ k := by
  have h1 : ∑ j, cf (localModelBasis j) (c • w) j = c * ∑ j, cf (localModelBasis j) w j := by
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ => by simp [map_smul]
  have h2 : ∑ j, (c • w) j * dφ j = c * ∑ j, w j * dφ j := by
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ => by simp only [Pi.smul_apply, smul_eq_mul]; ring
  have h3 : cf (c • w) u k = c * cf w u k := by simp [map_smul]
  unfold weakBracketMain
  rw [h1, h2, h3]
  ring

/-- The integrand of the weak Lie derivative `L_a u = a^j ∂_j u - u^j ∂_j a` against a test
function, after moving the derivative of `u` onto `a φ`; `da` is the derivative of `a`. -/
def weakLieIntegrand (u a : Model 3) (da : Model 3 →L[ℝ] Model 3) (φ : ℝ) (dφ : Fin 3 → ℝ)
    (k : Fin 3) : ℝ :=
  u k * (∑ j, (da (localModelBasis j) j * φ + a j * dφ j)) + da u k * φ

/-- For a parallel axis with symmetric connection the weak bracket integrand is minus the
weak Lie integrand. -/
theorem weakBracketMain_eq_neg_weakLie (u a : Model 3)
    (cf : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3) (da : Model 3 →L[ℝ] Model 3)
    (hda : ∀ w, da w = -cf w a) (hsym : cf a u = cf u a) (φ : ℝ) (dφ : Fin 3 → ℝ)
    (k : Fin 3) :
    weakBracketMain u a cf φ dφ k = -weakLieIntegrand u a da φ dφ k := by
  have h1 : ∀ j, cf (localModelBasis j) a j = -(da (localModelBasis j) j) := fun j => by
    rw [hda]
    simp
  have h2 : cf a u k = -(da u k) := by
    rw [hsym, hda]
    simp
  unfold weakBracketMain weakLieIntegrand
  simp only [h1, h2, Finset.sum_add_distrib, Finset.sum_neg_distrib, ← Finset.sum_mul]
  ring

end Algebra

section Cylinder

/-- The classified R21 cylinder metric is the shrinking-cylinder metric of the cylinder
vector estimate. -/
theorem scalarOneShrinkingCylinderMetric_eq_shrinking (s : ℝ) (hs : s < 1) :
    scalarOneShrinkingCylinderMetric s hs = CylinderVector.shrinkingCylinderMetric s hs := by
  rw [scalarOneShrinkingCylinderMetric_eq_cylinderMetric s hs]
  rfl

/-- `∂z` is parallel for the classified shrinking cylinder at every time `s < 1`. -/
theorem shrinkingCylinder_axis_parallel (s : ℝ) (hs : s < 1) (x : SpatialNeckCylinder)
    (v : TangentSpace SpatialNeckCylinderModel x) :
    LeviCivita (scalarOneShrinkingCylinderMetric s hs) CylinderVector.axisSection x v = 0 := by
  rw [scalarOneShrinkingCylinderMetric_eq_cylinderMetric s hs]
  exact CylinderVector.cylinder_cov_axis _ x v

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N]

omit [IsManifold I3 ∞ N] [T2Space N] in
/-- The differential of a diffeomorphism at the preimage inverts that of its inverse. -/
theorem cylinder_mfderiv_apply_symm (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)
    (y : N) (v : TangentSpace I3 y) :
    mfderiv SpatialNeckCylinderModel I3 e (e.symm y)
      (mfderiv I3 SpatialNeckCylinderModel e.symm y v) = v := by
  have hf : MDifferentiableAt SpatialNeckCylinderModel I3 e (e.symm y) :=
    e.contMDiff.mdifferentiableAt (by simp)
  have hg : MDifferentiableAt I3 SpatialNeckCylinderModel e.symm y :=
    e.symm.contMDiff.mdifferentiableAt (by simp)
  have hchain := mfderiv_comp_apply_of_eq (I := I3) (I' := SpatialNeckCylinderModel) (I'' := I3)
    (x := y) hf hg rfl v
  have heq : (e : SpatialNeckCylinder → N) ∘ (e.symm : N → SpatialNeckCylinder) =ᶠ[𝓝 y] id :=
    Filter.Eventually.of_forall fun q => e.apply_symm_apply q
  rw [heq.mfderiv_eq, mfderiv_id] at hchain
  exact hchain.symm

/-- The axial field of a manifold identified with the classified cylinder. -/
def classifiedAxisField (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N) :
    VectorSection I3 N :=
  pullbackVector e.symm CylinderVector.axisSection

omit [T2Space N] in
/-- Its value is the image of `∂z` under the differential of the identification. -/
theorem classifiedAxisField_apply (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)
    (y : N) :
    classifiedAxisField e y = mfderiv SpatialNeckCylinderModel I3 e (e.symm y)
      ((0, 1) : TangentSpace SpatialNeckCylinderModel (e.symm y)) :=
  (cylinder_mfderiv_apply_symm e y _).symm.trans
    (congrArg (mfderiv SpatialNeckCylinderModel I3 e (e.symm y))
      (pullbackVector_transport e.symm CylinderVector.axisSection y))

/-- The axial field is parallel for every metric carried by the classified cylinder. -/
theorem classifiedAxisField_parallel (γ : SmoothRiemannianMetric I3 N)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N) (s : ℝ) (hs : s < 1)
    (hmodel : Diffeomorph.pullbackMetricCross γ e = scalarOneShrinkingCylinderMetric s hs)
    (x : N) (v : TangentSpace I3 x) :
    LeviCivita γ (classifiedAxisField e) x v = 0 := by
  have hγ : Diffeomorph.pullbackMetricCross (scalarOneShrinkingCylinderMetric s hs) e.symm = γ :=
    Diffeomorph.pullbackMetricCross_symm_eq_iff.mp hmodel
  have h := pullbackVector_covariant_of (scalarOneShrinkingCylinderMetric s hs) e.symm
    CylinderVector.axisSection 0 (fun x v => by rw [shrinkingCylinder_axis_parallel, zero_smul])
    x v
  rw [hγ, zero_smul] at h
  exact h

attribute [local instance] cghSupCharted cghSup_isManifold

/-- The axial field in the supnorm model. -/
def supAxisField (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N) :
    SmoothVectorField N :=
  pullbackVector (cghSupEquiv N) (classifiedAxisField e)

/-- It is parallel for the same metrics in the supnorm model. -/
theorem supAxisField_parallel (γ : SmoothRiemannianMetric I3 N)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N) (s : ℝ) (hs : s < 1)
    (hmodel : Diffeomorph.pullbackMetricCross γ e = scalarOneShrinkingCylinderMetric s hs)
    (x : N) (v : TangentSpace (model 3) x) :
    LeviCivita (supMetric γ) (supAxisField e) x v = 0 := by
  have h := pullbackVector_covariant_of γ (cghSupEquiv N) (classifiedAxisField e) 0
    (fun x v => by rw [classifiedAxisField_parallel γ e s hs hmodel, zero_smul]) x v
  rw [zero_smul] at h
  exact h

/-- Parallelism in the coordinates of any chart: `∂_w A = -Γ(w, A)`. -/
theorem supAxisField_coordinates_fderiv (γ : SmoothRiemannianMetric I3 N)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N) (s : ℝ) (hs : s < 1)
    (hmodel : Diffeomorph.pullbackMetricCross γ e = scalarOneShrinkingCylinderMetric s hs)
    (α : N) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (w : Model 3) :
    fderiv ℝ (localVectorCoordinates α (supAxisField e)) y w =
      -localConnectionForm (supMetric γ) α y w (localVectorCoordinates α (supAxisField e) y) := by
  rw [local_axis_derivative (supMetric γ) α (supAxisField e) 0
    (fun x v => by rw [supAxisField_parallel γ e s hs hmodel, zero_smul]) hy w, zero_smul, zero_sub]

omit [T2Space N] in
/-- The chart coordinates of the axial field are smooth. -/
theorem supAxisField_coordinates_smoothAt
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N) (α : N) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) :
    ContDiffAt ℝ ∞ (localVectorCoordinates α (supAxisField e)) y :=
  localVectorCoordinates_smoothAt α (supAxisField e) (supAxisField e).contMDiff hy

omit [T2Space N] in
/-- A vector whose image is `l` times the axial vector of the cylinder has chart coordinates
`l` times the coordinates of the axial field. -/
theorem supAxisField_identify (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)
    (α : N) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (w : Model 3) (l : ℝ)
    (hw : r17EuclideanEquiv (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) w) =
      mfderiv SpatialNeckCylinderModel I3 e (e.symm ((extChartAt (model 3) α).symm y))
        ((0, l) : TangentSpace SpatialNeckCylinderModel
          (e.symm ((extChartAt (model 3) α).symm y)))) :
    w = l • localVectorCoordinates α (supAxisField e) y := by
  have hb := chartLeviCivitaGoodSet_mem_baseSet (chart_point_good α hy)
  have hA := trivFromE_localVectorCoordinates α (supAxisField e) hy
  have hsup : r17EuclideanEquiv (supAxisField e ((extChartAt (model 3) α).symm y)) =
      classifiedAxisField e ((extChartAt (model 3) α).symm y) := by
    have ht := pullbackVector_transport (cghSupEquiv N) (classifiedAxisField e)
      ((extChartAt (model 3) α).symm y)
    rw [cghSupEquiv_mfderiv] at ht
    exact ht
  have hlin : mfderiv SpatialNeckCylinderModel I3 e (e.symm ((extChartAt (model 3) α).symm y))
      ((0, l) : TangentSpace SpatialNeckCylinderModel
        (e.symm ((extChartAt (model 3) α).symm y))) =
      l • mfderiv SpatialNeckCylinderModel I3 e (e.symm ((extChartAt (model 3) α).symm y))
        ((0, 1) : TangentSpace SpatialNeckCylinderModel
          (e.symm ((extChartAt (model 3) α).symm y))) := by
    rw [← map_smul]
    congr 1
    show ((0 : EuclideanSpace ℝ (Fin 2)), l) = l • ((0 : EuclideanSpace ℝ (Fin 2)), (1 : ℝ))
    rw [Prod.smul_mk, smul_zero, smul_eq_mul, mul_one]
  have h1 : r17EuclideanEquiv (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) w) =
      r17EuclideanEquiv (trivFromE (model 3) α ((extChartAt (model 3) α).symm y)
        (l • localVectorCoordinates α (supAxisField e) y)) := by
    rw [hw, hlin, ← classifiedAxisField_apply, ← hsup, map_smul, map_smul, hA]
  have h2 := congrArg (trivToE (model 3) α ((extChartAt (model 3) α).symm y))
    (r17EuclideanEquiv.injective h1)
  rwa [trivToE_trivFromE (model 3) α hb, trivToE_trivFromE (model 3) α hb] at h2

end Cylinder

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {τ₀ : ℝ}
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- Weak axial invariance in one chart. From the soliton and an escaping sequence alone, on
the CGH data carrying the classified R21 cylinder: in every common chart and on every
connected compact set of the working cylinder, along one subsequence the actual axes
converge to `τ√C` times the coordinates `A` of the axial field of the cylinder, with one
sign `τ`, the fields with uniform component C⁰ bounds of field and source converge to a
continuous `v`, and `v` satisfies the weak form of `L_A v = [A, v] = 0`. No connection and
no derivative of `v` enter the limit identity. -/
theorem steady_normalized_CGH_weak_axial_invariance (h : SteadyNoncollapsed3 g f κ) (p : M)
    (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop) :
    ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
        (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
        (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
        (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
        (mark : SpatialNeckSphere)
        (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M),
        e (mark, 0) = P.basepoint ∧
        (∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
          scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num))) ∧
        ∃ C : ℝ, 0 < C ∧
        ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3), y₀ ∈ (extChartAt (model 3) α).target →
        ∀ (b : OrthonormalBasis (Fin 3) ℝ E3),
        ∃ a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
        ∀ (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ),
        let U := fun k t => cghSupVector Phi k
          (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
        let Q := fun k t => cghSupVector Phi k
          (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
        let c := shiftedRealCoordinates b τ₀ y₀
        let A := localVectorCoordinates α (supAxisField e)
        ∀ (B S : ℝ), 0 ≤ B → 0 ≤ S →
        (∀ n k z, z ∈ parabolicCylinder a.radius →
          ‖vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ B) →
        (∀ n k z, z ∈ parabolicCylinder a.radius →
          ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ S) →
        ∀ K : Set ST, IsCompact K → IsPreconnected K → K ⊆ parabolicCylinder (a.radius/2) →
        ∀ σ₀ : ℕ → ℕ, StrictMono σ₀ →
        ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∃ v : ST → Model 3, ContinuousOn v K ∧
          (∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ₀ (σ n)))
            (U (co.φ (a.start+σ₀ (σ n))) (c z).1) (c z).2) atTop (𝓝 (v z))) ∧
          ∃ τ : ℝ, (τ = 1 ∨ τ = -1) ∧
          (∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ₀ (σ n)))
            (steadyCGHAxis h p x Phi (co.φ (a.start+σ₀ (σ n))) (c z).1) (c z).2) atTop
            (𝓝 ((τ * Real.sqrt C) • A (c z).2))) ∧
          ∀ φ : ST → ℝ, ContDiff ℝ 1 φ → HasCompactSupport φ → tsupport φ ⊆ K → ∀ k : Fin 3,
            ∫ z, weakLieIntegrand (v z) (A (c z).2) (fderiv ℝ A (c z).2) (φ z)
              (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k = 0 := by
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,C,hC,H⟩ :=
    steady_normalized_CGH_weak_bracket_limit h p x hescape
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,C,hC,?_⟩
  intro τ₀ hτ₀ α y₀ hy₀ b
  obtain ⟨a,Ha⟩ := H τ₀ hτ₀ α y₀ hy₀ b
  refine ⟨a,?_⟩
  intro V d
  dsimp only
  intro B S hB hS hval hsource K hK hpre hKR σ₀ hσ₀
  have Hk := Ha V d
  dsimp only at Hk
  obtain ⟨σ,hσ,v,W,hvK,_hWK,hvc,hwc,_hident,hone,hweak⟩ :=
    Hk B S hB hS hval hsource K hK hKR σ₀ hσ₀
  obtain ⟨τ,hτ,hall⟩ := hone hpre
  have hy : ∀ z ∈ K, (shiftedRealCoordinates b τ₀ y₀ z).2 ∈ (extChartAt (model 3) α).target := by
    intro z hz
    have hzo : z ∈ parabolicCylinder a.outer :=
      parabolicCylinder_mono (by linarith [a.radius_pos])
        (by linarith [a.radius_pos, a.radius_lt_outer]) (hKR hz)
    exact (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z hzo).1
  have ht : ∀ z ∈ K, (shiftedRealCoordinates b τ₀ y₀ z).1 < 0 := by
    intro z hz
    have hzr : z ∈ parabolicCylinder a.radius :=
      parabolicCylinder_mono (half_pos a.radius_pos).le (half_le_self a.radius_pos.le) (hKR hz)
    have h1 := a.time z hzr
    rw [show (steadyNormalizedSeq h p x).D = ancientTimeInterval from rfl,
      ancientTimeInterval_regular] at h1
    exact h1
  have hWA : ∀ z ∈ K, W z = (τ * Real.sqrt C) • localVectorCoordinates α (supAxisField e)
      (shiftedRealCoordinates b τ₀ y₀ z).2 := fun z hz =>
    supAxisField_identify e α (hy z hz) (W z) (τ * Real.sqrt C) (hall z hz)
  refine ⟨σ,hσ,v,hvK,hvc,τ,hτ,?_,?_⟩
  · intro z hz
    rw [← hWA z hz]
    exact hwc z hz
  intro φ hφ hφc hφK k
  have hτC : τ * Real.sqrt C ≠ 0 :=
    mul_ne_zero (by rcases hτ with rfl | rfl <;> norm_num) (Real.sqrt_pos.mpr hC).ne'
  have hφ0 : ∀ z, z ∉ K → φ z = 0 := fun z hz =>
    image_eq_zero_of_notMem_tsupport (fun h => hz (hφK h))
  have hdφ0 : ∀ z, z ∉ K → fderiv ℝ φ z = 0 := fun z hz =>
    fderiv_eq_zero_off_tsupport (fun h => hz (hφK h))
  have hpt : ∀ z, weakBracketMain (v z) (W z)
      (localConnectionForm (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
        (shiftedRealCoordinates b τ₀ y₀ z).2) (φ z)
      (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k =
      -(τ * Real.sqrt C) * weakLieIntegrand (v z)
        (localVectorCoordinates α (supAxisField e) (shiftedRealCoordinates b τ₀ y₀ z).2)
        (fderiv ℝ (localVectorCoordinates α (supAxisField e)) (shiftedRealCoordinates b τ₀ y₀ z).2)
        (φ z) (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k := by
    intro z
    by_cases hz : z ∈ K
    · have hda : ∀ w, fderiv ℝ (localVectorCoordinates α (supAxisField e))
          (shiftedRealCoordinates b τ₀ y₀ z).2 w =
          -localConnectionForm (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
            (shiftedRealCoordinates b τ₀ y₀ z).2 w
            (localVectorCoordinates α (supAxisField e) (shiftedRealCoordinates b τ₀ y₀ z).2) :=
        fun w => supAxisField_coordinates_fderiv _ e _ _ (hmodel _ (ht z hz).le) α (hy z hz) w
      have hsym := localConnectionForm_symm
        (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α (hy z hz)
        (localVectorCoordinates α (supAxisField e) (shiftedRealCoordinates b τ₀ y₀ z).2) (v z)
      rw [hWA z hz, weakBracketMain_smul, weakBracketMain_eq_neg_weakLie _ _ _ _ hda hsym]
      ring
    · simp [weakBracketMain, weakLieIntegrand, hφ0 z hz, hdφ0 z hz]
  have hmain := hweak φ hφ hφc hφK k
  simp_rw [hpt] at hmain
  rw [integral_const_mul] at hmain
  rcases mul_eq_zero.mp hmain with h0 | h0
  · exact absurd (neg_eq_zero.mp h0) hτC
  · exact h0

end BryantVerification.VectorTransport
