import BryantVerification.RadialCompleteNormalFamily
import BryantVerification.RadialIntrinsicVariation
import Mathlib.Analysis.InnerProductSpace.Calculus

/-! # Gauss' first-variation identity for the constructed complete normal family -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

theorem completeNormalFamily_speed_sq (p : M)
    (v : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) (t : ℝ) :
    ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ)
      (fun r => completeNormalFamily (N := N) p (v, r)) t 1‖ ^ 2 = ‖v‖ ^ 2 := by
  have h := (completeNormalFamily_isGeodesic p v).speed_sq_constant
    isOpen_univ isPreconnected_univ (mem_univ t) (mem_univ 0)
  exact h.trans (congrArg (fun q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M => ‖q.2‖ ^ 2)
    (completeNormalFamily_initial_phase p v))

theorem completeNormalFamily_gauss_variation (p : M)
    (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) (t : ℝ) :
    intrinsicVariationPairing (N := N)
      (fun z : ℝ × ℝ => completeNormalFamily p (v + z.1 • w, z.2)) t =
      t * inner ℝ v w := by
  let F := fun z : ℝ × ℝ => completeNormalFamily (N := N) p (v + z.1 • w, z.2)
  have hF : ContMDiff 𝓘(ℝ, ℝ × ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ F :=
    (completeNormalFamily_contMDiff p).comp
      ((contDiff_const.add (contDiff_fst.smul contDiff_const)).prodMk contDiff_snd).contMDiff
  have hgeo (s : ℝ) : IsRiemannianGeodesicOn (N := N) (fun r => F (s, r)) univ :=
    completeNormalFamily_isGeodesic p (v + s • w)
  have henergy (r : ℝ) :
      HasDerivAt (fun s => ‖variationTimeVelocity (N := N) F s r‖ ^ 2) (2 * inner ℝ v w) 0 := by
    have hline : HasDerivAt (fun s : ℝ => v + s • w) w 0 := by
      simpa only [one_smul, Function.id_def] using! ((hasDerivAt_id (0 : ℝ)).smul_const w).const_add v
    have hd := hline.norm_sq
    simp only [zero_smul, add_zero] at hd
    apply hd.congr_of_eventuallyEq
    exact Eventually.of_forall fun s => completeNormalFamily_speed_sq p (v + s • w) r
  have hH (r : ℝ) : HasDerivAt (intrinsicVariationPairing (N := N) F) (inner ℝ v w) r := by
    convert intrinsic_variation_pairing_hasDerivAt hF hgeo (henergy r) using 1
    ring
  have hposition : (fun s : ℝ => F (s, 0)) = (fun _ : ℝ => p) :=
    funext fun s => completeNormalFamily_zero_time p (v + s • w)
  have hparam0 : variationParameterVelocity (N := N) F 0 0 = 0 := by
    unfold variationParameterVelocity
    rw [hposition]
    simp
  have hH0 : intrinsicVariationPairing (N := N) F 0 = 0 := by
    simp only [intrinsicVariationPairing, hparam0, inner_zero_right]
  have hK (r : ℝ) : HasDerivAt
      (fun u => intrinsicVariationPairing (N := N) F u - u * inner ℝ v w) 0 r := by
    convert! (hH r).sub ((hasDerivAt_id r).mul_const (inner ℝ v w)) using 1
    simp
  have hc := is_const_of_deriv_eq_zero (fun r => (hK r).differentiableAt)
    (fun r => (hK r).deriv) t 0
  simp only [hH0, zero_mul, sub_self] at hc
  change intrinsicVariationPairing (N := N) F t = t * inner ℝ v w
  linarith

end BryantVerification.GlobalRadialChart
