# R14. Direct uniqueness theorem for two solitons

Public theorem
`BryantVerification.GlobalRadialChart.ordinary_rotational_solitons_direct_unique`
in `BryantVerification/RadialOrdinaryDirectHomothety.lean`.

For every natural N≥3, any two complete connected smooth rotational steady gradient solitons on the positive Ricci branch at the tip are positively homothetic. Each soliton satisfies the ordinary R11 hypotheses: a smooth Riemannian metric complete in its induced distance, the equation Ric+Hess f=0, rotational isometries fixing the tip with the standard orthonormal action on its tangent space, an invariant potential, and positive Ricci curvature in one unit direction at the tip. Both the curvature scale and the value of the potential are free.

The conclusion `IntrinsicSolitonHomothetic` supplies a>0 and a smooth diffeomorphism F:M₂→M₁ sending tip to tip with F* g₁=a² g₂ and f₁∘F=f₂+k. The constant k is the difference of the potential values at the tips. The coordinate theorem retains the existing scaling of `cartPathInf`. A separate intrinsic `dist` theorem is outside this stage.

In the new public theorem, there are no `BryantSolitonData`, `SupportedBryantDimension` elements, no ready-made profiles, no radial maps, no derivatives of coefficients, and no certificates of regularity as additional inputs. The existence of solitons in each N≥3 — is a separate problem, and therefore it should not be considered as part of the theorem.

## Proof dependencies

1. From the original smooth, even angular profile, a positive C⁴- representation is constructed through s=r² and exp(E₄(log a)). This representation coincides with s≥0 when the adopted coefficients R11 are applied. The continuation of these coefficients at s<0 does not change.
2. The local theorem regarding the inverse function for X(s)=sA(s), X′(0)=1 gives C³- as a representative of the real height in the coordinate system of the area. Its correspondence with the global inverse coordinate is proven from the physical aspects of the tip.
3. The filled divided relationship u=dslope(h,0) has the class C². The regularized equation continues to zero due to continuity. The normalized slope is derived from the real limit of the scalar slope. It is not taken from the constructed sequence or pattern.
4. The overall local uniqueness of the regular singular equation compares two given branches for any real n≥3. Compactness constructs positive phase boxes at each finite segment. The usual uniqueness of the ODE continues to hold throughout the entire interval.
5. The overall scalar profile restores the original radius through `reconRadius`. The strict monotonicity of the integral leads to an equality of the physical coefficients of the two normalized metrics. The spherical component of the original tensor equation determines the derivative of the potential.
6. The relationship between the two derived norms gives us a homothety of coordinates. The representation R11 transfers this homothety to the original manifolds.

## Verification and scope of the records

The new nine modules are being tested on native Linux systems using gpu-ssh with Lean 4.34.0-rc1 and Mathlib de5ce8a9a66a4aa68a9bdbb35b63a06d34d9ca11. The accepted images R11/R13 are being saved.

`ci/R14_DEPENDENCY_AUDIT.lean` bypasses the transitive types and bodies of the constants in the main theorem. `ci/R14_FRESH_REPLAY.lean` repeats this closed loop in an empty environment, with the official `Lean.Kernel.Environment.replay` acting as the context. The constructors and recursive functions are compared with those that are newly constructed. This is the standard Lean core, not an independent implementation of the core. The direct imports are historically broader than the actual dependencies of the proof.

The active artifacts from this working branch are stored in `.lake/r14/`: `R14_ACCEPTANCE.json`, `LOCAL_VERIFICATION.json`, `DEPENDENCY_AUDIT.json`, `FRESH_PROOF_REPLAY.json`, and the results of the integration process. Until the final receipt `R14_ACCEPTANCE.json` with the value `pass=true` is issued, this stage is not considered complete. A new full release, Windows full gate, and a recheck of all historical data related to this stage are not announced.

To repeat the process of using the native R11, copy the sources into a separate environment. Prepare the unmodified dependencies of the adopted toolchain and Mathlib. Then, compile the new modules in the order of imports from `lean --trust=0 -o ...`, followed by umbrella. Both auxiliary Lean files are executed from the project root.

```bash
lean --trust=0 ci/R14_DEPENDENCY_AUDIT.lean
lean --trust=0 --run ci/R14_FRESH_REPLAY.lean
```

`LEAN_PATH` should indicate the corresponding native build tree. The variables `R14_DEPENDENCY_OUTPUT` and `R14_FRESH_OUTPUT` allow selecting the path of the resulting output. By default, `.lake/r14/` is used.
