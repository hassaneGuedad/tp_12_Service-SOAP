# 📋 Guide WSDL - Comprendre le Contrat SOAP

## Qu'est-ce que le WSDL?

**WSDL** = Web Services Description Language (Langage de Description des Services Web)

C'est un document **XML** qui décrit:
- ✓ Les **opérations** disponibles (ex: SayHello, FindPerson)
- ✓ Les **types de données** acceptés (ex: Person avec id, name, age)
- ✓ Les **messages** d'entrée/sortie
- ✓ L'**endpoint** (adresse URL)
- ✓ Le **protocole** (SOAP/HTTP)

### Analogie
Le WSDL est le **"contrat"** entre client et serveur.
Le client le consulte pour savoir comment appeler le service.

---

## Où le Consulter?

Serveur lancé? Visiter:
```
http://localhost:8080/services/hello?wsdl
```

Vous verrez un **XML de plusieurs centaines de lignes** contenant les sections décrites ci-dessous.

---

## Structure du WSDL (Les 5 Sections Clés)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<definitions xmlns="http://schemas.xmlsoap.org/wsdl/" ...>

  <!-- 1. TYPES -->
  <types>
    <xsd:schema>
      <!-- Définitions XSD (Person, etc.) -->
    </xsd:schema>
  </types>

  <!-- 2. MESSAGES -->
  <message name="...">
    <part name="..." type="..."/>
  </message>

  <!-- 3. PORT TYPE -->
  <portType name="...">
    <operation name="...">
      <input message="..." />
      <output message="..."/>
    </operation>
  </portType>

  <!-- 4. BINDING -->
  <binding name="..." type="...">
    <soap:binding .../>
    <operation name="...">
      <soap:operation soapAction="..."/>
    </operation>
  </binding>

  <!-- 5. SERVICE -->
  <service name="...">
    <port name="..." binding="...">
      <soap:address location="http://localhost:8080/services/hello"/>
    </port>
  </service>

</definitions>
```

---

## Détail des 5 Sections

### 1. TYPES - Définitions XSD

**Rôle**: Décrire les structures de données

```xml
<types>
  <xsd:schema targetNamespace="http://api.cxf.acme.com/">
    <!-- Complexe Type: Person -->
    <xsd:complexType name="Person">
      <xsd:sequence>
        <xsd:element name="id" type="xsd:string" minOccurs="0"/>
        <xsd:element name="name" type="xsd:string" minOccurs="0"/>
        <xsd:element name="age" type="xsd:int"/>
      </xsd:sequence>
    </xsd:complexType>
  </xsd:schema>
</types>
```

**Interprétation**:
- `complexType name="Person"` ← Classe JAXB Person
- `element name="id"` ← Champ `private String id`
- `type="xsd:string"` ← Type XML (correspond à String Java)
- `minOccurs="0"` ← Peut être null
- `type="xsd:int"` ← Type entier

Ce XSD est l'équivalent de:
```java
@XmlRootElement(name = "Person")
public class Person {
    @XmlElement public String id;
    @XmlElement public String name;
    @XmlElement public int age;
}
```

### 2. MESSAGES - Requêtes/Réponses

**Rôle**: Décrire la structure des messages SOAP

```xml
<message name="sayHelloRequest">
  <part name="parameters" element="tns:SayHello"/>
</message>

<message name="sayHelloResponse">
  <part name="parameters" element="tns:SayHelloResponse"/>
</message>

<message name="findPersonByIdRequest">
  <part name="parameters" element="tns:FindPerson"/>
</message>

<message name="findPersonByIdResponse">
  <part name="parameters" element="tns:FindPersonResponse"/>
</message>
```

**Interprétation**:
- `name="sayHelloRequest"` ← Requête pour SayHello
- `name="sayHelloResponse"` ← Réponse pour SayHello
- `element="tns:SayHello"` ← Pointe à une structure XSD définie dans types

Les structures sont:
```xml
<!-- Dans types -->
<xsd:element name="SayHello">
  <xsd:complexType>
    <xsd:sequence>
      <xsd:element name="name" type="xsd:string"/>
    </xsd:sequence>
  </xsd:complexType>
</xsd:element>

