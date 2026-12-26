# Política de Snapshots, Cópias de Segurança e Capacidade

**Âmbito:** o laboratório (o anfitrião Linux Mint e as VMs do lab). As VMs das unidades curriculares (`vuln-srv-01` e, temporariamente, `wazuh-uc01486`) têm tratamento próprio — ver secção 5.
**Data de aprovação:** 2026-10-26 (Sessão 10.0.3, Entrada #133), regra a regra, pelo Pedro.
**Dono da política:** o Pedro, como responsável pelo laboratório.
**Revisão:** no fecho da Fase 10, ou depois da primeira operação de limpeza de snapshots, ou se um limite da R5 for ultrapassado. *(Gatilhos cumpridos: fecho da Fase 10 e primeira limpeza de snapshots, #169; revisão feita a 20/12/2026.)* **Próxima revisão:** o que acontecer primeiro: fecho da Fase 11; 31/03/2027 (fim da exceção do risco #8); execução da R6; ou ultrapassagem do nível de 90% da R5 (o nível de reavaliação), sem prejuízo das ações já previstas para os 80% e os 85%.
**Última revisão:** 26/12/2026 (#176): R1 — consulta do registo antes de decidir, depois de dois desvios (#170 e #176). Anterior: 20/12/2026 (balanço 10.5): confronto de cada regra com a Fase 10 (secção 7); exceção da UC01486 encerrada; exceção do risco #8 renovada até 31/03/2027; regras sem alteração. Anterior: 16/12/2026: R5 — critério de contagem (ultrapassar, em percentagem exata), medição exata perto de um limiar e registo das VMs ligadas. Anterior: 25/11/2026 (#157): suporte da R6 decidido, por adquirir. Anterior: 17/11/2026 (#155), desencadeada pela ultrapassagem do limite de 90% da R5 na `/mnt/VMs` (95,53%, 16/11): acrescentadas a R8 e a exceção temporária das VMs da UC01486; achados sem alteração de regras: R7 em alterações revertidas, Timeshift fora das definições, alinhamento do texto da R5.
**Estado:** em vigor. **R6 por executar** — suporte decidido a 25/11/2026 (disco externo de 512 GB, USB 3), por adquirir e com capacidade por validar; exceção temporária ao risco #8 (#157); e **não se afirma que exista uma cópia independente**. No balanço 10.5, a exceção do risco #8 foi renovada até 31/03/2027 (mesma data no `registo-riscos.xlsx`).
**Base:** Entradas #131 e #132 (medições de 25/10/2026) e proposta da Fase 10 (bloco 10.0).

## 1. Objetivo

Garantir que o lab **se consegue recuperar** depois de uma alteração ou de uma falha, sem que os mecanismos de recuperação encham os discos.

## 2. Definições

- **Snapshot:** estado de uma VM num determinado momento, que permite regressar a esse estado. **Não é uma cópia de segurança.** No lab, os ficheiros de snapshot observados estão na mesma pasta (e no mesmo disco) da VM (#132); noutras configurações podem estar noutro local de armazenamento.
- **Cópia de segurança independente:** cópia guardada **noutro suporte** (ex.: disco externo), que sobrevive à perda do disco original.
- **RPO:** quanto trabalho se aceita perder. **RTO:** quanto tempo se aceita demorar a recuperar.

## 3. O que não se pressupõe

- **[POR VERIFICAR]** Que existam cópias independentes das VMs.
- **[POR VERIFICAR]** Que as cadeias de snapshots estejam válidas.
- **[POR VERIFICAR]** Que remover ou consolidar um snapshot liberte uma dada quantidade de espaço.

## 4. Regras

**R1 — Snapshot antes de uma alteração com risco.**
- *O quê:* tirar um snapshot da VM antes de uma alteração que possa impedir o seu funcionamento (configuração de serviços, rede, contas, atualizações).
- *Quando:* sempre que a alteração não se desfaça facilmente à mão.
- *Antes de decidir:* pesquisar no registo o sistema a alterar e confirmar se há condições anteriormente aprovadas que continuem aplicáveis. Essas condições mantêm-se válidas e não podem ser dispensadas por uma nova avaliação sem uma decisão explícita que as identifique e reavalie. Evidência: a entrada indica as decisões encontradas, ou «nenhuma».
- *Evidência:* nome do snapshot com a data e a sessão; registo na entrada da sessão.
- *Por verificar:* espaço livre na partição da VM antes de o tirar (R4).
- *Nota:* o snapshot é um ponto de regresso, não uma cópia de segurança independente; a recuperação depende da integridade dos ficheiros e da cadeia de discos.

**R2 — Nenhuma remoção só por idade ou tamanho.**
- *O quê:* um snapshot **não** se remove nem se consolida apenas por ser antigo ou ocupar muito espaço.
- *Quando:* sempre.
- *Evidência:* a decisão de remover ou consolidar identifica as verificações da R3 e regista a justificação da decisão.
- *Nota:* a idade e o tamanho podem motivar uma análise, mas nunca justificam, por si só, a remoção.

**R3 — Verificação documentada antes de remover ou consolidar.**
- *O quê:* executar e registar as sete verificações por VM (Entrada #132, secção 8, ponto 2): `.vmsd`, inventário sem truncar, discos existentes, coerência da cadeia, estado da VM, espaço livre, mecanismo de recuperação.
- *Quando:* antes de cada remoção ou consolidação, uma VM de cada vez.
- *Evidência:* resultado de cada verificação na entrada da sessão; medição do espaço antes e depois.
- *Por verificar:* o resultado de cada operação só se conhece depois de a fazer.

**R4 — Espaço mínimo antes de alterar.** [valores provisórios, aprovados pelo Pedro; não testados]
- *O quê:* não iniciar uma alteração, snapshot ou consolidação se a partição da VM ficar abaixo de um mínimo livre.
- *Referência provisória (consolidação):* o tamanho dos discos diferenciais a consolidar, mais 10% da partição.
- *Limitação:* valor não testado; o tamanho dos diferenciais não garante, por si só, o espaço necessário para a consolidação.
- *Referência provisória (snapshot ou alteração):* manter pelo menos 10% da capacidade total da partição livre. Valor não testado. É um **mínimo**, não uma garantia: se a operação exigir mais espaço, avaliar essa necessidade antes de avançar.
- *Regra:* não iniciar a operação se o espaço livre não for suficiente ou se a necessidade de espaço não puder ser estimada com confiança.
- *Evidência:* `df -h` da partição, antes da operação.

**R5 — Limites dos discos.** [valores provisórios, aprovados pelo Pedro; não testados]
- *O quê:* três níveis por partição (`/`, `/home`, `/mnt/VMs`):
  - **80%** — aviso: registar e acompanhar;
  - **85%** — ação: rever a situação (snapshots e retenções) e registar. **Não** implica remover nada automaticamente: qualquer remoção continua sujeita à R2, à R3 e à R4;
  - **90%** — gatilho já escrito do risco #8 (`/home`, `/mnt/VMs`): reavaliar os riscos #8 e #9.

  Um nível conta quando a ocupação **ultrapassa** o valor indicado, em percentagem exata (não arredondada).
- *Quando:* medição no início de cada sessão do lab, com o mesmo método (`df -h`). Perto de um limiar (a menos de um ponto percentual), confirmar com a medição exata em blocos (`df -B1M`: usados ÷ (usados + livres), com os valores em blocos, sem arredondar; resultado com duas casas decimais), porque o `df -h` arredonda a percentagem para cima.
- *Evidência:* os valores medidos e as VMs ligadas no momento da medição, na entrada da sessão.
- *Estado à entrada em vigor:* a 25/10 (#131), `/` a 88% e `/home` a 89% já estão acima do nível de ação: exigem revisão e registo na próxima sessão.

**R6 — Cópia independente das VMs críticas.** [aprovada pelo Pedro; POR EXECUTAR — suporte decidido (disco externo de 512 GB, USB 3, 25/11/2026), por adquirir; capacidade por validar]
- *O quê:* manter pelo menos uma cópia independente das VMs críticas, fora do computador.
- *VMs críticas (primeira versão):* DC (Windows Server 2022) e Wazuh.
- *Objetivos provisórios, não testados:* **RPO de uma semana** (perda de dados máxima aceitável) e **RTO de um dia** (tempo máximo previsto para recuperar o serviço).
- *Como:* VM desligada; copiar a pasta inteira; verificar a cópia.
- *Evidência:* data da cópia, local, tamanho, e um **teste de reposição** periódico.
- *Nota:* copiar a pasta com a VM desligada e verificar a cópia é um procedimento inicial; só o teste de reposição permite avaliar se a recuperação funciona de facto.
- *Por verificar:* se já existe alguma cópia (não se afirma que exista); a capacidade efetiva do disco externo, quando for adquirido (cópias, retenção e reposição).

**R7 — Ciclo de vida do snapshot.**
- *O quê:* depois de a alteração estar validada, decidir se o snapshot se mantém ou se remove (com a R3). A decisão fica escrita.
- *Quando:* na sessão em que a alteração é validada, ou na seguinte.
- *Evidência:* registo da decisão e do motivo.

**R8 — VMs externas ao projeto em partições do laboratório.** [aprovada pelo Pedro, 17/11/2026, #155]
- *O quê:* antes de criar ou copiar para uma partição do laboratório uma VM que não pertence ao projeto, verificar se a partição continua a cumprir a R4 depois da operação, contando com a soma dos tamanhos máximos configurados de todos os discos virtuais da VM, e não apenas com o espaço que ocupam no momento.
- *Quando:* antes de cada criação ou cópia.
- *Evidência:* medição `df` da partição antes da operação, tamanhos máximos configurados dos discos virtuais da VM e projeção da ocupação resultante, registados na entrada da sessão.
- *Se a R4 não se cumprir:* não criar nem copiar a VM nessa partição. Escolher outra partição ou outro suporte, ou libertar espaço primeiro, com as regras aplicáveis.
- *Origem:* ocupação de 95,53% da `/mnt/VMs` a 16/11/2026 (#155).

## 5. Exceções

- Um snapshot pode manter-se além do previsto se for o **único ponto de recuperação** de uma VM sem cópia independente. Fica escrito o motivo e uma data-limite de reavaliação; a exceção não se torna permanente por omissão.
- A VM da UC (`vuln-srv-01`) fica **fora** desta política: só se toca nela sem prejudicar a UC. *(VM apagada a 10/12/2026, #165.)*
- **Exceção temporária — VMs da UC01486** (`vuln-srv-01` e `wazuh-uc01486`; aprovada pelo Pedro a 16/11/2026, #155): permanecem temporariamente em `/mnt/VMs` para a conclusão dos trabalhos da UC01486. Não pertencem ao projeto e não estão abrangidas pelas regras de snapshots e ciclo de vida (R1, R2, R3 e R7). Contam sempre nas medições da R4 e da R5, que medem a partição inteira. Enquanto a R4 não se cumprir na `/mnt/VMs`, não se faz nessa partição nenhuma operação do projeto que exija snapshot. Saem da `/mnt/VMs` até 11/12/2026; a data não autoriza mantê-las se a partição se aproximar de um nível crítico. A exceção não altera os limites de capacidade nem suspende a R5. A exceção anterior da `vuln-srv-01` mantém-se. **Encerrada a 11/12/2026 (#165):** as duas VMs da UC foram apagadas, e deixou de existir o cenário que justificava a exceção. O encerramento não constitui aplicação da R8.

## 6. Decisões (Pedro, 2026-10-26)

| Decisão | Resultado |
|---|---|
| VMs críticas (R6) | DC (Windows Server 2022) e Wazuh |
| RPO / RTO (R6) | Uma semana / um dia — provisórios, não testados |
| Espaço mínimo (R4) | Consolidação: diferenciais + 10% da partição; snapshot ou alteração: pelo menos 10% da capacidade total da partição livre — provisórios, não testados |
| Limites dos discos (R5) | 80% / 85% / 90% — provisórios |
| **Suporte das cópias independentes (R6)** | **Disco externo de 512 GB, USB 3** (Pedro, 25/11/2026, #157); por adquirir; capacidade por validar |

## 7. Aplicação na Fase 10 (revisão de 20/12/2026)

Distingue o que foi aplicado, o que ficou demonstrado e o que não foi implementado. **Ter snapshots disponíveis não demonstra capacidade de recuperação.**

| Regra | Estado | Evidência |
|---|---|---|
| R1 | Aplicada, com um desvio | Snapshots antes de alterações de risco (#160, #167). Desvio: password reposta sem snapshot (#170), falha de execução; a regra mantém-se. Exceção fundamentada: alteração reversível à mão (#171). |
| R2 e R3 | Demonstradas quanto à verificação antes da remoção | Snapshot do Wazuh removido com as sete verificações (#166); OPNsense de 8 para 1 snapshot (#169). |
| R4 | Demonstrada como travão; valores provisórios | Atualização do Wazuh travada pela condição de espaço e revertida (#160). A adequação dos valores não foi validada. |
| R5 | Aplicada | Medição nas sessões; critério da percentagem exata desde 16/12. Última medição a 18/12 (#171): `/` 84,13% (aviso), `/home` 69,87%, `/mnt/VMs` 72,75%. |
| R6 | Não implementada | Disco externo por adquirir. Exceção do risco #8 até 31/03/2027. |
| R7 | Aplicada | Snapshot do Wazuh removido depois da validação da alteração (#166); adiamento escrito da decisão sobre os snapshots do OPNsense (#167) e consolidação (#169). |
| R8 | Sem aplicação | Nenhuma VM externa criada ou copiada na Fase 10. |
| Restauro | **Não testado** | O restauro do snapshot mantido do OPNsense e da cópia da configuração não foi testado (#169). As R2 e R3 demonstram a verificação antes da remoção, não a capacidade de recuperação. |
