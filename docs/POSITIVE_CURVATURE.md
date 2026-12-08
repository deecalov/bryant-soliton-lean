# R2. Strict profile inequalities and positive curvature

6 September 2026. For every `d : BryantSolitonData N` with `SupportedBryantDimension N` (that is, `N=3,4,5,6`), the following results hold:

- `d.strict_signs` gives `0 < h(ξ) < 1` and `p(ξ) < 0` for `ξ>0`;
- `d.sectional_curvature_pos` gives positive sectional curvature on every plane `LinearIndependent ℝ ![u,v]` at every point `x`;
- `d.ricci_pos` gives positivity of the Ricci quadratic form on every nonzero vector at every point, including the tip `x=0`.

The results follow from the existing fields of `BryantSolitonData`. The scalar argument applies to every normalized profile under `n>2`. The final geometric theorem uses reconstruction in the four supported dimensions. At `ξ=0` one has `h(0)=1`, so the strict upper inequality applies away from that point.

## From weak to strict inequalities

`BryantProfileStrict.lean` uses `p≤0` for the antitone of `h` with respect to `[0,∞)`. The negative derivative at the tip gives `h(t)<1`, with a small positive value of `t`. This antitone is transferred to any `ξ>0`. If `p(ξ)=0`, then `ξ` is a local maximum of `p`, and also of `p'(ξ)=0`. The substitution in `familyResidual=0` contradicts `n>2`, `ξ>0`, and `0<h(ξ)<1`. Additionally, a strict antitone of `height_strictAnti` is also exported.

## Relation to the coordinate tensor

Let `s=|x|²`, `ξ=s A(s)`, `g=A δ+B x xᵀ`, `A+sB=1` be given. `CartesianRiemann.lean` calculates all the components of the existing `riemann`, and then its combined value `ricci`, using a closed-form connection formula. For the connection coefficients `P,Q,R`, the following values are introduced:

```text
C = Q - P + s P Q,
D = 2 Q' + Q² + s Q R - R,
E = 2 P' - P² - s P R - R.
```

`CartesianCurvatureCoefficients.lean` derives from the reconstruction

```text
C = (1-h(ξ))/s,       K := C-sE = -p(ξ)       (s>0),
D+B C = -A E.
```

The orbital sectional curvature is equal to `C/A=(1-h(ξ))/ξ`, while the radial curvature is equal to `K`. Their positivity is transferred to any plane using an explicit tensor formulation, without the need to choose an axis or a hypothesis regarding the position of the plane.

## An arbitrary plane

For the Euclidean scalar product, let’s denote it as

```text
H = |u|² |v|² - <u,v>²,
W = <x,u>² |v|² + <x,v>² |u|² - 2 <x,u><x,v><u,v>.
```

`CartesianPlaneAlgebra.lean` proves `H>0` for an independent pair, and `0≤W≤sH` is proven using the determinants of matrices with two and three vectors. In `CartesianSectional.lean`, exactly `g(R(u,v)v,u)` and the denominator `g(u,u)g(v,v)-g(u,v)²` are defined. In `s>0`, they are equal to each other.

```text
A C H - A E W = A C (H-W/s) + A K (W/s),
A² H + A B W = A² (H-W/s) + A (W/s).
```

Both of these quantities are positive. This is because `A,C,K>0`, which is a sum of non-negative weights, has a sum equal to `H>0`. Division results in a positive sectional curvature. Similarly, the Ricci bundle has positive Euclidean eigenvalues `(N-1)K` in the radial direction, and `(N-2)C+A K` in the directions parallel to the sphere. The proof of `ricci_pos` uses the same Cauchy–Buneykovskiy estimate, and it applies to every non-zero vector.

## The tip and the scale factor

The formulas involving division by `s` are used only when `s>0` is true. Lemma `profile_tip_slope_eq_three` differentiates right-hand sides when `(A+sA')²=A h(sA)` is zero, and it proves `h'(0)=3A'(0)`. From `curvatureC_at_tip`, it follows that `C(0)=-3A'(0)=-h'(0)>0`. Similarly, when `s=0` is true, then `K=C`, `A=1`, and `W=0` are also true. Therefore, the sectional curvature at the tip is equal to `-normalizedTipSlope N`, and the Ricci curvature is equal to `(N-1)` times this constant, multiplied by the Euclidean norm squared.

`BryantPositiveCurvature.lean` reconstructs the package `C²` of coefficients from the profile `d`. It proves that the metrics and their inverse metrics are exactly equal to those of this package. The values of any arbitrary extensions `A,B` at `s<0` do not need to be compared. The existing regularity is sufficient for R2. The public infinity smoothness and homomorphism with Euclidean space remain as R3.

## Verification and scope

Six modules add 56 auditable declarations. The registry contains 413 entries, of which 39 are public entries. `T81a–T86b` (13 units) are used to check the range of strict signs, the direction of inequalities, the dimension of tensors and determinants, the multipliers `N-1` and `3`, as well as the independence of pairs and the non-zero nature of vectors. In total, there are 81 checks and 32 basic modules.

The modules have passed the direct verification `--trust=0`. The integration results are stored in `.lake/r2-integration/`; the complete results are stored separately in `.lake/r2-full/GATE_RECEIPT.json`. For full acceptance, `gate.release_pass=true` is required. The inputs must remain unchanged, and the associations between the embedded audits must be consistent. The recorded results should not deviate from the verified original sources.

The curvature here refers to the coordinate tensor of the project, which has been proven to have a certain characteristic through the commutation of covariant derivatives and covariance. There is no claim to be able to identify it with the curvature tensor of the manifold, which does not appear in the established Mathlib API. The classification of any arbitrary geometric candidate remains R5; the complete numerical `RowsSound` remains a separate branch and has not become a new premise for R2.

The integration gate R2 in Windows: **PASS**, 2026-09-06T15:47:34+03:00 — 2026-09-06T15:58:41+03:00, 667.1. The library, AXLE_CHECK, all 413 records are under `--trust=0`. Main, 81/81 control, and 32/32 basic modules have been processed. All 13 new controls have been rejected. There are no new warnings (1973 remains in its original position). There are no errors; the input images match up, `gate=0`, `summary=0`. Run ID: `65916d1d-18ef-4e98-8006-b9e28182b6fc`. This is a partial execution; the final acceptance is stored separately in `.lake/r2-full/GATE_RECEIPT.json`.
