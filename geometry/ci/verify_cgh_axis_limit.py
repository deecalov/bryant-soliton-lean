#!/usr/bin/env python3
"""Verify the unconditional identification of the actual limit axis in the same CGH charts.
Cold-build 8 new modules, umbrella and eight pinned native modules; reuse 645
byte-matched parent modules. The three contraction limits are derived, the R21
cylinder is classified on the same half-line data and the nonzero limit axis is
identified, with one sign on connected compacts of one chart cylinder. Sign
consistency across charts, the weak bracket limit, axial invariance and R24 are open.
"""
from pathlib import Path
import json
import sys
import verify_cgh_axis as parent_checkpoint

checkpoint = parent_checkpoint.checkpoint
checkpoint.__doc__ = __doc__
checkpoint.NEW = ['BryantSymmetry.HalfLineLimitFlow', 'BryantSymmetry.SteadyHalfLineCylinder', 'BryantSymmetry.ShrinkingCylinderAxis', 'BryantSymmetry.LocalCoordinateContractions', 'BryantSymmetry.StandardCoefficientConvergence', 'BryantSymmetry.CGHContractionLimits', 'BryantSymmetry.SteadyCGHAxisLimit', 'BryantSymmetry.SteadyCGHAxisSign']
checkpoint.MUTATIONS = [('BryantSymmetry.HalfLineLimitFlow', 'wrong-limit-base-scalar', 'PointedFlowScalarAtBase (halfLineLimitFlow Phi co hD) 1 := by', 'PointedFlowScalarAtBase (halfLineLimitFlow Phi co hD) 2 := by'), ('BryantSymmetry.SteadyHalfLineCylinder', 'wrong-cylinder-mark', 'e (mark, 0) = P.basepoint ∧\n      ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =\n        scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)) := by\n  let F := steadyPointed h p', 'e (mark, 1) = P.basepoint ∧\n      ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =\n        scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)) := by\n  let F := steadyPointed h p'), ('BryantSymmetry.SteadyHalfLineCylinder', 'frozen-time-limit-metric', 'e (mark, 0) = P.basepoint ∧\n      ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =\n        scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)) := by\n  let F := steadyPointed h p', 'e (mark, 0) = P.basepoint ∧\n      ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf 0) e =\n        scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)) := by\n  let F := steadyPointed h p'), ('BryantSymmetry.ShrinkingCylinderAxis', 'forced-positive-shrinking-orientation', '∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ v = (0, σ * Real.sqrt C) ∧ v ≠ 0 := by\n  rw [scalarOneShrinkingCylinder_ricci] at hR', '∃ σ : ℝ, (σ = 1) ∧ v = (0, σ * Real.sqrt C) ∧ v ≠ 0 := by\n  rw [scalarOneShrinkingCylinder_ricci] at hR'), ('BryantSymmetry.ShrinkingCylinderAxis', 'doubled-shrinking-Ricci', '      (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner p.1 v.1 w.1 := by\n  rw [scalarOneShrinkingCylinderMetric_eq_cylinderMetric, ricciTensor_cylinderMetric,', '      2 * (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner p.1 v.1 w.1 := by\n  rw [scalarOneShrinkingCylinderMetric_eq_cylinderMetric, ricciTensor_cylinderMetric,'), ('BryantSymmetry.LocalCoordinateContractions', 'wrong-Ricci-contraction-sign', '    (localRicciEndomorphism g α y u) ⬝ᵥ (localMetricMatrix g α y).mulVec v =\n      ricciTensor g ((extChartAt (model 3) α).symm y)', '    -((localRicciEndomorphism g α y u) ⬝ᵥ (localMetricMatrix g α y).mulVec v) =\n      ricciTensor g ((extChartAt (model 3) α).symm y)'), ('BryantSymmetry.StandardCoefficientConvergence', 'reference-metric-as-matrix-limit', '(𝓝 (localMetricMatrix (g t) α y k l)) := by', '(𝓝 (localMetricMatrix R α y k l)) := by'), ('BryantSymmetry.CGHContractionLimits', 'doubled-energy-limit', '(𝓝 ((supMetric (co.gInf c.1)).inner x Z Z)) ∧', '(𝓝 (2*(supMetric (co.gInf c.1)).inner x Z Z)) ∧'), ('BryantSymmetry.CGHContractionLimits', 'doubled-scalar-limit', 'atTop (𝓝 (metricScalarAt (co.gInf (shiftedRealCoordinates b (-1) y₀ z).1)', 'atTop (𝓝 (2 * metricScalarAt (co.gInf (shiftedRealCoordinates b (-1) y₀ z).1)'), ('BryantSymmetry.SteadyCGHAxisLimit', 'lost-Hamilton-energy-of-limit', '((extChartAt (model 3) α).symm (shiftedRealCoordinates b (-1) y₀ z).2) w) = C ∧', '((extChartAt (model 3) α).symm (shiftedRealCoordinates b (-1) y₀ z).2) w) = 0 ∧'), ('BryantSymmetry.SteadyCGHAxisLimit', 'zero-limit-axis', '(∀ k, v z k = (w k : ℂ)) ∧ w ≠ 0 ∧', '(∀ k, v z k = (w k : ℂ)) ∧ w = 0 ∧'), ('BryantSymmetry.SteadyCGHAxisLimit', 'forced-positive-limit-orientation', '∃ τ : ℝ, (τ = 1 ∨ τ = -1) ∧\n                r17EuclideanEquiv', '∃ τ : ℝ, (τ = 1) ∧\n                r17EuclideanEquiv'), ('BryantSymmetry.SteadyCGHAxisSign', 'doubled-axial-height-differential', 'w))).2 := by\n  let q : N :=', 'w))).2 * 2 := by\n  let q : N :='), ('BryantSymmetry.SteadyCGHAxisSign', 'lost-square-root-in-common-sign', '          ((0, τ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel\n            (e.symm ((extChartAt (model 3) α).symm (y z)))) := by\n  by_cases hne', '          ((0, τ * C) : TangentSpace SpatialNeckCylinderModel\n            (e.symm ((extChartAt (model 3) α).symm (y z)))) := by\n  by_cases hne'), ('BryantSymmetry.SteadyCGHAxisSign', 'forced-positive-common-sign', '    ∃ τ : ℝ, (τ = 1 ∨ τ = -1) ∧ ∀ z,\n      r17EuclideanEquiv', '    ∃ τ : ℝ, (τ = 1) ∧ ∀ z,\n      r17EuclideanEquiv')]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.'
checkpoint.EXPECTED_ROOTS = ['Symmetry.halfLineLimitFlow', 'Symmetry.halfLineLimitFlow_metric', 'Symmetry.halfLineLimitMaps', 'Symmetry.halfLineLimitMaps_map', 'Symmetry.halfLine_canonical_convergence', 'Symmetry.halfLineLimitFlow_klim', 'Symmetry.halfLineLimitFlow_ancient', 'Symmetry.steadyNormalizedSeq_klim', 'Symmetry.steady_halfLine_limit_ancient', 'Symmetry.steady_halfLine_limit_cylinder', 'Symmetry.steady_normalized_cylindrical_extensions', 'CylinderGradient.scalarOneShrinkingCylinderMetric_eq_cylinderMetric', 'CylinderGradient.scalarOneShrinkingCylinder_ricci', 'CylinderGradient.scalarOneShrinkingCylinder_ricci_nonneg', 'CylinderGradient.scalarOneShrinkingCylinder_null_vector', 'CylinderGradient.scalarOneShrinkingCylinder_limit_axis', 'CylinderGradient.classified_cylinder_null_vector', 'CylinderGradient.classified_cylinder_axis_vector', 'CylinderGradient.classified_cylinder_axis_at', 'VectorTransport.localMetricMatrix_bilinear', 'VectorTransport.localRicci_bilinear', 'VectorTransport.trivFromE_localVectorCoordinates', 'VectorTransport.local_inner_coordinates', 'VectorTransport.local_ricci_coordinates', 'VectorTransport.tendsto_dotProduct_mulVec', 'VectorTransport.tendsto_bounded_linear_apply', 'CGHCoordinates.standard_metric_matrix_tendsto', 'CGHCoordinates.standard_Ricci_endomorphism_tendsto', 'CGHCoordinates.cgh_extended_metric_matrix_tendsto', 'CGHCoordinates.cgh_extended_Ricci_endomorphism_tendsto', 'CGHCoordinates.cgh_common_coefficients_eventually_ext', 'CGHCoordinates.cgh_common_chart_point', 'CGHCoordinates.cgh_scalar_tendsto', 'CGHCoordinates.cgh_contraction_limits', 'VectorTransport.supMetric_ricci', 'VectorTransport.steady_cgh_axis_limit_energy_Ricci', 'VectorTransport.steady_normalized_CGH_axis_limit', 'VectorTransport.chartAxialHeight', 'VectorTransport.chartAxialHeight_contDiffOn', 'VectorTransport.mfderiv_symm_mfderiv', 'VectorTransport.chartAxialHeight_fderiv', 'VectorTransport.classified_axis_one_sign', 'VectorTransport.steady_normalized_CGH_axis_limit_oriented']

