# Cylindrical estimate and transfer of the full vector bound to the soliton

8 November. [full vector estimate](FULL_CYLINDER_VECTOR.md) is proved on the exact shrinking cylinder for solutions independent of the axial variable. The proof identifies the evolution of the original PDE with the native semigroup and preserves the zero modes. At this date compactness of the fields on the original soliton, axial invariance of the limit and geometric improvement across scales remained open.

[extension to the original fields](NORMALIZED_FIELDS.md) derives the normalized parabolic PDE, the axial defect formula and the derivative of the generator. It proves strict contraction on the exact cylinder and transfers a uniform limiting estimate to the infimum of the deviation over an entire level set. Compactness of the fields and comparison of time with the potential were still needed.

## Scope of the verified result

`RoundSphereOscillation.lean` and `InteriorShrinkingHeat.lean` demonstrate oscillations on the actual single circular S². If η is smooth with respect to `(0,1) × S²`, then `η_t = Δ_S² η / (2(1−t))` and `η(s,x)² ≤ B` hold true for `0<s≤1/2`. In that case, at `1/2≤t<1`,

`|grad η|² ≤ 8B(1−t)`,

`|η(t,q)−η(t,p)| ≤ 3π sqrt(B) sqrt(1−t)`.

Therefore, a single spatial constant `c=η(t,p)` controls the entire domain at the same time. This constant can depend on t. There is no need for any smoothness conditions when t=0 is considered, nor is there any requirement for any initial constraints on the derivatives. The continuation from the compact time interval is constructed using smooth time constraints, and it coincides with the original function near each of its points. Larger circles give a multiplier π, including the antipodal endpoints.

The evaluation `O(sqrt(1−t))` is sufficient for the axial component of the cylindrical lemma. A more significant speed `O(1−t)` is not proven to be applicable here.

The two new modules and umbrella module built from scratch with `--trust=0` without warnings. The build checked 344 parent objects against their source and object bytes and rejected two mathematical mutations. The official kernel replayed 134 442 declarations in the closure of 3435 project declarations across all 346 modules. Only `Quot.sound`, `Classical.choice` and `propext` occur, with no unsafe or partial declarations or forbidden model dependencies. This incremental run was accompanied by a fresh numerical audit of 1278 statements, 157 controls and 91 baseline checks, and by 32 Windows tests and 13 subtests. [Verification record](../ci/R24_CYLINDER_OSCILLATION.json).

