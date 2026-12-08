# Scalar heat estimate for the cylindrical analysis

Global correctors were still open at this stage. This argument proves the scalar gradient estimates needed for the axial component of a cylindrical limit. The full vector estimate and its transfer to the original soliton were the remaining steps.

## Established results

On a fixed smooth metric g the construction defines the energy `E(t,x)=g(grad_g u(t),grad_g u(t))`. Its spatial and temporal operators agree with those of the pinned DifferentialGeometry. This supplies the geometric operators needed to prove the energy inequality.

`ScalarHeatBochner.lean` removes the mixed derivative of the gradient and the derivative E from the combined smoothness. For `u_t=Delta_g u`, it has been proven.

`E_t=Delta_g E−2|Hess_g u|²−2 Ric_g(grad u,grad u)`.

At `u_t=a(t)Delta_g u`, `a(t)≥0`, and `Ric≥k g`, `E_t≤a(t)(Delta_g E−2kE)` is derived from here. The energy inequality is not an input condition.

`CompactHeatMaximum.lean` demonstrates the principle of maximum for `v_t≤a(t)Delta_g v` and `a(t)≥0` on a compact manifold. The compact maximum is used in the space-time context. The sign of the true Laplacean is taken as the maximum in space-time, and a one-sided time derivative is used. The upper time boundary is covered; global smoothness of the time coefficient is not assumed.

`ShrinkingHeatGradient.lean` considers

`u_t=Delta_g u/(2(1−t))`, `0≤t≤T<1`, `Ric_g≥g`.

It has been proven from the initial `E(0,x)≤A` that `E(t,x)≤A(1−t)` is true. The proof applies the principle of maximization to the current state of `E/(1−t)`.

`HeatBernsteinGradient.lean` first outputs the formula for `Delta_g(u²)`. For `Ric≥0`, `a(t)≥1/2`, `u_t=a(t)Delta_g u`, and `u(0,x)²≤B`, the proof has been established.

`t E(t,x)+u(t,x)²≤B`.

This evaluation does not require any initial constraints on the derivatives. After applying it to t=1/2, and considering the temporal shift of the previous result, the following results are obtained.

`E(t,x)≤4B(1−t)`, `1/2≤t≤T<1`,

And in B≥0 — `sqrt(E(t,x))≤2 sqrt(B) sqrt(1−t)`. Here, `Ric_g≥g` is required, and it’s precisely the specified scalar equation that needs to be used.

In total: 15 public theorems, one definition of energy, and one abbreviation for a jointly smooth family. There are no new axioms or fields in the original `SteadyNoncollapsed3`.

## Remaining steps

These three transitions are enclosed by the following layer of eight theorems, distributed across two modules. `RoundSphereOscillation` specializes the actual unit `roundMetric`, derives `Ric=g`, and establishes a connection between the gradient and oscillation through arcs of large circles whose lengths do not exceed π, including antipodal points. `InteriorShrinkingHeat` assumes smoothness only with respect to `(0,1)×M`, constructs continuations from any internal time interval, and transfers PDE via equality in the vicinity of each point. With the earlier developments of `u(s)²≤B` and `0<s≤1/2`, `|grad u(t)|²≤8B(1−t)` is proven for `1/2≤t<1`. Starting from the actual unit S², `|u(t,q)−u(t,p)|≤3π sqrt(B) sqrt(1−t)` is derived, along with an estimate relating to the modulus of a certain spatial constant. Smoothness is not assumed at t=0.

For the tangent component, [separate angular analysis](ANGULAR_KORN.md) is added: the Korn identity, non-negativity of `−Delta_rough−Id`, and uniform smoothing with preservation of zero modes. A strict inversion on all fields is not assumed. The connection with the actual cylindrical vector PDE remains open.

Next, it’s necessary to move to the actual cylindrical blow-down scenario, where there are evaluations of the regularity of the fields, and the limit has been proven to be axisymmetric. It’s also necessary to improve `A_m(r)=inf_lambda sup_(u=r)|V_m−lambda X|` when changing the scale. Additionally, compact vector solutions of Dirichlet exist, and there is a limit transition for normalized correctors. These claims are not covered by this layer. [Exact decomposition, zero modes, and the step toward improvement across scales](CYLINDER_VECTOR_ROUTE.md).

## Verification of the first four modules

The four new modules and umbrella module compile with `--trust=0` without warnings. Three mutations were rejected: the wrong sign on the Hessian term in the Bochner identity, negative diffusion in the maximum principle and loss of the `a(t)≥1/2` threshold in the Bernstein estimate. In an empty environment the official kernel replayed 134 425 declarations in the closure of 3418 project declarations across all 344 modules, using only `Quot.sound`, `Classical.choice` and `propext`. No unsafe or partial declarations or forbidden model dependencies were present. The build reused 340 checked objects from the accepted parent.

Fresh checks of the old framework: 1278 assertions regarding axioms; 157 from 157 checks; 91 basic checks. On Windows, 32 infrastructure tests have been completed, and 13 subtests have been performed. [Verification record](../ci/R24_CYLINDER_HEAT.json) contains hashes of the sources, results, and package. The complete R24 is not declared closed.

In gpu2, an independent calculation was performed for the spherical model `u(t,z)=(1−t)z` and `Delta_S² z=−2z` in terms of SymPy. The values of PDE were also verified. The energy, the Bochner formula, and the algebraic decompositions of the errors in the estimates were also checked. This is a diagnostic model calculation, not a proof for any arbitrary non-compact soliton.
