#!/bin/bash
# ============================================================
#
#   ██╗  ██╗ ██████╗ ███╗   ███╗███████╗██╗      █████╗ ██████╗
#   ██║  ██║██╔═══██╗████╗ ████║██╔════╝██║     ██╔══██╗██╔══██╗
#   ███████║██║   ██║██╔████╔██║█████╗  ██║     ███████║██████╔╝
#   ██╔══██║██║   ██║██║╚██╔╝██║██╔══╝  ██║     ██╔══██║██╔══██╗
#   ██║  ██║╚██████╔╝██║ ╚═╝ ██║███████╗███████╗██║  ██║██████╔╝
#   ╚═╝  ╚═╝ ╚═════╝ ╚═╝     ╚═╝╚══════╝╚══════╝╚═╝  ╚═╝╚═════╝
#
#            ██╗    ██╗ ██████╗ ██████╗ ██╗  ██╗███████╗
#            ██║    ██║██╔═══██╗██╔══██╗██║ ██╔╝██╔════╝
#            ██║ █╗ ██║██║   ██║██████╔╝█████╔╝ ███████╗
#            ██║███╗██║██║   ██║██╔══██╗██╔═██╗ ╚════██║
#            ╚███╔███╔╝╚██████╔╝██║  ██║██║  ██╗███████║
#             ╚══╝╚══╝  ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝
#
# ============================================================
#  "Petit bâton, grandes ambitions." 🥖
#  (Little stick, big ambitions.)
#
#  Because real sysadmins don't need a rack.
#  They need a USB port and a dream. 🇫🇷⚡
# ============================================================
#
#  Project  : HomelabWorks — Intel Stick Self-Hosted Stack
#  Author   : Samy Andre
#  YouTube  : https://www.youtube.com/@HomelabWorks
#  Version  : 1.2.0
#  OS       : Ubuntu Server 26.04 LTS
#
#  Services : Pi-Hole · Vaultwarden (HTTPS) · SearXNG
#             Uptime Kuma · Kavita · Portainer · Watchtower
#
#  Usage:
#    chmod +x homelab-setup.sh
#    sudo ./homelab-setup.sh
#
#  Pro tip : If it works, don't touch it.
#            If it doesn't, blame the network. 😄
#
# ============================================================

set -e  # exit on any error — comme un chef

# ── COLORS ───────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
NC='\033[0m'

# ── HELPERS ──────────────────────────────────────────────────
print_banner() {
  echo -e "${CYAN}"
  echo "  ╔═══════════════════════════════════════════════════════════╗"
  echo "  ║         🇫🇷  HOMELABWORKS — SETUP SCRIPT v1.2.0  ⚡       ║"
  echo "  ║      Pi-Hole · Vaultwarden · SearXNG · Kavita · more     ║"
  echo "  ║         by Samy Andre · youtube.com/@HomelabWorks         ║"
  echo "  ║                                                           ║"
  echo "  ║   \"Petit bâton, grandes ambitions.\" 🥖                    ║"
  echo "  ╚═══════════════════════════════════════════════════════════╝"
  echo -e "${NC}"
}

print_step() {
  echo -e "\n${CYAN}${BOLD}▶ $1${NC}"
}

print_success() {
  echo -e "${GREEN}  ✔ $1${NC}"
}

print_warning() {
  echo -e "${YELLOW}  ⚠ $1${NC}"
}

print_error() {
  echo -e "${RED}  ✘ $1${NC}"
}

print_info() {
  echo -e "${WHITE}  → $1${NC}"
}

# ── START ────────────────────────────────────────────────────
clear
print_banner

echo -e "${WHITE}  Bienvenue! This script will set up your full self-hosted"
echo -e "  homelab stack on your Intel Compute Stick STK2m364CC."
echo -e "  Sit back, grab a café, and let the magic happen. ☕${NC}\n"

sleep 2

