@echo off
title Actualizador de Practicas - SOM
setlocal

:: --- CONFIGURACION ---
set "URL_ZIP=https://github.io"
set "ARCHIVO_ZIP=%~dp0Ejercicios.zip"
set "CARPETA_DESTINO=%~dp0Ejercicios"

echo ========================================================
echo   ACTUALIZANDO EJERCICIOS DE SISTEMAS OPERATIVOS (SOM)
echo ========================================================
echo.

:: 1. Eliminar la carpeta Ejercicios anterior si existe
if exist "%CARPETA_DESTINO%" (
    echo [1/4] Eliminando version anterior de la carpeta Ejercicios...
    rmdir /s /q "%CARPETA_DESTINO%"
) else (
    echo [1/4] No se encontro carpeta previa. Creando entorno limpio...
)

:: 2. Descarga binaria directa con .NET WebClient (TLS 1.2)
echo [2/4] Descargando ultima version desde GitHub...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference = 'Stop'; [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $wc = New-Object System.Net.WebClient; $wc.Headers.Add('User-Agent', 'Mozilla/5.0'); $wc.DownloadFile('%URL_ZIP%', '%ARCHIVO_ZIP%')"

if %errorLevel% neq 0 (
    echo.
    echo [ERROR] Fallo la conexion al descargar desde GitHub.
    pause
    exit /b 1
)

:: 3. Verificar que el archivo descargado es un ZIP autentico (firma PK)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$bytes = [System.IO.File]::ReadAllBytes('%ARCHIVO_ZIP%'); if ($bytes.Length -lt 4 -or $bytes[0] -ne 0x50 -or $bytes[1] -ne 0x4B) { Write-Host '[ERROR] GitHub no devolvio un ZIP valido. Contenido recibido:' -ForegroundColor Red; Get-Content '%ARCHIVO_ZIP%' -TotalCount 10; exit 1 }"

if %errorLevel% neq 0 (
    echo.
    echo Revisa que el archivo este subido correctamente en: %URL_ZIP%
    if exist "%ARCHIVO_ZIP%" del /f /q "%ARCHIVO_ZIP%"
    pause
    exit /b 1
)

:: 4. Descomprimir con .NET ZipFile (sin usar Expand-Archive)
echo [3/4] Descomprimiendo ejercicios...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference = 'Stop'; Add-Type -AssemblyName System.IO.Compression.FileSystem; [System.IO.Compression.ZipFile]::ExtractToDirectory('%ARCHIVO_ZIP%', '%~dp0')"

if %errorLevel% neq 0 (
    echo.
    echo [ERROR] Error al extraer el archivo ZIP.
    if exist "%ARCHIVO_ZIP%" del /f /q "%ARCHIVO_ZIP%"
    pause
    exit /b 1
)

:: 5. Eliminar el archivo ZIP temporal
echo [4/4] Limpiando archivos temporales...
if exist "%ARCHIVO_ZIP%" del /f /q "%ARCHIVO_ZIP%"

echo.
echo ========================================================
echo   ACTUALIZACION COMPLETADA CON EXITO 1
echo ========================================================
echo.
pause
