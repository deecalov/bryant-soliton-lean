import BryantSymmetry.LocalMassConvergence
import Mathlib.Geometry.Manifold.BumpFunction

/-! The smooth section of a variational solution on its open domain.

For an energy element `V` satisfying the variational identity on an open set `D`, and a fixed
sequence of compactly supported smooth fields converging to `V` in energy, every point of `D`
has a neighbourhood `O` and a globally smooth field `S` with the drift equation
`P S = P U` on `O` and with `∫ η |W_n - S|² exp(-f) → 0` for all continuous `η ≥ 0` with
compact support in `O` (`variational_solution_local_field`). Two smooth fields which are such
local limits in weighted mass of the same sequence on an open set coincide there
(`smooth_fields_agree_of_mass_limit`), so the local fields are the germs of one section,
smooth on `D`, which satisfies the drift equation pointwise
(`variational_solution_smooth_section`). -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators Matrix ENNReal RealInnerProductSpace
  InnerProductSpace

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.Analysis.Sobolev.Euclidean DeGiorgi
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1000000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "Base" => Model 3
local notation "Dim" => Module.finrank ℝ Base
local notation "Euc" => EuclideanSpace ℝ (Fin Dim)
local notation "dvol" g => riemannianVolumeMeasure (I := model 3) (M := M) g
private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance : NeZero Dim := ⟨by simp [Model]⟩

