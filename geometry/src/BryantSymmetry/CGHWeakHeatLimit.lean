import BryantSymmetry.CGHCoefficientJets
import BryantSymmetry.CGHWeakBracketLimit

/-! The weak heat system of the limit field in one common CGH chart.

Each member of the sequence solves the coordinate heat system of its fields in the chart of its
source metric. Tested against a smooth compactly supported function, with all derivatives moved
onto the coefficients and the test function, this gives the weak identity with the transported
source on the right. The data of the identity are fixed continuous expressions in the chart jets
and the two-jet of the test function; the chart jets converge uniformly on the compact set to
those of the half-line limit, and the fields converge pointwise with a uniform bound. When the
coordinate sources tend to zero uniformly on the working cylinder, the limit field solves the
homogeneous coordinate heat system of the half-line limit in the weak sense. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.VectorTransport BryantVerification.UpstreamAdapter BryantVerification.Symmetry
set_option maxHeartbeats 1600000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

section Real

/-- The derivative of a real function seen as complex valued. -/
theorem fderiv_ofReal_apply {f : ST → ℝ} {z : ST} (hf : DifferentiableAt ℝ f z) (v : ST) :
    fderiv ℝ (fun w => (f w : ℂ)) z v = (fderiv ℝ f z v : ℂ) := by
  have h := Complex.ofRealCLM.hasFDerivAt.comp z hf.hasFDerivAt
  simp only [Function.comp_def, Complex.ofRealCLM_apply] at h
  rw [h.fderiv]
  simp

