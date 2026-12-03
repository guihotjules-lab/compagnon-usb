@echo off
chcp 65001 >nul
title Compagnon USB - Annulation
net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Outils\Annuler.ps1"
echo.
pause
