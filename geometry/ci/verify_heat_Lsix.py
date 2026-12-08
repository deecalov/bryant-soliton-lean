#!/usr/bin/env python3
"""Check actual time adjoint, Marcinkiewicz interpolation and full L6 operators.

Cold-build sixteen new modules, umbrella and eight pinned native modules;
reuse 445 byte-matched own modules and replay the integrated proof closure.
Localization and the common-chart geometric source adapter remain open.
"""
from pathlib import Path
import json
import sys
import verify_weak_L1_L2 as parent_checkpoint

checkpoint = parent_checkpoint.checkpoint
checkpoint.__doc__ = __doc__
checkpoint.NEW = ['BryantSymmetry.' + name for name in [
    'OrthogonalFourierLp', 'TimeReflectionLp', 'HeatHessianAdjoint',
    'HeatHessianAdjointWeak', 'LayercakeMoments', 'MarcinkiewiczTails',
    'WeakStrongMoment', 'WeakStrongDistribution', 'MarcinkiewiczInterpolation',
    'HeatHessianInterpolation', 'SixDualTest', 'LsixDuality', 'HeatHessianLsix',
    'LpLtwoDomain', 'LpLtwoExtension', 'HeatHessianLpOperators',
]]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[1], 'lost-time-reflection-sign',
     '(timeReflection z).fst = -z.fst := rfl', '(timeReflection z).fst = z.fst := rfl'),
    (checkpoint.NEW[2], 'changed-multiplier-conjugation',
     '= star (heatHessSym v w z) := by', '= heatHessSym v w z := by'),
    (checkpoint.NEW[5], 'changed-high-tail-denominator',
     'ENNReal.ofReal (1 / (p - 1)) * ∫⁻ x,', 'ENNReal.ofReal (1 / p) * ∫⁻ x,'),
    (checkpoint.NEW[7], 'lost-distribution-factor-two',
     'ENNReal.ofReal ((2 * A) / t) *', 'ENNReal.ofReal (A / t) *'),
    (checkpoint.NEW[8], 'changed-interpolation-root',
     '^ (1 / p)) *', '^ (2 / p)) *'),
    (checkpoint.NEW[10], 'changed-dual-pairing',
     '‖inner ℂ g H‖ₑ = sixMomentTrunc g R ∧',
     '‖inner ℂ g H‖ₑ = 2 * sixMomentTrunc g R ∧'),
    (checkpoint.NEW[12], 'halved-strong-Lsix-constant',
     'ENNReal.ofReal (heatHessianInterpolationConstant v w) *',
     'ENNReal.ofReal (heatHessianInterpolationConstant v w / 2) *'),
    (checkpoint.NEW[15], 'halved-full-operator-norm',
     '‖heatHessianLsixOperator v w‖ ≤ heatHessianInterpolationConstant v w :=',
     '‖heatHessianLsixOperator v w‖ ≤ heatHessianInterpolationConstant v w / 2 :='),
]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.ParabolicLp.'
checkpoint.EXPECTED_ROOTS = [
    'orthogonalPullback_fourier', 'timeReflectionLp_involutive',
    'heatHessianL2Operator_adjoint', 'heatHessianAdjoint_weak_one_one_L1_L2',
    'moment_layercake', 'marcinkiewicz_high_tail', 'marcinkiewicz_low_tail',
    'weak_strong_moment_bound', 'weak_strong_distribution',
    'marcinkiewicz_interpolation', 'heatHessianL2_Lsix_fifths',
    'heatHessianAdjoint_Lsix_fifths', 'exists_six_dual_test',
    'L2_operator_Lsix_duality', 'heatHessianL2_Lsix',
    'lpLtwoDomain_dense', 'lpLtwoExtension_agrees',
    'heatHessianLsixOperator_norm', 'heatHessianLsixOperator_agrees',
    'heatHessianLsixFifthsOperator_norm', 'heatHessianLsixFifthsOperator_agrees',
    'heatHessianAdjointLsixFifthsOperator_agrees',
]

if __name__ == '__main__':
    checkpoint.main()
    path = Path(sys.argv[sys.argv.index('--output')+1]).resolve()/'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(schema='r24-heat-Lsix-checkpoint-v1',
        time_only_reflection_adjoint_identity_proved=True,
        adjoint_weak_type_proved=True,
        marcinkiewicz_interpolation_for_one_lt_p_lt_two_proved=True,
        strong_L6_over_5_proved=True,
        adjoint_strong_L6_over_5_proved=True,
        parabolic_strong_L6_proved=True,
        bounded_operators_on_all_L6_and_L6_over_5_constructed=True,
        agreement_on_every_L2_Lp_intersection_source_proved=True,
        nearest_adjoint_interpolation_duality_goal_complete=True,
        geometric_source_L6_common_chart_adapter_proved=False,
        test_heat_operator_identification_proved=False,
        constant_SPD_to_identity_heat_Lp_transfer_proved=False,
        common_chart_C2_to_all_actual_coefficient_bounds_proved=False,
        localization_and_absorption_proved=False,
        interior_vector_Wp21_from_C0_proved=False,
        normalized_field_compactness_proved=False,
        axial_invariance_of_soliton_blowdown_proved=False,
        geometric_scale_improvement_proved=False,
        user_objective_complete=False,
        larger_r24_objective_complete=False)
    path.write_text(json.dumps(receipt,indent=2)+'\n',encoding='utf-8',newline='\n')
    print(json.dumps(receipt),flush=True)
