package com.acme.cxf.example;

/**
 * Point d'entrée du projet SOAP CXF.
 * Ce projet illustre la création d'un service SOAP avec Apache CXF :
 *
 * 1. Service SOAP (code-first) avec JAX-WS
 * 2. Sérialisation JAXB des POJO
 * 3. Génération automatique du WSDL
 * 4. Client Java JUnit
 * 5. Sécurité WS-Security (UsernameToken)
 *
 * === Architecture ===
 * api/        : Interface de service (@WebService)
 * impl/       : Implémentation du service
 * model/      : Modèles POJO (@XmlRootElement)
 * security/   : Callbacks WS-Security
 * client/     : Client Java
 *
 * === Points de démarrage ===
 * - Server.java: Serveur SOAP non sécurisé (port 8080/services/hello)
 * - SecureServer.java: Serveur SOAP sécurisé (port 8080/services/hello-secure)
 * - ClientDemo.java: Client consommant le service
 */
public class Main {
    public static void main(String[] args) {
        System.out.println("╔══════════════════════════════════════════════════════════╗");
        System.out.println("║    SOAP CXF Service - Lab Complet                       ║");
        System.out.println("╚══════════════════════════════════════════════════════════╝");
        System.out.println();
        System.out.println("Pour démarrer:");
        System.out.println();
        System.out.println("1. Serveur NON sécurisé:");
        System.out.println("   $ mvn exec:java@server");
        System.out.println("   WSDL: http://localhost:8080/services/hello?wsdl");
        System.out.println();
        System.out.println("2. Serveur SÉCURISÉ (UsernameToken):");
        System.out.println("   $ mvn exec:java@secure-server");
        System.out.println("   WSDL: http://localhost:8080/services/hello-secure?wsdl");
        System.out.println("   Credentials: student / secret123");
        System.out.println();
        System.out.println("3. Client Java:");
        System.out.println("   $ mvn exec:java@client");
        System.out.println();
        System.out.println("4. Tester avec SoapUI:");
        System.out.println("   - Importer le WSDL");
        System.out.println("   - Exécuter les opérations SayHello et FindPerson");
        System.out.println();
    }
}

