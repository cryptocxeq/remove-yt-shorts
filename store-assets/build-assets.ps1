Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"
$outputDir = $PSScriptRoot
$script:colors = @{
  ink = [System.Drawing.ColorTranslator]::FromHtml("#0f0f12")
  panel = [System.Drawing.ColorTranslator]::FromHtml("#202027")
  panel2 = [System.Drawing.ColorTranslator]::FromHtml("#292931")
  white = [System.Drawing.ColorTranslator]::FromHtml("#f7f6f4")
  soft = [System.Drawing.ColorTranslator]::FromHtml("#b7b4b5")
  muted = [System.Drawing.ColorTranslator]::FromHtml("#85807d")
  accent = [System.Drawing.ColorTranslator]::FromHtml("#c5221f")
  coral = [System.Drawing.ColorTranslator]::FromHtml("#ed5750")
  pale = [System.Drawing.ColorTranslator]::FromHtml("#fce8e6")
  border = [System.Drawing.ColorTranslator]::FromHtml("#38383f")
  tile = [System.Drawing.ColorTranslator]::FromHtml("#21171d")
}

function Get-Color([string]$Hex) {
  [System.Drawing.ColorTranslator]::FromHtml($Hex)
}

function Draw-Text($Graphics, [string]$Value, [single]$X, [single]$Y, [single]$Size, [string]$Color, [switch]$Bold) {
  $style = if ($Bold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
  $font = [System.Drawing.Font]::new("Segoe UI", $Size, $style, [System.Drawing.GraphicsUnit]::Pixel)
  $brush = [System.Drawing.SolidBrush]::new((Get-Color $Color))
  $Graphics.DrawString($Value, $font, $brush, $X, $Y)
  $brush.Dispose()
  $font.Dispose()
}

function Fill-Rect($Graphics, [single]$X, [single]$Y, [single]$Width, [single]$Height, [string]$Color) {
  $brush = [System.Drawing.SolidBrush]::new((Get-Color $Color))
  $Graphics.FillRectangle($brush, $X, $Y, $Width, $Height)
  $brush.Dispose()
}

function Fill-Rounded($Graphics, [single]$X, [single]$Y, [single]$Width, [single]$Height, [single]$Radius, [string]$Color, [string]$Border = "") {
  $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
  $diameter = $Radius * 2
  $path.AddArc($X, $Y, $diameter, $diameter, 180, 90)
  $path.AddArc($X + $Width - $diameter, $Y, $diameter, $diameter, 270, 90)
  $path.AddArc($X + $Width - $diameter, $Y + $Height - $diameter, $diameter, $diameter, 0, 90)
  $path.AddArc($X, $Y + $Height - $diameter, $diameter, $diameter, 90, 90)
  $path.CloseFigure()
  $brush = [System.Drawing.SolidBrush]::new((Get-Color $Color))
  $Graphics.FillPath($brush, $path)
  if ($Border) {
    $pen = [System.Drawing.Pen]::new((Get-Color $Border), 1)
    $Graphics.DrawPath($pen, $path)
    $pen.Dispose()
  }
  $brush.Dispose()
  $path.Dispose()
}

function Draw-Line($Graphics, [single]$X1, [single]$Y1, [single]$X2, [single]$Y2, [string]$Color = "#38383f", [single]$Width = 1) {
  $pen = [System.Drawing.Pen]::new((Get-Color $Color), $Width)
  $Graphics.DrawLine($pen, $X1, $Y1, $X2, $Y2)
  $pen.Dispose()
}

function Draw-Play($Graphics, [single]$X, [single]$Y, [single]$Size, [string]$Fill = "#ffffff") {
  $points = [System.Drawing.PointF[]]@(
    [System.Drawing.PointF]::new($X, $Y),
    [System.Drawing.PointF]::new($X + $Size, $Y + ($Size / 2)),
    [System.Drawing.PointF]::new($X, $Y + $Size)
  )
  $brush = [System.Drawing.SolidBrush]::new((Get-Color $Fill))
  $Graphics.FillPolygon($brush, $points)
  $brush.Dispose()
}

function New-Canvas([int]$Width, [int]$Height, [string]$Background) {
  $bitmap = [System.Drawing.Bitmap]::new($Width, $Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
  $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
  $graphics.Clear((Get-Color $Background))
  return @{ Bitmap = $bitmap; Graphics = $graphics }
}

function Save-Canvas($Canvas, [string]$Name) {
  $path = Join-Path $outputDir $Name
  $Canvas.Bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $Canvas.Graphics.Dispose()
  $Canvas.Bitmap.Dispose()
}

function Draw-BrowserBase($Graphics, [string]$TabTitle) {
  Fill-Rect $Graphics 0 0 1280 42 "#202027"
  Fill-Rounded $Graphics 14 8 205 27 8 "#303039"
  Draw-Text $Graphics $TabTitle 28 14 12 "#d8d5d4"
  Fill-Rounded $Graphics 230 8 188 27 8 "#292931"
  Draw-Text $Graphics "New tab" 246 14 12 "#aaa7a8"
  Fill-Rounded $Graphics 432 9 584 25 12 "#111116"
  Draw-Text $Graphics "youtube.com" 455 14 11 "#aaa7a8"
  Fill-Rect $Graphics 0 42 1280 66 "#111115"
  Fill-Rect $Graphics 22 61 27 3 "#dddddd"
  Fill-Rect $Graphics 22 69 27 3 "#dddddd"
  Fill-Rect $Graphics 22 77 27 3 "#dddddd"
  Fill-Rounded $Graphics 68 57 30 23 7 "#ed3737"
  Draw-Play $Graphics 79 63 12
  Draw-Text $Graphics "YouTube" 105 56 19 "#f5f3f3" -Bold
  Fill-Rounded $Graphics 395 56 418 36 18 "#202025"
  Draw-Text $Graphics "Search" 416 65 14 "#8d8b90"
  Fill-Rounded $Graphics 1143 57 94 34 17 "#27272c"
  Draw-Text $Graphics "Sign in" 1165 65 13 "#e5e3e4" -Bold
  Fill-Rect $Graphics 0 108 208 692 "#111115"
  Draw-Text $Graphics "Home" 28 137 14 "#e8e6e6" -Bold
  Draw-Text $Graphics "Subscriptions" 28 182 14 "#b7b4b5"
  Draw-Line $Graphics 18 222 184 222
  Draw-Text $Graphics "You" 28 239 14 "#e8e6e6" -Bold
  Draw-Text $Graphics "History" 28 277 13 "#b7b4b5"
  Draw-Text $Graphics "Playlists" 28 313 13 "#b7b4b5"
  Draw-Line $Graphics 18 354 184 354
  Draw-Text $Graphics "Explore" 28 371 13 "#e8e6e6" -Bold
  Draw-Text $Graphics "Music" 28 410 13 "#b7b4b5"
  Draw-Text $Graphics "Sports" 28 446 13 "#b7b4b5"
  Draw-Text $Graphics "Learning" 28 482 13 "#b7b4b5"
}

function Draw-VideoCard($Graphics, [int]$X, [int]$Y, [int]$Width, [string]$From, [string]$To, [string]$Title, [string]$Channel, [string]$Duration) {
  $height = [int][Math]::Round($Width * 0.5625)
  $bounds = [System.Drawing.Rectangle]::new($X, $Y, $Width, $height)
  $brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new($bounds, (Get-Color $From), (Get-Color $To), 35)
  Fill-Rounded $Graphics $X $Y $Width $height 12 $From
  $Graphics.FillRectangle($brush, $X + 12, $Y + 12, $Width - 24, $height - 24)
  $brush.Dispose()
  $shade = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(145, 16, 16, 21))
  $Graphics.FillEllipse($shade, $X + ($Width / 2) - 25, $Y + ($height / 2) - 25, 50, 50)
  $shade.Dispose()
  Draw-Play $Graphics ($X + ($Width / 2) - 5) ($Y + ($height / 2) - 12) 22
  Fill-Rounded $Graphics ($X + $Width - 53) ($Y + $height - 29) 42 19 4 "#111116"
  Draw-Text $Graphics $Duration ($X + $Width - 47) ($Y + $height - 26) 10 "#ffffff" -Bold
  Draw-Text $Graphics $Title $X ($Y + $height + 12) 14 "#f0eeee" -Bold
  Draw-Text $Graphics $Channel $X ($Y + $height + 35) 12 "#aaa7a8"
}

function Draw-Switch($Graphics, [int]$X, [int]$Y, [bool]$Active) {
  Fill-Rounded $Graphics $X $Y 38 22 11 $(if ($Active) { "#c5221f" } else { "#c9c6c3" })
  $circleX = if ($Active) { $X + 25 } else { $X + 3 }
  $brush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
  $Graphics.FillEllipse($brush, $circleX, $Y + 3, 16, 16)
  $brush.Dispose()
}

function Draw-ControlsPanel($Graphics, [int]$X, [int]$Y) {
  Fill-Rounded $Graphics $X $Y 320 232 18 "#fbfaf9" "#e8e5e2"
  Fill-Rounded $Graphics ($X + 18) ($Y + 18) 42 42 13 "#fce8e6"
  Fill-Rounded $Graphics ($X + 27) ($Y + 31) 24 16 5 "#c5221f"
  Draw-Play $Graphics ($X + 36) ($Y + 34) 9
  Draw-Text $Graphics "YouTube controls" ($X + 74) ($Y + 26) 17 "#242324" -Bold
  Draw-Text $Graphics "Choose what to hide" ($X + 20) ($Y + 73) 12 "#777373"
  Draw-Line $Graphics ($X + 18) ($Y + 105) ($X + 302) ($Y + 105) "#efedeb"
  Draw-Text $Graphics "Shorts" ($X + 20) ($Y + 117) 14 "#242324" -Bold
  Draw-Text $Graphics "Hide Shorts across YouTube" ($X + 20) ($Y + 139) 11 "#777373"
  Draw-Switch $Graphics ($X + 264) ($Y + 124) $true
  Draw-Line $Graphics ($X + 18) ($Y + 174) ($X + 302) ($Y + 174) "#efedeb"
  Draw-Text $Graphics "Games" ($X + 20) ($Y + 185) 14 "#242324" -Bold
  Draw-Text $Graphics "Hide Playables and game shelves" ($X + 20) ($Y + 207) 11 "#777373"
  Draw-Switch $Graphics ($X + 264) ($Y + 192) $true
}

function Build-ScreenshotControls {
  $canvas = New-Canvas 1280 800 "#0f0f12"
  $g = $canvas.Graphics
  Draw-BrowserBase $g "YouTube Simple Controls"
  Draw-Text $g "A quieter YouTube," 248 134 36 "#f7f6f4" -Bold
  Draw-Text $g "on your terms." 248 179 36 "#f7f6f4" -Bold
  Draw-Text $g "Hide Shorts and game shelves with two simple switches." 250 226 15 "#b7b4b5"
  Draw-VideoCard $g 248 282 220 "#633d42" "#d47c58" "A long walk through old Kyoto" "Slow Roads" "18:42"
  Draw-VideoCard $g 488 282 220 "#29485a" "#6b8e91" "How cities make room for trees" "Field Notes" "24:10"
  Draw-VideoCard $g 728 282 220 "#76633e" "#d4b375" "The craft behind a perfect cup" "Good Objects" "12:36"
  Draw-ControlsPanel $g 858 139
  Fill-Rounded $g 876 392 270 48 12 "#24242b" "#45424a"
  $brush = [System.Drawing.SolidBrush]::new((Get-Color "#67c59a"))
  $g.FillEllipse($brush, 894, 416, 10, 10)
  $brush.Dispose()
  Draw-Text $g "Settings save automatically" 915 410 12 "#dedbdc" -Bold
  Draw-Text $g "No account. No setup. Just the controls you need." 248 530 15 "#aaa7a8"
  Save-Canvas $canvas "screenshot-01-controls.png"
}

function Build-ScreenshotShorts {
  $canvas = New-Canvas 1280 800 "#0f0f12"
  $g = $canvas.Graphics
  Draw-BrowserBase $g "A feed without Shorts"
  Draw-Text $g "Keep the videos. Hide the Shorts." 248 132 29 "#f7f6f4" -Bold
  Draw-Text $g "Shorts shelves and tabs disappear when the filter is on." 250 173 14 "#b7b4b5"
  Fill-Rounded $g 248 204 900 47 12 "#24242b"
  Draw-Text $g "Home" 269 218 13 "#ffffff" -Bold
  Fill-Rounded $g 331 213 84 29 15 "#f3eeee"
  Draw-Text $g "All" 350 219 12 "#28262a" -Bold
  Draw-Text $g "Subscriptions" 441 218 12 "#c5c2c3"
  Draw-Text $g "Music" 565 218 12 "#c5c2c3"
  Draw-Text $g "Learning" 642 218 12 "#c5c2c3"
  Draw-VideoCard $g 248 278 276 "#29485a" "#6b8e91" "A field guide to quiet mornings" "Open Window" "16:08"
  Draw-VideoCard $g 544 278 276 "#423d72" "#a077aa" "Why old maps still surprise us" "Margins" "21:32"
  Draw-VideoCard $g 840 278 276 "#633d42" "#d47c58" "Inside a small neighborhood bakery" "Everyday" "14:50"
  Draw-Line $g 248 554 1116 554
  Fill-Rounded $g 248 583 253 42 21 "#382225"
  $brush = [System.Drawing.SolidBrush]::new((Get-Color "#f06a62"))
  $g.FillEllipse($brush, 264, 599, 10, 10)
  $brush.Dispose()
  Draw-Text $g "Shorts filter is on" 283 594 12 "#f2d5d4" -Bold
  Draw-Text $g "Your regular recommendations stay visible." 248 665 16 "#f2f0f0" -Bold
  Draw-Text $g "Only Shorts sections and entry points are hidden." 248 693 13 "#aaa7a8"
  Save-Canvas $canvas "screenshot-02-shorts-hidden.png"
}

function Build-ScreenshotGames {
  $canvas = New-Canvas 1280 800 "#0f0f12"
  $g = $canvas.Graphics
  Draw-BrowserBase $g "A feed without game shelves"
  Draw-Text $g "Game shelves out of the way." 248 132 29 "#f7f6f4" -Bold
  Draw-Text $g "Hide Playables and game sections; keep the rest of the page." 250 173 14 "#b7b4b5"
  Draw-VideoCard $g 248 216 276 "#76633e" "#d4b375" "The quiet design of a pocket notebook" "Studio Shelf" "11:24"
  Draw-VideoCard $g 544 216 276 "#633d42" "#d47c58" "A home cooked meal, start to finish" "Kitchen Table" "28:02"
  Draw-VideoCard $g 840 216 276 "#29485a" "#6b8e91" "A train ride along the coast" "Window Seat" "19:47"
  Draw-VideoCard $g 248 453 276 "#423d72" "#a077aa" "How we restore a century-old chair" "Good Hands" "32:16"
  Draw-VideoCard $g 544 453 276 "#29485a" "#6b8e91" "What lives beneath a city park" "Small Worlds" "17:53"
  Draw-VideoCard $g 840 453 276 "#76633e" "#d4b375" "A practical guide to indoor herbs" "Green Room" "09:38"
  Fill-Rounded $g 248 704 253 42 21 "#382225"
  $brush = [System.Drawing.SolidBrush]::new((Get-Color "#f06a62"))
  $g.FillEllipse($brush, 264, 720, 10, 10)
  $brush.Dispose()
  Draw-Text $g "Games filter is on" 283 715 12 "#f2d5d4" -Bold
  Save-Canvas $canvas "screenshot-03-games-hidden.png"
}

function Build-PromoTile {
  $canvas = New-Canvas 440 280 "#17131a"
  $g = $canvas.Graphics
  $bounds = [System.Drawing.Rectangle]::new(0, 0, 440, 280)
  $background = [System.Drawing.Drawing2D.LinearGradientBrush]::new($bounds, (Get-Color "#2b1a22"), (Get-Color "#10141c"), 35)
  $g.FillRectangle($background, $bounds)
  $background.Dispose()
  $glow = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(36, 232, 54, 68))
  $g.FillEllipse($glow, 222, -10, 250, 250)
  $glow.Dispose()
  $pen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(24, 255, 255, 255), 1.5)
  $g.DrawArc($pen, 260, 8, 184, 255, 270, 195)
  $g.DrawArc($pen, 286, 32, 140, 207, 270, 195)
  $pen.Dispose()
  Fill-Rounded $g 293 90 112 78 24 "#c5221f"
  Draw-Play $g 332 111 38
  Fill-Rounded $g 316 186 76 25 13 "#25232b"
  Draw-Text $g "SHORTS" 331 192 9 "#c5c0c1" -Bold
  Fill-Rounded $g 365 221 48 21 11 "#25232b"
  Fill-Rounded $g 28 31 32 26 8 "#ed5750"
  Draw-Play $g 40 36 15
  Draw-Text $g "YouTube Simple" 28 78 26 "#fffaf8" -Bold
  Draw-Text $g "Controls" 28 109 26 "#fffaf8" -Bold
  Draw-Text $g "Shorts and games," 29 153 15 "#e4d9da"
  Draw-Text $g "out of sight." 29 174 15 "#e4d9da"
  Fill-Rounded $g 28 221 116 28 14 "#322127"
  Draw-Text $g "CHROME EXTENSION" 40 229 9 "#ffc0b8" -Bold
  Save-Canvas $canvas "promo-tile.png"
}

