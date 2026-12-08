<# Select an already downloaded CI commit without racing a manual gate. #>
param(
    [Parameter(Mandatory)] [string] $SourceRepository,
    [Parameter(Mandatory)] [string] $BundleProject
)
$ErrorActionPreference = 'Stop'
function Git-Checked {
    param([string[]] $Arguments)
    $result = & git @Arguments
    if ($LASTEXITCODE -ne 0) { throw "git failed with exit code $LASTEXITCODE" }
    return $result
}
$source = (Resolve-Path -LiteralPath $SourceRepository).Path
$bundle = (Resolve-Path -LiteralPath $BundleProject).Path
$sha = (Git-Checked -Arguments @('-C', $source, 'rev-parse', 'HEAD')).Trim()
if ($sha -notmatch '^[0-9a-f]{40}$') { throw 'The checked-out source has no exact commit.' }
$gateRoot = Join-Path $bundle '.lake\gate'
New-Item -ItemType Directory -Force -Path $gateRoot | Out-Null
# Same OS lock as run_verification.ps1, held throughout fetch and checkout.
$handle = [IO.File]::Open((Join-Path $gateRoot 'gate.lock'),
    [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
try {
    $dirty = Git-Checked -Arguments @('-C', $bundle, 'status', '--porcelain', '--untracked-files=all')
    if ($dirty) { throw 'The bundle has local changes; refusing to overwrite them.' }
    Git-Checked -Arguments @('-C', $bundle, 'fetch', '--quiet', '--no-tags', $source, $sha)
    Git-Checked -Arguments @('-C', $bundle, 'checkout', '--quiet', '--detach', $sha)
    $dirty = Git-Checked -Arguments @('-C', $bundle, 'status', '--porcelain', '--untracked-files=all')
    if ($dirty) { throw 'The selected bundle is not clean.' }
    Write-Host "Bundle commit: $sha"
}
finally { $handle.Dispose() }
