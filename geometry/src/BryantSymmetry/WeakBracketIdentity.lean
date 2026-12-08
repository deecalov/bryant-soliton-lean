import BryantSymmetry.LocalAxisCoordinates
import BryantSymmetry.VectorFamilyEuclideanPDE
import BryantSymmetry.FamilyAxisCoordinates
import Mathlib.Analysis.Calculus.LineDeriv.IntegrationByParts

/-! The weak form of the axial bracket for one member of the sequence.

For a field U and an axis Z with ∇Z = c·Ric♯, written in one chart on space-time
ℝ × ℝ³, the coordinates of [Z,U] are integrated against a compactly supported test
function φ. Integrating by parts in the spatial directions moves the derivative from U
onto Zφ. The derivative of Z is again expressed through ∇Z = c·Ric♯, so the result
contains only the coordinates of U and Z, the connection form, the Ricci endomorphism
and the derivatives of φ. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory Function
open scoped Manifold ContDiff Topology
namespace BryantVerification.ParabolicLp
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.VectorTransport
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

/-- The integrand of the weak bracket identity without its Ricci part. -/
def weakBracketMain (u w : Model 3) (cf : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3) (φ : ℝ)
    (dφ : Fin 3 → ℝ) (k : Fin 3) : ℝ :=
  u k * (∑ j, cf (localModelBasis j) w j) * φ - u k * (∑ j, w j * dφ j) + cf w u k * φ

/-- The Ricci part, which carries the factor c = r^{-1/2}. -/
def weakBracketRicci (u : Model 3) (rc : Model 3 →L[ℝ] Model 3) (φ : ℝ) (k : Fin 3) : ℝ :=
  u k * (∑ j, rc (localModelBasis j) j) * φ + rc u k * φ

theorem integrable_of_vanishing_off {Ω : Set ST} (hΩ : IsOpen Ω) {φ : ST → ℝ}
    (hφc : HasCompactSupport φ) (hφΩ : tsupport φ ⊆ Ω) {F : ST → ℝ} (hF : ContinuousOn F Ω)
    (h0 : ∀ z, z ∉ tsupport φ → F z = 0) : Integrable F := by
  have hs : support F ⊆ tsupport φ := fun z hz => by
    by_contra h
    exact hz (h0 z h)
  have hts : tsupport F ⊆ tsupport φ := closure_minimal hs (isClosed_tsupport φ)
  exact (hF.continuous_of_tsupport_subset hΩ (hts.trans hφΩ)).integrable_of_hasCompactSupport
    (hφc.mono' hs)

theorem fderiv_eq_zero_off_tsupport {F : ST → ℝ} {z : ST} (hz : z ∉ tsupport F) :
    fderiv ℝ F z = 0 := by
  by_contra h
  exact hz (support_fderiv_subset ℝ h)

theorem tsupport_mul_right_subset (F φ : ST → ℝ) : tsupport (fun z => F z * φ z) ⊆ tsupport φ :=
  closure_mono (fun z hz => by
    simp only [mem_support] at hz ⊢
    exact right_ne_zero_of_mul hz)

section Family
variable {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N]
  [IsManifold (model 3) ∞ N] [T2Space N]

omit [T2Space N] in
/-- The spatial derivative on space-time of the coordinates of a smooth family is the
chart derivative of the slice at the same time. -/
theorem coordinate_space_derivative (U : ℝ → SmoothVectorField N)
    (hU : ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N => (⟨p.2,U p.1 p.2⟩ : TangentBundle (model 3) N)))
    (α : N) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) {z : ST}
    (hz : (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target) :
    ContDiffAt ℝ ∞ (fun z' => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z').1)
        (shiftedRealCoordinates b τ y₀ z').2) z ∧
    ∀ j : Fin 3, fderiv ℝ (fun z' => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z').1)
        (shiftedRealCoordinates b τ y₀ z').2) z (heatSpaceDirection (b j)) =
      fderiv ℝ (localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1))
        (shiftedRealCoordinates b τ y₀ z).2 (localModelBasis j) := by
  let p := shiftedRealCoordinates b τ y₀ z
  let W := fun q : ℝ × Model 3 => localVectorCoordinates α (U q.1) q.2
  have hW : ContDiffAt ℝ ∞ W p := vectorFamily_coordinates_contDiffAt U hU α p hz
  have hcd : ContDiff ℝ ∞ (shiftedRealCoordinates b τ y₀) :=
    contDiff_const.add (realSpaceTimeCoordinates b).contDiff
  have h1 : ContDiffAt ℝ ∞ (W ∘ shiftedRealCoordinates b τ y₀) z := hW.comp z hcd.contDiffAt
  refine ⟨h1, fun j => ?_⟩
  have hWd : HasFDerivAt W (fderiv ℝ W p) p := (hW.differentiableAt (by simp)).hasFDerivAt
  have hcomp := hWd.comp z (shiftedRealCoordinates_hasFDerivAt b τ y₀ z)
  have he : (fun z' => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z').1)
      (shiftedRealCoordinates b τ y₀ z').2) = W ∘ shiftedRealCoordinates b τ y₀ := rfl
  rw [he, hcomp.fderiv, ContinuousLinearMap.comp_apply]
  change fderiv ℝ W p (realSpaceTimeCoordinates b (heatSpaceDirection (b j))) = _
  rw [realSpaceTimeCoordinates_space]
  have hs : HasFDerivAt (fun y => W (p.1, y))
      ((fderiv ℝ W p).comp (ContinuousLinearMap.inr ℝ ℝ (Model 3))) p.2 :=
    hWd.comp p.2 (hasFDerivAt_prodMk_right p.1 p.2)
  have hs' := hs.fderiv
  change _ = fderiv ℝ (fun y => W (p.1, y)) p.2 (localModelBasis j)
  rw [hs']
  rfl


theorem component_fderiv {F : ST → Model 3} {z : ST} (hF : DifferentiableAt ℝ F z) (k : Fin 3)
    (v : ST) : fderiv ℝ (fun z => F z k) z v = fderiv ℝ F z v k := by
  have h := (ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Fin 3 => ℝ) k).hasFDerivAt.comp z
    hF.hasFDerivAt
  rw [show (fun z => F z k) = (ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Fin 3 => ℝ) k) ∘ F
    from rfl, h.fderiv]
  rfl

