# Normalized soliton fields, their PDE, the axial defect and the scope of the proof

8 November 2026. At this date compactness of the original fields, axial invariance of the limit and geometric improvement across scales were still under investigation. The proof uses the existing hypotheses of `SteadyNoncollapsed3`.

For this permanent flow Φ, with a generator ∇f=−∇F, the following structures have been built.

`G_r(t)=r⁻¹ Φ_(rt)^*g`,

`Vhat_r(t)=(d sqrt(r⁻¹))⁻¹ Φ_(rt)^*V`,

`Qhat_r(t)=r (d sqrt(r⁻¹))⁻¹ Φ_(rt)^*(PV)`.

Transport of a vector here uses the inverse spatial differential of the diffeomorphism. The transported map is jointly smooth in space and time. The differential is also smooth as a map between the relevant tangent spaces.

From `Hess F=Ric`, the properties of connectivity, the full Lagrangian of connectivity, and the endomorphism of Ricci are derived as follows:

`PV=HV+[∇F,V]`, where `H=Delta_rough+RicciSharp`,

`∂t Vhat_r=H_(G_r(t)) Vhat_r−Qhat_r` under `r>0`, `t>0`.

PDE is not an input certificate. The derivative is derived from the variation of the flow differential and the rules for differentiating the representation between the layers. The scaling takes into account changes in the metric and the amplitude of the field.

Under `d≥r^(15/32)`, `|PV|≤B u^(−9/16)` and `u(Φ_(rt)x)≥κr`, the proof gives

`|Qhat_r|_(G_r)≤B κ^(−9/16) r^(−1/32)`.

The boundaries of the current potential along the flow provide general temporal windows within the given sub-horizons. These boundaries still do not identify time `1−tau` with the desired potential `tau*r`.

It has been demonstrated that for this generator `Xhat_r=sqrt(r) Φ_(rt)^*∇F`,

`[Xhat_r,Vhat_r]=−r^(−1/2) ∂t Vhat_r`,

`∇_(G_r) Xhat_r=r^(−1/2) RicciSharp_(G_r)`.

These identities provide a mechanism for axial invariance. They do not, in themselves, prove that the derivatives of Vhat are uniformly evaluated, or that there exists a limit value.

It has been determined that the infimum `levelVectorDeviation` exists: there is a uniform deviation V at all levels F=s, where this deviation is equal to a constant before ∇F. From the uniform convergence of the normalized errors in the current necks, and from the proven control of the entire level, an estimate of this infimum can be obtained. The uniform convergence in this theorem clearly remains a prerequisite.

From the proven complete vector evaluation on the exact cylinder, a strict compression is obtained: for a fixed initial boundary condition B, there exists `0<tau<1/2`. At time `1−tau`, the deviation from one axial constant across the entire cylinder does not exceed `tau^(15/32)/4`. A positive margin of `1/2−15/32=1/32` is used; the zero modes are not eliminated.

Three links in the argument remained open:

1. Derive uniform interior regularity of the vector system from the available C⁰- bounds on the field and source, then extract the limit and transfer PDE.
2. Proof of the axial invariance of this limit, using the derived axial identity and the convergence of the generators in general cases.
3. Coordination of time, curvature, and potential, along with the application of strict cylindrical compression to the geometric recurrence based on scales.

The resulting native compactness theorem for parabolic channels requires uniform boundaries and continuity modules for the derivatives. These cannot be obtained simply by referring to the smoothness of each element in the sequence. C⁰- attenuation of the source also does not lead to uniform estimates for all of its derivatives. A separate internal estimate is needed for the vector system. Replacing it with a new premise does not consider the problem to be solved.

A sufficient next step is a uniform local `W_p^(2,1)` estimate under `p>5` in common space–time charts in spatial dimension three. It is needed for systems with scalar principal part, first- and zeroth-order matrix terms and an Lᵖ source. One must then prove a compact embedding, pass PDE to the weak limit and regularize the homogeneous limit. In the axial identity an Lᵖ bound on the time derivative suffices because the factor r^(−1/2) makes the axial defect vanish weakly. These were the remaining proof obligations at this stage.

On gpu2, the 33 character equality conditions have been individually verified. This includes the case where cigar × R has a non-trivial flow derivative, and there are three incorrect scenarios. This model-based verification does not replace the overall proofs provided by Lean. It also does not imply that this model satisfies the original class `SteadyNoncollapsed3`.

The verification of the block is carried out by `geometry/ci/verify_normalized_fields.py`: cold reassembly of new modules and umbrellas. The parent modules are checked by 379. Mathematical mutations are also performed. The official reassembly of the evidence is done in a vacuum. The entire process is carried out in a cold environment.

Verification is complete: 12 The new modules, the “umbrella” module, and two built-in modules were assembled in a cold manner, without any prior warning. 379 The parental modules have been verified and reused. All five mathematical mutations have been rejected. The official kernel has been reproduced accordingly. 139428 declarations from the closing phase 4153 their own advertisements, all of them. 391 modules; only those. `Quot.sound`, `Classical.choice`, `propext`There are no dangerous, partial, or prohibited model dependencies. This is an incremental check. Old contour: 1278 claims. 157 controls and 91 Basic check. Windows infrastructure: 32 dough. [Verification record](../ci/R24_NORMALIZED_FIELDS.json) Retains the open status of the original task.
