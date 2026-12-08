import BryantSymmetry.SpatialLimits
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.AncientAvrZero
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.PointedBallVolumeUpper
import DifferentialGeometry.Geometry.Flow.RicciFlow.Surgery.Contract.NoncollapseLocalization
import DifferentialGeometry.Geometry.Metric.Distance.Finiteness

/-! Unconditional cylindrical limits of the steady flow.

For every escaping sequence `xᵢ` the scaled distance `√R(xᵢ)·d(p,xᵢ)` tends to
infinity. Otherwise, along a subsequence `R(xᵢ) d(p,xᵢ)² ≤ A²`. The normalized flows at
`xᵢ` subconverge (R20); upper semicontinuity of ball volumes under the convergence
gives unit balls of volume bounded below, i.e. balls `B(xᵢ, R(xᵢ)^{-1/2})` of the original
metric with normalized volume ratio bounded below. Their radii are at least `dᵢ/A`, so
they lie in balls around `p` of comparable radius, and Bishop-Gromov gives a positive
asymptotic volume ratio at `p`, contradicting the vanishing asymptotic volume ratio of
noncompact three-dimensional ancient kappa solutions. -/
noncomputable section
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology ENNReal

universe u

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.Geometry.Riemannian DifferentialGeometry.Geometry.Riemannian.BonnetMyers
open DifferentialGeometry.Integral.Measure
open BryantVerification.UpstreamAdapter
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section Volume

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [NeZero (Module.finrank ℝ E)]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {N : Type*} [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N] [ConnectedSpace N]

private local instance volMeasurable : MeasurableSpace N := borel N
private local instance volBorel : BorelSpace N := ⟨rfl⟩