# ── STEP 0: ROOT CHECK ───────────────────────────────────────
print_step "Vérification des permissions (checking permissions)..."
if [[ $EUID -ne 0 ]]; then
  print_error "Ce script doit être exécuté en root. (Run with sudo.)"
  print_info  "Run: sudo ./homelab-setup.sh"
  exit 1
fi
print_success "Root confirmed. On y va!"

# ── STEP 1: GET CONFIG FROM USER ─────────────────────────────
print_step "Configuration rapide avant de commencer..."
echo ""

read -rp "$(echo -e ${WHITE}"  → Enter your timezone (e.g. America/Chicago): "${NC})" TZ_INPUT
TZ_INPUT=${TZ_INPUT:-"America/Chicago"}

read -rsp "$(echo -e ${WHITE}"  → Set a Pi-Hole admin password: "${NC})" PIHOLE_PASS
echo ""

read -rsp "$(echo -e ${WHITE}"  → Confirm Pi-Hole password: "${NC})" PIHOLE_PASS_CONFIRM
echo ""

if [[ "$PIHOLE_PASS" != "$PIHOLE_PASS_CONFIRM" ]]; then
  print_error "Les mots de passe ne correspondent pas. Re-run the script."
  exit 1
fi

print_success "Configuration saved. Magnifique!"

# ── STEP 2: SYSTEM UPDATE ────────────────────────────────────
print_step "Mise à jour du système (updating packages)..."
apt-get update -qq && apt-get upgrade -y -qq
print_success "Système à jour. Très bien!"

# ── STEP 3: INSTALL DEPENDENCIES ─────────────────────────────
print_step "Installation des dépendances (installing dependencies)..."
apt-get install -y -qq \
  curl \
  git \
  ca-certificates \
  gnupg \
  ufw \
  htop \
  wget \
  openssl \
  net-tools
print_success "Dependencies installed. C'est parti!"

# ── STEP 4: INSTALL DOCKER ───────────────────────────────────
print_step "Installation de Docker..."
if command -v docker &>/dev/null; then
  print_warning "Docker is already installed. On passe!"
else
  curl -fsSL https://get.docker.com | sh
  print_success "Docker installed. Comme un chef!"
fi

REAL_USER=${SUDO_USER:-$USER}
usermod -aG docker "$REAL_USER" 2>/dev/null || true
print_success "User '$REAL_USER' added to docker group."

# ── STEP 5: FIX PORT 53 CONFLICT ────────────────────────────
print_step "Libération du port 53 (fixing systemd-resolved conflict)..."
if grep -q "^DNSStubListener=no" /etc/systemd/resolved.conf 2>/dev/null; then
  print_warning "Port 53 fix already applied. Déjà fait!"
else
  sed -i 's/#DNSStubListener=yes/DNSStubListener=no/' /etc/systemd/resolved.conf
  grep -q "DNSStubListener" /etc/systemd/resolved.conf || \
    echo "DNSStubListener=no" >> /etc/systemd/resolved.conf
  systemctl restart systemd-resolved
  print_success "Port 53 is free. Pi-Hole est prêt!"
fi

# ── STEP 6: CONFIGURE FIREWALL ───────────────────────────────
print_step "Configuration du pare-feu (UFW)..."
ufw --force reset > /dev/null 2>&1
ufw default deny incoming > /dev/null 2>&1
ufw default allow outgoing > /dev/null 2>&1
ufw allow ssh      > /dev/null 2>&1
ufw allow 53/tcp   > /dev/null 2>&1   # Pi-Hole DNS
ufw allow 53/udp   > /dev/null 2>&1   # Pi-Hole DNS
ufw allow 80/tcp   > /dev/null 2>&1   # Pi-Hole Web UI
ufw allow 8443/tcp > /dev/null 2>&1   # Vaultwarden HTTPS
ufw allow 3012/tcp > /dev/null 2>&1   # Vaultwarden WebSocket
ufw allow 8888/tcp > /dev/null 2>&1   # SearXNG
ufw allow 3001/tcp > /dev/null 2>&1   # Uptime Kuma
ufw allow 5000/tcp > /dev/null 2>&1   # Kavita
ufw allow 9000/tcp > /dev/null 2>&1   # Portainer
ufw --force enable > /dev/null 2>&1
print_success "Firewall configured. Le château est protégé! 🏰"

