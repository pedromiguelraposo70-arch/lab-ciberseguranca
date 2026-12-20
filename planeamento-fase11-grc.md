# Planeamento da Fase 11 (GRC) — prioridades

**Estado:** prioridades aprovadas pelo Pedro a 2026-12-20, no fecho da Fase 10 (Entrada #174). Documento de trabalho da Fase 11: atualiza-se durante a fase, registando decisões, execução e alterações de sequência, sem reescrever o balanço da Fase 10.

Fontes: os 13 itens ☐ do `guia-acompanhamento-fase10.md` e os candidatos registados no balanço 10.5 (19 e 20/12/2026).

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
