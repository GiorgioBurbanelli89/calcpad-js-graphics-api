@echo off
REM ====================================================================
REM  setup.bat — instala la API de graficas (mlplot.js + glplot.js)
REM  en la carpeta DocPath de Calcpad para que los .cpd carguen las
REM  graficas via https://calcpad.local/...  Correr como ADMIN.
REM
REM  Calcpad busca la DocPath asi:
REM    1) {carpeta de Calcpad.exe}\doc   (si existe)  <- la que usa Calcpad VM
REM    2) %APPDATA%\Calcpad              (si no)
REM  Copiamos a las dos. La opcion 1 (Program Files) necesita admin.
REM ====================================================================
setlocal

echo.
echo  Instalando API de graficas para Calcpad...
echo.

REM --- 1) %APPDATA%\Calcpad ---
set "DEST=%APPDATA%\Calcpad"
if not exist "%DEST%" mkdir "%DEST%"
copy /Y "%~dp0glplot.js" "%DEST%\" >nul && echo   [OK] glplot.js -> %DEST%
copy /Y "%~dp0mlplot.js" "%DEST%\" >nul && echo   [OK] mlplot.js -> %DEST%

REM --- 2) carpeta doc de la instalacion (la que realmente usa Calcpad VM) ---
set "VMDOC=C:\Program Files\Calcpad VM\doc"
if exist "%VMDOC%" (
  echo.
  echo  Copiando a "%VMDOC%" ^(requiere admin^)...
  copy /Y "%~dp0glplot.js" "%VMDOC%\" >nul && echo   [OK] glplot.js -> doc || echo   [FALLO] corre el .bat como ADMIN
  copy /Y "%~dp0mlplot.js" "%VMDOC%\" >nul && echo   [OK] mlplot.js -> doc || echo   [FALLO] corre el .bat como ADMIN
)

echo.
echo  Listo. Abre cualquier .cpd de esta carpeta en Calcpad y pulsa F5.
echo.
pause
