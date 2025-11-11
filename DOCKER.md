          httpGet:
            path: /services/hello?wsdl
            port: 8080
          initialDelaySeconds: 30
          periodSeconds: 10

---
apiVersion: v1
kind: Service
metadata:
  name: soap-cxf-service
spec:
  type: LoadBalancer
  selector:
    app: soap-cxf-service
  ports:
  - protocol: TCP
    port: 80
    targetPort: 8080
```

Déployer:

```bash
kubectl apply -f k8s-deployment.yaml
kubectl get pods
kubectl logs -f <pod_name>
```

---

## Troubleshooting Docker

### "Cannot find image"
```bash
docker build -t soap-cxf-service:latest .
```

### "Port 8080 already in use"
```bash
# Mapper sur un autre port
docker run -p 9090:8080 soap-cxf-service:latest
```

### "Build fails: Maven not found"
- Vérifier le Dockerfile
- S'assurer que Maven est installé dans le stage build

### "Container exits immediately"
```bash
# Voir les logs
docker logs <container_id>

# Lancer en mode interactif
docker run -it soap-cxf-service:latest bash
```

---

## Push vers Docker Registry

### Hub Docker

```bash
# Se connecter
docker login

# Tag l'image
docker tag soap-cxf-service:latest yourusername/soap-cxf-service:latest

# Push
docker push yourusername/soap-cxf-service:latest

# Pull (n'importe où)
docker pull yourusername/soap-cxf-service:latest
docker run -p 8080:8080 yourusername/soap-cxf-service:latest
```

### Registry Privé (ex: GitLab)

```bash
# Login
docker login registry.gitlab.com

# Tag
docker tag soap-cxf-service:latest registry.gitlab.com/yourgroup/soap-cxf-service:latest

# Push
docker push registry.gitlab.com/yourgroup/soap-cxf-service:latest
```

---

## Ressources

- [Docker Docs](https://docs.docker.com/)
- [Docker Compose Docs](https://docs.docker.com/compose/)
- [Kubernetes Docs](https://kubernetes.io/docs/)
- [Best Practices (Java Docker)](https://github.com/docker-library/openjdk)

---

**Docker & SOAP CXF** ✅
# 🐳 Docker - SOAP CXF Service

## Utilisation Rapide

### 1. Construire l'image Docker

```bash
docker build -t soap-cxf-service:latest .
```

Résultat:
```
Successfully tagged soap-cxf-service:latest
```

### 2. Lancer le conteneur

```bash
docker run -p 8080:8080 soap-cxf-service:latest
```

Le serveur SOAP démarre et écoute sur `http://localhost:8080/services/hello`

### 3. Accéder au WSDL

```
http://localhost:8080/services/hello?wsdl
```

### 4. Arrêter le conteneur

```bash
Ctrl+C
```

---

## Commandes Docker Utiles

### Voir les images
```bash
docker images | grep soap
```

### Voir les conteneurs actifs
```bash
docker ps
```

### Voir tous les conteneurs (y compris arrêtés)
```bash
docker ps -a
```

### Afficher les logs
```bash
docker logs <container_id>

# Suivre les logs en temps réel
docker logs -f <container_id>
```

### Exécuter une commande dans le conteneur
```bash
docker exec -it <container_id> bash
```

### Arrêter le conteneur
```bash
docker stop <container_id>
```

### Supprimer un conteneur
```bash
docker rm <container_id>
```

### Supprimer l'image
```bash
docker rmi soap-cxf-service:latest
```

---

## Variantes de Lancement

### Lancer le serveur non sécurisé (par défaut)
```bash
docker run -p 8080:8080 soap-cxf-service:latest
```

### Lancer le serveur sécurisé
```bash
docker run -p 8080:8080 soap-cxf-service:latest \
  java -cp target/soap-cxf-service-1.0-SNAPSHOT.jar:target/lib/* \
  com.acme.cxf.SecureServer
```

### Lancer le client
```bash
docker run --network host soap-cxf-service:latest \
  java -cp target/soap-cxf-service-1.0-SNAPSHOT.jar:target/lib/* \
  com.acme.cxf.client.ClientDemo
```

