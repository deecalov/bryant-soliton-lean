import BryantSymmetry.NeckPotentialDifferential

/-!
# The level of the potential in a neck: heights and tangent vectors

A neck `W : SpatialNeckWitness g mark p ε` around a point `p` is an embedding of the buffer
`S² × (-ε⁻¹ - 1, ε⁻¹ + 1)` whose normalised metric `ĝ` is `ε`-close to the unit cylinder
`ḡ = g_{S²} + dz²` on the core `|z| ≤ ε⁻¹`. For a function `F` with normalised potential
`P = a (F ∘ W - F(p))` whose normalised gradient is `δ`-close to `σ ∂_z` on the core (the
hypothesis `hZ` of the accepted neck theory), with error `e = √δ + 2ε`:

* `cylinder_vertical_control`: a differential bound on the cylinder controls a function along
  the vertical segments;
* `neck_vertical_control`, `neck_level_height_unique`: `P` is strictly monotone along each vertical
  segment of the core, so every vertical segment meets the level `{P = 0}` at most once;
* `neck_level_height_exists`: if `e (π + L) < L`, every vertical segment meets the level at a height
  `|z| < L`;
* `neck_level_vertical_sq`, `neck_level_metric_bounds`, `neck_level_tangent_eq_zero`: a tangent vector
  `v = (V, a)` of the level (`dP(v) = 0`) satisfies `(1 - e²) a² ≤ e² |V|²`, hence
  `(1 - ε) |V|² ≤ ĝ(v, v)` and `(1 - e²) ĝ(v, v) ≤ (1 + ε) |V|²`; and `V = 0` forces `v = 0`.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.NeckLevel
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient BryantVerification.LevelTransfer
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2 + 1) := ⟨by simp⟩

/-- `|a| ≤ e √S` gives `a² ≤ e² S`. -/
theorem sq_le_of_abs_le_mul_sqrt {a e S : ℝ} (hS : 0 ≤ S)
    (h : |a| ≤ e * Real.sqrt S) : a ^ 2 ≤ e ^ 2 * S := by
  have h2 := pow_le_pow_left₀ (abs_nonneg a) h 2
  rwa [sq_abs, mul_pow, Real.sq_sqrt hS] at h2

