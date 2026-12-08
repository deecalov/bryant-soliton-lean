import BryantSymmetry.AngularSpectralEnergy
import DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation.Smoothing.Sobolev

noncomputable section
open Bundle Manifold Set MeasureTheory
open scoped Manifold ContDiff BigOperators RealInnerProductSpace InnerProductSpace
namespace BryantVerification.Angular
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Integral.L2 DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Analysis.Parabolic.TensorSpectral
open DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H M : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M] [I.Boundaryless] [CompactSpace M] [SigmaCompactSpace M]

/-- Heat flow for the shifted angular operator, on the full Sobolev space. -/
def angularHeatHs (g : SmoothRiemannianMetric I M) {t : ℝ} (ht : 0 < t)
    (a b : ℝ) : TensorHs (I := I) (M := M) g 0 1 a →L[ℝ]
      TensorHs (I := I) (M := M) g 0 1 b :=
  Real.exp t • tensorHeatSemigroupHs ht

omit [NeZero (Module.finrank ℝ E)] in
theorem angularHeatHs_coeff (g : SmoothRiemannianMetric I M)
    {t : ℝ} (ht : 0 < t) (a b : ℝ) (T : TensorHs (I := I) (M := M) g 0 1 a)
    (i : DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation.TensorEigenIdx (I := I) (M := M) g 0 1) :
    (angularHeatHs g ht a b T).coeff i =
      Real.exp (-(TensorEigenIdx.lambda i - 1)*t) * T.coeff i := by
  change Real.exp t * ((tensorHeatSemigroupHs ht T).coeff i) = _
  rw [DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation.tensorHeatSemigroupHs_coeff]
  rw [← mul_assoc, ← Real.exp_add]
  congr 2
  ring

omit [NeZero (Module.finrank ℝ E)] in
theorem angularHeatHs_zero_mode (g : SmoothRiemannianMetric I M)
    {t : ℝ} (ht : 0 < t) (a b : ℝ) (T : TensorHs (I := I) (M := M) g 0 1 a)
    (i : DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation.TensorEigenIdx (I := I) (M := M) g 0 1)
    (hi : TensorEigenIdx.lambda i = 1) :
    (angularHeatHs g ht a b T).coeff i = T.coeff i := by
  rw [angularHeatHs_coeff,hi]
  simp

theorem angularHeatHs_contraction
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (hRic : ∀ x v, DifferentialGeometry.Geometry.Curvature.ricciTensor g x v v = g.inner x v v)
    {t : ℝ} (ht : 0 < t) (a : ℝ) (T : TensorHs (I := I) (M := M) g 0 1 a) :
    ‖angularHeatHs g ht a a T‖ ≤ ‖T‖ := by
  have hterm : ∀ i,
      tensorSobolevWeight i a * ((angularHeatHs g ht a a T).coeff i)^2 ≤
      tensorSobolevWeight i a * (T.coeff i)^2 := by
    intro i
    rw [angularHeatHs_coeff]
    have he : Real.exp (-(TensorEigenIdx.lambda i - 1)*t) ≤ 1 := by
      rw [Real.exp_le_one_iff]
      exact mul_nonpos_of_nonpos_of_nonneg (by linarith [angular_connection_eigenvalue_ge_one hdim g hRic i]) ht.le
    have he0 := (Real.exp_pos (-(TensorEigenIdx.lambda i - 1)*t)).le
    have hs : (Real.exp (-(TensorEigenIdx.lambda i - 1)*t))^2 ≤ 1 := by nlinarith
    rw [mul_pow]
    exact mul_le_mul_of_nonneg_left (by nlinarith [sq_nonneg (T.coeff i)])
      (tensorSobolevWeight_nonneg i a)
  have hh := Summable.tsum_le_tsum hterm (angularHeatHs g ht a a T).weighted_summable T.weighted_summable
  rw [← TensorHs.norm_sq_eq_tsum, ← TensorHs.norm_sq_eq_tsum] at hh
  nlinarith [norm_nonneg (angularHeatHs g ht a a T),norm_nonneg T]

omit [NeZero (Module.finrank ℝ E)] in
theorem angularHeatHs_add (g : SmoothRiemannianMetric I M)
    {t u : ℝ} (ht : 0 < t) (hu : 0 < u) (a b c : ℝ)
    (T : TensorHs (I := I) (M := M) g 0 1 a) :
    angularHeatHs g (show 0 < t+u by linarith) a b T =
      angularHeatHs g ht c b (angularHeatHs g hu a c T) := by
  apply TensorHs.ext
  funext i
  rw [angularHeatHs_coeff,angularHeatHs_coeff,angularHeatHs_coeff,← mul_assoc,← Real.exp_add]
  congr 2
  ring