# ── STEP 7: DOCKER LOG ROTATION ──────────────────────────────
print_step "Protection de l'eMMC (Docker log rotation)..."
cat > /etc/docker/daemon.json <<EOF
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  }
}
EOF
systemctl restart docker
print_success "Log rotation set to 10MB / 3 files. L'eMMC dit merci!"

# ── STEP 8: CREATE DIRECTORY STRUCTURE ───────────────────────
print_step "Création de l'arborescence (directory structure)..."
HOMELAB_DIR="/home/$REAL_USER/homelab"
mkdir -p "$HOMELAB_DIR"/{pihole/etc-pihole,pihole/etc-dnsmasq.d}
mkdir -p "$HOMELAB_DIR"/vaultwarden/{data,ssl}
mkdir -p "$HOMELAB_DIR"/searxng/config
mkdir -p "$HOMELAB_DIR"/uptime-kuma/data
mkdir -p "$HOMELAB_DIR"/kavita/{config,books}
mkdir -p "$HOMELAB_DIR"/portainer/data
chown -R "$REAL_USER":"$REAL_USER" "$HOMELAB_DIR"
print_success "Directories created at $HOMELAB_DIR. Bien rangé!"

# ── STEP 9: FIX KAVITA BOOK FOLDER PERMISSIONS ───────────────
print_step "Fixing Kavita books folder permissions..."
chmod -R 755 "$HOMELAB_DIR/kavita/books"
print_success "Kavita books folder permissions set. Les livres sont libres! 📚"

# ── STEP 10: GENERATE SSL CERT FOR VAULTWARDEN ───────────────
print_step "Génération du certificat SSL pour Vaultwarden..."
SSL_DIR="$HOMELAB_DIR/vaultwarden/ssl"

if [[ -f "$SSL_DIR/vaultwarden.crt" && -f "$SSL_DIR/vaultwarden.key" ]]; then
  print_warning "SSL certificate already exists. On garde le même!"
else
  openssl req -x509 -nodes -days 3650 -newkey rsa:2048 \
    -keyout "$SSL_DIR/vaultwarden.key" \
    -out "$SSL_DIR/vaultwarden.crt" \
    -subj "/CN=vaultwarden" \
    > /dev/null 2>&1
  chmod 644 "$SSL_DIR/vaultwarden.crt"
  chmod 600 "$SSL_DIR/vaultwarden.key"
  chown -R "$REAL_USER":"$REAL_USER" "$SSL_DIR"
  print_success "SSL certificate generated (valid 10 years). Sécurisé! 🔐"
  print_info   "Browser will show a cert warning — click Advanced → Proceed."
fi

# ── STEP 11: WRITE DOCKER COMPOSE FILE ───────────────────────
print_step "Écriture du fichier docker-compose.yml..."
cat > "$HOMELAB_DIR/docker-compose.yml" << COMPOSE
# ============================================================
#  HOMELABWORKS — Docker Compose Stack
#  Project  : Intel Compute Stick STK2m364CC
#  Author   : Samy Andre
#  YouTube  : https://www.youtube.com/@HomelabWorks
#  OS       : Ubuntu Server 24.04 LTS
#  Version  : 1.2.0
#  Generated by homelab-setup.sh
#
#  "Petit bâton, grandes ambitions." 🥖, "Little stick, big ambitions." 🥖
# =========================================================================

