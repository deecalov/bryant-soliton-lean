import BryantSymmetry.CGHSlabCover
import BryantSymmetry.CGHPotentialGradient

/-! The pairing with the axis and the comparison of the metrics, in one common chart.

The differential of the potential in the CGH coordinates is `√r` times the pairing with the
actual axis in the actual source metric (`steady_cgh_potential_pairing`). To control it one
needs, uniformly on compact sets and for an arbitrary tangent vector `w`:

* the comparison of the actual source metric with the limit metric
  (`SlabMetricBound`: `g_n(t)(w, w) ≤ 2 g_∞(t)(w, w)`), which holds for the whole sequence;
* the closeness of the pairing of `w` with fields `Z` whose coordinates converge to `s` times
  the coordinates of the axial field (`SlabPairingBound`:
  `|g_n(t)(Z, w) - s · dz(w)| ≤ ε |w|_{g_∞(t)}`), which holds along the sequence of
  convergence.

Both are stated without charts, through the reading `cylRead` of a tangent vector on the
cylinder and its squared norm `cylNormSq` in the shrinking cylinder metric, so that they can be
moved to a slab by `cgh_slab_of_charts`. The proofs in a chart use the uniform convergence of
the metric matrices, the common ellipticity of the chart and two elementary estimates for
bilinear forms. -/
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
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

/-! ### Two elementary estimates -/

