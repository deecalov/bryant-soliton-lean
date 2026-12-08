#!/usr/bin/env python3
"""Cold-check actual whole-level capture, normalized vectors and source decay.

New modules and umbrella are built cold. Accepted byte-matched parent objects
are reused read-only; the entire integrated own-declaration closure is replayed.
Uniform convergence remains an input to the limit-transfer theorem. This
checkpoint does not prove compactness of normalized fields or scale improvement.
"""
from pathlib import Path
import json
import sys
import verify_correctors as checkpoint

checkpoint.__doc__ = __doc__
checkpoint.NEW = ['BryantSymmetry.' + name for name in [
    'WholeLevelSlab', 'CylinderPotentialControl', 'NeckPotentialDifferential',
    'NeckWholeLevel', 'SteadyWholeLevel', 'WholeLevelLimitTransfer',
    'NormalizedFieldBounds', 'NeckVectorNormalization', 'NeckSourceBounds',
]]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[0], 'false-empty-whole-level',
     '    {y | F y = c} ⊆ e \'\' {p : O | p.1.2 ∈ Ioo a b} := by',
     '    {y | F y = c} ⊆ ∅ := by'),
    (checkpoint.NEW[6], 'lost-normalized-amplitude-one',
     '≤ 1+B/((7/16:ℝ)^2*C) := by', '≤ B/((7/16:ℝ)^2*C) := by'),
    (checkpoint.NEW[6], 'wrong-source-scaling-exponent',
     'κ^(-(9/16:ℝ))*r^(-(1/32:ℝ)) := by',
     'κ^(-(9/16:ℝ))*r^((1/32:ℝ)) := by'),
    (checkpoint.NEW[7], 'doubled-actual-vector-norm',
     '= Real.sqrt (g.inner (W.embedding x) v v)/d := by',
     '= 2*Real.sqrt (g.inner (W.embedding x) v v)/d := by'),
]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.'
checkpoint.EXPECTED_ROOTS = [
    'LevelTransfer.whole_level_in_slab',
    'LevelTransfer.sphere_oscillation_of_differential_bound',
    'LevelTransfer.cylinder_potential_height_control',
    'LevelTransfer.exists_core_scalar_extension',
    'LevelTransfer.neckNormalizedPotential_differential',
    'LevelTransfer.neck_potential_covector_error',
    'LevelTransfer.neck_potential_height_control',
    'LevelTransfer.neck_whole_level_in_slab',
    'Symmetry.steady_whole_level_in_neck_slab',
    'Symmetry.steady_any_neck_whole_level_in_slab',
    'LevelTransfer.whole_level_bound_of_uniform_neck_limit',
    'Symmetry.steady_neck_sequence_captures_whole_levels',
    'Symmetry.steady_whole_level_bound_of_uniform_neck_limit',
    'Killing.steady_normalized_field_amplitude',
    'Killing.normalized_source_power_identity',
    'Killing.normalized_source_bound',
    'Killing.normalized_source_decay_tendsto_zero',
    'LevelTransfer.neckVectorAt_transport',
    'LevelTransfer.normalizedNeckVectorAt_norm',
    'LevelTransfer.normalizedNeckVectorAt_reference_bound',
    'LevelTransfer.normalizedNeckSourceAt_reference_bound',
    'Symmetry.steady_neck_potential_lower_window',
    'Symmetry.steady_neck_inverse_scale_tendsto_atTop',
    'Symmetry.steady_normalized_neck_sources_vanish',
]

if __name__ == '__main__':
    checkpoint.main()
    output = Path(sys.argv[sys.argv.index('--output')+1]).resolve()
    path = output/'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(
        schema='r24-whole-level-transfer-checkpoint-v1',
        unchanged_steady_soliton_input=True,
        actual_whole_level_capture_proved=True,
        every_sufficiently_accurate_neck_supported=True,
        whole_level_transfer_from_uniform_limit_proved=True,
        actual_normalized_vector_pullback_and_norm_proved=True,
        normalized_sublevel_amplitude_proved=True,
        actual_neck_potential_scale_lower_bound_proved=True,
        normalized_C0_source_vanishing_on_entire_cores_proved=True,
        normalized_field_compactness_proved=False,
        source_operator_covariance_proved=False,
        vector_cylinder_pde_splitting_proved=False,
        full_vector_cylinder_estimate_proved=False,
        geometric_scale_improvement_proved=False,
        original_nonsymmetric_classification_proved=False,
        user_objective_complete=False,
    )
    path.write_text(json.dumps(receipt, indent=2)+'\n', encoding='utf-8', newline='\n')
    print(json.dumps(receipt), flush=True)
