# Zabbix API - Praktické příklady

## 📋 Úvod

Zabbix API umožňuje programatickou správu Zabbix serveru pomocí JSON-RPC protokolu.

**Base URL:** `http://zabbix-server/api_jsonrpc.php`

## 🔐 Autentizace

### Python příklad

```python
import requests
import json

ZABBIX_API_URL = "http://192.168.20.10/zabbix/api_jsonrpc.php"
ZABBIX_USER = "Admin"
ZABBIX_PASS = "zabbix"

# Přihlášení
auth_data = {
    "jsonrpc": "2.0",
    "method": "user.login",
    "params": {
        "user": ZABBIX_USER,
        "password": ZABBIX_PASS
    },
    "id": 1
}

response = requests.post(ZABBIX_API_URL, json=auth_data)
auth_token = response.json()['result']

print(f"Auth token: {auth_token}")
```

### Bash příklad

```bash
#!/bin/bash

ZABBIX_URL="http://192.168.20.10/zabbix/api_jsonrpc.php"
USERNAME="Admin"
PASSWORD="zabbix"

# Získání auth tokenu
AUTH_TOKEN=$(curl -s -X POST "$ZABBIX_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "method": "user.login",
    "params": {
      "user": "'$USERNAME'",
      "password": "'$PASSWORD'"
    },
    "id": 1
  }' | jq -r '.result')

echo "Auth token: $AUTH_TOKEN"
```

## 📊 Práce s hosty

### Přidání nového hosta

```python
# Python
host_data = {
    "jsonrpc": "2.0",
    "method": "host.create",
    "params": {
        "host": "web-server-01",
        "name": "Web Server 01",
        "interfaces": [{
            "type": 1,        # 1 = Zabbix agent
            "main": 1,
            "useip": 1,
            "ip": "192.168.30.15",
            "dns": "",
            "port": "10050"
        }],
        "groups": [{"groupid": "2"}],  # Linux servers
        "templates": [{"templateid": "10001"}]  # Linux by Zabbix agent
    },
    "auth": auth_token,
    "id": 2
}

response = requests.post(ZABBIX_API_URL, json=host_data)
result = response.json()
print(f"Host ID: {result['result']['hostids'][0]}")
```

### Seznam všech hostů

```python
# Python
hosts_data = {
    "jsonrpc": "2.0",
    "method": "host.get",
    "params": {
        "output": ["hostid", "host", "name", "status"],
        "selectInterfaces": ["ip"],
        "selectGroups": ["name"]
    },
    "auth": auth_token,
    "id": 3
}

response = requests.post(ZABBIX_API_URL, json=hosts_data)
hosts = response.json()['result']

for host in hosts:
    print(f"{host['name']} ({host['host']}) - IP: {host['interfaces'][0]['ip']}")
```

```bash
# Bash
curl -s -X POST "$ZABBIX_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "method": "host.get",
    "params": {
      "output": ["hostid", "host", "name"],
      "selectInterfaces": ["ip"]
    },
    "auth": "'$AUTH_TOKEN'",
    "id": 3
  }' | jq -r '.result[] | "\(.name) - \(.interfaces[0].ip)"'
```

### Aktualizace hosta

```python
# Python - změna IP adresy
update_data = {
    "jsonrpc": "2.0",
    "method": "host.update",
    "params": {
        "hostid": "10084",
        "interfaces": [{
            "interfaceid": "1",
            "ip": "192.168.30.20"  # Nová IP
        }]
    },
    "auth": auth_token,
    "id": 4
}

response = requests.post(ZABBIX_API_URL, json=update_data)
```

### Smazání hosta

```python
# Python
delete_data = {
    "jsonrpc": "2.0",
    "method": "host.delete",
    "params": ["10084"],  # Host ID
    "auth": auth_token,
    "id": 5
}

response = requests.post(ZABBIX_API_URL, json=delete_data)
```

## 🔔 Práce s triggery

### Získání aktivních problémů

```python
# Python
problems_data = {
    "jsonrpc": "2.0",
    "method": "problem.get",
    "params": {
        "output": "extend",
        "selectAcknowledges": "extend",
        "recent": False,  # False = pouze aktuální problémy
        "sortfield": ["eventid"],
        "sortorder": "DESC"
    },
    "auth": auth_token,
    "id": 6
}

response = requests.post(ZABBIX_API_URL, json=problems_data)
problems = response.json()['result']

for problem in problems:
    print(f"[{problem['severity']}] {problem['name']} - {problem['clock']}")
```

### Potvrzení problému (acknowledge)

```python
# Python
ack_data = {
    "jsonrpc": "2.0",
    "method": "event.acknowledge",
    "params": {
        "eventids": "12345",
        "action": 6,  # 6 = Add message + Close
        "message": "Problém byl vyřešen restartem služby"
    },
    "auth": auth_token,
    "id": 7
}

response = requests.post(ZABBIX_API_URL, json=ack_data)
```

