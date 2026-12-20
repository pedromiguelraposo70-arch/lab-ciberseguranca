#!/bin/bash
# Gerador do canário da deteção de silêncio (instalado 12/12/2026 — caminho 2)
# Pedido HTTP ao OPNsense (LAN) com User-Agent " Nmap" + marca; Suricata: ET 2024364; Wazuh: regra 100210.
DESTINO="${DESTINO:-192.168.10.254}"
MARCA="LAB-CANARIO-SILENCIO-v1"
UA="Mozilla/5.0 (compatible; Nmap Scripting Engine; $MARCA)"
REGISTO="${REGISTO:-/var/log/lab-canario.log}"
CURL="${CURL:-curl}"
codigo=$("$CURL" -s -o /dev/null -m 10 -w '%{http_code}' -A "$UA" "http://$DESTINO/" 2>/dev/null)
saida=$?
agora=$(date '+%Y-%m-%d %H:%M:%S')
if [ "$saida" -eq 0 ] && [ -n "$codigo" ] && [ "$codigo" != "000" ]; then
  echo "$agora enviado: destino=$DESTINO http=$codigo" >> "$REGISTO"
else
  echo "$agora ERRO envio destino=$DESTINO curl=$saida http=${codigo:-000}" >> "$REGISTO"
fi
