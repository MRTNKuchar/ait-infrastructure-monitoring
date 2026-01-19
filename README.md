# Monitoring Infrastructure - Bakalářská práce

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![LaTeX](https://img.shields.io/badge/Made%20with-LaTeX-1f425f.svg)](https://www.latex-project.org/)

**Autor:** Martin Kuchař  
**Škola:** Univerzita Jana Evangelisty Purkyně v Ústí nad Labem  
**Fakulta:** Přírodovědecká fakulta  
**Téma:** Architektura informačních technologií - Implementace a konfigurace dohledu a infrastruktury

---

## 📋 O projektu

Tento repozitář obsahuje **externí přílohy** k bakalářské práci zaměřené na návrh a implementaci komplexní monitorovací infrastruktury pro virtualizované prostředí.

## 🗂️ Struktura repozitáře

```
monitoring-infrastructure/
├── configs/                    # Konfigurační soubory
│   ├── snmp/                  # SNMP konfigurace
│   ├── zabbix/                # Zabbix agent konfigurace
│   ├── wazuh/                 # Wazuh agent konfigurace
│   ├── graylog/               # Graylog input konfigurace
│   ├── opnsense/              # OPNsense firewall pravidla
│   └── truenas/               # TrueNAS storage konfigurace
├── scripts/                   # Instalační a automatizační skripty
│   ├── install-zabbix-agent.sh
│   ├── install-wazuh-agent.sh
│   ├── configure-snmp.sh
│   └── deploy-monitoring.sh
├── zabbix-templates/          # Exporty Zabbix šablon
│   ├── linux-server-template.xml
│   ├── network-device-template.xml
│   └── custom-triggers.xml
├── api-docs/                  # API dokumentace
│   ├── zabbix-api-examples.md
│   ├── librenms-api-guide.md
│   └── wazuh-api-reference.md
└── README.md                  # Tento soubor
```

## 🚀 Rychlý start

### Předpoklady

- Ubuntu 22.04 LTS nebo novější
- Root nebo sudo přístup
- Připojení k internetu

### Instalace Zabbix agenta

```bash
cd scripts/
sudo bash install-zabbix-agent.sh
```

### Konfigurace SNMP

```bash
cd scripts/
sudo bash configure-snmp.sh
```

### Nasazení kompletního monitoringu

```bash
cd scripts/
sudo bash deploy-monitoring.sh
```

## 📁 Popis sekcí

### 1. Konfigurační soubory (`configs/`)

Obsahuje produkční konfigurace pro všechny monitorovací nástroje:

- **SNMP** - SNMPv2c a SNMPv3 konfigurace pro Linux servery
- **Zabbix** - Konfigurace agentů včetně custom parametrů
- **Wazuh** - SIEM konfigurace s FIM a log collection
- **Graylog** - Input konfigurace pro Syslog a GELF
- **OPNsense** - Firewall pravidla a VLAN konfigurace
- **TrueNAS** - ZFS pool a iSCSI/NFS nastavení

### 2. Instalační skripty (`scripts/`)

Automatizované skripty pro rychlé nasazení:

- `install-zabbix-agent.sh` - Instalace a konfigurace Zabbix agenta
- `install-wazuh-agent.sh` - Instalace Wazuh agenta pro SIEM
- `configure-snmp.sh` - Nastavení SNMP démona
- `deploy-monitoring.sh` - Komplexní nasazení všech nástrojů

### 3. Zabbix šablony (`zabbix-templates/`)

Exporty šablon pro monitoring:

- **Linux Server Template** - Monitoring CPU, RAM, Disk, Network
- **Network Device Template** - SNMP monitoring síťových zařízení
- **Custom Triggers** - Vlastní triggery a actions pro alerting

### 4. API dokumentace (`api-docs/`)

Praktické návody pro práci s API:

- **Zabbix API** - Příklady pro Python, Bash
- **LibreNMS API** - REST API pro správu zařízení
- **Wazuh API** - Správa agentů a dotazování na bezpečnostní události

## 🔧 Použité technologie

- **Monitoring:** Zabbix 6.4, LibreNMS
- **SIEM:** Wazuh 4.7
- **Log Management:** Graylog 5.1
- **Storage:** TrueNAS CORE (ZFS)
- **Firewall:** OPNsense 24.1
- **Protokoly:** SNMP v2c/v3, Syslog, GELF

## 📊 Monitorovaná infrastruktura

- 20+ Linux serverů (Ubuntu, Rocky Linux)
- 10+ síťových zařízení (OPNsense, switche)
- Virtualizační platforma Proxmox VE
- Úložiště TrueNAS s iSCSI a NFS

## 🛡️ Bezpečnost

- SNMPv3 s autentizací a šifrováním (SHA-256, AES-256)
- VLAN segmentace (Management, Monitoring, Production, DMZ)
- Firewall pravidla s least privilege principem
- TLS/SSL pro všechny webové rozhraní

## 📈 Monitoring metriky

### Systémové metriky
- CPU load average, utilization
- Memory usage (RAM, Swap)
- Disk space, IOPS, latency
- Network traffic, packet loss

### Bezpečnostní události
- File Integrity Monitoring (FIM)
- Rootkit detection
- Failed login attempts
- System call monitoring

### Logy
- Syslog (auth, system, application)
- Application logs
- Security events
- Audit logs

## 📖 Dokumentace práce

Kompletní bakalářská práce je dostupná v PDF formátu v releases sekci.

## 🤝 Příspěvky

Tento repozitář je součástí bakalářské práce a slouží primárně jako dokumentace implementace. Pull requesty jsou vítány pro:

- Opravy chyb v konfiguracích
- Vylepšení instalačních skriptů
- Doplnění API dokumentace
- Nové Zabbix šablony

## 📝 Licence

Tento projekt je licencován pod MIT licencí - viz [LICENSE](LICENSE) soubor.

## 👤 Kontakt

**Martin Kuchař**  
Email: martin.kuchar@student.ujep.cz  
LinkedIn: [linkedin.com/in/martinkuchar](https://linkedin.com/in/martinkuchar)

## 🙏 Poděkování

Děkuji vedoucímu práce za odborné vedení a všem open-source komunitám za vynikající nástroje:

- [Zabbix](https://www.zabbix.com/)
- [LibreNMS](https://www.librenms.org/)
- [Wazuh](https://wazuh.com/)
- [Graylog](https://www.graylog.org/)
- [TrueNAS](https://www.truenas.com/)
- [OPNsense](https://opnsense.org/)

---

⭐ Pokud vám tento projekt pomohl, dejte mu prosím hvězdičku!
