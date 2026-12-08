import BryantSymmetry.TraceFreeWeitzenbock
import DifferentialGeometry.Geometry.Metric.Convergence.DerivativeNorm.Product
import DifferentialGeometry.Geometry.Connection.TensorNabla.Tensor0S.MetricConnectionDifference
import DifferentialGeometry.Geometry.Connection.MetricTrace.Connection

/-!
# The trace-free symmetric part of a covariant two-tensor and the polarised Weitzenböck identity

On a Riemannian surface (the model space is two-dimensional), for a covariant two-tensor field `T`:

* `swap2 T` (the transposed tensor), `symm2 T = (T + swap2 T) / 2`, the trace
  `traceFun g A = ⟨A, g⟩` (a smooth function, `traceFun_smooth`, by polarisation of the library's
  `normSq0S_smooth`), and the trace-free symmetric part
  `tfPart g T = symm2 T - (traceFun g (symm2 T) / 2) g` (`isTraceFreeSymm_tfPart`);
* the Leibniz rule for a function times the metric, `∇(φ g)(a, b, c) = ∇φ(a) g(b, c)`
  (`nabla_smulByFun_metric`, from the library's product rule `nabla0S_product_realizes` and
  `∇g = 0`);
* **`tfPart_pairing`**: for every trace-free symmetric `T'`,
  `⟨∇(tfPart g T), ∇T'⟩ = ⟨∇T, ∇T'⟩` and `⟨tfPart g T, T'⟩ = ⟨T, T'⟩` pointwise. So a weak
  solution of an equation tested against all tensors gives a trace-free symmetric weak solution
  tested against the trace-free symmetric tensors;
* `isTraceFreeSymm_conformalStrain`: the conformal strain is trace-free symmetric;
* `inner_sharpCovector`: `g(A♯, B♯) = ⟨A, B⟩` for one-forms;
* **`integral_tensor_weitzenbock_pair`**: on a closed surface, for trace-free symmetric `T`, `T'`,
  `2 ∫ ⟨div T, div T'⟩ = ∫ ⟨∇T, ∇T'⟩ + ∫ R ⟨T, T'⟩` (Part 102 applied to `T ± T'`).
-/

noncomputable section
open Bundle Manifold Set MeasureTheory Filter
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.ConformalFields
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.DeTurck
open DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.Integral.DivergenceTheorem DifferentialGeometry.Integral.Measure
open DifferentialGeometry.Analysis.Elliptic DifferentialGeometry.Geometry.Metric
open BryantVerification.Killing BryantVerification.Angular

set_option maxHeartbeats 4000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E H M : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M] [I.Boundaryless]

/-! ### Linear algebra of the fibre inner product -/

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
theorem inner0S_smul_left' (g : SmoothRiemannianMetric I M) (x : M) (s : ℕ) (c : ℝ)
    (A B : Tensor0SSpace s I x) :
    inner0S g x s (c • A) B = c * inner0S g x s A B := by
  simp [inner0S, MetricFiberData.inner, map_smul]

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
theorem inner0S_sub_right' (g : SmoothRiemannianMetric I M) (x : M) (s : ℕ)
    (A B C : Tensor0SSpace s I x) :
    inner0S g x s A (B - C) = inner0S g x s A B - inner0S g x s A C := by
  rw [inner0S_symm, inner0S_sub_left, inner0S_symm (s := s) g x B A,
    inner0S_symm (s := s) g x C A]

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
/-- Polarisation: `|A + B|² - |A - B|² = 4 ⟨A, B⟩`. -/
theorem normSq0S_add_sub_sub (g : SmoothRiemannianMetric I M) (x : M) (s : ℕ)
    (A B : Tensor0SSpace s I x) :
    normSq0S g x s (A + B) - normSq0S g x s (A - B) = 4 * inner0S g x s A B := by
  unfold normSq0S
  rw [inner0S_add_left, inner0S_add_right, inner0S_add_right, inner0S_sub_left,
    inner0S_sub_right', inner0S_sub_right', inner0S_symm (s := s) g x B A]
  ring

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
/-- The fibre inner product of two smooth fields is smooth. -/
theorem inner0S_field_smooth (g : SmoothRiemannianMetric I M) {s : ℕ}
    (A B : Tensor0SField (I := I) (M := M) (n := ∞) s) :
    ContMDiff I 𝓘(ℝ, ℝ) ∞ (fun x => inner0S g x s (A x) (B x)) := by
  have hfun : (fun x => inner0S g x s (A x) (B x)) =
      fun x => (normSq0S g x s ((A + B) x) - normSq0S g x s ((A - B) x)) / 4 := by
    funext x
    have h := normSq0S_add_sub_sub g x s (A x) (B x)
    change inner0S g x s (A x) (B x) =
      (normSq0S g x s (A x + B x) - normSq0S g x s (A x - B x)) / 4
    linarith
  rw [hfun]
  exact ((normSq0S_smooth g (A + B)).sub (normSq0S_smooth g (A - B))).div_const 4

