# Auditoria de acessos do AD - V1 (Fase 11, bloco 11.1)
# Compara o AD com a referencia escrita. So le: nao altera nada no AD.
# Uso, no DC:  .\auditoria-acessos-v1.ps1
# Saida: 0 = tudo conforme; 1 = ha constatacoes; 2 = sem constatacoes, mas ha criterios nao verificaveis
param(
  [string]$Referencia = (Join-Path $PSScriptRoot 'referencia-acessos.json'),
  [string]$Pasta = (Join-Path $HOME 'auditorias')
)
$ErrorActionPreference = 'Stop'
$versao = 'V1'
$agora = Get-Date
$linhas = New-Object System.Collections.ArrayList
$conta = @{ CONFORME = 0; CONSTATACAO = 0; NAO_VERIFICAVEL = 0 }

function Escrever($t) { [void]$linhas.Add($t); Write-Host $t }

# Regista um resultado: criterio, estado, gravidade (so nas constatacoes) e texto
function Resultado($ac, $estado, $grav, $texto) {
  $conta[$estado]++
  $g = ''
  if ($grav) { $g = " ($grav)" }
  Escrever "[$estado]$g $ac - $texto"
}

# Impressao digital do texto, sem contar com o tipo de fim de linha
function Impressao($f) {
  $t = ([IO.File]::ReadAllText($f) -replace "`r", '').TrimEnd("`n") + "`n"
  $b = [Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($t))
  ($b | ForEach-Object { $_.ToString('x2') }) -join ''
}

# RID: a parte final do SID
function Rid($sid) { [int]("$sid".Split('-')[-1]) }

# Compara duas listas: devolve o que esta a mais e o que falta
function Comparar($esperados, $observados) {
  $e = @($esperados | Where-Object { $_ })
  $o = @($observados | Where-Object { $_ })
  @{ Mais = @($o | Where-Object { $e -notcontains $_ }); Falta = @($e | Where-Object { $o -notcontains $_ }) }
}

# Corre um criterio; se falhar a leitura, fica NAO_VERIFICAVEL e nunca CONFORME
function Criterio($ac, $titulo, [scriptblock]$bloco) {
  Escrever ''
  Escrever "--- $ac - $titulo"
  try { & $bloco } catch { Resultado $ac 'NAO_VERIFICAVEL' '' "erro na leitura: $($_.Exception.Message)" }
}

$ref = [IO.File]::ReadAllText($Referencia) | ConvertFrom-Json
$hoje = $agora.ToString('yyyy-MM-dd')

Escrever 'AUDITORIA DE ACESSOS DO AD'
Escrever "Script: $versao, SHA-256 $(Impressao $PSCommandPath)"
Escrever "Referencia: $($ref.versao), SHA-256 $(Impressao $Referencia)"
Escrever "Data/hora: $($agora.ToString('yyyy-MM-dd HH:mm:ss'))"
Escrever "Maquina: $env:COMPUTERNAME; executado por: $env:USERNAME"

# Referencia: que contas devem existir e em que estado
$previstas = @{}
foreach ($c in $ref.colaboradores) {
  $serve = (-not $c.saida) -or ($hoje -le $c.saida)
  $previstas[[int]$c.rid] = @{ Conta = $c.conta; Tipo = 'colaborador'; Ativa = $serve; Saiu = (-not $serve); SaiHoje = ($hoje -eq $c.saida); Grupo = $c.grupo }
}
foreach ($c in $ref.administracao) { $previstas[[int]$c.rid] = @{ Conta = $c.conta; Tipo = 'administracao'; Ativa = $c.ativa } }
foreach ($c in $ref.especiais) { $previstas[[int]$c.rid] = @{ Conta = $c.conta; Tipo = 'especial'; Ativa = $c.ativa } }