omit [T2Space M] [SigmaCompactSpace M] in
/-- The squared distance of two vectors is controlled by their squared distances to a third. -/
theorem metric_sub_sq_le (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (a b c : TangentSpace (model 3) x) :
    g.inner x (a - b) (a - b) ≤ 2 * g.inner x (c - a) (c - a) + 2 * g.inner x (c - b) (c - b) := by
  have e1 : g.inner x ((c - b) - (c - a)) ((c - b) - (c - a)) =
      g.inner x (c - b) (c - b) - 2 * g.inner x (c - a) (c - b) + g.inner x (c - a) (c - a) := by
    simp only [map_sub (g.inner x) (c - b) (c - a), sub_apply,
      map_sub (g.inner x (c - b)) (c - b) (c - a), map_sub (g.inner x (c - a)) (c - b) (c - a)]
    rw [g.symm x (c - b) (c - a)]
    ring
  have e2 : g.inner x ((c - a) + (c - b)) ((c - a) + (c - b)) =
      g.inner x (c - a) (c - a) + 2 * g.inner x (c - a) (c - b) + g.inner x (c - b) (c - b) := by
    simp only [map_add (g.inner x) (c - a) (c - b), add_apply,
      map_add (g.inner x (c - a)) (c - a) (c - b), map_add (g.inner x (c - b)) (c - a) (c - b)]
    rw [g.symm x (c - b) (c - a)]
    ring
  have h0 := metric_inner_self_nonneg g x ((c - a) + (c - b))
  have hab : a - b = (c - b) - (c - a) := by abel
  rw [hab, e1]
  linarith

/-- **The local field at a point of the domain of the variational identity.** -/
theorem variational_solution_local_field {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ) {D : Set M}
    (hD : IsOpen D) (U : SmoothVectorField M) (V : VectorEnergySpace g f)
    (hV : ∀ φ : VectorEnergyTest g f, tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ D →
      ⟪V, φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field)
    (Wseq : ℕ → VectorEnergyTest g f) (hW : Tendsto (fun n => (Wseq n).toEnergy) atTop (𝓝 V))
    {x₀ : M} (hx₀ : x₀ ∈ D) :
    ∃ (S : SmoothVectorField M) (O : Set M), IsOpen O ∧ x₀ ∈ O ∧ O ⊆ D ∧
      (∀ x ∈ O, vectorDrift g f S x = vectorDrift g f U x) ∧
      ∀ η : M → ℝ, Continuous η → HasCompactSupport η → (∀ x, 0 ≤ η x) → tsupport η ⊆ O →
        Tendsto (fun n => ∫ x, η x * g.inner x (((Wseq n).field - S) x)
          (((Wseq n).field - S) x) * Real.exp (-f x) ∂(dvol g)) atTop (𝓝 0) := by
  have hOt : IsOpen (toEuclidean (E := Base) '' (extChartAt (model 3) x₀).target) :=
    (toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) x₀)
  have hcp : ContinuousOn (energyChartPoint x₀)
      (toEuclidean (E := Base) '' (extChartAt (model 3) x₀).target) := by
    apply (continuousOn_extChartAt_symm (I := model 3) x₀).comp
      (toEuclidean (E := Base)).symm.continuous.continuousOn
    intro z hz
    obtain ⟨y, hy, rfl⟩ := hz
    simpa using hy
  have hx₀s : x₀ ∈ (extChartAt (model 3) x₀).source := mem_extChartAt_source (I := model 3) x₀
  have hz₀t : toEuclidean ((extChartAt (model 3) x₀) x₀) ∈
      toEuclidean (E := Base) '' (extChartAt (model 3) x₀).target :=
    ⟨_, (extChartAt (model 3) x₀).map_source hx₀s, rfl⟩
  have hcp₀ : energyChartPoint x₀ (toEuclidean ((extChartAt (model 3) x₀) x₀)) = x₀ := by
    simp only [energyChartPoint, ContinuousLinearEquiv.symm_apply_apply]
    exact (extChartAt (model 3) x₀).left_inv hx₀s
  -- a coordinate ball whose closure lies in the chart and is mapped into the domain
  obtain ⟨R, hR, hball⟩ := Metric.isOpen_iff.mp (hcp.isOpen_inter_preimage hOt hD)
    (toEuclidean ((extChartAt (model 3) x₀) x₀)) ⟨hz₀t, by
      show energyChartPoint x₀ _ ∈ D
      rw [hcp₀]
      exact hx₀⟩
  have hΩ : IsOpen (Metric.ball (toEuclidean ((extChartAt (model 3) x₀) x₀)) (R / 2)) :=
    Metric.isOpen_ball
  have hcl : closure (Metric.ball (toEuclidean ((extChartAt (model 3) x₀) x₀)) (R / 2)) ⊆
      Metric.ball (toEuclidean ((extChartAt (model 3) x₀) x₀)) R :=
    Metric.closure_ball_subset_closedBall.trans (Metric.closedBall_subset_ball (by linarith))
  have hc : IsCompact (closure (Metric.ball (toEuclidean ((extChartAt (model 3) x₀) x₀))
      (R / 2))) :=
    (isCompact_closedBall _ (R / 2)).of_isClosed_subset isClosed_closure
      Metric.closure_ball_subset_closedBall
  have hs : closure (Metric.ball (toEuclidean ((extChartAt (model 3) x₀) x₀)) (R / 2)) ⊆
      toEuclidean (E := Base) '' (extChartAt (model 3) x₀).target :=
    fun z hz => (hball (hcl hz)).1
  have hDΩ : ∀ z ∈ Metric.ball (toEuclidean ((extChartAt (model 3) x₀) x₀)) (R / 2),
      energyChartPoint x₀ z ∈ D := fun z hz => (hball (hcl (subset_closure hz))).2
  obtain ⟨v, hv, hev, -, hpde⟩ :=
    variational_solution_smooth_chart_pde h D U V hV x₀ hΩ hc hs hDΩ
  obtain ⟨S, r, hr, hNΩ, -, hS⟩ := exists_local_smooth_field x₀ hΩ hs v hv
    (Metric.mem_ball_self (by linarith : 0 < R / 2))
  have hNO : Metric.ball (toEuclidean ((extChartAt (model 3) x₀) x₀)) r ⊆
      toEuclidean (E := Base) '' (extChartAt (model 3) x₀).target :=
    hNΩ.trans (subset_closure.trans hs)
  -- the neighbourhood in the manifold
  have hcoord : ContinuousOn (fun x => toEuclidean ((extChartAt (model 3) x₀) x))
      (extChartAt (model 3) x₀).source :=
    (toEuclidean (E := Base)).continuous.comp_continuousOn
      (continuousOn_extChartAt (I := model 3) x₀)
  have hpre : ∀ x ∈ (extChartAt (model 3) x₀).source ∩
      (fun x => toEuclidean ((extChartAt (model 3) x₀) x)) ⁻¹'
        Metric.ball (toEuclidean ((extChartAt (model 3) x₀) x₀)) r,
      ∃ z ∈ Metric.ball (toEuclidean ((extChartAt (model 3) x₀) x₀)) r,
        energyChartPoint x₀ z = x := fun x hx =>
    ⟨toEuclidean ((extChartAt (model 3) x₀) x), hx.2, by
      simp only [energyChartPoint, ContinuousLinearEquiv.symm_apply_apply]
      exact (extChartAt (model 3) x₀).left_inv hx.1⟩
  refine ⟨S, (extChartAt (model 3) x₀).source ∩
      (fun x => toEuclidean ((extChartAt (model 3) x₀) x)) ⁻¹'
        Metric.ball (toEuclidean ((extChartAt (model 3) x₀) x₀)) r,
    hcoord.isOpen_inter_preimage (isOpen_extChartAt_source (I := model 3) x₀) Metric.isOpen_ball,
    ⟨hx₀s, Metric.mem_ball_self hr⟩, ?_, ?_, ?_⟩
  · intro x hx
    obtain ⟨z, hz, rfl⟩ := hpre x hx
    exact hDΩ z (hNΩ hz)
  · intro x hx
    obtain ⟨z, hz, rfl⟩ := hpre x hx
    exact local_field_drift g f U S x₀ Metric.isOpen_ball hNO
      (fun ψ hψ hψc hψN => local_field_energy_pair g f U S x₀ hΩ hc hs v hpde
        Metric.isOpen_ball hNΩ hS hψ hψc hψN) hz
  · intro η hη hηc hη0 hηs
    exact local_mass_convergence h V Wseq hW x₀ hΩ hc hs v hev S hNΩ hS η hη hηc hη0
      (fun x hx => by
        obtain ⟨z, hz, hzx⟩ := hpre x (hηs hx)
        exact ⟨z, hz, hzx⟩)

