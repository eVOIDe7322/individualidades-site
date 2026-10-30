$ErrorActionPreference = "Stop"

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$configPath = Join-Path $projectRoot "supabase\config.toml"
$linkedProjectPath = Join-Path $projectRoot "supabase\.temp\project-ref"
$secretName = "discord_access_audit_webhook"
$containerName = "supabase_db_individualidades-site"
$description = "Discord notification for access-audit retention failures"
$secureInput = $null
$plainInput = $null
$sql = $null
$bstr = [IntPtr]::Zero

try {
  if (-not (Test-Path -LiteralPath $configPath)) {
    throw "Supabase configuration was not found in this repository."
  }
  $config = Get-Content -LiteralPath $configPath -Raw
  if ($config -notmatch '(?m)^project_id\s*=\s*"individualidades-site"\s*$' -or (Test-Path -LiteralPath $linkedProjectPath)) {
    throw "Refusing to write unless this is the unlinked individualidades-site LOCAL project."
  }

  $container = & docker ps --filter "name=^/$containerName$" --format "{{.Names}}" 2>$null
  if ($LASTEXITCODE -ne 0 -or $container -ne $containerName) {
    throw "The expected LOCAL Supabase database container is not running."
  }
  $databaseProbe = & docker exec $containerName psql -U postgres -d postgres -X -A -t -v ON_ERROR_STOP=1 -c "select 1" 2>$null
  if ($LASTEXITCODE -ne 0 -or $databaseProbe.Trim() -ne "1") {
    throw "The expected LOCAL Supabase database is not accepting connections."
  }

  $secureInput = Read-Host "Enter a NEW Discord webhook URL (input is hidden)" -AsSecureString
  $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureInput)
  $plainInput = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
  if ($plainInput -notmatch '^https://discord\.com/api/webhooks/[0-9]+/[A-Za-z0-9_-]+$') {
    throw "The value does not match a Discord webhook URL. Nothing was stored."
  }

  $escapedUrl = $plainInput.Replace("'", "''")
  $lookupSql = "select id from vault.secrets where name='$secretName' limit 1;"
  $existingId = & docker exec -i $containerName psql -U postgres -d postgres -X -A -t -v ON_ERROR_STOP=1 -c $lookupSql 2>$null
  if ($LASTEXITCODE -ne 0) { throw "Could not inspect the LOCAL Vault entry. Nothing was stored." }

  if ($existingId -and $existingId.Trim() -match '^[0-9a-fA-F-]{36}$') {
    $secretId = $existingId.Trim()
    $sql = "select vault.update_secret('$secretId'::uuid, '$escapedUrl', '$secretName', '$description') is null;"
  } else {
    $sql = "select vault.create_secret('$escapedUrl', '$secretName', '$description') is not null;"
  }

  $output = $sql | & docker exec -i $containerName psql -U postgres -d postgres -X -v ON_ERROR_STOP=1 -q 2>$null
  if ($LASTEXITCODE -ne 0) { throw "The LOCAL Vault write failed. The secret was not displayed." }
  Write-Output "Configured $secretName in the LOCAL Supabase Vault."
} catch {
  Write-Error $_.Exception.Message
  exit 1
} finally {
  if ($bstr -ne [IntPtr]::Zero) {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
  }
  if ($secureInput) { $secureInput.Dispose() }
  $plainInput = $null
  $escapedUrl = $null
  $sql = $null
  $output = $null
}
