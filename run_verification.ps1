[CmdletBinding()]
param(
    # Also run the negative controls of negative/manifest.json (mutants that
    # must be rejected, positive controls that must compile) and compare the
    # result with external/NEGATIVE_CONTROLS_RECEIPT.json.  This optional check can take several minutes.
    [switch] $NegativeControls,
    # `full` (default) runs everything.  `static` runs only what needs no Lean
    # toolchain: the Python audits and `--check`s of every generator, the
    # source manifest, the claim registry, module coverage, the source scans
    # and the consistency of the recorded receipts.  This is the profile CI
    # runs on every push.
    [Alias('Profile')] [ValidateSet('full', 'static')] [string] $GateProfile = 'full',
    # Start at this section key (see $sectionOrder below); earlier sections
    # are skipped.  A run with -From or -Skip is a partial gate and prints a
    # different final line, so it can never be mistaken for a full gate.
    [string] $From = '',
    # Section keys to skip.
    [string[]] $Skip = @(),
    # Lean/Lake thread count (LEAN_NUM_THREADS).  Default: the existing
    # environment value, else min(20, logical processors).
    [int] $MaxThreads = 0,
    # Free memory required per Lean thread before a heavy section starts.
    [double] $MemoryPerThreadGiB = 10,
    [switch] $SkipMemoryCheck
)

$ErrorActionPreference = 'Stop'
$project = $PSScriptRoot
$bundle = Split-Path -Parent $project
$bin = Join-Path $bundle 'lean-4.34.0-rc1-windows\bin'
$lake = Join-Path $bin 'lake.exe'
$lean = Join-Path $bin 'lean.exe'
$sharedPackages = Join-Path $bundle 'mathlib4\.lake\packages'
$projectPackages = Join-Path $project '.lake\packages'
$script:lakeOptions = @()
$gateStarted = Get-Date

# ---------------------------------------------------------------- sections

$sectionOrder = @('toolchain', 'external', 'receipts', 'registry', 'chunks', 'dyadic',
    'boundary', 'payload', 'ssa-bounded', 'ssa-mass', 'build', 'axioms', 'smoke', 'negative')
$sectionTitles = @{
    'toolchain'   = 'Toolchain'
    'external'    = 'External MPFI provenance audit'
    'receipts'    = 'Fresh MPFI execution receipt'
    'registry'    = 'Source manifest, claim registry and module coverage'
    'chunks'      = 'Kernel-reduced concrete MPFI chunks'
    'dyadic'      = 'Dyadic scalar witness and hjump certificate families'
    'boundary'    = 'Fixed centered boundary-domain compatibility'
    'payload'     = 'Physical row payload for positive invariant tube'
    'ssa-bounded' = 'Bounded shared-SSA centered replay gate'
    'ssa-mass'    = 'Shared-SSA production replay shard'
    'build'       = 'Lean/Mathlib kernel build'
    'axioms'      = 'Kernel axiom audit'
    'smoke'       = 'Interpreted smoke test'
    'negative'    = 'Negative controls'
}
# Sections that elaborate Lean; skipped by the static profile and guarded by
# the memory check.
$sectionLean = @('chunks', 'dyadic', 'boundary', 'payload', 'ssa-bounded', 'ssa-mass',
    'build', 'axioms', 'smoke', 'negative')
foreach ($key in @($From) + $Skip) {
    if ($key -ne '' -and $sectionOrder -notcontains $key) {
        throw "Unknown section key '$key'. Known keys: $($sectionOrder -join ', ')."
    }
}

$script:fromReached = ($From -eq '')
$script:currentSection = $null
$script:sectionStart = $null
$script:sectionRecords = New-Object System.Collections.ArrayList
$script:skippedSections = New-Object System.Collections.ArrayList

function Get-FreeMemoryGiB {
    $os = Get-CimInstance -ClassName Win32_OperatingSystem
    return [double] $os.FreePhysicalMemory / 1MB
}

function Assert-FreeMemory {
    param([Parameter(Mandatory)] [string] $Key)
    $freeGiB = Get-FreeMemoryGiB
    $needGiB = $script:leanThreads * $MemoryPerThreadGiB
    $invariant = [Globalization.CultureInfo]::InvariantCulture
    Write-Host ('-- memory before {0}: {1} GiB free, {2} threads x {3} GiB = {4} GiB required' -f
        $Key, $freeGiB.ToString('0.0', $invariant), $script:leanThreads,
        $MemoryPerThreadGiB.ToString('0.#', $invariant), $needGiB.ToString('0', $invariant))
    if ($freeGiB -lt $needGiB) {
        throw ("Not enough free memory for $($script:leanThreads) Lean threads before section " +
            "'$Key': $([Math]::Round($freeGiB, 1)) GiB free, $needGiB GiB required. " +
            "Lower -MaxThreads or pass -SkipMemoryCheck.")
    }
}

function Skip-Section {
    param([string] $Key, [string] $Reason)
    Write-Host "-- section $Key skipped ($Reason)"
    [void] $script:sectionRecords.Add(@{ key = $Key; status = 'skipped'; reason = $Reason })
    [void] $script:skippedSections.Add($Key)
}

# Prints the section header, decides whether the section runs, and starts its
# clock.  Every section body is wrapped in `if (Start-Section 'key') { ... ;
# Stop-Section }`, so the body runs in the script scope.
function Start-Section {
    param([Parameter(Mandatory)] [string] $Key)
    $title = $sectionTitles[$Key]
    Write-Host "== $title =="
    if (-not $script:fromReached) {
        if ($Key -eq $From) {
            $script:fromReached = $true
        }
        else {
            Skip-Section $Key "before -From $From"
            return $false
        }
    }
    if ($Skip -contains $Key) {
        Skip-Section $Key '-Skip'
        return $false
    }
    if ($GateProfile -eq 'static' -and $sectionLean -contains $Key) {
        Skip-Section $Key 'static profile: needs Lean'
        return $false
    }
    if ($sectionLean -contains $Key -and -not $SkipMemoryCheck) {
        Assert-FreeMemory $Key
    }
    $script:currentSection = $Key
    $script:sectionStart = Get-Date
    Write-Host ('-- section {0} started {1}' -f $Key, $script:sectionStart.ToString('yyyy-MM-ddTHH:mm:ss.fffK'))
    return $true
}

