@echo off
cd /d "%~dp0"
runtime\lua51.exe tests\test.lua
pause

