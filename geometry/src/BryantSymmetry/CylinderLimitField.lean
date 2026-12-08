import BryantSymmetry.CGHChartGluing

/-! The straightened field is the cylinder pullback of the limit.

For a chart point `y = Ψ w`, read chart coordinates `u` as a tangent vector of `N` and pull it
back by `e`: this is `cylVector e α y u`, a tangent vector of the cylinder. It is the image of
the straightened vector `DΞ(y) u` under the differential of the cylinder coordinates at `w`.
That differential, `(DΣ⁻¹(w₀,w₁)·(u₀,u₁), u₂)`, does not depend on the axial coordinate `w₂`.
Hence axial invariance of the straightened field is axial invariance of the pullback of the
limit to the cylinder, in the product splitting of its tangent spaces. -/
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

section Cylinder

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N) (α : N)
  (θ : SpatialNeckSphere)

/-- The pullback to the cylinder of the vector with chart coordinates `u` at the chart point
`y`. -/
def cylVector (y u : Model 3) :
    TangentSpace SpatialNeckCylinderModel (e.symm ((extChartAt (model 3) α).symm y)) :=
  mfderiv I3 SpatialNeckCylinderModel e.symm ((extChartAt (model 3) α).symm y)
    (r17EuclideanEquiv (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) u))

