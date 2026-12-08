import BryantSymmetry.CGHWeakLieCoordinates

/-! Straightening the axial field of the classified cylinder, and axial invariance of the
CGH limit in one chart.

For a manifold `N` identified with the cylinder by `e`, a chart at `α` and a sphere chart at
`θ`, the cylinder coordinates `w = (sphere chart, axial coordinate)` give the map
`Ψ(w) = chart_α (e (σ⁻¹(w₀, w₁), w₂))` with explicit inverse `Ξ`. Both are smooth on open
sets, and `DΨ(w) e₂` is the image of `∂z`, i.e. the chart coordinates of the axial field: `Ψ`
straightens that field. Combined with the weak Lie identity of the CGH limit: in every common
chart, in cylinder coordinates, the limit field does not change along axial segments. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "E2" => EuclideanSpace ℝ (Fin 2)
local notation "ST" => WithLp 2 (ℝ × E3)

section Coordinates

/-- The first two coordinates, as a point of the plane. -/
def planeCoord : Model 3 →L[ℝ] E2 :=
  (EuclideanSpace.equiv (Fin 2) ℝ).symm.toContinuousLinearMap.comp
    (ContinuousLinearMap.pi ![ContinuousLinearMap.proj 0, ContinuousLinearMap.proj 1])

/-- A point of the plane and an axial coordinate, as a point of `Model 3`. -/
def planeAxisCoord : E2 × ℝ →L[ℝ] Model 3 :=
  ContinuousLinearMap.pi ![(EuclideanSpace.proj 0).comp (ContinuousLinearMap.fst ℝ E2 ℝ),
    (EuclideanSpace.proj 1).comp (ContinuousLinearMap.fst ℝ E2 ℝ), ContinuousLinearMap.snd ℝ E2 ℝ]

theorem planeAxisCoord_planeCoord (w : Model 3) : planeAxisCoord (planeCoord w, w 2) = w := by
  funext i
  fin_cases i <;> rfl

theorem planeCoord_planeAxisCoord (p : E2) (z : ℝ) : planeCoord (planeAxisCoord (p, z)) = p := by
  ext i
  fin_cases i <;> rfl

theorem planeAxisCoord_two (p : E2) (z : ℝ) : planeAxisCoord (p, z) 2 = z := rfl

theorem planeCoord_basis_two : planeCoord (localModelBasis 2) = 0 := by
  ext i
  fin_cases i <;> simp [planeCoord, localModelBasis]

end Coordinates

section Triv
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]

/-- The chart trivialization of the differential of a map from a vector space is the
derivative of the map in the chart. -/
theorem trivToE_mfderiv_eq_fderiv' {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
    {F : A → M} {z : A} (hF : MDifferentiableAt 𝓘(ℝ, A) I F z) {p : M}
    (hp : F z ∈ (chartAt H p).source) (w : A) :
    trivToE (I := I) p (F z) (mfderiv 𝓘(ℝ, A) I F z w)
      = fderiv ℝ ((extChartAt I p) ∘ F) z w := by
  have hcomp := mfderiv_comp_apply (I := 𝓘(ℝ, A)) (I' := I) (I'' := 𝓘(ℝ, E)) (x := z)
    (f := F) (g := (↑(extChartAt I p) : M → E)) (mdifferentiableAt_extChartAt (I := I) hp) hF w
  rw [trivToE, TangentBundle.continuousLinearMapAt_trivializationAt (I := I)
    (x₀ := p) (x := F z) hp, ← mfderiv_eq_fderiv]
  exact hcomp.symm

end Triv

section Cylinder

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N]

attribute [local instance] cghSupCharted cghSup_isManifold

omit [IsManifold I3 ∞ N] [T2Space N] in
theorem cghSupEquiv_symm_apply' [IsManifold (𝓡 3) ∞ N] (x : N) : (cghSupEquiv N).symm x = x :=
  rfl

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N) (α : N)
  (θ : SpatialNeckSphere)

