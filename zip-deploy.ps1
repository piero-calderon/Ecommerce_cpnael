<#
.SYNOPSIS
    Empaqueta el CONTENIDO de la carpeta out/ en un .zip listo para subir a
    public_html/ en cPanel.

.DESCRIPTION
    - Compila el proyecto (npm run build) salvo que se use -SkipBuild.
    - Comprime el contenido de out/ (no la carpeta) INCLUYENDO archivos
      ocultos como .htaccess, que Compress-Archive normalmente omite.
    - Genera deploy.zip en la raíz del proyecto.

.EXAMPLE
    .\zip-deploy.ps1
    Compila y genera deploy.zip

.EXAMPLE
    .\zip-deploy.ps1 -SkipBuild
    Solo empaqueta out/ existente, sin recompilar
#>

param(
    [switch]$SkipBuild,
    [string]$OutDir = "out",
    [string]$ZipName = "deploy.zip"
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
Set-Location $root

# ── 1. Compilar (a menos que se omita) ──
if (-not $SkipBuild) {
    Write-Host "==> Compilando (npm run build)..." -ForegroundColor Cyan
    npm run build
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: el build falló. Abortando." -ForegroundColor Red
        exit 1
    }
}

# ── 2. Verificar que out/ existe y tiene contenido ──
$outPath = Join-Path $root $OutDir
if (-not (Test-Path $outPath)) {
    Write-Host "ERROR: no existe la carpeta '$OutDir'. Ejecuta sin -SkipBuild." -ForegroundColor Red
    exit 1
}

if (-not (Test-Path (Join-Path $outPath "index.html"))) {
    Write-Host "ERROR: '$OutDir' no contiene index.html. Build incompleto." -ForegroundColor Red
    exit 1
}

# Aviso si .htaccess no se copió (necesario para URLs limpias y fallback).
if (-not (Test-Path (Join-Path $outPath ".htaccess"))) {
    Write-Host "AVISO: no se encontró .htaccess en '$OutDir'." -ForegroundColor Yellow
    Write-Host "       Verifica que public/.htaccess exista antes de compilar." -ForegroundColor Yellow
}

# ── 3. Crear el zip (incluyendo dotfiles como .htaccess) ──
$zipPath = Join-Path $root $ZipName
if (Test-Path $zipPath) {
    Remove-Item $zipPath -Force
}

Write-Host "==> Empaquetando contenido de '$OutDir' en '$ZipName'..." -ForegroundColor Cyan

# NOTA IMPORTANTE: no se usa Compress-Archive porque en Windows escribe las
# rutas internas con '\', y el extractor de cPanel (Linux) las interpreta mal
# (crearía archivos llamados "carrito\index.html" en vez de carpetas).
# Se construye el zip a mano normalizando los separadores a '/'.
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$prefixLen = ($outPath.TrimEnd('\') + '\').Length
$archive = [System.IO.Compression.ZipFile]::Open($zipPath, 'Create')
try {
    # -Force incluye dotfiles (.htaccess). -File evita meter carpetas vacías.
    Get-ChildItem -Path $outPath -Recurse -Force -File | ForEach-Object {
        # Ruta relativa al raíz de out/ con separadores '/' (estándar ZIP).
        $entryName = $_.FullName.Substring($prefixLen).Replace('\', '/')
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $archive, $_.FullName, $entryName,
            [System.IO.Compression.CompressionLevel]::Optimal
        ) | Out-Null
    }
}
finally {
    $archive.Dispose()
}

# ── 4. Resumen ──
$sizeMB = [math]::Round((Get-Item $zipPath).Length / 1MB, 2)
Write-Host ""
Write-Host "OK: $ZipName generado ($sizeMB MB)" -ForegroundColor Green
Write-Host "Subelo a public_html/ en cPanel y usa 'Extraer'." -ForegroundColor Green
Write-Host "Recuerda activar 'Mostrar archivos ocultos' para ver el .htaccess." -ForegroundColor Green
