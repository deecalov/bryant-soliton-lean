import BryantSymmetry.CGHCommonCoefficients
import BryantSymmetry.StandardCoefficientConvergence
import BryantSymmetry.LocalCoordinateContractions
import BryantSymmetry.CGHAxisEnergy
import BryantSymmetry.HalfLineLimitFlow

/-! The three contraction limits in the same CGH charts.

For vector fields on the actual source domains whose chart components converge at a
point of the common parabolic cylinder, the genuine contractions

    g_n(U_n,U_n),   Ric(g_n)(U_n,U_n),   Scal(g_n)

converge to the corresponding contractions of the half-line limit metric `co.gInf`.
The metric and Ricci limits come from the smooth convergence of the metric extensions
in the fixed chart of the limit manifold; the scalar limit comes from the canonical
convergence of the same maps. No convergence of contractions is assumed. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport BryantVerification.ParabolicLp
open BryantVerification.Symmetry BryantVerification.Killing
set_option maxHeartbeats 1400000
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
variable {τ₀ : ℝ}
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)

/-- The metric matrix of the extensions converges to that of the half-line limit, in the
fixed chart of the limit manifold. -/
theorem cgh_extended_metric_matrix_tendsto (α : P.M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (t : ℝ) (ht : t ≤ 0) (k l : Fin 3) :
    Tendsto (fun n => localMetricMatrix
        (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ n) t)) α y k l) atTop
      (𝓝 (localMetricMatrix (supMetric (co.gInf t)) α y k l)) := by
  obtain ⟨m,hm⟩ := exists_nat_ge (-t)
  have hconv : ∀ K' : Set P.M, IsCompact K' → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ s ∈ Icc t t,
        metricDerivNormSupOn K' r (gSeqExt Phi R bf hsrc htgt (co.φ n) s) (co.gInf s) R < ε := by
    intro K' hK' r ε hε
    obtain ⟨N,hN⟩ := (co.convergenceOn m).convergence K' hK' r ε hε
    exact ⟨N,fun n hn s hs => hN n hn s ⟨by linarith [hs.1],by linarith [hs.2]⟩⟩
  exact standard_metric_matrix_tendsto (supMetric R) _ _
    (supMetric_uniform_convergence R _ _ _ hconv) α hy (left_mem_Icc.mpr le_rfl) k l

/-- The Ricci endomorphism of the extensions converges on every coordinate vector. -/
theorem cgh_extended_Ricci_endomorphism_tendsto (hD : X.D = ancientTimeInterval) (α : P.M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (t : ℝ) (ht : t < 0)
    (w : Model 3) :
    Tendsto (fun n => localRicciEndomorphism
        (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ n) t)) α y w) atTop
      (𝓝 (localRicciEndomorphism (supMetric (co.gInf t)) α y w)) := by
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hcarrier : X.D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hwin : Icc t t ⊆ X.D.regular := fun s hs => hreg (lt_of_le_of_lt hs.2 ht)
  have hg := co.metricSmooth Phi hcarrier hreg
  obtain ⟨m,hm⟩ := exists_nat_ge (-t)
  have hconv : ∀ K' : Set P.M, IsCompact K' → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ s ∈ Icc t t,
        metricDerivNormSupOn K' r (gSeqExt Phi R bf hsrc htgt (co.φ n) s) (co.gInf s) R < ε := by
    intro K' hK' r ε hε
    obtain ⟨N,hN⟩ := (co.convergenceOn m).convergence K' hK' r ε hε
    exact ⟨N,fun n hn s hs => hN n hn s ⟨by linarith [hs.1],by linarith [hs.2]⟩⟩
  exact standard_Ricci_endomorphism_tendsto (supMetric R) _ _ (supMetric_smooth _ hg) hwin
    isCompact_Icc (supMetric_uniform_convergence R _ _ _ hconv) α hy (left_mem_Icc.mpr le_rfl) w

