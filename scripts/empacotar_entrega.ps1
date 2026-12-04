<#
.SYNOPSIS
  Monta o .zip da "Entrega do PI" (cartão Q06): código, APK e documentos.

.DESCRIPTION
  - O código sai do Git (git archive HEAD), então só entra o que está
    commitado: build/, .dart_tool/ e arquivos locais ficam de fora.
  - O APK entra em apk/ (gere antes com: flutter build apk --release).
  - Documentos extras (relatório em PDF etc.) entram em documentos/.
  - Cria um LEIAME.txt com o conteúdo do pacote e o commit usado.
  - Para com erro se o .zip passar do limite do Lyceum (150 MB).

.EXAMPLE
  # na raiz do projeto, depois de gerar o APK:
  powershell -ExecutionPolicy Bypass -File scripts\empacotar_entrega.ps1 -Extras "C:\caminho\Relatorio_PI-VA.pdf"

.EXAMPLE
  # só para conferir o pacote, sem APK:
  powershell -ExecutionPolicy Bypass -File scripts\empacotar_entrega.ps1 -SemApk
#>
param(
  [string]$Apk = 'build\app\outputs\flutter-apk\app-release.apk',
  [string[]]$Extras = @(),
  [string]$Saida = 'entrega\PI-VA_Caderno_do_Balcao.zip',
  [int]$LimiteMB = 150,
  [switch]$SemApk
)

$ErrorActionPreference = 'Stop'

function Falhar([string]$mensagem) {
  Write-Host "ERRO: $mensagem" -ForegroundColor Red
  exit 1
}

# 1. Conferências
if (-not (Test-Path 'pubspec.yaml') -or -not (Test-Path '.git')) {
  Falhar 'Rode o script na raiz do projeto (onde fica o pubspec.yaml).'
}
$pendentes = git status --porcelain --untracked-files=no
if ($pendentes) {
  Write-Host 'Aviso: há alterações não commitadas. O pacote usa só o que está no último commit.' -ForegroundColor Yellow
}
if (-not $SemApk -and -not (Test-Path $Apk)) {
  Falhar "APK não encontrado em '$Apk'. Gere com 'flutter build apk --release' ou informe -Apk <caminho> (use -SemApk só para testar o pacote)."
}
foreach ($extra in $Extras) {
  if (-not (Test-Path $extra)) { Falhar "Arquivo extra não encontrado: $extra" }
}

$commit = (git log -1 --format='%h %s').Trim()
$montagem = Join-Path $env:TEMP ("entrega_pi_" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $montagem | Out-Null

try {
  # 2. Código a partir do Git
  $codigoZip = Join-Path $montagem 'codigo.zip'
  git archive --format=zip --prefix=codigo/ -o $codigoZip HEAD
  Expand-Archive -Path $codigoZip -DestinationPath $montagem
  Remove-Item $codigoZip

  # 3. APK
  if (-not $SemApk) {
    New-Item -ItemType Directory -Force (Join-Path $montagem 'apk') | Out-Null
    Copy-Item $Apk (Join-Path $montagem 'apk\caderno_do_balcao.apk')
  }

  # 4. Documentos extras
  if ($Extras.Count -gt 0) {
    $pastaDocs = Join-Path $montagem 'documentos'
    New-Item -ItemType Directory -Force $pastaDocs | Out-Null
    foreach ($extra in $Extras) { Copy-Item $extra $pastaDocs }
  }

  # 5. LEIAME
  $leiame = @"
Caderno do Balcao - Projeto Integrador V-A (PUC Goias, ADS)
App Flutter de produtos, clientes e estoque para uma ferragem, com SQLite.

Conteudo deste pacote
- codigo/      codigo-fonte do app (commit $commit)
- apk/         instalador para Android (caderno_do_balcao.apk)
- documentos/  documentos da entrega, quando houver

Instalar no celular Android
1. Copie apk/caderno_do_balcao.apk para o celular.
2. Abra o arquivo e permita a instalacao de fontes desconhecidas.

Rodar a partir do codigo (Flutter 3.50 ou mais novo)
  cd codigo
  flutter pub get
  flutter test
  flutter run

Detalhes em codigo/README.md.
Gerado em $(Get-Date -Format 'dd/MM/yyyy HH:mm').
"@
  Set-Content -Path (Join-Path $montagem 'LEIAME.txt') -Value $leiame -Encoding UTF8

  # 6. Compactar e conferir o tamanho
  # (O Compress-Archive do PowerShell 5.1 grava os caminhos com "\", o que
  # bagunça as pastas no Mac e no Linux; aqui os caminhos usam "/".)
  $pastaSaida = Split-Path -Parent $Saida
  if ($pastaSaida) { New-Item -ItemType Directory -Force $pastaSaida | Out-Null }
  if (Test-Path $Saida) { Remove-Item $Saida }
  $caminhoZip = if ([IO.Path]::IsPathRooted($Saida)) { $Saida } else { Join-Path (Get-Location).Path $Saida }
  Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
  $zip = [IO.Compression.ZipFile]::Open($caminhoZip, 'Create')
  try {
    Get-ChildItem $montagem -Recurse -File | ForEach-Object {
      $relativo = $_.FullName.Substring($montagem.Length + 1).Replace('\', '/')
      [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $_.FullName, $relativo, 'Optimal') | Out-Null
    }
  }
  finally {
    $zip.Dispose()
  }

  $tamanhoMB = [math]::Round((Get-Item $Saida).Length / 1MB, 2)
  if ($tamanhoMB -gt $LimiteMB) {
    Remove-Item $Saida
    Falhar "O pacote ficou com $tamanhoMB MB, acima do limite de $LimiteMB MB do Lyceum."
  }

  Write-Host "Pacote pronto: $Saida ($tamanhoMB MB, limite $LimiteMB MB)" -ForegroundColor Green
  Write-Host "Commit: $commit"
  Get-ChildItem $montagem | ForEach-Object { Write-Host ("  - " + $_.Name) }
}
finally {
  Remove-Item -Recurse -Force $montagem -ErrorAction SilentlyContinue
}
