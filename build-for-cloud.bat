@echo off
REM ============================================================
REM  AmanaFreight ERP - build the frontend for the cloud demo
REM  Usage:  build-for-cloud.bat https://amana-api.onrender.com
REM  Result: dist\ ready to drag onto https://app.netlify.com/drop
REM ============================================================
if "%~1"=="" (
  echo USAGE: build-for-cloud.bat https://YOUR-BACKEND.onrender.com
  exit /b 1
)
set API_URL=%~1
echo Building production frontend...
call npx ng build --configuration production || exit /b 1

REM find the browser output folder (Angular 19 puts it in dist\<project>\browser)
for /d %%D in (dist\*) do set OUTDIR=%%D
if exist "%OUTDIR%\browser" set OUTDIR=%OUTDIR%\browser
echo Injecting API URL %API_URL% into %OUTDIR%\index.html
powershell -Command "(Get-Content '%OUTDIR%\index.html') -replace \"window.__API_URL__ = '';\", \"window.__API_URL__ = '%API_URL%';\" | Set-Content '%OUTDIR%\index.html'"
findstr /c:"%API_URL%" "%OUTDIR%\index.html" >nul && (
  echo.
  echo DONE. Drag this folder onto https://app.netlify.com/drop :
  echo    %CD%\%OUTDIR%
  start "" explorer "%CD%\%OUTDIR%"
) || echo WARNING: injection failed - edit index.html manually.
