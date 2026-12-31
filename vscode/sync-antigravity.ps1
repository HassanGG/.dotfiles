param(
	[switch]$Replace,
	[switch]$SkipExtensions
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourceSettings = Join-Path $scriptDir "settings.json"
$extensionsFile = Join-Path $scriptDir "extensions.txt"
$userDir = Join-Path $env:APPDATA "Antigravity IDE\User"
$targetSettings = Join-Path $userDir "settings.json"

$cliPath = $null
$found = Get-Command "antigravity-ide" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if ($found) {
	$cliPath = $found
} else {
	$cliCandidates = @(
		(Join-Path $env:LOCALAPPDATA "Programs\Antigravity IDE\bin\antigravity-ide.cmd"),
		"C:\Program Files\Antigravity IDE\bin\antigravity-ide.cmd"
	)
	foreach ($candidate in $cliCandidates) {
		if (Test-Path $candidate) {
			$cliPath = $candidate
			break
		}
	}
}

if (-not $cliPath -and -not (Test-Path $userDir)) {
	Write-Host "Skipping Antigravity IDE (not installed)." -ForegroundColor DarkGray
	exit 0
}

Write-Host "==> Syncing VS Code settings to Antigravity IDE (one-way copy)" -ForegroundColor Cyan

if (-not (Test-Path $userDir)) {
	New-Item -ItemType Directory -Force -Path $userDir | Out-Null
}

$sourceRaw = Get-Content -Path $sourceSettings -Raw -Encoding UTF8
$sourceObj = $sourceRaw | ConvertFrom-Json

$merged = [ordered]@{}
foreach ($prop in $sourceObj.PSObject.Properties) {
	$merged[$prop.Name] = $prop.Value
}

$preservedKeys = @()
if (Test-Path $targetSettings) {
	$targetItem = Get-Item -Path $targetSettings -Force
	$isLinked = ($targetItem.LinkType -eq "HardLink" -or $targetItem.LinkType -eq "SymbolicLink")

	if (-not $Replace -and -not $isLinked) {
		try {
			$targetRaw = Get-Content -Path $targetSettings -Raw -Encoding UTF8
			if ($targetRaw.Trim().Length -gt 0) {
				$targetObj = $targetRaw | ConvertFrom-Json
				foreach ($prop in $targetObj.PSObject.Properties) {
					if (-not $merged.Contains($prop.Name)) {
						$merged[$prop.Name] = $prop.Value
						$preservedKeys += $prop.Name
					}
				}
			}
		} catch {
			$backup = "$targetSettings.bak"
			Copy-Item -Path $targetSettings -Destination $backup -Force
			Write-Host "  Existing settings.json was not valid JSON; backed up to $backup and replacing." -ForegroundColor Yellow
		}
	}

	# Always remove before writing so an existing hardlink/symlink cannot mutate dotfiles/vscode/settings.json.
	Remove-Item -Path $targetSettings -Force
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
if ($preservedKeys.Count -eq 0) {
	# Exact copy preserves original formatting verbatim when no Antigravity-only keys need merging.
	[System.IO.File]::WriteAllText($targetSettings, $sourceRaw, $utf8NoBom)
	Write-Host "  Copied $sourceSettings -> $targetSettings (standalone file)" -ForegroundColor Green
} else {
	$json = ($merged | ConvertTo-Json -Depth 20)
	# PowerShell 5.1 escapes <, >, &, ' as \uXXXX; restore them for readability in settings.json.
	$json = $json -replace '\\u003c', '<' -replace '\\u003e', '>' -replace '\\u0026', '&' -replace '\\u0027', "'"
	[System.IO.File]::WriteAllText($targetSettings, "$json`n", $utf8NoBom)
	Write-Host "  Merged $sourceSettings -> $targetSettings (preserved $($preservedKeys.Count) Antigravity-specific key(s))" -ForegroundColor Green
}

if (-not $SkipExtensions) {
	if ($cliPath) {
		$extensions = Get-Content $extensionsFile | Where-Object {
			$_.Trim() -ne "" -and -not $_.Trim().StartsWith("#")
		}
		foreach ($ext in $extensions) {
			Write-Host "  Installing extension: $ext" -ForegroundColor Cyan
			& $cliPath --install-extension $ext.Trim()
		}
	} else {
		Write-Host "  CLI not found for Antigravity IDE; skipping extension install." -ForegroundColor Yellow
	}
}

Write-Host "Antigravity IDE sync complete." -ForegroundColor Green
