import BryantSymmetry.CGHHeightGluing

/-! From the limit back to the fields, in one common chart.

In a common chart let the coordinates of fields `U` converge uniformly on a compact set `K`
to `v`, and the coordinates of fields `Z` to `sg·√C` times the coordinates `A` of the axial
field of the cylinder. Then for every `ε > 0`, from some index on, for every point of `K`
and every real `c₀` of a bounded range, the squared norm in the actual source metric of

    U - (c₀ / (sg·√C)) Z

differs by at most `ε` from the value `2(1-t)|W|² + (u - c₀)²` computed from the reading
`(W, u)` of the limit `v` on the cylinder (`cgh_chart_field_estimate`). The ingredients are the
uniform convergence of the metric matrices (`cgh_localMetricMatrix_uniform`), the common
ellipticity bound of the chart, and an elementary estimate for quadratic forms
(`quadForm_sub_le`). -/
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

/-- **Quadratic forms of nearby matrices at nearby vectors.** -/
theorem quadForm_sub_le (G G' : Matrix (Fin 3) (Fin 3) ℝ) (w w' : Fin 3 → ℝ) {A η ρ m : ℝ}
    (hG : ∀ k l, |G k l| ≤ A) (hGG' : ∀ k l, |G k l - G' k l| ≤ η)
    (hm : ∀ k, |w' k| ≤ m) (hρ : ∀ k, |w k - w' k| ≤ ρ) :
    |w ⬝ᵥ G.mulVec w - w' ⬝ᵥ G'.mulVec w'| ≤ 9*(A*(2*m*ρ + ρ^2) + η*m^2) := by
  have hm0 : 0 ≤ m := (abs_nonneg _).trans (hm 0)
  have hρ0 : 0 ≤ ρ := (abs_nonneg _).trans (hρ 0)
  have hA0 : 0 ≤ A := (abs_nonneg _).trans (hG 0 0)
  have hη0 : 0 ≤ η := (abs_nonneg _).trans (hGG' 0 0)
  have e : w ⬝ᵥ G.mulVec w - w' ⬝ᵥ G'.mulVec w' =
      ∑ k, ∑ l, (G k l * (w k * w l - w' k * w' l) + (G k l - G' k l) * (w' k * w' l)) := by
    simp only [dotProduct, Matrix.mulVec]
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun l _ => by ring
  rw [e]
  have hterm : ∀ k l : Fin 3,
      |G k l * (w k * w l - w' k * w' l) + (G k l - G' k l) * (w' k * w' l)| ≤
        A*(2*m*ρ + ρ^2) + η*m^2 := by
    intro k l
    have h1 : |w k * w l - w' k * w' l| ≤ 2*m*ρ + ρ^2 := by
      have e1 : w k * w l - w' k * w' l =
          (w k - w' k)*(w l - w' l) + (w k - w' k)*w' l + w' k*(w l - w' l) := by ring
      rw [e1]
      calc |(w k - w' k)*(w l - w' l) + (w k - w' k)*w' l + w' k*(w l - w' l)|
          ≤ |(w k - w' k)*(w l - w' l)| + |(w k - w' k)*w' l| + |w' k*(w l - w' l)| :=
            abs_add_three _ _ _
        _ ≤ ρ*ρ + ρ*m + m*ρ := by
            rw [abs_mul, abs_mul, abs_mul]
            exact add_le_add (add_le_add (mul_le_mul (hρ k) (hρ l) (abs_nonneg _) hρ0)
              (mul_le_mul (hρ k) (hm l) (abs_nonneg _) hρ0))
              (mul_le_mul (hm k) (hρ l) (abs_nonneg _) hm0)
        _ = 2*m*ρ + ρ^2 := by ring
    calc |G k l * (w k * w l - w' k * w' l) + (G k l - G' k l) * (w' k * w' l)|
        ≤ |G k l * (w k * w l - w' k * w' l)| + |(G k l - G' k l) * (w' k * w' l)| :=
          abs_add_le _ _
      _ ≤ A*(2*m*ρ + ρ^2) + η*(m*m) := by
          rw [abs_mul, abs_mul, abs_mul]
          exact add_le_add (mul_le_mul (hG k l) h1 (abs_nonneg _) hA0)
            (mul_le_mul (hGG' k l) (mul_le_mul (hm k) (hm l) (abs_nonneg _) hm0)
              (mul_nonneg (abs_nonneg _) (abs_nonneg _)) hη0)
      _ = A*(2*m*ρ + ρ^2) + η*m^2 := by ring
  calc |∑ k, ∑ l, (G k l * (w k * w l - w' k * w' l) + (G k l - G' k l) * (w' k * w' l))|
      ≤ ∑ k, |∑ l, (G k l * (w k * w l - w' k * w' l) + (G k l - G' k l) * (w' k * w' l))| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ k : Fin 3, ∑ l : Fin 3, (A*(2*m*ρ + ρ^2) + η*m^2) :=
        Finset.sum_le_sum fun k _ => (Finset.abs_sum_le_sum_abs _ _).trans
          (Finset.sum_le_sum fun l _ => hterm k l)
    _ = 9*(A*(2*m*ρ + ρ^2) + η*m^2) := by
        simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
        ring

section Coordinates

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N]
  [IsManifold (model 3) ∞ N]

/-- The chart coordinates of a linear combination of two sections. -/
theorem localVectorCoordinates_sub_smul (α : N) (σ₁ σ₂ : ∀ x : N, TangentSpace (model 3) x)
    (c : ℝ) (y : Model 3) :
    localVectorCoordinates α (fun x => σ₁ x - c • σ₂ x) y =
      localVectorCoordinates α σ₁ y - c • localVectorCoordinates α σ₂ y := by
  change trivToE (model 3) α _ (σ₁ _ - c • σ₂ _) =
    trivToE (model 3) α _ (σ₁ _) - c • trivToE (model 3) α _ (σ₂ _)
  rw [map_sub, map_smul]

end Coordinates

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

variable {τ₀ : ℝ} {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}

/-- **The squared norm of the limit vector minus a multiple of the axis**, read on the
cylinder. -/
theorem cgh_limit_quadForm (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {z : ST}
    (hz : z ∈ parabolicCylinder a.radius) (w : Model 3) (c₀ : ℝ) :
    (w - c₀ • localVectorCoordinates α (supAxisField e) (shiftedRealCoordinates b τ₀ y₀ z).2) ⬝ᵥ
      (localMetricMatrix (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
        (shiftedRealCoordinates b τ₀ y₀ z).2).mulVec
        (w - c₀ • localVectorCoordinates α (supAxisField e) (shiftedRealCoordinates b τ₀ y₀ z).2) =
    2*(1-(shiftedRealCoordinates b τ₀ y₀ z).1)*roundAngularMetric.inner
        (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2)).1
        (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 w : E2 × ℝ).1
        (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 w : E2 × ℝ).1 +
      ((cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 w : E2 × ℝ).2 - c₀)^2 := by
  have hzo : z ∈ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le hz
  have hy := (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z hzo).1
  have ht : (shiftedRealCoordinates b τ₀ y₀ z).1 < 0 := by
    have h1 := a.time z hz
    rw [hD, ancientTimeInterval_regular] at h1
    exact h1
  have hv := cylVector_sub_smul e α (shiftedRealCoordinates b τ₀ y₀ z).2 w
    (localVectorCoordinates α (supAxisField e) (shiftedRealCoordinates b τ₀ y₀ z).2) c₀
  rw [cylVector_axis e α hy] at hv
  have h1 : (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 (w - c₀ • localVectorCoordinates α
      (supAxisField e) (shiftedRealCoordinates b τ₀ y₀ z).2) : E2 × ℝ).1 =
      (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 w : E2 × ℝ).1 := by
    rw [hv, Prod.fst_sub, Prod.smul_fst, smul_zero, sub_zero]
  have h2 : (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 (w - c₀ • localVectorCoordinates α
      (supAxisField e) (shiftedRealCoordinates b τ₀ y₀ z).2) : E2 × ℝ).2 =
      (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 w : E2 × ℝ).2 - c₀ := by
    rw [hv, Prod.snd_sub, Prod.smul_snd, smul_eq_mul, mul_one]
  rw [localMetricMatrix_bilinear, shrinking_inner_cylVector e
    (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1) (ht.trans one_pos) (hmodel _ ht.le) α,
    h1, h2]

/-- **From the limit back to the fields in one chart, along an increasing sequence of
members of the chart.** -/
theorem cgh_chart_field_estimate_core (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (U Z : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)) {σ : ℕ → ℕ} (hσ : StrictMono σ)
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius)
    {v : ST → Model 3} (hvc : ContinuousOn v K)
    (hU : TendstoUniformlyOn (fun n z => localVectorCoordinates (a.center (σ n))
      (U (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) v atTop K)
    {sg Cc : ℝ} (hsg : sg = 1 ∨ sg = -1) (hC : 0 < Cc)
    (hZ : TendstoUniformlyOn (fun n z => localVectorCoordinates (a.center (σ n))
      (Z (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2)
      (fun z => (sg * Real.sqrt Cc) • localVectorCoordinates α (supAxisField e)
        (shiftedRealCoordinates b τ₀ y₀ z).2) atTop K)
    {Mc : ℝ} (hMc : 0 ≤ Mc) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n in atTop, ∀ z ∈ K, ∀ c₀ : ℝ, |c₀| ≤ Mc →
      |(supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start + σ n))
          (shiftedRealCoordinates b τ₀ y₀ z).1)).inner
          ((extChartAt (model 3) (a.center (σ n))).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
          (U (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1
              ((extChartAt (model 3) (a.center (σ n))).symm (shiftedRealCoordinates b τ₀ y₀ z).2) -
            (c₀/(sg * Real.sqrt Cc)) • Z (co.φ (a.start + σ n))
              (shiftedRealCoordinates b τ₀ y₀ z).1
              ((extChartAt (model 3) (a.center (σ n))).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
          (U (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1
              ((extChartAt (model 3) (a.center (σ n))).symm (shiftedRealCoordinates b τ₀ y₀ z).2) -
            (c₀/(sg * Real.sqrt Cc)) • Z (co.φ (a.start + σ n))
              (shiftedRealCoordinates b τ₀ y₀ z).1
              ((extChartAt (model 3) (a.center (σ n))).symm (shiftedRealCoordinates b τ₀ y₀ z).2)) -
        (2*(1-(shiftedRealCoordinates b τ₀ y₀ z).1)*roundAngularMetric.inner
            (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2)).1
            (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 (v z) : E2 × ℝ).1
            (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 (v z) : E2 × ℝ).1 +
          ((cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 (v z) : E2 × ℝ).2 - c₀)^2)| ≤ ε := by
  have hzo : ∀ z ∈ K, z ∈ parabolicCylinder a.outer := fun z hz =>
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le (hKr hz)
  have hyα : ∀ z ∈ K, (shiftedRealCoordinates b τ₀ y₀ z).2 ∈ (extChartAt (model 3) α).target :=
    fun z hz => (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z (hzo z hz)).1
  have hcrd : Continuous (shiftedRealCoordinates b τ₀ y₀) :=
    continuous_iff_continuousAt.mpr fun w =>
      (shiftedRealCoordinates_hasFDerivAt b τ₀ y₀ w).continuousAt
  -- bounds of the limit data
  obtain ⟨Mv, hMv⟩ := hK.exists_bound_of_continuousOn hvc
  have hAc : ContinuousOn (fun z => localVectorCoordinates α (supAxisField e)
      (shiftedRealCoordinates b τ₀ y₀ z).2) K := fun z hz =>
    (ContinuousAt.comp (g := localVectorCoordinates α (supAxisField e))
      (f := fun z => (shiftedRealCoordinates b τ₀ y₀ z).2) (x := z)
      (supAxisField_coordinates_smoothAt e α (hyα z hz)).continuousAt
      (continuous_snd.comp hcrd).continuousAt).continuousWithinAt
  obtain ⟨MA, hMA⟩ := hK.exists_bound_of_continuousOn hAc
  have hsC : 0 < Real.sqrt Cc := Real.sqrt_pos.mpr hC
  have hs0 : sg * Real.sqrt Cc ≠ 0 := by
    rcases hsg with rfl | rfl
    · simpa using hsC.ne'
    · simpa using hsC.ne'
  have habs : |sg * Real.sqrt Cc| = Real.sqrt Cc := by
    rcases hsg with rfl | rfl
    · rw [one_mul, abs_of_pos hsC]
    · rw [neg_one_mul, abs_neg, abs_of_pos hsC]
  have hMv0 : 0 ≤ |Mv| := abs_nonneg _
  have hMA0 : 0 ≤ |MA| := abs_nonneg _
  have hA := a.A_pos
  -- the tolerances
  have hm₀ : 0 ≤ |Mv| + Mc*|MA| := by positivity
  have hq : 0 < 1 + Mc/Real.sqrt Cc := by positivity
  have hρ₀ : 0 < min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1))) :=
    lt_min one_pos (by positivity)
  have hη : 0 < min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1)))/(1 + Mc/Real.sqrt Cc) :=
    div_pos hρ₀ hq
  have hη' : 0 < ε/(18*((|Mv| + Mc*|MA|)^2+1)) := by positivity
  filter_upwards [Metric.tendstoUniformlyOn_iff.mp hU _ hη,
    Metric.tendstoUniformlyOn_iff.mp hZ _ hη,
    cgh_localMetricMatrix_uniform Phi R bf hsrc htgt co hD α y₀ b a hσ hK hKr hη']
    with n hnU hnZ hnG
  intro z hz c₀ hc₀
  have hyn := a.chart (σ n) z (hzo z hz)
  have hbound := a.bounds (σ n) z (hKr hz)
  -- the two vectors
  have hcoord := localVectorCoordinates_sub_smul (a.center (σ n))
    (fun x => U (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1 x)
    (fun x => Z (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1 x)
    (c₀/(sg * Real.sqrt Cc)) (shiftedRealCoordinates b τ₀ y₀ z).2
  rw [local_inner_coordinates _ (a.center (σ n))
    (fun x => U (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1 x -
      (c₀/(sg * Real.sqrt Cc)) • Z (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1 x)
    (fun x => U (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1 x -
      (c₀/(sg * Real.sqrt Cc)) • Z (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1 x)
    hyn, hcoord,
    ← cgh_limit_quadForm Phi R bf hsrc htgt co e hD hmodel a (hKr hz) (v z) c₀]
  -- componentwise bounds
  have hUk : ∀ k, |localVectorCoordinates (a.center (σ n))
      (U (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2 k - v z k| ≤
      min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1)))/(1 + Mc/Real.sqrt Cc) := by
    intro k
    have h1 := (dist_le_pi_dist (v z) (localVectorCoordinates (a.center (σ n))
      (U (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) k).trans (hnU z hz).le
    rwa [Real.dist_eq, abs_sub_comm] at h1
  have hZk : ∀ k, |localVectorCoordinates (a.center (σ n))
      (Z (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2 k -
      (sg * Real.sqrt Cc) * localVectorCoordinates α (supAxisField e)
        (shiftedRealCoordinates b τ₀ y₀ z).2 k| ≤
      min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1)))/(1 + Mc/Real.sqrt Cc) := by
    intro k
    have h1 := (dist_le_pi_dist ((sg * Real.sqrt Cc) • localVectorCoordinates α (supAxisField e)
      (shiftedRealCoordinates b τ₀ y₀ z).2) (localVectorCoordinates (a.center (σ n))
      (Z (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) k).trans (hnZ z hz).le
    rwa [Real.dist_eq, abs_sub_comm, Pi.smul_apply, smul_eq_mul] at h1
  have hvk : ∀ k, |v z k| ≤ |Mv| := fun k =>
    ((norm_le_pi_norm (v z) k).trans (hMv z hz)).trans (le_abs_self _)
  have hAk : ∀ k, |localVectorCoordinates α (supAxisField e)
      (shiftedRealCoordinates b τ₀ y₀ z).2 k| ≤ |MA| := fun k =>
    ((norm_le_pi_norm (localVectorCoordinates α (supAxisField e)
      (shiftedRealCoordinates b τ₀ y₀ z).2) k).trans (hMA z hz)).trans (le_abs_self _)
  have hcs : |c₀/(sg * Real.sqrt Cc)| ≤ Mc/Real.sqrt Cc := by
    rw [abs_div, habs]
    exact div_le_div_of_nonneg_right hc₀ hsC.le
  refine (quadForm_sub_le _ _ _ _ (m := |Mv| + Mc*|MA|)
    (ρ := min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1)))) (fun k l => hbound.1 k l)
    (fun k l => hnG z hz k l) (fun k => ?_) (fun k => ?_)).trans ?_
  · -- the limit vector is bounded
    simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
    calc |v z k - c₀ * localVectorCoordinates α (supAxisField e)
          (shiftedRealCoordinates b τ₀ y₀ z).2 k|
        ≤ |v z k| + |c₀ * localVectorCoordinates α (supAxisField e)
          (shiftedRealCoordinates b τ₀ y₀ z).2 k| := abs_sub _ _
      _ ≤ |Mv| + Mc*|MA| := by
          rw [abs_mul]
          exact add_le_add (hvk k) (mul_le_mul hc₀ (hAk k) (abs_nonneg _) hMc)
  · -- the vectors are close
    simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
    have e1 : localVectorCoordinates (a.center (σ n))
        (U (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
        (shiftedRealCoordinates b τ₀ y₀ z).2 k -
        c₀/(sg * Real.sqrt Cc) * localVectorCoordinates (a.center (σ n))
          (Z (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
          (shiftedRealCoordinates b τ₀ y₀ z).2 k -
        (v z k - c₀ * localVectorCoordinates α (supAxisField e)
          (shiftedRealCoordinates b τ₀ y₀ z).2 k) =
        (localVectorCoordinates (a.center (σ n))
          (U (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
          (shiftedRealCoordinates b τ₀ y₀ z).2 k - v z k) -
        c₀/(sg * Real.sqrt Cc) * (localVectorCoordinates (a.center (σ n))
          (Z (co.φ (a.start + σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
          (shiftedRealCoordinates b τ₀ y₀ z).2 k -
          (sg * Real.sqrt Cc) * localVectorCoordinates α (supAxisField e)
            (shiftedRealCoordinates b τ₀ y₀ z).2 k) := by
      have hcs' : c₀/(sg * Real.sqrt Cc) * (sg * Real.sqrt Cc) = c₀ := div_mul_cancel₀ c₀ hs0
      linear_combination (-localVectorCoordinates α (supAxisField e)
        (shiftedRealCoordinates b τ₀ y₀ z).2 k) * hcs'
    rw [e1]
    refine (abs_sub _ _).trans ?_
    rw [abs_mul]
    calc _ ≤ min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1)))/(1 + Mc/Real.sqrt Cc) +
          Mc/Real.sqrt Cc * (min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1)))/(1 + Mc/Real.sqrt Cc)) :=
          add_le_add (hUk k) (mul_le_mul hcs (hZk k) (abs_nonneg _) (by positivity))
      _ = min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1))) := by
          have hq' : 1 + Mc/Real.sqrt Cc ≠ 0 := hq.ne'
          have e2 : ∀ r q : ℝ, q ≠ 0 → r/q + (q - 1)*(r/q) = r := by
            intro r q hq0
            field_simp
            ring
          have e3 := e2 (min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1)))) (1 + Mc/Real.sqrt Cc) hq'
          rw [add_sub_cancel_left] at e3
          exact e3
  · -- the arithmetic of the tolerances
    have hρ1 : min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1))) ≤ 1 := min_le_left _ _
    have hρ2 : min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1))) ≤
        ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1)) := min_le_right _ _
    have hpos : 0 < 18*a.A*(2*(|Mv| + Mc*|MA|)+1) := by positivity
    have h1 : a.A*(2*(|Mv| + Mc*|MA|)*min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1))) +
        (min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1))))^2) ≤ ε/18 := by
      have h2 : (min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1))))^2 ≤
          min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1))) := by
        rw [sq]
        exact mul_le_of_le_one_left hρ₀.le hρ1
      have h3 : a.A*((2*(|Mv| + Mc*|MA|)+1)*min 1 (ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1)))) ≤
          a.A*((2*(|Mv| + Mc*|MA|)+1)*(ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1)))) :=
        mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hρ2 (by positivity)) hA.le
      have h4 : a.A*((2*(|Mv| + Mc*|MA|)+1)*(ε/(18*a.A*(2*(|Mv| + Mc*|MA|)+1)))) = ε/18 := by
        field_simp
      nlinarith
    have h5 : ε/(18*((|Mv| + Mc*|MA|)^2+1))*(|Mv| + Mc*|MA|)^2 ≤ ε/18 := by
      rw [div_mul_eq_mul_div, div_le_div_iff₀ (by positivity) (by norm_num)]
      nlinarith [sq_nonneg (|Mv| + Mc*|MA|)]
    linarith

