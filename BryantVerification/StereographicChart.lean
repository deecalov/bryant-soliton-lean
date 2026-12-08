import BryantVerification.CoordinateCurvature

/-!
# The same sphere in a second, unrelated chart

`CoordinateCurvatureNormalization.lean` computes `Ric` for the round sphere in
polar coordinates.  Polar coordinates are the chart the whole development uses,
so agreement there says nothing about whether the answer depends on the chart.

This module recomputes the round 2-sphere in the *stereographic* chart, where
the metric is conformally flat,

```text
g = λ · δ,      λ (u, v) = 4 / (1 + u² + v²)²,
```

and shows `Ric = g` again.  Nothing is shared with the polar computation: the
functional form is different, both coordinates enter every component, and the
chart has no coordinate singularity at all — `1 + u² + v² ≥ 1`, so the theorem
needs no nonvanishing hypothesis, unlike the polar statements.

## What this does and does not establish

It is evidence that the coordinate machinery returns the invariant answer rather
than a chart artefact, and it is a genuinely independent instance.  It is *not*
a proof of covariance: that would be the statement that for any diffeomorphism
`ψ`, `Ric[ψ*g] = ψ*Ric[g]`, which is what would let a computation in one chart
be transported to any other.  That theorem is not proved here — see the trust
boundary for what remains.
-/

namespace BryantVerification

section Stereographic

/-- `1 + u² + v²`, the denominator of the stereographic conformal factor. -/
noncomputable def stereoS (x : Fin 2 → ℝ) : ℝ := 1 + x 0 ^ 2 + x 1 ^ 2

lemma stereoS_pos (x : Fin 2 → ℝ) : 0 < stereoS x := by
  unfold stereoS; positivity

lemma stereoS_ne_zero (x : Fin 2 → ℝ) : stereoS x ≠ 0 := ne_of_gt (stereoS_pos x)

/-- The conformal factor `4 / (1 + u² + v²)²`. -/
noncomputable def stereoFactor (x : Fin 2 → ℝ) : ℝ := 4 / stereoS x ^ 2

