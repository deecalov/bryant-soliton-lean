import BryantSymmetry.DampedHeatHessian

noncomputable section
open MeasureTheory Real
open scoped ContDiff LineDeriv
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- A compactly supported smooth real source, on the actual Hilbert product
used by the Fourier operator. -/
def compactHeatSource (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f)
    (hc : HasCompactSupport f) : SchwartzMap (WithLp 2 (ℝ × V)) ℂ := by
  let g : WithLp 2 (ℝ × V) → ℂ := fun z => (f z.ofLp : ℂ)
  have hg : ContDiff ℝ ∞ g := Complex.ofRealCLM.contDiff.comp
    (hf.comp (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ V).contDiff)
  have hraw : HasCompactSupport (fun z : WithLp 2 (ℝ × V) => f z.ofLp) := by
    have hh := hc.comp_homeomorph (WithLp.homeomorphProd 2 ℝ V)
    have he : f ∘ (WithLp.homeomorphProd 2 ℝ V)=
        (fun z : WithLp 2 (ℝ × V) => f z.ofLp) := by funext z; rfl
    rw [he] at hh
    exact hh
  have hcg : HasCompactSupport g := by
    have hh := hraw.comp_left (map_zero Complex.ofRealCLM)
    have he : Complex.ofRealCLM ∘ (fun z : WithLp 2 (ℝ × V) => f z.ofLp)=g := by
      funext z
      rfl
    rw [he] at hh
    exact hh
  exact hcg.toSchwartzMap hg

theorem compactHeatSource_apply (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f)
    (hc : HasCompactSupport f) (s : ℝ) (y : V) :
    compactHeatSource f hf hc (WithLp.toLp 2 (s,y))=(f (s,y) : ℂ) := rfl

theorem schwartz_space_slice_derivative (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ)
    (s : ℝ) (y v : V) :
    fderiv ℝ (fun z : V => f (WithLp.toLp 2 (s,z))) y v=
      (∂_{heatSpaceDirection v} f) (WithLp.toLp 2 (s,y)) := by
  have hi : HasFDerivAt (fun z : V => (s,z)) (ContinuousLinearMap.inr ℝ ℝ V) y := by
    exact hasFDerivAt_prodMk_right s y
  have he := (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ V).symm.hasFDerivAt.comp y hi
  have hd : DifferentiableAt ℝ f (WithLp.toLp 2 (s,y)) :=
    (f.smooth 1).differentiable (by norm_num) _
  have hh := hd.hasFDerivAt.comp y he
  change HasFDerivAt (fun z : V => f (WithLp.toLp 2 (s,z))) _ y at hh
  rw [hh.fderiv,SchwartzMap.lineDerivOp_apply_eq_fderiv]
  rfl

theorem spaceSecondSchwartz_apply_slice (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ)
    (s : ℝ) (y v w : V) :
    spaceSecondSchwartz v w f (WithLp.toLp 2 (s,y))=
      fderiv ℝ (fun z : V =>
        fderiv ℝ (fun q : V => f (WithLp.toLp 2 (s,q))) z w) y v := by
  rw [spaceSecondSchwartz,← schwartz_space_slice_derivative]
  have he : (fun z : V => (∂_{heatSpaceDirection w} f) (WithLp.toLp 2 (s,z)))=
      (fun z : V => fderiv ℝ (fun q : V => f (WithLp.toLp 2 (s,q))) z w) := by
    funext z
    exact (schwartz_space_slice_derivative f s z w).symm
  rw [he]

theorem ofReal_fderiv_apply {h : V → ℝ} {y : V}
    (hd : DifferentiableAt ℝ h y) (v : V) :
    fderiv ℝ (fun z => (h z : ℂ)) y v=(fderiv ℝ h y v : ℂ) := by
  have hh := Complex.ofRealCLM.hasFDerivAt.comp y hd.hasFDerivAt
  change HasFDerivAt (fun z => (h z : ℂ)) _ y at hh
  rw [hh.fderiv]
  rfl

theorem compactHeatSource_second_apply (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f)
    (hc : HasCompactSupport f) (s : ℝ) (y v w : V) :
    spaceSecondSchwartz v w (compactHeatSource f hf hc) (WithLp.toLp 2 (s,y))=
      (fderiv ℝ (fun z : V => fderiv ℝ (fun q : V => f (s,q)) z w) y v : ℂ) := by
  rw [spaceSecondSchwartz_apply_slice]
  simp only [compactHeatSource_apply]
  let h : V → ℝ := fun q => f (s,q)
  have hs : ContDiff ℝ ∞ h := hf.comp (contDiff_const.prodMk contDiff_id)
  have he : (fun z : V => fderiv ℝ (fun q : V => (h q : ℂ)) z w)=
      (fun z : V => (fderiv ℝ h z w : ℂ)) := by
    funext z
    exact ofReal_fderiv_apply (hs.differentiable (by simp) z) w
  change fderiv ℝ (fun z : V => fderiv ℝ (fun q : V => (h q : ℂ)) z w) y v=_
  rw [he]
  apply ofReal_fderiv_apply
  have hd := (hs.fderiv_right (m := ∞) (by simp)).differentiable (by simp) y
  exact hd.clm_apply (differentiableAt_const w)

end BryantVerification.ParabolicLp
