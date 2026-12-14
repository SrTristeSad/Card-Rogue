@echo off
setlocal
cd /d "%~dp0.."
set "GODOT=godot.exe"
if not "%~1"=="" set "GODOT=%~f1"
if not exist "%GODOT%" (
    where "%GODOT%" >nul 2>nul
    if errorlevel 1 (
        echo Arraste o executavel de console do Godot 4.3 sobre este BAT.
        exit /b 2
    )
)
if not exist "export" mkdir "export"
set "LOG=%CD%\export"
set "TEST_ID=CardRogueSmoke_%RANDOM%_%RANDOM%"
set "TEST_ROOT=%TEMP%\%TEST_ID%"
if exist "%TEST_ROOT%" (
    echo Pasta temporaria ja existe. Execute novamente.
    exit /b 2
)
mkdir "%TEST_ROOT%"
if errorlevel 1 exit /b 2
robocopy "%CD%" "%TEST_ROOT%" /E /XD .git .godot export /XF *.apk *.aab *.keystore *.jks export_credentials.cfg >"%LOG%\test-copy.log" 2>&1
if errorlevel 8 goto failed
powershell -NoProfile -Command "$p=Join-Path $env:TEST_ROOT 'project.godot'; $s=[IO.File]::ReadAllText($p); if(-not $s.Contains('Card Rogue - Prototype')){exit 1}; [IO.File]::WriteAllText($p,$s.Replace('Card Rogue - Prototype',$env:TEST_ID))"
if errorlevel 1 goto failed
"%GODOT%" --version >"%LOG%\test-version.txt" 2>&1
if errorlevel 1 goto failed
findstr /b /c:"4.3" "%LOG%\test-version.txt" >nul
if errorlevel 1 goto failed
echo Importando copia isolada...
"%GODOT%" --headless --path "%TEST_ROOT%" --editor --import >"%LOG%\test-import.log" 2>&1
if errorlevel 1 goto failed
findstr /c:"SCRIPT ERROR" /c:"Parse Error" /c:"Failed to load script" "%LOG%\test-import.log" >nul
if not errorlevel 1 goto failed
echo Executando regressao...
"%GODOT%" --headless --path "%TEST_ROOT%" --script res://tests/smoke.gd >"%LOG%\test-smoke.log" 2>&1
if errorlevel 1 goto failed
findstr /r /c:"CARD_ROGUE_SMOKE: [0-9][0-9]* checks, 0 failures" "%LOG%\test-smoke.log" >nul
if errorlevel 1 goto failed
findstr /c:"SCRIPT ERROR" /c:"Parse Error" /c:"Failed to load script" "%LOG%\test-smoke.log" >nul
if not errorlevel 1 goto failed
echo Testes passaram. Consulte export\test-smoke.log.
rd /s /q "%TEST_ROOT%"
exit /b 0
:failed
echo Falha no teste. Consulte export\test-*.log. Sua partida nao foi usada.
rd /s /q "%TEST_ROOT%"
exit /b 1
