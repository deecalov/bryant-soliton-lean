#!/usr/bin/env python3
"""Check actual parabolic weak (1,1) for compact smooth complex sources.

Cold-build 29 new modules, the umbrella and eight exact pinned native modules;
reuse 409 byte-matched own modules. Replay the own declaration closure.
The all-L1-intersection-L2 extension, strong L6 and localization remain open.
"""
from pathlib import Path
import json
import sys
import verify_heat_kernel_bridge as parent_checkpoint

checkpoint = parent_checkpoint.checkpoint
checkpoint.__doc__ = __doc__
checkpoint.NEW = ['BryantSymmetry.' + name for name in [
    'RectangularSmoothCutoff', 'RectangularSourceL2', 'RectangularSmoothCover',
    'HeatHessianTestSource', 'RectangularHessianIntegral', 'HeatHessianRectangularSource',
    'HessianHormanderTranslation', 'HessianCancellationTail', 'RectangularMeanZero',
    'RectangularBadTail', 'ParabolicSpaceTimeCoordinates', 'ParabolicBoxGeometry',
    'ParabolicBoxSources', 'ParabolicBoxRefinement', 'ParabolicBoxAverages',
    'ParabolicStoppingPartition', 'PrepartitionIndicators', 'ParabolicGoodSource',
    'ParabolicGoodSourceL2', 'ParabolicSourceDecomposition', 'ParabolicExceptionalBoxes',
    'ParabolicRootBox', 'ParabolicCoordinateLift', 'ParabolicLpDecomposition',
    'ParabolicStoppingException', 'ParabolicBadImageTail', 'WeakTypeElementary',
    'ParabolicWeakType', 'HeatHessianComplexWeakType',
]]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[8], 'wrong-bad-source-mean',
     '(∫ p, rectangularBadSource mu c a b f p ∂mu)=0 := by',
     '(∫ p, rectangularBadSource mu c a b f p ∂mu)=1 := by'),
    (checkpoint.NEW[8], 'false-halved-cancellation-mass-bound',
     '      2*(∫ p in rectangularRegion c a b, ‖f p‖ ∂mu) := by',
     '      1*(∫ p in rectangularRegion c a b, ‖f p‖ ∂mu) := by'),
    (checkpoint.NEW[13], 'wrong-parabolic-child-volume-ratio',
     '    32*(volume (J : Set (Fin 4 → ℝ))).toReal=',
     '    16*(volume (J : Set (Fin 4 → ℝ))).toReal='),
    (checkpoint.NEW[18], 'false-halved-good-L2-bound',
     '      (32*lam)*boxAbsMass f I := by',
     '      (16*lam)*boxAbsMass f I := by'),
    (checkpoint.NEW[27], 'insufficient-exceptional-volume-constant',
     '  4096+128*(‖v‖*‖w‖)^2+',
     '  2048+128*(‖v‖*‖w‖)^2+'),
    (checkpoint.NEW[28], 'false-halved-complex-weak-bound',
     'ENNReal.ofReal ((4*heatHessianWeakConstant v w)*',
     'ENNReal.ofReal ((2*heatHessianWeakConstant v w)*'),
]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.ParabolicLp.'
checkpoint.EXPECTED_ROOTS = [
    'smoothRectangularSource_tendsto_L2', 'exists_smooth_rectangular_cover',
    'heatHessianL2_test_source', 'heatHessianL2_rectangular_source',
    'hessian_hormander_translated', 'canceled_hessian_tail_bound',
    'rectangularBadSource_mean_zero', 'rectangularBadSource_L1_bound',
    'heatHessianL2_rectangular_bad_tail',
    'parabolicSpaceTimeCoordinates_measurePreserving',
    'parabolicBoxRefinement_volume_ratio', 'exists_parabolic_stopping_partition',
    'stoppingGoodComplex_L2_bound', 'stopping_source_decomposition',
    'exists_parabolic_root', 'coordinateLift_L2_decomposition',
    'stoppingException_measure_bound', 'stopping_bad_image_tail',
    'heatHessianL2_weak_one_one_real', 'heatHessianL2_weak_one_one_complex',
]

if __name__ == '__main__':
    checkpoint.main()
    path = Path(sys.argv[sys.argv.index('--output')+1]).resolve()/'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(schema='r24-parabolic-weak-type-checkpoint-v1',
        actual_rectangular_source_kernel_extension_proved=True,
        actual_mean_zero_piece_L1_tail_proved=True,
        actual_finite_parabolic_stopping_partition_proved=True,
        actual_L2_good_bad_decomposition_proved=True,
        actual_exceptional_volume_bound_proved=True,
        parabolic_weak_type_one_one_on_real_tests_proved=True,
        parabolic_weak_type_one_one_on_complex_tests_proved=True,
        weak_type_source_class='compactly supported smooth complex sources on R x R3',
        weak_type_for_all_L1_intersection_L2_proved=False,
        adjoint_weak_type_proved=False,
        strong_L6_over_5_proved=False,
        parabolic_strong_L6_proved=False,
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
