import BryantSymmetry.KillingCorrection
import DifferentialGeometry.Geometry.Metric.RicciSoliton.WeightedRicci

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Tensor0SBundle
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [I.Boundaryless] [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M]

omit [I.Boundaryless] in
theorem weightedRoughLaplacian_const_smul
    (g : SmoothRiemannianMetric I M) (f : C^∞⟮I, M; ℝ⟯) {s : ℕ}
    (A : Tensor0SField (I := I) (M := M) (n := ∞) s) (a : ℝ) (x : M) :
    weightedRoughLaplacian0S g f (a • A) x = a • weightedRoughLaplacian0S g f A x := by
  let cov := LeviCivita g
  let hcov : CovariantDerivative.ContMDiffCovariantDerivativeLocally cov ∞ := by
    simpa [cov, LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivativeLocally g
  let B := a • A
  let nA := totalNabla0S s cov A (totalNabla0S_regularity s cov hcov A)
  let nB := totalNabla0S s cov B (totalNabla0S_regularity s cov hcov B)
  let nnA := totalNabla0S (s + 1) cov nA (totalNabla0S_regularity (s + 1) cov hcov nA)
  let nnB := totalNabla0S (s + 1) cov nB (totalNabla0S_regularity (s + 1) cov hcov nB)
  have hA : TotalNabla0SRealizes s cov A nA := totalNabla0S_realizes s cov A _
  have hB : TotalNabla0SRealizes s cov B nB := totalNabla0S_realizes s cov B _
  have hn : nB = a • nA := totalNabla0SRealizes_unique hB (hA.smul a)
  have hAA : TotalNabla0SRealizes (s + 1) cov nA nnA := totalNabla0S_realizes (s + 1) cov nA _
  have hBB : TotalNabla0SRealizes (s + 1) cov nB nnB := totalNabla0S_realizes (s + 1) cov nB _
  have hBB' : TotalNabla0SRealizes (s + 1) cov (a • nA) nnB := by simpa only [hn] using hBB
  have hnn : nnB = a • nnA := totalNabla0SRealizes_unique hBB' (hAA.smul a)
  apply tensor0SSpace_ext s x
  intro tail
  rw [weightedRoughLaplacian0S, weightedRoughLaplacian0S]
  change (roughLap0STensor g (nnB x) - tensor0SCurry s x (nB x) (gradFun g f x)) tail =
    (a • (roughLap0STensor g (nnA x) - tensor0SCurry s x (nA x) (gradFun g f x))) tail
  rw [hn, hnn]
  simp only [Tensor0SSpace.sub_apply, Tensor0SSpace.smul_apply, roughLap0STensor_apply,
    tensor0S_curry_apply_cons]
  change metricTraceFirstTwo0SAt g (a • nnA x) tail -
    (a • nA x) (Fin.cons (gradFun g f x) tail) = _
  rw [metricTraceFirstTwo0SAt_smul]
  simp only [Tensor0SSpace.smul_apply, smul_eq_mul]
  ring

/-- Components of the actual weighted Lichnerowicz drift operator in a genuine g-ON basis.
The potential convention is Ric+Hess f=0, so the drift is -grad f=grad F.
The native Rm convention gives the minus sign in front of rm04RicciContractionAt. -/
def tensorDriftComponents (g : SmoothRiemannianMetric I M) (f : C^∞⟮I, M; ℝ⟯)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M)
    (a b : Fin (Module.finrank ℝ E)) : ℝ :=
  let B := smoothOrthoFrameBasis g x
  weightedRoughLaplacian0S g f A x (vec2 (B a) (B b)) -
    2 * rm04RicciContractionAt B (metricRm04At g x) (identityInvMetric) (A x) a b

theorem tensorDriftComponents_Ricci
    {g : SmoothRiemannianMetric I M} {f : C^∞⟮I, M; ℝ⟯}
    (hs : gradientRicciSoliton g f 0) (x : M) (a b : Fin (Module.finrank ℝ E)) :
    tensorDriftComponents g f (metricRicci g) x a b = 0 := by
  let _ : NeZero (Module.finrank ℝ E) := ⟨Nat.ne_of_gt (lt_of_le_of_lt (Nat.zero_le a.val) a.isLt)⟩
  let B := smoothOrthoFrameBasis g x
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then (1 : ℝ) else 0 := by
    intro i j
    simp only [B, smoothOrthoFrameBasis_apply]
    exact smoothOrthoFrame_orthonormal_at_center g x i j
  have hh := gradientRicciSoliton_weightedRoughLaplacian_ricci hs x
  have he := congrArg (fun T => T (vec2 (B a) (B b))) hh
  simp only [zero_smul, zero_sub, two_smul, Tensor0SSpace.neg_apply,
    Tensor0SSpace.add_apply] at he
  have hc := curvatureRicciContractionAt_eq_neg_rm04RicciContractionAt g x B hB a b
  change weightedRoughLaplacian0S g f (metricRicci g) x (vec2 (B a) (B b)) -
    2 * rm04RicciContractionAt B (metricRm04At g x) identityInvMetric (metricRicci g x) a b = 0
  rw [he, hc]
  rw [metricRicci_apply]
  ring

