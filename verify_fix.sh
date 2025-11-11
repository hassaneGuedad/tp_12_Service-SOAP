#!/bin/bash

# Script de vérification post-correction (Linux/Mac)

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║        Vérification de la Correction de Compilation          ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

cd "$(dirname "$0")"

echo "[1/4] Vérification du pom.xml..."
if grep -q "cxf-rt-ws-security" pom.xml; then
    echo "✓ cxf-rt-ws-security trouvé dans pom.xml"
else
    echo "✗ cxf-rt-ws-security NON trouvé!"
    exit 1
fi

echo ""
echo "[2/4] Vérification des fichiers sources..."
if grep -q "WSS4JInInterceptor" src/main/java/com/acme/cxf/SecureServer.java; then
    echo "✓ SecureServer.java OK"
else
    echo "✗ SecureServer.java a des problèmes"
    exit 1
fi

if grep -q "WSS4JOutInterceptor" src/main/java/com/acme/cxf/client/ClientSecureDemo.java; then
    echo "✓ ClientSecureDemo.java OK"
else
    echo "✗ ClientSecureDemo.java a des problèmes"
    exit 1
fi

echo ""
echo "[3/4] Nettoyage..."
mvn clean -q

echo ""
echo "[4/4] Compilation..."
if mvn clean compile -q 2>&1 | grep -i "build success"; then
    echo "✓ Compilation réussie!"
    echo ""
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                   ✅ TOUT OK!                               ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo ""
    echo "Prochaines étapes:"
    echo "  1. mvn clean package -DskipTests"
    echo "  2. mvn exec:java@server"
    echo "  3. mvn exec:java@client (autre terminal)"
    echo ""
    exit 0
else
    echo "✗ Erreur de compilation"
    exit 1
fi

