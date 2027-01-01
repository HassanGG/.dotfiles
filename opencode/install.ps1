$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourceConfig = (Resolve-Path (Join-Path $scriptDir ".config\opencode\opencode.jsonc")).Path
$targetDir = Join-Path $env:USERPROFILE ".config\opencode"
$targetConfig = Join-Path $targetDir "opencode.jsonc"
$sourceHash = (Get-FileHash -Path $sourceConfig -Algorithm SHA256).Hash

Write-Host "==> Configuring OpenCode" -ForegroundColor Cyan

if (-not (Test-Path $targetDir)) {
	New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
}

if (Test-Path $targetConfig) {
	$existing = Get-Item -Path $targetConfig -Force
	if ($existing.LinkType -eq "HardLink" -and $existing.Target -contains $sourceConfig) {
		Write-Host "  Already hardlinked $targetConfig -> $sourceConfig" -ForegroundColor Green
		Write-Host "OpenCode dotfiles setup complete." -ForegroundColor Green
		exit 0
	}

	$targetHash = (Get-FileHash -Path $targetConfig -Algorithm SHA256).Hash
	if ($targetHash -ne $sourceHash) {
		$backup = "$targetConfig.bak"
		Copy-Item -Path $targetConfig -Destination $backup -Force
		Write-Host "  Backed up existing opencode.jsonc to $backup" -ForegroundColor Yellow
	}
	Remove-Item -Path $targetConfig -Force
}

try {
	New-Item -ItemType HardLink -Path $targetConfig -Target $sourceConfig | Out-Null
	Write-Host "  Hardlinked $targetConfig -> $sourceConfig" -ForegroundColor Green
} catch {
	Copy-Item -Path $sourceConfig -Destination $targetConfig -Force
	Write-Host "  Copied $sourceConfig -> $targetConfig (hardlink unavailable)" -ForegroundColor Yellow
}

Write-Host "OpenCode dotfiles setup complete." -ForegroundColor Green
