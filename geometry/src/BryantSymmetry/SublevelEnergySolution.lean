import BryantSymmetry.DirichletEnergyProjection

/-! The variational Dirichlet solution for P V = P U on a potential sublevel.
The solution here is an element of the actual completed energy space, with
interior-supported smooth approximants; no pointwise representative is asserted. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators RealInnerProductSpace InnerProductSpace

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1200000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "dvol" g => riemannianVolumeMeasure (I := model 3) (M := M) g

omit [T2Space M] [SigmaCompactSpace M] in
/-- A compactly supported energy test with the germ of U on a smaller closed sublevel. -/
theorem compact_sublevel_energy_data (g : SmoothRiemannianMetric (model 3) M)
    (f u : C^∞⟮model 3, M; ℝ⟯) {R T : ℝ} (hRT : R < T)
    (hT : IsCompact {x : M | u x ≤ T}) (U : SmoothVectorField M) :
    ∃ Uc : VectorEnergyTest g f, ∀ x, u x ≤ R → ∀ᶠ y in 𝓝 x, Uc.field y = U y := by
  obtain ⟨χ, hχ, hχ1, -⟩ := exists_smooth_sublevel_cutoff u hRT
  have hχcs : HasCompactSupport (χ : M → ℝ) :=
    hT.of_isClosed_subset (isClosed_tsupport _) (fun x hx =>
      show u x ≤ T from (hχ hx).le)
  let Uc : SmoothVectorField M := ⟨fun x => χ x • U x,
    χ.contMDiff.smul_section U.contMDiff⟩
  have hUc : HasCompactSupport (Uc : ∀ x, TangentSpace (model 3) x) := hχcs.smul_right
  refine ⟨⟨Uc, hUc⟩, ?_⟩
  intro x hx
  filter_upwards [hχ1 x hx] with y hy
  change χ y • U y = U y
  rw [hy, one_smul]

omit [T2Space M] [SigmaCompactSpace M] in
theorem covariant_zero_off_tsupport (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) {x : M} (hx : x ∉ tsupport (W : ∀ y, TangentSpace (model 3) y)) :
    (LeviCivita g) W x = 0 := by
  have he : ∀ᶠ y in 𝓝 x, W y = (0 : TangentSpace (model 3) y) :=
    notMem_tsupport_iff_eventuallyEq.mp hx
  have hc := (LeviCivita g).isCovariantDerivativeOnUniv.congr_of_eventuallyEq
    W.mdifferentiableAt
    (mdifferentiableAt_zeroSection (𝕜 := ℝ) (F := Model 3) (E := TangentSpace (model 3))
      (IB := model 3)) Filter.univ_mem he
  have hz := congrArg (fun φ => φ x) (LeviCivita g).zero
  change (LeviCivita g) (fun y : M => (0 : TangentSpace (model 3) y)) x = 0 at hz
  exact hc.trans hz

theorem vectorEnergyPair_eq_of_sublevel_germ (g : SmoothRiemannianMetric (model 3) M)
    (f u : C^∞⟮model 3, M; ℝ⟯) (R : ℝ) (U V φ : SmoothVectorField M)
    (he : ∀ x, u x ≤ R → ∀ᶠ y in 𝓝 x, U y = V y)
    (hφ : tsupport (φ : ∀ x, TangentSpace (model 3) x) ⊆ {x | u x < R}) :
    vectorEnergyPair g f U φ = vectorEnergyPair g f V φ := by
  apply integral_congr_ae
  refine Eventually.of_forall fun x => ?_
  change vectorEnergyDensity g U φ x * Real.exp (-f x) =
    vectorEnergyDensity g V φ x * Real.exp (-f x)
  by_cases hx : u x ≤ R
  · have hc := (LeviCivita g).isCovariantDerivativeOnUniv.congr_of_eventuallyEq
      (U.mdifferentiableAt (x := x)) (V.mdifferentiableAt (x := x)) Filter.univ_mem (he x hx)
    simp only [vectorEnergyDensity, hc]
  · have hnot : x ∉ tsupport (φ : ∀ y, TangentSpace (model 3) y) :=
      fun hx' => hx (hφ hx').le
    simp only [vectorEnergyDensity, covariant_zero_off_tsupport g φ hnot,
      zero_apply, map_zero, Finset.sum_const_zero]