/-- The unit cylinder metric of the buffer on one vector. -/
theorem restrictedUnitCylinder_inner_self {ε : ℝ} (x : spatialNeckBuffer ε)
    (v : TangentSpace SpatialNeckCylinderModel x) :
    (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x v v =
      (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner x.val.1 v.1 v.1 + v.2 ^ 2 := by
  rcases x with ⟨⟨y, z⟩, hx⟩
  rcases v with ⟨V, a⟩
  simp only [SmoothRiemannianMetric.restrictOpen_inner]
  change unitCylinderMetric.inner (y, z) (V, a) (V, a) = _
  rw [unitCylinderMetric_inner, pow_two]

/-- **Vertical control on the cylinder**: a differential bound
`|dψ(v) - σ v_z| ≤ A |v|` on `|z| ≤ H` gives `|ψ(y, t) - ψ(y, s) - σ (t - s)| ≤ A |t - s|`. -/
theorem cylinder_vertical_control (ψ : SpatialNeckCylinder → ℝ)
    (hψ : ContMDiff SpatialNeckCylinderModel 𝓘(ℝ, ℝ) ∞ ψ)
    {H A σ : ℝ}
    (hd : ∀ x : SpatialNeckCylinder, |x.2| ≤ H →
      ∀ v : TangentSpace SpatialNeckCylinderModel x,
      |mvfderiv SpatialNeckCylinderModel ψ x v - σ * v.2| ≤
        A * Real.sqrt (unitCylinderMetric.inner x v v))
    (y : SpatialNeckSphere) {s t : ℝ} (hs : |s| ≤ H) (ht : |t| ≤ H) :
    |ψ (y, t) - ψ (y, s) - σ * (t - s)| ≤ A * |t - s| := by
  let γ : ℝ → SpatialNeckCylinder := fun r => (y, s + r * (t - s))
  have hlin : ContMDiff 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) ∞ (fun u : ℝ => s + u * (t - s)) :=
    contMDiff_const.add (contMDiff_id.mul contMDiff_const)
  have hγ : ContMDiff 𝓘(ℝ, ℝ) SpatialNeckCylinderModel ∞ γ := contMDiff_const.prodMk hlin
  have hm (r : ℝ) : mfderiv 𝓘(ℝ, ℝ) SpatialNeckCylinderModel γ r (1 : ℝ) = (0, t - s) := by
    have hconst : MDifferentiableAt 𝓘(ℝ, ℝ) (𝓡 2) (fun _ : ℝ => y) r := mdifferentiableAt_const
    have hp := congrArg (fun D : ℝ →L[ℝ] (EuclideanSpace ℝ (Fin 2) × ℝ) => D 1)
      (mfderiv_prodMk hconst (hlin.mdifferentiable (by decide) r))
    have hdlin : mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) (fun u : ℝ => s + u * (t - s)) r 1 = t - s := by
      have hd : HasDerivAt (fun u : ℝ => s + u * (t - s)) (t - s) r := by
        convert ((hasDerivAt_id r).mul_const (t - s)).const_add s using 1 <;>
          first | rfl | norm_num
      rw [mfderiv_eq_fderiv]
      change (fderiv ℝ (fun u : ℝ => s + u * (t - s)) r) (1 : ℝ) = t - s
      rw [hd.hasFDerivAt.fderiv]
      simp
    change mfderiv 𝓘(ℝ, ℝ) SpatialNeckCylinderModel γ r (1 : ℝ) =
      (mfderiv 𝓘(ℝ, ℝ) (𝓡 2) (fun _ : ℝ => y) r 1,
        mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) (fun u : ℝ => s + u * (t - s)) r 1) at hp
    simpa only [hdlin, mfderiv_const, zero_apply] using hp
  have hder (r : ℝ) : HasDerivAt (fun u => ψ (γ u) - σ * (s + u * (t - s)))
      (mvfderiv SpatialNeckCylinderModel ψ (γ r) (0, t - s) - σ * (t - s)) r := by
    have hh := DifferentialGeometry.Analysis.Calculus.hasDerivAt_comp_mfderiv_along
      SpatialNeckCylinderModel ψ γ r (hψ.mdifferentiable (by decide) (γ r))
      (hγ.mdifferentiable (by decide) r)
    change HasDerivAt (fun u => ψ (γ u))
      (show ℝ from mfderiv SpatialNeckCylinderModel 𝓘(ℝ, ℝ) ψ (γ r)
        (mfderiv 𝓘(ℝ, ℝ) SpatialNeckCylinderModel γ r (1 : ℝ))) r at hh
    rw [hm] at hh
    have hl : HasDerivAt (fun u : ℝ => σ * (s + u * (t - s))) (σ * (t - s)) r := by
      convert (((hasDerivAt_id r).mul_const (t - s)).const_add s).const_mul σ using 1 <;>
        first | rfl | norm_num
    exact hh.sub hl
  have hconv (r : ℝ) (hr : r ∈ Icc (0 : ℝ) 1) : |s + r * (t - s)| ≤ H := by
    have h1 : s + r * (t - s) = (1 - r) * s + r * t := by ring
    have hr1 : 0 ≤ 1 - r := by linarith [hr.2]
    rw [h1]
    calc |(1 - r) * s + r * t| ≤ |(1 - r) * s| + |r * t| := abs_add_le _ _
      _ = (1 - r) * |s| + r * |t| := by
          rw [abs_mul, abs_mul, abs_of_nonneg hr1, abs_of_nonneg hr.1]
      _ ≤ (1 - r) * H + r * H := add_le_add (mul_le_mul_of_nonneg_left hs hr1)
          (mul_le_mul_of_nonneg_left ht hr.1)
      _ = H := by ring
  have hb (r : ℝ) (hr : r ∈ Icc (0 : ℝ) 1) :
      ‖mvfderiv SpatialNeckCylinderModel ψ (γ r) (0, t - s) - σ * (t - s)‖ ≤ A * |t - s| := by
    have hh := hd (γ r) (hconv r hr) (0, t - s)
    have he : unitCylinderMetric.inner (γ r) (0, t - s) (0, t - s) = (t - s) ^ 2 := by
      change unitCylinderMetric.inner (y, s + r * (t - s)) (0, t - s) (0, t - s) = _
      rw [unitCylinderMetric_inner]
      simp [pow_two]
    simpa only [he, Real.sqrt_sq_eq_abs, Real.norm_eq_abs] using hh
  have hv := norm_image_sub_le_of_norm_deriv_le_segment_01'
    (fun r _ => (hder r).hasDerivWithinAt) (fun r hr => hb r ⟨hr.1, hr.2.le⟩)
  change ‖(ψ (y, s + 1 * (t - s)) - σ * (s + 1 * (t - s))) -
      (ψ (y, s + 0 * (t - s)) - σ * (s + 0 * (t - s)))‖ ≤ A * |t - s| at hv
  have e1 : s + 1 * (t - s) = t := by ring
  have e0 : s + 0 * (t - s) = s := by ring
  rw [e1, e0, Real.norm_eq_abs] at hv
  have heq : ψ (y, t) - ψ (y, s) - σ * (t - s) = (ψ (y, t) - σ * t) - (ψ (y, s) - σ * s) := by
    ring
  rw [heq]
  exact hv

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N]
  {g : SmoothRiemannianMetric I N} {mark : SpatialNeckSphere} {p : N} {ε : ℝ}