/-! ### Transposition, symmetric part and trace -/

/-- The transposed two-tensor `T(v, w) ↦ T(w, v)`. -/
def swap2 (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    Tensor0SField (I := I) (M := M) (n := ∞) 2 :=
  Tensor0SField.domDomCongr ∞ (Equiv.swap 0 1) T

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
theorem swap2_apply (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M)
    (v w : TangentSpace I x) : swap2 T x (vec2 v w) = T x (vec2 w v) := by
  change T x (fun i => vec2 v w ((Equiv.swap 0 1) i)) = _
  congr 1
  funext q
  fin_cases q <;> rfl

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
/-- The derivative of the transposed tensor. -/
theorem nabla_swap2 (g : SmoothRiemannianMetric I M) (T : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (x : M) (a b c : TangentSpace I x) :
    metricNabla0S g (swap2 T) x (vec3 a b c) = metricNabla0S g T x (vec3 a c b) := by
  have h := congrArg (fun A : Tensor0SField (I := I) (M := M) (n := ∞) 3 => A x (vec3 a b c))
    (metricNabla0S_domDomCongr' g (Equiv.swap 0 1) T)
  change metricNabla0S g (Tensor0SField.domDomCongr ∞ (Equiv.swap 0 1) T) x (vec3 a b c) = _
  rw [h]
  change metricNabla0S g T x (fun q => vec3 a b c (frontExtendEquiv (Equiv.swap 0 1) q)) = _
  congr 1
  funext q
  fin_cases q <;> simp [frontExtendEquiv, vec3, Equiv.swap_apply_def]

/-- The symmetric part `(T + Tᵗ) / 2`. -/
def symm2 (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    Tensor0SField (I := I) (M := M) (n := ∞) 2 :=
  (1 / 2 : ℝ) • (T + swap2 T)

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
theorem symm2_apply (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M)
    (v w : TangentSpace I x) :
    symm2 T x (vec2 v w) = (1 / 2 : ℝ) * (T x (vec2 v w) + T x (vec2 w v)) := by
  change (1 / 2 : ℝ) * (T x (vec2 v w) + swap2 T x (vec2 v w)) = _
  rw [swap2_apply]

/-- The metric trace `⟨A, g⟩` of a two-tensor field, as a function. -/
def traceFun (g : SmoothRiemannianMetric I M) (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    M → ℝ :=
  fun x => inner0S g x 2 (A x) (metricTensorField g x)

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
omit [T2Space M] in
theorem traceFun_smooth (g : SmoothRiemannianMetric I M)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) : ContMDiff I 𝓘(ℝ, ℝ) ∞ (traceFun g A) :=
  inner0S_field_smooth g A (metricTensorField g)

/-- The trace-free symmetric part `symm2 T - (tr (symm2 T) / 2) g`. -/
def tfPart (g : SmoothRiemannianMetric I M) (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    Tensor0SField (I := I) (M := M) (n := ∞) 2 :=
  symm2 T - (1 / 2 : ℝ) • tensor0SFieldSmulByFun ∞ (traceFun g (symm2 T))
    (traceFun_smooth g (symm2 T)) (metricTensorField g)

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
omit [T2Space M] in
theorem tfPart_apply (g : SmoothRiemannianMetric I M)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M) :
    tfPart g T x = symm2 T x - (1 / 2 : ℝ) • (traceFun g (symm2 T) x • metricTensorField g x) :=
  rfl

omit [T2Space M] [I.Boundaryless] in
/-- The metric has squared norm two on a surface. -/
theorem normSq0S_metric_two (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (x : M) : inner0S g x 2 (metricTensorField g x) (metricTensorField g x) = 2 := by
  set B := orthoBasis2 hdim g x with hBdef
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 :=
    orthoBasis2_orthonormal hdim g x
  rw [inner0S_two_ortho g x B hB]
  simp only [metricTensorField_apply]
  norm_num [Fin.sum_univ_two, hB, vec2]

omit [T2Space M] [I.Boundaryless] in
/-- **The trace-free symmetric part is trace-free and symmetric.** -/
theorem isTraceFreeSymm_tfPart (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) : IsTraceFreeSymm g (tfPart g T) := by
  refine ⟨fun x v w => ?_, fun x => ?_⟩
  · rw [tfPart_apply]
    change symm2 T x (vec2 v w) - (1 / 2 : ℝ) * (traceFun g (symm2 T) x *
        metricTensorField g x (vec2 v w)) =
      symm2 T x (vec2 w v) - (1 / 2 : ℝ) * (traceFun g (symm2 T) x *
        metricTensorField g x (vec2 w v))
    rw [symm2_apply, symm2_apply, metricTensorField_apply, metricTensorField_apply]
    change _ - (1 / 2 : ℝ) * (traceFun g (symm2 T) x * g.inner x v w) =
      _ - (1 / 2 : ℝ) * (traceFun g (symm2 T) x * g.inner x w v)
    rw [g.symm x v w]
    ring
  · rw [tfPart_apply, inner0S_sub_left, inner0S_smul_left', inner0S_smul_left',
      normSq0S_metric_two hdim g x]
    change traceFun g (symm2 T) x - _ = 0
    ring

/-! ### The Leibniz rule for a function times the metric -/

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
theorem metricNabla0S_domDomCongr_gen (g : SmoothRiemannianMetric I M) {s s' : ℕ}
    (e : Fin s ≃ Fin s') (A : Tensor0SField (I := I) (M := M) (n := ∞) s) :
    metricNabla0S g (Tensor0SField.domDomCongr ∞ e A) =
      Tensor0SField.domDomCongr ∞ (frontExtendEquiv e) (metricNabla0S g A) := by
  apply DFunLike.ext
  intro x
  exact totalNabla0SFun_domDomCongr (metricCov g) e A x

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
/-- The product rule for the Levi-Civita derivative of a tensor product. -/
theorem metricNabla0S_product (g : SmoothRiemannianMetric I M) {s q : ℕ}
    (A : Tensor0SField (I := I) (M := M) (n := ∞) s)
    (B : Tensor0SField (I := I) (M := M) (n := ∞) q) :
    metricNabla0S g (tensor0SFieldProduct ∞ A B) =
      Tensor0SField.domDomCongr ∞ (leibnizLeftEquiv s q)
          (tensor0SFieldProduct ∞ (metricNabla0S g A) B) +
        Tensor0SField.domDomCongr ∞ (leibnizRightEquiv s q)
          (tensor0SFieldProduct ∞ A (metricNabla0S g B)) :=
  totalNabla0SRealizes_unique (totalNabla0S_realizes _ _ _ _)
    (nabla0S_product_realizes (metricCov g) A B _ _ (totalNabla0S_realizes _ _ _ _)
      (totalNabla0S_realizes _ _ _ _))

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
/-- **The Leibniz rule for `φ g`**: `∇(φ g)(a, b, c) = ∇φ(a) g(b, c)`. -/
theorem nabla_smulByFun_metric (g : SmoothRiemannianMetric I M) (φ : M → ℝ)
    (hφ : ContMDiff I 𝓘(ℝ, ℝ) ∞ φ) (x : M) (a b c : TangentSpace I x) :
    metricNabla0S g (tensor0SFieldSmulByFun ∞ φ hφ (metricTensorField g)) x (vec3 a b c) =
      metricNabla0S g (Tensor0SField.fromScalarField ∞ φ hφ) x (fun _ => a) * g.inner x b c := by
  rw [CheegerGromovCompactness.smulByFun_eq_product, metricNabla0S_domDomCongr_gen,
    metricNabla0S_product, metricNabla0S_self]
  change (Tensor0SField.domDomCongr ∞ (leibnizLeftEquiv 0 2)
        (tensor0SFieldProduct ∞ (metricNabla0S g (Tensor0SField.fromScalarField ∞ φ hφ))
          (metricTensorField g)) +
      Tensor0SField.domDomCongr ∞ (leibnizRightEquiv 0 2)
        (tensor0SFieldProduct ∞ (Tensor0SField.fromScalarField ∞ φ hφ) 0)) x
      (fun q => vec3 a b c (frontExtendEquiv (finCongr (Nat.zero_add 2)) q)) = _
  change (tensor0SFieldProduct ∞ (metricNabla0S g (Tensor0SField.fromScalarField ∞ φ hφ))
          (metricTensorField g)) x
        (fun q => vec3 a b c (frontExtendEquiv (finCongr (Nat.zero_add 2))
          (leibnizLeftEquiv 0 2 q))) +
      (tensor0SFieldProduct ∞ (Tensor0SField.fromScalarField ∞ φ hφ) 0) x
        (fun q => vec3 a b c (frontExtendEquiv (finCongr (Nat.zero_add 2))
          (leibnizRightEquiv 0 2 q))) = _
  rw [tensor0SField_product_apply, tensor0SField_product_apply]
  have h0 : (0 : Tensor0SField (I := I) (M := M) (n := ∞) 3) x
      ((fun q => vec3 a b c (frontExtendEquiv (finCongr (Nat.zero_add 2))
        (leibnizRightEquiv 0 2 q))) ∘ Fin.natAdd 0) = 0 := rfl
  rw [h0, mul_zero, add_zero, metricTensorField_apply]
  congr 1
  · congr 1
    funext q
    fin_cases q
    rfl

omit [I.Boundaryless] in
/-- The derivative of `φ g` is orthogonal to the derivative of a trace-free symmetric tensor. -/
theorem inner_nabla_smulByFun_metric (hdim : Module.finrank ℝ E = 2)
    (g : SmoothRiemannianMetric I M) (φ : M → ℝ) (hφ : ContMDiff I 𝓘(ℝ, ℝ) ∞ φ)
    {T' : Tensor0SField (I := I) (M := M) (n := ∞) 2} (hT' : IsTraceFreeSymm g T') (x : M) :
    inner0S g x 3 (metricNabla0S g (tensor0SFieldSmulByFun ∞ φ hφ (metricTensorField g)) x)
      (metricNabla0S g T' x) = 0 := by
  set B := orthoBasis2 hdim g x with hBdef
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 :=
    orthoBasis2_orthonormal hdim g x
  have g00 : g.inner x (B 0) (B 0) = 1 := by rw [hB]; rfl
  have g01 : g.inner x (B 0) (B 1) = 0 := by rw [hB]; rfl
  have g10 : g.inner x (B 1) (B 0) = 0 := by rw [hB]; rfl
  have g11 : g.inner x (B 1) (B 1) = 1 := by rw [hB]; rfl
  rw [inner0S_three_ortho g x B hB]
  have h0 := nabla_trace_zero hdim g hT' x B hB (B 0)
  have h1 := nabla_trace_zero hdim g hT' x B hB (B 1)
  simp only [Fin.sum_univ_two] at h0 h1
  simp only [Fin.sum_univ_two, nabla_smulByFun_metric, g00, g01, g10, g11, mul_one, mul_zero,
    zero_mul, add_zero, zero_add]
  linear_combination
    (metricNabla0S g (Tensor0SField.fromScalarField ∞ φ hφ) x (fun _ => B 0)) * h0 +
      (metricNabla0S g (Tensor0SField.fromScalarField ∞ φ hφ) x (fun _ => B 1)) * h1

/-! ### The pairings of the trace-free symmetric part -/

omit [T2Space M] [I.Boundaryless] in
theorem inner0S_two_swap (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    {T' : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    (hT' : ∀ (x : M) (v w : TangentSpace I x), T' x (vec2 v w) = T' x (vec2 w v)) (x : M) :
    inner0S g x 2 (swap2 T x) (T' x) = inner0S g x 2 (T x) (T' x) := by
  set B := orthoBasis2 hdim g x with hBdef
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 :=
    orthoBasis2_orthonormal hdim g x
  rw [inner0S_two_ortho g x B hB, inner0S_two_ortho g x B hB]
  simp only [Fin.sum_univ_two, swap2_apply]
  rw [hT' x (B 1) (B 0)]
  ring

omit [I.Boundaryless] in
theorem inner0S_three_swap (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    {T' : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    (hT' : ∀ (x : M) (v w : TangentSpace I x), T' x (vec2 v w) = T' x (vec2 w v)) (x : M) :
    inner0S g x 3 (metricNabla0S g (swap2 T) x) (metricNabla0S g T' x) =
      inner0S g x 3 (metricNabla0S g T x) (metricNabla0S g T' x) := by
  set B := orthoBasis2 hdim g x with hBdef
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 :=
    orthoBasis2_orthonormal hdim g x
  rw [inner0S_three_ortho g x B hB, inner0S_three_ortho g x B hB]
  simp only [Fin.sum_univ_two, nabla_swap2]
  rw [nabla_symm_of_symm g hT' x (B 0) (B 1) (B 0), nabla_symm_of_symm g hT' x (B 1) (B 1) (B 0)]
  ring

omit [I.Boundaryless] in
/-- **The pairings of the trace-free symmetric part** with a trace-free symmetric tensor `T'`:
`⟨∇(tfPart g T), ∇T'⟩ = ⟨∇T, ∇T'⟩` and `⟨tfPart g T, T'⟩ = ⟨T, T'⟩`. -/
theorem tfPart_pairing (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    {T' : Tensor0SField (I := I) (M := M) (n := ∞) 2} (hT' : IsTraceFreeSymm g T') (x : M) :
    inner0S g x 3 (metricNabla0S g (tfPart g T) x) (metricNabla0S g T' x) =
        inner0S g x 3 (metricNabla0S g T x) (metricNabla0S g T' x) ∧
      inner0S g x 2 (tfPart g T x) (T' x) = inner0S g x 2 (T x) (T' x) := by
  constructor
  · have e1 : metricNabla0S g (tfPart g T) x =
        (1 / 2 : ℝ) • (metricNabla0S g T x + metricNabla0S g (swap2 T) x) -
          (1 / 2 : ℝ) • metricNabla0S g (tensor0SFieldSmulByFun ∞ (traceFun g (symm2 T))
            (traceFun_smooth g (symm2 T)) (metricTensorField g)) x := by
      have hs : metricNabla0S g (symm2 T) =
          (1 / 2 : ℝ) • (metricNabla0S g T + metricNabla0S g (swap2 T)) := by
        rw [show symm2 T = (1 / 2 : ℝ) • (T + swap2 T) from rfl, metricNabla0S_smul,
          metricNabla0S_add]
      rw [tfPart, metricNabla0S_sub, metricNabla0S_smul, hs]
      rfl
    rw [e1, inner0S_sub_left, inner0S_smul_left', inner0S_smul_left', inner0S_add_left,
      inner0S_three_swap hdim g T hT'.1, inner_nabla_smulByFun_metric hdim g _ _ hT']
    ring
  · have htr : inner0S g x 2 (metricTensorField g x) (T' x) = 0 := by
      rw [inner0S_symm]
      exact hT'.2 x
    rw [tfPart_apply, inner0S_sub_left, inner0S_smul_left', inner0S_smul_left', htr]
    change inner0S g x 2 ((1 / 2 : ℝ) • (T x + swap2 T x)) (T' x) - _ = _
    rw [inner0S_smul_left', inner0S_add_left, inner0S_two_swap hdim g T hT'.1]
    ring

/-! ### The conformal strain and the sharp of one-forms -/

/-- The conformal strain is trace-free and symmetric. -/
theorem isTraceFreeSymm_conformalStrain (hdim : Module.finrank ℝ E = 2)
    (g : SmoothRiemannianMetric I M) (W : SmoothTangent (I := I) (M := M)) :
    IsTraceFreeSymm g (conformalStrain g W) := by
  refine ⟨fun x v w => ?_, fun x => ?_⟩
  · rw [conformalStrain_apply, conformalStrain_apply, g.symm x v w]
    ring
  · set B := orthoBasis2 hdim g x with hBdef
    have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 :=
      orthoBasis2_orthonormal hdim g x
    have hdivS : divScalar g W x = ∑ i, g.inner x (LeviCivita g W x (B i)) (B i) :=
      (divergence_ortho_trace g W x B hB).trans (by simp only [metricNabla_flat_apply])
    have g00 : g.inner x (B 0) (B 0) = 1 := by rw [hB]; rfl
    have g01 : g.inner x (B 0) (B 1) = 0 := by rw [hB]; rfl
    have g10 : g.inner x (B 1) (B 0) = 0 := by rw [hB]; rfl
    have g11 : g.inner x (B 1) (B 1) = 1 := by rw [hB]; rfl
    have v0 (a b : TangentSpace I x) : vec2 a b 0 = a := rfl
    have v1 (a b : TangentSpace I x) : vec2 a b 1 = b := rfl
    rw [inner0S_two_ortho g x B hB]
    simp only [Fin.sum_univ_two] at hdivS
    simp only [conformalStrain_apply, metricTensorField_apply, Fin.sum_univ_two, v0, v1, g00, g01,
      g10, g11, mul_one, mul_zero, sub_zero, add_zero, zero_add]
    rw [hdivS]
    ring

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
/-- `g(A♯, B♯) = ⟨A, B⟩` for one-form fields. -/
theorem inner_sharpCovector (g : SmoothRiemannianMetric I M)
    (A B : Tensor0SField (I := I) (M := M) (n := ∞) 1) (x : M) :
    g.inner x (sharpCovector g A x) (sharpCovector g B x) = inner0S g x 1 (A x) (B x) := by
  rw [inner0S_one_eq_cotangent, cotangentInner_eq_sharp]
  rfl

/-! ### The polarised Weitzenböck identity -/

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
theorem isTraceFreeSymm_add {g : SmoothRiemannianMetric I M}
    {T T' : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    (hT : IsTraceFreeSymm g T) (hT' : IsTraceFreeSymm g T') : IsTraceFreeSymm g (T + T') := by
  refine ⟨fun x v w => ?_, fun x => ?_⟩
  · change T x (vec2 v w) + T' x (vec2 v w) = T x (vec2 w v) + T' x (vec2 w v)
    rw [hT.1, hT'.1]
  · change inner0S g x 2 (T x + T' x) _ = 0
    rw [inner0S_add_left, hT.2, hT'.2, add_zero]

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
theorem isTraceFreeSymm_sub {g : SmoothRiemannianMetric I M}
    {T T' : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    (hT : IsTraceFreeSymm g T) (hT' : IsTraceFreeSymm g T') : IsTraceFreeSymm g (T - T') := by
  refine ⟨fun x v w => ?_, fun x => ?_⟩
  · change T x (vec2 v w) - T' x (vec2 v w) = T x (vec2 w v) - T' x (vec2 w v)
    rw [hT.1, hT'.1]
  · change inner0S g x 2 (T x - T' x) _ = 0
    rw [inner0S_sub_left, hT.2, hT'.2, sub_zero]

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
theorem covDiv0SField_add (g : SmoothRiemannianMetric I M)
    (T T' : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    covDiv0SField g (T + T') = covDiv0SField g T + covDiv0SField g T' := by
  change metricTraceFirstTwoField g (metricNabla0S g (T + T')) = _
  rw [metricNabla0S_add, metricTraceFirstTwoField_add]
  rfl

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
theorem covDiv0SField_sub (g : SmoothRiemannianMetric I M)
    (T T' : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    covDiv0SField g (T - T') = covDiv0SField g T - covDiv0SField g T' := by
  have h := covDiv0SField_add g (T - T') T'
  rw [sub_add_cancel] at h
  rw [h, add_sub_cancel_right]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
theorem integrable_of_continuous_compact [CompactSpace M] (g : SmoothRiemannianMetric I M)
    {F : M → ℝ} (hF : Continuous F) :
    Integrable F (riemannianVolumeMeasure (I := I) (M := M) g) := by
  have := riemannianVolumeMeasure_isFiniteMeasureOnCompacts (I := I) (M := M) g
  exact hF.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
/-- Difference of integrals of continuous functions whose pointwise difference is `4 m`. -/
theorem integral_sub_eq_four_mul [CompactSpace M] (g : SmoothRiemannianMetric I M)
    {fp fm m : M → ℝ} (hp : Continuous fp) (hm : Continuous fm)
    (hpt : ∀ x, fp x - fm x = 4 * m x) :
    ∫ x, fp x ∂(riemannianVolumeMeasure (I := I) (M := M) g) -
        ∫ x, fm x ∂(riemannianVolumeMeasure (I := I) (M := M) g) =
      4 * ∫ x, m x ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
  rw [← integral_sub (integrable_of_continuous_compact g hp)
    (integrable_of_continuous_compact g hm), ← integral_const_mul]
  exact integral_congr_ae (Eventually.of_forall hpt)

/-- **The polarised Weitzenböck identity**: on a closed surface, for trace-free symmetric `T`,
`T'`, `2 ∫ ⟨div T, div T'⟩ = ∫ ⟨∇T, ∇T'⟩ + ∫ R ⟨T, T'⟩`. -/
theorem integral_tensor_weitzenbock_pair [CompactSpace M] (hdim : Module.finrank ℝ E = 2)
    (g : SmoothRiemannianMetric I M) {T T' : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    (hT : IsTraceFreeSymm g T) (hT' : IsTraceFreeSymm g T') :
    2 * ∫ x, inner0S g x 1 (covDiv0SField g T x) (covDiv0SField g T' x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) =
      ∫ x, inner0S g x 3 (metricNabla0S g T x) (metricNabla0S g T' x)
          ∂(riemannianVolumeMeasure (I := I) (M := M) g) +
        ∫ x, metricScalarAt g x * inner0S g x 2 (T x) (T' x)
          ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
  have Wp := integral_tensor_weitzenbock hdim g (isTraceFreeSymm_add hT hT')
  have Wm := integral_tensor_weitzenbock hdim g (isTraceFreeSymm_sub hT hT')
  rw [covDiv0SField_add, metricNabla0S_add] at Wp
  rw [covDiv0SField_sub, metricNabla0S_sub] at Wm
  have hR := (metricScalar_smooth g).continuous
  have hdiv := integral_sub_eq_four_mul g
    (normSq0S_smooth g (covDiv0SField g T + covDiv0SField g T')).continuous
    (normSq0S_smooth g (covDiv0SField g T - covDiv0SField g T')).continuous
    (m := fun x => inner0S g x 1 (covDiv0SField g T x) (covDiv0SField g T' x))
    (fun x => normSq0S_add_sub_sub g x 1 _ _)
  have hnab := integral_sub_eq_four_mul g
    (fp := fun x => normSq0S g x 3 ((metricNabla0S g T + metricNabla0S g T') x))
    (fm := fun x => normSq0S g x 3 ((metricNabla0S g T - metricNabla0S g T') x))
    ((normSq0S_smooth g (metricNabla0S g T + metricNabla0S g T')).continuous :
      Continuous fun x => normSq0S g x 3 ((metricNabla0S g T + metricNabla0S g T') x))
    ((normSq0S_smooth g (metricNabla0S g T - metricNabla0S g T')).continuous :
      Continuous fun x => normSq0S g x 3 ((metricNabla0S g T - metricNabla0S g T') x))
    (m := fun x => inner0S g x 3 (metricNabla0S g T x) (metricNabla0S g T' x))
    (fun x => normSq0S_add_sub_sub g x 3 _ _)
  have hsc := integral_sub_eq_four_mul g
    (fp := fun x => metricScalarAt g x * normSq0S g x 2 ((T + T') x))
    (fm := fun x => metricScalarAt g x * normSq0S g x 2 ((T - T') x))
    (hR.mul (normSq0S_smooth g (T + T')).continuous :
      Continuous fun x => metricScalarAt g x * normSq0S g x 2 ((T + T') x))
    (hR.mul (normSq0S_smooth g (T - T')).continuous :
      Continuous fun x => metricScalarAt g x * normSq0S g x 2 ((T - T') x))
    (m := fun x => metricScalarAt g x * inner0S g x 2 (T x) (T' x))
    (fun x => by
      rw [← mul_sub]
      change metricScalarAt g x * (normSq0S g x 2 (T x + T' x) - normSq0S g x 2 (T x - T' x)) = _
      rw [normSq0S_add_sub_sub]
      ring)
  change 2 * ∫ x, normSq0S g x 1 ((covDiv0SField g T + covDiv0SField g T') x)
      ∂(riemannianVolumeMeasure (I := I) (M := M) g) = _ at Wp
  change 2 * ∫ x, normSq0S g x 1 ((covDiv0SField g T - covDiv0SField g T') x)
      ∂(riemannianVolumeMeasure (I := I) (M := M) g) = _ at Wm
  beta_reduce at hdiv hnab hsc
  linarith

end BryantVerification.ConformalFields
