# R24. Weak type on the whole of L¹∩L²

`heatHessianL2_weak_one_one_L1_L2` concerns the operator `heatHessL2 v w` on `WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))`. For a complex source f with `Integrable f volume` and `MemLp f 2 volume`, the proof gives, under λ>0,

\[
 |\{z:\|T_{v,w}f(z)\|>\lambda\}|
 \le 4C(v,w)\|f\|_1/\lambda,
\qquad
 C(v,w)=4096+128(\|v\|\|w\|)^2+4H(v,w).
\]

The left-hand side uses the L²- equivalence class of the source. No smoothness, compact support or separate approximation certificate is required. The constant is the same as for the complex test functions in C∞ compact.

## Simultaneous approximation

`exists_joint_L1_L2_sequence` constructs a sequence of smooth, compact complex functions fₙ. For this sequence,

\[
 \int|f-f_n|\longrightarrow0,
 \qquad [f_n]_{L^2}\longrightarrow[f]_{L^2}.
\]

The theorem holds for a finite-dimensional real space, with chosen linear coordinates and any metric that is finite on compact subsets. A global finiteness of the metric is not assumed.

1. The truncation of the current source into growing closed coordinate blocks converges in both norms under the dominant convergence condition.
2. Every truncation is approximated by a smooth, compact function in L², through the fixed point `MemLp.exist_eLpNorm_sub_le`.
3. The overall smooth trimming is equal to one unit on the original block, and it is bounded between zero and one. Multiplying by this value does not increase the L²- error; instead, it shifts the difference into a fixed, compact storage location K.
4. The Cauchy-Schwarz inequality gives \(\|h\|_1\le\|1_K\|_2\|h\|_2\). The tolerance L²- for the approximation is chosen taking this finite factor into account. Therefore, the same approximation has the required error in both norms.

## Transferring the weak-type estimate

`weak_one_one_closed_L2` uses the comparison of distributions when s<λ is used.

\[
 |\{\|F\|>\lambda\}|
 \le |\{\|F_n\|>s\}|
       +\|F-F_n\|_2^2/(\lambda-s)^2.
\]

First, n→∞ with a fixed s. Then, s↑λ. The continuity of the current operator L²- and the combined approximation ensure that the evaluation is carried out without losing the constant. This approach does not require choosing the tangent representations for L², and it is possible to extract the convergent subsequence almost everywhere.

New modules: `FiniteSupportL2L1`, `RectangularExhaustion`, `CompactL1L2Approximation`, `BoxSourceTruncation`, `JointL1L2Density`, `WeakTypeL2Closure`, `HeatHessianWeakL1L2`.

## Reproducing the calculation

`verify_correctors.py` no longer creates references to artifacts `NATIVE_NEW`, including `.olean.private`, `.olean.server`, and all other related files. These artifacts are recreated only in the new test directory. The adjacent modules and sub-modules remain accessible. The input artifacts are stored at SHA-256, and are checked after execution. The parent cache is not overwritten.

The regression test covers all eight modules and their associated artifacts. It also checks for exceptions in the new catalog, as well as the preservation of the original cache. The native execution of this step also utilizes the cache, where all eight target modules are already compiled.

## Order of the remaining steps

Points 1–2 are located below points [proved in the next operator estimate](HEAT_LSIX.md). The receipt of this document preserves the historical record of the stage L¹∩L².

1. Prove the correspondence between \(T^*=JTJ\) and \(Jf(t,x)=f(-t,x)\). Also, transfer the weak evaluation to the corresponding operator.
2. Interpolation up to L⁶ᐟ⁵ and dualism up to L⁶.
3. Identification of \(T((\partial_t-\Delta)\phi)=D^2\phi\), including the zero frequency, and the transfer of the constant positive definite main matrix to the identity matrix.
4. Localization, the coefficients’ boundaries of this system, and absorption.
5. Separately, the geometric L⁶-adapter needs to be created: represent the actual normalized sources in general spatial-temporal maps, check the measurability, compare the norms and measures, and apply the general transition C⁰→L⁶. Currently, the geometric C⁰- evaluations and the overall Lᵖ result have been proven separately. The unified adapter is still under development.

At this date the interior W₆²˒¹- estimate, compactness of the normalized fields, axial invariance, geometric improvement and the full R24 theorem remained open.

## Verification

Seven new modules, along with eight existing native modules, were assembled without any prior warnings; the 438 parent modules were verified and reused. Six proposed modifications were rejected. The input cache contained all eight native modules, and its contents remained unchanged after the testing process. The official kernel repeated the 141375 declarations from the closing of 4660 within the declarations of all 445 modules; only `Quot.sound`, `Classical.choice`, and `propext` were exempt from containing any unsafe, partial, or prohibited model dependencies. This was an incremental verification process. On gpu2, 13 symbolic tests and three additional checks were conducted; these involved scalar evaluation models, rather than replacements for density verification algorithms or PDE. [Verification record](../ci/R24_WEAK_L1_L2.json) serves as a historical record of this phase. The integration with L⁶ has been completed, while [next section](HEAT_LSIX.md) is still under development; localization and the unified geometric adaptation of the source code are still in progress.
