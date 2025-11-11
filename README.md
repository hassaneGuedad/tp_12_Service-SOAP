# Projet SOAP CXF - Lab Complet

Ce projet illustre la création d'un **service SOAP** avec **Apache CXF**, suivant le chemin :
**Code-First → WSDL → Test → Sécurité**

## 📋 Architecture du Projet

```
soap-cxf-service/
├── pom.xml                              # Config Maven (CXF 4.0.3, JAXB, WSS4J)
├── README.md                            # Ce fichier
└── src/main/java/com/acme/cxf/
    ├── api/
    │   └── HelloService.java            # Interface de service (@WebService)
    ├── impl/
    │   └── HelloServiceImpl.java         # Implémentation
    ├── model/
    │   └── Person.java                  # POJO sérialisable (@XmlRootElement, @XmlElement)
    ├── security/
    │   └── UTPasswordCallback.java       # Callback WS-Security
    ├── client/
    │   └── ClientDemo.java              # Client Java minimal
    ├── Server.java                      # Serveur SOAP non sécurisé
    ├── SecureServer.java                # Serveur SOAP sécurisé
    └── example/
        └── Main.java                    # Point d'entrée pédagogique
```

## 🔧 Pré-requis

- **Java 17** (ou 11+)
- **Maven 3.8+**
- **IDE Java** (IntelliJ, Eclipse, VS Code)
- **Port 8080 libre**
- **(Optionnel) SoapUI** pour tester graphiquement

## 🚀 Démarrage Rapide

### 1️⃣ Compiler le projet

```bash
cd soap-cxf-service
mvn clean package -DskipTests
```

### 2️⃣ Lancer le serveur NON sécurisé

```bash
mvn exec:java@server
```

**Résultat attendu:**
```
WSDL: http://localhost:8080/services/hello?wsdl
```

Accédez au WSDL : http://localhost:8080/services/hello?wsdl

### 3️⃣ Lancer le client (dans un autre terminal)

```bash
mvn exec:java@client
```

**Résultat attendu:**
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

### 4️⃣ Lancer le serveur SÉCURISÉ

```bash
mvn exec:java@secure-server
```

**Résultat attendu:**
```
===============================================
Serveur SOAP sécurisé lancé
WSDL (sécurisé): http://localhost:8080/services/hello-secure?wsdl
Credentials: student / secret123
===============================================
```

## 🔐 Tester avec SoapUI

### Service non sécurisé

1. Ouvrir **SoapUI**
2. **File → New SOAP Project**
3. Entrer l'URL: `http://localhost:8080/services/hello?wsdl`
4. Parcourir les opérations:
   - **SayHello**: passer un nom → reçoit "Bonjour, [nom]"
   - **FindPerson**: passer un ID → reçoit un objet Person sérialisé en XML

### Service sécurisé

1. **File → New SOAP Project**
2. Entrer l'URL: `http://localhost:8080/services/hello-secure?wsdl`
3. Configurer **WS-Security**:
   - **Outline → (clic droit sur request) → Add WSS**
   - **Type: UsernameToken**
   - **Username: student**
   - **Password: secret123**
   - **Password Type: Text**
4. Exécuter → doit réussir
5. Sans credentials → doit recevoir une **Fault SOAP**

## 📚 Composants Clés

### 1. **Interface de Service (JAX-WS)**
Fichier: `api/HelloService.java`

```java
@WebService(targetNamespace = "http://api.cxf.acme.com/")
public interface HelloService {
    @WebMethod(operationName = "SayHello")
    String sayHello(@WebParam(name = "name") String name);
    
    @WebMethod(operationName = "FindPerson")
    Person findPersonById(@WebParam(name = "id") String id);
}
```

**Rôle**: Définit le contrat SOAP. CXF génère automatiquement le WSDL à partir de ceci.

### 2. **Implémentation du Service**
Fichier: `impl/HelloServiceImpl.java`

```java
@WebService(
    serviceName = "HelloService",
    portName = "HelloServicePort",
    endpointInterface = "com.acme.cxf.api.HelloService",
    targetNamespace = "http://api.cxf.acme.com/"
)
public class HelloServiceImpl implements HelloService { ... }
```

**Rôle**: Implémente la logique métier.

### 3. **Modèle JAXB**
Fichier: `model/Person.java`

```java
@XmlRootElement(name = "Person")
public class Person {
    @XmlElement public String getId() { ... }
    @XmlElement public String getName() { ... }
    @XmlElement public int getAge() { ... }
}
```

**Rôle**: JAXB sérialise/désérialise automatiquement `Person` ↔ XML dans le SOAP Body.

### 4. **Serveur CXF**
Fichier: `Server.java`

```java
JaxWsServerFactoryBean factory = new JaxWsServerFactoryBean();
factory.setServiceClass(HelloServiceImpl.class);
factory.setAddress("http://localhost:8080/services/hello");
factory.create();
```

**Rôle**: Publie l'endpoint HTTP et expose le WSDL.

### 5. **Sécurité (WS-Security)**
Fichier: `security/UTPasswordCallback.java` + `SecureServer.java`

```java
Map<String, Object> inProps = new HashMap<>();
inProps.put("action", "UsernameToken");
inProps.put("passwordCallbackRef", new UTPasswordCallback(
    Map.of("student", "secret123")
));
WSS4JInInterceptor wssIn = new WSS4JInInterceptor(inProps);
server.getEndpoint().getInInterceptors().add(wssIn);
```

**Rôle**: Valide les UsernameToken dans le Header WS-Security du SOAP Envelope.

### 6. **Client Java**
Fichier: `client/ClientDemo.java`