/-- A real solution of the complexified raw system solves the real system. -/
theorem real_heat_of_raw (b : OrthonormalBasis (Fin 3) ℝ E3) (a : ST → Matrix (Fin 3) (Fin 3) ℝ)
    (B : ST → Fin 3 → Matrix (Fin 3) (Fin 3) ℝ) (C : ST → Matrix (Fin 3) (Fin 3) ℝ)
    (u q : Fin 3 → ST → ℝ) {z : ST} (hu : ∀ l, ContDiffAt ℝ 2 (u l) z) (k : Fin 3)
    (h : rawHeatSystemOperator b a B C (fun l w => (u l w : ℂ)) k z = -(q k z : ℂ)) :
    fderiv ℝ (u k) z (heatTimeDirection (V := E3)) =
      (∑ i, ∑ j, a z i j * fderiv ℝ (fun w => fderiv ℝ (u k) w (heatSpaceDirection (b j))) z
        (heatSpaceDirection (b i))) +
      (∑ i, ∑ l, B z i k l * fderiv ℝ (u l) z (heatSpaceDirection (b i))) +
      (∑ l, C z k l * u l z) - q k z := by
  have hd : ∀ l, DifferentiableAt ℝ (u l) z := fun l => (hu l).differentiableAt (by norm_num)
  have hfirst : ∀ (v : E3) (l : Fin 3), rawHeatFirst v (fun w => (u l w : ℂ)) z =
      (fderiv ℝ (u l) z (heatSpaceDirection v) : ℂ) := fun v l => fderiv_ofReal_apply (hd l) _
  have htime : rawHeatTime (fun w => (u k w : ℂ)) z =
      (fderiv ℝ (u k) z (heatTimeDirection (V := E3)) : ℂ) := fderiv_ofReal_apply (hd k) _
  have hsecond : ∀ v w : E3, rawHeatSecond v w (fun w' => (u k w' : ℂ)) z =
      (fderiv ℝ (fun w' => fderiv ℝ (u k) w' (heatSpaceDirection w)) z
        (heatSpaceDirection v) : ℂ) := by
    intro v w
    have hev : ∀ᶠ x in 𝓝 z, DifferentiableAt ℝ (u k) x :=
      ((hu k).eventually (by norm_num)).mono fun x hx => hx.differentiableAt (by norm_num)
    have heq : rawHeatFirst w (fun w' => (u k w' : ℂ)) =ᶠ[𝓝 z]
        fun x => (fderiv ℝ (u k) x (heatSpaceDirection w) : ℂ) := by
      filter_upwards [hev] with x hx
      exact fderiv_ofReal_apply hx _
    have hD : DifferentiableAt ℝ (fun x => fderiv ℝ (u k) x (heatSpaceDirection w)) z :=
      (((hu k).fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero).clm_apply
        (differentiableAt_const _)
    unfold rawHeatSecond
    rw [heq.fderiv_eq]
    exact fderiv_ofReal_apply hD _
  unfold rawHeatSystemOperator at h
  simp only [htime, hsecond, hfirst] at h
  have h' := congrArg Complex.re h
  simp only [Complex.sub_re, Complex.add_re, Complex.neg_re, Complex.re_sum,
    Complex.re_ofReal_mul, Complex.ofReal_re] at h'
  linarith

/-- The data of the weak identity vanish off the support of the test function. -/
theorem weak_data_zero_off {φ : ST → ℝ} {z : ST} (hz : z ∉ tsupport φ) (c : ST → ℝ)
    (v w : ST) :
    fderiv ℝ (fun x => fderiv ℝ (fun x' => c x' * φ x') x v) z w = 0 ∧
      fderiv ℝ (fun x => c x * φ x) z v = 0 ∧ c z * φ z = 0 := by
  have h1 : tsupport (fun x => c x * φ x) ⊆ tsupport φ := tsupport_mul_subset_right
  have h2 : tsupport (fun x => fderiv ℝ (fun x' => c x' * φ x') x v) ⊆ tsupport φ :=
    (tsupport_fderiv_apply_subset ℝ v).trans h1
  refine ⟨?_, ?_, ?_⟩
  · rw [fderiv_of_notMem_tsupport ℝ (fun h => hz (h2 h))]
    simp
  · rw [fderiv_of_notMem_tsupport ℝ (fun h => hz (h1 h))]
    simp
  · rw [image_eq_zero_of_notMem_tsupport hz, mul_zero]

end Real

section Member
variable {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N] [IsManifold (model 3) ∞ N]
  [T2Space N]

/-- The principal datum of the weak heat identity: two spatial derivatives of an inverse metric
entry times the test function. -/
def heatAdjointPrincipal (G : ℝ → SmoothRiemannianMetric (model 3) N) (α : N)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (φ : ST → ℝ) (z : ST)
    (i j : Fin 3) : ℝ :=
  fderiv ℝ (fun w => fderiv ℝ (fun w' => geometricPrincipal
    (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
    (fun q => (shiftedRealCoordinates b τ y₀ q).2) w' i j * φ w') w
    (heatSpaceDirection (b i))) z (heatSpaceDirection (b j))

/-- The first-order datum of the weak heat identity for the component `k`. -/
def heatAdjointFirst (G : ℝ → SmoothRiemannianMetric (model 3) N) (α : N)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (φ : ST → ℝ) (k : Fin 3)
    (z : ST) (i l : Fin 3) : ℝ :=
  fderiv ℝ (fun w => geometricFirst (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
    (fun q => (shiftedRealCoordinates b τ y₀ q).2) w i k l * φ w) z (heatSpaceDirection (b i))

/-- The zeroth-order datum of the weak heat identity for the component `k`. -/
def heatAdjointZero (G : ℝ → SmoothRiemannianMetric (model 3) N) (α : N)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (φ : ST → ℝ) (k : Fin 3)
    (z : ST) (l : Fin 3) : ℝ :=
  geometricZero (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
    (fun q => (shiftedRealCoordinates b τ y₀ q).2) z k l * φ z

omit [T2Space N] in
/-- The complex lift of the coordinates of a vector family is the cast of its real
components. -/
theorem vectorFamilyEuclidean_eq_coe (U : ℝ → SmoothVectorField N) (α : N)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) :
    vectorFamilyEuclidean U α b τ y₀ = fun l w =>
      ((localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ w).1)
        (shiftedRealCoordinates b τ y₀ w).2 l : ℝ) : ℂ) := by
  funext l w
  simp only [vectorFamilyEuclidean, complexCoordinateLift, complexModelComponent_apply]

/-- The weak heat identity of a geometric vector heat flow in one chart. -/
theorem geometric_weak_heat_member (G : ℝ → SmoothRiemannianMetric (model 3) N) (α : N)
    {S : Set ℝ} (hgram : chartGramFamilyJointSmoothOn G α S) (U Q : ℝ → SmoothVectorField N)
    (hU : ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N => (⟨p.2, U p.1 p.2⟩ : TangentBundle (model 3) N)))
    (hQ : ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N => (⟨p.2, Q p.1 p.2⟩ : TangentBundle (model 3) N)))
    (hpde : ∀ t x, HasDerivAt (fun s => U s x) (heatVector (G t) (U t) x - Q t x) t)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) {Ω : Set ST} (hΩ : IsOpen Ω)
    (hchart : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target)
    (htime : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).1 ∈ S)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 2 φ) (hφc : HasCompactSupport φ) (hφΩ : tsupport φ ⊆ Ω)
    (k : Fin 3) :
    Integrable (fun z => weakHeatIntegrand
      (fun l => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
        (shiftedRealCoordinates b τ y₀ z).2 l)
      (fderiv ℝ φ z (heatTimeDirection (V := E3))) (heatAdjointPrincipal G α b τ y₀ φ z)
      (heatAdjointFirst G α b τ y₀ φ k z) (heatAdjointZero G α b τ y₀ φ k z) k) ∧
    ∫ z, weakHeatIntegrand
      (fun l => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
        (shiftedRealCoordinates b τ y₀ z).2 l)
      (fderiv ℝ φ z (heatTimeDirection (V := E3))) (heatAdjointPrincipal G α b τ y₀ φ z)
      (heatAdjointFirst G α b τ y₀ φ k z) (heatAdjointZero G α b τ y₀ φ k z) k =
      ∫ z, localVectorCoordinates α (Q (shiftedRealCoordinates b τ y₀ z).1)
        (shiftedRealCoordinates b τ y₀ z).2 k * φ z := by
  have hcrd : ∀ z : ST, ContDiffAt ℝ ∞ (shiftedRealCoordinates b τ y₀) z := fun z =>
    (contDiff_const.add (realSpaceTimeCoordinates b).contDiff).contDiffAt
  have hW : ∀ z ∈ Ω, ∀ l : Fin 3, ContDiffAt ℝ ∞ (fun w => localVectorCoordinates α
      (U (shiftedRealCoordinates b τ y₀ w).1) (shiftedRealCoordinates b τ y₀ w).2 l) z := by
    intro z hz l
    have h0 := (vectorFamily_coordinates_contDiffAt U hU α (shiftedRealCoordinates b τ y₀ z)
      (hchart z hz)).comp z (hcrd z)
    exact contDiffAt_pi.1 h0 l
  have hWQ : ∀ z ∈ Ω, ∀ l : Fin 3, ContDiffAt ℝ ∞ (fun w => localVectorCoordinates α
      (Q (shiftedRealCoordinates b τ y₀ w).1) (shiftedRealCoordinates b τ y₀ w).2 l) z := by
    intro z hz l
    have h0 := (vectorFamily_coordinates_contDiffAt Q hQ α (shiftedRealCoordinates b τ y₀ z)
      (hchart z hz)).comp z (hcrd z)
    exact contDiffAt_pi.1 h0 l
  have hco := fun z (hz : z ∈ Ω) => geometric_coefficients_smoothAt G α hgram
    (shiftedRealCoordinates b τ y₀) (hcrd z) (htime z hz) (hchart z hz)
  exact weak_heat_identity b hΩ
    (fun l z => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
      (shiftedRealCoordinates b τ y₀ z).2 l)
    (geometricPrincipal (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
      (fun q => (shiftedRealCoordinates b τ y₀ q).2))
    (geometricFirst (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
      (fun q => (shiftedRealCoordinates b τ y₀ q).2))
    (geometricZero (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
      (fun q => (shiftedRealCoordinates b τ y₀ q).2))
    (fun l z => localVectorCoordinates α (Q (shiftedRealCoordinates b τ y₀ z).1)
      (shiftedRealCoordinates b τ y₀ z).2 l)
    (fun l z hz => ((hW z hz l).of_le (by decide)).contDiffWithinAt)
    (fun i j z hz => (((hco z hz).1 i j).of_le (by decide)).contDiffWithinAt)
    (fun i k l z hz => (((hco z hz).2.1 i k l).of_le (by decide)).contDiffWithinAt)
    (fun k l z hz => ((hco z hz).2.2 k l).continuousAt.continuousWithinAt)
    (fun l z hz => (hWQ z hz l).continuousAt.continuousWithinAt)
    (fun z hz k' => by
      have hc := vectorFamily_Euclidean_complex_PDE G U Q hU hpde α b τ y₀ k' z (hchart z hz)
      simp only [vectorFamilyEuclidean_eq_coe] at hc
      exact real_heat_of_raw b _ _ _
        (fun l z => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
          (shiftedRealCoordinates b τ y₀ z).2 l)
        (fun l z => localVectorCoordinates α (Q (shiftedRealCoordinates b τ y₀ z).1)
          (shiftedRealCoordinates b τ y₀ z).2 l)
        (fun l => (hW z hz l).of_le (by decide)) k' hc)
    hφ hφc hφΩ k

end Member

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

section Limit
variable {τ₀ : ℝ}
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)

/-- The weak heat system of the limit in one common chart. Fields solving the vector heat
equation of the source metrics, converging pointwise on a compact set of the working cylinder
with a uniform bound, and with coordinate sources tending to zero uniformly on the cylinder,
have a limit that solves the homogeneous coordinate heat system of the half-line limit in the
weak sense. -/
theorem cgh_weak_heat_limit (hD : X.D = ancientTimeInterval) (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (U Q : ∀ n, ℝ → SmoothVectorField (SourceDomain Phi (co.φ (a.start+n))))
    (hU : ∀ n, ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × SourceDomain Phi (co.φ (a.start+n)) =>
        (⟨p.2, U n p.1 p.2⟩ : TangentBundle (model 3) (SourceDomain Phi (co.φ (a.start+n))))))
    (hQ : ∀ n, ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × SourceDomain Phi (co.φ (a.start+n)) =>
        (⟨p.2, Q n p.1 p.2⟩ : TangentBundle (model 3) (SourceDomain Phi (co.φ (a.start+n))))))
    (hpde : ∀ n t z, HasDerivAt (fun s => U n s z)
      (heatVector (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n)) t)) (U n t) z -
        Q n t z) t)
    (src : ℕ → ℝ) (hsrc0 : Tendsto src atTop (𝓝 0))
    (hsource : ∀ᶠ n in atTop, ∀ k z, z ∈ parabolicCylinder a.radius →
      |localVectorCoordinates (a.center n) (Q n (shiftedRealCoordinates b τ₀ y₀ z).1)
        (shiftedRealCoordinates b τ₀ y₀ z).2 k| ≤ src n)
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius)
    {σ : ℕ → ℕ} (hσ : StrictMono σ) (v : ST → Model 3) {A : ℝ}
    (hvconv : ∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ n))
      (U (σ n) (shiftedRealCoordinates b τ₀ y₀ z).1) (shiftedRealCoordinates b τ₀ y₀ z).2)
      atTop (𝓝 (v z)))
    (hub : ∀ n, ∀ z ∈ K, ‖localVectorCoordinates (a.center (σ n))
      (U (σ n) (shiftedRealCoordinates b τ₀ y₀ z).1) (shiftedRealCoordinates b τ₀ y₀ z).2‖ ≤ A)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 2 φ) (hφc : HasCompactSupport φ) (hφK : tsupport φ ⊆ K)
    (k : Fin 3) :
    ∫ z, weakHeatIntegrand (v z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
      (heatAdjointPrincipal (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ z)
      (heatAdjointFirst (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z)
      (heatAdjointZero (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z) k = 0 := by
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hcarrier : X.D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hgInf : chartGramFamilyJointSmoothOn (fun t => supMetric (co.gInf t)) α X.D.regular :=
    metric_smooth_gram_joint _ (supMetric_smooth _ (co.metricSmooth Phi hcarrier hreg)) α
  have hgS : ∀ n, chartGramFamilyJointSmoothOn
      (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n)) t)) (a.center n)
      X.D.regular := fun n =>
    metric_smooth_gram_joint _ (cgh_source_metric_smooth Phi hsrc htgt _) _
  have hro : parabolicCylinder (V := E3) a.radius ⊆ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le
  have hφΩ : tsupport φ ⊆ parabolicCylinder a.radius := hφK.trans hKr
  have hmem := fun n : ℕ => geometric_weak_heat_member
    (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n)) t)) (a.center n) (hgS n)
    (U n) (Q n) (hU n) (hQ n) (hpde n) b τ₀ y₀ (parabolicCylinder_open a.radius)
    (fun z hz => a.chart n z (hro hz)) (fun z hz => a.time z hz) hφ hφc hφΩ k
  -- the data through the chart jets
  have hid2 : ∀ n, ∀ z ∈ K, heatAdjointPrincipal
      (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) t)) (a.center (σ n))
      b τ₀ y₀ φ z = heatD2 (jetMap (chartJets (supMetric (sourceMetric Phi hsrc htgt
        (co.φ (a.start+σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n))
        (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z) := by
    intro n z hz
    funext i j
    have ht := a.time z (hKr hz)
    have hy := a.chart (σ n) z (hro (hKr hz))
    rw [← family_geomJets_eq _ _ (hgS (σ n)) ht hy]
    exact st_principal_datum _ _ (hgS (σ n)) b τ₀ y₀ ht hy hφ i j
  have hid1 : ∀ n, ∀ z ∈ K, heatAdjointFirst
      (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) t)) (a.center (σ n))
      b τ₀ y₀ φ k z = heatD1 k (jetMap (chartJets (supMetric (sourceMetric Phi hsrc htgt
        (co.φ (a.start+σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n))
        (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z) := by
    intro n z hz
    funext i l
    have ht := a.time z (hKr hz)
    have hy := a.chart (σ n) z (hro (hKr hz))
    rw [← family_geomJets_eq _ _ (hgS (σ n)) ht hy]
    exact st_first_datum _ _ (hgS (σ n)) b τ₀ y₀ ht hy hφ i k l
  have hid0 : ∀ n, ∀ z ∈ K, heatAdjointZero
      (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) t)) (a.center (σ n))
      b τ₀ y₀ φ k z = heatD0 k (jetMap (chartJets (supMetric (sourceMetric Phi hsrc htgt
        (co.φ (a.start+σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n))
        (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z) := by
    intro n z hz
    funext l
    have ht := a.time z (hKr hz)
    have hy := a.chart (σ n) z (hro (hKr hz))
    rw [← family_geomJets_eq _ _ (hgS (σ n)) ht hy]
    exact st_zero_datum
      (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) t)) (a.center (σ n))
      b τ₀ y₀ z φ k l
  have hlim2 : ∀ z ∈ K, heatAdjointPrincipal (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ z =
      heatD2 (jetMap (chartJets (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
        (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z) := by
    intro z hz
    funext i j
    have ht := a.time z (hKr hz)
    have hy := (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z (hro (hKr hz))).1
    rw [← family_geomJets_eq _ _ hgInf ht hy]
    exact st_principal_datum _ _ hgInf b τ₀ y₀ ht hy hφ i j
  have hlim1 : ∀ z ∈ K, heatAdjointFirst (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z =
      heatD1 k (jetMap (chartJets (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
        (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z) := by
    intro z hz
    funext i l
    have ht := a.time z (hKr hz)
    have hy := (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z (hro (hKr hz))).1
    rw [← family_geomJets_eq _ _ hgInf ht hy]
    exact st_first_datum _ _ hgInf b τ₀ y₀ ht hy hφ i k l
  have hlim0 : ∀ z ∈ K, heatAdjointZero (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z =
      heatD0 k (jetMap (chartJets (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
        (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z) := by
    intro z hz
    funext l
    have ht := a.time z (hKr hz)
    have hy := (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z (hro (hKr hz))).1
    rw [← family_geomJets_eq _ _ hgInf ht hy]
    exact st_zero_datum (fun t => supMetric (co.gInf t)) α b τ₀ y₀ z φ k l
  -- uniform convergence of the data on the compact set
  have hJ := cgh_chartJets_uniform Phi R bf hsrc htgt co hD α y₀ b a hσ hK hKr
  have hJc := cgh_limit_chartJets_continuousOn Phi R bf hsrc htgt co hD α y₀ b a hKr
  have hpair := tendstoUniformlyOn_prod_fixed hJ (phiJets b φ)
  have hpairc := hJc.prodMk (continuous_phiJets b hφ).continuousOn
  have hjm : Continuous fun q : ChartJetSpace × PhiJetSpace => (jetMap q.1, q.2) :=
    (continuous_jetMap.comp continuous_fst).prodMk continuous_snd
  have hU2 := tendstoUniformlyOn_comp_continuous hK (continuous_heatD2.comp hjm) hpairc hpair
  have hU1 := tendstoUniformlyOn_comp_continuous hK ((continuous_heatD1 k).comp hjm) hpairc hpair
  have hU0 := tendstoUniformlyOn_comp_continuous hK ((continuous_heatD0 k).comp hjm) hpairc hpair
  obtain ⟨M2, hM2⟩ := tendstoUniformlyOn_eventually_bounded hK
    ((continuous_heatD2.comp hjm).comp_continuousOn hpairc) hU2
  obtain ⟨M1, hM1⟩ := tendstoUniformlyOn_eventually_bounded hK
    (((continuous_heatD1 k).comp hjm).comp_continuousOn hpairc) hU1
  obtain ⟨M0, hM0⟩ := tendstoUniformlyOn_eventually_bounded hK
    (((continuous_heatD0 k).comp hjm).comp_continuousOn hpairc) hU0
  obtain ⟨N₀, hN₀⟩ := eventually_atTop.1 (hM2.and (hM1.and hM0))
  have hsh : Tendsto (fun n => n + N₀) atTop atTop := tendsto_add_atTop_nat N₀
  -- the source integrals tend to zero
  have hφi : Integrable φ := hφ.continuous.integrable_of_hasCompactSupport hφc
  have hsb : ∀ m, (∀ k z, z ∈ parabolicCylinder a.radius →
      |localVectorCoordinates (a.center m) (Q m (shiftedRealCoordinates b τ₀ y₀ z).1)
        (shiftedRealCoordinates b τ₀ y₀ z).2 k| ≤ src m) →
      ‖∫ z, localVectorCoordinates (a.center m) (Q m (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2 k * φ z‖ ≤ src m * ∫ z, |φ z| := by
    intro m hm
    rw [← integral_const_mul]
    refine norm_integral_le_of_norm_le (hφi.abs.const_mul _) (Eventually.of_forall fun z => ?_)
    by_cases hz : z ∈ parabolicCylinder a.radius
    · rw [Real.norm_eq_abs, abs_mul]
      exact mul_le_mul_of_nonneg_right (hm k z hz) (abs_nonneg _)
    · have hφz : φ z = 0 := image_eq_zero_of_notMem_tsupport (fun h => hz (hφΩ h))
      simp [hφz]
  have hs : Tendsto (fun n => ∫ z, localVectorCoordinates (a.center (σ (n+N₀)))
      (Q (σ (n+N₀)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2 k * φ z) atTop (𝓝 0) := by
    have hev : ∀ᶠ n in atTop, ∀ k z, z ∈ parabolicCylinder a.radius →
        |localVectorCoordinates (a.center (σ (n+N₀))) (Q (σ (n+N₀))
          (shiftedRealCoordinates b τ₀ y₀ z).1) (shiftedRealCoordinates b τ₀ y₀ z).2 k| ≤
          src (σ (n+N₀)) :=
      (hσ.tendsto_atTop.comp hsh).eventually hsource
    refine squeeze_zero_norm' (hev.mono fun n hn => hsb (σ (n+N₀)) hn) ?_
    have h := (hsrc0.comp (hσ.tendsto_atTop.comp hsh)).mul_const (∫ z, |φ z|)
    rw [zero_mul] at h
    exact h
  refine weak_heat_limit hK (hφ.of_le (by norm_num)) hφK k
    (fun n l z => localVectorCoordinates (a.center (σ (n+N₀)))
      (U (σ (n+N₀)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2 l)
    (fun n z => heatAdjointPrincipal
      (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ (n+N₀))) t))
      (a.center (σ (n+N₀))) b τ₀ y₀ φ z)
    (fun n z => heatAdjointFirst
      (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ (n+N₀))) t))
      (a.center (σ (n+N₀))) b τ₀ y₀ φ k z)
    (fun n z => heatAdjointZero
      (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ (n+N₀))) t))
      (a.center (σ (n+N₀))) b τ₀ y₀ φ k z)
    (fun n => ∫ z, localVectorCoordinates (a.center (σ (n+N₀)))
      (Q (σ (n+N₀)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2 k * φ z)
    (fun l z => v z l)
    (fun z => heatAdjointPrincipal (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ z)
    (fun z => heatAdjointFirst (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z)
    (fun z => heatAdjointZero (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z)
    ?_ ?_ ?_ ?_ (Au := A) (M2 := M2) (M1 := M1) (M0 := M0) ?_ ?_ ?_ ?_ ?_ ?_
    (fun n => (hmem (σ (n+N₀))).1) (fun n => (hmem (σ (n+N₀))).2) hs
  · intro z hz l
    exact (tendsto_pi_nhds.1 (hvconv z hz) l).comp hsh
  · intro z hz i j
    have h2 : Tendsto (fun n => heatD2 (jetMap (chartJets (supMetric (sourceMetric Phi hsrc htgt
        (co.φ (a.start+σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n))
        (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z) i j) atTop
        (𝓝 (heatD2 (jetMap (chartJets (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1))
          α (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z) i j)) :=
      tendsto_pi_nhds.1 (tendsto_pi_nhds.1 (hU2.tendsto_at hz) i) j
    have h3 : Tendsto (fun n => heatAdjointPrincipal
        (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) t)) (a.center (σ n))
        b τ₀ y₀ φ z i j) atTop
        (𝓝 (heatAdjointPrincipal (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ z i j)) := by
      rw [congrFun (congrFun (hlim2 z hz) i) j]
      exact h2.congr fun n => (congrFun (congrFun (hid2 n z hz) i) j).symm
    exact h3.comp hsh
  · intro z hz i l
    have h2 : Tendsto (fun n => heatD1 k (jetMap (chartJets (supMetric (sourceMetric Phi hsrc htgt
        (co.φ (a.start+σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n))
        (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z) i l) atTop
        (𝓝 (heatD1 k (jetMap (chartJets (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1))
          α (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z) i l)) :=
      tendsto_pi_nhds.1 (tendsto_pi_nhds.1 (hU1.tendsto_at hz) i) l
    have h3 : Tendsto (fun n => heatAdjointFirst
        (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) t)) (a.center (σ n))
        b τ₀ y₀ φ k z i l) atTop
        (𝓝 (heatAdjointFirst (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z i l)) := by
      rw [congrFun (congrFun (hlim1 z hz) i) l]
      exact h2.congr fun n => (congrFun (congrFun (hid1 n z hz) i) l).symm
    exact h3.comp hsh
  · intro z hz l
    have h2 : Tendsto (fun n => heatD0 k (jetMap (chartJets (supMetric (sourceMetric Phi hsrc htgt
        (co.φ (a.start+σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n))
        (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z) l) atTop
        (𝓝 (heatD0 k (jetMap (chartJets (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1))
          α (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z) l)) :=
      tendsto_pi_nhds.1 (hU0.tendsto_at hz) l
    have h3 : Tendsto (fun n => heatAdjointZero
        (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) t)) (a.center (σ n))
        b τ₀ y₀ φ k z l) atTop
        (𝓝 (heatAdjointZero (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z l)) := by
      rw [congrFun (hlim0 z hz) l]
      exact h2.congr fun n => (congrFun (hid0 n z hz) l).symm
    exact h3.comp hsh
  · intro n z hz l
    exact (abs_component_le _ l).trans (hub (n+N₀) z hz)
  · intro n z hz i j
    have hb : ‖heatD2 (jetMap (chartJets (supMetric (sourceMetric Phi hsrc htgt
        (co.φ (a.start+σ (n+N₀))) (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ (n+N₀)))
        (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z)‖ ≤ M2 :=
      (hN₀ (n+N₀) (Nat.le_add_left _ _)).1 z hz
    show |heatAdjointPrincipal
      (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ (n+N₀))) t))
      (a.center (σ (n+N₀))) b τ₀ y₀ φ z i j| ≤ M2
    rw [congrFun (congrFun (hid2 (n+N₀) z hz) i) j, ← Real.norm_eq_abs]
    exact ((norm_le_pi_norm _ j).trans (norm_le_pi_norm _ i)).trans hb
  · intro n z hz i l
    have hb : ‖heatD1 k (jetMap (chartJets (supMetric (sourceMetric Phi hsrc htgt
        (co.φ (a.start+σ (n+N₀))) (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ (n+N₀)))
        (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z)‖ ≤ M1 :=
      (hN₀ (n+N₀) (Nat.le_add_left _ _)).2.1 z hz
    show |heatAdjointFirst
      (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ (n+N₀))) t))
      (a.center (σ (n+N₀))) b τ₀ y₀ φ k z i l| ≤ M1
    rw [congrFun (congrFun (hid1 (n+N₀) z hz) i) l, ← Real.norm_eq_abs]
    exact ((norm_le_pi_norm _ l).trans (norm_le_pi_norm _ i)).trans hb
  · intro n z hz l
    have hb : ‖heatD0 k (jetMap (chartJets (supMetric (sourceMetric Phi hsrc htgt
        (co.φ (a.start+σ (n+N₀))) (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ (n+N₀)))
        (shiftedRealCoordinates b τ₀ y₀ z).2)) (phiJets b φ z)‖ ≤ M0 :=
      (hN₀ (n+N₀) (Nat.le_add_left _ _)).2.2 z hz
    show |heatAdjointZero
      (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ (n+N₀))) t))
      (a.center (σ (n+N₀))) b τ₀ y₀ φ k z l| ≤ M0
    rw [congrFun (hid0 (n+N₀) z hz) l, ← Real.norm_eq_abs]
    exact (norm_le_pi_norm _ l).trans hb
  · intro n z hz
    have hz' : z ∉ tsupport φ := fun h => hz (hφK h)
    refine ⟨?_, ?_, ?_⟩
    · funext i j
      exact (weak_data_zero_off hz' _ _ _).1
    · funext i l
      exact (weak_data_zero_off hz' _ _ 0).2.1
    · funext l
      simp [heatAdjointZero, image_eq_zero_of_notMem_tsupport hz']
  · intro z hz
    have hz' : z ∉ tsupport φ := fun h => hz (hφK h)
    refine ⟨?_, ?_, ?_⟩
    · funext i j
      exact (weak_data_zero_off hz' _ _ _).1
    · funext i l
      exact (weak_data_zero_off hz' _ _ 0).2.1
    · funext l
      simp [heatAdjointZero, image_eq_zero_of_notMem_tsupport hz']

end Limit

section Steady
variable {τ₀ : ℝ}
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- The weak heat system of the limit of the actual normalized fields in one common chart of the
CGH data, when their coordinate sources tend to zero uniformly on the working cylinder. -/
theorem steady_cgh_weak_heat_limit (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (α : P.M) (y₀ : Model 3) (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) (src : ℕ → ℝ) (hsrc0 : Tendsto src atTop (𝓝 0))
    (hsource : ∀ᶠ n in atTop, ∀ k z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
        (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
          (d (co.φ (a.start+n))) (V (co.φ (a.start+n))) t)) (a.center n) b τ₀ y₀ k z‖ ≤ src n)
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius)
    {σ : ℕ → ℕ} (hσ : StrictMono σ) (v : ST → Model 3) {A : ℝ}
    (hvconv : ∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ n))
      (cghSupVector Phi (co.φ (a.start+σ n)) (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi (co.φ (a.start+σ n)))))⁻¹) (d (co.φ (a.start+σ n)))
        (V (co.φ (a.start+σ n))) (shiftedRealCoordinates b τ₀ y₀ z).1))
      (shiftedRealCoordinates b τ₀ y₀ z).2) atTop (𝓝 (v z)))
    (hub : ∀ n, ∀ z ∈ K, ‖localVectorCoordinates (a.center (σ n))
      (cghSupVector Phi (co.φ (a.start+σ n)) (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi (co.φ (a.start+σ n)))))⁻¹) (d (co.φ (a.start+σ n)))
        (V (co.φ (a.start+σ n))) (shiftedRealCoordinates b τ₀ y₀ z).1))
      (shiftedRealCoordinates b τ₀ y₀ z).2‖ ≤ A)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 2 φ) (hφc : HasCompactSupport φ) (hφK : tsupport φ ⊆ K)
    (k : Fin 3) :
    ∫ z, weakHeatIntegrand (v z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
      (heatAdjointPrincipal (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ z)
      (heatAdjointFirst (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z)
      (heatAdjointZero (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z) k = 0 :=
  cgh_weak_heat_limit Phi R bf hsrc htgt co rfl α y₀ b a
    (fun n t => cghSupVector Phi (co.φ (a.start+n)) (steadyNativeVector (M := M) h
      ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹) (d (co.φ (a.start+n)))
      (V (co.φ (a.start+n))) t))
    (fun n t => cghSupVector Phi (co.φ (a.start+n)) (steadyNativeSource (M := M) h
      ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹) (d (co.φ (a.start+n)))
      (V (co.φ (a.start+n))) t))
    (fun n => cghSupVector_family_smooth Phi _ _
      (steadyNativeVector_family_smooth (M := M) h _ _ _))
    (fun n => cghSupVector_family_smooth Phi _ _
      (steadyNativeSource_family_smooth (M := M) h _ _ _))
    (fun n t z => steady_cgh_vector_heat h p x Phi hsrc htgt V d (co.φ (a.start+n)) t z)
    src hsrc0
    (hsource.mono fun n hn k z hz => by
      simpa only [vectorFamilyEuclidean, complexCoordinateLift, complexModelComponent_apply,
        Complex.norm_real, Real.norm_eq_abs] using hn k z hz)
    hK hKr hσ v hvconv hub hφ hφc hφK k

end Steady

end BryantVerification.CGHCoordinates
