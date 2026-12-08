# An analytic solution through the tip `ξ=0`

Module `BryantVerification/TipAnalytic.lean` constructs the exact local solution directly as a power series controlled by a majorant. The hypotheses of the usual Picard–Lindelöf theorem degenerate at the tip.

After substituting `h=1+ξu` and rescaling `u(ξ)=a q(aξ)`, the universal function `q` must satisfy

```text
2z(1+zq)q'' + (n+2)q' + 2zqq' - (n-1)q² - z²(q')² = 0,
q(0)=1.
```

## What Lean checks

For `3≤n≤6`, the coefficients of `cₖ` and `q(z)=Σcₖzᵏ` are defined recursively. The denominator of the step is equal to `(k+1)(2k+n+2)`, and it is strictly positive. The lemma is proven.

```text
|cₖ| ≤ 2·32ᵏ / ((k+1)(k+2)).
```

It gives a convergence radius of at least `1/32`. On the open interval `|z|<1/32`, Lean also checks:

- Absolute convergence of the series `q`, `q'`, `q''`;
- two termwise differentiations;
- The correctness of Cauchy products for `q²`, `qq'`, `qq''`, `(q')²`;
- The coincidence of the residual coefficients for each order with the recursive residual.
- The zero-residual universal control system.

After the scaling back is completed, it has been determined.

```text
u(ξ) = a q(aξ),
h(ξ) = 1 + ξu(ξ).
```

Theorem `exists_exact_analytic_tip_solution` gives functions `h`, `h₁`, `h₂`, and analytical properties `h` at zero. Initial jets

```text
h(0)=1,
h₁(0)=a,
h₂(0)=2(n-1)a²/(n+2),
```

Exact derivative relations and the original `familyResidual=0` at `|aξ|<1/32`. Theorem `tipAnalyticSolution_eq_taylor` separately states that the constructed function is equal to its complete Taylor series.

## Uniqueness of the local solution at the tip

Module `BryantVerification/TipUniqueness.lean` establishes the singular uniqueness of the maximum principle, rather than the Picard’s theorem. For the difference between two regular solutions, a linear equation arises.

```text
ξ C(ξ) q'(ξ) + D(ξ) q(ξ) + E(ξ) p(ξ) = 0,
p(0)=q(0)=0.
```

When `r>0` is sufficiently small, the continuity yields `C≥0`, `D≥4`, and `|E|·r<4`. The maximum value of `|q|` on `[0,r]` must be zero. Therefore, Lean proves that `regularTipSolution_eventuallyEq_of_classical`: any two right-hand classical `C²`-solutions of a regular ODE with the same `u(0)` coincide in some `[0,r]`. It is not necessary to prove the analytical properties of the competitor.

Theorem `tipAnalyticU_unique_among_classical` applies the result to a explicitly constructed Taylor solution. Thus, it is the only solution that exists not only among power series, but also among all the classical local solutions that are specified. Theorem `tipAnalyticSolution_unique_among_classical` states the same result, but for the recovered `h=1+ξu` solution.

## Continuation from the tip

Module `BryantVerification/GlobalContinuation.lean` checks

- `C¹` and uniform Lipschitz control fields exist in each compact positive phase box, which is separated from `ξ=0` and `h=0`.
- The uniqueness of the continuation over the entire finite interval within the box.
- Automatic construction of a general compact positive box for any two existing positive classical trajectories in the finite interval.
- The global uniqueness of any two such continuations on `ξ≥0`, without any separate hypothesis `positiveBoxCover`;
- Determine the local exact trajectory through any given final state, with `ξ≠0` and `h≠0`.

Module `BryantVerification/EndpointContinuation.lean` now closes the following conditional step. If the exact trajectory remains within a single compact positive phase box during `(δ,T)`, then it is Lipschitz continuous, has a finite left limit at `T`, and the limit remains within the same box. It also satisfies the one-sided ODE-jet condition, and allows for local restarts. The uniqueness theorem proves that the restart coincides with the branch that belongs to `[T-ε,T]`. This is indeed a true endpoint-gluing lemma. However, its hypothesis applies specifically to the exact trajectory.

