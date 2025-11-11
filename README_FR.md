# 🇫🇷 Résumé du Lab SOAP CXF (Français)

Bienvenue dans le **lab complet de SOAP avec Apache CXF** en français!

---

## 📋 Qu'est-ce que ce lab?

Un projet **Maven complet** qui vous enseigne :

- ✅ Comment créer un **service SOAP** en Java (approche code-first)
- ✅ Comment générer un **contrat WSDL** automatiquement
- ✅ Comment sérialiser des objets Java en **XML** (JAXB)
- ✅ Comment tester avec **SoapUI**
- ✅ Comment créer un **client SOAP** en Java
- ✅ Comment ajouter la **sécurité WS-Security** (UsernameToken)
- ✅ Comment mettre en conteneur avec **Docker**

---

## 🚀 Démarrage Rapide (5 min)

### 1. Compiler
```bash
cd soap-cxf-service
mvn clean package -DskipTests
```

### 2. Lancer le serveur (Terminal 1)
```bash
mvn exec:java@server
```

Vous devriez voir:
```
WSDL: http://localhost:8080/services/hello?wsdl
```

### 3. Ouvrir le WSDL dans le navigateur
```
http://localhost:8080/services/hello?wsdl
```

### 4. Lancer le client (Terminal 2)
```bash
mvn exec:java@client
```

Résultat:
```
Bonjour, ClientJava
Ada Lovelace (36 ans)
```

**Voilà! Votre premier service SOAP fonctionne!** ✅

---

## 📚 Documentation (Où Lire Quoi?)

| Document | Pour Qui? | Durée |
|----------|-----------|-------|
| **[INDEX.md](INDEX.md)** | Tout le monde | 5 min |
| **[QUICKSTART.md](QUICKSTART.md)** | Débutants | 30 min |
| **[README.md](README.md)** | Apprentissage complet | 2 h |
| **[WSDL.md](WSDL.md)** | Comprendre le contrat | 1 h |
| **[SECURITY.md](SECURITY.md)** | Ajouter la sécurité | 1 h |
| **[CHEATSHEET.md](CHEATSHEET.md)** | Référence rapide | 5 min |
| **[DOCKER.md](DOCKER.md)** | Containeriser | 30 min |

---

## 🎯 Architecture du Projet

```
soap-cxf-service/
├── src/main/java/com/acme/cxf/
│   ├── api/
│   │   └── HelloService.java              ← Interface du service
│   ├── impl/
│   │   └── HelloServiceImpl.java           ← Implémentation
│   ├── model/
│   │   └── Person.java                    ← Objet Java sérialisable
│   ├── security/
│   │   └── UTPasswordCallback.java        ← Authentification
│   ├── client/
│   │   ├── ClientDemo.java                ← Client basique
│   │   └── ClientSecureDemo.java          ← Client sécurisé
│   ├── Server.java                        ← Serveur public
│   └── SecureServer.java                  ← Serveur sécurisé
├── src/test/java/
│   └── HelloServiceIT.java                ← Tests
└── pom.xml                                ← Configuration Maven
```

---

## 💡 Concepts Clés

### 1. JAX-WS (Interface SOAP)
```java
@WebService
public interface HelloService {
    @WebMethod
    String sayHello(@WebParam(name = "name") String name);
}
```
Transforme votre interface Java en opération SOAP.

### 2. JAXB (Sérialisation XML)
```java
@XmlRootElement
public class Person {
    @XmlElement public String name;
    @XmlElement public int age;
}
```
Sérialise automatiquement Person ↔ XML.

### 3. CXF (Publication du Service)
```java
JaxWsServerFactoryBean factory = new JaxWsServerFactoryBean();
factory.setServiceClass(HelloServiceImpl.class);
factory.setAddress("http://localhost:8080/services/hello");
factory.create();
```
Expose votre service sur HTTP.

### 4. WSDL (Contrat)
```
http://localhost:8080/services/hello?wsdl
```
Document XML décrivant le service (auto-généré par CXF).

### 5. WS-Security (Authentification)
```java
inProps.put("action", "UsernameToken");
inProps.put("passwordCallbackRef", new UTPasswordCallback(...));
WSS4JInInterceptor wssIn = new WSS4JInInterceptor(inProps);
```
Valide les credentials dans le message SOAP.

---

## 🔐 Sécurité: Mode Simple

### Endpoint Non-Sécurisé
```bash
mvn exec:java@server
# http://localhost:8080/services/hello?wsdl
# Accessible à tous
```

### Endpoint Sécurisé (avec UsernameToken)
```bash
mvn exec:java@secure-server
# http://localhost:8080/services/hello-secure?wsdl
# Credentials: student / secret123
```

### Tester avec le Client Sécurisé
```bash
mvn exec:java@client-secure
# Ajoute automatiquement les credentials
```

---

## 🧪 Tester avec SoapUI (Interface Graphique)

### Étapes:
1. Ouvrir **SoapUI**
2. **File → New SOAP Project**
3. Entrer: `http://localhost:8080/services/hello?wsdl`
4. Cliquer **OK**
5. Parcourir l'arborescence et tester les opérations
6. Pour le service sécurisé:
   - Clic droit sur la requête
   - **Add WSS**
   - Entrer `student / secret123`

**Avantage**: Interface graphique, aucun code requis.

---

## ✅ Fonctionnalités Implémentées

