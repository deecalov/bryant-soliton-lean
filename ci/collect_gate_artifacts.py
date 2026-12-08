"""Collect only the current successful gate's source-bound evidence."""
import argparse
from pathlib import Path
import shutil
import sys
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'scripts'))
import gate_evidence as evidence

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--project', type=Path, required=True)
parser.add_argument('--output', type=Path, required=True)
args = parser.parse_args()
root, output = args.project.resolve(), args.output.resolve()
run_path = root / '.lake/gate/GATE_RUN.json'
run = evidence.read_json(run_path)
receipt = evidence.read_json(output / 'GATE_RECEIPT.json')
if not receipt['gate']['pass'] or run['run_id'] != receipt['run']['run_id']:
    raise ValueError('Receipt and current run do not identify the same successful gate')
directories = set()
for attachment in run['audit_receipts'].values():
    path = (root / attachment['path']).resolve()
    if not path.is_relative_to(root / '.lake/gate') or evidence.sha256(path) != attachment['sha256']:
        raise ValueError('Invalid audit attachment')
    audit = evidence.read_json(path)
    if audit['run_id'] != run['run_id'] or audit['source_binding'] != run['inputs_before']['proof_inputs']:
        raise ValueError('Foreign audit attachment')
    directories.add(path.parent)
shutil.copyfile(run_path, output / 'GATE_RUN.json')
with zipfile.ZipFile(output / 'audit-artifacts.zip', 'x', zipfile.ZIP_DEFLATED) as archive:
    for directory in sorted(directories):
        for path in sorted(directory.rglob('*')):
            if path.is_file():
                archive.write(path, path.relative_to(root).as_posix())
print('Collected current run:', run['run_id'])
