import BryantSymmetry.StraightenedInvariance

/-! The weak Lie identity in time-chart coordinates.

The CGH limit identity is stated on the Hilbert space-time `ST`, through the shifted real
coordinates `c z = (τ, y₀) + realSpaceTimeCoordinates b z`. These coordinates preserve
Lebesgue measure and send the space directions `heatSpaceDirection (b j)` to `(0, eⱼ)`. The
identity therefore holds for the field `v ∘ c⁻¹` on `ℝ × Model 3`, for every test function
supported in `c '' K`. On the open part of `c '' K` lying over a straightened domain, the
straightened field is constant along every axial segment. -/
noncomputable section
set_option autoImplicit false
open Set Filter MeasureTheory
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
set_option synthInstance.maxHeartbeats 200000
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

theorem euclideanModelCoordinates_measurePreserving (b : OrthonormalBasis (Fin 3) ℝ E3) :
    MeasurePreserving (euclideanModelCoordinates b) volume volume := by
  have h1 := b.measurePreserving_repr
  have h2 := PiLp.volume_preserving_ofLp (Fin 3)
  have he : (euclideanModelCoordinates b : E3 → Model 3) =
      (WithLp.ofLp : EuclideanSpace ℝ (Fin 3) → (Fin 3 → ℝ)) ∘ b.repr := rfl
  rw [he]
  exact h2.comp h1

theorem realSpaceTimeCoordinates_measurePreserving (b : OrthonormalBasis (Fin 3) ℝ E3) :
    MeasurePreserving (realSpaceTimeCoordinates b) volume volume := by
  have hprod : MeasurePreserving (Prod.map id (euclideanModelCoordinates b))
      ((volume : Measure ℝ).prod (volume : Measure E3))
      ((volume : Measure ℝ).prod (volume : Measure (Model 3))) :=
    (MeasurePreserving.id (volume : Measure ℝ)).prod
      (euclideanModelCoordinates_measurePreserving b)
  exact hprod.comp (WithLp.volume_preserving_ofLp (U := ℝ) (V := E3))

instance instIsAddHaarTimeModel : (volume : Measure (ℝ × Model 3)).IsAddHaarMeasure :=
  MeasureTheory.Measure.prod.instIsAddHaarMeasure volume volume

theorem shiftedRealCoordinates_measurePreserving (b : OrthonormalBasis (Fin 3) ℝ E3)
    (τ : ℝ) (y₀ : Model 3) :
    MeasurePreserving (shiftedRealCoordinates b τ y₀) volume volume :=
  (measurePreserving_add_left (volume : Measure (ℝ × Model 3)) (τ, y₀)).comp
    (realSpaceTimeCoordinates_measurePreserving b)

/-- The shifted real coordinates as a homeomorphism. -/
def shiftedRealHomeomorph (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) :
    ST3 ≃ₜ (ℝ × Model 3) :=
  (realSpaceTimeCoordinates b).toHomeomorph.trans (Homeomorph.addLeft (τ, y₀))

