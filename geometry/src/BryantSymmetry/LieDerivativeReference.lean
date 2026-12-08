import DifferentialGeometry.Geometry.Connection.TensorNabla.Tensor0S.MetricConnectionDifference
import DifferentialGeometry.Geometry.Connection.LeviCivita.Christoffel.DifferenceKoszul
import DifferentialGeometry.Geometry.Metric.LieDerivative.Cartan
import DifferentialGeometry.Geometry.Metric.TensorInner.Tensor0S.Coordinates.MetricComparison
import DifferentialGeometry.Geometry.Metric.Convergence.CovariantDerivative.Algebra
import DifferentialGeometry.Geometry.Metric.Scaling

/-!
# The Lie derivative of a metric through a reference connection

For a metric `g`, a reference metric `g_ref` with Levi-Civita connection `∇ = ∇^ref` and a smooth
vector field `W`:

  `L_W g (v, w) = (∇_W g)(v, w) + g(∇_v W, w) + g(v, ∇_w W)`  (`lie_eq_ref_cov`).

The formula is linear in `g`.  Hence for two metrics `g₁, g₂` the difference `L_W g₁ - L_W g₂` is
bounded by the `C¹` distance of `g₁` and `g₂` measured with `g_ref`
(`lie_sub_le`): this is how equation (12) of Section 3 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) follows from the `C¹` convergence
(10) of the rescaled level metrics to a metric `γ̄` for which `W` is a Killing field.

The proof: Cartan's formula `L_W g (v, w) = g(∇^g_v W, w) + g(v, ∇^g_w W)` (library), the
connection difference `∇^g - ∇^ref`, and the Koszul formula for it in terms of `∇^ref g`
(library `connectionDifference_koszul`).
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators

namespace BryantVerification.MetricLimit
open DifferentialGeometry DifferentialGeometry.Tensor0SBundle DifferentialGeometry.TensorLieDeriv
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.DeTurck
open DifferentialGeometry.PDE.RicciFlow.Pullback

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [NeZero (Module.finrank ℝ E)]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [SigmaCompactSpace M] [T2Space M] [BoundarylessManifold I M]

omit [NeZero (Module.finrank ℝ E)] [SigmaCompactSpace M] [BoundarylessManifold I M] in
/-- `(∇^ref_X g)(Y, Z)` for smooth sections is the total covariant derivative of the metric
tensor. -/
theorem metricCovDeriv_sections (g gRef : SmoothRiemannianMetric I M)
    (X Y Z : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) (x : M) :
    DifferentialGeometry.Geometry.Connection.metricCovDeriv g (LeviCivita gRef) (fun p => X p) (fun p => Y p) (fun p => Z p) x =
      metricNabla0S gRef (metricTensorField g) x (Fin.cons (X x) ![Y x, Z x]) := by
  rw [metricNabla0S_apply, totalNabla0SFun_apply_section 2 (metricCov gRef) X
    (metricTensorField g) x ![Y x, Z x]]
  have hev := nabla0SFun_eval_smooth_slots (metricCov gRef) X ![Y, Z] (metricTensorField g) x
  have hslots : (![Y x, Z x] : Fin 2 → TangentSpace I x) = fun a => (![Y, Z] a) x := by
    funext a
    fin_cases a <;> rfl
  rw [hslots, hev]
  simp only [Fin.sum_univ_two, metricTensorField_apply]
  unfold DifferentialGeometry.Geometry.Connection.metricCovDeriv
  simp [Function.update]
  exact sub_sub _ _ _

omit [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)] [SigmaCompactSpace M] [T2Space M]
  [BoundarylessManifold I M] in
/-- `(∇_X g)(Y, Z)` is symmetric in `Y` and `Z`. -/
theorem metricCovDeriv_comm (g : SmoothRiemannianMetric I M)
    (cov : CovariantDerivative I E (TangentSpace I : M → Type _))
    (X Y Z : Π x : M, TangentSpace I x) (x : M) :
    DifferentialGeometry.Geometry.Connection.metricCovDeriv g cov X Y Z x =
      DifferentialGeometry.Geometry.Connection.metricCovDeriv g cov X Z Y x := by
  unfold DifferentialGeometry.Geometry.Connection.metricCovDeriv
  have h1 : (fun b => g.inner b (Y b) (Z b)) = (fun b => g.inner b (Z b) (Y b)) :=
    funext fun b => g.symm b _ _
  rw [h1, g.symm x (cov.toFun Y x (X x)) (Z x), g.symm x (Y x) (cov.toFun Z x (X x))]
  ring

