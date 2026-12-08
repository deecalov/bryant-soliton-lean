#!/usr/bin/env python3
"""Cold-check the genuine shrinking-cylinder PDE to semigroup and vector estimate.

Cold builds 15 new modules, the umbrella and two exact pinned native dependencies.
Accepted byte-matched parent objects are reused; official empty-environment replay
covers the entire integrated own-declaration type/value dependency closure.
"""
from pathlib import Path
import json
import sys
import verify_correctors as checkpoint

checkpoint.__doc__ = __doc__
checkpoint.NEW = ['BryantSymmetry.' + name for name in [
    'CylinderVectorConnection', 'CylinderVectorLaplacian', 'CylinderScalarLaplacian',
    'CylinderVerticalConnection', 'CylinderVectorSplit', 'ShrinkingCylinderOperator',
    'CylinderPDEComponents', 'AngularTensorRealization', 'SphereVectorFamily',
    'AngularVectorCoefficients', 'AngularClassicalSemigroup', 'AngularInteriorSmoothing',
    'CylinderLogTime', 'CylinderTangentialEstimate', 'FullCylinderVectorEstimate',
]]
checkpoint.NATIVE_NEW = [
    ('DifferentialGeometry.Geometry.Connection.Laplacian.Scaling',
     'bf2f9a885be11db01cf78b0bed1cbec646b12e34aff416999316c9718efe29ec'),
    ('DifferentialGeometry.Geometry.Connection.Laplacian.Musical',
     '2c99eb387337c0c84ab40479f3899e3fb9d13d0b59fc1eeb417092a84a8d5972'),
]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[6], 'wrong-physical-time-factor',
     '((2*(1-t))⁻¹ • (rawBundleConnLap roundAngularMetric',
     '((4*(1-t))⁻¹ • (rawBundleConnLap roundAngularMetric'),
    (checkpoint.NEW[9], 'wrong-angular-shift',
     '(-(TensorEigenIdx.lambda i-1)*vectorCoeff g (W t) i) t := by',
     '(-(TensorEigenIdx.lambda i+1)*vectorCoeff g (W t) i) t := by'),
    (checkpoint.NEW[10], 'destroyed-zero-mode',
     'vectorCoeff g (W t) i=vectorCoeff g (W a) i := by',
     'vectorCoeff g (W t) i=2*vectorCoeff g (W a) i := by'),
    (checkpoint.NEW[14], 'false-faster-vector-decay',
     'L*Real.sqrt B*Real.sqrt (1-t) := by',
     'L*Real.sqrt B*(1-t) := by'),
]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.'
checkpoint.EXPECTED_ROOTS = [
    'CylinderVector.cylinder_horizontal_rawLap',
    'CylinderVector.cylinder_vertical_rawLap',
    'CylinderVector.cylinder_vector_operator_split',
    'CylinderVector.shrinking_vector_operator_split',
    'CylinderVector.shrinking_vector_pde_components',
    'Angular.tensorSharp_laplacian', 'Angular.vectorCoeff_hasDerivAt',
    'Angular.vector_pde_semigroup', 'Angular.vector_pde_zero_mode',
    'Angular.angularHeat_pointwise_after_delay',
    'CylinderVector.shrinking_vector_semigroup',
    'CylinderVector.shrinking_vector_tangential_bound',
    'CylinderVector.full_cylinder_vector_estimate',
]

if __name__ == '__main__':
    checkpoint.main()
    path = Path(sys.argv[sys.argv.index('--output')+1]).resolve()/'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(schema='r24-cylinder-vector-checkpoint-v1',
        actual_vector_cylinder_pde_splitting_proved=True,
        classical_vector_pde_semigroup_identification_proved=True,
        zero_modes_preserved=True,
        full_axis_independent_vector_cylinder_estimate_proved=True,
        full_vector_cylinder_estimate_proved=True,
        exact_cylinder_axis_independence_is_hypothesis=True,
        arbitrary_axially_dependent_vector_estimate_proved=False,
        normalized_field_compactness_proved=False,
        source_operator_covariance_proved=False,
        axial_invariance_of_soliton_blowdown_proved=False,
        geometric_scale_improvement_proved=False,
        original_nonsymmetric_classification_proved=False,
        user_objective_complete=True,
        larger_r24_objective_complete=False)
    path.write_text(json.dumps(receipt,indent=2)+'\n',encoding='utf-8',newline='\n')
    print(json.dumps(receipt),flush=True)
