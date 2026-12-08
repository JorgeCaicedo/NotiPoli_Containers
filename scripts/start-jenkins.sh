#!/usr/bin/env bash
# start-jenkins.sh
# Script para iniciar Jenkins moderno (LTS con Java 21) + Docker CLI + Compose v2 + Node 22 + jq + bc
# Migración del script PowerShell original (start-jenkins.ps1) para macOS.

set -euo pipefail

# Colores
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
GRAY='\033[0;90m'
NC='\033[0m' # sin color

info() { echo -e "${CYAN}=================================================${NC}"; }
ok()   { echo -e "${GREEN}[OK] $*${NC}"; }
warn() { echo -e "${YELLOW}[INFO] $*${NC}"; }
err()  { echo -e "${RED}[ERROR] $*${NC}" >&2; }
gray() { echo -e "${GRAY}$*${NC}"; }

info
echo -e "${CYAN}  Iniciando Servidor de Integración Continua: Jenkins${NC}"
info

# ---------------------------------------------------------------
# 1. Verificar Docker
# ---------------------------------------------------------------
if ! docker info >/dev/null 2>&1; then
    err "Docker Desktop no está corriendo."
    echo -e "  ${GRAY}Ábrelo manualmente: open -a Docker${NC}"
    exit 1
fi
ok "Docker está activo."

# ---------------------------------------------------------------
# 2. Verificar/Limpiar contenedor existente
# ---------------------------------------------------------------
if [ -n "$(docker ps -a --filter "name=jenkins-notipoli" -q)" ]; then
    warn "Limpiando contenedor previo..."
    docker stop jenkins-notipoli >/dev/null
    docker rm jenkins-notipoli >/dev/null
fi

# ---------------------------------------------------------------
# 3. Lanzar Jenkins moderno (jenkins/jenkins:lts-jdk21)
# ---------------------------------------------------------------
gray "Iniciando contenedor Jenkins (jenkins/jenkins:lts-jdk21)..."
docker run -d \
  --name jenkins-notipoli \
  -p 8080:8080 \
  -p 50000:50000 \
  -v jenkins_home:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  jenkins/jenkins:lts-jdk21 >/dev/null

# Esperar a que el contenedor esté corriendo y apt disponible
gray "Esperando a que el contenedor esté listo..."
attempts=0
ready=0
running="false"
while [ "$attempts" -lt 30 ]; do
    sleep 2
    attempts=$((attempts+1))
    running="$(docker inspect -f '{{.State.Running}}' jenkins-notipoli 2>/dev/null || true)"
    if [ "$running" = "true" ]; then
        if docker exec jenkins-notipoli sh -c "command -v apt-get >/dev/null 2>&1 && echo ok" 2>/dev/null | grep -q ok; then
            ready=1
            break
        fi
    fi
done
if [ "$ready" -ne 1 ]; then
    err "El contenedor no estuvo listo a tiempo."
    docker logs jenkins-notipoli --tail 30 || true
    exit 1
fi

# ---------------------------------------------------------------
# 4. Configurar herramientas dentro del contenedor
# ---------------------------------------------------------------
gray "Configurando Docker CLI, Compose v2, Node 22, jq, bc y permisos..."

cat <<'EOF' | docker exec -i -u root jenkins-notipoli bash -s
set -e

# Dependencias base
apt-get update
apt-get install -y --no-install-recommends ca-certificates curl gnupg lsb-release jq bc bash git

# Cliente Docker + Compose v2 (NO el daemon: se usa el socket del host)
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

CODENAME="$(. /etc/os-release && echo "$VERSION_CODENAME")"
ARCH="$(dpkg --print-architecture)"
echo "deb [arch=${ARCH} signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian ${CODENAME} stable" > /etc/apt/sources.list.d/docker.list

apt-get update
apt-get install -y --no-install-recommends docker-ce-cli docker-compose-plugin

# Node 22
curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt-get install -y nodejs

# Añadir el usuario jenkins al grupo root o dar permisos explicitos al socket
chmod 666 /var/run/docker.sock
usermod -aG root jenkins || true
EOF

# ---------------------------------------------------------------
# 5. Pre-descargar curlimages/curl (para el smoke test con contenedor efímero)
# ---------------------------------------------------------------
gray "Pre-descargando curlimages/curl..."
docker exec jenkins-notipoli docker pull curlimages/curl:latest >/dev/null

# ---------------------------------------------------------------
# 6. Esperar a que Jenkins genere la contraseña inicial
# ---------------------------------------------------------------
gray "Esperando a que Jenkins genere la contraseña inicial..."
attempts=0
max_attempts=30
password=""

while [ "$attempts" -lt "$max_attempts" ]; do
    sleep 3
    attempts=$((attempts+1))
    password="$(docker exec jenkins-notipoli sh -c "cat /var/jenkins_home/secrets/initialAdminPassword 2>/dev/null" || true)"
    if [ -n "$password" ]; then
        break
    fi
    printf "."
done

# ---------------------------------------------------------------
# 7. Resultado
# ---------------------------------------------------------------
echo ""
echo ""
info
if [ -n "$password" ]; then
    ok "CONTRASEÑA ENCONTRADA:"
    echo "$password"
else
    warn "No se pudo leer el archivo de contraseña automáticamente."
    echo -e "  ${GRAY}Ejecuta manualmente: docker exec jenkins-notipoli cat /var/jenkins_home/secrets/initialAdminPassword${NC}"
fi
info

gray "Jenkins disponible en: http://localhost:8080"
