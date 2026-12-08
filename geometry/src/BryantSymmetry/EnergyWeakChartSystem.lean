import BryantSymmetry.ChartEnergyIntegral
import Mathlib.MeasureTheory.Function.L2Space

/-! The actual local weak coordinate connection system follows from the
variational identity of the completed energy element. -/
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
set_option maxHeartbeats 1000000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "Base" => Model 3
local notation "Dim" => Module.finrank ℝ Base
local notation "Euc" => EuclideanSpace ℝ (Fin Dim)
private local instance : NeZero Dim := ⟨by simp [Model]⟩

def chartEnergyValueLp (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω)
    (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) (k : Fin 3) : Lp ℝ 2 (volume.restrict Ω) :=
  (chart_smooth_memLp α hΩ hc hs (chartEnergyValueCoeff_smooth g f α hψ k)).toLp _

def chartEnergyDerivLp (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω)
    (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) (k : Fin 3) (m : Fin Dim) : Lp ℝ 2 (volume.restrict Ω) :=
  (chart_smooth_memLp α hΩ hc hs (chartEnergyDerivCoeff_smooth g f α hψ k m)).toLp _

def energyChartPairing {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) (V : VectorEnergySpace g f) : ℝ :=
  (∑ k : Fin 3, ⟪energyChartRealization h α hΩ hc hs k none V,
    chartEnergyValueLp g f α hΩ hc hs hψ k⟫_ℝ) +
    ∑ k : Fin 3, ∑ m : Fin Dim, ⟪energyChartRealization h α hΩ hc hs k (some m) V,
      chartEnergyDerivLp g f α hΩ hc hs hψ k m⟫_ℝ

theorem energyChartPairing_continuous {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) :
    Continuous (energyChartPairing h α hΩ hc hs hψ) :=
  (continuous_finsetSum _ fun k _ =>
    (energyChartRealization h α hΩ hc hs k none).continuous.inner continuous_const).add
    (continuous_finsetSum _ fun k _ => continuous_finsetSum _ fun m _ =>
      (energyChartRealization h α hΩ hc hs k (some m)).continuous.inner continuous_const)

/-- The pairing is precisely the explicit coordinate integrals, for any
representatives of the value and partial-derivative classes. -/
theorem energyChartPairing_eq_integrals {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) (V : VectorEnergySpace g f)
    (u : Fin 3 → Euc → ℝ) (p : Fin 3 → Fin Dim → Euc → ℝ)
    (hu : ∀ k, (energyChartRealization h α hΩ hc hs k none V : Euc → ℝ) =ᵐ[volume.restrict Ω] u k)
    (hp : ∀ k m, (energyChartRealization h α hΩ hc hs k (some m) V : Euc → ℝ) =ᵐ[volume.restrict Ω] p k m) :
    energyChartPairing h α hΩ hc hs hψ V = chartEnergyPairing g f α Ω ψ u p := by
  unfold energyChartPairing chartEnergyPairing
  congr 1
  · apply Finset.sum_congr rfl
    intro k _
    rw [L2.inner_def]
    apply integral_congr_ae
    have hF : (chartEnergyValueLp g f α hΩ hc hs hψ k : Euc → ℝ) =ᵐ[volume.restrict Ω]
        chartEnergyValueCoeff g f α ψ k := MemLp.coeFn_toLp _
    filter_upwards [hu k, hF] with z hz hf
    simp only [hz, hf, Real.inner_apply]
  · apply Finset.sum_congr rfl
    intro k _
    apply Finset.sum_congr rfl
    intro m _
    rw [L2.inner_def]
    apply integral_congr_ae
    have hF : (chartEnergyDerivLp g f α hΩ hc hs hψ k m : Euc → ℝ) =ᵐ[volume.restrict Ω]
        chartEnergyDerivCoeff g f α ψ k m := MemLp.coeFn_toLp _
    filter_upwards [hp k m, hF] with z hz hf
    simp only [hz, hf, Real.inner_apply]

def energyChartEnergyTest (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) {ψ : Euc → Base}
    (hψ : ContDiff ℝ ∞ ψ) (hc : HasCompactSupport ψ)
    (hs : tsupport ψ ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) : VectorEnergyTest g f :=
  ⟨energyChartTest α hψ hc hs,
    (energyChartTestSupport_compact α hc hs).of_isClosed_subset (isClosed_tsupport _)
      (energyChartTest_tsupport α hψ hc hs)⟩

