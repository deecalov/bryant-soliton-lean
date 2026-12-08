import BryantSymmetry.LevelGauss
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
namespace BryantVerification.LevelGeometry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

theorem range_eq_kernel_of_codim_one
    {V W : Type*} [AddCommGroup V] [Module ℝ V] [FiniteDimensional ℝ V]
    [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W]
    (A : V →ₗ[ℝ] W) (L : W →ₗ[ℝ] ℝ)
    (hA : Function.Injective A) (hL : L ≠ 0)
    (hzero : ∀ v, L (A v) = 0)
    (hdim : Module.finrank ℝ W = Module.finrank ℝ V + 1) :
    LinearMap.range A = LinearMap.ker L := by
  have hle : LinearMap.range A ≤ LinearMap.ker L := by
    rintro _ ⟨v, rfl⟩
    exact hzero v
  have hsurj : Function.Surjective L := LinearMap.surjective_iff_ne_zero.mpr hL
  have hrank : Module.finrank ℝ (LinearMap.range L) = 1 := by
    rw [LinearMap.range_eq_top.mpr hsurj]
    simp
  have hrange := LinearMap.finrank_range_of_inj hA
  have htotal := LinearMap.finrank_range_add_finrank_ker L
  exact Submodule.eq_of_le_of_finrank_eq hle (by omega)

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  {EN : Type*} [NormedAddCommGroup EN] [NormedSpace ℝ EN] [FiniteDimensional ℝ EN]
  {HN : Type*} [TopologicalSpace HN] {IN : ModelWithCorners ℝ EN HN} [IN.Boundaryless]
  {N : Type*} [TopologicalSpace N] [ChartedSpace HN N] [IsManifold IN ∞ N]

theorem level_kernel_is_tangent_range
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    (hmetric : ∀ y : N, ∀ u v : TangentSpace IN y,
      gM.inner (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y v) = gN.inner y u v)
    {F : M → ℝ} (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    {c : ℝ} (hlevel : ∀ z : N, F (ι z) = c)
    (hdim : Module.finrank ℝ E = Module.finrank ℝ EN + 1) (y : N)
    (hgrad : gradFun gM F (ι y) ≠ 0) :
    ∀ z : TangentSpace I (ι y), mfderiv I 𝓘(ℝ, ℝ) F (ι y) z = 0 →
      ∃ w : TangentSpace IN y, mfderiv IN I ι y w = z := by
  let A := (mfderiv IN I ι y).toLinearMap
  let L := (mfderiv I 𝓘(ℝ, ℝ) F (ι y)).toLinearMap
  have hA : Function.Injective A := by
    apply (LinearMap.ker_eq_bot).mp
    rw [Submodule.eq_bot_iff]
    intro v hv
    have hz : mfderiv IN I ι y v = 0 := hv
    have hinner := hmetric y v v
    rw [hz] at hinner
    have hzero : gN.inner y v v = 0 := by simpa using hinner.symm
    by_contra hn
    exact (ne_of_gt (gN.pos y v hn)) hzero
  have hL : L ≠ 0 := by
    intro hz
    have hp := gM.pos (ι y) _ hgrad
    have heq : gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)) = 0 := by
      rw [inner_gradFun]
      change L (gradFun gM F (ι y)) = 0
      rw [hz]
      rfl
    linarith
  have hzero (v : TangentSpace IN y) : L (A v) = 0 := by
    have hcomp : F ∘ ι = fun _ : N => c := funext hlevel
    change mfderiv I 𝓘(ℝ, ℝ) F (ι y) (mfderiv IN I ι y v) = 0
    rw [← ContinuousLinearMap.comp_apply,
      ← mfderiv_comp y (hF.mdifferentiable (by simp) _) (hι.mdifferentiable (by simp) _), hcomp]
    simp
  have heq := range_eq_kernel_of_codim_one A L hA hL hzero hdim
  intro z hz
  have hzker : z ∈ LinearMap.ker L := hz
  rw [← heq] at hzker
  exact hzker

end BryantVerification.LevelGeometry