## 📈 Získání dat (items a history)

### Získání hodnot z items

```python
# Python - poslední hodnoty
history_data = {
    "jsonrpc": "2.0",
    "method": "history.get",
    "params": {
        "output": "extend",
        "hostids": "10084",
        "itemids": "23296",  # CPU load
        "history": 0,  # 0 = float, 1 = string, 2 = log, 3 = integer, 4 = text
        "sortfield": "clock",
        "sortorder": "DESC",
        "limit": 10
    },
    "auth": auth_token,
    "id": 8
}

response = requests.post(ZABBIX_API_URL, json=history_data)
history = response.json()['result']

for item in history:
    print(f"Time: {item['clock']}, Value: {item['value']}")
```

## 📊 Kompletní monitoring skript

```python
#!/usr/bin/env python3
"""
Zabbix Monitoring Script
Získá seznam všech hostů a jejich aktuální problémy
"""

import requests
import json
from datetime import datetime

class ZabbixAPI:
    def __init__(self, url, username, password):
        self.url = url
        self.auth_token = None
        self.login(username, password)
    
    def call(self, method, params):
        data = {
            "jsonrpc": "2.0",
            "method": method,
            "params": params,
            "auth": self.auth_token,
            "id": 1
        }
        response = requests.post(self.url, json=data)
        result = response.json()
        
        if 'error' in result:
            raise Exception(f"API Error: {result['error']}")
        
        return result['result']
    
    def login(self, username, password):
        data = {
            "jsonrpc": "2.0",
            "method": "user.login",
            "params": {"user": username, "password": password},
            "id": 1
        }
        response = requests.post(self.url, json=data)
        self.auth_token = response.json()['result']
    
    def get_hosts(self):
        return self.call("host.get", {
            "output": ["hostid", "host", "name", "status"],
            "selectInterfaces": ["ip"],
            "selectGroups": ["name"]
        })
    
    def get_problems(self):
        return self.call("problem.get", {
            "output": "extend",
            "recent": False
        })

# Použití
if __name__ == "__main__":
    zapi = ZabbixAPI(
        "http://192.168.20.10/zabbix/api_jsonrpc.php",
        "Admin",
        "zabbix"
    )
    
    # Získat všechny hosty
    hosts = zapi.get_hosts()
    print(f"Celkem hostů: {len(hosts)}")
    
    for host in hosts:
        status = "ENABLED" if host['status'] == '0' else "DISABLED"
        ip = host['interfaces'][0]['ip'] if host['interfaces'] else "N/A"
        print(f"- {host['name']} ({ip}) [{status}]")
    
    # Získat problémy
    problems = zapi.get_problems()
    print(f"\nAktivní problémy: {len(problems)}")
    
    for problem in problems:
        print(f"- [{problem['severity']}] {problem['name']}")
```

## 🔧 Užitečné skripty

### Hromadné přidání hostů z CSV

```python
import csv

# CSV formát: hostname,ip,group_id,template_id
with open('hosts.csv', 'r') as f:
    reader = csv.DictReader(f)
    for row in reader:
        host_data = {
            "jsonrpc": "2.0",
            "method": "host.create",
            "params": {
                "host": row['hostname'],
                "interfaces": [{
                    "type": 1,
                    "main": 1,
                    "useip": 1,
                    "ip": row['ip'],
                    "port": "10050"
                }],
                "groups": [{"groupid": row['group_id']}],
                "templates": [{"templateid": row['template_id']}]
            },
            "auth": auth_token,
            "id": 1
        }
        
        response = requests.post(ZABBIX_API_URL, json=host_data)
        print(f"Added: {row['hostname']}")
```

### Export všech triggerů do souboru

```bash
#!/bin/bash

curl -s -X POST "$ZABBIX_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "method": "trigger.get",
    "params": {
      "output": "extend",
      "selectHosts": ["name"]
    },
    "auth": "'$AUTH_TOKEN'",
    "id": 1
  }' | jq . > triggers_export.json

echo "Triggers exported to triggers_export.json"
```

## 📚 Další zdroje

- [Oficiální dokumentace](https://www.zabbix.com/documentation/current/manual/api)
- [API reference](https://www.zabbix.com/documentation/current/manual/api/reference)
- [PyZabbix knihovna](https://github.com/lukecyca/pyzabbix)

## ⚠️ Bezpečnost

1. **Nikdy neukládejte hesla v plain textu**
2. Použijte environment variables nebo konfig soubory s omezenými právy
3. Používejte HTTPS místo HTTP
4. Omezte API přístup pomocí firewallu
5. Pravidelně rotujte přístupové údaje