/-- Balls far from `p`, of radius comparable to their distance from `p` and of
normalized volume ratio at least `c`, give asymptotic volume ratio at least
`c / (1 + A)ⁿ` at `p` (ball inclusion and Bishop-Gromov). -/
theorem avr_lower_of_far_balls (g : SmoothRiemannianMetric I N)
    (hcomplete : RiemannianMetricComplete g) (hRic : RicciBoundedBelow g 0) (p : N)
    {A : ℝ} (hA : 0 ≤ A) {c : ℝ≥0∞}
    (hfar : ∀ r : ℝ, 0 < r → ∃ y : N, ∃ ρ : ℝ, r ≤ ρ ∧
      riemannianEDistOf g p y ≤ ENNReal.ofReal (A * ρ) ∧ c ≤ normalizedBallVolumeRatio g y ρ) :
    c * ENNReal.ofReal (1 / (1 + A) ^ Module.finrank ℝ E) ≤ asymptoticVolumeRatio g p := by
  let n := Module.finrank ℝ E
  let om := euclideanUnitBallVolume n
  have hom0 : om ≠ 0 := (euclideanUnitBallVolume_pos n).ne'
  have homt : om ≠ ⊤ := euclideanUnitBallVolume_ne_top n
  change c * ENNReal.ofReal (1 / (1 + A) ^ n) ≤
    ⨅ (r : ℝ) (_ : 0 < r), normalizedBallVolumeRatio g p r
  refine le_iInf fun r => le_iInf fun hr => ?_
  obtain ⟨y, ρ, hrρ, hd, hc⟩ := hfar r hr
  have hρ : 0 < ρ := hr.trans_le hrρ
  have hA1 : 0 < 1 + A := by linarith
  let s := (1 + A) * ρ
  have hs : 0 < s := mul_pos hA1 hρ
  have hrs : r ≤ s := hrρ.trans (le_mul_of_one_le_left hρ.le (by linarith))
  have hbishop : normalizedBallVolumeRatio g p s ≤ normalizedBallVolumeRatio g p r :=
    normalizedBallVolumeRatio_antitoneOn g hcomplete hRic p hr hs hrs
  refine le_trans ?_ hbishop
  have hdt : riemannianEDistOf g p y ≠ ⊤ := ne_top_of_le_ne_top ENNReal.ofReal_ne_top hd
  have hsub : riemannianBallOf g y ρ ⊆ riemannianBallOf g p s := by
    intro z hz
    change riemannianEDistOf g y z < ENNReal.ofReal ρ at hz
    change riemannianEDistOf g p z < ENNReal.ofReal s
    calc riemannianEDistOf g p z ≤ riemannianEDistOf g p y + riemannianEDistOf g y z :=
          riemannianEDistOf_triangle g p y z
      _ < ENNReal.ofReal (A * ρ) + ENNReal.ofReal ρ := ENNReal.add_lt_add_of_le_of_lt hdt hd hz
      _ = ENNReal.ofReal s := by
          rw [← ENNReal.ofReal_add (mul_nonneg hA hρ.le) hρ.le]
          congr 1
          ring
  let μ := riemannianVolumeMeasure (I := I) (M := N) g
  have hden0 (t : ℝ) (ht : 0 < t) : om * ENNReal.ofReal (t ^ n) ≠ 0 :=
    mul_ne_zero hom0 (ENNReal.ofReal_pos.mpr (pow_pos ht n)).ne'
  have hdent (t : ℝ) : om * ENNReal.ofReal (t ^ n) ≠ ⊤ := ENNReal.mul_ne_top homt ENNReal.ofReal_ne_top
  have hyvol : c * (om * ENNReal.ofReal (ρ ^ n)) ≤ μ (riemannianBallOf g y ρ) := by
    have h : c * (om * ENNReal.ofReal (ρ ^ n)) ≤
        normalizedBallVolumeRatio g y ρ * (om * ENNReal.ofReal (ρ ^ n)) := by gcongr
    refine h.trans (le_of_eq ?_)
    change μ (riemannianBallOf g y ρ) / (om * ENNReal.ofReal (ρ ^ n)) * (om * ENNReal.ofReal (ρ ^ n)) = _
    exact ENNReal.div_mul_cancel (hden0 ρ hρ) (hdent ρ)
  have hscale : ENNReal.ofReal (1 / (1 + A) ^ n) * (om * ENNReal.ofReal (s ^ n)) =
      om * ENNReal.ofReal (ρ ^ n) := by
    rw [mul_left_comm, ← ENNReal.ofReal_mul (by positivity)]
    congr 2
    change 1 / (1 + A) ^ n * ((1 + A) * ρ) ^ n = ρ ^ n
    rw [mul_pow]
    field_simp
  change c * ENNReal.ofReal (1 / (1 + A) ^ n) ≤ μ (riemannianBallOf g p s) / (om * ENNReal.ofReal (s ^ n))
  apply (ENNReal.le_div_iff_mul_le (Or.inl (hden0 s hs)) (Or.inl (hdent s))).mpr
  calc c * ENNReal.ofReal (1 / (1 + A) ^ n) * (om * ENNReal.ofReal (s ^ n))
      = c * (om * ENNReal.ofReal (ρ ^ n)) := by rw [mul_assoc, hscale]
    _ ≤ μ (riemannianBallOf g y ρ) := hyvol
    _ ≤ μ (riemannianBallOf g p s) := measure_mono hsub

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [ConnectedSpace N] in
/-- A unit ball of volume at least `V` for the metric `c·g` is a ball of radius `c^{-1/2}`
for `g` with normalized volume ratio at least `V / ωₙ`. -/
theorem ratio_of_scaled_unit_ball (g : SmoothRiemannianMetric I N) (c : ℝ) (hc : 0 < c) (y : N)
    (V : ℝ≥0∞)
    (hV : V ≤ riemannianVolumeMeasure (I := I) (M := N) (scaleMetric c hc g)
      (riemannianBallOf (scaleMetric c hc g) y 1)) :
    V / euclideanUnitBallVolume (Module.finrank ℝ E) ≤
      normalizedBallVolumeRatio g y (1 / Real.sqrt c) := by
  rw [← normalizedBallVolumeRatio_scaleMetric g c hc y (1 / Real.sqrt c),
    mul_one_div_cancel (Real.sqrt_ne_zero'.mpr hc)]
  unfold normalizedBallVolumeRatio
  simp only [one_pow, ENNReal.ofReal_one, mul_one]
  exact ENNReal.div_le_div_right hV _

end Volume

section Steady

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
  PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2
  PointedRiemannianManifold.sigmaCompact

/-- The time-zero metric of the pointed steady flow has nonnegative Ricci curvature. -/
theorem steadyPointed_ricci_nonneg (h : SteadyNoncollapsed3 g f kappa) (p : M) :
    RicciBoundedBelow ((steadyPointed h p).S.base.metric 0) 0 := by
  intro y v
  rw [zero_mul, ← metricRicciAt_apply_eq_ricciTensor]
  exact metricRicciAt_nonnegative_of_curvatureOperator_nonnegative _ y
    (eternal_operator_nonnegative_of_model (by simp) (r17ThreeFlow h) 0 y) v

theorem steadyPointed_complete (h : SteadyNoncollapsed3 g f kappa) (p : M) :
    RiemannianMetricComplete ((steadyPointed h p).S.base.metric 0) := by
  rw [steadyPointed_metric_zero]
  exact steady_three_complete h

/-- The asymptotic volume ratio of the steady soliton vanishes (upstream, for
noncompact three-dimensional ancient kappa solutions). -/
theorem steadyPointed_avr_eq_zero (h : SteadyNoncollapsed3 g f kappa) (p : M) :
    asymptoticVolumeRatio ((steadyPointed h p).S.base.metric 0) p = 0 := by
  let _ : NoncompactSpace M := steady_noncompact h
  exact ancientKappaThree_avr_eq_zero (steadyPointed h p) (steady_three_kappa h p) (by simp)
    (steady_noncompact h) 0 (by change (0 : ℝ) ≤ 0; exact le_rfl) p

/-- For every escaping sequence the scaled distance `√R(xᵢ)·d(p,xᵢ)` tends to infinity. -/
theorem steady_scaled_distance_tendsto (h : SteadyNoncollapsed3 g f kappa) (p : M)
    (x : ℕ → M)
    (hescape : Tendsto (fun i => (riemannianEDistOf g p (x i)).toReal) atTop atTop) :
    Tendsto (fun i => Real.sqrt (metricScalarAt g (x i)) *
      (riemannianEDistOf g p (x i)).toReal) atTop atTop := by
  let _ : ConnectedSpace M := h.connected
  by_contra hnot
  obtain ⟨A, hA⟩ : ∃ A : ℝ, ∃ᶠ i in atTop,
      Real.sqrt (metricScalarAt g (x i)) * (riemannianEDistOf g p (x i)).toReal < A := by
    by_contra hall
    apply hnot
    refine tendsto_atTop.mpr fun A => ?_
    have h1 : ¬ ∃ᶠ i in atTop,
        Real.sqrt (metricScalarAt g (x i)) * (riemannianEDistOf g p (x i)).toReal < A :=
      fun hf => hall ⟨A, hf⟩
    exact (Filter.not_frequently.mp h1).mono fun i hi => not_lt.mp hi
  obtain ⟨ψ, hψ, hψA⟩ := Filter.extraction_of_frequently_atTop hA
  let x' : ℕ → M := fun i => x (ψ i)
  have hd' : Tendsto (fun i => (riemannianEDistOf g p (x' i)).toReal) atTop atTop :=
    hescape.comp hψ.tendsto_atTop
  have hApos : 0 < A := lt_of_le_of_lt (mul_nonneg (Real.sqrt_nonneg _) ENNReal.toReal_nonneg)
    (hψA 0)
  -- Compactness of the normalized flows at `x'`.
  let F := steadyPointed h p
  have hF := steady_three_kappa h p
  let Y := steadyNormalizedSeq h p x'
  have hQ : ∀ i, 0 < F.S.scalar 0 (x' i) := fun i => steadyPointed_scalar_pos h p (x' i)
  have hterms (i : ℕ) : IsAncientKappaSolution kappa (Y.term i) :=
    isAncientKappaSolution_curvatureNormalizedFlow F hF 0 (F.S.scalar 0 (x' i))
      (hQ i) (by simp) (x' i) rfl
  have hbase : ∀ i, PointedFlowScalarAtBase (Y.term i) 1 :=
    terminalCurvatureNormalizedFlowSeq_scalar_base F (steadyPointed_klim h p) x' hQ
  obtain ⟨L, phi, hphi, Phi, hL, _hLbase, _hKL, hconv, _hcmp⟩ :=
    exists_ancientKappa_fixed_kappa_compactness (fun i => Y.term i) hterms hbase
  obtain ⟨C0, hC0⟩ := hconv 0 le_rfl
  -- The unit ball of the limit has positive volume.
  let L0 := L.atTime 0
  let _ : MeasurableSpace L0.M := borel L0.M
  let _ : BorelSpace L0.M := ⟨rfl⟩
  have hLpos : 0 < riemannianVolumeMeasure (I := 𝓡 3) (M := L0.M) L0.metric
      (riemannianBallOf L0.metric L0.basepoint 1) := by
    let _ := riemannianVolumeMeasure_isOpenPosMeasure (I := 𝓡 3) (M := L0.M) L0.metric
    refine (isOpen_riemannianBallOf L0.metric L0.basepoint 1).measure_pos _ ⟨L0.basepoint, ?_⟩
    change riemannianEDistOf L0.metric L0.basepoint L0.basepoint < ENNReal.ofReal 1
    rw [riemannianEDistOf_self]
    simp
  obtain ⟨V, hV0, hVL⟩ := exists_between hLpos
  have hcompleteL : MetricComplete (L.atTime 0) := hL.complete 0 (by simp)
  -- Upper semicontinuity: infinitely many normalized unit balls have volume above `V`.
  have hfreqV : ∃ᶠ k in atTop, V < riemannianVolumeMeasure (I := 𝓡 3)
      (M := (((steadyNormalizedSeq h p x').atZero (I := 𝓡 3)).obj (phi k)).M)
      ((((steadyNormalizedSeq h p x').atZero (I := 𝓡 3)).obj (phi k)).metric)
      (riemannianBallOf ((((steadyNormalizedSeq h p x').atZero (I := 𝓡 3)).obj (phi k)).metric)
        (((steadyNormalizedSeq h p x').atZero (I := 𝓡 3)).obj (phi k)).basepoint 1) := by
    by_contra hno
    have hev := Filter.not_frequently.mp hno
    have hup := pointed_ball_volume_upper_of_eventually C0 hC0 hcompleteL one_pos V
      (hev.mono fun k hk => not_lt.mp hk)
    exact absurd hVL (not_lt.mpr hup)
  -- Far balls of the original metric with volume ratio bounded below.
  let g3 := r17ThreeMetric g
  have hfar : ∀ r : ℝ, 0 < r → ∃ y : M, ∃ ρ : ℝ, r ≤ ρ ∧
      riemannianEDistOf g3 p y ≤ ENNReal.ofReal (A * ρ) ∧
      V / euclideanUnitBallVolume (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) ≤
        normalizedBallVolumeRatio g3 y ρ := by
    intro r hr
    have hdphi := hd'.comp hphi.tendsto_atTop
    obtain ⟨k, hkV, hkd⟩ :=
      (hfreqV.and_eventually (hdphi.eventually (eventually_ge_atTop (A * r)))).exists
    let j := phi k
    have hRpos := steadyPointed_scalar_pos h p (x' j)
    have hRg : (steadyPointed h p).S.scalar 0 (x' j) = metricScalarAt g (x' j) :=
      steadyPointed_scalar h p (x' j)
    let R := (steadyPointed h p).S.scalar 0 (x' j)
    let d := (riemannianEDistOf g p (x' j)).toReal
    have hkd' : A * r ≤ d := hkd
    have hb : Real.sqrt R * d < A := by
      have := hψA j
      rw [← hRg] at this
      exact this
    have hsR : 0 < Real.sqrt R := Real.sqrt_pos.mpr hRpos
    have hdA : d ≤ A * (1 / Real.sqrt R) := by
      rw [mul_one_div, le_div_iff₀ hsR]
      nlinarith
    refine ⟨x' j, 1 / Real.sqrt R, ?_, ?_, ?_⟩
    · rw [le_div_iff₀ hsR]
      nlinarith [Real.sqrt_nonneg R, ENNReal.toReal_nonneg (a := riemannianEDistOf g p (x' j))]
    · rw [DifferentialGeometry.riemannianEDistOf_pullbackMetricCross g (r17ThreeEquiv M) p (x' j)]
      change riemannianEDistOf g p (x' j) ≤ _
      rw [← ENNReal.ofReal_toReal (riemannianEDistOf_ne_top g p (x' j))]
      exact ENNReal.ofReal_le_ofReal hdA
    · have hm := steadyNormalizedSeq_metric_zero h p x' j
      rw [hm] at hkV
      exact ratio_of_scaled_unit_ball g3 R hRpos (x' j) V hkV.le
  -- Bishop-Gromov and the vanishing asymptotic volume ratio.
  have hRic := steadyPointed_ricci_nonneg h p
  have hcomp := steadyPointed_complete h p
  have havr := steadyPointed_avr_eq_zero h p
  rw [steadyPointed_metric_zero] at hRic hcomp havr
  have hlow := avr_lower_of_far_balls g3 hcomp hRic p hApos.le hfar
  rw [havr] at hlow
  have hpos : 0 < V / euclideanUnitBallVolume (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) *
      ENNReal.ofReal (1 / (1 + A) ^ Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := by
    refine ENNReal.mul_pos (ENNReal.div_pos_iff.mpr ⟨hV0.ne', euclideanUnitBallVolume_ne_top _⟩).ne'
      (ENNReal.ofReal_pos.mpr (by positivity)).ne'
  exact absurd hlow (not_le.mpr hpos)

/-- Unconditional cylindrical limits: along every sequence with `d(p,xᵢ) → ∞` the
normalized steady flows subconverge to the shrinking round cylinder, and the `xᵢ`
are eventually strong and spatial neck centres. -/
theorem steady_cylinder_limit (h : SteadyNoncollapsed3 g f kappa) (p : M) (x : ℕ → M)
    (hescape : Tendsto (fun i => (riemannianEDistOf g p (x i)).toReal) atTop atTop) :
    let F := steadyPointed h p
    let Y := steadyNormalizedSeq h p x
    ∃ (L : PointedFlowData.{u, 0, 0} (𝓡 3) ancientTimeInterval) (phi : ℕ → ℕ),
      StrictMono phi ∧
      ∃ Phi : PointedCGHMaps Y (L.atTime 0) phi,
        IsAncientKappaSolution kappa L ∧ PointedFlowScalarAtBase L 1 ∧
        (∀ a b : ℝ, a ≤ b → b ≤ 0 → ∀ K : Set L.M, IsCompact K → ∀ order : ℕ,
          ∀ delta : ℝ, 0 < delta → ∀ᶠ i in atTop,
            Nonempty (MetricComparisonOn L.S.base.metric (Y.term (phi i)).S.base.metric
              (Phi.map i) K (Icc a b) order delta)) ∧
        ∃ (mark : SpatialNeckSphere)
          (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ L.M),
          e (mark, 0) = L.basepoint ∧
          (∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (L.S.base.metric s) e =
            scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num))) ∧
          ∀ epsilon eta : ℝ, 0 < epsilon → epsilon < 1 → 0 < eta → ∀ᶠ i in atTop,
            ∃ W : StrongNeckWitness F.S mark (x (phi i)) 0 epsilon,
              ∃ V : SpatialNeckWitness (F.S.base.metric 0) mark (x (phi i)) eta,
                (∀ z : spatialNeckBuffer epsilon,
                  W.embedding z = Phi.map i (e (z : SpatialNeckCylinder))) ∧
                (∀ z : spatialNeckBuffer eta, V.embedding z = Phi.map i
                  (e (cylinderAxialScale (Real.sqrt 2) (by positivity) (z : SpatialNeckCylinder)))) ∧
                W.embedding '' spatialNeckCentralDomain epsilon = V.centralSphere :=
  steady_conditional_cylinder_limit h p x hescape (steady_scaled_distance_tendsto h p x hescape)

end Steady

end BryantVerification.Symmetry
