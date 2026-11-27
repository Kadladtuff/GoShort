Add-Type -AssemblyName System.Drawing

$assetDirectory = Join-Path $PSScriptRoot "..\assets"
[System.IO.Directory]::CreateDirectory($assetDirectory) | Out-Null

function Draw-GoshortMark {
  param(
    [System.Drawing.Graphics]$Graphics,
    [System.Drawing.RectangleF]$Bounds
  )

  $scale = $Bounds.Width / 256
  $white = [System.Drawing.Brushes]::White
  $navy = [System.Drawing.ColorTranslator]::FromHtml("#071a2b")
  $turquoise = [System.Drawing.ColorTranslator]::FromHtml("#159b83")
  $navyBrush = New-Object System.Drawing.SolidBrush($navy)
  $turquoiseBrush = New-Object System.Drawing.SolidBrush($turquoise)
  $format = New-Object System.Drawing.StringFormat
  $format.Alignment = [System.Drawing.StringAlignment]::Center
  $format.LineAlignment = [System.Drawing.StringAlignment]::Center
  $fontGo = New-Object System.Drawing.Font("Arial", (52 * $scale), [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
  $fontShort = New-Object System.Drawing.Font("Arial", (42 * $scale), [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)

  $Graphics.FillEllipse($white, $Bounds)
  $Graphics.FillEllipse($navyBrush, ($Bounds.X + 9 * $scale), ($Bounds.Y + 9 * $scale), (238 * $scale), (238 * $scale))
  $Graphics.FillEllipse($white, ($Bounds.X + 28 * $scale), ($Bounds.Y + 28 * $scale), (200 * $scale), (200 * $scale))
  $Graphics.DrawString("Go", $fontGo, $turquoiseBrush, [System.Drawing.RectangleF]::new(($Bounds.X + 62 * $scale), ($Bounds.Y + 70 * $scale), (100 * $scale), (64 * $scale)), $format)
  $Graphics.DrawString("short!", $fontShort, $turquoiseBrush, [System.Drawing.RectangleF]::new(($Bounds.X + 49 * $scale), ($Bounds.Y + 128 * $scale), (180 * $scale), (58 * $scale)), $format)

  $fontGo.Dispose()
  $fontShort.Dispose()
  $format.Dispose()
  $navyBrush.Dispose()
  $turquoiseBrush.Dispose()
}

$iconBitmap = New-Object System.Drawing.Bitmap(256, 256, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$iconGraphics = [System.Drawing.Graphics]::FromImage($iconBitmap)
$iconGraphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$iconGraphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$iconGraphics.Clear([System.Drawing.Color]::Transparent)
Draw-GoshortMark $iconGraphics ([System.Drawing.RectangleF]::new(0, 0, 256, 256))
$iconPngPath = Join-Path $assetDirectory "goshort-icon.png"
$iconBitmap.Save($iconPngPath, [System.Drawing.Imaging.ImageFormat]::Png)

$pngStream = New-Object System.IO.MemoryStream
$iconBitmap.Save($pngStream, [System.Drawing.Imaging.ImageFormat]::Png)
$pngBytes = $pngStream.ToArray()
$iconPath = Join-Path $assetDirectory "goshort.ico"
$rootFaviconPath = Join-Path $PSScriptRoot "..\favicon.ico"
$iconStream = [System.IO.File]::Create($iconPath)
$writer = New-Object System.IO.BinaryWriter($iconStream)
$writer.Write([UInt16]0)
$writer.Write([UInt16]1)
$writer.Write([UInt16]1)
$writer.Write([byte]0)
$writer.Write([byte]0)
$writer.Write([byte]0)
$writer.Write([byte]0)
$writer.Write([UInt16]1)
$writer.Write([UInt16]32)
$writer.Write([UInt32]$pngBytes.Length)
$writer.Write([UInt32]22)
$writer.Write([byte[]]$pngBytes)
$writer.Dispose()
$iconStream.Dispose()
Copy-Item $iconPath $rootFaviconPath -Force
$pngStream.Dispose()
$iconGraphics.Dispose()
$iconBitmap.Dispose()

$socialBitmap = New-Object System.Drawing.Bitmap(1200, 630, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$socialGraphics = [System.Drawing.Graphics]::FromImage($socialBitmap)
$socialGraphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$socialGraphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$socialGraphics.Clear([System.Drawing.ColorTranslator]::FromHtml("#101522"))
Draw-GoshortMark $socialGraphics ([System.Drawing.RectangleF]::new(405, 115, 390, 390))
$socialPath = Join-Path $assetDirectory "goshort-social.png"
$socialBitmap.Save($socialPath, [System.Drawing.Imaging.ImageFormat]::Png)
$socialGraphics.Dispose()
$socialBitmap.Dispose()

Get-Item $rootFaviconPath, $iconPath, $iconPngPath, $socialPath | Select-Object Name, Length
