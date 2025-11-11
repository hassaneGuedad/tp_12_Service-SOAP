FROM eclipse-temurin:17-jdk-jammy

WORKDIR /app

# Copier pom.xml et source
COPY pom.xml .
COPY src ./src

# Compiler le projet
RUN apt-get update && apt-get install -y maven && \
    mvn clean package -DskipTests

# Exposer le port
EXPOSE 8080

# Commande par défaut : lancer le serveur non sécurisé
CMD ["java", "-cp", "target/soap-cxf-service-1.0-SNAPSHOT.jar:target/lib/*", "com.acme.cxf.Server"]

