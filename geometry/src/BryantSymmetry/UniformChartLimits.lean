import BryantSymmetry.CGHLimitNormBound
import BryantSymmetry.DiagonalSubsequence

/-! Uniform convergence in a common chart.

The compactness theorems give uniform convergence of the complex components on a compact set
of a common chart, while the later layers only kept pointwise limits. This module restores
the uniform statements needed to pass from the limit back to the fields themselves:

* `tendstoUniformlyOn_reindex`: uniform convergence along a reindexed sequence;
* `tendstoUniformlyOn_of_complex_lift`: uniform convergence of the complex components
  together with a pointwise limit of the real vectors gives uniform convergence of the real
  vectors to that limit;
* `cgh_chartGram_uniform`, `cgh_localMetricMatrix_uniform`: the Gram entries and the metric
  matrices of the actual source metrics converge to those of the half-line limit uniformly on
  compact sets of the working cylinder of a common chart (all times of the set at once). -/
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
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

/-- Uniform convergence along a sequence of indices passes to a reindexed sequence. -/
theorem tendstoUniformlyOn_reindex {α β : Type*} [PseudoMetricSpace β] (F : ℕ → α → β)
    {f : α → β} {s : Set α} {σ σ' ρ : ℕ → ℕ} (hρ : Tendsto ρ atTop atTop)
    (h : ∀ n, σ' n = σ (ρ n)) (hF : TendstoUniformlyOn (fun n => F (σ n)) f atTop s) :
    TendstoUniformlyOn (fun n => F (σ' n)) f atTop s := by
  rw [Metric.tendstoUniformlyOn_iff] at hF ⊢
  intro ε hε
  filter_upwards [hρ.eventually (hF ε hε)] with n hn
  intro x hx
  show dist (f x) (F (σ' n) x) < ε
  rw [h n]
  exact hn x hx

/-- **From the complex components to the real vectors.** If the complex components of a
sequence of vector valued functions converge uniformly on `K`, and the vectors themselves
converge pointwise on `K` to `v`, then the vectors converge to `v` uniformly on `K`. -/
theorem tendstoUniformlyOn_of_complex_lift {K : Set ST} {F : ℕ → ST → Model 3} {v : ST → Model 3}
    {v' : K → (Fin 3 → ℂ)}
    (hunif : TendstoUniformly (fun n (z : K) k => ((F n z k : ℝ) : ℂ)) v' atTop)
    (hpt : ∀ z ∈ K, Tendsto (fun n => F n z) atTop (𝓝 (v z))) :
    TendstoUniformlyOn F v atTop K := by
  have hv' : ∀ z : K, v' z = fun k => ((v z k : ℝ) : ℂ) := by
    intro z
    have h1 : Tendsto (fun n => (fun k => ((F n z k : ℝ) : ℂ))) atTop (𝓝 (v' z)) :=
      hunif.tendsto_at z
    have hc : Continuous (fun w : Model 3 => fun k : Fin 3 => ((w k : ℝ) : ℂ)) :=
      continuous_pi fun k => Complex.continuous_ofReal.comp (continuous_apply k)
    have h2 : Tendsto (fun n => (fun k => ((F n z k : ℝ) : ℂ))) atTop
        (𝓝 (fun k => ((v z k : ℝ) : ℂ))) := (hc.tendsto (v z)).comp (hpt z z.2)
    exact tendsto_nhds_unique h1 h2
  rw [Metric.tendstoUniformlyOn_iff]
  intro ε hε
  filter_upwards [Metric.tendstoUniformly_iff.mp hunif ε hε] with n hn
  intro z hz
  have h3 : dist (fun k => ((v z k : ℝ) : ℂ)) (fun k => ((F n z k : ℝ) : ℂ)) < ε := by
    have := hn ⟨z, hz⟩
    rwa [hv' ⟨z, hz⟩] at this
  refine lt_of_le_of_lt ?_ h3
  refine (dist_pi_le_iff dist_nonneg).mpr fun k => ?_
  have h4 : dist (v z k) (F n z k) = dist ((v z k : ℝ) : ℂ) ((F n z k : ℝ) : ℂ) := by
    rw [Complex.dist_eq, Real.dist_eq, ← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs]
  rw [h4]
  exact dist_le_pi_dist (fun k => ((v z k : ℝ) : ℂ)) (fun k => ((F n z k : ℝ) : ℂ)) k

/-- Entries of a matrix sandwiched between a fixed matrix and its transpose depend Lipschitz
continuously on the entries of the matrix. -/
theorem abs_sandwich_sub_le {m : Type*} [Fintype m] (B : Matrix m (Fin 3) ℝ)
    (G G' : Matrix m m ℝ) {η : ℝ} (hη : ∀ i j, |G i j - G' i j| ≤ η) (k l : Fin 3) :
    |(B.transpose * G * B) k l - (B.transpose * G' * B) k l| ≤
      (∑ j, ∑ i, |B i k| * |B j l|) * η := by
  simp only [Matrix.mul_apply, Matrix.transpose_apply]
  have e1 : (∑ j, (∑ i, B i k * G i j) * B j l) - ∑ j, (∑ i, B i k * G' i j) * B j l =
      ∑ j, ∑ i, B i k * (G i j - G' i j) * B j l := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [← sub_mul, ← Finset.sum_sub_distrib, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ => ?_
    ring
  rw [e1]
  calc |∑ j, ∑ i, B i k * (G i j - G' i j) * B j l|
      ≤ ∑ j, |∑ i, B i k * (G i j - G' i j) * B j l| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ j, ∑ i, |B i k * (G i j - G' i j) * B j l| :=
        Finset.sum_le_sum fun j _ => Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ j, ∑ i, |B i k| * |B j l| * η := by
        refine Finset.sum_le_sum fun j _ => Finset.sum_le_sum fun i _ => ?_
        rw [abs_mul, abs_mul]
        calc |B i k| * |G i j - G' i j| * |B j l| = (|B i k| * |B j l|) * |G i j - G' i j| := by
              ring
          _ ≤ (|B i k| * |B j l|) * η := mul_le_mul_of_nonneg_left (hη i j) (by positivity)
    _ = (∑ j, ∑ i, |B i k| * |B j l|) * η := by
        simp only [Finset.sum_mul]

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

/-- **The Gram entries of the source metrics converge uniformly on compact sets** of the
working cylinder of a common chart, at the times of the points of the set. -/
theorem cgh_chartGram_uniform (hD : X.D = ancientTimeInterval) (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {σ : ℕ → ℕ} (hσ : StrictMono σ)
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n in atTop, ∀ z ∈ K, ∀ i j : Fin (Module.finrank ℝ (Model 3)),
      |chartGramOnE (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n))
          (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n)) i j
          (shiftedRealCoordinates b τ₀ y₀ z).2 -
        chartGramOnE (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α i j
          (shiftedRealCoordinates b τ₀ y₀ z).2| ≤ ε := by
  have hcrd : Continuous (shiftedRealCoordinates b τ₀ y₀) :=
    continuous_iff_continuousAt.mpr fun w =>
      (shiftedRealCoordinates_hasFDerivAt b τ₀ y₀ w).continuousAt
  have hKt : IsCompact ((fun z => (shiftedRealCoordinates b τ₀ y₀ z).1) '' K) :=
    hK.image (continuous_fst.comp hcrd)
  have hKy : IsCompact ((fun z => (shiftedRealCoordinates b τ₀ y₀ z).2) '' K) :=
    hK.image (continuous_snd.comp hcrd)
  have hzo : ∀ z ∈ K, z ∈ parabolicCylinder a.outer := fun z hz =>
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le (hKr hz)
  have hKyt : (fun z => (shiftedRealCoordinates b τ₀ y₀ z).2) '' K ⊆
      (extChartAt (model 3) α).target := by
    rintro _ ⟨z, hz, rfl⟩
    exact (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z (hzo z hz)).1
  have hneg : ∀ t ∈ (fun z => (shiftedRealCoordinates b τ₀ y₀ z).1) '' K, t < 0 := by
    rintro _ ⟨z, hz, rfl⟩
    have h1 := a.time z (hKr hz)
    rw [hD, ancientTimeInterval_regular] at h1
    exact h1
  obtain ⟨L, hL⟩ := hKt.bddBelow
  obtain ⟨m, hm⟩ := exists_nat_ge (-L)
  have hconv : ∀ K' : Set P.M, IsCompact K' → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ s ∈ (fun z => (shiftedRealCoordinates b τ₀ y₀ z).1) '' K,
        metricDerivNormSupOn K' r (gSeqExt Phi R bf hsrc htgt (co.φ n) s) (co.gInf s) R < ε := by
    intro K' hK' r ε hε
    obtain ⟨N,hN⟩ := (co.convergenceOn m).convergence K' hK' r ε hε
    exact ⟨N, fun n hn s hs => hN n hn s ⟨by linarith [hL hs], (hneg s hs).le⟩⟩
  have hSc : IsCompact ((extChartAt (model 3) α).symm ''
      ((fun z => (shiftedRealCoordinates b τ₀ y₀ z).2) '' K)) :=
    hKy.image_of_continuousOn ((continuousOn_extChartAt_symm α).mono hKyt)
  obtain ⟨Ng, hNg⟩ := bf.grow_cover _ hSc
  choose N hN using fun i j : Fin (Module.finrank ℝ (Model 3)) =>
    chartGram_jets_uniform_of_metric_convergence
      (fun n s => supMetric (gSeqExt Phi R bf hsrc htgt (co.φ n) s))
      (fun s => supMetric (co.gInf s)) (supMetric R)
      (supMetric_uniform_convergence R _ _ _ hconv) α i j hKy hKyt 0 hε
  have hτ : Tendsto (fun n => a.start+σ n) atTop atTop :=
    tendsto_atTop_mono (fun n => (hσ.id_le n).trans (Nat.le_add_left _ _)) tendsto_id
  filter_upwards [hτ.eventually_ge_atTop
    (max (Finset.univ.sup fun i => Finset.univ.sup fun j => N i j) Ng)] with n hn
  intro z hz i j
  have hNij : N i j ≤ a.start+σ n :=
    ((Finset.le_sup (f := fun j => N i j) (Finset.mem_univ j)).trans
      (Finset.le_sup (f := fun i => Finset.univ.sup fun j => N i j) (Finset.mem_univ i))).trans
      ((le_max_left _ _).trans hn)
  have hgrow : (extChartAt (model 3) ((a.center (σ n) : SourceDomain Phi (co.φ (a.start+σ n))) :
      P.M)).symm (shiftedRealCoordinates b τ₀ y₀ z).2 ∈ bf.grow (co.φ (a.start+σ n)) := by
    rw [a.center_val (σ n)]
    exact hNg _ ((le_max_right _ _).trans (hn.trans (co.strictMono.id_le _)))
      ⟨_, ⟨z, hz, rfl⟩, rfl⟩
  have hgerm := cgh_metric_coordinate_germ Phi R bf hsrc htgt (co.φ (a.start+σ n))
    (a.center (σ n)) (a.chart (σ n) z (hzo z hz)) hgrow (shiftedRealCoordinates b τ₀ y₀ z).1
  rw [a.center_val (σ n)] at hgerm
  rw [(hgerm i j).eq_of_nhds]
  have h := hN i j _ hNij (shiftedRealCoordinates b τ₀ y₀ z).1 ⟨z, hz, rfl⟩
    (shiftedRealCoordinates b τ₀ y₀ z).2 ⟨z, hz, rfl⟩
  simpa only [iteratedFDeriv_zero_eq_comp, Function.comp_apply, ← map_sub,
    LinearIsometryEquiv.norm_map, Real.norm_eq_abs] using h

/-- **The metric matrices of the source metrics converge uniformly on compact sets** of the
working cylinder of a common chart. -/
theorem cgh_localMetricMatrix_uniform (hD : X.D = ancientTimeInterval) (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {σ : ℕ → ℕ} (hσ : StrictMono σ)
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n in atTop, ∀ z ∈ K, ∀ k l : Fin 3,
      |localMetricMatrix (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n))
          (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n))
          (shiftedRealCoordinates b τ₀ y₀ z).2 k l -
        localMetricMatrix (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
          (shiftedRealCoordinates b τ₀ y₀ z).2 k l| ≤ ε := by
  have hSnn : 0 ≤ ∑ k : Fin 3, ∑ l : Fin 3, ∑ j, ∑ i,
      |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) i k| *
        |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) j l| :=
    Finset.sum_nonneg fun k _ => Finset.sum_nonneg fun l _ => Finset.sum_nonneg fun j _ =>
      Finset.sum_nonneg fun i _ => mul_nonneg (abs_nonneg _) (abs_nonneg _)
  have hη : 0 < ε / ((∑ k : Fin 3, ∑ l : Fin 3, ∑ j, ∑ i,
      |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) i k| *
        |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) j l|) + 1) :=
    div_pos hε (by linarith)
  filter_upwards [cgh_chartGram_uniform Phi R bf hsrc htgt co hD α y₀ b a hσ hK hKr hη]
    with n hn
  intro z hz k l
  rw [localMetricMatrix_native, localMetricMatrix_native]
  refine (abs_sandwich_sub_le _ _ _ (fun i j => hn z hz i j) k l).trans ?_
  have hkl : (∑ j, ∑ i,
      |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) i k| *
        |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) j l|) ≤
      ∑ k : Fin 3, ∑ l : Fin 3, ∑ j, ∑ i,
      |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) i k| *
        |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) j l| := by
    refine (Finset.single_le_sum (f := fun l : Fin 3 => ∑ j, ∑ i,
      |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) i k| *
        |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) j l|)
      (fun l _ => Finset.sum_nonneg fun j _ => Finset.sum_nonneg fun i _ =>
        mul_nonneg (abs_nonneg _) (abs_nonneg _)) (Finset.mem_univ l)).trans ?_
    exact Finset.single_le_sum (f := fun k : Fin 3 => ∑ l : Fin 3, ∑ j, ∑ i,
      |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) i k| *
        |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) j l|)
      (fun k _ => Finset.sum_nonneg fun l _ => Finset.sum_nonneg fun j _ =>
        Finset.sum_nonneg fun i _ => mul_nonneg (abs_nonneg _) (abs_nonneg _)) (Finset.mem_univ k)
  calc _ ≤ (∑ k : Fin 3, ∑ l : Fin 3, ∑ j, ∑ i,
        |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) i k| *
          |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) j l|) *
        (ε / ((∑ k : Fin 3, ∑ l : Fin 3, ∑ j, ∑ i,
          |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) i k| *
            |(basisCoordinates : Matrix (Fin (Module.finrank ℝ (Model 3))) (Fin 3) ℝ) j l|) + 1)) :=
        mul_le_mul_of_nonneg_right hkl hη.le
    _ ≤ ε := by
        rw [mul_div_assoc']
        exact (div_le_iff₀ (by linarith)).mpr (by nlinarith)

end Limit

end BryantVerification.VectorTransport
