# Heat kernel, L²- operator and freezing coefficients in time

As of 8 November 2026, there were 13 new modules, 53 theorems and 11 definitions. The full interior W₆²˒¹- estimate, compactness of the normalized fields and geometric improvement across scales were open at that stage.

## Representation of the heat operator

Let f be a smooth compactly supported real function on ℝ×V and V a finite-dimensional real Euclidean space. For the Gaussian Hessian Kᵥ,𝓌(t,x)=heatD2(t,v,w,x) the proof gives

\[
 T_{v,w}f(z)=\int_{\mathbb R\times V}
 K_{v,w}(z_t-s,z_x-y)f(s,y)\,d(s,y)
 \quad\text{almost everywhere outside }\operatorname{tsupp}f.
\]

Here, T is a previously constructed `heatHessL2`. It is applied to the current complex embedding f in L² on `WithLp 2 (ℝ × V)`. For each point outside the carrier, the right-hand side of **absolute integrability** has been proven. The transition between the measure of the product and the volume of the Hilbert product is clearly defined. This is the core for which the Hörmander condition has been proven earlier.

The class of sources in this theorem consists of smoothly supported smooth real functions. The transfer of representation to all L²-sources that are also smoothly supported has not yet been claimed here.

The proof derives the representation by first convolving the exponentially decaying heat kernel with two spatial derivatives of a Schwartz source. It proves membership in L², gives the exact Fourier formula and obtains a bound uniform in δ>0:

\[
 \|T_{\delta,v,w}f\|_2\le |v|\,|w|\,\|f\|_2.
\]

The multiplier at δ=0 is exactly equal to the multiplier at `heatHessL2`. Its asymptotic convergence is also proven for zero spatial frequency. The actual knots converge to `heatHessL2` and **strongly in L²**.

Two integrations by parts transfer the derivatives from the source to the Gaussian kernel. Compact support of the derivatives gives an integrable majorant in time. Positivity and unit mass of the heat kernel allow removal of exponential damping pointwise. Combining this limit with L²- convergence proves equality with **Iterative causal integral** almost everywhere globally. Off the support, the proof also establishes absolute integrability and the hypotheses of Fubini's theorem, giving the joint integral above.

The global iterative representation captures the selected operator, including its local normalization. However, simply knowing the core of this structure without considering its diagonals would not be sufficient. It is still necessary to identify the operator’s evaluation with respect to the derivatives of the local geometric structure PDE.

## Time control from the geometric equation

This metric Gᵣ(t)=r⁻¹Φᵣₜ*g is essentially a parabolic scaling of the existing solution. From its equation, the following can be derived:

\[
 \partial_tG_r=-2\operatorname{Ric}(G_r),\qquad
 \partial_t a^{ij}=2\sum_{k,l}a^{ik}a^{jl}\operatorname{Ric}_{kl},
 \quad a=G_r^{-1}.
\]

The components are taken within a fixed spatial coordinate frame. It has been proven that for |aⁱʲ|≤L and |Ricᵢⱼ|≤K, there exists a common convex temporal interval.

\[
 |a^{ij}(t)-a^{ij}(s)|\le18L^2K\,|t-s|.
\]

It is not assumed that there exists a arbitrary temporal continuity module for the family of metrics. It is derived from the current flow equation and the given C⁰- boundaries of the components.

A separate general lemma leads to the conclusion that the oscillation Lₓρ+Lₜρ² on the parabolic cylinder is confined within the boundaries of spatial and temporal derivatives. It has been proven that there exists a clear, unique radius.

\[
 \rho=\frac1{4(C+1)(L_x+L_t+1)},\qquad
 0<\rho\le1,\qquad C(L_x\rho+L_t\rho^2)<\tfrac12.
\]

This numerical lemma is not yet a L⁶- evaluation. The operator constant C itself must be obtained in the subsequent steps. Additionally, it remains necessary to formally derive all the general coordinate boundaries from the C²- data metrics, and to align the fixed maps accordingly. For the general family with only spatial control, freezing time is still not justified. In this geometric path, the Ricci flow equation is used.

## Next steps in Lean

The items 1–2 are now closed by the blocks [weak type](PARABOLIC_WEAK_TYPE.md), [L¹∩L²](WEAK_L1_L2.md), and [adjoints /L⁶](HEAT_LSIX.md). The item 3–5 remains open.

1. Continue to represent the sources of the desired class L¹∩L²-. Also, construct the Kaldor-Zigmundson decomposition, resulting in a weak type (1,1).
2. Prove T*=JTJ with only time-based reflections. Transfer the low rating to T*. Interpolate up to L⁶ᐟ⁵. Apply the duality principle for L⁶.
3. Identify T((∂ₜ−Δ)φ) with D²φ for compact, smooth functions, including the zero-frequency Fourier coefficient. Transfer the estimate of the ordinary heat operator to a constant, positive-definite main matrix through a linear coordinate transformation.
4. Perform the freezing of the coefficients, the absorption of the matrix lower-order terms, and the localization of the actual vector system. This will result in a overall W₆²˒¹- evaluation.
5. Apply it to the currently standardized fields. Extract the limits, transfer them to PDE, and obtain the axial identity. Then, align the scales and use the proven transfer method for entire levels.

The interpolation between the weak (1,1) and strong L² values directly yields only values between 1 and 2. To transition to p=6, a specified conjunction and duality are required. No new analytical certificates are added to the single-input system. The old certificates remain as historical records.

## Source files

- `SolitonMetricTime`, `ParabolicFreezing`: true temporal evolution and fluctuations of the coefficients.
- `SchwartzConvolutionL2`, `DampedHeatHessian`, `L2Dominated`, `HeatHessianDampingLimit`: real envelopes, Fourier formulas, and a strong L²- bound.
- `HeatSourceSchwartz`, `DampedHessianKernel`, `CompactHeatEnvelope`, `HeatPotentialDamping`, `HeatHessianRealization`: Sources, integration by parts, and removal of damping effects.
- `HessianKernelIntegrability`, `HeatHessianOffDiagonal`: Absolute integrability and representation outside the medium of the carrier.

Module verification is complete: 13 New modules, the “umbrella” module, and eight native modules were assembled without any warnings; 396 Parent modules were checked and reused. Five mathematical mutations were rejected. The official kernel repeated the declarations from 140757 and incorporated the self-declarations of all 409 modules from 4317; only `Quot.sound`, `Classical.choice`, and `propext` were exempt from containing any unsafe, partial, or prohibited model dependencies. This is an incremental verification process. On gpu2, 49 symbolic checks were performed, along with three negative tests; the resulting matrix curves represent algebraic models, rather than geometrically constructed flows. [Verification record](../ci/R24_HEAT_KERNEL_BRIDGE.json) remains in an open status regarding the completion of its internal W₆²˒¹- evaluation process.