/-- On a tail of the sequence the coefficients of the actual source metrics at the point
are those of the metric extensions in the chart of the limit manifold. -/
theorem cgh_common_coefficients_eventually_ext (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (z : ST) (hz : z ∈ parabolicCylinder a.outer) :
    ∀ᶠ n in atTop,
      localMetricMatrix (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n))
          (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center n)
          (shiftedRealCoordinates b τ₀ y₀ z).2 =
        localMetricMatrix (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (a.start+n))
          (shiftedRealCoordinates b τ₀ y₀ z).1)) α (shiftedRealCoordinates b τ₀ y₀ z).2 ∧
      localRicciEndomorphism (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n))
          (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center n)
          (shiftedRealCoordinates b τ₀ y₀ z).2 =
        localRicciEndomorphism (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (a.start+n))
          (shiftedRealCoordinates b τ₀ y₀ z).1)) α (shiftedRealCoordinates b τ₀ y₀ z).2 := by
  let c := shiftedRealCoordinates b τ₀ y₀ z
  obtain ⟨N,hN⟩ := bf.grow_cover {(extChartAt (model 3) α).symm c.2} isCompact_singleton
  refine eventually_atTop.mpr ⟨N,fun n hn => ?_⟩
  have hk : N ≤ co.φ (a.start+n) :=
    (hn.trans (Nat.le_add_left n a.start)).trans (co.strictMono.id_le _)
  have hgrow : (extChartAt (model 3) ((a.center n : SourceDomain Phi (co.φ (a.start+n))) : P.M)).symm
      c.2 ∈ bf.grow (co.φ (a.start+n)) := by
    rw [a.center_val n]
    exact hN _ hk (mem_singleton _)
  have he := cgh_geometric_coefficients_eq Phi R bf hsrc htgt (co.φ (a.start+n)) (a.center n)
    (a.chart n z hz) hgrow c.1
  dsimp only at he
  rw [a.center_val n] at he
  exact ⟨he.1,he.2.2.2⟩

