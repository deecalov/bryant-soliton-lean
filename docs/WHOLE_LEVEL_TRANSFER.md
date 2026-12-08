# The normalized fields and transfer to entire level sets

Starting from `SteadyNoncollapsed3`, the proof shows that any sufficiently accurate neck contains the entire high level set of the potential. It transfers a uniform estimate on the fixed limiting cylinder to every point on that level. At this stage the existence of a convergent subsequence of normalized vector fields remained open.

## Why the local neck covers the entire level set

For the neck chart W, set `λ=R(p)/2>0`, `G=λ W*g` and `Φ=λ/sqrt(Cλ) (F∘W−F(p))`, where `R+|grad F|²=C`. The proved gradient estimate and closeness of the metrics then give

`|dΦ(v)−σ dz(v)| ≤ (sqrt(δ)+2ε)|v|_cyl`, `σ∈{−1,1}`.

The integration along the large circle S² and along the straight axis gives

`|Φ(y,z)−σz| ≤ (sqrt(δ)+2ε)(π+|z|)`.

Real differentials, metrics, and the W-plot are used. The smooth continuation of the potential with the buffer is constructed, and it coincides with the potential in the open areas of each point within the closed core of the neck.

If `(sqrt(δ)+2ε)(π+L)<L` intersects with `F=F(p)` at the edges of `z=±L`. Its intersection with the closed surface is compact, and therefore it is closed within the original manifold. The interior of the surface has an open structure, since W is a local diffeomorphism. The intersection is not empty; it contains p. The connectivity of the level, as already established in R22, allows for the inclusion of **in total** within it.

`steady_any_neck_whole_level_in_slab` extracts the necessary elements from the original solitary input for any sufficiently accurate pitch. Therefore, for the sequence `ε_m→0`, `F(p_m)→∞`, and any `L>0`, all the sufficiently late whole levels are contained in the representation `|z|<L`, which consists of the selected charts W_m. There is no need to re-select the blow-down charts. This statement refers to the capture of levels; its convergence to a circular metric is not claimed.

## Transferring the limiting bound

`steady_whole_level_bound_of_uniform_neck_limit` considers the actual pullbacks of the scalar error, `error_m(W_m(x))=v_m(x)`. If `v_m` converges uniformly on `S²×[−1,1]` to a continuous `vLim` and `vLim(y,0)≤B`, then for each `α>0`, on every sufficiently late level set,

`∀q, F(q)=F(p_m) → error_m(q)≤B+α`.

The compactness S² transforms the continuity of the boundary into a single evaluation on a thin layer. By capturing the entire original level, it can be applied at all its points. Uniform convergence here is a clear analytical premise; this theorem does not imply a proof of the compactness of fields.

## Normalization of the original vectors and source terms

For a true vector V, the values are determined in the map representation.

`Vhat = (d sqrt(λ))⁻¹ (dW)⁻¹V`,

`Qhat = λ⁻¹ (d sqrt(λ))⁻¹ (dW)⁻¹Q`.

The inverse derivative is constructed from the actual local differential equation. It has been proven that the exact equality holds for `|Vhat|_G=|V|_g/d` on every closed kernel, with the estimate `|Vhat|_cyl≤2|V|_g/d` for `ε≤1/2`.

The barrier on the compact sublayer provides a smooth V shape for the source `|PV|≤B u^(−9/16)`, with a boundary estimate of `|V−ell grad F|≤A`.

`|V−ell grad F|/(A+r^(15/32)) ≤ 1+B/((7/16)²C)` on all of `u≤r`, `r≥1`.

For this true soliton, it has been proven separately in `u≥κ/λ` that there is a sufficient accuracy in every sufficiently precise segment of the core. There is also one `κ>0`. This follows from `R~1/u` and the comparison of the scalar curvature on the segment. In `r=λ⁻¹≥1`, `d≥r^(15/32)`, and this true source `|Q|≤B u^(−9/16)`, it results in

