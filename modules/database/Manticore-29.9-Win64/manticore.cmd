@echo off
setlocal EnableExtensions
rem ------------------------------------------------------------------
rem  Manticore Search control script for Open Server Panel 5
rem
rem  Usage: manticore.cmd [start^|stop^|restart^|status]
rem
rem  The config keeps relative paths, so the build stays portable. This
rem  script just runs searchd.exe with the working directory set to
rem  userdata\Manticore-29.9-Win64 (data_dir). Nothing else is required.
rem ------------------------------------------------------------------

set "MODDIR=%~dp0"
if "%MODDIR:~-1%"=="\" set "MODDIR=%MODDIR:~0,-1%"
for %%I in ("%MODDIR%\..\..\..") do set "PROGDIR=%%~fI"

set "DRIVER=Manticore-29.9-Win64"
set "SEARCHD=%MODDIR%\bin\searchd.exe"
set "CONF=%PROGDIR%\userdata\config\%DRIVER%.conf"
set "DATADIR=%PROGDIR%\userdata\%DRIVER%"
set "LOGDIR=%PROGDIR%\userdata\logs\%DRIVER%"

set "RC=0"

if not exist "%SEARCHD%" (
    echo [Manticore] searchd.exe not found: "%SEARCHD%"
    exit /b 1
)
if not exist "%CONF%" (
    echo [Manticore] Config not found: "%CONF%"
    exit /b 1
)
if not exist "%DATADIR%" mkdir "%DATADIR%" >nul 2>&1
if not exist "%LOGDIR%" mkdir "%LOGDIR%" >nul 2>&1

pushd "%DATADIR%" >nul 2>&1
if errorlevel 1 (
    echo [Manticore] Cannot enter data directory: "%DATADIR%"
    exit /b 1
)

set "ACTION=%~1"
if "%ACTION%"=="" set "ACTION=start"

if /I "%ACTION%"=="start"   goto :start
if /I "%ACTION%"=="stop"    goto :stop
if /I "%ACTION%"=="restart" goto :restart
if /I "%ACTION%"=="status"  goto :status

echo [Manticore] Unknown action "%ACTION%".
echo Usage: manticore.cmd [start^|stop^|restart^|status]
set "RC=1"
goto :done


:start
"%SEARCHD%" -q -c "%CONF%" --status >nul 2>&1
if not errorlevel 1 (
    echo [Manticore] Already running.
    goto :done
)
"%SEARCHD%" -q -c "%CONF%" --check >nul 2>&1
if errorlevel 1 (
    echo [Manticore] Config check failed: "%CONF%"
    set "RC=1"
    goto :done
)
start "" /b "%SEARCHD%" -q -c "%CONF%" >nul 2>&1
echo [Manticore] Started: mysql 127.0.0.1:9306, http 127.0.0.1:9308
goto :done

:stop
"%SEARCHD%" -q -c "%CONF%" --stopwait >nul 2>&1
if errorlevel 1 (
    echo [Manticore] Not running.
    goto :done
)
echo [Manticore] Stopped.
goto :done

:restart
"%SEARCHD%" -q -c "%CONF%" --stopwait >nul 2>&1
goto :start

:status
"%SEARCHD%" -c "%CONF%" --status
if errorlevel 1 set "RC=1"
goto :done


:done
popd
exit /b %RC%
