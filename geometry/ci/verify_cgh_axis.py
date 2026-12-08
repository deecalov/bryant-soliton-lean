#!/usr/bin/env python3
"""Verify same-CGH axial defect decay, actual axis compactness and conditional identification.
Cold-build 19 new modules, umbrella and eight pinned native modules; reuse 626
byte-matched parent modules. Identification still requires three explicit
actual contraction limits. Neither full axial invariance nor R24 is closed.
"""
from pathlib import Path
import json
import sys
import verify_field_compactness as parent_checkpoint

checkpoint = parent_checkpoint.checkpoint
checkpoint.__doc__ = __doc__
checkpoint.NEW = ['BryantSymmetry.BracketPullback', 'BryantSymmetry.CGHBracketTransport', 'BryantSymmetry.SteadyCGHAxis', 'BryantSymmetry.FamilyAxisCoordinates', 'BryantSymmetry.CGHAxisCoordinates', 'BryantSymmetry.CGHAxisLp', 'BryantSymmetry.CGHAxisDecay', 'BryantSymmetry.CGHAxisFromSoliton', 'BryantSymmetry.NormalizedAxisEnergy', 'BryantSymmetry.SteadyAxisEnergy', 'BryantSymmetry.CGHAxisEnergy', 'BryantSymmetry.SteadyCGHAxisEnergy', 'BryantSymmetry.AxisLimitAlgebra', 'BryantSymmetry.CoordinateMetricEnergy', 'BryantSymmetry.SteadyAxisAsField', 'BryantSymmetry.CGHAxisBounds', 'BryantSymmetry.CGHAxisCompactness', 'BryantSymmetry.AxisBilinearLimit', 'BryantSymmetry.SteadyCGHAxisIdentification']
checkpoint.MUTATIONS = [('BryantSymmetry.BracketPullback', 'wrong-time-bracket-sign', '      -ε • deriv', '      ε • deriv'), ('BryantSymmetry.CGHBracketTransport', 'wrong-CGH-time-sign', '      -ε • deriv', '      ε • deriv'), ('BryantSymmetry.FamilyAxisCoordinates', 'positive-coordinate-defect', '    -ε • rawHeatTime', '    ε • rawHeatTime'), ('BryantSymmetry.CGHAxisDecay', 'nonzero-defect-limit', 'atTop (𝓝 0) := by', 'atTop (𝓝 1) := by'), ('BryantSymmetry.NormalizedAxisEnergy', 'wrong-Hamilton-energy-sign', ' x)+\n      r⁻¹*metricScalarAt', ' x)-\n      r⁻¹*metricScalarAt'), ('BryantSymmetry.AxisLimitAlgebra', 'lost-Hamilton-constant', 'qLim=C ∧ ρLim ≤ 0', 'qLim=0 ∧ ρLim ≤ 0'), ('BryantSymmetry.AxisLimitAlgebra', 'forced-positive-orientation', '(σ=1 ∨ σ = -1) ∧\n      v=', '(σ=1) ∧\n      v='), ('BryantSymmetry.CoordinateMetricEnergy', 'insufficient-component-bound', '≤ Real.sqrt (9*A*C) := by', '≤ Real.sqrt (A*C/4) := by'), ('BryantSymmetry.CGHAxisCompactness', 'forced-zero-axis-limit', 'Continuous v ∧\n        TendstoUniformly', 'Continuous v ∧ (∀ z, v z=0) ∧\n        TendstoUniformly'), ('BryantSymmetry.AxisBilinearLimit', 'zero-bilinear-energy', 'g z z=C ∧ h z z ≤ 0', 'g z z=0 ∧ h z z ≤ 0')]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.'
checkpoint.EXPECTED_ROOTS = ['VectorTransport.pullbackVector_bracket', 'VectorTransport.openVector_bracket', 'VectorTransport.pullbackVector_hasDerivAt', 'VectorTransport.pullbackVector_time_deriv', 'VectorTransport.pullbackVector_bracket_time', 'VectorTransport.cghPointTransfer', 'VectorTransport.cghSupVector_apply', 'VectorTransport.cghVector_bracket', 'VectorTransport.cghSupVector_bracket', 'VectorTransport.cghSupVector_hasDerivAt', 'VectorTransport.cghSupVector_time_deriv', 'VectorTransport.cghSupVector_bracket_time', 'VectorTransport.steadyNativeAxis', 'VectorTransport.steadyNativeVector_axis_bracket', 'VectorTransport.steadyCGHAxis', 'VectorTransport.steady_cgh_axis_bracket', 'ParabolicLp.vectorFamilyBracketEuclidean', 'ParabolicLp.vectorFamilyBracketEuclidean_eq', 'ParabolicLp.restricted_scaled_Lsix', 'CGHCoordinates.steady_cgh_axis_coordinates', 'CGHCoordinates.steady_cgh_axis_Lsix', 'CGHCoordinates.raw_time_component_le_TG', 'CGHCoordinates.steady_cgh_axis_defect_vanishes', 'CGHCoordinates.steady_normalization_scale_diverges', 'CGHCoordinates.steady_normalized_CGH_axis_defect', 'VectorTransport.normalizedSolitonAxis_inner', 'VectorTransport.normalizedSolitonMetric_scalar', 'VectorTransport.normalizedSolitonAxis_ricci', 'VectorTransport.normalizedSolitonAxis_energy', 'VectorTransport.normalizedSolitonAxis_ricci_bound', 'VectorTransport.compatibleSteadyMetric_eq', 'VectorTransport.compatibleSteadyPotential_eq', 'VectorTransport.steadyNativeAxis_energy_Ricci', 'VectorTransport.steadyNormalizedSeq_metric_scalar', 'VectorTransport.cghSupVector_inner', 'VectorTransport.cghSupMetric_scalar', 'VectorTransport.cghSupVector_ricci', 'VectorTransport.steady_cgh_axis_energy_Ricci', 'CylinderGradient.axis_scalar_limits', 'CylinderGradient.cylinder_null_vector', 'CylinderGradient.continuous_fixed_square', 'CylinderGradient.cylinder_limit_axis', 'VectorTransport.localVectorCoordinates_bound', 'VectorTransport.normalizedSolitonAxis_eq_vector', 'VectorTransport.steadyNativeAxis_eq_vector', 'VectorTransport.steadyNativeAxis_source_zero', 'VectorTransport.steadyNativeMetric_scalar_pos', 'VectorTransport.steady_cgh_axis_scalar_pos', 'VectorTransport.steady_cgh_axis_common_C0', 'VectorTransport.cghSupVector_zero', 'VectorTransport.steady_cgh_axis_countable_compactness', 'CylinderGradient.linear_eval_tendsto', 'CylinderGradient.bilinear_eval_tendsto', 'CylinderGradient.axis_bilinear_limits', 'VectorTransport.steady_cgh_axis_identification_of_limits']

