# Gradient interpolation and interior cylinders

On 9 November 2026, 24 modules were added. Lean proves gradient interpolation in L⁶, quantitative parabolic cutoffs and interior estimates for the scalar principal part, eliminating exterior derivative norms. [next section](VECTOR_INTERIOR.md) proves the full local vector estimate with lower-order matrix terms and uniform constants in terms of ellipticity. Substitution of the geometric coefficients and the PDE on the noncompact soliton remained open at this stage.

## Interpolation

For a real Schwartz function, integration by parts gives ∫(Dᵢf)⁶=−5∫f(Dᵢf)⁴Dᵢᵢf. Applying Hölder's inequality to the actual MemLp functions gives ‖Dᵢf‖₆²≤5‖f‖₆‖Dᵢᵢf‖₆. Taking the real and imaginary parts yields the complex version. For the cutoff η, a separate proof gives the weighted identity with both the Dη and D²f terms. This derives the estimate directly.

Let Qᵣ={|t|<r², |x|<r}, δ=s−r>0, Gᵣ=Σᵢ‖Dᵢf‖₆(Qᵣ), Hᵣ=Σᵢⱼ‖Dᵢⱼf‖₆(Qᵣ), Fᵣ=‖f‖₆(Qᵣ) be given. With one constant D>0, it is proven that the smooth transition function exists.

\[
 G_r\le e H_s+3\left(5/e+48D/(s-r)\right)F_s\quad(e>0).
\]

## Explicit cutoff functions

From Real.smoothTransition, the construction gives a real Schwartz function η, equal to one on Qᵣ, with closed support strictly inside Qₛ and 0≤η≤1. Lean proves the formulas for its Fréchet derivatives and the estimates
|ηₜ|≤8D/δ², |Dᵢη|≤4D/δ, |Dᵢⱼη|≤24D/δ².
The transition to complex functions preserves these properties.

## Absorption and the interior estimate

It is assumed that the current equation Lₐf=q holds for Qᴿ. Also, the quantity a is measurable.
|aⁱʲ|≤M, |aⁱʲ−Aⁱʲ|≤ε, A>0 and C_A ε≤1/2. The source of q is needed in L⁶.
It’s only on the outer cylinder that this happens. The function f is a complex function of Schwartz on the entire spacetime. It hasn’t been proven that there exists any arbitrary local weak solution, or any true geometric fields.

Let’s assume L=2C_A(1+8D+240MD), B=4L+480L²+576LD. The switch for the cut-off function gives Hᵣ≤LQᴿ+Lδ⁻²Fᴿ+Lδ⁻¹Gₛ. The second cut-off and the selection of e=(t−r)/(16L) result in

\[
 H_r\le\tfrac18 H_t+LQ_R+B(t-r)^{-2}F_R.
\]

Theorem geometric_iteration applies to these current norms for radii rₙ=R−(R−r)2⁻ⁿ. Their limitations can be derived from the monotony of the norms in terms of regions and the properties of derivatives f within the space L⁶. As a result, cylinder_interior_hessian proves

\[
 H_r\le\tfrac87 LQ_R+8B(R-r)^{-2}F_R.
\]

From PDE, without differentiating a, we obtain ‖fₜ‖₆(Qᵣ)≤‖q‖₆(Qᵣ)+MHᵣ. The final theorems cylinder_interior_time_hessian and cylinder_interior_gradient provide

\[
 \|f_t\|_{6,Q_r}+H_r\le[1+(M+1)\tfrac87 L]Q_R+
 8(M+1)B(R-r)^{-2}F_R,
\]
\[
 G_r\le\tfrac87 L(R-r)Q_R+
 (32B+15+288D)(R-r)^{-1}F_R.
\]

## Extension

1. A unified boundary C_A through the eliptic nature [proved](VECTOR_INTERIOR.md).
2. The mixing components of the lower matrix terms are included in the full local estimation.
3. Connect the common maps of the actual standardized fields together. Compare the standards with this evaluation. Apply the appropriate parabolic embedding to ensure uniform continuity. Then, prove that the system is compact, has axisymmetry, and its scale improves.

## Verification

The new modules, the umbrella, and eight native modules that are fixed in place, are arranged in a cold manner. 24 has no warnings regarding these modules. 474 has reused parent objects. Nine mathematical mutations have been rejected. All eight native modules were present in the input cache, and nothing has changed there. The official kernel has repeated 142101 declarations from 5305, which are related to all 498 modules. Only `Quot.sound`, `Classical.choice`, and `propext` are involved. There are no unsafe, partial, or prohibited model dependencies. This is an incremental verification process, not a clean build of the entire stage. On gpu2, 20 exact character checks and four controls were performed. These checks verify the models, and they do not replace the evidence for Lean. The latest audit of the legacy system shows: 1278 assertions about axioms, 157 negative controls, and 91 basic checks. [Verification record](../ci/R24_GRADIENT_LOCALIZATION.json) records the proven main scalar value and the open links in the complete R24. The first run was aborted due to an automatically generated unsafe auxiliary declaration for the recursive degree. The replacement was explicitly specified as `Nat.rec`; a second run at a2 was accepted. The audit rules are unchanged.
