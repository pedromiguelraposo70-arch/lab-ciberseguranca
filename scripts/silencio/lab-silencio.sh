#!/bin/bash
# Verificador da deteção de silêncio — VM do Wazuh (192.168.10.30)
# Versão instalada a 12/12/2026 em /usr/local/bin/lab-silencio.sh (cron do root, 5 em 5 min). Canário = regra Wazuh 100210.
AGENTE_OPNSENSE_ID="${AGENTE_OPNSENSE_ID:-005}"
CANARIO_REGRA="100210"
CAMPO_REGRA="rule.id"
JANELA="15m"
ESPERA=900
REGISTO="${REGISTO:-/var/log/lab-silencio.log}"
INICIO="${INICIO:-/var/lib/lab-silencio/inicio-operacional}"
CERTS="${CERTS:-/etc/wazuh-indexer/certs}"
INDEXER_URL="${INDEXER_URL:-https://192.168.10.30:9200}"
RPCTOOL="${RPCTOOL:-vmware-rpctool}"
AGENT_CONTROL="${AGENT_CONTROL:-/var/ossec/bin/agent_control}"

escrever() {
  echo "$(LC_ALL=C date '+%b %e %H:%M:%S') $(hostname) lab-silencio: $1" >> "$REGISTO"
}

estado=$("$RPCTOOL" "info-get guestinfo.lab_estado" 2>/dev/null)
if [ "$estado" = "manutencao" ]; then
  rm -f "$INICIO"; escrever "SUSPENSO estado=manutencao"; exit 0
fi
if [ "$estado" != "operacional" ]; then
  rm -f "$INICIO"; escrever "AVISO estado-desconhecido valor='$estado'"; exit 0
fi

mkdir -p "$(dirname "$INICIO")"
[ -f "$INICIO" ] || date +%s > "$INICIO"
inicio=$(cat "$INICIO")
case "$inicio" in
  ''|*[!0-9]*) date +%s > "$INICIO"; inicio=$(cat "$INICIO") ;;
esac
decorrido=$(( $(date +%s) - inicio ))
if [ "$decorrido" -lt "$ESPERA" ]; then
  escrever "OK em-espera (${decorrido}s desde operacional)"; exit 0
fi

estado_agente=$("$AGENT_CONTROL" -i "$AGENTE_OPNSENSE_ID" 2>/dev/null | grep -i "Status:" | tr -s ' ' | sed 's/^ //')
if ! echo "$estado_agente" | grep -q "Active"; then
  escrever "AVISO camada=1 agente=$AGENTE_OPNSENSE_ID ${estado_agente:-sem-resposta} (canario nao avaliado)"; exit 0
fi

resposta=$(curl -s --connect-timeout 5 --max-time 20 -w '\n%{http_code}' \
  --cacert "$CERTS/root-ca.pem" \
  --cert "$CERTS/admin.pem" --key "$CERTS/admin-key.pem" \
  -H 'Content-Type: application/json' \
  "$INDEXER_URL/wazuh-alerts-4.x-*/_count" \
  -d "{\"query\":{\"bool\":{\"filter\":[
        {\"range\":{\"timestamp\":{\"gte\":\"now-$JANELA\"}}},
        {\"match\":{\"$CAMPO_REGRA\":\"$CANARIO_REGRA\"}}]}}}")
saida_curl=$?
codigo_http=$(echo "$resposta" | tail -n 1)
corpo=$(echo "$resposta" | sed '$d')
total=$(echo "$corpo" | grep -o '"count":[0-9]*' | cut -d: -f2)

if [ "$saida_curl" -ne 0 ]; then
  escrever "ERRO consulta tipo=ligacao curl=$saida_curl"
elif [ "$codigo_http" != "200" ]; then
  escrever "ERRO consulta tipo=http codigo=$codigo_http"
elif [ -z "$total" ]; then
  escrever "ERRO consulta tipo=resposta-invalida"
elif [ "$total" -eq 0 ]; then
  escrever "AVISO camada=2 sem canario em $JANELA"
else
  escrever "OK camada=1 camada=2 canarios=$total"
fi
