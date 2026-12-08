# Interior vector estimate from C⁰- bounds

Update of 10 November. [uniform W₆²˒¹- estimate for the original family](CGH_COMMON_WP21.md) discharges the coordinate and coefficient hypotheses of the earlier results.

Update. [CGH section](CGH_VECTORS.md) proves transport of the original fields, the source and PDE, and identifies the native and standard bases. At the time, assembling the local coefficient data on a common cylinder from bounds for gSeqExt and PDE on SourceDomain remained open. The earlier results and their original verification record are retained below.

Update 9 November: [next section](EUCLIDEAN_BOUNDS.md) demonstrates that the complex Euclidean adapter is indeed the current PDE. The overall C²/ time boundaries of this sequence of metrics are also confirmed. The remaining step requires moving the field and its source to the same charts as CGH, as well as coordinating the bases.

As of 9 November 2026, Lean proves [full local vector W₆²˒¹- estimate](VECTOR_INTERIOR.md) under the standard coefficient hypotheses. The derivation below is given for general p. The formal result is p=6>5. An unconditional substitution of the original geometric fields remained open at this stage. Lean proves the Hörmander integral condition for the heat Hessian, a bounded linear operator on L² and sufficiency of C⁰- data for Lᵖ source norms. [next section](HEAT_KERNEL_BRIDGE.md) identifies the operator with the off-diagonal kernel for smooth compactly supported real sources. Weak type (1,1) was proved for smooth compactly supported complex sources and is now [extended to all of L¹∩L²](WEAK_L1_L2.md). The proof also gives [Adjoints, interpolation and duality up to L⁶](HEAT_LSIX.md) and bounded operators on all of L⁶ and L⁶ᐟ⁵.
[Identification with derivatives and reduction of the constant principal matrix](HEAT_LOCALIZATION.md)
are proved. Localization of the principal part absorbs the coefficient oscillation. The proof gives [Gradient interpolation, quantitative cutoffs and absorption on nested cylinders](GRADIENT_LOCALIZATION.md) and controls the interior time derivative, Hessian and gradient of the scalar principal part using only the function and source. [later argument](VECTOR_INTERIOR.md) derives uniform constants from ellipticity, lower-order terms coupling the components, and passage to local smooth functions. The original geometric sources enter the L⁶- argument under a uniform coordinate bound. The proof also gives [Real coordinate PDE on the noncompact soliton](GEOMETRIC_COORDINATES.md), the coefficient formulas, their bounds in terms of geometric norms, and agreement of the ancient time interval. The update above establishes the complex Euclidean formulation and uniform metric bounds. At this stage, reconciling the fields and PDE with the same CGH charts remained open. All estimates use the original soliton hypotheses.

## Precise estimate

Let Q_R=(t₀−R²,t₀+R²)×B_R(x₀) in dimension three, and suppose

\[
 \partial_t v-a^{ij}\partial_i\partial_j v
       -B^i\partial_i v-Cv=q,
 \qquad v,q:Q_{2\rho}\longrightarrow\mathbb R^3.
\]

The matrix a=(aⁱʲ) acts identically on all three components. The matrices Bⁱ and C can mix the components together. It is assumed that there are common boundaries of elipticity for λI≤a≤ΛI, a common spatial continuity module a, which is uniform over time, and common operator boundaries for Bⁱ,C. For our smooth sequence of metrics, these conditions must be checked in the same spatial framework for each compact time window. The smoothness of each element does not imply that these conditions are uniform.

For any finite 1<p<∞, there exists a Cₚ that depends on these general coefficients p, the rank of the three elements, and the offset of the inner cylinders.

\[
\begin{split}
 &\|v\|_{L^p(Q_\rho)}+\rho\|Dv\|_{L^p(Q_\rho)}
 +\rho^2\bigl(\|D^2v\|_{L^p(Q_\rho)}+
                      \|\partial_t v\|_{L^p(Q_\rho)}\bigr)\\
 &\hspace{1cm}\le C_p\left(\|v\|_{L^p(Q_{2\rho})}
                   +\rho^2\|q\|_{L^p(Q_{2\rho})}\right).
\tag{1}
\end{split}
\]

When ρ is changed, the coefficient values are interpreted after parabolic scaling: B is replaced by ρB, C — on ρ²C, and the modulus a is replaced by the modulus of the scaled matrix. In particular, when the inner window is fixed, and |v|≤M, |q|≤E is used, we obtain

