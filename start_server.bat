@echo off
REM Lancer le serveur SOAP (Server.java)
echo ===== Lancement du serveur SOAP =====
cd /d C:\Users\youbitech\Desktop\soap-cxf-service
mvn clean compile exec:java -Dexec.mainClass="com.acme.cxf.Server"
pause

