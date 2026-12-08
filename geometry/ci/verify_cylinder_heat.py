#!/usr/bin/env python3
"""Audit the scalar Bochner/Bernstein part of the cylinder-corrector program.

The full vector cylinder estimate, its geometric blow-down transfer, compact
vector Dirichlet existence and global correctors remain open. Four modules are
cold built; byte-matched accepted parent objects are reused read-only.
"""
from pathlib import Path
import json
import sys
import verify_correctors as checkpoint

checkpoint.__doc__ = __doc__
checkpoint.NEW = [
    'BryantSymmetry.ScalarHeatBochner', 'BryantSymmetry.CompactHeatMaximum',
    'BryantSymmetry.ShrinkingHeatGradient', 'BryantSymmetry.HeatBernsteinGradient',
]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[0], 'wrong-bochner-hessian-sign',
     '        2 * chartHessFrobeniusSq g (u t) x -',
     '        -2 * chartHessFrobeniusSq g (u t) x -'),
    (checkpoint.NEW[1], 'negative-diffusivity-allowed',
     '(ha : ∀ s ∈ Icc 0 T, 0 ≤ a s)', '(ha : ∀ s ∈ Icc 0 T, a s ≤ 0)'),
    (checkpoint.NEW[3], 'lost-bernstein-diffusivity-threshold',
     '(ha : ∀ s ∈ Icc 0 T, (1/2 : ℝ) ≤ a s)', '(ha : ∀ s ∈ Icc 0 T, 0 ≤ a s)'),
]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.CylinderHeat.'
checkpoint.EXPECTED_ROOTS = [
    'scalarFamily_slice', 'gradientEnergy_nonneg', 'gradientEnergy_smooth',
    'gradientEnergy_hasDerivAt', 'heat_gradientEnergy_identity',
    'heat_gradientEnergy_inequality', 'scaled_heat_gradientEnergy_inequality',
    'compact_heat_maximum', 'smooth_laplacian_const_mul',
    'shrinking_heat_gradientEnergy_bound', 'shrinking_heat_gradient_norm_bound',
    'smooth_laplacian_sq', 'heat_bernstein_gradient_bound',
    'shrinking_heat_late_gradientEnergy_bound', 'shrinking_heat_late_gradient_norm_bound',
]

if __name__ == '__main__':
    checkpoint.main()
    output=Path(sys.argv[sys.argv.index('--output')+1]).resolve()
    path=output/'RECEIPT.json'
    receipt=json.loads(path.read_text(encoding='utf-8'))
    receipt.update(
        schema='r24-scalar-cylinder-heat-checkpoint-v1',
        actual_scalar_heat_bochner_identity_proved=True,
        compact_maximum_with_time_dependent_diffusivity_proved=True,
        scalar_bernstein_from_initial_size_proved=True,
        late_gradient_decay_from_initial_scalar_size_proved=True,
        initial_gradient_bound_required_for_late_estimate=False,
        scalar_cylinder_axial_oscillation_bound_proved=False,
        tangent_vector_cylinder_estimate_proved=False,
        full_vector_cylinder_estimate_proved=False,
        geometric_scale_improvement_proved=False,
        compact_vector_dirichlet_existence_proved=False,
        global_correctors_proved=False,
        original_nonsymmetric_classification_proved=False,
        user_objective_complete=False,
    )
    path.write_text(json.dumps(receipt,indent=2)+'\n',encoding='utf-8',newline='\n')
    print(json.dumps(receipt),flush=True)
