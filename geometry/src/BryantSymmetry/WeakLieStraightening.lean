import BryantSymmetry.StraighteningCalculus

/-! Straightening the weak Lie identity.

Let `S` be a straightening of a smooth vector field `a` (inverse smooth maps `Ψ : O' → O`,
`Ξ : O → O'` with `DΨ e₃ = a ∘ Ψ`). If a field `v`, continuous on an open set `Ω` of space-time,
satisfies the weak form of `L_a v = 0` there, then the straightened field
`ṽ(t, w) = DΞ(Ψ w) v(t, Ψ w)` has vanishing weak derivative along the third coordinate on the
straightened domain. The proof tests the weak Lie identity of `v` against the covectors
`φ_m = θ · (DΞ)_{km} · χ(t, Ξ y)` (with a cutoff `θ`), collapses the summed integrand to
`(DΞ v)_k (∂₃χ + (div a) χ)`, changes variables `y = Ψ w` and divides by the Jacobian, whose axial
derivative is `(div a ∘ Ψ)` times itself by Jacobi's formula. -/
noncomputable section
set_option autoImplicit false
open Set Filter MeasureTheory Metric
open scoped Topology ContDiff Manifold
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 1600000
set_option synthInstance.maxHeartbeats 200000

section Tools

/-- A smooth cutoff equal to one near a compact set and supported in a given open
neighbourhood of it. -/
theorem exists_cutoff_X4 {K Ω : Set (ℝ × Model 3)} (hK : IsCompact K) (hΩ : IsOpen Ω)
    (hKΩ : K ⊆ Ω) :
    ∃ θ : ℝ × Model 3 → ℝ, ContDiff ℝ ∞ θ ∧ HasCompactSupport θ ∧ tsupport θ ⊆ Ω ∧
      ∀ x ∈ K, θ =ᶠ[𝓝 x] fun _ => 1 := by
  obtain ⟨δ, hδ, hthick⟩ := hK.exists_thickening_subset_open hΩ hKΩ
  have hδ2 : 0 < δ/2 := half_pos hδ
  have hs : IsClosed (thickening (δ/2) K)ᶜ := isOpen_thickening.isClosed_compl
  have hd : Disjoint (thickening (δ/2) K)ᶜ K :=
    disjoint_compl_left_iff_subset.mpr (self_subset_thickening hδ2 K)
  obtain ⟨f, hf0, hf1, -⟩ := exists_contMDiffMap_zero_one_nhds_of_isClosed 𝓘(ℝ, ℝ × Model 3)
    hs hK.isClosed hd (n := (⊤ : ℕ∞))
  have hsupp : Function.support f ⊆ thickening (δ/2) K := by
    intro x hx
    by_contra hnot
    exact hx (hf0.self_of_nhdsSet x hnot)
  have htsupp : tsupport f ⊆ cthickening (δ/2) K :=
    (closure_mono hsupp).trans (closure_thickening_subset_cthickening _ _)
  refine ⟨f, contMDiff_iff_contDiff.mp f.contMDiff, ?_, ?_, ?_⟩
  · exact (hK.cthickening).of_isClosed_subset (isClosed_tsupport _) htsupp
  · exact htsupp.trans ((cthickening_subset_thickening' hδ (half_lt_self hδ) K).trans hthick)
  · intro x hx
    exact hf1.filter_mono (nhds_le_nhdsSet hx)

/-- A cutoff times a function `C¹` on an open set containing the cutoff's support is `C¹`. -/
theorem contDiff_mul_of_tsupport {U : Set (ℝ × Model 3)} (hU : IsOpen U)
    {θ G : ℝ × Model 3 → ℝ} (hθ : ContDiff ℝ 1 θ) (hG : ContDiffOn ℝ 1 G U)
    (hθU : tsupport θ ⊆ U) : ContDiff ℝ 1 (fun x => θ x * G x) := by
  refine contDiff_iff_contDiffAt.2 fun x => ?_
  by_cases hx : x ∈ U
  · exact hθ.contDiffAt.mul (hG.contDiffAt (hU.mem_nhds hx))
  · have hx' : x ∉ tsupport θ := fun h => hx (hθU h)
    have h0 : (fun x => θ x * G x) =ᶠ[𝓝 x] fun _ => 0 := by
      filter_upwards [notMem_tsupport_iff_eventuallyEq.mp hx'] with y hy
      simp [hy]
    exact contDiffAt_const.congr_of_eventuallyEq h0

/-- A function continuous on an open set and vanishing off a compact subset is integrable. -/
theorem integrable_of_continuousOn_vanish {Ω K : Set (ℝ × Model 3)} (hΩ : IsOpen Ω)
    (hK : IsCompact K) (hKΩ : K ⊆ Ω) {F : ℝ × Model 3 → ℝ} (hF : ContinuousOn F Ω)
    (h0 : ∀ x, x ∉ K → F x = 0) : Integrable F := by
  have hc : Continuous F := by
    refine continuous_iff_continuousAt.2 fun x => ?_
    by_cases hx : x ∈ Ω
    · exact hF.continuousAt (hΩ.mem_nhds hx)
    · have hxK : x ∉ K := fun h => hx (hKΩ h)
      have hev : (fun _ => (0:ℝ)) =ᶠ[𝓝 x] F := by
        filter_upwards [hK.isClosed.isOpen_compl.mem_nhds hxK] with y hy
        exact (h0 y hy).symm
      exact continuousAt_const.congr hev
  exact hc.integrable_of_hasCompactSupport (HasCompactSupport.intro hK h0)

end Tools

namespace Straightening
variable {a : Model 3 → Model 3} (S : Straightening a)

/-- The straightened field. -/
def field (v : ℝ × Model 3 → Model 3) (x : ℝ × Model 3) : Model 3 :=
  fderiv ℝ S.Ξ (S.Ψ x.2) (v (x.1, S.Ψ x.2))

/-- The straightened domain of a space-time set. -/
def domain (Ω : Set (ℝ × Model 3)) : Set (ℝ × Model 3) :=
  {x | x.2 ∈ S.O' ∧ (x.1, S.Ψ x.2) ∈ Ω}

/-- The Jacobian of the straightening. -/
def jac (w : Model 3) : ℝ := |(fderiv ℝ S.Ψ w).det|

theorem continuousOn_Ψt :
    ContinuousOn (fun x : ℝ × Model 3 => (x.1, S.Ψ x.2)) {x | x.2 ∈ S.O'} :=
  continuous_fst.continuousOn.prodMk
    (S.smooth_Ψ.continuousOn.comp continuous_snd.continuousOn fun _ hx => hx)

theorem isOpen_domain {Ω : Set (ℝ × Model 3)} (hΩ : IsOpen Ω) : IsOpen (S.domain Ω) :=
  S.continuousOn_Ψt.isOpen_inter_preimage (S.isOpen_O'.preimage continuous_snd) hΩ

theorem image_domain {Ω : Set (ℝ × Model 3)} (hΩO : ∀ x ∈ Ω, x.2 ∈ S.O) :
    (fun x : ℝ × Model 3 => (x.1, S.Ψ x.2)) '' S.domain Ω = Ω := by
  ext y
  constructor
  · rintro ⟨x, hx, rfl⟩
    exact hx.2
  · intro hy
    refine ⟨(y.1, S.Ξ y.2), ⟨S.mapsTo_Ξ (hΩO y hy), ?_⟩, ?_⟩
    · simp only
      rw [S.right_inv y.2 (hΩO y hy)]
      exact hy
    · simp only
      rw [S.right_inv y.2 (hΩO y hy)]

theorem det_ne_zero {w : Model 3} (hw : w ∈ S.O') : (fderiv ℝ S.Ψ w).det ≠ 0 := by
  have h := S.fderiv_Ξ_comp_Ψ (S.mapsTo_Ψ hw)
  rw [S.left_inv w hw] at h
  have hd : (fderiv ℝ S.Ξ (S.Ψ w)).det * (fderiv ℝ S.Ψ w).det = 1 := by
    have := congrArg (fun L : Model 3 →L[ℝ] Model 3 => L.det) h
    simpa [ContinuousLinearMap.det, LinearMap.det_comp] using this
  intro h0
  rw [h0, mul_zero] at hd
  exact zero_ne_one hd

theorem jac_pos {w : Model 3} (hw : w ∈ S.O') : 0 < S.jac w :=
  abs_pos.mpr (S.det_ne_zero hw)

theorem hasDerivAt_jac {w : Model 3} (hw : w ∈ S.O') :
    HasDerivAt (fun r : ℝ => S.jac (w + r • localModelBasis 2)) (divA a (S.Ψ w) * S.jac w) 0 := by
  have hd := S.hasDerivAt_det hw
  have hne' : (fderiv ℝ S.Ψ (w + (0:ℝ) • localModelBasis 2)).det ≠ 0 := by
    simpa using S.det_ne_zero hw
  have h := (hasDerivAt_abs hne').comp (0:ℝ) hd
  refine h.congr_deriv ?_
  simp only [zero_smul, add_zero, jac]
  rw [mul_left_comm, sign_mul_self]

theorem det_fderiv_matrix (v : Model 3) : (fderiv ℝ S.Ψ v).det =
    Matrix.det (Matrix.of fun i j => fderiv ℝ S.Ψ v (localModelBasis j) i) := by
  show LinearMap.det (fderiv ℝ S.Ψ v : Model 3 →ₗ[ℝ] Model 3) = _
  rw [← LinearMap.det_toMatrix']
  congr 1

theorem contDiffAt_jac {w : Model 3} (hw : w ∈ S.O') : ContDiffAt ℝ 1 S.jac w := by
  have hΨ2 : ContDiffAt ℝ 2 S.Ψ w := (S.contDiffAt_Ψ hw).of_le (by decide)
  have hD : ContDiffAt ℝ 1 (fderiv ℝ S.Ψ) w := hΨ2.fderiv_right (m := 1) (by norm_num)
  have he : ∀ i j : Fin 3, ContDiffAt ℝ 1 (fun v => fderiv ℝ S.Ψ v (localModelBasis j) i) w :=
    fun i j => contDiffAt_pi.1 (hD.clm_apply (contDiffAt_const (c := localModelBasis j))) i
  have hdet : ContDiffAt ℝ 1 (fun v => (fderiv ℝ S.Ψ v).det) w := by
    simp only [S.det_fderiv_matrix, Matrix.det_fin_three, Matrix.of_apply]
    exact (((((((he 0 0).mul (he 1 1)).mul (he 2 2)).sub (((he 0 0).mul (he 1 2)).mul (he 2 1))).sub
      (((he 0 1).mul (he 1 0)).mul (he 2 2))).add (((he 0 1).mul (he 1 2)).mul (he 2 0))).add
      (((he 0 2).mul (he 1 0)).mul (he 2 1))).sub (((he 0 2).mul (he 1 1)).mul (he 2 0))
  exact (contDiffAt_abs (S.det_ne_zero hw)).comp w hdet

/-- **Straightening of the weak Lie identity.** -/
theorem weak_axial {Ω : Set (ℝ × Model 3)} (hΩ : IsOpen Ω) (hΩO : ∀ x ∈ Ω, x.2 ∈ S.O)
    {v : ℝ × Model 3 → Model 3} (hv : ContinuousOn v Ω)
    (hweak : ∀ φ : ℝ × Model 3 → ℝ, ContDiff ℝ 1 φ → HasCompactSupport φ → tsupport φ ⊆ Ω →
      ∀ k : Fin 3, ∫ x, weakLieIntegrand (v x) (a x.2) (fderiv ℝ a x.2) (φ x)
        (fun j => fderiv ℝ φ x (0, localModelBasis j)) k = 0)
    {ψ : ℝ × Model 3 → ℝ} (hψ : ContDiff ℝ 1 ψ) (hψc : HasCompactSupport ψ)
    (hψΩ : tsupport ψ ⊆ S.domain Ω) (k : Fin 3) :
    ∫ x, S.field v x k * fderiv ℝ ψ x axialDir = 0 := by
  have hΩ' : IsOpen (S.domain Ω) := S.isOpen_domain hΩ
  have hmemO' : ∀ x ∈ S.domain Ω, x.2 ∈ S.O' := fun x hx => hx.1
  have hmemΩ : ∀ x ∈ S.domain Ω, (x.1, S.Ψ x.2) ∈ Ω := fun x hx => hx.2
  -- the quotient test function
  have hχsupp0 : Function.support (fun x : ℝ × Model 3 => ψ x / S.jac x.2) ⊆
      Function.support ψ := by
    intro x hx
    simp only [Function.mem_support] at hx ⊢
    intro h0
    apply hx
    rw [h0, zero_div]
  have hχsupp : tsupport (fun x : ℝ × Model 3 => ψ x / S.jac x.2) ⊆ tsupport ψ :=
    closure_mono hχsupp0
  have hχc : HasCompactSupport (fun x : ℝ × Model 3 => ψ x / S.jac x.2) := hψc.mono hχsupp0
  have hχ : ContDiff ℝ 1 (fun x : ℝ × Model 3 => ψ x / S.jac x.2) := by
    refine contDiff_iff_contDiffAt.2 fun x => ?_
    by_cases hx : x ∈ S.domain Ω
    · exact hψ.contDiffAt.div ((S.contDiffAt_jac (hmemO' x hx)).comp x contDiffAt_snd)
        (S.jac_pos (hmemO' x hx)).ne'
    · have hx' : x ∉ tsupport ψ := fun h => hx (hψΩ h)
      have h0 : (fun x : ℝ × Model 3 => ψ x / S.jac x.2) =ᶠ[𝓝 x] fun _ => 0 := by
        filter_upwards [notMem_tsupport_iff_eventuallyEq.mp hx'] with y hy
        simp [hy]
      exact contDiffAt_const.congr_of_eventuallyEq h0
  set χ : ℝ × Model 3 → ℝ := fun x => ψ x / S.jac x.2 with hχdef
  -- compact sets
  have hK'Ω' : tsupport χ ⊆ S.domain Ω := hχsupp.trans hψΩ
  have hKc : IsCompact ((fun x : ℝ × Model 3 => (x.1, S.Ψ x.2)) '' tsupport χ) :=
    hχc.image_of_continuousOn (S.continuousOn_Ψt.mono fun x hx => hmemO' x (hK'Ω' hx))
  have hKΩ : (fun x : ℝ × Model 3 => (x.1, S.Ψ x.2)) '' tsupport χ ⊆ Ω := by
    rintro _ ⟨x, hx, rfl⟩
    exact hmemΩ x (hK'Ω' hx)
  set K := (fun x : ℝ × Model 3 => (x.1, S.Ψ x.2)) '' tsupport χ with hKdef
  obtain ⟨θ, hθ, hθc, hθΩ, hθ1⟩ := exists_cutoff_X4 hKc hΩ hKΩ
  -- the test covectors
  set G : Fin 3 → ℝ × Model 3 → ℝ := fun m x =>
    fderiv ℝ S.Ξ x.2 (localModelBasis m) k * χ (x.1, S.Ξ x.2) with hGdef
  have hGsmooth : ∀ m, ∀ x ∈ Ω, ContDiffAt ℝ 1 (G m) x := by
    intro m x hx
    have hΞ := S.contDiffAt_Ξ (hΩO x hx)
    have h1 : ContDiffAt ℝ 1 (fun x : ℝ × Model 3 => fderiv ℝ S.Ξ x.2 (localModelBasis m) k) x := by
      have hD := ((hΞ.of_le (by decide : (2 : WithTop ℕ∞) ≤ ∞)).fderiv_right (m := 1)
        (by norm_num)).comp x contDiffAt_snd
      exact contDiffAt_pi.1 (hD.clm_apply contDiffAt_const) k
    have h2 : ContDiffAt ℝ 1 (fun x : ℝ × Model 3 => χ (x.1, S.Ξ x.2)) x :=
      hχ.contDiffAt.comp x (contDiffAt_fst.prodMk ((hΞ.of_le (by decide)).comp x contDiffAt_snd))
    exact h1.mul h2
  set Φ : Fin 3 → ℝ × Model 3 → ℝ := fun m x => θ x * G m x with hΦdef
  have hΦ : ∀ m, ContDiff ℝ 1 (Φ m) := fun m =>
    contDiff_mul_of_tsupport hΩ (hθ.of_le (by decide))
      (fun x hx => (hGsmooth m x hx).contDiffWithinAt) hθΩ
  have hP1 : ∀ m, ∀ y, y ∉ K → Φ m y = 0 := by
    intro m y hy
    by_cases hyΩ : y ∈ Ω
    · have hG0 : G m y = 0 := by
        simp only [hGdef]
        by_contra hne
        have hχne : χ (y.1, S.Ξ y.2) ≠ 0 := right_ne_zero_of_mul hne
        apply hy
        refine ⟨(y.1, S.Ξ y.2), subset_closure hχne, ?_⟩
        simp only
        rw [S.right_inv y.2 (hΩO y hyΩ)]
      simp only [hΦdef, hG0, mul_zero]
    · have hθ0 : θ y = 0 := image_eq_zero_of_notMem_tsupport fun h => hyΩ (hθΩ h)
      simp only [hΦdef, hθ0, zero_mul]
  have hΦsupp : ∀ m, tsupport (Φ m) ⊆ K := fun m =>
    closure_minimal (fun y hy => by_contra fun h => hy (hP1 m y h)) hKc.isClosed
  have hΦc : ∀ m, HasCompactSupport (Φ m) := fun m =>
    hKc.of_isClosed_subset (isClosed_tsupport _) (hΦsupp m)
  have hP2 : ∀ m, ∀ x ∈ K, Φ m =ᶠ[𝓝 x] G m := by
    intro m x hx
    filter_upwards [hθ1 x hx] with y hy
    simp only [hΦdef, hy, one_mul]
  -- the summed integrand
  set F : ℝ × Model 3 → ℝ := fun x => fderiv ℝ S.Ξ x.2 (v x) k *
    (fderiv ℝ χ (x.1, S.Ξ x.2) axialDir + divA a x.2 * χ (x.1, S.Ξ x.2)) with hFdef
  have hsum : ∀ x, (∑ m, weakLieIntegrand (v x) (a x.2) (fderiv ℝ a x.2) (Φ m x)
      (fun j => fderiv ℝ (Φ m) x (0, localModelBasis j)) m) = K.indicator F x := by
    intro x
    by_cases hxK : x ∈ K
    · rw [indicator_of_mem hxK]
      have hxΩ : x ∈ Ω := hKΩ hxK
      have hxO : x.2 ∈ S.O := hΩO x hxΩ
      have hΞ := S.contDiffAt_Ξ hxO
      have hval : ∀ m, Φ m x = G m x := fun m => (hP2 m x hxK).eq_of_nhds
      have hder : ∀ m, fderiv ℝ (Φ m) x = fderiv ℝ (G m) x := fun m => (hP2 m x hxK).fderiv_eq
      -- derivatives of the two factors of G
      have hdM : ∀ m, DifferentiableAt ℝ
          (fun x : ℝ × Model 3 => fderiv ℝ S.Ξ x.2 (localModelBasis m) k) x := by
        intro m
        have hD := ((hΞ.of_le (by decide : (2 : WithTop ℕ∞) ≤ ∞)).fderiv_right (m := 1)
          (by norm_num)).comp x contDiffAt_snd
        exact (contDiffAt_pi.1 (hD.clm_apply contDiffAt_const) k).differentiableAt one_ne_zero
      have hdχ : DifferentiableAt ℝ (fun x : ℝ × Model 3 => χ (x.1, S.Ξ x.2)) x :=
        (hχ.contDiffAt.comp x (contDiffAt_fst.prodMk
          ((hΞ.of_le (by decide)).comp x contDiffAt_snd))).differentiableAt one_ne_zero
      have hdMsnd : ∀ m j, fderiv ℝ (fun x : ℝ × Model 3 => fderiv ℝ S.Ξ x.2 (localModelBasis m) k)
          x (0, localModelBasis j) =
          fderiv ℝ (fun y => fderiv ℝ S.Ξ y (localModelBasis m) k) x.2 (localModelBasis j) := by
        intro m j
        have hy : DifferentiableAt ℝ (fun y => fderiv ℝ S.Ξ y (localModelBasis m) k) x.2 := by
          have hD := (hΞ.of_le (by decide : (2 : WithTop ℕ∞) ≤ ∞)).fderiv_right (m := 1)
            (by norm_num)
          exact (contDiffAt_pi.1 (hD.clm_apply contDiffAt_const) k).differentiableAt one_ne_zero
        have h : HasFDerivAt (fun x : ℝ × Model 3 => fderiv ℝ S.Ξ x.2 (localModelBasis m) k)
            ((fderiv ℝ (fun y => fderiv ℝ S.Ξ y (localModelBasis m) k) x.2).comp
              (ContinuousLinearMap.snd ℝ ℝ (Model 3))) x := hy.hasFDerivAt.comp x hasFDerivAt_snd
        rw [h.fderiv]
        rfl
      have hGder : ∀ m j, fderiv ℝ (G m) x (0, localModelBasis j) =
          fderiv ℝ (fun y => fderiv ℝ S.Ξ y (localModelBasis m) k) x.2 (localModelBasis j) *
            χ (x.1, S.Ξ x.2) + fderiv ℝ S.Ξ x.2 (localModelBasis m) k *
            fderiv ℝ (fun x : ℝ × Model 3 => χ (x.1, S.Ξ x.2)) x (0, localModelBasis j) := by
        intro m j
        rw [show G m = fun x : ℝ × Model 3 =>
          fderiv ℝ S.Ξ x.2 (localModelBasis m) k * χ (x.1, S.Ξ x.2) from rfl,
          CGHCoordinates.fderiv_mul_apply (hdM m) hdχ, hdMsnd]
      have hM := fun m => S.oneForm_component hxO k m
      have hχa : ∑ j, a x.2 j * fderiv ℝ (fun x : ℝ × Model 3 => χ (x.1, S.Ξ x.2)) x
          (0, localModelBasis j) = fderiv ℝ χ (x.1, S.Ξ x.2) axialDir := by
        have hcomp : HasFDerivAt (fun x : ℝ × Model 3 => χ (x.1, S.Ξ x.2))
            ((fderiv ℝ χ (x.1, S.Ξ x.2)).comp ((ContinuousLinearMap.fst ℝ ℝ (Model 3)).prod
              ((fderiv ℝ S.Ξ x.2).comp (ContinuousLinearMap.snd ℝ ℝ (Model 3))))) x := by
          have hin : HasFDerivAt (fun x : ℝ × Model 3 => (x.1, S.Ξ x.2))
              ((ContinuousLinearMap.fst ℝ ℝ (Model 3)).prod
                ((fderiv ℝ S.Ξ x.2).comp (ContinuousLinearMap.snd ℝ ℝ (Model 3)))) x :=
            hasFDerivAt_fst.prodMk
              (((hΞ.differentiableAt (by simp)).hasFDerivAt).comp x hasFDerivAt_snd)
          exact ((hχ.differentiable (by norm_num) _).hasFDerivAt).comp x hin
        simp only [hcomp.fderiv, ContinuousLinearMap.comp_apply, ContinuousLinearMap.prod_apply,
          ContinuousLinearMap.coe_fst', ContinuousLinearMap.coe_snd']
        have hlin := clm_apply_expand_real ((fderiv ℝ χ (x.1, S.Ξ x.2)).comp
          ((ContinuousLinearMap.inr ℝ ℝ (Model 3)).comp (fderiv ℝ S.Ξ x.2))) (a x.2)
        simp only [ContinuousLinearMap.comp_apply, ContinuousLinearMap.inr_apply,
          S.fderiv_Ξ_a hxO] at hlin
        rw [show axialDir = ((0:ℝ), localModelBasis 2) from rfl, hlin]
      have hid := weakLie_sum_identity (v x) (a x.2) (fderiv ℝ a x.2)
        (fun m => fderiv ℝ S.Ξ x.2 (localModelBasis m) k) (χ (x.1, S.Ξ x.2))
        (fderiv ℝ χ (x.1, S.Ξ x.2) axialDir)
        (fun m j => fderiv ℝ (fun y => fderiv ℝ S.Ξ y (localModelBasis m) k) x.2 (localModelBasis j))
        (fun j => fderiv ℝ (fun x : ℝ × Model 3 => χ (x.1, S.Ξ x.2)) x (0, localModelBasis j))
        hM hχa
      simp only [hval, hder, hGder]
      rw [hid]
      simp only [hFdef]
      rw [clm_apply_expand (fderiv ℝ S.Ξ x.2) (v x) k, divA]
    · rw [indicator_of_notMem hxK]
      have hz : ∀ m, Φ m x = 0 := fun m => hP1 m x hxK
      have hdz : ∀ m, fderiv ℝ (Φ m) x = 0 := by
        intro m
        apply fderiv_of_notMem_tsupport ℝ
        exact fun h => hxK (hΦsupp m h)
      simp [weakLieIntegrand, hz, hdz]
  -- integrability of each term
  have hint : ∀ m ∈ Finset.univ, Integrable (fun x => weakLieIntegrand (v x) (a x.2)
      (fderiv ℝ a x.2) (Φ m x) (fun j => fderiv ℝ (Φ m) x (0, localModelBasis j)) m) := by
    intro m _
    refine integrable_of_continuousOn_vanish hΩ hKc hKΩ ?_ ?_
    · have hac : ContinuousOn (fun x : ℝ × Model 3 => a x.2) Ω :=
        S.smooth_a.continuousOn.comp continuous_snd.continuousOn fun x hx => hΩO x hx
      have hdac : ContinuousOn (fun x : ℝ × Model 3 => fderiv ℝ a x.2) Ω :=
        ((S.smooth_a.continuousOn_fderiv_of_isOpen S.isOpen_O (by simp)).comp
          continuous_snd.continuousOn fun x hx => hΩO x hx)
      have hΦc' : Continuous (Φ m) := (hΦ m).continuous
      have hdΦc : Continuous (fderiv ℝ (Φ m)) := (hΦ m).continuous_fderiv one_ne_zero
      unfold weakLieIntegrand
      refine ((continuous_apply m).comp_continuousOn hv).mul ?_ |>.add ?_
      · refine continuousOn_finsetSum _ fun j _ => ?_
        refine (((continuous_apply j).comp_continuousOn
          (hdac.clm_apply continuousOn_const)).mul hΦc'.continuousOn).add ?_
        exact ((continuous_apply j).comp_continuousOn hac).mul
          (hdΦc.clm_apply continuous_const).continuousOn
      · exact ((continuous_apply m).comp_continuousOn (hdac.clm_apply hv)).mul hΦc'.continuousOn
    · intro x hx
      have hz : Φ m x = 0 := hP1 m x hx
      have hdz : fderiv ℝ (Φ m) x = 0 := by
        apply fderiv_of_notMem_tsupport ℝ
        exact fun h => hx (hΦsupp m h)
      simp [weakLieIntegrand, hz, hdz]
  -- the weak identity, summed
  have hzero : ∫ x, K.indicator F x = 0 := by
    have h := integral_finsetSum (μ := volume) Finset.univ hint
    simp only [hweak (Φ _) (hΦ _) (hΦc _) ((hΦsupp _).trans hKΩ), Finset.sum_const_zero] at h
    rw [← h]
    exact integral_congr_ae (Eventually.of_forall fun x => (hsum x).symm)
  -- change of variables
  have himage := S.image_domain hΩO
  have hmeasK : MeasurableSet K := hKc.isClosed.measurableSet
  have hF0 : ∀ y ∈ Ω \ K, F y = 0 := by
    intro y hy
    have hyO := hΩO y hy.1
    have hnot : (y.1, S.Ξ y.2) ∉ tsupport χ := by
      intro h
      apply hy.2
      refine ⟨(y.1, S.Ξ y.2), h, ?_⟩
      simp only
      rw [S.right_inv y.2 hyO]
    have hχ0 : χ (y.1, S.Ξ y.2) = 0 := image_eq_zero_of_notMem_tsupport hnot
    have hdχ0 : fderiv ℝ χ (y.1, S.Ξ y.2) = 0 := fderiv_of_notMem_tsupport ℝ hnot
    simp only [hFdef, hχ0, hdχ0, zero_apply, mul_zero, add_zero]
  have : (volume : Measure (ℝ × Model 3)).IsAddHaarMeasure :=
    MeasureTheory.Measure.prod.instIsAddHaarMeasure volume volume
  have hcov := integral_image_eq_integral_abs_det_fderiv_smul (μ := (volume : Measure (ℝ × Model 3)))
    (f := fun x : ℝ × Model 3 => (x.1, S.Ψ x.2))
    (f' := fun x => (ContinuousLinearMap.id ℝ ℝ).prodMap (fderiv ℝ S.Ψ x.2))
    hΩ'.measurableSet
    (fun x hx => (HasFDerivAt.prodMap (p := x) (hasFDerivAt_id x.1)
      ((S.contDiffAt_Ψ (hmemO' x hx)).differentiableAt (by simp)).hasFDerivAt).hasFDerivWithinAt)
    (fun x hx x' hx' hxx' => by
      have h1 : x.1 = x'.1 := by simpa using congrArg Prod.fst hxx'
      have h2 : S.Ψ x.2 = S.Ψ x'.2 := by simpa using congrArg Prod.snd hxx'
      have h3 : x.2 = x'.2 := by
        rw [← S.left_inv x.2 (hmemO' x hx), ← S.left_inv x'.2 (hmemO' x' hx'), h2]
      exact Prod.ext h1 h3) F
  rw [himage] at hcov
  have hdet : ∀ x : ℝ × Model 3, |((ContinuousLinearMap.id ℝ ℝ).prodMap (fderiv ℝ S.Ψ x.2)).det| =
      S.jac x.2 := by
    intro x
    simp only [ContinuousLinearMap.det, jac]
    rw [ContinuousLinearMap.coe_prodMap, ContinuousLinearMap.coe_id, LinearMap.det_prodMap,
      LinearMap.det_id, one_mul]
  have hzero' : ∫ x in S.domain Ω, S.jac x.2 * (S.field v x k *
      (fderiv ℝ χ x axialDir + divA a (S.Ψ x.2) * χ x)) = 0 := by
    rw [← hzero, integral_indicator hmeasK, ← setIntegral_eq_of_subset_of_forall_sdiff_eq_zero
      hΩ.measurableSet hKΩ hF0, hcov]
    refine setIntegral_congr_fun hΩ'.measurableSet fun x hx => ?_
    simp only [hdet, smul_eq_mul, hFdef, field]
    rw [S.left_inv x.2 (hmemO' x hx)]
  -- dividing by the Jacobian
  have hpt : ∀ x ∈ S.domain Ω, S.field v x k * fderiv ℝ ψ x axialDir =
      S.jac x.2 * (S.field v x k * (fderiv ℝ χ x axialDir + divA a (S.Ψ x.2) * χ x)) := by
    intro x hx
    have hw := hmemO' x hx
    have hJ := S.jac_pos hw
    have hnum : HasDerivAt (fun h : ℝ => ψ (x + h • axialDir)) (fderiv ℝ ψ x axialDir) 0 := by
      have hl : HasDerivAt (fun h : ℝ => x + h • axialDir) axialDir 0 := by
        simpa using ((hasDerivAt_id (0:ℝ)).smul_const axialDir).const_add x
      have h0 : HasFDerivAt ψ (fderiv ℝ ψ x) (x + (0:ℝ) • axialDir) := by
        rw [zero_smul, add_zero]
        exact (hψ.differentiable (by norm_num) x).hasFDerivAt
      exact h0.comp_hasDerivAt (0:ℝ) hl
    have hden : HasDerivAt (fun h : ℝ => S.jac (x + h • axialDir).2)
        (divA a (S.Ψ x.2) * S.jac x.2) 0 := by
      have he : (fun h : ℝ => S.jac (x + h • axialDir).2) =
          fun h => S.jac (x.2 + h • localModelBasis 2) := by
        funext h
        simp [axialDir]
      rw [he]
      exact S.hasDerivAt_jac hw
    have hq : HasDerivAt (fun h : ℝ => ψ (x + h • axialDir) / S.jac (x + h • axialDir).2)
        ((fderiv ℝ ψ x axialDir * S.jac (x + (0:ℝ) • axialDir).2 -
          ψ (x + (0:ℝ) • axialDir) * (divA a (S.Ψ x.2) * S.jac x.2)) /
          S.jac (x + (0:ℝ) • axialDir).2 ^ 2) 0 :=
      hnum.div hden (by simpa using hJ.ne')
    have hχd : fderiv ℝ χ x axialDir = (fderiv ℝ ψ x axialDir * S.jac x.2 -
        ψ x * (divA a (S.Ψ x.2) * S.jac x.2)) / S.jac x.2 ^ 2 := by
      rw [fderiv_apply_eq_deriv_line (hχ.differentiable (by norm_num) x)]
      have hfun : (fun h : ℝ => χ (x + h • axialDir)) =
          fun h => ψ (x + h • axialDir) / S.jac (x + h • axialDir).2 := rfl
      rw [hfun, hq.deriv]
      simp
    rw [hχd]
    simp only [hχdef]
    field_simp
    ring
  -- conclusion
  rw [← setIntegral_eq_integral_of_forall_compl_eq_zero (s := S.domain Ω) (fun x hx => by
    have hd : fderiv ℝ ψ x = 0 := fderiv_of_notMem_tsupport ℝ fun h => hx (hψΩ h)
    simp [hd])]
  rw [setIntegral_congr_fun hΩ'.measurableSet hpt]
  exact hzero'

end Straightening

end BryantVerification.ParabolicLp
