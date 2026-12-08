# Reproducing the corrected MPFI certificate

By default this directory reproduces the 256-bit MPFI check of the **frozen binary64 spline atlas**. It contains the raw coefficient NPZ, the original ball-box CSV.GZ, a parameterized reader/packer, the corrected interval evaluator and the exact verifier. Results are written to `output/precision_<bits>/`.

## Quick start on Windows

The prerequisites are Docker Desktop with Linux containers, an x86-64 CPU, access to Debian package repositories for the first build, and PowerShell 7 or Windows PowerShell 5.1.

```powershell
Set-Location external/mpfi_reproducer
.\reproduce.ps1
```

The script performs these steps in order:

1. verifies the SHA-256 hashes of all source files and raw/reference inputs;
2. builds the Docker image from a base image pinned by digest;
3. reads NPZ and CSV.GZ and recreates `atlas_data.bin` and the original seed;
4. rounds two exact tail bounds outward and checks the hashes of the binaries;
5. compiles the C++17 evaluator and repeats the calculation at 256 bits;
6. creates a deterministic compressed file with `gzip -n`;
7. runs the exact Python audit of the dyadic endpoints, extrema and root partition.

To select another working precision, run

```powershell
.\reproduce.ps1 -Precision 384
```

The main certificate requires at least 256 bits. For the diagnostic 128-bit cross-precision run, lower the verifier threshold explicitly:

```powershell
.\reproduce.ps1 -Precision 128 -MinimumAuditPrecision 128
```

This checks the byte stability of the result at 128 bits. The main certificate retains its original precision requirement.

## Manual build, run and audit commands

From this directory, run

```powershell
$root = (Get-Location).Path
$run = Join-Path $root "output\precision_256"
New-Item -ItemType Directory -Force -Path (Join-Path $run "code"),(Join-Path $run "results") | Out-Null
Copy-Item code\mpfi_spline_certificate.cpp (Join-Path $run "code") -Force

docker build --file Dockerfile --tag bryant-mpfi:1.5.4-fixed .
$mount = "type=bind,source=$root,target=/work"
```

Compile, run and audit in the same container invocation because `--rm` removes the container and its temporary executable:

```powershell
$job = 'set -euo pipefail
python3 /work/code/prepare_mpfi_inputs.py --atlas-npz /work/raw/smooth_pou_atlas_coefficients.npz --boxes-csv /work/raw/ball_box_certificate.csv.gz --output /work/output/precision_256/results
mv -f /work/output/precision_256/results/seed_boxes.bin /work/output/precision_256/results/seed_boxes_original.bin
python3 /work/code/widen_tail_seed_boundaries.py /work/output/precision_256/results/seed_boxes_original.bin /work/output/precision_256/results/seed_boxes.bin
g++ -std=c++17 -O3 -march=native /work/code/mpfi_spline_certificate.cpp /usr/lib/x86_64-linux-gnu/libmpfi.so.0 /lib/x86_64-linux-gnu/libmpfr.so.6 /lib/x86_64-linux-gnu/libgmp.so.10 -o /tmp/mpfi_spline_certificate
/tmp/mpfi_spline_certificate --root /work/output/precision_256/results --prec 256 --max-depth 12 --max-boxes 5000000
gzip -n -f /work/output/precision_256/results/mpfi_box_certificate.csv
python3 /work/code/verify_fixed_certificate.py --root /work/output/precision_256'
docker run --rm --mount $mount bryant-mpfi:1.5.4-fixed bash -lc $job
```

A successful audit exits with code `0`, prints JSON containing `"pass": true` and saves

```text
output/precision_256/results/mpfi_box_certificate.csv.gz
output/precision_256/results/mpfi_certificate_summary.json
output/precision_256/results/MPFI_FIXED_CERTIFICATE_AUDIT.json
```

## Pinned environment

The base image is pinned by its digest:

```text
debian:trixie-slim@sha256:3a39a0592364683e6bab97937b72cad5a8fa6dcbbee90edb3bb48c7f8e94f258
```

The Dockerfile also pins the exact versions of the top-level Debian packages `g++=4:14.2.0-1`, `MPFI=1.5.4+ds-4`, `MPFR=4.2.2-1`, `GMP=2:6.3.0+dfsg-3`, `gzip=1.13-1`, `python3=3.13.5-1`, `NumPy=1:2.2.4+ds-1` and `pandas=2.2.3+dfsg-9`. The reference image ID for the verified build with those packages is `sha256:724818f42a9a50e1167d5015305f60cda2671291f16f56dc55725e7feb967cfb`.

The base image digest is pinned. The Dockerfile uses Debian APT repositories without a snapshot URL, so the source/input hashes and exact audit must be checked. The image ID identifies the verified run. Future rebuilds can resolve different package versions.

## SHA-256 of the source and input files

```text
6f91c7f7b80528fb4e2e00c0264d8bfb092f13692e153bc3a2dbf89abda5d6cf  Dockerfile
c2acd15bc2f140d82b0cb17272c48a281f2de93f04d2e7a286f0c5fae94ab68b  code/mpfi_spline_certificate.cpp
c1b837966e3cdf876ff1e66dcc7bf77500ef04c8798d9ad7aa4242fb3d5b3661  code/prepare_mpfi_inputs.py
9dc2d3df9af29d59d71c4df1ffb91470b39f425ef9e32e21f897ca4a047bf5cf  code/verify_fixed_certificate.py
41cec7f4821f7d60f5e1d989aa2f0fd6b134191f79b10f57909ca5e8cc1c9631  code/widen_tail_seed_boundaries.py
e2c3e970140ba21de6a4aabb27c8b0671f2e64ef66e49d7294d0af2f386f46c5  raw/ball_box_certificate.csv.gz
05d21793016be6e3054c9417b8c7bd64803ba40a9b28c031113d7d9da0cf2023  raw/smooth_pou_atlas_coefficients.npz
6c0e3fcf4a072439e3fa8d2e185df1ee1e770c4366268bae1a6a69dcba049fb8  results/atlas_data.bin
b6b9a3a36b140f1f8c1a81249ba93b8298ef6120c8f9c44e2a09552c791ed02a  results/seed_boxes.bin
```

