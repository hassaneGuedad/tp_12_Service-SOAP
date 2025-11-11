@echo off
REM Test de compilation simple
echo ===== Test de compilation =====
cd /d C:\Users\youbitech\Desktop\soap-cxf-service
mvn -v
echo.
echo Tentative de compilation...
mvn clean compile -DskipTests
pause

