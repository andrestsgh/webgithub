@echo off
title Verificacion de Practica - Sistemas Operativos
setlocal

set "RUTA_PERFIL=%SystemDrive%\Users\Empleado1"
set "TESTIGO=%RUTA_PERFIL%\Documents\Contabilidad\.verificacion_sys.dat"

cls
echo ================================================================
echo   INFORME DE VERIFICACION - REINSTALACION Y RECUPERACION
echo ================================================================
echo.

:: --- 1. DATOS DEL SISTEMA ACTUAL (INSTALACION LIMPIA) ---
echo [1] ESTADO DEL SISTEMA OPERATIVO ACTUAL
echo ----------------------------------------------------------------
for /f "usebackq tokens=*" %%I in (`powershell -NoProfile -Command "(Get-CimInstance Win32_OperatingSystem).InstallDate.ToString('dd/MM/yyyy HH:mm:ss')"`) do set "FECHA_INST=%%I"
echo   Nombre del equipo actual : %COMPUTERNAME%
echo   Fecha instalacion Windows: %FECHA_INST%

if not exist "%SystemDrive%\Windows.old" (
    echo   Carpeta Windows.old      : NO EXISTE [Instalacion limpia]
) else (
    echo   Carpeta Windows.old      : DETECTADA [No se formateo/elimino particion]
)
echo.

:: --- 2. ESTADO DEL USUARIO Y ARCHIVOS RECUPERADOS ---
echo [2] VERIFICACION DEL PERFIL 'Empleado1'
echo ----------------------------------------------------------------
net user Empleado1 >nul 2>&1
if %errorLevel% equ 0 (
    echo   Cuenta de usuario local  : EXISTE [Empleado1]
) else (
    echo   Cuenta de usuario local  : NO ENCONTRADA
)

if exist "%RUTA_PERFIL%\Desktop\Notas_Reunion.txt" (
    echo   Archivo Escritorio       : OK [Notas_Reunion.txt]
) else (
    echo   Archivo Escritorio       : FALTA [Notas_Reunion.txt]
)

if exist "%RUTA_PERFIL%\Documents\Contabilidad\Balance_2026.txt" (
    echo   Archivo Documentos       : OK [Balance_2026.txt]
) else (
    echo   Archivo Documentos       : FALTA [Balance_2026.txt]
)
echo.

:: --- 3. ARCHIVO TESTIGO OCULTO Y HASH DE AUTENTICIDAD ---
echo [3] REGISTRO DE AUTENTICIDAD DEL SISTEMA ANTERIOR
echo ----------------------------------------------------------------
if exist "%TESTIGO%" (
    echo   Archivo testigo oculto   : RECUPERADO [.verificacion_sys.dat]
    echo.
    type "%TESTIGO%"
) else (
    echo   Archivo testigo oculto   : NO ENCONTRADO [.verificacion_sys.dat]
    echo   (Posible copia incompleta sin atributos ocultos/sistema)
)

echo.
echo ================================================================
echo   Fin del informe. Muestra esta ventana completa en el video.
echo ================================================================
echo.
pause
