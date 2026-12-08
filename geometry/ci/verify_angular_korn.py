#!/usr/bin/env python3
"""Cold-check angular Korn, shifted heat smoothing and preservation of zero modes.

New modules and the umbrella are built cold. Byte-matched accepted parent
objects are copied read-only and the entire integrated closure is replayed.
This checkpoint does not prove the vector cylinder splitting or R24.
"""
from pathlib import Path
import json
import sys
import verify_correctors as checkpoint

checkpoint.__doc__ = __doc__
checkpoint.NEW = ['BryantSymmetry.' + name for name in [
    'AngularCovariantIdentities', 'KornDivergence', 'ConformalKorn',
    'AngularOperatorEnergy', 'CovectorKorn', 'AngularSpectralEnergy',
    'AngularHeatSmoothing', 'AngularPointwiseSmoothing', 'RoundAngularHeat',
]]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[5], 'false-strict-angular-spectral-gap',
     '    1 ≤ TensorEigenIdx.lambda i := by',
     '    2 ≤ TensorEigenIdx.lambda i := by'),
    (checkpoint.NEW[6], 'wrong-angular-heat-shift',
     'Real.exp (-(TensorEigenIdx.lambda i - 1)*t) * T.coeff i := by',
     'Real.exp (-(TensorEigenIdx.lambda i + 1)*t) * T.coeff i := by'),
    (checkpoint.NEW[6], 'destroyed-zero-mode',
     '(angularHeatHs g ht a b T).coeff i = T.coeff i := by',
     '(angularHeatHs g ht a b T).coeff i = 0 := by'),
    (checkpoint.NEW[7], 'false-zero-pointwise-bound',
     '≤ C ^ 2 * ‖U‖ ^ 2 := by', '≤ 0 * ‖U‖ ^ 2 := by'),
]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.Angular.'
checkpoint.EXPECTED_ROOTS = [
    'flat_second_commutator', 'korn_flux_divergence', 'conformal_korn_density',
    'integral_conformal_korn', 'angular_operator_korn', 'covector_conformal_korn',
    'unitCovectorField_covGrad', 'angular_h1_coercivity',
    'angular_connection_eigenvalue_ge_one', 'angularHeatHs_contraction',
    'angularHeatHs_uniform_smoothing', 'angularHeatHs_fixes_kernel',
    'angularHeat_uniform_pointwise', 'roundAngular_korn',
    'roundAngular_uniform_smoothing', 'roundAngular_uniform_pointwise',
    'roundAngular_zero_mode_preserved',
]

if __name__ == '__main__':
    checkpoint.main()
    output = Path(sys.argv[sys.argv.index('--output')+1]).resolve()
    path = output/'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(
        schema='r24-angular-korn-checkpoint-v1',
        actual_conformal_korn_identity_proved=True,
        actual_angular_operator_nonnegative_proved=True,
        actual_connection_spectral_lower_bound_proved=True,
        full_space_uniform_spectral_smoothing_proved=True,
        smooth_heat_output_uniform_pointwise_bound_proved=True,
        zero_modes_preserved=True,
        actual_round_sphere_specialization_proved=True,
        arbitrary_L2_smooth_representative_constructed=False,
        vector_cylinder_pde_splitting_proved=False,
        full_vector_cylinder_estimate_proved=False,
        geometric_scale_improvement_proved=False,
        original_nonsymmetric_classification_proved=False,
        user_objective_complete=False,
    )
    path.write_text(json.dumps(receipt, indent=2)+'\n', encoding='utf-8', newline='\n')
    print(json.dumps(receipt), flush=True)