/-- From cylinder coordinates to the cylinder. -/
def cylCoordInv (w : Model 3) : SpatialNeckCylinder :=
  ((extChartAt (𝓡 2) θ).symm (planeCoord w), w 2)

/-- From the cylinder to cylinder coordinates. -/
def cylCoord (q : SpatialNeckCylinder) : Model 3 :=
  planeAxisCoord (extChartAt (𝓡 2) θ q.1, q.2)

/-- The straightening map, from cylinder coordinates to the chart at `α`. -/
def cylPsi (w : Model 3) : Model 3 :=
  extChartAt (model 3) α ((cghSupEquiv N).symm (e (cylCoordInv θ w)))

/-- Its inverse, from the chart at `α` to cylinder coordinates. -/
def cylXi (y : Model 3) : Model 3 :=
  cylCoord θ (e.symm (cghSupEquiv N ((extChartAt (model 3) α).symm y)))

/-- The domain of `cylPsi`. -/
def cylDomain' : Set (Model 3) :=
  {w | planeCoord w ∈ (extChartAt (𝓡 2) θ).target ∧
    (cghSupEquiv N).symm (e (cylCoordInv θ w)) ∈ (extChartAt (model 3) α).source}

/-- The domain of `cylXi`. -/
def cylDomain : Set (Model 3) :=
  {y | y ∈ (extChartAt (model 3) α).target ∧
    (e.symm (cghSupEquiv N ((extChartAt (model 3) α).symm y))).1 ∈ (extChartAt (𝓡 2) θ).source}

omit [IsManifold I3 ∞ N] [T2Space N] in
theorem cylCoord_cylCoordInv {w : Model 3} (hw : planeCoord w ∈ (extChartAt (𝓡 2) θ).target) :
    cylCoord θ (cylCoordInv θ w) = w := by
  simp only [cylCoord, cylCoordInv]
  rw [(extChartAt (𝓡 2) θ).right_inv hw]
  exact planeAxisCoord_planeCoord w

omit [IsManifold I3 ∞ N] [T2Space N] in
theorem cylCoordInv_cylCoord {q : SpatialNeckCylinder}
    (hq : q.1 ∈ (extChartAt (𝓡 2) θ).source) : cylCoordInv θ (cylCoord θ q) = q := by
  simp only [cylCoord, cylCoordInv, planeCoord_planeAxisCoord, planeAxisCoord_two]
  rw [(extChartAt (𝓡 2) θ).left_inv hq]

omit [IsManifold I3 ∞ N] [T2Space N] in
theorem isOpen_planeCoord_target :
    IsOpen {w : Model 3 | planeCoord w ∈ (extChartAt (𝓡 2) θ).target} :=
  (isOpen_extChartAt_target θ).preimage planeCoord.continuous

omit [IsManifold I3 ∞ N] [T2Space N] in
theorem contMDiffOn_cylCoordInv :
    ContMDiffOn 𝓘(ℝ, Model 3) SpatialNeckCylinderModel ∞ (cylCoordInv θ)
      {w | planeCoord w ∈ (extChartAt (𝓡 2) θ).target} := by
  have h1 : ContMDiffOn 𝓘(ℝ, Model 3) (𝓡 2) ∞
      (fun w : Model 3 => (extChartAt (𝓡 2) θ).symm (planeCoord w))
      {w | planeCoord w ∈ (extChartAt (𝓡 2) θ).target} :=
    (contMDiffOn_extChartAt_symm θ).comp planeCoord.contMDiff.contMDiffOn (fun w hw => hw)
  have h2 : ContMDiffOn 𝓘(ℝ, Model 3) 𝓘(ℝ, ℝ) ∞ (fun w : Model 3 => w 2)
      {w | planeCoord w ∈ (extChartAt (𝓡 2) θ).target} :=
    (ContinuousLinearMap.proj 2 : Model 3 →L[ℝ] ℝ).contMDiff.contMDiffOn
  exact h1.prodMk h2