/-- **From the limit back to the fields in one chart, along a diagonal sequence.** In a
common chart reading the CGH indices `co.φ (μ n)`, let the coordinates of `U` converge
uniformly on the compact `K` to `v` and the coordinates of `Z` to `sg·√C` times the
coordinates of the axial field. Then for every `ε > 0`, from some index on, at every point of
`K` and for every `|c₀| ≤ Mc`, the squared norm of `U - (c₀/(sg·√C)) Z` in the actual source
metric is within `ε` of `2(1-t)|W|² + (u - c₀)²`, `(W, u)` the reading of `v`. -/
theorem cgh_chart_field_estimate (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (U Z : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)) {μ : ℕ → ℕ} (hμ : StrictMono μ)
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius)
    {v : ST → Model 3} (hvc : ContinuousOn v K)
    (hU : TendstoUniformlyOn (fun n z => localVectorCoordinates (a.center (μ n - a.start))
      (U (co.φ (a.start + (μ n - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) v atTop K)
    {sg Cc : ℝ} (hsg : sg = 1 ∨ sg = -1) (hC : 0 < Cc)
    (hZ : TendstoUniformlyOn (fun n z => localVectorCoordinates (a.center (μ n - a.start))
      (Z (co.φ (a.start + (μ n - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2)
      (fun z => (sg * Real.sqrt Cc) • localVectorCoordinates α (supAxisField e)
        (shiftedRealCoordinates b τ₀ y₀ z).2) atTop K)
    {Mc : ℝ} (hMc : 0 ≤ Mc) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n in atTop, ∀ z ∈ K, ∀ c₀ : ℝ, |c₀| ≤ Mc →
      |(supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start + (μ n - a.start)))
          (shiftedRealCoordinates b τ₀ y₀ z).1)).inner
          ((extChartAt (model 3) (a.center (μ n - a.start))).symm
            (shiftedRealCoordinates b τ₀ y₀ z).2)
          (U (co.φ (a.start + (μ n - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1
              ((extChartAt (model 3) (a.center (μ n - a.start))).symm
                (shiftedRealCoordinates b τ₀ y₀ z).2) -
            (c₀/(sg * Real.sqrt Cc)) • Z (co.φ (a.start + (μ n - a.start)))
              (shiftedRealCoordinates b τ₀ y₀ z).1
              ((extChartAt (model 3) (a.center (μ n - a.start))).symm
                (shiftedRealCoordinates b τ₀ y₀ z).2))
          (U (co.φ (a.start + (μ n - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1
              ((extChartAt (model 3) (a.center (μ n - a.start))).symm
                (shiftedRealCoordinates b τ₀ y₀ z).2) -
            (c₀/(sg * Real.sqrt Cc)) • Z (co.φ (a.start + (μ n - a.start)))
              (shiftedRealCoordinates b τ₀ y₀ z).1
              ((extChartAt (model 3) (a.center (μ n - a.start))).symm
                (shiftedRealCoordinates b τ₀ y₀ z).2)) -
        (2*(1-(shiftedRealCoordinates b τ₀ y₀ z).1)*roundAngularMetric.inner
            (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2)).1
            (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 (v z) : E2 × ℝ).1
            (cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 (v z) : E2 × ℝ).1 +
          ((cylVector e α (shiftedRealCoordinates b τ₀ y₀ z).2 (v z) : E2 × ℝ).2 - c₀)^2)| ≤ ε := by
  have hstart : a.start ≤ μ a.start := hμ.id_le a.start
  have hσ : StrictMono (fun n => μ (n + a.start) - a.start) := strictMono_tail_sub hμ hstart
  have hU' := tendstoUniformlyOn_reindex (fun k z => localVectorCoordinates (a.center k)
    (U (co.φ (a.start + k)) (shiftedRealCoordinates b τ₀ y₀ z).1)
    (shiftedRealCoordinates b τ₀ y₀ z).2) (σ := fun n => μ n - a.start)
    (σ' := fun n => μ (n + a.start) - a.start) (ρ := fun n => n + a.start)
    (tendsto_add_atTop_nat _) (fun n => rfl) hU
  have hZ' := tendstoUniformlyOn_reindex (fun k z => localVectorCoordinates (a.center k)
    (Z (co.φ (a.start + k)) (shiftedRealCoordinates b τ₀ y₀ z).1)
    (shiftedRealCoordinates b τ₀ y₀ z).2) (σ := fun n => μ n - a.start)
    (σ' := fun n => μ (n + a.start) - a.start) (ρ := fun n => n + a.start)
    (tendsto_add_atTop_nat _) (fun n => rfl) hZ
  obtain ⟨N, hN⟩ := eventually_atTop.mp (cgh_chart_field_estimate_core Phi R bf hsrc htgt co e
    hD hmodel a U Z hσ hK hKr hvc hU' hsg hC hZ' hMc hε)
  refine eventually_atTop.mpr ⟨N + a.start, fun n hn => ?_⟩
  obtain ⟨k, rfl⟩ : ∃ k, n = k + a.start := ⟨n - a.start, by omega⟩
  exact hN k (by omega)

/-- The same, at a point of the compact set given by its time and chart coordinates. -/
theorem cgh_chart_field_estimate_at (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (U Z : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)) {μ : ℕ → ℕ} (hμ : StrictMono μ)
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius)
    {v : ST → Model 3} (hvc : ContinuousOn v K)
    (hU : TendstoUniformlyOn (fun n z => localVectorCoordinates (a.center (μ n - a.start))
      (U (co.φ (a.start + (μ n - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) v atTop K)
    {sg Cc : ℝ} (hsg : sg = 1 ∨ sg = -1) (hC : 0 < Cc)
    (hZ : TendstoUniformlyOn (fun n z => localVectorCoordinates (a.center (μ n - a.start))
      (Z (co.φ (a.start + (μ n - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2)
      (fun z => (sg * Real.sqrt Cc) • localVectorCoordinates α (supAxisField e)
        (shiftedRealCoordinates b τ₀ y₀ z).2) atTop K)
    {Mc : ℝ} (hMc : 0 ≤ Mc) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n in atTop, ∀ z ∈ K, ∀ (t : ℝ) (Y : Model 3),
      shiftedRealCoordinates b τ₀ y₀ z = (t, Y) → ∀ c₀ : ℝ, |c₀| ≤ Mc →
      |(supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start + (μ n - a.start))) t)).inner
          ((extChartAt (model 3) (a.center (μ n - a.start))).symm Y)
          (U (co.φ (a.start + (μ n - a.start))) t
              ((extChartAt (model 3) (a.center (μ n - a.start))).symm Y) -
            (c₀/(sg * Real.sqrt Cc)) • Z (co.φ (a.start + (μ n - a.start))) t
              ((extChartAt (model 3) (a.center (μ n - a.start))).symm Y))
          (U (co.φ (a.start + (μ n - a.start))) t
              ((extChartAt (model 3) (a.center (μ n - a.start))).symm Y) -
            (c₀/(sg * Real.sqrt Cc)) • Z (co.φ (a.start + (μ n - a.start))) t
              ((extChartAt (model 3) (a.center (μ n - a.start))).symm Y)) -
        (2*(1-t)*roundAngularMetric.inner (e.symm ((extChartAt (model 3) α).symm Y)).1
            (cylVector e α Y (v z) : E2 × ℝ).1 (cylVector e α Y (v z) : E2 × ℝ).1 +
          ((cylVector e α Y (v z) : E2 × ℝ).2 - c₀)^2)| ≤ ε := by
  filter_upwards [cgh_chart_field_estimate Phi R bf hsrc htgt co e hD hmodel a U Z hμ hK hKr hvc
    hU hsg hC hZ hMc hε] with n hn
  intro z hz t Y hsh c₀ hc
  have h1 := hn z hz c₀ hc
  rw [hsh] at h1
  exact h1

end Glue

end BryantVerification.VectorTransport
