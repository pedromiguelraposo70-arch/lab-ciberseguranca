# Topologia base do laboratório

Confirmada ao vivo, máquina a máquina, em 2026-09-26 (Entrada #106 do registo). **Atualizada em 2026-10-18 (Entrada #127, Sessões 9.7/9.8): Kali na DMZ. Atualizada em 2026-11-15 (Entrada #155, bloco 10.3): segmento LabKali criado sem uso; Kali mantida na DMZ como exceção documentada. Atualizada em 2026-12-20 (balanço 10.5): VMs da UC apagadas e regras da UC retiradas (#165); rede de casa do Suricata só a LAN (#168); agente do OPNsense a enviar para o Wazuh do lab (#166).** Esta é a rede que serve de ponto de partida a todas as fichas desta pasta — cada ficha de fase assinala explicitamente quando a rede era diferente nesse momento do projeto.

## Virtualização e segmento

- **Virtualização:** VMware Workstation.
- **LAN Segment do VMware, `Ciber`:** comporta-se como um hub (sem aprendizagem de MAC) — todas as VMs ligadas a este segmento veem o tráfego umas das outras. Este é o facto de rede mais transversal do projeto: qualquer regra de firewall aplicada só no gateway (OPNsense) não tem efeito nenhum sobre tráfego entre duas VMs do mesmo segmento, porque esse tráfego nunca chega a passar pelo router (ver Entradas #77, #99, #104).
- **LAN segment `LabKali`** (criado a 13/11/2026, #155): sem nenhuma VM ligada e sem gateway; não é uma rede operacional da topologia. O `.vmx` do OPNsense tem um resíduo inativo (`ethernet3`) que aponta para ele.
- **Observação (11/11/2026, #155):** o anfitrião tem a rede virtual `vmnet3` em `192.168.10.1/24`, a mesma gama da `Ciber` e o mesmo IP do DC, sem nenhuma VM ligada (pesquisa em `~/vmware` e `/mnt/VMs`). A `vmnet3` e o LAN segment `Ciber` são redes distintas do VMware; a `vmnet3` não está ligada à `Ciber`. Não tem efeito na topologia enquanto nenhuma VM a utilizar. [DEDUÇÃO] Uma VM ligada à `vmnet3` por engano ficaria numa rede separada da `Ciber`, sem comunicação com o DC. Nessa rede, `192.168.10.1` é o endereço do próprio anfitrião: uma VM configurada com esse endereço (por exemplo, uma cópia do DC) entraria em conflito com o anfitrião, não com o DC.

## Router / Firewall (OPNsense)

Três interfaces:

| Interface | IP | Rede |
|---|---|---|
| LAN (`em1`) | `192.168.10.254` | `192.168.10.0/24` — a rede do lab |
| OPT1 (`em0`) | `192.168.50.254` | `192.168.50.0/24` — segmento "DMZ" (LAN segment "DMZ" no VMware). Criado para os exercícios da UC01485; partilhado com o lab desde a 9.7 (Entrada #127); desde 10–11/12/2026 só com a Kali e o gateway (VMs da UC apagadas, #165) |
| WAN (`em2`) | `192.168.203.130` | saída para a internet via NAT do VMware |

## DHCP (ISC, no OPNsense)

Gama dinâmica `192.168.10.110`–`192.168.10.200` (estreitada em 2026-09-26, Entrada #106, para eliminar a sobreposição que existia com as reservas fixas), mais três reservas fixas por MAC.

## Máquinas

| Máquina | IP | Atribuição | Papel |
|---|---|---|---|
| Windows Server (`WIN-54OBK8B48L5`) | `192.168.10.1` | fixo, na VM | Controlador de Domínio `lab.local` |
| Kali Linux | `192.168.50.10` | fixo, na VM (`/etc/network/interfaces`) | Atacante — na DMZ desde a 9.7 (antes `192.168.10.10`, na `Ciber`). Na configuração usada para a UC (documentada a 17/10: adaptador na `Ciber` e IP `192.168.10.10`), a Kali fica no Interno. A 11/12/2026 estava na configuração da UC; reposta e confirmada na DMZ (#165). |
| Ubuntu Desktop (`ubuntu-wg`) | `192.168.10.20` | reserva DHCP | Servidor WireGuard (`wg0`, `10.10.10.1`) |
| Wazuh | `192.168.10.30` | fixo, na VM | SIEM/HIDS |
| Windows 11 (`DESKTOP-78KHHRF`) | `192.168.10.100` | reserva DHCP | Cliente de domínio, cliente WireGuard (`10.10.10.2`) |
| Servidor Vulnerável (`lab-seguranca`) | `192.168.10.101` | reserva DHCP | DVWA (Docker) + serviços mal configurados |

Todas as VMs têm uma única saída pelo OPNsense: `default via 192.168.10.254`, exceto a Kali (`default via 192.168.50.254`, OPT1).

**Fora do âmbito do lab:** o servidor `vuln-srv-01` (`192.168.50.51`), da UC01485, está na mesma rede DMZ que a Kali — os dois falam sem passar pelo OPNsense (limitação aceite; 10.3 (#155): segmento próprio para a Kali não implementado; partilha mantida como exceção documentada). O Servidor Vulnerável teve, numa fase anterior, uma segunda placa de rede em NAT direto (referida na Entrada #72) que já não existe. **Atualização (2026-12-20):** a `vuln-srv-01` foi apagada a 10/12/2026 (#165); a DMZ tem hoje só a Kali e o gateway.

## Hardening aplicado à rede (estado atual)

- Egress filtering por VM (Fase 5): as quatro VMs com regras próprias no OPNsense (Servidor Vulnerável, DC, Windows 11 e Ubuntu Desktop) têm a saída para a internet bloqueada, com uma exceção: o DC e o Windows 11 têm saída para o Windows Update (TCP 443 e 80). Os restantes endereços da LAN — incluindo o Wazuh (`192.168.10.30`), que não tem regras próprias — ficam abrangidos pela regra "Default allow LAN to any" (IPv4 e IPv6), que permite saída para qualquer destino. Configuração observada na Entrada #135; conectividade efetiva não testada. *(Atualizado a 27/10/2026.)* A Kali, desde a 9.7, só tem internet por regra **temporária** na OPT1 (criada quando for preciso, com motivo e data, retirada a seguir).
- **Segmentação (9.7/9.8, Entrada #127):** Kali na DMZ (OPT1). Regra na OPT1 "9.7 - Kali (DMZ) -> Servidor Vulneravel (menor privilegio)": a Kali só alcança o Servidor Vulnerável (`192.168.10.101`), sem restrição de protocolo (a descrição «menor privilegio» é a configurada; #155); tudo o resto vindo da DMZ é bloqueado por omissão. O Interno (`Ciber`) continua plano.
- **Gestão do OPNsense:** habitualmente efetuada a partir do Windows 11 (Interno), não da Kali. Não está demonstrado que o acesso esteja tecnicamente restrito a esse posto [POR VERIFICAR] (#155, risco #11). A 08/12 (#162): Web GUI e SSH à escuta em **todas** as interfaces; SSH com `root` e password permitidos. Acesso à gestão a partir da DMZ provado a 25/11, por uma regra da UC retirada a 11/12 (#165). A 19/12, por consulta às regras, a OPT1 só tem a regra da 9.7. Restringir a gestão e o SSH à LAN: por decidir (Fase 11).
- Controlador de Domínio protegido contra LLMNR/NBT-NS/mDNS poisoning nas três camadas (Entrada #106).
- DNS do Controlador de Domínio auto-referenciado corretamente (Entrada #106).

## Monitorização de rede (estado atual)

- **Bloco 10.4 (atualizado a 2026-12-20):** Suricata no OPNsense, só na interface LAN (`em1`), com a rede de casa (`HOME_NET`) = `192.168.10.0/24` desde 14/12/2026 (#168); alertas enviados ao Wazuh do lab pelo agente do OPNsense (#166); canário de 5 em 5 minutos, do Wazuh para o OPNsense (porta 80) (#166). O tráfego que não passa pela LAN não é visto (risco #13).