Module `BryantVerification/BryantFirstIntegral.lean` adds a precise first integral. Lean ensures that its derivative is equal to a rational multiplier `familyResidual`. Therefore, the integral remains constant at the precise solution. From the level `I=1`, conditions `n≥3`, `0<h≤1`, and `hξ≤0` lead to explicit estimates.

```text
h(ξ) ≥ 1/(ξ+2),
-(n-2)²/(2(n-1)) ≤ hξ(ξ) ≤ 0.
```

Also, the pointwise first-crossing identities for `hξ=0` and `h=1` are formalized. The limit of the singular first integral at the tip is equal to `I=1`, which is the normalized germ. After narrowing the interval of germs, a strict seed `0<h<1` and `hξ<0` is obtained.

`BryantVerification/FiniteHorizonExistence.lean` constructs a solution for a coordinatewise clipped domain on any given `[δ,T]`: the clipping operation is globally Lipschitz, the domain itself is globally Lipschitz and bounded, and Mathlib’s Picard–Lindelöf theorem ensures that the resulting trajectory aligns precisely with the first coordinate of `ξ=t`. `PhysicalInvariant.lean` now ensures that the solution does not exit the initial region: `0<h≤1`, `hξ≤0`, and `I=1` are preserved from the strict starting conditions, and strict boundary constraints prevent the solution from touching the edges of the clipping box. As a result, the clipping operation is effectively reversed, restoring the original ODE on each `[δ,T]`. `GlobalPhysicalContinuation.lean` verifies the compatibility of these solutions and combines their direct limits into a single, exact trajectory on `[δ,∞)`; this trajectory begins in the exact state of the analytic germ.

For this trajectory `BryantTailAsymptotics.lean`, without a tail term, it is proven that `h→0`, `ξhξ→0`, and `ξh→1` hold true. There is also a clear bound on the eventual remainder. `BryantTailPoincare.lean` provides the first two corrections, while the new module `BryantTailPoincareHigher.lean` provides the third correction.

```text
A = (5-n)/(n-2),
B = (5-n)(8-n)/(n-2)^2,
C = (5-n)(n^2-19n+86)/(n-2)^3
```

Lean demonstrates that there may be inequalities in the end.

```text
ξh = 1 + A/ξ + B/ξ^2 + C/ξ^3 + O(ξ^-4),
h  = 1/ξ + A/ξ^2 + B/ξ^3 + C/ξ^4 + O(ξ^-5).
```

In the same module `tailJetResidualCoefficient`, the coefficient of each finite order of the formal tail-residual is calculated. In `n≠2`, the theorem `tailJetResidualCoefficient_eq_zero_iff` proves that its truncation is equivalent to an explicit triangular step `tailCoefficientStep`. `satisfiesFormalTailRecurrence_iff_steps` collects these equivalences for all indices. Next, `formalTailRecurrence_closesJetDefects` converts this recursion into a precise finite-jet drift estimate. `bryantFirstIntegral_one_formalTailCoefficients_allOrders` proves both remainder bounds for each fixed `N`: `O(ξ^(-N-1))` for `ξh`, and `O(ξ^(-N-2))` for `h`. This is not a statement about the convergence of truncations at `N→∞`, nor does it imply the existence of a convergent infinite tail sequence.

## Scope

Radius `1/32` is a proved lower bound. The proof covers local `C²` uniqueness, first exit from the physical domain, one positive global trajectory, the first three explicit Poincaré corrections and a rigorous remainder bound at every fixed order. The radius `1/32` is suboptimal. Convergence of the formal tail series and a bound uniform in `N` were outside that result. The existence/tail theorem is independent of the imported MPFI atlas. Lean already checks the structural properties of the generated data and intended-domain `RowsCover` for 103 016 rows. At this stage `CSV.GZ → generated source`, the full centered-AD2 evaluator-level `RowsSound` and the populated numerical witnesses `BryantShadowingCertificate` remained external, so the exact trajectory had yet to be linked to the atlas.

For a clean offline execution, the source ZIP must be located next to the catalog `mathlib4` in the bundle. The scenario `run_verification.ps1` will automatically restore the missing `.lake/packages` as junctions to the cached Mathlib packages. There is no need to execute `lake update` or access GitHub.
