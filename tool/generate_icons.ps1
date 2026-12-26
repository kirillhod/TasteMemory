# Generates Android launcher icons from assets/branding/logo.png.
#
# The source logo is a full-bleed square (brand green background #006D4E with an
# off-white bookmark). This script writes:
#   * legacy launcher icons (mipmap-*/ic_launcher.png, 48dp);
#   * legacy round icons (mipmap-*/ic_launcher_round.png, 48dp circle);
#   * adaptive-icon foregrounds (mipmap-*/ic_launcher_foreground.png, 108dp,
#     transparent background, content scaled into the 66dp safe zone);
#   * the adaptive-icon XML (mipmap-anydpi-v26/ic_launcher{,_round}.xml) and
#     values/colors.xml with the background color.
#
# Run from the repo root:  powershell -ExecutionPolicy Bypass -File tool\generate_icons.ps1

param(
    [string]$Source = (Join-Path $PSScriptRoot '..\assets\branding\logo.png'),
    [string]$ResDir = (Join-Path $PSScriptRoot '..\android\app\src\main\res')
)

$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Drawing

$code = @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class IconGen
{
    // Brand colors from logo.svg.
    static readonly Color Bg = Color.FromArgb(0, 109, 78);
    static readonly Color Fg = Color.FromArgb(240, 240, 236);

    public static Bitmap Load(string path)
    {
        using (Bitmap raw = new Bitmap(path))
        {
            // The owner's PNG carries 144 DPI metadata; normalise to 96 DPI and
            // draw into an explicit pixel rectangle so GDI+ never rescales it.
            Bitmap bmp = new Bitmap(raw.Width, raw.Height, PixelFormat.Format32bppArgb);
            bmp.SetResolution(96, 96);
            using (Graphics g = Graphics.FromImage(bmp))
            {
                g.PageUnit = GraphicsUnit.Pixel;
                g.CompositingMode = CompositingMode.SourceCopy;
                g.DrawImage(raw, new Rectangle(0, 0, raw.Width, raw.Height));
            }
            return bmp;
        }
    }

    // Turns the green background (and the green cutlery "holes") transparent,
    // keeping the off-white bookmark with an antialiased alpha edge.
    public static Bitmap KeyOutBackground(Bitmap src)
    {
        int w = src.Width, h = src.Height;
        Bitmap dst = new Bitmap(w, h, PixelFormat.Format32bppArgb);
        BitmapData sd = src.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
        BitmapData dd = dst.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
        try
        {
            int bytes = w * 4;
            byte[] row = new byte[bytes];
            byte[] outRow = new byte[bytes];
            double dr = Fg.R - Bg.R, dg = Fg.G - Bg.G, db = Fg.B - Bg.B;
            double len2 = dr * dr + dg * dg + db * db;
            for (int y = 0; y < h; y++)
            {
                Marshal.Copy(IntPtr.Add(sd.Scan0, y * sd.Stride), row, 0, bytes);
                for (int x = 0; x < w; x++)
                {
                    int i = x * 4;
                    // BGRA order in memory.
                    double p0 = row[i], p1 = row[i + 1], p2 = row[i + 2];
                    double a = row[i + 3] / 255.0;
                    double t = ((p2 - Bg.R) * dr + (p1 - Bg.G) * dg + (p0 - Bg.B) * db) / len2;
                    if (t < 0) t = 0;
                    if (t > 1) t = 1;
                    outRow[i] = (byte)Fg.B;
                    outRow[i + 1] = (byte)Fg.G;
                    outRow[i + 2] = (byte)Fg.R;
                    outRow[i + 3] = (byte)Math.Round(t * a * 255.0);
                }
                Marshal.Copy(outRow, 0, IntPtr.Add(dd.Scan0, y * dd.Stride), bytes);
            }
        }
        finally
        {
            src.UnlockBits(sd);
            dst.UnlockBits(dd);
        }
        return dst;
    }

    // Resizes the full-bleed logo to a square icon.
    public static Bitmap Resize(Bitmap src, int size)
    {
        Bitmap dst = new Bitmap(size, size, PixelFormat.Format32bppArgb);
        using (Graphics g = Graphics.FromImage(dst))
        {
            Setup(g);
            g.DrawImage(src, new Rectangle(0, 0, size, size));
        }
        return dst;
    }

    // Circular crop of the resized logo (legacy round icon).
    public static Bitmap Circle(Bitmap src, int size)
    {
        Bitmap dst = new Bitmap(size, size, PixelFormat.Format32bppArgb);
        using (Graphics g = Graphics.FromImage(dst))
        {
            Setup(g);
            using (GraphicsPath path = new GraphicsPath())
            {
                path.AddEllipse(0, 0, size, size);
                g.SetClip(path);
                g.DrawImage(src, new Rectangle(0, 0, size, size));
            }
        }
        return dst;
    }

    // Places the keyed bookmark centered on a transparent canvas, scaled so the
    // bookmark fits the adaptive-icon safe zone (content height = size / 2).
    public static Bitmap Foreground(Bitmap keyed, int size, double contentFraction)
    {
        Bitmap dst = new Bitmap(size, size, PixelFormat.Format32bppArgb);
        using (Graphics g = Graphics.FromImage(dst))
        {
            Setup(g);
            float d = (float)(size * contentFraction);
            float o = (size - d) / 2f;
            g.DrawImage(keyed, new RectangleF(o, o, d, d));
        }
        return dst;
    }

    static void Setup(Graphics g)
    {
        g.PageUnit = GraphicsUnit.Pixel;
        g.Clear(Color.Transparent);
        g.CompositingMode = CompositingMode.SourceOver;
        g.CompositingQuality = CompositingQuality.HighQuality;
        g.InterpolationMode = InterpolationMode.HighQualityBicubic;
        g.PixelOffsetMode = PixelOffsetMode.HighQuality;
        g.SmoothingMode = SmoothingMode.HighQuality;
    }
}
'@

Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing

