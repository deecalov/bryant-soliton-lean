import BryantSymmetry.CommonMetricSpatialJets
import BryantSymmetry.CommonMetricCoefficientBounds
import BryantSymmetry.ExtendedMetricTime

noncomputable section
set_option autoImplicit false
open Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.Symmetry
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.CheegerGromovCompactness
open BryantVerification.UpstreamAdapter BryantVerification.ParabolicLp
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)

/-- All these bounds use one constant and one tail of the sequence. The
spatial derivatives are genuine Fréchet derivatives, not supplied jet data. -/
def CommonChartBounds (G : ℕ → ℝ → SmoothRiemannianMetric I3 P.M)
    (α : P.M) (K : Set ThreeSpace) (a b : ℝ) : Prop :=
  ∃ C : ℝ, 0 < C ∧ ∀ᶠ n in atTop,
    (∀ r ≤ 2, ∀ i j : Fin (Module.finrank ℝ ThreeSpace), ∀ t ∈ Icc a b, ∀ y ∈ K,
      ‖iteratedFDeriv ℝ r (chartGramOnE (G n t) α i j) y‖ ≤ C) ∧
    (∀ i j : Fin (Module.finrank ℝ ThreeSpace), ∀ t ∈ Icc a b, ∀ y ∈ K,
      |chartInvGramOnE (G n t) α i j y| ≤ C) ∧
    (∀ r ≤ 1, ∀ i j k : Fin (Module.finrank ℝ ThreeSpace), ∀ t ∈ Icc a b, ∀ y ∈ K,
      ‖iteratedFDeriv ℝ r (chartChristoffel (G n t) α i j k) y‖ ≤ C) ∧
    (∀ i j : Fin (Module.finrank ℝ ThreeSpace), ∀ t ∈ Icc a b, ∀ y ∈ K,
      |chartRicciTensor (G n t) α i j y| ≤ C) ∧
    (∀ i j : Fin (Module.finrank ℝ ThreeSpace), ∀ s ∈ Icc a b, ∀ t ∈ Icc a b, ∀ y ∈ K,
      |chartGramOnE (G n t) α i j y - chartGramOnE (G n s) α i j y| ≤ C*|t-s|)

theorem halfLine_common_chart_bounds (hD : X.D = ancientTimeInterval)
    (α : P.M) {K : Set ThreeSpace} (hK : IsCompact K)
    (hKt : K ⊆ (extChartAt I3 α).target) {a b : ℝ} (hab : a < b) (hb : b < 0) :
    CommonChartBounds (fun n => gSeqExt Phi R bf hsrc htgt (co.φ n)) α K a b := by
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hcarrier : X.D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hwin : Icc a b ⊆ X.D.regular := fun t ht => hreg (lt_of_le_of_lt ht.2 hb)
  have hg := co.metricSmooth Phi hcarrier hreg
  obtain ⟨m,hm⟩ := exists_nat_ge (-a)
  have hconv : ∀ K' : Set P.M, IsCompact K' → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ Icc a b,
        metricDerivNormSupOn K' r (gSeqExt Phi R bf hsrc htgt (co.φ n) t) (co.gInf t) R < ε := by
    intro K' hK' r ε hε
    obtain ⟨N,hN⟩ := (co.convergenceOn m).convergence K' hK' r ε hε
    exact ⟨N,fun n hn t ht => hN n hn t ⟨by linarith [ht.1], by linarith [ht.2]⟩⟩
  let G := fun n => gSeqExt Phi R bf hsrc htgt (co.φ n)
  obtain ⟨A,hA,hAj⟩ := eventually_bounded_metric_spatial_jets R G co.gInf hg hwin isCompact_Icc hconv α hK hKt 2
  obtain ⟨B,hB,hBj⟩ := eventually_bounded_inverse_metric_entries R G co.gInf hg hwin isCompact_Icc hconv α hK hKt
  obtain ⟨D,hDpos,hDj⟩ := eventually_bounded_connection_jets R G co.gInf hg hwin isCompact_Icc hconv α hK hKt (uniqueDiffOn_Icc hab) 0
  obtain ⟨E,hE,hEj⟩ := eventually_bounded_connection_jets R G co.gInf hg hwin isCompact_Icc hconv α hK hKt (uniqueDiffOn_Icc hab) 1
  obtain ⟨S,hS,hSj⟩ := eventually_bounded_Ricci_entries R G co.gInf hg hwin isCompact_Icc hconv α hK hKt
  let Kc := (extChartAt I3 α).symm '' K
  have hKc : IsCompact Kc := hK.image_of_continuousOn ((continuousOn_extChartAt_symm (I := I3) α).mono hKt)
  obtain ⟨N,hN⟩ := bf.grow_cover Kc hKc
  have hgr : ∀ᶠ n in atTop, Kc ⊆ bf.grow (co.φ n) :=
    co.strictMono.tendsto_atTop.eventually (eventually_atTop.mpr ⟨N,hN⟩)
  refine ⟨A+B+D+E+2*S+1, by positivity, ?_⟩
  filter_upwards [hAj,hBj,hDj,hEj,hSj,hgr] with n hnA hnB hnD hnE hnS hnG
  refine ⟨?_,?_,?_,?_,?_⟩
  · intro r hr i j t ht y hy
    exact (hnA r hr i j t ht y hy).trans (by linarith)
  · intro i j t ht y hy
    exact (hnB i j t ht y hy).trans (by linarith)
  · intro r hr i j k t ht y hy
    rcases Nat.le_one_iff_eq_zero_or_eq_one.mp hr with rfl | rfl
    · exact (hnD i j k t ht y hy).trans (by linarith)
    · exact (hnE i j k t ht y hy).trans (by linarith)
  · intro i j t ht y hy
    exact (hnS i j t ht y hy).trans (by linarith)
  · intro i j s hs t ht y hy
    exact (extended_chartGram_time_bound Phi R bf hsrc htgt (co.φ n) hwin α y (hKt hy)
      (hnG ⟨y,hy,rfl⟩) (fun t ht i j => hnS i j t ht y hy) hs ht i j).trans
      (mul_le_mul_of_nonneg_right (by linarith) (abs_nonneg _))

end BryantVerification.Symmetry
