# Glossário

Termos técnicos usados ao longo do registo, explicados de forma simples. Atualizado incrementalmente — sempre que aparece um termo novo numa entrada, acrescenta-se aqui (por ordem alfabética).

**4662 (evento de segurança do Windows)** — evento que o controlador de domínio regista quando alguém lê ou altera um objeto do Active Directory (um utilizador, um grupo, um computador) e esse objeto tem uma SACL a vigiá-lo. Só aparece se a auditoria "Directory Service Access" estiver ligada *e* existir uma SACL no objeto; sem isso o DC não regista nada. No lab, uma recolha BloodHound gera cerca de 537 destes eventos em poucos segundos, enquanto o DC gera um por hora sozinho (replicação). (Entrada #120)

**Account Lockout Policy (Política de bloqueio de conta)** — conjunto de definições do Active Directory que bloqueia automaticamente uma conta de utilizador depois de um número definido de tentativas de login falhadas seguidas (no lab, 5 tentativas, com bloqueio de 30 minutos). Configurada na `Default Domain Policy` e testada na prática na Entrada #74, forçando o bloqueio da conta `uteste` — é uma das defesas mais diretas contra ataques de força bruta, ligando diretamente à Fase 2 do projeto.

**Aceitação do risco** — decisão consciente de considerar tolerável o risco residual, sem exigir mais tratamento naquele momento. Deve ficar registada, com quem decide, a justificação e a revisão aplicável. No lab, os critérios estão na folha "Matriz P x I (referência)" do `registo-riscos.xlsx` (decisão 6): **Baixo** aceita-se com registo; **Médio** exige justificação e revisão definida; **Alto ou Crítico** exige tratamento ou uma exceção temporária. Aceitar um risco não prova que o controlo funciona. (Entradas #133, #134)

**Active Directory (AD)** — serviço da Microsoft para gerir, de forma centralizada, os utilizadores, computadores e permissões de uma rede Windows. Organiza tudo num *domínio* (no lab, `lab.local`), gerido por um ou mais Controladores de Domínio. É a espinha dorsal da identidade na maioria das redes empresariais — e, por isso, um alvo central em ataques reais.

**AD DS (Active Directory Domain Services)** — o papel (role) do Windows Server que implementa o Active Directory. Instalado com `Install-WindowsFeature -Name AD-Domain-Services` (Entrada #67) antes de o servidor poder ser promovido a Controlador de Domínio com `Install-ADDSForest`.

**AES (Advanced Encryption Standard)** — no contexto Kerberos, o tipo de cifra mais recente e forte usado para proteger tickets (em contraste com o RC4-HMAC, mais antigo e mais fraco). Um domínio que ainda emite tickets em RC4-HMAC fica mais exposto a Kerberoasting, porque esse tipo de cifra é significativamente mais rápido de quebrar offline (Entrada #91).

**Agente (Wazuh)** — pequeno programa instalado em cada máquina monitorizada (`wazuh-agent`) que recolhe eventos localmente (logs, alterações de ficheiros, eventos do Sysmon, etc.) e os envia cifrados ao Wazuh Manager. Cada agente regista-se junto do manager através de um processo de *enrollment*, que gera uma chave única guardada em `client.keys` (ex.: `001 servidor-vulneravel`, `004 windows11`). Um agente "reaproveitado" de outra instalação pode trazer configuração e chaves antigas residuais, como se viu na Entrada #85.

**Alias (OPNsense)** — um nome que agrupa vários endereços ou redes, para usar numa regra de firewall em vez de os escrever um a um. No vídeo 3 criou-se o alias temporário `NAO_INTERNET`, com as 9 redes privadas e especiais, para escrever a regra "tudo menos isto". Ao gravar, aparece uma lista de sugestões (aliases que já existem) que não faz parte do conteúdo. (Entrada #128)

**Ameaça (versus vulnerabilidade e risco)** — o que pode causar dano (um atacante, um erro humano, uma avaria). A *vulnerabilidade* é a fraqueza que a ameaça aproveita, e o *risco* é a combinação das duas com o impacto. *Analogia:* o ladrão é a ameaça, a janela sem trinco é a vulnerabilidade, e o risco é a hipótese de ser roubado e o estrago que isso causa.

**Apache (servidor web; bloco `<Directory>`; `php_admin_flag engine off`)** — servidor web open-source que recebe pedidos HTTP e devolve páginas. No Servidor Vulnerável corre na porta 8080. A configuração é organizada em blocos `<Directory>`, que aplicam regras a uma pasta concreta. Na auditoria da Sessão 8.5 (Entrada #115) a pasta de uploads tem `php_admin_flag engine off`, que desliga o motor de PHP nessa pasta: mesmo que alguém coloque lá um `.php`, o Apache entrega-o como texto em vez de o executar. Esta definição é do administrador e não pode ser anulada por `.htaccess` nem por ficheiros ini; `AllowOverride None` reforça isso ao ignorar os `.htaccess`. *Analogia:* é como uma sala onde o cofre de ferramentas está trancado por quem manda no edifício, e nenhum inquilino o consegue destrancar.

**Apetite pelo risco** — nível e tipo de risco que uma organização está disposta a assumir para atingir os seus objetivos. Depende dos objetivos, do contexto, dos recursos e das obrigações aplicáveis. No lab, os critérios de aceitação ajudam a determinar quando um risco pode ser aceite e quando exige tratamento ou uma exceção. Ver *Aceitação do risco*, *Proporcionalidade*. (Entrada #133)

**ARP (Address Resolution Protocol)** — a forma de uma máquina descobrir, dentro da mesma rede local, qual é a placa de rede que tem um dado IP: grita "quem é o 192.168.10.101?" e espera que o dono responda. Só funciona dentro da mesma camada 2. Na experiência do "crachá falso", a Kali perguntou pelo Servidor na DMZ e ninguém respondeu, porque o Servidor está noutra rede (*Destination Host Unreachable*). (Entrada #128)

**AS-REP Roasting** — ataque Kerberos que, ao contrário do Kerberoasting, não exige qualquer credencial de domínio válida: basta o nome de uma conta com a pré-autenticação desativada (`DoesNotRequirePreAuth`). O atacante pede diretamente a resposta inicial de autenticação (AS-REP) para essa conta, que vem cifrada com um hash derivado da sua password, e tenta quebrá-lo offline — tal como no Kerberoasting, sem gerar tentativas de login falhadas. Demonstrado na Entrada #92.

**Ativo (de informação)** — qualquer coisa que tem valor para a organização e precisa de proteção: servidores, dados, contas, serviços. Na Fase 8 o inventário de ativos do lab (Entrada #108) liga cada VM a uma função de negócio da empresa fictícia e classifica-a em CID.

**Atributo de evento HTML (`onerror`, `onclick`, `onload`...)** — mecanismo do HTML que diz ao browser para executar código quando algo acontece (uma imagem falha a carregar, um elemento é clicado, a página termina de carregar, etc.). Usado em XSS para correr JavaScript sem precisar da tag `<script>` — ex.: `<img src=x onerror=alert('XSS')>` explora a falha de carregamento da imagem para disparar o código, contornando blacklists que só vigiam a palavra `<script>`.

**auditd (daemon de auditoria do Linux)** — serviço que regista em `/var/log/audit/audit.log` o que o kernel faz: programas executados, ficheiros alterados, com o utilizador e a hora. Regista a **execução**, não o resultado do comando, e os comandos internos da shell (`cd`, `echo`) não aparecem. No lab foi instalado offline no Servidor Vulnerável com três regras (`cmd_www`, `cmd_utilizador`, `identidade`) e o log segue para o Wazuh. No Ubuntu as regras recarregam-se com `augenrules --load`, não com `systemctl restart`. (Entrada #121)

**Auditoria interna** — verificação feita pela própria organização para confirmar se o que as políticas dizem é o que o sistema realmente faz. Na Sessão 8.5 (Entrada #115) usou-se a pergunta "a política diz X — o lab cumpre X?", e das cinco verificações duas revelaram não conformidades que foram corrigidas.

**auid (identificador de login do `auditd`)** — o utilizador com que a sessão começou. Fixa-se no login e não muda com o `sudo`: `sudo whoami` aparece com `auid=pedro` e `uid=root`, e é o `auid` que diz quem foi. Fica indefinido (`unset`, valor 4294967295) em processos que nunca passaram por um login, como o `www-data` ou os serviços. *Analogia:* é o nome no crachá à entrada, que não muda mesmo que a pessoa vista o fato de outro. (Entrada #121)

**ausearch (pesquisa no registo do `auditd`)** — ferramenta que procura eventos no log do `auditd` por etiqueta (`-k`), programa (`-x`), utilizador ou hora (`-ts recent`), e com `-i` traduz os números para nomes. Pesquisar por programa em vez de por etiqueta foi o que desfez a dúvida da Entrada #121. (Entrada #121)

**Autenticação multifator (MFA)** — exigir, além da password, um segundo elemento de outro tipo: algo que se tem (uma chave física, um telemóvel) ou algo que se é. Se a password for roubada, sozinha não chega. (regra 3.8; #174)

**Autenticação por certificado (cliente)** — forma de provar a identidade a um serviço com um certificado digital e a respetiva chave privada, em vez de utilizador e password. No lab, os comandos de administração do indexer do Wazuh passaram a usar o certificado `admin.pem` (com `sudo`, porque a chave só é legível pelo administrador), depois de a password do `admin` falhar de forma intermitente. *Analogia:* em vez de dizer um código à porta, mostra-se um cartão de acesso. O certificado de administrador tem poderes totais: usa-se só em operações concretas. (Entrada #160)

**Autoridade de certificação (CA)** — entidade que assina certificados, atestando que uma chave pública pertence a quem diz pertencer. Os browsers confiam nas CA que conhecem; uma CA desconhecida gera um aviso. No lab foi criada uma CA interna no OPNsense, não instalada nos postos: o aviso mantém-se e a confiança verifica-se pela impressão digital. (#156)

**Base de dados** — sistema organizado para guardar, consultar e gerir dados de forma estruturada (ex: tabelas com linhas e colunas, como a tabela `users` do DVWA). Aplicações web normalmente comunicam com uma base de dados para guardar e recuperar informação (utilizadores, produtos, mensagens, etc.).

**Baseline de hardening** — conjunto de definições de segurança de referência que cada sistema deve cumprir (o *hardening* é reduzir a superfície de ataque, desligando o que não é preciso e endurecendo o resto). No lab está consolidada no ficheiro `hardening-baseline.md` (Sessão 7.5) e serve de padrão para a política de configuração segura.

**Bash** — a linguagem de comandos (*shell*) do Linux: os comandos escritos no terminal são Bash, e um *script* Bash é um ficheiro com esses comandos em sequência. É a linguagem do script de auditoria do lab (`scripts/`). (#152–#154)

**Bind (LDAP)** — o processo de autenticação de um cliente junto de um servidor LDAP antes de poder consultar o diretório. Um "bind anónimo" tenta fazer isto sem credenciais; nos Windows Server modernos vem desativado por defeito, como se confirmou na Fase 6.1 do lab (`ldapsearch` recusado com "successful bind must be completed").

**Blacklist (lista negra)** — abordagem de segurança que tenta bloquear elementos *conhecidos como perigosos* (ex.: apagar os caracteres `;` e `&&` de um input). É frágil por natureza: é quase impossível listar tudo o que é perigoso, e basta esquecer um item para a defesa falhar — como se viu no Command Injection Medium do DVWA, que esqueceu o `|` e o `&`.

**BloodHound** — ferramenta que recolhe informação do Active Directory (via um *collector*, como o `bloodhound-python` ou o SharpHound) e desenha-a como um grafo de relações — que grupos, permissões e sessões ligam cada objeto a outro — para visualizar rapidamente caminhos de ataque possíveis até contas privilegiadas (ex.: Domain Admin), algo muito difícil de ver "à mão" com os comandos nativos do AD. Usa uma base de dados de grafos (Neo4j) para armazenar e consultar essas relações.

**Cadeado `.lck` (VMware)** — pasta `nome-da-vm.vmx.lck` (ou `.vmdk.lck`) que o VMware Workstation cria ao ligar uma VM, para impedir que dois processos usem os mesmos discos ao mesmo tempo. Se o VMware fechar de forma abrupta, o cadeado fica esquecido (*stale*) e a VM recusa arrancar com "Unable to change virtual machine power state". A data da pasta é a de quando foi criada, não a do incidente. A correção reversível é confirmar com `ps aux` que nenhum processo usa a VM e mover os cadeados para uma pasta de reserva (Entrada #114). *Analogia:* o sinal de "ocupado" que ficou na porta da casa de banho depois de a pessoa já ter saído.

**Camada 2 (L2) e domínio de broadcast** — o nível da rede em que as máquinas falam diretamente umas com as outras, sem router, como pessoas na mesma sala. Tudo o que está no mesmo switch (ou no mesmo LAN Segment do VMware) partilha o mesmo domínio de broadcast. Para sair da sala é preciso passar por um router (gateway). No lab, "Ciber" e "DMZ" são duas salas diferentes; mudar o IP de uma máquina não a muda de sala. (Entradas #127, #128)

**Canal seguro (*secure channel*)** — ligação de confiança entre um computador membro do domínio e o controlador de domínio, baseada na password da conta desse computador. Se quebrar, a autenticação normal no domínio nesse computador pode falhar (os inícios de sessão com credenciais guardadas em cache podem continuar a funcionar). No lab, verificado com `Test-ComputerSecureChannel` depois da reversão do DC. (#143)

**Canário (evento-canário)** — estímulo controlado e periódico, feito de propósito para percorrer uma cadeia de deteção; se o alerta esperado não chegar dentro do prazo, a cadeia está avariada. No desenho do 10.4, é tráfego de rede com uma marca própria que o Suricata tem de detetar, e não um registo injetado diretamente no Wazuh, que contornaria o sensor. *Analogia:* a ronda do vigilante, que passa à frente das câmaras a horas certas para confirmar que gravam. (Entrada #159)

**CEPD (Comité Europeu para a Proteção de Dados)** — órgão europeu que reúne as autoridades de proteção de dados de cada país e publica orientações sobre como aplicar o RGPD. Por exemplo, explica quando se considera que uma entidade "tomou conhecimento" de uma violação (quando tem um grau razoável de certeza de que ocorreu), admitindo uma investigação inicial curta (Entrada #116).

**Certificado autoassinado** — certificado digital criado pelo próprio servidor, sem confirmação de uma entidade certificadora. A ligação continua cifrada, mas o browser não consegue confirmar a identidade do servidor e mostra o aviso "A sua ligação não é privada". No lab, aceita-se para administrar o OPNsense (sabemos que é o nosso router) — isso não é validar a ligação. Fora do lab, num site da internet, o aviso é para levar a sério: pode ser um site falso ou alguém a intercetar a ligação (Entrada #127).

**Certificado digital** — documento eletrónico que liga uma chave pública a uma identidade (por exemplo, o nome de um servidor), com prazo de validade, assinado por uma autoridade de certificação ou pelo próprio servidor (ver Certificado autoassinado). É o «cartão de identidade» que o servidor apresenta ao browser. (#156)

**Chave privada / chave pública** — par de chaves que funcionam juntas. A pública pode ser dada a qualquer pessoa; a privada só pode ficar com o dono, porque quem a tem consegue provar «sou eu» (por exemplo, fazer-se passar por um servidor). No lab, as chaves privadas dos certificados da Web GUI do OPNsense foram expostas a 11/11/2026 (#155) e os certificados foram substituídos (#156).

**chroot (confinamento)** — faz um programa ou uma conta ver uma pasta como se fosse a raiz do sistema, sem conseguir sair dela. No vsftpd, confina a conta `testftp` à sua pasta. Reduz o que a conta alcança, mas não substitui as permissões corretas. (#149, #154)

**CID (Confidencialidade, Integridade, Disponibilidade)** — as três propriedades que se querem proteger num ativo (em inglês, CIA). *Confidencialidade*: só quem deve vê os dados. *Integridade*: os dados não são alterados sem autorização. *Disponibilidade*: o serviço está acessível quando é preciso. Cada ativo do lab foi classificado Alto/Médio/Baixo em CID na Entrada #108. Um disco cheio que pára o servidor de VMs, sem ataque nenhum, é um problema de disponibilidade (Entrada #115).

**CNCS (Centro Nacional de Cibersegurança)** — autoridade nacional de cibersegurança em Portugal. Com a transposição da NIS2 (Decreto-Lei 125/2025), é a quem as entidades abrangidas notificam os incidentes significativos, através da plataforma MyCiber (Entrada #116).

**CNPD (Comissão Nacional de Proteção de Dados)** — autoridade portuguesa que fiscaliza o RGPD. É a ela que se notifica uma violação de dados pessoais, até 72 horas depois de a organização ter conhecimento, a menos que seja improvável que a violação resulte em risco para as pessoas (Entrada #116).

**Código de saída (*exit code*)** — número que um programa devolve ao terminar, para que outro programa saiba o resultado sem ler o texto (por convenção, 0 = sucesso). No script V2: 0 PASS, 1 FAIL, 2 UNKNOWN, mais um código global para a execução inteira. (#153)

**Comentário em SQL (`#`, `--`)** — marca que diz à base de dados para ignorar tudo o que vem a seguir na linha. Em SQL Injection usa-se para "cortar" o resto da query original (ex.: anular um `LIMIT 1`), deixando ativa só a parte injetada.

**Conformidade / Não conformidade** — estar *conforme* é o sistema cumprir aquilo que a política ou a norma exige; *não conforme* é haver uma diferença entre o exigido e o real. Encontrar uma não conformidade não é falha da auditoria, é o seu objetivo; depois corrige-se e volta-se a verificar (Entrada #115: mínimo de passwords a 7 em vez de 16, e retenção de 90 dias que nada aplicava).

**Conjunto de regras (ruleset, Suricata)** — pacote de assinaturas que o Suricata usa para reconhecer tráfego suspeito (por exemplo, os conjuntos *ET Open* `emerging-scan` ou `emerging-web_server`). O Suricata só deteta aquilo para que tem regras: no lab, só estavam ativos dois conjuntos (varrimentos e respostas suspeitas), e por isso os pedidos de injeção de SQL e XSS não geraram alerta. (Entrada #159)

**Consolidação de snapshot** — reunir os ficheiros de disco associados aos snapshots numa cadeia mais curta; pode libertar espaço, mas não o garante, e não equivale a apagar necessariamente todos os dados dos snapshots. O VMware assinala quando é necessária (`snapshot.needConsolidate = TRUE`). Pela política do lab, não se consolida sem as verificações da R3. (#132, #133)

**Container (Docker)** — ambiente isolado e leve que empacota uma aplicação com tudo o que precisa para correr, sem depender do sistema à volta.

**Contenção (resposta a incidentes)** — a fase em que se impede o atacante de continuar, antes de limpar e recuperar. No lab ficou provado que tem dois passos: **bloquear** as ligações novas (regra de firewall) **e cortar** as que já estão abertas (apagar os estados na firewall), porque uma firewall com estado deixa continuar as conversas já em curso — 297 pings em 297 continuaram a passar depois do bloqueio. Ver *Firewall com estado*. (Entrada #127; playbook, fase *Conter*)

**Contentor (container) Docker** — caixa isolada onde corre uma aplicação com tudo o que ela precisa, gerida pelo motor Docker. No lab, o DVWA corre num contentor chamado `dvwa`. Um contentor pode estar `Up` (a correr) e, mesmo assim, ter o serviço lá dentro em baixo — foi o caso da Entrada #108. (Entrada #124)

**Controlador de Domínio (Domain Controller, DC)** — servidor Windows que corre o Active Directory e valida os inícios de sessão do domínio. Guarda a base de dados de contas e aplica as políticas de segurança (GPOs). Precisa de um IP estável e de ser o servidor de DNS dos clientes do domínio, para que estes o consigam localizar (mudar o IP de um DC sem atualizar o DNS dos clientes parte o domínio).

**Controlo positivo** — teste feito de propósito para provocar um resultado que se sabe que tem de aparecer, para provar que o instrumento de medida funciona. Sem ele, uma ausência de alertas tanto pode querer dizer «não houve nada» como «o sensor está parado». No lab, um `nmap` gerou o alerta conhecido do Suricata (SID 2024364), o que deu valor à ausência de alertas nos testes web. (Entrada #159)

**Cookie de sessão** — pequeno pedaço de dados guardado pelo browser que identifica uma sessão de utilizador autenticado num site.

**Cópia de segurança (backup)** — cópia dos dados ou das máquinas guardada noutro sítio, para os recuperar se o original se perder (falha de disco, erro humano, ataque). Só protege se estiver **fora** do que pode falhar junto com o original: uma cópia no mesmo disco é como guardar o duplicado das chaves na mesma gaveta. No lab, o Timeshift só copia o sistema do Mint (a reposição nunca foi testada) e não há cópias independentes das VMs confirmadas. O risco #8 esteve aceite (Entrada #117) e passou a **Alto, a mitigar** na Sessão 10.0.4 (Entrada #134); a política prevê cópias do DC e do Wazuh (R6), ainda por criar. Ver *Regra 3-2-1*, *Teste de reposição*. ISO 27001 A.8.13.

**Critérios de aceitação do risco** — regras escritas, definidas antes de avaliar, que dizem que nível de risco pode ser aceite e em que condições. No lab (decisão 6 da proposta da Fase 10): Baixo, aceite com registo; Médio, com justificação e revisão definida; Alto ou Crítico, exige tratamento ou uma exceção temporária. Distinguem-se da **exceção temporária ao risco**: os critérios são as regras gerais; a exceção é uma decisão concreta sobre um risco, delimitada no tempo e sujeita a revisão, tomada quando um risco Alto não pode ser tratado já (por exemplo, o risco #8, #157). Ver também Exceção ao risco. (#134, #157)

**Critérios de risco** — as definições escritas do que significa cada nível de probabilidade e de impacto, para que duas pessoas classifiquem o mesmo risco da mesma forma. A ISO 27001 pede que sejam definidos antes de avaliar. No lab só existiam os números (1 a 3) até ao balanço 9.10, onde se escreveram os critérios v1 (folha "Matriz" do `registo-riscos.xlsx`); ao aplicá-los, uma decisão já tomada mudou. (Entrada #130)

**CRL / OCSP (Certificate Revocation List / Online Certificate Status Protocol)** — dois mecanismos que um cliente usa para confirmar se um certificado digital (ex.: o certificado HTTPS de um servidor Microsoft) ainda é válido ou já foi revogado antes de expirar. A CRL é uma lista publicada periodicamente com os certificados revogados; o OCSP faz a mesma pergunta em tempo real, servidor a servidor, sem descarregar a lista inteira. Ambos são tipicamente pedidos por **HTTP simples (porta 80)**, não HTTPS — por isso um firewall que só liberta a porta 443 para "acesso à internet" pode bloquear silenciosamente esta validação, mesmo que o tráfego principal (ex.: Windows Update) pareça estar autorizado. Foi exatamente esta causa raiz, diagnosticada nas Entradas #87/#92 e reconfirmada na Sessão 7.5: o Windows Update do Windows Server ficava preso em "Connecting to Microsoft Update server..." porque a regra de egress filtering do OPNsense só tinha a porta 443 aberta — reposta a porta 80, o `Get-WindowsUpdate` voltou a listar atualizações normalmente.

**cron (agendador de tarefas do Linux)** — serviço que arranca programas a horas ou intervalos definidos, sem ninguém ter feito login. Na Entrada #122 foi uma das origens de falsos alertas na regra do `/etc/shadow`, com `auid` indefinido. Não verifiquei porque o `cron` lê o ficheiro. (Entrada #122)

**CSRF (Cross-Site Request Forgery)** — falsificação de pedidos entre sites. Um atacante leva a vítima (já autenticada num site) a visitar outra página que, sem ela saber, desencadeia um pedido a esse site — aproveitando que o browser envia a cookie de sessão automaticamente em qualquer pedido, independentemente de qual página o desencadeou. Ao contrário do XSS, não há injeção de código nenhuma no site vulnerável.

**CSRF token** — valor secreto e único, gerado pelo servidor e incluído em cada formulário legítimo, verificado no momento de processar o pedido. É a defesa principal contra CSRF: um atacante que forje um pedido de fora do site não tem como incluir esse valor, pelo que o servidor recusa o pedido.

**CVE (Common Vulnerabilities and Exposures)** — o número de identificação público de uma vulnerabilidade conhecida (ex.: `CVE-2017-9798`, o Optionsbleed). Serve para todos falarem da mesma falha. Um scanner pode dizer que uma versão "tem" um CVE só pela versão anunciada, sem o confirmar. (Entradas #126, mapa MITRE linha 12)

**Dashboard / Threat Hunting (Wazuh)** — interface web do Wazuh (`https://192.168.10.30` no lab), onde se veem os alertas gerados pelo manager, o estado dos agentes e estatísticas de segurança. A secção "Threat Hunting" é onde se pesquisam e filtram os alertas por agente, regra ou período de tempo — usada, por exemplo, na Entrada #86 para confirmar (ou não) a deteção de um ataque real.

**DCSync / Golden Ticket** — o DCSync explora a permissão de replicação do Active Directory (normalmente reservada a Controladores de Domínio) para pedir a um DC as credenciais de qualquer conta, incluindo a conta `krbtgt`, cuja password cifra todos os bilhetes Kerberos do domínio. Com esse hash, um Golden Ticket forja um bilhete Kerberos válido para qualquer utilizador e qualquer privilégio, sem voltar a contactar o Controlador de Domínio — persistência ao nível do domínio inteiro. Defesa: restringir a permissão `Replicating Directory Changes` só aos DCs, monitorizar o Evento 4662, e rodar a password do `krbtgt` periodicamente. Não executado neste lab (Fase 6.8, sempre marcado como opcional) — decisão registada no roteiro do projeto.

**Declaração de Aplicabilidade (SoA, Statement of Applicability)** — documento da ISO/IEC 27001 que lista os controlos do Anexo A, diz quais se aplicam e porquê (ou porque não se aplicam), e o estado de cada um. No lab existe uma versão parcial, `declaracao-aplicabilidade-parcial.md` (Entrada #110).

**Defesa em profundidade (Defense in Depth)** — princípio de segurança que empilha várias barreiras independentes, de modo que, se uma falhar, as outras continuam a proteger. No Servidor Vulnerável, o FTP sem escrita e o PHP desativado na pasta de uploads cobrem-se um ao outro (Entrada #115). *Analogia:* uma casa com portão, porta blindada e alarme: o ladrão tem de passar os três.

**describeTicket (impacket-describeTicket)** — ferramenta do impacket que abre um ticket Kerberos guardado (ficheiro `.ccache`) e mostra os seus detalhes: a conta, o serviço (SPN) e, sobretudo, o tipo de cifra usado. Na Entrada #119 serviu para confirmar que o ticket da conta gMSA vinha em AES-256 (etype 18), e não no RC4 fraco — e que, sem a chave, nem a própria ferramenta o conseguia abrir, a mesma posição do atacante.

**Desvio fundamentado** — decisão escrita de não cumprir parte do roteiro, com a razão, a evidência e o que fica por fazer. Não é abandonar nem declarar concluído: o objetivo não alcançado fica identificado. No lab, o bloco 10.3 fechou com desvio fundamentado (segmento OPT2 não implementado por impedimento técnico). (#155)

**Deteção de silêncio** — capacidade de dar por falta de eventos que deviam chegar, para distinguir «está tudo calmo» de «a cadeia de deteção avariou». Precisa de uma fonte de atividade esperada (sinal de vida, canário), de uma janela de tempo e de um aviso que não dependa da peça que falhou. Desenhada no 10.4 com duas camadas e independência parcial. (Entrada #159)

**DHCP** — protocolo que atribui automaticamente um endereço IP a um dispositivo quando este se liga a uma rede.

**Disco diferencial (VMware)** — ficheiro de disco criado com cada snapshot (por exemplo, `-000001.vmdk`) que guarda só as alterações feitas a partir daí; a VM passa a escrever no mais recente. Muitos diferenciais ocupam espaço e tornam a cadeia mais frágil. (#132)

**DMZ (zona desmilitarizada)** — uma rede-tampão entre a rede interna e uma rede menos confiável (a internet, ou neste caso o atacante), em que tudo o que entra ou sai passa por uma firewall que decide. No lab é a rede `192.168.50.0/24`, ligada à interface OPT1 do OPNsense, onde está a Kali desde a 9.7; foi criada para uma unidade curricular e é partilhada com ela. Ver *Segmentação de redes*. (Entradas #127, #128)

**DNS (resolução de nomes)** — o serviço que traduz um nome (`kali.org`) no endereço IP onde ele está. É um serviço à parte: ter internet não quer dizer conseguir resolver nomes. Na rede de visitantes do vídeo 3, a internet por IP funcionou mas os nomes falharam, porque o DNS da Kali é o próprio OPNsense (`192.168.50.254`, porta 53, serviço Unbound), que a regra tratava como "interno". Ver também *DNS forwarder*. (Entrada #128)

**DNS forwarder** — servidor de DNS para o qual um servidor de DNS reencaminha os pedidos que não consegue resolver sozinho (por exemplo, nomes da internet). No lab, o Windows Server (Controlador de Domínio e servidor de DNS do domínio `lab.local`) usa o OPNsense (`192.168.10.254`) como forwarder, para conseguir resolver nomes fora do domínio sem deixar de ser autoritativo para `lab.local` (Entrada #68).

**Docker Compose** — ferramenta que define e orquestra vários containers Docker relacionados a partir de um único ficheiro `docker-compose.yml`. Usada no lab para levantar de uma vez a arquitetura oficial do BloodHound CE (PostgreSQL, Neo4j e a aplicação web), em vez de montar cada componente manualmente (Entrada #90).

**DoesNotRequirePreAuth (UF_DONT_REQUIRE_PREAUTH)** — atributo de uma conta do Active Directory que desativa a exigência de pré-autenticação Kerberos: normalmente, um cliente tem de provar que conhece a password (com um timestamp cifrado) antes do Controlador de Domínio responder; com este atributo ativo, essa prova deixa de ser exigida, tornando a conta vulnerável a AS-REP Roasting. Não vem ativo por defeito em nenhuma conta — confirmado vazio no domínio do lab antes de se criar a conta `svc_legacy` de propósito para o exercício (Entrada #92).

**Dono do risco** — a pessoa responsável por um risco: decide o tratamento e responde por ele. Numa organização, é normalmente quem gere a atividade afetada, não a equipa técnica. No lab, o Pedro acumula a responsabilidade por todos os riscos e a decisão de aceitação. (Entrada #134)

**DSRM (Directory Services Restore Mode)** — modo de manutenção especial do Active Directory, usado para recuperar um Controlador de Domínio em caso de falha grave. Ao promover o Windows Server a Controlador de Domínio (Entrada #67), é definida uma palavra-passe própria de DSRM, separada da password normal de administrador — uma credencial sensível, com o mesmo nível de cuidado que uma password de administrador.

**Egress filtering (filtragem de saída)** — regras de firewall que controlam o tráfego que *sai* de uma máquina ou rede, em vez do que entra. No lab, usado para impedir que VMs que não precisam de internet consigam sair para fora da rede interna — reduz o risco de exfiltração de dados ou de comunicação com um servidor de comando e controlo, mesmo que a máquina seja comprometida. Aplicação prática do princípio do menor privilégio à rede.

**Escalação de privilégios (Privilege Escalation)** — obter, a partir de uma conta ou processo com poucos privilégios, acesso a privilégios mais elevados (idealmente Domain Admin, no contexto do Active Directory) sem essas credenciais terem sido concedidas diretamente. Pode ser vertical (subir de utilizador comum a administrador) ou horizontal (aceder a recursos de outro utilizador do mesmo nível). No lab, o BloodHound foi usado precisamente para procurar — e confirmar a ausência de — um caminho de escalação vertical da conta `uteste` até Domain Admins (Entrada #90).

**Escape de caracteres (`mysqli_real_escape_string`)** — função que "neutraliza" caracteres especiais como aspas, para impedir que quebrem uma query SQL. Defesa parcial e frágil: falha se a query não usar aspas à volta do input (como se viu no nível Medium do DVWA).

**EveBox** — interface web para consultar os alertas do Suricata. No anfitrião (PC de casa), junto com o Suricata e o ntopng, vigia a rede de casa e fica fora do âmbito do laboratório. Não confundir com o Suricata do lab, que corre no OPNsense. (#131, #156)

**EventChannel** — formato de leitura de logs do Wazuh (`<log_format>eventchannel</log_format>`) usado para ler diretamente um canal de eventos do Windows (Event Log), em vez de um ficheiro de texto normal. No lab, usado para ligar o agente Wazuh ao canal `Microsoft-Windows-Sysmon/Operational`, onde o Sysmon escreve os seus eventos (Entradas #87-88).

**Evento relevante** — evento que exige investigação ou correção, mas que não cumpre nenhum critério de incidente. Não é um «incidente pequeno»: é outra categoria. Exemplo: um controlo que falha sem ter sido explorado. (política de registo e monitorização, regra 3.10; #174)

**Evidência** — informação que sustenta uma afirmação sobre o que foi feito ou sobre a eficácia de um controlo: por exemplo, uma saída de comando, um registo, um alerta, uma captura de ecrã ou um relatório datado. A evidência deve ser suficiente e adequada à afirmação; uma nota de que um controlo foi configurado não prova, por si só, que funciona. No lab, aplica-se a regra da Fase 10: não declarar um controlo eficaz sem evidência que o sustente. (Entradas #131 a #134)

**Exceção ao risco** — autorização escrita para manter, durante um tempo limitado, um risco que pelos critérios devia ser tratado. Tem de ser autorizada por quem tem autoridade para isso, com justificação, limites e data de revisão, e revista nessa data; não se torna permanente por omissão. No lab: o risco #2 (Kerberoasting/AS-REP) é uma exceção didática. (Entradas #130, #133)

**execve (chamada ao sistema que arranca um programa)** — a chamada que o Linux usa sempre que um programa é executado. As regras de execução do `auditd` vigiam esta chamada. Os comandos internos da shell (`cd`, `echo`) não a usam, por isso não ficam registados. (Entrada #121)

**Falso positivo** — um alerta de segurança que aponta para uma atividade suspeita mas que, investigado, se revela benigno. Na Entrada #88, um alerta de nível 15 (o mais alto observado no lab) disparou por um ficheiro `.ps1` temporário criado automaticamente pelo próprio PowerShell — um comportamento legítimo do sistema, não um ataque. Lição central: o nível de um alerta não decide se é real, só a investigação da origem o faz.

**Ficheiros apagados mas ainda abertos** — quando um programa tem um ficheiro aberto e esse ficheiro é apagado (por exemplo, numa atualização), o nome desaparece, mas o espaço só é libertado quando o programa o fecha. O `du` não os vê; o `df` conta-os. No lab, 1 267 MiB na `/`, libertados ao fechar os programas. (#156) A 06/12 (#160), 27 969 MiB na `/home` ficaram presos pelo `virtiofsd`, o serviço da aplicação Claude que partilha pastas com o assistente, depois de o VMware apagar o diferencial de um snapshot que o assistente tinha consultado; fechar e reabrir a aplicação libertou-os.

**Filebeat** — componente do stack Wazuh responsável por transportar os alertas gerados pelo Wazuh Manager até ao Wazuh Indexer, de forma cifrada (TLS). Instalado e configurado com o módulo oficial `wazuh-filebeat` na Entrada #84, como uma "correia de transmissão" entre o motor de deteção e o motor de indexação/pesquisa.

**FIM (File Integrity Monitoring) / syscheck** — deteção de alterações a ficheiros e pastas (criação, modificação, remoção), feita no Wazuh pelo módulo `syscheck`. Por defeito só vigia pastas de sistema (`/etc`, `/bin`, etc.); a Entrada #86 mostrou que uma pasta de aplicação (`/srv/ftp/upload`) fica de fora até ser explicitamente adicionada ao `ossec.conf` — uma lição central sobre a diferença entre instalar uma ferramenta e ter cobertura real.

**Firewall (regra de)** — instrução que diz ao firewall o que fazer com um tipo de tráfego (deixar passar / *pass*, ou bloquear / *block*), com base na origem, destino, porta, etc. As regras são avaliadas **por ordem, de cima para baixo**, aplicando-se a primeira que corresponder — por isso a ordem das regras é tão importante como o conteúdo delas.

**Firewall com estado (stateful) / tabela de estados** — firewall que avalia só o primeiro pacote de cada ligação; se o deixa passar, guarda a "conversa" numa tabela de estados e os pacotes seguintes passam sem nova avaliação. Consequência: uma regra de bloqueio nova só se aplica a ligações novas — as já abertas continuam até expirarem ou alguém apagar o estado. *Analogia:* o porteiro verifica o cartão à primeira entrada e põe uma pulseira; depois já não volta a verificar (Entrada #127).

**Framework** — estrutura de código já pronta que fornece ferramentas, regras e organização base para construir uma aplicação, em vez de se escrever tudo do zero (ex: ligação à base de dados, gestão de formulários, autenticação). Muitos frameworks já incluem prepared statements "de série", mas isso não impede um programador de escrever queries manuais e inseguras dentro deles. Exemplos: Laravel, Django, Express, Spring. O DVWA não usa framework — é PHP "cru", escrito propositadamente sem essa camada, para expor o mecanismo das vulnerabilidades sem abstrações escondidas.

**Frase-passe (*passphrase*)** — palavra-passe formada por várias palavras ao acaso, mais fácil de memorizar e, com comprimento suficiente, difícil de adivinhar. Na política do lab, também com pelo menos 16 caracteres. (política de controlo de acesso e passwords, regra 3.2; #174)

**FSMO (roles)** — cinco papéis especiais dentro de uma floresta/domínio do Active Directory (ex.: PDC Emulator, RID Master, Infrastructure Master) que só podem existir num único Controlador de Domínio de cada vez, para evitar conflitos em operações que não suportam múltiplas origens em simultâneo. No lab, como só existe um Controlador de Domínio, este detém automaticamente todas as FSMO roles (Entrada #67).

**FTP (File Transfer Protocol; login anónimo)** — protocolo antigo para transferir ficheiros entre máquinas, porta 21. Envia tudo, incluindo passwords, sem cifra, por isso é considerado inseguro fora de laboratório. O *login anónimo* (`anonymous`) permite entrar sem conta real. No lab está permitido apenas em modo só de leitura, decisão da Entrada #104, e a escrita foi verificada na auditoria (Entrada #115). Ver também vsftpd.

**Gateway (porta de ligação)** — o router que uma máquina usa para falar com outras redes. Duas máquinas em redes diferentes não comunicam diretamente; comunicam através do gateway. A Kali usa o `192.168.50.254` (OPNsense) para chegar ao Servidor Vulnerável na rede interna — por isso o pacote chega com `ttl=63`. Ver *TTL*. (Entradas #127, #128)

**Gestão da capacidade** — garantir que os recursos (disco, memória, rede) chegam para o que se precisa, agora e no futuro, com medição, limites e alertas. ISO 27001 A.8.6. No lab: as VMs pararam por falta de espaço (#120); a política de 26/10 fixou, por partição, três níveis — 80% (aviso), 85% (rever e registar) e 90% (reavaliar os riscos) —, que desencadeiam ações mas não impedem o disco de os ultrapassar. (Entradas #131 a #134)

**Gestão de alterações (change management)** — controlar as mudanças em sistemas: o quê, porquê, quem, quando, e como se volta atrás. A ISO 27001 trata-a no A.8.32. No vídeo 3, a regra temporária da rede de visitantes teve estado inicial documentado, descrição com data, reversão e prova de que tudo voltou ao estado de partida (incluindo o contador de tabelas do OPNsense). (Entrada #128)

**Gestor de passwords (cofre de credenciais)** — programa que guarda as passwords cifradas, protegidas por uma palavra-passe mestra. Concentra o risco: quem abre o cofre tem acesso a tudo, por isso a política exige palavra-passe mestra exclusiva, autenticação multifator e recuperação definida com antecedência. No lab, o Bitwarden; a verificação destes requisitos fica para a Fase 11. (regra 3.8; #174)

**getST (impacket-getST)** — ferramenta do impacket que pede um Ticket de Serviço (TGS) para um SPN concreto e o guarda num ficheiro `.ccache`. Ao contrário do `GetUserSPNs`, que só encontra contas de utilizador normais, o `getST` aponta diretamente a um SPN indicado à mão — foi assim que, na Entrada #119, se obrigou o pedido do ticket da conta gMSA (`MSSQLSvc/sql02.lab.local:1433`), provando que qualquer utilizador autenticado consegue pedir o ticket, mesmo de uma gMSA; o que muda é que o conteúdo (cifra AES, password aleatória) não se consegue quebrar offline.

**gMSA (group Managed Service Account)** — tipo de conta de serviço do Active Directory cuja password é gerada automaticamente, longa e aleatória, e rodada periodicamente pelo próprio domínio, sem intervenção humana. É uma **mitigação** do Kerberoasting (Entrada #91): reduz muito a possibilidade de quebrar offline a password. Não torna a conta invisível nem o ataque impossível — o bilhete continua a poder ser pedido. No lab (Entradas #119, #123), as gMSA não apareceram na enumeração automática testada e, pedido à mão, o bilhete veio em AES-256; a quebra desse bilhete nunca foi tentada.

**GPMC (Group Policy Management Console)** — consola gráfica (`gpmc.msc`) usada para gerir Políticas de Grupo no Active Directory: criar, ligar, editar e consultar GPOs. Ao contrário da criação e ligação de uma GPO (possíveis por PowerShell), editar o conteúdo propriamente dito de uma política faz-se sempre pela GPMC — não por ser uma limitação do lab, mas por ser a forma normal de o fazer também em ambientes profissionais (Entradas #69-70).

**GPO (Group Policy Object / Política de Grupo)** — mecanismo do Active Directory para aplicar automaticamente configurações e regras de segurança a conjuntos de utilizadores ou computadores de um domínio (ex.: um aviso de login, uma política de passwords, um bloqueio de conta). Uma GPO só afeta os objetos que estão dentro do âmbito (OU) onde está ligada.

**GRC (Governance, Risk and Compliance)** — área que trata de *governação* (quem decide e com que regras), *risco* (o que pode correr mal e com que gravidade) e *conformidade* (cumprir leis, normas e as próprias políticas). É a Fase 8 do lab: empresa fictícia, ativos, riscos, políticas e auditoria. Ao contrário das fases técnicas, aqui o resultado são documentos e evidências, não ataques.

**GRUB / modo de recuperação** — o GRUB é o programa que arranca o Linux e mostra o menu de arranque; o modo de recuperação (*recovery mode*) arranca um sistema mínimo com acesso de administrador, útil para repor passwords. Por isso, quem tem acesso à consola de uma máquina tem, na prática, uma via para a controlar. No lab, usado para repor a password do `pedro` no Servidor Vulnerável. (#154)

**Handshake (WireGuard)** — troca inicial de mensagens em que os dois pontos de uma VPN se autenticam mutuamente (com as suas chaves) e estabelecem o túnel cifrado. Sem um handshake bem-sucedido, o túnel aparece "configurado" mas não passa tráfego — foi exatamente o sintoma diagnosticado na Fase 3.

**Hash (NTLMv2)** — no Windows, quando um computador se autentica por NTLMv2, não envia a password: envia uma resposta calculada a partir dela. É isso que o Responder captura (Entrada #97). Um atacante pode tentar descobrir a password a partir dele, offline, ou reencaminhá-lo para outro servidor (ver NTLM relay). Como se liga a uma pessoa (inclui o nome de utilizador), trata-se como dado pessoal.

**hashcat** — ferramenta de quebra de passwords/hashes por dicionário ou força bruta, usando a GPU/CPU para testar candidatos a grande velocidade. Usada no lab com o modo `-m 13100` (específico para tickets de Kerberoasting) para tentar recuperar, a partir do hash extraído, a password de uma conta de serviço (Entrada #91).

**Healthcheck (verificação de saúde)** — verificação periódica que confirma se um serviço está mesmo a funcionar, não só se o processo existe. Na Sessão 9.4, um `curl` à porta 80 à espera do `302` do DVWA; se falhar, regista e tenta recuperar. (Entrada #124) É um controlo **detetivo** (dá conta da falha) e, com o reinício automático, **corretivo** (repõe o serviço) — não preventivo: não impede a falha. Ver *Tipos de controlo*.

**HIDS (Host-based Intrusion Detection System)** — sistema de deteção de intrusões baseado no próprio host (ao contrário de um IDS de rede, que só vê tráfego), a analisar logs, ficheiros e eventos localmente em cada máquina. No lab, é o papel que o Wazuh desempenha, complementando exatamente a limitação identificada com o Suricata na Entrada #77: um IDS de rede não vê tráfego lateral entre máquinas da mesma sub-rede, mas um HIDS instalado em cada máquina sim.

**Histórico de configuração (OPNsense)** — registo, em *System → Configuration → History*, de cada gravação da configuração da firewall: data, autor (utilizador e endereço de origem) e o que mudou. No lab, registou uma gravação das definições do agente Wazuh (`/api/wazuhagent/settings/set`) a 25/11, atribuída a `root` a partir de `192.168.50.51`; não mostra quando o plugin foi instalado ou configurado pela primeira vez, nem por que interface entrou o pedido. Mostrou também que a alteração de 05/12 era automática (`(system)`, migração no arranque). É a prova que resta quando ninguém se lembra de uma alteração. (Entrada #159)

**HOME_NET e EXTERNAL_NET (redes de um IDS)** — variáveis com que o Suricata identifica a rede protegida (`HOME_NET`) e a rede externa (`EXTERNAL_NET`). Algumas regras utilizam estas variáveis para determinar a que tráfego se aplicam. No lab, com a DMZ dentro da `HOME_NET`, a Kali não era considerada externa e várias regras web não se aplicavam aos ataques vindos dela; com a `HOME_NET` limitada à LAN, os testes de XSS e travessia de diretórios passaram a gerar alertas. (#167, #168)

**HSTS (*HTTP Strict Transport Security*)** — instrução que um site dá ao browser para usar sempre HTTPS e não deixar ignorar erros de certificado. Com um certificado que o browser não reconhece, pode impedir o acesso. Mantido desligado na Web GUI do OPNsense. (#156)

**HttpOnly (flag de cookie)** — definição que impede uma cookie de ser lida por JavaScript, protegendo contra roubo de sessão via XSS.

**HTTPS** — HTTP com encriptação (TLS): quem captura o tráfego com um sniffer vê o endereço do servidor mas não o conteúdo. No lab, o Wazuh Dashboard e o OPNsense usam HTTPS (porta 443); o DVWA no Servidor Vulnerável usa HTTP simples na porta 80, sem encriptação (risco #5, Entrada #117).

**IDS (Sistema de Deteção de Intrusões)** — sistema que observa o tráfego de rede à procura de padrões suspeitos ou maliciosos (com base em *regras*/assinaturas) e **alerta** quando os encontra. No lab usa-se o **Suricata**, integrado no OPNsense. Nota importante: um IDS colocado no router só vê o tráfego que passa por esse router — tráfego lateral entre duas máquinas do mesmo segmento de rede pode ser-lhe invisível.

**if_sid (regra filha, Wazuh)** — instrução numa regra do Wazuh que diz "só me avalies se a regra com este ID já tiver casado", pendurando a regra numa regra-mãe. As regras formam uma árvore: um evento percorre primeiro as regras de raiz (sem `if_sid`) por ordem, e a primeira que casar fica com ele. Uma regra própria sem `if_sid` pode, por isso, nunca chegar a ser avaliada, "à sombra" de uma regra de fábrica. Analogia: o primeiro funcionário livre de um balcão fica com o cliente; para seres atendido por outro, tens de ser encaminhado por ele. Foi a causa de a `100020` não disparar. (Entrada #120)

**impacket** — conjunto de ferramentas em Python que implementam diretamente os protocolos de rede do Windows (SMB, Kerberos, etc.), sem precisar de um cliente Windows. Usado no lab através do script `GetUserSPNs.py`, que automatiza o pedido de Tickets de Serviço (TGS) para contas com SPN — o mecanismo central do Kerberoasting (Entrada #91).

**Impressão digital (fingerprint)** — resumo curto e único de um certificado, calculado com uma função de hash (por exemplo, SHA-256). Comparar a impressão digital do certificado que o browser recebe com a obtida por uma via de confiança (no lab, a consola do OPNsense) confirma que o certificado apresentado é esse mesmo certificado. Não prova, por si só, que toda a ligação está livre de interferência. (#156)

**Incidente (critérios de declaração no lab)** — evento que compromete, ou muito provavelmente compromete, a confidencialidade, a integridade ou a disponibilidade, e cumpre pelo menos um dos critérios C1 a C4 da regra 3.10: atividade maliciosa confirmada, credencial comprometida, perda de dados ou de serviço, possível violação de dados pessoais. Na dúvida, classifica-se como **incidente provisório** e reclassifica-se depois da triagem. Ver também Incidente significativo (NIS2). (#174)

**Incidente significativo (NIS2)** — incidente que causa, ou pode causar, uma perturbação operacional grave ou um prejuízo financeiro grave, ou que afeta outras pessoas com danos materiais ou morais consideráveis. É a decisão que dispara as notificações da NIS2, e tem de ficar registada, nos dois sentidos (Entrada #116).

**Índice (Wazuh Indexer)** — unidade de armazenamento do OpenSearch, parecida com uma "tabela". O Wazuh cria um índice novo por dia para os alertas (`wazuh-alerts-4.x-AAAA.MM.DD`), o que permite apagar dados antigos por dia inteiro. As políticas de retenção aplicam-se a índices (Entrada #115). Ver também Retenção e ISM.

**Ingress Tool Transfer (MITRE T1105)** — técnica do MITRE ATT&CK que descreve a transferência de ferramentas ou ficheiros para uma máquina comprometida, normalmente feita pelo atacante para expandir o seu acesso. No lab, um alerta associado a esta técnica (regra 92213, "Executable file dropped in folder commonly used by malware") disparou por um ficheiro temporário criado pelo próprio PowerShell — um falso positivo que ilustra bem como a mesma assinatura pode cobrir comportamento malicioso e legítimo (Entrada #88).

**Input baseado em sessão** — quando o valor submetido pelo utilizador é guardado na sessão (do lado do servidor) em vez de ser lido diretamente de cada pedido. No DVWA nível High, o ID é submetido numa janela separada e guardado na sessão, desacoplando o ponto de entrada do resultado — o que dificulta ataques automáticos.

**Interfaces OPT1 / OPT2** — no OPNsense, além da LAN e da WAN, as interfaces adicionais chamam-se OPT1, OPT2, etc. No lab, a OPT1 é a DMZ (`192.168.50.0/24`); a OPT2, segmento próprio da Kali, foi desenhada mas não implementada. (#155)

**ISM (Index State Management)** — plugin do OpenSearch/Wazuh Indexer que automatiza o ciclo de vida dos índices através de *estados* (por exemplo `hot`) e *transições* com condições (por exemplo idade mínima do índice de `90d`). A política vive dentro do Indexer (`_plugins/_ism/policies`), não num ficheiro de configuração. Um *template* só se aplica automaticamente a índices novos; os existentes têm de ser ligados com *Apply policy*. No lab: política `retencao-90-dias` (Entrada #115).

**ISO/IEC 27001** — norma internacional para um sistema de gestão da segurança da informação. Exige avaliar riscos, escolher controlos (Anexo A, na versão 2022), documentá-los na Declaração de Aplicabilidade e melhorar continuamente. As entradas da Fase 8 fazem referência aos controlos (por exemplo A.5.17, A.8.5, A.8.15) como termo de comparação, não como certificação.

**KDS root key (Key Distribution Services root key)** — chave-mãe que o Active Directory guarda ao nível do domínio e a partir da qual gera e roda, sozinho, as passwords das contas geridas (gMSA). Sem ela não é possível criar nenhuma gMSA. Criada uma única vez por domínio com `Add-KdsRootKey` (Entrada #119); por defeito só fica ativa 10 horas depois, para dar tempo a propagar-se por vários Controladores de Domínio — num lab com um só DC, recua-se a data de efeito para a ativar de imediato. *Analogia:* é o molde central fechado no cofre do domínio; é dele que saem, automaticamente, todas as chaves das contas geridas, sem ninguém as escrever à mão.

**Kerberoasting** — ataque que aproveita o facto de qualquer conta autenticada do domínio poder pedir um Ticket de Serviço (TGS) para qualquer conta com SPN registado. O ticket vem cifrado com um hash derivado da password dessa conta de serviço; o atacante extrai esse hash e tenta quebrá-lo offline, sem gerar qualquer tentativa de login falhada contra o domínio. Revela a password se ela for fraca ou estiver presente na wordlist usada. Demonstrado de ponta a ponta na Entrada #91.

**Kerberos Authentication Service (subcategoria de auditoria)** — subcategoria da auditoria avançada do Windows, dentro de "Account Logon", que controla o registo dos eventos de pedido de TGT (4768) e de falha de pré-autenticação (4771) — os eventos relevantes para detetar AS-REP Roasting. É uma subcategoria distinta de "Kerberos Service Ticket Operations", e pode estar desativada mesmo que esta esteja ativa: as duas não se ligam automaticamente uma à outra. Verificada na Sessão 6.5 (Entrada #93), ao investigar por que razão o evento 4768 não aparecia no Wazuh apesar de o 4769 aparecer.

**Kerberos Service Ticket Operations (subcategoria de auditoria)** — subcategoria da auditoria avançada do Windows, dentro de "Account Logon", que controla o registo dos eventos de pedido de Ticket de Serviço (4769) e semelhantes — os eventos relevantes para detetar Kerberoasting. Distinta de "Kerberos Authentication Service" (ver acima), com ativação independente. Investigada na Sessão 6.5 (Entrada #93) com `auditpol /get /category:"Account Logon"`.

**LAN Segment (VMware)** — rede virtual isolada dentro do VMware, que liga várias VMs entre si sem exposição à rede real.

**LIMIT (cláusula SQL)** — instrução que restringe o número de linhas devolvidas por uma query (ex.: `LIMIT 1` devolve só uma). No DVWA nível High serve de travão, contornado comentando-o com `#`.

**Lista de exclusão (exclusion list)** — lista de programas, utilizadores ou ficheiros que uma regra de deteção ignora de propósito, porque geram alertas legítimos. Reduz o ruído, mas cria uma lacuna: o que está na lista deixa de ser visto. Na regra `100033` são `sudo`, `sshd`, `cron` e `wazuh-modulesd`. Cada exclusão deve ficar documentada com a prova do ruído que a justificou. (Entrada #122)

**Lista de permissões (*allow-list*) do vsftpd** — no vsftpd, a lista de contas autorizadas a usar FTP; todas as outras são recusadas antes de a password ser pedida. Aplicação concreta da abordagem de Whitelist. (#149)

**Live View (OPNsense)** — a página do OPNsense (*Firewall → Log Files → Live View*) que mostra, em tempo real, cada pacote que as regras com registo deixaram passar (verde) ou bloquearam (vermelho), com a interface, a origem, o destino e a regra que decidiu. Foi a prova de que um bloqueio aconteceu **no router** e não noutro sítio. Mostra só as linhas mais recentes. As horas estão em UTC. (Entradas #127, #128)

**LLMNR / NBT-NS / mDNS** — três mecanismos de "pergunta à rede" que o Windows usa quando o DNS falha para descobrir o nome de uma máquina, perguntando a toda a gente na rede local. Um atacante na mesma rede pode responder "sou eu" e receber hashes NTLM de quem perguntou (o que o Responder faz, Fase 6). O hardening desliga os três por política (LLMNR e NetBIOS por GPO, mDNS com `EnableMDNS = 0` no Windows 11), e a Entrada #106 confirmou o estado real no lab.

**LVM (Logical Volume Manager)** — sistema de gestão de discos do Linux que permite agrupar espaço físico num "grupo de volumes" e distribuí-lo por "volumes lógicos" de forma flexível, sem estar preso às partições físicas tradicionais. Usado na instalação da VM Wazuh (Entrada #82); o instalador do Ubuntu Server, em modo "guiado", só atribuiu por defeito metade do disco ao volume lógico principal, sendo necessário editar manualmente o volume para usar o disco completo.

**Menor privilégio (princípio do)** — dar a cada conta ou processo apenas as permissões mínimas de que precisa. Aplicado à conta de base de dados de uma aplicação, limita o estrago que um ataque bem-sucedido pode causar.

**Metasploit (Framework)** — plataforma de *pentest* que reúne módulos prontos para explorar vulnerabilidades, fazer força bruta e pós-exploração. Usada no lab, por exemplo, para atacar de forma automatizada as credenciais de FTP e de base de dados do Servidor Vulnerável.

**MIME type / Content-Type** — informação que descreve o tipo de um ficheiro (ex.: `image/jpeg`, `application/x-php`), normalmente enviada pelo browser ao fazer upload. É controlada pelo atacante e pode ser falsificada, por isso não deve ser a única forma de validar um ficheiro no servidor.

**Minimização de dados** — princípio do RGPD (artigo 5.º, n.º 1, alínea c): só se recolhe, guarda e mostra o que é necessário para o fim em causa. Foi o princípio pelo qual se tapou o email real antes de publicar a screenshot da Entrada #97. *Analogia:* não se mostra o bilhete de identidade inteiro quando só é preciso confirmar o nome.

**MITRE ATT&CK** — base de conhecimento pública que cataloga táticas e técnicas reais usadas por atacantes (ex.: T1105 — Ingress Tool Transfer), usada como referência comum para nomear e classificar comportamento malicioso detetado por ferramentas como o Wazuh. No lab, aparece a identificar o alerta de nível 15 investigado na Entrada #88.

**Movimento lateral (Lateral Movement)** — depois de comprometer uma primeira máquina ou conta, deslocar-se para outras máquinas ou contas dentro da mesma rede, normalmente reutilizando credenciais ou tickets já obtidos (um hash Kerberos, uma sessão NTLM retransmitida) em vez de repetir o exploit inicial do zero. É a fase que costuma separar um compromisso pontual (uma única máquina) de um compromisso total da rede — relevante no lab a propósito da partilha Samba anónima, onde um único ponto de entrada na rede interna já é suficiente (Entrada #64), e do hash NTLMv2 capturado com Responder (Entrada #97).

**MyCiber** — plataforma eletrónica do CNCS, disponível desde 23/06/2026, para o registo das entidades e a notificação de incidentes ao abrigo do regime português da NIS2 (Regulamento 756/2026).

**NAT (Network Address Translation)** — mecanismo que traduz endereços entre redes. No lab aparece em três contextos: (1) a WAN do OPNsense está ligada à rede NAT do VMware (`192.168.203.0/24`), que proporciona saída para a internet; (2) o NAT de saída do OPNsense (automático) traduz os endereços internos para a WAN, mas não autoriza tráfego — isso cabe às regras de firewall; (3) a Kali tem um adaptador NAT definido na configuração da VM, mas marcado como não presente (`present = FALSE`). (Entrada #155)

**Neo4j** — base de dados de grafos usada pelo BloodHound para armazenar as relações do Active Directory recolhidas (utilizadores, grupos, permissões, sessões), permitindo consultas de caminho (pathfinding) rápidas entre nós — algo lento e impraticável de fazer à mão com os comandos nativos do AD (Entrada #90).

**NIS2** — diretiva da União Europeia sobre cibersegurança de entidades essenciais e importantes, com obrigações de gestão de risco e de notificação de incidentes. Para a micro-empresa fictícia (6-8 pessoas) é provável que não seja abrangida, ao contrário do RGPD, que se aplica sempre que há dados pessoais (Entrada #107). A abordar na Sessão 8.6.

**Nível de alerta / regra (Wazuh)** — cada alerta gerado pelo Wazuh corresponde a uma regra específica do seu ruleset, com um nível de severidade associado (de 0 a 15). O parâmetro `log_alert_level` do `ossec.conf` do manager define o nível mínimo a partir do qual um evento é mesmo registado como alerta. A Entrada #87 mostrou uma distinção importante: baixar este limiar não faz "nascer" alertas novos — só revela os que já existiam a níveis mais baixos; se não existe nenhuma regra que corresponda a um evento (ex.: um `whoami` genérico), esse evento nunca gera alerta, por mais baixo que o limiar seja.

**Nível de prova (pontual, repetível, contínuo)** — escala usada no fecho da Fase 10 para dizer quanto um controlo está demonstrado: **1, pontual** (testado uma vez); **2, repetível** (um procedimento ou script volta a testar pelo mesmo método); **3, contínuo** (cadência, deteção de falhas e de silêncio, registo e tratamento). Sem controlo demonstrado, «—». A escala caracteriza a evidência recolhida, não garante a eficácia integral do controlo. Documentar um procedimento não equivale a aplicá-lo. (Declaração de Aplicabilidade; #174)

**Nomes alternativos (SAN, *Subject Alternative Name*)** — lista, dentro do certificado, dos nomes e endereços IP para os quais ele é válido. Os browsers atuais verificam esta lista, não só o nome comum (CN). No lab: `OPNsense.localdomain` e `192.168.10.254`, sem o IP da DMZ, porque a gestão faz-se pela LAN. (#156)

**Notificação de incidente (NIS2: etapas e prazos)** — no regime português, segundo duas fontes secundárias (artigos a confirmar no texto oficial): *alerta inicial* em 24 horas, *atualização* em 72 horas, *notificação do fim do impacto* em 24 horas depois de acabar, e *relatório final* em 30 dias úteis a contar dessa notificação. Os prazos de horas contam todos os dias, incluindo fins de semana (Entrada #116).

**NSE (Nmap Scripting Engine)** — os scripts que o `nmap` corre contra os serviços que encontra (`-sC` para os scripts por omissão, `--script vuln` para os de vulnerabilidades). Dão informação útil, mas também deduzem: o `ftp-anon` marcou a pasta de upload como *writeable* só por ter permissões 777, quando o envio real é recusado (`550`). (Entradas #126, #129)

**NTLM / NTLM relay** — NTLM é um protocolo antigo de autenticação do Windows. No *relay*, o atacante não tenta descobrir a password: reencaminha a autenticação de uma vítima, em tempo real, para outro servidor, e entra com a identidade dela. Ser *possível* é um fator que aumenta o risco, mas não prova que tenha acontecido (Entrada #116).

**NTP (Network Time Protocol)** — protocolo que sincroniza o relógio de um sistema com uma fonte de tempo fiável. A Entrada #87 mostrou por que é crítico num SIEM: o Windows Server estava com um fuso horário errado (quase 8 horas de diferença), fazendo parecer que eventos reais "não estavam a ser detetados", quando na verdade estavam a ser registados fora da janela de tempo onde se procurava.

**OPNsense** — firewall e router open-source baseado em FreeBSD, gerido por interface web e por consola. No lab é o gateway da rede 192.168.10.0/24 (192.168.10.254) e aloja o Suricata. Na consola, a opção 8 abre a shell, onde se verifica o estado real dos serviços.

**ossec.conf** — ficheiro de configuração principal do Wazuh (herdado do projeto original OSSEC), presente tanto no manager como em cada agente. É nele que se definem, por exemplo, que pastas o `syscheck` vigia, que fontes de log são lidas (incluindo canais `eventchannel` como o do Sysmon) e o `log_alert_level` mínimo. Várias entradas da Fase 5/6 (#85-88) giram à volta de editar este ficheiro corretamente em cada máquina.

**OU (Organizational Unit / Unidade Organizacional)** — "pasta" dentro do Active Directory que agrupa objetos (utilizadores, computadores, servidores) para os organizar e para lhes aplicar GPOs de forma seletiva. Separar os objetos geridos em OUs próprias (em vez dos contentores por defeito) é a base para aplicar políticas sem afetar todo o domínio.

**Output encoding / escaping** — tratar o input do utilizador antes de o mostrar numa página, convertendo caracteres especiais (`<` → `&lt;`, `>` → `&gt;`, etc.) para o browser os apresentar como *texto* em vez de os executar como código. É a defesa principal contra XSS.

**OWASP Top 10** — lista de referência das 10 categorias de vulnerabilidades mais críticas em aplicações web, mantida pela organização OWASP.

**Pacote retido (hold, apt)** — pacote marcado para o `apt` não o atualizar (`apt-mark hold`). Antes de uma atualização, verifica-se com `apt-mark showhold`, porque um pacote retido pode impedir ou complicar a instalação da versão nova. No lab, não havia nenhum. (Entrada #159)

**PASS / FAIL / UNKNOWN** — os três estados de resultado de uma verificação do script de auditoria: **PASS** — o controlo foi testado pelo comportamento e cumpriu; **FAIL** — foi testado e não cumpriu; **UNKNOWN** — não foi possível testar, ou o resultado é inconclusivo. Regra: ausência de prova não é falha — um UNKNOWN nunca conta como PASS nem passa automaticamente a FAIL. (#152, #153)

**Pass-the-Hash** — técnica de movimento lateral que usa o hash de uma password (capturado ou extraído de uma máquina comprometida) para autenticar noutra máquina via NTLM, sem nunca precisar de saber a password em texto — o protocolo aceita o hash como prova de identidade da mesma forma que aceitaria a password real. Defesa principal: Credential Guard, desativar NTLM a favor de Kerberos onde possível, e nunca reutilizar a mesma conta de administrador local em várias máquinas (ver LAPS). Não executado neste lab (Fase 6.7) — decisão registada no roteiro do projeto.

**PasswordNeverExpires (a password nunca expira)** — definição de uma conta do Active Directory que isenta a sua password da política de expiração. Numa conta de administração (ou de serviço com password fraca) é má prática, porque a password pode ficar anos igual. Na Sessão 9.5 impedia forçar a mudança no próximo login da `Administrator`, e foi desligada. (Entrada #125)

**Pasta partilhada (VMware)** — pasta do anfitrião que o VMware disponibiliza dentro de uma VM. No lab, usada uma só vez, vazia e temporária (ativa até ao desligar da VM), para trazer do Wazuh as cópias instaladas dos scripts. A VM pode escrever na pasta: por isso não se partilha nenhuma pasta com outros dados. (#174)

**Payload** — o conteúdo/texto enviado a uma aplicação para testar ou explorar o seu comportamento.

**PDCA (Plan-Do-Check-Act)** — ciclo de melhoria contínua: planear, fazer, verificar, agir. É a lógica da Fase 8: a política é o *Plan*, a aplicação é o *Do*, a auditoria interna é o *Check* e a correção das não conformidades é o *Act*.

**Permissões 777 (escrita para todos)** — em Linux, cada ficheiro ou pasta tem permissões para o dono, o grupo e os outros (ler = 4, escrever = 2, executar/entrar = 1); `777` dá as três a todos. Numa pasta 777, qualquer utilizador ou serviço com acesso pode criar, apagar ou mudar o nome de ficheiros; alterar o conteúdo de um ficheiro depende também das permissões desse ficheiro. Não é sempre errado (a `/tmp` usa-o, com sticky bit), mas numa pasta de um serviço exige justificação. No lab, as pastas do FTP e do Samba passaram de 777 a 750. (#138, #149)

**PHP** — linguagem de programação do lado do servidor, muito usada para construir sites dinâmicos (o DVWA é escrito em PHP). Quando um browser pede um ficheiro `.php` a um servidor com PHP instalado, o servidor não devolve o código como texto — executa-o primeiro, e só devolve o resultado. É esta característica que torna perigoso aceitar uploads de ficheiros `.php` sem verificação: o servidor trata-os como código a correr, não como um documento inofensivo.

**Playbook (de resposta a incidentes)** — guia passo a passo do que fazer quando acontece um tipo de incidente, para não improvisar sob pressão. O do lab é `playbook-resposta-incidentes.md` (Entrada #104).

**Prepared statements / parameterized queries** — forma segura de construir queries SQL onde os dados do utilizador nunca são interpretados como código, só como valores.

**Proporcionalidade** — princípio segundo o qual o tratamento e os controlos devem ser adequados ao risco, ao impacto potencial, ao contexto e aos recursos disponíveis. O custo é um fator a ponderar, mas não elimina obrigações legais, regulamentares ou contratuais, nem justifica automaticamente aceitar um risco elevado. No lab, a decisão deve ser fundamentada com os critérios de aceitação e a evidência disponível. (Entrada #133)

**Proteção de dados desde a conceção e por defeito** — princípio do RGPD (artigo 25.º): os sistemas e processos devem proteger os dados pessoais desde o início, sem depender de alguém se lembrar. A regra do lab "ocultar dados pessoais por defeito em tudo o que vai para o repositório público" é uma aplicação deste princípio.

**pwdLastSet (atributo do Active Directory)** — a data em que a password de uma conta foi definida pela última vez. O AD não guarda o tamanho da password, por isso esta data, só por si, não revela se é curta; cruzada com a data em que a política de 16 caracteres entrou em vigor, mostra quem **pode** ter uma password antiga e curta. (Entrada #125)

**RC4-HMAC** — tipo de cifra Kerberos mais antigo (etype 23), ainda suportado por compatibilidade em muitos domínios reais. Mais rápido de quebrar offline do que o AES, mais recente, o que o torna um alvo preferencial em Kerberoasting — foi o tipo de cifra encontrado no hash extraído na Entrada #91.

**RCE (Remote Code Execution)** — execução de código ou comandos arbitrários numa máquina remota através de uma vulnerabilidade. É o impacto máximo de falhas como o Command Injection, porque dá controlo sobre o sistema operativo do servidor, não apenas sobre os dados.

**Reconhecimento (Reconnaissance)** — fase inicial de um teste de segurança, onde se recolhe informação sobre o alvo antes de qualquer tentativa de exploração.

**Rede de visitantes (guest network)** — uma rede que dá internet mas não deixa chegar à rede interna (como o Wi-Fi de visitas de uma empresa). Testada de forma temporária no vídeo 3 para a Kali: obrigou a definir bem o que é "não-internet" e a autorizar à parte, e no mínimo, o DNS. Revertida no fim. (Entrada #128)

**Rede plana (segmento plano)** — rede em que todas as máquinas estão no mesmo segmento e comunicam diretamente, sem passar por uma firewall: uma máquina comprometida alcança todas as outras. No lab, o segmento Interno (LAN) é plano. (#127, #155)

**Redes privadas (RFC 1918)** — os intervalos de endereços reservados para redes internas, que não circulam na internet: `10.0.0.0/8`, `172.16.0.0/12` e `192.168.0.0/16`. Não são os únicos endereços "não-internet": há outros intervalos especiais (por exemplo `127.0.0.0/8`, `169.254.0.0/16`, `100.64.0.0/10`), e por isso o alias `NAO_INTERNET` do vídeo 3 tinha 9 redes e não 3. (Entrada #128)

**Regra 3-2-1 (cópias de segurança)** — prática habitual para cópias: **3** cópias dos dados, em **2** suportes diferentes, **1** delas fora do local. Reduz o risco de perda por avaria de um disco, erro humano ou um ataque que atinja o local, mas não é uma garantia absoluta contra todos os cenários de perda. No lab ainda não é cumprida para as VMs (risco #8). Ver *Cópia de segurança*. (Entrada #134)

**Regra 86601 (Wazuh)** — regra de fábrica do Wazuh que transforma um alerta do Suricata, recebido pelo agente do OPNsense, num alerta do Wazuh, com nível 3. Por ser de nível baixo, estes alertas são revistos em cada sessão por regra própria da política (regra 3.2). (#166, #169)

**Regra com destino invertido (OPNsense)** — uma regra em que o destino é "tudo **menos** isto" (opção *Destination / Invert*, aparece como `! NOME`). Foi a forma de escrever "internet sim, interno não": destino invertido sobre o alias `NAO_INTERNET`. (Entrada #128)

**Regra de frequência (`frequency`, `timeframe`, `ignore`, Wazuh)** — regra que só dispara quando outra regra casa muitas vezes dentro de um intervalo. `frequency` é o número de ocorrências, `timeframe` a janela em segundos, `same_field` obriga a que venham da mesma conta (ou do mesmo IP) e `ignore` é o tempo de silêncio depois de um alerta, para não o repetir. A `100021` usa 200 leituras em 30 s pela mesma conta para reconhecer a enumeração do BloodHound sem disparar com administração normal. (Entrada #120)

**Regra de permissão por omissão (*default allow*)** — regra que deixa passar o tráfego que nenhuma outra regra bloqueou; o oposto de bloquear por omissão. Na LAN do lab, só quatro VMs têm bloqueio de saída; os outros endereços, incluindo o Wazuh, passam pela regra de permissão por omissão. (#136)

**Regras *Floating* (OPNsense)** — regras de firewall que não pertencem a uma única interface e podem aplicar-se a várias; o OPNsense cria algumas automaticamente. São processadas antes das regras de cada interface, mas o efeito depende da opção `quick`: com ela, a primeira regra que corresponde decide; sem ela, uma regra avaliada depois pode prevalecer. No lab: 13 automáticas, nenhuma criada pelo utilizador. (#136, #155)

**Reserva estática de DHCP (static mapping)** — associação fixa entre o endereço físico (MAC) de uma máquina e um IP, definida no servidor DHCP. A máquina continua a receber o IP por DHCP, mas recebe *sempre o mesmo* — dá estabilidade sem ter de configurar o IP manualmente em cada máquina. Útil quando se querem escrever regras de firewall que dependem de um IP fixo.

**Responder** — ferramenta (no Kali) que responde a pedidos de nomes que o Windows faz à rede (LLMNR, NBT-NS, mDNS), fazendo-se passar pela máquina procurada, para receber tentativas de autenticação e capturar hashes NTLMv2 (Entrada #97). O hardening da Fase 6 desliga esses mecanismos.

**Restart policy** — configuração que define se/quando um container Docker deve reiniciar automaticamente.

**RestrictAnonymous** — definição do Windows que controla o que uma sessão nula SMB consegue ver: `0` (sem restrição, listas de utilizadores/partilhas visíveis), `1` (a sessão é aceite, mas a listagem é bloqueada — o que se confirmou no Windows Server do lab), `2` (a sessão nem sequer é aceite).

**Retenção (de logs)** — período durante o qual os registos são guardados antes de serem apagados. Deve ser longo o suficiente para investigar incidentes e cumprir a política, e curto o suficiente para caber no disco e respeitar o RGPD (minimização). A política do lab define 90 dias (regra 3.6 da política de registo e monitorização); passou a ser aplicada de facto com ISM na Entrada #115, e o efeito só se vê a partir de cerca de 24/11/2026.

**RGPD (Regulamento Geral sobre a Proteção de Dados)** — regulamento europeu sobre dados pessoais. Aplica-se sempre que uma organização trata dados de pessoas, o que inclui qualquer loja com clientes. Define princípios (artigo 5.º), a proteção desde a conceção (artigo 25.º) e a obrigação de notificar violações à CNPD (artigo 33.º) e, se o risco for elevado, às pessoas (artigo 34.º).

**RID cycling (RID brute-force)** — técnica de enumeração que, em vez de pedir a lista completa de utilizadores (bloqueada), testa sequencialmente os números internos (RIDs) associados às contas do domínio, usando uma sessão SMB nula para traduzir cada número numa possível conta existente.

**Risco (inerente e residual; matriz probabilidade × impacto)** — a hipótese de uma ameaça explorar uma vulnerabilidade e o estrago que isso causa. No lab usa-se uma matriz 3×3: probabilidade (1-3) × impacto (1-3) dá um score que se traduz em Baixo, Médio, Alto ou Crítico (Entrada #109). O risco *inerente* é o de antes de qualquer controlo; o *residual* é o que sobra depois dos controlos aplicados. O registo está em `registo-riscos.xlsx`. Desde o balanço 9.10, a matriz tem **critérios escritos** (v1) para cada nível de probabilidade e impacto; ver *Critérios de risco*. (Entrada #130)

**rockyou.txt** — wordlist de passwords muito usada em testes de quebra offline, construída a partir de uma fuga de dados real de 2009 (o site RockYou). Contém milhões de passwords realmente usadas por pessoas, eficaz contra padrões comuns — mas não contém nada gerado depois de 2009, como se confirmou na Entrada #91 (falha contra `Summer2026!`, sucesso contra `Password123`).

**RootDSE (LDAP)** — o "cartão de visita" público de um servidor LDAP: informação básica sobre o diretório (naming contexts, nível funcional, mecanismos de autenticação suportados) que qualquer cliente pode consultar sem se autenticar, por definição do protocolo — não é uma falha de configuração.

**RPO (Recovery Point Objective)** — perda máxima de dados aceitável, expressa em tempo. Com um RPO de uma semana, o objetivo é que, após uma falha, a perda de dados não ultrapasse o equivalente a uma semana de trabalho. Para respeitar esse objetivo, as cópias têm de ser feitas com frequência suficiente e a recuperação tem de ser viável. No lab: RPO provisório de uma semana para o DC e o Wazuh (política, R6). Ver *RTO*. (Entrada #133)

**rsync** — comando Linux que copia ficheiros e pastas e só transfere o que mudou. Usado no lab para mover a VM Windows 11 entre discos (`rsync -a --exclude='*.lck'`, Entrada #115) e, por baixo, pelo Timeshift.

**RTC / relógio CMOS** — relógio de hardware (no PC, ou virtual na VM) que continua a contar com o sistema desligado. O sistema operativo lê-o no arranque e depois mantém o seu próprio relógio; se este não for corrigido (por exemplo, por NTP), os dois divergem. No DC, «Local CMOS Clock» como fonte de tempo significa que não há sincronização externa. (#140, #143, #147)

**RTO (Recovery Time Objective)** — o tempo máximo aceitável para pôr um serviço a funcionar de novo depois de uma falha. Com um RTO de um dia, o serviço tem de voltar em 24 horas. No lab: RTO provisório de um dia para o DC e o Wazuh (R6); sem cópias independentes, o seu cumprimento ainda não está demonstrado (risco #8). Ver *RPO*. (Entradas #133, #134)

**SACL (System Access Control List)** — lista, num objeto do Active Directory (ou de ficheiros), que diz *o que deve ser registado* quando alguém lhe acede. É diferente da DACL, que diz quem *pode* aceder. Analogia: a DACL é a fechadura; a SACL é a câmara de videovigilância. No lab pôs-se uma SACL de leitura em `lab.local` para o DC registar os eventos 4662. Numa empresa grande, vigiar tudo gera um volume enorme de registos, por isso costuma limitar-se a contentores sensíveis. (Entrada #120)

**Scanner de vulnerabilidades** — ferramenta que procura serviços expostos e falhas conhecidas numa máquina ou rede. Um scanner não autenticado observa os serviços expostos e infere vulnerabilidades a partir dos sinais disponíveis (ex.: a versão que o serviço anuncia); não confirma necessariamente a configuração interna nem a explorabilidade. No lab: `nmap --script vuln` (Sessão 9.6), escolhido em vez do OpenVAS por ser mais leve. Ver *NSE*, *CVE*. (Entrada #126)

**Segmentação / segregação de redes** — dividir uma rede em partes separadas, para que o tráfego entre elas seja obrigado a passar por um ponto de controlo (firewall) que decide e regista. Só controla o que passa por esse ponto: o tráfego dentro de cada parte continua sem controlo. No lab: Kali na DMZ, restantes máquinas na rede interna (ISO 27001 A.8.22, "implementado (parcial)"). Não confundir com *Segregação de funções* (dividir tarefas entre pessoas). Ver *DMZ*, *VLAN*. (Entradas #127, #128)

**Segregação de funções** — princípio de que nenhuma pessoa deve poder, sozinha, iniciar, aprovar e esconder uma ação sensível (por exemplo, quem administra o sistema não deve ser quem revê os logs). Numa micro-empresa com poucas pessoas é difícil cumprir à letra, e por isso compensa-se com registos e revisão por outra pessoa. Aparece nas políticas da Sessão 8.4.

**Sessão nula / Null session (SMB)** — ligação SMB estabelecida sem credenciais válidas (utilizador e password vazios). Não implica acesso a nada por si só — o que essa sessão consegue ver depende do nível de `RestrictAnonymous` configurado no servidor: pode ir de acesso total (mal configurado) a zero informação (bem protegido), mesmo que a própria sessão seja aceite.

**Session hijacking (roubo de sessão)** — assumir a sessão autenticada de outro utilizador apropriando-se do seu identificador de sessão (ex.: a cookie `PHPSESSID`). Permite agir como a vítima sem saber a password. Uma das consequências mais graves do XSS, se a cookie de sessão for legível por JavaScript (ver HttpOnly).

**setuid (bit de mudança de utilizador)** — permissão de um executável que o faz correr com os privilégios do dono (muitas vezes `root`) e não de quem o lançou. Aparece como `s` nas permissões (`-rwsr-xr-x`). O `ping` do contentor DVWA é `setuid root`: quando o `www-data` o lança tem `uid=33` mas `euid=0`, e foi isso que escapou à regra `euid=33` da Entrada #121. (Entrada #121)

**SFTP / FTPS** — versões seguras do FTP: o SFTP corre por cima do SSH (porta 22) e o FTPS acrescenta TLS ao FTP. O FTP simples (porta 21) envia tudo, incluindo passwords, sem encriptação. No lab o vsftpd usa FTP simples (risco #5, Entrada #117); numa organização real o tratamento seria SFTP ou FTPS.

**SHA-256** — função de hash: transforma qualquer ficheiro ou texto num valor de 64 caracteres; a mínima alteração muda o valor por completo. Serve para provar integridade (o ficheiro chegou igual) e para calcular impressões digitais. Não é cifra: não se «desfaz» para obter o original. (#149, #154, #156)

**Shard e réplica (estado green / yellow)** — o indexer divide cada índice em partes (*shards*); cada parte pode ter uma cópia de reserva (*réplica*) noutro servidor. *Green*: todas as partes e cópias estão no sítio. *Yellow*: os dados estão todos, mas há cópias sem onde ficar. Com a configuração de réplicas usada no lab, num servidor único, as réplicas não podem ser atribuídas a outro nó, pelo que o estado fica em *yellow*, sem perda dos dados dos shards primários. Os índices configurados sem réplicas (como os `wazuh-alerts`) ficam *green*. *Analogia:* um documento numa só pasta, porque não há segundo armário para a fotocópia. (Entrada #160)

**SharpHound** — o collector oficial do BloodHound, escrito em C#/.NET, normalmente corrido a partir de uma máquina Windows dentro do domínio. No lab, preferiu-se o `bloodhound-python` (a partir do Kali) na Sessão 6.2, para não deixar artefactos numa máquina Windows monitorizada pelo Sysmon/Wazuh.

**SIEM (Security Information and Event Management)** — sistema que centraliza, correlaciona e apresenta eventos de segurança vindos de várias fontes (agentes, logs, sensores), para facilitar a deteção e a resposta a incidentes. É o papel geral que o Wazuh desempenha no lab, complementando o IDS de rede (Suricata) com visibilidade dentro de cada host.

**Sinal de vida (keepalive)** — mensagem curta e periódica que um agente envia ao servidor só para dizer «estou aqui». Quando deixa de chegar, o Wazuh marca o agente como *Disconnected*. Prova que o agente comunica, mas não que os eventos que ele devia recolher estão a ser recolhidos. (Entrada #159)

**Sink** — no contexto de DOM XSS, o ponto onde um dado é usado de forma que pode executar código (ex.: `document.write()`, `innerHTML`), sem o tratar primeiro. Se um dado controlado pelo atacante (a source) chega a um sink sem ser escapado, o XSS acontece — inteiramente no browser, sem o servidor alguma vez ver ou processar esse dado.

**SMB signing (assinatura SMB)** — mecanismo que assina criptograficamente cada mensagem SMB, permitindo detetar se foi alterada em trânsito. Defesa direta contra ataques de *relay* (um atacante a interceptar e retransmitir tráfego SMB para se autenticar como outra máquina).

**snap / snapd** — formato de pacotes de programas do Linux (snap) e serviço que os gere (snapd). Guarda versões antigas dos programas, o que ocupa espaço na `/` do anfitrião. Não confundir com snapshot. (#131, #156)

**Snapshot (VMware)** — "fotografia" do estado de uma máquina virtual num dado momento, que permite reverter se algo correr mal. Tirado antes de cada exercício como ponto de retorno; convenção de nome com data e contexto (ex.: `2026-08-11_lab-estavel-base`). Um snapshot não substitui uma cópia de segurança independente. No lab, os snapshots identificados estão na mesma localização de armazenamento das VMs e não protegem contra a perda desse disco. A política de 26/10 proíbe remover ou consolidar um snapshot apenas por ser antigo ou grande, sem realizar e documentar as verificações exigidas (Entradas #132, #133).

**Sniffer (analisador de pacotes)** — programa que captura o tráfego de uma rede para o analisar; o Wireshark e o tcpdump são exemplos. Num segmento partilhado, quem tem um sniffer vê o tráfego que não está encriptado. No lab é usado no Kali, para confirmar o que a rede mostra (Entrada #97).

**Source (fonte)** — no contexto de DOM XSS, o ponto onde um dado controlado pelo atacante entra na página do lado do cliente (ex.: o URL, lido via `document.location`). Não é perigoso por si só — só se tornar perigoso se chegar a um sink sem tratamento.

**SPN (Service Principal Name)** — identificador único que associa um serviço de rede (ex.: um SQL Server) a uma conta do Active Directory usada para o autenticar via Kerberos. Uma conta com SPN registado pode ser alvo de Kerberoasting, porque qualquer utilizador do domínio pode pedir um Ticket de Serviço para ela (Entrada #91).

**SQL (Structured Query Language)** — linguagem usada para comunicar com bases de dados relacionais: pedir dados (`SELECT`), inserir (`INSERT`), alterar (`UPDATE`) ou apagar (`DELETE`). É a linguagem que o SQL Injection explora, ao conseguir inserir comandos SQL não autorizados através de campos de input.

**Stale state** — quando um sistema guarda a mesma informação em mais do que um sítio, e nem todos são atualizados ao mesmo tempo, causando comportamento inconsistente.

**Sticky bit** — permissão especial de uma pasta: só o dono de um ficheiro (ou o root) o pode apagar ou mudar de nome, mesmo que todos possam escrever na pasta (é o caso da `/tmp`). Sem ela, numa pasta onde todos escrevem, qualquer utilizador apaga os ficheiros dos outros. (#140)

**Suporte comunitário (tier 3, OPNsense)** — nível de suporte dos plugins mantidos pela comunidade, com pouco ou nenhum envolvimento da equipa principal do OPNsense; o plugin do agente Wazuh é deste nível. Pesa na decisão de pôr software extra numa firewall. (Entrada #159)

**Suricata** — IDS/IPS open-source que inspeciona o tráfego de rede com regras e gera alertas. No lab corre no OPNsense, a escutar a LAN (`em1`). Escreve os eventos em `eve.json` (só alertas e eventos) e as estatísticas do motor em `stats.log`. Lição da Fase 7: a interface web pode dizer "running" com o processo morto, por isso confirma-se na shell (`pgrep -fl suricata`), como na auditoria da Entrada #115.

**Suspensão da VM** — o VMware congela a VM e guarda a memória em disco; ao retomar, a VM continua onde estava, mas o relógio do sistema pode ficar atrasado se não for corrigido. Hipótese, não confirmada, para os atrasos de horas nos relógios das VMs do lab. (#147, #151)

**SwiftOnSecurity (configuração)** — ficheiro de configuração do Sysmon, mantido pela comunidade e amplamente usado por quem está a começar em deteção, por ter boa cobertura de eventos relevantes sem gerar ruído excessivo. Escolhido no lab (Entrada #87) em vez de configurações mais avançadas e modulares (ex.: Olaf Hartong), por ser mais adequado a um estágio inicial de aprendizagem.

**syslog (envio remoto de registos)** — forma padrão de um equipamento enviar os seus registos para outra máquina pela rede, normalmente para a porta 514. É a via habitual para equipamentos onde não se instala um agente (como o OPNsense) mandarem eventos para um SIEM. No lab **não está configurada**: o Wazuh só recebe pela porta 1514 dos agentes, e por isso os alertas do Suricata não chegam lá (prevista para a Fase 10). (Entrada #129)

**Sysmon (System Monitor)** — ferramenta gratuita da Sysinternals/Microsoft que regista, em detalhe, eventos do sistema Windows normalmente invisíveis aos logs padrão (criação de processos, linha de comandos completa, hashes de ficheiros, ligações de rede, etc.), escrevendo-os no canal `Microsoft-Windows-Sysmon/Operational`. Instalado no lab com a configuração da comunidade SwiftOnSecurity e ligado ao Wazuh via `eventchannel`, é a fonte de dados que tornou possível detetar, por exemplo, o `whoami /all` nas Entradas #87-88.

**Tautologia** — no contexto de SQL Injection, uma condição que é sempre verdadeira por estrutura (ex. `1=1`), independentemente dos dados reais.

**Teste autorizado** — atividade do lab registada antes de começar, com origem, alvo, técnica e janela temporal. Só cobre o que cabe nesses limites; o que os exceder, ou o que causar perda de dados ou de serviço, é avaliado como qualquer outro evento. (regra 3.10; #174)

**Teste controlado («o teste do teste»)** — falha provocada de propósito para confirmar que o teste a deteta. Exemplos no lab: uma porta sem serviço tem de dar UNKNOWN; uma expectativa invertida tem de dar FAIL. Fica separado dos resultados reais e fora do resumo. (#152, #153)

**Teste de reposição** — repor de facto uma cópia de segurança para confirmar que os dados podem ser recuperados e que a reposição funciona como esperado. A existência de uma cópia não demonstra, por si só, que é possível recuperar os dados ou o serviço. "As cópias existem, mas nunca foram testadas" é um possível achado de auditoria. No lab: a reposição do Timeshift nunca foi testada. (Entradas #132, #134)

**TGS (Ticket Granting Service / Ticket de Serviço)** — o ticket Kerberos que um cliente usa para se autenticar diretamente junto de um serviço específico, ao contrário do TGT (que só prova a identidade junto do Controlador de Domínio). É este ticket, cifrado com um hash derivado da password da conta de serviço, que é o alvo do Kerberoasting (Entrada #91).

**Timeshift** — ferramenta do Linux que cria cópias de segurança do sistema do anfitrião (*snapshots* via rsync) e as reaproveita entre si com hardlinks. Apagar um snapshot só liberta os ficheiros que são exclusivos dele. No host do lab, o Timeshift contribuiu para o disco `/mnt/VMs` estar a 95–98% (Entrada #115). Neste lab exclui `/home` e só cobre o sistema do Mint, não as VMs (Entrada #117). Não confundir com o Snapshot (VMware).

**Tipos de controlo (preventivo, detetivo, corretivo)** — **preventivo** impede que a coisa aconteça (ex.: o FTP recusar o envio anónimo); **detetivo** dá conta de que aconteceu (ex.: um alerta do Wazuh); **corretivo** repõe a situação depois de acontecer (ex.: o healthcheck da 9.4 reiniciar o DVWA). A distinção importa no risco: um corretivo não baixa a probabilidade, baixa o impacto (o risco #4 passou a P2 × I1). (Entradas #124, #130)

**Titular dos dados** — a pessoa a quem os dados pessoais dizem respeito (um cliente, um colaborador). O RGPD protege os direitos e liberdades dos titulares, e é o risco para eles, e não o prejuízo da empresa, que decide se uma violação se notifica.

**Tratamento de risco** — a decisão sobre o que fazer a cada risco: *mitigar* (reduzir com controlos), *aceitar* (assumir conscientemente e documentar o porquê, o chamado risco aceite), *transferir* (por exemplo um seguro) ou *evitar* (deixar de fazer a atividade). Na Entrada #110 decidiu-se o tratamento dos 7 riscos iniciais; o registo tem hoje 10 (balanço 9.10, Entrada #130). Uma aceitação só é defensável se estiver escrita, com dono, datas e condição de revisão — no lab, o risco #2 (Kerberoasting/AS-REP) está aceite como **exceção didática** documentada; numa organização real, aceitar um risco crítico exige avaliação formal e a autoridade competente.

**Triagem de alertas** — processo de investigar um alerta de segurança antes de reagir, para perceber se corresponde a uma ameaça real ou a um falso positivo — olhando à origem do evento (processo, utilizador, contexto), não apenas ao seu nível de severidade. Praticada na Entrada #88 ao investigar um alerta de nível 15 que se revelou benigno: um nível alto sinaliza que vale a pena olhar, não que o incidente é automaticamente real.

**TTL (Time To Live)** — um contador em cada pacote que diminui 1 em cada router por onde passa (e o pacote é deitado fora se chegar a 0). O Linux começa em 64: uma resposta com `ttl=63` indica um router no caminho. Foi assim que se viu, pelo ping, que a Kali chega ao Servidor através do OPNsense. (Entrada #127)

**uid e euid (utilizador real e utilizador efetivo)** — o `uid` é quem lançou o processo; o `euid` é com cujos privilégios ele corre. São iguais na maioria dos casos e diferem em programas `setuid` e no `sudo`. Para vigiar um utilizador, vigiar o `uid` apanha mais do que vigiar o `euid`. Com o `auid` formam o trio de identidades que o `auditd` regista: `auid` (quem entrou), `uid` (quem lançou), `euid` (com que poderes corre). (Entrada #121)

**unattended-upgrades** — pacote do Ubuntu que instala atualizações automaticamente, incluindo as de segurança, sem intervenção manual; corre por tarefas agendadas do sistema, e não à mão. No Servidor Vulnerável estava ativo, apesar da decisão de não atualizar as VMs dos exercícios; não foram identificadas instalações automáticas. (risco #6; #174)

**Validação de input** — verificar que aquilo que o utilizador envia é do tipo e formato esperados (ex.: confirmar que um ID é mesmo um número inteiro) antes de o usar. Teria evitado o SQL Injection em todos os níveis.

**Verdadeiro positivo** — alerta que corresponde a atividade maliciosa real. É o contrário do falso positivo. Nos critérios do lab, um verdadeiro positivo que não esteja coberto por um teste autorizado é incidente (C1). (#174)

**Violação de dados pessoais** — violação de segurança que provoca, de forma acidental ou ilícita, a destruição, perda, alteração, divulgação ou **acesso não autorizado** a dados pessoais (RGPD, artigo 4.º, n.º 12). Basta o acesso indevido, mesmo que nada se faça depois com os dados. Tem de ser sempre registada (artigo 33.º, n.º 5), e notificada à CNPD salvo se for improvável que resulte em risco para as pessoas.

**VLAN e trunk (802.1Q)** — uma VLAN divide um switch físico em várias redes lógicas separadas; um *trunk* é um único cabo que leva várias VLANs entre switches, identificando cada pacote com uma etiqueta (802.1Q). O lab **não usa VLANs**: usa redes virtuais separadas do VMware, uma interface do OPNsense por rede. O objetivo de segmentação é semelhante, mas o mecanismo e as garantias de isolamento dependem da configuração. Riscos típicos das VLANs: VLAN nativa mal configurada, *VLAN hopping*. (Entrada #128)

**VMware Tools** — programas instalados dentro de uma VM que melhoram a integração com o VMware (ecrã, rato, ficheiros) e podem acertar a hora da VM pela do anfitrião (opção `tools.syncTime`, desligada no DC do lab). (#143)

**VPN (Virtual Private Network)** — túnel cifrado que liga dois pontos através de uma rede não confiável, protegendo o tráfego que passa por ele contra leitura ou adulteração. No lab, montada com WireGuard para perceber, na prática, a cifra de tráfego e a gestão de chaves.

**vsftpd (Very Secure FTP Daemon)** — servidor FTP usado no Servidor Vulnerável, configurado em `/etc/vsftpd.conf`. Quando uma diretiva aparece duas vezes, vale a última ocorrência (foi por isso que o `anonymous_enable` duplicado não alterou o comportamento na auditoria, Entrada #115). Ver FTP.

**Vulnerabilidade** — fraqueza num sistema, processo ou configuração que pode ser aproveitada por uma ameaça (por exemplo, uma password mínima de 7 caracteres). Corrigir vulnerabilidades e manter a configuração segura é o tema da política da Entrada #113. Ver também Ameaça e Risco.

**WAF (Web Application Firewall)** — camada de segurança que filtra pedidos a uma aplicação web à procura de padrões maliciosos conhecidos.

**Wazuh** — plataforma open-source de deteção que combina SIEM e HIDS, usada no lab para monitorizar as máquinas do laboratório a partir de uma VM dedicada (192.168.10.30). Instalada de forma manual/nativa (sem Docker) numa arquitetura "all-in-one", com quatro componentes: Wazuh Indexer, Wazuh Manager, Filebeat e Wazuh Dashboard (Entrada #84).

**Wazuh Indexer** — componente do stack Wazuh responsável por armazenar e indexar os alertas e eventos recebidos, baseado no motor OpenSearch. É o componente que permite depois pesquisar e filtrar alertas de forma rápida no Dashboard (Entrada #84).

**Wazuh Manager** — o "cérebro" do Wazuh: recebe os eventos enviados pelos agentes, analisa-os contra o seu conjunto de regras (ruleset) e decide quais geram alertas. É também quem gere o registo (enrollment) de novos agentes. Corre os seus próprios daemons (analysisd, remoted, syscheckd, modulesd, entre outros), confirmados a funcionar logo após a instalação na Entrada #84.

**wazuh-logtest** — ferramenta do Wazuh para testar regras e decoders com um log de exemplo, sem esperar pelo evento real. Limite descoberto: não simula eventos do canal de eventos do Windows (lê-os com o decoder `json` genérico, mesmo com `-l EventChannel`), por isso, para regras sobre eventos Windows, a prova tem de ser feita em produção. (Entrada #120)

**Web GUI (página de gestão)** — interface web para administrar um equipamento (no lab, o OPNsense em `https://192.168.10.254`). Quem controla a Web GUI controla a firewall; por isso o seu certificado e quem lhe pode aceder são pontos sensíveis (risco #11). (#155, #156)

**Web shell** — ficheiro (normalmente `.php` ou equivalente) carregado para um servidor vulnerável, que permite ao atacante executar comandos do sistema operativo através de um parâmetro do URL (ex.: `?cmd=whoami`). É a técnica clássica para transformar uma falha de File Upload em RCE.

**Whitelist (lista branca)** — abordagem inversa da blacklist e mais robusta: em vez de bloquear o que é mau, só permite *exatamente o que é reconhecidamente seguro* (ex.: aceitar apenas dígitos e pontos de um IP válido, rejeitando tudo o resto). Não há como escapar, porque tudo o que não está expressamente permitido é recusado.

**WireGuard** — implementação de VPN moderna, simples e rápida, baseada na troca de chaves públicas/privadas. Escolhida no lab por ser fácil de configurar manualmente e de perceber passo a passo, ideal para aprender os conceitos de VPN sem a complexidade de soluções mais antigas.

**Wordlist / dicionário (ataque de)** — lista de passwords candidatas usada para tentar quebrar uma password, testando cada uma até encontrar uma correspondência exata (ou aplicando regras de mutação). Só encontra o que está literalmente na lista — não "adivinha" padrões novos, como mostrou a primeira tentativa falhada da Entrada #91.

**XSS (Cross-Site Scripting)** — vulnerabilidade em que uma aplicação web inclui input do utilizador numa página sem o tratar, permitindo injetar código (tipicamente JavaScript) que corre no browser de quem abre a página. Ao contrário do SQL Injection ou Command Injection, a vítima é outro utilizador, não o servidor. Variantes: Reflected (refletido de imediato, via URL), Stored (guardado no servidor) e DOM.

---

## Portas usadas no lab

Uma porta é a "porta de entrada" de um serviço numa máquina: o IP diz *em que máquina* se bate, a porta diz *a que serviço*. Só constam portas que aparecem no registo (com a entrada de origem). *Analogia:* o IP é a morada do prédio e a porta é o número do andar.

| Porta | Protocolo / serviço | Onde no lab | Nota | Entrada |
|---|---|---|---|---|
| 21/tcp | FTP | Servidor Vulnerável (192.168.10.101) | Anónimo só de leitura, aceite (#104); verificado na auditoria | #108, #115 |
| 22/tcp | SSH (acesso remoto por terminal, cifrado) | Servidor Vulnerável, Ubuntu Desktop | Único serviço aberto no scan inicial ao Servidor Vulnerável (#1); aberta no `ufw` do Ubuntu Desktop (#53) | #1, #53 |
| 53 | DNS | Windows Server (DC, 192.168.10.1) | Confirmado no scan ao DC | #89 |
| 53/udp | DNS (Unbound) | OPNsense (`192.168.50.254`, DMZ) | DNS da Kali; precisou de regra própria na rede de visitantes | #128 |
| 80/tcp | HTTP | Servidor Vulnerável (DVWA em Docker) | Chegou a estar parada (achado real) | #108 |
| 80/tcp e 443/tcp (saída) | HTTP / HTTPS | Regras de saída do OPNsense | A 80 é precisa para validar certificados (CRL/OCSP); sem ela o Windows Update falhava | #87, #92 |
| 88 | Kerberos | Windows Server (DC) | Base do Kerberoasting e AS-REP Roasting | #89 |
| 135 | RPC (chamadas remotas Windows) | Windows Server (DC) | Confirmado no scan ao DC | #89 |
| 139/tcp | NetBIOS Session Service | Windows Server (DC); Samba no Servidor Vulnerável | Ver também LLMNR / NBT-NS | #64, #89 |
| 389 | LDAP | Windows Server (DC) | Sem cifra; a 636 é a versão cifrada | #89 |
| 445/tcp | SMB (partilha de ficheiros) | Windows Server (DC); Samba no Servidor Vulnerável | Partilha anónima mal configurada (#64) | #64, #89 |
| 464 | Alteração de password Kerberos (kpasswd) | Windows Server (DC) | Confirmado no scan ao DC | #89 |
| 514 | syslog | Nenhuma máquina à escuta | Não usada; prevista para a integração Suricata → Wazuh (Fase 10) | #129 |
| 636 | LDAPS (LDAP cifrado) | Windows Server (DC) | Confirmado no scan ao DC | #89 |
| 3268 / 3269 | Catálogo Global (LDAP / LDAPS) | Windows Server (DC) | Confirmado no scan ao DC | #89 |
| 1433 | SQL Server | Nenhuma máquina à escuta | Só aparece no SPN de `svc_sql` (`MSSQLSvc/sql01.lab.local:1433`), conta criada para o Kerberoasting | #91 |
| 3306/tcp | MariaDB / MySQL | Servidor Vulnerável | Base de dados exposta com credenciais fracas | #65, #108 |
| 8080/tcp | HTTP (Apache) | Servidor Vulnerável | Aloja a pasta de uploads com PHP desativado | #108, #115 |
| 1514 / 1515 | Wazuh: comunicação dos agentes / registo (enrolment) | Wazuh Manager (192.168.10.30) | Confirmadas com `nc -zv` na integração do agente do Ubuntu Desktop | #85 |
| 9200/tcp | API do Wazuh Indexer | Wazuh (192.168.10.30) | Onde vive a política de retenção `retencao-90-dias` | #115 |
| 443/tcp | HTTPS | Wazuh Dashboard (`https://192.168.10.30`) e interface web do OPNsense | Acesso ao Wazuh Dashboard confirmado por browser | #84 |
| 51820/udp | WireGuard | Ubuntu Desktop (servidor VPN) | Regra `ufw` `51820/udp ALLOW IN` | #53 |
| 8000/tcp | HTTP temporário | Ubuntu Desktop | Aberta só para um download durante a configuração do cliente WireGuard | #53 |

Nota: a porta 55000 (API do Wazuh Manager) ainda não aparece no registo; acrescenta-se quando for usada.
