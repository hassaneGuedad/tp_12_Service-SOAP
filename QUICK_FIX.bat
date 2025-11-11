@echo off
REM Script Ultra-Simple de Compilation Fix
REM Solution rapide pour le problème de javax.xml.bind

echo.
echo ╔════════════════════════════════════════════════════════╗
echo ║     FIX COMPILATION - JAVA.NET REPOSITORIES ISSUE      ║
echo ╚════════════════════════════════════════════════════════╝
echo.

cd /d C:\Users\youbitech\Desktop\soap-cxf-service

echo [1/4] Suppression du cache complètement...
setlocal enabledelayedexpansion
set M2_REPO=%USERPROFILE%\.m2\repository

REM Supprimer les caches problématiques
if exist "%M2_REPO%\org\glassfish" rmdir /s /q "%M2_REPO%\org\glassfish" 2>nul
if exist "%M2_REPO%\javax" rmdir /s /q "%M2_REPO%\javax" 2>nul
if exist "%M2_REPO%\com\sun" rmdir /s /q "%M2_REPO%\com\sun" 2>nul
if exist "%M2_REPO%\org\apache\cxf" rmdir /s /q "%M2_REPO%\org\apache\cxf" 2>nul
if exist "%M2_REPO%\org\apache\wss4j" rmdir /s /q "%M2_REPO%\org\apache\wss4j" 2>nul

echo ✓ Cache supprimé
echo.

echo [2/4] Nettoyage du projet...
call mvn clean -q 2>nul
echo ✓ Projet nettoyé
echo.

echo [3/4] Compilation (sans dépendances java.net)...
call mvn clean compile -DskipTests

if errorlevel 1 (
    echo.
    echo ✗ Compilation échouée
    echo.
    echo Solutions:
    echo   1. Vérifier internet
    echo   2. mvn clean compile -U -X
    echo   3. Redémarrer Maven
    echo.
    pause
    exit /b 1
)

echo.
echo ╔════════════════════════════════════════════════════════╗
echo ║              ✅ COMPILATION RÉUSSIE!                   ║
echo ╚════════════════════════════════════════════════════════╝
echo.
echo Prochaines étapes:
echo   mvn clean package -DskipTests
echo   mvn exec:java@server
echo   mvn exec:java@client
echo.
pause

