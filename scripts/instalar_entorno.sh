#!/bin/bash

# Script interactivo paso a paso para aprovisionar entorno de desarrollo en Ubuntu/Debian Linux.
# Adaptación de instalar_entorno.sh (macOS/Homebrew) a apt + NodeSource.
# Metodología CPMAI + Premortem. Mantener interactividad una-a-una antes de modificar el sistema.

# Colores para salida en terminal
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}======================================================================${NC}"
echo -e "${BLUE}  INSTALADOR PASO A PASO: APT + REQUISITOS CLI (UBUNTU/DEBIAN)        ${NC}"
echo -e "${BLUE}======================================================================${NC}"
echo -e "Este script te guiará de forma interactiva y paso a paso para configurar"
echo -e "tu entorno de desarrollo en Linux (Ubuntu/Debian).\n"

# Premortem Gate: requerir sudo explícito desde el inicio (no pedirá por cada paso)
if ! sudo -v &>/dev/null; then
    echo -e "${RED}✗ Se requieren privilegios de administrador (sudo). Ejecuta con un usuario con permisos sudo.${NC}"
    exit 1
fi

pausa() {
    echo -e "\n${YELLOW}Presiona [ENTER] para continuar al siguiente paso o [Ctrl+C] para cancelar...${NC}"
    read -r
}

# ------------------------------------------------------------------------------
# PASO 1: Compiladores y herramientas base (equiv. Xcode Command Line Tools)
# ------------------------------------------------------------------------------
echo -e "${GREEN}[PASO 1/5] Verificación de build tools (build-essential, pkg-config)...${NC}"
if dpkg -s build-essential &>/dev/null; then
    echo -e "✓ build-essential ya está instalado."
else
    echo -e "Instalando compiladores y herramientas de desarrollo básicas..."
    sudo apt-get update
    sudo apt-get install -y build-essential pkg-config
fi
pausa

# ------------------------------------------------------------------------------
# PASO 2: Actualizar catálogos y paquetes del sistema (equiv. brew update)
# ------------------------------------------------------------------------------
echo -e "${GREEN}[PASO 2/5] Actualización del índice de paquetes (apt)...${NC}"
echo -e "Actualizando catálogos..."
sudo apt-get update
echo -e "✓ Catálogos actualizados correctamente."
pausa

# ------------------------------------------------------------------------------
# PASO 3: Git y herramientas de red
# ------------------------------------------------------------------------------
echo -e "${GREEN}[PASO 3/5] Instalando Git y herramientas de red...${NC}"

# A) Git
if command -v git &>/dev/null; then
    echo -e "✓ Git ya está instalado: $(git --version)"
else
    echo -e "Instalando Git vía apt..."
    sudo apt-get install -y git
fi

# B) Curl, wget, ca-certificates
if command -v curl &>/dev/null; then
    echo -e "✓ Curl ya está instalado."
else
    echo -e "Instalando Curl y utilidades de red..."
    sudo apt-get install -y curl wget ca-certificates gnupg
fi
pausa

# ------------------------------------------------------------------------------
# PASO 4: Node.js vía NodeSource (mejor que el node de apt, que suele ser viejo)
# Node 24 = Active LTS en 2026 (EOL 2028). Node 22 = Maintenance LTS (EOL 2027).
# ------------------------------------------------------------------------------
echo -e "${GREEN}[PASO 4/5] Instalando Node.js (decisión de stack)...${NC}"

# Si ya tienes node (cualquier versión), reportar y no reinstalar a ciegas.
if command -v node &>/dev/null; then
    echo -e "✓ Node.js ya está instalado: $(node --version) — manteniendo versión existente."
else
    echo -e "Para Node.js en Ubuntu/Debian se recomienda el repositorio NodeSource."
    echo -e "${YELLOW}Opciones:${NC}"
    echo -e "  a) Node 24 Active LTS vía NodeSource (recomendado, EOL 2028) [default]"
    echo -e "  b) Node del repositorio de Ubuntu (versión oficial de la distro)"
    echo -e "  c) Omitir (ya lo gestiono con nvm/n/fnm)"
    read -r -p "¿Qué prefieres? [a/b/c]: " ELECCION_NODE
    ELECCION_NODE=${ELECCION_NODE:-a}

    case "$ELECCION_NODE" in
        a|A)
            echo -e "Instalando Node 24 Active LTS vía NodeSource..."
            curl -fsSL https://deb.nodesource.com/setup_24.x | sudo -E bash -
            sudo apt-get install -y nodejs
            ;;
        b|B)
            echo -e "Instalando Node y npm desde el repo de Ubuntu..."
            sudo apt-get install -y nodejs npm
            ;;
        c|C)
            echo -e "${YELLOW}Node omitido. Asegúrate de tenerlo en tu PATH antes de usar el CLI.${NC}"
            ;;
        *)
            echo -e "${RED}Opción no válida. Omitiendo Node.${NC}"
            ;;
    esac
fi
pausa

# ------------------------------------------------------------------------------
# PASO 5: Verificación final del entorno
# ------------------------------------------------------------------------------
echo -e "${GREEN}[PASO 5/5] Resumen de verificación final...${NC}"

echo -e "\n--- ESTADO DEL ENTORNO ---"
if dpkg -s build-essential &>/dev/null; then echo -e "build-essential: ${GREEN}INSTALADO${NC}"; else echo -e "build-essential: ${RED}NO INSTALADO${NC}"; fi
if command -v git &>/dev/null; then echo -e "Git:            ${GREEN}INSTALADO${NC} ($(git --version))"; else echo -e "Git:            ${RED}NO INSTALADO${NC}"; fi
if command -v curl &>/dev/null; then echo -e "Curl:           ${GREEN}INSTALADO${NC}"; else echo -e "Curl:           ${RED}NO INSTALADO${NC}"; fi
if command -v node &>/dev/null; then echo -e "Node.js:        ${GREEN}INSTALADO${NC} ($(node --version 2>/dev/null))"; else echo -e "Node.js:        ${RED}NO INSTALADO${NC}"; fi
if command -v npm &>/dev/null; then echo -e "npm:            ${GREEN}INSTALADO${NC} ($(npm --version 2>/dev/null))"; else echo -e "npm:            ${RED}NO INSTALADO${NC}"; fi

echo -e "\n${BLUE}======================================================================${NC}"
echo -e "  ¡CONFIGURACIÓN COMPLETADA!                                            "
echo -e "${BLUE}======================================================================${NC}"
echo -e "Tu sistema Linux está listo. Tienes las herramientas base para operar.\n"
