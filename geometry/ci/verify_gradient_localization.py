#!/usr/bin/env python3
"""Verify actual gradient interpolation, scaled cutoffs and cylinder absorption.

Cold-build 24 new modules, umbrella and eight pinned native modules;
reuse 474 byte-matched own modules and replay the complete own proof closure.
Principal scalar time/Hessian and gradient interior estimates are proved.
Uniform ellipticity-only constants, vector lower terms and geometry remain open.
"""
from pathlib import Path
import json
import sys
import verify_heat_Lsix as parent_checkpoint

checkpoint = parent_checkpoint.checkpoint
checkpoint.__doc__ = __doc__
checkpoint.NEW = ['BryantSymmetry.SchwartzPowers', 'BryantSymmetry.LsixProducts', 'BryantSymmetry.RealGradientInterpolation', 'BryantSymmetry.SchwartzRealImag', 'BryantSymmetry.WeightedGradientIdentity', 'BryantSymmetry.WeightedGradientEstimate', 'BryantSymmetry.LocalGradientInterpolation', 'BryantSymmetry.ComplexLocalGradient', 'BryantSymmetry.SmoothStepBounds', 'BryantSymmetry.SpatialCutoff', 'BryantSymmetry.SpatialCutoffBounds', 'BryantSymmetry.TemporalCutoff', 'BryantSymmetry.ProductSpaceDerivatives', 'BryantSymmetry.ParabolicCutoff', 'BryantSymmetry.ParabolicCutoffBounds', 'BryantSymmetry.RestrictedLpNorms', 'BryantSymmetry.ComplexParabolicCutoff', 'BryantSymmetry.CylinderLocalEstimates', 'BryantSymmetry.CylinderAbsorption', 'BryantSymmetry.GeometricIteration', 'BryantSymmetry.InteriorRadii', 'BryantSymmetry.CylinderInteriorHessian', 'BryantSymmetry.RestrictedHeatTime', 'BryantSymmetry.CylinderInteriorEstimate']
checkpoint.MUTATIONS = [('BryantSymmetry.WeightedGradientIdentity', 'wrong-weighted-integration-coefficient', '       5 * (∫ x, weightedGradientMain η f m x) := by', '       4 * (∫ x, weightedGradientMain η f m x) := by'), ('BryantSymmetry.RealGradientInterpolation', 'undersized-gradient-square-constant', '      5 * lpNorm f 6 volume * lpNorm (∂_{m} (∂_{m} f) : SchwartzMap E ℝ) 6 volume := by', '      4 * lpNorm f 6 volume * lpNorm (∂_{m} (∂_{m} f) : SchwartzMap E ℝ) 6 volume := by'), ('BryantSymmetry.ParabolicCutoffBounds', 'halved-cutoff-Hessian-cost', '(24 * smoothStepBound / (s-r)^2) * ‖v‖ * ‖w‖ := by', '(12 * smoothStepBound / (s-r)^2) * ‖v‖ * ‖w‖ := by'), ('BryantSymmetry.GeometricIteration', 'lost-geometric-error-sum', 'h 0 ≤ (8/7:ℝ) * u + 2*v := by', 'h 0 ≤ (8/7:ℝ) * u + v := by'), ('BryantSymmetry.InteriorRadii', 'wrong-inverse-radius-gap', '      4/(R-r)^2 * (4:ℝ)^n := by', '      2/(R-r)^2 * (4:ℝ)^n := by'), ('BryantSymmetry.CylinderAbsorption', 'overstated-Hessian-contraction', '      (1/8:ℝ) * heatSecondSixNormOn b f (parabolicCylinder t) +', '      (1/16:ℝ) * heatSecondSixNormOn b f (parabolicCylinder t) +'), ('BryantSymmetry.CylinderInteriorHessian', 'halved-interior-Hessian-cost', '(8 * heatInteriorAbsorptionConstant b A hA M / (R-r)^2)', '(4 * heatInteriorAbsorptionConstant b A hA M / (R-r)^2)'), ('BryantSymmetry.RestrictedHeatTime', 'halved-PDE-time-cost', 'lpNorm (Ω.indicator q) 6 volume + M * heatSecondSixNormOn b f Ω := by', 'lpNorm (Ω.indicator q) 6 volume + (M/2) * heatSecondSixNormOn b f Ω := by'), ('BryantSymmetry.CylinderInteriorEstimate', 'halved-inner-gradient-cost', '((32*heatInteriorAbsorptionConstant b A hA M+15+288*smoothStepBound)/(R-r))', '((16*heatInteriorAbsorptionConstant b A hA M+15+288*smoothStepBound)/(R-r))')]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.ParabolicLp.'
checkpoint.EXPECTED_ROOTS = ['real_schwartz_gradient_square', 'real_schwartz_gradient_epsilon', 'complex_schwartz_gradient_epsilon', 'weighted_gradient_identity', 'weighted_gradient_square', 'real_local_gradient_epsilon', 'complex_local_gradient_epsilon', 'heatFirstSixNormOn_interpolate', 'smoothStep_first_bound', 'smoothStep_second_bound', 'spatialCutoff_first_bound', 'spatialCutoff_second_bound', 'temporalCutoff_deriv_bound', 'parabolicCutoff_support', 'parabolicCutoff_time_bound', 'parabolicCutoff_space_bound', 'parabolicCutoff_space_second_bound', 'restricted_lpNorm_mono', 'cylinder_gradient_interpolation', 'cylinder_principal_localization', 'cylinder_hessian_feedback', 'geometric_iteration', 'interiorRadius_inverse_gap', 'cylinder_interior_hessian', 'restricted_heat_time', 'cylinder_interior_time_hessian', 'cylinder_interior_gradient']

if __name__ == '__main__':
    checkpoint.main()
    path = Path(sys.argv[sys.argv.index('--output')+1]).resolve()/'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(schema='r24-gradient-localization-checkpoint-v1',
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
        gradient_interpolation_and_nested_cylinder_absorption_proved=True,
        quantitative_parabolic_cutoffs_proved=True,
        principal_scalar_interior_time_Hessian_and_gradient_L6_proved=True,
        outer_derivative_norms_removed_from_principal_estimate=True,
        localization_and_absorption_proved=False,
        interior_vector_Wp21_from_C0_proved=False,
        normalized_field_compactness_proved=False,
        axial_invariance_of_soliton_blowdown_proved=False,
        geometric_scale_improvement_proved=False,
        user_objective_complete=False,
        larger_r24_objective_complete=False)
    path.write_text(json.dumps(receipt,indent=2)+'\n',encoding='utf-8',newline='\n')
    print(json.dumps(receipt),flush=True)
