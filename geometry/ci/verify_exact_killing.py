#!/usr/bin/env python3
"""Verify the exact-Killing downstream layer with its analytic inputs explicit.

Killing Bochner, potential conservation, commutation, completeness and a metric
rank-two transfer are proved. The actual triple and its end estimates are open;
mutual normalized so(3) brackets and the nonsymmetric O(3) endpoint are open.
"""
from pathlib import Path
import json
import sys

import verify_correctors as checkpoint

checkpoint.__doc__ = __doc__
checkpoint.NEW = [
    'BryantSymmetry.ProperFirstIntegralFlow', 'BryantSymmetry.KillingPotentialCommutation',
    'BryantSymmetry.KillingBochner', 'BryantSymmetry.RotationFrameRank',
]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[1], 'wrong-gradient-bracket-sign',
     '      g.inner x (VectorField.mlieBracket (model 3) W (potentialGradientSection g f) x) v := by',
     '      -g.inner x (VectorField.mlieBracket (model 3) W (potentialGradientSection g f) x) v := by'),
    (checkpoint.NEW[2], 'wrong-killing-bochner-sign',
     'Y = -ricciTensor g x Y (W x) := by', 'Y = ricciTensor g x Y (W x) := by'),
    (checkpoint.NEW[3], 'lost-positive-frame-bound',
     '(ha : 0 < a) (htan : ∀ i,', '(ha : 0 ≤ a) (htan : ∀ i,'),
]
checkpoint.EXPECTED_ROOTS = [
    'firstIntegral_constant_along_curve', 'complete_of_proper_firstIntegral',
    'potentialAction_eq_inner', 'killing_potentialAction_derivative',
    'killing_commutes_gradient_of_preserves_potential',
    'steady_killing_preserves_potential_of_commutes', 'steady_complete_of_preserves_potential',
    'killing_flat_nabla_skew', 'killing_flat_second_nabla_skew', 'killing_roughLap_inner',
    'killing_homogeneous_commutes_potentialGradient', 'correctedRotation_exact_properties',
    'correctedRotationFlow_preserves_potential', 'correctedRotationFlow_add',
    'span_eq_orthogonal_of_frame_bound', 'frame_bound_of_small_correction',
    'rank_two_of_small_correction', 'metric_rotation_span_rank_two',
    'correctedRotation_rank_two_on_high_levels',
]

if __name__ == '__main__':
    checkpoint.main()
    output = Path(sys.argv[sys.argv.index('--output') + 1]).resolve()
    path = output / 'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(
        schema='r24-exact-killing-downstream-checkpoint-v1',
        actual_corrected_rotation_triple_constructed=False,
        actual_end_frame_estimates_proved=False,
        actual_mutual_so3_brackets_proved=False,
        killing_bochner_identity_proved=True,
        homogeneous_killing_commutes_gradient_proved=True,
        homogeneous_killing_preserves_potential_proved=True,
        corrected_field_complete_from_source_and_defect_proved=True,
        global_smooth_corrected_flow_from_source_and_defect_proved=True,
        conditional_high_level_rank_two_transfer_proved=True,
        tensor_kernel_rigidity_proved=False,
        user_objective_complete=False,
    )
    path.write_text(json.dumps(receipt, indent=2)+'\n', encoding='utf-8', newline='\n')
    print(json.dumps(receipt), flush=True)
