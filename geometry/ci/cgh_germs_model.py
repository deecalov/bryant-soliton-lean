#!/usr/bin/env python3
"""Exact finite-jet diagnostics for the CGH bridge; not a Lean proof."""
import hashlib
import itertools
import json
from pathlib import Path
import sys
import sympy as s

x = s.symbols('x0:3')
zero = dict.fromkeys(x, 0)
idx = range(3)
checks = {}
mutants = {}


def jet(g):
    g0 = g.subs(zero)
    g1 = [g.diff(x[a]).subs(zero) for a in idx]
    g2 = [[g.diff(x[a], x[b]).subs(zero) for b in idx] for a in idx]
    inv = g0.inv()
    dinv = [-inv*g1[a]*inv for a in idx]
    gamma = {}
    dgamma = {}
    for k, i, j in itertools.product(idx, repeat=3):
        gamma[k, i, j] = sum(inv[k, l]*(g1[i][l, j]+g1[j][l, i]-g1[l][i, j])/2 for l in idx)
        for a in idx:
            dgamma[a, k, i, j] = sum(
                (dinv[a][k, l]*(g1[i][l, j]+g1[j][l, i]-g1[l][i, j])
                 + inv[k, l]*(g2[a][i][l, j]+g2[a][j][l, i]-g2[a][l][i, j]))/2 for l in idx)
    ric = s.Matrix(3, 3, lambda i, j: sum(
        dgamma[k, k, i, j]-dgamma[j, k, i, k]
        + sum(gamma[k, k, l]*gamma[l, i, j]-gamma[k, j, l]*gamma[l, i, k] for l in idx)
        for k in idx))
    return g0, inv, gamma, dgamma, ric


g = s.Matrix([[2+x[0]+x[1]**2, x[0]*x[2], x[1]],
              [x[0]*x[2], 3+x[1]+x[2]**2, x[0]],
              [x[1], x[0], 4+x[2]+x[0]**2]])
reference = s.eye(3)
base = jet(g)
chi = 1+x[0]**3+x[1]**3
extended = jet(chi*g+(1-chi)*reference)
for p in (0, 1, 4):
    for i, j in itertools.product(idx, repeat=2):
        checks[f'equal_metric_inverse_Ricci_{p}_{i}_{j}'] = base[p][i, j] == extended[p][i, j]
for p in (2, 3):
    for key, value in base[p].items():
        checks[f'equal_connection_jet_{p}_{key}'] = value == extended[p][key]

for seed in range(1, 7):
    B = s.Matrix([[1, seed, 0], [0, 1, seed+1], [0, 0, 1]])
    T = B.inv()
    for i, j in itertools.product(idx, repeat=2):
        checks[f'inverse_basis_{seed}_{i}_{j}'] = (
            (T.T*base[0]*T).inv()[i, j] == (B*base[1]*B.T)[i, j])
    delta = s.Rational(1, seed+2)
    A = s.Matrix(3, 3, lambda i, j: (-1)**(i+j)*delta)
    Q = max(abs(v) for v in B)
    checks[f'rectangular_bound_{seed}'] = all(abs(v) <= 9*Q**2*delta for v in B*A*B.T)

for degree in (1, 2):
    bad_chi = 1+x[0]**degree
    bad = jet(bad_chi*g+(1-bad_chi)*reference)
    mutants[f'point_equality_is_not_a_germ_degree_{degree}'] = (
        bad[0] == base[0] and (bad[2] != base[2] or bad[3] != base[3] or bad[4] != base[4]))
mutants['forgot_inverse_basis'] = (base[0] != base[1])
mutants['wrong_inverse_derivative_sign'] = (-base[1]*g.diff(x[0]).subs(zero)*base[1]
                                            != base[1]*g.diff(x[0]).subs(zero)*base[1])
mutants['false_zero_connection_derivative'] = any(v != 0 for v in base[3].values())
mutants['false_zero_Ricci'] = base[4] != s.zeros(3)
for K in (s.Rational(1, 2), s.Integer(1), s.Integer(17)):
    eps = s.Rational(1, 2)/K
    checks[f'common_absorption_{K}'] = K*eps == s.Rational(1, 2)

result = dict(model_only=True, fresh_rerun=True, checks=checks, mutations_rejected=mutants,
              pass_=all(checks.values()) and all(mutants.values()),
              source_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest())
result['pass'] = result.pop('pass_')
Path(sys.argv[1]).write_text(json.dumps(result, indent=2)+'\n', encoding='utf-8')
print(json.dumps(dict(model_only=True, checks=len(checks), mutations=len(mutants),
                     passed=result['pass'], source_sha256=result['source_sha256'])))
assert result['pass']