### Lancer en mode détaché (arrière-plan)
```bash
docker run -d -p 8080:8080 --name my-soap soap-cxf-service:latest
```

Accès aux logs:
```bash
docker logs my-soap
docker logs -f my-soap  # Suivi en temps réel
```

Arrêt:
```bash
docker stop my-soap
```

---

## Docker Compose (Multi-conteneur)

Créer un fichier `docker-compose.yml`:

```yaml
version: '3.8'

services:
  soap-server:
    build: .
    ports:
      - "8080:8080"
    environment:
      - JAVA_OPTS=-Xmx512m
    container_name: soap-cxf-service
    networks:
      - soap-network

  # Optionnel: service de test
  # soap-client:
  #   image: soap-cxf-service:latest
  #   depends_on:
  #     - soap-server
  #   command: >
  #     java -cp target/soap-cxf-service-1.0-SNAPSHOT.jar:target/lib/*
  #     com.acme.cxf.client.ClientDemo
  #   networks:
  #     - soap-network

networks:
  soap-network:
    driver: bridge
```

Commandes Docker Compose:

```bash
# Démarrer les services
docker-compose up

# Démarrer en arrière-plan
docker-compose up -d

# Arrêter les services
docker-compose down

# Voir les logs
docker-compose logs -f
```

---

## Dockerfile Optimisé (Multi-stage)

Pour un build plus léger:

```dockerfile
# Stage 1: Build
FROM eclipse-temurin:17-jdk-jammy as builder

WORKDIR /app
COPY pom.xml .
COPY src ./src

RUN apt-get update && apt-get install -y maven && \
    mvn clean package -DskipTests

# Stage 2: Runtime
FROM eclipse-temurin:17-jre-jammy

WORKDIR /app
COPY --from=builder /app/target/soap-cxf-service-1.0-SNAPSHOT.jar .
COPY --from=builder /app/target/lib ./lib

EXPOSE 8080

CMD ["java", "-cp", "soap-cxf-service-1.0-SNAPSHOT.jar:lib/*", "com.acme.cxf.Server"]
```

Avantages:
- Réduit la taille finale de l'image
- Maven n'est pas inclus dans l'image finale
- Plus rapide à lancer

---

## Dockerfile avec Variables d'Environnement

```dockerfile
FROM eclipse-temurin:17-jdk-jammy

WORKDIR /app

COPY pom.xml .
COPY src ./src

RUN apt-get update && apt-get install -y maven && \
    mvn clean package -DskipTests

EXPOSE 8080

# Variables d'environnement
ENV JAVA_OPTS="-Xmx512m"
ENV SERVICE_PORT=8080
ENV SERVICE_PATH=/services/hello

CMD ["sh", "-c", "java $JAVA_OPTS -cp target/soap-cxf-service-1.0-SNAPSHOT.jar:target/lib/* com.acme.cxf.Server"]
```

Lancer avec variables personnalisées:

```bash
docker run -p 8080:8080 \
  -e JAVA_OPTS="-Xmx1024m" \
  soap-cxf-service:latest
```

---

## Exemples Pratiques

### Scénario 1: Dev Local
```bash
# Compiler localement
mvn clean package -DskipTests

# Lancer le serveur sur le port 8080
mvn exec:java@server

# Dans un autre terminal, tester
mvn exec:java@client
```

### Scénario 2: Tester dans Docker
```bash
# Construire l'image
docker build -t soap-cxf-service:latest .

# Lancer le serveur
docker run -d -p 8080:8080 --name soap soap-cxf-service:latest

# Voir les logs
docker logs -f soap

# Le WSDL est accessible à http://localhost:8080/services/hello?wsdl

# Arrêter
docker stop soap
docker rm soap
```

### Scénario 3: Déployer en Production (Kubernetes)

Créer `k8s-deployment.yaml`:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: soap-cxf-service
spec:
  replicas: 2
  selector:
    matchLabels:
      app: soap-cxf-service
  template:
    metadata:
      labels:
        app: soap-cxf-service
    spec:
      containers:
      - name: soap-cxf-service
        image: soap-cxf-service:latest
        ports:
        - containerPort: 8080
        resources:
          requests:
            memory: "256Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
        livenessProbe:

