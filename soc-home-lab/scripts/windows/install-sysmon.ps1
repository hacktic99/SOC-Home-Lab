[CmdletBinding()]
param(
    [Parameter()]
    [string]$SysmonPath = (Join-Path $PSScriptRoot 'Sysmon64.exe')
)

$ErrorActionPreference = 'Stop'

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run this script from an elevated PowerShell session (Run as Administrator).'
}

if (-not (Test-Path -LiteralPath $SysmonPath -PathType Leaf)) {
    throw "Sysmon executable not found: $SysmonPath. Download Sysmon from Microsoft's official Sysinternals page and extract it first."
}

Write-Host "Installing Sysmon from: $SysmonPath"
& $SysmonPath -accepteula -i
if ($LASTEXITCODE -ne 0) {
    throw "Sysmon installation returned exit code $LASTEXITCODE. Review the output above."
}

$service = Get-Service -Name 'Sysmon64' -ErrorAction SilentlyContinue
if (-not $service) {
    $service = Get-Service -Name 'Sysmon' -ErrorAction SilentlyContinue
}
if ($service) {
    Write-Host "Sysmon service status: $($service.Status)"
} else {
    Write-Warning 'Could not find the Sysmon service by its common service names. Verify installation in Services and Event Viewer.'
}

Write-Host 'Check Event Viewer: Applications and Services Logs > Microsoft > Windows > Sysmon > Operational.'
Write-Host 'This script installs the default Sysmon configuration; it does not enable every optional event type.'
