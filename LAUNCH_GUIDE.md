# Guide de Lancement du Service SOAP

## 1. Compilation

Exécuter le script :
```
build.bat
```

Ou manuellement :
```
mvn clean compile
```

## 2. Lancer le Serveur

**Option 1 : Script batch**
```
start_server.bat
```

**Option 2 : Manuellement**
```
mvn exec:java -Dexec.mainClass="com.acme.cxf.Server"
```

Le serveur démarre à : `http://localhost:8080/services/hello`

## 3. Accéder au WSDL

Une fois le serveur lancé, ouvrir dans le navigateur :
```
http://localhost:8080/services/hello?wsdl
```

Vous verrez le XML du WSDL qui décrit le service SOAP.

## 4. Lancer le Client

**Dans une autre console**, exécuter le script :
```
start_client.bat
```

Ou manuellement :
```
mvn exec:java -Dexec.mainClass="com.acme.cxf.client.ClientDemo"
```

Le client effectuera des appels SOAP au serveur.

## Architecture

- **Server.java** : Serveur SOAP écoutant sur `http://localhost:8080/services/hello`
- **ClientDemo.java** : Client qui consomme le service via le WSDL
- **HelloService.java** : Interface du service Web
- **HelloServiceImpl.java** : Implémentation du service

## Notes

- Le serveur doit être lancé avant le client
- Le WSDL sera disponible automatiquement une fois le serveur démarré
- Le client utilise `Service.create()` pour charger le WSDL et créer un proxy