<xsd:element name="SayHelloResponse">
  <xsd:complexType>
    <xsd:sequence>
      <xsd:element name="greeting" type="xsd:string"/>
    </xsd:sequence>
  </xsd:complexType>
</xsd:element>
```

### 3. PORT TYPE - Interface Logique

**Rôle**: Décrire les opérations (interface SOAP)

```xml
<portType name="HelloServicePortType">

  <operation name="SayHello">
    <input message="tns:sayHelloRequest"/>
    <output message="tns:sayHelloResponse"/>
  </operation>

  <operation name="FindPerson">
    <input message="tns:findPersonByIdRequest"/>
    <output message="tns:findPersonByIdResponse"/>
  </operation>

</portType>
```

**Interprétation**:
- `name="HelloServicePortType"` ← Interface logique
- `operation name="SayHello"` ← Opération (méthode Java)
- `input message="tns:sayHelloRequest"` ← Requête SOAP attendue
- `output message="tns:sayHelloResponse"` ← Réponse SOAP retournée

Équivalent Java:
```java
@WebService
public interface HelloService {
    @WebMethod(operationName = "SayHello")
    String sayHello(@WebParam(name = "name") String name);
    
    @WebMethod(operationName = "FindPerson")
    Person findPersonById(@WebParam(name = "id") String id);
}
```

### 4. BINDING - Protocole et Sérialisation

**Rôle**: Décrire comment sérialiser le contrat en SOAP/HTTP

```xml
<binding name="HelloServiceBinding" type="tns:HelloServicePortType">
  <soap:binding 
    style="document" 
    transport="http://schemas.xmlsoap.org/soap/http"/>

  <operation name="SayHello">
    <soap:operation 
      soapAction="http://api.cxf.acme.com/SayHello" 
      style="document"/>
    <input>
      <soap:body use="literal"/>
    </input>
    <output>
      <soap:body use="literal"/>
    </output>
  </operation>

</binding>
```

**Interprétation**:
- `type="tns:HelloServicePortType"` ← Lié au port type
- `style="document"` ← Mode documentaire (vs RPC)
- `transport="http://...soap/http"` ← Utilise SOAP/HTTP
- `soapAction="..."` ← Identifie l'opération HTTP
- `use="literal"` ← Les messages sont littéraux (vs encoded)

### 5. SERVICE - Endpoint Réel

**Rôle**: Donner l'URL concrète où appeler le service

```xml
<service name="HelloService">
  <port name="HelloServicePort" binding="tns:HelloServiceBinding">
    <soap:address location="http://localhost:8080/services/hello"/>
  </port>
</service>
```

**Interprétation**:
- `name="HelloService"` ← Nom du service
- `name="HelloServicePort"` ← Port (endpoint)
- `binding="tns:HelloServiceBinding"` ← Lié au binding
- `location="http://localhost:8080/services/hello"` ← **URL à appeler!**

---

## Exemple Complet: Tracer un Appel SOAP

### 1. Consultation du WSDL
Client ouvre: `http://localhost:8080/services/hello?wsdl`

### 2. Client Découvre
```
✓ Service name: HelloService
✓ Operation: SayHello
✓ Input type: String (name)
✓ Output type: String (greeting)
✓ Endpoint: http://localhost:8080/services/hello
```

### 3. Client Prépare la Requête
Basée sur SayHello dans messages:
```xml
<?xml version="1.0"?>
<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
  <soap:Body>
    <tns:SayHello xmlns:tns="http://api.cxf.acme.com/">
      <name>Alice</name>
    </tns:SayHello>
  </soap:Body>
</soap:Envelope>
```

### 4. Serveur Reçoit et Routage
Serveur consulte le binding:
```
- Opération: SayHello (par soapAction)
- Port Type: HelloServicePortType
- Méthode Java: HelloService.sayHello(String)
```

Appelle: `HelloServiceImpl.sayHello("Alice")`

### 5. Serveur Prépare la Réponse
Basée sur SayHelloResponse:
```xml
<?xml version="1.0"?>
<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
  <soap:Body>
    <tns:SayHelloResponse xmlns:tns="http://api.cxf.acme.com/">
      <greeting>Bonjour, Alice</greeting>
    </tns:SayHelloResponse>
  </soap:Body>
</soap:Envelope>
```

