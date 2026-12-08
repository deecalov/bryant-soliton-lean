# R5. Deriving the auxiliary geometric conditions

30 October 2026. `RegularGeometricSoliton N` has weaker input hypotheses than the initial class `GeometricSolitonCompetitor N`. Monotonicity, concavity, unboundedness and the extra derivative follow from the soliton equation and a regular normalized tip.

## Precise hypotheses

Metrics and potential in the general Cartesian coordinate system:

```text
g(x) = A(|x|²) δ + B(|x|²) x xᵀ,    F(x) = Fp(|x|²).
```

The remaining fields specify

- dimension `N≥3`;
- `CoefficientData A A1 A2 B B1 B2` specifies the derivatives of the coefficients, continuity of `A2`, nonvanishing of `A` and the gauge `A(s)+sB(s)=1`;
- a regular tip `A(0)=1` and `A>0`;
- Derivatives of potential `Fp'=F1`, `F1'=F2`;
- The current coordinate tensor equation `Ric(g)+Hess(g,F)=0` holds in all points.
- fixed scale `3*A1(0)=normalizedTipSlope N`.

No scalar ODEs, no `I=1`, no reconstruction of the profile, and no four additional conditions for the first R5 are assumed. The global radial map, rotational symmetry, scaling and normalization remain part of the assumptions made. The theorem does not imply that such a map exists for any given Riemann manifold.

## Regularity in H8

In the variable `s=r²`, write

```text
ξ=sA,   M=A+sA1,   H=M²/A,
K=[2A(2A1+sA2)-M A1]/A².
```

From the axial spherical component of the current tensor equation:

```text
2s M F1 = ξ K + (N-2)(H-1),
K = [2s M F1 - (N-2)(H-1)] / (sA).
```

At `s>0`, the denominator is negative. The right-hand side of the expression can already be differentiated with respect to its original derivatives. Therefore, `K` can be differentiated. Then

```text
A2 = [A² K - 4A A1 + M A1] / (2sA)
```

It provides differentiation `A2`. These are the theorems `RegularGeometricSoliton.profileSlope_differentiableAt` and `.regularity` in `GeometricSolitonRegular.lean`.

## Monotonicity in H3 and strict concavity in H4

The general lemma `positive_on_ray_of_deriv_pos_at_zero` selects the first zero of the continuous function, given that it has a positive initial value. To the left of this zero, the derivative cannot be positive. It’s sufficient that there are derivatives at the possible zeros; the continuity of the derivative itself is not required.

For `M`, we have `M(0)=1`. In the hypothetical first null point `H=0`, the spherical equation gives `ξK=N-2`. The theorem

```text
M+2sM'=H+ξK
```

Then, it requires `2sM'=N-2>0`. This contradicts the direction of the first zero achievement. Therefore, `M>0` is on the positive side of the spectrum.

At the top `K(0)=3A1(0)=normalizedTipSlope N<0`. To the first possible zero `K`, the identity `H'=MK` gives `H<1`. At the very zero point, the scalar equation derived from the tensor requires

```text
K' = M (N-2)(H-1)/(2ξ²) < 0,
```

It is incompatible with the first achievement of zero from below. Therefore, `K<0` is present everywhere, with `s>0`. The theorems `.area_increasing`, `.radial_concavity_strict`, and `.profile_lt_one` are located in `GeometricSolitonSigns.lean`.

## Unboundedness in H7

Let’s denote them as `φ(r)=r√A(r²)`, `u=φ'`, `v=(Fp(r²))'`. The actual derivatives and both singular equations have been verified.

```text
0<u≤1,   φ''=φK≤0,   v'=(N-1)K,
φ²K+(N-2)(u²-1)-φ u v=0.
```

Let’s assume that `φ≤B` is true when `r≥1` is true. Let’s also assume that `a=φ(1)>0` is true. Since `φ≥a` is true, the function `Q=v-(N-1)u/a` has a non-negative derivative. Therefore, `v≥-C` holds for some `C>0`. The spherical equation gives

```text
N-2 ≤ (N-2)u² + BC u ≤ (N-2+BC)u.
```

From this, given the assumed constraint `φ≤B`, a single positive lower bound `u≥δ=(N-2)/(N-2+BC)>0` is obtained. The function `φ-δr` does not decrease, which contradicts the constraint `φ`.

`φ(r)→∞` and `sA(s)=φ(√s)²→∞` have been obtained. The lower bound of `δ` is only used within the proof of the opposite claim. The global constant lower bound for the derivative of this singular solution is not stated.

These are `warp_unbounded_of_soliton`, `.warp_unbounded`, and `.area_unbounded` in `GeometricSolitonUnbounded.lean`. The argument uses a dimension of `N>2` and a soliton equation. A single metric for H7 is still not sufficient.

## Final theorem

`RegularGeometricSoliton.toCompetitor` fills all four additional fields of the first category with proven results. `RegularGeometricSoliton.unique` in `GeometricSolitonAutomatic.lean` then provides:

```text
gCart c.A c.B = gCart d.A d.B,
cartPathInf c.A c.B = cartPathInf d.A d.B,
∃ k, ∀ x, c.Fp (sq x) = d.Fp (sq x) + k.
```

Here `d : BryantSolitonData N`. All four consequences have been proven for any `N≥3` with the specified initial data. `exists_regularGeometricSoliton` confirms that there is no emptiness in the class of weaker sizes within the certified sizes `N=3,4,5,6`.

## Checks and links to the snapshots

Five new modules have undergone targeted testing using the installed Linux Lean 4.34.0-rc1. This is a development-level testing, with verified imports from the first R5 version. It’s not a new complete version of `leanchecker --fresh`.

In the 563 registry of declarations, 66 of them are public. Six new controls, T101–T106, are used to verify strict dimensional boundaries, the initial sign, the radial differential equation, the sign of potential comparison, the formula for restoring `A2`, and the freedom of the constant of potential. The complete set includes 107 controls and 48 basic modules.

The full status of a new image is determined by a separate receipt `.lake/r5-derived-full-20261030/GATE_RECEIPT.json`, its `gate.release_pass=true`, the complete set of sections, and the unchanged inputs. The target elaboration itself does not constitute a full PASS.

The first R5 had a different acceptance process `.lake/r5-full-20261030/R5_ACCEPTANCE.json`. Its exact 4713 source files were preserved until they were enhanced in `.lake/r5-first-source-20261030/portable-source.zip`, with SHA and CRC being checked as well. The historical R4 Linux fresh from 29 October refers only to the old `d16e594f`. The complete mass `RowsSound` on 103016 lines remains a separate task.
