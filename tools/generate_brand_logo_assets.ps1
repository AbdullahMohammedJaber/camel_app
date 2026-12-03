Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot

function New-Dir([string]$path) {
  if (-not (Test-Path -LiteralPath $path)) {
    New-Item -ItemType Directory -Force -Path $path | Out-Null
  }
}

function Add-Leaf($graphics, [float]$cx, [float]$cy, [float]$angle, [float]$length, [float]$width, $brush) {
  $rad = $angle * [Math]::PI / 180.0
  $dx = [Math]::Cos($rad)
  $dy = [Math]::Sin($rad)
  $px = -$dy
  $py = $dx
  $tipX = $cx + $dx * $length
  $tipY = $cy + $dy * $length

  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.StartFigure()
  $path.AddBezier(
    [float]$cx, [float]$cy,
    [float]($cx + $px * $width + $dx * $length * 0.35), [float]($cy + $py * $width + $dy * $length * 0.35),
    [float]($cx + $px * $width * 0.55 + $dx * $length * 0.75), [float]($cy + $py * $width * 0.55 + $dy * $length * 0.75),
    [float]$tipX, [float]$tipY
  )
  $path.AddBezier(
    [float]$tipX, [float]$tipY,
    [float]($cx - $px * $width * 0.45 + $dx * $length * 0.75), [float]($cy - $py * $width * 0.45 + $dy * $length * 0.75),
    [float]($cx - $px * $width * 0.9 + $dx * $length * 0.35), [float]($cy - $py * $width * 0.9 + $dy * $length * 0.35),
    [float]$cx, [float]$cy
  )
  $path.CloseFigure()
  $graphics.FillPath($brush, $path)
  $path.Dispose()
}

function Draw-BrandLogo([int]$size, [string]$outPath, [float]$logoScale = 0.88) {
  New-Dir (Split-Path -Parent $outPath)

  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $graphics = [System.Drawing.Graphics]::FromImage($bmp)
  $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $graphics.Clear([System.Drawing.Color]::FromArgb(250, 247, 242))

  $scale = ($size / 96.0) * $logoScale
  $offset = ($size - (96.0 * $scale)) / 2.0
  $graphics.TranslateTransform([float]$offset, [float]$offset)
  $graphics.ScaleTransform([float]$scale, [float]$scale)

  $black = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(14, 14, 14))
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(14, 14, 14)), 3.2
  $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
  $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round

  # Ground line.
  $graphics.DrawLine($pen, 12, 78, 86, 78)

  # Palm trunk.
  $trunk = New-Object System.Drawing.Drawing2D.GraphicsPath
  $trunk.AddBezier(46, 78, 50, 62, 50, 38, 49, 22)
  $trunk.AddBezier(49, 22, 43, 42, 40, 62, 35, 78)
  $trunk.CloseFigure()
  $graphics.FillPath($black, $trunk)
  $trunk.Dispose()

  # Palm crown leaves.
  $cx = 48
  $cy = 22
  Add-Leaf $graphics $cx $cy -160 36 6.2 $black
  Add-Leaf $graphics $cx $cy -142 34 6.5 $black
  Add-Leaf $graphics $cx $cy -122 31 6.4 $black
  Add-Leaf $graphics $cx $cy -102 27 5.6 $black
  Add-Leaf $graphics $cx $cy -78 27 5.6 $black
  Add-Leaf $graphics $cx $cy -58 31 6.4 $black
  Add-Leaf $graphics $cx $cy -38 34 6.5 $black
  Add-Leaf $graphics $cx $cy -20 36 6.2 $black
  Add-Leaf $graphics $cx $cy 162 27 5.2 $black
  Add-Leaf $graphics $cx $cy 18 27 5.2 $black

  # Camel silhouette.
  $camel = New-Object System.Drawing.Drawing2D.GraphicsPath
  $camel.StartFigure()
  $camel.AddBezier(51, 66, 55, 57, 65, 55, 71, 61)
  $camel.AddBezier(71, 61, 74, 55, 81, 59, 82, 65)
  $camel.AddBezier(82, 65, 86, 66, 88, 69, 87, 72)
  $camel.AddLine(87, 72, 84, 72)
  $camel.AddLine(84, 72, 82, 78)
  $camel.AddLine(77, 78, 76, 68)
  $camel.AddBezier(76, 68, 68, 72, 61, 70, 55, 67)
  $camel.AddLine(55, 67, 52, 78)
  $camel.AddLine(47, 78, 49, 67)
  $camel.CloseFigure()
  $graphics.FillPath($black, $camel)
  $camel.Dispose()

  # Neck, head, tail, and legs.
  $graphics.FillEllipse($black, 48, 54, 13, 8)
  $graphics.FillEllipse($black, 44, 55, 9, 6)
  $graphics.DrawLine($pen, 59, 61, 52, 57)
  $graphics.DrawLine($pen, 81, 64, 86, 60)
  $graphics.DrawLine($pen, 53, 68, 53, 78)
  $graphics.DrawLine($pen, 67, 69, 66, 78)
  $graphics.DrawLine($pen, 78, 69, 78, 78)
  $graphics.DrawLine($pen, 84, 70, 84, 78)

  $graphics.ResetTransform()

  $black.Dispose()
  $pen.Dispose()
  $bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
  $graphics.Dispose()
  $bmp.Dispose()
}

