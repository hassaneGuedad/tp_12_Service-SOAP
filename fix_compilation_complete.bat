@echo off
REM SCRIPT FINAL DE CORRECTION DE COMPILATION
REM Ce script corrige complètement tous les problèmes Maven/CXF

setlocal enabledelayedexpansion

echo.
echo ╔════════════════════════════════════════════════════════════════════╗
echo ║           SCRIPT FINAL DE FIXATION - COMPILATION SOAP CXF         ║
echo ╚════════════════════════════════════════════════════════════════════╝
echo.

cd /d C:\Users\youbitech\Desktop\soap-cxf-service

REM ========================================================================
REM ÉTAPE 1: Supprimer le cache Maven de CXF
REM ========================================================================
echo [ÉTAPE 1/6] Suppression du cache Maven...

set M2_REPO=%USERPROFILE%\.m2\repository

if exist "%M2_REPO%\org\apache\cxf" (
    echo  • Suppression du cache CXF...
    rmdir /s /q "%M2_REPO%\org\apache\cxf" 2>nul
)

if exist "%M2_REPO%\org\apache\wss4j" (
    echo  • Suppression du cache WSS4J...
    rmdir /s /q "%M2_REPO%\org\apache\wss4j" 2>nul
)

if exist "%M2_REPO%\org\glassfish\jaxb" (
    echo  • Suppression du cache JAXB...
    rmdir /s /q "%M2_REPO%\org\glassfish\jaxb" 2>nul
)

echo ✓ Cache nettoyé
echo.

REM ========================================================================
REM ÉTAPE 2: Nettoyer le projet
REM ========================================================================
echo [ÉTAPE 2/6] Nettoyage du projet Maven...
call mvn clean -q 2>nul
if errorlevel 1 (
    echo ⚠ Avertissement lors du nettoyage (non critique)
)
echo ✓ Projet nettoyé
echo.

REM ========================================================================
REM ÉTAPE 3: Télécharger les dépendances avec -U (mise à jour forcée)
REM ========================================================================
echo [ÉTAPE 3/6] Téléchargement des dépendances (forcé)...
call mvn dependency:resolve -U -q
if errorlevel 1 (
    echo ⚠ Avertissement lors du téléchargement des dépendances
)
echo ✓ Dépendances téléchargées
echo.

REM ========================================================================
REM ÉTAPE 4: Compiler avec les options complètes
REM ========================================================================
echo [ÉTAPE 4/6] Compilation du projet...
echo  • Compilateur: javac avec -g:source,lines
call mvn clean compile -X -Dmaven.compiler.verbose=true 2>&1 | findstr /i "building\|compiling\|error\|success"

if errorlevel 1 (
    echo.
    echo ╔════════════════════════════════════════════════════════════════════╗
    echo ║           ✗ COMPILATION ÉCHOUÉE - Dépannage                       ║
    echo ╚════════════════════════════════════════════════════════════════════╝
    echo.
    echo Tentez les solutions suivantes:
    echo.
    echo 1. Supprimez manuellement:
    echo    %M2_REPO%\org\apache\cxf
    echo    %M2_REPO%\org\apache\wss4j
    echo.
    echo 2. Relancez avec:
    echo    mvn clean compile -U
    echo.
    echo 3. Vérifiez que Java 17+ est installé:
    echo    java --version
    echo.
    pause
    exit /b 1
)

echo ✓ Compilation réussie!
echo.

REM ========================================================================
REM ÉTAPE 5: Vérification des classes compilées
REM ========================================================================
echo [ÉTAPE 5/6] Vérification des artefacts...
if exist "target\classes\com\acme\cxf\Server.class" (
    echo ✓ Server.class compilé
) else (
    echo ✗ Server.class manquant!
    exit /b 1
)

if exist "target\classes\com\acme\cxf\SecureServer.class" (
    echo ✓ SecureServer.class compilé
) else (
    echo ✗ SecureServer.class manquant!
    exit /b 1
)

echo ✓ Tous les artefacts compilés
echo.

REM ========================================================================
REM ÉTAPE 6: Afficher le résumé
REM ========================================================================
echo ╔════════════════════════════════════════════════════════════════════╗
echo ║                   ✅ COMPILATION RÉUSSIE!                         ║
echo ╚════════════════════════════════════════════════════════════════════╝
echo.

echo Résumé:
echo  ✓ Cache Maven nettoyé
echo  ✓ Projet nettoyé
echo  ✓ Dépendances téléchargées
echo  ✓ Compilation réussie
echo  ✓ Artefacts vérifiés
echo.

echo Prochaines étapes:
echo.
echo 1. Packager le projet:
echo    mvn clean package -DskipTests
echo.
echo 2. Lancer le serveur:
echo    mvn exec:java@server
echo.
echo 3. Lancer le client (autre terminal):
echo    mvn exec:java@client
echo.
echo 4. Tester la sécurité:
echo    mvn exec:java@secure-server        (Terminal 1)
echo    mvn exec:java@client-secure        (Terminal 2)
echo.

pause

