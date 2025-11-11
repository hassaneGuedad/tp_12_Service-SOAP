# 🔐 Guide de Sécurité SOAP avec CXF

## Overview: Flux de Sécurité SOAP

```
Client                                  Serveur (CXF)
  │                                        │
  ├─ Crée UsernameToken ──────────────>│
  │                                    │ WSS4JInInterceptor (IN)
  │                                    ├─ Valide signature
  │                                    ├─ Vérifie credentials
  │                                    ├─ Appelle UTPasswordCallback
  │<────────── Réponse SOAP ───────────┤
                                       ├─ WSS4JOutInterceptor (OUT)
                                       └─ Signe/chiffre la réponse
```

## 1. Concepts Clés

### 1.1 WS-Security (WSS)
- Standard de sécurité au niveau **message SOAP** (pas HTTP/TLS)
- Sécurité intégrée dans l'**enveloppe SOAP** elle-même
- Indépendant du transport (HTTP, JMS, etc.)

### 1.2 UsernameToken
- Format: `<UsernameToken>` dans le Header SOAP
- Contient: `<Username>` + `<Password>` (ou hash)
- Deux types:
  - **PasswordText**: Mot de passe en clair (➜ HTTPS obligatoire!)
  - **PasswordDigest**: Mot de passe hashé (plus sûr)

### 1.3 Interceptors
- **IN**: Valident les requêtes entrantes
- **OUT**: Sécurisent les réponses sortantes
- Chaîne: chaque interceptor peut modifier/rejeter le message

### 1.4 Callback Handler
- Interface: `CallbackHandler`
- Rôle: Fournir le mot de passe au système WS-Security
- Utilisé par WSS4J pour valider les credentials

---

## 2. Architecture du Projet

### 2.1 Côté Serveur

#### `UTPasswordCallback.java`
```java
public class UTPasswordCallback implements CallbackHandler {
    private final Map<String, String> users;
    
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

**Rôle**: Stocker et fournir les mots de passe. En production, consulter une base de données.

#### `SecureServer.java`
```java
Map<String, Object> inProps = new HashMap<>();
inProps.put("action", "UsernameToken");
inProps.put("passwordCallbackRef", 
    new UTPasswordCallback(Map.of("student", "secret123")));

WSS4JInInterceptor wssIn = new WSS4JInInterceptor(inProps);
server.getEndpoint().getInInterceptors().add(wssIn);
```

**Rôle**: Créer et ajouter l'intercepteur WS-Security au serveur.

**Propriétés (`inProps`)**:
- `action`: "UsernameToken" (type de sécurité)
- `passwordType`: "PasswordText" ou "PasswordDigest"
- `passwordCallbackRef`: Instance du callback

### 2.2 Côté Client

#### `ClientSecureDemo.java`
```java
Map<String, Object> outProps = new HashMap<>();
outProps.put("action", "UsernameToken");
outProps.put("user", "student");
outProps.put("passwordType", WSS4JConstants.PASSWORD_TEXT);
outProps.put("passwordCallbackRef", 
    new ClientPasswordCallback("student", "secret123"));

WSS4JOutInterceptor wssOut = new WSS4JOutInterceptor(outProps);
client.getOutInterceptors().add(wssOut);
```

**Rôle**: Ajouter le UsernameToken aux requêtes sortantes du client.

---

## 3. Flux Détaillé d'une Requête Sécurisée

### Côté Client
```
1. Client crée un message SOAP normal
   └─> SayHello("Alice")

2. ClientPasswordCallback fournit le mot de passe
   └─> password = "secret123"

3. WSS4JOutInterceptor construit le Header WS-Security
   └─> Crée <UsernameToken>
   └─> Ajoute <Username>student</Username>
   └─> Ajoute <Password Type="http://...#PasswordText">secret123</Password>

