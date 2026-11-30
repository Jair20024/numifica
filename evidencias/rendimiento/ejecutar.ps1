param(
    [switch]$Humo,
    [string]$K6 = 'k6'
)

$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$gitArgs = @('-c', ('safe.directory=' + $repo.Replace('\', '/')), '-C', $repo)
$branch = git @gitArgs branch --show-current
if ($LASTEXITCODE -ne 0 -or $branch -ne 'feature/primer-grado') {
    throw 'La prueba requiere la rama feature/primer-grado.'
}
if (!$env:NUMIFICA_K6_PASSWORD) { throw 'Configura NUMIFICA_K6_PASSWORD.' }
$env:NUMIFICA_K6_SMOKE = if ($Humo) { '1' } else { '0' }

$start = [DateTimeOffset]::UtcNow
$mode = if ($Humo) { 'humo' } else { 'carga' }
$stamp = $start.ToString('yyyyMMdd-HHmmssfff')
$out = Join-Path $PSScriptRoot "$mode-$stamp-utc"
New-Item -ItemType Directory -Path $out | Out-Null
$summary = Join-Path $out 'resultados.json'
$log = Join-Path $out 'terminal.txt'
$sourceDiff = git @gitArgs diff --binary HEAD -- backend db frontend
$metadata = [ordered]@{
    ejecutor = $mode
    rama = $branch
    commit_base = (git @gitArgs rev-parse HEAD)
    huella_git_diff_aplicacion = ($sourceDiff | git @gitArgs hash-object --stdin)
    sha256_script_k6 = (Get-FileHash -Algorithm SHA256 (Join-Path $PSScriptRoot 'numifica.k6.js')).Hash
    k6 = (& $K6 version)
    inicio_utc = $start.ToString('o')
    inicio_lima = $start.ToOffset([TimeSpan]::FromHours(-5)).ToString('o')
}
$before = Get-Date
# Conservar la salida de ambas secuencias, incluso con un código de salida distinto de cero.
$ErrorActionPreference = 'Continue'
& $K6 run --quiet --no-color --summary-export $summary (Join-Path $PSScriptRoot 'numifica.k6.js') 2>&1 |
    ForEach-Object { $_.ToString() } |
    Tee-Object -Variable output
$nativeExit = $LASTEXITCODE
$ErrorActionPreference = 'Stop'
$output | Set-Content -Encoding UTF8 -LiteralPath $log
$metadata['fin_utc'] = [DateTimeOffset]::UtcNow.ToString('o')
$metadata['duracion_proceso_segundos'] = ((Get-Date) - $before).TotalSeconds
$metadata['codigo_salida'] = $nativeExit
$metadata | ConvertTo-Json | Set-Content -Encoding UTF8 -LiteralPath (Join-Path $out 'ejecucion.json')
Write-Output "Evidencias: $out"
exit $nativeExit
