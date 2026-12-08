import BryantSymmetry.SteadyCGHAxisIdentification
import BryantSymmetry.CGHContractionLimits
import BryantSymmetry.SteadyHalfLineCylinder
import BryantSymmetry.ShrinkingCylinderAxis

/-! The limit of the actual normalized axes, identified without convergence hypotheses.

`steady_cgh_axis_identification_of_limits` keeps three convergence premises explicit and
reads the conclusion on `unitCylinderMetric`. Here the three premises are derived for the
subsequence produced by `steady_cgh_axis_countable_compactness`, and the conclusion is
read on the cylinder classified on the same half-line CGH data:

* the limit components have the positive Hamilton energy `C` for `co.gInf`;
* the limit is Ricci-null for `co.gInf`;
* in the cylinder coordinates of that very limit metric it is `± √C` times the axial
  field, hence nonzero.

The sign is asserted pointwise here; one sign on connected compact sets is proved in
`SteadyCGHAxisSign`. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.CheegerGromovCompactness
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
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

/-- The Ricci tensor in the supnorm model is the Ricci tensor of the native metric. -/
theorem supMetric_ricci {N : Type*} [TopologicalSpace N]
    [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N] [IsManifold (𝓡 3) ∞ N] [T2Space N]
    (γ : SmoothRiemannianMetric (𝓡 3) N) (x : N) (v w : Model 3) :
    ricciTensor (supMetric γ) x v w =
      ricciTensor γ x (r17EuclideanEquiv v) (r17EuclideanEquiv w) := by
  unfold supMetric
  rw [ricciTensor_cross, cghSupEquiv_mfderiv]
  rfl

variable {τ₀ : ℝ}
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- The three contraction limits are derived, and give the Hamilton energy and the
Ricci-null condition for every limit of the chart components of the actual axes. -/
theorem steady_cgh_axis_limit_energy_Ricci (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt) :
    ∃ C : ℝ, 0 < C ∧ ∀ (τ₀ : ℝ) (α : P.M) (y₀ : Model 3)
      (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
      (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) (σ : ℕ → ℕ), StrictMono σ →
      ∀ (z : ST), z ∈ parabolicCylinder a.radius → ∀ w : Model 3,
      Tendsto (fun n => localVectorCoordinates (a.center (σ n))
        (steadyCGHAxis h p x Phi (co.φ (a.start+σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
        (shiftedRealCoordinates b τ₀ y₀ z).2) atTop (𝓝 w) →
      (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)).inner
          ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
          (trivFromE (model 3) α
            ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2) w)
          (trivFromE (model 3) α
            ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2) w) = C ∧
      ricciTensor (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1))
          ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
          (trivFromE (model 3) α
            ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2) w)
          (trivFromE (model 3) α
            ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2) w) ≤ 0 := by
  obtain ⟨C,η,hC,_hη,hid⟩ := steady_cgh_axis_energy_Ricci h p x Phi hsrc htgt
  refine ⟨C,hC,?_⟩
  intro τ₀ α y₀ b a σ hσ z hz w hw
  let c := shiftedRealCoordinates b τ₀ y₀ z
  have hτ : Tendsto (fun n => a.start+σ n) atTop atTop :=
    tendsto_atTop_mono (fun n => (hσ.id_le n).trans (Nat.le_add_left _ _)) tendsto_id
  have hr := (steady_normalization_scale_diverges h p x hescape).comp
    (hphi.tendsto_atTop.comp (co.strictMono.tendsto_atTop.comp hτ))
  obtain ⟨hE,hRic⟩ := cgh_contraction_limits Phi R bf hsrc htgt co rfl α y₀ b a hσ z hz
    (fun n => steadyCGHAxis h p x Phi (co.φ (a.start+σ n)) c.1) w hw
  have hS := cgh_scalar_tendsto Phi R bf hsrc htgt co rfl α y₀ b a hσ z hz
  exact axis_scalar_limits hr hS hE hRic
    (fun n => (hid (co.φ (a.start+σ n)) c.1
      ((extChartAt (model 3) (a.center (σ n))).symm c.2)).1)
    (fun n => (hid (co.φ (a.start+σ n)) c.1
      ((extChartAt (model 3) (a.center (σ n))).symm c.2)).2)

