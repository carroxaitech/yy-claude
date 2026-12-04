@echo off
title yy-claude
if not exist "%~dp0core\yy-agent.exe" (
  echo core\yy-agent.exe not found. Please extract the whole package or run install.ps1.
  pause
  exit /b 1
)
"%~dp0core\yy-agent.exe" launch
exit /b %errorlevel%
