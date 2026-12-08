# The cylindrical PDE and the full vector estimate

`FullCylinderVectorEstimate.full_cylinder_vector_estimate` proves an estimate on the exact shrinking cylinder `G(t)=2(1−t)g_S²+dz²`. The field has the form `V(t,y,z)=(W(t,y),u(t,y))` and is independent of the axial variable z. The hypotheses are joint smoothness on the open interval `(0,1)`, the equation `∂t V=Δ_rough,G(t) V+RicSharp_G(t) V` and the bound `|V(s,x)|²_G(s)≤B` for `0<s≤1/2`. There is then a constant L depending only on the round sphere such that for `1/2≤t<1`,

`∃ c(t), ∀ x∈S²×ℝ, |V(t,x)−c(t)∂z|_G(t) ≤ L sqrt(B) sqrt(1−t)`.

The theorem assumes neither initial derivative estimates nor spectral evolution or agreement with the semigroup. Its solutions are required to be independent of z. For a limit of normalized fields on the original soliton, this independence still has to be proved.

## Mathematical argument

`CylinderVectorConnection`, `CylinderVectorLaplacian`, `CylinderScalarLaplacian`, and `CylinderVerticalConnection` output a complete splitting of the Levi-Civita connection. The corrections due to the derivatives of the reparameterization are preserved. `CylinderVectorSplit`, `ShrinkingCylinderOperator`, and `CylinderPDEComponents` add RicciSharp, the metric scale, and the equivalence to the actual component PDE.

`AngularTensorRealization` creates a smooth decrease in the index in the native tensor space L²-. It also results in a reverse increase in the index, and it is consistent with the rough Laplacian structure. `SphereVectorFamily` creates a smooth continuation from the compact time interval, which coincides with the original field locally in time. `AngularVectorCoefficients` differentiates the actual Riemann integral, and `c_i′=−(λ_i−1)c_i` is obtained directly from PDE.

`AngularClassicalSemigroup` treats these ODEs as integrating factors. It also utilizes the completeness of the native Hilbert basis to ensure that `W_flat(s)=exp(s−a) heat(s−a) W_flat(a)` is equal to L². There are no divisions by `λ_i−1`. For `λ_i=1`, the coefficients remain unchanged. `AngularInteriorSmoothing` provides a pointwise estimate after any positive waiting time, including all zero modes.

`CylinderLogTime` performs the actual time transition between `σ(t)=−log((4/3)(1−t))/2` and `t(s)=1−(3/4)exp(−2s)`. At `t≥1/2`, `σ(t)>1/8` is proven. `CylinderTangentialEstimate` brings the boundary of the initial L²- norm out of the early cylindrical norm, and provides a uniform approximation on the spherical surface. The axial oscillation is obtained from the complete PDE, through the previously proven scalar internal evaluation. The physical factor `sqrt(2(1−t))` gives the final vector velocity. If C is a proven constant for the smoothing process after time 1/8, then `K=C² Vol(S²)` and `L=sqrt(2K+9π²)` can be taken. The norms and volumes here are determined using the current spherical metric and its Riemann measure.

## Verification and scope

Run `geometry/ci/verify_cylinder_vector.py` to reproduce the check. It builds 15 new modules and the umbrella module from scratch, builds the two specified pinned native modules in a separate directory and replays the closure of types and proofs for all 379 modules with the official kernel. The 364 parent objects are checked against the sources and object bytes and then reused. `ci/R24_CYLINDER_VECTOR.json` identifies the incremental verification and its archive.

The verification process was successful: no unexpected errors occurred during the cold runs. Four mathematical mutations were rejected. The official kernel replicated the 139 221 declaration from the 3950 closure. Only `Quot.sound`, `Classical.choice`, and `propext` were violated. There were no unsafe/partially valid dependencies or model-dependent issues. The original configuration remains intact: 1278 assertions, 157/157 controls, and 91/91 basic checks. On gpu2, 16 new precise character checks were performed. These are model-based calculations, separate from the Lean proofs. All 32 tests of the infrastructure passed.

It reveals the compactness of true normed fields, the covariance of the operator when dealing with solitons, the axial invariance of the limit value, as well as the consistency of the scales and geometric improvements on the original integer levels. The global corrections, the existence of a compact vectorial Dirac problem, the rigidity of the tensor core, and the complete R24 theorem do not cover all aspects of this theory.
