@echo off
setlocal
cd /d "%~dp0.."
set "GODOT=%~1"
if not defined GODOT set "GODOT=godot.exe"
if not exist "%GODOT%" (
    where "%GODOT%" >nul 2>nul
    if errorlevel 1 (
        echo Godot nao encontrado. Arraste o executavel Godot console para este BAT ou passe seu caminho.
        exit /b 2
    )
)
if not exist "export" mkdir "export"
echo [1/3] Verificando a versao do Godot...
"%GODOT%" --version >"export\godot-version.txt" 2>&1
if errorlevel 1 goto failed
type "export\godot-version.txt"
findstr /b /c:"4.3" "export\godot-version.txt" >nul
if errorlevel 1 (
    echo Use Godot 4.3 com seus templates correspondentes para esta versao.
    exit /b 2
)
echo [2/3] Importando recursos...
"%GODOT%" --headless --path "%CD%" --editor --import >"export\import.log" 2>&1
if errorlevel 1 goto failed
findstr /c:"SCRIPT ERROR" /c:"Parse Error" /c:"Failed to load script" "export\import.log" >nul
if not errorlevel 1 goto failed
echo [3/3] Gerando APK de teste...
if exist "export\CardRogue-debug.apk" del /q "export\CardRogue-debug.apk"
"%GODOT%" --headless --path "%CD%" --export-debug "Android Debug" "export/CardRogue-debug.apk" >"export\android.log" 2>&1
if errorlevel 1 goto failed
if not exist "export\CardRogue-debug.apk" goto failed
findstr /c:"SCRIPT ERROR" /c:"Parse Error" /c:"Failed to load script" /c:"Export failed" "export\android.log" >nul
if not errorlevel 1 goto failed
echo APK gerado: %CD%\export\CardRogue-debug.apk
exit /b 0
:failed
echo Falha. Consulte export\import.log e export\android.log.
if exist "export\CardRogue-debug.apk" del /q "export\CardRogue-debug.apk"
exit /b 1
