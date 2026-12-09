# Prepara las cuentas limitadas de Surca en Supabase, sin mostrar contrasenas.
#  1. Genera una contrasena para surca_api y otra para surca_ia.
#  2. Escribe la conexion en Backend_Surca\.env y AI_Surca\.env (ignorados por Git).
#  3. Deja en el portapapeles el SQL de permisos.sql para pegarlo en Supabase.
# Se ejecuta una sola vez. Con -Forzar vuelve a generar todo (solo si el SQL anterior
# nunca se ejecuto en Supabase).
# Con -Rotar cambia las contrasenas de cuentas que YA existen: deja en el portapapeles
# los ALTER ROLE y actualiza los .env.
param(
  [switch]$Forzar,
  [switch]$Rotar,
  [switch]$SinPortapapeles
)
$ErrorActionPreference = 'Stop'

$backend = Split-Path $PSScriptRoot -Parent
$envApi = Join-Path $backend '.env'
$envIa = Join-Path (Split-Path $backend -Parent) 'AI_Surca\.env'
$sinBom = New-Object System.Text.UTF8Encoding($false)

# Los datos del proyecto no se escriben en el codigo (el repositorio es publico):
# salen del .env si ya apunta a Supabase y, si no, se preguntan.
$patron = '^DATABASE_URL=.*//[^.:@]+\.([a-z0-9]+):[^@]*@([^?]*pooler\.supabase\.com:\d+/\w+)'
$hallado = $null
if (Test-Path $envApi) {
  $hallado = Select-String -Path $envApi -Pattern $patron | Select-Object -First 1
}
if ($hallado) {
  $referencia = $hallado.Matches[0].Groups[1].Value
  $servidor = $hallado.Matches[0].Groups[2].Value
} else {
  $referencia = Read-Host 'Referencia del proyecto de Supabase (Settings > General)'
  $servidor = Read-Host 'Servidor del pooler (ejemplo: xxxx.pooler.supabase.com:5432/postgres)'
}
if (-not $referencia -or -not $servidor) { Write-Host 'Faltan datos. No se cambio nada.'; exit 1 }

if (-not $Forzar -and -not $Rotar -and (Test-Path $envApi) -and
    (Select-String -Path $envApi -Pattern 'pooler\.supabase\.com' -Quiet)) {
  Write-Host 'El .env ya apunta a Supabase. No se cambio nada (use -Forzar para repetir).'
  exit 1
}

function New-Secreto {
  $bytes = New-Object byte[] 24
  $azar = [System.Security.Cryptography.RandomNumberGenerator]::Create()
  $azar.GetBytes($bytes)
  $azar.Dispose()
  -join ($bytes | ForEach-Object { $_.ToString('x2') })
}

# Cambia o agrega una variable sin tocar las demas lineas del archivo.
function Set-Variable-Env([string]$archivo, [string]$nombre, [string]$valor) {
  if (-not (Test-Path $archivo)) {
    $ejemplo = "$archivo.example"
    if (Test-Path $ejemplo) { Copy-Item $ejemplo $archivo }
    else { [System.IO.File]::WriteAllText($archivo, '', $sinBom) }
  }
  $lineas = @([System.IO.File]::ReadAllLines($archivo))
  $nueva = "$nombre=$valor"
  if ($lineas -match "^$nombre=") {
    $lineas = $lineas | ForEach-Object { if ($_ -match "^$nombre=") { $nueva } else { $_ } }
  } else {
    $lineas += $nueva
  }
  [System.IO.File]::WriteAllLines($archivo, [string[]]$lineas, $sinBom)
}

$claveApi = New-Secreto
$claveIa = New-Secreto

# uselibpqcompat: la conexion va cifrada sin validar el certificado propio de Supabase.
Set-Variable-Env $envApi 'DATABASE_URL' "postgresql://surca_api.${referencia}:$claveApi@${servidor}?uselibpqcompat=true&sslmode=require"
if (-not $Rotar) { Set-Variable-Env $envApi 'JWT_SECRET' (New-Secreto) }
Set-Variable-Env $envIa 'DATABASE_URL' "postgresql+psycopg2://surca_ia.${referencia}:$claveIa@${servidor}?sslmode=require"

if ($Rotar) {
  $sql = "ALTER ROLE surca_api PASSWORD '$claveApi';`nALTER ROLE surca_ia PASSWORD '$claveIa';"
} else {
  $sql = [System.IO.File]::ReadAllText((Join-Path $PSScriptRoot 'permisos.sql'), [System.Text.Encoding]::UTF8)
  $sql = $sql.Replace("PASSWORD 'CAMBIAR_API'", "PASSWORD '$claveApi'").Replace("PASSWORD 'CAMBIAR_IA'", "PASSWORD '$claveIa'")
}
if (-not $SinPortapapeles) { Set-Clipboard -Value $sql }

Write-Host 'Listo: .env de la API y de la IA escritos.'
if (-not $SinPortapapeles) { Write-Host 'El SQL esta en el portapapeles: peguelo en Supabase y pulse Run.' }