/-- The weak bracket identity for one member of the sequence: the coordinates of [Z,U]
against a test function, after integration by parts in the spatial directions. -/
theorem weak_bracket_identity (G : ℝ → SmoothRiemannianMetric (model 3) N) (α : N)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (Z U : ℝ → SmoothVectorField N)
    (hZs : ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N => (⟨p.2,Z p.1 p.2⟩ : TangentBundle (model 3) N)))
    (hUs : ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N => (⟨p.2,U p.1 p.2⟩ : TangentBundle (model 3) N)))
    (c : ℝ) (hZ : ∀ t x (v : TangentSpace (model 3) x),
      LeviCivita (G t) (Z t) x v = c • ricciSharp (G t) x v)
    (u w D : ST → Model 3) (rc : ST → Model 3 →L[ℝ] Model 3)
    (cf : ST → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (hu : u = fun z => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
      (shiftedRealCoordinates b τ y₀ z).2)
    (hw : w = fun z => localVectorCoordinates α (Z (shiftedRealCoordinates b τ y₀ z).1)
      (shiftedRealCoordinates b τ y₀ z).2)
    (hD : D = fun z => localVectorCoordinates α (VectorField.mlieBracket (model 3)
      (Z (shiftedRealCoordinates b τ y₀ z).1) (U (shiftedRealCoordinates b τ y₀ z).1))
      (shiftedRealCoordinates b τ y₀ z).2)
    (hrcd : rc = fun z => localRicciEndomorphism (G (shiftedRealCoordinates b τ y₀ z).1) α
      (shiftedRealCoordinates b τ y₀ z).2)
    (hcfd : cf = fun z => localConnectionForm (G (shiftedRealCoordinates b τ y₀ z).1) α
      (shiftedRealCoordinates b τ y₀ z).2)
    {Ω : Set ST} (hΩ : IsOpen Ω)
    (hchart : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target)
    (hrc : ContinuousOn rc Ω) (hcf : ContinuousOn cf Ω)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 1 φ) (hφc : HasCompactSupport φ) (hφΩ : tsupport φ ⊆ Ω)
    (k : Fin 3) :
    ∫ z, D z k * φ z = ∫ z, (weakBracketMain (u z) (w z) (cf z) (φ z)
      (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k - c * weakBracketRicci (u z) (rc z) (φ z) k) := by
  have hU1 : ∀ z ∈ Ω, ContDiffAt ℝ ∞ u z ∧ ∀ j : Fin 3, fderiv ℝ u z (heatSpaceDirection (b j)) =
      fderiv ℝ (localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1))
        (shiftedRealCoordinates b τ y₀ z).2 (localModelBasis j) := by
    intro z hz
    rw [hu]
    exact coordinate_space_derivative U hUs α b τ y₀ (hchart z hz)
  have hZ1 : ∀ z ∈ Ω, ContDiffAt ℝ ∞ w z ∧ ∀ j : Fin 3, fderiv ℝ w z (heatSpaceDirection (b j)) =
      fderiv ℝ (localVectorCoordinates α (Z (shiftedRealCoordinates b τ y₀ z).1))
        (shiftedRealCoordinates b τ y₀ z).2 (localModelBasis j) := by
    intro z hz
    rw [hw]
    exact coordinate_space_derivative Z hZs α b τ y₀ (hchart z hz)
  have hud : ∀ z ∈ Ω, DifferentiableAt ℝ u z := fun z hz => (hU1 z hz).1.differentiableAt (by simp)
  have hwd : ∀ z ∈ Ω, DifferentiableAt ℝ w z := fun z hz => (hZ1 z hz).1.differentiableAt (by simp)
  have huon : ContDiffOn ℝ ∞ u Ω := fun z hz => (hU1 z hz).1.contDiffWithinAt
  have hwon : ContDiffOn ℝ ∞ w Ω := fun z hz => (hZ1 z hz).1.contDiffWithinAt
  have hukon : ContDiffOn ℝ ∞ (fun z => u z k) Ω := (contDiff_apply ℝ ℝ k).comp_contDiffOn huon
  have hwjon (j : Fin 3) : ContDiffOn ℝ ∞ (fun z => w z j) Ω :=
    (contDiff_apply ℝ ℝ j).comp_contDiffOn hwon
  have hfon (j : Fin 3) : ContDiffOn ℝ 1 (fun z => w z j * φ z) Ω :=
    ((hwjon j).of_le (by simp)).mul hφ.contDiffOn
  have huc : ContinuousOn u Ω := huon.continuousOn
  have hwc : ContinuousOn w Ω := hwon.continuousOn
  have hφcont : Continuous φ := hφ.continuous
  have hduc (j : Fin 3) : ContinuousOn
      (fun z => fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j))) Ω :=
    (hukon.continuousOn_fderiv_of_isOpen hΩ (by simp)).clm_apply continuousOn_const
  have hdfc (j : Fin 3) : ContinuousOn
      (fun z => fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j))) Ω :=
    ((hfon j).continuousOn_fderiv_of_isOpen hΩ le_rfl).clm_apply continuousOn_const
  have hφ0 : ∀ z, z ∉ tsupport φ → φ z = 0 := fun z hz => image_eq_zero_of_notMem_tsupport hz
  have hf0 (j : Fin 3) : ∀ z, z ∉ tsupport φ → fderiv ℝ (fun z => w z j * φ z) z = 0 :=
    fun z hz => fderiv_eq_zero_off_tsupport (fun h => hz (tsupport_mul_right_subset _ _ h))
  have hdφ0 : ∀ z, z ∉ tsupport φ → fderiv ℝ φ z = 0 := fun z hz => fderiv_eq_zero_off_tsupport hz
  have hint : ∀ {F : ST → ℝ}, ContinuousOn F Ω → (∀ z, z ∉ tsupport φ → F z = 0) → Integrable F :=
    fun hF h0 => integrable_of_vanishing_off hΩ hφc hφΩ hF h0
  have hA (j : Fin 3) : Integrable
      (fun z => (w z j * φ z) * fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j))) := by
    apply hint ((((continuous_apply j).comp_continuousOn hwc).mul hφcont.continuousOn).mul (hduc j))
    intro z hz
    simp [hφ0 z hz]
  have hE (j : Fin 3) : Integrable
      (fun z => fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k) := by
    apply hint ((hdfc j).mul ((continuous_apply k).comp_continuousOn huc))
    intro z hz
    simp [hf0 j z hz]
  have hFG (j : Fin 3) : Integrable (fun z => (w z j * φ z) * u z k) := by
    apply hint ((((continuous_apply j).comp_continuousOn hwc).mul hφcont.continuousOn).mul
      ((continuous_apply k).comp_continuousOn huc))
    intro z hz
    simp [hφ0 z hz]
  have hB : Integrable (fun z => cf z (w z) (u z) k * φ z) := by
    apply hint (((continuous_apply k).comp_continuousOn ((hcf.clm_apply hwc).clm_apply huc)).mul
      hφcont.continuousOn)
    intro z hz
    simp [hφ0 z hz]
  have hR : Integrable (fun z => rc z (u z) k * φ z) := by
    apply hint (((continuous_apply k).comp_continuousOn (hrc.clm_apply huc)).mul hφcont.continuousOn)
    intro z hz
    simp [hφ0 z hz]
  have hfd (j : Fin 3) : ∀ z, DifferentiableAt ℝ (fun z => w z j * φ z) z := by
    intro z
    by_cases hz : z ∈ tsupport φ
    · exact ((hfon j).differentiableOn one_ne_zero z (hφΩ hz)).differentiableAt (hΩ.mem_nhds (hφΩ hz))
    · have he : (fun z => w z j * φ z) =ᶠ[𝓝 z] fun _ => (0 : ℝ) := by
        filter_upwards [notMem_tsupport_iff_eventuallyEq.mp hz] with x hx
        simp only [Pi.zero_apply] at hx
        simp [hx]
      exact (differentiableAt_const (0 : ℝ)).congr_of_eventuallyEq he
  have hibp (j : Fin 3) :
      ∫ z, (w z j * φ z) * fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j)) =
        -∫ z, fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k := by
    apply integral_mul_fderiv_eq_neg_fderiv_mul_of_integrable (hE j) (hA j) (hFG j)
      (fun z _ => hfd j z)
    intro z hz
    have hzΩ := hφΩ (tsupport_mul_right_subset _ _ hz)
    exact (hukon.differentiableOn (by simp) z hzΩ).differentiableAt (hΩ.mem_nhds hzΩ)
  have hpt : ∀ z, D z k * φ z =
      (∑ j, (w z j * φ z) * fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j))) +
        cf z (w z) (u z) k * φ z - c * (rc z (u z) k * φ z) := by
    intro z
    by_cases hzt : z ∈ tsupport φ
    · have hzΩ := hφΩ hzt
      have hb := local_axis_bracket (G (shiftedRealCoordinates b τ y₀ z).1) α
        (Z (shiftedRealCoordinates b τ y₀ z).1) (U (shiftedRealCoordinates b τ y₀ z).1) c
        (hZ (shiftedRealCoordinates b τ y₀ z).1) (hchart z hzΩ)
      have hDz : D z = fderiv ℝ (localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1))
          (shiftedRealCoordinates b τ y₀ z).2 (w z) + cf z (w z) (u z) - c • rc z (u z) := by
        rw [hD, hw, hu, hcfd, hrcd]
        exact hb
      have hsum : fderiv ℝ (localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1))
          (shiftedRealCoordinates b τ y₀ z).2 (w z) k =
          ∑ j, w z j * fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j)) := by
        conv_lhs => rw [← localModelBasis_sum (w z)]
        rw [map_sum]
        simp only [map_smul, Finset.sum_apply, Pi.smul_apply, smul_eq_mul]
        apply Finset.sum_congr rfl
        intro j _
        rw [component_fderiv (hud z hzΩ) k, (hU1 z hzΩ).2 j]
      rw [hDz]
      simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
      rw [hsum]
      simp only [Fin.sum_univ_three]
      ring
    · simp [hφ0 z hzt]
  have hprod : ∀ (j : Fin 3) z, fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k =
      ((c * rc z (localModelBasis j) j - cf z (localModelBasis j) (w z) j) * φ z +
        w z j * fderiv ℝ φ z (heatSpaceDirection (b j))) * u z k := by
    intro j z
    by_cases hzt : z ∈ tsupport φ
    · have hzΩ := hφΩ hzt
      have hwjd : DifferentiableAt ℝ (fun z => w z j) z :=
        ((hwjon j).differentiableOn (by simp) z hzΩ).differentiableAt (hΩ.mem_nhds hzΩ)
      have hder : fderiv ℝ (fun z => w z j) z (heatSpaceDirection (b j)) =
          c * rc z (localModelBasis j) j - cf z (localModelBasis j) (w z) j := by
        rw [component_fderiv (hwd z hzΩ) j, (hZ1 z hzΩ).2 j,
          local_axis_derivative (G (shiftedRealCoordinates b τ y₀ z).1) α
            (Z (shiftedRealCoordinates b τ y₀ z).1) c (hZ (shiftedRealCoordinates b τ y₀ z).1)
            (hchart z hzΩ) (localModelBasis j)]
        rw [hrcd, hcfd, hw]
        simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
      have hmul : fderiv ℝ (fun z => w z j * φ z) z =
          w z j • fderiv ℝ φ z + φ z • fderiv ℝ (fun z => w z j) z :=
        fderiv_mul hwjd (hφ.differentiable (by simp) z)
      rw [hmul]
      simp only [add_apply, smul_apply, smul_eq_mul, hder]
      ring
    · simp [hf0 j z hzt, hφ0 z hzt, hdφ0 z hzt]
  have hSA : Integrable (fun z => ∑ j, (w z j * φ z) * fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j))) := integrable_finsetSum _ (fun j _ => hA j)
  have hSE : Integrable (fun z => ∑ j, fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k) := integrable_finsetSum _ (fun j _ => hE j)
  have hcR : Integrable (fun z => c * (rc z (u z) k * φ z)) := hR.const_mul c
  have step1 : ∫ z, D z k * φ z = ∫ z, ((∑ j, (w z j * φ z) * fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j))) + cf z (w z) (u z) k * φ z - c * (rc z (u z) k * φ z)) := by
    congr 1
    funext z
    exact hpt z
  have e1 : ∫ z, ((∑ j, (w z j * φ z) * fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j))) + cf z (w z) (u z) k * φ z - c * (rc z (u z) k * φ z)) =
      (∫ z, ((∑ j, (w z j * φ z) * fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j))) + cf z (w z) (u z) k * φ z)) - ∫ z, c * (rc z (u z) k * φ z) := integral_sub (hSA.add hB) hcR
  have e2 : ∫ z, ((∑ j, (w z j * φ z) * fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j))) + cf z (w z) (u z) k * φ z) = (∫ z, (∑ j, (w z j * φ z) * fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j)))) + ∫ z, cf z (w z) (u z) k * φ z := integral_add hSA hB
  have e3 : ∫ z, (∑ j, (w z j * φ z) * fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j))) = ∑ j, ∫ z, (w z j * φ z) * fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j)) := integral_finsetSum _ (fun j _ => hA j)
  have e4 : ∫ z, c * (rc z (u z) k * φ z) = c * ∫ z, rc z (u z) k * φ z := integral_const_mul c _
  have e5 : ∑ j, ∫ z, (w z j * φ z) * fderiv ℝ (fun z => u z k) z (heatSpaceDirection (b j)) = ∑ j, -∫ z, fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k := Finset.sum_congr rfl (fun j _ => hibp j)
  have f1 : ∫ z, (-(∑ j, fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k) + cf z (w z) (u z) k * φ z - c * (rc z (u z) k * φ z)) =
      (∫ z, (-(∑ j, fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k) + cf z (w z) (u z) k * φ z)) - ∫ z, c * (rc z (u z) k * φ z) := integral_sub (hSE.neg.add hB) hcR
  have f2 : ∫ z, (-(∑ j, fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k) + cf z (w z) (u z) k * φ z) = (∫ z, -(∑ j, fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k)) + ∫ z, cf z (w z) (u z) k * φ z := integral_add hSE.neg hB
  have f3 : ∫ z, -(∑ j, fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k) = -∫ z, (∑ j, fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k) := integral_neg _
  have f4 : ∫ z, (∑ j, fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k) = ∑ j, ∫ z, fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k := integral_finsetSum _ (fun j _ => hE j)
  have step2 : ∫ z, D z k * φ z = ∫ z, (-(∑ j, fderiv ℝ (fun z => w z j * φ z) z (heatSpaceDirection (b j)) * u z k) + cf z (w z) (u z) k * φ z - c * (rc z (u z) k * φ z)) := by
    rw [step1, e1, e2, e3, e4, e5, f1, f2, f3, f4, e4, Finset.sum_neg_distrib]
  rw [step2]
  congr 1
  funext z
  simp only [hprod]
  unfold weakBracketMain weakBracketRicci
  simp only [Fin.sum_univ_three]
  ring

