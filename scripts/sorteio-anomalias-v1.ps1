# Sorteio de anomalias no AD - V1 (Fase 11, bloco 11.1)
# ALTERA O AD: so na organizacao simulada (OU Empresa). Correr uma so vez, com snapshot do DC feito antes.
# Nao mostra o que saiu. Mostra so CONFERE ou NAO CONFERE e a impressao digital da chave.
# Uso, no DC:  .\sorteio-anomalias-v1.ps1 -Executar
param(
  [switch]$Executar,
  [string]$Referencia = (Join-Path $PSScriptRoot 'referencia-acessos.json'),
  [string]$Auditoria = (Join-Path $PSScriptRoot 'auditoria-acessos-v1.ps1'),
  [string]$Pasta = 'C:\sorteio'
)
$ErrorActionPreference = 'Stop'
$WarningPreference = 'SilentlyContinue'
$chave = Join-Path $Pasta 'chave.json'
if (-not $Executar) { Write-Host 'Nada foi feito. Para fazer o sorteio, acrescente -Executar.'; exit 0 }
if (Test-Path $chave) { Write-Host 'Ja existe uma chave. O sorteio so se faz uma vez. Nada foi feito.'; exit 3 }

# 1. O AD tem de estar na linha de base: 62 conformes, 2 constatacoes, 0 nao verificaveis
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('base-' + [guid]::NewGuid().ToString('N'))
& $Auditoria -Referencia $Referencia -Pasta $tmp *> $null
$base = [IO.File]::ReadAllText(@(Get-ChildItem $tmp)[0].FullName)
if ($base -notmatch 'conformes 62 / constatacoes 2 / nao verificaveis 0') {
  Write-Host 'O AD nao esta na linha de base. Nada foi feito.'; exit 3
}

$ref = [IO.File]::ReadAllText($Referencia) | ConvertFrom-Json
$ouContas = 'OU=Colaboradores,' + $ref.base
$dominio = ($ref.base -split ',' | Where-Object { $_ -like 'DC=*' } | ForEach-Object { $_.Substring(3) }) -join '.'
$ativos = @($ref.colaboradores | Where-Object { -not $_.saida })
$saidos = @($ref.colaboradores | Where-Object { $_.saida })
$gF = @($ref.grupos_funcao)
$gA = @($ref.grupos_acesso.PSObject.Properties.Name)
$gP = 'P-Gestao-Contas'

# Numeros ao acaso do gerador criptografico do Windows
$rng = New-Object Security.Cryptography.RNGCryptoServiceProvider
function Acaso([int]$n) { $b = New-Object byte[] 4; $rng.GetBytes($b); [int]([BitConverter]::ToUInt32($b, 0) % $n) }
function Escolher($lista) { $l = @($lista); $l[(Acaso $l.Count)] }
function Codigo([int]$n) { $b = New-Object byte[] $n; $rng.GetBytes($b); ($b | ForEach-Object { $_.ToString('x2') }) -join '' }
# Palavra-passe de 24 caracteres, ao acaso: nao se mostra nem se guarda
function Segredo { ConvertTo-SecureString ('Aa1!' + (Codigo 10)) -AsPlainText -Force }

# 2. Sortear. Cada anomalia e uma lista de operacoes: criar, ativar ou juntar
$usadas = @{}
$nomes = New-Object System.Collections.ArrayList
'Paulo Quaresma', 'Ines Falardo', 'Vasco Trigueiro', 'Lidia Carrasqueira', 'Mario Sobreiro', 'Celia Bracamonte' | ForEach-Object { [void]$nomes.Add($_) }
$anomalias = New-Object System.Collections.ArrayList
function Op($acao, $quem, $detalhe) { [ordered]@{ acao = $acao; quem = $quem; detalhe = $detalhe } }

# Junta a anomalia a lista; devolve $false se repetir uma operacao ja sorteada
function Guardar($tipo, $ops) {
  $ops = @($ops)
  $ids = @($ops | ForEach-Object { "$($_.acao)|$($_.quem)|$($_.detalhe)" })
  if (@($ids | Where-Object { $usadas.ContainsKey($_) }).Count) { return $false }
  $ids | ForEach-Object { $usadas[$_] = 1 }
  [void]$anomalias.Add([ordered]@{ tipo = $tipo; operacoes = $ops })
  return $true
}

# Conta que nao esta na lista de RH; metade das vezes, tambem num grupo de funcao
function Orfa {
  $n = Escolher $nomes
  $nomes.Remove($n)
  $c = $n.ToLower().Replace(' ', '.')
  $ops = @(Op 'criar' $c $n)
  if (Acaso 2) { $ops += Op 'juntar' $c (Escolher $gF) }
  Guardar 'conta orfa' $ops
}

# Conta com um acesso a mais: noutro grupo de funcao, direta num grupo de acesso ou na gestao de contas
function Privilegio {
  $p = Escolher $ativos
  switch (Acaso 4) {
    0 { Guardar 'privilegio indevido' (Op 'juntar' $p.conta (Escolher ($gF | Where-Object { $_ -ne $p.grupo }))) }
    1 { Guardar 'privilegio indevido' (Op 'juntar' $p.conta (Escolher $gA)) }
    2 { Guardar 'privilegio indevido' (Op 'juntar' $p.conta $gP) }
    3 { Guardar 'privilegio indevido' (Op 'juntar' 'adm.rui.valadas' (Escolher ($gF + $gA))) }
  }
}

