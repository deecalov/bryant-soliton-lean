import BryantSymmetry.FixedVectorFamilySmooth

/-! Joint smoothness of time-dependent vector fields built from smooth pieces, and the
transport of the vector heat equation with a pointwise source.

* `FamilyJointSmooth`: a time-dependent field `U t x` is jointly smooth in `(t, x)`. Such
  families are closed under multiplication by a jointly smooth function and under addition.
  A field along the projection `ℝ × M → M` is not a section, so the two operations are done
  on its lift `(0, U t x)` to a true section of `T(ℝ × M)`.
* `pullbackVector_heat_rough`: a fixed diffeomorphism transports the vector heat equation
  with a source given only at the point (no smooth source field is needed). -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold
open scoped Manifold ContDiff
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section Joint
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {H : Type*} [TopologicalSpace H] (I : ModelWithCorners ℝ E H)
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]

/-- A time-dependent vector field that is jointly smooth in time and space. -/
def FamilyJointSmooth (U : ℝ → (x : M) → TangentSpace I x) : Prop :=
  ContMDiff (𝓘(ℝ).prod I) I.tangent ∞
    (fun p : ℝ × M => (TotalSpace.mk' E p.2 (U p.1 p.2) : TangentBundle I M))

variable {I}

/-- The lift of a jointly smooth family to a section of the tangent bundle of `ℝ × M`. -/
theorem FamilyJointSmooth.lift {U : ℝ → (x : M) → TangentSpace I x}
    (hU : FamilyJointSmooth I U) :
    ContMDiff (𝓘(ℝ).prod I) ((𝓘(ℝ).prod I).prod 𝓘(ℝ, ℝ × E)) ∞
      (fun p : ℝ × M => (TotalSpace.mk' (ℝ × E) p ((0 : ℝ), U p.1 p.2) :
        TangentBundle (𝓘(ℝ).prod I) (ℝ × M))) := by
  have h1 : ContMDiff (𝓘(ℝ).prod I) (𝓘(ℝ).prod 𝓘(ℝ, ℝ)) ∞
      (fun p : ℝ × M => (TotalSpace.mk' ℝ p.1 (0:ℝ) : TangentBundle 𝓘(ℝ) ℝ)) := by
    have hz : ContMDiff 𝓘(ℝ) (𝓘(ℝ).prod 𝓘(ℝ, ℝ)) ∞
        (fun t : ℝ => (TotalSpace.mk' ℝ t (0:ℝ) : TangentBundle 𝓘(ℝ) ℝ)) :=
      contMDiff_zeroSection ℝ (TangentSpace 𝓘(ℝ))
    exact hz.comp contMDiff_fst
  exact (contMDiff_equivTangentBundleProd_symm (I := 𝓘(ℝ)) (I' := I) (M := ℝ) (M' := M)).comp
    (h1.prodMk hU)

/-- A family whose lift is a smooth section is jointly smooth. -/
theorem familyJointSmooth_of_lift {U : ℝ → (x : M) → TangentSpace I x}
    (h : ContMDiff (𝓘(ℝ).prod I) ((𝓘(ℝ).prod I).prod 𝓘(ℝ, ℝ × E)) ∞
      (fun p : ℝ × M => (TotalSpace.mk' (ℝ × E) p ((0 : ℝ), U p.1 p.2) :
        TangentBundle (𝓘(ℝ).prod I) (ℝ × M)))) :
    FamilyJointSmooth I U := by
  have h2 := (contMDiff_equivTangentBundleProd (I := 𝓘(ℝ)) (I' := I) (M := ℝ) (M' := M)
    (n := ∞)).comp h
  exact contMDiff_snd.comp h2

/-- A fixed smooth field is a jointly smooth family. -/
theorem familyJointSmooth_const (V : ContMDiffSection I E ∞ (TangentSpace I : M → Type _)) :
    FamilyJointSmooth I (fun _ x => V x) :=
  V.contMDiff.comp contMDiff_snd

/-- Multiplication by a jointly smooth function. -/
theorem FamilyJointSmooth.smul {U : ℝ → (x : M) → TangentSpace I x} {c : ℝ × M → ℝ}
    (hc : ContMDiff (𝓘(ℝ).prod I) 𝓘(ℝ) ∞ c) (hU : FamilyJointSmooth I U) :
    FamilyJointSmooth I (fun t x => c (t, x) • U t x) := by
  apply familyJointSmooth_of_lift
  have h := hc.smul_section hU.lift
  refine h.congr (fun p => ?_)
  change (TotalSpace.mk' (ℝ × E) p ((0 : ℝ), c (p.1, p.2) • U p.1 p.2) :
    TangentBundle (𝓘(ℝ).prod I) (ℝ × M)) =
    TotalSpace.mk' (ℝ × E) p (c p • ((0 : ℝ), U p.1 p.2))
  congr 1
  change ((0 : ℝ), c p • (U p.1 p.2 : E)) = c p • ((0 : ℝ), (U p.1 p.2 : E))
  rw [Prod.smul_mk, smul_zero]

/-- Addition of jointly smooth families. -/
theorem FamilyJointSmooth.add {U V : ℝ → (x : M) → TangentSpace I x}
    (hU : FamilyJointSmooth I U) (hV : FamilyJointSmooth I V) :
    FamilyJointSmooth I (fun t x => U t x + V t x) := by
  apply familyJointSmooth_of_lift
  have h := hU.lift.add_section hV.lift
  refine h.congr (fun p => ?_)
  change (TotalSpace.mk' (ℝ × E) p ((0 : ℝ), U p.1 p.2 + V p.1 p.2) :
    TangentBundle (𝓘(ℝ).prod I) (ℝ × M)) =
    TotalSpace.mk' (ℝ × E) p (((0 : ℝ), U p.1 p.2) + ((0 : ℝ), V p.1 p.2))
  congr 1
  change ((0 : ℝ), (U p.1 p.2 : E) + (V p.1 p.2 : E)) =
    ((0 : ℝ), (U p.1 p.2 : E)) + ((0 : ℝ), (V p.1 p.2 : E))
  rw [Prod.mk_add_mk, add_zero]

end Joint

section Heat
variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F] [CompleteSpace F]
  {H G : Type*} [TopologicalSpace H] [TopologicalSpace G]
  {I : ModelWithCorners ℝ E H} {J : ModelWithCorners ℝ F G}
  {M N : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N] [T2Space N]
  [BoundarylessManifold I M] [BoundarylessManifold J N]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)
private local instance : ∀ x : N, NormedAddCommGroup (TangentSpace J x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup F)
private local instance : ∀ x : N, NormedSpace ℝ (TangentSpace J x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ F)

/-- Transport of the vector heat equation with a source given only at the point. -/
theorem pullbackVector_heat_rough [NeZero (Module.finrank ℝ F)]
    (g : SmoothRiemannianMetric J N) (Phi : M ≃ₘ⟮I,J⟯ N)
    (U : ℝ → VectorSection J N) (t : ℝ) (x : M) (ρ : TangentSpace J (Phi x))
    (h : HasDerivAt (fun s => U s (Phi x)) (heatVector g (U t) (Phi x) - ρ) t) :
    HasDerivAt (fun s => pullbackVector Phi (U s) x)
      (heatVector (Diffeomorph.pullbackMetricCross g Phi) (pullbackVector Phi (U t)) x -
        (mfderiv I J Phi x).inverse ρ) t := by
  have hd := (mfderiv I J Phi x).inverse.hasFDerivAt.comp_hasDerivAt t h
  change HasDerivAt (fun s => pullbackVector Phi (U s) x)
    ((mfderiv I J Phi x).inverse (heatVector g (U t) (Phi x) - ρ)) t at hd
  rw [map_sub] at hd
  have he := pullbackVector_heatVector g Phi (U t) x
  have hi := congrArg (mfderiv I J Phi x).inverse he
  rw [(diffeomorph_derivative_isInvertible Phi x).inverse_apply_self] at hi
  exact hd.congr_deriv (congrArg (fun v => v - (mfderiv I J Phi x).inverse ρ) hi.symm)

end Heat

end BryantVerification.VectorTransport