omit [T2Space N] in
/-- Weak smallness of the bracket: if the coordinates of [Z,U] are -c times the time
derivative of the coordinates of U, then against a test function the coordinates of the
bracket equal c times the coordinates of U against ∂ₜφ. -/
theorem weak_time_defect_of_coordinates (Z U : ℝ → SmoothVectorField N)
    (hUs : ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N => (⟨p.2,U p.1 p.2⟩ : TangentBundle (model 3) N))) (c : ℝ)
    (α : N) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (u D : ST → Model 3)
    (hu : u = fun z => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
      (shiftedRealCoordinates b τ y₀ z).2)
    (hD : D = fun z => localVectorCoordinates α (VectorField.mlieBracket (model 3)
      (Z (shiftedRealCoordinates b τ y₀ z).1) (U (shiftedRealCoordinates b τ y₀ z).1))
      (shiftedRealCoordinates b τ y₀ z).2)
    {Ω : Set ST} (hΩ : IsOpen Ω)
    (hchart : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 1 φ) (hφc : HasCompactSupport φ) (hφΩ : tsupport φ ⊆ Ω)
    (k : Fin 3)
    (hpt : ∀ z ∈ Ω, vectorFamilyBracketEuclidean Z U α b τ y₀ k z =
      -c • rawHeatTime (vectorFamilyEuclidean U α b τ y₀ k) z) :
    ∫ z, D z k * φ z = c * ∫ z, u z k * fderiv ℝ φ z (heatTimeDirection (V := E3)) := by
  have hU1 : ∀ z ∈ Ω, ContDiffAt ℝ ∞ u z := fun z hz => by
    rw [hu]
    exact (coordinate_space_derivative U hUs α b τ y₀ (hchart z hz)).1
  have hukon : ContDiffOn ℝ ∞ (fun z => u z k) Ω :=
    (contDiff_apply ℝ ℝ k).comp_contDiffOn (fun z hz => (hU1 z hz).contDiffWithinAt)
  have hukd : ∀ z ∈ Ω, DifferentiableAt ℝ (fun z => u z k) z := fun z hz =>
    (hukon.differentiableOn (by simp) z hz).differentiableAt (hΩ.mem_nhds hz)
  have hpt : ∀ z, D z k * φ z = -c * (φ z * fderiv ℝ (fun z => u z k) z (heatTimeDirection (V := E3))) := by
    intro z
    by_cases hzt : z ∈ tsupport φ
    · have hzΩ := hφΩ hzt
      have hc := hpt z hzΩ
      have hL : vectorFamilyBracketEuclidean Z U α b τ y₀ k z = ((D z k : ℝ) : ℂ) := by
        rw [hD]
        rfl
      have h1 : vectorFamilyEuclidean U α b τ y₀ k = Complex.ofRealCLM ∘ (fun z => u z k) := by
        rw [hu]
        rfl
      have hR : rawHeatTime (vectorFamilyEuclidean U α b τ y₀ k) z =
          ((fderiv ℝ (fun z => u z k) z (heatTimeDirection (V := E3)) : ℝ) : ℂ) := by
        rw [rawHeatTime, h1, (Complex.ofRealCLM.hasFDerivAt.comp z (hukd z hzΩ).hasFDerivAt).fderiv]
        rfl
      rw [hL, hR] at hc
      have hreal : D z k = -c * fderiv ℝ (fun z => u z k) z (heatTimeDirection (V := E3)) := by
        have := congrArg Complex.re hc
        simpa using this
      rw [hreal]
      ring
    · simp [image_eq_zero_of_notMem_tsupport hzt]
  have hint : ∀ {F : ST → ℝ}, ContinuousOn F Ω → (∀ z, z ∉ tsupport φ → F z = 0) → Integrable F :=
    fun hF h0 => integrable_of_vanishing_off hΩ hφc hφΩ hF h0
  have huc : ContinuousOn (fun z => u z k) Ω := hukon.continuousOn
  have hdu : ContinuousOn (fun z => fderiv ℝ (fun z => u z k) z (heatTimeDirection (V := E3))) Ω :=
    (hukon.continuousOn_fderiv_of_isOpen hΩ (by simp)).clm_apply continuousOn_const
  have hdφ : Continuous (fun z => fderiv ℝ φ z (heatTimeDirection (V := E3))) :=
    (hφ.continuous_fderiv one_ne_zero).clm_apply continuous_const
  have hφ0 : ∀ z, z ∉ tsupport φ → φ z = 0 := fun z hz => image_eq_zero_of_notMem_tsupport hz
  have hdφ0 : ∀ z, z ∉ tsupport φ → fderiv ℝ φ z = 0 := fun z hz => fderiv_eq_zero_off_tsupport hz
  have i1 : Integrable (fun z => fderiv ℝ φ z (heatTimeDirection (V := E3)) * u z k) := by
    apply hint (hdφ.continuousOn.mul huc)
    intro z hz
    simp [hdφ0 z hz]
  have i2 : Integrable (fun z => φ z * fderiv ℝ (fun z => u z k) z (heatTimeDirection (V := E3))) := by
    apply hint (hφ.continuous.continuousOn.mul hdu)
    intro z hz
    simp [hφ0 z hz]
  have i3 : Integrable (fun z => φ z * u z k) := by
    apply hint (hφ.continuous.continuousOn.mul huc)
    intro z hz
    simp [hφ0 z hz]
  have hibp : ∫ z, φ z * fderiv ℝ (fun z => u z k) z (heatTimeDirection (V := E3)) =
      -∫ z, fderiv ℝ φ z (heatTimeDirection (V := E3)) * u z k :=
    integral_mul_fderiv_eq_neg_fderiv_mul_of_integrable i1 i2 i3
      (fun z _ => hφ.differentiable one_ne_zero z) (fun z hz => hukd z (hφΩ hz))
  calc ∫ z, D z k * φ z
      = ∫ z, -c * (φ z * fderiv ℝ (fun z => u z k) z (heatTimeDirection (V := E3))) := by
        congr 1
        funext z
        exact hpt z
    _ = -c * ∫ z, φ z * fderiv ℝ (fun z => u z k) z (heatTimeDirection (V := E3)) :=
        integral_const_mul _ _
    _ = c * ∫ z, u z k * fderiv ℝ φ z (heatTimeDirection (V := E3)) := by
        rw [hibp]
        have he : ∫ z, fderiv ℝ φ z (heatTimeDirection (V := E3)) * u z k =
            ∫ z, u z k * fderiv ℝ φ z (heatTimeDirection (V := E3)) := by
          congr 1
          funext z
          ring
        rw [he]
        ring

