#!/bin/bash
# Verificação mínima no anfitrião Linux Mint — de 5 em 5 min
# RASCUNHO (09/12/2026), não instalado. Instalação prevista: ~/bin/lab-vigia-anfitriao.sh, cron do utilizador pedro.

ESTADO_FICHEIRO="${ESTADO_FICHEIRO:-$HOME/.lab-estado}"
VMX_WAZUH="${VMX_WAZUH:-/home/pedro/vmware/Ubuntu 64-bit/Ubuntu 64-bit.vmx}"   # vmrun list, 12/12
VMX_OPNSENSE="${VMX_OPNSENSE:-/mnt/VMs/Cyberseguranca/VMware/OPNsense/OPNsense.vmx}"   # vmrun list, 12/12
REGISTO="${REGISTO:-$HOME/lab-silencio/anfitriao.log}"
VMRUN="${VMRUN:-vmrun}"
NOTIFY="${NOTIFY:-notify-send}"

# O cron não conhece o ambiente de trabalho: sem isto, a notificação não aparece
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"

mkdir -p "$(dirname "$REGISTO")"

escrever() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') $1" >> "$REGISTO"
}

avisar() {
  escrever "AVISO $1"
  "$NOTIFY" -u critical "Lab — deteção de silêncio" "$1"
}

estado=$(cat "$ESTADO_FICHEIRO" 2>/dev/null)

if [ "$estado" = "manutencao" ]; then
  escrever "SUSPENSO estado=manutencao"
  exit 0
fi

if [ "$estado" != "operacional" ]; then
  avisar "Estado do lab não declarado (ficheiro $ESTADO_FICHEIRO vazio ou inválido)"
  exit 0
fi

# -x: a linha inteira tem de ser igual ao caminho (evita confundir com uma VM de nome parecido)
ligadas=$("$VMRUN" list 2>&1)
saida_vmrun=$?
if [ "$saida_vmrun" -ne 0 ]; then
  # Não se sabe se as VMs estão ligadas: não é o mesmo que "VM desligada"
  avisar "Não foi possível consultar o VMware (vmrun list, código $saida_vmrun): estado das VMs desconhecido"
  exit 0
fi
falta=""
echo "$ligadas" | grep -qxF "$VMX_WAZUH"    || falta="$falta Wazuh"
echo "$ligadas" | grep -qxF "$VMX_OPNSENSE" || falta="$falta OPNsense"

if [ -n "$falta" ]; then
  avisar "Lab declarado operacional, mas VM desligada:$falta"
else
  escrever "OK Wazuh e OPNsense ligadas"
fi

# Sincroniza o estado com a VM do Wazuh (se estiver ligada); falhas ficam registadas
if echo "$ligadas" | grep -qxF "$VMX_WAZUH"; then
  if ! erro=$("$VMRUN" writeVariable "$VMX_WAZUH" guestVar lab_estado "$estado" 2>&1); then
    escrever "ERRO sincronizacao guestinfo: ${erro:-sem mensagem}"
  fi
fi