if __name__ == '__main__':
    checkpoint.main()
    path = Path(sys.argv[sys.argv.index('--output')+1]).resolve()/'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(schema='r24-cgh-axis-checkpoint-v1',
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
        geometric_source_L6_common_chart_adapter_proved=True,
        noncompact_native_coordinate_heat_PDE_proved=True,
        normalized_vector_evolution_all_real_times_proved=True,
        actual_principal_inverse_metric_identification_proved=True,
        explicit_geometric_lower_coefficient_bounds_proved=True,
        geometric_data_to_analytic_coefficients_constructor_proved=True,
        inverse_metric_C0_oscillation_bound_proved=True,
        ancient_shifted_PDE_and_source_window_proved=True,
        complex_Euclidean_raw_operator_coordinate_adapter_proved=True,
        common_chart_C2_to_all_actual_coefficient_bounds_proved=True,
        actual_CGH_intrinsic_vector_PDE_proved=True,
        actual_CGH_complex_vector_PDE_proved=True,
        actual_chosen_eternal_flow_cross_model_conjugation_proved=True,
        actual_CGH_metric_extensions_analytic_spatial_bounds_proved=True,
        arbitrary_native_basis_operator_norm_bridges_proved=True,
        uniform_ellipticity_from_metric_inverse_entries_proved=True,
        geometric_family_Wsix_with_explicit_local_coefficient_inputs_proved=True,
        common_small_radius_from_uniform_principal_convergence_proved=True,
        sourceDomain_to_extended_metric_coordinate_germ_adapter_proved=True,
        automatic_actual_CGH_family_coefficient_package_proved=True,
        local_coefficient_measurability_derived=True,
        one_actual_sourceDomain_radius_and_tail_proved=True,
        original_soliton_data_to_actual_CGH_Wsix_proved=True,
        actual_normalized_metric_extensions_constructed=True,
        common_spatial_metric_C2_bounds_from_soliton_proved=True,
        common_inverse_connection_Dconnection_Ricci_bounds_proved=True,
        common_metric_time_Lipschitz_from_flow_proved=True,
        common_principal_time_Lipschitz_from_flow_proved=True,
        actual_metric_pullback_identity_on_open_neighborhoods_proved=True,
        same_CGH_vector_PDE_transport_proved=True,
        uniform_constant_from_ellipticity_bounds_proved=True,
        gradient_interpolation_and_nested_cylinder_absorption_proved=True,
        quantitative_parabolic_cutoffs_proved=True,
        principal_scalar_interior_time_Hessian_and_gradient_L6_proved=True,
        outer_derivative_norms_removed_from_principal_estimate=True,
        localization_and_absorption_proved=True,
        interior_vector_Wp21_from_C0_proved=True,
        local_smooth_system_Wsix_from_C0_proved=True,
        lower_mixing_matrix_terms_proved=True,
        genuine_normalized_source_L6_components_proved=True,
        normalized_field_common_chart_Wsix_conditional_application_proved=True,
        geometric_operator_common_chart_identification_proved=True,
        actual_normalized_field_Wsix_from_soliton_data_proved=True,
        parabolic_Morrey_equicontinuity_proved=True,
        sufficient_isotropic_spacetime_holder_exponent="1/3",
        sharp_anisotropic_C1_embedding_proved=False,
        actual_CGH_compactness_under_uniform_field_source_C0_bounds_proved=True,
        one_subsequence_for_countably_many_compacts_proved=True,
        agreement_of_limits_on_overlaps_proved=True,
        actual_original_fields_may_vary_with_sequence_index=True,
        ancient_normalized_axial_bracket_proved=True,
        original_chart_axial_defect_L6_identity_and_decay_proved=True,
        original_chart_axial_defect_genuine_L6_membership_proved=True,
        original_chart_axial_decay_fields_may_vary_with_index=True,
        axial_defect_transport_into_same_CGH_charts_proved=True,
        same_CGH_defect_genuine_L6_membership_and_decay_proved=True,
        normalization_scale_divergence_from_escape_proved=True,
        positive_Hamilton_axis_energy_and_Ricci_bound_in_same_CGH_proved=True,
        actual_axis_sequence_common_C0_bounds_derived=True,
        actual_axis_countable_local_compactness_without_C0_inputs_proved=True,
        nonzero_axis_identification_under_actual_contraction_limits_proved=True,
        one_global_sign_on_connected_limit_domain_proved=True,
        automatic_contraction_limits_for_constructed_axis_subsequence_proved=False,
        classified_cylinder_matched_to_same_halfLine_CGH_data_proved=False,
        unconditional_actual_CGH_nonzero_limit_axis_proved=False,
        normalized_field_compactness_proved=True,
        axial_invariance_of_soliton_blowdown_proved=False,
        geometric_scale_improvement_proved=False,
        user_objective_complete=False,
        larger_r24_objective_complete=False)
    path.write_text(json.dumps(receipt,indent=2)+'\n',encoding='utf-8',newline='\n')
    print(json.dumps(receipt),flush=True)
