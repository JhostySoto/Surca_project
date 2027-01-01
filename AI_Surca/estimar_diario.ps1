# Ejecuta la estimacion de demanda (con datos simulados) y anota el resultado.
# Lo llama la tarea programada de Windows una vez al dia.
param([string]$Python = 'python')

Set-Location $PSScriptRoot
$env:PYTHONPATH = 'src'
$env:PYTHONUTF8 = '1'
# Para que las tildes salgan bien en el registro.
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$registro = Join-Path $PSScriptRoot 'registro_estimaciones.log'

"=== $(Get-Date -Format 'yyyy-MM-dd HH:mm') ===" | Out-File $registro -Encoding utf8
$salida = cmd /c "`"$Python`" -m surca_ai.estimar 2>&1"
$codigo = $LASTEXITCODE
# Nunca se anota la direccion de la base, que lleva la clave.
$salida -replace 'postgres\S+', '<base>' | Out-File $registro -Append -Encoding utf8
"Codigo de salida: $codigo" | Out-File $registro -Append -Encoding utf8
exit $codigo
