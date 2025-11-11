package com.acme.cxf.client;

import com.acme.cxf.api.HelloService;
import com.acme.cxf.model.Person;

import javax.xml.ws.Service;
import javax.xml.namespace.QName;
import java.net.URL;

/**
 * Client Java minimal pour consommer le service SOAP sans sécurité.
 * Lance le serveur non sécurisé (Server.java) avant d'exécuter ce client.
 */
public class ClientDemo {
    public static void main(String[] args) throws Exception {
        System.out.println("=== Client SOAP - Service HelloService ===\n");

        // Créer une référence au service via le WSDL
        URL wsdl = new URL("http://localhost:8080/services/hello?wsdl");
        QName qname = new QName("http://api.cxf.acme.com/", "HelloService");
        Service svc = Service.create(wsdl, qname);

        // Obtenir le proxy du port (interface)
        HelloService port = svc.getPort(HelloService.class);

        // Test 1: SayHello
        System.out.println("--- Test 1: SayHello ---");
        String greeting = port.sayHello("ClientJava");
        System.out.println("Réponse: " + greeting);

        // Test 2: FindPersonById
        System.out.println("\n--- Test 2: FindPersonById ---");
        Person person = port.findPersonById("P-777");
        System.out.println("ID: " + person.getId());
        System.out.println("Nom: " + person.getName());
        System.out.println("Âge: " + person.getAge());

        System.out.println("\n✓ Tests réussis !");
    }
}

