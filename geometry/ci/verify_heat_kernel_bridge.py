#!/usr/bin/env python3
"""Check actual Ricci-flow time control and the Gaussian Hessian L2 kernel bridge.

Cold-build 13 new modules, the umbrella and eight exact pinned native modules;
reuse 396 byte-matched own modules. Replay the own declaration closure.
Weak (1,1), strong L6 and interior Wp(2,1) regularity remain open.
"""
from pathlib import Path
import json
import sys
import verify_correctors as checkpoint

checkpoint.__doc__ = __doc__
checkpoint.NEW = ['BryantSymmetry.' + name for name in [
    'SolitonMetricTime', 'ParabolicFreezing', 'SchwartzConvolutionL2',
    'DampedHeatHessian', 'L2Dominated', 'HeatHessianDampingLimit',
    'HeatSourceSchwartz', 'DampedHessianKernel', 'CompactHeatEnvelope',
    'HeatPotentialDamping', 'HeatHessianRealization',
    'HessianKernelIntegrability', 'HeatHessianOffDiagonal',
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
    ('DifferentialGeometry.Analysis.Fourier.LpCompatibility',
     '9edb8e60ee81c83200bc6af5fa1e9d34228ce7e083bc3bca2631ef1514499948'),
    ('DifferentialGeometry.Analysis.Parabolic.Euclidean.KochLamm.Potential',
     '6c10b63dff56cc53936c642b91d866db5e34223d1d6d4708c0256c05b7c6edf3'),
    ('DifferentialGeometry.Analysis.Parabolic.Euclidean.HeatKernel.Duhamel.SpatialIntegrationByParts',
     '72033651d22f740e1a67ad915992b809437426443587ca3a7214b1b8a868ad31'),
    ('DifferentialGeometry.Analysis.Parabolic.Euclidean.HeatKernel.Resolvent',
     '707edf318563e91449ae897a2b501fc999fe3b0cd95f43c9c18023f928d630e6'),
]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[0], 'wrong-inverse-metric-evolution-sign',
     '      (2*raisedRicciCompInFrame (normalizedSolitonSolution flow r hr)\n',
     '      (-2*raisedRicciCompInFrame (normalizedSolitonSolution flow r hr)\n'),
    (checkpoint.NEW[1], 'false-negative-freezing-error',
     '      Lt*(coefficientFreezingRadius C Lx Lt)^2)<1/2 := by',
     '      Lt*(coefficientFreezingRadius C Lx Lt)^2)<0 := by'),
    (checkpoint.NEW[3], 'false-halved-damped-L2-bound',
     '      ‖v‖*‖w‖*‖f.toLp 2‖ := by',
     '      (1/2)*‖v‖*‖w‖*‖f.toLp 2‖ := by'),
    (checkpoint.NEW[10], 'wrong-undamped-kernel-sign',
     '=ᵐ[volume]\n      dampedHessianPast 0 v w f := by',
     '=ᵐ[volume]\n      (fun z => -dampedHessianPast 0 v w f z) := by'),
    (checkpoint.NEW[12], 'wrong-off-diagonal-time-direction',
     '        ∫ p : ℝ × V, ((heatD2 (z.fst-p.1)',
     '        ∫ p : ℝ × V, ((heatD2 (p.1-z.fst)'),
]
checkpoint.ROOT_NAMESPACE = 'BryantVerification.'
checkpoint.EXPECTED_ROOTS = [
    'VectorTransport.normalizedSolitonMetric_hasDerivAt',
    'VectorTransport.normalizedSolitonInverse_hasDerivAt',
    'VectorTransport.normalizedSolitonInverse_time_bound',
    'ParabolicLp.coefficient_parabolic_oscillation',
    'ParabolicLp.coefficientFreezingRadius_control',
    'ParabolicLp.schwartz_convolution_memLp_two',
    'ParabolicLp.dampedHeatHessian_fourierLp',
    'ParabolicLp.dampedHeatHessian_L2_bound',
    'ParabolicLp.toLp_two_dominated',
    'ParabolicLp.dampedHeatHessian_tendsto_L2',
    'ParabolicLp.compactHeatSource_second_apply',
    'ParabolicLp.dampedHessianPast_eq_convolution',
    'ParabolicLp.compact_schwartz_temporal_envelope',
    'ParabolicLp.dampedSchwartzHeatPast_tendsto',
    'ParabolicLp.heatHessianL2_eq_causal_integral',
    'ParabolicLp.heatHessianCausal_L2_bound',
    'ParabolicLp.hessian_kernel_mul_integrable',
    'ParabolicLp.heatHessianL2_off_diagonal',
]

if __name__ == '__main__':
    checkpoint.main()
    path = Path(sys.argv[sys.argv.index('--output')+1]).resolve()/'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(schema='r24-heat-kernel-bridge-checkpoint-v1',
        actual_normalized_Ricci_flow_metric_evolution_proved=True,
        actual_inverse_metric_time_evolution_proved=True,
        temporal_coefficient_bound_from_inverse_and_Ricci_C0_proved=True,
        abstract_spatial_temporal_freezing_oscillation_proved=True,
        damped_actual_convolutions_uniform_L2_bound_proved=True,
        damped_actual_convolutions_strong_L2_limit_proved=True,
        actual_L2_causal_iterated_kernel_representation_proved=True,
        actual_absolute_off_diagonal_representation_proved=True,
        kernel_representation_source_class='compactly supported smooth real sources',
        kernel_representation_for_all_compact_L2_sources_proved=False,
        common_chart_C2_to_all_actual_coefficient_bounds_proved=False,
        constant_SPD_to_identity_heat_Lp_transfer_proved=False,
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
