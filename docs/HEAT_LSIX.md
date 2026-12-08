# Adjoints, interpolation and duality for the heat operator

As of 9 November 2026, Lean proved the adjoint identity for the heat Hessian, interpolation at 1<p<2 and a strong L⁶- bound. It constructs bounded complex-linear operators on all of L⁶ and L⁶ᐟ⁵, and an extension of the adjoint to L⁶ᐟ⁵. They agree with the original L²- operators on every source in the corresponding intersection L²∩Lᵖ, without smoothness or compact-support assumptions.

## The adjoint identity

Space is a real `WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))` with its own measure. What changes is only time:

\[
 Jf(t,x)=f(-t,x),\qquad J^2=I,\qquad T^*=JTJ.
\]

`OrthogonalFourierLp` extends the orthogonal change-of-variables identity from Schwartz functions to the L²- Fourier transform by density and continuity. `TimeReflectionLp` constructs reflection as an involutive isometry on Lᵖ. `HeatHessianAdjoint` proves the adjoint symbol identity, the integral pairing identity and equality of the Hilbert-space operators, including at zero frequency. `HeatHessianAdjointWeak` transfers weak type (1,1) to T* on all of L¹∩L² under the existing analytic hypotheses.

## Interpolation with an explicit constant

Let’s assume that the weak estimate of T has a constant A, and ‖T‖₂≤B. Breaking down the source into values above and below t gives

\[
 |\{|Tf|>t\}|\le \frac{2A}{t}\int_{|f|>t}|f|
                  +\frac{4B^2}{t^2}\int_{|f|\le t}|f|^2.
\]

Most of the integrals can be integrated directly from f∈L² at t>0. Therefore, a low estimate is given for this actual truncated source, which may not be smooth. The formula for the layer and Tonelli’s formula are given for 1<p<2.

\[
 \|Tf\|_p\le
 \left[p\left(\frac{2A}{p-1}+\frac{4B^2}{2-p}\right)\right]^{1/p}\|f\|_p.
\]

This is a proven general theorem `marcinkiewicz_interpolation`. It’s not a premise regarding the existence of an external theorem of interpolation. For our operator A=4C(v,w), B=‖v‖‖w‖, in the case of p=6/5, we obtain a single constant for T and T*.

\[
 K(v,w)=\left(48C(v,w)+6(\|v\|\|w\|)^2\right)^{5/6}.
\]

## Duality and extension

`SixDualTest` constructs the L²- test functions \(H_n=1_{\{|Tf|\le n\}}|Tf|^4Tf\). Their L⁶ᐟ⁵- norms and pairings are computed exactly. The adjoint identity, Hölder's inequality, the bound for T* on L⁶ᐟ⁵ and monotone convergence remove the truncation:

\[
 \|Tf\|_6\le K(v,w)\|f\|_6.
\]

`LpLtwoDomain` defines all intersections with L²∩Lᵖ as linear subspaces Lᵖ. Its density is derived from the Schwarzschild functions. `LpLtwoExtension` continues the operation from this subspace. Therefore, the consistency is maintained for each original source L²∩Lᵖ-. In `HeatHessianLpOperators`, `heatHessianLsixOperator`, `heatHessianLsixFifthsOperator`, and `heatHessianAdjointLsixFifthsOperator` are constructed with norms ≤K(v,w).

## Remaining proof obligations

In [next section](HEAT_LOCALIZATION.md), the identification of \(T_{v,w}((\partial_t-\Delta)\phi)=D_vD_w\phi\), the transfer of the constant positive-definite matrix, and the localization of the main part with the absorption of fluctuations in the coefficients have been demonstrated. The evaluation preserves the external gradient term. A complete internal W₆²˒¹- evaluation requires its interpolation and absorption, as well as the absorption of the common constants and lower-order terms of the system.

A single geometric L⁶- formulation of the original sources in common space–time charts remained open. The geometric C⁰- estimates and the uniform C⁰→L⁶ step were proved separately. The operator result left compactness of the original fields, axial invariance of the limit, geometric improvement and the complete R24 proof open at the time.

## Verification

[A cold build was performed for 16 new modules, the “umbrella” module, and eight native modules without any warnings; 445 objects from the parent build were reused. Eight mathematical mutations were rejected. The input cache contained all eight native modules and remained unchanged after the build. The official kernel repeated the declarations in 141541 from the closing of 4802 for all 461 modules. Only `Quot.sound`, `Classical.choice`, `propext` were involved; no unsafe, partial, or prohibited model dependencies were detected. The verification was incremental, not a full cold build of the entire process. On gpu2, 16 precise symbolic checks and four additional tests were conducted; these were scalar models that did not replace the proofs for the operational theorem. [Verification record](../ci/R24_HEAT_LSIX.json) confirmed the completion of the processes related to conjugation, interpolation, and duality, as well as the open status of localization/R24.]
