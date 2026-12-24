[CmdletBinding()]
param(
    [string]$OutputDirectory
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
if (-not $OutputDirectory) {
    $OutputDirectory = Join-Path $repo 'dist'
}
$OutputDirectory = [System.IO.Path]::GetFullPath($OutputDirectory)

New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$stage = Join-Path $OutputDirectory 'origin-plotting'
if (Test-Path -LiteralPath $stage) {
    Remove-Item -LiteralPath $stage -Recurse -Force
}
New-Item -ItemType Directory -Path $stage -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $stage 'agents') -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $stage 'scripts') -Force | Out-Null

foreach ($file in @('SKILL.md', 'LICENSE', 'requirements.txt', 'requirements-advanced.txt')) {
    Copy-Item -LiteralPath (Join-Path $repo $file) -Destination $stage
}
Copy-Item -LiteralPath (Join-Path $repo 'packaging\README.md') -Destination (Join-Path $stage 'README.md')
Copy-Item -LiteralPath (Join-Path $repo 'agents\openai.yaml') -Destination (Join-Path $stage 'agents\openai.yaml')
Get-ChildItem -LiteralPath (Join-Path $repo 'scripts') -File | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $stage 'scripts')
}
Copy-Item -LiteralPath (Join-Path $repo 'examples') -Destination (Join-Path $stage 'examples') -Recurse

$zip = Join-Path $OutputDirectory 'origin-plotting-skill.zip'
Compress-Archive -LiteralPath $stage -DestinationPath $zip -CompressionLevel Optimal -Force
$hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
$checksum = Join-Path $OutputDirectory 'origin-plotting-skill.sha256'
[System.IO.File]::WriteAllText(
    $checksum,
    "$hash  origin-plotting-skill.zip`n",
    (New-Object System.Text.UTF8Encoding($false))
)

Write-Output "Created: $zip"
Write-Output "SHA-256: $hash"