$script:contas = @()
$script:lidas = $false
Criterio 'AC-01' 'Cada conta do AD consta de uma das tres fontes' {
  $u = @(Get-ADUser -Filter *) + @(Get-ADServiceAccount -Filter *)
  if ($u.Count -eq 0) { throw 'o AD nao devolveu contas' }
  $script:contas = $u
  $script:lidas = $true
  foreach ($x in $u) {
    $r = Rid $x.SID
    $n = $x.SamAccountName.TrimEnd('$')
    if (-not $previstas.ContainsKey($r)) { Resultado 'AC-01' 'CONSTATACAO' 'BAIXA' "conta $n (RID $r) nao consta de nenhuma fonte" }
    elseif ($previstas[$r].Conta -ne $n) { Resultado 'AC-01' 'CONSTATACAO' 'BAIXA' "RID $r chama-se $n; na referencia e $($previstas[$r].Conta)" }
    else { Resultado 'AC-01' 'CONFORME' '' "conta $n (RID $r), $($previstas[$r].Tipo)" }
  }
  $ridsAD = @($u | ForEach-Object { Rid $_.SID })
  foreach ($r in $previstas.Keys) {
    if ($ridsAD -notcontains $r) { Resultado 'AC-01' 'CONSTATACAO' 'BAIXA' "conta $($previstas[$r].Conta) (RID $r) esta na referencia e nao existe no AD" }
  }
}

Criterio 'AC-02' 'O estado de cada conta e o previsto' {
  if (-not $script:lidas) { throw 'as contas nao foram lidas no AC-01' }
  foreach ($x in $script:contas) {
    $r = Rid $x.SID
    if (-not $previstas.ContainsKey($r)) { continue }
    $p = $previstas[$r]
    $n = $x.SamAccountName.TrimEnd('$')
    $e = 'desativada'; if ($p.Ativa) { $e = 'ativa' }
    $o = 'desativada'; if ($x.Enabled) { $o = 'ativa' }
    if ($p.SaiHoje) { Resultado 'AC-02' 'CONFORME' '' "$n esta $o; sai hoje, o prazo acaba no fim do dia" }
    elseif ($e -eq $o) { Resultado 'AC-02' 'CONFORME' '' "$n esta $o" }
    else {
      $g = 'BAIXA'
      if ($p.Tipo -eq 'administracao' -or ($p.Saiu -and $x.Enabled)) { $g = 'ALTA' }
      $s = ''; if ($p.Saiu) { $s = ' (ex-colaborador)' }
      Resultado 'AC-02' 'CONSTATACAO' $g "$n$s esta $o; previsto: $e"
    }
  }
}

Criterio 'AC-03' 'Cada colaborador ativo so no grupo F- da sua funcao; quem saiu em nenhum' {
  foreach ($g in $ref.grupos_funcao) {
    $esp = @($previstas.Values | Where-Object { $_.Tipo -eq 'colaborador' -and $_.Ativa -and $_.Grupo -eq $g } | ForEach-Object { $_.Conta })
    $obs = @(Get-ADGroupMember $g | ForEach-Object { $_.SamAccountName })
    $d = Comparar $esp $obs
    # No dia da saida, ja ter sido retirado do grupo nao e falha
    $d.Falta = @($d.Falta | Where-Object { $m = $_; -not ($previstas.Values | Where-Object { $_.Conta -eq $m -and $_.SaiHoje }) })
    foreach ($m in $d.Mais) { Resultado 'AC-03' 'CONSTATACAO' 'MEDIA' "$m esta em $g e nao devia" }
    foreach ($m in $d.Falta) { Resultado 'AC-03' 'CONSTATACAO' 'BAIXA' "$m devia estar em $g e nao esta" }
    if ($d.Mais.Count + $d.Falta.Count -eq 0) { Resultado 'AC-03' 'CONFORME' '' "$g <- $($obs -join ', ')" }
  }
}

Criterio 'AC-04' 'Os grupos A- so tem os grupos F- da matriz' {
  foreach ($g in $ref.grupos_acesso.PSObject.Properties) {
    $obs = @(Get-ADGroupMember $g.Name | ForEach-Object { $_.SamAccountName })
    $d = Comparar $g.Value $obs
    foreach ($m in $d.Mais) { Resultado 'AC-04' 'CONSTATACAO' 'MEDIA' "$m esta em $($g.Name) e nao devia" }
    foreach ($m in $d.Falta) { Resultado 'AC-04' 'CONSTATACAO' 'BAIXA' "$m devia estar em $($g.Name) e nao esta" }
    if ($d.Mais.Count + $d.Falta.Count -eq 0) { Resultado 'AC-04' 'CONFORME' '' "$($g.Name) <- $($obs -join ', ')" }
  }
  # Grupos da empresa que a referencia nao conhece
  $conhecidos = @($ref.grupos_funcao) + @($ref.grupos_acesso.PSObject.Properties.Name) + @($ref.grupos_privilegiados.PSObject.Properties.Name)
  foreach ($g in @(Get-ADGroup -Filter * -SearchBase $ref.base)) {
    if ($conhecidos -notcontains $g.Name) { Resultado 'AC-04' 'CONSTATACAO' 'BAIXA' "grupo $($g.Name) existe na empresa e nao esta na referencia" }
  }
}

