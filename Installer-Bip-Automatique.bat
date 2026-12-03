@echo off
chcp 65001 >nul
title Compagnon USB - Apparition automatique de Bip
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Outils\Installer-Detection.ps1"
echo.
pause
