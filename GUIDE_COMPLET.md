# Guide Complet - Service SOAP avec CXF

## ✅ Corrections Effectuées

1. **pom.xml simplifié** : CXF fournit tout (JAX-WS, JAXB, annotations)
2. **Person.java corrigé** : `jakarta.xml.bind` → `javax.xml.bind`
3. **Scripts batch créés** pour faciliter le lancement

---

## 🚀 Démarrage Rapide

### Étape 1 : Compiler le Projet

Exécuter :
```
compile.bat
```

Ou manuellement :
```
mvn clean compile -U
```

**Résultat attendu** : `BUILD SUCCESS`

---

### Étape 2 : Lancer le Serveur SOAP

Une fois compilé, exécuter :
```
run_server.bat
```

Ou manuellement :
```
mvn exec:java -Dexec.mainClass="com.acme.cxf.Server"
```

**Résultat** :
- Le serveur démarre sur `http://localhost:8080/services/hello`
- Message affiché : `WSDL: http://localhost:8080/services/hello?wsdl`
- Le serveur tourne en arrière-plan

---

### Étape 3 : Accéder au WSDL

Ouvrir un navigateur et accéder à :
```
http://localhost:8080/services/hello?wsdl
```

Vous verrez le XML WSDL qui décrit le service SOAP.

---

### Étape 4 : Lancer le Client SOAP

Dans une **autre console** (le serveur reste actif), exécuter :
```
run_client.bat
```

Ou manuellement :
```
mvn exec:java -Dexec.mainClass="com.acme.cxf.client.ClientDemo"
```

**Résultat attendu** :
```
=== Client SOAP - Service HelloService ===

--- Test 1: SayHello ---
Réponse: Bonjour, ClientJava

--- Test 2: FindPersonById ---
ID: P-777
Nom: Ada Lovelace
Âge: 36

✓ Tests réussis !
```

---

## 📋 Fichiers Clés

- **Server.java** : Démarre le serveur SOAP
- **ClientDemo.java** : Client qui consomme le service
- **HelloService.java** : Interface du service Web (annotations @WebService)
- **HelloServiceImpl.java** : Implémentation du service
- **Person.java** : Classe de modèle (annotations @XmlRootElement, @XmlElement)

---

## 🔧 Architecture

```
Serveur SOAP (CXF)
  ├── Écoute : http://localhost:8080/services/hello
  ├── WSDL : http://localhost:8080/services/hello?wsdl
  └── Service HelloService
      ├── sayHello(String name) → String
      └── findPersonById(String id) → Person

Client SOAP
  ├── Charge le WSDL
  ├── Crée un proxy du service
  └── Appelle les méthodes distantes
```

---

## ⚙️ Dépendances

Le `pom.xml` utilise :
- **CXF 3.5.6** : Framework SOAP/Web Services
  - Inclut JAX-WS (javax.xml.ws.*)
  - Inclut JAX-WS annotations (javax.jws.*)
  - Inclut JAXB (javax.xml.bind.*)
- **SLF4J** : Logging

---

## ❌ Dépannage

**Erreur : Port 8080 déjà utilisé**
```
Lancer le serveur sur un autre port en modifiant Server.java :
String address = "http://localhost:8081/services/hello";
```

**Erreur : Service introuvable lors du client**
```
Assurez-vous que le serveur est lancé AVANT le client.
Le client attend : http://localhost:8080/services/hello?wsdl
```

---

## 📝 Notes

- CXF crée automatiquement le WSDL à partir des annotations @WebService
- Les imports utilisent `javax.*` (fournis par CXF), pas `jakarta.*`
- Le serveur tourne en boucle infinie (arrêter avec Ctrl+C)
- Le client effectue ses appels puis se termine

