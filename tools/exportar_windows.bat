@echo off
setlocal
cd /d "%~dp0.."
set "GODOT=%~1"
if not defined GODOT set "GODOT=godot.exe"
if not exist "%GODOT%" (
    where "%GODOT%" >nul 2>nul
    if errorlevel 1 (
        echo Informe o caminho do Godot 4.3 console.
        exit /b 2
    )
)
if not exist "export\windows" mkdir "export\windows"
"%GODOT%" --version >"export\windows-version.txt" 2>&1
if errorlevel 1 goto failed
findstr /b /c:"4.3" "export\windows-version.txt" >nul
if errorlevel 1 goto failed
"%GODOT%" --headless --path "%CD%" --editor --import >"export\windows-import.log" 2>&1
if errorlevel 1 goto failed
findstr /c:"SCRIPT ERROR" /c:"Parse Error" /c:"Failed to load script" "export\windows-import.log" >nul
if not errorlevel 1 goto failed
if exist "export\windows\CardRogue.exe" del /q "export\windows\CardRogue.exe"
if exist "export\windows\CardRogue.pck" del /q "export\windows\CardRogue.pck"
"%GODOT%" --headless --path "%CD%" --export-release "Windows Desktop" "%CD%\export\windows\CardRogue.exe" >"export\windows.log" 2>&1
if errorlevel 1 goto failed
if not exist "export\windows\CardRogue.exe" goto failed
if not exist "export\windows\CardRogue.pck" goto failed
findstr /c:"SCRIPT ERROR" /c:"Parse Error" /c:"Export failed" /c:"ERROR:" "export\windows.log" >nul
if not errorlevel 1 goto failed
echo Build Windows: %CD%\export\windows\CardRogue.exe
echo Mantenha CardRogue.pck junto do executavel.
exit /b 0
:failed
echo Falha. Consulte export\windows-import.log e export\windows.log.
if exist "export\windows\CardRogue.exe" del /q "export\windows\CardRogue.exe"
if exist "export\windows\CardRogue.pck" del /q "export\windows\CardRogue.pck"
exit /b 1