omit [T2Space N] in
/-- Weak smallness of the bracket: if [Z,U] = -c ∂ₜU, then against a test function the
coordinates of the bracket equal c times the coordinates of U against ∂ₜφ. -/
theorem weak_time_defect (Z U : ℝ → SmoothVectorField N)
    (hUs : ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N => (⟨p.2,U p.1 p.2⟩ : TangentBundle (model 3) N)))
    (hd : ∀ t x, DifferentiableAt ℝ (fun s => U s x) t) (c : ℝ)
    (hb : ∀ t x, VectorField.mlieBracket (model 3) (Z t) (U t) x = -c • deriv (fun s => U s x) t)
    (α : N) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (u D : ST → Model 3)
    (hu : u = fun z => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
      (shiftedRealCoordinates b τ y₀ z).2)
    (hD : D = fun z => localVectorCoordinates α (VectorField.mlieBracket (model 3)
      (Z (shiftedRealCoordinates b τ y₀ z).1) (U (shiftedRealCoordinates b τ y₀ z).1))
      (shiftedRealCoordinates b τ y₀ z).2)
    {Ω : Set ST} (hΩ : IsOpen Ω)
    (hchart : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 1 φ) (hφc : HasCompactSupport φ) (hφΩ : tsupport φ ⊆ Ω)
    (k : Fin 3) :
    ∫ z, D z k * φ z = c * ∫ z, u z k * fderiv ℝ φ z (heatTimeDirection (V := E3)) :=
  weak_time_defect_of_coordinates Z U hUs c α b τ y₀ u D hu hD hΩ hchart hφ hφc hφΩ k
    (fun z hz => vectorFamilyBracketEuclidean_eq Z U hUs hd c hb α b τ y₀ k z (hchart z hz))

end Family
end BryantVerification.ParabolicLp
