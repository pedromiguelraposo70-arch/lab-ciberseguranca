# Scripts — índice

Scripts do laboratório reunidos aqui à medida que a revisão fase a fase (analise-rede/) avança. Critério: privilegiar scripts de verificação/defesa; um script só entra aqui se acrescentar compreensão (não é um arquivo de tudo o que já foi escrito no registo).

Cada script, quando entrar, tem: o que faz (linguagem simples), entradas do registo relacionadas, como correr, e a nota "só para uso no lab".

## Candidatos identificados até agora

- Fase 1: nenhum candidato óbvio (fase de montagem de ambiente).
- Fase 2: nenhum candidato óbvio — fase essencialmente aplicacional (DVWA), sem componente de rede/infraestrutura a verificar por script.
- Fase 3: script de verificação de handshake WireGuard (`wg show` + confirmação de tráfego cifrado via captura), relacionado com a Entrada #56 (visibilidade de metadados apesar da cifra) — útil como ponto de partida se o vídeo-ponto sobre debugging de handshake (Fase 3) avançar.
- Fase 4: script de verificação de serviços mal configurados (FTP anónimo, partilha Samba `guest ok`, `bind-address` de base de dados exposto) — um "checklist automatizado" que confirma, a partir do Kali, se cada um dos três problemas das Entradas #59/#64/#65 ainda está presente; útil tanto como ferramenta de verificação como para reutilizar no início da Fase 5, para confirmar que o hardening aplicado realmente fechou os três pontos.
- Fase 5: script de verificação de egress filtering (a partir de cada VM, tentar ligações de saída a destinos de teste na internet e confirmar que são bloqueadas) — relacionado com as Entradas #72/#80; útil para reverificar depois de qualquer alteração de rede.
- Fase 6: script de deteção de poisoning ativo (correr `tcpdump`/análise de tráfego a captar respostas LLMNR/NBT-NS/mDNS não solicitadas na rede) — relacionado com a Entrada #98; serviria tanto como ferramenta de verificação contínua do hardening aplicado como como base para o vídeo-ponto sobre NTLM relay já identificado na Fase 6.
- Fase 7: script de verificação de saúde dos sensores (confirmar, via shell — não só GUI/dashboard —, que os processos Wazuh/Suricata estão mesmo vivos e vinculados à interface correta) — relacionado diretamente com a lição central da Entrada #99 (a GUI mostrava "a correr" quando o motor estava morto); é o candidato mais forte de toda a revisão, por resolver diretamente um problema real já vivido no lab.