4. Enveloppe complète:
   <?xml version="1.0"?>
   <soap:Envelope>
     <soap:Header>
       <wsse:Security>
         <wsse:UsernameToken>
           <wsse:Username>student</wsse:Username>
           <wsse:Password>secret123</wsse:Password>
         </wsse:UsernameToken>
       </wsse:Security>
     </soap:Header>
     <soap:Body>
       <SayHello>Alice</SayHello>
     </soap:Body>
   </soap:Envelope>

5. Envoyer sur HTTP/HTTPS
```

### Côté Serveur
```
1. CXF reçoit la requête

2. WSS4JInInterceptor intercepte:
   a) Extrait le Header WS-Security
   b) Récupère Username = "student"
   c) Appelle UTPasswordCallback.handle()
   d) Callback retourne password = "secret123"
   e) Compare password reçu vs password attendu
   
3. Si Match:
   ✓ Message valide, continuer
   └─> JAX-WS route vers HelloServiceImpl.sayHello()
   
4. Si Non-Match:
   ✗ Créer une Fault SOAP
   └─> Envoyer au client

5. HelloServiceImpl exécute, retourne "Bonjour, Alice"

6. WSS4JOutInterceptor (optionnel) signe/chiffre la réponse

7. Envoyer la réponse SOAP
```

---

## 4. Guide Pas-à-Pas: Ajouter WS-Security

### 4.1 Ajouter les dépendances (pom.xml)
```xml
<dependency>
    <groupId>org.apache.wss4j</groupId>
    <artifactId>wss4j-ws-security-common</artifactId>
    <version>3.0.0</version>
</dependency>
<dependency>
    <groupId>org.apache.wss4j</groupId>
    <artifactId>wss4j-ws-security-dom</artifactId>
    <version>3.0.0</version>
</dependency>
```

### 4.2 Créer le Callback (serveur)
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

### 4.3 Configurer l'intercepteur (serveur)
```java
Map<String, Object> inProps = new HashMap<>();
inProps.put("action", "UsernameToken");
inProps.put("passwordType", "PasswordText");
inProps.put("passwordCallbackRef", 
    new UTPasswordCallback(Map.of("student", "secret123")));

WSS4JInInterceptor wssIn = new WSS4JInInterceptor(inProps);
server.getEndpoint().getInInterceptors().add(wssIn);
```

### 4.4 Configurer le client
```java
Map<String, Object> outProps = new HashMap<>();
outProps.put("action", "UsernameToken");
outProps.put("user", "student");
outProps.put("passwordType", WSS4JConstants.PASSWORD_TEXT);
outProps.put("passwordCallbackRef", 
    new ClientPasswordCallback("student", "secret123"));

WSS4JOutInterceptor wssOut = new WSS4JOutInterceptor(outProps);
client.getOutInterceptors().add(wssOut);
```

---

## 5. Options de Sécurité

### 5.1 PasswordText (Actuel)
```java
inProps.put("passwordType", "PasswordText");
```
- ✓ Simple
- ✗ Mot de passe en clair → HTTPS obligatoire

### 5.2 PasswordDigest
```java
inProps.put("passwordType", "PasswordDigest");
```
- ✓ Mot de passe hashé
- ✓ Peut marcher avec HTTP
- ✗ Plus complexe

### 5.3 Signature SOAP
```java
inProps.put("action", "UsernameToken Signature");
inProps.put("signaturePropFile", "crypto.properties");
```
- ✓ Garantit l'intégrité du message
- ✓ Non-répudiation

### 5.4 Chiffrement SOAP
```java
inProps.put("action", "UsernameToken Encrypt");
inProps.put("encryptionPropFile", "crypto.properties");
```
- ✓ Confidentiel
- ✓ Impossible à lire sans clé

---

## 6. Exemple: PasswordDigest (Amélioré)

### Côté Serveur
```java
Map<String, Object> inProps = new HashMap<>();
inProps.put("action", "UsernameToken");
inProps.put("passwordType", "PasswordDigest");  // ← Changement
inProps.put("passwordCallbackRef", 
    new UTPasswordCallback(Map.of("student", "secret123")));

