#!/bin/bash
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # Pas de couleur (Reset)

draw_banner() {
    clear
    echo -e "${BLUE}${BOLD}"
    echo "  █████╗ ██████╗ ██████╗ ███████╗██████╗  █████╗ "
    echo " ██╔══██╗██╔══██╗██╔══██╗██╔════╝██╔══██╗██╔══██╗"
    echo " ███████║██████╔╝██████╔╝█████╗  ██████╔╝███████║"
    echo " ██╔══██║██╔══██╗██╔══██╗██╔══╝  ██╔══██╗██╔══██║"
    echo " ██║  ██║██║  ██║██║  ██║███████╗██║  ██║██║  ██║"
    echo " ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝"
    echo -e "${CYAN}"
    echo " ██╗     ██╗███╗   ██╗██╗   ██╗██╗  ██╗"
    echo " ██║     ██║████╗  ██║██║   ██║╚██╗██╔╝"
    echo " ██║     ██║██╔██╗ ██║██║   ██║ ╚███╔╝ "
    echo " ██║     ██║██║╚██╗██║██║   ██║ ██╔██╗ "
    echo " ███████╗██║██║ ╚████║╚██████╔╝██╔╝ ██╗"
    echo "╚══════╝╚═╝╚═╝  ╚═══╝ ╚═════╝ ╚═╝  ╚═╝"
    echo -e "${NC}"
}

install_docker(){
    if [ "$EUID" -ne 0 ]; then 
        echo "Veuillez exécuter ce script en tant que root (ou avec sudo)."
        exit 1
    fi

    echo "Activation des dépôts community..."
    sed -i 's/^#\(.*\/community\)/\1/' /etc/apk/repositories

    echo "Mise à jour du système..."
    apk update && apk upgrade

    echo "Installation de Docker et Docker-Compose..."
    apk add docker docker-cli-compose

    echo "Configuration du service Docker..."
    rc-service docker start
    rc-update add docker boot

    USER_TO_ADD=${SUDO_USER:-$(whoami)}
    if [ "$USER_TO_ADD" != "root" ]; then
        echo "Ajout de l'utilisateur $USER_TO_ADD au groupe docker..."
        addgroup "$USER_TO_ADD" docker
    else
        echo "Note: Vous êtes en root, n'oubliez pas d'ajouter votre utilisateur perso manuellement si besoin : addgroup <user> docker"
    fi

    echo "Installation des dépendances VS Code..."
    apk add --no-cache bash curl tar gzip ca-certificates libstdc++ libgcc libc6-compat gcompat git
    update-ca-certificates

    echo "Configuration de SSH pour VS Code..."
    SSHD_CONFIG="/etc/ssh/sshd_config"

    # On s'assure que les paramètres sont présents ou on les ajoute
    if ! grep -q "AllowTcpForwarding yes" "$SSHD_CONFIG"; then
        echo "AllowTcpForwarding yes" >> "$SSHD_CONFIG"
    fi

    if ! grep -q "GatewayPorts yes" "$SSHD_CONFIG"; then
        echo "GatewayPorts yes" >> "$SSHD_CONFIG"
    fi

    rc-service sshd restart

    printf "${GREEN}=== Installation terminée avec succès ! ===${NC}\n"
}

main() {
    draw_banner
    install_docker
    reboot
}

main