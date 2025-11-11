@echo off
REM Compilation avec mise à jour des dépendances
cd /d C:\Users\youbitech\Desktop\soap-cxf-service
echo ===== Compilation Maven =====
mvn clean compile -U
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ===== COMPILATION REUSSIE =====
    echo.
    pause
) else (
    echo.
    echo ===== COMPILATION ECHOUEE =====
    echo.
    pause
)