| Feature | Status | Où? |
|---------|--------|-----|
| Service SOAP (JAX-WS) | ✅ | `api/HelloService.java` |
| Sérialisation JAXB | ✅ | `model/Person.java` |
| Génération WSDL auto | ✅ | CXF (automatique) |
| Serveur HTTP embarqué | ✅ | `Server.java` |
| Client SOAP | ✅ | `client/ClientDemo.java` |
| WS-Security (UsernameToken) | ✅ | `SecureServer.java` |
| Tests JUnit | ✅ | `HelloServiceIT.java` |
| Docker | ✅ | `Dockerfile` |
| Documentation | ✅ | `*.md` |

---

## 📊 Flux d'un Appel SOAP (Simple)

```
Client                              Serveur
  │                                   │
  ├─ Lit WSDL ──────────────────────>│ (génération auto CXF)
  │                                   │
  ├─ Crée message SOAP               │
  │                                   │
  ├─ Envoie requête HTTP ───────────>│
  │                                   │
  │                          Reçoit + traite
  │                                   │
  │<────── Réponse SOAP ──────────────┤
  │                                   │
  └─ Parse XML → POJO                │
```

---

## 🎓 Parcours Recommandé

### Pour un Débutant (Nouveau avec SOAP)
1. Lire [QUICKSTART.md](QUICKSTART.md) (30 min)
2. Lancer serveur + client (30 min)
3. Tester avec SoapUI (30 min)
4. Lire [README.md](README.md) (1 h)
5. Lire [WSDL.md](WSDL.md) (1 h)

**Total: 4 heures** pour maîtriser les bases.

### Pour un Développeur Java Expérimenté
1. Consulter [CHEATSHEET.md](CHEATSHEET.md) (10 min)
2. Explorer le code source (30 min)
3. Lancer et tester (30 min)
4. Ajouter vos propres opérations (1 h)

**Total: 2 heures** pour être productif.

### Pour un Architecte
1. Lire [README.md](README.md) - Architecture (30 min)
2. Lire [SECURITY.md](SECURITY.md) - Sécurité (1 h)
3. Lire [DOCKER.md](DOCKER.md) - Déploiement (30 min)

**Total: 2 heures** pour comprendre la pile complète.

---

## 🛠️ Commandes Principales

```bash
# Compiler sans tests
mvn clean package -DskipTests

# Serveur public
mvn exec:java@server

# Serveur sécurisé
mvn exec:java@secure-server

# Client public
mvn exec:java@client

# Client sécurisé
mvn exec:java@client-secure

# Exécuter tests JUnit
mvn test

# Voir l'arborescence du projet
tree /a /d    # Windows
tree           # Linux/Mac

# Lancer le menu interactif
run.bat        # Windows
bash run.sh    # Linux/Mac
```

---

## 🐳 Déployer avec Docker

```bash
# Construire l'image
docker build -t soap-cxf-service:latest .

# Lancer le conteneur
docker run -p 8080:8080 soap-cxf-service:latest

# Le service est accessible à http://localhost:8080/services/hello?wsdl
```

---

## ❓ FAQ Rapide

**Q: Pourquoi SOAP?**
R: Sécurité, standardisation, services d'entreprise. REST c'est plus simple pour APIs, SOAP c'est plus robuste pour services.

**Q: Comment ajouter une nouvelle opération?**
R: Ajouter une méthode dans `HelloService.java`, l'implémenter dans `HelloServiceImpl.java`. CXF génère le WSDL automatiquement.

**Q: WSDL comment ça marche?**
R: Lire [WSDL.md](WSDL.md) - XML qui décrit les opérations, types, endpoint.

**Q: Comment ajouter la sécurité?**
R: Lire [SECURITY.md](SECURITY.md) - Ajouter `WSS4JInInterceptor` au serveur.

**Q: Comment tester?**
R: Deux options:
   1. SoapUI (graphique) - Importer WSDL
   2. Client Java - `mvn exec:java@client`

**Q: Port 8080 occupé?**
R: Changer dans `Server.java` et `SecureServer.java` ligne `factory.setAddress(...)`.

---

## 🎉 Conclusion

Vous avez maintenant un **lab complet et prêt pour la production** qui couvre :

✅ Les bases de SOAP  
✅ La création d'un service real-world  
✅ La sécurité  
✅ Le déploiement  
✅ Les tests  

**Prochaines étapes?**

1. **Étendre** le service (ajouter vos propres opérations)
2. **Sécuriser** avec PasswordDigest + HTTPS
3. **Déployer** avec Docker/Kubernetes
4. **Monitorer** en production

---

## 📞 Besoin d'Aide?

1. 📖 Consulter la documentation appropriée (voir [INDEX.md](INDEX.md))
2. 🔍 Chercher dans le code source (`src/main/java/`)
3. 🧪 Tester avec SoapUI
4. ⚙️ Vérifier les logs Maven

---

## 📝 Notes Importantes

- ⚠️ Utilise **CXF 4.0.3** avec **Jakarta** (pas javax)
- ⚠️ Nécessite **Java 17+** et **Maven 3.8+**
- ⚠️ Tous les imports sont `jakarta.*`, pas `javax.*`
- ✅ Le WSDL est généré automatiquement (pas à maintenir manuellement)

---

**Bienvenue dans le monde de SOAP! 🚀**

Fichier créé le 2025-01-15

*Pour commencer, ouvrez [QUICKSTART.md](QUICKSTART.md)*

