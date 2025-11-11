# 📖 Guide Rapide - SOAP CXF Lab

## 🎯 Objectif
Comprendre et mettre en place une architecture SOAP complète avec :
- ✅ Service SOAP (code-first)
- ✅ WSDL automatique
- ✅ Sérialisation JAXB
- ✅ Client Java
- ✅ Sécurité WS-Security (UsernameToken)

---

## 🚀 Étapes à Suivre (ordre recommandé)

### Étape 1️⃣ : Compiler et explorer
```bash
cd soap-cxf-service
mvn clean package -DskipTests
```

### Étape 2️⃣ : Lancer le serveur (Terminal 1)
```bash
mvn exec:java@server
```
Attendre le message : `WSDL: http://localhost:8080/services/hello?wsdl`

### Étape 3️⃣ : Consulter le WSDL
Ouvrir dans le navigateur: **http://localhost:8080/services/hello?wsdl**

Observations:
- `<types>` contient la définition XSD de `Person`
- `<portType>` liste les opérations `SayHello` et `FindPerson`
- `<service>/<port>` pointe à `http://localhost:8080/services/hello`

### Étape 4️⃣ : Tester avec SoapUI (Terminal 2)
1. Ouvrir **SoapUI**
2. **File → New SOAP Project**
3. Entrer: `http://localhost:8080/services/hello?wsdl`
4. Cliquer **OK**
5. Parcourir l'arbre:
   - **HelloServiceSoap → SayHello**
   - Double-cliquer sur **Request 1**
   - Remplacer `?` par `"Alice"`
   - Cliquer le bouton ▶️ **Execute**
   - Voir la réponse: `<greeting>Bonjour, Alice</greeting>`

6. Tester **FindPerson**:
   - **HelloServiceSoap → FindPerson**
   - Remplacer `?` par `"P-001"`
   - Exécuter
   - Voir le Person sérialisé en XML

### Étape 5️⃣ : Lancer le client Java (Terminal 2)
```bash
mvn exec:java@client
```

Résultat attendu:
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

### Étape 6️⃣ : Lancer le serveur SÉCURISÉ (Terminal 3)
```bash
# Arrêter le premier serveur (Ctrl+C)
mvn exec:java@secure-server
```

Attendre: `WSDL (sécurisé): http://localhost:8080/services/hello-secure?wsdl`

### Étape 7️⃣ : Tester le service sécurisé (SoapUI)
1. **File → New SOAP Project**
2. Entrer: `http://localhost:8080/services/hello-secure?wsdl`
3. Cliquer sur **SayHello → Request 1**
4. **⚠️ D'abord, essayer SANS credentials** → voir une **Fault SOAP**
5. **Ajouter WS-Security:**
   - Menu **Outline** (gauche)
   - Clic droit sur **Request 1**
   - **Add WSS**
   - Onglet **Outgoing WS-Security Configuration**
   - **Username:** `student`
   - **Password:** `secret123`
   - **Password Type:** `Text` (ou `Digest` selon le config)
   - **OK**
6. Exécuter → doit réussir ✓

### Étape 8️⃣ : Lancer le client SÉCURISÉ (Terminal 2)
```bash
mvn exec:java@client-secure
```

Résultat attendu:
```
=== Client SOAP SÉCURISÉ - Service HelloService ===

--- Test 1: SayHello (avec credentials) ---
✓ Réponse: Bonjour, SecureClient

--- Test 2: FindPersonById (avec credentials) ---
✓ ID: P-888
✓ Nom: Ada Lovelace
✓ Âge: 36

✓ Tests réussis avec authentification !
```

---

## 📂 Fichiers Clés

| Fichier | Rôle |
|---------|------|
| `api/HelloService.java` | Interface SOAP (contrat) |
| `impl/HelloServiceImpl.java` | Implémentation métier |
| `model/Person.java` | POJO sérialisable JAXB |
| `Server.java` | Serveur non sécurisé |
| `SecureServer.java` | Serveur avec WS-Security |
| `client/ClientDemo.java` | Client basique |
| `client/ClientSecureDemo.java` | Client avec UsernameToken |
| `security/UTPasswordCallback.java` | Callback de validation |

---

## 🔍 Points d'Apprentissage

### 1. JAX-WS (Service SOAP)
```java
@WebService(targetNamespace = "http://api.cxf.acme.com/")
public interface HelloService {
    @WebMethod
    String sayHello(@WebParam(name = "name") String name);
}
```
→ Les annotations `@WebService`, `@WebMethod`, `@WebParam` déclarent le contrat SOAP.

### 2. JAXB (Sérialisation XML)
```java
@XmlRootElement(name = "Person")
public class Person {
    @XmlElement public String getName() { ... }
}
```
→ JAXB sérialise/désérialise automatiquement `Person ↔ XML`.

### 3. CXF (Publication)
```java
JaxWsServerFactoryBean factory = new JaxWsServerFactoryBean();
factory.setServiceClass(HelloServiceImpl.class);
factory.setAddress("http://localhost:8080/services/hello");
factory.create();
```
→ CXF expose l'endpoint HTTP et génère le WSDL.

### 4. WS-Security (Authentification)
```java
Map<String, Object> inProps = new HashMap<>();
inProps.put("action", "UsernameToken");
inProps.put("passwordCallbackRef", new UTPasswordCallback(...));
WSS4JInInterceptor wssIn = new WSS4JInInterceptor(inProps);
server.getEndpoint().getInInterceptors().add(wssIn);
```
→ `WSS4JInInterceptor` valide les `UsernameToken` dans le Header SOAP.

### 5. Client JAX-WS
```java
URL wsdl = new URL("http://localhost:8080/services/hello?wsdl");
QName qname = new QName("http://api.cxf.acme.com/", "HelloService");
Service svc = Service.create(wsdl, qname);
HelloService port = svc.getPort(HelloService.class);
String result = port.sayHello("Alice");  // Appel SOAP transparent
```
→ JAX-WS crée un proxy dynamique : les appels Java deviennent des messages SOAP.

---

## ❓ FAQ Rapide

**Q: Où est généré le WSDL?**
R: CXF le génère automatiquement à partir des annotations JAX-WS. Consultable à `/hello?wsdl`.

**Q: Pourquoi JAXB?**
R: JAXB sérialise les POJO Java en XML pour le Body SOAP (et inversement).

**Q: Comment fonctionne WS-Security?**
R: `WSS4JInInterceptor` intercepte les requêtes entrantes et valide le Header WS-Security avant de passer au service.

**Q: Port 8080 occupé?**
R: Changer le port dans `Server.java` et `SecureServer.java` à la ligne `factory.setAddress(...)`.

**Q: Comment voir les logs?**
R: Les logs sont configurés dans `simplelogger.properties`. Ajouter `org.apache.cxf.level=DEBUG`.

---

## 🎓 Progression

- [ ] Étape 1-3 : Comprendre le WSDL
- [ ] Étape 4 : Tester avec SoapUI
- [ ] Étape 5 : Lancer le client Java
- [ ] Étape 6-8 : Intégrer la sécurité WS-Security
- [ ] Bonus : Ajouter signature/chiffrement SOAP

---

## 📚 Pour Aller Plus Loin

1. **WS-Policy** : Déclarer les policies de sécurité au niveau WSDL
2. **mTLS** : Ajouter certificats clients
3. **SAML** : Remplacer UsernameToken par SAML Token
4. **Monitoring** : Logs + metrics
5. **Spring Boot** : `cxf-spring-boot-starter-jaxws`

---

**Bon lab! 🚀**

