@echo off
chcp 65001 >nul
title Compagnon USB - Optimiseur Windows
:: Relance en administrateur si besoin
net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
cd /d "%~dp0"
echo.
echo  ===== COMPAGNON USB - Optimiseur Windows 10/11 =====
echo.
echo   [1] Leger     : nettoyage + maintenance disque
echo   [2] Standard  : + confidentialite, pubs, performance  (recommande)
echo   [3] Complet   : + pilotes + reparation systeme SFC/DISM (long)
echo   [4] Simulation: montre ce qui serait fait, sans rien modifier
echo   [5] Pilotes   : sauvegarde + telechargement des pilotes uniquement
echo   [Q] Quitter
echo.
choice /c 12345Q /n /t 15 /d 2 /m "Votre choix (Standard automatique dans 15 s) : "
set PS=powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Outils\Optimiseur.ps1"
if errorlevel 6 exit /b
if errorlevel 5 (%PS% -Profil Pilotes & goto fin)
if errorlevel 4 (%PS% -Profil Complet -Simulation & goto fin)
if errorlevel 3 (%PS% -Profil Complet & goto fin)
if errorlevel 2 (%PS% -Profil Standard & goto fin)
if errorlevel 1 (%PS% -Profil Leger & goto fin)
:fin
echo.
pause