omit [T2Space N] in
/-- The inverse chart differentiates to the inverse trivialization. -/
theorem mfderiv_extChartAt_symm_eq_trivFromE {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (u : Model 3) :
    mfderiv 𝓘(ℝ, Model 3) (model 3) (extChartAt (model 3) α).symm y u =
      trivFromE (model 3) α ((extChartAt (model 3) α).symm y) u := by
  have hX : (extChartAt (model 3) α).symm y ∈ (chartAt (Model 3) α).source := by
    have h := (extChartAt (model 3) α).map_target hy
    rwa [extChartAt_source (I := model 3)] at h
  have h := TangentBundle.symmL_trivializationAt (I := model 3) (𝕜 := ℝ) hX
  rw [(extChartAt (model 3) α).right_inv hy, ModelWithCorners.range_eq_univ,
    mfderivWithin_univ] at h
  rw [trivFromE, h]
  rfl

omit [IsManifold I3 ∞ N] [T2Space N] in
/-- The differential of the cylinder coordinates in the product splitting. -/
theorem mfderiv_cylCoordInv_apply {w : Model 3}
    (hw : planeCoord w ∈ (extChartAt (𝓡 2) θ).target) (u : Model 3) :
    (mfderiv 𝓘(ℝ, Model 3) SpatialNeckCylinderModel (cylCoordInv θ) w u : E2 × ℝ) =
      (mfderiv 𝓘(ℝ, E2) (𝓡 2) (extChartAt (𝓡 2) θ).symm (planeCoord w) (planeCoord u), u 2) := by
  have hκ : MDifferentiableAt 𝓘(ℝ, E2) (𝓡 2) (extChartAt (𝓡 2) θ).symm (planeCoord w) :=
    (((contMDiffOn_extChartAt_symm (n := ∞) θ) _ hw).contMDiffAt
      ((isOpen_extChartAt_target θ).mem_nhds hw)).mdifferentiableAt (by simp)
  have hpl : MDifferentiableAt 𝓘(ℝ, Model 3) 𝓘(ℝ, E2) planeCoord w := planeCoord.mdifferentiableAt
  have h1 : MDifferentiableAt 𝓘(ℝ, Model 3) (𝓡 2)
      (fun w : Model 3 => (extChartAt (𝓡 2) θ).symm (planeCoord w)) w := hκ.comp w hpl
  have h2 : MDifferentiableAt 𝓘(ℝ, Model 3) 𝓘(ℝ, ℝ) (fun w : Model 3 => w 2) w :=
    (ContinuousLinearMap.proj 2 : Model 3 →L[ℝ] ℝ).mdifferentiableAt
  have hf : mfderiv 𝓘(ℝ, Model 3) (𝓡 2)
      (fun w : Model 3 => (extChartAt (𝓡 2) θ).symm (planeCoord w)) w u =
      mfderiv 𝓘(ℝ, E2) (𝓡 2) (extChartAt (𝓡 2) θ).symm (planeCoord w) (planeCoord u) := by
    have hc := mfderiv_comp_apply (I := 𝓘(ℝ, Model 3)) (I' := 𝓘(ℝ, E2)) (I'' := 𝓡 2) (x := w)
      hκ hpl u
    refine hc.trans ?_
    have hd : mfderiv 𝓘(ℝ, Model 3) 𝓘(ℝ, E2) planeCoord w = planeCoord := planeCoord.mfderiv_eq
    rw [hd]
    rfl
  have hg : mfderiv 𝓘(ℝ, Model 3) 𝓘(ℝ, ℝ) (fun w : Model 3 => w 2) w u = u 2 := by
    have hd : mfderiv 𝓘(ℝ, Model 3) 𝓘(ℝ, ℝ) (fun w : Model 3 => w 2) w =
        (ContinuousLinearMap.proj 2 : Model 3 →L[ℝ] ℝ) :=
      (ContinuousLinearMap.proj 2 : Model 3 →L[ℝ] ℝ).mfderiv_eq
    rw [hd]
    rfl
  have hprod := mfderiv_prodMk h1 h2
  have hfun : cylCoordInv θ =
      fun w : Model 3 => ((extChartAt (𝓡 2) θ).symm (planeCoord w), w 2) := rfl
  rw [hfun, hprod]
  exact Prod.ext hf hg

omit [T2Space N] in
/-- **The pullback of a chart vector is the cylinder image of the straightened vector.** -/
theorem cylVector_eq_mfderiv {w : Model 3} (hw : w ∈ cylDomain' e α θ) (u : Model 3) :
    (cylVector e α (cylPsi e α θ w) u : E2 × ℝ) =
      mfderiv 𝓘(ℝ, Model 3) SpatialNeckCylinderModel (cylCoordInv θ) w
        (fderiv ℝ (cylXi e α θ) (cylPsi e α θ w) u) := by
  set y := cylPsi e α θ w with hydef
  have hy : y ∈ cylDomain e α θ := mapsTo_cylPsi e α θ hw
  set X := (extChartAt (model 3) α).symm y with hXdef
  have hXi : cylXi e α θ y = w := cylXi_cylPsi e α θ hw
  -- differentiability
  have hφs : MDifferentiableAt 𝓘(ℝ, Model 3) (model 3) (extChartAt (model 3) α).symm y :=
    (((contMDiffOn_extChartAt_symm (n := ∞) α) y hy.1).contMDiffAt
      ((isOpen_extChartAt_target α).mem_nhds hy.1)).mdifferentiableAt (by simp)
  have hes : MDifferentiableAt I3 SpatialNeckCylinderModel e.symm X :=
    e.symm.contMDiff.mdifferentiableAt (by simp)
  have hsup : MDifferentiableAt (model 3) I3 (cghSupEquiv N) X :=
    (cghSupEquiv N).contMDiff.mdifferentiableAt (by simp)
  have hXid : MDifferentiableAt 𝓘(ℝ, Model 3) 𝓘(ℝ, Model 3) (cylXi e α θ) y :=
    ((((contDiffOn_cylXi e α θ).contDiffAt ((isOpen_cylDomain e α θ).mem_nhds hy)).contMDiffAt
      ).mdifferentiableAt (by simp))
  have hCd : MDifferentiableAt 𝓘(ℝ, Model 3) SpatialNeckCylinderModel (cylCoordInv θ)
      (cylXi e α θ y) := by
    rw [hXi]
    exact (((contMDiffOn_cylCoordInv θ) w hw.1).contMDiffAt
      ((isOpen_planeCoord_target θ).mem_nhds hw.1)).mdifferentiableAt (by simp)
  -- the composite agrees near `y` with `e⁻¹ ∘ id ∘ chart⁻¹`
  have hev : (cylCoordInv θ ∘ cylXi e α θ) =ᶠ[𝓝 y]
      ((e.symm : N → SpatialNeckCylinder) ∘ (cghSupEquiv N) ∘ (extChartAt (model 3) α).symm) := by
    filter_upwards [(isOpen_cylDomain e α θ).mem_nhds hy] with y' hy'
    exact cylCoordInv_cylCoord θ hy'.2
  have hL := mfderiv_comp_apply (I := 𝓘(ℝ, Model 3)) (I' := 𝓘(ℝ, Model 3))
    (I'' := SpatialNeckCylinderModel) (x := y) hCd hXid u
  have hEv : (mfderiv 𝓘(ℝ, Model 3) SpatialNeckCylinderModel
      (cylCoordInv θ ∘ cylXi e α θ) y u : E2 × ℝ) =
      mfderiv 𝓘(ℝ, Model 3) SpatialNeckCylinderModel
        ((e.symm : N → SpatialNeckCylinder) ∘ (cghSupEquiv N) ∘ (extChartAt (model 3) α).symm)
        y u := by
    rw [hev.mfderiv_eq]
    rfl
  have hR1 := mfderiv_comp_apply (I := 𝓘(ℝ, Model 3)) (I' := I3)
    (I'' := SpatialNeckCylinderModel) (x := y) (g := (e.symm : N → SpatialNeckCylinder))
    (f := (cghSupEquiv N : N → N) ∘ (extChartAt (model 3) α).symm) hes (hsup.comp y hφs) u
  have hR2 := mfderiv_comp_apply (I := 𝓘(ℝ, Model 3)) (I' := model 3) (I'' := I3) (x := y)
    (g := (cghSupEquiv N : N → N)) (f := (extChartAt (model 3) α).symm) hsup hφs u
  have hin : (r17EuclideanEquiv (trivFromE (model 3) α X u) : E3) =
      mfderiv (model 3) I3 (cghSupEquiv N) X
        (mfderiv 𝓘(ℝ, Model 3) (model 3) (extChartAt (model 3) α).symm y u) := by
    rw [cghSupEquiv_mfderiv, mfderiv_extChartAt_symm_eq_trivFromE α hy.1 u]
    rfl
  have hfin : ∀ p : Model 3, p = w →
      (mfderiv 𝓘(ℝ, Model 3) SpatialNeckCylinderModel (cylCoordInv θ) p
        (fderiv ℝ (cylXi e α θ) y u) : E2 × ℝ) =
      mfderiv 𝓘(ℝ, Model 3) SpatialNeckCylinderModel (cylCoordInv θ) w
        (fderiv ℝ (cylXi e α θ) y u) := by
    rintro p rfl
    rfl
  have hmf : mfderiv 𝓘(ℝ, Model 3) 𝓘(ℝ, Model 3) (cylXi e α θ) y u =
      fderiv ℝ (cylXi e α θ) y u := by
    rw [mfderiv_eq_fderiv]
    rfl
  calc (cylVector e α y u : E2 × ℝ)
      = mfderiv I3 SpatialNeckCylinderModel e.symm X
          (mfderiv (model 3) I3 (cghSupEquiv N) X
            (mfderiv 𝓘(ℝ, Model 3) (model 3) (extChartAt (model 3) α).symm y u)) :=
        congrArg (mfderiv I3 SpatialNeckCylinderModel e.symm X) hin
    _ = mfderiv 𝓘(ℝ, Model 3) SpatialNeckCylinderModel
          ((e.symm : N → SpatialNeckCylinder) ∘ (cghSupEquiv N) ∘ (extChartAt (model 3) α).symm)
          y u :=
        ((congrArg (mfderiv I3 SpatialNeckCylinderModel e.symm X) hR2.symm).trans hR1.symm)
    _ = mfderiv 𝓘(ℝ, Model 3) SpatialNeckCylinderModel (cylCoordInv θ ∘ cylXi e α θ) y u :=
        hEv.symm
    _ = mfderiv 𝓘(ℝ, Model 3) SpatialNeckCylinderModel (cylCoordInv θ) (cylXi e α θ y)
          (mfderiv 𝓘(ℝ, Model 3) 𝓘(ℝ, Model 3) (cylXi e α θ) y u) := hL
    _ = mfderiv 𝓘(ℝ, Model 3) SpatialNeckCylinderModel (cylCoordInv θ) (cylXi e α θ y)
          (fderiv ℝ (cylXi e α θ) y u) :=
        congrArg (mfderiv 𝓘(ℝ, Model 3) SpatialNeckCylinderModel (cylCoordInv θ)
          (cylXi e α θ y)) hmf
    _ = _ := hfin _ hXi

omit [T2Space N] in
/-- **Axial invariance of the pullback of the limit.** If the straightened vectors at `w` and
at `w + s e₂` agree, then so do the pullbacks to the cylinder of the chart vectors, in the
product splitting of the tangent spaces of the cylinder. -/
theorem cylVector_axial {w : Model 3} {s : ℝ} (hw : w ∈ cylDomain' e α θ)
    (hw' : w + s • localModelBasis 2 ∈ cylDomain' e α θ) {u u' : Model 3}
    (hfield : fderiv ℝ (cylXi e α θ) (cylPsi e α θ (w + s • localModelBasis 2)) u' =
      fderiv ℝ (cylXi e α θ) (cylPsi e α θ w) u) :
    (cylVector e α (cylPsi e α θ (w + s • localModelBasis 2)) u' : E2 × ℝ) =
      cylVector e α (cylPsi e α θ w) u := by
  rw [cylVector_eq_mfderiv e α θ hw', cylVector_eq_mfderiv e α θ hw, hfield,
    mfderiv_cylCoordInv_apply θ hw'.1, mfderiv_cylCoordInv_apply θ hw.1]
  have hpc : planeCoord (w + s • localModelBasis 2) = planeCoord w := by
    rw [map_add, map_smul, planeCoord_basis_two, smul_zero, add_zero]
  rw [hpc]

omit [T2Space N] in
/-- **The pullback of the limit to the cylinder does not depend on the axial coordinate.**
This is the form in which the axial invariance of the straightened field, as delivered by
`steady_normalized_CGH_cylinder_invariance` and `steady_normalized_CGH_common_subsequence`
(with `V = v ∘ c⁻¹`), reads on the cylinder. -/
theorem cylVector_axial_of_field {V : ℝ × Model 3 → Model 3} {Ω : Set (ℝ × Model 3)}
    {t : ℝ} {w : Model 3} {s : ℝ}
    (hseg : ∀ r ∈ Icc (0:ℝ) 1, ((t, w) + (r*s) • axialDir : ℝ × Model 3) ∈
      (cylStraightening e α θ).domain Ω)
    (hinv : (cylStraightening e α θ).field V ((t, w) + s • axialDir) =
      (cylStraightening e α θ).field V (t, w)) :
    (cylVector e α (cylPsi e α θ (w + s • localModelBasis 2))
        (V (t, cylPsi e α θ (w + s • localModelBasis 2))) : E2 × ℝ) =
      cylVector e α (cylPsi e α θ w) (V (t, cylPsi e α θ w)) := by
  have hpt : ((t, w) + s • axialDir : ℝ × Model 3) = (t, w + s • localModelBasis 2) := by
    simp [axialDir]
  rw [hpt] at hinv
  have h0 := (hseg 0 ⟨le_rfl, zero_le_one⟩).1
  have h1 := (hseg 1 ⟨zero_le_one, le_rfl⟩).1
  have hw0 : w ∈ (cylStraightening e α θ).O' := by
    simpa [axialDir] using h0
  have hw1 : w + s • localModelBasis 2 ∈ (cylStraightening e α θ).O' := by
    simpa [axialDir] using h1
  exact cylVector_axial e α θ hw0 hw1 hinv

end Cylinder

end BryantVerification.VectorTransport