omit [I.Boundaryless] in
/-- The normalised potential vanishes exactly on the level of the centre. -/
theorem neckNormalizedPotential_eq_zero_iff (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) {C : ℝ} (hC : 0 < C)
    (x : spatialNeckBuffer ε) :
    neckNormalizedPotential W F hF C x = 0 ↔ F (W.embedding x) = F p := by
  have hR := W.scalar_pos
  have ha : 0 < (metricScalarAt g p / 2) / Real.sqrt (C * (metricScalarAt g p / 2)) :=
    div_pos (by linarith) (Real.sqrt_pos.mpr (mul_pos hC (by linarith)))
  change (metricScalarAt g p / 2) / Real.sqrt (C * (metricScalarAt g p / 2)) *
    (F (W.embedding x) - F p) = 0 ↔ _
  rw [mul_eq_zero, sub_eq_zero]
  exact ⟨fun h => h.resolve_left ha.ne', Or.inr⟩

omit [I.Boundaryless] in
/-- **Vertical control in the neck**: along a vertical segment of the core,
`|P(y, t) - P(y, s) - σ (t - s)| ≤ e |t - s|`. -/
theorem neck_vertical_control (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) (C : ℝ)
    {δ σ : ℝ} (hδ : δ ≤ 1) (hσ : σ = 1 ∨ σ = -1)
    (hZ : ∀ x ∈ spatialNeckClosedCore ε,
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ δ)
    (x₁ x₂ : spatialNeckBuffer ε) (hx₁ : x₁ ∈ spatialNeckClosedCore ε)
    (hx₂ : x₂ ∈ spatialNeckClosedCore ε) (hy : x₁.val.1 = x₂.val.1) :
    |neckNormalizedPotential W F hF C x₂ - neckNormalizedPotential W F hF C x₁ -
        σ * (x₂.val.2 - x₁.val.2)| ≤ (Real.sqrt δ + 2 * ε) * |x₂.val.2 - x₁.val.2| := by
  obtain ⟨ψ, hψ, heq⟩ :=
    exists_core_scalar_extension W.epsilon_pos (neckNormalizedPotential W F hF C)
  have hd (q : SpatialNeckCylinder) (hq : |q.2| ≤ ε⁻¹)
      (v : TangentSpace SpatialNeckCylinderModel q) :
      |mvfderiv SpatialNeckCylinderModel ψ q v - σ * v.2| ≤
        (Real.sqrt δ + 2 * ε) * Real.sqrt (unitCylinderMetric.inner q v v) := by
    let y : spatialNeckBuffer ε :=
      ⟨q, by constructor <;> linarith [(abs_le.mp hq).1, (abs_le.mp hq).2]⟩
    have hy : y ∈ spatialNeckClosedCore ε := abs_le.mp hq
    rw [scalar_extension_differential _ ψ hψ y (heq y hy) v]
    exact neck_potential_covector_error W F hF C hδ hσ y hy (hZ y hy) v
  have hc := cylinder_vertical_control ψ hψ hd x₁.val.1 (abs_le.mpr hx₁) (abs_le.mpr hx₂)
  have h1 : ψ (x₁.val.1, x₁.val.2) = neckNormalizedPotential W F hF C x₁ :=
    (heq x₁ hx₁).self_of_nhds
  have h2 : ψ (x₁.val.1, x₂.val.2) = neckNormalizedPotential W F hF C x₂ := by
    rw [hy]
    exact (heq x₂ hx₂).self_of_nhds
  rw [h1, h2] at hc
  exact hc