function Build-StoreIcon {
  $canvas = New-Canvas 128 128 "#21171d"
  $g = $canvas.Graphics
  Fill-Rounded $g 18 18 92 92 22 "#fbfaf9"
  Draw-Text $g "YT" 33 24 19 "#c5221f" -Bold
  Fill-Rounded $g 33 55 62 12 6 "#e8e4e3"
  Fill-Rounded $g 33 81 62 12 6 "#e8e4e3"
  Fill-Rounded $g 33 55 37 12 6 "#c5221f"
  $knob = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
  $g.FillEllipse($knob, 59, 50, 22, 22)
  $knob.Dispose()
  $knob = [System.Drawing.SolidBrush]::new((Get-Color "#c5221f"))
  $g.FillEllipse($knob, 75, 76, 22, 22)
  $knob.Dispose()
  $pen = [System.Drawing.Pen]::new((Get-Color "#c5221f"), 2)
  $g.DrawEllipse($pen, 59, 50, 22, 22)
  $pen.Dispose()
  Save-Canvas $canvas "store-icon-128.png"
  Copy-Item -LiteralPath (Join-Path $outputDir "store-icon-128.png") -Destination (Join-Path (Split-Path $outputDir -Parent) "icon128.png") -Force
}

Build-ScreenshotControls
Build-ScreenshotShorts
Build-ScreenshotGames
Build-PromoTile
Build-StoreIcon