**Atualização (revisão de 2026-10-20):** dos candidatos acima, só nasceu um script (`dvwa-healthcheck.sh`, Fase 9.4). Continuam por fazer, e ganharam relevância com a Fase 9: o da **Fase 7** (saúde dos sensores por shell — a ligação Suricata → Wazuh que falta, risco #10, precisa de uma verificação contínua) e o da **Fase 4** (serviços mal configurados — serviria ao inventário dos caminhos de escrita anónima no Servidor Vulnerável, incluindo o Samba e a pasta de upload a 777). Ideia da Fase 10 em estudo: um script de "auditoria num comando" que repita as provas já feitas e escreva um relatório datado (`claude/ideias-fase10-rascunho.md`).

## Scripts

### `dvwa-healthcheck.sh` (Fase 9.4)

**O que faz (simples):** de minuto a minuto, pergunta ao DVWA se está a responder (`curl` à porta 80, à espera do redirecionamento `302` para `login.php`). Se não responder, regista a falha e, à 2.ª falha seguida, reinicia o contentor sozinho. Distingue o DVWA em baixo (`FALHA-DVWA`) de o próprio Docker não responder (`FALHA-DOCKER`, só após 2 verificações, porque aí a recuperação não é garantida). Escreve tudo em `/var/log/dvwa-health.log`, que o Wazuh lê e transforma em alertas.

**Entradas do registo relacionadas:** #124 (criação e prova), #108 (o problema que o originou — DVWA parado sem ninguém dar conta).

**Onde vive / como corre:** no Servidor Vulnerável, em `/usr/local/sbin/dvwa-healthcheck.sh`, executado a cada minuto pelo cron do `root`. Esta cópia no repositório é a referência versionada.

**Só para uso no lab:** reinicia um serviço automaticamente e corre como `root`; feito para o ambiente isolado do laboratório, não para produção sem revisão.

### `auditoria-lab-v1.sh` (Fase 10, bloco 10.2)

**O que faz (simples):** pergunta ao Servidor Vulnerável, a partir da Kali, se três recusas continuam a acontecer: o FTP recusa o `anonymous`, o FTP recusa o nome `pedro` na fase `USER` e o Samba recusa o acesso sem credenciais. Escreve um relatório com a data, a origem e o resultado de cada teste: PASS (o serviço recusou), FAIL (o serviço não recusou: `230` aceitou; `331` pediu a password, sem recusar o utilizador) ou UNKNOWN (não houve resposta do serviço, ou a resposta não é nenhuma das esperadas; nunca conta como PASS). Inclui dois testes controlados, separados dos resultados reais: uma porta sem serviço (UNKNOWN) e a inversão da expectativa (FAIL). Testam a lógica do script, não uma falha real do serviço. Concretiza em parte o candidato da Fase 4 (FTP anónimo e Samba).

**Entradas do registo relacionadas:** #152 (construção e prova), #149 (os testes manuais de que parte).

**Onde vive / como corre:** na Kali, a cópia de trabalho `~/auditoria-v1.sh`; esta cópia no repositório é a referência versionada (SHA-256 `755f2463…851127e`). Corre-se à mão, na Kali: `./auditoria-v1.sh`. Não pede nem guarda passwords.

**Só para uso no lab:** o IP do alvo está escrito no script, só testa o Servidor Vulnerável do lab e os resultados só valem a partir da origem indicada no relatório. As limitações vão impressas no próprio relatório.

### `auditoria-lab-v2.sh` (Fase 10, bloco 10.2)

**O que faz (simples):** os mesmos três testes da V1 (o FTP recusa o nome `anonymous` na fase `USER`, o FTP recusa o nome `pedro` na fase `USER` e o Samba recusa o acesso sem credenciais), com a mesma classificação PASS / FAIL / UNKNOWN. A V2 acrescenta: um código de saída que uma ferramenta pode ler (`0` todos PASS; `1` pelo menos um FAIL; `2` nenhum FAIL, mas pelo menos um UNKNOWN); um resumo contado (testados / aprovados / falhados / inconclusivos); linhas no formato `[RESULTADO] controlo — método`; a versão do script no cabeçalho; e a gravação de cada relatório num ficheiro datado. Os dois testes controlados (porta sem serviço e inversão da expectativa) continuam separados e não entram no código de saída nem no resumo; testam a lógica do script, não uma falha real do serviço.

**Entradas do registo relacionadas:** #153 (construção e prova da V2), #152 (V1), #149 (os testes manuais de que parte).

**Onde vive / como corre:** na Kali, a cópia de trabalho `~/auditoria-v2.sh`; esta cópia no repositório é a referência versionada (SHA-256 `bbff9a09…0caf8a21`). Corre-se à mão, na Kali: `~/auditoria-v2.sh`, e o código de saída lê-se com `echo $?`. Cada execução grava `~/auditorias/auditoria-AAAAMMDD-HHMMSS.txt` na Kali. Não pede nem guarda passwords.

**Só para uso no lab:** o IP do alvo está escrito no script, só testa o Servidor Vulnerável do lab e os resultados só valem a partir da origem indicada no relatório. As limitações vão impressas no próprio relatório.

### Auditoria em duas partes (bloco 10.4, decisão A4)

O script da Kali verifica os controlos do Servidor Vulnerável; a cadeia de deteção (Suricata → Wazuh) verifica-se à parte, no Wazuh, com o verificador da deteção de silêncio.

- **Parte 1 — Kali:** `sha256sum ~/auditoria-v2.sh` — tem de dar `bbff9a09258e5bc3fae876b06cd891bf4195942882a1318a88dc23900caf8a21` (a cópia `scripts/auditoria-lab-v2.sh` deste repositório) — e depois `~/auditoria-v2.sh`.
- **Parte 2 — Wazuh**, com o lab em estado operacional há pelo menos 15 minutos: `sudo /usr/local/bin/lab-silencio.sh` e depois `sudo tail -n 2 /var/log/lab-silencio.log`. Esperado: `OK camada=1 camada=2 canarios=N`.

**Limitações:** nos 15 minutos seguintes à passagem ao estado operacional, o verificador fica em espera; verifica só o percurso do canário, não todos os eventos. **A parte 2 depende de scripts instalados localmente (verificador da deteção de silêncio) que ainda não estão publicados neste repositório**: o conteúdo público não chega, por si só, para reproduzir a auditoria completa. A prova de 15/12/2026 (#169) demonstra a execução bem-sucedida nessa sessão, não a reprodutibilidade a partir do repositório. *(Atualização 20/12/2026: os scripts foram publicados; ver a secção «Deteção de silêncio» abaixo. A prova de 15/12 continua a ser a última demonstração de funcionamento.)*

### Deteção de silêncio (bloco 10.4): `scripts/silencio/` e `defesa-e-grc/regras-wazuh/`

Publicado a 20/12/2026 (balanço 10.5). Os ficheiros do Wazuh foram copiados das versões instaladas na VM e comparados por SHA-256 com os originais, calculados na própria VM: são iguais byte a byte. Os do anfitrião são os ficheiros que estão a correr (atalhos em `~/bin`).

| Ficheiro | Onde corre | SHA-256 |
|---|---|---|
| `scripts/silencio/lab-canario.sh` | Wazuh, `/usr/local/bin/`, cron do root de 5 em 5 min | `659722bc40269bc6969ad8457d3e0afd6556c76d22795953accce205dd642007` |
| `scripts/silencio/lab-silencio.sh` | Wazuh, `/usr/local/bin/`, cron do root (2-59/5) | `e68d1156184bd13026a4aa93074156df50c6a3c9b02ce4307f4b4488d09a0909` |
| `scripts/silencio/cron-lab-silencio` | Wazuh, `/etc/cron.d/lab-silencio` | `4259fe25abbc34b839600fe387748d900792dd8dc8833a65e8bb640f1ff7adfa` |
| `scripts/silencio/lab-estado.sh` | anfitrião, `~/bin/` (atalho) | `55a6854f3e03721cf05bb4bb6ee0108fc48167dcd90c51541d873b92bd2e8e5c` |
| `scripts/silencio/lab-vigia-anfitriao.sh` | anfitrião, `~/bin/` (atalho) | `a32871d7d428f0319a374fa4570ce0d0cff93ab6fae8884da1e1667e493634c3` |
| `defesa-e-grc/regras-wazuh/local_rules.xml` | Wazuh, `/var/ossec/etc/rules/` | `599f89eae28a019d6413ea4611b7526cf5da283736f39be6fc23a77e08c309d7` |

**Três estados distintos:**
- **Publicado:** os seis ficheiros estão neste repositório desde 20/12/2026.
- **Íntegro:** o hash é igual ao instalado, verificado a 20/12/2026. Uma alteração posterior na VM ou no anfitrião deixa de corresponder a estes hashes. Para confirmar, repete-se o `sha256sum` no sítio onde o ficheiro corre.
- **Funcionamento demonstrado:** a última prova é de 15/12/2026 (#169), com `OK camada=1 camada=2 canarios=3`. A publicação e a igualdade dos hashes não são uma nova demonstração.

**Sobre o `local_rules.xml`:** contém as 20 regras próprias do laboratório, de várias áreas: Kerberos, enumeração do AD, auditd, DVWA e deteção de silêncio (100200 a 100204 e 100210). Publicar o ficheiro não significa que todas as regras tenham sido testadas ou demonstradas. O estado de cada uma está no diário e no registo de riscos.

**Limitações:**
- Não está publicado o bloco `<localfile>` do `ossec.conf` que faz o Wazuh ler `/var/log/lab-silencio.log` (resumido na #166).
- A reprodução noutro ambiente exige também os certificados do indexer, o ID do agente do OPNsense (005) e as variáveis guestinfo do VMware, que dependem da instalação.
- Os restantes rascunhos e os testes feitos fora do lab continuam em `claude/silencio/` e não são publicados.

### `auditoria-acessos-v1.ps1` e `referencia-acessos.json` (Fase 11, bloco 11.1)

**O que faz (simples):** compara as contas e os grupos do AD com uma lista do que está aprovado, e diz onde não batem certo. Aplica os seis critérios (AC-01 a AC-06) do documento da organização simulada. Cada resultado é CONFORME, CONSTATACAO (ALTA, MEDIA ou BAIXA) ou NAO_VERIFICAVEL; uma falha de leitura nunca conta como conforme. Só lê o AD: grava um relatório datado e não altera contas nem grupos. O script fica igual nas três auditorias da Fase 11; a referência só muda por decisão registada.

**Entradas do registo relacionadas:** #180 (construção e teste), #177 a #179 (organização, contas, grupos e permissões que servem de referência).

**Onde vive / como corre:** no DC, em `C:\auditoria\`, com os dois ficheiros na mesma pasta. Corre-se à mão, no PowerShell: `C:\auditoria\auditoria-acessos-v1.ps1`. Cada execução grava `auditorias\acessos-AAAAMMDD-HHMMSS.txt` na pasta do utilizador. Código de saída: `0` tudo conforme; `1` há constatações; `2` sem constatações, mas com critérios não verificáveis. Não pede nem guarda passwords.

| Ficheiro | SHA-256 |
|---|---|
| `auditoria-acessos-v1.ps1` | `2ac3f68805200f044ad94a5503454fc19b44885df13fad39a1b0f7fbdafbf353` |
| `referencia-acessos.json` (R1) | `9595b726453363ea5bc9298ab1fd66bff8bba1a7fb80b1ff3371316cb7643243` |

O relatório mostra estes hashes, calculados após normalização dos fins de linha. O `Get-FileHash` no Windows calcula o hash sobre o conteúdo efetivo dos ficheiros, incluindo os fins de linha, pelo que apresenta valores diferentes.

**Limitações:** no AD do lab, a deteção só foi provada para um tipo de erro (AC-03); os outros foram testados num AD simulado, sem validação independente. As restantes limitações vão impressas no próprio relatório.

**Só para uso no lab:** a referência descreve a organização simulada, com nomes fictícios.

### `sorteio-anomalias-v1.ps1` (Fase 11, bloco 11.1)

**O que faz (simples):** prepara a auditoria de acessos. Confirma que o AD está na linha de base, escolhe ao acaso entre 5 e 8 anomalias (contas órfãs, privilégios indevidos, ex-colaboradores ativos, aninhamento), guarda-as numa chave e aplica-as no AD. No ecrã mostra só `CONFERE` ou `NAO CONFERE` e a impressão digital da chave, sem apresentar o número nem o conteúdo das anomalias sorteadas.

**Altera o AD.** Cria contas, repõe a palavra-passe e ativa a conta de um ex-colaborador, e junta contas e grupos a grupos. Não apaga nada. Só atua com `-Executar`, e recusa-se a correr se já existir uma chave. Exige snapshot do DC antes.

**Entradas do registo relacionadas:** #181 (execução), #180 (script de auditoria), #177 (regras do sorteio).

**Onde vive / como corre:** no DC, em `C:\auditoria\`, com o script de auditoria e a referência na mesma pasta. Corre-se uma vez, com `C:\auditoria\sorteio-anomalias-v1.ps1 -Executar`. Se der `NAO CONFERE`, repõe-se o snapshot e repete-se; todas as execuções ficam registadas. A chave fica em `C:\sorteio\chave.json` e não deve ser aberta nem publicada antes de concluída a auditoria. SHA-256 do script: `c5d49b9aa45d443e9dec963b53003a04687855b0033b174d1cac565d33982588`.

**Limitações:** `CONFERE` é a verificação do próprio script: compara contas de utilizador, o seu estado e os membros diretos dos grupos, e não vê permissões nem outros atributos. Sem validação independente.

**Só para uso no lab:** introduz falhas de propósito numa organização simulada. Não correr noutro domínio.