WSS4JInInterceptor wssIn = new WSS4JInInterceptor(inProps);
```

### Côté Client
```java
Map<String, Object> outProps = new HashMap<>();
outProps.put("action", "UsernameToken");
outProps.put("user", "student");
outProps.put("passwordType", WSS4JConstants.PASSWORD_DIGEST);  // ← Changement
outProps.put("passwordCallbackRef", 
    new ClientPasswordCallback("student", "secret123"));

WSS4JOutInterceptor wssOut = new WSS4JOutInterceptor(outProps);
```

**XML généré (exemple)**:
```xml
<wsse:UsernameToken>
  <wsse:Username>student</wsse:Username>
  <wsse:Password Type="...#PasswordDigest">
    qvovyGsKS6w0vF4+4QwcJ7LnHEA=
  </wsse:Password>
  <wsse:Nonce>NTIyODAwZTI4ZTg4NjQxYjUyMjgwMGUy</wsse:Nonce>
  <wsu:Created>2025-01-15T10:30:45Z</wsu:Created>
</wsse:UsernameToken>
```

---

## 7. Dépannage

### Problème: "Invalid password for user"
**Cause**: Callback retourne un mot de passe différent
**Solution**: 
- Vérifier la map d'utilisateurs
- Vérifier les espaces/majuscules

### Problème: "Signature validation failed"
**Cause**: Configuration de signature inadéquate
**Solution**:
- Vérifier le fichier `crypto.properties`
- Vérifier les chemins des keystores

### Problème: "UsernameToken not found"
**Cause**: Client n'a pas ajouté l'intercepteur OUT
**Solution**:
```java
Client client = ClientProxy.getClient(port);
client.getOutInterceptors().add(wssOut);
```

### Problème: "Cannot find assertion for UsernameToken"
**Cause**: Pas de WS-Policy déclarée
**Solution**: Omettre les policies (facultatif pour ce lab)

---

## 8. Bonnes Pratiques

1. **Toujours HTTPS avec PasswordText**
   ```properties
   # Configurer Jetty avec SSL en production
   ```

2. **Stocker les mots de passe de façon sécurisée**
   - ✗ En dur dans le code
   - ✓ Base de données chiffrée
   - ✓ Coffre-fort (Vault, HashiCorp)

3. **Utiliser PasswordDigest en production**
   ```java
   inProps.put("passwordType", "PasswordDigest");
   ```

4. **Ajouter signature + chiffrement**
   ```java
   inProps.put("action", "UsernameToken Signature Encrypt");
   ```

5. **Logger les tentatives échouées**
   ```java
   logger.warn("Failed auth attempt for user: {}", username);
   ```

---

## 9. Référence: Propriétés WSS4J

| Propriété | Valeur Exemple | Signification |
|-----------|---|---|
| `action` | "UsernameToken" | Type de sécurité |
| `passwordType` | "PasswordText" \| "PasswordDigest" | Format du mot de passe |
| `passwordCallbackRef` | `new UTPasswordCallback(...)` | Callback |
| `user` | "student" | Username (client) |
| `signaturePropFile` | "crypto.properties" | Fichier de config signature |
| `encryptionPropFile` | "crypto.properties" | Fichier de config chiffrement |
| `encryptionKeyIdentifier` | "DirectReference" | Comment identifier la clé |
| `signatureKeyIdentifier` | "DirectReference" | Comment identifier la clé |

---

## 10. Références

- [WSS4J Documentation](https://ws.apache.org/wss4j/)
- [OASIS WS-Security Spec](http://docs.oasis-open.org/wss/)
- [CXF WS-Security Guide](https://cxf.apache.org/docs/wss4j.html)
- [Java CallbackHandler](https://docs.oracle.com/en/java/javase/17/docs/api/java.base/javax/security/auth/callback/CallbackHandler.html)

---

**Guide Sécurité SOAP CXF** ✅

