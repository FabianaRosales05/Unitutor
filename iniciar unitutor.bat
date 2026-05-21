@echo off
setlocal EnableExtensions EnableDelayedExpansion

REM ================================================================
REM  UNITUTOR - ARRANQUE LOCAL OFICIAL
REM  Archivo unico para iniciar la version principal del sistema.
REM  Tambien incluye el modo de instalacion: iniciar unitutor.bat instalar
REM ================================================================

title UNITUTOR - Sistema Integrado de Tutorias

set "SCRIPT_DIR=%~dp0"
set "APP_DIR=%SCRIPT_DIR:~0,-1%"
set "PORT=5500"
set "URL=http://localhost:%PORT%/index.html?app=unitutor&v=%RANDOM%"
set "PYTHON_CMD="
set "INSTALL_DIR=C:\Program Files\UNITUTOR"
set "DESKTOP_LINK=%PUBLIC%\Desktop\UNITUTOR.lnk"

if /I "%~1"=="instalar" goto install_mode
if /I "%~1"=="install" goto install_mode
if /I "%~1"=="/install" goto install_mode
if /I "%~1"=="-install" goto install_mode

goto start_app

:install_mode
echo.
echo ================================================================
echo   UNITUTOR - Instalacion local automatica
echo ================================================================
echo.
echo Carpeta de origen:
echo %APP_DIR%
echo.
echo Carpeta de instalacion:
echo %INSTALL_DIR%
echo.

REM La instalacion requiere permisos administrativos para escribir en Program Files.
net session >nul 2>nul
if errorlevel 1 goto install_admin_required

cd /d "%SCRIPT_DIR%"
if errorlevel 1 goto install_source_error

set "ZIP_FILE="
if exist "%SCRIPT_DIR%UNITUTOR.zip" set "ZIP_FILE=%SCRIPT_DIR%UNITUTOR.zip"
if "%ZIP_FILE%"=="" (
  for %%Z in ("%SCRIPT_DIR%*.zip") do (
    if not defined ZIP_FILE set "ZIP_FILE=%%~fZ"
  )
)

if "%ZIP_FILE%"=="" goto install_zip_missing

echo [OK] Paquete detectado:
echo %ZIP_FILE%
echo.

if not exist "%INSTALL_DIR%" (
  echo Creando carpeta de instalacion...
  mkdir "%INSTALL_DIR%" >nul 2>nul
  if errorlevel 1 goto install_mkdir_error
)

if not exist "%INSTALL_DIR%" goto install_mkdir_error

REM Verificacion de escritura en la carpeta destino.
copy /Y "%~f0" "%INSTALL_DIR%\.__unitutor_write_test.tmp" >nul 2>nul
if errorlevel 1 goto install_permission_error
del /F /Q "%INSTALL_DIR%\.__unitutor_write_test.tmp" >nul 2>nul

echo Extrayendo archivos del sistema...
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Expand-Archive -LiteralPath '%ZIP_FILE%' -DestinationPath '%INSTALL_DIR%' -Force; exit 0 } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 goto install_extract_error

REM Si el ZIP contiene una sola carpeta interna, localizar ahi los archivos y subirlos al destino.
if not exist "%INSTALL_DIR%\index.html" (
  for /d %%D in ("%INSTALL_DIR%\*") do (
    if exist "%%~fD\index.html" if exist "%%~fD\script.js" if exist "%%~fD\style.css" (
      echo Ajustando estructura extraida...
      xcopy "%%~fD\*" "%INSTALL_DIR%\" /E /I /Y >nul
      if errorlevel 1 goto install_copy_error
    )
  )
)

REM Limpiar arrancadores obsoletos si existian de una instalacion anterior.
if exist "%INSTALL_DIR%\iniciar_sistema.bat" del /F /Q "%INSTALL_DIR%\iniciar_sistema.bat" >nul 2>nul
if exist "%INSTALL_DIR%\iniciar_unitutor.bat" del /F /Q "%INSTALL_DIR%\iniciar_unitutor.bat" >nul 2>nul
if exist "%INSTALL_DIR%\iniciar sistema.bat" del /F /Q "%INSTALL_DIR%\iniciar sistema.bat" >nul 2>nul
if exist "%INSTALL_DIR%\detener_sistema.bat" del /F /Q "%INSTALL_DIR%\detener_sistema.bat" >nul 2>nul
if exist "%INSTALL_DIR%\instalar_unitutor.bat" del /F /Q "%INSTALL_DIR%\instalar_unitutor.bat" >nul 2>nul
if exist "%INSTALL_DIR%\verificar_sistema.bat" del /F /Q "%INSTALL_DIR%\verificar_sistema.bat" >nul 2>nul
if exist "%INSTALL_DIR%\setup-firebase.html" del /F /Q "%INSTALL_DIR%\setup-firebase.html" >nul 2>nul

if not exist "%INSTALL_DIR%\index.html" goto install_files_error
if not exist "%INSTALL_DIR%\script.js" goto install_files_error
if not exist "%INSTALL_DIR%\style.css" goto install_files_error
if not exist "%INSTALL_DIR%\iniciar unitutor.bat" goto install_files_error

echo [OK] Archivos principales verificados.
echo.
echo Creando acceso directo en el escritorio...
set "ICON_FILE="
for %%I in ("%INSTALL_DIR%\*.ico") do (
  if not defined ICON_FILE set "ICON_FILE=%%~fI"
)

