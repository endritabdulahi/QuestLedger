@echo off
cd /d "%~dp0"
runtime\lua51.exe offline\demo.lua
if errorlevel 1 pause

