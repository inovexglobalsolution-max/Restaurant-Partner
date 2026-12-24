<#
.SYNOPSIS
  Reads GOOGLE_SERVER_CLIENT_ID from Backend\.env and writes dart_define.json
  (repo root, gitignored) for --dart-define-from-file. Value is never printed.

.NOTES
  Used by the VS Code pre-launch task in .vscode\tasks.json so that F5 passes
  the same define as scripts\run_android_google.ps1 does on the command line.
#>
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$envPath = Join-Path $repoRoot 'Backend\.env'
$outPath = Join-Path $repoRoot 'dart_define.json'

if (-not (Test-Path -LiteralPath $envPath)) {
  Write-Error "Backend\.env not found. Copy Backend\.env.example to Backend\.env and fill GOOGLE_SERVER_CLIENT_ID."
  exit 1
}

$clientId = ''
foreach ($line in Get-Content -LiteralPath $envPath) {
  $trimmed = $line.Trim().TrimStart([char]0xFEFF)
  if ($trimmed -and -not $trimmed.StartsWith('#') -and $trimmed.Contains('=')) {
    $parts = $trimmed.Split('=', 2)
    if ($parts[0].Trim() -eq 'GOOGLE_SERVER_CLIENT_ID') {
      $clientId = $parts[1].Trim()
    }
  }
}

if ([string]::IsNullOrWhiteSpace($clientId) -or $clientId.Contains('<paste')) {
  Write-Error 'GOOGLE_SERVER_CLIENT_ID missing or placeholder in Backend\.env.'
  exit 1
}

$clientId = $clientId.TrimEnd('/')

if ($clientId -notmatch '^\d+-[A-Za-z0-9_-]+\.apps\.googleusercontent\.com$') {
  Write-Error "GOOGLE_SERVER_CLIENT_ID format invalid (len=$($clientId.Length)). Expected Web client ID ending in .apps.googleusercontent.com."
  exit 1
}

$json = ([ordered]@{ GOOGLE_SERVER_CLIENT_ID = $clientId } | ConvertTo-Json -Compress)
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($outPath, $json, $utf8NoBom)

Write-Output "dart_define.json written (GOOGLE_SERVER_CLIENT_ID len=$($clientId.Length), format ok)"
