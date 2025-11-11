package com.acme.cxf;

import com.acme.cxf.api.HelloService;
import com.acme.cxf.impl.HelloServiceImpl;
import com.acme.cxf.model.Person;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

import jakarta.xml.ws.Service;
import javax.xml.namespace.QName;
import java.net.URL;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Tests d'intégration du service SOAP.
 * Lance le serveur avant d'exécuter ces tests.
 *
 * Commande:
 * mvn exec:java@server
 * (dans un terminal)
 *
 * Puis, dans un autre terminal:
 * mvn test
 */
class HelloServiceIT {

    private static HelloService port;

    /**
     * Configuration une fois avant tous les tests.
     * Crée une référence au service SOAP en consommant son WSDL.
     */
    @BeforeAll
    static void setup() throws Exception {
        URL wsdl = new URL("http://localhost:8080/services/hello?wsdl");
        QName qname = new QName("http://api.cxf.acme.com/", "HelloService");
        Service svc = Service.create(wsdl, qname);
        port = svc.getPort(HelloService.class);
    }

    /**
     * Test: SayHello avec un nom valide
     */
    @Test
    void testSayHelloWithName() {
        String result = port.sayHello("Alice");
        assertNotNull(result);
        assertTrue(result.contains("Alice"));
        assertEquals("Bonjour, Alice", result);
    }

    /**
     * Test: SayHello avec null
     */
    @Test
    void testSayHelloWithNull() {
        String result = port.sayHello(null);
        assertNotNull(result);
        assertEquals("Bonjour, inconnu", result);
    }

    /**
     * Test: SayHello avec une chaîne vide
     */
    @Test
    void testSayHelloWithEmpty() {
        String result = port.sayHello("");
        assertNotNull(result);
        assertEquals("Bonjour, ", result);
    }

    /**
     * Test: FindPersonById retourne un objet Person valide
     */
    @Test
    void testFindPersonById() {
        Person person = port.findPersonById("P-001");

        assertNotNull(person);
        assertEquals("P-001", person.getId());
        assertEquals("Ada Lovelace", person.getName());
        assertEquals(36, person.getAge());
    }

    /**
     * Test: FindPersonById avec null
     */
    @Test
    void testFindPersonByIdWithNull() {
        Person person = port.findPersonById(null);

        assertNotNull(person);
        assertNull(person.getId());
        assertEquals("Ada Lovelace", person.getName());
        assertEquals(36, person.getAge());
    }

    /**
     * Test: Vérifier la sérialisation Person
     */
    @Test
    void testPersonSerialization() {
        Person p = new Person("P-123", "Bob", 42);

        assertEquals("P-123", p.getId());
        assertEquals("Bob", p.getName());
        assertEquals(42, p.getAge());

        // Test les setters
        p.setName("Robert");
        assertEquals("Robert", p.getName());
    }

    /**
     * Test: Vérifier le constructeur vide (requis par JAXB)
     */
    @Test
    void testPersonEmptyConstructor() {
        Person p = new Person();
        assertNotNull(p);
        p.setId("P-test");
        p.setName("Test");
        p.setAge(25);
        assertEquals("P-test", p.getId());
    }

    /**
     * Test: Vérifier que le proxy est correctement créé
     */
    @Test
    void testServiceProxyCreation() {
        assertNotNull(port);
    }

    /**
     * Test: Chaînes spéciales dans SayHello
     */
    @Test
    void testSayHelloSpecialChars() {
        String result = port.sayHello("Café 你好 🎉");
        assertNotNull(result);
        assertTrue(result.contains("Café"));
    }
}