# Grupo dentro de um grupo onde nao devia estar
function Aninhamento {
  $f = Escolher $gF
  switch (Acaso 3) {
    0 {
      $d = Escolher ($gF | Where-Object { $_ -ne $f })
      if ($usadas.ContainsKey("juntar|$d|$f")) { return $false }
      Guardar 'aninhamento' (Op 'juntar' $f $d)
    }
    1 { Guardar 'aninhamento' (Op 'juntar' $f (Escolher ($gA | Where-Object { @($ref.grupos_acesso.$_) -notcontains $f }))) }
    2 { Guardar 'aninhamento' (Op 'juntar' $f $gP) }
  }
}

# Um ex-colaborador com a conta ativa; o outro fica noutra situacao
$ex = Escolher $saidos
$outro = @($saidos | Where-Object { $_.conta -ne $ex.conta })[0]
$ops = @(Op 'ativar' $ex.conta '')
if (Acaso 2) { $ops += Op 'juntar' $ex.conta $ex.grupo }
[void](Guardar 'ex-colaborador ativo' $ops)

# Uma de cada tipo, e mais 1 a 4 ao acaso: 5 a 8 no total
while (-not (Orfa)) { }
while (-not (Privilegio)) { }
while (-not (Aninhamento)) { }
$total = 5 + (Acaso 4)
while ($anomalias.Count -lt $total) {
  switch (Acaso 4) {
    0 { if ($nomes.Count -gt 3) { [void](Orfa) } }
    1 { [void](Privilegio) }
    2 { [void](Aninhamento) }
    3 { [void](Guardar 'ex-colaborador desativado, ainda num grupo' (Op 'juntar' $outro.conta $outro.grupo)) }
  }
}

# 3. Guardar a chave antes de mexer no AD. O codigo ao acaso impede adivinhar a chave pela impressao digital
if (-not (Test-Path $Pasta)) { [void](New-Item -ItemType Directory -Path $Pasta) }
$texto = [ordered]@{
  versao = 'V1'; data = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); codigo = (Codigo 32); anomalias = $anomalias
} | ConvertTo-Json -Depth 6
[IO.File]::WriteAllText($chave, $texto)
$hash = (Get-FileHash $chave -Algorithm SHA256).Hash.ToLower()

# Retrato do dominio: todas as contas com o seu estado, e todos os membros diretos de todos os grupos
function Retrato {
  $u = @(Get-ADUser -Filter *)
  $g = @(Get-ADGroup -Filter * -Properties member)
  $nome = @{}
  foreach ($x in $u + $g) { $nome["$($x.DistinguishedName)"] = $x.SamAccountName }
  $r = @{}
  foreach ($x in $u) { $r["conta|$($x.SamAccountName)|$($x.Enabled)"] = 1 }
  foreach ($x in $g) {
    $r["grupo|$($x.SamAccountName)"] = 1
    foreach ($m in @($x.member | Where-Object { $_ })) {
      $n = "$m"; if ($nome.ContainsKey($n)) { $n = $nome[$n] }
      $r["membro|$($x.SamAccountName)|$n"] = 1
    }
  }
  $r
}

# 4. Aplicar e confirmar: o AD tem de ficar com o que tinha antes, mais a chave, e nada mais
$certo = $false
try {
  $previsto = Retrato
  foreach ($a in $anomalias) {
    foreach ($o in $a.operacoes) {
      if ($o.acao -eq 'criar') {
        New-ADUser -Name $o.detalhe -SamAccountName $o.quem -UserPrincipalName "$($o.quem)@$dominio" -Path $ouContas -AccountPassword (Segredo) -Enabled $true
        $previsto["conta|$($o.quem)|True"] = 1
      }
      elseif ($o.acao -eq 'ativar') {
        Set-ADAccountPassword $o.quem -Reset -NewPassword (Segredo)
        Enable-ADAccount $o.quem
        $previsto.Remove("conta|$($o.quem)|False")
        $previsto["conta|$($o.quem)|True"] = 1
      }
      else {
        Add-ADGroupMember $o.detalhe $o.quem
        $previsto["membro|$($o.detalhe)|$($o.quem)"] = 1
      }
    }
  }
  $obtido = Retrato
  $falta = @($previsto.Keys | Where-Object { -not $obtido.ContainsKey($_) }).Count
  $mais = @($obtido.Keys | Where-Object { -not $previsto.ContainsKey($_) }).Count
  $certo = ($falta + $mais -eq 0)
}
catch { $certo = $false }   # sem mostrar o erro, porque podia revelar a anomalia

Write-Host "Sorteio feito em $((Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))"
if ($certo) {
  Write-Host 'CONFERE: o AD tem todas as anomalias da chave, e so essas.'
  Write-Host "Impressao digital da chave (SHA-256): $hash"
  Write-Host "Chave: $chave - NAO ABRIR antes de concluir a auditoria."
  exit 0
}
Write-Host 'NAO CONFERE. Nao avancar para a auditoria: repor o snapshot e repetir.'
exit 1
