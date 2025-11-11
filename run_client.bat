@echo off
REM Script pour lancer le client SOAP
cd /d C:\Users\youbitech\Desktop\soap-cxf-service

echo ===== Lancement du client SOAP =====
echo Assurez-vous que le serveur (Server.java) est démarré sur http://localhost:8080/services/hello
echo.
mvn exec:java -Dexec.mainClass="com.acme.cxf.client.ClientDemo"
pause

