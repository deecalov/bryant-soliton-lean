# R24. A weak-type estimate for the heat operator

Lean proves a weak-type (1,1) estimate for `heatHessL2 v w` on smooth compactly supported complex sources in `WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))` with its volume measure. This is the operator previously defined by a Fourier multiplier and identified with the causal Hessian of the Gaussian kernel.

Let’s denote the proven constant by Hörmander as H(v,w). This includes the factor ‖v‖‖w‖.

\[
 C(v,w)=4096+128(\|v\|\|w\|)^2+4H(v,w).
\]

`heatHessianL2_weak_one_one_real` proves that for the tangible \(f\in C_c^\infty\), \(\lambda>0\):

\[
 |\{z:\|Tf(z)\|>\lambda\}|
 \le C(v,w)\|f\|_1/\lambda.
\]

`heatHessianL2_weak_one_one_complex` gives the same estimate with constant \(4C(v,w)\) for complex \(f\in C_c^\infty\). In both cases the left-hand side is the L²- operator acting on the equivalence class of the source. The proof supplies the Calderón–Zygmund decomposition and its estimates.

## Established steps

1. The products of explicit, smooth one-dimensional slices approach the indicators of rectangles in L². The representation of this operator through the kernel continues to hold for the constraints of a smooth, finite physical source on the rectangle. Outside the enclosed rectangle, absolute integrability is proven, and almost everywhere, the equality with respect to the operator holds.
2. For this part \(b_Q=1_Q(f-\operatorname{avg}_Q f)\), it has been proven that the mean value is zero. For \(\|b_Q\|_1\le2\int_Q|f|\), the Hörmander condition provides an estimate for the current \(Tb_Q\) in L¹, regardless of the extended block. The transition from open squares to semi-open cells is achieved through equality almost everywhere.
3. It is constructed to maintain a volume that corresponds to four coordinates. The first of these coordinates is time. The parabolic cell has a temporal width of r², spatial widths of r, and a volume of r⁵. The division of the temporal width into four parts is specified, while the rest is divided into two parts. The ratio of the volumes of the parent and child elements is equal to 32.
4. The final decomposition of the stop is constructed from a uniform continuity on a closed root block. The root block, which contains the entire carrier and has a mean value of \(|f|\), which is not greater than λ, is also constructed in the proof.
5. The following equality has been obtained: \(f=g+\sum_Q b_Q\) = L², \(\|g\|_2^2\le32\lambda\|f\|_1\), \(\sum_Q\lambda|Q|\le\|f\|_1\). This exceptional set is a finite union of specific blocks, with temporal semi-axes 4r² and spatial semi-axes 4r. Its size is no larger than \(4096\|f\|_1/\lambda\).
6. Beyond this set of proofs, there is a proven L¹-estimate for the sum of the “bad” parts in this case. The Chebychev inequalities for the “good” and “bad” parts complete the solidity of this approach. The complex case follows from a precise L²--composition into a real and an imaginary part, as well as from the complex linearity of the operator.

## Remaining steps for L⁶ and localization

[Next section](WEAK_L1_L2.md) continues to give a weak evaluation, with the same constant for all values from \(C_c^\infty\) to \(L^1\cap L^2\). A sequence of smooth, compact sources brings the original source closer to its desired value in both norms. L²- involves the continuity of the operator, and comparing distributions with separated thresholds brings the evaluation to a limit. The point 1 is lower than [proved in the next operator estimate](HEAT_LSIX.md). The points 2–4 remain open.

1. The combination with time reflection and interpolation of the weak (1,1) and strong (2,2) states, up to the strong (6/5,6/5) state. This process requires careful control over the truncation of the source signal. It is also necessary to demonstrate the appropriate evaluation of the combined operator. Finally, the duality leads to the evaluation of the original operator as L⁶-.
2. The identity \(T((\partial_t-\Delta)\phi)=D^2\phi\) applies to smooth, compact tests. This includes the behavior of the Fourier symbol at zero frequency, as well as the transformation of the constant, positive-definite main matrix to the identity matrix.
3. It is necessary to determine all the coefficient boundaries of this system in the general maps, as well as to freeze the coefficients, absorb them, and perform internal iteration. Only after that can we obtain an internal \(W_6^{2,1}\) estimate from the existing C⁰- boundaries.
4. The unified geometric L⁶-adapter is used for representing actual normalized sources in general spatial-temporal maps. Geometric C⁰- evaluations and the overall transition C⁰→L⁶ have been proven separately so far.

The compactness of these actual normalized fields, the axial invariance of the limit, and the geometric improvement with respect to scale remain open questions. The attenuation of the source R⁻¹ᐟ³² is not declared as a rate of convergence for the field. The full R24, global corrections, the rigidity of the tensor core, and the global classification at this stage are still open questions.

For the original image `497360c`, the first block is verified by `geometry/ci/verify_parabolic_weak_type.py`, with arguments `--runtime`, `--parent`, `--parent-lib`, `--packages`, and `--output`. It’s also necessary to have a stable Lean 4.33.1, a consistent image from previous 409 modules with the objects they contain, as well as stable dependencies and a new output catalog. The verification script compares the original sources and versions, preserves the original artifacts, collects new modules, and performs a re-loop of the own declarations in an empty environment of the official kernel.

## Checking the first set of results on C∞ compact

29 New modules, as well as eight native modules that were already established, were assembled without any prior warnings; 409 Parent modules were reviewed and reused. Six mathematical modifications were rejected. The official kernel reiterated the declarations from 141336 and incorporated the conclusions from 4621 regarding all 438 modules; only `Quot.sound`, `Classical.choice`, and `propext` were exempt from containing any unsafe, partial, or prohibited model dependencies. This was an incremental verification process. On gpu2, 26 symbolic checks were performed, along with three negative controls; these tests examined the algebraic models but did not replace the Lean proof process. [Verification record](../ci/R24_PARABOLIC_WEAK_TYPE.json) relates to that scenario where the extension to L¹∩L² was still unresolved; its subsequent proof is described in [separately](WEAK_L1_L2.md). The issue of localization remains unresolved, along with L⁶ [proved in the next section](HEAT_LSIX.md).
