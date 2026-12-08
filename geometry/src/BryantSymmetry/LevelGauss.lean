import BryantSymmetry.LevelHessian

noncomputable section
open Bundle Filter Manifold Set
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0
namespace BryantVerification.LevelGeometry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [NeZero (Module.finrank ℝ E)]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  {EN : Type*} [NormedAddCommGroup EN] [NormedSpace ℝ EN] [FiniteDimensional ℝ EN]
  [NeZero (Module.finrank ℝ EN)]
  {HN : Type*} [TopologicalSpace HN] {IN : ModelWithCorners ℝ EN HN} [IN.Boundaryless]
  {N : Type*} [TopologicalSpace N] [ChartedSpace HN N] [IsManifold IN ∞ N] [T2Space N]

theorem level_secondFundamentalForm_formula
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    (hmetric : ∀ y : N, ∀ u v : TangentSpace IN y,
      gM.inner (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y v) = gN.inner y u v)
    {F : M → ℝ} (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    {c : ℝ} (hlevel : ∀ z : N, F (ι z) = c) (y : N)
    (hgrad : gradFun gM F (ι y) ≠ 0)
    (hker : ∀ z : TangentSpace I (ι y), mfderiv I 𝓘(ℝ, ℝ) F (ι y) z = 0 →
      ∃ w : TangentSpace IN y, mfderiv IN I ι y w = z)
    (u v : TangentSpace IN y) :
    secondFundamentalFormAmbientAt gN gM ι y u v =
      (-hessFun gM F (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y v) /
        gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y))) •
          gradFun gM F (ι y) := by
  let X := gradFun gM F (ι y)
  let B := secondFundamentalFormAmbientAt gN gM ι y u v
  let s := gM.inner (ι y) X X
  let α := gM.inner (ι y) X B / s
  let Z := B - α • X
  have hs : 0 < s := gM.pos (ι y) X hgrad
  have hXZ : gM.inner (ι y) X Z = 0 := by
    change gM.inner (ι y) X (B - α • X) = 0
    rw [map_sub, map_smul]
    change gM.inner (ι y) X B - α * s = 0
    dsimp [α]
    field_simp
    ring
  have hdZ : mfderiv I 𝓘(ℝ, ℝ) F (ι y) Z = 0 := by
    rw [← inner_gradFun gM F]
    exact hXZ
  obtain ⟨w, hw⟩ := hker Z hdZ
  have hBZ := secondFundamentalFormAmbientAt_inner_mfderiv_eq_zero_of_inner_map hι hmetric y u v w
  rw [hw] at hBZ
  have hZZ : gM.inner (ι y) Z Z = 0 := by
    calc
      gM.inner (ι y) Z Z = gM.inner (ι y) Z B - α * gM.inner (ι y) Z X := by
        change gM.inner (ι y) Z (B - α • X) = _
        rw [map_sub, map_smul]
        rfl
      _ = 0 := by rw [gM.symm (ι y) Z B, gM.symm (ι y) Z X, hBZ, hXZ]; ring
  have hZ : Z = 0 := by
    by_contra hn
    exact (ne_of_gt (gM.pos (ι y) Z hn)) hZZ
  have hB : B = α • X := sub_eq_zero.mp hZ
  have hpair := level_secondFundamentalForm_gradient gN gM hι hF hlevel y u v
  have hα : α = -hessFun gM F (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y v) / s := by
    exact congrArg (fun r : ℝ => r / s) hpair
  rw [hα] at hB
  exact hB

theorem level_gauss_equation
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    (hmetric : ∀ y : N, ∀ u v : TangentSpace IN y,
      gM.inner (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y v) = gN.inner y u v)
    {F : M → ℝ} (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    {c : ℝ} (hlevel : ∀ z : N, F (ι z) = c) (y : N)
    (hgrad : gradFun gM F (ι y) ≠ 0)
    (hker : ∀ z : TangentSpace I (ι y), mfderiv I 𝓘(ℝ, ℝ) F (ι y) z = 0 →
      ∃ w : TangentSpace IN y, mfderiv IN I ι y w = z)
    (u v : TangentSpace IN y) :
    Curvature.metricRm04StandardAt gN y u v v u =
      Curvature.metricRm04StandardAt gM (ι y)
        (mfderiv IN I ι y u) (mfderiv IN I ι y v)
        (mfderiv IN I ι y v) (mfderiv IN I ι y u) +
      (hessFun gM F (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y u) *
        hessFun gM F (ι y) (mfderiv IN I ι y v) (mfderiv IN I ι y v) -
        hessFun gM F (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y v) ^ 2) /
        gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y)) := by
  rw [gauss_equation_of_inner_map hι hmetric]
  simp only [level_secondFundamentalForm_formula gN gM hι hmetric hF hlevel y hgrad hker,
    map_smul, smul_apply, smul_eq_mul]
  rw [hessFun_symm_of_boundaryless gM hF (ι y) (mfderiv IN I ι y v) (mfderiv IN I ι y u)]
  have hs := gM.pos (ι y) (gradFun gM F (ι y)) hgrad
  field_simp
  ring

end BryantVerification.LevelGeometry

