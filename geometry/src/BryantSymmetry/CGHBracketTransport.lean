import BryantSymmetry.BracketPullback
import BryantSymmetry.CGHVectorEuclidean

noncomputable section
set_option autoImplicit false
open Bundle Manifold
open scoped Manifold ContDiff
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi)

private local instance (k : ℕ) : ∀ x : (X.term (phi k)).M, NormedAddCommGroup (TangentSpace I3 x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 3)))
private local instance (k : ℕ) : ∀ x : (X.term (phi k)).M, NormedSpace ℝ (TangentSpace I3 x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 3)))
private local instance (k : ℕ) : ∀ x : SourceDomain Phi k, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance (k : ℕ) : ∀ x : SourceDomain Phi k, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

/-- The genuine fixed inverse differential, including the change to the analytic model. -/
def cghPointTransfer (k : ℕ) (x : SourceDomain Phi k) :
    TangentSpace I3 (Phi.map k (x : P.M)) →L[ℝ] TangentSpace (model 3) x :=
  (mfderiv (model 3) I3 (cghSupEquiv (SourceDomain Phi k)) x).inverse.comp
    (mfderiv I3 I3 (sourceTargetDiff Phi k) x).inverse

theorem cghSupVector_apply (k : ℕ) (U : VectorSection I3 (X.term (phi k)).M)
    (x : SourceDomain Phi k) :
    cghSupVector Phi k U x = cghPointTransfer Phi k x (U (Phi.map k (x : P.M))) := by
  change (mfderiv (model 3) I3 (cghSupEquiv (SourceDomain Phi k)) x).inverse
    ((mfderiv I3 I3 (sourceTargetDiff Phi k) x).inverse
      (openVector (targetOpen Phi k) U (sourceTargetDiff Phi k x))) = _
  rw [show openVector (targetOpen Phi k) U (sourceTargetDiff Phi k x) =
    U (Phi.map k (x : P.M)) from restrictOpenTangentSection_apply _ _ _]
  rfl

theorem cghVector_bracket (k : ℕ) (A U : VectorSection I3 (X.term (phi k)).M)
    (x : SourceDomain Phi k) :
    VectorField.mlieBracket I3 (cghVector Phi k A) (cghVector Phi k U) x =
      (mfderiv I3 I3 (sourceTargetDiff Phi k) x).inverse
        (VectorField.mlieBracket I3 A U (Phi.map k (x : P.M))) := by
  unfold cghVector
  rw [pullbackVector_bracket,openVector_bracket]
  rfl

theorem cghSupVector_bracket (k : ℕ) (A U : VectorSection I3 (X.term (phi k)).M)
    (x : SourceDomain Phi k) :
    VectorField.mlieBracket (model 3) (cghSupVector Phi k A) (cghSupVector Phi k U) x =
      cghPointTransfer Phi k x (VectorField.mlieBracket I3 A U (Phi.map k (x : P.M))) := by
  unfold cghSupVector
  rw [pullbackVector_bracket]
  change (mfderiv (model 3) I3 (cghSupEquiv (SourceDomain Phi k)) x).inverse
    (VectorField.mlieBracket I3 (cghVector Phi k A) (cghVector Phi k U) x) = _
  rw [cghVector_bracket]
  rfl

theorem cghSupVector_hasDerivAt (k : ℕ) (U : ℝ → VectorSection I3 (X.term (phi k)).M)
    (x : SourceDomain Phi k) (t : ℝ) (v : TangentSpace I3 (Phi.map k (x : P.M)))
    (h : HasDerivAt (fun s => U s (Phi.map k (x : P.M))) v t) :
    HasDerivAt (fun s => cghSupVector Phi k (U s) x) (cghPointTransfer Phi k x v) t := by
  simp_rw [cghSupVector_apply]
  exact (cghPointTransfer Phi k x).hasFDerivAt.comp_hasDerivAt t h

theorem cghSupVector_time_deriv (k : ℕ) (U : ℝ → VectorSection I3 (X.term (phi k)).M)
    (x : SourceDomain Phi k) (t : ℝ)
    (h : DifferentiableAt ℝ (fun s => U s (Phi.map k (x : P.M))) t) :
    deriv (fun s => cghSupVector Phi k (U s) x) t =
      cghPointTransfer Phi k x (deriv (fun s => U s (Phi.map k (x : P.M))) t) :=
  (cghSupVector_hasDerivAt Phi k U x t _ h.hasDerivAt).deriv

theorem cghSupVector_bracket_time (k : ℕ) (A U : ℝ → VectorSection I3 (X.term (phi k)).M)
    (x : SourceDomain Phi k) (t ε : ℝ)
    (hd : DifferentiableAt ℝ (fun s => U s (Phi.map k (x : P.M))) t)
    (hb : VectorField.mlieBracket I3 (A t) (U t) (Phi.map k (x : P.M)) =
      -ε • deriv (fun s => U s (Phi.map k (x : P.M))) t) :
    VectorField.mlieBracket (model 3) (cghSupVector Phi k (A t)) (cghSupVector Phi k (U t)) x =
      -ε • deriv (fun s => cghSupVector Phi k (U s) x) t := by
  rw [cghSupVector_bracket,hb,map_smul,cghSupVector_time_deriv Phi k U x t hd]

end BryantVerification.VectorTransport