theorem shiftedRealHomeomorph_apply (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (z : ST3) : shiftedRealHomeomorph b τ y₀ z = shiftedRealCoordinates b τ y₀ z := rfl

theorem shiftedRealHomeomorph_coe (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) :
    (shiftedRealHomeomorph b τ y₀ : ST3 → ℝ × Model 3) = shiftedRealCoordinates b τ y₀ := rfl

theorem contDiff_shiftedRealCoordinates (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ)
    (y₀ : Model 3) {n : WithTop ℕ∞} : ContDiff ℝ n (shiftedRealCoordinates b τ y₀) :=
  contDiff_const.add (realSpaceTimeCoordinates b).contDiff

/-- Space derivatives of a pulled back function. -/
theorem fderiv_comp_shiftedReal_space (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ)
    (y₀ : Model 3) {Φ : ℝ × Model 3 → ℝ} (hΦ : Differentiable ℝ Φ) (z : ST3) (j : Fin 3) :
    fderiv ℝ (Φ ∘ shiftedRealCoordinates b τ y₀) z (heatSpaceDirection (b j)) =
      fderiv ℝ Φ (shiftedRealCoordinates b τ y₀ z) (0, localModelBasis j) := by
  rw [fderiv_comp z (hΦ _) (shiftedRealCoordinates_hasFDerivAt b τ y₀ z).differentiableAt,
    (shiftedRealCoordinates_hasFDerivAt b τ y₀ z).fderiv, ContinuousLinearMap.comp_apply]
  congr 1
  exact realSpaceTimeCoordinates_space b j

/-- **The weak Lie identity in time-chart coordinates.** -/
theorem weakLie_model_coordinates {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ} {y₀ : Model 3}
    {A : Model 3 → Model 3} {K : Set ST3} {v : ST3 → Model 3}
    (hweak : ∀ φ : ST3 → ℝ, ContDiff ℝ 1 φ → HasCompactSupport φ → tsupport φ ⊆ K →
      ∀ k : Fin 3, ∫ z, weakLieIntegrand (v z) (A (shiftedRealCoordinates b τ y₀ z).2)
        (fderiv ℝ A (shiftedRealCoordinates b τ y₀ z).2) (φ z)
        (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k = 0)
    (Φ : ℝ × Model 3 → ℝ) (hΦ : ContDiff ℝ 1 Φ) (hΦc : HasCompactSupport Φ)
    (hΦK : tsupport Φ ⊆ shiftedRealCoordinates b τ y₀ '' K) (k : Fin 3) :
    ∫ x, weakLieIntegrand (v ((shiftedRealHomeomorph b τ y₀).symm x)) (A x.2) (fderiv ℝ A x.2)
      (Φ x) (fun j => fderiv ℝ Φ x (0, localModelBasis j)) k = 0 := by
  set c := shiftedRealHomeomorph b τ y₀ with hcdef
  have hcc : (c : ST3 → ℝ × Model 3) = shiftedRealCoordinates b τ y₀ := rfl
  have h1 : ContDiff ℝ 1 (Φ ∘ c) := by
    rw [hcc]
    exact hΦ.comp (contDiff_shiftedRealCoordinates b τ y₀)
  have h2 : HasCompactSupport (Φ ∘ c) := hΦc.comp_homeomorph c
  have h3 : tsupport (Φ ∘ c) ⊆ K := by
    rw [tsupport_comp_eq_preimage Φ c]
    intro z hz
    obtain ⟨z', hz', hzz'⟩ := hΦK hz
    have : z' = z := c.injective (by rw [hcc]; exact hzz')
    exact this ▸ hz'
  have h := hweak (Φ ∘ c) h1 h2 h3 k
  have hdiff : Differentiable ℝ Φ := hΦ.differentiable (by norm_num)
  have hpt : ∀ z : ST3, weakLieIntegrand (v z) (A (shiftedRealCoordinates b τ y₀ z).2)
      (fderiv ℝ A (shiftedRealCoordinates b τ y₀ z).2) ((Φ ∘ c) z)
      (fun j => fderiv ℝ (Φ ∘ c) z (heatSpaceDirection (b j))) k =
      (fun x : ℝ × Model 3 => weakLieIntegrand (v (c.symm x)) (A x.2) (fderiv ℝ A x.2)
        (Φ x) (fun j => fderiv ℝ Φ x (0, localModelBasis j)) k) (c z) := by
    intro z
    have hsymm : c.symm (c z) = z := c.symm_apply_apply z
    simp only [hsymm]
    congr 1
    funext j
    rw [hcc]
    exact fderiv_comp_shiftedReal_space b τ y₀ hdiff z j
  have hmp : MeasurePreserving (c : ST3 → ℝ × Model 3) volume volume := by
    rw [hcc]
    exact shiftedRealCoordinates_measurePreserving b τ y₀
  have hcomp := hmp.integral_comp c.measurableEmbedding
    (fun x : ℝ × Model 3 => weakLieIntegrand (v (c.symm x)) (A x.2) (fderiv ℝ A x.2)
      (Φ x) (fun j => fderiv ℝ Φ x (0, localModelBasis j)) k)
  rw [← hcomp]
  exact Eq.trans (integral_congr_ae (Eventually.of_forall fun z => (hpt z).symm)) h

/-- The field in time-chart coordinates is continuous on the image of the compact set. -/
theorem continuousOn_model_coordinates {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ}
    {y₀ : Model 3} {K : Set ST3} {v : ST3 → Model 3} (hv : ContinuousOn v K) :
    ContinuousOn (fun x => v ((shiftedRealHomeomorph b τ y₀).symm x))
      (shiftedRealCoordinates b τ y₀ '' K) := by
  refine hv.comp (shiftedRealHomeomorph b τ y₀).symm.continuous.continuousOn ?_
  rintro _ ⟨z, hz, rfl⟩
  have : (shiftedRealHomeomorph b τ y₀).symm (shiftedRealCoordinates b τ y₀ z) = z :=
    (shiftedRealHomeomorph b τ y₀).symm_apply_apply z
  simpa [this] using hz

/-- The working domain of a straightening inside the image of `K`. -/
def modelDomain (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (K : Set ST3)
    (O : Set (Model 3)) : Set (ℝ × Model 3) :=
  shiftedRealCoordinates b τ y₀ '' interior K ∩ {x | x.2 ∈ O}

theorem isOpen_modelDomain (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (K : Set ST3) {O : Set (Model 3)} (hO : IsOpen O) : IsOpen (modelDomain b τ y₀ K O) := by
  refine IsOpen.inter ?_ (hO.preimage continuous_snd)
  rw [← shiftedRealHomeomorph_coe]
  exact (shiftedRealHomeomorph b τ y₀).isOpenMap _ isOpen_interior

theorem modelDomain_subset (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (K : Set ST3) (O : Set (Model 3)) :
    modelDomain b τ y₀ K O ⊆ shiftedRealCoordinates b τ y₀ '' K :=
  fun _ hx => image_mono interior_subset hx.1

/-- **Invariance of the straightened limit field.** A continuous `v` on `K` satisfying the
weak Lie identity of `A` in the shifted coordinates, and a straightening of `A`: on the
open part of `c '' K` over the straightened domain, the straightened field is constant along
every axial segment. -/
theorem straightened_model_invariant {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ}
    {y₀ : Model 3} {A : Model 3 → Model 3} (S : Straightening A) {K : Set ST3}
    {v : ST3 → Model 3} (hv : ContinuousOn v K)
    (hweak : ∀ φ : ST3 → ℝ, ContDiff ℝ 1 φ → HasCompactSupport φ → tsupport φ ⊆ K →
      ∀ k : Fin 3, ∫ z, weakLieIntegrand (v z) (A (shiftedRealCoordinates b τ y₀ z).2)
        (fderiv ℝ A (shiftedRealCoordinates b τ y₀ z).2) (φ z)
        (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k = 0)
    {p : ℝ × Model 3} {s : ℝ}
    (hseg : ∀ r ∈ Icc (0:ℝ) 1, p + (r*s) • axialDir ∈ S.domain (modelDomain b τ y₀ K S.O)) :
    S.field (fun x => v ((shiftedRealHomeomorph b τ y₀).symm x)) (p + s • axialDir) =
      S.field (fun x => v ((shiftedRealHomeomorph b τ y₀).symm x)) p :=
  S.field_invariant (isOpen_modelDomain b τ y₀ K S.isOpen_O) (fun _ hx => hx.2)
    ((continuousOn_model_coordinates hv).mono (modelDomain_subset b τ y₀ K S.O))
    (fun Φ hΦ hΦc hΦΩ k => weakLie_model_coordinates hweak Φ hΦ hΦc
      (hΦΩ.trans (modelDomain_subset b τ y₀ K S.O)) k) hseg

end BryantVerification.ParabolicLp