$logo = [IconGen]::Load((Resolve-Path $Source).Path)
$keyed = [IconGen]::KeyOutBackground($logo)

# Adaptive foreground: 0.69 keeps the bookmark corners inside the 66dp safe zone.
$contentFraction = 0.69

$densities = @(
    @{ Name = 'mdpi';    Scale = 1.0 },
    @{ Name = 'hdpi';    Scale = 1.5 },
    @{ Name = 'xhdpi';   Scale = 2.0 },
    @{ Name = 'xxhdpi';  Scale = 3.0 },
    @{ Name = 'xxxhdpi'; Scale = 4.0 }
)

foreach ($d in $densities) {
    $dir = Join-Path $ResDir ("mipmap-" + $d.Name)
    New-Item -ItemType Directory -Force -Path $dir | Out-Null

    $legacy = [IconGen]::Resize($logo, [int][Math]::Round(48 * $d.Scale))
    $legacy.Save((Join-Path $dir 'ic_launcher.png'), [System.Drawing.Imaging.ImageFormat]::Png)
    $legacy.Dispose()

    $round = [IconGen]::Circle($logo, [int][Math]::Round(48 * $d.Scale))
    $round.Save((Join-Path $dir 'ic_launcher_round.png'), [System.Drawing.Imaging.ImageFormat]::Png)
    $round.Dispose()

    $fg = [IconGen]::Foreground($keyed, [int][Math]::Round(108 * $d.Scale), $contentFraction)
    $fg.Save((Join-Path $dir 'ic_launcher_foreground.png'), [System.Drawing.Imaging.ImageFormat]::Png)
    $fg.Dispose()
}

$keyed.Dispose()
$logo.Dispose()

$adaptiveXml = @'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
'@

$anydpi = Join-Path $ResDir 'mipmap-anydpi-v26'
New-Item -ItemType Directory -Force -Path $anydpi | Out-Null
Set-Content -Path (Join-Path $anydpi 'ic_launcher.xml') -Value $adaptiveXml -Encoding UTF8
Set-Content -Path (Join-Path $anydpi 'ic_launcher_round.xml') -Value $adaptiveXml -Encoding UTF8

$values = Join-Path $ResDir 'values'
New-Item -ItemType Directory -Force -Path $values | Out-Null
$colorsPath = Join-Path $values 'colors.xml'
if (-not (Test-Path $colorsPath)) {
    $colorsXml = @'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#006D4E</color>
</resources>
'@
    Set-Content -Path $colorsPath -Value $colorsXml -Encoding UTF8
}

Write-Host "Launcher icons generated in $ResDir"
