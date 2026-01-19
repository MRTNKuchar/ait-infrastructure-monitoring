#!/bin/bash
# ============================================================================
# ZABBIX AGENT 2 INSTALLATION SCRIPT
# ============================================================================
# Popis: Automatická instalace a konfigurace Zabbix Agent 2 na Ubuntu/Debian
# Autor: Martin Kuchař
# Použití: sudo bash install-zabbix-agent.sh
# ============================================================================

set -e  # Exit při chybě

# Barvy pro output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Funkce pro barevný výstup
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Kontrola root přístupu
if [ "$EUID" -ne 0 ]; then 
    print_error "Tento skript musí být spuštěn jako root (sudo)"
    exit 1
fi

# ============================================================================
# KONFIGURACE
# ============================================================================

ZABBIX_SERVER_IP="192.168.20.10"
HOSTNAME=$(hostname -f)

print_info "Začínám instalaci Zabbix Agent 2..."
print_info "Zabbix Server: $ZABBIX_SERVER_IP"
print_info "Hostname: $HOSTNAME"

# ============================================================================
# DETEKCE OS
# ============================================================================

print_info "Detekuji operační systém..."

if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
    VER=$VERSION_ID
    print_info "OS: $OS $VER"
else
    print_error "Nelze detekovat OS"
    exit 1
fi

# ============================================================================
# INSTALACE ZABBIX REPOZITÁŘE
# ============================================================================

print_info "Přidávám Zabbix repozitář..."

case $OS in
    ubuntu|debian)
        ZABBIX_RELEASE="https://repo.zabbix.com/zabbix/6.4/ubuntu/pool/main/z/zabbix-release/zabbix-release_6.4-1+ubuntu22.04_all.deb"
        
        wget -q $ZABBIX_RELEASE -O /tmp/zabbix-release.deb
        dpkg -i /tmp/zabbix-release.deb
        apt update
        ;;
    rocky|centos|rhel)
        ZABBIX_RELEASE="https://repo.zabbix.com/zabbix/6.4/rhel/8/x86_64/zabbix-release-6.4-1.el8.noarch.rpm"
        
        rpm -Uvh $ZABBIX_RELEASE
        dnf clean all
        ;;
    *)
        print_error "Nepodporovaný OS: $OS"
        exit 1
        ;;
esac

print_info "Zabbix repozitář přidán"

# ============================================================================
# INSTALACE ZABBIX AGENT 2
# ============================================================================

print_info "Instaluji Zabbix Agent 2..."

case $OS in
    ubuntu|debian)
        apt install -y zabbix-agent2
        ;;
    rocky|centos|rhel)
        dnf install -y zabbix-agent2
        ;;
esac

print_info "Zabbix Agent 2 nainstalován"

# ============================================================================
# KONFIGURACE AGENTA
# ============================================================================

print_info "Konfiguruji Zabbix Agent 2..."

# Backup původní konfigurace
cp /etc/zabbix/zabbix_agent2.conf /etc/zabbix/zabbix_agent2.conf.backup

# Konfigurace
cat > /etc/zabbix/zabbix_agent2.conf << EOF
# Automaticky vygenerováno skriptem install-zabbix-agent.sh

Server=$ZABBIX_SERVER_IP
ServerActive=$ZABBIX_SERVER_IP
Hostname=$HOSTNAME

ListenPort=10050
ListenIP=0.0.0.0

BufferSize=100
BufferSend=5
Timeout=30

LogFile=/var/log/zabbix/zabbix_agent2.log
LogFileSize=10
DebugLevel=3

# User Parameters
UserParameter=http.connections,ss -tan | grep ':80\|:443' | wc -l
UserParameter=disk.free.percent[*],df -h \$1 | awk 'NR==2 {print \$5}' | sed 's/%//'

EOF

print_info "Konfigurace dokončena"

# ============================================================================
# FIREWALL KONFIGURACE
# ============================================================================

print_info "Konfiguruji firewall..."

if command -v ufw &> /dev/null; then
    # Ubuntu/Debian - UFW
    ufw allow 10050/tcp comment 'Zabbix Agent'
    print_info "UFW pravidlo přidáno"
elif command -v firewall-cmd &> /dev/null; then
    # Rocky/RHEL - firewalld
    firewall-cmd --permanent --add-port=10050/tcp
    firewall-cmd --reload
    print_info "Firewalld pravidlo přidáno"
else
    print_warning "Firewall není detekován, přeskakuji konfiguraci"
fi

# ============================================================================
# SPUŠTĚNÍ SLUŽBY
# ============================================================================

print_info "Spouštím Zabbix Agent 2..."

systemctl daemon-reload
systemctl restart zabbix-agent2
systemctl enable zabbix-agent2

# ============================================================================
# OVĚŘENÍ
# ============================================================================

print_info "Ověřuji instalaci..."

sleep 2

if systemctl is-active --quiet zabbix-agent2; then
    print_info "✓ Zabbix Agent 2 běží"
else
    print_error "✗ Zabbix Agent 2 neběží"
    print_error "Zkontrolujte logy: journalctl -u zabbix-agent2 -n 50"
    exit 1
fi

# ============================================================================
# VÝSLEDEK
# ============================================================================

print_info "========================================="
print_info "Instalace dokončena!"
print_info "========================================="
print_info "Hostname: $HOSTNAME"
print_info "Zabbix Server: $ZABBIX_SERVER_IP"
print_info "Port: 10050"
print_info ""
print_info "Další kroky:"
print_info "1. Přidejte tento host v Zabbix GUI:"
print_info "   Configuration -> Hosts -> Create host"
print_info "2. Přiřaďte šablonu: Linux by Zabbix agent"
print_info "3. Test z Zabbix serveru:"
print_info "   zabbix_get -s $HOSTNAME -k agent.ping"
print_info ""
print_info "Logy: tail -f /var/log/zabbix/zabbix_agent2.log"
print_info "========================================="

exit 0