function Draw-BrandLogoFromSource([int]$size, [string]$outPath, [float]$logoScale = 0.86) {
  New-Dir (Split-Path -Parent $outPath)

  $sourcePath = "C:\Users\hp15-DW\Downloads\WhatsApp Image 2026-07-29 at 1.54.38 PM.jpeg"
  if (-not (Test-Path -LiteralPath $sourcePath)) {
    Draw-BrandLogo $size $outPath $logoScale
    return
  }

  $source = [System.Drawing.Bitmap]::FromFile($sourcePath)
  $crop = New-Object System.Drawing.Rectangle 95, 25, 530, 360
  $processed = New-Object System.Drawing.Bitmap $crop.Width, $crop.Height
  $ivoryR = 250
  $ivoryG = 247
  $ivoryB = 242

  for ($y = 0; $y -lt $crop.Height; $y++) {
    for ($x = 0; $x -lt $crop.Width; $x++) {
      $pixel = $source.GetPixel($crop.X + $x, $crop.Y + $y)
      $lum = (0.2126 * $pixel.R) + (0.7152 * $pixel.G) + (0.0722 * $pixel.B)
      $ink = [Math]::Max(0, [Math]::Min(1, (170 - $lum) / 140))
      $r = [int]($ivoryR * (1 - $ink) + 14 * $ink)
      $g = [int]($ivoryG * (1 - $ink) + 14 * $ink)
      $b = [int]($ivoryB * (1 - $ink) + 14 * $ink)
      $processed.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($r, $g, $b))
    }
  }

  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $graphics = [System.Drawing.Graphics]::FromImage($bmp)
  $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $graphics.Clear([System.Drawing.Color]::FromArgb(250, 247, 242))

  $targetW = [int]($size * $logoScale)
  $targetH = [int]($targetW * ($crop.Height / $crop.Width))
  if ($targetH -gt [int]($size * $logoScale)) {
    $targetH = [int]($size * $logoScale)
    $targetW = [int]($targetH * ($crop.Width / $crop.Height))
  }

  $targetX = [int](($size - $targetW) / 2)
  $targetY = [int](($size - $targetH) / 2)
  $dest = New-Object System.Drawing.Rectangle $targetX, $targetY, $targetW, $targetH
  $processedRect = New-Object System.Drawing.Rectangle 0, 0, $processed.Width, $processed.Height
  $graphics.DrawImage($processed, $dest, $processedRect, [System.Drawing.GraphicsUnit]::Pixel)

  $bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
  $graphics.Dispose()
  $bmp.Dispose()
  $processed.Dispose()
  $source.Dispose()
}

Draw-BrandLogo 1024 (Join-Path $root "assets/images/logo.png") 0.86
Draw-BrandLogo 512 (Join-Path $root "android/app/src/main/res/drawable/logo_app.png") 0.82
Draw-BrandLogo 512 (Join-Path $root "android/app/src/main/res/drawable/logo_splash.png") 0.62

$androidIcons = @{
  "mipmap-mdpi/ic_launcher.png" = 48
  "mipmap-hdpi/ic_launcher.png" = 72
  "mipmap-xhdpi/ic_launcher.png" = 96
  "mipmap-xxhdpi/ic_launcher.png" = 144
  "mipmap-xxxhdpi/ic_launcher.png" = 192
}

foreach ($item in $androidIcons.GetEnumerator()) {
  Draw-BrandLogo $item.Value (Join-Path $root "android/app/src/main/res/$($item.Key)") 0.82
}

$iosIconDir = Join-Path $root "ios/Runner/Assets.xcassets/AppIcon.appiconset"
$iosIcons = @{
  "Icon-App-20x20@1x.png" = 20
  "Icon-App-20x20@2x.png" = 40
  "Icon-App-20x20@3x.png" = 60
  "Icon-App-29x29@1x.png" = 29
  "Icon-App-29x29@2x.png" = 58
  "Icon-App-29x29@3x.png" = 87
  "Icon-App-40x40@1x.png" = 40
  "Icon-App-40x40@2x.png" = 80
  "Icon-App-40x40@3x.png" = 120
  "Icon-App-60x60@2x.png" = 120
  "Icon-App-60x60@3x.png" = 180
  "Icon-App-76x76@1x.png" = 76
  "Icon-App-76x76@2x.png" = 152
  "Icon-App-83.5x83.5@2x.png" = 167
  "Icon-App-1024x1024@1x.png" = 1024
}

foreach ($item in $iosIcons.GetEnumerator()) {
  Draw-BrandLogo $item.Value (Join-Path $iosIconDir $item.Key) 0.82
}

$launchDir = Join-Path $root "ios/Runner/Assets.xcassets/LaunchImage.imageset"
Draw-BrandLogo 168 (Join-Path $launchDir "LaunchImage.png") 0.78
Draw-BrandLogo 336 (Join-Path $launchDir "LaunchImage@2x.png") 0.78
Draw-BrandLogo 504 (Join-Path $launchDir "LaunchImage@3x.png") 0.78

# Prefer the approved logo artwork from the brand board when it is available.
Draw-BrandLogoFromSource 1024 (Join-Path $root "assets/images/logo.png") 0.88
Draw-BrandLogoFromSource 512 (Join-Path $root "android/app/src/main/res/drawable/logo_app.png") 0.90
Draw-BrandLogoFromSource 512 (Join-Path $root "android/app/src/main/res/drawable/logo_splash.png") 0.62

foreach ($item in $androidIcons.GetEnumerator()) {
  Draw-BrandLogoFromSource $item.Value (Join-Path $root "android/app/src/main/res/$($item.Key)") 0.90
}

foreach ($item in $iosIcons.GetEnumerator()) {
  Draw-BrandLogoFromSource $item.Value (Join-Path $iosIconDir $item.Key) 0.90
}

Draw-BrandLogoFromSource 168 (Join-Path $launchDir "LaunchImage.png") 0.78
Draw-BrandLogoFromSource 336 (Join-Path $launchDir "LaunchImage@2x.png") 0.78
Draw-BrandLogoFromSource 504 (Join-Path $launchDir "LaunchImage@3x.png") 0.78
