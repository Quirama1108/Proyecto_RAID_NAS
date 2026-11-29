# Velocidad de Samba desde Windows: sube y baja un archivo aleatorio (4 GiB por defecto), N veces.
# Requiere credenciales guardadas para \\192.168.1.11\nas y el alias "ssh nas" (para vaciar la caché del servidor).
# Uso: powershell -File scripts\06_samba.ps1 [-N 5] [-MiB 4096]
param([int]$N = 5, [string]$Recurso = "\\192.168.1.11\nas", [int]$MiB = 4096)
$ErrorActionPreference = "Stop"
$local = Join-Path $env:TEMP "samba_prueba"; $remoto = Join-Path $Recurso "samba_prueba"
$salida = Join-Path $PSScriptRoot "..\datos\samba"
New-Item -ItemType Directory -Force $local, $remoto, $salida | Out-Null
$archivo = Join-Path $local "prueba.bin"
if (-not (Test-Path $archivo) -or (Get-Item $archivo).Length -ne $MiB * 1MB) {
  # Datos aleatorios: no se pueden comprimir ni deduplicar en el camino
  $buf = New-Object byte[] (64MB); $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
  $fs = [IO.File]::Create($archivo)
  for ($k = 0; $k -lt $MiB / 64; $k++) { $rng.GetBytes($buf); $fs.Write($buf, 0, $buf.Length) }
  $fs.Close()
}
$bajada = Join-Path $local "bajada"; New-Item -ItemType Directory -Force $bajada | Out-Null
$csv = Join-Path $salida "samba.csv"
"rep,direccion,segundos,mib_s" | Set-Content -Encoding utf8 $csv
for ($r = 1; $r -le $N; $r++) {
  # /J = E/S sin búfer en el cliente; robocopy devuelve 1 cuando copió bien
  $t = (Measure-Command { robocopy $local $remoto prueba.bin /J /NJH /NJS /NFL /NDL /NP | Out-Null }).TotalSeconds
  if ($LASTEXITCODE -ge 8) { throw "robocopy falló al subir ($LASTEXITCODE)" }
  "$r,subida,$([math]::Round($t,2)),$([math]::Round($MiB/$t,1))" | Add-Content $csv
  ssh nas "sync; echo 3 | sudo -n tee /proc/sys/vm/drop_caches >/dev/null"
  $t = (Measure-Command { robocopy $remoto $bajada prueba.bin /J /NJH /NJS /NFL /NDL /NP | Out-Null }).TotalSeconds
  if ($LASTEXITCODE -ge 8) { throw "robocopy falló al bajar ($LASTEXITCODE)" }
  "$r,bajada,$([math]::Round($t,2)),$([math]::Round($MiB/$t,1))" | Add-Content $csv
  # Borrar ambas copias: si el archivo sigue en el destino, robocopy lo salta y la medida sale falsa
  Remove-Item (Join-Path $bajada "prueba.bin"), (Join-Path $remoto "prueba.bin")
  Write-Host "rep $r/$N lista"
}
Remove-Item -Recurse (Join-Path $remoto "*"); Remove-Item $remoto
Import-Csv $csv | Group-Object direccion | ForEach-Object {
  $v = $_.Group | ForEach-Object { [double]$_.mib_s }
  "{0}: media {1:N1} MiB/s (min {2}, max {3})" -f $_.Name, ($v | Measure-Object -Average).Average, ($v | Measure-Object -Minimum).Minimum, ($v | Measure-Object -Maximum).Maximum
}
