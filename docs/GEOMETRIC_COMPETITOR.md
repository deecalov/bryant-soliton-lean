# R5. The geometric competitor and reverse reduction

Update of 30 October. In `RegularGeometricSoliton`, four auxiliary hypotheses of the first class are derived as theorems. See [derivation of the conditions and the stronger uniqueness theorem](GEOMETRIC_CONDITIONS.md). The original intermediate class is described below.

30 October 2026. The first R5 result establishes uniqueness in an explicitly defined geometric class. The metric coefficients determine the competitor's profile, from which the proof derives its ODE and the value of its first integral.

## Precise statement

Let `c : GeometricSolitonCompetitor N` and `d : BryantSolitonData N` be certified solitons of the same dimension. Theorem `c.unique d` states that:

```text
gCart c.A c.B = gCart d.A d.B,
cartPathInf c.A c.B = cartPathInf d.A d.B,
∃ k, ∀ x, c.Fp (sq x) = d.Fp (sq x) + k.
```

The constant is equal to `c.Fp 0 - d.Fp 0`. It has been separately proven that the inverse metrics are equal. The coefficients are only compared when `s≥0` is considered; the derivatives of the potentials are compared when `s>0` is considered. The continuations can differ when `s` is negative.

## Geometric input

The metrics and potential are defined in the general Cartesian coordinate system.

```text
g(x) = A(|x|²) δ + B(|x|²) x xᵀ,     F(x) = Fp(|x|²).
```

The structure of the competitor includes the following information and conditions:

| Condition | Role in the proof |
|---|---|
| `N≥3` | Unreduced normalization of the first integral |
| `CoefficientData A A1 A2 B B1 B2` | Derivatives, continuity `A2`, non-zero `A`, calibration `A+sB=1` |
| `A(0)=1`, `A>0` | A regular, normalized tip, and a positive coefficient |
| `Fp'=F1`, `F1'=F2` | Derivatives of the potential |
| `Ric(g)+Hess(g,F)=0` for every `x` | The tensor equation in the coordinate frame of the project |
| `A2` is differentiable at `s>0` | Additional derivatives for the inverse ODE |
| `M(s)=A(s)+sA1(s)>0` under `s>0` | Increasing radius of the spheres, and a positive branch |
| `K(s)≤0` under `s>0`, as given below | The condition of concavity in the metrics coefficients |
| `sA(s)→∞` | The complete set of coordinates for the area; individual conditions |
| `3*A1(0)=normalizedTipSlope N` | Fixes the scale |

The field of curvature uses a explicit expression.

```text
K(s) = [2 A(s) (2 A1(s)+s A2(s)) - (A(s)+s A1(s)) A1(s)] / A(s)².
```

For `φ(r)=r√A(r²)`, this expression is `φ''/φ`. In the proof of reducibility, it is used directly through the coefficients and the angular tensor equations. The full form of `sA(s)→∞` is not substituted in place of it.

The structure does not imply the use of `familyResidual=0`, `I=1`, `NormalizedBryantProfile`, the formula `reconInv`, or a match with `d`.

## The proof

1. `GeometricAreaCoordinate`: `ξ(s)=sA(s)` has `ξ'=M>0` as a parameter. It maps `[0,∞)` to itself, and allows for a continuous inverse operation. Its derivative, when `ξ` is positive, is equal to `1/M`.
2. `GeometricSolitonCompetitor`: `H(s)=M(s)²/A(s)` and `K(s)` have been determined. `H'=M K`, `H(0)=1`, and `K(0)=3 A1(0)` have also been verified.
3. `GeometricSolitonReduction`: From the radial and spherical components of the tensor equation, the following results were obtained.

   ```text
   2 F1 + 4 s F2 = (N-1) K,
   2 s M F1 = ξ K + (N-2)(H-1).
   ```

The second theorem can be differentiated into an open positive ray. The polynomial exception yields `familyResidual N ξ H K (K'/M)=0`. The derivative of the spherical equation is a proven consequence, and not a field of competitors.
4. `GeometricProfileTip`: From the right-hand sides, the limit of the first integral is calculated `-N(N-1)·3A1(0)/(N-2)²=1`. Any negative continuation of the opposite coordinate is not used.
5. `GeometricScalarProfile`: `h=H∘ξ⁻¹`, `p=K∘ξ⁻¹` have been determined. Continuity is established on the closed ray. `h(0)=1`, `h'=p` exist. The existence of `p'` is also confirmed. There’s also a second-order ODE, `h>0`, `p≤0`. The continuity of the first integral, along with its boundary conditions, results in `I=1`. Now, `NormalizedBryantProfile.unique_on_Ici` can be applied.
6. `GeometricSolitonUniqueness`: It has been proven that `reconRadius d.h (r² A(r²))=r` holds true for `r≥0`. The derivative on the left side is equal to 1, and the value at the top point is equal to 0. From this, we can reconstruct `A`, `B`, and the derivative of potential. The Lagrange’s theorem leaves exactly one constant value.
7. `GeometricSolitonWitness`: The class of competitors is empty for `N=3,4,5,6`. All additional conditions have been checked for the reconstructed model: regularity from C∞, unlimitedness from the opposite radius, concavity from the profile curvature, and scale from the tip derivative.

## Checks and their scope

Seven modules have undergone the targeted Linux compilation process using the Lean 4.34.0-rc1 framework. This process involves dependencies on the R4 image, as well as a separate directory called R5. This is a test for the new modules, and it’s separate from the full `leanchecker --fresh` process.

The registry contains 518 entries, of which 57 are public entries. Ten new controls, T94–T100, are used to check for unlimitedness, positive branches, the coefficient 3, the derivative of the highest order, the unit level, the equality region, the potential constant, the distance scale, and the sign of the reconstruction. The overall set consists of 101 controls and 44 base modules.

The full check uses `run_verification.ps1 -NegativeControls`. Its results are stored separately from the original data: `.lake/r5-full-20261030/GATE_RECEIPT.json`. The complete PASS refers only to images with matching hashes, and `gate.release_pass=true` refers to images with matching hashes as well.

## Connection with the stronger result

For a structure that is even weaker than `RegularGeometricSoliton`, all four properties have now been identified: monotony, strict concavity, unboundedness, and additional regularity. The constructor `.toCompetitor` allows the use of all first-class theorems. The justification and own acceptance of the enhanced image are handled in [GEOMETRIC_CONDITIONS.md](GEOMETRIC_CONDITIONS.md).

The global radial map, with calibration `A+sB=1`, the positive coefficient, the regular tip N≥3, and the scale remain as the original data. Without fixing the scale, the conclusion must take into account the homothety; the freedom of the additional potential constant is preserved.

The first R5 Windows PASS refers to the saved original image in `.lake/r5-first-source-20261030/portable-source.zip`. R4 PASS from 29 October refers to the previous `d16e594f`. The new sources have their own processing steps. The complete mass `RowsSound` on 103016 lines remains a separate task.