omit [IsManifold I3 ∞ N] [T2Space N] in
theorem contMDiffOn_cylCoord :
    ContMDiffOn SpatialNeckCylinderModel 𝓘(ℝ, Model 3) ∞ (cylCoord θ)
      {q | q.1 ∈ (extChartAt (𝓡 2) θ).source} := by
  have h1 : ContMDiffOn SpatialNeckCylinderModel 𝓘(ℝ, E2) ∞
      (fun q : SpatialNeckCylinder => extChartAt (𝓡 2) θ q.1)
      {q | q.1 ∈ (extChartAt (𝓡 2) θ).source} :=
    (contMDiffOn_extChartAt (x := θ)).comp contMDiff_fst.contMDiffOn
      (fun q hq => by simpa [extChartAt_source] using hq)
  have h2 : ContMDiffOn SpatialNeckCylinderModel 𝓘(ℝ, ℝ) ∞
      (fun q : SpatialNeckCylinder => q.2) {q | q.1 ∈ (extChartAt (𝓡 2) θ).source} :=
    contMDiff_snd.contMDiffOn
  exact planeAxisCoord.contMDiff.comp_contMDiffOn (h1.prodMk_space h2)

omit [T2Space N] in
theorem contMDiffOn_cylLift :
    ContMDiffOn 𝓘(ℝ, Model 3) (model 3) ∞
      (fun w => (cghSupEquiv N).symm (e (cylCoordInv θ w)))
      {w | planeCoord w ∈ (extChartAt (𝓡 2) θ).target} :=
  ((cghSupEquiv N).symm.contMDiff.comp e.contMDiff).comp_contMDiffOn (contMDiffOn_cylCoordInv θ)

omit [T2Space N] in
theorem contDiffOn_cylPsi : ContDiffOn ℝ ∞ (cylPsi e α θ) (cylDomain' e α θ) := by
  rw [← contMDiffOn_iff_contDiffOn]
  have hφ := contMDiffOn_extChartAt (I := model 3) (x := α) (n := ∞)
  exact hφ.comp ((contMDiffOn_cylLift e θ).mono fun w hw => hw.1)
    (fun w hw => by have h := hw.2; rwa [extChartAt_source (I := model 3)] at h)

omit [T2Space N] in
theorem contDiffOn_cylXi : ContDiffOn ℝ ∞ (cylXi e α θ) (cylDomain e α θ) := by
  rw [← contMDiffOn_iff_contDiffOn]
  have hG : ContMDiffOn 𝓘(ℝ, Model 3) SpatialNeckCylinderModel ∞
      (fun y => e.symm (cghSupEquiv N ((extChartAt (model 3) α).symm y)))
      (extChartAt (model 3) α).target :=
    (e.symm.contMDiff.comp (cghSupEquiv N).contMDiff).comp_contMDiffOn
      (contMDiffOn_extChartAt_symm α)
  exact (contMDiffOn_cylCoord θ).comp (hG.mono fun y hy => hy.1) (fun y hy => hy.2)

omit [T2Space N] in
theorem isOpen_cylDomain' : IsOpen (cylDomain' e α θ) :=
  (contMDiffOn_cylLift e θ).continuousOn.isOpen_inter_preimage (isOpen_planeCoord_target θ)
    (isOpen_extChartAt_source (I := model 3) α)

omit [T2Space N] in
theorem isOpen_cylDomain : IsOpen (cylDomain e α θ) := by
  have hc : ContinuousOn
      (fun y => (e.symm (cghSupEquiv N ((extChartAt (model 3) α).symm y))).1)
      (extChartAt (model 3) α).target :=
    continuous_fst.comp_continuousOn
      ((e.symm.continuous.comp (cghSupEquiv N).continuous).comp_continuousOn
        (continuousOn_extChartAt_symm α))
  exact hc.isOpen_inter_preimage (isOpen_extChartAt_target α) (isOpen_extChartAt_source θ)

