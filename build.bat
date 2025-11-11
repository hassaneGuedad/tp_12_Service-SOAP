@echo off
REM Compilation du projet Maven
echo ===== Compilation du projet =====
mvn clean compile
if %ERRORLEVEL% NEQ 0 (
    echo ERREUR: La compilation a échoué
    pause
    exit /b 1
)
echo ✓ Compilation réussie
pause