Lean proves the Korn identity, nonnegativity of B, uniform spectral smoothing that preserves the zero modes and the pointwise estimate for smooth heat evolutions. [Norms and scope](ANGULAR_KORN.md). The proof also identifies the original PDE with the semigroup and proves the full lemma for axially independent fields. Geometric improvement remained open under the original `SteadyNoncollapsed3` hypotheses. The target statement is [Brendle, Lemmas 5.1–5.3 and Appendix A](https://arxiv.org/pdf/1202.1264).

## Tangential component and zero modes

For `g(t)=2(1−t)g_S²+dz²`, the invariant along the axis of the field has the form `V=ξ+η∂z`. From the current vector equation, it can now be derived

`V_t = Δ_rough,g(t) V + Ric_g(t)(V)`

The equation `ξ_t=(Δ_rough,S² ξ+ξ)/(2(1−t))` and the processed equation η. The angular operator `B=−Δ_rough,S²−Id` has zero modes. In addition to rotations, these are the gradients of three linear coordinates on S². The positive margin throughout the field here is incorrect. For the desired estimation, there is no need to invert B.

The proven path to non-negativity B does not require a complete decomposition of Hodja. Let’s denote `A=∇W` and `S₀=(A+Aᵗ)/2−(tr A)Id/2`. In dimension two

`2|S₀|²=|A|²+tr(A²)−(tr A)²`.

For this field `Z=∇_W W−(div W)W`, the Ricci identity gives

`div Z=tr(A²)−(tr A)²+Ric(W,W)`.

Integration along the closed S² path, where `Ric=g` is involved. The Green’s formula leads to

`<BW,W>_L² = ∫(|∇W|²−|W|²) = 2∫|S₀|² ≥ 0`.

The two differential identities, the integration step and the equality with the spectral energy are all formalized. Together they prove nonnegativity.

In the logarithmic time `σ=−(1/2)log(1−t)`, the equation takes the form `ξ_σ=−Bξ`. From the previous theorem, it follows that

`d ||ξ||²_L² / dσ = −4 ||S₀||²_L² ≤ 0`.

The zero-mode component is constant in σ. Smoothing `exp(−σ₀B):L²→L∞` at a single fixed `σ₀>0` and the L²- contraction give a uniform `||ξ(σ)||_L∞ ≤ C ||ξ(0)||_L²` in the spherical norm. The proof includes the zero modes without dividing by their eigenvalues or asserting that they decay. The pointwise theorem applies to smooth representatives of the heat evolution. `CylinderLogTime.shrinking_vector_semigroup` identifies the cylindrical solution with that evolution.

For the cylindrical family, which is defined only at `0<t<1`, we can choose the initial cut t₀=1/4. At t≥1/2, the logarithmic time between the cuts is at least `(1/2)log(3/2)>0`. Therefore, only one fixed smoothing operator is used. The early boundary `|V|_g(t)≤1` controls the data at t₀. In the physical metric, the tangential norm is equal to `sqrt(2(1−t)) |ξ|_g_S²`. Together with the axial estimate, this provides a proven result.

`inf_c sup |V(t)−c∂z|_g(t) ≤ L sqrt(1−t)`.

In coordinates of the round metric `dz²/(1−z²)+(1−z²)dφ²`, gpu2 checked six null fields, ten fields with B-eigenvalue 4 and their separated solutions of the shrinking vector PDE. It also checked the formulas for `div Z` and the full density in the Korn identity for arbitrary coordinate components of W. All 35 symbolic checks passed. They test signs, low modes and local differential algebra. Spectral completeness, global integration and smoothing require separate proofs. The result is labeled `model_only`.

## From the limit to improvement across scales

For the actual solutions `PV_m=Q` and `A_m(r)=inf_λ sup_(u=r)|V_m−λX|`, the target evaluation is of the following form:

`2τ^(−b) A_m(τr) ≤ A_m(r)+r^b`, `b=15/32`.

With a finalized cylindrical constant L≥0, one can choose one τ∈(0,1/2) such that `L sqrt(τ)<τ^b/2`: `τ=(4(L+1))^(−32)` is sufficient. The difference between the parameters must be equal to `1/2−b=1/32`. τ. This choice should be made in a way that doesn’t depend on m or r. This choice itself does not yet prove the geometric estimation.

In the case of negation, when improving the normalization of poor sequences, `d_m=A_m(r_m)+r_m^b`, `r_m→∞`, and constant axial subtractions are used. For `g_m=r_m^(−1) Φ_(r_m t)^*g`, the field is scaled by the factor `sqrt(r_m)/d_m`. Its source has the factor `r_m^(3/2)/d_m`; after calculating the norm in g_m, `r_m/d_m` is obtained from the original norm Q. In the fixed internal cylindrical windows, where `u` is compared with r_m,

`|Q̂_m| ≤ C r_m^(1−9/16−15/32) = C r_m^(−1/32) → 0`.

These time-scale formulas use the normalization `R+|grad F|²=1` of the soliton constant with Φ — flow `−grad F`. The original class allows an arbitrary positive constant. The rescalings `g↦C g`, `X↦X/C`, `P↦P/C` and the change to the source term must therefore be reconciled in a separate argument. Identification of the time interval with the cylinder `2(1−t)g_S²+dz²` also requires agreement between the potential scale, curvature scale and extinction time. The two-sided comparison `R~1/u` alone is insufficient.

In [whole-level argument](WHOLE_LEVEL_TRANSFER.md), it has been proven that the lower comparison with `u≥κ r` holds for the entire core of this actual “neck”. The normalization of the true vector is done using the inverse derivative, and the attenuation of the norm from such a source is also demonstrated. The relationship with the actual temporal flow Φ, as well as the transformation of the operator itself, still require Lean-proof arguments. The upper comparison, which is necessary for including the entire inner window within the domain of a compact solution, should also be derived during the construction of the sequence.

Then, it’s necessary to have compactified normed fields, and to transition to equations. From one C⁰- evaluation of the source, it cannot be concluded that the fields have uniform C∞- evaluations. The appropriate approach is to use internal parabolic W^(2,1)_p- evaluations, along with compactness and regularity of the resulting equation.

The invariance of the limit along the axis must also be established. If `X̂_m=sqrt(r_m) Φ^*X`, then the equation of the derivative of the pullyback gives `[X̂_m,V̂_m]=−r_m^(−1/2) ∂_t V̂_m`. With sufficient convergence, this can be transferred to the limit. However, when the temporal regularity is poor, a distribution parameter is required. Invariance is not added as an input geometric certificate.

The ability to capture entire high-resolution slices with a sufficiently accurate cutting tool, and to apply a uniform maximum value to the entire slice, has now been demonstrated. However, in order to apply this to the chosen axis constant, it is still necessary to have compact fields, convergence of norms, and a correct time window `u=τr_m`. Thus, the negation of improvement gives a lower bound `τ^b/2`, while the cylindrical lemma gives an upper bound `L sqrt(τ)`. This contradicts the choice of τ.

The scalar iteration `ScaleImprovementBound.lean` is already ready, and can be connected after this bridge. To apply the proven cylindrical estimation, it’s still necessary to ensure that the fields are compact, and to align the time scale. The improvements A_m and the global correctors remain open for further development.
