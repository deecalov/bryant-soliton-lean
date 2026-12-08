#!/usr/bin/env python3
"""Check Gaussian Hessian cancellation and L2/source-Lp foundations.

Cold-build five new modules, the umbrella and four exact pinned native modules;
reuse 391 byte-matched own modules. Replay the own declaration closure.
The interior Wp(2,1) estimate from C0 data remains open in Lean.
"""
from pathlib import Path
import json
import sys
import verify_correctors as checkpoint

checkpoint.__doc__ = __doc__
checkpoint.NEW = ['BryantSymmetry.' + name for name in [
    'HeatHessianFarTime', 'HeatHessianNearTime', 'HeatHessianHormander',
    'HeatHessianL2Operator', 'ParabolicSourceLp',
]]
checkpoint.NATIVE_NEW = [
    ('DifferentialGeometry.Geometry.Connection.Laplacian.Scaling',
     'bf2f9a885be11db01cf78b0bed1cbec646b12e34aff416999316c9718efe29ec'),
    ('DifferentialGeometry.Geometry.Connection.Laplacian.Musical',
     '2c99eb387337c0c84ab40479f3899e3fb9d13d0b59fc1eeb417092a84a8d5972'),
    ('DifferentialGeometry.Analysis.Parabolic.Euclidean.HeatKernel.Hessian.Hormander',
     '19374f6ee4011bdbd37f9ecfdf500980962a960f45fc5581215509d7bd81869a'),
    ('DifferentialGeometry.Analysis.Parabolic.Euclidean.HeatKernel.Hessian.L2',
     'b7f34bc53896bd81e7619f298279f94fd55ccb0cfaab238e618e2a350582bdc5'),
]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[2], 'false-zero-hormander-bound',
     '∂(volume.prod volume))≤heatHessianHormanderConst V*‖v‖*‖w‖ := by',
     '∂(volume.prod volume))≤0 := by'),
    (checkpoint.NEW[3], 'false-zero-L2-operator-norm',
     '‖heatHessianL2Operator v w‖≤‖v‖*‖w‖ := by',
     '‖heatHessianL2Operator v w‖≤0 := by'),
    (checkpoint.NEW[4], 'false-nonzero-source-limit',
     'Tendsto (fun m => ‖q m‖) atTop (𝓝 0) := by',
     'Tendsto (fun m => ‖q m‖) atTop (𝓝 1) := by'),
]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.ParabolicLp.'
checkpoint.EXPECTED_ROOTS = [
    'heat_hessian_difference_far_control',
    'heat_hessian_difference_far_parabolic',
    'heat_hessian_nonpos', 'heatHessianTail_past_bound',
    'heat_hessian_difference_near_control',
    'heat_hessian_difference_near_parabolic',
    'heat_hessian_off_box_control', 'parabolic_heat_hessian_hormander',
    'heatHessianL2Operator', 'heatHessianL2Operator_norm',
    'memLp_and_norm_of_c0_bound', 'normalized_source_L6_vanishes',
]

if __name__ == '__main__':
    checkpoint.main()
    path = Path(sys.argv[sys.argv.index('--output')+1]).resolve()/'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(schema='r24-parabolic-lp-foundations-checkpoint-v1',
        actual_gaussian_hessian_hormander_proved=True,
        actual_heat_hessian_L2_bounded_linear_operator_proved=True,
        finite_window_source_Lp_from_C0_proved=True,
        normalized_source_L6_decay_proved=True,
        L2_operator_off_diagonal_kernel_identification_proved=False,
        parabolic_weak_type_one_one_proved=False,
        parabolic_strong_L6_proved=False,
        interior_vector_Wp21_from_C0_proved=False,
        normalized_field_compactness_proved=False,
        axial_invariance_of_soliton_blowdown_proved=False,
        geometric_scale_improvement_proved=False,
        user_objective_complete=False,
        larger_r24_objective_complete=False)
    path.write_text(json.dumps(receipt,indent=2)+'\n',encoding='utf-8',newline='\n')
    print(json.dumps(receipt),flush=True)
