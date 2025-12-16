#!/bin/bash
# ==============================================
# Script de Instalación - GitHub Actions Runner
# ==============================================
# Uso: ./setup-runner.sh <REPO_URL> <TOKEN>

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}  Instalador de GitHub Actions Runner    ${NC}"
echo -e "${GREEN}=========================================${NC}"

# Verificar argumentos
if [ -z "$1" ] || [ -z "$2" ]; then
    echo -e "${RED}Error: Faltan argumentos${NC}"
    echo ""
    echo "Uso: $0 <REPO_URL> <TOKEN>"
    echo ""
    echo "Ejemplo:"
    echo "  $0 https://github.com/usuario/repo ABC123TOKEN"
    echo ""
    echo "Obtén el TOKEN en:"
    echo "  GitHub → Settings → Actions → Runners → New self-hosted runner"
    exit 1
fi

REPO_URL=$1
TOKEN=$2
RUNNER_VERSION="2.311.0"
RUNNER_DIR="$HOME/actions-runner"

# Verificar requisitos
echo -e "\n${YELLOW}[1/6] Verificando requisitos...${NC}"
command -v curl >/dev/null 2>&1 || { echo -e "${RED}curl es requerido${NC}"; exit 1; }
command -v docker >/dev/null 2>&1 || { echo -e "${RED}docker es requerido${NC}"; exit 1; }
echo -e "${GREEN}✓ Requisitos verificados${NC}"

# Crear directorio
echo -e "\n${YELLOW}[2/6] Creando directorio del runner...${NC}"
mkdir -p "$RUNNER_DIR"
cd "$RUNNER_DIR"
echo -e "${GREEN}✓ Directorio creado: $RUNNER_DIR${NC}"

# Descargar runner
echo -e "\n${YELLOW}[3/6] Descargando runner v${RUNNER_VERSION}...${NC}"
RUNNER_FILE="actions-runner-linux-x64-${RUNNER_VERSION}.tar.gz"
if [ ! -f "$RUNNER_FILE" ]; then
    curl -o "$RUNNER_FILE" -L \
        "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/${RUNNER_FILE}"
    echo -e "${GREEN}✓ Runner descargado${NC}"
else
    echo -e "${GREEN}✓ Runner ya existe, omitiendo descarga${NC}"
fi

# Extraer
echo -e "\n${YELLOW}[4/6] Extrayendo archivos...${NC}"
tar xzf "$RUNNER_FILE"
echo -e "${GREEN}✓ Archivos extraídos${NC}"

# Configurar
echo -e "\n${YELLOW}[5/6] Configurando runner...${NC}"
./config.sh --url "$REPO_URL" --token "$TOKEN" --unattended --replace --labels "production,linux,docker"
echo -e "${GREEN}✓ Runner configurado${NC}"

# Instalar servicio
echo -e "\n${YELLOW}[6/6] Instalando como servicio...${NC}"
sudo ./svc.sh install
sudo ./svc.sh start
echo -e "${GREEN}✓ Servicio instalado e iniciado${NC}"

# Verificar estado
echo -e "\n${GREEN}=========================================${NC}"
echo -e "${GREEN}  ¡Instalación Completada!               ${NC}"
echo -e "${GREEN}=========================================${NC}"
echo ""
echo "Estado del servicio:"
sudo ./svc.sh status
echo ""
echo -e "Comandos útiles:"
echo -e "  ${YELLOW}sudo ./svc.sh status${NC}  - Ver estado"
echo -e "  ${YELLOW}sudo ./svc.sh stop${NC}    - Detener"
echo -e "  ${YELLOW}sudo ./svc.sh start${NC}   - Iniciar"
echo -e "  ${YELLOW}cat _diag/*.log${NC}       - Ver logs"
echo ""
echo -e "${GREEN}El runner está listo para recibir jobs!${NC}"
