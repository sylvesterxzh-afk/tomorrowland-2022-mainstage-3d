# Joins the split model from the GitHub release and checks its SHA-256.
# Usage: put this script next to the two .part files, then run  .\join-model.ps1
param(
    [string]$Dir = $PSScriptRoot,
    [string]$Name = 'tomorrowland-2022-mainstage-r85.blend'
)
$ErrorActionPreference = 'Stop'
$expected = '6476629f18ef5086d902432f039c6199cc4295a5a42d0f147ee57a562ecae1c2'
$out = Join-Path $Dir $Name
if (Test-Path -LiteralPath $out) { throw "$out already exists. Move it away first." }
$parts = 0..1 | ForEach-Object { Join-Path $Dir "$Name.$_.part" }
foreach ($p in $parts) { if (-not (Test-Path -LiteralPath $p)) { throw "Missing part: $p" } }

$dst = [IO.File]::Create($out)
try {
    foreach ($p in $parts) {
        $src = [IO.File]::OpenRead($p)
        try { $src.CopyTo($dst, 4MB) } finally { $src.Dispose() }
    }
} finally { $dst.Dispose() }

$actual = (Get-FileHash -LiteralPath $out -Algorithm SHA256).Hash.ToLower()
if ($actual -ne $expected) { throw "SHA-256 mismatch: $actual. Download the parts again." }
Write-Output "OK: $out"
