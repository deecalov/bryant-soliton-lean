# R3. Smoothness and Euclidean topology

For every `d : BryantSolitonData N` under `N ∈ {3,4,5,6}`, the proof establishes smoothness of every component of `gCart d.A d.B`, the inverse metric, the potential `x ↦ d.Fp (sq x)`, the connection symbols and the Riemann and Ricci tensors. It holds at every point, including the origin, under the existing fields and assumptions of `BryantSolitonData`.

Public names are located in `BryantVerification.BryantSolitonData`:

- `metric_contDiff`, `inverse_metric_contDiff`, `potential_contDiff`;
- `christoffel_contDiff`, `riemann_contDiff`, `ricci_contDiff`.

The metric and tensors are given componentwise in one global Cartesian chart. This avoids choosing a separate norm on `Matrix`. In the pinned mathlib, `ContDiff ℝ ∞` denotes the class `C∞`, whereas `ContDiff ℝ ⊤`, also written `ω`, denotes analyticity. The original R3 plan's notation `⊤` was corrected. The result asserts smoothness.

## Why the available hypotheses suffice

At `(0,∞)`, the denominator of the regular ODE does not become zero. At `BryantProfileSmooth`, the order of smoothness of `h` and `p` is increased simultaneously. The derivative of `h` is equal to `p`, while the derivative of `p` is a rational function of the radius. `h` and `p` also have certain properties. Induction yields each of the finite orders, followed by `C∞`.

`ReconstructionSmooth` repeats the increase in regularity for the inverse radius, using `Ξ′=2√(Ξ·h(Ξ))`. From this, the smoothness of the distant formulas `A` and the derivative of potential are derived. At a radius of zero, an analytical reconstruction is used: `A` is analytical, and the normalization `A+sB=1` yields `B=-dslope A 0`, where the division by the radius continues to infinity. In the construction of potential, the analytical nature of its initial form at zero is preserved (`exists_potential_of_profile_analytic_tip`). The previous interface `exists_potential_of_profile` is left as a result.

Continuations of the coefficients for negative values `s` can only be `C²`. There is no need to prove their global smoothness, and there is no reason to make such a claim. In geometry, `s=sq x≥0`; smooth representatives coincide with the original coefficients along this semi-axis. The potential coincides with the representative, with an accuracy up to the own constant at the tip. `CoordinateSmooth` then transfers smoothness to partial derivatives, connectivity, and curvature, through the already proven equality of the partial derivative of the derivative of Fresche with respect to the base vector.

## Topology and the ordinary metric

`BryantSpace.homeomorphEuclidean d` – Homomorphism `BryantSpace N d ≃ₜ (Fin N → ℝ)`, which is identical in coordinates. `continuous_toPoint` and `continuous_ofPoint` prove both directions. The topological part only uses continuity, the positivity of the coefficients, and normalization from the given data; there is no need for any restrictions on dimension.

The upper local estimate should be based on the length of the straight segments. The lower estimate is derived from the existing evidence, up to the first exit from the sphere. For each `x`, there exists a `c>0`. For all `y`,

`ofReal (c * min (‖y-x‖/2) (1/2)) ≤ cartPathInf A B x y`.

The constant is fixed until the choice of `y` is made. The restriction through `min` is significant: the evaluation is local in nature, and it does not imply a globally uniform equivalence of metrics. At `Fin N → ℝ`, the standard sup-norm is used in this evaluation.

`BryantSpace.instMetricSpace` defines the ordinary distance as `(cartPathInf ...).toReal`. Finiteness has already been proved. The mathlib constructor preserves `edist`, the topology and the uniform structure, so the existing `CompleteSpace` still applies. Geodesic completeness and the Hopf–Rinow theorem lie outside the scope of this step.

## Verification and reproduction

Five new modules have been added, along with two enhancements to the existing modules. 30 Audit records (total) 443, of them 50 public ones) 10 Negative controls T87–T93. In total, there are [number] controls in the container. 91 Control and 37 Basic modules. The checks involve verifying the sign of the ODE, the region of regularity, the difference between the growth of the plant and the global analytical behavior, the locality of the comparison of distances, the constant of potential, the reversibility of the map, and the preservation of the scale of distances. Coverage: 4567 Lean files, 1849 In a closed state, the umbrella remains closed. 8 Verification files 5 Gates’ goals, 2705 Clearly, there are no components that have been lost.

The direct checks `--trust=0` and the module assembly process went smoothly, with no new warnings issued. The integration results are stored in `.lake/r3-integration/`, while the complete results are stored separately in `.lake/r3-full/`. A complete status is only confirmed when there is a fresh `GATE_RECEIPT.json` with `gate.release_pass=true`, and the inputs remain unchanged. Historical R1/R2 reports refer to their respective snapshots.

Full execution: `run_verification.ps1 -NegativeControls -MaxThreads 20`. In the external PowerShell-wrapper, before capturing the child output, it is necessary to set `[Console]::OutputEncoding` and `$OutputEncoding` to UTF-8. Otherwise, the Unicode names may be distorted, while the overall log is preserved in UTF-16. The exact roundtrip was verified through a separate test with index `₂` before starting R3.

Integration acceptance for R3 in Windows: **PASS**, 2026-09-06T22:45:16+03:00 — 2026-09-06T22:57:05+03:00, 709.5. The library, AXLE_CHECK, 443/443 records of audit axioms under `--trust=0`, Main, 91/91 controls, and 37/37 basic modules have been processed. All 10 new controls have been rejected. There are no errors or new warnings (1973 remains in its original position). The inputs have not changed. Run ID: `4720aee7-39f9-4853-98f2-a9d6e02ea916`. This is a partial execution; full acceptance will be handled by a separate `.lake/r3-full/GATE_RECEIPT.json` with `gate.release_pass=true`.
