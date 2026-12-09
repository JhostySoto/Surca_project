# Levanta la API contra la base "surca" de esta computadora, sin tocar el .env
# (que puede seguir apuntando a Supabase). La contrasena se pide aqui y no se guarda.
Set-Location (Split-Path $PSScriptRoot)

Write-Host "`n1) Actualizar la base local" -ForegroundColor Green
pnpm db:migrar local
if ($LASTEXITCODE -ne 0) { return }

Write-Host "`n2) Levantar la API (deje esta ventana abierta; Ctrl+C la detiene)" -ForegroundColor Green
$segura = Read-Host "Contrasena de postgres otra vez" -AsSecureString
$clave = [uri]::EscapeDataString((New-Object System.Net.NetworkCredential('', $segura)).Password)
$anterior = $env:DATABASE_URL
try {
  # Una variable puesta aqui tiene prioridad sobre la del .env.
  $env:DATABASE_URL = "postgres://postgres:$clave@127.0.0.1:5432/surca"
  pnpm dev
} finally {
  $env:DATABASE_URL = $anterior
  Remove-Variable clave, segura
}
