[CmdletBinding()]
param(
    [string]$WatchDirectory = 'C:\SOC-Lab-Watch'
)

$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Path $WatchDirectory -Force | Out-Null
$path = Join-Path $WatchDirectory 'fim-validation.txt'
@"
SOC-LAB FIM validation
Updated: $(Get-Date -Format o)
"@ | Set-Content -LiteralPath $path -Encoding UTF8
Write-Host "Created/updated: $path"
Write-Host 'Now check Wazuh FIM events for this endpoint.'
