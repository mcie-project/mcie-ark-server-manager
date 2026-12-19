@echo off
rem Publication sur GitHub + release ISO (MCIE ARK Server Manager) - double-cliquez sur ce fichier.
rem Pour remplacer le contenu du depot GitHub : publier.bat -Force
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0publier.ps1" %*
echo.
pause
