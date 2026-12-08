# Metric uniqueness under corrected hypotheses and two proof strategies

Audit of 5 September 2026. This note revises the preliminary work on stage 6 and corresponds to R1/R5 in [ROADMAP.md](ROADMAP.md). R1 was implemented in `BryantVerification/BryantSolitonUniqueness.lean`, and the module passed `lake env lean --trust=0` on Windows without errors or warnings. On 30 October, the first R5 theorem derived all hypotheses for profile uniqueness from the geometric data of the stated competitor class. The metrics and distances agree and the potentials differ by a constant. The class is nonempty for N=3–6. [Theorems, precise hypotheses and verification](GEOMETRIC_COMPETITOR.md). The 30 October addendum derives all H3/H4/H7/H8 for `RegularGeometricSoliton` from the original regular tensor data and normalized tip. See [discharge of the hypotheses in Lean](GEOMETRIC_CONDITIONS.md). The argument for the first theorem and the reasons for these checks are recorded below.

**Correction** `h'(0)=3A'(0)`. The scale is fixed by `3*A1(0)=normalizedTipSlope n`. The original condition missing the factor three, the identification of completeness with `sA(s)→∞` and sufficiency of `C²` without a further regularity argument are all inadequate for the formal statement.

## 1. Uniqueness of the constructed objects

For `d₁ d₂ : BryantSolitonData N`, all the hypotheses from `NormalizedBryantProfile.unique_on_Ici` are contained in the fields `profile`. We obtain equations for the profiles in `[0,∞)` and slopes in `(0,∞)`. The values of the slopes are zero, which is consistent with the normal distribution.

A proven chain of steps in the process of reconstruction:

1. `profile_eq` gives the equality `h` and `p` on the closed ray; `reconRadius_eqOn`/`radius_eqOn` equals `reconRadius` there. The subintegral functions coincide on the corresponding intervals.
2. `inverse_eqOn` and `reconInv` coincide when the radius is non-negative. This coincides with the strictly monotonous behavior of `reconRadius` towards `Ici 0`.
3. `A_eqOn`/`B_eqOn`: the fields `radius` yield equality with `A` at `s>0`; at zero, it equals `A=1`. From `A+sB=1`, we get equality with `B` at `s>0`. Then, due to continuity, it equals zero.
4. `reconSlope_eqOn`/`F1_eqOn` and the fields of `potential` give equality of the potential derivatives on `(0,∞)`. `potential_sub_eq` applies the mean value theorem on `[0,s]` to obtain the exact formula `Fp₁(s)-Fp₂(s)=Fp₁(0)-Fp₂(0)` for `s≥0`.
5. `metric_eq`/`inverse_metric_eq` give equality of metrics for `ℝⁿ` and their inverses. `speed_eq` applies this equality to all curves. `distance_eq` applies it to the infimum of lengths. `potential_eq` expresses the result for potentials on `ℝⁿ`.

The goal is to achieve equality among the geometric objects, not their entire structures. In `s<0`, the coefficients can differ, because of `sq x≥0`. The additional potential constant is also not fixed.

The public result is `BryantSolitonData.unique`: equality of metrics, distances, and potentials, with precision up to a constant in one theorem. `BryantSpace.isometryEquiv d₁ d₂` represents isometry, which is identical at coordinates. The result does not require any new assumptions for `BryantSolitonData`. The existence of objects has already been proven in `N=3,4,5,6`. It does not classify any arbitrarily rotational-symmetric solitons.

The `T80a–d` controls the boundaries of the results: it prohibits equality of lengths at `s<0`. It is also necessary to standardize the second metric, as well as the additional constant of potential and the correct scale of distance. Connecting to the umbrella and `claims.json` ensures that 16 can be audited for new declarations. The results of integration are recorded in [roadmap](ROADMAP.md), section R1.

## 2. Notation and the scale factor

In the geometric reconstruction,

```text
s = r²,  ξ(s) = s A(s) = φ(r)²,
φ(r) = r sqrt(A(r²)),
φ'(r) = (A(s)+sA'(s))/sqrt(A(s)),
H(s) := h(ξ(s)) = (A(s)+sA'(s))²/A(s).
```

Let `A(0)=1`, `a=A'(0)`, `M(s)=A(s)+sA'(s)` be defined. Then `M(0)=1`, `M'(0)=2a`, `ξ'(0)=1` are also defined.

```text
H'(0) = 2*M(0)*M'(0)/A(0) - M(0)²*A'(0)/A(0)²
      = 4a-a = 3a,
h'(0) = H'(0)/ξ'(0) = 3a.
```

SymPy independently verified that `A=1+a*s+b*s²` = `H=1+3a*s+(a²+5b)*s²+O(s³)` and `(dH/ds)/(dξ/ds)|₀=3a`. In R2, a Lean-lemma `profile_tip_slope_eq_three` has been added, which proves this equality by differentiating on the right side. It is used to determine the positive curvature at the tip; see [POSITIVE_CURVATURE.md](POSITIVE_CURVATURE.md).

`bryantFirstIntegral_tendsto_tip` defines the limit for `-n(n-1)h'(0)/(n-2)²`. The individual level requires