services:

  # ── PI-HOLE ──────────────────────────────────────────────
  # Network-wide ad blocker.
  # Uses host networking to bind port 53 (DNS) directly.
  # Web UI: http://YOUR-STICK-IP/admin
  pihole:
    image: pihole/pihole:latest
    container_name: pihole
    network_mode: host
    environment:
      TZ: "${TZ_INPUT}"
      WEBPASSWORD: "${PIHOLE_PASS}"
      DNSMASQ_LISTENING: "all"
    volumes:
      - ./pihole/etc-pihole:/etc/pihole
      - ./pihole/etc-dnsmasq.d:/etc/dnsmasq.d
    restart: unless-stopped

  # ── VAULTWARDEN ──────────────────────────────────────────
  # Self-hosted Bitwarden-compatible password manager.
  # HTTPS enabled via self-signed SSL cert (auto-generated).
  # Vaultwarden binds HTTPS on port 80 internally (Rocket TLS).
  # Web UI : https://YOUR-STICK-IP:8443
  # App URL: https://YOUR-STICK-IP:8443
  # Browser will show cert warning — click Advanced → Proceed.
  # IMPORTANT: set SIGNUPS_ALLOWED to false after account setup!
  vaultwarden:
    image: vaultwarden/server:latest
    container_name: vaultwarden
    environment:
      TZ: "${TZ_INPUT}"
      WEBSOCKET_ENABLED: "true"
      SIGNUPS_ALLOWED: "true"
      ROCKET_TLS: '{certs="/ssl/vaultwarden.crt",key="/ssl/vaultwarden.key"}'
    volumes:
      - ./vaultwarden/data:/data
      - ./vaultwarden/ssl:/ssl
    ports:
      - "8443:80"
      - "3012:3012"
    restart: unless-stopped

  # ── SEARXNG ──────────────────────────────────────────────
  # Privacy-first self-hosted search engine.
  # Aggregates Google, Bing, DDG — zero tracking.
  # Web UI: http://YOUR-STICK-IP:8888
  searxng:
    image: searxng/searxng:latest
    container_name: searxng
    environment:
      - SEARXNG_BASE_URL=http://localhost:8888/
    volumes:
      - ./searxng/config:/etc/searxng
    ports:
      - "8888:8080"
    cap_drop:
      - ALL
    cap_add:
      - CHOWN
      - SETGID
      - SETUID
      - DAC_OVERRIDE
    restart: unless-stopped

  # ── UPTIME KUMA ──────────────────────────────────────────
  # Beautiful self-hosted monitoring dashboard.
  # Watches all services and alerts on downtime.
  # Web UI: http://YOUR-STICK-IP:3001
  uptime-kuma:
    image: jvmilazz0/kavita:latest
    container_name: uptime-kuma
    volumes:
      - ./uptime-kuma/data:/app/data
      - /var/run/docker.sock:/var/run/docker.sock
    ports:
      - "3001:3001"
    restart: unless-stopped

  # ── KAVITA ───────────────────────────────────────────────
  # Self-hosted book, manga and comic server.
  # Uses official kizaing image (no PUID/PGID complexity).
  # Upload books via WinSCP to:
  #   /home/${REAL_USER}/homelab/kavita/books/
  # In Kavita UI: Admin → Libraries → Add Library → /books
  # Run after upload: sudo chmod -R 755 ~/homelab/kavita/books
  # Then force rescan in Kavita UI if books don't appear.
  # Web UI: http://YOUR-STICK-IP:5000
  kavita:
    image: lscr.io/linuxserver/kavita:latest
    container_name: kavita
    environment:
      - TZ=${TZ_INPUT}
    volumes:
      - ./kavita/config:/config
      - /home/${REAL_USER}/homelab/kavita/books:/books
    ports:
      - "5000:5000"
    restart: unless-stopped

  # ── PORTAINER ────────────────────────────────────────────
  # Docker management UI — containers, logs, stats, all of it.
  # Web UI: http://YOUR-STICK-IP:9000
  portainer:
    image: portainer/portainer-ce:latest
    container_name: portainer
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
      - ./portainer/data:/data
    ports:
      - "9000:9000"
    restart: unless-stopped

  # ── WATCHTOWER ───────────────────────────────────────────
  # Silently auto-updates all containers daily at 4am.
  # No UI needed — set it and forget it.
  watchtower:
    image: containrrr/watchtower:latest
    container_name: watchtower
    environment:
      - TZ=${TZ_INPUT}
      - WATCHTOWER_CLEANUP=true
      - WATCHTOWER_SCHEDULE=0 0 4 * * *
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
    restart: unless-stopped
