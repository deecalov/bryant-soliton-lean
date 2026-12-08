# Results and open questions

The fixed Bryant metric and potential satisfy spatial noncollapsing. Every member of the class is related to this model by a positive metric scaling and an additive shift of the potential. [Theorem statement](R24_CLASSIFICATION_FOR_REVIEW.md)

| Question | Verified result | Remaining work |
| --- | --- | --- |
| All atlas rectangles | External p96 arithmetic passed all 272,529 rectangles. Lean verified six bounds on each of 210 rectangles. | Supply the kernel witnesses for the complete arithmetic replay. |
| Complete CSV text | Lean parsed 1,281 selected model records. It verified conditional assembly of 103,016 records from 202 blocks. | Prove parsing and byte count for every block. |
| A numerical noncollapsing constant | A positive constant exists for the fixed model. | Derive and verify an explicit numerical lower bound for volumes of curvature-controlled balls. |

[Atlas data and commands](CONCRETE_ROWS_SOUND_ROADMAP.md) · [Spatial noncollapsing](../geometry/src/BryantKappa/Static.lean) · [Model membership](../geometry/model/BryantModelMembership.lean)
