#!/usr/bin/env python3
"""Verify heat test identification, constant SPD transfer and principal localization.

Cold-build thirteen new modules, umbrella and eight pinned native modules;
reuse 461 byte-matched own modules and replay the full own proof closure.
The localized estimate retains its first-derivative term. The complete
interior W6(2,1) estimate from C0 and its geometric application remain open.
"""
from pathlib import Path
import json
import sys
import verify_heat_Lsix as parent_checkpoint

checkpoint = parent_checkpoint.checkpoint
checkpoint.__doc__ = __doc__
checkpoint.NEW = ['BryantSymmetry.' + name for name in [
    'HeatTestOperator', 'HeatTestIdentity', 'LinearChangeLp', 'HeatLinearChange',
    'HeatMatrixOperator', 'HeatTestLpNorm', 'HeatCoefficientFreezing',
    'HeatCutoffIdentity', 'HeatCutoffLp', 'HeatLocalization',
    'HeatTestIdentification', 'HeatTimeEstimate', 'HeatParabolicFreezing',
]]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[0], 'wrong-time-Fourier-normalization',
     '𝓕 (heatTimeSchwartz f) q = ((2 * π * q.fst : ℝ) : ℂ)',
     '𝓕 (heatTimeSchwartz f) q = ((3 * π * q.fst : ℝ) : ℂ)'),
    (checkpoint.NEW[1], 'doubled-heat-test-Hessian',
     '      (spaceSecondSchwartz v w f).toLp 2 volume := by',
     '      2 • (spaceSecondSchwartz v w f).toLp 2 volume := by'),
    (checkpoint.NEW[2], 'lost-inverse-determinant',
     'L.toLinearEquiv.toLinearMap)⁻¹|', 'L.toLinearEquiv.toLinearMap)|'),
    (checkpoint.NEW[3], 'wrong-pullback-Hessian-direction',
     'heatPullback L (spaceSecondSchwartz (L v) (L w) f) := by',
     'heatPullback L (spaceSecondSchwartz (L v) (L v) f) := by'),
    (checkpoint.NEW[4], 'wrong-frame-matrix-product',
     'heatMatrixOperator b (B * B.transpose) f := by',
     'heatMatrixOperator b (B.transpose * B) f := by'),
    (checkpoint.NEW[6], 'lost-absorption-factor-two',
     'heatSecondSixNorm b f ≤ 2 * heatMatrixConstant b A hA *',
     'heatSecondSixNorm b f ≤ heatMatrixConstant b A hA *'),
    (checkpoint.NEW[7], 'lost-cutoff-cross-derivative',
     'heatProduct (∂_{heatSpaceDirection w} η) (∂_{heatSpaceDirection v} f) +',
     '0 +'),
    (checkpoint.NEW[8], 'halved-cutoff-gradient-cost',
     '6 * M * K1 * heatFirstSixNormOn b f Ω := by',
     '3 * M * K1 * heatFirstSixNormOn b f Ω := by'),
    (checkpoint.NEW[11], 'lost-time-estimate-factor-two',
     '(1 + 2 * (M + 1) * heatMatrixConstant b A hA) *',
     '(1 + (M + 1) * heatMatrixConstant b A hA) *'),
]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.ParabolicLp.'
checkpoint.EXPECTED_ROOTS = [
    'heatTimeSchwartz_fourier', 'heatLaplacianSchwartz_fourier',
    'heatTestOperator_fourier', 'heatHessSym_mul_heatTestSymbol',
    'heatHessianL2_heatTestOperator', 'heatTest_second_Lsix_bound',
    'eLpNorm_linear_change', 'Lp_bound_of_linear_change',
    'heatTest_heatPullback', 'heatFrame_second_Lsix_bound',
    'heatFrame_eq_matrix', 'heatMatrix_sqrt_mul_transpose',
    'heatMatrix_second_Lsix_bound', 'heatMatrix_second_sum_lpNorm',
    'heat_freezing_identity', 'heatFreezingError_bound',
    'heatVariable_second_Lsix_absorb', 'heatVariable_cutoff_identity',
    'heatCutoffError_Lsix', 'heat_localization_Lsix',
    'heatHessianLsix_heatTestOperator', 'compact_heat_test_identification',
    'heatVariable_time_second_Lsix_absorb', 'exists_heat_parabolic_freezing_radius',
]

if __name__ == '__main__':
    checkpoint.main()
    path = Path(sys.argv[sys.argv.index('--output')+1]).resolve()/'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(schema='r24-heat-localization-checkpoint-v1',
        test_heat_operator_identification_proved=True,
        test_identification_for_L2_and_full_L6_operators=True,
        compact_smooth_complex_test_adapter_proved=True,
        constant_SPD_to_identity_heat_Lp_transfer_proved=True,
        exact_Jacobian_cancellation_proved=True,
        principal_coefficient_freezing_and_absorption_proved=True,
        actual_cutoff_commutator_and_L6_bound_proved=True,
        principal_localization_with_outer_gradient_term_proved=True,
        compact_test_time_and_Hessian_L6_bound_proved=True,
        actual_coefficient_derivatives_give_parabolic_radius_proved=True,
        time_only_reflection_adjoint_identity_proved=True,
        marcinkiewicz_interpolation_for_one_lt_p_lt_two_proved=True,
        parabolic_strong_L6_proved=True,
        geometric_source_L6_common_chart_adapter_proved=False,
        common_chart_C2_to_all_actual_coefficient_bounds_proved=False,
        uniform_constant_from_ellipticity_bounds_proved=False,
        gradient_interpolation_and_nested_cylinder_absorption_proved=False,
        localization_and_absorption_proved=False,
        interior_vector_Wp21_from_C0_proved=False,
        normalized_field_compactness_proved=False,
        axial_invariance_of_soliton_blowdown_proved=False,
        geometric_scale_improvement_proved=False,
        user_objective_complete=False,
        larger_r24_objective_complete=False)
    path.write_text(json.dumps(receipt,indent=2)+'\n',encoding='utf-8',newline='\n')
    print(json.dumps(receipt),flush=True)
