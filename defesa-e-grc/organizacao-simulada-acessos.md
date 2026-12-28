# Organização simulada e critérios de auditoria de acessos (Fase 11)

**Aprovação das decisões:** 2026-12-26, pelo Pedro (bloco 11.0, Entrada #177).
**Para que serve:** é a referência escrita das três auditorias da Fase 11. O AD compara-se com este documento, e não o contrário.
**Revisão:** só por decisão registada; no fecho da Fase 11 (11.5).
**Estado:** contas, grupos e pertenças criados a 27/12/2026 (#178). As permissões da `adm.rui.valadas` foram atribuídas e testadas em nove operações (#179). O script de auditoria foi testado com os seis critérios a 28/12/2026 (#180). As anomalias foram sorteadas e aplicadas no AD a 28/12/2026 (#181), por isso o AD já não corresponde, de propósito, a este documento. A 1.ª auditoria ainda não foi realizada.

**Decisões anteriores consultadas:** #107 (empresa, tamanho, âmbito; setor na adenda de 29/09), #108 (ativos e donos), política de controlo de acesso e passwords (papéis), planeamento da Fase 11 (secção 0). Mantêm-se todas.

## 1. Empresa (aprovada na #107)

Micro-empresa fictícia, sem nome («a empresa»). Pequeno retalhista com vendas online, 6 a 8 colaboradores.

## 2. Dimensão ao longo da fase

| Etapa | Colaboradores ativos |
|---|---|
| Início (11.1) | 7, mais 2 ex-colaboradores |
| Entrada (11.2) | 8 |
| Mudança de função (11.2) | 8 |
| Saída (11.3) | 7 |

[LIMITAÇÃO] Com esta dimensão testam-se procedimentos e detetam-se falhas concretas; não se tiram percentagens nem tendências representativas.

## 3. Funções

| Função | Pessoas | O que faz |
|---|---|---|
| Gerência | 1 | Dirige e autoriza contas e acessos |
| Administração de sistemas | 1 | Cria, altera e desativa contas, por ordem da Gerência |
| Atendimento e vendas | 2 | Trata encomendas e clientes |
| Armazém e expedição | 2 | Prepara e envia as encomendas |
| Contabilidade e RH | 1 | Faturas, pagamentos e dados dos colaboradores |

- Quem autoriza (Gerência) não é quem executa (Administração de sistemas).
- A capacidade técnica da Administração de sistemas para gerir acessos não lhe dá direito de acesso a toda a informação da empresa.

## 4. Separação entre RH e estado das contas

- A lista de RH tem só pessoas, funções e datas. Quem tem data de saída é ex-colaborador; quem não tem está ao serviço.
- As anomalias são geradas ao acaso no 11.1, dentro dos tipos previstos no planeamento: contas órfãs, privilégios indevidos, ex-colaboradores ativos e aninhamento.
- Só podem afetar a organização simulada: contas de colaboradores e ex-colaboradores, `adm.rui.valadas`, grupos F- e A-, `P-Gestao-Contas` e contas criadas pelo próprio sorteio. Nunca afetam as contas da secção 9 nem os grupos predefinidos do Windows e do domínio, incluindo `Domain Admins`.
- O sorteio altera só o AD, nunca este documento.
- A chave fica fora da documentação a auditar e não é revelada ao auditor antes da conclusão da auditoria. O seu hash é registado numa entrada do diário, com commit e push antes da auditoria. [LIMITAÇÃO] Permite verificar se a chave foi alterada; não prova que o sorteio foi justo nem que as anomalias foram bem introduzidas.
- Depois do sorteio, confirma-se que o AD tem todas as anomalias da chave, e só essas, sem revelar o seu conteúdo ao auditor antes da conclusão da auditoria.
- As contas dos dois ex-colaboradores têm situações diferentes e verificáveis.

## 5. Lista de RH

| N.º | Nome (fictício) | Função / última função | Entrada | Saída | RID (sufixo do SID) |
|---|---|---|---|---|---|
| C01 | Helena Prates | Gerência | 2021-03-01 | — | 1615 |
| C02 | Rui Valadas | Administração de sistemas | 2022-01-10 | — | 1616 |
| C03 | Marta Quintela | Atendimento e vendas | 2022-05-02 | — | 1617 |
| C04 | Tiago Serrano | Atendimento e vendas | 2024-02-05 | — | 1618 |
| C05 | Nuno Barradas | Armazém e expedição | 2021-09-06 | — | 1619 |
| C06 | Sara Mourinha | Armazém e expedição | 2025-04-07 | — | 1620 |
| C07 | Teresa Lobato | Contabilidade e RH | 2021-06-01 | — | 1621 |
| C08 | Bruno Falcato | Atendimento e vendas | 2023-03-06 | 2026-09-30 | 1622 |
| C09 | Carla Rebocho | Armazém e expedição | 2023-10-02 | 2026-11-13 | 1623 |

- Para quem saiu, a função indicada é a última exercida.
- Nome da conta: `nome.apelido`, em minúsculas e sem acentos (ex.: `marta.quintela`). Se houver colisão de nomes, acrescenta-se um elemento diferenciador; uma conta nunca é reutilizada para outra pessoa.
- RID (sufixo do SID): identifica a conta dentro deste domínio; o prefixo do domínio foi omitido. Recolhido a 27/12/2026 (#178).

## 6. Matriz de acessos por função

E = consulta e altera; L = só consulta; — = sem acesso.

| Informação | Gerência | Adm. sistemas | Atendimento e vendas | Armazém e expedição | Contabilidade e RH |
|---|---|---|---|---|---|
| Encomendas e stock | L | — | E | E | L |
| Dados de clientes | L | — | E | — | L |
| Faturação e pagamentos | L | — | — | — | E |
| Dados de RH | L | — | — | — | E |
| Contas e acessos (AD) | autoriza, sem acesso técnico | E | — | — | — |

- **Armazém e expedição:** o acesso às encomendas inclui apenas os dados necessários à preparação e entrega, nomeadamente a morada de expedição. Não permite consultar fichas completas, histórico ou outros dados de clientes.
- **Gerência, em «Contas e acessos»:** «autoriza» é uma aprovação de gestão, não uma permissão técnica no AD. Não corresponde a nenhum grupo.
- [LIMITAÇÃO] A matriz diz o que é autorizado, não o que é tecnicamente impossível: um administrador do domínio consegue dar acessos a si próprio.
- [LIMITAÇÃO] A distinção entre morada e ficha do cliente não se verifica pelos grupos do AD: depende da aplicação.

## 7. Grupos do AD

**Grupos de função** (global; as pessoas entram só aqui): `F-Gerencia`, `F-Sistemas`, `F-Vendas`, `F-Armazem`, `F-Contabilidade-RH`.

**Grupos de acesso** (domínio local; só recebem grupos de função): `A-Encomendas-L`, `A-Encomendas-E`, `A-Clientes-L`, `A-Clientes-E`, `A-Faturacao-L`, `A-Faturacao-E`, `A-RH-L`, `A-RH-E`.

| Grupo de função | É membro de |
|---|---|
| `F-Gerencia` | `A-Encomendas-L`, `A-Clientes-L`, `A-Faturacao-L`, `A-RH-L` |
| `F-Sistemas` | nenhum (a gestão de contas faz-se com a conta de administração, secção 8) |
| `F-Vendas` | `A-Encomendas-E`, `A-Clientes-E` |
| `F-Armazem` | `A-Encomendas-E` |
| `F-Contabilidade-RH` | `A-Encomendas-L`, `A-Clientes-L`, `A-Faturacao-E`, `A-RH-E` |

- **Regra:** uma pessoa, um grupo F-; os acessos de que precisa são atribuídos a esse grupo. Acumular funções exige uma decisão explícita e registada, nunca uma exceção informal.
- Uma pessoa com dois grupos F- sem essa decisão, ou diretamente num grupo A-, é uma constatação.
- **Localização no AD:** `Empresa`, dentro de `Lab`, com `Colaboradores` (contas C01 a C09), `Grupos` (F- e A-) e `Administracao` (`adm.rui.valadas` e `P-Gestao-Contas`). A localização não demonstra, por si só, nenhum limite de permissões.
- [LIMITAÇÃO] Os grupos representam os acessos; não há, por agora, pastas nem aplicações ligadas a eles. A auditoria verifica a pertença aos grupos, não a abertura de ficheiros.

## 8. Contas de administração

Decisões anteriores consultadas: #125 e #142 (a `Administrator` é, à data de 26/12/2026, a única conta de administração configurada no domínio; a sua perda, em outubro, obrigou a reverter o DC).

| Conta | Utilização | Privilégio pretendido | Configurado e comprovado? |
|---|---|---|---|
| `rui.valadas` | Trabalho diário | Nenhum; membro de `F-Sistemas` | Sim: conta e pertença (#178) |
| `adm.rui.valadas` | Criar, alterar e desativar contas; gerir os grupos F- e A- | Limitado às contas e grupos da empresa; não é Domain Admin | Conta (RID 1624), pertença e permissões, sim (#178, #179). Limite comprovado nas operações testadas |
| `Administrator` | Emergência e manutenção do DC | Domain Admin | Existe e é Domain Admin; o uso só em emergência é uma regra, ainda não praticada |

- A `adm.rui.valadas` pertence ao grupo `P-Gestao-Contas`, e é o seu único membro previsto. Conta, grupo (global) e pertença criados a 27/12/2026 (#178).
- O `P-Gestao-Contas` só recebe contas `adm.`, nunca contas de utilização diária.
- Estado esperado das três contas: ativas.
- [LIMITAÇÃO] O nome do grupo não garante o limite. O limite depende das permissões atribuídas no AD, e só se afirma depois de verificado: o que a conta consegue fazer e o que lhe é recusado.
- **Permissões delegadas ao `P-Gestao-Contas` (#179):** em `Colaboradores`, criar contas, alterar os seus dados, ativar, desativar e repor palavras-passe; em `Grupos`, gerir os membros. Não inclui apagar contas.
- Requisito verificado a 27/12/2026 (#179): a `adm.rui.valadas` não pode alterar o próprio `P-Gestao-Contas`, para não aumentar os seus privilégios. Teste feito: acrescentar um membro ao grupo; recusado.
- [LIMITAÇÃO] A `adm.rui.valadas` é dona das contas que criar e pode, em princípio, alterar as permissões delas. Não foi testado, e é uma questão diferente do limite sobre o `P-Gestao-Contas`.
- [LIMITAÇÃO] A perda da `Administrator` continua sem solução de recuperação. A segunda conta de emergência decide-se no 11.4.

**Grupos privilegiados e membros previstos (AC-05).** Lista fixada a 27/12/2026 (#178), antes da 1.ª auditoria. Não se altera para coincidir com o que a auditoria observar.

| Grupo privilegiado | Membros previstos |
|---|---|
| Domain Admins | `Administrator` |
| Enterprise Admins | `Administrator` |
| Schema Admins | `Administrator` |
| Administrators | `Administrator`, `Domain Admins`, `Enterprise Admins` |
| Group Policy Creator Owners | `Administrator` |
| Account Operators | vazio |
| Server Operators | vazio |
| Backup Operators | vazio |
| Print Operators | vazio |
| DnsAdmins | vazio |
| `P-Gestao-Contas` | `adm.rui.valadas` |

## 9. Contas fora da lista de RH

[FACTO] Listadas no DC a 26/12, cerca das 19:58 (`Get-ADUser`, `Get-ADServiceAccount`): 6 contas de utilizador e 2 gMSA, as esperadas pelo registo.

| Conta | RID | Tipo | Estado esperado | Responsável | Justificação |
|---|---|---|---|---|---|
| `Administrator` | 500 | Incorporada, privilegiada | Ativa | Administração de sistemas | Emergência e manutenção do DC |
| `Guest` | 501 | Incorporada | **Desativada** | Administração de sistemas | Vem com o Windows; não se usa |
| `krbtgt` | 502 | De sistema | **Desativada** (normal) | Administração de sistemas | Conta especial do Kerberos, usada pelo KDC. Não pode ser eliminada nem ativada no AD: o estado é imposto pelo sistema, não por política |
| `uteste` | 1103 | Técnica, de teste | Ativa | Administração de sistemas | Testes do lab e exercício de saída (11.3) |
| `svc_sql` | 1105 | De serviço | Ativa | Administração de sistemas | Exceção formal (secção 10) |
| `svc_legacy` | 1106 | De serviço | Ativa | Administração de sistemas | Exceção formal (secção 10) |
| `svc_gmsa01` | 1107 | De serviço, gerida (gMSA) | Ativa | Administração de sistemas | Demonstração da 9.1; sem utilização identificada |
| `svc_gmsa02` | 1109 | De serviço, gerida (gMSA) | Ativa | Administração de sistemas | Demonstração do método completo; sem utilização identificada |

- **RID:** lidos no DC a 28/12/2026 (#180), depois de os nomes e os estados estarem aprovados. Identificam a conta mesmo que o nome mude.
- **Regra:** uma conta que não esteja na lista de RH, na secção 8 nem nesta tabela é uma constatação. Uma conta com estado diferente do esperado também.
- «Responsável» é quem gere a conta, não necessariamente quem a usa nem o dono funcional.
- `svc_gmsa01` e `svc_gmsa02`: não se alteram agora; a 1.ª auditoria avalia-as. Pode concluir que não há utilização identificada no cenário documentado, mas não que ficou provada a ausência de qualquer utilização.
- As contas de computador ficam fora desta auditoria.

## 10. Exceção das contas de serviço `svc_sql` e `svc_legacy`

Decisões anteriores consultadas: política de controlo de acesso (secção 4), risco #2, reavaliação da Fase 10 e #172 (regras 100011 e 100012 por reverificar).

- **Decisão:** a exceção mantém-se, mas as duas contas passam a estar desativadas fora das demonstrações autorizadas. As passwords não mudam.
- **Aceita a exceção:** Gerência. **Gere as contas:** Administração de sistemas.
- **Limites:** só estas duas contas; não pertencem a grupos privilegiados.
- **11.1:** a 1.ª auditoria regista o estado atual (ativas), antes de qualquer alteração.
- **11.4:** verifica-se se algum serviço as utiliza; desativam-se; testa-se o efeito.
- **Depois do 11.4:** o estado esperado é «desativada». Encontrá-las ativas fora de uma demonstração autorizada é uma constatação.
- **11.5:** a exceção e o risco #2 são revistos com base na evidência.
- [POR VERIFICAR] Que o Kerberoasting e o AS-REP Roasting deixam de funcionar com as contas desativadas.
- [LIMITAÇÃO] Desativar impede novas autenticações, mas não revoga automaticamente sessões nem bilhetes já emitidos.
- [LIMITAÇÃO] A desativação depende de um gesto manual depois de cada demonstração.
- O risco #2 permanece **Alto** até à reavaliação: reduzir a exposição não é resolver o risco.

## 11. Critérios de auditoria

Iguais nas três rondas. Cada critério compara o AD com uma referência escrita.

| N.º | Critério | Referência | Controlo |
|---|---|---|---|
| AC-01 | Cada conta do AD consta de uma das três fontes: lista de RH, contas de administração ou contas fora da lista | Secções 5, 8 e 9 | A.5.16 |
| AC-02 | O estado de cada conta é o definido na referência: ativa para quem está ao serviço; desativada até ao fim do dia da saída para quem saiu; o indicado nas secções 8, 9 e 10 para as contas de administração e as contas fora da lista | Secções 5, 8, 9 e 10 | A.5.16, A.5.18 |
| AC-03 | Cada colaborador ativo pertence a um só grupo F-, o da sua função; quem saiu não pertence a nenhum | Secções 5 e 7 | A.5.15, A.5.18 |
| AC-04 | Os grupos A- só têm grupos F-, e exatamente os da matriz | Secções 6 e 7 | A.5.15 |
| AC-05 | Os grupos privilegiados (lista da secção 8, fixada a 27/12/2026, antes da 1.ª auditoria) só têm os membros previstos, contando os indiretos | Secção 8 | A.8.2 |
| AC-06 | As contas de serviço têm uso identificado, ou uma exceção aprovada e dentro das condições | Secções 9 e 10 | A.5.16, A.5.17 |

**Resultado de cada critério:** conforme; constatação; ou não verificável, com o motivo.

**Gravidade de uma constatação:** alta, se envolver privilégios de administração ou a conta ativa de quem saiu; média, se der acesso a informação fora da matriz; baixa, nos restantes casos. É uma classificação inicial: pode subir se surgir evidência de consequências mais graves.

- **AC-02, prazo:** o fim do dia da saída é o limite máximo. Havendo hora de saída conhecida, o acesso termina quando cessa a autorização da pessoa.
- **AC-02, o que se consegue provar:** o estado da conta vê-se no AD; a hora da desativação regista-se no evento 4725 do DC, a confirmar no Wazuh. A hora da saída, a hora da desativação e a diferença entre as duas são três dados distintos. A lista de RH só tem datas, por isso verifica-se o prazo diário e não o atraso em horas.
- [LIMITAÇÃO] As contas dos ex-colaboradores C08 e C09 são criadas no 11.1, depois das datas de saída fictícias. Nelas verifica-se só o estado, não o cumprimento do prazo.
- **AC-06:** «sem utilização identificada» não equivale a «provado que não é usada».
- **Comparabilidade:** as perguntas não mudam entre rondas. O estado esperado pode mudar, se houver uma decisão documentada (ex.: `svc_sql` e `svc_legacy` depois do 11.4).
- Critério excluído: contas sem uso há 90 dias. As contas são simuladas e ninguém entra com elas; dariam falsos alarmes.