`seed_boxes.bin` already includes the correction. The supplied `widen_tail_seed_boundaries.py` documents the conversion of the old seed with SHA-256 `dc5816007ccb7f610ee83141c7de6a35f022073b873e5bb5cdeb6223eed47b91`. Only 408 lower and 408 upper boundary boxes in the tail chart change, so the binary64 bounds enclose the exact `1/400` and `1/12` after outward rounding.

Reference SHA-256 of the deterministically compressed 256-bit result:

```text
38b568dd8ceeb007883aa24d3a4b9a8f909c85679c8e92c4139d0ff5c62a5f41  mpfi_box_certificate.csv.gz
```

## Cross-linked provenance JSON/CSV

From the Lean project root, a separate deterministic audit links the hashes of the reference inputs, the saved artifacts of the fresh 256-bit run, the execution record, precision/certificate/centered/tube JSON and the generated Lean source trees:

```powershell
python scripts\audit_mpfi_provenance_chain.py --check
```

Results are in `external/MPFI_PROVENANCE.csv` and `external/MPFI_PROVENANCE.json`. CSV is a compact artifact ledger. For each directory of generated Lean source it uses the documented `sha256-tree-v1` over the relative path, size and SHA-256 of every `.lean`. JSON also checks the canonical gzip header, CRC32/ISIZE, the exact 22-field header, `103016` records, compressed/uncompressed digests and every copy of these digests in independent audit records. The version-two ledger with 65 records also includes selector/spline/tube semantic checker cores, the identity `170328 - 815 = 169513`, the generators and exact tree hashes for 202 selector-geometry chunks, 82 radius/jump recurrence chunks, 82 recurrence-to-endpoint attachment chunks, 202 fixed boundary-domain chunks, 82 recurrence-to-row data chunks and the bounded production shared-SSA trees. The expected file counts are checked separately.

This strengthens the reproducibility of the file handoff. Filesystem I/O, DEFLATE, the CSV/JSON parser and SHA-256 run in Python or the OS outside the Lean kernel. The generated mathematical claims require a Lean build and a separate `--trust=0` check. The new post-filter selector sources passed a fresh check of all `202/202` chunks, the aggregate, Facts, the public theorem and the selector axiom report under `--trust=0`.

## Expected result

```text
seed boxes       33 963
accepted boxes  103 016
evaluations     172 069
subdivisions     69 053
failed boxes          0
max depth             6
```

The exact binary64 extrema are written as hexadecimal literals:

```text
sup |residual|   0x1.99982d0b9a179p-5
sup |invariant|  0x1.47a53912a50ep-7
inf h            0x1.4778fc9b64629p-9
sup h_xi        -0x1.3a2e9bc4d3335p-18
inf K_rad        0x1.37ae726995e1ap-22
inf K_orb        0x1.4638528f0ed67p-13
```

`prepare_mpfi_inputs.py` rereads the raw NPZ/CSV.GZ and deterministically reproduces the reference hashes of `atlas_data.bin` and the original seed. The corrected C++ code computes centered differences inside MPFI, rounds exported bounds outward and writes canonical binary64 hexadecimal values. The Python audit interprets them as exact dyadic rationals and checks all 103 016 rows and 33 963 root partitions for internal overlaps, area loss and coverage of the exact chart endpoints.

## Scope of the certificate

This calculation establishes interval inequalities for the **finite frozen spline atlas** computed from `atlas_data.bin`. It **does not establish** that the atlas is an exact ODE trajectory. The residual is bounded in absolute value by a number smaller than `0.05`. An exact ODE trajectory would require it to vanish.

This reproducer alone gives no proof of an exact ODE solution inside the tube, its uniqueness, absence of blow-up, gluing at `xi = 400` or an analytic tail theorem. Lean constructs an exact trajectory independently. It also checks a concrete positive shadowing certificate, including its 1 281 endpoint cells, radius/jump recurrence, margins and the links between them. To conclude closeness to the atlas still requires physical provenance and attachment of the frozen spline through concrete `RowsSound`, selector/boundary and gluing at knots. The cellwise spline derivative identities were proved separately.

The compact kernel result relates all 1 281 tube cells used to the canonical generated `RawRow`/`CSVIndices`. The full fixed-domain audit relates all 169 513 canonical selector slices to generated replay rectangles. These are correspondences between Lean literals. Reading the physical CSV.GZ and computing its SHA-256 are external steps.

Lean also checks bounded shared-SSA replays with the full fixed-point arithmetic and containment tests for the primary rectangle of tip row 0, all three canonical selector boundaries of that row, tail row 89 240, rows 1–4 and the pair 8–9. This verifies generated literals. Establishing their provenance from this reproducer's files is a separate step. At the time of this note, the full 103 016 arithmetic records, the semantic program/payload connection, the shared blend proof and the concrete `CenteredBoundaryCompatible` remained open.

MPFI/MPFR arithmetic, directed rounding, C++ compilation, NPZ/CSV.GZ parsing, binary packing/reading and the Python audit are all part of the external trusted computing base relative to Lean. The raw NPZ and ball-box CSV already describe a previously built frozen atlas. The kernel has not proved their generation from the original ODE profiles. The result supplied by this directory is **reproducible validated numerics for the frozen atlas**. An end-to-end Lean proof about an exact ODE trajectory would require those further links.
