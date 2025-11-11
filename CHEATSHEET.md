# 📌 SOAP CXF Cheat Sheet

## Commandes Maven

```bash
# Compiler
mvn clean package -DskipTests

# Lancer serveur non sécurisé
mvn exec:java@server

# Lancer serveur sécurisé
mvn exec:java@secure-server

# Lancer client
mvn exec:java@client

# Lancer client sécurisé
mvn exec:java@client-secure

# Tests JUnit
mvn test

# Supprimer les artefacts
mvn clean

# Voir les dépendances
mvn dependency:tree
```

---

## URLs Clés

| Ressource | URL |
|-----------|-----|
| WSDL (non sécurisé) | http://localhost:8080/services/hello?wsdl |
| WSDL (sécurisé) | http://localhost:8080/services/hello-secure?wsdl |
| Endpoint (non sécurisé) | http://localhost:8080/services/hello |
| Endpoint (sécurisé) | http://localhost:8080/services/hello-secure |

---

## Annotations JAX-WS (Interface)

```java
@WebService(
    targetNamespace = "http://api.cxf.acme.com/"
)
public interface HelloService {
    
    @WebMethod(operationName = "SayHello")
    @WebResult(name = "greeting")
    String sayHello(@WebParam(name = "name") String name);
    
    @WebMethod(operationName = "FindPerson")
    @WebResult(name = "person")
    Person findPersonById(@WebParam(name = "id") String id);
}
```

---

## Annotations JAX-WS (Implémentation)

```java
@WebService(
    serviceName = "HelloService",
    portName = "HelloServicePort",
    endpointInterface = "com.acme.cxf.api.HelloService",
    targetNamespace = "http://api.cxf.acme.com/"
)
public class HelloServiceImpl implements HelloService {
    
    @Override
    public String sayHello(String name) {
        return "Bonjour, " + (name == null ? "inconnu" : name);
    }
    
    @Override
    public Person findPersonById(String id) {
        return new Person(id, "Ada Lovelace", 36);
    }
}
```

---

## Annotations JAXB (POJO)

```java
@XmlRootElement(name = "Person")
public class Person {
    private String id;
    private String name;
    private int age;
    
    public Person() {}  // Requis par JAXB
    
    public Person(String id, String name, int age) {
        this.id = id;
        this.name = name;
        this.age = age;
    }
    
    @XmlElement
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    
    @XmlElement
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    @XmlElement
    public int getAge() { return age; }
    public void setAge(int age) { this.age = age; }
}
```

---

## Publication du Service (CXF)

```java
public class Server {
    public static void main(String[] args) {
        String address = "http://localhost:8080/services/hello";
        JaxWsServerFactoryBean factory = new JaxWsServerFactoryBean();
        factory.setServiceClass(HelloServiceImpl.class);
        factory.setAddress(address);
        factory.create();
        System.out.println("WSDL: " + address + "?wsdl");
    }
}
```

---

## Publication Sécurisée (WS-Security)

```java
public class SecureServer {
    public static void main(String[] args) {
        // Config WS-Security
        Map<String, Object> inProps = new HashMap<>();
        inProps.put("action", "UsernameToken");
        inProps.put("passwordType", "PasswordText");
        inProps.put("passwordCallbackRef", 
            new UTPasswordCallback(Map.of("student", "secret123")));
        
        // Créer l'intercepteur
        WSS4JInInterceptor wssIn = new WSS4JInInterceptor(inProps);
        
        // Créer et configurer le serveur
        JaxWsServerFactoryBean factory = new JaxWsServerFactoryBean();
        factory.setServiceClass(HelloServiceImpl.class);
        factory.setAddress("http://localhost:8080/services/hello-secure");
        
        Server server = factory.create();
        server.getEndpoint().getInInterceptors().add(wssIn);
    }
}
```

---

## Callback WS-Security

```java
public class UTPasswordCallback implements CallbackHandler {
    private final Map<String, String> users;
    
    public UTPasswordCallback(Map<String, String> users) {
        this.users = users;
    }
    
    @Override
    public void handle(Callback[] callbacks) throws IOException {
        for (Callback cb : callbacks) {
            if (cb instanceof WSPasswordCallback pc) {
                String pass = users.get(pc.getIdentifier());
                if (pass != null) {
                    pc.setPassword(pass);
                }
            }
        }
    }
}
```

---

## Client JAX-WS (Non Sécurisé)

```java
public class ClientDemo {
    public static void main(String[] args) throws Exception {
        URL wsdl = new URL("http://localhost:8080/services/hello?wsdl");
        QName qname = new QName("http://api.cxf.acme.com/", "HelloService");
        Service svc = Service.create(wsdl, qname);
        
        HelloService port = svc.getPort(HelloService.class);
        
        String result = port.sayHello("Alice");
        System.out.println(result);
        
        Person person = port.findPersonById("P-001");
        System.out.println(person.getName());
    }
}
```

---

## Client JAX-WS (Sécurisé)

```java
public class ClientSecureDemo {
    public static void main(String[] args) throws Exception {
        URL wsdl = new URL("http://localhost:8080/services/hello-secure?wsdl");
        QName qname = new QName("http://api.cxf.acme.com/", "HelloService");
        Service svc = Service.create(wsdl, qname);
        
        HelloService port = svc.getPort(HelloService.class);
        
        // Ajouter WS-Security
        Client client = ClientProxy.getClient(port);
        Map<String, Object> outProps = new HashMap<>();
        outProps.put("action", "UsernameToken");
        outProps.put("user", "student");
        outProps.put("passwordType", WSS4JConstants.PASSWORD_TEXT);
        outProps.put("passwordCallbackRef", 
            new ClientPasswordCallback("student", "secret123"));
        
        WSS4JOutInterceptor wssOut = new WSS4JOutInterceptor(outProps);
        client.getOutInterceptors().add(wssOut);
        
        // Appel secure
        String result = port.sayHello("Alice");
        System.out.println(result);
    }
}
```

