# Prepara a marca Dondza a partir das imagens do design (pasta marca/):
#   icone-512.png          o ícone inteiro (Google Play, ecrã «Sobre»)
#   icone-frente-432.png   o Dondo, frente do ícone adaptável (108 dp a 4x)
#   icone-fundo-432.png    o fundo laranja do ícone adaptável
#   icone-uma-cor-432.png  a camada de uma cor (Android 13+, ícones temáticos)
#   ic_notificacao-96.png  o ícone pequeno das notificações (24 dp a 4x)
# As imagens já trazem a margem de segurança: não se junta outra.
#
# Correr a partir da pasta app:
#   powershell -File marca/preparar_marca.ps1
#   dart pub global run flutter_launcher_icons     (ícone da app, pubspec.yaml)
#
# Saídas deste script:
#   assets/img/marca/icone_dondza.png           192, o ícone dentro da app
#   android/.../drawable-*/ic_notificacao.png   24 dp em cada densidade

Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = 'Stop'
$app = Split-Path -Parent $PSScriptRoot
$res = Join-Path $app 'android\app\src\main\res'

# Redimensiona [origem] para um quadrado de [lado] e guarda em [destino].
function Guardar-Quadrado([string]$origem, [int]$lado, [string]$destino) {
    $fonte = New-Object System.Drawing.Bitmap $origem
    $bmp = New-Object System.Drawing.Bitmap $lado, $lado, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $g.DrawImage($fonte, 0, 0, $lado, $lado)
    $pasta = Split-Path -Parent $destino
    if (-not (Test-Path $pasta)) { New-Item -ItemType Directory -Force $pasta | Out-Null }
    $bmp.Save($destino, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose(); $fonte.Dispose()
}

Guardar-Quadrado (Join-Path $PSScriptRoot 'icone-512.png') 192 (Join-Path $app 'assets\img\marca\icone_dondza.png')

# O ícone das notificações: 24 dp, só branco e transparente.
$densidades = @{ 'mdpi' = 24; 'hdpi' = 36; 'xhdpi' = 48; 'xxhdpi' = 72; 'xxxhdpi' = 96 }
foreach ($d in $densidades.Keys) {
    Guardar-Quadrado (Join-Path $PSScriptRoot 'ic_notificacao-96.png') $densidades[$d] (Join-Path $res "drawable-$d\ic_notificacao.png")
}

Write-Output 'Marca preparada.'
