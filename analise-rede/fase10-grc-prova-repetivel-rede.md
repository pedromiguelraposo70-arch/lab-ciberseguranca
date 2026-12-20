# Fase 10 — GRC com a técnica como prova: o que a rede mostrou (Entradas #131–#174)

## Nota antes de começar

A Fase 10 foi de tónica GRC, mas mexeu na rede em quatro momentos: o segmento próprio da Kali, que não chegou a ser usado (10.3, #155); a gestão e o SSH da firewall ao alcance da DMZ, por uma regra da unidade curricular (#162, #164, #165); a rede de casa do Suricata, que decidia o que ele via (#167, #168); e o percurso do canário da deteção de silêncio (#166). Os testes de menor privilégio do 10.1 (#149) e o script de auditoria do 10.2 (#152 a #154) correram a partir da Kali na DMZ, através do OPNsense, mas são controlos de serviço e não de rede. O certificado novo da página de gestão (#156) é criptografia, não segmentação.

## Ficha 1: o segmento próprio da Kali que não ficou em uso (bloco 10.3, Entrada #155)

**1. Configuração de rede atual:** a Kali na DMZ (`192.168.50.10`, OPT1), partilhada nessa altura com a VM da unidade curricular (#127). O objetivo era passá-la para um segmento seu (OPT2, «LabKali»).

**2. Porque permitiu [o desvio]:** o segmento foi criado no VMware, mas a OPT2 não foi configurada no OPNsense, por um impedimento técnico sem via clara. Pela regra do roteiro («a nova interface não se cria só para cumprir o plano»), o bloco fechou com desvio fundamentado, e a Kali ficou na DMZ como exceção documentada.

**3. O que seria diferente noutra configuração:** com um segmento só da Kali, o tráfego entre a Kali e outras máquinas da DMZ passaria pelo router. Na DMZ partilhada, a Kali e a VM da UC falavam sem router no meio. Com as VMs da UC apagadas (#165), a DMZ tem hoje só a Kali e o gateway, o que reduz este problema sem o resolver por desenho.

**4. Que defesa de rede o impediria (ou dificultaria):** um segmento por função, para que todo o tráfego do atacante de teste passe pelo ponto de controlo. Fica para a Fase 11, também para repetir as regras 100011 e 100012 a partir do segmento certo (reverificação #2, #172).

## Ficha 2: a gestão da firewall acessível a partir da DMZ e a exposição potencial do SSH (Entradas #162, #164, #165)

**1. Configuração de rede atual:** na OPT1 havia duas regras de passagem: a da 9.7 (Kali só para o Servidor Vulnerável) e uma da UC, «tudo menos a LAN». A página de gestão (HTTPS, 443) e o SSH (22, com `root` e password permitidos) estavam à escuta em **todas** as interfaces.

**2. Porque permitiu [o acesso]:** «tudo menos a LAN» incluía os endereços da própria firewall fora da LAN. Com a gestão à escuta em todas as interfaces, uma máquina da DMZ chegava à página de gestão: há prova de um acesso a 25/11, a partir da VM da UC (#162). Para o SSH, só a configuração foi vista, sem teste de ligação.

**3. O que seria diferente noutra configuração:** com a gestão à escuta só na LAN, a mesma regra larga não daria acesso à firewall. Duas camadas (o que a regra deixa passar e onde o serviço escuta) falharam ao mesmo tempo.

**4. Que defesa de rede o impediria (ou dificultaria):** as regras da UC foram retiradas a 11/12 (#165) e a OPT1 ficou só com a regra da 9.7; a 19/12 confirmou-se, por consulta às regras, que a regra atual da OPT1 não permite à DMZ chegar à gestão da firewall. A gestão e o SSH continuam, contudo, à escuta em todas as interfaces. **Continua por decidir** restringir a gestão e o SSH à LAN (guia, linha 71; Fase 11). Numa organização, a gestão estaria numa rede de administração dedicada, sem `root` por password.

## Ficha 3: o que o Suricata vê depende da rede de casa (Entradas #167, #168)

**1. Configuração de rede atual:** o Suricata corre no OPNsense e escuta só a LAN (`em1`). A rede de casa (`HOME_NET`) eram os três intervalos privados inteiros, o que incluía a DMZ.

**2. Porque permitiu [a falta de alertas]:** muitas regras web exigem origem `$EXTERNAL_NET`. Com a DMZ dentro da rede de casa, a Kali não era «externa» e essas regras não se aplicavam aos ataques vindos dela (#167). Com a rede de casa só a LAN (`192.168.10.0/24`), o XSS e a travessia de diretórios vindos da DMZ passaram a gerar alerta (#168). O pedido de injeção de SQL sem ponto e vírgula continuou sem alerta, mas por causa da regra, não da rede (risco #12).

**3. O que seria diferente noutra configuração:** a definição das redes no sensor é uma decisão de rede com efeito direto na deteção: a mesma regra deteta ou não deteta o mesmo ataque conforme a rede onde a origem está declarada.

**4. Que defesa de rede o impediria (ou dificultaria):** declarar as redes do sensor de acordo com a segmentação real, e testar com um controlo positivo antes e depois de mudar (#168). Fica a lacuna de interfaces: o tráfego que não passa pela LAN não é visto (risco #13; Suricata noutras interfaces, Fase 11).

## Ficha 4: o canário atravessa a rede para provar que a deteção está viva (Entrada #166)

**1. Configuração de rede atual:** o agente Wazuh do OPNsense passou a enviar para o Wazuh do lab (antes enviava para o da UC, #159). De 5 em 5 minutos, a VM do Wazuh (`192.168.10.30`) faz um pedido HTTP marcado ao OPNsense (`192.168.10.254`, porta 80).

**2. Porque permitiu [a deteção de silêncio]:** o pedido do canário passa pela interface LAN, onde o Suricata escuta. O alerta do Suricata volta ao Wazuh pelo agente do OPNsense. Se o canário não chegar ao Wazuh em 15 minutos, há alerta (regra 100202).

**3. O que seria diferente noutra configuração:** o canário prova o percurso LAN → Suricata → agente → Wazuh, e só esse. Uma falha numa interface que o Suricata não escuta, ou num percurso que o canário não usa, não é detetada por ele.

**4. Que defesa de rede o impediria (ou dificultaria):** não há uma defesa de rede que impeça diretamente esta falha; a medida é de deteção: aumentar a cobertura da deteção de falhas de percurso, com um canário por percurso relevante. Atualmente, a deteção de silêncio cobre apenas o percurso do canário (SoA, A.8.16: características de nível 3 como capacidade específica, sem elevar o controlo inteiro).

## Pontos de vídeo

- Como os IDS usam `HOME_NET` e `EXTERNAL_NET`, e porque é que a definição das redes muda a deteção (complemento à Ficha 3).
- Restringir a gestão de uma firewall a uma rede de administração (complemento à Ficha 2, antes da decisão da Fase 11).

## Ligação à topologia base

A topologia base deve passar a refletir: as regras da UC retiradas e a OPT1 só com a regra da 9.7 (#165); as VMs da UC apagadas (#165); a rede de casa do Suricata só a LAN (#168); o agente do OPNsense a enviar para o Wazuh do lab (#166); a gestão e o SSH ainda à escuta em todas as interfaces (#162, por decidir).
