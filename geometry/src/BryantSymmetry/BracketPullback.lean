import BryantSymmetry.VectorHeatOpenRestriction

noncomputable section
set_option autoImplicit false
open Bundle Manifold
open scoped Manifold ContDiff
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F] [CompleteSpace F]
  {H G : Type*} [TopologicalSpace H] [TopologicalSpace G]
  {I : ModelWithCorners ℝ E H} {J : ModelWithCorners ℝ F G}
  {M N : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)
private local instance : ∀ x : N, NormedAddCommGroup (TangentSpace J x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup F)
private local instance : ∀ x : N, NormedSpace ℝ (TangentSpace J x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ F)

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] [CompleteSpace F] in
theorem pullbackVector_bracket (D : M ≃ₘ⟮I,J⟯ N) (A U : VectorSection J N) (x : M) :
    VectorField.mlieBracket I (pullbackVector D A) (pullbackVector D U) x =
      (mfderiv I J D x).inverse (VectorField.mlieBracket J A U (D x)) := by
  have : IsManifold I (minSmoothness ℝ (2 : ℕ∞ω)) M := by
    rw [minSmoothness_of_isRCLikeNormedField]
    infer_instance
  have : IsManifold J (minSmoothness ℝ (2 : ℕ∞ω)) N := by
    rw [minSmoothness_of_isRCLikeNormedField]
    infer_instance
  have hb := VectorField.mpullback_mlieBracket
    (A.contMDiff.mdifferentiable (by simp) (D x))
    (U.contMDiff.mdifferentiable (by simp) (D x)) D.contMDiffAt (by
      rw [minSmoothness_of_isRCLikeNormedField]
      exact ENat.natCast_le_of_coe_top_le_withTop le_rfl 2)
  exact hb.symm

omit [FiniteDimensional ℝ E] in
theorem openVector_bracket [I.Boundaryless] [T2Space M] (O : TopologicalSpace.Opens M)
    (A U : VectorSection I M) (x : O) :
    VectorField.mlieBracket I (openVector O A) (openVector O U) x =
      VectorField.mlieBracket I A U (x : M) := by
  simpa only [openVector,restrictOpenTangentSection,ContMDiffSection.coeFn_mk,
    restrictOpenTangentField_apply] using (mlieBracket_restrictOpen (I := I) O A U x).symm

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] [CompleteSpace F] in
theorem pullbackVector_hasDerivAt (D : M ≃ₘ⟮I,J⟯ N) (U : ℝ → VectorSection J N)
    (x : M) (t : ℝ) (v : TangentSpace J (D x))
    (h : HasDerivAt (fun s => U s (D x)) v t) :
    HasDerivAt (fun s => pullbackVector D (U s) x) ((mfderiv I J D x).inverse v) t :=
  (mfderiv I J D x).inverse.hasFDerivAt.comp_hasDerivAt t h

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] [CompleteSpace F] in
theorem pullbackVector_time_deriv (D : M ≃ₘ⟮I,J⟯ N) (U : ℝ → VectorSection J N)
    (x : M) (t : ℝ) (h : DifferentiableAt ℝ (fun s => U s (D x)) t) :
    deriv (fun s => pullbackVector D (U s) x) t =
      (mfderiv I J D x).inverse (deriv (fun s => U s (D x)) t) :=
  (pullbackVector_hasDerivAt D U x t _ h.hasDerivAt).deriv

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] [CompleteSpace F] in
theorem pullbackVector_bracket_time (D : M ≃ₘ⟮I,J⟯ N)
    (A U : ℝ → VectorSection J N) (x : M) (t ε : ℝ)
    (hd : DifferentiableAt ℝ (fun s => U s (D x)) t)
    (hb : VectorField.mlieBracket J (A t) (U t) (D x) =
      -ε • deriv (fun s => U s (D x)) t) :
    VectorField.mlieBracket I (pullbackVector D (A t)) (pullbackVector D (U t)) x =
      -ε • deriv (fun s => pullbackVector D (U s) x) t := by
  rw [pullbackVector_bracket,hb,map_smul,pullbackVector_time_deriv D U x t hd]

end BryantVerification.VectorTransport
