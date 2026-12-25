$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourceSettings = Join-Path $scriptDir "settings.json"
$extensionsFile = Join-Path $scriptDir "extensions.txt"

$userDir = Join-Path $env:APPDATA "Code\User"
if (-not (Test-Path $userDir)) {
	New-Item -ItemType Directory -Force -Path $userDir | Out-Null
}

$targetSettings = Join-Path $userDir "settings.json"
if (Test-Path $targetSettings) {
	$backup = "$targetSettings.bak"
	Copy-Item -Path $targetSettings -Destination $backup -Force
	Remove-Item -Path $targetSettings -Force
	Write-Host "Backed up existing settings.json to $backup" -ForegroundColor Yellow
}

try {
	New-Item -ItemType HardLink -Path $targetSettings -Target $sourceSettings | Out-Null
	Write-Host "Hardlinked $targetSettings -> $sourceSettings" -ForegroundColor Green
} catch {
	Copy-Item -Path $sourceSettings -Destination $targetSettings -Force
	Write-Host "Copied $sourceSettings -> $targetSettings (hardlink unavailable)" -ForegroundColor Yellow
}

$codeCmd = Get-Command code -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $codeCmd) {
	$candidates = @(
		(Join-Path $env:LOCALAPPDATA "Programs\Microsoft VS Code\bin\code.cmd"),
		"C:\Program Files\Microsoft VS Code\bin\code.cmd"
	)
	foreach ($candidate in $candidates) {
		if (Test-Path $candidate) {
			$codeCmd = $candidate
			break
		}
	}
}

if (-not $codeCmd) {
	Write-Host "VS Code CLI (code) not found; skipping extension install." -ForegroundColor Yellow
	exit 0
}

$extensions = Get-Content $extensionsFile | Where-Object { $_.Trim() -ne "" -and -not $_.Trim().StartsWith("#") }
foreach ($ext in $extensions) {
	Write-Host "Installing extension: $ext" -ForegroundColor Cyan
	& $codeCmd --install-extension $ext.Trim()
}

Write-Host "VS Code dotfiles setup complete." -ForegroundColor Green
