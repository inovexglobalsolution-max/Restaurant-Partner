<#
.SYNOPSIS
  Runs/builds the Flutter app with GOOGLE_SERVER_CLIENT_ID passed as a
  compile-time --dart-define, read from Backend\.env (value is never printed).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\run_android_google.ps1
  powershell -ExecutionPolicy Bypass -File scripts\run_android_google.ps1 -Mode apk -BuildMode release
  powershell -ExecutionPolicy Bypass -File scripts\run_android_google.ps1 -Device emulator-5554

.NOTES
  Backend\.env GOOGLE_SERVER_CLIENT_ID must be the Web application OAuth
  client ID, and Render must have the SAME value set. For Android sign-in,
  Google Cloud Console needs an Android OAuth client for package
  com.example.restaurant_partner with your debug/release SHA-1 registered.
#>
param(
  [ValidateSet('run', 'apk')]
  [string]$Mode = 'run',

  [string]$Device = '',

  [ValidateSet('debug', 'profile', 'release')]
  [string]$BuildMode = 'debug',

  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$ExtraArgs = @()
)

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$envPath = Join-Path $repoRoot 'Backend\.env'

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

# Audience must match exactly on backend, so a trailing slash would break it.
$clientId = $clientId.TrimEnd('/')

if ($clientId -notmatch '^\d+-[A-Za-z0-9_-]+\.apps\.googleusercontent\.com$') {
  Write-Error "GOOGLE_SERVER_CLIENT_ID format invalid (len=$($clientId.Length)). Expected Web client ID ending in .apps.googleusercontent.com."
  exit 1
}

Write-Output "GOOGLE_SERVER_CLIENT_ID OK (len=$($clientId.Length), format ok)"

$define = "--dart-define=GOOGLE_SERVER_CLIENT_ID=$clientId"

if ($Mode -eq 'run') {
  $flutterArgs = @('run', "--$BuildMode")
  if ($Device) { $flutterArgs += @('-d', $Device) }
  $flutterArgs += $define
  if ($ExtraArgs) { $flutterArgs += $ExtraArgs }
} else {
  $flutterArgs = @('build', 'apk', "--$BuildMode", $define)
  if ($ExtraArgs) { $flutterArgs += $ExtraArgs }
}

Push-Location $repoRoot
try {
  & flutter @flutterArgs
  exit $LASTEXITCODE
} finally {
  Pop-Location
}