omit [NeZero (Module.finrank ℝ E)] [SigmaCompactSpace M] in
/-- **The Lie derivative of a metric through a reference connection**:
`L_W g (v, w) = (∇_W g)(v, w) + g(∇_v W, w) + g(v, ∇_w W)` with `∇` the Levi-Civita
connection of `g_ref`. -/
theorem lie_eq_ref_cov (g gRef : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) (x : M) (v w : TangentSpace I x) :
    lieDerivMetric g W x v w =
      metricNabla0S gRef (metricTensorField g) x (Fin.cons (W x) ![v, w]) +
        g.inner x ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v) w +
        g.inner x v ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w) := by
  obtain ⟨V, hV⟩ := ContMDiffSection.exists_eq_at (I := I) (F := E) (V := TangentSpace I)
    (n := (⊤ : ℕ∞)) x v
  obtain ⟨Z, hZ⟩ := ContMDiffSection.exists_eq_at (I := I) (F := E) (V := TangentSpace I)
    (n := (⊤ : ℕ∞)) x w
  have hWd : MDiffAt (T% (W : Π x : M, TangentSpace I x)) x :=
    (W.contMDiff x).mdifferentiableAt (by simp)
  have hVd : MDiffAt (T% (V : Π x : M, TangentSpace I x)) x :=
    (V.contMDiff x).mdifferentiableAt (by simp)
  have hZd : MDiffAt (T% (Z : Π x : M, TangentSpace I x)) x :=
    (Z.contMDiff x).mdifferentiableAt (by simp)
  rw [cartan_formula_for_lie_deriv_metric]
  have hD1 := connectionDifference_apply g gRef hWd v
  have hD2 := connectionDifference_apply g gRef hWd w
  have hK1 := connectionDifference_koszul g gRef hVd hWd hZd
  have hK2 := connectionDifference_koszul g gRef hZd hWd hVd
  have hs1 := metricCovDeriv_comm g (LeviCivita gRef) (V : Π x : M, TangentSpace I x)
    (W : Π x : M, TangentSpace I x) (Z : Π x : M, TangentSpace I x) x
  have hs2 := metricCovDeriv_comm g (LeviCivita gRef) (Z : Π x : M, TangentSpace I x)
    (V : Π x : M, TangentSpace I x) (W : Π x : M, TangentSpace I x) x
  have hs3 := metricCovDeriv_comm g (LeviCivita gRef) (W : Π x : M, TangentSpace I x)
    (Z : Π x : M, TangentSpace I x) (V : Π x : M, TangentSpace I x) x
  have hsec := metricCovDeriv_sections g gRef W V Z x
  rw [hV, hZ] at hK1 hK2 hsec
  -- the Levi-Civita derivatives of `g` and of `g_ref` differ by the connection difference
  have hA : (LeviCivita g) (W : Π x : M, TangentSpace I x) x v =
      (LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v +
        connectionDifference g gRef x (W x) v := by
    rw [hD1]
    abel
  have hB : (LeviCivita g) (W : Π x : M, TangentSpace I x) x w =
      (LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w +
        connectionDifference g gRef x (W x) w := by
    rw [hD2]
    abel
  have e1 : g.inner x ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v +
        connectionDifference g gRef x (W x) v) w =
      g.inner x ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v) w +
        g.inner x (connectionDifference g gRef x (W x) v) w := by
    rw [map_add]
    rfl
  have e2 : g.inner x v ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w +
        connectionDifference g gRef x (W x) w) =
      g.inner x v ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w) +
        g.inner x v (connectionDifference g gRef x (W x) w) := map_add _ _ _
  have e3 := g.symm x v (connectionDifference g gRef x (W x) w)
  rw [hA, hB, e1, e2, e3]
  linarith

variable [CompleteSpace E]

omit [NeZero (Module.finrank ℝ E)] [SigmaCompactSpace M] [BoundarylessManifold I M] in
theorem metricCovDeriv_zero_eq (h gRef : SmoothRiemannianMetric I M) (x : M) :
    CheegerGromovCompactness.metricCovDeriv h gRef 0 x = metricTensorField h x := rfl

omit [NeZero (Module.finrank ℝ E)] [SigmaCompactSpace M] [BoundarylessManifold I M] in
theorem metricCovDeriv_one_eq (h gRef : SmoothRiemannianMetric I M) (x : M) :
    CheegerGromovCompactness.metricCovDeriv h gRef 1 x =
      metricNabla0S gRef (metricTensorField h) x := rfl

