# Política de Controlo de Acesso e Passwords

**Empresa:** micro-empresa fictícia, 6-8 colaboradores (âmbito definido na Sessão 8.0)
**Data de aprovação:** 2026-09-28
**Dono da política:** Administração de sistemas
**Revisão:** anual, ou após qualquer incidente relacionado com acesso

**Histórico de revisões:** 2026-09-28 — 3.2 revista de 12 para 16 caracteres mínimos; secção 5 revista para separar autorização (Gerência) de execução (administração de sistemas). 2026-12-20 — balanço 10.5: secção 2 passa a abranger o gestor/cofre de credenciais, quando utilizado; 3.2 revista (frase-passe aleatória como método preferido; 16 é mínimo); acrescentadas 3.6 (mudança perante compromisso, não por calendário), 3.7 (verificação periódica das credenciais guardadas) e 3.8 (proteção do cofre de credenciais); exceção da secção 4 alargada à 3.6, limitada ao laboratório. 2026-12-26 (#177) — secção 4: condições da exceção das contas de serviço (desativadas fora das demonstrações a partir do bloco 11.4, responsáveis e prazo de revisão).

## 1. Objetivo

Garantir que o acesso aos sistemas da empresa é atribuído apenas a quem precisa dele para o seu trabalho, que cada acesso é autenticado de forma segura, e que as passwords seguem um padrão mínimo de robustez — reduzindo o risco de contas comprometidas serem usadas para aceder, alterar ou destruir informação.

## 2. Âmbito

Aplica-se a todas as contas de utilizador e contas de serviço nos sistemas da empresa: Controlador de Domínio, estações de trabalho, servidor da aplicação de encomendas, acesso remoto (VPN). Quando a organização utiliza um gestor/cofre de credenciais, este fica também abrangido, enquanto componente de gestão e proteção das credenciais (ver 3.8); a política não obriga à sua utilização.

## 3. Regras

- **3.1 Contas individuais.** Cada colaborador tem uma conta própria, nunca partilhada. Contas genéricas ("admin", "user") não são permitidas para uso de pessoas.
- **3.2 Robustez mínima.** Password com um mínimo de **16 caracteres** (mínimo, não máximo — passwords mais longas são bem-vindas), sem reutilização das últimas 5 passwords da mesma conta. **Método preferido:** frases-passe geradas aleatoriamente pelo gestor de passwords ou, na sua falta, por um gerador de passwords adequado — palavras efetivamente aleatórias, não frases escolhidas pelo utilizador — que cumpram também o mínimo de 16 caracteres. Conciliam comprimento elevado com introdução manual mais fiável onde não é possível colar (ex.: consolas de VMs). *(Valor revisto de 12 para 16 caracteres em 2026-09-28, por decisão do Pedro — alinhado com a tendência atual, refletida por exemplo no NIST SP 800-63B e em CIS Benchmarks, de priorizar o comprimento da password sobre regras de complexidade forçada como mistura obrigatória de símbolos/maiúsculas.)*
- **3.3 Bloqueio de conta.** Após 5 tentativas de login falhadas, a conta bloqueia durante 30 minutos. *(Já implementado e confirmado via GPMC — ver `hardening-baseline.md`, ponto 2.)*
- **3.4 Contas de serviço.** Cada conta de serviço (usada por uma aplicação, não por uma pessoa) tem uma password própria, distinta de qualquer conta de utilizador, e é revista sempre que o serviço associado muda. Onde a plataforma o permitir, deve usar-se uma gMSA (conta de serviço gerida, com rotação automática de password) em vez de uma password fixa.
- **3.5 Menor privilégio.** Nenhuma conta tem mais permissões do que as estritamente necessárias à sua função.
- **3.6 Mudança de passwords.** Uma password é mudada perante **suspeita fundamentada ou evidência de compromisso** da credencial — por exemplo, exposição efetiva da credencial a terceiros ou a um contexto não autorizado, ou acesso não autorizado — ou outra razão concreta que comprometa a sua segurança. **Não há rotação obrigatória por calendário** (3, 6 ou 12 meses): tende a levar a passwords mais fracas ou a variações triviais, sem reduzir o risco (alinhado com NIST SP 800-63B).
- **3.7 Verificação periódica das credenciais guardadas.** As credenciais **críticas** guardadas no gestor (contas de administração, contas de serviço, acessos remotos) são verificadas periodicamente quanto à sua **validade**. É **verificação, não rotação**: não obriga a mudar a password.
  - **Periodicidade (empresa):** semestral.
  - **Procedimento operacional do laboratório:** no fecho de cada fase.

  Condições da verificação: confirmar primeiro o sistema e a conta corretos; confirmar que a conta não está bloqueada nem próxima do limite de tentativas falhadas (regra 3.3: bloqueio após 5 falhas) — se não for possível confirmar esse estado, não se avança com a autenticação de teste; fazer **uma** tentativa de autenticação controlada por credencial. Uma falha é registada como **divergência por investigar** — pode resultar de password desatualizada, mas também de indisponibilidade do sistema, problema de rede, expiração da conta ou outro mecanismo de autenticação — e não se repetem tentativas. Regista-se a divergência e a sua resolução. Nas **contas de serviço**, respeita-se o método de autenticação próprio da conta, evitando testes interativos que interrompam serviços.
- **3.8 Proteção do cofre de credenciais.** Quando a organização utiliza um gestor/cofre de credenciais, este concentra o acesso a todas as outras credenciais e é protegido de forma reforçada:
  - **(a) Password mestra exclusiva** (não reutilizada noutro serviço), forte (frase-passe longa e aleatória), **nunca guardada dentro do próprio cofre** — memorizada ou guardada num local físico seguro de acesso controlado.
  - **(b) Autenticação multifator**, privilegiando a separação dos fatores (preferência por chave física ou dispositivo independente). Um segundo fator no mesmo equipamento do acesso principal oferece menor separação e não deve ser a única proteção adicional.
  - **(c) Mecanismo de recuperação** definido antecipadamente, protegido offline, de acesso controlado e **seguro** (não um atalho fraco, como apenas o email). Confirma-se periodicamente que o mecanismo **existe, está guardado e está acessível**, sem executar uma recuperação real. Esta confirmação não demonstra, por si só, que a recuperação funciona.

## 4. Exceção formal registada (risco aceite)

As contas de serviço `svc_sql` e `svc_legacy` mantêm-se, por decisão consciente e exclusivamente no ambiente de laboratório, com passwords que não cumprem a regra 3.2 (curtas/previsíveis), sem gMSA e sem aplicação da mudança prevista na 3.6, apesar de as credenciais terem sido comprometidas nas demonstrações. Esta exceção existe apenas para preservar a possibilidade de repetir os exercícios de Kerberoasting e AS-REP, não sendo aplicável a sistemas ou contas de produção — **nunca seria aceitável numa organização real**. Risco aceite formalmente na Sessão 8.3 (`declaracao-aplicabilidade-parcial.md`, controlos A.5.17/A.8.5), com origem na Fase 6 e documentado em `hardening-baseline.md`, ponto 8.

**Condições da exceção (2026-12-26, #177):**

- **Aceita a exceção:** Gerência. **Gere as contas:** Administração de sistemas.
- **Limites:** só `svc_sql` e `svc_legacy`, que não podem pertencer a grupos privilegiados.
- **Estado das contas:** ativas até ao bloco 11.4, para a 1.ª auditoria da Fase 11 registar a situação atual. A partir da alteração prevista no 11.4, desativadas fora das demonstrações autorizadas; encontrá-las ativas sem essa autorização é uma constatação.
- **Revisão:** no fecho da Fase 11 (11.5), com o risco #2, que permanece Alto até lá.
- **Pormenores e limitações:** `organizacao-simulada-acessos.md`, secção 10.

## 5. Responsabilidades

- **Gerência (dono do negócio):** autoriza a criação de uma conta nova (quando um colaborador entra) e a sua desativação (quando sai ou muda de função). É quem dá a ordem — a administração de sistemas nunca cria nem desativa uma conta por iniciativa própria.
- **Administração de sistemas:** executa a criação/desativação de contas mediante autorização da Gerência, configura o bloqueio de conta, revê periodicamente as contas de serviço.
- **Colaboradores:** não partilham passwords, reportam de imediato qualquer suspeita de acesso não autorizado à sua conta.

## Ligação a riscos e evidência

Risco #2 do `registo-riscos.xlsx` (Kerberoasting/AS-REP Roasting) — prova em Fase 6 e `hardening-baseline.md` ponto 8. Regra 3.3 (bloqueio de conta) já implementada e confirmada ao vivo (hardening-baseline, ponto 2).

**Domínios:** ISO/IEC 27001:2022 A.5.15 (controlo de acesso), A.5.17 (informação de autenticação), A.8.5 (autenticação segura).
