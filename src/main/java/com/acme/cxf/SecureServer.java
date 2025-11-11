// Java
package com.acme.cxf;

import com.acme.cxf.impl.HelloServiceImpl;
import org.apache.cxf.jaxws.JaxWsServerFactoryBean;
import org.apache.cxf.ws.security.wss4j.WSS4JInInterceptor;

import java.util.HashMap;
import java.util.Map;

public class SecureServer {
    public static void main(String[] args) {
        String address = "http://localhost:8080/services/hello";

        JaxWsServerFactoryBean factory = new JaxWsServerFactoryBean();
        factory.setServiceClass(HelloServiceImpl.class);
        factory.setAddress(address);

        // Propriétés WSS4J pour accepter UsernameToken
        Map<String, Object> inProps = new HashMap<>();
        inProps.put("action", "UsernameToken");
        inProps.put("passwordType", "PasswordText");
        inProps.put("passwordCallbackClass", "com.acme.cxf.WSPasswordCallbackHandler");

        factory.getInInterceptors().add(new WSS4JInInterceptor(inProps));
        factory.create();

        System.out.println("WSDL: " + address + "?wsdl");
    }
}
