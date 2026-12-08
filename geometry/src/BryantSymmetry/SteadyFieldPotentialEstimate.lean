import BryantSymmetry.ChartPotentialPairing

/-! The cylinder estimate for the normalized soliton fields, together with the pairing with
the actual axis, along one sequence.

This is `steady_normalized_CGH_field_estimate` with three changes, needed to close the
argument on the soliton.

* The decay of the drift is replaced by its only consequence used in the proof: in every
  common chart of the slab the coordinate sources tend to zero. For solutions on a compact
  sublevel this is all that is available.
* The constant `Cax` of the limit axis is part of the data.
* The conclusion contains, along the same sequence `μ` and with one sign, the closeness of
  the pairing of an arbitrary tangent vector with the actual axis to `sg √Cax` times its
  axial component (`SlabPairingBound`), at every point of the slab and every time of a
  compact interval of `[1-λ, 0)`. By `steady_cgh_potential_pairing` this is the statement
  that the potential in the CGH coordinates is close to an affine function of the axial
  coordinate. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory Metric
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
open BryantVerification.CylinderVector BryantVerification.Angular
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "E2" => EuclideanSpace ℝ (Fin 2)
local notation "ST" => WithLp 2 (ℝ × E3)
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : MeasurableSpace SpatialNeckSphere := borel SpatialNeckSphere
private local instance : BorelSpace SpatialNeckSphere := ⟨rfl⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- **The cylinder estimate for the fields and the pairing with the actual axis, along one
sequence.** -/
theorem steady_normalized_CGH_field_potential_estimate (h : SteadyNoncollapsed3 g f κ) (p : M)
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
        ∃ Cax : ℝ, 0 < Cax ∧ ∃ A : ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3),
          y₀ ∈ (extChartAt (model 3) α).target → ∀ b : OrthonormalBasis (Fin 3) ℝ E3,
          CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
        ∀ (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ),
        let U := fun k t => cghSupVector Phi k
          (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
        ∀ (b₀ : OrthonormalBasis (Fin 3) ℝ E3) {lam C Lh : ℝ} (_ : 1 < lam) (_ : 0 ≤ C)
          (_ : 0 ≤ Lh),
        (∀ k, 0 < d k) →
        (∀ (τ₀ : ℝ) (hτ₀ : τ₀ ∈ Ico (1-lam) (0:ℝ)) (θ₀ : SpatialNeckSphere) (ζ₀ : ℝ)
          (_ : ζ₀ ∈ Icc (-Lh) Lh),
          let a := A τ₀ hτ₀.2 (e (θ₀, ζ₀))
            (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
            (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀
          ∃ src : ℕ → ℝ, Tendsto src atTop (𝓝 0) ∧ ∀ᶠ n in atTop, ∀ k z,
            z ∈ parabolicCylinder a.radius →
            ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
              (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
                (d (co.φ (a.start+n))) (V (co.φ (a.start+n))) t)) (a.center n) b₀ τ₀
              (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) k z‖ ≤ src n) →
        (∀ (τ₀ : ℝ) (hτ₀ : τ₀ ∈ Ico (1-lam) (0:ℝ)) (θ₀ : SpatialNeckSphere) (ζ₀ : ℝ)
          (_ : ζ₀ ∈ Icc (-Lh) Lh),
          let a := A τ₀ hτ₀.2 (e (θ₀, ζ₀))
            (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
            (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀
          (∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder a.radius,
            (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n))
              (shiftedRealCoordinates b₀ τ₀
                (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).1)).inner
              ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b₀ τ₀
                (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).2)
              (U (co.φ (a.start+n)) (shiftedRealCoordinates b₀ τ₀
                  (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).1
                ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b₀ τ₀
                  (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).2))
              (U (co.φ (a.start+n)) (shiftedRealCoordinates b₀ τ₀
                  (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).1
                ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b₀ τ₀
                  (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).2)) ≤ C)) →
        ∃ μ : ℕ → ℕ, StrictMono μ ∧
          (∀ {t₁ t₂ : ℝ}, 1 - lam/2 ≤ t₁ → t₂ < 0 → ∀ ε : ℝ, 0 < ε →
          ∀ᶠ n in atTop, ∀ t ∈ Icc t₁ t₂, ∃ ℓ : ℝ, ∀ (θ : SpatialNeckSphere), ∀ ζ ∈ Icc (-Lh) Lh,
            (metricFieldNorm g (V (co.φ (μ n)) - ℓ • potentialGradientSection g f)
              ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi (co.φ (μ n)))))⁻¹ * t)
                ((r17ThreeEquiv M) (Phi.map (co.φ (μ n)) (e (θ, ζ))))))^2 ≤
              (weakWindowConstant*C*((1-t)/lam) + ε) * (d (co.φ (μ n)))^2) ∧
          ∃ sg : ℝ, (sg = 1 ∨ sg = -1) ∧
            ∀ {t₁ t₂ : ℝ}, 1 - lam ≤ t₁ → t₂ < 0 → ∀ ε : ℝ, 0 < ε →
            ∀ᶠ n in atTop, ∀ t ∈ Icc t₁ t₂, ∀ (θ : SpatialNeckSphere), ∀ ζ ∈ Icc (-Lh) Lh,
              ∃ y : SourceDomain Phi (co.φ (μ n)), (y : P.M) = e (θ, ζ) ∧
                SlabPairingBound Phi hsrc htgt e (steadyCGHAxis h p x Phi)
                  (sg * Real.sqrt Cax) ε (co.φ (μ n)) t y := by
  classical
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,Cax,hCax,A,H⟩ :=
    steady_normalized_CGH_uniform_limit h p x hescape
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,Cax,hCax,A,?_⟩
  intro V d
  dsimp only
  intro b₀ lam C Lh hlam hC hLh hdpos hdecay hfield
  have hτ : ∀ i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)), i.1.1 < 0 := fun i => i.2.1.2
  have hrad : ∀ i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)), 0 < (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius := fun i => (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius_pos
  have h0 : (0:ℝ) ∈ Icc (-Lh) Lh := ⟨by linarith, hLh⟩
  -- the compact sets and the open sets of the charts
  have hKc : ∀ i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)), IsCompact (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4)) := fun i => closedParabolicCylinder_compact _
  have hKhalf : ∀ i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)), (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4)) ⊆ parabolicCylinder ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/2) := fun i =>
    closedParabolicCylinder_subset (by linarith [hrad i]) (by linarith [hrad i])
  have hKr : ∀ i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)), (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4)) ⊆ parabolicCylinder (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius := fun i =>
    closedParabolicCylinder_subset (by linarith [hrad i]) (by linarith [hrad i])
  have hKo : ∀ i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)), (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4)) ⊆ parabolicCylinder (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).outer := fun i =>
    (hKr i).trans (parabolicCylinder_mono (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius_pos.le (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius_lt_outer.le)
  have hOpen : ∀ i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)), IsOpen {q : ℝ × SpatialNeckCylinder | e q.2 ∈ (chartAt (Model 3) (e (i.1.2.1, i.1.2.2))).source ∧
      (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
        (q.1, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e q.2)) ∈ interior (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4))} := fun i =>
    chart_region_isOpen e (e (i.1.2.1, i.1.2.2)) b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4))
  have hCentre : ∀ i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)), (i.1 : ℝ × SpatialNeckCylinder) ∈ {q : ℝ × SpatialNeckCylinder | e q.2 ∈ (chartAt (Model 3) (e (i.1.2.1, i.1.2.2))).source ∧
      (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
        (q.1, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e q.2)) ∈ interior (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4))} := fun i => by
    refine ⟨mem_chart_source (Model 3) (e (i.1.2.1, i.1.2.2)), ?_⟩
    show (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm (i.1.1, (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))) ∈ interior (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4))
    rw [shiftedRealHomeomorph_symm_center]
    exact zero_mem_interior_closedParabolicCylinder (by linarith [hrad i])
  -- a countable subfamily covers the region
  obtain ⟨s, hsc, hsU⟩ := TopologicalSpace.countable_cover_nhds
    (f := fun i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)) => (Subtype.val ⁻¹' {q : ℝ × SpatialNeckCylinder | e q.2 ∈ (chartAt (Model 3) (e (i.1.2.1, i.1.2.2))).source ∧
      (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
        (q.1, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e q.2)) ∈ interior (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4))} : Set ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh))))
    (fun i => continuous_subtype_val.continuousAt.preimage_mem_nhds
      ((hOpen i).mem_nhds (hCentre i)))
  have hcov : ∀ q ∈ (Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)), ∃ i ∈ s, q ∈ {q : ℝ × SpatialNeckCylinder | e q.2 ∈ (chartAt (Model 3) (e (i.1.2.1, i.1.2.2))).source ∧
      (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
        (q.1, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e q.2)) ∈ interior (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4))} := by
    intro q hq
    have hmem : (⟨q, hq⟩ : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh))) ∈ (univ : Set ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh))) := mem_univ _
    rw [← hsU] at hmem
    obtain ⟨i, hi, hqi⟩ := mem_iUnion₂.mp hmem
    exact ⟨i, hi, hqi⟩
  -- the limit along a diagonal sequence
  have key := H V d s hsc (fun i => i.1.1) hτ (fun i => (e (i.1.2.1, i.1.2.2))) (fun i => (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))))
    (fun i => mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) (fun _ => b₀) (fun i => (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4)))
    (fun i => Real.sqrt (9*(A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).A*C))
    (fun i hi => by
      have hfield_i := hfield i.1.1 i.2.1 i.1.2.1 i.1.2.2 i.2.2.2
      refine ⟨Real.sqrt_nonneg _, hKc i, closedParabolicCylinder_isPreconnected _, hKhalf i, ?_,
        hdecay i.1.1 i.2.1 i.1.2.1 i.1.2.2 i.2.2.2⟩
      filter_upwards [hfield_i] with n hn
      intro k z hz
      have hro : parabolicCylinder (V := E3) (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius ⊆ parabolicCylinder (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).outer :=
        parabolicCylinder_mono (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius_pos.le (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius_lt_outer.le
      have hbound := (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).bounds n z hz
      have hh := localVectorCoordinates_bound _ ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).center n) b₀ _ ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).chart n z (hro hz))
        (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).A_pos hC hbound.1 hbound.2.1 (hn z hz) k
      simpa only [vectorFamilyEuclidean, complexCoordinateLift, complexModelComponent_apply,
        Complex.norm_real, Real.norm_eq_abs] using hh)
  dsimp only at key
  obtain ⟨μ, hμ, v, hv, Hw⟩ := key
  have hsgn := fun (i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh))) (hi : i ∈ s) => (hv i hi).2.2.2
  choose! sg hsg using hsgn
  -- the glued weak solution, read at the height zero
  obtain ⟨W, u, hW, hu, hread⟩ := Hw (a₀ := 1-lam) (c₀ := 0) (by norm_num) 0
    (fun t ht θ => by
      obtain ⟨i, hi, hq⟩ := hcov (t, (θ, 0)) ⟨Ioo_subset_Ico_self ht, mem_univ θ, h0⟩
      exact ⟨i, hi, hq.1, hq.2⟩)
  -- it is read at every height of the slab
  have hreadH : ∀ t ∈ Ico (1-lam) (0:ℝ), ∀ (θ : SpatialNeckSphere), ∀ ζ ∈ Icc (-Lh) Lh, ∀ i ∈ s,
      e (θ, ζ) ∈ (chartAt (Model 3) (e (i.1.2.1, i.1.2.2))).source →
      (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
        (t, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ))) ∈ interior (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4)) →
      chartCylField e (e (i.1.2.1, i.1.2.2)) θ b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (v i) (t, cylCoord θ (θ, ζ)) =
        ((W t θ : E2), u t θ) := by
    intro t ht θ ζ hζ i hi h1 h2
    exact cgh_reading_all_heights Phi R bf hsrc htgt co e
      (fun k t => cghSupVector Phi k
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t))
      (fun i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)) => i.1.1) (fun i => (e (i.1.2.1, i.1.2.2))) (fun i => (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))) (fun _ => b₀)
      (fun i => (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀)) (fun i => (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4))) v hμ s (fun i _ => hKo i)
      (fun i hi z hz => (hv i hi).2.1.tendsto_at hz) (fun i hi => (hv i hi).2.2.1)
      (F := fun t θ => ((W t θ : E2), u t θ)) (ζ₀ := 0) hread
      (fun ζ' hζ' => by
        obtain ⟨j, hj, hq⟩ := hcov (t, (θ, ζ')) ⟨ht, mem_univ θ, uIcc_subset_Icc hζ h0 hζ'⟩
        exact ⟨j, hj, hq.1, hq.2⟩) hi h1 h2
  -- the bound of the fields passes to the limit
  have hWu : ∀ t ∈ Ico (1-lam) (0:ℝ), ∀ θ : SpatialNeckSphere,
      2*(1-t)*roundAngularMetric.inner θ (W t θ) (W t θ) + (u t θ)^2 ≤ C := by
    intro t ht θ
    obtain ⟨i, hi, hq⟩ := hcov (t, (θ, 0)) ⟨ht, mem_univ θ, h0⟩
    have hsrc_i : e (θ, 0) ∈ (chartAt (Model 3) (e (i.1.2.1, i.1.2.2))).source := hq.1
    have hint_i : (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
        (t, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, 0))) ∈ interior (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4)) := hq.2
    have hrd := hread t θ i hi hsrc_i hint_i
    have hfield_i := hfield i.1.1 i.2.1 i.1.2.1 i.1.2.2 i.2.2.2
    obtain ⟨m₀, hm₀⟩ := eventually_atTop.mp hfield_i
    have hstart : (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start ≤ μ ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + m₀) :=
      (Nat.le_add_right _ _).trans (hμ.id_le _)
    have hσ : StrictMono (fun n => μ (n + ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + m₀)) - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start) :=
      strictMono_tail_sub hμ hstart
    have hge : ∀ n, m₀ ≤ μ (n + ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + m₀)) - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start := by
      intro n
      have h1 : n + ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + m₀) ≤ μ (n + ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + m₀)) := hμ.id_le _
      omega
    have hzK := interior_subset hint_i
    have hz := hKr i hzK
    have hsh : shiftedRealCoordinates b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))
        ((shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
          (t, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, 0)))) =
        (t, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, 0))) :=
      (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).apply_symm_apply _
    have hc := (hv i hi).2.1.tendsto_at hzK
    rw [hsh] at hc
    have hc' := tendsto_reindex (fun j => localVectorCoordinates ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).center j)
      (cghSupVector Phi (co.φ ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + j))
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi (co.φ ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + j)))))⁻¹)
          (d (co.φ ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + j))) (V (co.φ ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + j))) t))
      (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, 0))))
      (σ := fun n => μ n - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start)
      (σ' := fun n => μ (n + ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + m₀)) - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start)
      (ρ := fun n => n + ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + m₀)) (tendsto_add_atTop_nat _) (fun n => rfl) hc
    have hb := cgh_reading_bound Phi R bf hsrc htgt co e rfl hmodel (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) b₀
      (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀)
      (fun k t => cghSupVector Phi k
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t))
      hσ hz hsh hc' (C := C) (fun n => by
        have h1 := hm₀ _ (hge n) _ hz
        rw [hsh] at h1
        exact h1)
    have hV : (cylVector e (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, 0)))
        (v i ((shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
          (t, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, 0))))) : E2 × ℝ) =
        ((W t θ : E2), u t θ) :=
      (chartCylField_cylCoord e (e (i.1.2.1, i.1.2.2)) b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (v i) t θ 0).symm.trans hrd
    rw [hV] at hb
    have hpt : (e.symm ((extChartAt (model 3) (e (i.1.2.1, i.1.2.2))).symm
        (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, 0))))).1 = θ := by
      rw [(extChartAt (model 3) (e (i.1.2.1, i.1.2.2))).left_inv (by
        rw [extChartAt_source (I := model 3)]
        exact hsrc_i), e.symm_apply_apply]
    have hcg := roundAngular_inner_congr hpt (W t θ)
    change 2*(1-t)*roundAngularMetric.inner (e.symm ((extChartAt (model 3) (e (i.1.2.1, i.1.2.2))).symm
      (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, 0))))).1 (W t θ) (W t θ) + (u t θ)^2 ≤ C at hb
    rw [hcg] at hb
    exact hb
  -- the estimate of the limit and the bound of the axial constants
  have hest := weakWindowConstant_spec (le_refl (0:ℝ)) (by linarith : 1 - (0:ℝ) < lam) W u hW hu
    hC (fun t ht θ => hWu t (Ioo_subset_Ico_self ht) θ)
  choose! c₀ hc₀ using hest
  have hlam0 : 0 < lam := by linarith
  have hκ : ∀ t ∈ Ico (1-lam/2) (0:ℝ),
      (1-0)*weakWindowConstant*C*((1-t)/lam) ≤ weakWindowConstant*C := by
    intro t ht
    have h1 : (1-t)/lam ≤ 1 := by
      rw [div_le_one hlam0]
      linarith [ht.1]
    have h2 : 0 ≤ weakWindowConstant*C := mul_nonneg weakWindowConstant_nonneg hC
    calc (1-0)*weakWindowConstant*C*((1-t)/lam) = weakWindowConstant*C*((1-t)/lam) := by ring
      _ ≤ weakWindowConstant*C*1 := mul_le_mul_of_nonneg_left h1 h2
      _ = weakWindowConstant*C := mul_one _
  have hMc : ∀ t ∈ Ico (1-lam/2) (0:ℝ),
      |c₀ t| ≤ Real.sqrt C + Real.sqrt (weakWindowConstant*C) := by
    intro t ht
    have ht' : t ∈ Ico (1-lam) (0:ℝ) := ⟨by linarith [ht.1], ht.2⟩
    have hin := metric_inner_self_nonneg roundAngularMetric mark (W t mark)
    have h1t : 0 < 1 - t := by linarith [ht.2]
    have hterm : 0 ≤ 2*(1-t)*roundAngularMetric.inner mark (W t mark) (W t mark) :=
      mul_nonneg (mul_nonneg (by norm_num) h1t.le) hin
    have hu2 : (u t mark)^2 ≤ C := by
      have := hWu t ht' mark
      linarith
    have hd2 : (u t mark - c₀ t)^2 ≤ weakWindowConstant*C := by
      have h3 := hc₀ t ht mark
      have h4 := hκ t ht
      linarith
    have e1 : c₀ t = u t mark - (u t mark - c₀ t) := by ring
    rw [e1]
    exact (abs_sub _ _).trans (add_le_add (Real.abs_le_sqrt hu2) (Real.abs_le_sqrt hd2))
  -- one sign of the limit axis
  have hΩ : IsPreconnected (Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)) :=
    isPreconnected_Ico.prod (isPreconnected_univ.prod isPreconnected_Icc)
  obtain ⟨σs, hσs, hsame⟩ := exists_common_sign hΩ (fun i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)) => {q : ℝ × SpatialNeckCylinder | e q.2 ∈ (chartAt (Model 3) (e (i.1.2.1, i.1.2.2))).source ∧
      (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
        (q.1, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e q.2)) ∈ interior (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4))}) hOpen sg s
    (fun i hi => (hsg i hi).1)
    (fun q hq => by
      obtain ⟨i, hi, hqi⟩ := hcov q hq
      exact mem_iUnion₂.mpr ⟨i, hi, hqi⟩)
    (fun i hi j hj hne => by
      obtain ⟨q, hqΩ, hqi, hqj⟩ := hne
      have hsh_i : shiftedRealCoordinates b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))
          ((shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
            (q.1, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e q.2))) =
          (q.1, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e q.2)) :=
        (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).apply_symm_apply _
      have hsh_j : shiftedRealCoordinates b₀ j.1.1 (extChartAt (model 3) (e (j.1.2.1, j.1.2.2)) (e (j.1.2.1, j.1.2.2)))
          ((shiftedRealHomeomorph b₀ j.1.1 (extChartAt (model 3) (e (j.1.2.1, j.1.2.2)) (e (j.1.2.1, j.1.2.2)))).symm
            (q.1, extChartAt (model 3) (e (j.1.2.1, j.1.2.2)) (e q.2))) =
          (q.1, extChartAt (model 3) (e (j.1.2.1, j.1.2.2)) (e q.2)) :=
        (shiftedRealHomeomorph b₀ j.1.1 (extChartAt (model 3) (e (j.1.2.1, j.1.2.2)) (e (j.1.2.1, j.1.2.2)))).apply_symm_apply _
      refine cgh_axis_sign_eq_of_overlap Phi R bf hsrc htgt co e (steadyCGHAxis h p x Phi) (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀) (A j.1.1 (hτ j) (e (j.1.2.1, j.1.2.2)) (extChartAt (model 3) (e (j.1.2.1, j.1.2.2)) (e (j.1.2.1, j.1.2.2))) (mem_extChartAt_target (I := model 3) (e (j.1.2.1, j.1.2.2))) b₀) hμ
        (hKo i (interior_subset hqi.2)) (hKo j (interior_subset hqj.2)) hCax
        ((hsg i hi).2.tendsto_at (interior_subset hqi.2))
        ((hsg j hj).2.tendsto_at (interior_subset hqj.2)) ?_ ?_
      · rw [hsh_i, hsh_j]
      · rw [hsh_i, hsh_j]
        show (extChartAt (model 3) (e (i.1.2.1, i.1.2.2))).symm (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e q.2)) =
          (extChartAt (model 3) (e (j.1.2.1, j.1.2.2))).symm (extChartAt (model 3) (e (j.1.2.1, j.1.2.2)) (e q.2))
        rw [(extChartAt (model 3) (e (i.1.2.1, i.1.2.2))).left_inv (by
            rw [extChartAt_source (I := model 3)]
            exact hqi.1),
          (extChartAt (model 3) (e (j.1.2.1, j.1.2.2))).left_inv (by
            rw [extChartAt_source (I := model 3)]
            exact hqj.1)])
  have hsgall : ∀ i ∈ s, sg i = σs := fun i hi => hsame i hi ⟨i.1, i.2, hCentre i⟩
  have hZσ : ∀ i ∈ s, TendstoUniformlyOn (fun n z => localVectorCoordinates
      ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).center (μ n - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start))
      (steadyCGHAxis h p x Phi (co.φ ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + (μ n - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start)))
        (shiftedRealCoordinates b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) z).1)
      (shiftedRealCoordinates b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) z).2)
      (fun z => (σs * Real.sqrt Cax) • localVectorCoordinates (e (i.1.2.1, i.1.2.2)) (supAxisField e)
        (shiftedRealCoordinates b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) z).2) atTop (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4)) := by
    intro i hi
    have h1 := (hsg i hi).2
    rw [hsgall i hi] at h1
    exact h1
  -- the pairing with the actual axis on the slab
  have hPair : ∀ {t₁ t₂ : ℝ}, 1 - lam ≤ t₁ → t₂ < 0 → ∀ ε : ℝ, 0 < ε →
      ∀ᶠ n in atTop, ∀ t ∈ Icc t₁ t₂, ∀ (θ : SpatialNeckSphere), ∀ ζ ∈ Icc (-Lh) Lh,
        ∃ y : SourceDomain Phi (co.φ (μ n)), (y : P.M) = e (θ, ζ) ∧
          SlabPairingBound Phi hsrc htgt e (steadyCGHAxis h p x Phi) (σs * Real.sqrt Cax) ε (co.φ (μ n)) t y := by
    intro t₁ t₂ ht₁ ht₂ ε hε
    have hQ : IsCompact (Icc t₁ t₂ ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)) :=
      isCompact_Icc.prod (isCompact_univ.prod isCompact_Icc)
    have hQsub : Icc t₁ t₂ ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh) ⊆ (Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)) := by
      rintro ⟨t, θ, ζ⟩ ⟨ht, -, hζ⟩
      exact ⟨⟨ht₁.trans ht.1, lt_of_le_of_lt ht.2 ht₂⟩, mem_univ θ, hζ⟩
    have key := cgh_compact_of_charts Phi R bf hsrc htgt co e (ι := ↥s)
      (fun i => i.1.1.1) (fun i => (e (i.1.1.2.1, i.1.1.2.2))) (fun i => (extChartAt (model 3) (e (i.1.1.2.1, i.1.1.2.2)) (e (i.1.1.2.1, i.1.1.2.2)))) (fun _ => b₀)
      (fun i => (A i.1.1.1 (hτ i.1) (e (i.1.1.2.1, i.1.1.2.2)) (extChartAt (model 3) (e (i.1.1.2.1, i.1.1.2.2)) (e (i.1.1.2.1, i.1.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.1.2.1, i.1.1.2.2))) b₀)) (fun i => (closedParabolicCylinder (V := E3) ((A i.1.1.1 (hτ i.1) (e (i.1.1.2.1, i.1.1.2.2)) (extChartAt (model 3) (e (i.1.1.2.1, i.1.1.2.2)) (e (i.1.1.2.1, i.1.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.1.2.1, i.1.1.2.2))) b₀).radius/4))) (fun i => hKo i.1)
      (SlabPairingBound Phi hsrc htgt e (steadyCGHAxis h p x Phi) (σs * Real.sqrt Cax) ε)
      hμ.tendsto_atTop hQ
      (fun q hq => by
        obtain ⟨i, hi, hqi⟩ := hcov q (hQsub hq)
        exact ⟨⟨i, hi⟩, hqi.1, hqi.2⟩)
      (fun i => cgh_chart_slab_pairing Phi R bf hsrc htgt co e rfl hmodel (A i.1.1.1 (hτ i.1) (e (i.1.1.2.1, i.1.1.2.2)) (extChartAt (model 3) (e (i.1.1.2.1, i.1.1.2.2)) (e (i.1.1.2.1, i.1.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.1.2.1, i.1.1.2.2))) b₀) (steadyCGHAxis h p x Phi) hμ
        (hKc i.1) (hKr i.1) (hZσ i.1 i.2) hε)
    filter_upwards [key] with n hn
    intro t ht θ ζ hζ
    exact hn (t, (θ, ζ)) ⟨ht, mem_univ θ, hζ⟩
  -- from the limit back to the fields
  refine ⟨μ, hμ, ?_, σs, hσs, hPair⟩
  intro t₁ t₂ ht₁ ht₂ ε hε
  have hQ : IsCompact (Icc t₁ t₂ ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)) :=
    isCompact_Icc.prod (isCompact_univ.prod isCompact_Icc)
  have hQsub : Icc t₁ t₂ ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh) ⊆ (Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)) := by
    rintro ⟨t, θ, ζ⟩ ⟨ht, -, hζ⟩
    exact ⟨⟨by linarith [ht.1], lt_of_le_of_lt ht.2 ht₂⟩, mem_univ θ, hζ⟩
  obtain ⟨s', hs's, hfin, hQcov⟩ := hQ.elim_finite_subcover_image (b := s)
    (c := fun i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)) => {q : ℝ × SpatialNeckCylinder | e q.2 ∈ (chartAt (Model 3) (e (i.1.2.1, i.1.2.2))).source ∧
      (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
        (q.1, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e q.2)) ∈ interior (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4))}) (fun i _ => hOpen i)
    (fun q hq => by
      obtain ⟨i, hi, hqi⟩ := hcov q (hQsub hq)
      exact mem_iUnion₂.mpr ⟨i, hi, hqi⟩)
  have hMc0 : 0 ≤ Real.sqrt C + Real.sqrt (weakWindowConstant*C) :=
    add_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
  have hev := fun (i : ↥(Ico (1-lam) (0:ℝ) ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh))) (hi' : i ∈ s') =>
    (cgh_chart_field_estimate_at Phi R bf hsrc htgt co e rfl hmodel (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀)
      (fun k t => cghSupVector Phi k
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)) (steadyCGHAxis h p x Phi) hμ (hKc i) (hKr i) (hv i (hs's hi')).1 (hv i (hs's hi')).2.1
      hσs hCax (hZσ i (hs's hi')) hMc0 hε).and
      (hμ.tendsto_atTop.eventually (eventually_ge_atTop (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start))
  filter_upwards [(Filter.eventually_all_finite hfin).mpr hev] with n hn
  intro t ht
  have ht' : t ∈ Ico (1-lam/2) (0:ℝ) := ⟨ht₁.trans ht.1, lt_of_le_of_lt ht.2 ht₂⟩
  have htI : t ∈ Ico (1-lam) (0:ℝ) := ⟨by linarith [ht'.1], ht'.2⟩
  refine ⟨c₀ t/(σs * Real.sqrt Cax) * d (co.φ (μ n)), fun θ ζ hζ => ?_⟩
  obtain ⟨i, hi', hq⟩ := mem_iUnion₂.mp (hQcov (⟨ht, mem_univ θ, hζ⟩ :
    (t, (θ, ζ)) ∈ Icc t₁ t₂ ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-Lh) Lh)))
  have hi := hs's hi'
  obtain ⟨hE, hst⟩ := hn i hi'
  have hsrc_i : e (θ, ζ) ∈ (chartAt (Model 3) (e (i.1.2.1, i.1.2.2))).source := hq.1
  have hint_i : (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
      (t, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ))) ∈ interior (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4)) := hq.2
  have hzK := interior_subset hint_i
  have hsh : shiftedRealCoordinates b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))
      ((shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
        (t, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ)))) =
      (t, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ))) :=
    (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).apply_symm_apply _
  have hEz := hE _ hzK t (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ))) hsh (c₀ t) (hMc t ht')
  have hup := (abs_le.mp hEz).2
  -- the limit side
  have hV : (cylVector e (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ)))
      (v i ((shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
        (t, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ))))) : E2 × ℝ) =
      ((W t θ : E2), u t θ) :=
    (chartCylField_cylCoord e (e (i.1.2.1, i.1.2.2)) b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (v i) t θ ζ).symm.trans
      (hreadH t htI θ ζ hζ i hi hsrc_i hint_i)
  have hpt : (e.symm ((extChartAt (model 3) (e (i.1.2.1, i.1.2.2))).symm
      (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ))))).1 = θ := by
    rw [(extChartAt (model 3) (e (i.1.2.1, i.1.2.2))).left_inv (by
      rw [extChartAt_source (I := model 3)]
      exact hsrc_i), e.symm_apply_apply]
  have hcg := roundAngular_inner_congr hpt (W t θ)
  have hlim : 2*(1-t)*roundAngularMetric.inner θ (W t θ) (W t θ) + (u t θ - c₀ t)^2 ≤
      weakWindowConstant*C*((1-t)/lam) := by
    have h1 := hc₀ t ht' θ
    rw [sub_zero, one_mul] at h1
    exact h1
  have hLIM : 2*(1-t)*roundAngularMetric.inner (e.symm ((extChartAt (model 3) (e (i.1.2.1, i.1.2.2))).symm
        (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ))))).1
      (cylVector e (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ)))
        (v i ((shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
          (t, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ))))) : E2 × ℝ).1
      (cylVector e (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ)))
        (v i ((shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
          (t, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ))))) : E2 × ℝ).1 +
      ((cylVector e (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ)))
        (v i ((shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))).symm
          (t, extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ))))) : E2 × ℝ).2 - c₀ t)^2 ≤
      weakWindowConstant*C*((1-t)/lam) := by
    rw [hV]
    change 2*(1-t)*roundAngularMetric.inner (e.symm ((extChartAt (model 3) (e (i.1.2.1, i.1.2.2))).symm
      (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ))))).1 (W t θ) (W t θ) + (u t θ - c₀ t)^2 ≤ _
    rw [hcg]
    exact hlim
  have hINNER := (sub_le_iff_le_add.mp hup).trans (add_le_add le_rfl hLIM)
  -- the field side: the norm at the flowed point of the soliton
  have hptM : (((extChartAt (model 3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).center (μ n - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start))).symm
      (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ))) :
      SourceDomain Phi (co.φ ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + (μ n - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start)))) : P.M) = e (θ, ζ) := by
    have h1 := (cgh_common_chart_point Phi R bf hsrc htgt co (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) b₀ (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀)
      (μ n - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start) _ (hKo i hzK)).2
    rw [hsh] at h1
    exact h1.trans ((extChartAt (model 3) (e (i.1.2.1, i.1.2.2))).left_inv (by
      rw [extChartAt_source (I := model 3)]
      exact hsrc_i))
  have hI := steady_cgh_field_minus_axis_inner_at h p x Phi hsrc htgt
    (V (co.φ ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + (μ n - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start)))) (hdpos (co.φ ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + (μ n - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start))))
    (c₀ t/(σs * Real.sqrt Cax)) (co.φ ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + (μ n - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start))) t
    ((extChartAt (model 3) ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).center (μ n - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start))).symm
      (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (θ, ζ)))) hptM
  obtain ⟨Gf, hGf⟩ : ∃ Gf : ℕ → ℝ, ∀ m, Gf m = (metricFieldNorm g (V (co.φ m) -
      (c₀ t/(σs * Real.sqrt Cax) * d (co.φ m)) • potentialGradientSection g f)
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi (co.φ m))))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map (co.φ m) (e (θ, ζ))))))^2/(d (co.φ m))^2 :=
    ⟨_, fun m => rfl⟩
  have hidx : (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + (μ n - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start) = μ n := by omega
  have hI2 := (hI.trans (hGf ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start + (μ n - (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2)) (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2))) (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).start))).symm).trans (congrArg Gf hidx)
  have hfin2 : Gf (μ n) ≤ ε + weakWindowConstant*C*((1-t)/lam) := hI2.symm.le.trans hINNER
  rw [hGf, add_comm] at hfin2
  exact (div_le_iff₀ (pow_pos (hdpos _) 2)).mp hfin2

end BryantVerification.VectorTransport