/-- The chart point of every source domain is the same point of the limit manifold. -/
theorem cgh_common_chart_point (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) (n : ℕ)
    (z : ST) (hz : z ∈ parabolicCylinder a.outer) :
    (shiftedRealCoordinates b τ₀ y₀ z).2 ∈ (extChartAt (model 3) α).target ∧
    (((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2 :
      SourceDomain Phi (co.φ (a.start+n))) : P.M) =
        (extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2 := by
  have hh := (cghSup_open_target (sourceOpen Phi (co.φ (a.start+n))) (a.center n) _).mp
    (a.chart n z hz)
  have hv := cghSup_open_symm_val (sourceOpen Phi (co.φ (a.start+n))) (a.center n)
    (a.chart n z hz)
  rw [a.center_val n] at hh hv
  exact ⟨hh.1,hv⟩

/-- Scalar curvature of the actual source metrics at the chart point converges to the
scalar curvature of the half-line limit. -/
theorem cgh_scalar_tendsto (hD : X.D = ancientTimeInterval) (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {σ : ℕ → ℕ} (hσ : StrictMono σ)
    (z : ST) (hz : z ∈ parabolicCylinder a.radius) :
    Tendsto (fun n => metricScalarAt
        (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n))
          (shiftedRealCoordinates b τ₀ y₀ z).1))
        ((extChartAt (model 3) (a.center (σ n))).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
      atTop (𝓝 (metricScalarAt (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)
        ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2))) := by
  let c := shiftedRealCoordinates b τ₀ y₀ z
  have hzo : z ∈ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le hz
  have ht : c.1 < 0 := by
    have h1 := a.time z hz
    rw [hD, ancientTimeInterval_regular] at h1
    exact h1
  have htc : c.1 ∈ X.D.carrier := by
    rw [hD, ancientTimeInterval_carrier]
    exact ht.le
  obtain ⟨Ct,hct⟩ := halfLine_canonical_convergence Phi co hD c.1 htc
  have hs := pointedScalar_tendsto_of_metricCG_canonical_domains Ct hct
    ((extChartAt (model 3) α).symm c.2)
  have hτ : Tendsto (fun n => a.start+σ n) atTop atTop :=
    tendsto_atTop_mono (fun n => (hσ.id_le n).trans (Nat.le_add_left _ _)) tendsto_id
  refine (hs.comp hτ).congr fun n => ?_
  rw [cghSupMetric_scalar, (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a (σ n) z hzo).2]
  rfl

/-- Metric and Ricci contractions of fields with convergent chart components. -/
theorem cgh_contraction_limits (hD : X.D = ancientTimeInterval) (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {σ : ℕ → ℕ} (hσ : StrictMono σ)
    (z : ST) (hz : z ∈ parabolicCylinder a.radius)
    (U : ∀ n, SmoothVectorField (SourceDomain Phi (co.φ (a.start+σ n)))) (v : Model 3)
    (hv : Tendsto (fun n => localVectorCoordinates (a.center (σ n)) (U n)
      (shiftedRealCoordinates b τ₀ y₀ z).2) atTop (𝓝 v)) :
    let c := shiftedRealCoordinates b τ₀ y₀ z
    let x := (extChartAt (model 3) α).symm c.2
    let Z : TangentSpace (model 3) x := trivFromE (model 3) α x v
    let G := fun n => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) c.1)
    let xs := fun n => (extChartAt (model 3) (a.center (σ n))).symm c.2
    Tendsto (fun n => (G n).inner (xs n) (U n (xs n)) (U n (xs n))) atTop
      (𝓝 ((supMetric (co.gInf c.1)).inner x Z Z)) ∧
    Tendsto (fun n => ricciTensor (G n) (xs n) (U n (xs n)) (U n (xs n))) atTop
      (𝓝 (ricciTensor (supMetric (co.gInf c.1)) x Z Z)) := by
  intro c x Z G xs
  have hzo : z ∈ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le hz
  have ht : c.1 < 0 := by
    have h1 := a.time z hz
    rw [hD, ancientTimeInterval_regular] at h1
    exact h1
  have hyα : c.2 ∈ (extChartAt (model 3) α).target :=
    (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z hzo).1
  have hτ : Tendsto (fun n => a.start+σ n) atTop atTop :=
    tendsto_atTop_mono (fun n => (hσ.id_le n).trans (Nat.le_add_left _ _)) tendsto_id
  have hevσ := hσ.tendsto_atTop.eventually
    (cgh_common_coefficients_eventually_ext Phi R bf hsrc htgt co α y₀ b a z hzo)
  have hm (i j : Fin 3) : Tendsto (fun n => localMetricMatrix (G n) (a.center (σ n)) c.2 i j)
      atTop (𝓝 (localMetricMatrix (supMetric (co.gInf c.1)) α c.2 i j)) := by
    have hlim := (cgh_extended_metric_matrix_tendsto Phi R bf hsrc htgt co α hyα c.1 ht.le
      i j).comp hτ
    refine hlim.congr' ?_
    filter_upwards [hevσ] with n hn
    exact (congrFun (congrFun hn.1 i) j).symm
  refine ⟨?_,?_⟩
  · have hh := tendsto_dotProduct_mulVec hv hv hm
    rw [localMetricMatrix_bilinear] at hh
    exact hh.congr fun n =>
      (local_inner_coordinates (G n) (a.center (σ n)) (U n) (U n) (a.chart (σ n) z hzo)).symm
  · have hb : ∀ᶠ n in atTop, ‖localRicciEndomorphism (G n) (a.center (σ n)) c.2‖ ≤ a.S :=
      Eventually.of_forall fun n => (a.bounds (σ n) z hz).2.2.2.2
    have hρ : Tendsto (fun n => localRicciEndomorphism (G n) (a.center (σ n)) c.2 v) atTop
        (𝓝 (localRicciEndomorphism (supMetric (co.gInf c.1)) α c.2 v)) := by
      have hlim := (cgh_extended_Ricci_endomorphism_tendsto Phi R bf hsrc htgt co hD α hyα c.1 ht
        v).comp hτ
      refine hlim.congr' ?_
      filter_upwards [hevσ] with n hn
      exact (congrArg (fun L : Model 3 →L[ℝ] Model 3 => L v) hn.2).symm
    have hu := tendsto_bounded_linear_apply hb hρ hv
    have hh := tendsto_dotProduct_mulVec hu hv hm
    rw [localRicci_bilinear _ α hyα] at hh
    exact hh.congr fun n =>
      (local_ricci_coordinates (G n) (a.center (σ n)) (U n) (U n) (a.chart (σ n) z hzo)).symm

end BryantVerification.CGHCoordinates
