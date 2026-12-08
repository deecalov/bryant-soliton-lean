import BryantSymmetry.GeometricFamilyWsix
import BryantSymmetry.HeatFamilyUniformEstimate
import BryantSymmetry.HeatEntryEllipticity
import BryantSymmetry.CGHSourceSmoothness
import BryantSymmetry.LocalizedGeometricSystem

noncomputable section
set_option autoImplicit false
open Bundle Manifold MeasureTheory Set
open scoped Manifold ContDiff
namespace BryantVerification.ParabolicLp
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.VectorTransport
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]

section Family
variable {N : ℕ → Type*} [∀ n, TopologicalSpace (N n)] [∀ n, ChartedSpace (Model 3) (N n)]
  [∀ n, IsManifold (model 3) ∞ (N n)] [∀ n, T2Space (N n)]

/-- Common geometric bounds give one W^{2,1}_6 estimate, even when the
manifolds are the varying CGH source domains. The PDE input is intrinsic;
the complex coordinate equation and the local source membership are proved.
Measurability is derived from the actual joint metric regularity; common
small principal oscillation is still an input in this generic theorem. -/
theorem localized_geometric_vector_family_Wsix
    (g : ∀ n, ℝ → SmoothRiemannianMetric (model 3) (N n))
    {Dtime : RealTimeInterval} (hg : ∀ n, MetricFamilySmoothOn Dtime (g n))
    (U Q : ∀ n, ℝ → SmoothVectorField (N n)) (α : ∀ n, N n)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (hU : ∀ n, ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N n => (⟨p.2,U n p.1 p.2⟩ : TangentBundle (model 3) (N n))))
    (hQ : ∀ n, ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N n => (⟨p.2,Q n p.1 p.2⟩ : TangentBundle (model 3) (N n))))
    (hpde : ∀ n t x, HasDerivAt (fun s => U n s x) (heatVector (g n t) (U n t) x-Q n t x) t)
    {R s A G D S ε : ℝ} (hR : 0 < R) (hR1 : R ≤ 1) (hRs : R < s)
    (hA : 0 < A) (hG : 0 ≤ G) (hD : 0 ≤ D) (hS : 0 ≤ S) (hε : 0 ≤ ε)
    (hy : ∀ n z, z ∈ parabolicCylinder s →
      (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) (α n)).target)
    (hmetric : ∀ n z, z ∈ parabolicCylinder R →
      let t := (shiftedRealCoordinates b τ y₀ z).1
      let y := (shiftedRealCoordinates b τ y₀ z).2
      (∀ i j, |localMetricMatrix (g n t) (α n) y i j| ≤ A) ∧
      (∀ i j, |(localMetricMatrix (g n t) (α n) y)⁻¹ i j| ≤ A) ∧
      ‖localConnectionForm (g n t) (α n) y‖ ≤ G ∧
      (∀ v w : Model 3, ‖(fderiv ℝ (localConnectionForm (g n t) (α n)) y v) w‖ ≤ D*‖v‖*‖w‖) ∧
      ‖localRicciEndomorphism (g n t) (α n) y‖ ≤ S)
    (htime : ∀ z ∈ parabolicCylinder R, (shiftedRealCoordinates b τ y₀ z).1 ∈ Dtime.regular)
    (hosc : ∀ n z, z ∈ parabolicCylinder R → ∀ i j,
      let m := fun z : ST3 => g n (shiftedRealCoordinates b τ y₀ z).1
      let y := fun z : ST3 => (shiftedRealCoordinates b τ y₀ z).2
      |geometricPrincipal m (α n) y z i j-geometricPrincipal m (α n) y 0 i j| ≤ ε)
    (hsmall : heatEllipticConstant (1/(9*A))*ε ≤ 1/2) :
    ∃ C : ℝ, 0 < C ∧ ∀ (amp src : ℕ → ℝ), (∀ n, 0 ≤ amp n) → (∀ n, 0 ≤ src n) →
      (∀ n k z, z ∈ parabolicCylinder R → ‖vectorFamilyEuclidean (U n) (α n) b τ y₀ k z‖ ≤ amp n) →
      (∀ n k z, z ∈ parabolicCylinder R → ‖vectorFamilyEuclidean (Q n) (α n) b τ y₀ k z‖ ≤ src n) →
      ∀ n r, 0 ≤ r → r < R →
        let u := vectorFamilyEuclidean (U n) (α n) b τ y₀
        (R-r)^2*(rawSystemT u (parabolicCylinder r)+rawSystemH b u (parabolicCylinder r))+
          (R-r)*rawSystemG b u (parabolicCylinder r)+heatSystemValueNorm u (parabolicCylinder r) ≤
          C*(amp n+(R-r)^2*src n) := by
  let m := fun n (z : ST3) => g n (shiftedRealCoordinates b τ y₀ z).1
  let y := fun z : ST3 => (shiftedRealCoordinates b τ y₀ z).2
  have hyR (n : ℕ) (z : ST3) (hz : z ∈ parabolicCylinder R) :=
    hy n z (parabolicCylinder_mono hR.le hRs.le hz)
  have hz₀ : (0 : ST3) ∈ parabolicCylinder R := by
    constructor
    · simpa using sq_pos_of_pos hR
    · simpa using hR
  have hell (n : ℕ) (z : ST3) (hz : z ∈ parabolicCylinder R) :=
    heat_ellipticity_of_entries b _ (localMetricMatrix_posDef (m n z) (α n) (hyR n z hz)) hA
      (hmetric n z hz).1 (hmetric n z hz).2.1
  let coeff : ℕ → HeatSystemCoefficients := fun n => localizedGeometricHeatSystemCoefficients b (m n) (α n) y 0
    (ell := 1/(9*A)) (upper := 9*A) (G := G) (D := D) (S := S) (ε := ε) (R := R)
    (by positivity) (by positivity) hG hD hS hε hR hR1 hz₀ (hyR n)
    (fun z hz => (hell n z hz).1) (fun z hz => (hell n z hz).2)
    (fun z hz => (hmetric n z hz).2.2.1) (fun z hz => (hmetric n z hz).2.2.2.1)
    (fun z hz => (hmetric n z hz).2.2.2.2) (by
      intro i j z hz
      exact ((geometric_coefficients_smoothAt (g n) (α n) (metric_smooth_gram_joint _ (hg n) (α n))
        (shiftedRealCoordinates b τ y₀) ((contDiff_const.add (realSpaceTimeCoordinates b).contDiff).contDiffAt)
        (htime z hz) (hyR n z hz)).1 i j).continuousAt.continuousWithinAt)
    (by
      intro i k l z hz
      exact ((geometric_coefficients_smoothAt (g n) (α n) (metric_smooth_gram_joint _ (hg n) (α n))
        (shiftedRealCoordinates b τ y₀) ((contDiff_const.add (realSpaceTimeCoordinates b).contDiff).contDiffAt)
        (htime z hz) (hyR n z hz)).2.1 i k l).continuousAt.continuousWithinAt)
    (by
      intro k l z hz
      exact ((geometric_coefficients_smoothAt (g n) (α n) (metric_smooth_gram_joint _ (hg n) (α n))
        (shiftedRealCoordinates b τ y₀) ((contDiff_const.add (realSpaceTimeCoordinates b).contDiff).contDiffAt)
        (htime z hz) (hyR n z hz)).2.2 k l).continuousAt.continuousWithinAt)
    (hosc n) hsmall
  let u := fun n => vectorFamilyEuclidean (U n) (α n) b τ y₀
  let q : ℕ → Fin 3 → ST3 → ℂ := fun n k z => -vectorFamilyEuclidean (Q n) (α n) b τ y₀ k z
  obtain ⟨C,hC,hBound⟩ := local_vector_family_Wsix coeff u q (fun _ => rfl) hRs
    (fun _ => rfl) (fun _ => rfl) (fun _ => rfl) (fun _ => rfl)
    (fun n => vectorFamilyEuclidean_smoothOn _ (hU n) (α n) b τ y₀ _ (hy n))
    (fun n k => (vectorFamilyEuclidean_smoothOn _ (hQ n) (α n) b τ y₀ _ (hy n) k).neg)
    (by
      intro n k z hz
      have hp := vectorFamily_Euclidean_complex_PDE _ _ _ (hU n) (hpde n) (α n) b τ y₀ k z (hyR n z hz)
      have ha : (coeff n).principal z = geometricPrincipal (m n) (α n) y z := if_pos hz
      have hb : (coeff n).first z = geometricFirst (m n) (α n) y z := if_pos hz
      have hc : (coeff n).zeroth z = geometricZero (m n) (α n) y z := if_pos hz
      simpa only [rawHeatSystemOperator,ha,hb,hc,show (coeff n).frame = b from rfl,u,q,m,y] using hp)
  refine ⟨C,hC,?_⟩
  intro amp src hAmp hSrc hU0 hQ0
  exact hBound amp src hAmp hSrc hU0 (fun n k z hz => by simpa only [q,norm_neg] using hQ0 n k z hz)

end Family
end BryantVerification.ParabolicLp