omit [I.Boundaryless] in
/-- **Strict monotonicity along the vertical segments**: for `e < 1` and `s < t`,
`(1 - e) (t - s) ≤ σ (P(y, t) - P(y, s))`. -/
theorem neck_vertical_lower (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) (C : ℝ)
    {δ σ : ℝ} (hδ : δ ≤ 1) (hσ : σ = 1 ∨ σ = -1)
    (hZ : ∀ x ∈ spatialNeckClosedCore ε,
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ δ)
    (x₁ x₂ : spatialNeckBuffer ε) (hx₁ : x₁ ∈ spatialNeckClosedCore ε)
    (hx₂ : x₂ ∈ spatialNeckClosedCore ε) (hy : x₁.val.1 = x₂.val.1)
    (hlt : x₁.val.2 < x₂.val.2) :
    (1 - (Real.sqrt δ + 2 * ε)) * (x₂.val.2 - x₁.val.2) ≤
      σ * (neckNormalizedPotential W F hF C x₂ - neckNormalizedPotential W F hF C x₁) := by
  have hc := neck_vertical_control W F hF C hδ hσ hZ x₁ x₂ hx₁ hx₂ hy
  rw [abs_of_pos (sub_pos.mpr hlt)] at hc
  have hb := abs_le.mp hc
  rcases hσ with rfl | rfl <;> nlinarith [hb.1, hb.2]