if __name__ == '__main__':
    checkpoint.main()
    path = Path(sys.argv[sys.argv.index('--output')+1]).resolve()/'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(schema='r24-cgh-axis-limit-checkpoint-v1',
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
        sufficient_isotropic_spacetime_holder_exponent='1/3',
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
        automatic_contraction_limits_for_constructed_axis_subsequence_proved=True,
        classified_cylinder_matched_to_same_halfLine_CGH_data_proved=True,
        unconditional_actual_CGH_nonzero_limit_axis_proved=True,
        normalized_field_compactness_proved=True,
        halfLine_limit_is_kappa_limit_flow_on_same_CGH_maps_proved=True,
        actual_R21_shrinking_cylinder_Ricci_and_axis_proved=True,
        metric_and_Ricci_coefficients_converge_in_fixed_limit_chart_proved=True,
        scalar_curvature_limit_from_canonical_convergence_proved=True,
        one_sign_on_connected_compacts_of_one_chart_cylinder_proved=True,
        sign_consistency_across_charts_proved=False,
        weak_limit_of_axial_commutator_proved=False,
        chart_gluing_proved=False,
        axial_invariance_of_soliton_blowdown_proved=False,
        geometric_scale_improvement_proved=False,
        user_objective_complete=False,
        larger_r24_objective_complete=False)
    path.write_text(json.dumps(receipt,indent=2)+'\n',encoding='utf-8',newline='\n')
    print(json.dumps(receipt),flush=True)