/-- Unconditional identification of the limit of the actual axes. From the soliton and an
escaping sequence alone: one family of CGH maps and one half-line limit carry the
classified cylinder, the compactness of the axes, and the identification of every
pointwise limit of the axis components with `± √C` times the axial field of that
cylinder. The limit is nonzero. -/
theorem steady_normalized_CGH_axis_limit (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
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
        ∀ (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3))),
        ∃ a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
          ∀ K : ℕ → Set ST, (∀ j, IsCompact (K j)) →
          (∀ j, K j ⊆ parabolicCylinder (a.radius/2)) →
          ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∀ j, ∃ v : K j → (Fin 3 → ℂ), Continuous v ∧
            TendstoUniformly (fun n (z : K j) k =>
              vectorFamilyEuclidean (steadyCGHAxis h p x Phi (co.φ (a.start+σ n)))
                (a.center (σ n)) b τ₀ y₀ k z) v atTop ∧
            ∀ z : K j, ∃ w : Model 3, (∀ k, v z k = (w k : ℂ)) ∧ w ≠ 0 ∧
              ∃ τ : ℝ, (τ = 1 ∨ τ = -1) ∧
                r17EuclideanEquiv (trivFromE (model 3) α
                  ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2) w) =
                mfderiv SpatialNeckCylinderModel I3 e
                  (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
                  ((0, τ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel
                    (e.symm ((extChartAt (model 3) α).symm
                      (shiftedRealCoordinates b τ₀ y₀ z).2))) := by
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,_hconn,_hcomp,mark,e,hmark,hmodel⟩ :=
    steady_normalized_cylindrical_extensions h p x hescape
  obtain ⟨C,hC,hlim⟩ := steady_cgh_axis_limit_energy_Ricci h p x hescape hphi Phi R bf hsrc htgt co
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,C,hC,?_⟩
  intro τ₀ hτ₀ α y₀ hy₀ b
  obtain ⟨a,hcompact⟩ := steady_cgh_axis_countable_compactness h p x Phi R bf hsrc htgt co
    hτ₀ α y₀ hy₀ b
  refine ⟨a,?_⟩
  intro K hK hKR
  obtain ⟨σ,hσ,hv⟩ := hcompact K hK hKR
  refine ⟨σ,hσ,fun j => ?_⟩
  obtain ⟨v,hvc,hvu⟩ := hv j
  refine ⟨v,hvc,hvu,fun z => ?_⟩
  have hzr : (z : ST) ∈ parabolicCylinder a.radius :=
    parabolicCylinder_mono (by linarith [a.radius_pos]) (by linarith [a.radius_pos])
      (hKR j z.property)
  let c := shiftedRealCoordinates b τ₀ y₀ (z : ST)
  let q : P.M := (extChartAt (model 3) α).symm c.2
  let w : Model 3 := fun k => (v z k).re
  have hpt := hvu.tendsto_at z
  have hcoord : Tendsto (fun n => localVectorCoordinates (a.center (σ n))
      (steadyCGHAxis h p x Phi (co.φ (a.start+σ n)) c.1) c.2) atTop (𝓝 w) := by
    rw [tendsto_pi_nhds]
    intro k
    exact (Complex.continuous_re.tendsto _).comp ((tendsto_pi_nhds.mp hpt) k)
  have hw : ∀ k, v z k = (w k : ℂ) := by
    intro k
    have h2 : Tendsto (fun n => ((localVectorCoordinates (a.center (σ n))
        (steadyCGHAxis h p x Phi (co.φ (a.start+σ n)) c.1) c.2 k : ℝ) : ℂ)) atTop
        (𝓝 ((w k : ℝ) : ℂ)) :=
      (Complex.continuous_ofReal.tendsto _).comp ((tendsto_pi_nhds.mp hcoord) k)
    exact tendsto_nhds_unique ((tendsto_pi_nhds.mp hpt) k) h2
  obtain ⟨hE,hRic⟩ := hlim τ₀ α y₀ b a σ hσ (z : ST) hzr w hcoord
  have ht : c.1 < 0 := by
    have h1 := a.time (z : ST) hzr
    rw [show (steadyNormalizedSeq h p x).D = ancientTimeInterval from rfl,
      ancientTimeInterval_regular] at h1
    exact h1
  let W : EuclideanSpace ℝ (Fin 3) := r17EuclideanEquiv (trivFromE (model 3) α q w)
  have hE' : (co.gInf c.1).inner q W W = C :=
    (supMetric_inner (co.gInf c.1) q _ _).symm.trans hE
  have hR' : ricciTensor (co.gInf c.1) q W W ≤ 0 :=
    (supMetric_ricci (co.gInf c.1) q _ _).symm.trans_le hRic
  obtain ⟨τ,hτ,hW,hWn⟩ := classified_cylinder_axis_at (co.gInf c.1) e c.1 (by linarith)
    (hmodel c.1 ht.le) hC q W hE' hR'
  refine ⟨w,hw,?_,τ,hτ,hW⟩
  intro h0
  apply hWn
  change r17EuclideanEquiv (trivFromE (model 3) α q w) = 0
  rw [h0, map_zero, map_zero]

end BryantVerification.VectorTransport
