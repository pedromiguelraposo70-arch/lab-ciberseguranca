# Guia de Estudo — Fase 10: GRC com a técnica como prova — da prova pontual à verificação repetível

## 1. O que foi esta fase, em 30 segundos

A Fase 9 deixou vários controlos provados uma vez. A Fase 10 perguntou: **conseguimos voltar a provar, pelo mesmo método, e dizer em que nível de prova está cada controlo?** Foram seis blocos (10.0 a 10.5), nas Entradas #131 a #174, com uma regra: GRC como objetivo, a técnica como prova. No fim, cada um dos 17 controlos da Declaração de Aplicabilidade diz em que nível ficou: pontual, repetível ou contínuo. Nenhum chegou ao contínuo, e isso fica escrito.

**Analogia:** a Fase 9 foi a obra com fotografias de cada reparação. A Fase 10 foi a lista de verificação de manutenção do prédio: o que se verifica, como, e o que fica escrito para provar que foi verificado.

## 2. Bloco 10.0 — Medir antes de mexer (#131 a #136)

- Mediu-se a ocupação dos discos sem apagar nada, e descobriu-se espaço que o `du` não mostrava (#131). No DC, os ficheiros de snapshot ocupavam cerca de 80% da VM (#132).
- Aprovou-se, regra a regra, a **política de snapshots, cópias e capacidade** (#133): nenhum snapshot sai só por ser antigo; verificar antes de remover; limites de ocupação dos discos.
- Os critérios de aceitação entraram no registo de riscos, e o risco das cópias deixou de estar só aceite (#134).
- Encontrou-se na firewall uma regra «temporária» de outubro ainda ativa (#135).

**Lição:** um snapshot não é uma cópia de segurança. Está no mesmo disco da VM: se o disco morre, morrem os dois.

**Perspetiva da vítima:** uma pequena empresa que confia nos snapshots descobre, no dia da avaria do disco, que não tem nada para repor.

## 3. Bloco 10.1 — Menor privilégio no Servidor Vulnerável (#137 a #151)

- Inventário dos controlos de escrita e testes de funcionamento: o FTP anónimo recusava, mas o Samba de convidado gravava e apagava (#139); uma conta local saía da sua pasta e gravava noutra (#141).
- Correção numa sessão separada (#149): FTP limitado à `testftp`, confinada à sua pasta; Samba sem convidado; permissões de 777 para 750. Validado a partir da Kali.
- Uma password em claro encontrada no histórico de comandos do Ubuntu Desktop (#146), removida e trocada (#149).
- Fonte de tempo do domínio decidida ao nível do desenho (DC → OPNsense → NTP externo), sem execução (#144).
- Passwords repostas acima de 16 caracteres (#151).

**Lição:** investigar, documentar, resolver e provar que continua — em sessões separadas. Testa-se o **comportamento** (o anónimo consegue escrever?), não o **estado** (as permissões dizem 777).

**Perspetiva da vítima:** uma pasta partilhada «só para documentos» onde qualquer pessoa da rede, sem conta, consegue apagar ficheiros.

## 4. Bloco 10.2 — Do teste à mão ao teste repetível (#152 a #154)

- Três controlos testados à mão e transformados num script de auditoria, corrido a partir da Kali (V1, #152): o FTP recusa o `anonymous`, recusa o `pedro`, e o Samba recusa o acesso sem credenciais.
- V2 (#153): códigos de saída, resumo contado, relatório datado. Resultado PASS / FAIL / UNKNOWN — e UNKNOWN **nunca** conta como PASS.
- O script testa-se a si próprio com dois testes controlados: uma porta sem serviço e a expectativa invertida.

**Lição:** não se automatiza um controlo que ainda não se sabe testar à mão. E um script de auditoria também tem de provar que deteta uma falha, não só que diz «passou».

## 5. Bloco 10.3 — Um desvio fundamentado e um risco encerrado (#155 a #158)

- O segmento próprio para a Kali foi criado no VMware, mas não ficou em uso: um impedimento técnico sem via clara e a decisão de não forçar o plano. A Kali ficou na DMZ como exceção documentada (#155).
- Risco #11: as chaves privadas dos certificados da página de gestão do OPNsense estavam expostas; os certificados foram substituídos por novos, assinados por uma CA interna nova, e o risco foi encerrado por condição extinta (#156).
- R6: suporte das cópias independentes decidido (disco externo), por adquirir; exceção temporária ao risco #8 (#157).
- Retenção de 90 dias do Wazuh confirmada (#158).

**Lição:** um desvio ao plano não é um falhanço se for fundamentado e escrito. Uma exceção tem prazo e condição de revisão; não se torna permanente por esquecimento.

## 6. Bloco 10.4 — A cadeia de deteção, ponta a ponta (#159 a #169)

- Um agente Wazuh esquecido no OPNsense enviava para o Wazuh da UC, e o Suricata não via ataques web (#159).
- A atualização do Wazuh foi **travada pelo limite de espaço** (R4) e revertida (#160): o controlo de capacidade funcionou como travão.
- A página de gestão e o SSH da firewall estavam ao alcance da DMZ (#162).
- Wazuh atualizado (4.14.11), Suricata ligado ao Wazuh e **deteção de silêncio** montada e testada (#166): um canário atravessa OPNsense → Suricata → Wazuh de 5 em 5 minutos; se não chegar, há alerta.
- As regras web do Suricata só passaram a detetar ataques vindos da DMZ quando a rede de casa ficou só a LAN; o pedido de SQLi de teste só gerou alerta com ponto e vírgula (#167, #168).
- Consolidação (#169): risco #10 reclassificado para Alto; revisão dos alertas do Suricata em cada sessão.

**Lição:** ter duas ferramentas não quer dizer que estejam ligadas. E uma deteção que se cala sem avisar pode ser pior do que não ter deteção, porque dá falsa confiança — daí a deteção de silêncio.

**Perspetiva da vítima:** uma empresa com SIEM «verde» durante semanas, que descobre depois do ataque que os alertas da firewall nunca chegaram.

## 7. Bloco 10.5 — Reverificar e fazer o balanço (#170 a #174)

- Reverificação #4 (DVWA): o ramo de falha do Docker **nunca tinha alertado** — erro de desenho desde a 9.4, corrigido (#171).
- Reverificação #2 (Kerberos): parcial; a deteção do pedido de TGT verificada ao vivo; o resto depende do segmento da Kali (#172).
- Reverificação #7 (enumeração do AD): a enumeração lenta continua sem deteção; risco residual aceite formalmente (#173).
- Balanço (#174): seis riscos revistos ou criados; políticas de passwords, de registo e monitorização (critérios de declaração de incidentes) e de snapshots revistas; Fase 0 no playbook; scripts do silêncio publicados a partir das cópias instaladas; nível de prova de cada controlo na SoA.

**Lição:** um controlo provado uma vez não fica provado para sempre. A reverificação #4 encontrou uma falha que estava lá desde o início.

## 8. Como nos podemos defender (resumo transversal)

- **Documentado não é demonstrado.** Uma regra escrita hoje só conta como evidência depois de aplicada a um caso.
- **Dizer o nível de prova de cada controlo** (pontual, repetível, contínuo) em vez de um «implementado» genérico.
- **Snapshots não são cópias,** e uma cópia só vale depois de um teste de reposição.
- **Publicar não é provar:** um hash igual prova que o ficheiro é o mesmo, não que funciona.
- **Um teste autorizado não serve de desculpa:** o que excede os limites, ou o que estraga, é avaliado como qualquer outro evento.
- **Uma deteção precisa de avisar quando se cala.**
- **Na dúvida, incidente provisório:** é melhor reclassificar depois do que atrasar a resposta.

## 9. Consequência para a organização

Esta fase mostra o que uma auditoria procuraria: não se um controlo existe, mas **que prova há de que funciona, e com que frequência se volta a provar**. Uma organização que só tem políticas aprovadas ainda não tem prova (o «—» da escala); uma que testou uma vez está no nível 1; a que repete o teste pelo mesmo método, com registo, está no nível 2. A diferença pode ser decisiva para demonstrar diligência depois de um incidente, em vez de apresentar apenas documentos.

## 10. Estado de compreensão (honesto)

*Revisto e aprovado pelo Pedro a 2026-12-20.*

- **Onde o raciocínio foi mais próprio:** nas decisões de GRC, sobretudo ao distinguir risco aceite de risco encerrado, evidência de documentação e controlo implementado de controlo demonstrado. Também na capacidade de questionar conclusões que não correspondiam exatamente aos factos observados, como aconteceu com o segmento da Kali, a deteção de SQLi e a condição de paragem por falta de espaço.
- **Onde a compreensão ainda está a assentar:** na interpretação técnica das regras do Suricata e da influência do `HOME_NET`, na lógica de correlação e frequência das regras do Wazuh e na relação entre snapshots, cadeias de discos e cópias independentes. Estou a melhorar a compreensão destes temas, embora ainda não a tenha adquirido.
- **Momentos em que o cansaço pesou:** o cansaço é aleatório: umas vezes interfere, outras não.

**Fase 10 do roteiro concluída** (Entradas #131 a #174).
