$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourceDir = Join-Path $scriptDir ".config\zed"
$targetDir = Join-Path $env:APPDATA "Zed"

if (-not (Test-Path $targetDir)) {
	New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
}

$files = @("settings.json", "keymap.json")

Write-Host "==> Configuring Zed" -ForegroundColor Cyan

foreach ($file in $files) {
	$sourcePath = Join-Path $sourceDir $file
	$targetPath = Join-Path $targetDir $file

	if (-not (Test-Path $sourcePath)) {
		Write-Host "  Skipping missing source file: $sourcePath" -ForegroundColor Yellow
		continue
	}

	$sourceHash = (Get-FileHash -Path $sourcePath -Algorithm SHA256).Hash

	if (Test-Path $targetPath) {
		$alreadyLinked = $false
		try {
			$sourceInfo = Get-Item -Path $sourcePath -Force
			$targetInfo = Get-Item -Path $targetPath -Force
			if ($targetInfo.LinkType -eq "HardLink" -and $targetInfo.Target -contains $sourceInfo.FullName) {
				$alreadyLinked = $true
			}
		} catch {}

		if ($alreadyLinked) {
			Write-Host "  Already linked $targetPath -> $sourcePath" -ForegroundColor Green
			continue
		}

		$targetHash = (Get-FileHash -Path $targetPath -Algorithm SHA256).Hash
		if ($targetHash -ne $sourceHash) {
			$backup = "$targetPath.bak"
			Copy-Item -Path $targetPath -Destination $backup -Force
			Write-Host "  Backed up existing $file to $backup" -ForegroundColor Yellow
		}
		Remove-Item -Path $targetPath -Force
	}

	try {
		New-Item -ItemType HardLink -Path $targetPath -Target $sourcePath | Out-Null
		Write-Host "  Hardlinked $targetPath -> $sourcePath" -ForegroundColor Green
	} catch {
		Copy-Item -Path $sourcePath -Destination $targetPath -Force
		Write-Host "  Copied $sourcePath -> $targetPath (hardlink unavailable)" -ForegroundColor Yellow
	}
}

Write-Host "Zed dotfiles setup complete." -ForegroundColor Green
