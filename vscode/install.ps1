$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourceSettings = Join-Path $scriptDir "settings.json"
$extensionsFile = Join-Path $scriptDir "extensions.txt"
$sourceHash = (Get-FileHash -Path $sourceSettings -Algorithm SHA256).Hash

$editors = @(
	@{
		Name = "VS Code"
		UserDir = Join-Path $env:APPDATA "Code\User"
		CliNames = @("code")
		CliCandidates = @(
			(Join-Path $env:LOCALAPPDATA "Programs\Microsoft VS Code\bin\code.cmd"),
			"C:\Program Files\Microsoft VS Code\bin\code.cmd"
		)
	},
	@{
		Name = "VSCodium"
		UserDir = Join-Path $env:APPDATA "VSCodium\User"
		CliNames = @("codium")
		CliCandidates = @(
			(Join-Path $env:LOCALAPPDATA "Programs\VSCodium\bin\codium.cmd"),
			"C:\Program Files\VSCodium\bin\codium.cmd"
		)
	},
	@{
		Name = "Antigravity IDE"
		UserDir = Join-Path $env:APPDATA "Antigravity IDE\User"
		CliNames = @("antigravity-ide")
		CliCandidates = @(
			(Join-Path $env:LOCALAPPDATA "Programs\Antigravity IDE\bin\antigravity-ide.cmd"),
			"C:\Program Files\Antigravity IDE\bin\antigravity-ide.cmd"
		)
	}
)

$extensions = Get-Content $extensionsFile | Where-Object {
	$_.Trim() -ne "" -and -not $_.Trim().StartsWith("#")
}

foreach ($editor in $editors) {
	$cliPath = $null
	foreach ($name in $editor.CliNames) {
		$found = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
		if ($found) {
			$cliPath = $found
			break
		}
	}
	if (-not $cliPath) {
		foreach ($candidate in $editor.CliCandidates) {
			if (Test-Path $candidate) {
				$cliPath = $candidate
				break
			}
		}
	}

	if (-not $cliPath -and -not (Test-Path $editor.UserDir)) {
		Write-Host "Skipping $($editor.Name) (not installed)." -ForegroundColor DarkGray
		continue
	}

	Write-Host "==> Configuring $($editor.Name)" -ForegroundColor Cyan
	if (-not (Test-Path $editor.UserDir)) {
		New-Item -ItemType Directory -Force -Path $editor.UserDir | Out-Null
	}

	$targetSettings = Join-Path $editor.UserDir "settings.json"
	if (Test-Path $targetSettings) {
		$targetHash = (Get-FileHash -Path $targetSettings -Algorithm SHA256).Hash
		if ($targetHash -ne $sourceHash) {
			$backup = "$targetSettings.bak"
			Copy-Item -Path $targetSettings -Destination $backup -Force
			Write-Host "  Backed up existing settings.json to $backup" -ForegroundColor Yellow
		}
		Remove-Item -Path $targetSettings -Force
	}

	try {
		New-Item -ItemType HardLink -Path $targetSettings -Target $sourceSettings | Out-Null
		Write-Host "  Hardlinked $targetSettings -> $sourceSettings" -ForegroundColor Green
	} catch {
		Copy-Item -Path $sourceSettings -Destination $targetSettings -Force
		Write-Host "  Copied $sourceSettings -> $targetSettings (hardlink unavailable)" -ForegroundColor Yellow
	}

	if ($cliPath) {
		foreach ($ext in $extensions) {
			Write-Host "  Installing extension: $ext" -ForegroundColor Cyan
			& $cliPath --install-extension $ext.Trim()
		}
	} else {
		Write-Host "  CLI not found for $($editor.Name); skipping extension install." -ForegroundColor Yellow
	}
}

Write-Host "VS Code / VSCodium / Antigravity IDE dotfiles setup complete." -ForegroundColor Green