function Stop-Section {
    $elapsed = (Get-Date) - $script:sectionStart
    # Invariant culture: the summarizer parses this line, and the host locale
    # would otherwise print `1 029,5`.
    Write-Host ('-- section {0} finished in {1} s' -f $script:currentSection,
        $elapsed.TotalSeconds.ToString('0.0', [Globalization.CultureInfo]::InvariantCulture))
    [void] $script:sectionRecords.Add(@{
        key = $script:currentSection
        status = 'passed'
        started = $script:sectionStart.ToString('yyyy-MM-ddTHH:mm:ss.fffK')
        seconds = [Math]::Round($elapsed.TotalSeconds, 1)
    })
    $script:currentSection = $null
}

# ----------------------------------------------------------------- helpers

function Invoke-Checked {
    param(
        [Parameter(Mandatory)] [string] $FilePath,
        [Parameter(Mandatory)] [string[]] $ArgumentList,
        [Parameter(Mandatory)] [string] $WorkingDirectory
    )
    Push-Location -LiteralPath $WorkingDirectory
    try {
        if ($FilePath -eq $lake) { $ArgumentList = $script:lakeOptions + $ArgumentList }
        & $FilePath @ArgumentList
        if ($LASTEXITCODE -ne 0) {
            throw "$FilePath failed with exit code $LASTEXITCODE"
        }
    }
    finally {
        Pop-Location
    }
}

function Invoke-ChunkBatches {
    param(
        [Parameter(Mandatory)] [string] $Directory,
        [Parameter(Mandatory)] [int] $ExpectedCount,
        [Parameter(Mandatory)] [string] $TargetPrefix,
        [Parameter(Mandatory)] [int] $BatchSize
    )
    $chunkFiles = @(Get-ChildItem -LiteralPath $Directory -Filter 'Chunk*.lean' -File |
        Sort-Object Name)
    if ($chunkFiles.Count -ne $ExpectedCount) {
        throw "Expected $ExpectedCount chunks in $Directory, found $($chunkFiles.Count)."
    }
    for ($offset = 0; $offset -lt $chunkFiles.Count; $offset += $BatchSize) {
        $endExclusive = [Math]::Min($offset + $BatchSize, $chunkFiles.Count)
        $batch = $chunkFiles[$offset..($endExclusive - 1)]
        [string[]] $targets = $batch | ForEach-Object {
            "$TargetPrefix.$($_.BaseName)"
        }
        [string[]] $arguments = @('build') + $targets
        Invoke-Checked $lake $arguments $project
    }
}

function Invoke-AxiomCheck {
    # Elaborates one `#print axioms` check file with --trust=0 and keeps its
    # output for scripts/audit_axioms.py, which enforces the exact allowlist
    # {propext, Classical.choice, Quot.sound} over every registered claim.
    param([Parameter(Mandatory)] [string] $File)
    New-Item -ItemType Directory -Force -Path $axiomOutputDir | Out-Null
    $outputPath = Join-Path $axiomOutputDir ((Split-Path -Leaf $File) + '.txt')
    Push-Location -LiteralPath $project
    try {
        $output = (& $lake @script:lakeOptions env lean '--trust=0' $File 2>&1 | Out-String)
        $exitCode = $LASTEXITCODE
        [IO.File]::WriteAllText($outputPath, $output,
            (New-Object System.Text.UTF8Encoding($false)))
        Write-Host $output.TrimEnd()
        if ($exitCode -ne 0) {
            throw "Axiom check $File failed with exit code $exitCode"
        }
        $metadata = @{
            source_binding = $gateStart.inputs.proof_inputs
            run_id = $gateStart.run_id
            output_sha256 = (Get-FileHash -LiteralPath $outputPath -Algorithm SHA256).Hash.ToLower()
        }
        [IO.File]::WriteAllText(($outputPath + '.json'), ($metadata | ConvertTo-Json -Depth 8),
            (New-Object System.Text.UTF8Encoding($false)))
    }
    finally {
        Pop-Location
    }
}

# ------------------------------------------------------------ environment

