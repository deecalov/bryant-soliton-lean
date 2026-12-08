import BryantSymmetry.CGHPrincipalRadius
import BryantSymmetry.CGHChartWindow

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport BryantVerification.ParabolicLp
set_option maxHeartbeats 1400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  cghSupCharted cghSup_isManifold
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
variable {τ₀ : ℝ}
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)

/-- The common analytic inputs are output data, constructed from CGH
convergence. No such certificate is added to the soliton hypotheses. -/
structure CGHCommonCoefficients (τ₀ : ℝ) (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3))) where
  start : ℕ
  outer : ℝ
  radius : ℝ
  A : ℝ
  G : ℝ
  D : ℝ
  S : ℝ
  ε : ℝ
  outer_pos : 0 < outer
  radius_pos : 0 < radius
  radius_le_one : radius ≤ 1
  radius_lt_outer : radius < outer
  A_pos : 0 < A
  G_pos : 0 < G
  D_pos : 0 < D
  S_pos : 0 < S
  ε_pos : 0 < ε
  small : heatEllipticConstant (1/(9*A))*ε ≤ 1/2
  center : ∀ n, SourceDomain Phi (co.φ (start+n))
  center_val : ∀ n, (center n : P.M) = α
  chart : ∀ n z, z ∈ parabolicCylinder outer →
    (shiftedRealCoordinates b τ₀ y₀ z).2 ∈ (extChartAt (model 3) (center n)).target
  time : ∀ z ∈ parabolicCylinder radius, (shiftedRealCoordinates b τ₀ y₀ z).1 ∈ X.D.regular
  bounds : ∀ n z, z ∈ parabolicCylinder radius →
    let c := shiftedRealCoordinates b τ₀ y₀ z
    let g := supMetric (sourceMetric Phi hsrc htgt (co.φ (start+n)) c.1)
    (∀ i j, |localMetricMatrix g (center n) c.2 i j| ≤ A) ∧
    (∀ i j, |(localMetricMatrix g (center n) c.2)⁻¹ i j| ≤ A) ∧
    ‖localConnectionForm g (center n) c.2‖ ≤ G ∧
    (∀ v w : Model 3, ‖(fderiv ℝ (localConnectionForm g (center n)) c.2 v) w‖ ≤ D*‖v‖*‖w‖) ∧
    ‖localRicciEndomorphism g (center n) c.2‖ ≤ S
  oscillation : ∀ n z, z ∈ parabolicCylinder radius → ∀ i j,
    let m := fun z : ST => supMetric (sourceMetric Phi hsrc htgt (co.φ (start+n))
      (shiftedRealCoordinates b τ₀ y₀ z).1)
    let y := fun z : ST => (shiftedRealCoordinates b τ₀ y₀ z).2
    |geometricPrincipal m (center n) y z i j-geometricPrincipal m (center n) y 0 i j| ≤ ε

/-- Actual varying source-domain coefficients have a common ellipticity
bound, lower order bounds and a single automatically small radius. -/
theorem cgh_common_coefficients (hD : X.D = ancientTimeInterval)
    (hτ₀ : τ₀ < 0) (α : P.M) (y₀ : Model 3) (hy₀ : y₀ ∈ (extChartAt (model 3) α).target)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3))) :
    Nonempty (CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) := by
  classical
  obtain ⟨s,hs,_hs1,K,hK,hKt,hwin⟩ := compact_ancient_chart_cylinder hτ₀ α y₀ hy₀ b
  obtain ⟨A,G,D,S,hA,hG,hD',hS,hbound⟩ := cgh_common_geometric_spatial_bounds Phi R bf hsrc htgt co
    hD α hK hKt (a := 2*τ₀) (b := τ₀/2) (by linarith) (by linarith)
  let ε := (1/2)/heatEllipticConstant (1/(9*A))
  have hC := heatEllipticConstant_pos b (show 0 < 1/(9*A) by positivity)
  have hε : 0 < ε := div_pos (by norm_num) hC
  have hsmall : heatEllipticConstant (1/(9*A))*ε ≤ 1/2 :=
    (mul_div_cancel₀ (1/2) hC.ne').le
  obtain ⟨r,hr,hr1,hrs,hosc⟩ := cgh_common_principal_radius Phi R bf hsrc htgt co hD hτ₀ α y₀ hy₀ b hs hK hKt hwin hε
  have hwindow := cgh_eventually_chart_window Phi bf co.φ co.strictMono α hK hKt
  have hev := hwindow.and (hbound.and hosc)
  obtain ⟨N,hN⟩ := eventually_atTop.mp hev
  let hw := fun n => (hN (N+n) (Nat.le_add_right N n)).1
  let centers := fun n => (⟨α,(hw n).choose⟩ : SourceDomain Phi (co.φ (N+n)))
  have hchart (n : ℕ) (z : ST) (hz : z ∈ parabolicCylinder s) :=
    ((hw n).choose_spec (shiftedRealCoordinates b τ₀ y₀ z).2 (hwin z hz).2).1
  have hcore (n : ℕ) (z : ST) (hz : z ∈ parabolicCylinder s) :=
    ((hw n).choose_spec (shiftedRealCoordinates b τ₀ y₀ z).2 (hwin z hz).2).2
  have hsub := parabolicCylinder_mono (V := EuclideanSpace ℝ (Fin 3)) hr.le hrs.le
  have hzero : (0 : ST) ∈ parabolicCylinder r := by
    constructor
    · simpa using sq_pos_of_pos hr
    · simpa using hr
  refine ⟨{
    start := N, outer := s, radius := r, A := A, G := G, D := D, S := S, ε := ε,
    outer_pos := hs, radius_pos := hr, radius_le_one := hr1, radius_lt_outer := hrs,
    A_pos := hA, G_pos := hG, D_pos := hD', S_pos := hS, ε_pos := hε, small := hsmall,
    center := centers, center_val := fun _ => rfl, chart := hchart,
    time := ?_, bounds := ?_, oscillation := ?_ }⟩
  · intro z hz
    rw [hD]
    exact lt_of_le_of_lt (hwin z (hsub hz)).1.2 (by linarith : τ₀/2 < 0)
  · intro n z hz
    have he := cgh_geometric_coefficients_eq Phi R bf hsrc htgt (co.φ (N+n)) (centers n)
      (hchart n z (hsub hz)) (hcore n z (hsub hz)) (shiftedRealCoordinates b τ₀ y₀ z).1
    dsimp only at he ⊢
    rw [he.1,he.2.1,he.2.2.1,he.2.2.2]
    exact (hN (N+n) (Nat.le_add_right N n)).2.1 _ (hwin z (hsub hz)).1 _ (hwin z (hsub hz)).2
  · intro n z hz i j
    have he := cgh_geometric_coefficients_eq Phi R bf hsrc htgt (co.φ (N+n)) (centers n)
      (hchart n z (hsub hz)) (hcore n z (hsub hz)) (shiftedRealCoordinates b τ₀ y₀ z).1
    have he0 := cgh_geometric_coefficients_eq Phi R bf hsrc htgt (co.φ (N+n)) (centers n)
      (hchart n 0 (hsub hzero)) (hcore n 0 (hsub hzero)) (shiftedRealCoordinates b τ₀ y₀ 0).1
    dsimp only [geometricPrincipal] at he he0 ⊢
    rw [he.1,he0.1]
    exact (hN (N+n) (Nat.le_add_right N n)).2.2 z hz i j

end BryantVerification.CGHCoordinates
