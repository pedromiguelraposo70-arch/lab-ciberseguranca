# Mapa do Projeto — onde está cada coisa

**Para que serve:** é o ponto de entrada do repositório. Diz que documentos existem, para que serve cada um, quando foi atualizado pela última vez e se está em dia. Não substitui nenhum documento; aponta para eles.

**Estado em:** 2026-10-20 (fecho da Fase 9). Atualizado em 2026-12-20 (fecho da Fase 10). **Regra:** este mapa atualiza-se no fecho de cada fase.

**Legenda:** ✅ em dia · 🟡 desatualizado ou incompleto (o que falta está indicado) · ⬜ não existe (a decidir se deve existir)

---

## 1. Por onde começar

| Quero... | Abro |
|---|---|
| a visão geral do projeto (EN / PT) | `README.md` / `README.pt.md` |
| o detalhe de qualquer exercício, comando ou decisão | `registo-laboratorio-ciberseguranca.md` (Entradas #1 a #174) |
| rever o que aprendi numa fase | `guias-estudo/` (tabela da secção 2) |
| saber onde está este próprio índice | aqui: `MAPA-DO-PROJETO.md` |
| fechar uma fase sem deixar documentos para trás | `fases/checklist-fecho-de-fase.md` |
| acompanhar a fase em curso | `fases/guia-acompanhamento-fase10.md` (e `fases/guia-acompanhamento-fase10-bloco10.1.md`) |

## 2. As fases e onde está cada uma

| Fase | Período | Entradas | Proposta | Guia de estudo | Análise de rede |
|---|---|---|---|---|---|
| 1 — Montagem do lab | 2026-08-02 | #1–#9 | — | ✅ `guia-estudo-fase1-montagem-lab.md` | ✅ `fase1-construcao-lab.md` |
| 2 — Exploração web (DVWA) | até 2026-08-17 | #10–#51 | — | ✅ guias por tema (SQLi, XSS, CSRF, Command Injection, File Upload, File Inclusion, Brute Force) + `guia-estudo-comparativo-vulnerabilidades-web.md` | ✅ `fase2-exploracao-web.md` |
| 3 — VPN WireGuard | até 2026-08-22 | #52–#56 | — | ✅ `guia-estudo-wireguard.md` | ✅ `fase3-vpn-wireguard.md` |
| 4 — Serviços de rede | 2026-08-22/23 | #57–#65 | — | ✅ `guia-estudo-fase4-exploracao-servicos.md` | ✅ `fase4-exploracao-servicos.md` |
| 5 — Windows Server, hardening e SIEM | 2026-08-24/25 | #66–#86 | — | ✅ `guia-estudo-fase5-...md` | ✅ `fase5-active-directory-hardening.md` |
| 6 — Ataques ao AD | 2026-08-30 a 09-18 | #87–#98 | ✅ `fases/fase6-proposta-ad-attacks.md` | ✅ `guia-estudo-fase6-active-directory.md` | ✅ `fase6-ataques-active-directory.md` |
| 7 — Blue Team | 2026-09-20 a 09-25 | #99–#106 | ✅ `fases/fase7-proposta-blue-team.md` | ✅ `guia-estudo-fase7-...md` | ✅ `fase7-blue-team.md` |
| 8 — GRC | 2026-09-27 a 10-01 | #107–#117 | ✅ `fases/fase8-proposta-grc.md` | ✅ `guia-estudo-fase8-...md` | — sem ficha (fase de GRC, não mexeu na rede; ver `analise-rede/README.md`) |
| 9 — Técnica | 2026-10-06 a 10-20 | #118–#130 | ✅ `fases/fase9-proposta-tecnica.md` | ✅ `guia-estudo-fase9-...md` | ✅ `fase9-tecnica-rede.md` |
| 10 — GRC com a técnica como prova | 2026-10-25 a 12-20 | #131–#174 | ✅ `fases/fase10-proposta-grc-prova-repetivel.md` | ✅ `guia-estudo-fase10-grc-prova-repetivel.md` | ✅ `fase10-grc-prova-repetivel-rede.md` |

## 3. Documentos de defesa e de GRC

| Documento | Para que serve | Última atualização | Estado |
|---|---|---|---|
| `defesa-e-grc/registo-riscos.xlsx` | Os 13 riscos (o #11 encerrado), com probabilidade × impacto, inerente e residual, e os critérios v1 da matriz | 2026-12-20 | ✅ todos confrontados com os critérios v1 na Fase 10; #12 e #13 novos no balanço 10.5 |
| `defesa-e-grc/declaracao-aplicabilidade-parcial.md` | Tratamento de cada risco e estado dos controlos ISO 27001 ligados a eles | 2026-12-20 | ✅ nível de prova dos 17 controlos no fecho da Fase 10 |
| `defesa-e-grc/mapa-cobertura-mitre-attack.md` | Os 19 ataques feitos no lab: o que a deteção apanha (🟢🟡🔴) | 2026-12-20 | 🟡 linhas 1 e 3 em 🟢 parcial desde 14/12 (#168); continua a faltar uma linha para o reconhecimento por scan de rede (T1046), detetado pelo Suricata |
| `defesa-e-grc/hardening-baseline.md` | Todas as defesas do lab, cada uma verificada ao vivo | 2026-12-20 | 🟡 ponto 12 novo (certificado da gestão); pontos 4, 5 e 11 verificados ao vivo na Fase 10; pontos 1 a 3, 6 e 7 sem verificação ao vivo desde 2026-09-25 |
| `defesa-e-grc/playbook-resposta-incidentes.md` | Como responder a um incidente (classificar → detetar → conter → erradicar → recuperar) | 2026-12-20 | ✅ Fase 0 e ponto das credenciais documentados, ainda não testados |
| `defesa-e-grc/politicas/` (4 políticas) | Controlo de acesso e passwords; registo e monitorização; vulnerabilidades e configuração; snapshots, cópias e capacidade | 2026-12-20 | ✅ revistas no balanço 10.5 (decisões por aplicar indicadas em cada uma) |
| `defesa-e-grc/tabela-resumo-ataques.xlsx` | Lista dos ataques feitos, com técnica e resultado | 2026-12-20 | ✅ coluna "Estado atual" atualizada no balanço 10.5; ataques até à Fase 6 |

## 4. Referência e apoio

| Documento | Para que serve | Última atualização | Estado |
|---|---|---|---|
| `guias-estudo/glossario.md` | Os termos técnicos do lab, explicados em linguagem simples | 2026-12-20 | ✅ termos da Fase 9 e da Fase 10 presentes (verificado a 2026-12-20) |
| `analise-rede/topologia-base.md` | A rede atual: máquinas, IPs, segmentos | 2026-12-20 | ✅ atualizada com evidência das entradas, sem nova confirmação máquina a máquina |
| `analise-rede/README.md` | O critério das fichas de análise de rede | 2026-12-20 | ✅ |
| `scripts/` | Scripts do lab (`dvwa-healthcheck.sh`, auditoria V1 e V2, `silencio/`) e lista de candidatos | 2026-12-20 | ✅ scripts da deteção de silêncio publicados, com hash igual ao instalado |
| `screenshots/` | 160 imagens, por data | 2026-11-08 | 🟡 contagem verificada a 2026-12-20; referências partidas não reverificadas desde a revisão de 2026-10-20 |
| `defesa-e-grc/regras-wazuh/` | As 20 regras próprias do Wazuh (`local_rules.xml`) | 2026-12-20 | ✅ hash igual ao da versão instalada (20/12) |
| `evidencias/` | Anexos de evidência de entradas do registo (6 ficheiros, da #149 ao bloco 10.4) | 2026-12-16 | ✅ |

## 5. O registo principal — secções transversais

O registo tem 174 entradas, sem números em falta. As secções que hoje são obrigatórias não existiam no início; decidiu-se não reescrever o histórico (opção B da revisão R3):

| Secção | Entradas sem ela (contagem automática, aproximada) | Estado |
|---|---|---|
| Consequência para a organização real / perspetiva da vítima | ~72, sobretudo das Fases 1 a 5 | ✅ por convenção: obrigatória a partir da #16; para trás, ver a síntese "Consequência para a organização" no guia de cada fase (revisão R3) |
| English summary | #1–#86 (começa na #87) | ✅ por convenção: obrigatório a partir da #87; para trás, ver o resumo de cada fase em `README.md` (revisão R3) |

## 6. Fora do git (só no computador)

| Pasta / ficheiro | O que é |
|---|---|
| `fases/roteiro-projeto-laboratorio-ciberseguranca.md` | Roteiro e parâmetros do projeto |
| `claude/` | Notas de trabalho, rascunhos e cópias de segurança das sessões |
| `posts linkedln /` | Posts do LinkedIn (o nome tem um erro e um espaço no fim) |
| `PlanoConteudoLinkedIn-atualizado.docx` | Plano de conteúdo do LinkedIn |
| `_to_delete/` | Ficheiros postos de lado para apagar (o ambiente de trabalho do Claude não pode apagar) |

## 7. Revisão geral (antes da Fase 10)

Revisão geral concluída a 2026-10-20 (R1 mapa · R2 glossário · R3 síntese por fase · R4 documentos atrasados · R5 checklist de fecho de fase). Erros menores adiados: `claude/balanco-9.10-inventario.md`. Próximo: proposta da Fase 10. **Fecho da Fase 10:** checklist de fecho aplicada a 2026-12-20 (ver Entrada #174).