powershell -NoProfile -ExecutionPolicy Bypass -Command "$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut('%DESKTOP_LINK%'); $s.TargetPath = '%INSTALL_DIR%\iniciar unitutor.bat'; $s.WorkingDirectory = '%INSTALL_DIR%'; $s.Description = 'UNITUTOR - Sistema Integrado de Tutorias'; if ('%ICON_FILE%' -ne '') { $s.IconLocation = '%ICON_FILE%' }; $s.Save()"
if errorlevel 1 goto install_shortcut_error
if not exist "%DESKTOP_LINK%" goto install_shortcut_error

echo.
echo ================================================================
echo   UNITUTOR INSTALADO CORRECTAMENTE
echo ================================================================
echo Carpeta: %INSTALL_DIR%
echo Acceso directo: %DESKTOP_LINK%
echo.
echo Ya puedes abrir UNITUTOR desde el acceso directo del escritorio.
echo ================================================================
echo.
pause
exit /b 0

:start_app
echo.
echo ================================================================
echo   UNITUTOR - Sistema Integrado de Tutorias
echo ================================================================
echo.
echo Carpeta principal:
echo %APP_DIR%
echo.

cd /d "%SCRIPT_DIR%"
if errorlevel 1 (
  echo [ERROR] No se pudo acceder a la carpeta principal del sistema.
  pause
  exit /b 1
)

if not exist "%SCRIPT_DIR%index.html" goto missing_files
if not exist "%SCRIPT_DIR%script.js" goto missing_files
if not exist "%SCRIPT_DIR%style.css" goto missing_files

where py >nul 2>nul
if not errorlevel 1 set "PYTHON_CMD=py"

if "%PYTHON_CMD%"=="" (
  where python >nul 2>nul
  if not errorlevel 1 set "PYTHON_CMD=python"
)

if "%PYTHON_CMD%"=="" (
  echo [ERROR] Python no esta instalado o no esta en PATH.
  echo Instala Python 3 y marca la opcion "Add Python to PATH".
  pause
  exit /b 1
)

echo [OK] Python detectado: %PYTHON_CMD%
echo.
echo Preparando puerto oficial %PORT%...
for /f "tokens=5" %%P in ('netstat -ano ^| findstr ":%PORT%" ^| findstr "LISTENING" 2^>nul') do (
  echo Cerrando proceso anterior en puerto %PORT% ^(PID %%P^)...
  taskkill /F /PID %%P >nul 2>nul
)

echo.
echo Iniciando servidor local de UNITUTOR...
start "UNITUTOR Server" /MIN %PYTHON_CMD% -m http.server %PORT% --bind localhost --directory "%APP_DIR%"

set "SERVER_READY=0"
for /l %%I in (1,1,10) do (
  timeout /t 1 /nobreak >nul
  netstat -ano | findstr ":%PORT%" | findstr "LISTENING" >nul 2>nul
  if not errorlevel 1 (
    set "SERVER_READY=1"
    goto server_checked
  )
)

:server_checked
if "%SERVER_READY%"=="0" (
  echo [ERROR] No se pudo iniciar el servidor local en el puerto %PORT%.
  echo Revisa permisos o si otro programa esta usando el puerto.
  pause
  exit /b 1
)

echo [OK] Servidor activo en %URL%
echo.
echo Abriendo UNITUTOR actualizado...
start "" "%URL%"

echo.
echo ================================================================
echo   SISTEMA INICIADO CORRECTAMENTE
echo ================================================================
echo URL: %URL%
echo.
echo El inicio de sesion abre limpio. Ingresa con un usuario registrado.
echo ================================================================
echo.
echo Puedes cerrar esta ventana. El servidor queda activo en segundo plano.
pause
exit /b 0

:missing_files
echo [ERROR] Faltan archivos principales: index.html, script.js o style.css.
echo Copia nuevamente el proyecto completo.
pause
exit /b 1

:install_admin_required
echo [ERROR] La instalacion requiere permisos de administrador.
echo Cierra esta ventana, haz clic derecho sobre iniciar unitutor.bat y elige "Ejecutar como administrador".
echo Luego ejecuta la instalacion con el parametro: instalar
pause
exit /b 1

:install_source_error
echo [ERROR] No se pudo acceder a la carpeta de origen del instalador.
echo Verifica que el archivo se ejecute desde la carpeta del proyecto.
pause
exit /b 1

:install_zip_missing
echo [ERROR] No se encontro ningun archivo ZIP del proyecto junto a este .bat.
echo Coloca UNITUTOR.zip en la misma carpeta de iniciar unitutor.bat.
pause
exit /b 1

:install_mkdir_error
echo [ERROR] No se pudo crear la carpeta de instalacion.
echo Revisa permisos sobre C:\Program Files o ejecuta como administrador.
pause
exit /b 1

:install_permission_error
echo [ERROR] No se pudo escribir en la carpeta de instalacion.
echo Revisa permisos sobre %INSTALL_DIR%.
pause
exit /b 1

:install_extract_error
echo [ERROR] No se pudo extraer el paquete ZIP.
echo Verifica que el archivo ZIP no este danado y que haya espacio disponible.
pause
exit /b 1

:install_copy_error
echo [ERROR] No se pudo ajustar la estructura extraida del proyecto.
echo Verifica permisos y vuelve a intentar la instalacion.
pause
exit /b 1

:install_files_error
echo [ERROR] La instalacion no contiene los archivos principales esperados.
echo Deben existir index.html, script.js, style.css e iniciar unitutor.bat.
pause
exit /b 1

:install_shortcut_error
echo [ERROR] No se pudo crear el acceso directo UNITUTOR en el escritorio.
echo La instalacion se completo, pero deberas abrir el sistema desde:
echo %INSTALL_DIR%\iniciar unitutor.bat
pause
exit /b 1


