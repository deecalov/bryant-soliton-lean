import BryantSymmetry.CylinderAxisInvariance
import BryantSymmetry.CylinderTensorRegularityBefore
import BryantSymmetry.TensorAxisNaturality
import BryantSymmetry.SolitonTensorAxisEquation
import BryantSymmetry.TensorFamilySmooth
import BryantSymmetry.TensorFromComponents

/-! Transfer of a family of two-tensor fields to the model cylinder, in the level time.

Let `N` be a manifold modelled on `Model 3` with metrics `G t` and two-tensor fields `A t`
(the limit manifold with the limit metrics and the limit tensor field of Part 36, in the
accepted times `t`), `Ψ` a diffeomorphism of the model cylinder onto `N`, and `c > 0`. The
level time `s` corresponds to the accepted time `t = c (s - Tend)`. The family on the model
cylinder is

    cylinderLevelFamily Ψ c Tend A s = Ψ^* (c⁻¹ A (c (s - Tend))).

If `Ψ^* (c⁻¹ G (c (s - Tend)))` is the shrinking cylinder metric at the time `s`:

* `cylinderLevelFamily_symm`: symmetric tensors are sent to symmetric slices;
* **`cylinderLevelFamily_heat`**: solutions of `∂_t A = Δ_L A` for `G t` are sent to
  solutions of the Lichnerowicz heat equation on the shrinking cylinder (`CylinderHeatAt`);
* **`cylinderLevelFamily_norm`**: the norm on the shrinking cylinder at the time `s` is the
  norm of `A t` in the metric `G t` at the image point;
* **`cylinderLevelFamily_heightInvariant`**: if the covariant derivative of `A t` along the
  image of the axial field vanishes on all vectors, the slice is `HeightInvariant`;
* **`cylinderLevelFamily_jointSmooth`**: a family jointly smooth over the accepted times
  `(lo, 0)` is sent to a family jointly smooth before `Tend` (`CylinderJointSmoothBefore`),
  when the times `c (s - Tend)`, `s ∈ (0, Tend)`, lie in `(lo, 0)`. -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff BigOperators Topology
namespace BryantVerification.CylinderTensor
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.CheegerGromovCompactness
open BryantVerification.Angular BryantVerification.CylinderVector BryantVerification.Killing
open BryantVerification.UpstreamAdapter BryantVerification.TensorChart
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 2400000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
local notation "S" => SpatialNeckSphere
local notation "Cyl" => SpatialNeckCylinder
local notation "Ic" => SpatialNeckCylinderModel
local notation "E₂" => EuclideanSpace ℝ (Fin 2)

/-- The covariant derivative of a two-tensor field on the cylinder is its first covariant
derivative in the sense of the library. -/
theorem cylinder_metricNabla_eq_covDeriv_one (q : SmoothRiemannianMetric Ic Cyl)
    (A : CylinderTwoTensor) (x : Cyl) (vs : Fin 3 → TangentSpace Ic x) :
    metricNabla0S q A x vs = covDerivOfField q A 1 x vs := by
  rw [covDerivOfField_succ, metricCovDerivStep_apply]
  rfl

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N]
  [IsManifold (model 3) ∞ N] [T2Space N] [SigmaCompactSpace N]

