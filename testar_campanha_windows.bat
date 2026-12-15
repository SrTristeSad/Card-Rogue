@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0"
set "GODOT=%~1"
set "SCOPE=%~2"
if not defined SCOPE set "SCOPE=full"
if "%SCOPE%"=="full" goto scope_ok
if "%SCOPE%"=="wall" goto scope_ok
if "%SCOPE%"=="crown" goto scope_ok
echo Modo invalido. Use full, wall ou crown.
exit /b 2
:scope_ok
if defined GODOT goto locate_done
where godot4.exe >nul 2>&1
if not errorlevel 1 set "GODOT=godot4.exe"
if defined GODOT goto locate_done
where godot.exe >nul 2>&1
if not errorlevel 1 set "GODOT=godot.exe"
if defined GODOT goto locate_done
echo Informe o executavel de console do Godot 4.3:
echo   testar_campanha_windows.bat "C:\caminho\Godot_v4.3-stable_win64_console.exe"
echo Ou arraste o executavel para este BAT.
exit /b 2
:locate_done
"%GODOT%" --version
if errorlevel 1 goto executable_failed
:new_directory
set "TESTDIR=%TEMP%\card-rogue-campaign-%RANDOM%-%RANDOM%"
if exist "%TESTDIR%" goto new_directory
mkdir "%TESTDIR%\data" "%TESTDIR%\local" >nul 2>&1
if errorlevel 1 goto failed
set "APPDATA=%TESTDIR%\data"
set "LOCALAPPDATA=%TESTDIR%\local"
echo Salvamentos de teste isolados. Relatorios: "%TESTDIR%"
echo Importando recursos...
"%GODOT%" --headless --path . --editor --import > "%TESTDIR%\import.log" 2>&1
if errorlevel 1 goto failed
findstr /I /L /C:"SCRIPT ERROR" /C:"Parse Error" /C:"Failed to load script" "%TESTDIR%\import.log"
if not errorlevel 1 goto failed
if not "%SCOPE%"=="full" goto campaign
echo Verificando regras e integridade dos duelos...
"%GODOT%" --headless --path . --script res://tests/duel_smoke.gd > "%TESTDIR%\duel.log" 2>&1
if errorlevel 1 goto failed
findstr /I /L /C:"SCRIPT ERROR" /C:"Parse Error" /C:"Failed to load script" "%TESTDIR%\duel.log"
if not errorlevel 1 goto failed
findstr /R /C:"CARD_ROGUE_DUEL: [0-9][0-9]* checks, 0 failures" "%TESTDIR%\duel.log"
if errorlevel 1 goto failed
echo Executando benchmark de balanceamento das classes...
"%GODOT%" --headless --path . --script res://tests/balance_benchmark.gd -- "%TESTDIR%\balance-report.json" > "%TESTDIR%\balance.log" 2>&1
if errorlevel 1 goto failed
findstr /I /L /C:"SCRIPT ERROR" /C:"Parse Error" /C:"Failed to load script" /C:"BALANCE_INVALID:" "%TESTDIR%\balance.log"
if not errorlevel 1 goto failed
findstr /L /C:"BALANCE_SUMMARY:" "%TESTDIR%\balance.log"
if errorlevel 1 goto failed
if not exist "%TESTDIR%\balance-report.json" goto failed
for %%I in ("%TESTDIR%\balance-report.json") do if %%~zI LEQ 0 goto failed
:campaign
echo Executando benchmark da campanha: %SCOPE%...
"%GODOT%" --headless --path . --script res://tests/campaign_benchmark.gd -- "%TESTDIR%\campaign-report.json" "%SCOPE%" > "%TESTDIR%\campaign.log" 2>&1
if errorlevel 1 goto failed
findstr /I /L /C:"SCRIPT ERROR" /C:"Parse Error" /C:"Failed to load script" /C:"CAMPAIGN_INVALID:" "%TESTDIR%\campaign.log"
if not errorlevel 1 goto failed
findstr /L /C:"CAMPAIGN_SUMMARY:" "%TESTDIR%\campaign.log"
if errorlevel 1 goto failed
if not exist "%TESTDIR%\campaign-report.json" goto failed
for %%I in ("%TESTDIR%\campaign-report.json") do if %%~zI LEQ 0 goto failed
echo Validacao do modo %SCOPE% aprovada.
echo Logs e relatorios JSON: "%TESTDIR%"
exit /b 0
:executable_failed
echo Nao foi possivel executar o Godot. Confira o caminho informado.
exit /b 2
:failed
echo Falha na validacao. Confira os logs em "%TESTDIR%".
exit /b 1