/-- **Local limits in weighted mass are unique.** -/
theorem smooth_fields_agree_of_mass_limit (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (Wseq : ℕ → VectorEnergyTest g f) (S₁ S₂ : SmoothVectorField M)
    {O : Set M} (hO : IsOpen O)
    (h1 : ∀ η : M → ℝ, Continuous η → HasCompactSupport η → (∀ x, 0 ≤ η x) → tsupport η ⊆ O →
      Tendsto (fun n => ∫ x, η x * g.inner x (((Wseq n).field - S₁) x)
        (((Wseq n).field - S₁) x) * Real.exp (-f x) ∂(dvol g)) atTop (𝓝 0))
    (h2 : ∀ η : M → ℝ, Continuous η → HasCompactSupport η → (∀ x, 0 ≤ η x) → tsupport η ⊆ O →
      Tendsto (fun n => ∫ x, η x * g.inner x (((Wseq n).field - S₂) x)
        (((Wseq n).field - S₂) x) * Real.exp (-f x) ∂(dvol g)) atTop (𝓝 0))
    {p : M} (hp : p ∈ O) : S₁ p = S₂ p := by
  by_contra hne
  obtain ⟨η, -, hηs⟩ := (SmoothBumpFunction.nhds_basis_tsupport (I := model 3) p).mem_iff.mp
    (hO.mem_nhds hp)
  have t1 := h1 η η.continuous η.hasCompactSupport (fun x => η.nonneg) hηs
  have t2 := h2 η η.continuous η.hasCompactSupport (fun x => η.nonneg) hηs
  have hcont (A : SmoothVectorField M) : Continuous (fun x => η x * g.inner x (A x) (A x) *
      Real.exp (-f x)) :=
    (η.continuous.mul (Metric.contMDiff_metric_inner g A A).continuous).mul
      (Real.continuous_exp.comp f.contMDiff.continuous.neg)
  have hcs (A : SmoothVectorField M) : HasCompactSupport (fun x => η x * g.inner x (A x) (A x) *
      Real.exp (-f x)) :=
    η.hasCompactSupport.of_isClosed_subset (isClosed_tsupport _)
      ((tsupport_mul_subset_left).trans (tsupport_mul_subset_left))
  have hint (A : SmoothVectorField M) := Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure
    g (hcont A) (hcs A)
  have hQ0 : ∀ x, 0 ≤ η x * g.inner x ((S₁ - S₂) x) ((S₁ - S₂) x) * Real.exp (-f x) := fun x =>
    mul_nonneg (mul_nonneg η.nonneg (metric_inner_self_nonneg g x _)) (Real.exp_pos _).le
  have hQp : (fun x => η x * g.inner x ((S₁ - S₂) x) ((S₁ - S₂) x) * Real.exp (-f x)) p ≠ 0 := by
    show η p * g.inner p ((S₁ - S₂) p) ((S₁ - S₂) p) * Real.exp (-f p) ≠ 0
    rw [η.eq_one, one_mul]
    exact (mul_pos (g.pos p _ (sub_ne_zero.mpr hne)) (Real.exp_pos _)).ne'
  have : (dvol g).IsOpenPosMeasure := riemannianVolumeMeasure_isOpenPosMeasure g
  have hpos := (integral_pos_iff_support_of_nonneg hQ0 (hint (S₁ - S₂))).mpr
    ((hcont (S₁ - S₂)).isOpen_support.measure_pos _ ⟨p, hQp⟩)
  have hle : ∀ n, ∫ x, η x * g.inner x ((S₁ - S₂) x) ((S₁ - S₂) x) * Real.exp (-f x) ∂(dvol g) ≤
      2 * (∫ x, η x * g.inner x (((Wseq n).field - S₁) x) (((Wseq n).field - S₁) x) *
        Real.exp (-f x) ∂(dvol g)) +
      2 * ∫ x, η x * g.inner x (((Wseq n).field - S₂) x) (((Wseq n).field - S₂) x) *
        Real.exp (-f x) ∂(dvol g) := by
    intro n
    rw [← integral_const_mul, ← integral_const_mul,
      ← integral_add ((hint ((Wseq n).field - S₁)).const_mul 2)
        ((hint ((Wseq n).field - S₂)).const_mul 2)]
    refine integral_mono (hint (S₁ - S₂))
      (((hint ((Wseq n).field - S₁)).const_mul 2).add
        ((hint ((Wseq n).field - S₂)).const_mul 2)) fun x => ?_
    have hq := metric_sub_sq_le g x (S₁ x) (S₂ x) ((Wseq n).field x)
    show η x * g.inner x (S₁ x - S₂ x) (S₁ x - S₂ x) * Real.exp (-f x) ≤
      2 * (η x * g.inner x ((Wseq n).field x - S₁ x) ((Wseq n).field x - S₁ x) *
        Real.exp (-f x)) +
      2 * (η x * g.inner x ((Wseq n).field x - S₂ x) ((Wseq n).field x - S₂ x) *
        Real.exp (-f x))
    calc η x * g.inner x (S₁ x - S₂ x) (S₁ x - S₂ x) * Real.exp (-f x)
        ≤ η x * (2 * g.inner x ((Wseq n).field x - S₁ x) ((Wseq n).field x - S₁ x) +
            2 * g.inner x ((Wseq n).field x - S₂ x) ((Wseq n).field x - S₂ x)) *
            Real.exp (-f x) :=
          mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hq η.nonneg)
            (Real.exp_pos _).le
      _ = _ := by ring
  have hlim := (t1.const_mul 2).add (t2.const_mul 2)
  have hfin := ge_of_tendsto' hlim hle
  simp only [mul_zero, add_zero] at hfin
  linarith

