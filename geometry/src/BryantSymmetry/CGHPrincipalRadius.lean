import BryantSymmetry.CGHSourceSmoothness
import BryantSymmetry.StandardPrincipalConvergence
import BryantSymmetry.CompactChartCylinder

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
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport BryantVerification.ParabolicLp
set_option maxHeartbeats 800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] cghSupCharted cghSup_isManifold
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
variable {τ₀ : ℝ}
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)

theorem cgh_standard_principal_converges (hD : X.D = ancientTimeInterval)
    (α : P.M) {K : Set (Model 3)} (hK : IsCompact K)
    (hKt : K ⊆ (extChartAt (model 3) α).target) {a b : ℝ} (hb : b < 0) :
    ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ Icc a b, ∀ y ∈ K, ∀ i j,
      |(localMetricMatrix (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ n) t)) α y)⁻¹ i j-
        (localMetricMatrix (supMetric (co.gInf t)) α y)⁻¹ i j| ≤ ε := by
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hcarrier : X.D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hwin : Icc a b ⊆ X.D.regular := fun _ ht => hreg (lt_of_le_of_lt ht.2 hb)
  have hg := co.metricSmooth Phi hcarrier hreg
  obtain ⟨m,hm⟩ := exists_nat_ge (-a)
  have hconv : ∀ K' : Set P.M, IsCompact K' → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ Icc a b,
        metricDerivNormSupOn K' r (gSeqExt Phi R bf hsrc htgt (co.φ n) t) (co.gInf t) R < ε := by
    intro K' hK' r ε hε
    obtain ⟨N,hN⟩ := (co.convergenceOn m).convergence K' hK' r ε hε
    exact ⟨N,fun n hn t ht => hN n hn t ⟨by linarith [ht.1],by linarith [ht.2]⟩⟩
  intro ε hε
  exact standard_principal_converges (supMetric R) _ _ (supMetric_smooth _ hg) hwin
    isCompact_Icc (supMetric_uniform_convergence R _ _ _ hconv) α hK hKt hε

/-- One actual small radius follows from CGH convergence; its smallness is
not an extra hypothesis on the geometric sequence. -/
theorem cgh_common_principal_radius (hD : X.D = ancientTimeInterval) (hτ₀ : τ₀ < 0)
    (α : P.M) (y₀ : Model 3) (hy₀ : y₀ ∈ (extChartAt (model 3) α).target)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    {s : ℝ} (hs : 0 < s) {K : Set (Model 3)} (hK : IsCompact K)
    (hKt : K ⊆ (extChartAt (model 3) α).target)
    (hwin : ∀ z ∈ parabolicCylinder s,
      (shiftedRealCoordinates b τ₀ y₀ z).1 ∈ Icc (2*τ₀) (τ₀/2) ∧
      (shiftedRealCoordinates b τ₀ y₀ z).2 ∈ K) {ε : ℝ} (hε : 0 < ε) :
    ∃ r : ℝ, 0 < r ∧ r ≤ 1 ∧ r < s ∧ ∀ᶠ n in atTop,
      ∀ z ∈ parabolicCylinder r, ∀ i j,
        let m := fun z : ST => supMetric (gSeqExt Phi R bf hsrc htgt (co.φ n)
          (shiftedRealCoordinates b τ₀ y₀ z).1)
        let y := fun z : ST => (shiftedRealCoordinates b τ₀ y₀ z).2
        |geometricPrincipal m α y z i j-geometricPrincipal m α y 0 i j| ≤ ε := by
  let c := shiftedRealCoordinates b τ₀ y₀
  let a := fun n z => (localMetricMatrix (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ n) (c z).1)) α (c z).2)⁻¹
  let aInf := fun z => (localMetricMatrix (supMetric (co.gInf (c z).1)) α (c z).2)⁻¹
  have hc : ContDiff ℝ ∞ c := contDiff_const.add (realSpaceTimeCoordinates b).contDiff
  have hc0 : c 0 = (τ₀,y₀) := by simp [c,shiftedRealCoordinates]
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hcarrier : X.D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hgram := metric_smooth_gram_joint _ (supMetric_smooth _ (co.metricSmooth Phi hcarrier hreg)) α
  have hlim (i j : Fin 3) : ContinuousAt (fun z => aInf z i j) 0 := by
    have ht : (c 0).1 ∈ X.D.regular := by rw [hc0]; exact hreg hτ₀
    have hy : (c 0).2 ∈ (extChartAt (model 3) α).target := by simpa only [hc0] using hy₀
    exact ((inverseMetric_joint_smooth _ α hgram ht hy i j).comp 0 hc.contDiffAt).continuousAt
  have hconv (δ : ℝ) (hδ : 0 < δ) : ∀ᶠ n in atTop,
      ∀ z ∈ parabolicCylinder s, ∀ i j, |a n z i j-aInf z i j| ≤ δ := by
    filter_upwards [cgh_standard_principal_converges Phi R bf hsrc htgt co hD α hK hKt
      (a := 2*τ₀) (b := τ₀/2) (by linarith) δ hδ] with n hn
    exact fun z hz i j => hn (c z).1 (hwin z hz).1 (c z).2 (hwin z hz).2 i j
  exact eventually_common_principal_oscillation a aInf hs hε hlim hconv

end BryantVerification.CGHCoordinates