omit [NeZero (Module.finrank ℝ E)] in
theorem angularHeatHs_short_smoothing (g : SmoothRiemannianMetric I M)
    {t : ℝ} (ht : 0 < t) (ht1 : t ≤ 1) {a b : ℝ} (hab : a ≤ b)
    (T : TensorHs (I := I) (M := M) g 0 1 a) :
    ‖angularHeatHs g ht a b T‖ ≤
      (Real.exp t * Real.sqrt (tensorSmoothingConst (b-a)) * t^(-((b-a)/2))) * ‖T‖ := by
  rw [angularHeatHs,smul_apply,norm_smul,Real.norm_eq_abs,
    abs_of_pos (Real.exp_pos t)]
  have hh := (tensorHeatSemigroupHs (g := g) (r := 0) (s := 1) ht (a := a) (b := b)).le_opNorm T
  have hb := tensorHeatSemigroupHs_opNorm_le (g := g) (r := 0) (s := 1) hab ht ht1
  calc
    _ ≤ Real.exp t * (‖tensorHeatSemigroupHs (g := g) (r := 0) (s := 1) ht (a := a) (b := b)‖ * ‖T‖) :=
      mul_le_mul_of_nonneg_left hh (Real.exp_pos t).le
    _ ≤ Real.exp t * ((Real.sqrt (tensorSmoothingConst (b-a)) * t^(-((b-a)/2))) * ‖T‖) :=
      mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right hb (norm_nonneg T)) (Real.exp_pos t).le
    _ = _ := by ring

/-- The constant depends on the waiting time and Sobolev orders, never on the final time. -/
theorem angularHeatHs_uniform_smoothing
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (hRic : ∀ x v, DifferentialGeometry.Geometry.Curvature.ricciTensor g x v v = g.inner x v v)
    {δ t : ℝ} (hδ : 0 < δ) (hδ1 : δ ≤ 1) (hδt : δ < t)
    {a b : ℝ} (hab : a ≤ b) (T : TensorHs (I := I) (M := M) g 0 1 a) :
    ‖angularHeatHs g (show 0 < t by linarith) a b T‖ ≤
      (Real.exp δ * Real.sqrt (tensorSmoothingConst (b-a)) * δ^(-((b-a)/2))) * ‖T‖ := by
  have hr : 0 < t-δ := by linarith
  have heq := angularHeatHs_add g hδ hr a b a T
  have hh := angularHeatHs_short_smoothing g hδ hδ1 hab
    (angularHeatHs g hr a a T)
  have hc := angularHeatHs_contraction hdim g hRic hr a T
  have hn : 0 ≤ Real.exp δ * Real.sqrt (tensorSmoothingConst (b-a)) * δ^(-((b-a)/2)) := by positivity
  have hh' := hh.trans (mul_le_mul_of_nonneg_left hc hn)
  rw [← heq] at hh'
  simpa only [show δ+(t-δ) = t by ring] using hh'

theorem angularHeatHs_uniform_after_one
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (hRic : ∀ x v, DifferentialGeometry.Geometry.Curvature.ricciTensor g x v v = g.inner x v v)
    {a b : ℝ} (hab : a ≤ b) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ (t : ℝ) (ht : 1 ≤ t)
      (T : TensorHs (I := I) (M := M) g 0 1 a),
      ‖angularHeatHs g (show 0 < t by linarith) a b T‖ ≤ C * ‖T‖ := by
  refine ⟨Real.exp (1/2) * Real.sqrt (tensorSmoothingConst (b-a)) * (1/2:ℝ)^(-((b-a)/2)),
    by positivity, ?_⟩
  intro t ht T
  exact angularHeatHs_uniform_smoothing hdim g hRic (δ := 1/2) (by norm_num)
    (by norm_num) (by linarith) hab T

omit [NeZero (Module.finrank ℝ E)] in
theorem angularHeatHs_fixes_kernel (g : SmoothRiemannianMetric I M)
    {t : ℝ} (ht : 0 < t) (a : ℝ) (T : TensorHs (I := I) (M := M) g 0 1 a)
    (hT : ∀ i, TensorEigenIdx.lambda i ≠ 1 → T.coeff i = 0) :
    angularHeatHs g ht a a T = T := by
  apply TensorHs.ext
  funext i
  by_cases hi : TensorEigenIdx.lambda i = 1
  · exact angularHeatHs_zero_mode g ht a a T i hi
  · rw [angularHeatHs_coeff,hT i hi,mul_zero]

end BryantVerification.Angular