omit [T2Space N] in
theorem cylXi_cylPsi {w : Model 3} (hw : w ∈ cylDomain' e α θ) :
    cylXi e α θ (cylPsi e α θ w) = w := by
  simp only [cylXi, cylPsi]
  rw [(extChartAt (model 3) α).left_inv hw.2, Diffeomorph.apply_symm_apply,
    Diffeomorph.symm_apply_apply]
  exact cylCoord_cylCoordInv θ hw.1

omit [T2Space N] in
theorem cylPsi_cylXi {y : Model 3} (hy : y ∈ cylDomain e α θ) :
    cylPsi e α θ (cylXi e α θ y) = y := by
  simp only [cylXi, cylPsi]
  rw [cylCoordInv_cylCoord θ hy.2, Diffeomorph.apply_symm_apply, Diffeomorph.symm_apply_apply]
  exact (extChartAt (model 3) α).right_inv hy.1

omit [T2Space N] in
theorem mapsTo_cylPsi : MapsTo (cylPsi e α θ) (cylDomain' e α θ) (cylDomain e α θ) := by
  intro w hw
  refine ⟨(extChartAt (model 3) α).map_source hw.2, ?_⟩
  show (e.symm (cghSupEquiv N ((extChartAt (model 3) α).symm
    (extChartAt (model 3) α ((cghSupEquiv N).symm (e (cylCoordInv θ w))))))).1 ∈ _
  rw [(extChartAt (model 3) α).left_inv hw.2, Diffeomorph.apply_symm_apply,
    Diffeomorph.symm_apply_apply]
  exact (extChartAt (𝓡 2) θ).map_target hw.1

omit [T2Space N] in
theorem mapsTo_cylXi : MapsTo (cylXi e α θ) (cylDomain e α θ) (cylDomain' e α θ) := by
  intro y hy
  refine ⟨?_, ?_⟩
  · show planeCoord (planeAxisCoord (extChartAt (𝓡 2) θ
      (e.symm (cghSupEquiv N ((extChartAt (model 3) α).symm y))).1,
      (e.symm (cghSupEquiv N ((extChartAt (model 3) α).symm y))).2)) ∈ _
    rw [planeCoord_planeAxisCoord]
    exact (extChartAt (𝓡 2) θ).map_source hy.2
  · show (cghSupEquiv N).symm (e (cylCoordInv θ (cylCoord θ
      (e.symm (cghSupEquiv N ((extChartAt (model 3) α).symm y)))))) ∈ _
    rw [cylCoordInv_cylCoord θ hy.2, Diffeomorph.apply_symm_apply, Diffeomorph.symm_apply_apply]
    exact (extChartAt (model 3) α).map_target hy.1

omit [IsManifold I3 ∞ N] [T2Space N] in
/-- The cylinder coordinates send the third coordinate direction to `∂z`. -/
theorem mfderiv_cylCoordInv_axis {w : Model 3}
    (hw : planeCoord w ∈ (extChartAt (𝓡 2) θ).target) :
    mfderiv 𝓘(ℝ, Model 3) SpatialNeckCylinderModel (cylCoordInv θ) w (localModelBasis 2) =
      ((0, 1) : TangentSpace SpatialNeckCylinderModel (cylCoordInv θ w)) := by
  have hκ : MDifferentiableAt 𝓘(ℝ, E2) (𝓡 2) (extChartAt (𝓡 2) θ).symm (planeCoord w) :=
    (((contMDiffOn_extChartAt_symm (n := ∞) θ) _ hw).contMDiffAt
      ((isOpen_extChartAt_target θ).mem_nhds hw)).mdifferentiableAt (by simp)
  have hpl : MDifferentiableAt 𝓘(ℝ, Model 3) 𝓘(ℝ, E2) planeCoord w := planeCoord.mdifferentiableAt
  have h1 : MDifferentiableAt 𝓘(ℝ, Model 3) (𝓡 2)
      (fun w : Model 3 => (extChartAt (𝓡 2) θ).symm (planeCoord w)) w := hκ.comp w hpl
  have h2 : MDifferentiableAt 𝓘(ℝ, Model 3) 𝓘(ℝ, ℝ) (fun w : Model 3 => w 2) w :=
    (ContinuousLinearMap.proj 2 : Model 3 →L[ℝ] ℝ).mdifferentiableAt
  have hf0 : mfderiv 𝓘(ℝ, Model 3) (𝓡 2)
      (fun w : Model 3 => (extChartAt (𝓡 2) θ).symm (planeCoord w)) w (localModelBasis 2) = 0 := by
    have hc := mfderiv_comp_apply (I := 𝓘(ℝ, Model 3)) (I' := 𝓘(ℝ, E2)) (I'' := 𝓡 2) (x := w)
      hκ hpl (localModelBasis 2)
    refine hc.trans ?_
    have hpd : mfderiv 𝓘(ℝ, Model 3) 𝓘(ℝ, E2) planeCoord w (localModelBasis 2) = 0 := by
      have hd : mfderiv 𝓘(ℝ, Model 3) 𝓘(ℝ, E2) planeCoord w = planeCoord := planeCoord.mfderiv_eq
      rw [hd]
      exact planeCoord_basis_two
    rw [hpd, map_zero]
  have hg1 : mfderiv 𝓘(ℝ, Model 3) 𝓘(ℝ, ℝ) (fun w : Model 3 => w 2) w (localModelBasis 2) = 1 := by
    have hd : mfderiv 𝓘(ℝ, Model 3) 𝓘(ℝ, ℝ) (fun w : Model 3 => w 2) w =
        (ContinuousLinearMap.proj 2 : Model 3 →L[ℝ] ℝ) :=
      (ContinuousLinearMap.proj 2 : Model 3 →L[ℝ] ℝ).mfderiv_eq
    rw [hd]
    show (ContinuousLinearMap.proj 2 : Model 3 →L[ℝ] ℝ) (localModelBasis 2) = 1
    simp [localModelBasis]
  have hprod := mfderiv_prodMk h1 h2
  have hfun : cylCoordInv θ =
      fun w : Model 3 => ((extChartAt (𝓡 2) θ).symm (planeCoord w), w 2) := rfl
  rw [hfun, hprod]
  exact Prod.ext hf0 hg1

omit [T2Space N] in
/-- **`Ψ` straightens the axial field.** -/
theorem cylPsi_straight {w : Model 3} (hw : w ∈ cylDomain' e α θ) :
    fderiv ℝ (cylPsi e α θ) w (localModelBasis 2) =
      localVectorCoordinates α (supAxisField e) (cylPsi e α θ w) := by
  set F : Model 3 → N := fun w => (cghSupEquiv N).symm (e (cylCoordInv θ w)) with hFdef
  have hFd : MDifferentiableAt 𝓘(ℝ, Model 3) (model 3) F w :=
    (((contMDiffOn_cylLift e θ) w hw.1).contMDiffAt
      ((isOpen_planeCoord_target θ).mem_nhds hw.1)).mdifferentiableAt (by simp)
  have hsrc : F w ∈ (chartAt (Model 3) α).source := by
    have h := hw.2
    rwa [extChartAt_source (I := model 3)] at h
  have htriv := trivToE_mfderiv_eq_fderiv' (I := model 3) hFd hsrc (localModelBasis 2)
  have hΨ : cylPsi e α θ = (extChartAt (model 3) α) ∘ F := rfl
  have hA : localVectorCoordinates α (supAxisField e) ((extChartAt (model 3) α ∘ F) w) =
      trivToE (model 3) α (F w) (supAxisField e (F w)) := by
    simp only [localVectorCoordinates, Function.comp_apply, chartE_section_repr_eq_trivToE]
    rw [(extChartAt (model 3) α).left_inv hw.2]
  rw [hΨ, ← htriv, hA]
  congr 1
  apply r17EuclideanEquiv.injective
  have hsup : r17EuclideanEquiv (supAxisField e (F w)) = classifiedAxisField e (F w) := by
    have ht := pullbackVector_transport (cghSupEquiv N) (classifiedAxisField e) (F w)
    rw [cghSupEquiv_mfderiv] at ht
    exact ht
  have hFw : F w = e (cylCoordInv θ w) := rfl
  rw [hsup, classifiedAxisField_apply, hFw, e.symm_apply_apply]
  have hcomp : (cghSupEquiv N : N → N) ∘ F = (e : SpatialNeckCylinder → N) ∘ cylCoordInv θ := rfl
  have hch := mfderiv_comp_apply (I := 𝓘(ℝ, Model 3)) (I' := model 3) (I'' := I3) (x := w)
    ((cghSupEquiv N).contMDiff.mdifferentiableAt (by simp)) hFd (localModelBasis 2)
  rw [hcomp, cghSupEquiv_mfderiv] at hch
  have hcd : MDifferentiableAt 𝓘(ℝ, Model 3) SpatialNeckCylinderModel (cylCoordInv θ) w :=
    (((contMDiffOn_cylCoordInv θ) w hw.1).contMDiffAt
      ((isOpen_planeCoord_target θ).mem_nhds hw.1)).mdifferentiableAt (by simp)
  have he := mfderiv_comp_apply (I := 𝓘(ℝ, Model 3)) (I' := SpatialNeckCylinderModel) (I'' := I3)
    (x := w) (e.contMDiff.mdifferentiableAt (by simp)) hcd (localModelBasis 2)
  rw [he, mfderiv_cylCoordInv_axis θ hw.1] at hch
  have hfin : ((r17EuclideanEquiv.symm.symm : Model 3 ≃L[ℝ] E3) : Model 3 →L[ℝ] E3)
      (mfderiv 𝓘(ℝ, Model 3) (model 3) F w (localModelBasis 2)) =
      r17EuclideanEquiv (mfderiv 𝓘(ℝ, Model 3) (model 3) F w (localModelBasis 2)) := rfl
  exact (hch.trans hfin).symm

/-- **The straightening of the axial field by cylinder coordinates.** -/
def cylStraightening : Straightening (localVectorCoordinates α (supAxisField e)) where
  O := cylDomain e α θ
  O' := cylDomain' e α θ
  Ψ := cylPsi e α θ
  Ξ := cylXi e α θ
  isOpen_O := isOpen_cylDomain e α θ
  isOpen_O' := isOpen_cylDomain' e α θ
  smooth_Ψ := contDiffOn_cylPsi e α θ
  smooth_Ξ := contDiffOn_cylXi e α θ
  smooth_a := fun _ hy => (supAxisField_coordinates_smoothAt e α hy.1).contDiffWithinAt
  mapsTo_Ψ := mapsTo_cylPsi e α θ
  mapsTo_Ξ := mapsTo_cylXi e α θ
  left_inv := fun _ hw => cylXi_cylPsi e α θ hw
  right_inv := fun _ hy => cylPsi_cylXi e α θ hy
  straight := fun _ hw => cylPsi_straight e α θ hw

omit [T2Space N] in
/-- Every chart point lies in the straightened domain of the sphere chart at the sphere
component of its preimage. -/
theorem mem_cylDomain {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    y ∈ cylDomain e α (e.symm (cghSupEquiv N ((extChartAt (model 3) α).symm y))).1 :=
  ⟨hy, mem_extChartAt_source _⟩

end Cylinder

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {τ₀ : ℝ}
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- **Axial invariance of the CGH limit in one chart (step 4).** From the soliton and an
escaping sequence alone, on the CGH data carrying the classified R21 cylinder: in every
common chart and on every connected compact set of the working cylinder, the fields with
uniform component C⁰ bounds of field and source converge along one subsequence to a
continuous `v`, the axes converge to `τ√C` times the axial field `A`, and in the cylinder
coordinates of any sphere chart the limit field is constant along every axial segment of the
working domain. -/
theorem steady_normalized_CGH_cylinder_invariance (h : SteadyNoncollapsed3 g f κ) (p : M)
    (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop) :
    ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
        (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
        (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
        (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
        (mark : SpatialNeckSphere)
        (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M),
        e (mark, 0) = P.basepoint ∧
        (∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
          scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num))) ∧
        ∃ C : ℝ, 0 < C ∧
        ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3), y₀ ∈ (extChartAt (model 3) α).target →
        ∀ (b : OrthonormalBasis (Fin 3) ℝ E3),
        ∃ a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
        ∀ (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ),
        let U := fun k t => cghSupVector Phi k
          (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
        let Q := fun k t => cghSupVector Phi k
          (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
        let c := shiftedRealCoordinates b τ₀ y₀
        let A := localVectorCoordinates α (supAxisField e)
        ∀ (B S : ℝ), 0 ≤ B → 0 ≤ S →
        (∀ n k z, z ∈ parabolicCylinder a.radius →
          ‖vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ B) →
        (∀ n k z, z ∈ parabolicCylinder a.radius →
          ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ S) →
        ∀ K : Set ST, IsCompact K → IsPreconnected K → K ⊆ parabolicCylinder (a.radius/2) →
        ∀ σ₀ : ℕ → ℕ, StrictMono σ₀ →
        ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∃ v : ST → Model 3, ContinuousOn v K ∧
          (∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ₀ (σ n)))
            (U (co.φ (a.start+σ₀ (σ n))) (c z).1) (c z).2) atTop (𝓝 (v z))) ∧
          ∃ τ : ℝ, (τ = 1 ∨ τ = -1) ∧
          (∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ₀ (σ n)))
            (steadyCGHAxis h p x Phi (co.φ (a.start+σ₀ (σ n))) (c z).1) (c z).2) atTop
            (𝓝 ((τ * Real.sqrt C) • A (c z).2))) ∧
          ∀ (θ : SpatialNeckSphere) (q : ℝ × Model 3) (s : ℝ),
            (∀ r ∈ Icc (0:ℝ) 1, q + (r*s) • axialDir ∈ (cylStraightening e α θ).domain
              (modelDomain b τ₀ y₀ K (cylStraightening e α θ).O)) →
            (cylStraightening e α θ).field (fun x => v ((shiftedRealHomeomorph b τ₀ y₀).symm x))
              (q + s • axialDir) =
            (cylStraightening e α θ).field (fun x => v ((shiftedRealHomeomorph b τ₀ y₀).symm x))
              q := by
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,C,hC,H⟩ :=
    steady_normalized_CGH_weak_axial_invariance h p x hescape
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,C,hC,?_⟩
  intro τ₀ hτ₀ α y₀ hy₀ b
  obtain ⟨a,Ha⟩ := H τ₀ hτ₀ α y₀ hy₀ b
  refine ⟨a,?_⟩
  intro V d
  dsimp only
  intro B S hB hS hval hsource K hK hpre hKR σ₀ hσ₀
  have Hk := Ha V d
  dsimp only at Hk
  obtain ⟨σ,hσ,v,hvK,hvc,τ,hτ,hax,hweak⟩ := Hk B S hB hS hval hsource K hK hpre hKR σ₀ hσ₀
  refine ⟨σ,hσ,v,hvK,hvc,τ,hτ,hax,?_⟩
  intro θ q s hseg
  exact straightened_model_invariant (cylStraightening e α θ) hvK hweak hseg

end BryantVerification.VectorTransport