# Contas que se esperam num grupo privilegiado, abrindo os grupos que tambem estao na lista
function Expandir($g) {
  foreach ($m in @($ref.grupos_privilegiados.$g)) {
    if ($ref.grupos_privilegiados.PSObject.Properties.Name -contains $m) { Expandir $m } else { $m }
  }
}
Criterio 'AC-05' 'Os grupos privilegiados so tem os membros previstos, contando os indiretos' {
  foreach ($g in $ref.grupos_privilegiados.PSObject.Properties) {
    $dir = @(Get-ADGroupMember $g.Name | ForEach-Object { $_.SamAccountName })
    $ind = @(Get-ADGroupMember $g.Name -Recursive | ForEach-Object { $_.SamAccountName } | Sort-Object -Unique)
    $d = Comparar $g.Value $dir
    $i = Comparar @(Expandir $g.Name | Sort-Object -Unique) $ind
    $indiretos = @($i.Mais | Where-Object { $d.Mais -notcontains $_ })
    foreach ($m in $d.Mais) { Resultado 'AC-05' 'CONSTATACAO' 'ALTA' "$m esta em $($g.Name) e nao devia" }
    foreach ($m in $indiretos) { Resultado 'AC-05' 'CONSTATACAO' 'ALTA' "$m chega a $($g.Name) atraves de outro grupo" }
    foreach ($m in $d.Falta) { Resultado 'AC-05' 'CONSTATACAO' 'ALTA' "$m devia estar em $($g.Name) e nao esta" }
    if ($d.Mais.Count + $indiretos.Count + $d.Falta.Count -eq 0) {
      $q = 'vazio'; if ($dir.Count) { $q = $dir -join ', ' }
      Resultado 'AC-05' 'CONFORME' '' "$($g.Name) <- $q"
    }
  }
}

Criterio 'AC-06' 'As contas de servico tem uso identificado ou excecao valida' {
  foreach ($c in @($ref.especiais | Where-Object { $_.servico })) {
    if ($c.excecao) { Resultado 'AC-06' 'CONFORME' '' "$($c.conta): excecao aprovada - $($c.excecao)" }
    elseif ($c.uso) { Resultado 'AC-06' 'CONFORME' '' "$($c.conta): $($c.uso)" }
    else { Resultado 'AC-06' 'CONSTATACAO' 'BAIXA' "$($c.conta): sem utilizacao identificada na referencia" }
  }
}

Escrever ''
Escrever "Resumo: conformes $($conta.CONFORME) / constatacoes $($conta.CONSTATACAO) / nao verificaveis $($conta.NAO_VERIFICAVEL)"
Escrever 'Limitacoes:'
Escrever '- Verifica pertencas a grupos e estados de contas; nao verifica o acesso a ficheiros ou aplicacoes.'
Escrever '- Nao verifica permissoes dadas diretamente nas OU ou nos objetos.'
Escrever '- AC-02: ve o estado atual; a hora da desativacao procura-se no Wazuh (evento 4725).'
Escrever '- AC-06: le o uso declarado na referencia; nao prova que a conta nao e usada.'
Escrever '- AC-06: confirma que a excecao esta escrita na referencia; nao verifica se as condicoes dela sao cumpridas.'
Escrever '- As contas de computador ficam fora do ambito.'

$saida = 0
if ($conta.CONSTATACAO) { $saida = 1 } elseif ($conta.NAO_VERIFICAVEL) { $saida = 2 }
if (-not (Test-Path $Pasta)) { [void](New-Item -ItemType Directory -Path $Pasta) }
$f = Join-Path $Pasta ("acessos-" + $agora.ToString('yyyyMMdd-HHmmss') + '.txt')
Escrever "Codigo de saida: $saida"
Escrever "Relatorio: $f"
[IO.File]::WriteAllLines($f, [string[]]$linhas)
exit $saida
