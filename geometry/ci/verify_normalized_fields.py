#!/usr/bin/env python3
"""Cold-check actual normalized soliton fields, their PDE and axial identities.

Reuses 379 byte-matched parent modules; rebuilds the new modules, umbrella and
two exact pinned native dependencies. Replays the full own declaration closure.
Actual field compactness and geometric scale improvement remain open.
"""
from pathlib import Path
import json
import sys
import verify_correctors as checkpoint

checkpoint.__doc__ = __doc__
checkpoint.NEW = ['BryantSymmetry.' + name for name in [
    'DriftHeatBracket', 'VectorPullbackGeometry', 'VectorPullbackLaplacian',
    'VectorHeatNaturality', 'SolitonNormalizedFields', 'SolitonPotentialWindows',
    'FlowVectorRegularity', 'FlowDifferentialRegularity', 'SolitonVectorEvolution',
    'SolitonAxisDefect', 'LevelVectorDeviation', 'CylinderScaleContraction',
]]
checkpoint.NATIVE_NEW = [
    ('DifferentialGeometry.Geometry.Connection.Laplacian.Scaling',
     'bf2f9a885be11db01cf78b0bed1cbec646b12e34aff416999316c9718efe29ec'),
    ('DifferentialGeometry.Geometry.Connection.Laplacian.Musical',
     '2c99eb387337c0c84ab40479f3899e3fb9d13d0b59fc1eeb417092a84a8d5972'),
]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[0], 'wrong-drift-bracket-sign',
     'vectorHeat g V x+\n      VectorField.mlieBracket',
     'vectorHeat g V x-\n      VectorField.mlieBracket'),
    (checkpoint.NEW[4], 'false-faster-source-decay',
     'B*κ^(-(9/16:ℝ))*r^(-(1/32:ℝ)) := by',
     'B*κ^(-(9/16:ℝ))*r^(-(1/16:ℝ)) := by'),
    (checkpoint.NEW[8], 'wrong-parabolic-source-sign',
     '(heatVector (flow.solution.base.metric t) (pullbackVector (flow.phi t) V) x-\n',
     '(heatVector (flow.solution.base.metric t) (pullbackVector (flow.phi t) V) x+\n'),
    (checkpoint.NEW[9], 'wrong-axial-scale',
     '-(Real.sqrt r)⁻¹ • deriv', '-r⁻¹ • deriv'),
    (checkpoint.NEW[9], 'wrong-generator-derivative-factor',
     '(Real.sqrt r)⁻¹ • ricciSharp (normalizedSolitonMetric flow r hr t) x v := by',
     '(2*(Real.sqrt r)⁻¹) • ricciSharp (normalizedSolitonMetric flow r hr t) x v := by'),
]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.'
checkpoint.EXPECTED_ROOTS = [
    'Killing.vectorDrift_eq_heat_add_bracket',
    'VectorTransport.pullbackVector_roughLaplacian',
    'VectorTransport.normalizedPullbackVector_heatVector',
    'VectorTransport.normalizedSolitonSource_bound',
    'VectorTransport.steady_flow_potential_windows',
    'VectorTransport.normalizedSolitonVector_family_smooth',
    'VectorTransport.differentialFamily_hom_smooth',
    'VectorTransport.soliton_pullbackVector_derivative_transport',
    'VectorTransport.normalizedSolitonVector_hasDerivAt',
    'VectorTransport.normalizedSolitonVector_axis_bracket',
    'VectorTransport.normalizedSolitonAxis_covariant',
    'Killing.steady_levelVectorDeviation_of_uniform_neck_limit',
    'CylinderVector.full_cylinder_vector_contraction',
]

if __name__ == '__main__':
    checkpoint.main()
    path = Path(sys.argv[sys.argv.index('--output')+1]).resolve()/'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(schema='r24-normalized-fields-checkpoint-v1',
        actual_normalized_fields_constructed=True,
        source_operator_covariance_proved=True,
        actual_normalized_vector_pde_proved=True,
        actual_axial_bracket_identity_proved=True,
        actual_generator_covariant_identity_proved=True,
        exact_cylinder_scale_contraction_proved=True,
        whole_level_deviation_transfer_conditional_on_uniform_limit=True,
        normalized_field_compactness_proved=False,
        axial_invariance_of_soliton_blowdown_proved=False,
        time_potential_scale_matching_proved=False,
        geometric_scale_improvement_proved=False,
        user_objective_complete=False,
        larger_r24_objective_complete=False)
    path.write_text(json.dumps(receipt,indent=2)+'\n',encoding='utf-8',newline='\n')
    print(json.dumps(receipt),flush=True)