\[
 \|v\|_{W_p^{2,1}(Q_\rho)}\le C_{p,\rho}(M+E).
\tag{2}
\]

Neither the derivative q, nor its norm Hölder, appear in the right-hand side.

## Derivation

1. For smooth functions defined on a compact domain, the scalar L²-boundness of the parabolic principal operator allows one to control the time derivatives as well as the second spatial derivatives of the function, in terms of the function itself and its norm. The approach utilizes a special case of Krylov’s theorem 4.1 when the coefficients are smooth and uniformly elliptical. In this paper, time is oriented in the reverse direction; replacing t by −t yields the notation commonly used here [Original source, Theorem 4.1, p. 13 PDF](https://arxiv.org/pdf/math/0511731). Before applying the global theorem, we extend the principal matrix from the vicinity of the domain of interest. A smooth, convex combination of a and a constant, positively defined matrix preserves ellipticity. When a has a common modulus and the extension is performed over a common domain, the extended matrices also have a common modulus; outside the fixed compact domain, these matrices remain constant. The lower terms of the extended expressions are bounded. The parameter from theorem λ is transferred into the expression in N‖w‖ₚ.

2. We apply a scalar value to each of the three components, and then we multiply them together. This is permissible due to the overall main part aⁱʲI. The matrix-valued components Bⁱ,C are evaluated using their operator norms.

   \[
   \|D^2w\|_p+\|w_t\|_p
    \le N\left(\|Lw\|_p+K_1\|Dw\|_p+K_0\|w\|_p\right).
   \]

Spatial interpolation
   \(\|Dw\|_p\le\varepsilon\|D^2w\|_p+
   C_p\varepsilon^{-1}\|w\|_p\)
It absorbs the member K₁‖Dw‖ₚ when ε is sufficiently small. The member with the value C remains in the coefficient before ‖w‖ₚ. The sign C and the principle of maximum value for each component are not required.

3. For the nested Q_r⊂Q_s, we take the smooth cut-off surface η, which is equal to one unit on Q_r. Direct differentiation gives the equivalence **vector**.

   \[
   L(\eta v)=\eta q+
      (\eta_t-a^{ij}\eta_{ij})v
      -a^{ij}(\eta_i v_j+\eta_j v_i)
      -B^i(\eta_i v).
   \tag{3}
   \]

Member C is being shortened. The matrix representation Bⁱ remains as such. From the boundaries of the cut, a control is obtained, with an additional component \((s-r)^{-1}\|Dv\|_p+(s-r)^{-2}\|v\|_p\).

4. In the intermediate cylinder, local interpolation is applied to Dv. At r<s, within a fixed range of radii after absorption, we have

   \[
   \Phi(r)\le\theta\Phi(s)+
       C_\theta(s-r)^{-2}
        \left(\|v\|_{L^p(Q_{2\rho})}+
                         \rho^2\|q\|_{L^p(Q_{2\rho})}\right),
   \tag{4}
   \]

With the appropriate scaling factors in Φ. After normalization of ρ=1, we can take rₖ=1+(1−2⁻ᵏ)/2 and θ=1/8. The cost of the cut increases as 4ᵏ, and also θ·4=1/2<1. The geometric iteration eliminates the external term Φ(rₖ). For each individual smooth value of v, Φ(rₖ) is bounded by Q_{3/2}⊂⊂Q₂; **. There is no assumption that the derivative boundary for this step is continuous in sequence. The final constant does not depend on this. Returning to the original scale gives (1).

5. It remains to use \(\|v\|_{L^p(Q)}\le |Q|^{1/p}M\) and \(\|q\|_{L^p(Q)}\le |Q|^{1/p}E\). This is what gives (2). The parameter for the parabolic volume is here 3+2=5.

## Application to the original normalized fields

The actual equation has been derived earlier.

\[
 \partial_t\widehat V_m=
  (\Delta_{G_m}+\operatorname{Ric}^{\sharp}_{G_m})\widehat V_m
       -\widehat Q_m.
\]

In fixed spatial coordinates, its main component is equal to GₘⁱʲI, while the components Bₘ and Cₘ consist of connectivity symbols, their first spatial derivatives, and RicciSharp. Therefore, the smooth convergence of the metrics over a general compact domain yields common coefficient data for (1). The norms of these components are compared with the norms of Gₘ, which represents a uniformly elliptical shape. Here, it is sufficient to use the general spatial boundary C²- of Gₘ in conjunction with λI≤Gₘ≤ΛI; this boundary ensures that the inverse matrices, the spatial modulus of the main coefficients, the connectivity properties, and the zeroth component are properly controlled. Derivatives of the metrics of higher order, as well as derivatives of the source function used for this evaluation, are not necessary.

For p=6, \(M=\sup|\widehat V_m|\), and for the already proven \(|\widehat Q_m|\le B\kappa^{-9/16}R_m^{-1/32}\), we get

\[
 \|\widehat V_m\|_{W_6^{2,1}(Q')}
 \le C_{Q'}\left(M+B\kappa^{-9/16}R_m^{-1/32}\right).
\tag{5}
\]

Here, Rₘ represents the scale of exhaustion, rather than the radius of the coordinate cylinder. The constant C_{Q′} does not depend on m. The source attempts to approach zero at L⁶ for each such window.

The windows are selected within the current PDE region. Specifically, they are chosen to have a positive time value, as well as a positive margin from the boundary of that region. The final coverage of the compact window, as determined by the maps, gives the same value for the entire window. For the next step p=6, the value 2−5/6=7/6 is obtained: the spatial first derivative has the value Hölder 1/6, while the field itself has the value 7/12. The compactness is achieved with weaker values. This embedding itself, and its application to the current fields in Lean, still needs to be formalized.

The evaluations (1)–(5) in this document utilize the external classical Lᵖ-theorem. A full verification of these evaluations by the core of Lean is currently not available.

## Verified part of the Lean proof and the remaining gap

- `HeatHessianFarTime.lean`: Absolute integrability of the further spatial-time differences, and uniformity during parabolic scaling.
- `HeatHessianNearTime.lean`: Causal relationships, integrated early tails, transfer of spatial buffers, and precise shifts in temporal integrals.
- `HeatHessianHormander.lean`: For |a|≤ρ², |b|≤ρ, the total integral \(|K(t-a,x-b)-K(t,x)|\) outside the symmetric parabolic block is limited by a constant that does not depend on ρ.
- `HeatHessianL2Operator.lean`: The actual Fourier multiplier is defined as a bounded complex-linear operator in L², with a norm of ≤|v||w|.
- `ParabolicSourceLp.lean`: C⁰- The limited measurable source belongs to Lᵖ in the final window. The normalized attenuation results in an attenuation at L⁶.

The connection between the operator L²- and the causal core is continued beyond the diagonal lines, extending to the rectangular parts necessary for the final decomposition. [Weak type (1,1)](PARABOLIC_WEAK_TYPE.md) is now proven to hold for compact, smooth physical and complex sources on ℝ×ℝ³. [next section](WEAK_L1_L2.md) continues this connection throughout all of L¹∩L². [Next step in the operator estimates](HEAT_LSIX.md). It proves the exact correspondence, interpolation, and duality up to p=6. This includes continuations to all of L⁶ and L⁶ᐟ⁵. In [next section](HEAT_LOCALIZATION.md), the operator is identified with derivatives. The constant matrix is transferred over. The commutation of cut-off and the absorption of errors in the main coefficients are also proven. For a complete system, gradient interpolation and nested cylinders are used [proved](GRADIENT_LOCALIZATION.md). The overall constants are determined through elipticity and lower matrix terms [also proved](VECTOR_INTERIOR.md). The geometric substitution of coefficients is open, as is PDE. Then, the desired nesting and compactness are required. The conditions of Hörmander and L²- limitations do not replace this sequence of steps. The native `SolutionCompactness` requires derivatives as boundaries, and it does not fill this gap from the original C⁰- data.

Historical verification of the first block: five new modules, the “umbrella” module, and four native modules were assembled without any prior warnings; the 391 parent module was verified and reused. Three mathematical mutations were rejected. The official kernel repeated the declarations from 140294 within the closing statements of 4209 for all 396 modules; only `Quot.sound`, `Classical.choice`, and `propext` were exempt from containing any unsafe, partial, or prohibited model dependencies. This was an incremental verification process. On gpu2, additional symbolic checks 22 were performed, along with three negative controls; these constituted the model verification phase. [Verification record](../ci/R24_PARABOLIC_LP.json) documented the status at the point of the first block’s completion. Subsequent verification of the local system and the remaining geometric substitutions are described in [present section](VECTOR_INTERIOR.md).