/-- A geometric energy pairing remains exactly the explicit chart pairing on
the completion. Both sides are continuous and agree on all smooth tests. -/
theorem energy_inner_eq_chart_pairing {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) (hψc : HasCompactSupport ψ) (hψΩ : tsupport ψ ⊆ Ω)
    (V : VectorEnergySpace g f) :
    ⟪V, (energyChartEnergyTest g f α hψ hψc (hψΩ.trans (subset_closure.trans hs))).toEnergy⟫_ℝ =
      energyChartPairing h α hΩ hc hs hψ V := by
  let Φ := energyChartEnergyTest g f α hψ hψc (hψΩ.trans (subset_closure.trans hs))
  have hd : DenseRange (VectorEnergyTest.toEnergy (g := g) (f := f)) := UniformSpace.Completion.denseRange_coe
  refine hd.induction_on (p := fun X => ⟪X, Φ.toEnergy⟫_ℝ = energyChartPairing h α hΩ hc hs hψ X)
    V (isClosed_eq (continuous_id.inner continuous_const) (energyChartPairing_continuous h α hΩ hc hs hψ)) ?_
  intro W
  rw [VectorEnergyTest.inner_toEnergy]
  have he := energyChartPairing_eq_integrals h α hΩ hc hs hψ W.toEnergy
    (energyChartComponent α W.field)
    (fun k m z => fderiv ℝ (energyChartComponent α W.field k) z (EuclideanSpace.single m 1))
    (fun k => by simpa only [energyChartRealization_test, energyChartJet] using energyChartJetLp_coeFn α hΩ hc hs W k none)
    (fun k m => by simpa only [energyChartRealization_test, energyChartJet] using energyChartJetLp_coeFn α hΩ hc hs W k (some m))
  rw [he]
  exact vectorEnergyPair_chart g f α hΩ hc hs W.field hψ hψc hψΩ

/-- The genuine weak coordinate connection system, derived from the original
variational identity. The right-hand side is the same differential form applied
to the original smooth source field U. -/
theorem variational_solution_weak_chart_system {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (D : Set M) (U : SmoothVectorField M) (V : VectorEnergySpace g f)
    (hV : ∀ φ : VectorEnergyTest g f, tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ D →
      ⟪V, φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (hD : ∀ z ∈ Ω, energyChartPoint α z ∈ D)
    {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) (hψc : HasCompactSupport ψ) (hψΩ : tsupport ψ ⊆ Ω) :
    chartEnergyPairing g f α Ω ψ (energyChartRepresentative h α hΩ hc hs V)
      (fun k m z => (energyChartRepresentative_witness h α hΩ hc hs V k).weakGrad z m) =
    chartEnergyPairing g f α Ω ψ (energyChartComponent α U)
      (fun k m z => fderiv ℝ (energyChartComponent α U k) z (EuclideanSpace.single m 1)) := by
  let Φ := energyChartEnergyTest g f α hψ hψc (hψΩ.trans (subset_closure.trans hs))
  have hΦ : tsupport (Φ.field : ∀ x, TangentSpace (model 3) x) ⊆ D := by
    apply (energyChartTest_tsupport α hψ hψc (hψΩ.trans (subset_closure.trans hs))).trans
    rintro x ⟨z, hz, rfl⟩
    exact hD z (hψΩ hz)
  calc
    _ = energyChartPairing h α hΩ hc hs hψ V :=
      (energyChartPairing_eq_integrals h α hΩ hc hs hψ V _ _ (fun _ => Filter.EventuallyEq.rfl)
        (fun _ _ => Filter.EventuallyEq.rfl)).symm
    _ = ⟪V, Φ.toEnergy⟫_ℝ := (energy_inner_eq_chart_pairing h α hΩ hc hs hψ hψc hψΩ V).symm
    _ = vectorEnergyPair g f U Φ.field := hV Φ hΦ
    _ = _ := vectorEnergyPair_chart g f α hΩ hc hs U hψ hψc hψΩ

/-- Unconditional sublevel existence, now including the actual weak coordinate
system on every relatively compact chart domain inside that sublevel. -/
theorem steady_sublevel_dirichlet_weak_chart_solution
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) (p : M) (U : SmoothVectorField M) (R : ℝ) :
    ∃ V : DirichletEnergySpace g f {x | shiftedPotential f p x < R},
      (∀ φ : VectorEnergyTest g f,
        tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ {x | shiftedPotential f p x < R} →
        ⟪(V : VectorEnergySpace g f), φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field) ∧
      ∀ (α : M) (Ω : Set Euc) (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
        (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target),
        (∀ z ∈ Ω, shiftedPotential f p (energyChartPoint α z) < R) →
        ∀ ψ : Euc → Base, ContDiff ℝ ∞ ψ → HasCompactSupport ψ → tsupport ψ ⊆ Ω →
        chartEnergyPairing g f α Ω ψ (energyChartRepresentative h α hΩ hc hs (V : VectorEnergySpace g f))
          (fun k m z => (energyChartRepresentative_witness h α hΩ hc hs (V : VectorEnergySpace g f) k).weakGrad z m) =
        chartEnergyPairing g f α Ω ψ (energyChartComponent α U)
          (fun k m z => fderiv ℝ (energyChartComponent α U k) z (EuclideanSpace.single m 1)) := by
  obtain ⟨V, hV, _⟩ := steady_sublevel_dirichlet_energy_solution h p U R
  exact ⟨V, hV, fun α Ω hΩ hc hs hD ψ hψ hψc hψΩ =>
    variational_solution_weak_chart_system h _ U V hV α hΩ hc hs hD hψ hψc hψΩ⟩

end BryantVerification.VectorTransport