`|Qhat|_cyl ≤ 2B κ^(−9/16) r^(−1/32)`.

The decay of R gives `r_m→∞`. Therefore, the right-hand side tends to zero uniformly across the entire core. No assumptions are made regarding the values of derivatives Q. This is a check on the actual pullback and its norms. The covariance of the operator P, and the agreement of Qhat with the right-hand side of the transformed time PDE must also be proven.

In the cases of agreements `PV=Delta V+nabla_X V=Q`, `X=grad F`, and the flow `−X`, the target temporal formula has the sign `(∂t−Delta_gm−Ric_gm)Vhat_m=−Qhat_m`. It should be extracted from `nabla_X V=[X,V]+Ric(V)` and from the formulas for the derivatives of the pulldown. Here, this represents the next obligation; the proven standard for the source does not depend on the sign.

## Next analytic step

Compactness requires the normalized fields on common interior space–time windows, uniform ellipticity and coefficient control for the vector system. From C⁰- bounds on the field and source, the next steps are to prove interior equicontinuity, extract a subsequence and pass the equation to the limit.

The native `SolutionCompactness.lean` requires uniform estimates for the field’s gradient values, the time derivative, and the first and second spatial derivatives. These estimates have not yet been derived from the existing C⁰- control. Substituting these estimates as ready-input conditions does not solve the problem. The Arzelà–Ascoli method is applied after proving that the sequence is uniformly continuous. Complete C∞- compactness of the non-uniform sequence is not required for transferring the norm; local uniform convergence and a correct transition to the equation are sufficient.

The target internal evaluation at `Q'⊂⊂Q` is as follows:

`||Vhat_m||_(C^(α,α/2)(Q')) ≤ C(Q',Q)(||Vhat_m||_(C⁰(Q))+||Qhat_m||_(C⁰(Q)))`,

It consists of one `0<α<1` and a constant that is common to the entire sequence. It needs to be proven for this actual vector system, where the coefficients are uniformly controlled. After identifying the locally uniform limit in the equation, it’s possible to transfer the derivatives to compactly supported test functions. The smoothness of the uniform limit is derived using a separate regularity criterion.

For axial invariance, the same weak approach is applicable. The required identity for the true pullback by the flow `−grad F` is of the form `[Xhat_m,Vhat_m]=−r_m^(−1/2) ∂t Vhat_m`. If this identity holds, then the uniform boundary C⁰- and `r_m→∞` extinguish the right-hand side in the distribution sense. This approach does not require assuming a uniform flow boundary `∂t Vhat_m`. The identity of the pullback and the distribution transition are currently just the necessary conditions, not the results of this block.

The remaining steps were axial invariance of the limit, splitting the cylindrical vector PDE, identifying it with the angular semigroup and matching the potential, curvature and time scales. These steps were needed for the geometric improvement A_m. At this stage global correctors, tensor kernel rigidity and the original R24 classification remained open.

## Reproducibility

Nine new modules contain 25 theorems and 4 definitions; these have been incorporated into the overall import process and the source code registry. `geometry/ci/verify_whole_levels.py` has cold-compiled them together with `--trust=0` without any prior warnings. Four mathematical modifications were rejected. The official kernel repeated the declarations from 138 807 and incorporated the contents of 3594 into its own declarations for all 364 modules. As for axioms, only `Quot.sound`, `Classical.choice`, and `propext` were included; no unsafe or partially valid declarations, nor any prohibited model dependencies, were present. The parent objects of these 355 modules were verified against both the source code and the binary files. This was an incremental check; it did not involve a complete clean build of the entire process or an independent implementation of the core.

Fresh old contours: 1278 assertions, 157/157 controls, and 91/91 basic verifications. Windows: 32 infrastructure testing. On gpu2, 10 character-based scaling verifications were performed, which were tied to the exact bytes of the source code. These verifications are marked with `model_only`, and they do not replace the proof-of-concept verification.

The exact results and open statuses are recorded in [verification records](../ci/R24_WHOLE_LEVELS.json).
