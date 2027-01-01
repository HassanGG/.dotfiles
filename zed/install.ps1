$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourceDir = (Resolve-Path (Join-Path $scriptDir ".config\zed")).Path
$targetDir = Join-Path $env:APPDATA "Zed"

Write-Host "==> Configuring Zed" -ForegroundColor Cyan

if (Test-Path $targetDir) {
	$item = Get-Item -Path $targetDir -Force
	if ($item.LinkType -eq "Junction" -or $item.LinkType -eq "SymbolicLink") {
		$currentTargets = @($item.Target) | ForEach-Object { $_.TrimEnd('\') }
		if ($currentTargets -contains $sourceDir.TrimEnd('\')) {
			Write-Host "  Already linked $targetDir -> $sourceDir" -ForegroundColor Green
			Write-Host "Zed dotfiles setup complete." -ForegroundColor Green
			exit 0
		}
		# Safe junction unlink without recursing into target contents in PS 5.1
		[System.IO.Directory]::Delete($targetDir, $false)
		Write-Host "  Removed previous link at $targetDir" -ForegroundColor Yellow
	} else {
		$hasDiff = $false
		$existingFiles = Get-ChildItem -Path $targetDir -File -Recurse -Force -ErrorAction SilentlyContinue
		foreach ($f in $existingFiles) {
			$rel = $f.FullName.Substring($targetDir.Length).TrimStart('\')
			$srcFile = Join-Path $sourceDir $rel
			if (-not (Test-Path $srcFile)) {
				$hasDiff = $true
				break
			}
			$h1 = (Get-FileHash -Path $f.FullName -Algorithm SHA256).Hash
			$h2 = (Get-FileHash -Path $srcFile -Algorithm SHA256).Hash
			if ($h1 -ne $h2) {
				$hasDiff = $true
				break
			}
		}

		if ($hasDiff) {
			$backupDir = "$targetDir.bak"
			if (Test-Path $backupDir) {
				$backupDir = "$targetDir.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
			}
			Move-Item -Path $targetDir -Destination $backupDir -Force
			Write-Host "  Backed up existing Zed config folder to $backupDir" -ForegroundColor Yellow
		} else {
			Remove-Item -Path $targetDir -Recurse -Force
			Write-Host "  Replaced synced directory at $targetDir" -ForegroundColor DarkGray
		}
	}
}

$parentDir = Split-Path -Parent $targetDir
if (-not (Test-Path $parentDir)) {
	New-Item -ItemType Directory -Force -Path $parentDir | Out-Null
}

New-Item -ItemType Junction -Path $targetDir -Target $sourceDir | Out-Null
Write-Host "  Linked $targetDir -> $sourceDir" -ForegroundColor Green
Write-Host "Zed dotfiles setup complete." -ForegroundColor Green
