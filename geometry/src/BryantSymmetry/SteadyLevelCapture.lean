import BryantSymmetry.CylinderPotentialHeight
import BryantSymmetry.WholeLevelSlab
import BryantSymmetry.LevelVectorDeviation

/-! Capture of a whole level of the potential in the CGH coordinates.

* `steady_cgh_flow_isOpenEmbedding`: the CGH map of an index followed by the soliton flow is an
  open embedding of the source domain into the soliton.
* `steady_cgh_whole_level`: if on the slab `|ζ| ≤ ε⁻¹` the pairing with the actual axis is
  within `B |w|` of `s dz(w)` and `B √(2(1-t)) (π + L) < |s| L`, then the whole (connected)
  level of the potential through the image of the base point `e (mark, 0)` lies in the image
  of the thin slab `|ζ| < L`. This is the accepted `whole_level_in_slab` applied to the CGH
  map and the soliton flow instead of a neck witness.
* `steady_cgh_basepoint`: the CGH maps send the base point to the points of the sequence.
* `steady_cgh_level_deviation`: hence a bound of `|V - ℓ ∇F|` on the image of the slab, with
  one `ℓ`, is a bound of the deviation of `V` on the whole level through the flowed point of
  the sequence. -/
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
open BryantVerification.CylinderGradient BryantVerification.LevelTransfer
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.CylinderVector BryantVerification.Angular BryantVerification.EternalFlow
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "E2" => EuclideanSpace ℝ (Fin 2)
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩

section Cylinder

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N]

