@echo off
rem ------------------------------------------------------------------
rem  Open Server Panel stop hook: Manticore Search
rem  This is a template. OSP substitutes %...% variables and runs the
rem  generated stop.bat when the server is being stopped.
rem ------------------------------------------------------------------
if exist "%realprogdir%\modules\database\Manticore-29.9-Win64\manticore.cmd" call "%realprogdir%\modules\database\Manticore-29.9-Win64\manticore.cmd" stop
