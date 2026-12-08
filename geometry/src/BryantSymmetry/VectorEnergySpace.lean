import BryantSymmetry.WeightedVectorCoercivity
import Mathlib.Analysis.InnerProductSpace.Completion
import Mathlib.Analysis.Normed.Module.Completion

/-! The weighted connection-energy space, constructed by completing actual
compactly supported smooth vector fields. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators RealInnerProductSpace InnerProductSpace

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1200000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "dvol" g => riemannianVolumeMeasure (I := model 3) (M := M) g
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

def compactVectorFields : Submodule ℝ (SmoothVectorField M) where
  carrier := {W | HasCompactSupport (W : ∀ x, TangentSpace (model 3) x)}
  zero_mem' := HasCompactSupport.zero
  add_mem' := fun hU hV => hU.add hV
  smul_mem' := by
    intro c W hW
    change HasCompactSupport (fun x => c • W x)
    exact hW.smul_left (f := fun _ : M => c)

/-- Tests carry the geometry as parameters, so their norm is the weighted
connection-energy norm for that geometry. -/
def VectorEnergyTest (_g : SmoothRiemannianMetric (model 3) M)
    (_f : C^∞⟮model 3, M; ℝ⟯) : Type _ := compactVectorFields (M := M)

instance (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) :
    AddCommGroup (VectorEnergyTest g f) := inferInstanceAs (AddCommGroup (compactVectorFields (M := M)))
instance (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) :
    Module ℝ (VectorEnergyTest g f) := inferInstanceAs (Module ℝ (compactVectorFields (M := M)))

