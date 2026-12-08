import DifferentialGeometry.Analysis.Integration.Measure.PullbackPartial
import DifferentialGeometry.Analysis.Integration.Measure.Riemannian.MetricComparison
import DifferentialGeometry.Analysis.Integration.Measure.Riemannian.Euclidean

/-! A lower volume estimate in a genuine partial coordinate map. -/
noncomputable section
open Bundle Manifold Set MeasureTheory TopologicalSpace
open scoped Manifold ContDiff ENNReal InnerProductSpace

namespace BryantVerification.Kappa

open DifferentialGeometry
open DifferentialGeometry.Integral.Measure

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]

private local instance : MeasurableSpace E := borel E
private local instance : BorelSpace E := ⟨rfl⟩
private local instance (U : Opens E) : MeasurableSpace U := borel U
private local instance (U : Opens E) : BorelSpace U := ⟨rfl⟩

theorem partial_diffeomorph_volume_lower
    (Phi : PartialDiffeomorph 𝓘(ℝ, E) 𝓘(ℝ, E) E E ∞)
    (g : SmoothRiemannianMetric 𝓘(ℝ, E) E)
    (U : Opens E) (hU : (U : Set E) ⊆ Phi.source)
    {q : ℝ} (hq : 0 < q)
    (hcomp : ∀ x ∈ U, ∀ v : E,
      ⟪v, v⟫_ℝ ≤ q * g.inner (Phi x)
        (mfderiv 𝓘(ℝ, E) 𝓘(ℝ, E) Phi x v) (mfderiv 𝓘(ℝ, E) 𝓘(ℝ, E) Phi x v))
    {A : Set E} (hA : MeasurableSet A) (hAU : A ⊆ U) :
    riemannianVolumeMeasure 𝓘(ℝ, E) E (euclideanMetric (E := E)) A ≤
      ENNReal.ofReal (Real.sqrt (q ^ Module.finrank ℝ E)) *
        riemannianVolumeMeasure 𝓘(ℝ, E) E g (Phi '' A) := by
  let : ProperSpace E := FiniteDimensional.proper ℝ E
  let V : Opens E := ⟨Phi '' (U : Set E), image_opens_isOpen Phi hU⟩
  let : SigmaCompactSpace U := isSigmaCompact_iff_sigmaCompactSpace.mp
    (Geometry.isSigmaCompact_of_isOpen 𝓘(ℝ, E) U.isOpen)
  let : SigmaCompactSpace V := isSigmaCompact_iff_sigmaCompactSpace.mp
    (Geometry.isSigmaCompact_of_isOpen 𝓘(ℝ, E) V.isOpen)
  let e : U ≃ₘ⟮𝓘(ℝ, E), 𝓘(ℝ, E)⟯ V := PartialDiffeomorph.toOpensDiffeo Phi hU
  let src := Diffeomorph.pullbackMetricCross (g.restrictOpen V) e
  let ref := (euclideanMetric (E := E)).restrictOpen U
  have hsource : ∀ x : U, ∀ v : TangentSpace 𝓘(ℝ, E) x,
      ref.inner x v v ≤ q * src.inner x v v := by
    intro x v
    change @inner ℝ E _ v v ≤ q *
      (Diffeomorph.pullbackMetricCross (g.restrictOpen V) e).inner x v v
    rw [Diffeomorph.pullbackMetricCross_inner]
    change @inner ℝ E _ v v ≤ q * g.inner (Phi x) (mfderiv 𝓘(ℝ, E) 𝓘(ℝ, E) e x v)
      (mfderiv 𝓘(ℝ, E) 𝓘(ℝ, E) e x v)
    rw [PartialDiffeomorph.mfderiv_toOpensDiffeo Phi hU]
    exact hcomp x x.property v
  have hmeasure := volumeMeasure_le src ref hq hsource
  let AU : Set U := Subtype.val ⁻¹' A
  have hAUmeas : MeasurableSet AU := continuous_subtype_val.measurable hA
  have hvol := hmeasure AU
  change riemannianVolumeMeasure 𝓘(ℝ, E) U ref AU ≤
    ENNReal.ofReal (Real.sqrt (q ^ Module.finrank ℝ E)) *
      riemannianVolumeMeasure 𝓘(ℝ, E) U src AU at hvol
  have hleft : riemannianVolumeMeasure 𝓘(ℝ, E) U ref AU =
      riemannianVolumeMeasure 𝓘(ℝ, E) E (euclideanMetric (E := E)) A :=
    Geometry.Measure.riemannianVolumeMeasure_restrictOpen_preimage_of_subset
      (euclideanMetric (E := E)) U hA hAU
  have himage : MeasurableSet (Phi '' A) := by
    have hv : MeasurableEmbedding (Subtype.val : V → E) :=
      V.isOpen.isOpenEmbedding_subtypeVal.measurableEmbedding (mα := borel V)
    have he : MeasurableEmbedding (e : U → V) := e.toHomeomorph.measurableEmbedding
    have hm := hv.measurableSet_image.mpr (he.measurableSet_image.mpr hAUmeas)
    have hset : (Subtype.val : V → E) '' (e '' AU) = Phi '' A := by
      ext y
      constructor
      · rintro ⟨z, ⟨x, hx, rfl⟩, rfl⟩
        exact ⟨x, hx, rfl⟩
      · rintro ⟨x, hx, rfl⟩
        exact ⟨e ⟨x, hAU hx⟩, ⟨⟨x, hAU hx⟩, hx, rfl⟩, rfl⟩
    rwa [hset] at hm
  have hpre : e.symm ⁻¹' AU = (Subtype.val : V → E) ⁻¹' (Phi '' A) := by
    ext y
    constructor
    · intro hy
      exact ⟨(e.symm y : E), hy, congrArg Subtype.val (e.apply_symm_apply y)⟩
    · rintro ⟨x, hx, heq⟩
      have hxy : e (⟨x, hAU hx⟩ : U) = y := Subtype.ext heq
      change (e.symm y : E) ∈ A
      rw [← hxy, e.symm_apply_apply]
      exact hx
  have hright : riemannianVolumeMeasure 𝓘(ℝ, E) U src AU =
      riemannianVolumeMeasure 𝓘(ℝ, E) E g (Phi '' A) := by
    rw [show src = Diffeomorph.pullbackMetricCross (g.restrictOpen V) e from rfl,
      riemannianVolumeMeasure_pullback_cross,
      Measure.map_apply e.symm.continuous.measurable hAUmeas, hpre]
    exact Geometry.Measure.riemannianVolumeMeasure_restrictOpen_preimage_of_subset
      g V himage (image_mono hAU)
  rwa [hleft, hright] at hvol

end BryantVerification.Kappa
