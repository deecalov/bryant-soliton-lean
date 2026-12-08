# Heat operator, derivatives, the coefficient matrix and localization of the principal part

On 9 November 2026, 13 Lean modules were added. They identify the operator with derivatives of the test function, extend the result to every constant positive definite matrix and prove a localized L⁶- estimate for the principal part. This stage retains the norm of Dv on the outer domain. [next section](GRADIENT_LOCALIZATION.md) removes that term and gives interior estimates for the scalar principal part in terms of the function and source. The full vector W₆²˒¹- estimate was still open.

## Identifying the operator

On `WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))` with Lebesgue measure, the time derivative and spatial Laplacian are defined using Fréchet derivatives. On Schwartz functions their symbols are exactly 2πiτ and −4π²|ξ|². The relevant product with the heat Hessian symbol equals the symbol of DᵥD𝓌 at every frequency, including zero. Injectivity of the L²- Fourier transform gives

\[
 T_{v,w}((\partial_t-\Delta)\phi)=D_vD_w\phi.
\]

`heatHessianL2_heatTestOperator` – The equality in L²; `heatHessianLsix_heatTestOperator` — holds for the constructed operator on all of L⁶. `compact_heat_test_identification`. This operator can be applied to any compact, smooth complex test. `compactHeatTest_second` identifies the right-hand side as being equal to the actual second derivative of the original function.

## Constant matrix

For A>0, within Lean, B=√A is constructed. Its non-recessive nature has been proven, as well as BBᵀ=A. For x=By, a precise formula L_I(φ(t,By))=(L_Aφ)(t,By) has been derived, where L_A=∂ₜ−AⁱʲDᵢⱼ plays a role. Jakobian |det B|⁻¹ᐟ⁶ has been calculated, and it has been simplified in the L⁶- evaluation.

\[
 \|D_vD_w\phi\|_6\le K(B^{-1}v,B^{-1}w)\|L_A\phi\|_6.
\]

Here, K is already a proven constant for the heat operator. With H(φ)=Σᵢⱼ‖Dᵢⱼφ‖₆ and C_A=ΣᵢⱼK(B⁻¹bᵢ,B⁻¹bⱼ)>0, H(φ)≤C_A‖L_Aφ‖₆ is obtained. This constant clearly depends on the square root of 1. Its uniform boundary is only proven through the common λ,Λ. It hasn’t been proven separately yet.

## Variable coefficients of the original equation

It has been proven L_Aφ=L_aφ+(a−A):D²φ. For measurable coefficients, it’s sufficient to
|aⁱʲ−Aⁱʲ|≤ε on the host φ. From the evaluation of the results and the final summary.
It has been solved. ‖(a−A):D²φ‖₆≤εH(φ). When C_Aε≤1/2 Theorem `heatVariable_second_Lsix_absorb` It’s concluded.

\[
 H(\phi)\le2C_A\|L_a\phi\|_6.
\]

At |aⁱʲ|≤M, the restoration of ∂ₜφ=L_aφ+a:D²φ results in ‖∂ₜφ‖₆+H(φ)≤[1+2(M+1)C_A]‖L_aφ‖₆. These estimates are conclusions drawn from theorems; they are not analytical premises.

`exists_heat_parabolic_freezing_radius` connects the results with the actual spatial and temporal derivatives coefficients. At the boundaries Lₓ,Lₜ, ρ=[4(C_A+1)(Lₓ+Lₜ+1)]⁻¹ is chosen. On the corresponding parabolic windows |a−A|≤Lₓρ+Lₜρ² and C_A(Lₓρ+Lₜρ²)<1/2,

## Cutoffs and norms on the outer domain

It has been proven that for the given cut-off η,

\[
 L_a(\eta v)=\eta L_av+[L_a,\eta]v,\qquad
 [L_a,\eta]v=\eta_tv-a^{ij}(\eta_{ij}v+\eta_iD_jv+\eta_jD_iv).
\]

Derivatives a do not occur: the operator has a non-divergent form. When supp η⊂Ω, |η|≤K₀, |ηₜ|≤Kₜ, |Dᵢη|≤K₁, |Dᵢⱼη|≤K₂ and |aⁱʲ|≤M are on the substrate η, theorem `heatCutoffError_Lsix` holds.

\[
 \|[L_a,\eta]v\|_6\le(K_t+9MK_2)\|v\|_{L^6(\Omega)}
       +6MK_1\sum_i\|D_iv\|_{L^6(\Omega)}.
\]

If η=1 on the open U, L_av=q on Ω and C_Aε≤1/2 holds on the support, η, `heat_localization_Lsix` proves

\[
 \sum_{i,j}\|D_{ij}v\|_{L^6(U)}\le2C_A\left[
 K_0\|q\|_{L^6(\Omega)}+(K_t+9MK_2)\|v\|_{L^6(\Omega)}
       +6MK_1\sum_i\|D_iv\|_{L^6(\Omega)}\right].
\]

The norms on the right are limited to the external region; the source of energy is only needed in that region. The transition to U is proven by the local properties of its derivatives. The conditions for this transition are determined by the boundaries of the set of derivatives. The theorem does not construct these boundaries uniformly for the family of cylinders. The functions v here are Schwartz functions, specifically, they are compact and smooth functions. The vector lower terms have not yet been taken into account.

## Extension and remaining proof obligations

1. L⁶- Interpolation of Dv with a arbitrarily small constant at D²v. Scaling of cuts and absorption in the nested cylinders [proved in the next section](GRADIENT_LOCALIZATION.md).
2. Uniform constants in terms of λ,Λ, lower-order matrix terms of the system, and the full local W₆²˒¹- estimate from C⁰ [proved](VECTOR_INTERIOR.md).
3. A unified geometric L⁶- adapter for sources in general maps. Compactness of actual fields. Axial invariance and improved scalability.

R24 remains open. No new analytical certificates have been added to its input port.

## Verification

[A cold build of 13 new modules, the “umbrella” module, and eight native modules was performed without any warnings; 461 the compiled parent object was reused. Nine mathematical mutations were rejected. The input cache contained all eight native modules and remained unchanged after verification. The official kernel repeated the declarations from 141800 within the scope of 5020 for all 474 modules. Only `Quot.sound`, `Classical.choice`, `propext` were checked; no unsafe, partial, generated numerical values, or prohibited model dependencies were found. This was an incremental check, not a full cold build of the entire process. On gpu2, 17 precise symbolic checks and four additional verifications were conducted; these were model checks, separate from the Lean proofing process. A fresh audit of the legacy code was also performed: 1278 assertions regarding axioms, 157 negative checks, and 91 basic verification. [Verification record](../ci/R24_HEAT_LOCALIZATION.json) marked the end of this phase. The external gradient component was removed in [next section](GRADIENT_LOCALIZATION.md); the full R24 framework was then opened.]
