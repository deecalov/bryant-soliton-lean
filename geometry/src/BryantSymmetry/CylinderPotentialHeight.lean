import BryantSymmetry.ChartPotentialPairing
import BryantSymmetry.NeckPotentialDifferential
import BryantSymmetry.SteadyCGHAxisEnergy

/-! The potential in the CGH coordinates, read on the cylinder: control of the height.

* `open_potential_height`: a smooth function on an open subset of a manifold identified with
  the cylinder, whose differential along the images of the cylinder vectors is within
  `A |v|` of `σ dz(v)` on the slab `|z| ≤ ε⁻¹`, differs from `σ z` plus a constant by at most
  `A (π + |z|)` on that slab. This transfers the accepted
  `cylinder_potential_height_control` through the identification and the open subset.
* `steady_cgh_potential_pairing_euclid`: the differential of the potential in the CGH
  coordinates in the Euclidean model of the source domain.
* `steady_cgh_potential_height`: if on the slab the pairing with the actual axis is within
  `B |w|` of `s dz(w)` (`SlabPairingBound`), then

      |F(Ψ(e(θ, ζ))) - F(Ψ(e(θ', 0))) - s √r ζ| ≤ B √(2(1-t)) √r (π + |ζ|),

  `Ψ` the CGH map followed by the soliton flow of the normalized time `t ≤ 0`.
* `steady_cgh_axis_norm_le`, `slabPairing_of_metric`, `steady_cgh_potential_height_crude`: the
  actual axis has bounded norm, so the comparison of the metrics alone (`SlabMetricBound`)
  gives the pairing bound with `s = 0`, hence a bound `O(√r)` for the oscillation of the
  potential on a slab, for the whole sequence. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory Metric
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
open BryantVerification.CylinderGradient BryantVerification.LevelTransfer
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.CylinderVector BryantVerification.Angular BryantVerification.EternalFlow
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "E2" => EuclideanSpace ℝ (Fin 2)
local notation "ST" => WithLp 2 (ℝ × E3)
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

/-! ### Two elementary estimates -/

/-- From the pairing bound to the bound of the differential. -/
theorem pairing_scale_aux {G D c c' n U ρ s B T : ℝ} (hD : D = ρ*G)
    (hw : |G - s*c| ≤ B*Real.sqrt n) (hc : c = c') (hn : n ≤ T*U) (hρ : 0 ≤ ρ) (hB : 0 ≤ B)
    (hT : 0 ≤ T) :
    |D - s*ρ*c'| ≤ B*Real.sqrt T*ρ*Real.sqrt U := by
  have e1 : D - s*ρ*c' = ρ*(G - s*c) := by
    rw [hD, hc]
    ring
  rw [e1, abs_mul, abs_of_nonneg hρ]
  have h1 : Real.sqrt n ≤ Real.sqrt T*Real.sqrt U := by
    rw [← Real.sqrt_mul hT]
    exact Real.sqrt_le_sqrt hn
  calc ρ*|G - s*c| ≤ ρ*(B*Real.sqrt n) := mul_le_mul_of_nonneg_left hw hρ
    _ ≤ ρ*(B*(Real.sqrt T*Real.sqrt U)) :=
        mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left h1 hB) hρ
    _ = B*Real.sqrt T*ρ*Real.sqrt U := by ring

/-- From the comparison of the metrics to the pairing bound with `s = 0`. -/
theorem pairing_crude_aux {G a b n C c : ℝ} (h1 : |G| ≤ Real.sqrt a*Real.sqrt b) (ha : a ≤ C)
    (hb : b ≤ 2*n) :
    |G - 0*c| ≤ Real.sqrt (2*C)*Real.sqrt n := by
  rw [zero_mul, sub_zero]
  refine h1.trans ?_
  have h2 : Real.sqrt a*Real.sqrt b ≤ Real.sqrt C*Real.sqrt (2*n) :=
    mul_le_mul (Real.sqrt_le_sqrt ha) (Real.sqrt_le_sqrt hb) (Real.sqrt_nonneg _)
      (Real.sqrt_nonneg _)
  refine h2.trans (le_of_eq ?_)
  rw [Real.sqrt_mul (by norm_num : (0:ℝ) ≤ 2), Real.sqrt_mul (by norm_num : (0:ℝ) ≤ 2)]
  ring

/-! ### The cylinder -/

section Cylinder

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

omit [IsManifold I3 ∞ N] [T2Space N] in
/-- **The reading of the image of a cylinder vector is the vector.** -/
theorem cylRead_mfderiv (q : SpatialNeckCylinder)
    (v : TangentSpace SpatialNeckCylinderModel q) :
    cylRead e (e q) (r17EuclideanEquiv.symm (mfderiv SpatialNeckCylinderModel I3 e q v)) =
      (v : E2 × ℝ) := by
  unfold cylRead
  rw [ContinuousLinearEquiv.apply_symm_apply]
  have hc := mfderiv_comp_apply (I := SpatialNeckCylinderModel) (I' := I3)
    (I'' := SpatialNeckCylinderModel) (x := q)
    (g := (e.symm : N → SpatialNeckCylinder)) (f := (e : SpatialNeckCylinder → N))
    (e.symm.contMDiff.mdifferentiableAt (by simp)) (e.contMDiff.mdifferentiableAt (by simp)) v
  have hid : ((e.symm : N → SpatialNeckCylinder) ∘ (e : SpatialNeckCylinder → N)) = id :=
    funext fun z => e.symm_apply_apply z
  rw [hid, mfderiv_id] at hc
  exact hc.symm

omit [IsManifold I3 ∞ N] [T2Space N] in
/-- The squared norm of the reading of the image of a cylinder vector, against the unit
cylinder metric. -/
theorem cylNormSq_mfderiv_le {t : ℝ} (ht : t ≤ 0) (q : SpatialNeckCylinder)
    (v : TangentSpace SpatialNeckCylinderModel q) :
    cylNormSq e t (e q) (r17EuclideanEquiv.symm (mfderiv SpatialNeckCylinderModel I3 e q v)) ≤
      2*(1-t)*unitCylinderMetric.inner q v v := by
  unfold cylNormSq
  rw [cylRead_mfderiv]
  have h1 := roundAngular_inner_congr (θ' := (e.symm (e q)).1) (θ := q.1)
    (congrArg Prod.fst (e.symm_apply_apply q)) (v : E2 × ℝ).1
  rw [h1]
  have h2 : unitCylinderMetric.inner q v v =
      roundAngularMetric.inner q.1 (v : E2 × ℝ).1 (v : E2 × ℝ).1 +
        (v : E2 × ℝ).2 * (v : E2 × ℝ).2 :=
    unitCylinderMetric_inner q.1 q.2 (v : E2 × ℝ).1 (v : E2 × ℝ).1 (v : E2 × ℝ).2 (v : E2 × ℝ).2
  rw [h2]
  nlinarith [sq_nonneg (v : E2 × ℝ).2]

omit [IsManifold I3 ∞ N] [T2Space N] in
/-- **Control of the height for a function on an open subset of a manifold identified with
the cylinder.** -/
theorem open_potential_height (U : TopologicalSpace.Opens N) {ε : ℝ} (hε : 0 < ε)
    (hbuf : ∀ q ∈ spatialNeckBuffer ε, e q ∈ U) (Ft : U → ℝ)
    (hF : ContMDiff I3 𝓘(ℝ, ℝ) ∞ Ft) {σ A : ℝ} (hA : 0 ≤ A)
    (hd : ∀ (q : SpatialNeckCylinder) (hq : q ∈ spatialNeckBuffer ε), |q.2| ≤ ε⁻¹ →
      ∀ v : TangentSpace SpatialNeckCylinderModel q,
      |(show ℝ from mfderiv I3 𝓘(ℝ, ℝ) Ft ⟨e q, hbuf q hq⟩
          (mfderiv SpatialNeckCylinderModel I3 e q v)) -
          σ*(v : E2 × ℝ).2| ≤ A * Real.sqrt (unitCylinderMetric.inner q v v))
    (θ θ' : SpatialNeckSphere) {ζ : ℝ} (hζ : |ζ| ≤ ε⁻¹)
    (h1 : (θ, ζ) ∈ spatialNeckBuffer ε) (h0 : (θ', (0:ℝ)) ∈ spatialNeckBuffer ε) :
    |Ft ⟨e (θ, ζ), hbuf _ h1⟩ - Ft ⟨e (θ', 0), hbuf _ h0⟩ - σ*ζ| ≤ A*(Real.pi + |ζ|) := by
  let j : spatialNeckBuffer ε → U := fun q => ⟨e q.val, hbuf q.val q.property⟩
  have hj : ContMDiff SpatialNeckCylinderModel I3 ∞ j := by
    intro q
    apply (ContMDiffAt.subtypeVal_comp_iff U j q).mp
    exact (e.contMDiff.comp contMDiff_subtype_val) q
  let Pf : C^∞⟮SpatialNeckCylinderModel, spatialNeckBuffer ε; ℝ⟯ :=
    ⟨fun q => Ft (j q), hF.comp hj⟩
  obtain ⟨ψ, hψ, heq⟩ := exists_core_scalar_extension hε Pf
  have hdψ : ∀ q : SpatialNeckCylinder, |q.2| ≤ ε⁻¹ →
      ∀ v : TangentSpace SpatialNeckCylinderModel q,
      |mvfderiv SpatialNeckCylinderModel ψ q v - σ*v.2| ≤
        A * Real.sqrt (unitCylinderMetric.inner q v v) := by
    intro q hq v
    have hqb : q ∈ spatialNeckBuffer ε := by
      change -ε⁻¹-1 < q.2 ∧ q.2 < ε⁻¹+1
      constructor <;> linarith [(abs_le.mp hq).1, (abs_le.mp hq).2]
    have hy : (⟨q, hqb⟩ : spatialNeckBuffer ε) ∈ spatialNeckClosedCore ε := abs_le.mp hq
    rw [scalar_extension_differential Pf ψ hψ ⟨q, hqb⟩ (heq _ hy) v]
    have hc := mfderiv_comp_apply (I := SpatialNeckCylinderModel) (I' := I3) (I'' := 𝓘(ℝ, ℝ))
      (x := (⟨q, hqb⟩ : spatialNeckBuffer ε)) (g := Ft) (f := j)
      (hF.mdifferentiableAt (by simp)) (hj.mdifferentiableAt (by simp)) v
    have hjv : mfderiv SpatialNeckCylinderModel I3 j ⟨q, hqb⟩ v =
        mfderiv SpatialNeckCylinderModel I3 e q v := by
      have k1 := mfderiv_comp_apply (I := SpatialNeckCylinderModel) (I' := I3) (I'' := I3)
        (x := (⟨q, hqb⟩ : spatialNeckBuffer ε)) (g := (Subtype.val : U → N)) (f := j)
        ((contMDiff_subtype_val (n := (∞ : WithTop ℕ∞))).mdifferentiableAt (by simp)) (hj.mdifferentiableAt (by simp)) v
      rw [mfderiv_subtype_val_apply] at k1
      have k2 := mfderiv_comp_apply (I := SpatialNeckCylinderModel)
        (I' := SpatialNeckCylinderModel) (I'' := I3)
        (x := (⟨q, hqb⟩ : spatialNeckBuffer ε)) (g := (e : SpatialNeckCylinder → N))
        (f := (Subtype.val : spatialNeckBuffer ε → SpatialNeckCylinder))
        (e.contMDiff.mdifferentiableAt (by simp))
        ((contMDiff_subtype_val (n := (∞ : WithTop ℕ∞))).mdifferentiableAt (by simp)) v
      rw [mfderiv_subtype_val_apply] at k2
      exact k1.symm.trans k2
    rw [hjv] at hc
    have hcomp : mvfderiv SpatialNeckCylinderModel Pf ⟨q, hqb⟩ v =
        (show ℝ from mfderiv I3 𝓘(ℝ, ℝ) Ft ⟨e q, hbuf q hqb⟩
          (mfderiv SpatialNeckCylinderModel I3 e q v)) := hc
    rw [hcomp]
    exact hd q hqb hq v
  have hh := cylinder_potential_height_control ψ hψ (inv_pos.mpr hε).le hA hdψ θ' θ hζ
  have hcore1 : (⟨(θ, ζ), h1⟩ : spatialNeckBuffer ε) ∈ spatialNeckClosedCore ε := abs_le.mp hζ
  have hcore0 : (⟨(θ', 0), h0⟩ : spatialNeckBuffer ε) ∈ spatialNeckClosedCore ε :=
    abs_le.mp (by
      change |(0:ℝ)| ≤ ε⁻¹
      rw [abs_zero]
      exact (inv_pos.mpr hε).le)
  have e1 : ψ (θ, ζ) = Ft ⟨e (θ, ζ), hbuf _ h1⟩ := (heq _ hcore1).self_of_nhds
  have e0 : ψ (θ', 0) = Ft ⟨e (θ', 0), hbuf _ h0⟩ := (heq _ hcore0).self_of_nhds
  rw [e1, e0] at hh
  exact hh

end Cylinder

section Sup

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N]

attribute [local instance] cghSupCharted cghSup_isManifold

/-- The differential of a function in the supnorm model and in the Euclidean model. -/
theorem mfderiv_sup_eq (F : N → ℝ) (y : N) (hF : MDifferentiableAt I3 𝓘(ℝ, ℝ) F y) (w₃ : E3) :
    mfderiv (model 3) 𝓘(ℝ, ℝ) F y (r17EuclideanEquiv.symm w₃) = mfderiv I3 𝓘(ℝ, ℝ) F y w₃ := by
  have hc := mfderiv_comp_apply (I := model 3) (I' := I3) (I'' := 𝓘(ℝ, ℝ)) (x := y)
    (g := F) (f := (cghSupEquiv N : N → N)) hF
    ((cghSupEquiv N).contMDiff.mdifferentiableAt (by simp)) (r17EuclideanEquiv.symm w₃)
  rw [cghSupEquiv_mfderiv] at hc
  refine hc.trans ?_
  have h1 : (r17EuclideanEquiv (r17EuclideanEquiv.symm w₃) : E3) = w₃ :=
    r17EuclideanEquiv.apply_symm_apply w₃
  exact congrArg (fun v : E3 => mfderiv I3 𝓘(ℝ, ℝ) F y v) h1

end Sup

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

/-- The potential in the CGH coordinates is smooth on the source domain. -/
theorem steady_cgh_potential_contMDiff (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi) (k : ℕ) (t : ℝ) :
    ContMDiff I3 𝓘(ℝ, ℝ) ∞ (fun y' : SourceDomain Phi k => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map k (y' : P.M))))) := by
  have hF4 : ContMDiff I3 𝓘(ℝ, ℝ) ∞
      (fun z : ((steadyNormalizedSeq h p x).term (phi k)).M => paperPotential f
        ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
          ((r17ThreeEquiv M) z))) :=
    steadyNative_potential_contMDiff h (metricScalarAt g (x (phi k)))⁻¹ t
  have hF3 : ContMDiff I3 𝓘(ℝ, ℝ) ∞ (fun z : TargetDomain Phi k => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (z : ((steadyNormalizedSeq h p x).term (phi k)).M)))) :=
    hF4.comp contMDiff_subtype_val
  exact hF3.comp (sourceTargetDiff Phi k).contMDiff

/-- **The differential of the potential in the CGH coordinates, in the Euclidean model.** -/
theorem steady_cgh_potential_pairing_euclid (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (k : ℕ) (t : ℝ) (y : SourceDomain Phi k) (w₃ : E3) :
    mfderiv I3 𝓘(ℝ, ℝ) (fun y' : SourceDomain Phi k => paperPotential f
        ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
          ((r17ThreeEquiv M) (Phi.map k (y' : P.M))))) y w₃ =
      Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹) *
        (supMetric (sourceMetric Phi hsrc htgt k t)).inner y (steadyCGHAxis h p x Phi k t y)
          (r17EuclideanEquiv.symm w₃) := by
  have h1 := mfderiv_sup_eq (fun y' : SourceDomain Phi k => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map k (y' : P.M))))) y
    ((steady_cgh_potential_contMDiff h p x Phi k t).mdifferentiableAt (by simp)) w₃
  exact h1.symm.trans (steady_cgh_potential_pairing h p x Phi hsrc htgt k t y
    (r17EuclideanEquiv.symm w₃))

/-- **Control of the height of the potential in the CGH coordinates.** -/
theorem steady_cgh_potential_height (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M)
    (k : ℕ) {t : ℝ} (ht : t ≤ 0) {ε : ℝ} (hε : 0 < ε)
    (hbuf : ∀ q ∈ spatialNeckBuffer ε, e q ∈ sourceOpen Phi k) {s B : ℝ} (hB : 0 ≤ B)
    (hQ : ∀ (θ : SpatialNeckSphere) (ζ : ℝ), |ζ| ≤ ε⁻¹ → ∃ y : SourceDomain Phi k,
      (y : P.M) = e (θ, ζ) ∧
      SlabPairingBound Phi hsrc htgt e (steadyCGHAxis h p x Phi) s B k t y)
    (θ θ' : SpatialNeckSphere) {ζ : ℝ} (hζ : |ζ| ≤ ε⁻¹) :
    |paperPotential f ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
          ((r17ThreeEquiv M) (Phi.map k (e (θ, ζ))))) -
        paperPotential f ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
          ((r17ThreeEquiv M) (Phi.map k (e (θ', 0))))) -
        s * Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹) * ζ| ≤
      B * Real.sqrt (2*(1-t)) * Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹) *
        (Real.pi + |ζ|) := by
  have hbuf1 : (θ, ζ) ∈ spatialNeckBuffer ε := by
    change -ε⁻¹-1 < ζ ∧ ζ < ε⁻¹+1
    constructor <;> linarith [(abs_le.mp hζ).1, (abs_le.mp hζ).2]
  have hbuf0 : (θ', (0:ℝ)) ∈ spatialNeckBuffer ε := by
    change -ε⁻¹-1 < (0:ℝ) ∧ (0:ℝ) < ε⁻¹+1
    have := inv_pos.mpr hε
    constructor <;> linarith
  have hA : 0 ≤ B * Real.sqrt (2*(1-t)) * Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹) :=
    mul_nonneg (mul_nonneg hB (Real.sqrt_nonneg _)) (Real.sqrt_nonneg _)
  refine open_potential_height e (sourceOpen Phi k) hε hbuf
    (fun y' : SourceDomain Phi k => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map k (y' : P.M)))))
    (steady_cgh_potential_contMDiff h p x Phi k t)
    (σ := s * Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹)) hA ?_ θ θ' hζ hbuf1 hbuf0
  intro q hqb hq v
  obtain ⟨y, hy, hQy⟩ := hQ q.1 q.2 hq
  obtain rfl : y = ⟨e q, hbuf q hqb⟩ := Subtype.ext hy
  exact pairing_scale_aux
    (steady_cgh_potential_pairing_euclid h p x Phi hsrc htgt k t ⟨e q, hbuf q hqb⟩
      (mfderiv SpatialNeckCylinderModel I3 e q v))
    (hQy (r17EuclideanEquiv.symm (mfderiv SpatialNeckCylinderModel I3 e q v)))
    (congrArg Prod.snd (cylRead_mfderiv e q v)) (cylNormSq_mfderiv_le e ht q v)
    (Real.sqrt_nonneg _) hB (by linarith)

/-- **The actual CGH axis has bounded norm in the actual source metric.** -/
theorem steady_cgh_axis_norm_le (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi) :
    ∃ C : ℝ, 0 < C ∧ ∀ (k : ℕ) (t : ℝ) (y : SourceDomain Phi k),
      (supMetric (sourceMetric Phi hsrc htgt k t)).inner y (steadyCGHAxis h p x Phi k t y)
        (steadyCGHAxis h p x Phi k t y) ≤ C := by
  obtain ⟨C, η, hC, -, hid⟩ := steady_cgh_axis_energy_Ricci h p x Phi hsrc htgt
  refine ⟨C, hC, fun k t y => ?_⟩
  have h1 := (hid k t y).1
  have h2 := steady_cgh_source_scalar h p x Phi hsrc htgt k t y
  have hr : 0 < (metricScalarAt g (x (phi k)))⁻¹ := inv_pos.mpr (steady_scalar_positive h _)
  have h3 : 0 ≤ ((metricScalarAt g (x (phi k)))⁻¹)⁻¹ *
      metricScalarAt (supMetric (sourceMetric Phi hsrc htgt k t)) y := by
    rw [h2]
    exact mul_nonneg (inv_nonneg.mpr hr.le)
      (mul_nonneg hr.le (steady_scalar_positive h _).le)
  linarith

/-- **The comparison of the metrics gives the pairing bound with `s = 0`** for the actual
axis. -/
theorem slabPairing_of_metric (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M) {C : ℝ}
    (haxis : ∀ (k : ℕ) (t : ℝ) (y : SourceDomain Phi k),
      (supMetric (sourceMetric Phi hsrc htgt k t)).inner y (steadyCGHAxis h p x Phi k t y)
        (steadyCGHAxis h p x Phi k t y) ≤ C)
    (k : ℕ) (t : ℝ) (y : SourceDomain Phi k) (hm : SlabMetricBound Phi hsrc htgt e k t y) :
    SlabPairingBound Phi hsrc htgt e (steadyCGHAxis h p x Phi) 0 (Real.sqrt (2*C)) k t y := by
  intro w
  exact pairing_crude_aux
    (DifferentialGeometry.Geometry.Riemannian.abs_inner_le_sqrt_mul_sqrt
      (supMetric (sourceMetric Phi hsrc htgt k t)) y (steadyCGHAxis h p x Phi k t y) w)
    (haxis k t y) (hm w)

end BryantVerification.VectorTransport
