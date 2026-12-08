# Coordinate PDE, geometric coefficients and the ancient time interval

Update of 10 November. [uniform W₆²˒¹- estimate for the original family](CGH_COMMON_WP21.md) discharges the coordinate and coefficient hypotheses of the earlier results.

Update. [CGH section](CGH_VECTORS.md) proves transport of the original fields, the source and PDE, and identifies the native and standard bases. At the time, assembling the local coefficient data on a common cylinder from bounds for gSeqExt and PDE on SourceDomain remained open. The earlier results and their original verification record are retained below.

28 modules of Lean have been added: 75 theorems and 30 definitions. For this actual normed field, the local real coordinate PDE has been proven to exist on the noncompact manifold. The main matrix is equal to the inverse of the metric matrix; the lower coefficients are expressed in terms of the actual connectivity and Ricci curvature. The geometric boundaries are defined by the package `HeatSystemCoefficients`, which has explicit common constants. PDE and its source are consistent for negative times.

This is not yet a definitive internal evaluation of the entire geometric sequence. In [next section](EUCLIDEAN_BOUNDS.md), the complex Euclidean adaptor has been proven, as well as the general C²/ time boundaries for the actual metrics. It has also been shown that the vector PDE can be transferred to the same maps as CGH.

## The local equation for the original fields

`EternalTimeEvolution` and `EternalVectorPDE` remove the previous restriction imposed by `t>0`. The variation formula is derived from the shift in the parameter of the smooth family. It is then proven to hold for all valid times of evolution.

\[
 \partial_t W=\operatorname{Heat}_{g_r(t)}W-Q.
\]

Here, W and Q are indeed `normalizedSolitonVector` and `normalizedSolitonSource`, respectively. The sign of Q is negative in the operator `partial_t - Heat`. No analytical conditions are applied to the soliton input.

`LocalConnectionCoordinates`, `LocalCovariantPartial`, and `LocalConnectionHessian` output the coordinate formulas for the first and second covariant derivatives in the current map, as well as the trivialization of the tangent stratification. Local coordinate fields are used; a global smoothness of the extended zero-repreter is not assumed. `LocalConnectionTrace` and `LocalHeatCoordinates` take the actual orthonormal basis and add the actual Ricci-endomorphism. None of these theorems requires `CompactSpace M` or a compactly supported field. The smoothness of the coefficients on the map areas is proven separately.

Let eᵢ be the standard coordinate vectors, Γᵢ=Γ(eᵢ), G — be the metric matrix in these coordinates, and R be the Ricci-endomorphism of coordinates. It has been proven.

\[
 \begin{split}
 a&=G^{-1},\\
 B^j&=2\sum_l a^{jl}\Gamma_l
       -\sum_{k,l}a^{kl}(\Gamma_k e_l)^j\,\mathrm{Id},\\
 Z_{ij}&=\partial_i\Gamma_j+\Gamma_i\Gamma_j
             -\Gamma(\Gamma_i e_j),\\
 C&=\sum_{i,j}a^{ij}Z_{ij}+R.
 \end{split}
\]

`LocalMetricInverse` proves the identity of a=G⁻¹ using a true orthonormal reference frame. Meanwhile, `LocalMetricPositivity` provides a positive determination for G. The standard coordinate system here is clearly separated from any arbitrary native `chartModelBasis`. `LocalZeroTrace` and `LocalCanonicalCoefficients` eliminate the dependence of the lower coefficients on the choice of the orthonormal reference frame.

Theorem `normalizedSoliton_canonical_coordinate_PDE` gives

\[
 \partial_t u=\sum_{i,j}a^{ij}\partial_i\partial_j u
               +\sum_j B^j\partial_j u+Cu-q
\]

For the actual coordinate representations of W and Q. The coordinate PDE is not its input hypothesis.

## Uniform coefficient bounds

Let’s assume that the values for λ,Λ>0 and H,D,S≥0 are the same on the working area.

\[
 \lambda I\le G\le\Lambda I,\quad
 \|\Gamma\|\le H,\quad
 \|(D\Gamma[v])w\|\le D\|v\|\|w\|,\quad \|R\|\le S.
\]

The norms Γ and R are indeed the actual operator norms on `Model 3`, along with its maximum norm. The derivative Γ is defined by a two-dimensional directed boundary. No new norms are introduced in the space of nested operators. The elipticity of G is expressed in terms of the quadratic form of the matrix in the Euclidean coordinate space.