### 6. Client Reçoit et Désérialise
Basée sur SayHelloResponse dans WSDL:
```java
String greeting = port.sayHello("Alice");
// greeting = "Bonjour, Alice"
```

---

## Annotations JAX-WS → WSDL

| Annotation Java | WSDL |
|---|---|
| `@WebService` | `<definitions>`, `<service>` |
| `@WebMethod` | `<operation>` |
| `@WebParam(name="x")` | `<part name="x">` |
| `@WebResult(name="y")` | `<part name="y">` |
| `targetNamespace="..."` | `targetNamespace` |
| `serviceName="..."` | `<service name="...">` |
| `portName="..."` | `<port name="...">` |

### Exemple
```java
@WebService(
    serviceName = "HelloService",
    portName = "HelloServicePort",
    targetNamespace = "http://api.cxf.acme.com/"
)
public interface HelloService {
    @WebMethod(operationName = "SayHello")
    @WebResult(name = "greeting")
    String sayHello(@WebParam(name = "name") String name);
}
```

Génère WSDL:
```xml
<service name="HelloService">
  <port name="HelloServicePort" binding="...">
    <soap:address location="..."/>
  </port>
</service>

<portType name="HelloServicePortType">
  <operation name="SayHello">
    <input message="sayHelloRequest"/>
    <output message="sayHelloResponse"/>
  </operation>
</portType>

<message name="sayHelloRequest">
  <part name="name" type="xsd:string"/>
</message>
<message name="sayHelloResponse">
  <part name="greeting" type="xsd:string"/>
</message>
```

---

## Namespaces dans le WSDL

### Pourquoi?
- Éviter les conflits de noms
- Organiser les éléments

### Préfixes Courants
```xml
xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"  <!-- SOAP -->
xmlns:tns="http://api.cxf.acme.com/"                    <!-- Target Namespace -->
xmlns:xsd="http://www.w3.org/2001/XMLSchema"           <!-- XML Schema -->
xmlns:wsdl="http://schemas.xmlsoap.org/wsdl/"          <!-- WSDL -->
```

### Utilisation
```xml
<tns:SayHello>              <!-- Dans notre namespace -->
  <xsd:string>Alice</xsd:string>  <!-- Type XSD -->
</tns:SayHello>
```

---

## Document vs RPC (Style)

Nos services utilisent **Document** (par défaut CXF):

| Aspect | Document | RPC |
|---|---|---|
| Structure | Élément XML + Schéma | Procédure RPC |
| Requête | `<SayHello><name>Alice</name></SayHello>` | `<SayHello name="Alice"/>` |
| Type | document/literal | rpc/literal |
| Interopérabilité | Meilleure | Moins bonne |

**Document** = Style moderne et recommandé.

---

## Outils pour Explorer le WSDL

### 1. Navigateur Web
```
http://localhost:8080/services/hello?wsdl
```
Affiche brut. Utile pour copier/analyser.

### 2. SoapUI
- **File → New SOAP Project**
- Coller l'URL WSDL
- SoapUI parsifie et affiche:
  - Operations
  - Request/Response templates
  - XSD embedded

### 3. wsdl2java (CXF)
```bash
wsdl2java http://localhost:8080/services/hello?wsdl
```
Génère les stubs Java automatiquement (client).

### 4. VS Code / IntelliJ
Plugins WSDL fournissent:
- Syntax coloring
- Schema validation
- Navigation

---

## Erreurs WSDL Courants

### "WSDL not found"
- Serveur non lancé
- URL mal typée
- Port incorrect

### "Invalid WSDL"
- XML mal formé
- Namespaces manquants
- Éléments invalides

### "No suitable operation found"
- soapAction incorrect
- Message type mismatch

---

## Références

- [WSDL 1.1 Spec](https://www.w3.org/TR/wsdl)
- [SOAP Binding](https://www.w3.org/TR/soap12-part2/)
- [XSD Types](https://www.w3.org/TR/xmlschema-2/)
- [JAX-WS Annotations](https://jakarta.ee/specifications/xml-web-services/)

---

**Guide WSDL Complet** ✅

