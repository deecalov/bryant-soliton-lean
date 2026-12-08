import BryantSymmetry.EnergyWeakChartSystem

/-! The explicit covariant divergence-form chart PDE.  The derivative arrays
below are the genuine weak partials of the local W1,2 representative. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators RealInnerProductSpace InnerProductSpace

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 900000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "Base" => Model 3
local notation "Dim" => Module.finrank ℝ Base
local notation "Euc" => EuclideanSpace ℝ (Fin Dim)
private local instance : NeZero Dim := ⟨by simp [Model]⟩

def chartWeakCovariant (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (u : Fin 3 → Euc → ℝ) (p : Fin 3 → Fin Dim → Euc → ℝ) (z : Euc) (i : Fin 3) : Base :=
  fun k => (∑ m : Fin Dim, toEuclidean (localModelBasis i) m * p k m z) +
    localConnectionForm g α ((toEuclidean (E := Base)).symm z) (localModelBasis i) (fun l => u l z) k

def chartWeakEnergyDensity (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (ψ : Euc → Base)
    (u : Fin 3 → Euc → ℝ) (p : Fin 3 → Fin Dim → Euc → ℝ) (z : Euc) : ℝ :=
  chartEnergyWeight g f α z * localEnergyForm
    (localMetricMatrix g α ((toEuclidean (E := Base)).symm z))
    (localMetricMatrix g α ((toEuclidean (E := Base)).symm z))⁻¹
    (chartWeakCovariant g α u p z) (chartTestCovariant g α ψ z)

omit [T2Space M] [SigmaCompactSpace M] in
theorem chartWeakEnergyDensity_eq_integrand (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (ψ : Euc → Base)
    (u : Fin 3 → Euc → ℝ) (p : Fin 3 → Fin Dim → Euc → ℝ) (z : Euc) :
    chartWeakEnergyDensity g f α ψ u p z = chartEnergyIntegrand g f α ψ u p z := by
  unfold chartWeakEnergyDensity
  rw [localEnergyForm_flux]
  change (∑ i : Fin 3, ∑ k : Fin 3,
    ((∑ m : Fin Dim, toEuclidean (localModelBasis i) m * p k m z) +
      localConnectionForm g α ((toEuclidean (E := Base)).symm z) (localModelBasis i) (fun l => u l z) k) *
        chartEnergySlope g f α ψ i k z) = _
  exact energy_jet_slope_collect _ _ _ _

omit [SigmaCompactSpace M] in
theorem chartWeakEnergyDensity_integrable (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω)
    (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ)
    (u : Fin 3 → Euc → ℝ) (p : Fin 3 → Fin Dim → Euc → ℝ)
    (hu : ∀ k, MemLp (u k) 2 (volume.restrict Ω))
    (hp : ∀ k m, MemLp (p k m) 2 (volume.restrict Ω)) :
    Integrable (chartWeakEnergyDensity g f α ψ u p) (volume.restrict Ω) := by
  have he : chartWeakEnergyDensity g f α ψ u p = chartEnergyIntegrand g f α ψ u p :=
    funext (chartWeakEnergyDensity_eq_integrand g f α ψ u p)
  rw [he]
  exact (integrable_finsetSum _ fun k _ => MemLp.integrable_mul (hu k)
    (chart_smooth_memLp α hΩ hc hs (chartEnergyValueCoeff_smooth g f α hψ k))).add
    (integrable_finsetSum _ fun k _ => integrable_finsetSum _ fun m _ => MemLp.integrable_mul (hp k m)
      (chart_smooth_memLp α hΩ hc hs (chartEnergyDerivCoeff_smooth g f α hψ k m)))

omit [SigmaCompactSpace M] in
theorem chartEnergyPairing_eq_covariant_integral (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω)
    (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ)
    (u : Fin 3 → Euc → ℝ) (p : Fin 3 → Fin Dim → Euc → ℝ)
    (hu : ∀ k, MemLp (u k) 2 (volume.restrict Ω))
    (hp : ∀ k m, MemLp (p k m) 2 (volume.restrict Ω)) :
    chartEnergyPairing g f α Ω ψ u p = ∫ z in Ω, chartWeakEnergyDensity g f α ψ u p z := by
  simp_rw [chartWeakEnergyDensity_eq_integrand]
  symm
  have hv (k : Fin 3) : Integrable (fun z => u k z * chartEnergyValueCoeff g f α ψ k z)
      (volume.restrict Ω) := MemLp.integrable_mul (hu k)
    (chart_smooth_memLp α hΩ hc hs (chartEnergyValueCoeff_smooth g f α hψ k))
  have hd (k : Fin 3) (m : Fin Dim) : Integrable (fun z => p k m z * chartEnergyDerivCoeff g f α ψ k m z)
      (volume.restrict Ω) := MemLp.integrable_mul (hp k m)
    (chart_smooth_memLp α hΩ hc hs (chartEnergyDerivCoeff_smooth g f α hψ k m))
  change (∫ z in Ω, (∑ k : Fin 3, _) + ∑ k : Fin 3, ∑ m : Fin Dim, _) = _
  rw [integral_add (integrable_finsetSum _ fun k _ => hv k)
    (integrable_finsetSum _ fun k _ => integrable_finsetSum _ fun m _ => hd k m)]
  simp_rw [integral_finsetSum _ fun k _ => hv k]
  rw [integral_finsetSum _ fun k _ => integrable_finsetSum _ fun m _ => hd k m]
  simp_rw [integral_finsetSum _ fun m _ => hd _ m]
  rfl

/-- In coordinates the variational solution satisfies exactly
integral rho g^{ij} g_{ab} (D_i v)^a (D_j psi)^b = the same expression for U,
for every smooth compact vector test psi supported in the coordinate domain. -/
theorem variational_solution_covariant_chart_pde {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (D : Set M) (U : SmoothVectorField M) (V : VectorEnergySpace g f)
    (hV : ∀ φ : VectorEnergyTest g f, tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ D →
      ⟪V, φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (hD : ∀ z ∈ Ω, energyChartPoint α z ∈ D)
    {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) (hψc : HasCompactSupport ψ) (hψΩ : tsupport ψ ⊆ Ω) :
    (∫ z in Ω, chartWeakEnergyDensity g f α ψ (energyChartRepresentative h α hΩ hc hs V)
      (fun k m z => (energyChartRepresentative_witness h α hΩ hc hs V k).weakGrad z m) z) =
    ∫ z in Ω, chartWeakEnergyDensity g f α ψ (energyChartComponent α U)
      (fun k m z => fderiv ℝ (energyChartComponent α U k) z (EuclideanSpace.single m 1)) z := by
  have hu (k : Fin 3) := (energyChartRepresentative_witness h α hΩ hc hs V k).memLp
  have hp (k : Fin 3) (m : Fin Dim) := (energyChartRepresentative_witness h α hΩ hc hs V k).weakGrad_component_memLp m
  have hU (k : Fin 3) := chart_smooth_memLp α hΩ hc hs (energyChartComponent_smooth α U k)
  have hDU (k : Fin 3) (m : Fin Dim) := chart_smooth_memLp α hΩ hc hs
    (((energyChartComponent_smooth α U k).fderiv_of_isOpen
      ((toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α))
      (by rw [ENat.coe_top_add_one])).clm_apply (contDiffOn_const (c := EuclideanSpace.single m 1)))
  rw [← chartEnergyPairing_eq_covariant_integral g f α hΩ hc hs hψ _ _ hu hp,
    ← chartEnergyPairing_eq_covariant_integral g f α hΩ hc hs hψ _ _ hU hDU]
  exact variational_solution_weak_chart_system h D U V hV α hΩ hc hs hD hψ hψc hψΩ

/-- Sublevel Dirichlet energy solutions satisfy this actual weak coordinate PDE,
without an additional local-PDE hypothesis. -/
theorem steady_sublevel_dirichlet_covariant_chart_pde
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) (p : M) (U : SmoothVectorField M) (R : ℝ) :
    ∃ V : DirichletEnergySpace g f {x | shiftedPotential f p x < R},
      ∀ (α : M) (Ω : Set Euc) (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
        (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target),
        (∀ z ∈ Ω, shiftedPotential f p (energyChartPoint α z) < R) →
        ∀ ψ : Euc → Base, ContDiff ℝ ∞ ψ → HasCompactSupport ψ → tsupport ψ ⊆ Ω →
        (∫ z in Ω, chartWeakEnergyDensity g f α ψ
          (energyChartRepresentative h α hΩ hc hs (V : VectorEnergySpace g f))
          (fun k m z => (energyChartRepresentative_witness h α hΩ hc hs (V : VectorEnergySpace g f) k).weakGrad z m) z) =
        ∫ z in Ω, chartWeakEnergyDensity g f α ψ (energyChartComponent α U)
          (fun k m z => fderiv ℝ (energyChartComponent α U k) z (EuclideanSpace.single m 1)) z := by
  obtain ⟨V, hV, _⟩ := steady_sublevel_dirichlet_energy_solution h p U R
  exact ⟨V, fun α Ω hΩ hc hs hD ψ hψ hψc hψΩ =>
    variational_solution_covariant_chart_pde h _ U V hV α hΩ hc hs hD hψ hψc hψΩ⟩

end BryantVerification.VectorTransport
