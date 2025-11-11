#!/bin/bash

# Script de démarrage pour le lab SOAP CXF
# Pour Linux/Mac/WSL

# Couleurs pour le terminal
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

clear

while true; do
    echo ""
    echo "╔══════════════════════════════════════════════════════╗"
    echo "║     SOAP CXF Service - Menu de Démarrage            ║"
    echo "╚══════════════════════════════════════════════════════╝"
    echo ""
    echo -e "${GREEN}Choisir une option:${NC}"
    echo ""
    echo "[1] Compiler le projet"
    echo "[2] Lancer le serveur (http://localhost:8080/services/hello)"
    echo "[3] Lancer le serveur sécurisé (http://localhost:8080/services/hello-secure)"
    echo "[4] Lancer le client Java"
    echo "[5] Lancer le client Java sécurisé"
    echo "[6] Lancer les tests JUnit"
    echo "[7] Ouvrir le WSDL dans le navigateur"
    echo "[8] Tout compiler et lancer le serveur"
    echo "[9] Quitter"
    echo ""
    read -p "Entrer votre choix (1-9): " choice

    case $choice in
        1)
            clear
            echo -e "${BLUE}=== Compilation du projet ===${NC}"
            echo ""
            mvn clean package -DskipTests
            echo ""
            read -p "Appuyer sur Entrée pour continuer..."
            clear
            ;;
        2)
            clear
            echo -e "${BLUE}=== Lancement du serveur non sécurisé ===${NC}"
            echo ""
            echo -e "${YELLOW}WSDL: http://localhost:8080/services/hello?wsdl${NC}"
            echo ""
            echo "Appuyez sur Ctrl+C pour arrêter le serveur."
            echo ""
            mvn exec:java@server
            ;;
        3)
            clear
            echo -e "${BLUE}=== Lancement du serveur sécurisé ===${NC}"
            echo ""
            echo -e "${YELLOW}WSDL: http://localhost:8080/services/hello-secure?wsdl${NC}"
            echo -e "${YELLOW}Credentials: student / secret123${NC}"
            echo ""
            echo "Appuyez sur Ctrl+C pour arrêter le serveur."
            echo ""
            mvn exec:java@secure-server
            ;;
        4)
            clear
            echo -e "${BLUE}=== Lancement du client Java (non sécurisé) ===${NC}"
            echo ""
            echo "Assurez-vous que le serveur est lancé (option 2)"
            echo ""
            mvn exec:java@client
            echo ""
            read -p "Appuyer sur Entrée pour continuer..."
            clear
            ;;
        5)
            clear
            echo -e "${BLUE}=== Lancement du client Java (sécurisé) ===${NC}"
            echo ""
            echo "Assurez-vous que le serveur sécurisé est lancé (option 3)"
            echo ""
            mvn exec:java@client-secure
            echo ""
            read -p "Appuyer sur Entrée pour continuer..."
            clear
            ;;
        6)
            clear
            echo -e "${BLUE}=== Exécution des tests JUnit ===${NC}"
            echo ""
            echo "Assurez-vous que le serveur est lancé (option 2)"
            echo ""
            mvn test
            echo ""
            read -p "Appuyer sur Entrée pour continuer..."
            clear
            ;;
        7)
            clear
            echo -e "${BLUE}=== Ouverture du WSDL dans le navigateur ===${NC}"
            echo ""
            if command -v xdg-open &> /dev/null; then
                xdg-open "http://localhost:8080/services/hello?wsdl"
            elif command -v open &> /dev/null; then
                open "http://localhost:8080/services/hello?wsdl"
            else
                echo "Impossible d'ouvrir le navigateur automatiquement."
            fi
            echo -e "${YELLOW}URL: http://localhost:8080/services/hello?wsdl${NC}"
            echo ""
            read -p "Appuyer sur Entrée pour continuer..."
            clear
            ;;
        8)
            clear
            echo -e "${BLUE}=== Compilation et lancement du serveur ===${NC}"
            echo ""
            mvn clean package -DskipTests
            if [ $? -ne 0 ]; then
                echo -e "${RED}Erreur lors de la compilation!${NC}"
                echo ""
                read -p "Appuyer sur Entrée pour continuer..."
                clear
                continue
            fi
            echo ""
            echo -e "${BLUE}=== Serveur lancé ===${NC}"
            echo ""
            echo -e "${YELLOW}WSDL: http://localhost:8080/services/hello?wsdl${NC}"
            echo ""
            echo "Appuyez sur Ctrl+C pour arrêter le serveur."
            echo ""
            mvn exec:java@server
            ;;
        9)
            echo ""
            echo -e "${GREEN}Au revoir!${NC}"
            echo ""
            exit 0
            ;;
        *)
            clear
            echo -e "${RED}Choix invalide! Veuillez entrer un nombre entre 1 et 9.${NC}"
            echo ""
            read -p "Appuyer sur Entrée pour continuer..."
            clear
            ;;
    esac
done

