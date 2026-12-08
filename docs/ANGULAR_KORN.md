# Angular Korn identity and smoothing, 7 November 2026

Nine new modules formalize the analysis on the unit round S². The hypotheses `SteadyNoncollapsed3` are unchanged. The 35 symbolic expression checks on gpu2 are separate. The following results have their own Lean proofs.

## Geometric identity

For a smooth tangent vector field W, set

`S₀(W) = (L_W g)/2 − (div W)g/2`,

`Z = ∇_W W − (div W)W`.

The Levi-Civita connection, trace of the covariant derivative and Ricci identity give

`div Z = tr((∇W)²) − (div W)² + Ric(W,W)`.

In dimension two this gives the pointwise identity

`|∇W♭|² − Ric(W,W) + div Z = 2|S₀(W)|²`.

For `B=−Δ_rough−Id` on the round S², the divergence theorem on a compact manifold without boundary and the Bochner formula give

`∫⟨BW,W⟩ = ∫(|∇W♭|²−|W|²) = 2∫|S₀(W)|² ≥ 0`.

Nonnegativity is a conclusion of the proof. Lean also verifies the musical isomorphisms and the agreement with the energy of the native `covGrad`. The eigenvalues of the connection Laplacian satisfy `lambda_conn ≥ 1`, and those of B satisfy `lambda_conn−1 ≥ 0`.

Principal theorems: `korn_flux_divergence`, `integral_conformal_korn`, `angular_operator_korn`, `covector_conformal_korn`, `angular_h1_coercivity`, `angular_connection_eigenvalue_ge_one`, `roundAngular_korn`.

## Semigroup and norms

The proof uses the native spectral scale `TensorHs g 0 1 a` of covectors. The squared norm uses the weight `(1+lambda_conn)^a`. The space of order zero is isometric to `TensorL2 0 1 g`.

`angularHeatHs` is `exp(t)` times the library heat semigroup of the connection Laplacian. Its coefficients are exactly

`exp(−(lambda_conn−1)t) * initial_coefficient`.

The proof gives contraction in each fixed Hᵃ norm, the semigroup law and, for `a≤b`, `0<δ≤1`, `t>δ`, the uniform estimate

`||exp(−tB)A||_Hᵇ ≤ exp(δ) sqrt(C_smooth(b−a)) δ^(−(b−a)/2) ||A||_Hᵃ`.

The constant does not depend on t. In particular, one δ=1/2 works for all `t≥1`. The result is obtained through a combination of smoothing over time δ and compression over the remaining time. A positive spectral gap is not assumed to exist.

Every coefficient with `lambda_conn=1` is preserved exactly. The semigroup fixes any field supported in this spectral subspace. The proof works in the full space, including the kernel, and leaves its dimension open. Six explicit null fields were checked separately by symbolic calculation on gpu2.

Principal theorems: `angularHeatHs_contraction`, `angularHeatHs_uniform_smoothing`, `angularHeatHs_fixes_kernel`, `roundAngular_uniform_smoothing`, `roundAngular_zero_mode_preserved`.

## The pointwise bound and its scope

Through the native embedding of H² into C⁰, it is proven that there exists a C, which is common to all `t≥1`, initial `U∈L²`, and actual smooth copvector tensors S.

`S = exp(t) * tensorHeatSemigroup(t) U` in L²,

satisfying `|S(x)|²≤C²||U||²_L²` at every point. These are `angularHeat_uniform_pointwise` and `roundAngular_uniform_pointwise`. Equality in L² specifies the heat evolution itself, from which the pointwise bound follows.

The semigroup is defined on the spectral spaces for arbitrary initial data. The pointwise theorem applies to smooth representatives of its output. Constructing a smooth representative for every L²- datum is outside this result. For a smooth cylindrical solution the remaining step at that stage was to identify it with this heat evolution.

## Remaining obligations

1. Derive the splitting of the vector equation on the shrinking cylinder and identify the tangential evolution with the angular semigroup after the logarithmic change of time. Lower the index using the fixed spherical metric.
2. Combine pointwise smoothing with the axial oscillation estimate and account for the factor `sqrt(2(1−t))` in the physical tangent norm.
3. Prove that the vector blow-down is compact, and that the axial invariance of the limit holds. The subsequent [whole-level results](WHOLE_LEVEL_TRANSFER.md) already leads to the conclusion that the entire level is captured by the selected boundaries, and that the transfer occurs under uniform convergence. But the convergence itself still needs to be obtained.
4. Obtain a geometric improvement `A_m` in terms of scale. Then, apply uniform corrections. The iteration of numerical recursion has been proven; its geometric premise is still open.

The compact structure of the vector Dirac space, the global corrections, the rigidity of the decreasing tensor core, and the original classification R24 remain open problems.

## Verification and record

45 New theorems; 10 Definitions and two abbreviations in nine modules. All nine modules and the umbrella structure are compiled in a cold manner using Lean. 4.33.1 `--trust=0` Without any warnings. 346 The accepted parent modules are checked against the source code and the byte values of the objects, and then reused. All four mathematical mutations are rejected: false strict spacing, incorrect operator shifts, destruction of the zero mode, and false zero edge boundaries.

The official kernel replayed 138 734 declarations in the closure of 3540 project declarations across all 355 modules. The only axioms were `Quot.sound`, `Classical.choice` and `propext`. No unsafe/partial- declarations were skipped and no forbidden model dependencies were present. This incremental run used the official kernel and built the new modules from scratch.

Fresh old contours: 1278 assertions, 157/157 controls, and 91/91 basic verifications. Windows: 32 infrastructure testing. On gpu2, 35 character-based verifications were performed again; they are saved with the annotation `model_only`. [Verification record](../ci/R24_ANGULAR_KORN.json) does not announce the closure of R24.

For the first transition into the fixed library, there already exists `leviCivita_productVectorField_apply`, the formulas for the connectivity of the cylinder, and `strongPair_toFun_eq_heatSemigroup_sub`. The last theorem requires that there be a true belonging to the temporal spaces H¹/L²-, and that the weak temporal derivative of the Laplacian is equal to zero. These conditions must be derived from the smooth cylindrical solution, after replacing the time and removing the factor `exp(t)`. As ready input certificates, they do not declare themselves.
