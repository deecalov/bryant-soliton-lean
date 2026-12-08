#!/usr/bin/env python3
"""Check the tensor-kernel foundations and replay the integrated proof closure.

This is a partial checkpoint: neither the differential Anderson--Chow inequality
nor cylinder spectral rigidity is asserted. The full decaying-kernel theorem is open.
Parent source/object matching and the proof replay use the established verifier.
"""
from pathlib import Path
import json
import sys

import verify_correctors as checkpoint

checkpoint.__doc__ = __doc__
checkpoint.NEW = [
    'BryantSymmetry.AndersonChowAlgebra', 'BryantSymmetry.TensorDecayClass',
    'BryantSymmetry.RicciCoefficientGluing', 'BryantSymmetry.AndersonChowPointwise',
]
checkpoint.MUTATIONS = [
    (checkpoint.NEW[0], 'wrong-curvature-determinant-coefficient',
     '16 * (a + b + c) ^ 3 * a * b * c', '17 * (a + b + c) ^ 3 * a * b * c'),
    (checkpoint.NEW[1], 'missing-decay-restriction',
     'tensorDriftKernel g f ⊓ symmetricTensorSubmodule ⊓ tensorDecaySubmodule g u epsilon',
     'tensorDriftKernel g f ⊓ symmetricTensorSubmodule'),
    (checkpoint.NEW[2], 'doubled-ricci-anchor-denominator',
     '(A q) (metricRicci g q) / normSq0S g q 2 (metricRicci g q)',
     '(A q) (metricRicci g q) / (2 * normSq0S g q 2 (metricRicci g q))'),
]
checkpoint.EXPECTED_ROOTS = [
    'andersonChow_determinant_sos', 'andersonChow_determinant_nonneg',
    'andersonChow_diagonal_defect_nonneg', 'metricTensorNorm_zero',
    'metricTensorNorm_smul', 'metricTensorNorm_add_le',
    'mem_decayingSymmetricTensorKernel_iff', 'steady_ricci_ne_zero_at',
    'steady_ricciAnchorCoefficient_of_value', 'steady_ricci_multiple_unique',
    'steady_global_ricci_multiple_of_sublevel_multiples',
    'andersonChow_components_nonneg', 'andersonChow_pointwise_nonneg',
    'steady_andersonChow_pointwise_nonneg',
]


if __name__ == '__main__':
    checkpoint.main()
    output = Path(sys.argv[sys.argv.index('--output') + 1]).resolve()
    path = output / 'RECEIPT.json'
    receipt = json.loads(path.read_text(encoding='utf-8'))
    receipt.update(
        schema='r24-tensor-kernel-foundations-checkpoint-v1',
        tensor_kernel_rigidity_proved=False,
        pointwise_anderson_chow_comparison_proved=True,
        differential_anderson_chow_inequality_proved=False,
        compact_tensor_comparison_proved=False,
        shrinking_cylinder_spectral_rigidity_proved=False,
        conditional_global_coefficient_gluing_proved=True,
        user_objective_complete=False,
    )
    path.write_text(json.dumps(receipt, indent=2) + '\n', encoding='utf-8', newline='\n')
    print(json.dumps(receipt), flush=True)
