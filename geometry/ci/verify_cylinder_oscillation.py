#!/usr/bin/env python3
"""Audit the actual round-sphere oscillation and interior-time heat estimates.

The tangent-vector estimate, vector blow-down and geometric scale improvement
remain open. Two modules and the umbrella are built cold; accepted parent
sources and objects are matched byte for byte and reused read-only.
"""
from pathlib import Path
import json
import sys
import verify_correctors as checkpoint

checkpoint.__doc__ = __doc__
checkpoint.NEW = [
    'BryantSymmetry.RoundSphereOscillation', 'BryantSymmetry.InteriorShrinkingHeat',
]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[0], 'lost-spherical-diameter-factor',
     ': |f q - f p| ≤ Real.pi * A := by', ': |f q - f p| ≤ A := by'),
    (checkpoint.NEW[1], 'false-zero-interior-gradient-bound',
     'gradientEnergy g u t x ≤ 8*B*(1-t) := by',
     'gradientEnergy g u t x ≤ 0*B*(1-t) := by'),
]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.CylinderHeat.'
checkpoint.EXPECTED_ROOTS = [
    'roundSphere_oscillation_of_gradient_bound',
    'roundSphere_shrinking_heat_oscillation',
    'roundSphere_shrinking_heat_mod_constants',
    'scalarFamily_extend_time_slab', 'scalarFamily_slice_on_time',
    'shrinking_heat_interior_gradientEnergy_bound',
    'roundSphere_interior_heat_oscillation',
    'roundSphere_interior_heat_mod_constants',
]

if __name__ == '__main__':
    checkpoint.main()
    output=Path(sys.argv[sys.argv.index('--output')+1]).resolve()
    path=output/'RECEIPT.json'
    receipt=json.loads(path.read_text(encoding='utf-8'))
    receipt.update(
        schema='r24-cylinder-oscillation-checkpoint-v1',
        actual_round_sphere_oscillation_bound_proved=True,
        interior_time_scalar_heat_estimate_proved=True,
        scalar_cylinder_axial_oscillation_bound_proved=True,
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
