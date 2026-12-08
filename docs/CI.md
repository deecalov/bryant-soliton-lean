# Checks in the public repository

On a push or pull request, GitHub Actions runs two commands on an Ubuntu runner with Python, Git and read access to the repository. The workflow can also be started manually. [GitHub Actions workflow](../.github/workflows/check.yml)

```sh
python ci/check_classification_sources.py
python ci/check_metadata.py
```

The first command compares the combined theorem's local source modules, dependency lock and three earlier verification records against their SHA-256 digests. It accounts for the translated comments when comparing with the original kernel record. The second verifies the source manifest, checks the registries, inputs and stored results, and runs the Python tests. Its report is written to `.lake/metadata/RECEIPT.json`. [Classification source check](../ci/check_classification_sources.py) · [Metadata check](../ci/check_metadata.py)

To check the combined theorem in the kernel, install Lean 4.33.1 and run

```sh
elan toolchain install leanprover/lean4:v4.33.1
python scripts/build_model_comparison.py --classification
```

The numerical atlas project in the repository root uses Lean 4.34.0-rc1. Checking all rectangles and parsing the entire CSV are separate commands. [Atlas and CSV commands](CONCRETE_ROWS_SOUND_ROADMAP.md)
