# Planeamento da Fase 11 (GRC) — prioridades

**Estado:** prioridades aprovadas pelo Pedro a 2026-12-20, no fecho da Fase 10 (Entrada #174); eixo e estrutura da Fase 11 decididos a 2026-12-21 (secção 0). Documento de trabalho da Fase 11: atualiza-se durante a fase, registando decisões, execução e alterações de sequência, sem reescrever o balanço da Fase 10.

Fontes: os 13 itens ☐ do `guia-acompanhamento-fase10.md` e os candidatos registados no balanço 10.5 (19 e 20/12/2026).

## 0. Decisão do eixo e estrutura da Fase 11 (2026-12-21)

**Decisão do Pedro:** o eixo da Fase 11 é a auditoria aplicada aos acessos — auditoria do ciclo de vida das identidades.

**Porquê esta e não outra.** Foram comparadas três candidatas a eixo: gestão de risco, auditoria aplicada aos acessos e gestão de incidentes. A conformidade foi excluída como eixo (no cenário simulado do lab, produziria documentos e não evidência técnica) e a exploração curta foi excluída como tema (é um método de decisão). A escolha seguiu três critérios de igual peso, sem compensações: lógica com as fases anteriores, afunilamento (uma subárea, sem mistura de funções) e durabilidade (meses de trabalho e posts). A auditoria aos acessos foi a única com avaliação alta nos três: é o fio mais longo do projeto (das passwords da Fase 2 ao script de acessos da Fase 10), tem um só papel e desdobra-se em fases sucessivas. A gestão de risco continua como direção do projeto, não como eixo.

**O que se aceita com esta escolha:** os riscos Altos de deteção (#10, #12) não são tratados nesta fase; a população do AD é fictícia; a mesma pessoa administra, audita e avalia (sem segregação de funções nem independência formal).

**Pergunta da fase:** quem tem acesso a quê na organização simulada, se o devia ter, e como se prova isso de forma repetível?
**Papel:** auditor de acessos. Criar, alterar e desativar contas são meios, não o objetivo.

### 0.1 Blocos

| Bloco | Conteúdo | Resultado |
|---|---|---|
| 11.0 Desenho da auditoria | Pré-requisito obrigatório: configurar e verificar a sincronização da hora do DC e do Wazuh antes de recolher evidência. Organização simulada; lista de RH (SID, função, estado); matriz funções → grupos; classificação das contas fora da lista; critérios de auditoria; na SoA, A.5.16, A.5.18 e A.8.2 com nível «—» e, pela saída de colaboradores, A.5.11 e A.6.5 (o estado reflete o que vier a ser executado e demonstrado, sem antecipar nível de prova), A.6.6 (referência documental simulada, sem alegar implementação nem teste) e A.8.12 (nível «—», por limitação técnica do lab); decisão sobre a exceção das contas de serviço | Referência escrita antes de mexer |
| 11.1 População e linha de base | População fictícia no AD com anomalias geradas ao acaso (chave guardada à parte, hash registado antes da auditoria); script de auditoria do AD (estado atual, SID, grupos recursivos); 1.ª auditoria | Linha de base das constatações |
| 11.2 Entradas e mudanças de função | Procedimentos aplicados à lista de RH; eventos Wazuh (4720, 4728/4729…); 2.ª auditoria | Acumulação de privilégios detetada ou prevenida |
| 11.3 Saída de colaboradores | Desativar, retirar dos grupos e terminar ou limitar sessões, como operações distintas, registando o executado e o verificado; exercício com o `uteste`; devolução de ativos (A.5.11) e responsabilidades após a cessação (A.6.5) como procedimentos da organização simulada; acordos de confidencialidade (A.6.6) só como referência documental simulada | Saída demonstrada, com as limitações escritas |
| 11.4 Privilegiados e exceções | Domain Admins e aninhamento; contas de serviço formalizadas; imposição dos 16 caracteres nos Linux (linha 61) e no AD; Bitwarden (regra 3.8: alíneas a e c por autorrelato, b por captura sem segredos); 3.ª auditoria | Acessos privilegiados justificados ou corrigidos; resultado do conjunto das alterações comparado com as rondas anteriores |
| 11.5 Balanço | Riscos reavaliados; nível de prova dos controlos de acesso; transições; checklist; guia; commit | Fase fechada |

Cada auditoria compara as constatações com a anterior (resolvidas, novas, persistentes). A repetição por blocos demonstra repetibilidade (nível 2), não uma revisão operacional periódica.

### 0.2 Em paralelo

**Obrigação de continuidade (risco #8):** restaurar o snapshot mantido do OPNsense, medindo o tempo (evidência localizada); verificar se há um cenário seguro para testar a reposição do Timeshift; escrever o procedimento da R6 e definir o destino e o procedimento da cópia cifrada da configuração do OPNsense (execução externa condicionada à compra do disco; até lá, não apresentada como executada nem validada); decidir sobre o risco #8 até 2027-03-31; executar a R6 se o disco chegar.

**Serviço mínimo em cada sessão com o Wazuh ligado:** revisão dos alertas do Suricata e das regras próprias de nível 10 ou superior (regra 3.2, em interpretação operacional; alterar a política é decisão separada); medição R5.

### 0.3 Destino das prioridades de 2026-12-20

| Prioridade (secção 2) | Destino na Fase 11 |
|---|---|
| P1 Suporte externo e R6 | Obrigação paralela (condicional ao disco) |
| P1 Destino da cópia cifrada do OPNsense (linha 82) | Obrigação paralela |
| P1 Restauro do snapshot do OPNsense | Obrigação paralela |
| P2 Primeira revisão segundo a regra 3.2 alargada | Serviço mínimo |
| P2 Regra 3.10 e Fase 0 aplicadas a um caso | Transita |
| P2 Ponto das credenciais da Fase 3 | Transita |
| P2 Regularidade da revisão dos alertas do Suricata | Serviço mínimo |
| P3 Email do Wazuh | Transita |
| P3 Rotação do `dvwa-health.log` | Transita |
| P3 Atualizações automáticas (Kali, Windows 11, DC) | Transita |
| P3 Decisão sobre o `unattended-upgrades` | Transita |
| P3 Bitwarden real | Núcleo — 11.4 |
| P4 Apache da porta 8080 | Transita |
| P4 Mínimo de 16 caracteres imposto nos Linux | Núcleo — 11.4 |
| P4 Fonte de tempo do domínio (linha 64) | Núcleo — pré-requisito do 11.0 |
| P4 A2-c, A3, LabKali | Transitam |
| P5 Saída de colaboradores | Núcleo — 11.3 |
| P5 Observações 1 e 2 da #171 | Transita |
| P5 Níveis das regras próprias do Wazuh (alternativa a) da decisão A2) | Transita |
| P5 Testes do silêncio | Transita |
| P5 Regra Wazuh por SID do Suricata | Transita |
| Arrumação (regra 7.4, snapshot de 04/11, Ubuntu Desktop) | Arrumação, fora dos blocos |
| Acrescentado (estava na #174, secção 10): pontos 1–3, 6 e 7 do hardening | Transita |
| Acrescentado (estava na #174, secção 10): referências dos screenshots | Arrumação |

O que transita é registado no balanço 11.5, com o motivo.

### 0.4 Tempo [estimativa, não compromisso]

Esforço: cerca de 27 a 34 sessões. Ritmo medido na Fase 10: 36 dias de trabalho em cerca de 8 semanas. Com o estágio do Pedro (2027-01-20 a 2027-05-14), três cenários condicionais, com conclusão entre o final de fevereiro e meados de maio. Os blocos 11.0 e 11.1 avançam antes de 2027-01-20. Ponto de controlo por volta de 2027-01-27, para ajustar o ritmo e a previsão de conclusão, sem alterar o âmbito.

### 0.5 Critérios de fecho

Três auditorias com o mesmo script e os mesmos critérios (nível 2 no A.5.15 e no A.5.18); constatações corrigidas ou aceites com prazo; saída de colaborador demonstrada, com as limitações escritas; decisão sobre o risco #8 tomada; riscos reavaliados e transições escritas.

## 1. Critério de ordenação proposto

1. **Risco mais alto e com prazo** primeiro.
2. Depois, **demonstrar o que ficou só documentado** na Fase 10 (para não deixar documentação a passar por evidência).
3. Depois, **verificações de baixo custo** (sobretudo de leitura), que desbloqueiam afirmações, e as decisões que delas dependem.
4. Por fim, **melhorias e temas novos**, ligados ao que a Fase 10 deixou.

A ordem dos critérios não é rígida: dependências e condições de segurança podem obrigar a alterar a sequência de execução.

A Fase 11 é dedicada a GRC: cada item responde a «que risco reduz, que controlo prova, que evidência deixa».

## 2. Proposta de prioridades

### Prioridade 1 — Cópias independentes (risco #8, Alto; exceção até 31/03/2027)
- Adquirir o suporte externo (dependência da R6); depois, executar a primeira cópia do DC e do Wazuh, verificar a integridade e **testar a reposição** (guia, linhas 47 e 48).
- Destino da cópia cifrada da configuração do OPNsense (linha 82), decidido com a R6.
- Testar o restauro do snapshot mantido do OPNsense (limitação da secção 7 da política de snapshots). Valida a recuperação desse snapshot; não substitui uma cópia independente.

### Prioridade 2 — Demonstrar o que a Fase 10 deixou só documentado
- Primeira revisão segundo a regra 3.2 alargada (regras próprias de nível ≥10, em cada sessão).
- Aplicar a regra 3.10 e a Fase 0 do playbook a um caso (teste controlado registado antes), incluindo o registo da classificação.
- Ponto das credenciais da Fase 3 do playbook: exercício controlado.

**Continuidade de um controlo já em funcionamento** (não é a validação de um procedimento novo):
- Regularidade da revisão dos alertas do Suricata (falha de 17/12).

### Prioridade 3 — Verificações (sobretudo de leitura) e decisões que delas dependem
- Email do Wazuh, em duas etapas: consultar a configuração (leitura) e, se estiver configurado, confirmar a entrega com um teste de envio (observação 3 da #171). Até lá não se assume notificação automática.
- Rotação do `/var/log/dvwa-health.log` (observação 4).
- Atualizações automáticas na Kali, no Windows 11 e no DC (risco #6): consulta.
- Decisão sobre o `unattended-upgrades` no Servidor Vulnerável e sobre o âmbito da exceção da política de vulnerabilidades: decisão de política, separada da consulta.
- Bitwarden real: palavra-passe mestra, MFA e recuperação (regra 3.8 da política de passwords). Verificação feita pelo Pedro, sem revelar, partilhar nem registar a palavra-passe mestra.

### Prioridade 4 — Lacunas técnicas com decisão pendente
- Apache da porta 8080: destino (linha 58) e inventário (linha 63) — liga ao A.5.9 (🟡).
- Mínimo de 16 caracteres imposto tecnicamente nos Linux (linha 61) — liga ao A.5.17.
- Fonte de tempo do domínio (linha 64).
- Deteção do lado do servidor nos testes web (A2-c, linha 70) — riscos #12 e A.8.15.
- Gestão do OPNsense só pela LAN e Suricata na DMZ (A3, linha 71) — risco #13.
- Reavaliar a viabilidade e a utilidade de colocar o segmento LabKali em uso, para permitir a reverificação das regras 100011 e 100012 (reverificação #2 parcial). Se o impedimento persistir, manter a limitação documentada (#155).

### Prioridade 5 — Melhorias e temas novos
- **Saída de colaboradores**, como continuação da Fase 10: ciclo de vida dos acessos (exercício com o `uteste`) e proteção da informação na saída (A.5.11, A.5.18, A.6.5, A.6.6, A.8.12).
- Observações 1 e 2 da #171: linha e alerta de reposição do Docker; frequência e descrição da 100042.
- Reavaliar os níveis das regras próprias do Wazuh (alternativa a) da decisão A2).
- Adaptar os testes do silêncio às versões publicadas (`claude/silencio/NOTA.md`).
- Regra Wazuh por SID do Suricata (A1-c, linha 72 — possibilidade, não aprovada).

### Arrumação (sem prioridade técnica)
- Regra temporária da Fase 7.4: expiração ou remoção (linha 52).
- Snapshot de 04/11 do Servidor Vulnerável (linha 59, R7).
- Destino do Ubuntu Desktop (linha 73).

## 3. Registo de alterações

| Data | Alteração | Entrada |
|---|---|---|
| 2026-12-20 | Prioridades aprovadas no fecho da Fase 10 | #174 |
| 2026-12-21 | Eixo da Fase 11 decidido (auditoria aplicada aos acessos), estrutura em blocos e destino de cada prioridade de 2026-12-20 (secção 0); hardening e screenshots da #174, secção 10, acrescentados | #175 |
| 2026-12-26 | Bloco 11.0 concluído ao nível do desenho: hora sincronizada (#176); referência das auditorias em `defesa-e-grc/organizacao-simulada-acessos.md`; sorteio das anomalias limitado à organização simulada; A.8.17 acrescentada à SoA | #176, #177 |
