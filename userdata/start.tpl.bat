@echo off
rem ------------------------------------------------------------------
rem  Open Server Panel start hook: Manticore Search
rem  This is a template. OSP substitutes %...% variables and runs the
rem  generated start.bat after all modules have been started.
rem ------------------------------------------------------------------
if exist "%realprogdir%\modules\database\Manticore-29.9-Win64\manticore.cmd" call "%realprogdir%\modules\database\Manticore-29.9-Win64\manticore.cmd" start
