#!/bin/bash
# Declara o estado do lab: operacional | manutencao — anfitrião Linux Mint
# RASCUNHO (09/12/2026), não instalado. Instalação prevista: ~/bin/lab-estado.sh (corre-se à mão).
# Uso: lab-estado.sh operacional    ou    lab-estado.sh manutencao

ESTADO_FICHEIRO="${ESTADO_FICHEIRO:-$HOME/.lab-estado}"
VMX_WAZUH="${VMX_WAZUH:-/home/pedro/vmware/Ubuntu 64-bit/Ubuntu 64-bit.vmx}"   # vmrun list, 12/12
VMRUN="${VMRUN:-vmrun}"

case "$1" in
  operacional|manutencao) ;;
  *) echo "Uso: $0 operacional|manutencao"; exit 1 ;;
esac

echo "$1" > "$ESTADO_FICHEIRO"
echo "Estado do lab: $1 ($(date '+%Y-%m-%d %H:%M'))"

# Passa já o estado à VM do Wazuh (a verificação de 5 em 5 min repete isto)
if erro=$("$VMRUN" writeVariable "$VMX_WAZUH" guestVar lab_estado "$1" 2>&1); then
  echo "Estado passado à VM do Wazuh."
else
  echo "Não foi possível passar o estado à VM do Wazuh (vmrun: ${erro:-sem mensagem})."
  echo "Causa possível: VM desligada ou outro erro. A verificação de 5 em 5 min volta a tentar."
fi