/-- Genuine variational solvability on an open sublevel with compact closure. -/
theorem sublevel_dirichlet_energy_solution (g : SmoothRiemannianMetric (model 3) M)
    (f u : C^∞⟮model 3, M; ℝ⟯) {R T : ℝ} (hRT : R < T)
    (hT : IsCompact {x : M | u x ≤ T}) (U : SmoothVectorField M) :
    ∃ V : DirichletEnergySpace g f {x | u x < R},
      (∀ φ : VectorEnergyTest g f,
        tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ {x | u x < R} →
        ⟪(V : VectorEnergySpace g f), φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field) ∧
      ∃ W : ℕ → VectorEnergyTest g f,
        (∀ n, tsupport ((W n).field : ∀ x, TangentSpace (model 3) x) ⊆ {x | u x < R}) ∧
        Tendsto (fun n => (W n).toEnergy) atTop (𝓝 (V : VectorEnergySpace g f)) := by
  obtain ⟨Uc, hUc⟩ := compact_sublevel_energy_data g f u hRT hT U
  let V := dirichletEnergySolution g f {x | u x < R} Uc
  refine ⟨V, ?_, dirichletEnergy_approximants g f _ V⟩
  intro φ hφ
  rw [dirichletEnergySolution_weak g f _ Uc φ hφ]
  exact vectorEnergyPair_eq_of_sublevel_germ g f u R Uc.field U φ.field hUc hφ

/-- The physical weighted L2 mass of an energy test. -/
def vectorWeightedMassSq (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) : ℝ :=
  ∫ x, g.inner x (W x) (W x) * Real.exp (-f x) ∂(dvol g)

theorem vectorWeightedMassSq_nonneg (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) : 0 ≤ vectorWeightedMassSq g f W :=
  integral_nonneg fun x => mul_nonneg (metric_inner_self_nonneg g x _) (Real.exp_pos _).le

/-- The intrinsic weighted L2 mass is controlled by the norm of an actual energy test. -/
theorem steady_energy_test_mass_bound {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ) :
    ∃ C : ℝ, 0 < C ∧ ∀ W : VectorEnergyTest g f,
      C * vectorWeightedMassSq g f W.field ≤ 4 * ‖W‖ ^ 2 := by
  obtain ⟨C, hC, hbound⟩ := steady_weighted_vector_coercivity h
  refine ⟨C, hC, fun W => ?_⟩
  rw [VectorEnergyTest.norm_sq]
  exact hbound W.field W.compactSupport

/-- On the soliton, convergence in the energy space gives a Cauchy sequence
in the physical weighted L2 mass, uniformly over the chosen sublevel. -/
theorem steady_energy_approximants_mass_cauchy {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (W : ℕ → VectorEnergyTest g f) (V : VectorEnergySpace g f)
    (hW : Tendsto (fun n => (W n).toEnergy) atTop (𝓝 V)) :
    ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ m ≥ N, ∀ n ≥ N,
      vectorWeightedMassSq g f ((W m).field - (W n).field) < ε := by
  obtain ⟨C, hC, hbound⟩ := steady_energy_test_mass_bound h
  intro ε hε
  let δ := min 1 (ε * C / 4)
  have hδ : 0 < δ := lt_min zero_lt_one (by positivity)
  obtain ⟨N, hN⟩ := Metric.cauchySeq_iff.mp hW.cauchySeq δ hδ
  refine ⟨N, fun m hm n hn => ?_⟩
  have hd := hN m hm n hn
  rw [dist_eq_norm, ← map_sub, VectorEnergyTest.norm_toEnergy] at hd
  have he : ‖W m - W n‖ ^ 2 ≤ ‖W m - W n‖ := by
    have h1 : ‖W m - W n‖ < 1 := hd.trans_le (min_le_left _ _)
    nlinarith [norm_nonneg (W m - W n)]
  have he' : ‖W m - W n‖ < ε * C / 4 := hd.trans_le (min_le_right _ _)
  have hb := hbound (W m - W n)
  change C * vectorWeightedMassSq g f ((W m).field - (W n).field) ≤ 4 * ‖W m - W n‖ ^ 2 at hb
  nlinarith

/-- Unconditional variational Dirichlet existence on every soliton sublevel,
including the physical weighted L2 Cauchy property of its smooth approximants.
The subsequent chart realization and boundary comparison are separate steps. -/
theorem steady_sublevel_dirichlet_energy_solution
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) (p : M) (U : SmoothVectorField M) (R : ℝ) :
    ∃ V : DirichletEnergySpace g f {x | shiftedPotential f p x < R},
      (∀ φ : VectorEnergyTest g f,
        tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ {x | shiftedPotential f p x < R} →
        ⟪(V : VectorEnergySpace g f), φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field) ∧
      ∃ W : ℕ → VectorEnergyTest g f,
        (∀ n, tsupport ((W n).field : ∀ x, TangentSpace (model 3) x) ⊆
          {x | shiftedPotential f p x < R}) ∧
        Tendsto (fun n => (W n).toEnergy) atTop (𝓝 (V : VectorEnergySpace g f)) ∧
        ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ m ≥ N, ∀ n ≥ N,
          vectorWeightedMassSq g f ((W m).field - (W n).field) < ε := by
  obtain ⟨V, hweak, W, hsupport, hconv⟩ := sublevel_dirichlet_energy_solution g f
    (shiftedPotential f p) (T := R + 1) (by linarith)
    (shiftedPotential_sublevel_compact h p (R + 1)) U
  exact ⟨V, hweak, W, hsupport, hconv, steady_energy_approximants_mass_cauchy h W V hconv⟩

end BryantVerification.VectorTransport