$gateRoot = Join-Path $project '.lake\gate'
New-Item -ItemType Directory -Force -Path $gateRoot | Out-Null
# The file remains on disk; the exclusive handle, not its existence, is the lock.
$runLock = [IO.File]::Open((Join-Path $gateRoot 'gate.lock'),
    [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
$runDir = Join-Path $gateRoot ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Force -Path $runDir | Out-Null
$axiomOutputDir = Join-Path $runDir 'axiom-audit'
$gateStart = $null
$gateEnd = $null
$runSucceeded = $false
$runFailure = $null
$auditReceipts = @{}
try {
$logicalProcessors = [Environment]::ProcessorCount
if ($MaxThreads -gt 0) {
    $env:LEAN_NUM_THREADS = "$MaxThreads"
}
elseif (-not $env:LEAN_NUM_THREADS) {
    $env:LEAN_NUM_THREADS = "$([Math]::Min(20, $logicalProcessors))"
}
$script:leanThreads = [int] $env:LEAN_NUM_THREADS

$toolchainPresent = (Test-Path -LiteralPath $lake) -and (Test-Path -LiteralPath $lean)
if ($GateProfile -eq 'full') {
    if (-not $toolchainPresent) {
        throw 'Bundled Lean 4.34 toolchain is missing.'
    }
    if (-not (Test-Path -LiteralPath $sharedPackages -PathType Container)) {
        throw 'Bundled Mathlib package cache is missing.'
    }
    # A source-only project archive intentionally omits `.lake`. Reuse the
    # transitive packages already bundled with the sibling Mathlib checkout;
    # otherwise Lake attempts Git clones before it can exploit the local cache.
    New-Item -ItemType Directory -Path $projectPackages -Force | Out-Null
    # Use Lake's supported local override after checking every offline source.
    # The checked-in Git lock remains unchanged, and Git metadata is unnecessary.
    $bundledMathlib = Join-Path $bundle 'mathlib4'
    $offlineOverride = Join-Path $project '.lake\gate\OFFLINE_PACKAGES.json'
    & python.exe (Join-Path $project 'scripts\check_offline_mathlib.py') $bundledMathlib --write-override $offlineOverride
    if ($LASTEXITCODE -ne 0) { throw 'Bundled Mathlib does not match the pinned workspace sources.' }
    $script:lakeOptions = @('--packages=' + $offlineOverride)
    $env:BRYANT_OFFLINE_PACKAGES = $offlineOverride
    Get-ChildItem -LiteralPath $sharedPackages -Directory | ForEach-Object {
        $link = Join-Path $projectPackages $_.Name
        if (-not (Test-Path -LiteralPath $link)) {
            New-Item -ItemType Junction -Path $link -Target $_.FullName | Out-Null
        }
    }
    $env:Path = "$bin;$env:Path"
}
$env:HTTP_PROXY = 'http://127.0.0.1:9'
$env:HTTPS_PROXY = 'http://127.0.0.1:9'
$env:ALL_PROXY = 'http://127.0.0.1:9'
$env:NO_PROXY = ''
$python = (Get-Command python.exe -ErrorAction Stop).Source

Invoke-Checked $python @('scripts\gate_evidence.py', 'start', '--root', $project,
    '--output', (Join-Path $runDir 'INPUTS_BEFORE.json'), '--profile', $GateProfile) $project
$gateStart = Get-Content -LiteralPath (Join-Path $runDir 'INPUTS_BEFORE.json') -Raw | ConvertFrom-Json
Write-Host "-- gate evidence start $($gateStart.run_id) $($gateStart.inputs.project.sha256)"

# ================================================================ sections

if (Start-Section 'toolchain') {
    $totalGiB = [double] (Get-CimInstance -ClassName Win32_OperatingSystem).TotalVisibleMemorySize / 1MB
    Write-Host ('-- host {0} processors={1} memory_gib={2} lean_threads={3} profile={4} negative_controls={5}' -f
        $env:COMPUTERNAME, $logicalProcessors,
        $totalGiB.ToString('0', [Globalization.CultureInfo]::InvariantCulture),
        $script:leanThreads, $GateProfile, [bool] $NegativeControls)
    if ($toolchainPresent) {
        & $lean --version
        if ($LASTEXITCODE -ne 0) { throw 'lean --version failed.' }
        & $lake @script:lakeOptions --version
        if ($LASTEXITCODE -ne 0) { throw 'lake --version failed.' }
    }
    else {
        Write-Host '-- toolchain absent (static profile)'
    }
    & $python --version
    if ($LASTEXITCODE -ne 0) { throw 'python --version failed.' }
    Stop-Section
}

if (Start-Section 'external') {
    Invoke-Checked $python @('-m', 'py_compile',
        'scripts\check_mpfi_certificate.py',
        'scripts\generate_lean_certificate.py',
        'scripts\generate_lean_mpfi_audit.py',
        'scripts\generate_lean_mpfi_rows.py',
        'scripts\generate_lean_mpfi_coverage.py',
        'scripts\generate_lean_mpfi_domain_coverage.py',
        'scripts\generate_lean_mpfi_evaluator_rows.py',
        'scripts\generate_lean_mpfi_evaluator_samples.py',
        'scripts\generate_lean_mpfi_source_correspondence.py',
        'scripts\generate_lean_mpfi_selector_geometry.py',
        'scripts\generate_fixed_centered_replay.py',
        'scripts\generate_shared_ssa_centered_prototype.py',
        'scripts\generate_shared_ssa_mass_primary.py',
        'scripts\generate_shared_ssa_coefficient_reuse.py',
        'scripts\generate_centered_boundary_compatibility.py',
        'scripts\generate_lean_physical_tube_payload.py',
        'scripts\generate_lean_selected_physical_source.py',
        'scripts\prototype_centered_fixed.py',
        'scripts\audit_fixed_centered_boundaries.py',
        'scripts\audit_fixed_centered_full.py',
        'scripts\audit_shadowing_tube.py',
        'scripts\audit_invariant_shadowing_tube.py',
        'scripts\audit_warped_soliton_reduction.py',
        'scripts\generate_warped_curvature.py',
        'scripts\estimate_fixed_dimension_tube_scope.py',
        'scripts\preflight_scalar_1d_certificates.py',
        'scripts\generate_dyadic_cell_probe.py',
        'scripts\generate_dyadic_tube_certificates.py',
        'scripts\generate_dyadic_jump_certificates.py',
        'scripts\generate_dyadic_tip_certificates.py',
        'scripts\generate_scalar_chain_assembly.py',
        'scripts\generate_lean_invariant_tube.py',
        'scripts\audit_mpfi_provenance_chain.py',
        'scripts\generate_source_manifest.py',
        'scripts\summarize_gate_log.py',
        'scripts\run_negative_controls.py',
        'scripts\generate_claims.py',
        'scripts\audit_axioms.py',
        'scripts\audit_module_coverage.py',
        'external\mpfi_reproducer\code\prepare_mpfi_inputs.py',
        'external\mpfi_reproducer\code\verify_fixed_certificate.py',
        'external\mpfi_reproducer\code\widen_tail_seed_boundaries.py') $project
    Invoke-Checked $python @('scripts\check_mpfi_certificate.py',
        'external\mpfi_box_certificate.csv.gz',
        '--report', 'verification_report.json') $project
    Invoke-Checked $python @('scripts\generate_lean_mpfi_audit.py',
        'verification_report.json',
        'BryantVerification\Generated\MPFIAuditData.lean', '--check') $project
    Invoke-Checked $python @('scripts\generate_lean_certificate.py',
        'data\mpfi_certificate_summary.json',
        'BryantVerification\Generated\MPFIData.lean', '--check') $project
    Invoke-Checked $python @('scripts\generate_lean_mpfi_rows.py',
        'external\mpfi_box_certificate.csv.gz',
        'BryantVerification\Generated\MPFIRowChunks',
        '--aggregate', 'BryantVerification\Generated\MPFIRowChunks.lean',
        '--chunk-size', '512', '--check') $project
    Invoke-Checked $python @('scripts\generate_lean_mpfi_coverage.py',
        'external\mpfi_box_certificate.csv.gz',
        '--seed', 'external\mpfi_reproducer\results\seed_boxes.bin',
        '--target', 'BryantVerification\Generated\MPFICoverageChunks',
        '--aggregate', 'BryantVerification\Generated\MPFICoverageChunks.lean',
        '--target-rows', '512', '--check') $project
    Invoke-Checked $python @('scripts\generate_lean_mpfi_domain_coverage.py',
        'external\mpfi_box_certificate.csv.gz',
        '--seed', 'external\mpfi_reproducer\results\seed_boxes.bin',
        '--target', 'BryantVerification\Generated\MPFIDomainCoverageChunks',
        '--aggregate', 'BryantVerification\Generated\MPFIDomainCoverageChunks.lean',
        '--strips-per-chunk', '16', '--check') $project
    Invoke-Checked $python @('scripts\generate_lean_mpfi_evaluator_rows.py',
        'external\mpfi_box_certificate.csv.gz',
        'external\mpfi_reproducer\results\atlas_data.bin',
        'BryantVerification\Generated\MPFIEvaluatorChunks',
        '--knot-module', 'BryantVerification\Generated\MPFIEvaluatorData.lean',
        '--midpoint-module', 'BryantVerification\Generated\MPFIMidpointData.lean',
        '--aggregate', 'BryantVerification\Generated\MPFIEvaluatorChunks.lean',
        '--chunk-size', '512', '--check') $project
    Invoke-Checked $python @('scripts\generate_lean_mpfi_evaluator_samples.py',
        'external\mpfi_box_certificate.csv.gz',
        'external\mpfi_reproducer\results\atlas_data.bin',
        'BryantVerification\Generated\MPFIEvaluatorSamples.lean', '--check') $project
    Invoke-Checked $python @('scripts\generate_lean_mpfi_source_correspondence.py',
        'external\mpfi_box_certificate.csv.gz',
        'BryantVerification\Generated\MPFISourceChunks',
        '--aggregate', 'BryantVerification\Generated\MPFISourceChunks.lean',
        '--chunk-size', '512', '--leaf-size', '64', '--check') $project
    Invoke-Checked $python @('scripts\generate_lean_mpfi_selector_geometry.py',
        '--source', 'external\mpfi_box_certificate.csv.gz',
        '--atlas', 'external\mpfi_reproducer\results\atlas_data.bin',
        '--output-dir', 'BryantVerification\Generated\MPFISelectorGeometryChunks',
        '--aggregate-output',
            'BryantVerification\Generated\MPFISelectorGeometryChunks.lean',
        '--check') $project
    Invoke-Checked $python @('scripts\generate_fixed_centered_replay.py',
        '--target', 'BryantVerification\Generated\MPFIFixedCenteredRepresentative.lean',
        '--check') $project
    Invoke-Checked $python @('scripts\generate_fixed_centered_replay.py',
        '--all-atlas-dir', 'BryantVerification\Generated\MPFIFixedAtlas',
        '--all-chunk-dir', 'BryantVerification\Generated\MPFIFixedCenteredChunks',
        '--boundary-dir', 'BryantVerification\Generated\MPFIFixedBoundaryChunks',
        '--check') $project
    Invoke-Checked $python @('scripts\generate_shared_ssa_centered_prototype.py',
        '--index', '0', '--namespace', 'TipRow000000',
        '--check',
            'BryantVerification\Generated\MPFISharedSSAReplayTipRow000000.lean') $project
    Invoke-Checked $python @('scripts\generate_shared_ssa_centered_prototype.py',
        '--index', '0', '--namespace', 'TipRow000000Boundary000',
        '--boundary-ordinal', '0', '--check',
            'BryantVerification\Generated\MPFISharedSSAReplayTipRow000000Boundary000.lean') $project
    Invoke-Checked $python @('scripts\generate_shared_ssa_centered_prototype.py',
        '--index', '0', '--namespace', 'TipRow000000Boundary001',
        '--boundary-ordinal', '1', '--check',
            'BryantVerification\Generated\MPFISharedSSAReplayTipRow000000Boundary001.lean') $project
    Invoke-Checked $python @('scripts\generate_shared_ssa_centered_prototype.py',
        '--index', '0', '--namespace', 'TipRow000000Boundary002',
        '--boundary-ordinal', '2', '--check',
            'BryantVerification\Generated\MPFISharedSSAReplayTipRow000000Boundary002.lean') $project
    Invoke-Checked $python @('scripts\generate_shared_ssa_centered_prototype.py',
        '--index', '89240', '--namespace', 'TailRow089240', '--check',
            'BryantVerification\Generated\MPFISharedSSAReplayTailRow089240.lean') $project
    Invoke-Checked $python @('scripts\generate_shared_ssa_mass_primary.py',
        '--start', '1', '--count', '4',
        '--output-dir',
            'BryantVerification\Generated\MPFISharedSSAMassPrimary\Chunk000',
        '--aggregate',
            'BryantVerification\Generated\MPFISharedSSAMassPrimary\Chunk000.lean',
        '--module-prefix',
            'BryantVerification.Generated.MPFISharedSSAMassPrimary.Chunk000',
        '--namespace', 'Chunk000', '--check') $project
    Invoke-Checked $python @('scripts\generate_shared_ssa_mass_primary.py',
        '--start', '8', '--count', '2',
        '--output-dir',
            'BryantVerification\Generated\MPFISharedSSAMassBaseline\Pair008009',
        '--aggregate',
            'BryantVerification\Generated\MPFISharedSSAMassBaseline\Pair008009.lean',
        '--module-prefix',
            'BryantVerification.Generated.MPFISharedSSAMassBaseline.Pair008009',
        '--namespace', 'BaselinePair008009', '--check') $project
    Invoke-Checked $python @('scripts\generate_shared_ssa_coefficient_reuse.py',
        '--indices', '8', '9',
        '--key-output',
            'BryantVerification\Generated\MPFISharedSSACoefficientReuse\Keys\TipN000C008Box000.lean',
        '--key-module',
            'BryantVerification.Generated.MPFISharedSSACoefficientReuse.Keys.TipN000C008Box000',
        '--key-namespace', 'Keys.TipN000C008Box000',
        '--row-output-dir',
            'BryantVerification\Generated\MPFISharedSSACoefficientReuse\Pair008009',
        '--row-module-prefix',
            'BryantVerification.Generated.MPFISharedSSACoefficientReuse.Pair008009',
        '--aggregate',
            'BryantVerification\Generated\MPFISharedSSACoefficientReuse\Pair008009.lean',
        '--aggregate-namespace', 'Pair008009', '--check') $project
    Invoke-Checked $python @('scripts\generate_centered_boundary_compatibility.py',
        '--check') $project
    Invoke-Checked $python @('scripts\audit_shadowing_tube.py', '--check') $project
    Invoke-Checked $python @('scripts\audit_invariant_shadowing_tube.py',
        'external\mpfi_box_certificate.csv.gz',
        'external\mpfi_reproducer\raw\smooth_pou_atlas_coefficients.npz',
        'external\SHADOWING_TUBE_AUDIT.json',
        'external\INVARIANT_SHADOWING_TUBE_AUDIT.json', '--check') $project
    Invoke-Checked $python @('scripts\generate_lean_invariant_tube.py',
        '--source', 'external\INVARIANT_SHADOWING_TUBE_AUDIT.json',
        '--output', 'BryantVerification\Generated\InvariantTubeChunks',
        '--recurrence-output',
            'BryantVerification\Generated\InvariantTubeRecurrenceChunks',
        '--attachment-output',
            'BryantVerification\Generated\InvariantTubeAttachmentChunks',
        '--chunk-size', '16', '--recurrence-chunk-size', '16', '--check') $project
    Invoke-Checked $python @('scripts\generate_dyadic_tube_certificates.py',
        '--check') $project
    Invoke-Checked $python @('scripts\generate_dyadic_jump_certificates.py',
        '--check') $project
    Invoke-Checked $python @('scripts\generate_dyadic_tip_certificates.py',
        '--check') $project
    Invoke-Checked $python @('scripts\generate_scalar_chain_assembly.py',
        '--check') $project
    Invoke-Checked $python @('scripts\generate_lean_physical_tube_payload.py',
        '--check') $project
    Invoke-Checked $python @('scripts\generate_lean_selected_physical_source.py',
        '--check') $project
    Invoke-Checked $python @('scripts\audit_fixed_centered_full.py',
        '--precision', '96', '--workers', '4', '--check') $project
    Invoke-Checked $python @('scripts\audit_warped_soliton_reduction.py',
        '--check') $project
    Invoke-Checked $python @('scripts\generate_warped_curvature.py',
        '--check') $project
    Stop-Section
}

if (Start-Section 'receipts') {
    $executionReceiptPath = Join-Path $project 'external\MPFI_EXECUTION_20260821.json'
    $executionReceipt = Get-Content -LiteralPath $executionReceiptPath -Raw |
        ConvertFrom-Json
    if (-not $executionReceipt.result.pass -or
        -not $executionReceipt.result.exact_audit_checks_all_true -or
        -not $executionReceipt.result.deterministic_reference_match) {
        throw 'The recorded fresh MPFI execution is not a complete PASS.'
    }
    $executionArtifacts = [ordered]@{
        'mpfi_box_certificate.csv.gz' = 'external\mpfi_reproducer\output\precision_256\results\mpfi_box_certificate.csv.gz'
        'atlas_data.bin' = 'external\mpfi_reproducer\output\precision_256\results\atlas_data.bin'
        'seed_boxes_original.bin' = 'external\mpfi_reproducer\output\precision_256\results\seed_boxes_original.bin'
        'seed_boxes.bin' = 'external\mpfi_reproducer\output\precision_256\results\seed_boxes.bin'
        'mpfi_spline_certificate.cpp' = 'external\mpfi_reproducer\output\precision_256\code\mpfi_spline_certificate.cpp'
        'mpfi_certificate_summary.json' = 'external\mpfi_reproducer\output\precision_256\results\mpfi_certificate_summary.json'
        'MPFI_FIXED_CERTIFICATE_AUDIT.json' = 'external\mpfi_reproducer\output\precision_256\results\MPFI_FIXED_CERTIFICATE_AUDIT.json'
    }
    foreach ($artifactName in $executionArtifacts.Keys) {
        $artifactPath = Join-Path $project $executionArtifacts[$artifactName]
        $expected = $executionReceipt.artifacts.PSObject.Properties[$artifactName].Value
        $actual = Get-Item -LiteralPath $artifactPath
        $actualHash = (Get-FileHash -LiteralPath $artifactPath -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actual.Length -ne $expected.bytes -or $actualHash -ne $expected.sha256) {
            throw "Fresh execution artifact mismatch: $artifactName"
        }
    }
    Invoke-Checked $python @('scripts\estimate_fixed_dimension_tube_scope.py',
        '--check') $project
    Invoke-Checked $python @('scripts\audit_mpfi_provenance_chain.py', '--check') $project
    Stop-Section
}

if (Start-Section 'registry') {
    Invoke-Checked $python @('scripts\generate_source_manifest.py',
        '.', 'SOURCE_MANIFEST.json', '--check') $project
    # The five `#print axioms` check files are generated from claims.json, and
    # every Lean source file must be reachable by the gate or listed there as
    # not gated with a reason.
    Invoke-Checked $python @('scripts\generate_claims.py', '--check') $project
    Invoke-Checked $python @('scripts\audit_module_coverage.py', '--check') $project
    # The recorded receipts must agree with the registries they were produced
    # from: every claim of claims.json has an allowlisted axiom set in
    # external/AXIOM_AUDIT.json, and external/NEGATIVE_CONTROLS_RECEIPT.json
    # belongs to the current negative/manifest.json with every control passing.
    # The full profile re-derives both receipts later; the static profile has
    # only this consistency check.
    # Full runs create fresh evidence after elaboration. Static runs must prove
    # that the stored evidence is bound to these exact proof inputs.
    if ($GateProfile -eq 'static') {
        Invoke-Checked $python @('scripts\audit_axioms.py', '--receipt-only') $project
        Invoke-Checked $python @('scripts\run_negative_controls.py', '--receipt-only') $project
    }
    Invoke-Checked $python @('tests\test_gate_evidence.py') $project

    $leanSources = @(
        Get-ChildItem -LiteralPath (Join-Path $project 'BryantVerification') -Filter '*.lean' -File -Recurse
        Get-Item -LiteralPath (Join-Path $project 'BryantVerification.lean')
        Get-Item -LiteralPath (Join-Path $project 'Main.lean')
        Get-Item -LiteralPath (Join-Path $project 'AXLE_CHECK.lean')
        Get-Item -LiteralPath (Join-Path $project 'KERNEL_AXIOMS_CHECK.lean')
    )
    $forbidden = $leanSources |
        Select-String -Pattern '\b(sorry|admit)\b|^\s*axiom\b' -CaseSensitive
    if ($forbidden) {
        $forbidden | ForEach-Object { Write-Error $_.ToString() }
        throw 'Forbidden sorry/admit/axiom found in project Lean sources.'
    }
    $trustBypass = $leanSources |
        Select-String -Pattern '\bby\s+native_decide\b|^\s*native_decide\b|\bLean\.ofReduceBool\b'
    if ($trustBypass) {
        $trustBypass | ForEach-Object { Write-Error $_.ToString() }
        throw 'Forbidden native decision trust bypass found in project Lean sources.'
    }
    Write-Host "PASS: $($leanSources.Count) Lean sources scanned for sorry/admit/axiom and native bypasses"
    Stop-Section
}

# These generated modules contain independent kernel reductions.  A cold Lake
# build may otherwise launch hundreds of expensive elaborations at once.
if (Start-Section 'chunks') {
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\MPFIRowChunks') 202 `
        'BryantVerification.Generated.MPFIRowChunks' 16
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.MPFIRowChunks') $project
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\MPFIEvaluatorChunks') 202 `
        'BryantVerification.Generated.MPFIEvaluatorChunks' 8
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.MPFIEvaluatorChunks') $project
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\MPFISelectorGeometryChunks') 202 `
        'BryantVerification.Generated.MPFISelectorGeometryChunks' 4
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.MPFISelectorGeometryChunks') $project
    Invoke-Checked $lake @('env', 'lean', '--trust=0',
        'BryantVerification\Generated\MPFISelectorGeometryChunks.lean') $project
    Invoke-Checked $lake @('env', 'lean', '--trust=0',
        'BryantVerification\ConcreteMPFISelectorGeometryFacts.lean') $project
    Invoke-Checked $lake @('env', 'lean', '--trust=0',
        'BryantVerification\ConcreteMPFISelectorGeometry.lean') $project
    Invoke-AxiomCheck 'SELECTOR_GEOMETRY_AXIOMS_CHECK.lean'
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\MPFICoverageChunks') 203 `
        'BryantVerification.Generated.MPFICoverageChunks' 12
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.MPFICoverageChunks') $project
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\MPFIDomainCoverageChunks') 78 `
        'BryantVerification.Generated.MPFIDomainCoverageChunks' 6
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.MPFIDomainCoverageChunks') $project
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\InvariantTubeChunks\N3') 34 `
        'BryantVerification.Generated.InvariantTubeChunks.N3' 2
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\InvariantTubeChunks\N4') 16 `
        'BryantVerification.Generated.InvariantTubeChunks.N4' 2
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\InvariantTubeChunks\N5') 16 `
        'BryantVerification.Generated.InvariantTubeChunks.N5' 2
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\InvariantTubeChunks\N6') 16 `
        'BryantVerification.Generated.InvariantTubeChunks.N6' 2
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.InvariantTube') $project
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\InvariantTubeRecurrenceChunks\N3') 34 `
        'BryantVerification.Generated.InvariantTubeRecurrenceChunks.N3' 2
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\InvariantTubeRecurrenceChunks\N4') 16 `
        'BryantVerification.Generated.InvariantTubeRecurrenceChunks.N4' 2
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\InvariantTubeRecurrenceChunks\N5') 16 `
        'BryantVerification.Generated.InvariantTubeRecurrenceChunks.N5' 2
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\InvariantTubeRecurrenceChunks\N6') 16 `
        'BryantVerification.Generated.InvariantTubeRecurrenceChunks.N6' 2
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.InvariantTubeRecurrence') $project
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\InvariantTubeAttachmentChunks\N3') 34 `
        'BryantVerification.Generated.InvariantTubeAttachmentChunks.N3' 2
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\InvariantTubeAttachmentChunks\N4') 16 `
        'BryantVerification.Generated.InvariantTubeAttachmentChunks.N4' 2
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\InvariantTubeAttachmentChunks\N5') 16 `
        'BryantVerification.Generated.InvariantTubeAttachmentChunks.N5' 2
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\InvariantTubeAttachmentChunks\N6') 16 `
        'BryantVerification.Generated.InvariantTubeAttachmentChunks.N6' 2
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.InvariantTubeAttachment') $project
    Invoke-Checked $lake @('env', 'lean', '--trust=0',
        'BryantVerification\Generated\InvariantTubeRecurrence.lean') $project
    Invoke-Checked $lake @('env', 'lean', '--trust=0',
        'BryantVerification\Generated\InvariantTubeAttachment.lean') $project
    Stop-Section
}

if (Start-Section 'dyadic') {
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\DyadicTubeWitnessChunks\N3') 34 `
        'BryantVerification.Generated.DyadicTubeWitnessChunks.N3' 8
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\DyadicTubeWitnessChunks\N4') 16 `
        'BryantVerification.Generated.DyadicTubeWitnessChunks.N4' 8
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\DyadicTubeWitnessChunks\N5') 16 `
        'BryantVerification.Generated.DyadicTubeWitnessChunks.N5' 8
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\DyadicTubeWitnessChunks\N6') 16 `
        'BryantVerification.Generated.DyadicTubeWitnessChunks.N6' 8
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.DyadicTubeWitness') $project
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\DyadicJumpWitnessChunks\N3') 34 `
        'BryantVerification.Generated.DyadicJumpWitnessChunks.N3' 8
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\DyadicJumpWitnessChunks\N4') 16 `
        'BryantVerification.Generated.DyadicJumpWitnessChunks.N4' 8
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\DyadicJumpWitnessChunks\N5') 16 `
        'BryantVerification.Generated.DyadicJumpWitnessChunks.N5' 8
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\DyadicJumpWitnessChunks\N6') 16 `
        'BryantVerification.Generated.DyadicJumpWitnessChunks.N6' 8
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.DyadicJumpWitness') $project
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.DyadicTipWitness') $project
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.ScalarChainAssemblyFamily') $project
    Invoke-Checked $lake @('build',
        'BryantVerification.BryantSolitonCapstone') $project
    Invoke-Checked $lake @('build',
        'BryantVerification.SolitonReduction') $project
    Stop-Section
}

if (Start-Section 'boundary') {
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\MPFICenteredBoundaryCompatibilityChunks') 202 `
        'BryantVerification.Generated.MPFICenteredBoundaryCompatibilityChunks' 2
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.MPFICenteredBoundaryCompatibilityChunks') $project
    Invoke-Checked $lake @('env', 'lean', '--trust=0',
        'BryantVerification\Generated\MPFICenteredBoundaryCompatibilityChunks.lean') $project
    Invoke-Checked $lake @('build',
        'BryantVerification.ConcreteMPFICenteredBoundaryCompatibility') $project
    Invoke-Checked $lake @('env', 'lean', '--trust=0',
        'BryantVerification\ConcreteMPFICenteredBoundaryCompatibility.lean') $project
    Invoke-AxiomCheck 'CENTERED_BOUNDARY_COMPATIBILITY_AXIOMS_CHECK.lean'
    Stop-Section
}

if (Start-Section 'payload') {
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\PhysicalTubePayloadChunks\N3') 34 `
        'BryantVerification.Generated.PhysicalTubePayloadChunks.N3' 1
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\PhysicalTubePayloadChunks\N4') 16 `
        'BryantVerification.Generated.PhysicalTubePayloadChunks.N4' 1
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\PhysicalTubePayloadChunks\N5') 16 `
        'BryantVerification.Generated.PhysicalTubePayloadChunks.N5' 1
    Invoke-ChunkBatches `
        (Join-Path $project 'BryantVerification\Generated\PhysicalTubePayloadChunks\N6') 16 `
        'BryantVerification.Generated.PhysicalTubePayloadChunks.N6' 1
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.PhysicalTubePayload') $project
    Invoke-Checked $lake @('env', 'lean', '--trust=0',
        'BryantVerification\Generated\PhysicalTubePayload.lean') $project
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.SelectedPhysicalSourceChunks.N3.Chunk000') $project
    Invoke-Checked $lake @('env', 'lean', '--trust=0',
        'BryantVerification\Generated\SelectedPhysicalSourceChunks\N3\Chunk000.lean') $project
    Invoke-Checked $lake @('build',
        'BryantVerification.ConcretePositiveAtlasTrajectory') $project
    Invoke-Checked $lake @('env', 'lean', '--trust=0',
        'BryantVerification\ConcretePositiveAtlasTrajectory.lean') $project
    Stop-Section
}

# Each bounded shared-SSA replay is intentionally checked in its own process:
# the explicit fixed-point terms are memory-heavy even though the represented
# set is small.  These targets certify only the listed representatives, not a
# mass CenteredBoundaryCompatible theorem.
if (Start-Section 'ssa-bounded') {
    $boundedReplayModules = @(
        @{
            Target = 'BryantVerification.MPFISharedSSAReplayCore'
            Source = 'BryantVerification\MPFISharedSSAReplayCore.lean'
        },
        @{
            Target = 'BryantVerification.MPFISharedSSAChartContinuations'
            Source = 'BryantVerification\MPFISharedSSAChartContinuations.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSAReplayTipRow000000'
            Source = 'BryantVerification\Generated\MPFISharedSSAReplayTipRow000000.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSAReplayTipRow000000Boundary000'
            Source = 'BryantVerification\Generated\MPFISharedSSAReplayTipRow000000Boundary000.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSAReplayTipRow000000Boundary001'
            Source = 'BryantVerification\Generated\MPFISharedSSAReplayTipRow000000Boundary001.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSAReplayTipRow000000Boundary002'
            Source = 'BryantVerification\Generated\MPFISharedSSAReplayTipRow000000Boundary002.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSAReplayTipRow000000Family'
            Source = 'BryantVerification\Generated\MPFISharedSSAReplayTipRow000000Family.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSAReplayTailRow089240'
            Source = 'BryantVerification\Generated\MPFISharedSSAReplayTailRow089240.lean'
        }
    )
    foreach ($boundedReplayModule in $boundedReplayModules) {
        Invoke-Checked $lake @('build', $boundedReplayModule.Target) $project
        Invoke-Checked $lake @('env', 'lean', '--trust=0',
            $boundedReplayModule.Source) $project
    }
    Stop-Section
}

# This production shard deliberately stays small: one exact replay currently
# needs roughly 30 seconds and several GiB of memory.  Its purpose is a real
# kernel workload plus a measured scaling bound, not a false claim that all
# 103016 primary rows have been materialized.
if (Start-Section 'ssa-mass') {
    $massReplayModules = @(
        @{
            Target = 'BryantVerification.MPFISharedSSACoefficientStage'
            Source = 'BryantVerification\MPFISharedSSACoefficientStage.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSAMassPrimary.Chunk000.Row000001'
            Source = 'BryantVerification\Generated\MPFISharedSSAMassPrimary\Chunk000\Row000001.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSAMassPrimary.Chunk000.Row000002'
            Source = 'BryantVerification\Generated\MPFISharedSSAMassPrimary\Chunk000\Row000002.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSAMassPrimary.Chunk000.Row000003'
            Source = 'BryantVerification\Generated\MPFISharedSSAMassPrimary\Chunk000\Row000003.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSAMassPrimary.Chunk000.Row000004'
            Source = 'BryantVerification\Generated\MPFISharedSSAMassPrimary\Chunk000\Row000004.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSACoefficientReuse.Keys.TipN000C008Box000'
            Source = 'BryantVerification\Generated\MPFISharedSSACoefficientReuse\Keys\TipN000C008Box000.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSACoefficientReuse.Pair008009.Row000008'
            Source = 'BryantVerification\Generated\MPFISharedSSACoefficientReuse\Pair008009\Row000008.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSACoefficientReuse.Pair008009.Row000009'
            Source = 'BryantVerification\Generated\MPFISharedSSACoefficientReuse\Pair008009\Row000009.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSAMassBaseline.Pair008009.Row000008'
            Source = 'BryantVerification\Generated\MPFISharedSSAMassBaseline\Pair008009\Row000008.lean'
        },
        @{
            Target = 'BryantVerification.Generated.MPFISharedSSAMassBaseline.Pair008009.Row000009'
            Source = 'BryantVerification\Generated\MPFISharedSSAMassBaseline\Pair008009\Row000009.lean'
        }
    )
    foreach ($massReplayModule in $massReplayModules) {
        Invoke-Checked $lake @('build', $massReplayModule.Target) $project
        Invoke-Checked $lake @('env', 'lean', '--trust=0',
            $massReplayModule.Source) $project
    }
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.MPFISharedSSAMassPrimary.Chunk000') $project
    Invoke-Checked $lake @('env', 'lean', '--trust=0',
        'BryantVerification\Generated\MPFISharedSSAMassPrimary\Chunk000.lean') $project
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.MPFISharedSSACoefficientReuse.Pair008009') $project
    Invoke-Checked $lake @('env', 'lean', '--trust=0',
        'BryantVerification\Generated\MPFISharedSSACoefficientReuse\Pair008009.lean') $project
    Invoke-Checked $lake @('build',
        'BryantVerification.Generated.MPFISharedSSAMassBaseline.Pair008009') $project
    Invoke-Checked $lake @('env', 'lean', '--trust=0',
        'BryantVerification\Generated\MPFISharedSSAMassBaseline\Pair008009.lean') $project
    Invoke-AxiomCheck 'BryantVerification\MPFISharedSSAMassPrimaryChunk000Axioms.lean'
    Invoke-AxiomCheck 'BryantVerification\MPFISharedSSACoefficientReusePair008009Axioms.lean'
    Stop-Section
}

if (Start-Section 'build') {
    Invoke-Checked $lake @('build') $project
    Invoke-Checked $lake @('env', 'lean', 'AXLE_CHECK.lean') $project
    Stop-Section
}

if (Start-Section 'axioms') {
    # A resumed run must not borrow old outputs from skipped sections.
    $claimRegistry = Get-Content -LiteralPath (Join-Path $project 'claims.json') -Raw | ConvertFrom-Json
    foreach ($check in $claimRegistry.check_files.PSObject.Properties.Name) {
        $path = Join-Path $axiomOutputDir ((Split-Path -Leaf $check) + '.txt')
        if (-not (Test-Path -LiteralPath $path)) { Invoke-AxiomCheck $check }
    }
    # Exact audit of all five check-file outputs: every claim of claims.json is
    # reported exactly once, only {propext, Classical.choice, Quot.sound} occur,
    # no native-reduction bypass and no Lean error appear, and the recorded
    # per-run receipt is bound to the current proof sources.
    Invoke-Checked $python @('scripts\audit_axioms.py',
        '--outputs-dir', $axiomOutputDir, '--run-id', $gateStart.run_id,
        '--output', (Join-Path $runDir 'AXIOM_AUDIT.json')) $project
    Stop-Section
}

if (Start-Section 'smoke') {
    # `lake exe` would natively compile most imported Mathlib C objects.  `lean
    # --run` executes the same main after elaboration without that irrelevant cost.
    Invoke-Checked $lake @('env', 'lean', '--run', 'Main.lean') $project
    Stop-Section
}

if ($NegativeControls) {
    if (Start-Section 'negative') {
        # Every mutant of negative/manifest.json must be rejected by the kernel
        # and every positive control must compile; fresh evidence goes into
        # this run's artifact directory. The unmodified module of every mutant
        # is compiled as a baseline, so a rejection is never mistaken for a
        # broken import.
        Invoke-Checked $python @('scripts\run_negative_controls.py',
            '--workers', '6', '--run-id', $gateStart.run_id,
            '--scratch', (Join-Path $runDir 'negative'),
            '--output', (Join-Path $runDir 'NEGATIVE_CONTROLS_RECEIPT.json')) $project
        Stop-Section
    }
}
else {
    Write-Host '== Negative controls =='
    Skip-Section 'negative' 'negative controls disabled'
}

# ================================================================== receipt

Invoke-Checked $python @('scripts\gate_evidence.py', 'finish', '--root', $project,
    '--start', (Join-Path $runDir 'INPUTS_BEFORE.json'),
    '--output', (Join-Path $runDir 'INPUTS_AFTER.json'), '--profile', $GateProfile) $project
$gateEnd = Get-Content -LiteralPath (Join-Path $runDir 'INPUTS_AFTER.json') -Raw | ConvertFrom-Json
Write-Host "-- gate evidence finish $($gateStart.run_id) $($gateEnd.inputs.project.sha256)"
$runSucceeded = $true
}
catch {
    $runFailure = $_.Exception.Message
    if ($script:currentSection) {
        [void] $script:sectionRecords.Add(@{ key = $script:currentSection; status = 'failed' })
    }
    throw
}
finally {
$gateFinished = Get-Date
foreach ($name in @('AXIOM_AUDIT', 'NEGATIVE_CONTROLS_RECEIPT')) {
    $path = Join-Path $runDir ($name + '.json')
    if (Test-Path -LiteralPath $path) {
        $auditReceipts[$name] = @{
            path = '.lake/gate/' + (Split-Path -Leaf $runDir) + '/' + $name + '.json'
            sha256 = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLower()
        }
    }
}
$runReceipt = [ordered]@{
    receipt_version = 2
    generator = 'run_verification.ps1'
    run_id = if ($gateStart) { $gateStart.run_id } else { $null }
    inputs_before = if ($gateStart) { $gateStart.inputs } else { $null }
    inputs_after = if ($gateEnd) { $gateEnd.inputs } else { $null }
    inputs_unchanged = [bool] ($gateEnd -and $gateEnd.unchanged)
    audit_receipts = $auditReceipts
    failure = $runFailure
    profile = $GateProfile
    negative_controls = [bool] $NegativeControls
    from = $From
    skip = @($Skip)
    host = $env:COMPUTERNAME
    logical_processors = $logicalProcessors
    lean_threads = $script:leanThreads
    started = $gateStarted.ToString('yyyy-MM-ddTHH:mm:ss.fffK')
    finished = $gateFinished.ToString('yyyy-MM-ddTHH:mm:ss.fffK')
    elapsed_seconds = [Math]::Round(($gateFinished - $gateStarted).TotalSeconds, 1)
    sections = @($script:sectionRecords)
    complete = ($runSucceeded -and $GateProfile -eq 'full' -and $NegativeControls -and
        $From -eq '' -and $Skip.Count -eq 0 -and $script:skippedSections.Count -eq 0)
}
$runPath = Join-Path $runDir 'GATE_RUN.json'
$runText = ($runReceipt | ConvertTo-Json -Depth 12) + "`n"
[IO.File]::WriteAllText($runPath, $runText,
    (New-Object System.Text.UTF8Encoding($false)))
[IO.File]::WriteAllText((Join-Path $gateRoot 'GATE_RUN.json'), $runText,
    (New-Object System.Text.UTF8Encoding($false)))
Write-Host "-- run receipt written to $runPath"
$runLock.Dispose()
}

if ($From -ne '' -or $Skip.Count -gt 0) {
    Write-Host "PARTIAL GATE COMPLETED (explicit section selection)"
}
elseif ($GateProfile -eq 'static') {
    Write-Host 'ALL STATIC BRYANT CHECKS PASSED (profile static; no Lean elaboration)'
}
elseif ($script:skippedSections.Count -gt 0) {
    Write-Host "PARTIAL GATE COMPLETED (skipped sections: $($script:skippedSections -join ', '))"
}
else {
    Write-Host 'ALL MATHLIB BRYANT CHECKS PASSED'
}
