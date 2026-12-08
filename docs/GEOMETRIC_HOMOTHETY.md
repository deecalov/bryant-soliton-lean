# R11. Uniqueness of an ordinary rotational soliton up to homothety

## The R11 result

R11 completes the coefficient and geometric steps required for R7. Smooth even profiles give C∞- regularity in s=r² on [0,∞), together with two-sided representatives A∈C³, B∈C² and F∈C² sufficient for R7. A is positive throughout R, A(0)=1, A+sB=1; 2A′(0)=a″(0), B(0)=−A′(0). The coefficients and potential agree with the original normal-coordinate tensors. The geometric Ric+Hess f=0 transfers without any extra certificate.

`ordinary_rotational_solitons_unique` compares any two given manifolds in N=3–6 by a C∞- diffeomorphism H, H(tip₂)=tip₁, H* g₁=c² g₂, c>0, f₁∘H=f₂+const. The constant is f₁(tip₁)−f₂(tip₂). In every N≥3, the variant `ordinary_rotational_solitons_homothetic` requires a certified d of type BryantSolitonData N. The scale is free. Positive Ricci curvature in one unit direction at the tip selects the branch. The other assumptions are completeness, connectedness, a smooth Riemannian metric, the ordinary soliton equation, standard rotational isometries fixing the tip and an invariant potential. The proof derives the chart, regular coefficients, Gauss identity, rank, global signs and convexity.

The bilateral continuations with s<0 are necessary for the interface of derivatives. Their values are not classified. The distances between paths in coordinates are scaled according to R7. `IntrinsicSolitonHomothetic` formalizes the diffeomorphism, the original metric forms, and the potential. There isn’t a separate statement regarding `dist` on M here.

This stage passed the native integration check `.lake/r11-ordinary-homothety-20261102/R11_ACCEPTANCE.json`. Each historical verification record refers to its own snapshot. The check did not run the full Windows verification, replay the entire earlier umbrella module in the kernel or settle the independent family of MPFI obligations.

---

## Earlier stages and the questions open at the time

# R7. Uniqueness up to homothety

`UnscaledGeometricSoliton N` no longer requires the equality with `3*A1(0)=normalizedTipSlope N`. Instead, only the symbol `A1(0)<0` is required. The monotony of the radius of the sphere, the strict curvature, the lack of restrictions, and the additional regularity still result from the proven normalization and the previous weak interface. They no longer constitute fields of a new class.

The starting points are N≥3, the global radial decartograph, `g_ij(x)=A(|x|²)δ_ij+B(|x|²)x_i x_j`, the calibration process `A(s)+sB(s)=1`, `A(0)=1`, the positive value of A, the derivative coefficients and radial potential. Also, there’s the actual tensor `Ric+Hess F=0`. The negative sign of the angle is a prerequisite for choosing the Bryant branch. It doesn’t arise from any non-Euclidean properties. The statement that all complete solitons can be classified in any arbitrary manifold doesn’t imply anything about this situation.

## Normalization as a theorem

For c, set

```
q_c = 3*c.A1(0) < 0
a_c = sqrt(normalizedTipSlope N / q_c) > 0
D_a(x) = a • x
```

In any a>0, the new coefficients have the following form:

```
A_a(s) = A(a² s)        B_a(s) = a² B(a² s)
Fp_a(s) = Fp(a² s)
```

Their derivatives are scaled according to the chain rule. `rescale` retains the original regular data, calibration values, sign, and tensor equation. `normalization_scale` proves that `3*A1_a_c(0)=normalizedTipSlope N` holds true. Therefore, `normalize` constructs the same `RegularGeometricSoliton N` as before. For the already normalized object, `normalizationFactor=1` remains unchanged.

`CoordinateDilation` demonstrates the transformation of the Christoffel, Riemann, Ricci, and Hessian matrices themselves. No additional conditions regarding smoothness are imposed here. The universal lemmas `deriv` take into account its value being zero where the derivative does not exist. In the case of regular data used here, this is a common rule of thumb.

## Precise statement

`UnscaledGeometricSoliton.homothetic_model` compares with any certified `d : BryantSolitonData N` under the conditions of a=a_c.

```
D_a — a bijection of R^N
g_c(a x)(a v,a w) = a² * g_d(x)(v,w)
dist_c(a x,a y) = a * dist_d(x,y)
Fp_c(|a x|²) = Fp_d(|x|²) + Fp_c(0) - Fp_d(0)
```

The distance here is the original `cartPathInf`, the infimum of the lengths of all admissible C¹ paths with values in ENNReal. Its scaling follows from path lengths in both directions using the inverse `D_(1/a)`. The distance scales by a and the metric form by a².

`unscaledGeometricSoliton_unique` asserts this for any pair of c,e within one of the supported dimensions N=3,4,5,6. The witness of the homomorphism is equal to `a_c/a_e`, and the potential constant is `Fp_c(0)-Fp_e(0)`. The case `c.homothetic e d` applies to any N≥3 when there is a certified d in that dimension.

`exists_unscaledGeometricSoliton_tip` proves that for each t<0, there exists a permissible value of c with `3*c.A1(0)=t` in N=3–6. Therefore, the new structure allows for any possible negative slope, rather than indirectly encoding the old numerical equality. The values of the coefficients at s<0 are not compared with each other.

## Verification

The six new modules and the umbrella import passed native Linux Lean 4.34.0-rc1 with `--trust=0` via `gpu-ssh`. All 611 registry declarations passed the axiom audit, with only `propext`, `Classical.choice` and `Quot.sound`. The run checked 113/113 controls and 53/53 source modules. Of 27 Python tests, 23 passed and four were skipped under the environment conditions. `Main` also passed. Controls T107–T112 test the chain rule, coefficient B, distance scale, orientation of the normalization ratio, additive potential constant and arbitrary slope. Each module is checked unmodified before applying its mutations.

The results of this stage are stored in `.lake/r7-homothety-20261101/`. This is an integration check, with a precise connection to the proof inputs. It isn’t a new Windows full gate, nor is it a complete replay of all imports through `leanchecker --fresh`. The acceptance of the complete output is determined by individual verification records, with precise matching of inputs. Historical complete checks from R6 are not assigned to new sources.
