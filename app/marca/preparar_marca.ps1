# Prepara as imagens da marca Dondza a partir do Dondo a acenar
# (assets/img/dondo3d/dondo3d_ola.png). Depois de correr, gera os ícones
# do Android com:  dart pub global run flutter_launcher_icons
#
# Correr a partir da pasta app:  powershell -File marca/preparar_marca.ps1
#
# Saídas:
#   marca/icone.png         1024, quadrado laranja com o Dondo (Android antigo)
#   marca/icone_frente.png  1024, só o Dondo, para o ícone adaptativo
#   marca/icone_mono.png    1024, o Dondo a branco (ícones temáticos)
#   marca/icone_loja.png     512, para a Play Store
#   assets/img/marca/icone_dondza.png    192, o ícone dentro da app
#   android/.../drawable-xxxhdpi/splash_dondo.png  1152, splash do sistema

Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = 'Stop'
$app = Split-Path -Parent $PSScriptRoot
$laranja = [System.Drawing.Color]::FromArgb(255, 0xEA, 0x58, 0x0C)
$dondo = New-Object System.Drawing.Bitmap (Join-Path $app 'assets\img\dondo3d\dondo3d_ola.png')

# A cabeça, a mão a acenar e o lenço, num quadrado (píxeis da imagem 900).
$busto = New-Object System.Drawing.Rectangle 110, 15, 690, 690

function Novo-Quadro([int]$lado) {
    $bmp = New-Object System.Drawing.Bitmap $lado, $lado, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    return @($bmp, $g)
}

function Guardar-Png($bmp, [string]$caminho) {
    $pasta = Split-Path -Parent $caminho
    if (-not (Test-Path $pasta)) { New-Item -ItemType Directory -Force $pasta | Out-Null }
    $bmp.Save($caminho, [System.Drawing.Imaging.ImageFormat]::Png)
}

# O busto com largura $largura, topo em $topo e centrado; o corte do corpo
# fica sempre abaixo da borda visível.
function Desenhar-Busto($g, [int]$lado, [int]$largura, [int]$topo) {
    $x = [int](($lado - $largura) / 2)
    $destino = New-Object System.Drawing.Rectangle $x, $topo, $largura, $largura
    $g.DrawImage($dondo, $destino, $busto, [System.Drawing.GraphicsUnit]::Pixel)
}

# Ícone cheio: fundo laranja e o Dondo a sair por baixo.
function Icone-Cheio([int]$lado) {
    $bmp, $g = Novo-Quadro $lado
    $g.Clear($laranja)
    $escala = $lado / 1024
    Desenhar-Busto $g $lado ([int](880 * $escala)) ([int](150 * $escala))
    $g.Dispose()
    return $bmp
}

$cheio = Icone-Cheio 1024
Guardar-Png $cheio (Join-Path $app 'marca\icone.png')
$cheio.Dispose()

$loja = Icone-Cheio 512
Guardar-Png $loja (Join-Path $app 'marca\icone_loja.png')
$loja.Dispose()

$dentro = Icone-Cheio 192
Guardar-Png $dentro (Join-Path $app 'assets\img\marca\icone_dondza.png')
$dentro.Dispose()

# Adaptativo: 108 dp, dos quais se vêem os 72 do meio (171 a 853 em 1024).
# A cabeça cabe no círculo seguro de 66 dp; o corte do corpo fica abaixo
# dos 853 (com folga: acaba nos 880).
$frente, $g = Novo-Quadro 1024
Desenhar-Busto $g 1024 600 280
$g.Dispose()
Guardar-Png $frente (Join-Path $app 'marca\icone_frente.png')

# Monocromático: a mesma forma, toda branca (o Android só usa o alfa).
$mono = New-Object System.Drawing.Bitmap 1024, 1024, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
for ($y = 0; $y -lt 1024; $y++) {
    for ($x = 0; $x -lt 1024; $x++) {
        $a = $frente.GetPixel($x, $y).A
        if ($a -gt 0) { $mono.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($a, 255, 255, 255)) }
    }
}
Guardar-Png $mono (Join-Path $app 'marca\icone_mono.png')
$mono.Dispose()
$frente.Dispose()

# Splash do sistema: o Dondo inteiro, a caber no círculo de 192 dp do
# Android 12 (768 px em 288 dp a 4x).
$splash, $g = Novo-Quadro 1152
$fonte = New-Object System.Drawing.Rectangle 126, 27, 655, 847
$altura = 680
$largura = [int]($fonte.Width * $altura / $fonte.Height)
$destino = New-Object System.Drawing.Rectangle ([int]((1152 - $largura) / 2)), ([int]((1152 - $altura) / 2)), $largura, $altura
$g.DrawImage($dondo, $destino, $fonte, [System.Drawing.GraphicsUnit]::Pixel)
$g.Dispose()
Guardar-Png $splash (Join-Path $app 'android\app\src\main\res\drawable-xxxhdpi\splash_dondo.png')
$splash.Dispose()

$dondo.Dispose()
Write-Output 'Marca preparada.'
