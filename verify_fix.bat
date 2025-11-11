@echo off
REM Script de vérification post-correction (Windows)

setlocal enabledelayedexpansion

echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║        Vérification de la Correction de Compilation          ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.

cd /d "%~dp0"

echo [1/4] Vérification du pom.xml...
findstr /M "cxf-rt-ws-security" pom.xml >nul
if errorlevel 1 (
    echo ✗ cxf-rt-ws-security NON trouvé!
    pause
    exit /b 1
) else (
    echo ✓ cxf-rt-ws-security trouvé dans pom.xml
)

echo.
echo [2/4] Vérification des fichiers sources...
findstr /M "WSS4JInInterceptor" src\main\java\com\acme\cxf\SecureServer.java >nul
if errorlevel 1 (
    echo ✗ SecureServer.java a des problèmes
    pause
    exit /b 1
) else (
    echo ✓ SecureServer.java OK
)

findstr /M "WSS4JOutInterceptor" src\main\java\com\acme\cxf\client\ClientSecureDemo.java >nul
if errorlevel 1 (
    echo ✗ ClientSecureDemo.java a des problèmes
    pause
    exit /b 1
) else (
    echo ✓ ClientSecureDemo.java OK
)

echo.
echo [3/4] Nettoyage...
call mvn clean -q 2>nul

echo.
echo [4/4] Compilation...
call mvn clean compile -q

if errorlevel 1 (
    echo ✗ Erreur de compilation
    echo.
    echo Réessayez avec:
    echo   mvn clean compile
    echo.
    pause
    exit /b 1
) else (
    echo ✓ Compilation réussie!
    echo.
    echo ╔══════════════════════════════════════════════════════════════╗
    echo ║                   ✅ TOUT OK!                               ║
    echo ╚══════════════════════════════════════════════════════════════╝
    echo.
    echo Prochaines étapes:
    echo   1. mvn clean package -DskipTests
    echo   2. mvn exec:java@server
    echo   3. mvn exec:java@client (autre terminal)
    echo.
    pause
    exit /b 0
)