/-- **Bilinear forms of nearby matrices at nearby first vectors.** -/
theorem bilin_sub_le (G G' : Matrix (Fin 3) (Fin 3) ℝ) (x x' om : Fin 3 → ℝ) {A η ρ m W : ℝ}
    (hG : ∀ k l, |G k l| ≤ A) (hGG' : ∀ k l, |G k l - G' k l| ≤ η)
    (hm : ∀ k, |x' k| ≤ m) (hρ : ∀ k, |x k - x' k| ≤ ρ) (hW : ∀ k, |om k| ≤ W) :
    |x ⬝ᵥ G.mulVec om - x' ⬝ᵥ G'.mulVec om| ≤ 9*((A*ρ + η*m)*W) := by
  have hm0 : 0 ≤ m := (abs_nonneg _).trans (hm 0)
  have hρ0 : 0 ≤ ρ := (abs_nonneg _).trans (hρ 0)
  have hA0 : 0 ≤ A := (abs_nonneg _).trans (hG 0 0)
  have hη0 : 0 ≤ η := (abs_nonneg _).trans (hGG' 0 0)
  have e : x ⬝ᵥ G.mulVec om - x' ⬝ᵥ G'.mulVec om =
      ∑ k, ∑ l, ((x k - x' k) * G k l * om l + x' k * (G k l - G' k l) * om l) := by
    simp only [dotProduct, Matrix.mulVec]
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun l _ => by ring
  rw [e]
  have hterm : ∀ k l : Fin 3,
      |(x k - x' k) * G k l * om l + x' k * (G k l - G' k l) * om l| ≤ (A*ρ + η*m)*W := by
    intro k l
    calc |(x k - x' k) * G k l * om l + x' k * (G k l - G' k l) * om l|
        ≤ |(x k - x' k) * G k l * om l| + |x' k * (G k l - G' k l) * om l| := abs_add_le _ _
      _ ≤ ρ*A*W + m*η*W := by
          rw [abs_mul, abs_mul, abs_mul, abs_mul]
          exact add_le_add
            (mul_le_mul (mul_le_mul (hρ k) (hG k l) (abs_nonneg _) hρ0) (hW l) (abs_nonneg _)
              (mul_nonneg hρ0 hA0))
            (mul_le_mul (mul_le_mul (hm k) (hGG' k l) (abs_nonneg _) hm0) (hW l) (abs_nonneg _)
              (mul_nonneg hm0 hη0))
      _ = (A*ρ + η*m)*W := by ring
  calc |∑ k, ∑ l, ((x k - x' k) * G k l * om l + x' k * (G k l - G' k l) * om l)|
      ≤ ∑ k, |∑ l, ((x k - x' k) * G k l * om l + x' k * (G k l - G' k l) * om l)| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ k : Fin 3, ∑ l : Fin 3, ((A*ρ + η*m)*W) :=
        Finset.sum_le_sum fun k _ => (Finset.abs_sum_le_sum_abs _ _).trans
          (Finset.sum_le_sum fun l _ => hterm k l)
    _ = 9*((A*ρ + η*m)*W) := by
        simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
        ring

section Coordinates

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N]
  [IsManifold (model 3) ∞ N]

/-- **Ellipticity for a vector of coordinates**: a coordinate is controlled by the quadratic
form of the metric matrix. -/
theorem coordinate_sq_le_quadForm (g : SmoothRiemannianMetric (model 3) N) (α : N)
    (b : OrthonormalBasis (Fin 3) ℝ E3) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) {A : ℝ} (hA : 0 < A)
    (hg : ∀ i j, |localMetricMatrix g α y i j| ≤ A)
    (hi : ∀ i j, |(localMetricMatrix g α y)⁻¹ i j| ≤ A) (v : Model 3) (j : Fin 3) :
    (v j)^2 ≤ 9*A*(v ⬝ᵥ (localMetricMatrix g α y).mulVec v) := by
  classical
  let w : E3 := b.repr.symm (WithLp.toLp 2 v)
  have hw (i : Fin 3) : b.repr w i = v i := by simp [w]
  have hquad : inner ℝ w (heatPrincipalLinear b (localMetricMatrix g α y) w) =
      v ⬝ᵥ (localMetricMatrix g α y).mulVec v := by
    rw [heatPrincipalLinear, Matrix.toLin_apply]
    simp only [inner_sum, inner_smul_right, Matrix.mulVec, dotProduct]
    apply Finset.sum_congr rfl
    intro i _
    change (∑ k, localMetricMatrix g α y i k*b.repr w k)*inner ℝ w (b i) = _
    rw [real_inner_comm, ← b.repr_apply_apply]
    simp only [hw, Finset.mul_sum, Finset.sum_mul]
    apply Finset.sum_congr rfl
    intro k _
    ring
  have hlow := (heat_ellipticity_of_entries b _ (localMetricMatrix_posDef g α hy) hA hg hi).1 w
  rw [hquad] at hlow
  have hp : 0 < 9*A := by positivity
  have hnorm : ‖w‖^2 ≤ 9*A*(v ⬝ᵥ (localMetricMatrix g α y).mulVec v) := by
    have h1 := mul_le_mul_of_nonneg_left hlow hp.le
    have h2 : 9*A*(1/(9*A)*‖w‖^2) = ‖w‖^2 := by
      field_simp
    rw [h2] at h1
    exact h1
  have hc : |v j| ≤ ‖w‖ := by
    rw [← hw j, b.repr_apply_apply]
    exact (abs_real_inner_le_norm _ _).trans_eq (by rw [b.orthonormal.norm_eq_one, one_mul])
  calc (v j)^2 = |v j|^2 := (sq_abs _).symm
    _ ≤ ‖w‖^2 := pow_le_pow_left₀ (abs_nonneg _) hc 2
    _ ≤ _ := hnorm

end Coordinates

/-! ### The reading of a tangent vector on the cylinder -/

section Cylinder

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

/-- The reading on the cylinder of a tangent vector `w` of the manifold at the point `pt`. -/
def cylRead (pt : N) (w : Model 3) : E2 × ℝ :=
  mfderiv I3 SpatialNeckCylinderModel e.symm pt (r17EuclideanEquiv w)

/-- The squared norm of the reading in the shrinking cylinder metric of the time `t`. -/
def cylNormSq (t : ℝ) (pt : N) (w : Model 3) : ℝ :=
  2*(1-t)*roundAngularMetric.inner (e.symm pt).1 (cylRead e pt w).1 (cylRead e pt w).1 +
    (cylRead e pt w).2^2

omit [T2Space N] in
/-- The vector of a chart with given coordinates does not depend on how the centre and the
point are written. -/
theorem trivFromE_congr {α α' p p' : N} (hα : α = α') (hp : p = p') (om : Model 3) :
    (trivFromE (model 3) α p om : Model 3) = trivFromE (model 3) α' p' om := by
  subst hα
  subst hp
  rfl

omit [T2Space N] in
/-- The reading of the vector of a chart with coordinates `om`. -/
theorem cylRead_chart (α : N) (Y om : Model 3) {pt : N}
    (hpt : pt = (extChartAt (model 3) α).symm Y) {w : Model 3}
    (hw : w = (trivFromE (model 3) α ((extChartAt (model 3) α).symm Y) om : Model 3)) :
    cylRead e pt w = (cylVector e α Y om : E2 × ℝ) := by
  subst hpt
  subst hw
  rfl

omit [T2Space N] in
/-- The squared norm of the reading of the vector of a chart with coordinates `om`. -/
theorem cylNormSq_chart (t : ℝ) (α : N) (Y om : Model 3) {pt : N}
    (hpt : pt = (extChartAt (model 3) α).symm Y) {w : Model 3}
    (hw : w = (trivFromE (model 3) α ((extChartAt (model 3) α).symm Y) om : Model 3)) :
    cylNormSq e t pt w =
      2*(1-t)*roundAngularMetric.inner (e.symm ((extChartAt (model 3) α).symm Y)).1
        (cylVector e α Y om : E2 × ℝ).1 (cylVector e α Y om : E2 × ℝ).1 +
        (cylVector e α Y om : E2 × ℝ).2^2 := by
  subst hpt
  subst hw
  rfl

/-- **The inner product of two vectors of a chart on a manifold carrying the classified
shrinking cylinder**, through their readings. -/
theorem shrinking_inner_cylVector₂ (γ : SmoothRiemannianMetric I3 N) {t : ℝ} (ht : t < 1)
    (hmodel : Diffeomorph.pullbackMetricCross γ e = scalarOneShrinkingCylinderMetric t ht)
    (α : N) (y c c' : Model 3) :
    (supMetric γ).inner ((extChartAt (model 3) α).symm y)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) c)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) c') =
      2*(1-t)*roundAngularMetric.inner (e.symm ((extChartAt (model 3) α).symm y)).1
        (cylVector e α y c : E2 × ℝ).1 (cylVector e α y c' : E2 × ℝ).1 +
        (cylVector e α y c : E2 × ℝ).2 * (cylVector e α y c' : E2 × ℝ).2 := by
  have hγ : Diffeomorph.pullbackMetricCross (scalarOneShrinkingCylinderMetric t ht) e.symm = γ :=
    Diffeomorph.pullbackMetricCross_symm_eq_iff.mp hmodel
  rw [← supPush_cylVector e α y c, ← supPush_cylVector e α y c', ← hγ,
    supMetric_pullback_inner_supPush]
  exact scalarOneShrinkingCylinderMetric_inner t ht
    (e.symm ((extChartAt (model 3) α).symm y)).1 (e.symm ((extChartAt (model 3) α).symm y)).2
    (cylVector e α y c : E2 × ℝ).1 (cylVector e α y c' : E2 × ℝ).1
    (cylVector e α y c : E2 × ℝ).2 (cylVector e α y c' : E2 × ℝ).2

end Cylinder

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

section Glue

variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
  (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M)

/-- **The actual source metric is at most twice the limit metric** at a point of a source
domain, the limit metric being read on the cylinder. -/
def SlabMetricBound (k : ℕ) (t : ℝ) (y : SourceDomain Phi k) : Prop :=
  ∀ w : Model 3, (supMetric (sourceMetric Phi hsrc htgt k t)).inner y w w ≤
    2 * cylNormSq e t (y : P.M) w

/-- **The pairing of a tangent vector with the fields `Z` is close to `s` times its axial
component**, at a point of a source domain. -/
def SlabPairingBound (Z : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)) (s ε : ℝ)
    (k : ℕ) (t : ℝ) (y : SourceDomain Phi k) : Prop :=
  ∀ w : Model 3, |(supMetric (sourceMetric Phi hsrc htgt k t)).inner y (Z k t y) w -
      s * (cylRead e (y : P.M) w).2| ≤ ε * Real.sqrt (cylNormSq e t (y : P.M) w)

variable {τ₀ : ℝ} {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}

/-- The quadratic form of the limit metric matrix, read on the cylinder. -/
theorem cgh_limit_quadForm_read (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {z : ST}
    (hz : z ∈ parabolicCylinder a.radius) (om : Model 3) :
    om ⬝ᵥ (localMetricMatrix (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
        (shiftedRealCoordinates b τ₀ y₀ z).2).mulVec om =
    2*(1-(shiftedRealCoordinates b τ₀ y₀ z).1)*roundAngularMetric.inner
        (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2)).1
        (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 om : E2 × ℝ).1
        (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 om : E2 × ℝ).1 +
      (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 om : E2 × ℝ).2^2 := by
  have ht : (shiftedRealCoordinates b τ₀ y₀ z).1 < 0 := by
    have h1 := a.time z hz
    rw [hD, ancientTimeInterval_regular] at h1
    exact h1
  rw [localMetricMatrix_bilinear, shrinking_inner_cylVector e
    (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1) (ht.trans one_pos) (hmodel _ ht.le) α]

/-- The pairing of the limit axis with a vector of coordinates: the axial component of the
reading. -/
theorem cgh_limit_axis_pairing (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {z : ST}
    (hz : z ∈ parabolicCylinder a.radius) (om : Model 3) (s : ℝ) :
    (s • localVectorCoordinates α (supAxisField e) (shiftedRealCoordinates b τ₀ y₀ z).2) ⬝ᵥ
      (localMetricMatrix (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
        (shiftedRealCoordinates b τ₀ y₀ z).2).mulVec om =
    s * (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 om : E2 × ℝ).2 := by
  have hzo : z ∈ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le hz
  have hy := (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z hzo).1
  have ht : (shiftedRealCoordinates b τ₀ y₀ z).1 < 0 := by
    have h1 := a.time z hz
    rw [hD, ancientTimeInterval_regular] at h1
    exact h1
  have hax := cylVector_axis e α hy
  have h1 : (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2
      (localVectorCoordinates α (supAxisField e) (shiftedRealCoordinates b τ₀ y₀ z).2) :
      E2 × ℝ).1 = 0 := congrArg Prod.fst hax
  have h2 : (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2
      (localVectorCoordinates α (supAxisField e) (shiftedRealCoordinates b τ₀ y₀ z).2) :
      E2 × ℝ).2 = 1 := congrArg Prod.snd hax
  rw [smul_dotProduct, smul_eq_mul, localMetricMatrix_bilinear, shrinking_inner_cylVector₂ e
    (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1) (ht.trans one_pos) (hmodel _ ht.le) α,
    h1, h2, map_zero]
  simp only [zero_apply, mul_zero, zero_add, one_mul]

/-- **Comparison of the quadratic forms of the metric matrices** in a common chart. -/
theorem cgh_chart_quadForm_comparison (hD : X.D = ancientTimeInterval)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {σ : ℕ → ℕ} (hσ : StrictMono σ)
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius) :
    ∀ᶠ n in atTop, ∀ z ∈ K, ∀ om : Model 3,
      om ⬝ᵥ (localMetricMatrix (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start + σ n))
          (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n))
          (shiftedRealCoordinates b τ₀ y₀ z).2).mulVec om ≤
        2 * (om ⬝ᵥ (localMetricMatrix (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
          (shiftedRealCoordinates b τ₀ y₀ z).2).mulVec om) := by
  have hA := a.A_pos
  have hη : 0 < 1/(162*a.A) := by positivity
  filter_upwards [cgh_localMetricMatrix_uniform Phi R bf hsrc htgt co hD α y₀ b a hσ hK hKr hη]
    with n hnG
  intro z hz om
  have hzo : z ∈ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le (hKr hz)
  have hyn := a.chart (σ n) z hzo
  have hbound := a.bounds (σ n) z (hKr hz)
  obtain ⟨q, hq⟩ : ∃ q : ℝ, q = om ⬝ᵥ (localMetricMatrix (supMetric (sourceMetric Phi hsrc htgt
      (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n))
      (shiftedRealCoordinates b τ₀ y₀ z).2).mulVec om := ⟨_, rfl⟩
  have hco : ∀ j, (om j)^2 ≤ 9*a.A*q := fun j => by
    rw [hq]
    exact coordinate_sq_le_quadForm _ (a.center (σ n)) b hyn hA (fun k l => hbound.1 k l)
      (fun k l => hbound.2.1 k l) om j
  have hq0 : 0 ≤ 9*a.A*q := (sq_nonneg _).trans (hco 0)
  have hW : ∀ j, |om j| ≤ Real.sqrt (9*a.A*q) := fun j => Real.abs_le_sqrt (hco j)
  have hquad := quadForm_sub_le _ _ om om (A := a.A) (η := 1/(162*a.A)) (ρ := 0)
    (m := Real.sqrt (9*a.A*q)) (fun k l => hbound.1 k l) (fun k l => hnG z hz k l) hW
    (fun k => by rw [sub_self, abs_zero])
  rw [← hq] at hquad
  have hsq : Real.sqrt (9*a.A*q)^2 = 9*a.A*q := Real.sq_sqrt hq0
  have hval : 9*(a.A*(2*Real.sqrt (9*a.A*q)*0 + 0^2) + 1/(162*a.A)*Real.sqrt (9*a.A*q)^2) =
      q/2 := by
    rw [hsq]
    field_simp
    ring
  rw [hval] at hquad
  have h1 := (abs_le.mp hquad).2
  linarith

/-- **The pairing with fields whose coordinates converge to a multiple of the axial field**,
in a common chart and in coordinates. -/
theorem cgh_chart_pairing_core (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (Z : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)) {σ : ℕ → ℕ} (hσ : StrictMono σ)
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius) {s : ℝ}
    (hZ : TendstoUniformlyOn (fun n z => localVectorCoordinates (a.center (σ n))
      (Z (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2)
      (fun z => s • localVectorCoordinates α (supAxisField e)
        (shiftedRealCoordinates b τ₀ y₀ z).2) atTop K)
    {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n in atTop, ∀ z ∈ K, ∀ om : Model 3,
      |localVectorCoordinates (a.center (σ n))
          (Z (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
          (shiftedRealCoordinates b τ₀ y₀ z).2 ⬝ᵥ
          (localMetricMatrix (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start + σ n))
            (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n))
            (shiftedRealCoordinates b τ₀ y₀ z).2).mulVec om -
        s * (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 om : E2 × ℝ).2| ≤
        ε * Real.sqrt (om ⬝ᵥ (localMetricMatrix
          (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
          (shiftedRealCoordinates b τ₀ y₀ z).2).mulVec om) := by
  have hzo : ∀ z ∈ K, z ∈ parabolicCylinder a.outer := fun z hz =>
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le (hKr hz)
  have hyα : ∀ z ∈ K, (shiftedRealCoordinates b τ₀ y₀ z).2 ∈ (extChartAt (model 3) α).target :=
    fun z hz => (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z (hzo z hz)).1
  have hcrd : Continuous (shiftedRealCoordinates b τ₀ y₀) :=
    continuous_iff_continuousAt.mpr fun w =>
      (shiftedRealCoordinates_hasFDerivAt b τ₀ y₀ w).continuousAt
  have hAc : ContinuousOn (fun z => localVectorCoordinates α (supAxisField e)
      (shiftedRealCoordinates b τ₀ y₀ z).2) K := fun z hz =>
    (ContinuousAt.comp (g := localVectorCoordinates α (supAxisField e))
      (f := fun z => (shiftedRealCoordinates b τ₀ y₀ z).2) (x := z)
      (supAxisField_coordinates_smoothAt e α (hyα z hz)).continuousAt
      (continuous_snd.comp hcrd).continuousAt).continuousWithinAt
  obtain ⟨MA, hMA⟩ := hK.exists_bound_of_continuousOn hAc
  have hA := a.A_pos
  -- the constants
  obtain ⟨S, hSdef⟩ : ∃ S : ℝ, S = Real.sqrt (18*a.A) := ⟨_, rfl⟩
  have hS : 0 < S := by
    rw [hSdef]
    exact Real.sqrt_pos.mpr (by positivity)
  obtain ⟨m, hmdef⟩ : ∃ m : ℝ, m = |s| * |MA| := ⟨_, rfl⟩
  have hm0 : 0 ≤ m := by
    rw [hmdef]
    positivity
  obtain ⟨ρ, hρdef⟩ : ∃ ρ : ℝ, ρ = ε/(18*a.A*S) := ⟨_, rfl⟩
  have hρ : 0 < ρ := by
    rw [hρdef]
    positivity
  obtain ⟨η, hηdef⟩ : ∃ η : ℝ, η = min (1/(162*a.A)) (ε/(18*(m+1)*S)) := ⟨_, rfl⟩
  have hη : 0 < η := by
    rw [hηdef]
    exact lt_min (by positivity) (by positivity)
  have hη1 : η ≤ 1/(162*a.A) := by
    rw [hηdef]
    exact min_le_left _ _
  have hη2 : η ≤ ε/(18*(m+1)*S) := by
    rw [hηdef]
    exact min_le_right _ _
  have hTS : 9*(a.A*ρ + η*m)*S ≤ ε := by
    have h1 : 9*a.A*ρ*S = ε/2 := by
      rw [hρdef]
      field_simp
      ring
    have h2 : η*(18*(m+1)*S) ≤ ε := (le_div_iff₀ (by positivity)).mp hη2
    have h3 : η*S*m ≤ η*S*(m+1) := mul_le_mul_of_nonneg_left (by linarith) (by positivity)
    nlinarith
  filter_upwards [Metric.tendstoUniformlyOn_iff.mp hZ ρ hρ,
    cgh_localMetricMatrix_uniform Phi R bf hsrc htgt co hD α y₀ b a hσ hK hKr hη]
    with n hnZ hnG
  intro z hz om
  have hyn := a.chart (σ n) z (hzo z hz)
  have hbound := a.bounds (σ n) z (hKr hz)
  obtain ⟨q, hq⟩ : ∃ q : ℝ, q = om ⬝ᵥ (localMetricMatrix (supMetric (sourceMetric Phi hsrc htgt
      (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n))
      (shiftedRealCoordinates b τ₀ y₀ z).2).mulVec om := ⟨_, rfl⟩
  obtain ⟨qi, hqi⟩ : ∃ qi : ℝ, qi = om ⬝ᵥ (localMetricMatrix
      (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
      (shiftedRealCoordinates b τ₀ y₀ z).2).mulVec om := ⟨_, rfl⟩
  have hco : ∀ j, (om j)^2 ≤ 9*a.A*q := fun j => by
    rw [hq]
    exact coordinate_sq_le_quadForm _ (a.center (σ n)) b hyn hA (fun k l => hbound.1 k l)
      (fun k l => hbound.2.1 k l) om j
  have hq0 : 0 ≤ 9*a.A*q := (sq_nonneg _).trans (hco 0)
  have hW : ∀ j, |om j| ≤ Real.sqrt (9*a.A*q) := fun j => Real.abs_le_sqrt (hco j)
  have hsq : Real.sqrt (9*a.A*q)^2 = 9*a.A*q := Real.sq_sqrt hq0
  -- the comparison of the quadratic forms
  have hquad := quadForm_sub_le _ _ om om (A := a.A) (η := η) (ρ := 0)
    (m := Real.sqrt (9*a.A*q)) (fun k l => hbound.1 k l) (fun k l => hnG z hz k l) hW
    (fun k => by rw [sub_self, abs_zero])
  rw [← hq, ← hqi] at hquad
  have hqq : q ≤ 2*qi := by
    have h1 := (abs_le.mp hquad).2
    have h2 : 9*(a.A*(2*Real.sqrt (9*a.A*q)*0 + 0^2) + η*Real.sqrt (9*a.A*q)^2) ≤ q/2 := by
      rw [hsq]
      have h3 : η*(9*a.A*q) ≤ 1/(162*a.A)*(9*a.A*q) := mul_le_mul_of_nonneg_right hη1 hq0
      have h4 : 1/(162*a.A)*(9*a.A*q) = q/18 := by
        field_simp
        ring
      nlinarith
    linarith
  have hqi0 : 0 ≤ qi := by
    have h1 : 0 ≤ q := by
      have h2 : 0 < 9*a.A := by positivity
      exact nonneg_of_mul_nonneg_right hq0 h2
    linarith
  have hWS : Real.sqrt (9*a.A*q) ≤ S*Real.sqrt qi := by
    rw [hSdef, ← Real.sqrt_mul (by positivity)]
    exact Real.sqrt_le_sqrt (by nlinarith)
  -- the two first vectors
  have hZk : ∀ k, |localVectorCoordinates (a.center (σ n))
      (Z (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2 k -
      (s • localVectorCoordinates α (supAxisField e)
        (shiftedRealCoordinates b τ₀ y₀ z).2) k| ≤ ρ := by
    intro k
    have h1 := (dist_le_pi_dist (s • localVectorCoordinates α (supAxisField e)
      (shiftedRealCoordinates b τ₀ y₀ z).2) (localVectorCoordinates (a.center (σ n))
      (Z (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) k).trans (hnZ z hz).le
    rwa [Real.dist_eq, abs_sub_comm] at h1
  have hmk : ∀ k, |(s • localVectorCoordinates α (supAxisField e)
      (shiftedRealCoordinates b τ₀ y₀ z).2) k| ≤ m := by
    intro k
    rw [Pi.smul_apply, smul_eq_mul, abs_mul, hmdef]
    exact mul_le_mul_of_nonneg_left (((norm_le_pi_norm (localVectorCoordinates α (supAxisField e)
      (shiftedRealCoordinates b τ₀ y₀ z).2) k).trans (hMA z hz)).trans (le_abs_self _))
      (abs_nonneg _)
  have hbil := bilin_sub_le _ _ _ _ om (A := a.A) (η := η) (ρ := ρ) (m := m)
    (W := Real.sqrt (9*a.A*q)) (fun k l => hbound.1 k l) (fun k l => hnG z hz k l) hmk hZk hW
  rw [cgh_limit_axis_pairing Phi R bf hsrc htgt co e hD hmodel a (hKr hz) om s] at hbil
  rw [← hqi]
  refine hbil.trans ?_
  have hT0 : 0 ≤ 9*(a.A*ρ + η*m) := by positivity
  calc 9*((a.A*ρ + η*m)*Real.sqrt (9*a.A*q))
      = 9*(a.A*ρ + η*m)*Real.sqrt (9*a.A*q) := by ring
    _ ≤ 9*(a.A*ρ + η*m)*(S*Real.sqrt qi) := mul_le_mul_of_nonneg_left hWS hT0
    _ = (9*(a.A*ρ + η*m)*S)*Real.sqrt qi := by ring
    _ ≤ ε*Real.sqrt qi := mul_le_mul_of_nonneg_right hTS (Real.sqrt_nonneg _)

/-- **A tangent vector at a point of a common chart**: its coordinates express the actual
metric, the pairings with fields, the reading on the cylinder and its squared norm. -/
theorem cgh_chart_vector_transfer (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) (m : ℕ) {z : ST}
    (hz : z ∈ parabolicCylinder a.radius) (w : Model 3) :
    ∃ om : Model 3,
      (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start + m))
          (shiftedRealCoordinates b τ₀ y₀ z).1)).inner
          ((extChartAt (model 3) (a.center m)).symm (shiftedRealCoordinates b τ₀ y₀ z).2) w w =
        om ⬝ᵥ (localMetricMatrix (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start + m))
          (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center m)
          (shiftedRealCoordinates b τ₀ y₀ z).2).mulVec om ∧
      (∀ Zf : SmoothVectorField (SourceDomain Phi (co.φ (a.start + m))),
        (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start + m))
          (shiftedRealCoordinates b τ₀ y₀ z).1)).inner
          ((extChartAt (model 3) (a.center m)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
          (Zf ((extChartAt (model 3) (a.center m)).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
          w =
        localVectorCoordinates (a.center m) Zf (shiftedRealCoordinates b τ₀ y₀ z).2 ⬝ᵥ
          (localMetricMatrix (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start + m))
            (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center m)
            (shiftedRealCoordinates b τ₀ y₀ z).2).mulVec om) ∧
      cylRead e (((extChartAt (model 3) (a.center m)).symm
          (shiftedRealCoordinates b τ₀ y₀ z).2 : SourceDomain Phi (co.φ (a.start + m))) : P.M) w =
        (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 om : E2 × ℝ) ∧
      cylNormSq e (shiftedRealCoordinates b τ₀ y₀ z).1
          (((extChartAt (model 3) (a.center m)).symm
            (shiftedRealCoordinates b τ₀ y₀ z).2 : SourceDomain Phi (co.φ (a.start + m))) : P.M)
          w =
        om ⬝ᵥ (localMetricMatrix (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
          (shiftedRealCoordinates b τ₀ y₀ z).2).mulVec om := by
  have hzo : z ∈ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le hz
  have hyn := a.chart m z hzo
  obtain ⟨hyα, hpt⟩ := cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a m z hzo
  have hb := chartLeviCivitaGoodSet_mem_baseSet (chart_point_good (a.center m) hyn)
  have hw : trivFromE (model 3) (a.center m)
      ((extChartAt (model 3) (a.center m)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
      (trivToE (model 3) (a.center m)
        ((extChartAt (model 3) (a.center m)).symm (shiftedRealCoordinates b τ₀ y₀ z).2) w) = w :=
    trivFromE_trivToE (model 3) (a.center m) hb w
  have hx : (((extChartAt (model 3) (a.center m)).symm
      (shiftedRealCoordinates b τ₀ y₀ z).2 : SourceDomain Phi (co.φ (a.start + m))) : P.M) ∈
      (extChartAt (model 3) ((a.center m : SourceDomain Phi (co.φ (a.start + m))) : P.M)).source := by
    rw [a.center_val m, hpt]
    exact (extChartAt (model 3) α).map_target hyα
  have e1 := cghSup_open_trivFromE (sourceOpen Phi (co.φ (a.start + m))) (a.center m)
    ((extChartAt (model 3) (a.center m)).symm (shiftedRealCoordinates b τ₀ y₀ z).2) hx
    (trivToE (model 3) (a.center m)
      ((extChartAt (model 3) (a.center m)).symm (shiftedRealCoordinates b τ₀ y₀ z).2) w)
  have e2 : (trivFromE (model 3) ((a.center m : SourceDomain Phi (co.φ (a.start + m))) : P.M)
      (((extChartAt (model 3) (a.center m)).symm
        (shiftedRealCoordinates b τ₀ y₀ z).2 : SourceDomain Phi (co.φ (a.start + m))) : P.M)
      (trivToE (model 3) (a.center m)
        ((extChartAt (model 3) (a.center m)).symm (shiftedRealCoordinates b τ₀ y₀ z).2) w) :
      Model 3) = trivFromE (model 3) α
      ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
      (trivToE (model 3) (a.center m)
        ((extChartAt (model 3) (a.center m)).symm (shiftedRealCoordinates b τ₀ y₀ z).2) w) :=
    trivFromE_congr (a.center_val m) hpt _
  have hw' : w = (trivFromE (model 3) α
      ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
      (trivToE (model 3) (a.center m)
        ((extChartAt (model 3) (a.center m)).symm (shiftedRealCoordinates b τ₀ y₀ z).2) w) :
      Model 3) := hw.symm.trans (e1.trans e2)
  refine ⟨trivToE (model 3) (a.center m)
    ((extChartAt (model 3) (a.center m)).symm (shiftedRealCoordinates b τ₀ y₀ z).2) w,
    ?_, ?_, ?_, ?_⟩
  · rw [localMetricMatrix_bilinear, hw]
  · intro Zf
    rw [localMetricMatrix_bilinear, trivFromE_localVectorCoordinates (a.center m) Zf hyn, hw]
  · exact cylRead_chart e α _ _ hpt hw'
  · rw [cylNormSq_chart e _ α _ _ hpt hw']
    exact (cgh_limit_quadForm_read Phi R bf hsrc htgt co e hD hmodel a hz _).symm

/-- **The comparison of the metrics in a common chart**, for all members from some one on. -/
theorem cgh_chart_slab_metric (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius)
    {μ : ℕ → ℕ} (hμ : Tendsto μ atTop atTop) :
    ∀ᶠ n in atTop, ∀ m : ℕ, μ n = a.start + m → ∀ z ∈ K,
      SlabMetricBound Phi hsrc htgt e (co.φ (a.start + m)) (shiftedRealCoordinates b τ₀ y₀ z).1
        ((extChartAt (model 3) (a.center m)).symm (shiftedRealCoordinates b τ₀ y₀ z).2) := by
  obtain ⟨N, hN⟩ := eventually_atTop.mp (cgh_chart_quadForm_comparison Phi R bf hsrc htgt co hD a
    (σ := fun n => n) strictMono_id hK hKr)
  filter_upwards [hμ.eventually (eventually_ge_atTop (a.start + N))] with n hn
  intro m hm z hz w
  obtain ⟨om, h1, -, -, h4⟩ := cgh_chart_vector_transfer Phi R bf hsrc htgt co e hD hmodel a m
    (hKr hz) w
  rw [h1, h4]
  exact hN m (by omega) z hz om

/-- **The pairing in a common chart along a diagonal sequence.** -/
theorem cgh_chart_slab_pairing (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (Z : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)) {μ : ℕ → ℕ} (hμ : StrictMono μ)
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius) {s : ℝ}
    (hZ : TendstoUniformlyOn (fun n z => localVectorCoordinates (a.center (μ n - a.start))
      (Z (co.φ (a.start + (μ n - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2)
      (fun z => s • localVectorCoordinates α (supAxisField e)
        (shiftedRealCoordinates b τ₀ y₀ z).2) atTop K)
    {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n in atTop, ∀ m : ℕ, μ n = a.start + m → ∀ z ∈ K,
      SlabPairingBound Phi hsrc htgt e Z s ε (co.φ (a.start + m))
        (shiftedRealCoordinates b τ₀ y₀ z).1
        ((extChartAt (model 3) (a.center m)).symm (shiftedRealCoordinates b τ₀ y₀ z).2) := by
  have hstart : a.start ≤ μ a.start := hμ.id_le a.start
  have hσ : StrictMono (fun n => μ (n + a.start) - a.start) := strictMono_tail_sub hμ hstart
  have hZ' := tendstoUniformlyOn_reindex (fun k z => localVectorCoordinates (a.center k)
    (Z (co.φ (a.start + k)) (shiftedRealCoordinates b τ₀ y₀ z).1)
    (shiftedRealCoordinates b τ₀ y₀ z).2) (σ := fun n => μ n - a.start)
    (σ' := fun n => μ (n + a.start) - a.start) (ρ := fun n => n + a.start)
    (tendsto_add_atTop_nat _) (fun n => rfl) hZ
  obtain ⟨N, hN⟩ := eventually_atTop.mp (cgh_chart_pairing_core Phi R bf hsrc htgt co e
    hD hmodel a Z hσ hK hKr hZ' hε)
  refine eventually_atTop.mpr ⟨N + a.start, fun n hn => ?_⟩
  obtain ⟨k, rfl⟩ : ∃ k, n = k + a.start := ⟨n - a.start, by omega⟩
  intro m hm z hz w
  obtain rfl : m = μ (k + a.start) - a.start := by omega
  obtain ⟨om, -, h2, h3, h4⟩ := cgh_chart_vector_transfer Phi R bf hsrc htgt co e hD hmodel a
    (μ (k + a.start) - a.start) (hKr hz) w
  rw [h2 (Z (co.φ (a.start + (μ (k + a.start) - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1),
    h3, h4]
  exact hN k (by omega) z hz om

end Glue

end BryantVerification.VectorTransport