```java
URL wsdl = new URL("http://localhost:8080/services/hello?wsdl");
QName qname = new QName("http://api.cxf.acme.com/", "HelloService");
Service svc = Service.create(wsdl, qname);
HelloService port = svc.getPort(HelloService.class);
String result = port.sayHello("ClientJava");  // Appel SOAP transparente
```

**Rôle**: Consomme le service via l'API JAX-WS standard.

## 🔄 Flux d'un Appel SOAP (Étape par Étape)

1. **Client → Découverte**: Récupère le WSDL à `/hello?wsdl`
2. **Client → Sérialisation**: Transforme les paramètres Java en SOAP XML
3. **Réseau**: Envoie la requête SOAP via HTTP(S)
4. **Serveur → Transport**: CXF reçoit sur le listener HTTP
5. **Serveur → WS-Security**: `WSS4JInInterceptor` valide le Header WS-Security
   - Si `UsernameToken` invalide → **Fault SOAP**
   - Si valide → continue
6. **Serveur → JAX-WS**: Route vers `HelloServiceImpl.sayHello(...)`
7. **Serveur → JAXB**: Désérialise les paramètres XML en POJO
8. **Serveur → Métier**: Exécute la logique
9. **Serveur → JAXB**: Sérialise la réponse en XML
10. **Serveur → WS-Security**: Signe/chiffre si nécessaire (OUT)
11. **Réseau**: Envoie la réponse SOAP
12. **Client → Désérialisation**: Transforme la réponse XML en POJO Java

## 📝 Exemple d'Échange SOAP

**Requête (XML):**
```xml
<?xml version="1.0" encoding="UTF-8"?>
<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
  <soap:Header>
    <!-- WS-Security (si endpoint sécurisé) -->
    <wsse:Security xmlns:wsse="...">
      <wsse:UsernameToken>
        <wsse:Username>student</wsse:Username>
        <wsse:Password>secret123</wsse:Password>
      </wsse:UsernameToken>
    </wsse:Security>
  </soap:Header>
  <soap:Body>
    <ns:SayHello xmlns:ns="http://api.cxf.acme.com/">
      <name>Alice</name>
    </ns:SayHello>
  </soap:Body>
</soap:Envelope>
```

**Réponse (XML):**
```xml
<?xml version="1.0" encoding="UTF-8"?>
<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
  <soap:Body>
    <ns:SayHelloResponse xmlns:ns="http://api.cxf.acme.com/">
      <greeting>Bonjour, Alice</greeting>
    </ns:SayHelloResponse>
  </soap:Body>
</soap:Envelope>
```

## 🔍 Comprendre le WSDL

Accédez à http://localhost:8080/services/hello?wsdl pour voir :

- **`<types>`**: Définitions XSD (ex: structure Person)
- **`<messages>`**: Structures d'entrée/sortie (SayHelloRequest, SayHelloResponse)
- **`<portType>`**: Interface logique (opérations SOAP)
- **`<binding>`**: Protocole SOAP/HTTP
- **`<service>/<port>`**: Endpoint réel (URL + adresse)

## ✅ Checklist de Validation

- [ ] WSDL accessible (`?wsdl`)
- [ ] SayHello fonctionne (SoapUI ou client Java)
- [ ] FindPerson retourne un Person sérialisé
- [ ] Endpoint sécurisé refuse sans credentials
- [ ] Endpoint sécurisé accepte `student / secret123`
- [ ] Code organisé (packages api, impl, model, security)

## 🚀 Extensions Possibles

1. **PasswordDigest + HTTPS**
   - Remplacer `PasswordText` par `PasswordDigest`
   - Configurer Jetty avec SSL/TLS

2. **Signature + Chiffrement**
   - Ajouter des keystore/truststore
   - Configurer `SignatureKeyIdentifier`, `EncryptionKeyIdentifier`

3. **WS-Policy au niveau WSDL**
   - Déclarer les policies de sécurité dans le WSDL
   - Les clients lisent automatiquement les exigences

4. **Spring Boot**
   - `cxf-spring-boot-starter-jaxws`
   - Publier via `EndpointImpl`
   - Config WS-Security dans `application.properties`

5. **Tests d'Intégration**
   - Tests JUnit avec CXF TestServer
   - Pipeline CI (Jenkins, GitHub Actions)

6. **Monitoring & Logs**
   - Activer logs CXF (DEBUG: `org.apache.cxf`)
   - Suivre les interceptors (IN/OUT)

## 📖 Références

- [Apache CXF Documentation](https://cxf.apache.org/)
- [JAX-WS Spec](https://projects.eclipse.org/projects/ee4j.jaxws)
- [JAXB Guide](https://eclipse-ee4j.github.io/jaxb-ri/)
- [WSS4J Documentation](https://ws.apache.org/wss4j/)
- [WSDL 1.1 Spec](https://www.w3.org/TR/wsdl)

## 🆘 Dépannage

### "Port 8080 already in use"
```bash
# Trouver le PID utilisant le port
netstat -ano | findstr :8080
# Tuer le processus
taskkill /PID <PID> /F
```

### "Classes jakarta.* introuvables"
→ Vérifier que `pom.xml` utilise **CXF 4.x** (pas 3.x)

### "WSDL introuvable"
→ Vérifier l'URL exacte: `http://localhost:8080/services/hello?wsdl`

### "UsernameToken rejeté"
→ Vérifier:
- Username/password corrects
- `passwordType` = "PasswordText" ou "PasswordDigest"
- Callback contient le bon utilisateur

---

**Créé pour le lab CXF SOAP** 🎓