omit [I.Boundaryless] in
theorem tensorDriftComponents_smul (g : SmoothRiemannianMetric I M) (f : C^∞⟮I, M; ℝ⟯)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (c : ℝ) (x : M)
    (a b : Fin (Module.finrank ℝ E)) :
    tensorDriftComponents g f (c • A) x a b = c * tensorDriftComponents g f A x a b := by
  have hAx : (c • A) x = c • A x := rfl
  simp only [tensorDriftComponents, weightedRoughLaplacian_const_smul, hAx,
    Tensor0SSpace.smul_apply, smul_eq_mul, rm04RicciContractionAt, raised02CompAt,
    mul_assoc, mul_left_comm, ← Finset.mul_sum]
  ring

/-- The span(Ric) inclusion is proved here; the reverse inclusion needs the decay theorem. -/
theorem tensorDriftComponents_const_Ricci
    {g : SmoothRiemannianMetric I M} {f : C^∞⟮I, M; ℝ⟯}
    (hs : gradientRicciSoliton g f 0) (c : ℝ) (x : M) (a b : Fin (Module.finrank ℝ E)) :
    tensorDriftComponents g f (c • metricRicci g) x a b = 0 := by
  rw [tensorDriftComponents_smul, tensorDriftComponents_Ricci hs, mul_zero]

omit [I.Boundaryless] in
theorem tensorDriftComponents_add (g : SmoothRiemannianMetric I M) (f : C^∞⟮I, M; ℝ⟯)
    (A B : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M)
    (a b : Fin (Module.finrank ℝ E)) :
    tensorDriftComponents g f (A + B) x a b =
      tensorDriftComponents g f A x a b + tensorDriftComponents g f B x a b := by
  have hw : weightedRoughLaplacian0S g f (A + B) x =
      weightedRoughLaplacian0S g f A x + weightedRoughLaplacian0S g f B x := by
    rw [show A + B = A - ((-1 : ℝ) • B) by module]
    rw [weightedRoughLaplacian0S_sub, weightedRoughLaplacian_const_smul]
    simp
  have hAB : (A + B) x = A x + B x := rfl
  simp only [tensorDriftComponents, hw, hAB, Tensor0SSpace.add_apply,
    rm04RicciContractionAt, raised02CompAt, mul_add, Finset.sum_add_distrib]
  ring

/-- Matrix components in the canonical actual orthonormal basis; zero means zero tensor. -/
def tensorDriftLinearMap (g : SmoothRiemannianMetric I M) (f : C^∞⟮I, M; ℝ⟯) :
    Tensor0SField (I := I) (M := M) (n := ∞) 2 →ₗ[ℝ]
      (M → Fin (Module.finrank ℝ E) → Fin (Module.finrank ℝ E) → ℝ) where
  toFun := tensorDriftComponents g f
  map_add' A B := by funext x a b; exact tensorDriftComponents_add g f A B x a b
  map_smul' c A := by funext x a b; exact tensorDriftComponents_smul g f A c x a b

def tensorDriftKernel (g : SmoothRiemannianMetric I M) (f : C^∞⟮I, M; ℝ⟯) :
    Submodule ℝ (Tensor0SField (I := I) (M := M) (n := ∞) 2) :=
  (tensorDriftLinearMap g f).ker

theorem ricci_span_le_tensorDriftKernel
    {g : SmoothRiemannianMetric I M} {f : C^∞⟮I, M; ℝ⟯}
    (hs : gradientRicciSoliton g f 0) :
    Submodule.span ℝ {metricRicci g} ≤ tensorDriftKernel g f := by
  apply Submodule.span_le.mpr
  intro A hA
  rcases Set.mem_singleton_iff.mp hA with rfl
  change tensorDriftLinearMap g f (metricRicci g) = 0
  funext x a b
  exact tensorDriftComponents_Ricci hs x a b

end BryantVerification.Killing
