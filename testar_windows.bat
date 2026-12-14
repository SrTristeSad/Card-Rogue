@echo off
setlocal
cd /d "%~dp0"
set "GODOT=%~1"
if defined GODOT goto check
where godot.exe >nul 2>&1
if not errorlevel 1 set "GODOT=godot.exe"
if defined GODOT goto check
where godot4.exe >nul 2>&1
if not errorlevel 1 set "GODOT=godot4.exe"
if defined GODOT goto check
echo Informe o executavel do Godot 4.3:
echo   testar_windows.bat "C:\caminho\Godot_v4.3-stable_win64_console.exe"
echo Ou arraste o executavel para este arquivo BAT.
pause
exit /b 2
:check
"%GODOT%" --version
if errorlevel 1 goto failed
set "TESTDIR=%TEMP%\card-rogue-test-%RANDOM%-%RANDOM%"
mkdir "%TESTDIR%\data" "%TESTDIR%\local" >nul 2>&1
if errorlevel 1 goto failed
set "APPDATA=%TESTDIR%\data"
set "LOCALAPPDATA=%TESTDIR%\local"
echo Importando recursos...
"%GODOT%" --headless --path . --editor --import > "%TESTDIR%\import.log" 2>&1
if errorlevel 1 goto failed
findstr /I /C:"SCRIPT ERROR" /C:"Parse Error" /C:"Failed to load script" "%TESTDIR%\import.log"
if not errorlevel 1 goto failed
echo Executando testes...
"%GODOT%" --headless --path . --script res://tests/duel_smoke.gd > "%TESTDIR%\duel.log" 2>&1
if errorlevel 1 goto failed
findstr /I /C:"SCRIPT ERROR" /C:"Parse Error" /C:"Failed to load script" "%TESTDIR%\duel.log"
if not errorlevel 1 goto failed
findstr /R /C:"CARD_ROGUE_DUEL: [0-9][0-9]* checks, 0 failures" "%TESTDIR%\duel.log"
if errorlevel 1 goto failed
echo Testes aprovados. Logs em "%TESTDIR%".
pause
exit /b 0
:failed
echo Falha na validacao. Verifique os logs em "%TESTDIR%".
pause
exit /b 1
