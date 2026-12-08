# Uniform constants and a local vector estimate

Update of 10 November. [uniform W₆²˒¹- estimate for the original family](CGH_COMMON_WP21.md) discharges the coordinate and coefficient hypotheses of the earlier results.

Update. [CGH section](CGH_VECTORS.md) proves transport of the original fields, the source and PDE, and identifies the native and standard bases. At the time, assembling the local coefficient data on a common cylinder from bounds for gSeqExt and PDE on SourceDomain remained open. The earlier results and their original verification record are retained below.

Update 9 November: [next section](EUCLIDEAN_BOUNDS.md) demonstrates that the complex Euclidean adapter is indeed the current PDE. The overall C²/ time boundaries of this sequence of metrics are also confirmed. The remaining step requires moving the field and its source to the same charts as CGH, as well as coordinating the bases.

In 2026 November 9, 26 modules of the Lean framework were added. It was demonstrated that a universal constant could be established through the ellipticity of certain structures, as well as by incorporating mixing components into the lower matrix elements and conducting internal W₆²˒¹- evaluations of the local smooth systems defined by the C⁰- boundaries. These methods have practical applications in current normalized geometric fields with explicitly defined coordinate hypotheses. In [next section](GEOMETRIC_COORDINATES.md), the real coordinate system PDE on non-compact solitons was established, along with the actual coefficients and their boundaries in terms of geometric norms. The complex adaptation mechanism and the general boundaries of the metrics were also proven in the aforementioned updates. However, the compactness of these fields and their full compliance with the R24 criteria have not yet been formally proven.

## A constant in terms of ellipticity

For an orthonormal basis b, the matrix A acts as a true linear mapping Matrix.toLin. The conditions HeatEllipticLower and HeatEllipticUpper imply that λ‖x‖²≤⟨x,Ax⟩≤Λ‖x‖² holds true. With A>0, B=√A is constructed, and ‖Bx‖²=⟨x,Ax⟩ is proven. Therefore, ‖B⁻¹bᵢ‖²≤λ⁻¹ and ‖B⁻¹bᵢ‖‖B⁻¹bⱼ‖≤λ⁻¹ also hold true.

Let H be the established Hörmander constant for the heat kernel. Then — heatMatrixConstant_uniform gives C_A≤C_λ, where

\[
 C_\lambda=9(196608+6150\lambda^{-2}+192H\lambda^{-1})^{5/6}.
\]

The constant does not depend on A or the base. From the symmetry and the two boundaries of the quadratic form, |Aⁱʲ|≤Λ is derived separately. For the general boundaries of spatial and temporal derivatives, Lₓ, Lₜ, the constructor heatSystemCoefficientsOfDerivativeBounds determines the overall radius ρ=[4(C_λ+1)(Lₓ+Lₜ+1)]⁻¹. The degree of fluctuation is derived from the actual derivatives; there is no need to specify an analytical estimate separately.

## The full local system

The current equation involves three complex components.

\[
 \partial_t u_k-a^{ij}\partial_i\partial_j u_k
       -(B^i)_{kl}\partial_i u_l-C_{kl}u_l=q_k.
\]

Matrices Bⁱ and C can mix together their components. Their coefficients are measurable.
|Bⁱₖₗ|≤K_B and |Cₖₗ|≤K_C is only needed on the outer cylinder. The evaluation has been confirmed.
The lower members ≤3K_BG+3K_CF, where F,G,H₂ — is the sum of the norms of L⁶- components of the function’s first and second spatial derivatives. T is the sum of the norms of the actual time derivatives. The norms are bounded by the specified cylinder.

Under 0≤r<R≤1, δ=R−r, C_λ·osc≤1/2 the proof gives

\[
 \delta^2(T_r+H_{2,r})+\delta G_r+F_r
 \le C(\lambda,\Lambda,K_B,K_C)(F_R+\delta^2 Q_R).
\]

It’s a positive constant, and it’s given in a explicit formula. Theorem boundConstant_eq_of_bounds proves that this constant coincides for any two sets of coefficients that share the same four boundaries. Neither the frozen matrix, nor the chosen basis, nor the radius, nor the solution itself enters into this equality.

First, the result is obtained for the Schwarzschild functions. Then, from any function that is smooth on a slightly larger cylinder, a compact and smooth continuation is constructed. On the working cylinder, this continuation retains the values of the true derivatives of Fresche and PDE. local_smooth_memLp. This proves the true applicability of the function and its derivatives to the space L⁶. The evaluation does not use the agreement lpNorm=0 for the non-integrable function.

local_vector_Wsix_from_czero combines this estimate with finiteness of the cylinder volumes. It suffices to bound the function and source in C⁰-. No derivatives of the source are required. The common volume factor comes from Q₁.

## The original geometric fields

normalizedChartVector and normalizedChartSource are determined by applying linear projections to the current normalizedSolitonVector and normalizedSolitonSource in the overall spatial-temporal map. The smoothness of their components is derived from the smoothness of the current flow, the maps, and the projections. In the case of geometric attenuation of the source and the overall projection boundaries, the properties of L⁶ are obtained, and the norm is attenuated at a rate of r⁻¹ᐟ³². Here, the geometric functions themselves are used as parameters, rather than the predetermined sequence of elements L⁶.

