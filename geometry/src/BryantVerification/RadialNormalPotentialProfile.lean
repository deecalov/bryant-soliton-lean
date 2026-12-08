import BryantVerification.RadialNormalAngularProfile

/-! # The potential's squared-radius profile is extracted from actual symmetry -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold CartesianChart
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

def IsOrthogonallyInvariantScalar (V : (Fin N → ℝ) → ℝ) : Prop :=
  ∀ Q : Matrix (Fin N) (Fin N) ℝ,
    (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) → ∀ x, V (orthoMap Q x) = V x

theorem IsOrthogonallyInvariantScalar.radial_form {V : (Fin N → ℝ) → ℝ}
    (hV : IsOrthogonallyInvariantScalar V) (z : Fin N) (x : Fin N → ℝ) :
    V x = V (axisPt z (Real.sqrt (CartesianChart.sq x))) := by
  calc
    _ = V (orthoMap (hous z x) x) := (hV _ (hous_mul_self' z x) x).symm
    _ = _ := congrArg V (orthoMap_hous z x)

variable [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

noncomputable def normalPotentialRadiusProfile (f : M → ℝ) (p : M) (z : Fin N) (r : ℝ) : ℝ :=
  f (framedNormalMap p (axisPt z r))

noncomputable def normalPotentialCoefficient (f : M → ℝ) (p : M) (z : Fin N) (s : ℝ) : ℝ :=
  normalPotentialRadiusProfile f p z (Real.sqrt s)

theorem normalPotentialRadiusProfile_contDiff {f : M → ℝ}
    (hf : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, ℝ) ∞ f) (p : M) (z : Fin N) :
    ContDiff ℝ ∞ (normalPotentialRadiusProfile (N := N) f p z) := by
  have hV : ContDiff ℝ ∞ (fun x => f (framedNormalMap (N := N) p x)) :=
    contDiff_iff_contDiffAt.mpr fun x => ((hf _).comp x (framedNormalMap_contMDiff p x)).contDiffAt
  apply hV.comp
  unfold axisPt
  fun_prop

theorem normalPotentialCoefficient_contDiffAt {f : M → ℝ}
    (hf : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, ℝ) ∞ f) (p : M) (z : Fin N)
    {s : ℝ} (hs : 0 < s) : ContDiffAt ℝ ∞ (normalPotentialCoefficient (N := N) f p z) s :=
  squaredRadiusCoefficient_contDiffAt (normalPotentialRadiusProfile_contDiff hf p z) hs

theorem normalPotentialCoefficient_representation (f : M → ℝ) (p : M) (z : Fin N)
    (hrot : IsOrthogonallyInvariantScalar (fun x => f (framedNormalMap (N := N) p x)))
    (x : Fin N → ℝ) :
    f (framedNormalMap p x) = normalPotentialCoefficient f p z (CartesianChart.sq x) :=
  hrot.radial_form z x

end BryantVerification.GlobalRadialChart