/-- **The smooth section of a variational solution.** The section is smooth on the open domain
of the variational identity, satisfies the drift equation there, and near every point it is a
globally smooth field which is the local limit in weighted mass of the approximating
sequence. -/
theorem variational_solution_smooth_section {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ) {D : Set M}
    (hD : IsOpen D) (U : SmoothVectorField M) (V : VectorEnergySpace g f)
    (hV : ∀ φ : VectorEnergyTest g f, tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ D →
      ⟪V, φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field)
    (Wseq : ℕ → VectorEnergyTest g f)
    (hW : Tendsto (fun n => (Wseq n).toEnergy) atTop (𝓝 V)) :
    ∃ W : ∀ x : M, TangentSpace (model 3) x,
      ContMDiffOn (model 3) (model 3).tangent ∞ (T% W) D ∧
      (∀ x ∈ D, localVectorDrift g f W x = vectorDrift g f U x) ∧
      ∀ x₀ ∈ D, ∃ (S : SmoothVectorField M) (O : Set M), IsOpen O ∧ x₀ ∈ O ∧ O ⊆ D ∧
        (∀ x ∈ O, W x = S x) ∧
        ∀ η : M → ℝ, Continuous η → HasCompactSupport η → (∀ x, 0 ≤ η x) → tsupport η ⊆ O →
          Tendsto (fun n => ∫ x, η x * g.inner x (((Wseq n).field - S) x)
            (((Wseq n).field - S) x) * Real.exp (-f x) ∂(dvol g)) atTop (𝓝 0) := by
  classical
  choose S O hOopen hmem hOD hdrift hmass using fun x : D =>
    variational_solution_local_field h hD U V hV Wseq hW x.2
  have hagree : ∀ (x : D) (p : M) (hpD : p ∈ D), p ∈ O x → S ⟨p, hpD⟩ p = S x p := by
    intro x p hpD hp
    exact smooth_fields_agree_of_mass_limit g f Wseq (S ⟨p, hpD⟩) (S x)
      ((hOopen ⟨p, hpD⟩).inter (hOopen x))
      (fun η hη hηc hη0 hηs => hmass ⟨p, hpD⟩ η hη hηc hη0 (hηs.trans inter_subset_left))
      (fun η hη hηc hη0 hηs => hmass x η hη hηc hη0 (hηs.trans inter_subset_right))
      ⟨hmem ⟨p, hpD⟩, hp⟩
  have hWS : ∀ (x : D) (p : M), p ∈ O x →
      (if hp : p ∈ D then S ⟨p, hp⟩ p else 0) = S x p := by
    intro x p hp
    rw [dif_pos (hOD x hp)]
    exact hagree x p (hOD x hp) hp
  have hsmooth : ∀ x : D, ContMDiffAt (model 3) (model 3).tangent ∞
      (T% (fun p : M => if hp : p ∈ D then S ⟨p, hp⟩ p else 0)) x.1 := by
    intro x
    apply ((S x).contMDiff x.1).congr_of_eventuallyEq
    filter_upwards [(hOopen x).mem_nhds (hmem x)] with p hp
    change (⟨p, if hp : p ∈ D then S ⟨p, hp⟩ p else 0⟩ : TangentBundle (model 3) M) =
      ⟨p, S x p⟩
    rw [hWS x p hp]
  refine ⟨fun p => if hp : p ∈ D then S ⟨p, hp⟩ p else 0,
    fun x hx => (hsmooth ⟨x, hx⟩).contMDiffWithinAt, fun x hx => ?_, fun x₀ hx₀ => ?_⟩
  · have he : ∀ᶠ y in 𝓝 x, (if hp : y ∈ D then S ⟨y, hp⟩ y else 0) = S ⟨x, hx⟩ y := by
      filter_upwards [(hOopen ⟨x, hx⟩).mem_nhds (hmem ⟨x, hx⟩)] with p hp
      exact hWS ⟨x, hx⟩ p hp
    rw [localVectorDrift_congr g f (hsmooth ⟨x, hx⟩) ((S ⟨x, hx⟩).contMDiff x) he]
    exact hdrift ⟨x, hx⟩ x (hmem ⟨x, hx⟩)
  · exact ⟨S ⟨x₀, hx₀⟩, O ⟨x₀, hx₀⟩, hOopen _, hmem _, hOD _,
      fun x hx => hWS ⟨x₀, hx₀⟩ x hx, hmass _⟩

end BryantVerification.VectorTransport