omit [T2Space N] [SigmaCompactSpace N] in
/-- The norm of a two-tensor field is unchanged when the metric and the tensor are multiplied
by the same positive constant. -/
theorem metricTensorNorm_scale_smul (G : SmoothRiemannianMetric (model 3) N) {c : ℝ}
    (hc : 0 < c) (A : Tensor0SField (I := model 3) (M := N) (n := ∞) 2) (y : N) :
    metricTensorNorm (scaleMetric c hc G) (c • A) y = metricTensorNorm G A y := by
  unfold metricTensorNorm
  change Real.sqrt (normSq0S (scaleMetric c hc G) y 2 (c • A y)) = _
  rw [normSq0S_scale, DifferentialGeometry.Tensor0SBundle.normSq0S_smul G c (A y), ← mul_assoc,
    ← mul_pow, inv_mul_cancel₀ hc.ne']
  simp only [one_pow, one_mul]

/-- **The family on the model cylinder in the level time**: the pullback by `Ψ` of
`c⁻¹ A (c (s - Tend))`. -/
def cylinderLevelFamily (Ψ : Cyl ≃ₘ⟮Ic, model 3⟯ N) (c Tend : ℝ)
    (A : ℝ → Tensor0SField (I := model 3) (M := N) (n := ∞) 2) (s : ℝ) : CylinderTwoTensor :=
  pullbackTensor02FieldCross Ψ (c⁻¹ • A (c*(s-Tend)))

omit [T2Space N] [SigmaCompactSpace N] in
/-- The value of the family on two vectors. -/
theorem cylinderLevelFamily_apply (Ψ : Cyl ≃ₘ⟮Ic, model 3⟯ N) (c Tend : ℝ)
    (A : ℝ → Tensor0SField (I := model 3) (M := N) (n := ∞) 2) (s : ℝ) (x : Cyl)
    (v w : TangentSpace Ic x) :
    cylinderLevelFamily Ψ c Tend A s x (vec2 v w) =
      c⁻¹ * A (c*(s-Tend)) (Ψ x)
        (vec2 (mfderiv Ic (model 3) Ψ x v) (mfderiv Ic (model 3) Ψ x w)) := by
  unfold cylinderLevelFamily
  rw [pullbackTensorCross_pair]
  rfl

omit [T2Space N] [SigmaCompactSpace N] in
/-- Symmetric tensors give symmetric slices. -/
theorem cylinderLevelFamily_symm (Ψ : Cyl ≃ₘ⟮Ic, model 3⟯ N) (c Tend : ℝ)
    (A : ℝ → Tensor0SField (I := model 3) (M := N) (n := ∞) 2) (s : ℝ)
    (hA : ∀ (y : N) (v w : TangentSpace (model 3) y),
      A (c*(s-Tend)) y (vec2 v w) = A (c*(s-Tend)) y (vec2 w v)) :
    SymmetricSlice (cylinderLevelFamily Ψ c Tend A s) := by
  intro x v w
  rw [cylinderLevelFamily_apply, cylinderLevelFamily_apply, hA]

omit [SigmaCompactSpace N] in
/-- **The Lichnerowicz heat equation on the shrinking cylinder.** -/
theorem cylinderLevelFamily_heat (Ψ : Cyl ≃ₘ⟮Ic, model 3⟯ N)
    (G : ℝ → SmoothRiemannianMetric (model 3) N)
    (A : ℝ → Tensor0SField (I := model 3) (M := N) (n := ∞) 2) {c Tend s : ℝ} (hc : 0 < c)
    (hs : s < 1)
    (hmetric : Diffeomorph.pullbackMetricCross
      (scaleMetric c⁻¹ (inv_pos.mpr hc) (G (c*(s-Tend)))) Ψ = shrinkingCylinderMetric s hs)
    (hheat : ∀ (y : N) (v w : TangentSpace (model 3) y),
      HasDerivAt (fun τ => A τ y (vec2 v w))
        (tensorLichnerowiczAt (G (c*(s-Tend))) (A (c*(s-Tend))) y v w) (c*(s-Tend))) :
    CylinderHeatAt (cylinderLevelFamily Ψ c Tend A) s hs := by
  intro x v w
  have hbase : ∀ v' w' : TangentSpace (model 3) (Ψ x),
      HasDerivAt (fun σ => (c⁻¹ • A (c*(σ-Tend))) (Ψ x) (vec2 v' w'))
        (tensorLichnerowiczGen (scaleMetric c⁻¹ (inv_pos.mpr hc) (G (c*(s-Tend))))
          (c⁻¹ • A (c*(s-Tend))) (Ψ x) v' w') s := by
    intro v' w'
    have hL : tensorLichnerowiczGen (scaleMetric c⁻¹ (inv_pos.mpr hc) (G (c*(s-Tend))))
        (c⁻¹ • A (c*(s-Tend))) (Ψ x) v' w' =
        tensorLichnerowiczAt (G (c*(s-Tend))) (A (c*(s-Tend))) (Ψ x) v' w' :=
      tensorLichnerowiczAt_scale c⁻¹ (inv_pos.mpr hc) (G (c*(s-Tend))) (A (c*(s-Tend))) (Ψ x)
        v' w'
    rw [hL]
    have hin : HasDerivAt (fun σ : ℝ => c*(σ-Tend)) c s := by
      have h := ((hasDerivAt_id s).sub_const Tend).const_mul c
      rw [mul_one] at h
      exact h
    have hmul := ((hheat (Ψ x) v' w').comp s hin).const_mul c⁻¹
    have hval : c⁻¹ * (tensorLichnerowiczAt (G (c*(s-Tend))) (A (c*(s-Tend))) (Ψ x) v' w' * c) =
        tensorLichnerowiczAt (G (c*(s-Tend))) (A (c*(s-Tend))) (Ψ x) v' w' := by
      field_simp
    rw [hval] at hmul
    exact hmul
  have hh := tensor_heat_pullbackCross
    (fun σ => scaleMetric c⁻¹ (inv_pos.mpr hc) (G (c*(σ-Tend))))
    (fun σ => c⁻¹ • A (c*(σ-Tend))) Ψ (t := s) (x := x) hbase v w
  simp only [hmetric] at hh
  exact hh

omit [T2Space N] [SigmaCompactSpace N] in
/-- **The norm of the slices on the shrinking cylinder.** -/
theorem cylinderLevelFamily_norm (Ψ : Cyl ≃ₘ⟮Ic, model 3⟯ N)
    (G : ℝ → SmoothRiemannianMetric (model 3) N)
    (A : ℝ → Tensor0SField (I := model 3) (M := N) (n := ∞) 2) {c Tend s : ℝ} (hc : 0 < c)
    (hs : s < 1)
    (hmetric : Diffeomorph.pullbackMetricCross
      (scaleMetric c⁻¹ (inv_pos.mpr hc) (G (c*(s-Tend)))) Ψ = shrinkingCylinderMetric s hs)
    (x : Cyl) :
    Real.sqrt (normSq0S (shrinkingCylinderMetric s hs) x 2
        (cylinderLevelFamily Ψ c Tend A s x)) =
      metricTensorNorm (G (c*(s-Tend))) (A (c*(s-Tend))) (Ψ x) := by
  have h1 := metricTensorNorm_pullbackCross (scaleMetric c⁻¹ (inv_pos.mpr hc) (G (c*(s-Tend)))) Ψ
    (c⁻¹ • A (c*(s-Tend))) x
  rw [hmetric, metricTensorNorm_scale_smul] at h1
  exact h1

omit [SigmaCompactSpace N] in
/-- **Height invariance of the slices** from the vanishing of the covariant derivative along
the image of the axial field. -/
theorem cylinderLevelFamily_heightInvariant (Ψ : Cyl ≃ₘ⟮Ic, model 3⟯ N)
    (G : ℝ → SmoothRiemannianMetric (model 3) N)
    (A : ℝ → Tensor0SField (I := model 3) (M := N) (n := ∞) 2) {c Tend s : ℝ} (hc : 0 < c)
    (hs : s < 1)
    (hmetric : Diffeomorph.pullbackMetricCross
      (scaleMetric c⁻¹ (inv_pos.mpr hc) (G (c*(s-Tend)))) Ψ = shrinkingCylinderMetric s hs)
    (hpar : ∀ (x : Cyl) (v w : TangentSpace (model 3) (Ψ x)),
      covDerivOfField (G (c*(s-Tend))) (A (c*(s-Tend))) 1 (Ψ x)
        (Fin.cons (mfderiv Ic (model 3) Ψ x (axisSection x)) (vec2 v w) :
          Fin 3 → TangentSpace (model 3) (Ψ x)) = 0) :
    HeightInvariant (cylinderLevelFamily Ψ c Tend A s) := by
  have hs' : (0:ℝ) < 2*(1-s) := by linarith
  refine heightInvariant_of_nabla_axis (scaleMetric (2*(1-s)) hs' roundAngularMetric) _
    fun x v => ?_
  have hslots : (fun q => mfderiv Ic (model 3) Ψ x
      ((Fin.cons (axisSection x) v : Fin 3 → TangentSpace Ic x) q)) =
      (Fin.cons (mfderiv Ic (model 3) Ψ x (axisSection x))
        (vec2 (mfderiv Ic (model 3) Ψ x (v 0)) (mfderiv Ic (model 3) Ψ x (v 1))) :
        Fin 3 → TangentSpace (model 3) (Ψ x)) := by
    funext q
    fin_cases q <;> rfl
  change metricNabla0S (shrinkingCylinderMetric s hs) (cylinderLevelFamily Ψ c Tend A s) x _ = 0
  rw [cylinder_metricNabla_eq_covDeriv_one, ← hmetric]
  unfold cylinderLevelFamily
  rw [covDerivOfField_pullbackCross _ Ψ _ (c⁻¹ • A (c*(s-Tend)))
      (pullbackTensor02FieldCross_apply Ψ _) 1 x _, hslots, ← metricNabla0S_eq_covDeriv_one,
    metricNabla0S_scaleMetric_apply, metricNabla0S_smul]
  change c⁻¹ * metricNabla0S (G (c*(s-Tend))) (A (c*(s-Tend))) (Ψ x) _ = 0
  rw [metricNabla0S_eq_covDeriv_one, hpar, mul_zero]

omit [T2Space N] [SigmaCompactSpace N] in
/-- **Joint smoothness of the family before `Tend`.** -/
theorem cylinderLevelFamily_jointSmooth (Ψ : Cyl ≃ₘ⟮Ic, model 3⟯ N)
    (A : ℝ → Tensor0SField (I := model 3) (M := N) (n := ∞) 2) {c Tend lo : ℝ}
    (hA : ∀ x : ℝ × N, x.1 ∈ Ioo lo (0:ℝ) →
      ContMDiffAt (𝓘(ℝ, ℝ).prod (model 3))
        ((model 3).prod 𝓘(ℝ, Tensor0SModel 2 ℝ (Model 3))) ∞
        (fun x : ℝ × N => TotalSpace.mk' (Tensor0SModel 2 ℝ (Model 3))
          (E := fun x : N => Tensor0SSpace 2 (model 3) x) x.2 (A x.1 x.2)) x)
    (htime : ∀ s ∈ Ioo (0:ℝ) Tend, c*(s-Tend) ∈ Ioo lo (0:ℝ)) :
    CylinderJointSmoothBefore Tend (cylinderLevelFamily Ψ c Tend A) := by
  classical
  intro z hz
  apply ContMDiffAt.contMDiffWithinAt
  let b := Module.finBasis ℝ (E₂ × ℝ)
  have hx₀ : z.2 ∈ (trivializationAt (E₂ × ℝ) (TangentSpace Ic) z.2).baseSet :=
    mem_baseSet_trivializationAt _ _ _
  have hbase : ContMDiffAt (𝓘(ℝ, ℝ).prod Ic) (model 3) ∞ (fun p : ℝ × Cyl => Ψ p.2) z :=
    Ψ.contMDiff.contMDiffAt.comp z contMDiffAt_snd
  have hfam : ContMDiffAt (𝓘(ℝ, ℝ).prod Ic)
      ((model 3).prod 𝓘(ℝ, Tensor0SModel 2 ℝ (Model 3))) ∞
      (fun p : ℝ × Cyl => TotalSpace.mk' (Tensor0SModel 2 ℝ (Model 3))
        (E := fun x : N => Tensor0SSpace 2 (model 3) x) (Ψ p.2)
        (A (c*(p.1-Tend)) (Ψ p.2))) z := by
    have h1 := hA (c*(z.1-Tend), Ψ z.2) (htime z.1 hz.1)
    have h2 : ContMDiffAt (𝓘(ℝ, ℝ).prod Ic) (𝓘(ℝ, ℝ).prod (model 3)) ∞
        (fun p : ℝ × Cyl => (c*(p.1-Tend), Ψ p.2)) z :=
      (contMDiffAt_const.mul (contMDiffAt_fst.sub contMDiffAt_const)).prodMk hbase
    exact h1.comp z h2
  have hvec : ∀ k, ContMDiffAt (𝓘(ℝ, ℝ).prod Ic) (model 3).tangent ∞
      (fun p : ℝ × Cyl => (⟨Ψ p.2, mfderiv Ic (model 3) Ψ p.2
        (trivFromE Ic z.2 p.2 (b k))⟩ : TangentBundle (model 3) N)) z := by
    intro k
    have h0 : ContMDiffAt (𝓘(ℝ, ℝ).prod Ic) (Ic).tangent ∞
        (fun p : ℝ × Cyl => (⟨p.2, trivFromE Ic z.2 p.2 (b k)⟩ : TangentBundle Ic Cyl)) z :=
      (frameField_contMDiffAt z.2 (b k) hx₀).comp z contMDiffAt_snd
    exact tangentFixed_contMDiffAt Ψ.contMDiff h0
  have hcomp : ∀ ij : Fin (Module.finrank ℝ (E₂ × ℝ)) × Fin (Module.finrank ℝ (E₂ × ℝ)),
      ContMDiffAt (𝓘(ℝ, ℝ).prod Ic) 𝓘(ℝ, ℝ) ∞
        (fun p : ℝ × Cyl => cylinderLevelFamily Ψ c Tend A p.1 p.2
          (vec2 (trivFromE Ic z.2 p.2 (b ij.1)) (trivFromE Ic z.2 p.2 (b ij.2)))) z := by
    intro ij
    have hev := TensorMultilinear.contMDiffWithinAt_section_apply_base 2 (s := univ)
      (fun p : ℝ × Cyl => Ψ p.2) hbase.contMDiffWithinAt
      (fun p => A (c*(p.1-Tend)) (Ψ p.2)) hfam.contMDiffWithinAt
      (fun i p => mfderiv Ic (model 3) Ψ p.2
        (trivFromE Ic z.2 p.2 (b (if i = 0 then ij.1 else ij.2))))
      (fun i => (hvec _).contMDiffWithinAt)
    have hmul := (contMDiffAt_const (c := c⁻¹)).mul (contMDiffWithinAt_univ.mp hev)
    refine hmul.congr_of_eventuallyEq (Eventually.of_forall fun p => ?_)
    change cylinderLevelFamily Ψ c Tend A p.1 p.2
        (vec2 (trivFromE Ic z.2 p.2 (b ij.1)) (trivFromE Ic z.2 p.2 (b ij.2))) =
      c⁻¹ * A (c*(p.1-Tend)) (Ψ p.2) (fun i => mfderiv Ic (model 3) Ψ p.2
        (trivFromE Ic z.2 p.2 (b (if i = 0 then ij.1 else ij.2))))
    rw [cylinderLevelFamily_apply]
    refine congrArg (fun vs => c⁻¹ * A (c*(p.1-Tend)) (Ψ p.2) vs) ?_
    funext i
    fin_cases i <;> rfl
  have hmain := chartTensor_contMDiffAt b z.2 (f := fun p : ℝ × Cyl => p.2)
    (c := fun p ij => cylinderLevelFamily Ψ c Tend A p.1 p.2
      (vec2 (trivFromE Ic z.2 p.2 (b ij.1)) (trivFromE Ic z.2 p.2 (b ij.2))))
    (p₀ := z) contMDiffAt_snd hcomp hx₀
  refine hmain.congr_of_eventuallyEq ?_
  have hopen : ∀ᶠ p : ℝ × Cyl in 𝓝 z,
      p.2 ∈ (trivializationAt (E₂ × ℝ) (TangentSpace Ic) z.2).baseSet :=
    continuous_snd.continuousAt.eventually
      ((trivializationAt (E₂ × ℝ) (TangentSpace Ic) z.2).open_baseSet.mem_nhds hx₀)
  filter_upwards [hopen] with p hp
  exact congrArg (fun T => TotalSpace.mk' (Tensor0SModel 2 ℝ (E₂ × ℝ))
    (E := fun x : Cyl => Tensor0SSpace 2 Ic x) p.2 T)
    (tensor_eq_chartTensorAt b z.2 hp (cylinderLevelFamily Ψ c Tend A p.1 p.2))

end BryantVerification.CylinderTensor