`HeatInverseEllipticity`, `CanonicalCoefficientBounds` and `GeometricCoefficientBounds` prove

\[
 \Lambda^{-1}I\le a\le\lambda^{-1}I,\quad
 |a^{ij}|\le\lambda^{-1},\quad
 \|B^j\|\le15H/\lambda,\quad
 \|C\|\le9(D+2H^2)/\lambda+S.
\]

The same boundaries apply to every matrix element B and C. `geometricHeatSystemCoefficients` constructs an analytical package based on these geometric data, with a lower ellipticity of 1/Λ, a higher ellipticity of 1/λ, and specified lower boundaries. Measurability and small fluctuations remain standard conditions for the constructor. There are no analytical estimates for the inputs.

`InverseMetricOscillation` also proves

\[
 \max_{i,j}|G_1^{-1}-G_0^{-1}|_{ij}
 \le9\lambda^{-2}\max_{i,j}|G_1-G_0|_{ij}
\]

Under the general metric boundaries, it is possible to derive some fluctuations in the main matrix from the C⁰- control of the metric itself. These theorems provide general constants under general geometric conditions. However, the uniformity of the data for a specific, complete sequence still needs to be determined.

## A common time for PDE, the metric and the source

`normalizedSoliton_shifted_coordinate_PDE` demonstrates the equation at time τ+s. `shiftedChartSource_Lsix`. It uses exactly the same time, normalized metric, and initial flow point `flow.phi (r*(τ+s))` in the source. With the previous geometric estimates of the source, a speed r⁻¹ᐟ³² is obtained, where the constant does not depend on τ.

For τ=−1, theorem `ancient_cylinder_time_mem` gives

\[
 z\in Q_R,\quad 0\le R\le1
 \quad\Longrightarrow\quad -2<-1+z_t<0.
\]

Thus the centered cylinder used in the analysis lies in the ancient time interval of cylindrical convergence. For smoothness on a slightly larger cylinder, also choose an outer radius s≤1, for example R=1/2 and s=3/4. This step uses no positive physical times.

## What remains to apply the estimate to a sequence

In [next section](EUCLIDEAN_BOUNDS.md), a complete sequence of models has been constructed, with a maximum norm defined in Euclidean coordinates and complex components. The actual derivatives have been transferred from PDE to rawHeatSystemOperator. From the original solitary data, the general C²- boundaries of metrics, C¹ connectivity, C⁰ Ricci and inverse metrics, as well as the time boundaries for the compact windows of this normalized sequence, have also been obtained.

Remaining steps

1. Move the current fields, the source, and the vector PDE to the same maps as CGH.
2. Align the native chartModelBasis with the standard analytical basis. Determine the overall frame boundaries and the entire coefficient package.
3. Substitute the data and the source into the local W₆²˒¹- evaluation in one window. Then, demonstrate the parabolic embedding, compactness, the maximum PDE, axial invariance, and geometric improvements with respect to scale.

The natural chartGram_jets_uniform_of_metric_convergence and theorem uniform_spatial_jets_chartChristoffel_of_gram / chartRicci_of_gram statements are now included in the proofs CommonCoefficientConvergence and NormalizedCommonBounds. This closes the boundaries of the metrics in the current maps. The vector transfer and the alignment of bases remain a separate issue.

This stage leaves open uniform C∞- convergence of the fields and global convergence of the level-set metrics to the round metric. Global correctors, tensor kernel rigidity and the full R24 theorem were also open at the time.

## Verification

The new modules, 28, are neatly organized. The umbrella module and eight native modules that are fixed in place are not marked with any warnings. The 524 parent objects have been reused. Twelve mathematical mutations have been rejected. All eight native modules were present in the input cache, and nothing has changed there. The official kernel has repeated 143247 declarations from the 6428 statements of all 552 modules. Only `Quot.sound`, `Classical.choice`, and `propext` are present. There are no unsafe, partial, generated numerical, or prohibited model dependencies. This is an incremental verification process, not a clean build of the entire stage. On gpu2, 29 exact character checks and seven controls were performed. These checks verify the models, and they do not replace the evidence from Lean. A fresh audit of the legacy system: 1278 assertions about axioms, 157 negative controls, and 91 basic checks. [Verification record](../ci/R24_GEOMETRIC_COORDINATES.json) determines the boundaries of the previous stage: the complex adapter and the overall data metrics were opened up. Their subsequent verification is described in [later argument](EUCLIDEAN_BOUNDS.md). The old documentation remains unchanged.