omit [I.Boundaryless] in
/-- **Uniqueness of the height**: for `e < 1`, two points of the core on one vertical segment
with the same value of `P` coincide. -/
theorem neck_level_height_unique (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) (C : ℝ)
    {δ σ : ℝ} (hδ : δ ≤ 1) (hσ : σ = 1 ∨ σ = -1) (he : Real.sqrt δ + 2 * ε < 1)
    (hZ : ∀ x ∈ spatialNeckClosedCore ε,
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ δ)
    (x₁ x₂ : spatialNeckBuffer ε) (hx₁ : x₁ ∈ spatialNeckClosedCore ε)
    (hx₂ : x₂ ∈ spatialNeckClosedCore ε) (hy : x₁.val.1 = x₂.val.1)
    (hP : neckNormalizedPotential W F hF C x₁ = neckNormalizedPotential W F hF C x₂) :
    x₁ = x₂ := by
  have hc := neck_vertical_control W F hF C hδ hσ hZ x₁ x₂ hx₁ hx₂ hy
  rw [hP, sub_self, zero_sub, abs_neg, abs_mul] at hc
  have hs : |σ| = 1 := by rcases hσ with rfl | rfl <;> norm_num
  rw [hs, one_mul] at hc
  have hz : |x₂.val.2 - x₁.val.2| = 0 := by
    have h0 := abs_nonneg (x₂.val.2 - x₁.val.2)
    nlinarith
  have hz' : x₁.val.2 = x₂.val.2 := by
    have := abs_eq_zero.mp hz
    linarith
  exact Subtype.ext (Prod.ext hy hz')

omit [I.Boundaryless] in
/-- **Existence of the height**: if `e (π + L) < L` with `0 < L ≤ ε⁻¹`, every vertical segment
of the core meets the level `{P = 0}` at a height `|z| < L`. -/
theorem neck_level_height_exists (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) (C : ℝ)
    {δ σ L : ℝ} (hδ : δ ≤ 1) (hσ : σ = 1 ∨ σ = -1)
    (hZ : ∀ x ∈ spatialNeckClosedCore ε,
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ δ)
    (hL : 0 < L) (hLe : L ≤ ε⁻¹) (herr : (Real.sqrt δ + 2 * ε) * (Real.pi + L) < L)
    (y : SpatialNeckSphere) :
    ∃ x : spatialNeckBuffer ε, x.val.1 = y ∧ |x.val.2| < L ∧
      neckNormalizedPotential W F hF C x = 0 := by
  obtain ⟨ψ, hψ, heq⟩ :=
    exists_core_scalar_extension W.epsilon_pos (neckNormalizedPotential W F hF C)
  have hmem (t : ℝ) (ht : |t| ≤ L) : (y, t) ∈ spatialNeckBuffer ε := by
    change -ε⁻¹ - 1 < t ∧ t < ε⁻¹ + 1
    constructor <;> linarith [(abs_le.mp ht).1, (abs_le.mp ht).2]
  have hcore (t : ℝ) (ht : |t| ≤ L) :
      (⟨(y, t), hmem t ht⟩ : spatialNeckBuffer ε) ∈ spatialNeckClosedCore ε := by
    change -ε⁻¹ ≤ t ∧ t ≤ ε⁻¹
    constructor <;> linarith [(abs_le.mp ht).1, (abs_le.mp ht).2]
  have hval (t : ℝ) (ht : |t| ≤ L) :
      ψ (y, t) = neckNormalizedPotential W F hF C ⟨(y, t), hmem t ht⟩ :=
    (heq _ (hcore t ht)).self_of_nhds
  have hend (t : ℝ) (ht : |t| = L) : |ψ (y, t) - σ * t| < L := by
    have hh := neck_potential_height_control W F hF C hδ hσ hZ ⟨(y, t), hmem t ht.le⟩
      (hcore t ht.le)
    rw [← hval t ht.le] at hh
    change |ψ (y, t) - σ * t| ≤ (Real.sqrt δ + 2 * ε) * (Real.pi + |t|) at hh
    rw [ht] at hh
    exact hh.trans_lt herr
  have hup := abs_lt.mp (hend L (abs_of_pos hL))
  have hdown := abs_lt.mp (hend (-L) (by rw [abs_neg, abs_of_pos hL]))
  have hfc : Continuous (fun t : ℝ => σ * ψ (y, t)) :=
    continuous_const.mul (hψ.continuous.comp (continuous_const.prodMk continuous_id))
  have hpos : 0 < σ * ψ (y, L) := by
    rcases hσ with rfl | rfl <;> nlinarith [hup.1, hup.2]
  have hneg : σ * ψ (y, -L) < 0 := by
    rcases hσ with rfl | rfl <;> nlinarith [hdown.1, hdown.2]
  obtain ⟨t₀, ht₀, hz⟩ := intermediate_value_Ioo (by linarith : -L ≤ L) hfc.continuousOn
    (show (0 : ℝ) ∈ Ioo (σ * ψ (y, -L)) (σ * ψ (y, L)) from ⟨hneg, hpos⟩)
  have hσ0 : σ ≠ 0 := by rcases hσ with rfl | rfl <;> norm_num
  have hz' : ψ (y, t₀) = 0 := (mul_eq_zero.mp hz).resolve_left hσ0
  have ht₀L : |t₀| ≤ L := abs_le.mpr ⟨ht₀.1.le, ht₀.2.le⟩
  refine ⟨⟨(y, t₀), hmem t₀ ht₀L⟩, rfl, abs_lt.mpr ⟨ht₀.1, ht₀.2⟩, ?_⟩
  rw [← hval t₀ ht₀L]
  exact hz'

omit [I.Boundaryless] in
/-- **Tangent vectors of the level are nearly horizontal**: if `dP(v) = 0` at a point of the
core, then `(1 - e²) v_z² ≤ e² |v_{S²}|²`. -/
theorem neck_level_vertical_sq (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) (C : ℝ)
    {δ σ : ℝ} (hδ : δ ≤ 1) (hσ : σ = 1 ∨ σ = -1)
    (x : spatialNeckBuffer ε) (hx : x ∈ spatialNeckClosedCore ε)
    (hZ : (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
      (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
      (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ δ)
    (v : TangentSpace SpatialNeckCylinderModel x)
    (hv : mvfderiv SpatialNeckCylinderModel (neckNormalizedPotential W F hF C) x v = 0) :
    (1 - (Real.sqrt δ + 2 * ε) ^ 2) * v.2 ^ 2 ≤
      (Real.sqrt δ + 2 * ε) ^ 2 *
        (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner x.val.1 v.1 v.1 := by
  have hc := neck_potential_covector_error W F hF C hδ hσ x hx hZ v
  have hs : |σ| = 1 := by rcases hσ with rfl | rfl <;> norm_num
  rw [hv, zero_sub, abs_neg, abs_mul, hs, one_mul, restrictedUnitCylinder_inner_self] at hc
  have hR := metric_inner_self_nonneg (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
    x.val.1 v.1
  have h2 := sq_le_of_abs_le_mul_sqrt (add_nonneg hR (sq_nonneg _)) hc
  nlinarith [h2]

omit [I.Boundaryless] in
/-- **The normalised metric on the tangent vectors of the level**: if `dP(v) = 0` at a point of
the core and `ε ≤ 1`, then `(1 - ε) |v_{S²}|² ≤ ĝ(v, v)` and
`(1 - e²) ĝ(v, v) ≤ (1 + ε) |v_{S²}|²`. -/
theorem neck_level_metric_bounds (W : SpatialNeckWitness g mark p ε) (hε1 : ε ≤ 1)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) (C : ℝ)
    {δ σ : ℝ} (hδ : δ ≤ 1) (hσ : σ = 1 ∨ σ = -1)
    (x : spatialNeckBuffer ε) (hx : x ∈ spatialNeckClosedCore ε)
    (hZ : (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
      (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
      (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ δ)
    (v : TangentSpace SpatialNeckCylinderModel x)
    (hv : mvfderiv SpatialNeckCylinderModel (neckNormalizedPotential W F hF C) x v = 0) :
    (1 - ε) * (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner x.val.1 v.1 v.1 ≤
        W.normalizedMetric.inner x v v ∧
      (1 - (Real.sqrt δ + 2 * ε) ^ 2) * W.normalizedMetric.inner x v v ≤
        (1 + ε) * (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner x.val.1 v.1 v.1 := by
  have hvert := neck_level_vertical_sq W F hF C hδ hσ x hx hZ v hv
  have hG := restrictedUnitCylinder_inner_self x v
  have hR := metric_inner_self_nonneg (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
    x.val.1 v.1
  have hdiff := metricDifference_abs_le W.normalizedMetric
    (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε))
    (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)) x v v
  have hmetric : metricDerivNorm 0 W.normalizedMetric
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε))
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)) x ≤ ε :=
    (W.metricDerivNorm_lt 0 (Nat.zero_le _) x hx).le
  have hG0 := metric_inner_self_nonneg (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)) x v
  have hss := Real.mul_self_sqrt hG0
  have hd' : |W.normalizedMetric.inner x v v -
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x v v| ≤
      ε * (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x v v := by
    calc _ ≤ _ := hdiff
      _ = metricDerivNorm 0 W.normalizedMetric
            (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε))
            (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)) x *
          (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x v v := by
            rw [mul_assoc, hss]
      _ ≤ _ := mul_le_mul_of_nonneg_right hmetric hG0
  rw [hG] at hd'
  have hab := abs_le.mp hd'
  have hn := metric_inner_self_nonneg W.normalizedMetric x v
  have hε0 := W.epsilon_pos
  constructor
  · nlinarith [sq_nonneg v.2, mul_nonneg (by linarith : (0 : ℝ) ≤ 1 - ε) (sq_nonneg v.2)]
  · by_cases he1 : 0 ≤ 1 - (Real.sqrt δ + 2 * ε) ^ 2
    · calc (1 - (Real.sqrt δ + 2 * ε) ^ 2) * W.normalizedMetric.inner x v v
          ≤ (1 - (Real.sqrt δ + 2 * ε) ^ 2) *
              ((1 + ε) * ((roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner
                x.val.1 v.1 v.1 + v.2 ^ 2)) :=
            mul_le_mul_of_nonneg_left (by linarith [hab.2]) he1
        _ = (1 + ε) * ((1 - (Real.sqrt δ + 2 * ε) ^ 2) *
              (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner x.val.1 v.1 v.1 +
              (1 - (Real.sqrt δ + 2 * ε) ^ 2) * v.2 ^ 2) := by ring
        _ ≤ (1 + ε) * ((1 - (Real.sqrt δ + 2 * ε) ^ 2) *
              (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner x.val.1 v.1 v.1 +
              (Real.sqrt δ + 2 * ε) ^ 2 *
                (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner x.val.1 v.1 v.1) :=
            mul_le_mul_of_nonneg_left (by linarith [hvert]) (by linarith)
        _ = (1 + ε) *
            (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner x.val.1 v.1 v.1 := by
            ring
    · have hneg : 0 ≤ -(1 - (Real.sqrt δ + 2 * ε) ^ 2) := by linarith
      nlinarith [mul_nonneg hneg hn, mul_nonneg (by linarith : (0 : ℝ) ≤ 1 + ε) hR]

omit [I.Boundaryless] in
/-- **A tangent vector of the level with no spherical part vanishes** (for `e < 1`). -/
theorem neck_level_tangent_eq_zero (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) (C : ℝ)
    {δ σ : ℝ} (hδ : δ ≤ 1) (hσ : σ = 1 ∨ σ = -1) (he : Real.sqrt δ + 2 * ε < 1)
    (x : spatialNeckBuffer ε) (hx : x ∈ spatialNeckClosedCore ε)
    (hZ : (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
      (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
      (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ δ)
    (v : TangentSpace SpatialNeckCylinderModel x)
    (hv : mvfderiv SpatialNeckCylinderModel (neckNormalizedPotential W F hF C) x v = 0)
    (h1 : v.1 = 0) : v = 0 := by
  have hvert := neck_level_vertical_sq W F hF C hδ hσ x hx hZ v hv
  have hR0 : (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner x.val.1 v.1 v.1 = 0 := by
    rw [h1]; simp
  rw [hR0, mul_zero] at hvert
  have he0 : 0 ≤ Real.sqrt δ + 2 * ε :=
    add_nonneg (Real.sqrt_nonneg _) (by linarith [W.epsilon_pos])
  have hpos : 0 < 1 - (Real.sqrt δ + 2 * ε) ^ 2 := by nlinarith
  have h2 : v.2 ^ 2 = 0 := by
    have hsq := sq_nonneg v.2
    nlinarith
  exact Prod.ext h1 (pow_eq_zero_iff (n := 2) (by norm_num) |>.mp h2)

end BryantVerification.NeckLevel
