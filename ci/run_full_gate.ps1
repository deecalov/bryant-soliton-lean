param(
    [Parameter(Mandatory)] [string] $BundleProject,
    [Parameter(Mandatory)] [string] $OutputDirectory,
    [string] $Label = 'ci-full',
    [string] $From = '',
    # Zero selects the thread count from available physical memory at launch.
    # The per-section memory checks in run_verification.ps1 use the same allowance.
    [int] $MaxThreads = 0
)
$ErrorActionPreference = 'Stop'
$memoryPerThreadGiB = 10
$maxLeanThreads = 20
$minLeanThreads = 8
if ($MaxThreads -le 0) {
    # One thread's worth of memory is kept as headroom: the gate re-checks the
    # free memory before every Lean section, and a value that exactly meets
    # the requirement at launch fails there after a small fluctuation.
    $freeGiB = [double] (Get-CimInstance -ClassName Win32_OperatingSystem).FreePhysicalMemory / 1MB
    $MaxThreads = [Math]::Max($minLeanThreads,
        [Math]::Min($maxLeanThreads,
            [Math]::Floor(($freeGiB - $memoryPerThreadGiB) / $memoryPerThreadGiB)))
    Write-Host ('-- run_full_gate: {0:0.0} GiB free, using {1} Lean threads' -f $freeGiB, $MaxThreads)
}
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Console]::OutputEncoding
$env:PYTHONIOENCODING = 'utf-8'
$project = (Resolve-Path -LiteralPath $BundleProject).Path
$output = [IO.Path]::GetFullPath($OutputDirectory)
if (Test-Path -LiteralPath (Join-Path $output 'gate.log')) {
    throw 'This output directory already contains a gate log.'
}
New-Item -ItemType Directory -Force -Path $output | Out-Null
$arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File',
    (Join-Path $project 'run_verification.ps1'), '-NegativeControls',
    '-MaxThreads', "$MaxThreads", '-MemoryPerThreadGiB', "$memoryPerThreadGiB")
if ($From) { $arguments += @('-From', $From) }
$clock = [Diagnostics.Stopwatch]::StartNew()
& powershell.exe @arguments *> (Join-Path $output 'gate.log')
$gateCode = $LASTEXITCODE
$clock.Stop()
"exit=$gateCode elapsed_ms=$($clock.ElapsedMilliseconds)" |
    Set-Content -LiteralPath (Join-Path $output 'gate.exit') -Encoding utf8
$summaryArgs = @((Join-Path $project 'scripts\summarize_gate_log.py'),
    '--project', $project, '--log', (Join-Path $output 'gate.log'),
    '--exit-file', (Join-Path $output 'gate.exit'),
    '--run-json', (Join-Path $project '.lake\gate\GATE_RUN.json'),
    '--label', $Label, '--output', (Join-Path $output 'GATE_RECEIPT.json'))
if (-not $From) { $summaryArgs += '--require-release' }
& python @summaryArgs
$summaryCode = $LASTEXITCODE
if ($gateCode -ne 0) { exit $gateCode }
if ($summaryCode -ne 0) { exit $summaryCode }
& python (Join-Path $project 'ci\collect_gate_artifacts.py') --project $project --output $output
exit $LASTEXITCODE