noncomputable def gStereo (x : Fin 2 → ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  Matrix.of ![![stereoFactor x, 0], ![0, stereoFactor x]]

noncomputable def gStereoInv (x : Fin 2 → ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  Matrix.of ![![(stereoFactor x)⁻¹, 0], ![0, (stereoFactor x)⁻¹]]

@[simp] lemma stereo_upd_0_0 (x : Fin 2 → ℝ) (t : ℝ) :
    Function.update x 0 t 0 = t := Function.update_self 0 t x
@[simp] lemma stereo_upd_0_1 (x : Fin 2 → ℝ) (t : ℝ) :
    Function.update x 0 t 1 = x 1 := Function.update_of_ne (by decide) t x
@[simp] lemma stereo_upd_1_0 (x : Fin 2 → ℝ) (t : ℝ) :
    Function.update x 1 t 0 = x 0 := Function.update_of_ne (by decide) t x
@[simp] lemma stereo_upd_1_1 (x : Fin 2 → ℝ) (t : ℝ) :
    Function.update x 1 t 1 = t := Function.update_self 1 t x

/-! ### Derivatives of the conformal factor -/

lemma hasDerivAt_stereoS_0 (x : Fin 2 → ℝ) :
    HasDerivAt (fun t => stereoS (Function.update x 0 t)) (2 * x 0) (x 0) := by
  have hfun : (fun t => stereoS (Function.update x 0 t)) = fun t => 1 + t ^ 2 + x 1 ^ 2 := by
    funext t; simp [stereoS]
  rw [hfun]
  simpa using ((hasDerivAt_pow 2 (x 0)).const_add (1 : ℝ)).add_const (x 1 ^ 2)

lemma hasDerivAt_stereoS_1 (x : Fin 2 → ℝ) :
    HasDerivAt (fun t => stereoS (Function.update x 1 t)) (2 * x 1) (x 1) := by
  have hfun : (fun t => stereoS (Function.update x 1 t)) = fun t => 1 + x 0 ^ 2 + t ^ 2 := by
    funext t; simp [stereoS]
  rw [hfun]
  simpa using ((hasDerivAt_pow 2 (x 1)).const_add (1 + x 0 ^ 2 : ℝ))

lemma pderiv_stereoFactor_0 (x : Fin 2 → ℝ) :
    pderiv 0 stereoFactor x = -16 * x 0 / stereoS x ^ 3 := by
  have hs := stereoS_ne_zero x
  have hsq : stereoS x ^ 2 ≠ 0 := pow_ne_zero 2 hs
  have h : HasDerivAt (fun t => stereoFactor (Function.update x 0 t))
      ((0 * stereoS x ^ 2 - 4 * ((2 : ℕ) * stereoS x ^ (2 - 1) * (2 * x 0)))
        / (stereoS x ^ 2) ^ 2) (x 0) :=
    (hasDerivAt_const (x 0) (4 : ℝ)).div ((hasDerivAt_stereoS_0 x).pow 2) hsq
  unfold pderiv
  rw [h.deriv]
  field_simp
  ring

lemma pderiv_stereoFactor_1 (x : Fin 2 → ℝ) :
    pderiv 1 stereoFactor x = -16 * x 1 / stereoS x ^ 3 := by
  have hs := stereoS_ne_zero x
  have hsq : stereoS x ^ 2 ≠ 0 := pow_ne_zero 2 hs
  have h : HasDerivAt (fun t => stereoFactor (Function.update x 1 t))
      ((0 * stereoS x ^ 2 - 4 * ((2 : ℕ) * stereoS x ^ (2 - 1) * (2 * x 1)))
        / (stereoS x ^ 2) ^ 2) (x 1) :=
    (hasDerivAt_const (x 1) (4 : ℝ)).div ((hasDerivAt_stereoS_1 x).pow 2) hsq
  unfold pderiv
  rw [h.deriv]
  field_simp
  ring


/-- Stated so that `christoffel_stereo` can keep `stereoFactor` folded: unfolding
it first would stop the derivative rules above from matching. -/
lemma stereoFactor_inv (x : Fin 2 → ℝ) : (stereoFactor x)⁻¹ = stereoS x ^ 2 / 4 := by
  unfold stereoFactor
  rw [inv_div]

@[simp] lemma pderiv_stereoFactor_0' (x : Fin 2 → ℝ) :
    pderiv 0 (fun y => stereoFactor y) x = -16 * x 0 / stereoS x ^ 3 :=
  pderiv_stereoFactor_0 x

@[simp] lemma pderiv_stereoFactor_1' (x : Fin 2 → ℝ) :
    pderiv 1 (fun y => stereoFactor y) x = -16 * x 1 / stereoS x ^ 3 :=
  pderiv_stereoFactor_1 x

@[simp] lemma pderiv_zero_fun {N : ℕ} (i : Fin N) (x : Fin N → ℝ) :
    pderiv i (fun _ => (0 : ℝ)) x = 0 := by
  unfold pderiv; simp

/-! ### Derivatives of the Christoffel entries

Every entry has the form `c * u / s` or `c * v / s`, so four lemmas parametrised
by the constant cover all of them. -/

lemma pderiv_cu_0 (c : ℝ) (x : Fin 2 → ℝ) :
    pderiv 0 (fun y => c * y 0 / stereoS y) x
      = c * (1 + x 1 ^ 2 - x 0 ^ 2) / stereoS x ^ 2 := by
  have hs := stereoS_ne_zero x
  have hnum : HasDerivAt (fun t => c * (Function.update x 0 t : Fin 2 → ℝ) 0) c (x 0) := by
    have hfun : (fun t => c * (Function.update x 0 t : Fin 2 → ℝ) 0) = fun t => c * t := by
      funext t; simp
    rw [hfun]; simpa using (hasDerivAt_id (x 0)).const_mul c
  have h := hnum.fun_div (hasDerivAt_stereoS_0 x) hs
  unfold pderiv
  rw [h.deriv]
  simp only [update_self_eq]
  unfold stereoS
  field_simp
  ring

lemma pderiv_cu_1 (c : ℝ) (x : Fin 2 → ℝ) :
    pderiv 1 (fun y => c * y 0 / stereoS y) x
      = -(2 * c * x 0 * x 1) / stereoS x ^ 2 := by
  have hs := stereoS_ne_zero x
  have hnum : HasDerivAt (fun t => c * (Function.update x 1 t : Fin 2 → ℝ) 0) 0 (x 1) := by
    have hfun : (fun t => c * (Function.update x 1 t : Fin 2 → ℝ) 0) = fun _ => c * x 0 := by
      funext t; simp
    rw [hfun]; exact hasDerivAt_const (x 1) (c * x 0)
  have h := hnum.fun_div (hasDerivAt_stereoS_1 x) hs
  unfold pderiv
  rw [h.deriv]
  simp only [update_self_eq]
  unfold stereoS
  field_simp
  ring

lemma pderiv_cv_0 (c : ℝ) (x : Fin 2 → ℝ) :
    pderiv 0 (fun y => c * y 1 / stereoS y) x
      = -(2 * c * x 0 * x 1) / stereoS x ^ 2 := by
  have hs := stereoS_ne_zero x
  have hnum : HasDerivAt (fun t => c * (Function.update x 0 t : Fin 2 → ℝ) 1) 0 (x 0) := by
    have hfun : (fun t => c * (Function.update x 0 t : Fin 2 → ℝ) 1) = fun _ => c * x 1 := by
      funext t; simp
    rw [hfun]; exact hasDerivAt_const (x 0) (c * x 1)
  have h := hnum.fun_div (hasDerivAt_stereoS_0 x) hs
  unfold pderiv
  rw [h.deriv]
  simp only [update_self_eq]
  unfold stereoS
  field_simp
  ring

lemma pderiv_cv_1 (c : ℝ) (x : Fin 2 → ℝ) :
    pderiv 1 (fun y => c * y 1 / stereoS y) x
      = c * (1 + x 0 ^ 2 - x 1 ^ 2) / stereoS x ^ 2 := by
  have hs := stereoS_ne_zero x
  have hnum : HasDerivAt (fun t => c * (Function.update x 1 t : Fin 2 → ℝ) 1) c (x 1) := by
    have hfun : (fun t => c * (Function.update x 1 t : Fin 2 → ℝ) 1) = fun t => c * t := by
      funext t; simp
    rw [hfun]; simpa using (hasDerivAt_id (x 1)).const_mul c
  have h := hnum.fun_div (hasDerivAt_stereoS_1 x) hs
  unfold pderiv
  rw [h.deriv]
  simp only [update_self_eq]
  unfold stereoS
  field_simp
  ring

/-! ### The Christoffel symbols -/

noncomputable def stereoGamma (y : Fin 2 → ℝ) (k i j : Fin 2) : ℝ :=
  ![![![-2 * y 0 / stereoS y, -2 * y 1 / stereoS y],
     ![-2 * y 1 / stereoS y, 2 * y 0 / stereoS y]],
    ![![2 * y 1 / stereoS y, -2 * y 0 / stereoS y],
     ![-2 * y 0 / stereoS y, -2 * y 1 / stereoS y]]] k i j

set_option maxHeartbeats 4000000 in
theorem christoffel_stereo (y : Fin 2 → ℝ) (k i j : Fin 2) :
    christoffel gStereo gStereoInv y k i j = stereoGamma y k i j := by
  have hs := stereoS_ne_zero y
  have hs3 : stereoS y ^ 3 ≠ 0 := pow_ne_zero 3 hs
  have hf : stereoFactor y ≠ 0 := by
    unfold stereoFactor
    positivity
  fin_cases k <;> fin_cases i <;> fin_cases j <;>
    simp [christoffel, stereoGamma, gStereo, gStereoInv, Fin.sum_univ_two,
      stereoFactor_inv] <;>
    field_simp <;>
    ring

/-! ### `Ric = g` in the stereographic chart -/

/-! ### `Ric = g` in the stereographic chart

Stated componentwise.  `gStereo x 0 0 = gStereo x 1 1 = stereoFactor x` and the
off-diagonal entries are zero, so these four statements say exactly `Ric = g`. -/

private lemma stereo_prep (x : Fin 2 → ℝ) : stereoS x ^ 2 ≠ 0 :=
  pow_ne_zero 2 (stereoS_ne_zero x)

set_option maxHeartbeats 4000000 in
/-- **The round 2-sphere in the stereographic chart satisfies `Ric = g`.**

Same manifold, unrelated chart, no coordinate singularity, same machinery: an
independent instance of the coordinate computation returning the invariant
answer `Ric = (m-1) g` at `m = 2`. -/
theorem ricci_stereographic_00 (x : Fin 2 → ℝ) :
    ricci gStereo gStereoInv x 0 0 = stereoFactor x := by
  have hs := stereoS_ne_zero x
  have hs2 := stereo_prep x
  unfold ricci riemann
  simp only [christoffel_stereo]
  simp only [stereoGamma, Fin.sum_univ_two, Matrix.cons_val_zero,
    Matrix.cons_val_one]
  simp only [pderiv_cu_0, pderiv_cv_1]
  unfold stereoFactor stereoS
  field_simp
  ring

set_option maxHeartbeats 4000000 in
theorem ricci_stereographic_11 (x : Fin 2 → ℝ) :
    ricci gStereo gStereoInv x 1 1 = stereoFactor x := by
  have hs := stereoS_ne_zero x
  have hs2 := stereo_prep x
  unfold ricci riemann
  simp only [christoffel_stereo]
  simp only [stereoGamma, Fin.sum_univ_two, Matrix.cons_val_zero,
    Matrix.cons_val_one]
  simp only [pderiv_cu_0, pderiv_cv_1]
  unfold stereoFactor stereoS
  field_simp
  ring

set_option maxHeartbeats 4000000 in
theorem ricci_stereographic_01 (x : Fin 2 → ℝ) :
    ricci gStereo gStereoInv x 0 1 = 0 := by
  have hs := stereoS_ne_zero x
  have hs2 := stereo_prep x
  unfold ricci riemann
  simp only [christoffel_stereo]
  simp only [stereoGamma, Fin.sum_univ_two, Matrix.cons_val_zero,
    Matrix.cons_val_one]
  simp only [pderiv_cu_1, pderiv_cv_0]
  unfold stereoS
  field_simp
  ring

set_option maxHeartbeats 4000000 in
theorem ricci_stereographic_10 (x : Fin 2 → ℝ) :
    ricci gStereo gStereoInv x 1 0 = 0 := by
  have hs := stereoS_ne_zero x
  have hs2 := stereo_prep x
  unfold ricci riemann
  simp only [christoffel_stereo]
  simp only [stereoGamma, Fin.sum_univ_two, Matrix.cons_val_zero,
    Matrix.cons_val_one]
  simp only [pderiv_cu_1, pderiv_cv_0]
  unfold stereoS
  field_simp
  ring

end Stereographic

end BryantVerification