omit [IsManifold I3 ∞ N] in
/-- The identification of the cylinder with a manifold, restricted to an open set of the
cylinder whose image lies in an open set of the manifold, is an open embedding. -/
theorem cyl_open_isOpenEmbedding (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)
    (U : TopologicalSpace.Opens N) (O : TopologicalSpace.Opens SpatialNeckCylinder)
    (hO : ∀ q ∈ O, e q ∈ U) :
    Topology.IsOpenEmbedding (fun q : O => (⟨e q.val, hO q.val q.property⟩ : U)) := by
  have h1 : Topology.IsOpenEmbedding ((Subtype.val : U → N) ∘
      fun q : O => (⟨e q.val, hO q.val q.property⟩ : U)) :=
    e.toHomeomorph.isOpenEmbedding.comp O.isOpenEmbedding'
  exact (Topology.IsOpenEmbedding.of_comp_iff _ U.isOpenEmbedding').mp h1

end Cylinder

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

section Native
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- The identification of the soliton followed by a map of the soliton flow is an open
embedding. -/
theorem steadyNative_flow_isOpenEmbedding (h : SteadyNoncollapsed3 g f κ) (s : ℝ) :
    Topology.IsOpenEmbedding
      (fun z : M => (compatibleSteadyFlow h).phi s ((r17ThreeEquiv M) z)) :=
  ((compatibleSteadyFlow h).phi s).toHomeomorph.isOpenEmbedding.comp
    (r17ThreeEquiv M).toHomeomorph.isOpenEmbedding

end Native

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

/-- **The CGH map of an index followed by the soliton flow is an open embedding.** -/
theorem steady_cgh_flow_isOpenEmbedding (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi) (k : ℕ) (s : ℝ) :
    Topology.IsOpenEmbedding (fun y : SourceDomain Phi k =>
      (compatibleSteadyFlow h).phi s ((r17ThreeEquiv M) (Phi.map k (y : P.M)))) := by
  have h1 : Topology.IsOpenEmbedding (sourceTargetDiff Phi k) :=
    (sourceTargetDiff Phi k).toHomeomorph.isOpenEmbedding
  have h2 : Topology.IsOpenEmbedding
      (Subtype.val : TargetDomain Phi k → ((steadyNormalizedSeq h p x).term (phi k)).M) :=
    (targetOpen Phi k).isOpenEmbedding'
  have h3 : Topology.IsOpenEmbedding
      (fun z : ((steadyNormalizedSeq h p x).term (phi k)).M =>
        (compatibleSteadyFlow h).phi s ((r17ThreeEquiv M) z)) :=
    steadyNative_flow_isOpenEmbedding h s
  exact h3.comp (h2.comp h1)

/-- **The CGH maps send the base point to the points of the sequence.** -/
theorem steady_cgh_basepoint (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi) (k : ℕ) :
    (r17ThreeEquiv M) (Phi.map k P.basepoint) = x (phi k) :=
  Phi.basepoint_map k

/-- **Capture of the whole level of the potential through the image of the base point.** -/
theorem steady_cgh_whole_level (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M) (mark : SpatialNeckSphere)
    (k : ℕ) {t : ℝ} (ht : t ≤ 0) {ε : ℝ} (hε : 0 < ε)
    (hbuf : ∀ q ∈ spatialNeckBuffer ε, e q ∈ sourceOpen Phi k) {s B L : ℝ} (hB : 0 ≤ B)
    (hL : 0 < L) (hLε : L ≤ ε⁻¹)
    (herr : B * Real.sqrt (2*(1-t)) * (Real.pi + L) < |s| * L)
    (hQ : ∀ (θ : SpatialNeckSphere) (ζ : ℝ), |ζ| ≤ ε⁻¹ → ∃ y : SourceDomain Phi k,
      (y : P.M) = e (θ, ζ) ∧
      SlabPairingBound Phi hsrc htgt e (steadyCGHAxis h p x Phi) s B k t y)
    (hconn : IsPreconnected {q : M | paperPotential f q = paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map k (e (mark, 0)))))})
    (q : M) (hq : paperPotential f q = paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map k (e (mark, 0)))))) :
    ∃ (θ : SpatialNeckSphere) (ζ : ℝ), |ζ| < L ∧
      q = (compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map k (e (θ, ζ)))) := by
  have hr : 0 < (metricScalarAt g (x (phi k)))⁻¹ := inv_pos.mpr (steady_scalar_positive h _)
  have hsr : 0 < Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹) := Real.sqrt_pos.mpr hr
  have hE := (steady_cgh_flow_isOpenEmbedding h p x Phi k
    ((metricScalarAt g (x (phi k)))⁻¹ * t)).comp
    (cyl_open_isOpenEmbedding e (sourceOpen Phi k) (spatialNeckBuffer ε) hbuf)
  have hslab : ∀ (θ : SpatialNeckSphere) (z : ℝ), z ∈ Icc (-L) L →
      (θ, z) ∈ spatialNeckBuffer ε := by
    intro θ z hz
    change -ε⁻¹-1 < z ∧ z < ε⁻¹+1
    constructor <;> linarith [hz.1, hz.2]
  have hface : ∀ (θ : SpatialNeckSphere) (z : ℝ), |z| = L →
      paperPotential f ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map k (e (θ, z))))) ≠
      paperPotential f ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map k (e (mark, 0))))) := by
    intro θ z hz hf
    have hh := steady_cgh_potential_height h p x Phi hsrc htgt e k ht hε hbuf hB hQ θ mark
      (ζ := z) (by rw [hz]; exact hLε)
    rw [hf, sub_self, zero_sub, abs_neg, abs_mul, abs_mul, abs_of_pos hsr, hz] at hh
    have h2 : |s| * L * Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹) ≤
        B * Real.sqrt (2*(1-t)) * (Real.pi + L) *
          Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹) := by
      calc |s| * L * Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹)
          = |s| * Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹) * L := by ring
        _ ≤ B * Real.sqrt (2*(1-t)) * Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹) *
            (Real.pi + L) := hh
        _ = B * Real.sqrt (2*(1-t)) * (Real.pi + L) *
            Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹) := by ring
    exact (not_le_of_gt herr) (le_of_mul_le_mul_right h2 hsr)
  have hmain := whole_level_in_slab (spatialNeckBuffer ε)
    (fun q' : spatialNeckBuffer ε =>
      (compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map k (e q'.val)))) hE (paperPotential f)
    (paperPotential f).contMDiff.continuous (show -L < L by linarith) hslab
    (fun θ => hface θ (-L) (by rw [abs_neg, abs_of_pos hL]))
    (fun θ => hface θ L (abs_of_pos hL)) hconn
    ⟨⟨(mark, 0), hslab mark 0 ⟨by linarith, hL.le⟩⟩,
      ⟨by change -L < (0:ℝ); linarith, by change (0:ℝ) < L; exact hL⟩, rfl⟩
  obtain ⟨p', hp', hpq⟩ := hmain hq
  exact ⟨p'.1.1, p'.1.2, abs_lt.mpr hp', hpq.symm⟩

/-- **A bound on the image of the slab is a bound of the deviation on the whole level**
through the flowed point of the sequence. -/
theorem steady_cgh_level_deviation (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M) (mark : SpatialNeckSphere)
    (hmark : e (mark, 0) = P.basepoint)
    (k : ℕ) {t : ℝ} (ht : t ≤ 0) {ε : ℝ} (hε : 0 < ε)
    (hbuf : ∀ q ∈ spatialNeckBuffer ε, e q ∈ sourceOpen Phi k) {s B L : ℝ} (hB : 0 ≤ B)
    (hL : 0 < L) (hLε : L ≤ ε⁻¹)
    (herr : B * Real.sqrt (2*(1-t)) * (Real.pi + L) < |s| * L)
    (hQ : ∀ (θ : SpatialNeckSphere) (ζ : ℝ), |ζ| ≤ ε⁻¹ → ∃ y : SourceDomain Phi k,
      (y : P.M) = e (θ, ζ) ∧
      SlabPairingBound Phi hsrc htgt e (steadyCGHAxis h p x Phi) s B k t y)
    (hconn : IsPreconnected {q : M | paperPotential f q = paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) (x (phi k)))})
    (V : SmoothVectorField M) {D : ℝ} (hD : 0 ≤ D)
    (hV : ∃ ℓ : ℝ, ∀ (θ : SpatialNeckSphere), ∀ ζ ∈ Icc (-L) L,
      metricFieldNorm g (V - ℓ • potentialGradientSection g f)
        ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
          ((r17ThreeEquiv M) (Phi.map k (e (θ, ζ))))) ≤ D) :
    levelVectorDeviation g f V (paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) (x (phi k)))) ≤ D := by
  have hbase : (compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
      ((r17ThreeEquiv M) (Phi.map k (e (mark, 0)))) =
      (compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) (x (phi k)) := by
    rw [hmark, steady_cgh_basepoint h p x Phi k]
  rw [← hbase] at hconn ⊢
  obtain ⟨ℓ, hℓ⟩ := hV
  refine levelVectorDeviation_le_of_bound g f V (ell := ℓ) hD ?_
  intro q hq
  obtain ⟨θ, ζ, hζ, rfl⟩ := steady_cgh_whole_level h p x Phi hsrc htgt e mark k ht hε hbuf hB hL
    hLε herr hQ hconn q hq
  exact hℓ θ ζ ⟨(abs_lt.mp hζ).1.le, (abs_lt.mp hζ).2.le⟩

end BryantVerification.VectorTransport
