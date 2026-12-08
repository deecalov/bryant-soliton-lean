#!/usr/bin/env python3
"""Check joint density and actual weak (1,1) on all L1-intersection-L2 sources.

Cold-build seven new modules, the umbrella and eight exact pinned native
modules; reuse 438 byte-matched own modules. Replay the own proof closure.
The dependency overlay also works when its eight cold modules are cached.
"""
from pathlib import Path
import json
import sys
import verify_parabolic_weak_type as parent_checkpoint

checkpoint = parent_checkpoint.checkpoint
checkpoint.__doc__ = __doc__
checkpoint.NEW = ['BryantSymmetry.' + name for name in [
    'FiniteSupportL2L1', 'RectangularExhaustion', 'CompactL1L2Approximation',
    'BoxSourceTruncation', 'JointL1L2Density', 'WeakTypeL2Closure', 'HeatHessianWeakL1L2',
]]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[0], 'changed-finite-support-L1-bound',
     '≤finiteSupportL2Factor mu K hK hfin*‖hf.toLp f‖ := by',
     '≤0*‖hf.toLp f‖ := by'),
    (checkpoint.NEW[1], 'changed-plateau-value',
     '(hx : x ∈ exhaustionBox c r) : exhaustionPlateau c r x=1 := by',
     '(hx : x ∈ exhaustionBox c r) : exhaustionPlateau c r x=2 := by'),
    (checkpoint.NEW[3], 'changed-truncation-L2-limit',
     'atTop (𝓝 (hf.toLp f)) := by', 'atTop (𝓝 (0)) := by'),
    (checkpoint.NEW[4], 'changed-joint-approximation-error',
     'h2.toLp f-(hg.continuous.memLp_of_hasCompactSupport hc).toLp g‖≤eps := by',
     'h2.toLp f-(hg.continuous.memLp_of_hasCompactSupport hc).toLp g‖≤eps/4 := by'),
    (checkpoint.NEW[5], 'changed-weak-closure-constant',
     'mu {x | lam<‖F0 x‖}≤ENNReal.ofReal (C*mass/lam) := by',
     'mu {x | lam<‖F0 x‖}≤ENNReal.ofReal ((C/2)*mass/lam) := by'),
    (checkpoint.NEW[6], 'changed-extended-weak-constant',
     'ENNReal.ofReal ((4*heatHessianWeakConstant v w)*',
     'ENNReal.ofReal ((2*heatHessianWeakConstant v w)*'),
]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.ParabolicLp.'
checkpoint.EXPECTED_ROOTS = [
    'finite_support_L2_L1', 'exhaustionPlateau_one', 'exhaustionBox_eventually_mem',
    'exists_smooth_box_L1_L2_approx', 'boxSourceTruncation_tendsto_L2',
    'boxSourceTruncation_L1_error_vanishes', 'exists_joint_L1_L2_approx',
    'exists_joint_L1_L2_sequence', 'measure_norm_gt_L2_approx',
    'weak_one_one_closed_L2', 'heatHessianL2_weak_one_one_L1_L2',
]

if __name__ == '__main__':
    checkpoint.main()
    path = Path(sys.argv[sys.argv.index('--output')+1]).resolve()/'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(schema='r24-weak-L1-L2-checkpoint-v1',
        actual_joint_smooth_compact_L1_L2_density_proved=True,
        weak_distribution_bound_closed_under_L2_limit_proved=True,
        weak_type_for_all_L1_intersection_L2_proved=True,
        weak_type_source_class='all complex integrable sources with finite L2 norm on R x R3',
        weak_constant_unchanged_from_smooth_tests=True,
        geometric_source_L6_common_chart_adapter_proved=False,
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
