@echo off
REM Lancer le client SOAP (ClientDemo.java)
echo ===== Lancement du client SOAP =====
cd /d C:\Users\youbitech\Desktop\soap-cxf-service
mvn clean compile exec:java -Dexec.mainClass="com.acme.cxf.client.ClientDemo"
pause

