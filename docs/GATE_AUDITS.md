# Reading the verification records

The December geometry records associate theorem names with source files, a Lean version and hashes. The 3 December record covers geometric classification and model comparison. The 4 December record covers model membership, and the 5 December record covers the combined theorem. [Geometry verification records](../geometry/provenance)

In the root numerical project, the axiom audit compares Lean's actual output with the claim registry. Mutation controls check that deliberately invalid changes fail and the corresponding baselines compile. Two positive controls check admissible statements. Each result identifies its inputs by SHA-256. [Claim registry](../claims.json) · [Axiom audit](../external/AXIOM_AUDIT.json) · [Control results](../external/NEGATIVE_CONTROLS_RECEIPT.json)

The static checks and the full theorem check can be reproduced separately. [Verification commands](CI.md) · [Scope of the numerical proof](CONCRETE_ROWS_SOUND_ROADMAP.md)
