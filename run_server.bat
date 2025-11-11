@echo off
REM Script complet : compile + lance le serveur
cd /d C:\Users\youbitech\Desktop\soap-cxf-service

echo ===== ETAPE 1: Compilation =====
mvn clean compile -U
if %ERRORLEVEL% NEQ 0 (
    echo ERREUR: La compilation a échoué
    pause
    exit /b 1
)

echo.
echo ===== ETAPE 2: Lancement du serveur SOAP =====
echo Le serveur va démarrer sur http://localhost:8080/services/hello
echo.
mvn exec:java -Dexec.mainClass="com.acme.cxf.Server"