normalizedChartVector_interior_Wsix applies a proven evaluation to these fields and sources. Its explicit geometric inputs are:

- General coefficient data, and the identification of the actual PDE with its coordinate operator.
- Smooth maps and smooth linear projections.
- The overall projection boundary relative to the metric, the amplitude of the field C⁰-, as well as the already utilized potential window and the estimation of the original source.

In the project agreement ∂ₜW = Heat(W) − Q, the coordinate PDE has a source at normalizedChartSource. The change in sign preserves the norm of L⁶-. This is clearly stated in the proof of its application.

In the formal result, the projections can be any smooth vector fields. To obtain the norms for the entire field in coordinates, it is necessary to choose a local frame with common opposite boundaries. The common boundaries of the metrics for convergence and the complex adaptor have now been proven. Choosing a consistent frame and transferring the fields to the same map CGH remains part of the substitution process.

## Remaining proof obligation

The native rawTensorConnLap_chartα_raw_eq_T₀_linear_formula has been verified against a fixed reference source and the Lean type. It requires CompactSpace M. Direct application to the original non-compact soliton is not allowed. In [later argument](GEOMETRIC_COORDINATES.md), the local variant is proven without compactness. The actual evolution extends to all valid times; the coordinate PDE has clear upper and lower limits. The shift t=−1+s moves the cylinder with a radius not exceeding one unit to (−2,0), where ancient geometric convergence is available. The source uses the same shift. Transfer to positive times is not required.

In [next section](EUCLIDEAN_BOUNDS.md), it has been demonstrated that the physical model of the map is replaced by a complex Euclidean model in rawHeatSystemOperator. Additionally, the general C²/ time boundaries of the current metrics are also established. It has also been shown that the vector model in PDE can be transferred to the same models in CGH. Furthermore, the native basis is aligned with the standard analytical coefficient package.

After this substitution, the required parabolic embedding, continuity across scales, compactness of the actual fields, the extreme value of PDE, axisymmetry, and geometric improvements in scale are still preserved. No new analytical certificates have been added to the solitary input.

## Reproduction

The incremental Linux check uses the archived sources and objects of the accepted 498-module parent, Lean 4.33.1 and the pinned packages from geometry/lake-manifest.json:

```sh
python3 geometry/ci/verify_vector_interior.py \
  --runtime /path/to/lean-4.33.1-linux \
  --parent /path/to/accepted-parent/geometry \
  --parent-lib /path/to/accepted-parent/lib/lean \
  --packages /path/to/pinned/packages \
  --output /path/to/new-checkpoint
```

The output catalog should not exist before it is run. In this catalog, CHECKS.json, INPUTS.json, PROOF_AUDIT.json and RECEIPT.json are created. The script checks the sources and objects of the parent module, collects new modules and overall imports, rejects mathematical mutations, and repeats the complete self-looping of the kernel. The original cache remains unchanged. For the eight native modules that are recreated from the new catalog, all input artifacts, including associated files, are removed. This works even when the cache of the parent module is completely filled.

scripts/build_workspace.py --project geometry --fetch-cache is used for fully compiling one’s own source code, without using the standard parent source code. It is a separate process. The report from this step records the incremental progress made during the compilation process.

## Declarations used in the audit

| Step | Declaration in BryantVerification.ParabolicLp |
|---|---|
| A common constant due to the lower ellipticity | heatMatrixConstant_uniform |
| Lower matrices that mix the components together | heatSystemSource_bound |
| Full interior estimate for the system | HeatSystemCoefficients.interior_Wsix |
| Local smooth functions and true derivatives | local_vector_interior_Wsix |
| Estimate from C⁰- bounds | local_vector_Wsix_from_czero |
| Consistency of constants at common boundaries | HeatSystemCoefficients.boundConstant_eq_of_bounds |
| The total radius of the actual derivatives coefficients | heatSystemCoefficientsOfDerivativeBounds |
| This is a real geometric source, and its attenuation | normalizedChartSource_Lsix, normalizedChartSource_Lsix_vanishes |
| Conditional application to this field | normalizedChartVector_interior_Wsix |

In every row the estimates concern the functions and derivatives defined in the code. The final theorem assumes the coordinate identity PDE explicitly. Deriving it from the soliton equation alone is a separate step.

## Verification

26 new modules were cold-built, along with the umbrella module and eight native modules, all without any prior warnings; 498 existing parent objects were reused. Eleven mathematical mutations were rejected. All eight native modules were present in the input cache, which remained unchanged. The official kernel repeated 142636 the declarations from the closure of 5825 for all 524 modules. Only `Quot.sound`, `Classical.choice`, `propext` were involved; no unsafe, partial, generated numerical values, or prohibited model dependencies were detected. This was an incremental check, not a cold-build of the entire process. On gpu2, 25 precise symbolic checks and seven additional verifications were performed; these tests examined the models but did not replace the Lean proofs. A fresh legacy audit included 1278 assertions regarding axioms, 157 negative controls, and 91 basic verifications. [Verification record](../ci/R24_VECTOR_INTERIOR.json) ensured a complete local vector evaluation and verified the open geometric relationships in R24.
