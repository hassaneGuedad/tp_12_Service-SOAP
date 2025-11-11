@echo off
REM Script de démarrage pour le lab SOAP CXF
REM Permet de lancer serveur, client, SoapUI facilement sur Windows

setlocal enabledelayedexpansion

echo.
echo ╔══════════════════════════════════════════════════════╗
echo ║     SOAP CXF Service - Menu de Démarrage            ║
echo ╚══════════════════════════════════════════════════════╝
echo.
echo Choisir une option:
echo.
echo [1] Compiler le projet
echo [2] Lancer le serveur (http://localhost:8080/services/hello)
echo [3] Lancer le serveur sécurisé (http://localhost:8080/services/hello-secure)
echo [4] Lancer le client Java
echo [5] Lancer le client Java sécurisé
echo [6] Lancer les tests JUnit
echo [7] Ouvrir le WSDL dans le navigateur
echo [8] Tout compiler et lancer le serveur
echo [9] Quitter
echo.

set /p choice="Entrer votre choix (1-9): "

if "%choice%"=="1" goto compile
if "%choice%"=="2" goto server
if "%choice%"=="3" goto secure_server
if "%choice%"=="4" goto client
if "%choice%"=="5" goto client_secure
if "%choice%"=="6" goto tests
if "%choice%"=="7" goto open_wsdl
if "%choice%"=="8" goto compile_and_server
if "%choice%"=="9" goto end

echo Choix invalide!
goto menu

:compile
echo.
echo === Compilation du projet ===
echo.
call mvn clean package -DskipTests
echo.
pause
goto menu

:server
echo.
echo === Lancement du serveur non sécurisé ===
echo.
echo WSDL: http://localhost:8080/services/hello?wsdl
echo.
echo Appuyez sur Ctrl+C pour arrêter le serveur.
echo.
call mvn exec:java@server
goto menu

:secure_server
echo.
echo === Lancement du serveur sécurisé ===
echo.
echo WSDL: http://localhost:8080/services/hello-secure?wsdl
echo Credentials: student / secret123
echo.
echo Appuyez sur Ctrl+C pour arrêter le serveur.
echo.
call mvn exec:java@secure-server
goto menu

:client
echo.
echo === Lancement du client Java (non sécurisé) ===
echo.
echo Assurez-vous que le serveur est lancé (option 2)
echo.
call mvn exec:java@client
echo.
pause
goto menu

:client_secure
echo.
echo === Lancement du client Java (sécurisé) ===
echo.
echo Assurez-vous que le serveur sécurisé est lancé (option 3)
echo.
call mvn exec:java@client-secure
echo.
pause
goto menu

:tests
echo.
echo === Exécution des tests JUnit ===
echo.
echo Assurez-vous que le serveur est lancé (option 2)
echo.
call mvn test
echo.
pause
goto menu

:open_wsdl
echo.
echo === Ouverture du WSDL dans le navigateur ===
echo.
start http://localhost:8080/services/hello?wsdl
echo.
echo Le WSDL devrait s'ouvrir dans votre navigateur par défaut.
echo Si ce n'est pas le cas, copiez l'URL: http://localhost:8080/services/hello?wsdl
echo.
pause
goto menu

:compile_and_server
echo.
echo === Compilation et lancement du serveur ===
echo.
call mvn clean package -DskipTests
if errorlevel 1 (
    echo.
    echo Erreur lors de la compilation!
    echo.
    pause
    goto menu
)
echo.
echo === Serveur lancé ===
echo.
echo WSDL: http://localhost:8080/services/hello?wsdl
echo.
echo Appuyez sur Ctrl+C pour arrêter le serveur.
echo.
call mvn exec:java@server
goto menu

:end
echo.
echo Au revoir!
echo.
pause
exit /b 0