COMPOSE

chown "$REAL_USER":"$REAL_USER" "$HOMELAB_DIR/docker-compose.yml"
print_success "docker-compose.yml written. Le chef-d'œuvre est prêt!"

# ── STEP 12: PULL IMAGES ─────────────────────────────────────
print_step "Téléchargement des images Docker - Downloading Docker images (go grab that café ☕)..."
cd "$HOMELAB_DIR"
docker compose pull
print_success "All images pulled. Magnifique!"

# ── STEP 13: START THE STACK ─────────────────────────────────
print_step "Lancement de la stack — moment de vérité! 🚀"
docker compose up -d
print_success "Tous les conteneurs sont en marche. C'est beau!"

# ── STEP 14: VERIFY ──────────────────────────────────────────
print_step "Vérification des conteneurs (sanity check)..."
echo ""
docker ps --format "  {{.Names}}\t{{.Status}}\t{{.Ports}}" | column -t
echo ""

# ── DONE! ────────────────────────────────────────────────────
STICK_IP=$(hostname -I | awk '{print $1}')

echo -e "${GREEN}"
echo "  ╔═══════════════════════════════════════════════════════════╗"
echo "  ║          🎉  TOUT EST EN MARCHE! YOU'RE LIVE!  🎉         ║"
echo "  ║              Vive le self-hosting! 🇫🇷🚀                   ║"
echo "  ╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}"
echo -e "${WHITE}  Your services are available at:${NC}\n"
echo -e "${CYAN}  🕳️  Pi-Hole       ${WHITE}→ http://${STICK_IP}/admin${NC}"
echo -e "${CYAN}  🔐  Vaultwarden   ${WHITE}→ https://${STICK_IP}:8443${NC}  ${YELLOW}(accept the cert warning)${NC}"
echo -e "${CYAN}  🔍  SearXNG       ${WHITE}→ http://${STICK_IP}:8888${NC}"
echo -e "${CYAN}  📡  Uptime Kuma   ${WHITE}→ http://${STICK_IP}:3001${NC}"
echo -e "${CYAN}  📚  Kavita        ${WHITE}→ http://${STICK_IP}:5000${NC}  ${YELLOW}(add library: /books)${NC}"
echo -e "${CYAN}  🐳  Portainer     ${WHITE}→ http://${STICK_IP}:9000${NC}"
echo -e "${CYAN}  🔄  Watchtower    ${WHITE}→ En silence, comme un ninja 🥷${NC}"
echo ""
echo -e "${YELLOW}  ⚠  PROCHAINES ÉTAPES (Next Steps):${NC}"
echo -e "${WHITE}  1. Point your router's Primary DNS to  : ${CYAN}${STICK_IP}${NC}"
echo -e "${WHITE}  2. Disable IPv6 at router to prevent   : Pi-Hole bypass on mobile${NC}"
echo -e "${WHITE}  3. Vaultwarden                         : set SIGNUPS_ALLOWED=false after signup${NC}"
echo -e "${WHITE}  4. Kavita books                        : upload via WinSCP to${NC}"
echo -e "     ${CYAN}/home/${REAL_USER}/homelab/kavita/books/${NC}"
echo -e "${WHITE}     then chmod -R 755 that folder and force rescan in Kavita UI${NC}"
echo -e "${WHITE}  5. Log out and back in for Docker group : changes to take effect${NC}"
echo ""
echo -e "${CYAN}  📺 Subscribe for more: ${WHITE}https://www.youtube.com/@HomelabWorks${NC}"
echo ""
echo -e "${GREEN}  Bonne chance et happy self-hosting! 🥖⚡${NC}\n"
