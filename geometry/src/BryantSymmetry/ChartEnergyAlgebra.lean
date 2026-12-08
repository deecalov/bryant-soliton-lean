import BryantSymmetry.ChartConnectionCoefficients

/-! Finite-dimensional collection of the chart energy into value and first
partial-derivative pairings. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators Matrix

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 900000
local notation "Base" => Model 3
local notation "Dim" => Module.finrank ℝ Base
local notation "Euc" => EuclideanSpace ℝ (Fin Dim)

theorem energy_euclidean_clm_expand {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    (D : Euc →L[ℝ] F) (v : Euc) : D v = ∑ m, v m • D (EuclideanSpace.single m 1) := by
  have hv : v = ∑ m, v m • EuclideanSpace.single m 1 := by
    ext m
    simp [Pi.single_apply]
  conv_lhs => rw [hv, map_sum]
  simp only [map_smul]

theorem localEnergyForm_flux (ρ : ℝ) (G a : Matrix (Fin 3) (Fin 3) ℝ) (P Q : Fin 3 → Base) :
    ρ * localEnergyForm G a P Q = ∑ i : Fin 3, ∑ k : Fin 3,
      P i k * (ρ * ∑ j : Fin 3, ∑ l : Fin 3, a i j * G k l * Q j l) := by
  unfold localEnergyForm
  simp_rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro k _
  apply Finset.sum_congr rfl
  intro j _
  apply Finset.sum_congr rfl
  intro l _
  ring

theorem energy_jet_slope_collect (u : Base) (p : Fin 3 → Fin Dim → ℝ)
    (Γ : Fin 3 → Base →L[ℝ] Base) (S : Fin 3 → Fin 3 → ℝ) :
    (∑ i : Fin 3, ∑ k : Fin 3,
      ((∑ m : Fin Dim, toEuclidean (localModelBasis i) m * p k m) + Γ i u k) * S i k) =
      (∑ k : Fin 3, u k * (∑ i : Fin 3, ∑ l : Fin 3, S i l * Γ i (localModelBasis k) l)) +
      ∑ k : Fin 3, ∑ m : Fin Dim, p k m * (∑ i : Fin 3, S i k * toEuclidean (localModelBasis i) m) := by
  have hd : (∑ i : Fin 3, ∑ k : Fin 3,
      (∑ m : Fin Dim, toEuclidean (localModelBasis i) m * p k m) * S i k) =
      ∑ k : Fin 3, ∑ m : Fin Dim, p k m * (∑ i : Fin 3, S i k * toEuclidean (localModelBasis i) m) := by
    simp_rw [Finset.sum_mul, Finset.mul_sum]
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro k _
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro m _
    apply Finset.sum_congr rfl
    intro i _
    ring
  have hv : (∑ i : Fin 3, ∑ k : Fin 3, Γ i u k * S i k) =
      ∑ k : Fin 3, u k * (∑ i : Fin 3, ∑ l : Fin 3, S i l * Γ i (localModelBasis k) l) := by
    have hΓ (i k : Fin 3) : Γ i u k = ∑ l : Fin 3, u l * Γ i (localModelBasis l) k := by
      rw [local_clm_basis_expand (Γ i) u]
      simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul]
    simp_rw [hΓ, Finset.sum_mul, Finset.mul_sum]
    calc
      _ = ∑ i : Fin 3, ∑ l : Fin 3, ∑ k : Fin 3, (u l * Γ i (localModelBasis l) k) * S i k := by
        apply Finset.sum_congr rfl
        intro i _
        rw [Finset.sum_comm]
      _ = ∑ l : Fin 3, ∑ i : Fin 3, ∑ k : Fin 3, (u l * Γ i (localModelBasis l) k) * S i k :=
        Finset.sum_comm
      _ = _ := by
        apply Finset.sum_congr rfl
        intro l _
        apply Finset.sum_congr rfl
        intro i _
        apply Finset.sum_congr rfl
        intro k _
        ring
  simp_rw [add_mul, Finset.sum_add_distrib]
  rw [hd, hv, add_comm]