omit [NeZero (Module.finrank ℝ E)] [SigmaCompactSpace M] in
/-- **The difference of the Lie derivatives of two metrics** along a field is bounded by their
`C¹` distance measured with a reference metric. -/
theorem lie_sub_le (g₁ g₂ gRef : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) (x : M) (v w : TangentSpace I x) :
    |lieDerivMetric g₁ W x v w - lieDerivMetric g₂ W x v w| ≤
      CheegerGromovCompactness.metricDerivNorm 1 g₁ g₂ gRef x *
          (Real.sqrt (gRef.inner x (W x) (W x)) * Real.sqrt (gRef.inner x v v) *
            Real.sqrt (gRef.inner x w w)) +
        CheegerGromovCompactness.metricDerivNorm 0 g₁ g₂ gRef x *
          (Real.sqrt (gRef.inner x ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v)
              ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v)) *
              Real.sqrt (gRef.inner x w w) +
            Real.sqrt (gRef.inner x v v) *
              Real.sqrt (gRef.inner x ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w)
                ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w))) := by
  set a := (LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v with ha
  set b := (LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w with hb
  rw [lie_eq_ref_cov g₁ gRef W x v w, lie_eq_ref_cov g₂ gRef W x v w]
  set D1 := CheegerGromovCompactness.metricDiffCovDerivAt 1 g₁ g₂ gRef x with hD1
  set D0 := CheegerGromovCompactness.metricDiffCovDerivAt 0 g₁ g₂ gRef x with hD0
  have h1 : metricNabla0S gRef (metricTensorField g₁) x (Fin.cons (W x) ![v, w]) -
      metricNabla0S gRef (metricTensorField g₂) x (Fin.cons (W x) ![v, w]) =
      D1 (Fin.cons (W x) ![v, w]) := by
    rw [hD1, CheegerGromovCompactness.metricDiffCovDerivAt, metricCovDeriv_one_eq,
      metricCovDeriv_one_eq]
    rfl
  have h2 : g₁.inner x a w - g₂.inner x a w = D0 ![a, w] := by
    rw [hD0, CheegerGromovCompactness.metricDiffCovDerivAt, metricCovDeriv_zero_eq,
      metricCovDeriv_zero_eq]
    change _ = metricTensorField g₁ x ![a, w] - metricTensorField g₂ x ![a, w]
    rw [metricTensorField_apply, metricTensorField_apply]
    rfl
  have h3 : g₁.inner x v b - g₂.inner x v b = D0 ![v, b] := by
    rw [hD0, CheegerGromovCompactness.metricDiffCovDerivAt, metricCovDeriv_zero_eq,
      metricCovDeriv_zero_eq]
    change _ = metricTensorField g₁ x ![v, b] - metricTensorField g₂ x ![v, b]
    rw [metricTensorField_apply, metricTensorField_apply]
    rfl
  have b1 := abs_apply_le_norm0S gRef x 3 D1 (Fin.cons (W x) ![v, w])
  have b2 := abs_apply_le_norm0S gRef x 2 D0 ![a, w]
  have b3 := abs_apply_le_norm0S gRef x 2 D0 ![v, b]
  simp only [Fin.prod_univ_three, Fin.prod_univ_two, Fin.cons_zero, Fin.cons_one,
    Matrix.cons_val_zero, Matrix.cons_val_one] at b1 b2 b3
  have e2 : (Fin.cons (W x) ![v, w] : Fin 3 → TangentSpace I x) 2 = w := rfl
  rw [e2] at b1
  have hn1 : CheegerGromovCompactness.metricDerivNorm 1 g₁ g₂ gRef x =
      Real.sqrt (normSq0S gRef x 3 D1) := rfl
  have hn0 : CheegerGromovCompactness.metricDerivNorm 0 g₁ g₂ gRef x =
      Real.sqrt (normSq0S gRef x 2 D0) := rfl
  rw [hn1, hn0]
  have key : metricNabla0S gRef (metricTensorField g₁) x (Fin.cons (W x) ![v, w]) +
        g₁.inner x a w + g₁.inner x v b -
      (metricNabla0S gRef (metricTensorField g₂) x (Fin.cons (W x) ![v, w]) +
        g₂.inner x a w + g₂.inner x v b) =
      D1 (Fin.cons (W x) ![v, w]) + D0 ![a, w] + D0 ![v, b] := by
    rw [← h1, ← h2, ← h3]
    ring
  rw [key]
  calc |D1 (Fin.cons (W x) ![v, w]) + D0 ![a, w] + D0 ![v, b]|
      ≤ |D1 (Fin.cons (W x) ![v, w])| + |D0 ![a, w]| + |D0 ![v, b]| := abs_add_three _ _ _
    _ ≤ _ := by linarith [b1, b2, b3]
omit [NeZero (Module.finrank ℝ E)] [SigmaCompactSpace M] [CompleteSpace E] [T2Space M]
  [BoundarylessManifold I M] in
/-- The metric tensor of a rescaled metric. -/
theorem metricTensorField_scale (k : ℝ) (hk : 0 < k) (g : SmoothRiemannianMetric I M) :
    metricTensorField (scaleMetric k hk g) = k • metricTensorField g := by
  refine DFunLike.ext _ _ fun x => ?_
  refine ContinuousMultilinearMap.ext fun v => ?_
  exact (metricTensorField_apply _ x v).trans ((scaleMetric_inner k hk g x (v 0) (v 1)).trans
    (congrArg (fun r => k * r) (metricTensorField_apply g x v).symm))

omit [NeZero (Module.finrank ℝ E)] [SigmaCompactSpace M] [CompleteSpace E] in
/-- **The Lie derivative of a rescaled metric**: `L_W (k g) = k L_W g`. -/
theorem lieDerivMetric_scale (k : ℝ) (hk : 0 < k) (g : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) (x : M) (v w : TangentSpace I x) :
    lieDerivMetric (scaleMetric k hk g) W x v w = k * lieDerivMetric g W x v w := by
  rw [lie_eq_ref_cov (scaleMetric k hk g) g W x v w, lie_eq_ref_cov g g W x v w,
    metricTensorField_scale, metricNabla0S_smul, metricNabla0S_self, scaleMetric_inner,
    scaleMetric_inner]
  change k * (0 : ℝ) + _ + _ = k * ((0 : ℝ) + _ + _)
  ring

omit [NeZero (Module.finrank ℝ E)] [SigmaCompactSpace M] in
/-- **The Lie derivative along a Killing field of a nearby metric**: if `L_W γ̄ = 0`, then
`|L_W g (v, w)| ≤ (ε₁ K₁ + 2 ε₀ K₂) |v| |w|` (norms of `g_ref`) when the `C⁰` and `C¹` distances of
`g` and `γ̄` are at most `ε₀`, `ε₁`, `|W| ≤ K₁` and `|∇^ref W| ≤ K₂`. -/
theorem lie_le_of_killing (g γbar gRef : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (hkill : ∀ (x : M) (v w : TangentSpace I x), lieDerivMetric γbar W x v w = 0)
    {x : M} {ε₀ ε₁ K₁ K₂ : ℝ}
    (h0 : CheegerGromovCompactness.metricDerivNorm 0 g γbar gRef x ≤ ε₀)
    (h1 : CheegerGromovCompactness.metricDerivNorm 1 g γbar gRef x ≤ ε₁)
    (hW : Real.sqrt (gRef.inner x (W x) (W x)) ≤ K₁)
    (hdW : ∀ a : TangentSpace I x,
      Real.sqrt (gRef.inner x ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x a)
        ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x a)) ≤
        K₂ * Real.sqrt (gRef.inner x a a))
    (v w : TangentSpace I x) :
    |lieDerivMetric g W x v w| ≤
      (ε₁ * K₁ + 2 * ε₀ * K₂) * (Real.sqrt (gRef.inner x v v) * Real.sqrt (gRef.inner x w w)) := by
  have h := lie_sub_le g γbar gRef W x v w
  rw [hkill x v w, sub_zero] at h
  have hn0 := Real.sqrt_nonneg (normSq0S gRef x 2
    (CheegerGromovCompactness.metricDiffCovDerivAt 0 g γbar gRef x))
  have hn1 := Real.sqrt_nonneg (normSq0S gRef x 3
    (CheegerGromovCompactness.metricDiffCovDerivAt 1 g γbar gRef x))
  have hm0 : 0 ≤ CheegerGromovCompactness.metricDerivNorm 0 g γbar gRef x := hn0
  have hm1 : 0 ≤ CheegerGromovCompactness.metricDerivNorm 1 g γbar gRef x := hn1
  have hv := Real.sqrt_nonneg (gRef.inner x v v)
  have hw := Real.sqrt_nonneg (gRef.inner x w w)
  have hWn := Real.sqrt_nonneg (gRef.inner x (W x) (W x))
  have hav := hdW v
  have haw := hdW w
  have hav0 := Real.sqrt_nonneg (gRef.inner x
    ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v)
    ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v))
  have haw0 := Real.sqrt_nonneg (gRef.inner x
    ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w)
    ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w))
  refine h.trans ?_
  have t1 : CheegerGromovCompactness.metricDerivNorm 1 g γbar gRef x *
      (Real.sqrt (gRef.inner x (W x) (W x)) * Real.sqrt (gRef.inner x v v) *
        Real.sqrt (gRef.inner x w w)) ≤
      ε₁ * K₁ * (Real.sqrt (gRef.inner x v v) * Real.sqrt (gRef.inner x w w)) := by
    have := mul_le_mul h1 hW hWn (le_trans hm1 h1)
    have hvw := mul_nonneg hv hw
    calc _ = CheegerGromovCompactness.metricDerivNorm 1 g γbar gRef x *
          Real.sqrt (gRef.inner x (W x) (W x)) *
          (Real.sqrt (gRef.inner x v v) * Real.sqrt (gRef.inner x w w)) := by ring
      _ ≤ ε₁ * K₁ * (Real.sqrt (gRef.inner x v v) * Real.sqrt (gRef.inner x w w)) :=
          mul_le_mul_of_nonneg_right this hvw
  have t2 : CheegerGromovCompactness.metricDerivNorm 0 g γbar gRef x *
      (Real.sqrt (gRef.inner x ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v)
          ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v)) *
          Real.sqrt (gRef.inner x w w) +
        Real.sqrt (gRef.inner x v v) *
          Real.sqrt (gRef.inner x ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w)
            ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w))) ≤
      2 * ε₀ * K₂ * (Real.sqrt (gRef.inner x v v) * Real.sqrt (gRef.inner x w w)) := by
    have s1 := mul_le_mul_of_nonneg_right hav hw
    have s2 := mul_le_mul_of_nonneg_left haw hv
    have hsum : Real.sqrt (gRef.inner x ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v)
          ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v)) *
          Real.sqrt (gRef.inner x w w) +
        Real.sqrt (gRef.inner x v v) *
          Real.sqrt (gRef.inner x ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w)
            ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w)) ≤
        2 * K₂ * (Real.sqrt (gRef.inner x v v) * Real.sqrt (gRef.inner x w w)) := by
      nlinarith
    have hs0 : 0 ≤ Real.sqrt (gRef.inner x ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v)
          ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x v)) *
          Real.sqrt (gRef.inner x w w) +
        Real.sqrt (gRef.inner x v v) *
          Real.sqrt (gRef.inner x ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w)
            ((LeviCivita gRef).toFun (W : Π x : M, TangentSpace I x) x w)) := by positivity
    calc _ ≤ ε₀ * (2 * K₂ * (Real.sqrt (gRef.inner x v v) * Real.sqrt (gRef.inner x w w))) :=
          mul_le_mul h0 hsum hs0 (le_trans hm0 h0)
      _ = _ := by ring
  linarith

