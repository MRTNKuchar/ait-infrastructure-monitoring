#!/bin/bash
# ============================================================================
# SNMP DAEMON CONFIGURATION SCRIPT
# ============================================================================
# Popis: Automatická instalace a konfigurace SNMP démona s SNMPv3
# Autor: Martin Kuchař
# Použití: sudo bash configure-snmp.sh
# ============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Kontrola root
if [ "$EUID" -ne 0 ]; then 
    print_error "Spusťte jako root (sudo)"
    exit 1
fi

print_info "Konfigurace SNMP démona..."

# ============================================================================
# INSTALACE
# ============================================================================

print_info "Instaluji SNMP balíčky..."

if command -v apt &> /dev/null; then
    apt update
    apt install -y snmpd snmp libsnmp-dev
elif command -v dnf &> /dev/null; then
    dnf install -y net-snmp net-snmp-utils
else
    print_error "Nepodporovaný package manager"
    exit 1
fi

# ============================================================================
# KONFIGURACE SNMPv3
# ============================================================================

print_info "Generuji SNMPv3 uživatele..."

# Uživatelské vstupy
SNMP_USER="monitoring_user"
AUTH_PASS=$(openssl rand -base64 12)
PRIV_PASS=$(openssl rand -base64 12)

print_info "SNMPv3 credentials:"
print_warning "Uživatel: $SNMP_USER"
print_warning "Auth Pass: $AUTH_PASS"
print_warning "Priv Pass: $PRIV_PASS"
print_warning "ULOŽTE SI TYTO ÚDAJE!"

# Backup konfigurace
cp /etc/snmp/snmpd.conf /etc/snmp/snmpd.conf.backup

# Nová konfigurace
cat > /etc/snmp/snmpd.conf << EOF
# Automaticky vygenerováno skriptem configure-snmp.sh
# $(date)

sysLocation    "UJEP DataCenter"
sysContact     admin@ujep.cz
sysServices    72

agentAddress udp:161

# SNMPv3 User
createUser $SNMP_USER SHA "$AUTH_PASS" AES "$PRIV_PASS"
rouser $SNMP_USER authpriv

# Monitoring
load   12 10 5
disk   /     15%
disk   /var  15%

proc   sshd  1  5
proc   rsyslog  1  1

# View
view   systemonly  included   .1.3.6.1.2.1.1
view   systemonly  included   .1.3.6.1.2.1.25
view   systemonly  included   .1.3.6.1.4.1.2021
EOF

print_info "Konfigurace vytvořena"

# ============================================================================
# RESTART SLUŽBY
# ============================================================================

print_info "Restartuji snmpd..."

systemctl restart snmpd
systemctl enable snmpd

# ============================================================================
# TEST
# ============================================================================

print_info "Testuji SNMP..."

sleep 2

if snmpwalk -v3 -u "$SNMP_USER" -l authPriv \
    -a SHA -A "$AUTH_PASS" \
    -x AES -X "$PRIV_PASS" \
    localhost .1.3.6.1.2.1.1.1 &>/dev/null; then
    print_info "✓ SNMP test úspěšný"
else
    print_error "✗ SNMP test selhal"
    exit 1
fi

# ============================================================================
# ULOŽENÍ CREDENTIALS
# ============================================================================

CRED_FILE="/root/snmp_credentials.txt"
cat > "$CRED_FILE" << EOF
SNMP Credentials
================
Datum: $(date)
Hostname: $(hostname -f)

User: $SNMP_USER
Auth Protocol: SHA-256
Auth Passphrase: $AUTH_PASS
Priv Protocol: AES-256
Priv Passphrase: $PRIV_PASS

Test command:
snmpwalk -v3 -u $SNMP_USER -l authPriv \\
    -a SHA -A "$AUTH_PASS" \\
    -x AES -X "$PRIV_PASS" \\
    $(hostname -f) .1.3.6.1.2.1.1
EOF

chmod 600 "$CRED_FILE"
print_info "Credentials uloženy do: $CRED_FILE"

print_info "========================================="
print_info "SNMP konfigurace dokončena!"
print_info "========================================="

exit 0