---

## Test JUnit

```java
class HelloServiceIT {
    private static HelloService port;
    
    @BeforeAll
    static void setup() throws Exception {
        URL wsdl = new URL("http://localhost:8080/services/hello?wsdl");
        QName qname = new QName("http://api.cxf.acme.com/", "HelloService");
        Service svc = Service.create(wsdl, qname);
        port = svc.getPort(HelloService.class);
    }
    
    @Test
    void testSayHello() {
        String result = port.sayHello("Alice");
        assertEquals("Bonjour, Alice", result);
    }
    
    @Test
    void testFindPerson() {
        Person person = port.findPersonById("P-001");
        assertEquals("Ada Lovelace", person.getName());
        assertEquals(36, person.getAge());
    }
}
```

---

## Dépendances pom.xml

```xml
<properties>
    <cxf.version>4.0.3</cxf.version>
    <jakarta.bind.version>4.0.1</jakarta.bind.version>
    <jaxb.runtime.version>4.0.3</jaxb.runtime.version>
    <wss4j.version>3.0.0</wss4j.version>
</properties>

<dependencies>
    <!-- CXF -->
    <dependency>
        <groupId>org.apache.cxf</groupId>
        <artifactId>cxf-rt-frontend-jaxws</artifactId>
        <version>${cxf.version}</version>
    </dependency>
    <dependency>
        <groupId>org.apache.cxf</groupId>
        <artifactId>cxf-rt-transports-http</artifactId>
        <version>${cxf.version}</version>
    </dependency>
    <dependency>
        <groupId>org.apache.cxf</groupId>
        <artifactId>cxf-rt-transports-http-jetty</artifactId>
        <version>${cxf.version}</version>
    </dependency>
    
    <!-- JAXB -->
    <dependency>
        <groupId>jakarta.xml.bind</groupId>
        <artifactId>jakarta.xml.bind-api</artifactId>
        <version>${jakarta.bind.version}</version>
    </dependency>
    <dependency>
        <groupId>org.glassfish.jaxb</groupId>
        <artifactId>jaxb-runtime</artifactId>
        <version>${jaxb.runtime.version}</version>
    </dependency>
    
    <!-- WS-Security -->
    <dependency>
        <groupId>org.apache.wss4j</groupId>
        <artifactId>wss4j-ws-security-common</artifactId>
        <version>${wss4j.version}</version>
    </dependency>
    <dependency>
        <groupId>org.apache.wss4j</groupId>
        <artifactId>wss4j-ws-security-dom</artifactId>
        <version>${wss4j.version}</version>
    </dependency>
</dependencies>
```

---

## Flux SOAP (Résumé)

### Client → Serveur
1. Client lit le WSDL
2. Client prépare XML SOAP (requête)
3. Client ajoute Header WS-Security (si nécessaire)
4. Client envoie sur HTTP(S)

### Serveur
5. CXF reçoit la requête HTTP
6. WSS4JInInterceptor valide Header WS-Security
7. JAX-WS route vers la bonne opération
8. JAXB désérialise Body SOAP → POJO
9. Implémentation exécute la logique
10. JAXB sérialise réponse POJO → XML
11. WSS4JOutInterceptor (optionnel) signe/chiffre
12. Réponse SOAP envoyée

### Serveur → Client
13. Client reçoit réponse SOAP
14. Client valide/désérialise en POJO
15. Retour au code métier du client

---

## Dépannage Rapide

| Problème | Cause | Solution |
|----------|-------|----------|
| "WSDL not found" | Serveur pas lancé | Lancer `mvn exec:java@server` |
| "Connection refused" | Port 8080 occupé | Changer port ou `lsof -i :8080` / `netstat -ano` |
| "UsernameToken invalid" | Credentials faux | Vérifier user/pass dans callback |
| "Classes jakarta.* missing" | CXF 3.x au lieu de 4.x | Mettre à jour `pom.xml` |
| "JAXB constructor missing" | Pas de constructeur vide | Ajouter `public Person() {}` |
| "Fault: Authentication failed" | WS-Security échec | Vérifier callback et config |

---

## Checklist Avant la Production

- [ ] Utiliser HTTPS (pas HTTP)
- [ ] Utiliser PasswordDigest (pas PasswordText)
- [ ] Ajouter signature SOAP
- [ ] Ajouter chiffrement SOAP
- [ ] Validator les inputs métier
- [ ] Logger les accès/erreurs
- [ ] Tester avec SoapUI
- [ ] Tests d'intégration JUnit
- [ ] Documenter l'API (WSDL)
- [ ] Versionner le WSDL
- [ ] Monitorer les performances
- [ ] Plan de backup/DR

---

## Raccourcis Utiles

```bash
# Compiler + lancer serveur (commande unique)
mvn clean package -DskipTests && mvn exec:java@server

# Afficher les logs détaillés
export MAVEN_OPTS="-Dorg.slf4j.simpleLogger.log.org.apache.cxf=DEBUG"
mvn exec:java@server

# Afficher l'arborescence du projet
tree /a /d

# Ouvrir le IDE
code .      # VS Code
idea .      # IntelliJ
```

---

## Ressources Rapides

- [CXF Docs](https://cxf.apache.org/)
- [JAX-WS Spec](https://jakarta.ee/specifications/xml-web-services/)
- [WSS4J Guide](https://ws.apache.org/wss4j/)
- [WSDL Spec](https://www.w3.org/TR/wsdl)
- [JAXB Guide](https://eclipse-ee4j.github.io/jaxb-ri/)

---

**Cheat Sheet SOAP CXF** ✅