omit [NeZero (Module.finrank ℝ E)] [SigmaCompactSpace M] [BoundarylessManifold I M] in
/-- The `C⁰` distance of two metrics bounds their difference on pairs of vectors. -/
theorem inner_sub_le (g₁ g₂ gRef : SmoothRiemannianMetric I M) (x : M)
    (v w : TangentSpace I x) :
    |g₁.inner x v w - g₂.inner x v w| ≤
      CheegerGromovCompactness.metricDerivNorm 0 g₁ g₂ gRef x *
        (Real.sqrt (gRef.inner x v v) * Real.sqrt (gRef.inner x w w)) := by
  have hb := abs_apply_le_norm0S gRef x 2
    (CheegerGromovCompactness.metricDiffCovDerivAt 0 g₁ g₂ gRef x) ![v, w]
  simp only [Fin.prod_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one] at hb
  have he : CheegerGromovCompactness.metricDiffCovDerivAt 0 g₁ g₂ gRef x ![v, w] =
      g₁.inner x v w - g₂.inner x v w := by
    rw [CheegerGromovCompactness.metricDiffCovDerivAt, metricCovDeriv_zero_eq,
      metricCovDeriv_zero_eq]
    change metricTensorField g₁ x ![v, w] - metricTensorField g₂ x ![v, w] = _
    rw [metricTensorField_apply, metricTensorField_apply]
    rfl
  rw [he] at hb
  exact hb
end BryantVerification.MetricLimit