```text
3 * A1 0 = normalizedTipSlope n = -(n-2)²/(n(n-1)).
```

At `n=3`, it is `A'(0)=-1/18` and `h'(0)=-1/6`. The previous condition `A'(0)=normalizedTipSlope n` would result in `I=3`. It only existed in the project of the future theorem; `exists_bryantCartesianSoliton_data` does not use it.

## 3. Hypotheses of the first theorem for a geometric competitor

Let `g=A(|x|²)δ+B(|x|²)xxᵀ`, potential `Fp(|x|²)`, `n∈{3,4,5,6}`.

| № | Hypothesis | Purpose |
|---|---|---|
| H1 | `CoefficientData A A1 A2 B B1 B2` | Derivatives, connectivity formulas, `A+sB=1` |
| H2 | `A(0)=1`, `A>0` | Vertex normalization and positive certainty |
| H3 | `A(s)+sA1(s)>0` under `s>0` | Strictly increasing `ξ(s)`, positive `φ'`, inversion |
| H4 | `H'(s)≤0` for `s>0`, `H=(A+sA1)²/A` | After replacing the variable `p≤0`, the physical branch |
| H5 | **`3*A1(0)=normalizedTipSlope n`** | The individual first integral after calculating the limit |
| H6 | Derivatives of potential and `Ric+Hess F=0` everywhere | Axial soliton equations |
| H7 | `Tendsto (fun s => s*A s) atTop atTop` | Image of `ξ([0,∞))=[0,∞)`. Parameter name `harea_unbounded` |
| H8 | A sufficient additional regularity on the positive semi-axis, or regarding the increase in that semi-axis. | Derivative of `p'` and `hsphDeriv` |

H8 needs to be closed. From H1, only `H∈C¹` is directly obtained. For example, `A∈C³` on the positive semi-axis is sufficient for `H∈C²`, and it allows for the change of variables. A weaker original regularity can be preserved if it is increased using soliton equations.

`familyResidual_of_cartesianSoliton` receives `hsphDeriv` with `ddh` as a premise. It does not prove the existence of this derivative. `bryantFirstIntegral_tendsto_tip` requires a derivative at the tip and at the boundary of `p→h'(0)`. These also need to be derived, including the right-hand argument or the continuation of the profile through zero.

### Why H7 alone does not express completeness

On `s≥0`, we take `A(s)=B(s)=1/(1+s)`. Then, `A+sB=1`, `φ(r)=r/√(1+r²)`, and `ξ=s/(1+s)→1` Although the radial length goes to infinity, the metric is complete regarding the argument of the Cauchy sequence’s boundedness and the positivity on compact spheres, as used in `CartesianDistance`. The coefficients are regular around the non-negative semi-axis; if necessary, they can be smoothly extended into the unused region of negative `s`.

This example contradicts the conclusion reached in H7 from a single complete set of regular geometric data and equations. The strengthening of R5 supports H7 from this complete set of data and equations. A counter-example from a single complete set of data does not contradict this conclusion. H3/H4/H7/H8 are no longer separate inputs of a weakly structured system.

## 4. The argument for a competitor

1. Prove the identities for `φ=r√A(r²)` and its derivatives. Obtain the radial and spherical equations through `axis_soliton_residuals`.
2. Close H8. If we increase the regularity, we need to write down the formula for the highest-order derivative at `r>0`, and check that the divisors are non-zero.
3. Move `ξ(s)=sA(s)` to H3/H7; construct `h,p` and prove that `h'=p` exists. Also, prove that `p'`, `familyResidual=0`, `h>0`, and `p≤0` exist. Additionally, prove that the slope at zero is regular and correct.
4. From the continuity of the first integral and the limit with **a factor of three**, it follows that `I=1` is also continuous. The continuity of `h` and `h(0)=1` must also be proven using theorems.
5. Apply `NormalizedBryantProfile.unique_on_Ici`.
6. Prove `r=reconRadius h (r²A(r²))` and establish equality of the metrics using the lemmas from section 1. The potentials differ by a constant.

Acceptance checks: The loss of three elements breaks the norm. An error in the branch symbol indicates physical problems. The validity of H7 is checked separately. The equality of the lengths at `s<0` is not included in the objective. For the selected signature, it is necessary to prove the existence of acceptable inputs, in order to eliminate empty classes among competitors.

## 5. The stronger geometric result

All the additional H3/H4/H7/H8 of the first class are now assigned to the arbitrary competitor `RegularGeometricSoliton`. They are not transferred from the constructed soliton. The proofs use the original coefficients, the tensor equation, and the normalized tip: bootstrap derivatives, two boundaries of the first zero, and the argument of the radius of the sphere.

The next interface `.toCompetitor` uses a reverse reduction that has already been verified. `.unique` ensures that the metrics and distances are equal, as well as that the potential is equal to the constant. The non-vacancy of the weak class is proven separately for N=3–6. [Theorems and verification](GEOMETRIC_CONDITIONS.md).

The global radial map, along with its calibration and fixed scale, remains part of the setup. Without any standardization, the conclusions must take into account the homothety. The transition from a random configuration to such a map is not demonstrated here.
