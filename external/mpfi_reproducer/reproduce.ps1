[CmdletBinding()]
param(
    [ValidateRange(128, 4096)]
    [int]$Precision = 256,

    [ValidateRange(2, 4096)]
    [int]$MinimumAuditPrecision = 256,

    [ValidateNotNullOrEmpty()]
    [string]$ImageName = "bryant-mpfi:1.5.4-fixed"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$reproducerRoot = [IO.Path]::GetFullPath($PSScriptRoot)
$runName = "precision_$Precision"
$runRoot = [IO.Path]::GetFullPath((Join-Path $reproducerRoot "output\$runName"))
$runCode = Join-Path $runRoot "code"
$runResults = Join-Path $runRoot "results"

if ($MinimumAuditPrecision -gt $Precision) {
    throw "MinimumAuditPrecision ($MinimumAuditPrecision) exceeds calculation precision ($Precision)."
}

if (-not $runRoot.StartsWith($reproducerRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Unsafe output path: $runRoot"
}

function Assert-Sha256 {
    param(
        [Parameter(Mandatory)] [string]$Path,
        [Parameter(Mandatory)] [string]$Expected
    )

    $actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash.ToLowerInvariant()
    if ($actual -cne $Expected) {
        throw "SHA-256 mismatch for $Path`nexpected: $Expected`nactual:   $actual"
    }
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw "Docker CLI was not found in PATH."
}

$expected = [ordered]@{
    "Dockerfile"                              = "6f91c7f7b80528fb4e2e00c0264d8bfb092f13692e153bc3a2dbf89abda5d6cf"
    "code\mpfi_spline_certificate.cpp"       = "c2acd15bc2f140d82b0cb17272c48a281f2de93f04d2e7a286f0c5fae94ab68b"
    "code\prepare_mpfi_inputs.py"            = "c1b837966e3cdf876ff1e66dcc7bf77500ef04c8798d9ad7aa4242fb3d5b3661"
    "code\verify_fixed_certificate.py"       = "9dc2d3df9af29d59d71c4df1ffb91470b39f425ef9e32e21f897ca4a047bf5cf"
    "code\widen_tail_seed_boundaries.py"     = "41cec7f4821f7d60f5e1d989aa2f0fd6b134191f79b10f57909ca5e8cc1c9631"
    "raw\ball_box_certificate.csv.gz"         = "e2c3e970140ba21de6a4aabb27c8b0671f2e64ef66e49d7294d0af2f386f46c5"
    "raw\smooth_pou_atlas_coefficients.npz"  = "05d21793016be6e3054c9417b8c7bd64803ba40a9b28c031113d7d9da0cf2023"
    "results\atlas_data.bin"                 = "6c0e3fcf4a072439e3fa8d2e185df1ee1e770c4366268bae1a6a69dcba049fb8"
    "results\seed_boxes.bin"                 = "b6b9a3a36b140f1f8c1a81249ba93b8298ef6120c8f9c44e2a09552c791ed02a"
}

Write-Host "Checking immutable source and input hashes..."
foreach ($entry in $expected.GetEnumerator()) {
    Assert-Sha256 -Path (Join-Path $reproducerRoot $entry.Key) -Expected $entry.Value
}

New-Item -ItemType Directory -Force -Path $runCode, $runResults | Out-Null
Copy-Item -LiteralPath (Join-Path $reproducerRoot "code\mpfi_spline_certificate.cpp") -Destination (Join-Path $runCode "mpfi_spline_certificate.cpp") -Force

Write-Host "Building $ImageName from the digest-pinned base image..."
& docker build --file (Join-Path $reproducerRoot "Dockerfile") --tag $ImageName $reproducerRoot
if ($LASTEXITCODE -ne 0) {
    throw "docker build failed with exit code $LASTEXITCODE"
}

$containerScript = @"
set -euo pipefail
python3 /work/code/prepare_mpfi_inputs.py \
  --atlas-npz /work/raw/smooth_pou_atlas_coefficients.npz \
  --boxes-csv /work/raw/ball_box_certificate.csv.gz \
  --output /work/output/$runName/results
mv -f \
  /work/output/$runName/results/seed_boxes.bin \
  /work/output/$runName/results/seed_boxes_original.bin
python3 /work/code/widen_tail_seed_boundaries.py \
  /work/output/$runName/results/seed_boxes_original.bin \
  /work/output/$runName/results/seed_boxes.bin
g++ -std=c++17 -O3 -march=native \
  /work/code/mpfi_spline_certificate.cpp \
  /usr/lib/x86_64-linux-gnu/libmpfi.so.0 \
  /lib/x86_64-linux-gnu/libmpfr.so.6 \
  /lib/x86_64-linux-gnu/libgmp.so.10 \
  -o /tmp/mpfi_spline_certificate
/tmp/mpfi_spline_certificate \
  --root /work/output/$runName/results \
  --prec $Precision \
  --max-depth 12 \
  --max-boxes 5000000
gzip -n -f /work/output/$runName/results/mpfi_box_certificate.csv
python3 /work/code/verify_fixed_certificate.py \
  --root /work/output/$runName \
  --minimum-precision $MinimumAuditPrecision
"@

$mount = "type=bind,source=$reproducerRoot,target=/work"
Write-Host "Running the $Precision-bit MPFI calculation and exact audit..."
& docker run --rm --mount $mount $ImageName bash -lc $containerScript
if ($LASTEXITCODE -ne 0) {
    throw "MPFI reproduction or exact audit failed with exit code $LASTEXITCODE"
}

Assert-Sha256 -Path (Join-Path $runResults "atlas_data.bin") -Expected "6c0e3fcf4a072439e3fa8d2e185df1ee1e770c4366268bae1a6a69dcba049fb8"
Assert-Sha256 -Path (Join-Path $runResults "seed_boxes_original.bin") -Expected "dc5816007ccb7f610ee83141c7de6a35f022073b873e5bb5cdeb6223eed47b91"
Assert-Sha256 -Path (Join-Path $runResults "seed_boxes.bin") -Expected "b6b9a3a36b140f1f8c1a81249ba93b8298ef6120c8f9c44e2a09552c791ed02a"

$auditPath = Join-Path $runResults "MPFI_FIXED_CERTIFICATE_AUDIT.json"
$audit = Get-Content -Raw -LiteralPath $auditPath | ConvertFrom-Json
if ($audit.pass -ne $true) {
    throw "Audit report did not record pass=true: $auditPath"
}

$certificatePath = Join-Path $runResults "mpfi_box_certificate.csv.gz"
$certificateHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $certificatePath).Hash.ToLowerInvariant()
$reference256Hash = "38b568dd8ceeb007883aa24d3a4b9a8f909c85679c8e92c4139d0ff5c62a5f41"
if ($Precision -eq 256 -and $certificateHash -cne $reference256Hash) {
    Write-Warning "The exact audit passed, but the 256-bit CSV.GZ differs from the reference hash. Review compiler/package/platform provenance."
}

Write-Host "PASS: exact structural/extrema audit"
Write-Host "Certificate: $certificatePath"
Write-Host "SHA-256:    $certificateHash"
Write-Host "Audit:       $auditPath"