def VectorEnergyTest.field {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (W : VectorEnergyTest g f) : SmoothVectorField M := W.1

omit [T2Space M] [SigmaCompactSpace M] in
theorem VectorEnergyTest.compactSupport {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (W : VectorEnergyTest g f) :
    HasCompactSupport (W.field : ∀ x, TangentSpace (model 3) x) := W.2

def vectorEnergyDensity (g : SmoothRiemannianMetric (model 3) M)
    (U V : SmoothVectorField M) (x : M) : ℝ :=
  ∑ i : Fin (Module.finrank ℝ (Model 3)),
    g.inner x ((LeviCivita g) U x (smoothOrthoFrame g x i x))
      ((LeviCivita g) V x (smoothOrthoFrame g x i x))

omit [T2Space M] [SigmaCompactSpace M] in
theorem vectorEnergyDensity_symm (g : SmoothRiemannianMetric (model 3) M)
    (U V : SmoothVectorField M) (x : M) :
    vectorEnergyDensity g U V x = vectorEnergyDensity g V U x := by
  apply Finset.sum_congr rfl
  intro i _
  exact g.symm x _ _

omit [T2Space M] [SigmaCompactSpace M] in
theorem vectorEnergyDensity_add (g : SmoothRiemannianMetric (model 3) M)
    (U V W : SmoothVectorField M) (x : M) :
    vectorEnergyDensity g (U + V) W x = vectorEnergyDensity g U W x + vectorEnergyDensity g V W x := by
  have hcov : (LeviCivita g) (U + V) x = (LeviCivita g) U x + (LeviCivita g) V x :=
    (LeviCivita g).isCovariantDerivativeOnUniv.add
    (U.mdifferentiableAt (x := x)) (V.mdifferentiableAt (x := x))
  unfold vectorEnergyDensity
  simp only [ContMDiffSection.coe_add]
  rw [hcov, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  simp only [add_apply, map_add]

omit [T2Space M] [SigmaCompactSpace M] in
theorem vectorEnergyDensity_smul (g : SmoothRiemannianMetric (model 3) M)
    (U V : SmoothVectorField M) (c : ℝ) (x : M) :
    vectorEnergyDensity g (c • U) V x = c * vectorEnergyDensity g U V x := by
  have hcov : (LeviCivita g) (c • U) x = c • (LeviCivita g) U x :=
    (LeviCivita g).isCovariantDerivativeOnUniv.smul_const c (U.mdifferentiableAt (x := x))
  unfold vectorEnergyDensity
  simp only [ContMDiffSection.coe_smul]
  rw [hcov, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  simp only [smul_apply, map_smul, smul_eq_mul]

omit [T2Space M] [SigmaCompactSpace M] in
theorem vectorEnergyDensity_polarization (g : SmoothRiemannianMetric (model 3) M)
    (U V : SmoothVectorField M) (x : M) :
    frobeniusSqGradVector g (U + V) x = frobeniusSqGradVector g U x +
      2 * vectorEnergyDensity g U V x + frobeniusSqGradVector g V x := by
  change vectorEnergyDensity g (U + V) (U + V) x = _
  rw [vectorEnergyDensity_add, vectorEnergyDensity_symm g U (U + V),
    vectorEnergyDensity_add, vectorEnergyDensity_symm g V (U + V),
    vectorEnergyDensity_add, vectorEnergyDensity_symm g V U]
  change vectorEnergyDensity g U U x + vectorEnergyDensity g U V x +
    (vectorEnergyDensity g U V x + vectorEnergyDensity g V V x) =
      vectorEnergyDensity g U U x + 2 * vectorEnergyDensity g U V x + vectorEnergyDensity g V V x
  ring

theorem integrable_vectorEnergyDensity (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (U V : SmoothVectorField M)
    (hU : HasCompactSupport (U : ∀ x, TangentSpace (model 3) x))
    (hV : HasCompactSupport (V : ∀ x, TangentSpace (model 3) x)) :
    Integrable (fun x => vectorEnergyDensity g U V x * Real.exp (-f x)) (dvol g) := by
  have hi (W : SmoothVectorField M) (hW : HasCompactSupport (W : ∀ x, TangentSpace (model 3) x)) :
      Integrable (fun x => frobeniusSqGradVector g W x * Real.exp (-f x)) (dvol g) :=
    Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
      ((continuous_vector_energy g f W).mul (Real.continuous_exp.comp f.contMDiff.continuous.neg))
      (compactSupport_vector_energy g W hW).mul_right
  apply (((hi (U + V) (hU.add hV)).sub (hi U hU)).sub (hi V hV)).div_const 2 |>.congr
  refine Eventually.of_forall fun x => ?_
  have hp := vectorEnergyDensity_polarization g U V x
  change (frobeniusSqGradVector g (U + V) x * Real.exp (-f x) -
    frobeniusSqGradVector g U x * Real.exp (-f x) -
      frobeniusSqGradVector g V x * Real.exp (-f x)) / 2 = _
  rw [hp]
  ring

def vectorEnergyPair (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (U V : SmoothVectorField M) : ℝ :=
  ∫ x, vectorEnergyDensity g U V x * Real.exp (-f x) ∂(dvol g)

instance (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) :
    PreInnerProductSpace.Core ℝ (VectorEnergyTest g f) where
  inner U V := vectorEnergyPair g f U.field V.field
  conj_inner_symm U V := by
    change vectorEnergyPair g f V.field U.field = vectorEnergyPair g f U.field V.field
    apply integral_congr_ae
    exact Eventually.of_forall fun x => by
      change vectorEnergyDensity g V.field U.field x * Real.exp (-f x) =
        vectorEnergyDensity g U.field V.field x * Real.exp (-f x)
      rw [vectorEnergyDensity_symm]
  re_inner_nonneg U := by
    apply integral_nonneg
    intro x
    exact mul_nonneg (Finset.sum_nonneg fun _ _ => metric_inner_self_nonneg g x _) (Real.exp_pos _).le
  add_left U V W := by
    change vectorEnergyPair g f (U.field + V.field) W.field = _
    unfold vectorEnergyPair
    simp_rw [vectorEnergyDensity_add, add_mul]
    exact integral_add (integrable_vectorEnergyDensity g f U.field W.field U.compactSupport W.compactSupport)
      (integrable_vectorEnergyDensity g f V.field W.field V.compactSupport W.compactSupport)
  smul_left U V c := by
    change vectorEnergyPair g f (c • U.field) V.field = c * vectorEnergyPair g f U.field V.field
    unfold vectorEnergyPair
    simp_rw [vectorEnergyDensity_smul, mul_assoc]
    exact integral_const_mul c _

instance (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) :
    SeminormedAddCommGroup (VectorEnergyTest g f) := InnerProductSpace.Core.toSeminormedAddCommGroup (𝕜 := ℝ)
instance (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) :
    InnerProductSpace ℝ (VectorEnergyTest g f) := InnerProductSpace.ofCore _

/-- The actual Hilbert completion of compactly supported smooth fields in
the weighted connection energy. -/
abbrev VectorEnergySpace (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) := UniformSpace.Completion (VectorEnergyTest g f)

def VectorEnergyTest.toEnergy {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} : VectorEnergyTest g f →L[ℝ] VectorEnergySpace g f :=
  UniformSpace.Completion.toComplL

theorem VectorEnergyTest.inner_toEnergy {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (U V : VectorEnergyTest g f) :
    ⟪U.toEnergy, V.toEnergy⟫_ℝ = vectorEnergyPair g f U.field V.field :=
  UniformSpace.Completion.inner_coe U V

theorem VectorEnergyTest.norm_sq {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (U : VectorEnergyTest g f) :
    ‖U‖ ^ 2 = ∫ x, frobeniusSqGradVector g U.field x * Real.exp (-f x) ∂(dvol g) := by
  rw [← real_inner_self_eq_norm_sq]
  rfl

theorem VectorEnergyTest.norm_toEnergy {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (U : VectorEnergyTest g f) : ‖U.toEnergy‖ = ‖U‖ :=
  UniformSpace.Completion.norm_coe U

end BryantVerification.VectorTransport
