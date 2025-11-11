package com.acme.cxf.client;

import com.acme.cxf.api.HelloService;
import com.acme.cxf.model.Person;
import org.apache.cxf.endpoint.Client;
import org.apache.cxf.frontend.ClientProxy;
import org.apache.cxf.ws.security.wss4j.WSS4JOutInterceptor;
import org.apache.wss4j.common.WSS4JConstants;
import org.apache.wss4j.common.ext.WSPasswordCallback;

import javax.security.auth.callback.Callback;
import javax.security.auth.callback.CallbackHandler;
import javax.security.auth.callback.UnsupportedCallbackException;
import javax.xml.ws.Service;
import javax.xml.namespace.QName;
import java.io.IOException;
import java.net.URL;
import java.util.HashMap;
import java.util.Map;

/**
 * Client Java pour le service SOAP SÉCURISÉ.
 * Lance SecureServer.java avant d'exécuter ce client.
 */
public class ClientSecureDemo {

    public static void main(String[] args) throws Exception {
        System.out.println("=== Client SOAP SÉCURISÉ - Service HelloService ===\n");

        // Créer une référence au service via le WSDL sécurisé
        URL wsdl = new URL("http://localhost:8080/services/hello-secure?wsdl");
        QName qname = new QName("http://api.cxf.acme.com/", "HelloService");
        Service svc = Service.create(wsdl, qname);

        // Obtenir le proxy du port
        HelloService port = svc.getPort(HelloService.class);

        // Configurer WS-Security (UsernameToken) côté client
        Client client = ClientProxy.getClient(port);
        Map<String, Object> outProps = new HashMap<>();
        outProps.put("action", "UsernameToken");
        outProps.put("user", "student");
        outProps.put("passwordType", WSS4JConstants.PASSWORD_TEXT);
        outProps.put("passwordCallbackRef", new ClientPasswordCallback("student", "secret123"));

        WSS4JOutInterceptor wssOut = new WSS4JOutInterceptor(outProps);
        client.getOutInterceptors().add(wssOut);

        try {
            // Test 1: SayHello
            System.out.println("--- Test 1: SayHello (avec credentials) ---");
            String greeting = port.sayHello("SecureClient");
            System.out.println("✓ Réponse: " + greeting);

            // Test 2: FindPersonById
            System.out.println("\n--- Test 2: FindPersonById (avec credentials) ---");
            Person person = port.findPersonById("P-888");
            System.out.println("✓ ID: " + person.getId());
            System.out.println("✓ Nom: " + person.getName());
            System.out.println("✓ Âge: " + person.getAge());

            System.out.println("\n✓ Tests réussis avec authentification !");
        } catch (Exception e) {
            System.err.println("✗ Erreur: " + e.getMessage());
            e.printStackTrace();
        }
    }

    /**
     * Callback pour fournir le mot de passe au client
     */
    static class ClientPasswordCallback implements CallbackHandler {
        private final String username;
        private final String password;

        public ClientPasswordCallback(String username, String password) {
            this.username = username;
            this.password = password;
        }

        @Override
        public void handle(Callback[] callbacks) throws IOException, UnsupportedCallbackException {
            for (Callback cb : callbacks) {
                if (cb instanceof WSPasswordCallback pc) {
                    pc.setPassword(password);
                }
            }
        }
    }
}