variable {M : Type*} [TopologicalSpace M] [ChartedSpace Base M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : NeZero Dim := ⟨by simp [Model]⟩

omit [T2Space M] in
theorem localEnergyJet_euclidean (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (W : SmoothVectorField M) {z : Euc}
    (hz : z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) (i k : Fin 3) :
    localEnergyJet g α W ((toEuclidean (E := Base)).symm z) i k =
      (∑ m : Fin Dim, toEuclidean (localModelBasis i) m *
        fderiv ℝ (energyChartComponent α W k) z (EuclideanSpace.single m 1)) +
      localConnectionForm g α ((toEuclidean (E := Base)).symm z) (localModelBasis i)
        (localVectorCoordinates α W ((toEuclidean (E := Base)).symm z)) k := by
  have hh := energyChartComponent_fderiv α W k hz (toEuclidean (localModelBasis i))
  rw [ContinuousLinearEquiv.symm_apply_apply] at hh
  have he := energy_euclidean_clm_expand (fderiv ℝ (energyChartComponent α W k) z)
    (toEuclidean (localModelBasis i))
  simp only [smul_eq_mul] at he
  simp only [localEnergyJet, Pi.add_apply]
  rw [← hh, he]

theorem chartTestCovariant_eq_localJet (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) (hc : HasCompactSupport ψ)
    (hs : tsupport ψ ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    {z : Euc} (hz : z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) (i : Fin 3) :
    localEnergyJet g α (energyChartTest α hψ hc hs) ((toEuclidean (E := Base)).symm z) i =
      chartTestCovariant g α ψ z i := by
  let Φ := energyChartTest α hψ hc hs
  have hO : IsOpen (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
    (toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α)
  have hval : localVectorCoordinates α Φ ((toEuclidean (E := Base)).symm z) = ψ z := by
    ext k
    exact energyChartTest_coordinates α hψ hc hs hz k
  ext k
  have he : energyChartComponent α Φ k =ᶠ[𝓝 z] fun w => ψ w k := by
    filter_upwards [hO.mem_nhds hz] with w hw
    exact energyChartTest_coordinates α hψ hc hs hw k
  have hd := energyChartComponent_fderiv α Φ k hz (toEuclidean (localModelBasis i))
  rw [ContinuousLinearEquiv.symm_apply_apply, he.fderiv_eq, fderiv_apply
    (hψ.differentiable (by simp) z) k] at hd
  simp only [localEnergyJet, chartTestCovariant, Pi.add_apply]
  rw [← hd, hval]
  rfl

def chartEnergyIntegrand (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (ψ : Euc → Base)
    (u : Fin 3 → Euc → ℝ) (p : Fin 3 → Fin Dim → Euc → ℝ) (z : Euc) : ℝ :=
  (∑ k : Fin 3, u k z * chartEnergyValueCoeff g f α ψ k z) +
    ∑ k : Fin 3, ∑ m : Fin Dim, p k m z * chartEnergyDerivCoeff g f α ψ k m z

theorem vectorEnergyDensity_test_integrand (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (W : SmoothVectorField M)
    {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) (hc : HasCompactSupport ψ)
    (hs : tsupport ψ ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    {z : Euc} (hz : z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    chartEnergyWeight g f α z * vectorEnergyDensity g W (energyChartTest α hψ hc hs) (energyChartPoint α z) =
      chartEnergyIntegrand g f α ψ (energyChartComponent α W)
        (fun k m z => fderiv ℝ (energyChartComponent α W k) z (EuclideanSpace.single m 1)) z := by
  have hy : (toEuclidean (E := Base)).symm z ∈ (extChartAt (model 3) α).target := by
    obtain ⟨y, hy, rfl⟩ := hz
    simpa using hy
  change chartEnergyWeight g f α z * vectorEnergyDensity g W (energyChartTest α hψ hc hs)
    ((extChartAt (model 3) α).symm ((toEuclidean (E := Base)).symm z)) = _
  rw [vectorEnergyDensity_coordinates g α W (energyChartTest α hψ hc hs) hy]
  have hj : localEnergyJet g α (energyChartTest α hψ hc hs) ((toEuclidean (E := Base)).symm z) =
      chartTestCovariant g α ψ z := funext (chartTestCovariant_eq_localJet g α hψ hc hs hz)
  rw [hj, localEnergyForm_flux]
  change (∑ i : Fin 3, ∑ k : Fin 3, localEnergyJet g α W ((toEuclidean (E := Base)).symm z) i k *
    chartEnergySlope g f α ψ i k z) = _
  simp_rw [localEnergyJet_euclidean g α W hz]
  exact energy_jet_slope_collect _ _ _ _

end BryantVerification.VectorTransport
