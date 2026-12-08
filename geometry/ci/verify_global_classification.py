#!/usr/bin/env python3
"""Audit the reflection-extension theorem and Lie-integration prerequisites.

The full action extends a supplied SO(3)-equivariant surjective development.
Actual Lie integration, descent from SU(2), smoothness of the extended action,
the native-to-R14 dictionary and the original nonsymmetric endpoint are open.
"""
from pathlib import Path
import json
import sys

import verify_correctors as checkpoint

checkpoint.__doc__ = __doc__
checkpoint.NEW = [
    'BryantSymmetry.OrthogonalPairExtension',
    'BryantSymmetry.OrthogonalDevelopmentExtension',
    'BryantSymmetry.KillingIntegrationPrerequisites',
]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[0], 'wrong-reflection-determinant',
     'Matrix.det (pairReflectionMatrix n) = -1 := by',
     'Matrix.det (pairReflectionMatrix n) = 1 := by'),
    (checkpoint.NEW[1], 'lost-two-point-agreement',
     '      D.orthogonalHom Q q = D.rotations R q := by',
     '      D.orthogonalHom Q q = D.rotations R p := by'),
    (checkpoint.NEW[1], 'lost-positive-local-radius',
     'theorem orthogonalHom_injective_of_local_injective {r : ℝ} (hr : 0 < r)',
     'theorem orthogonalHom_injective_of_local_injective {r : ℝ} (hr : 0 ≤ r)'),
]
checkpoint.EXPECTED_ROOTS = [
    'exists_normal_to_pair', 'pairReflection_denominator_ne_zero', 'pairReflection_columns',
    'pairReflection_det', 'pairReflection_fixes', 'orthogonal_det_eq_one_or_neg_one',
    'specialOrthogonal_agrees_on_pair', 'orthogonal_respects_fibers',
    'orthogonalMap_develop', 'orthogonalMap_one', 'orthogonalMap_mul',
    'orthogonalHom_develop', 'orthogonalHom_agrees_on_pair',
    'orthogonalHom_extends_rotations', 'orthogonalHom_isometry',
    'orthogonalHom_preserves_invariant', 'orthogonalHom_fixes_origin',
    'orthogonalHom_injective_of_local_injective', 'orthogonalHom_unique',
    'reflection_involutive', 'reflection_ne_one_of_local_injective',
    'potential_preserving_map_fixes_critical', 'correctedRotationFlow_fixes_critical',
    'steady_linear_combination_complete',
]
checkpoint.EXPECTED_ROOTS = [
    ('BryantVerification.Killing.' if name in {
        'potential_preserving_map_fixes_critical', 'correctedRotationFlow_fixes_critical',
        'steady_linear_combination_complete',
    } else 'BryantVerification.GlobalRadialChart.' + (
        '' if name in {
            'exists_normal_to_pair', 'pairReflection_denominator_ne_zero', 'pairReflection_columns',
            'pairReflection_det', 'pairReflection_fixes', 'orthogonal_det_eq_one_or_neg_one',
            'specialOrthogonal_agrees_on_pair',
        } else 'RotationDevelopment.')) + name
    for name in checkpoint.EXPECTED_ROOTS
]
checkpoint.ROOT_NAMESPACE = ''

if __name__ == '__main__':
    checkpoint.main()
    output = Path(sys.argv[sys.argv.index('--output') + 1]).resolve()
    path = output / 'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(
        schema='r24-orthogonal-extension-checkpoint-v1',
        two_vector_special_orthogonal_extension_proved=True,
        conditional_orthogonal_extension_from_so3_development_proved=True,
        conditional_reflections_isometric_involutions_proved=True,
        conditional_faithfulness_from_local_injectivity_proved=True,
        corrected_flow_tip_fixed_proved=True,
        all_potential_preserving_linear_combinations_complete_proved=True,
        actual_corrected_rotation_triple_constructed=False,
        actual_mutual_so3_brackets_proved=False,
        actual_so3_action_integrated=False,
        su2_center_descent_proved=False,
        actual_exponential_rotation_development_constructed=False,
        extended_action_joint_smoothness_proved=False,
        native_to_ordinary_r14_dictionary_proved=False,
        original_soliton_r14_interface_derived=False,
        original_nonsymmetric_classification_proved=False,
        user_objective_complete=False,
    )
    path.write_text(json.dumps(receipt, indent=2)+'\n', encoding='utf-8', newline='\n')
    print(json.dumps(receipt), flush=True)
