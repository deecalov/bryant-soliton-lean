import BryantSymmetry.WeakLieStraightening

/-! Invariance along the flow of a straightened field.

If `v` satisfies the weak form of `L_a v = 0` on an open set of space-time and `S` straightens
`a`, then the straightened field is constant along every axial segment of the straightened
domain. In the original coordinates: `v` at `Ψ(w + s e₃)` is the image of `v` at `Ψ w` under
`DΨ(w + s e₃) ∘ DΞ(Ψ w)`, the differential of the flow `y ↦ Ψ(Ξ y + s e₃)` of `a`. -/
noncomputable section
set_option autoImplicit false
open Set Filter MeasureTheory Metric
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 1600000

namespace Straightening
variable {a : Model 3 → Model 3} (S : Straightening a)

theorem continuousOn_field {Ω : Set (ℝ × Model 3)} {v : ℝ × Model 3 → Model 3}
    (hv : ContinuousOn v Ω) : ContinuousOn (S.field v) (S.domain Ω) := by
  have hΨt : ContinuousOn (fun x : ℝ × Model 3 => (x.1, S.Ψ x.2)) (S.domain Ω) :=
    S.continuousOn_Ψt.mono fun x hx => hx.1
  have hD : ContinuousOn (fun x : ℝ × Model 3 => fderiv ℝ S.Ξ (S.Ψ x.2)) (S.domain Ω) := by
    have h1 := S.smooth_Ξ.continuousOn_fderiv_of_isOpen S.isOpen_O (by simp)
    exact h1.comp (S.smooth_Ψ.continuousOn.comp continuous_snd.continuousOn fun x hx => hx.1)
      fun x hx => S.mapsTo_Ψ hx.1
  exact hD.clm_apply (hv.comp hΨt fun x hx => hx.2)

/-- **Weak commutation with `a` gives invariance along its straightened flow.** -/
theorem field_invariant {Ω : Set (ℝ × Model 3)} (hΩ : IsOpen Ω) (hΩO : ∀ x ∈ Ω, x.2 ∈ S.O)
    {v : ℝ × Model 3 → Model 3} (hv : ContinuousOn v Ω)
    (hweak : ∀ φ : ℝ × Model 3 → ℝ, ContDiff ℝ 1 φ → HasCompactSupport φ → tsupport φ ⊆ Ω →
      ∀ k : Fin 3, ∫ x, weakLieIntegrand (v x) (a x.2) (fderiv ℝ a x.2) (φ x)
        (fun j => fderiv ℝ φ x (0, localModelBasis j)) k = 0)
    {p : ℝ × Model 3} {s : ℝ} (hseg : ∀ r ∈ Icc (0:ℝ) 1, p + (r*s) • axialDir ∈ S.domain Ω) :
    S.field v (p + s • axialDir) = S.field v p := by
  funext k
  have hc : ContinuousOn (fun x => S.field v x k) (S.domain Ω) :=
    (continuous_apply k).comp_continuousOn (S.continuousOn_field hv)
  exact eq_of_weak_axial_deriv_zero (S.isOpen_domain hΩ) hc
    (fun ψ hψ hψc hψΩ => S.weak_axial hΩ hΩO hv hweak hψ hψc hψΩ k) hseg

/-- The invariance in the original coordinates. -/
theorem transport_invariant {Ω : Set (ℝ × Model 3)} (hΩ : IsOpen Ω) (hΩO : ∀ x ∈ Ω, x.2 ∈ S.O)
    {v : ℝ × Model 3 → Model 3} (hv : ContinuousOn v Ω)
    (hweak : ∀ φ : ℝ × Model 3 → ℝ, ContDiff ℝ 1 φ → HasCompactSupport φ → tsupport φ ⊆ Ω →
      ∀ k : Fin 3, ∫ x, weakLieIntegrand (v x) (a x.2) (fderiv ℝ a x.2) (φ x)
        (fun j => fderiv ℝ φ x (0, localModelBasis j)) k = 0)
    {t : ℝ} {w : Model 3} {s : ℝ}
    (hseg : ∀ r ∈ Icc (0:ℝ) 1, ((t, w) + (r*s) • axialDir) ∈ S.domain Ω) :
    v (t, S.Ψ (w + s • localModelBasis 2)) =
      fderiv ℝ S.Ψ (w + s • localModelBasis 2) (fderiv ℝ S.Ξ (S.Ψ w) (v (t, S.Ψ w))) := by
  have h := S.field_invariant hΩ hΩO hv hweak hseg
  have hpt : ((t, w) + s • axialDir : ℝ × Model 3) = (t, w + s • localModelBasis 2) := by
    simp [axialDir]
  rw [hpt] at h
  have hw1 : w + s • localModelBasis 2 ∈ S.O' := by
    have := (hseg 1 ⟨zero_le_one, le_rfl⟩).1
    simpa [axialDir] using this
  have hcomp := S.fderiv_Ξ_comp_Ψ (S.mapsTo_Ψ hw1)
  rw [S.left_inv _ hw1] at hcomp
  -- apply DΨ to both sides of the invariance
  have h2 := congrArg (fderiv ℝ S.Ψ (w + s • localModelBasis 2)) h
  simp only [field] at h2
  rw [← h2]
  have hinv : (fderiv ℝ S.Ψ (w + s • localModelBasis 2)).comp
      (fderiv ℝ S.Ξ (S.Ψ (w + s • localModelBasis 2))) = ContinuousLinearMap.id ℝ (Model 3) := by
    have hy := S.mapsTo_Ψ hw1
    have hev : S.Ψ ∘ S.Ξ =ᶠ[𝓝 (S.Ψ (w + s • localModelBasis 2))] id := by
      filter_upwards [S.isOpen_O.mem_nhds hy] with y hy'
      exact S.right_inv y hy'
    have hΨ' : DifferentiableAt ℝ S.Ψ (S.Ξ (S.Ψ (w + s • localModelBasis 2))) := by
      rw [S.left_inv _ hw1]
      exact (S.contDiffAt_Ψ hw1).differentiableAt (by simp)
    have h1 : fderiv ℝ (S.Ψ ∘ S.Ξ) (S.Ψ (w + s • localModelBasis 2)) =
        ContinuousLinearMap.id ℝ (Model 3) := by
      rw [hev.fderiv_eq, fderiv_id]
    rw [fderiv_comp _ hΨ' ((S.contDiffAt_Ξ hy).differentiableAt (by simp)),
      S.left_inv _ hw1] at h1
    exact h1
  have := congrArg (fun L : Model 3 →L[ℝ] Model 3 => L (v (t, S.Ψ (w + s • localModelBasis 2))))
    hinv
  simpa using this.symm

end Straightening

end BryantVerification.ParabolicLp
