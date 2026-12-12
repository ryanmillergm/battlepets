param(
    [string]$Level2Sheet = '',
    [string]$Level3Sheet = '',
    [string]$Level4Sheet = '',
    [string]$Level5Sheet = ''
)

Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies 'System.Drawing' -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;

public static class SpriteBackgroundCleaner {
    private static bool IsBackdrop(Color c) {
        int max = Math.Max(c.R, Math.Max(c.G, c.B));
        int min = Math.Min(c.R, Math.Min(c.G, c.B));
        return c.R > 100 && c.G > 100 && c.B > 100 && max - min < 40;
    }

    public static void Clean(string path) {
        string temp = path + ".clean.png";
        using (Bitmap bitmap = new Bitmap(path)) {
            int width = bitmap.Width, height = bitmap.Height;
            // Image generation can return a genuinely transparent sheet whose
            // invisible pixels still carry light RGB values. Flood-filling those
            // pixels can leak into Jack's white fur, so transparent sheets need
            // no backdrop cleanup at all.
            for (int y = 0; y < height; y++) {
                for (int x = 0; x < width; x++) {
                    if (bitmap.GetPixel(x, y).A < 250) {
                        return;
                    }
                }
            }
            bool[] visited = new bool[width * height];
            Queue<int> queue = new Queue<int>();
            Action<int,int> seed = (x,y) => {
                int index = y * width + x;
                if (!visited[index] && IsBackdrop(bitmap.GetPixel(x,y))) {
                    visited[index] = true;
                    queue.Enqueue(index);
                }
            };
            for (int x = 0; x < width; x++) { seed(x, 0); seed(x, height - 1); }
            for (int y = 0; y < height; y++) { seed(0, y); seed(width - 1, y); }
            while (queue.Count > 0) {
                int index = queue.Dequeue();
                int x = index % width, y = index / width;
                bitmap.SetPixel(x, y, Color.Transparent);
                if (x > 0) seed(x - 1, y);
                if (x + 1 < width) seed(x + 1, y);
                if (y > 0) seed(x, y - 1);
                if (y + 1 < height) seed(x, y + 1);
            }
            bitmap.Save(temp, ImageFormat.Png);
        }
        File.Copy(temp, path, true);
        File.Delete(temp);
    }
}
'@

function Install-Sheet {
    param(
        [string]$SourcePath,
        [string]$SpriteName,
        [string]$LayerId,
        [string[]]$FrameIds
    )

    $spriteDir = Join-Path $PSScriptRoot "..\sprites\$SpriteName"
    $savedSheet = Join-Path $spriteDir "$SpriteName-source-sheet.png"
    Copy-Item -LiteralPath $SourcePath -Destination $savedSheet -Force
    [SpriteBackgroundCleaner]::Clean($savedSheet)

    $source = [System.Drawing.Bitmap]::FromFile($savedSheet)
    try {
        $frameCount = $FrameIds.Count
        $cellWidth = [math]::Floor($source.Width / $frameCount)
        $minX = $cellWidth
        $minY = $source.Height
        $maxX = -1
        $maxY = -1

        for ($frame = 0; $frame -lt $frameCount; $frame++) {
            $offsetX = $frame * $cellWidth
            for ($y = 0; $y -lt $source.Height; $y++) {
                for ($x = 0; $x -lt $cellWidth; $x++) {
                    if ($source.GetPixel($offsetX + $x, $y).A -gt 8) {
                        if ($x -lt $minX) { $minX = $x }
                        if ($x -gt $maxX) { $maxX = $x }
                        if ($y -lt $minY) { $minY = $y }
                        if ($y -gt $maxY) { $maxY = $y }
                    }
                }
            }
        }

        $minX = [math]::Max(0, $minX - 4)
        $minY = [math]::Max(0, $minY - 4)
        $maxX = [math]::Min($cellWidth - 1, $maxX + 4)
        $maxY = [math]::Min($source.Height - 1, $maxY + 4)
        $cropWidth = $maxX - $minX + 1
        $cropHeight = $maxY - $minY + 1
        $scale = [math]::Min(448.0 / $cropWidth, 480.0 / $cropHeight)
        $drawWidth = [math]::Round($cropWidth * $scale)
        $drawHeight = [math]::Round($cropHeight * $scale)
        $drawX = [math]::Floor((512 - $drawWidth) / 2)
        $drawY = [math]::Floor((512 - $drawHeight) / 2)

        for ($frame = 0; $frame -lt $frameCount; $frame++) {
            $canvas = New-Object System.Drawing.Bitmap 512, 512, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
            try {
                $graphics = [System.Drawing.Graphics]::FromImage($canvas)
                try {
                    $graphics.Clear([System.Drawing.Color]::Transparent)
                    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
                    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
                    $sourceRect = New-Object System.Drawing.Rectangle (($frame * $cellWidth) + $minX), $minY, $cropWidth, $cropHeight
                    $destRect = New-Object System.Drawing.Rectangle $drawX, $drawY, $drawWidth, $drawHeight
                    $graphics.DrawImage($source, $destRect, $sourceRect, [System.Drawing.GraphicsUnit]::Pixel)
                } finally {
                    $graphics.Dispose()
                }

                $frameId = $FrameIds[$frame]
                $rootPath = Join-Path $spriteDir "$frameId.png"
                $layerDir = Join-Path $spriteDir "layers\$frameId"
                New-Item -ItemType Directory -Path $layerDir -Force | Out-Null
                $layerPath = Join-Path $layerDir "$LayerId.png"
                $canvas.Save($rootPath, [System.Drawing.Imaging.ImageFormat]::Png)
                $canvas.Save($layerPath, [System.Drawing.Imaging.ImageFormat]::Png)
            } finally {
                $canvas.Dispose()
            }
        }
    } finally {
        $source.Dispose()
    }
}

if ($Level2Sheet -ne '') { Install-Sheet $Level2Sheet 'LuckyJackLevel2' '76fba232-e3d3-4f6e-af72-2a9857415018' @(
    '52f24eb8-12ab-40d5-84d5-2fa012ef5512', '7d8f59ba-8d3f-45f3-ae96-dfb266f2bd98',
    '83d65c9d-bc50-47a3-8c0e-8c0de5ea3a66', '3319db7c-c32d-4d24-98f2-823e3d503ea8',
    '5b683d05-15c8-493e-94d8-2a90c9aac548', 'f344fae6-5e78-45a4-b21e-ac679fb68c4b'
) }
if ($Level3Sheet -ne '') { Install-Sheet $Level3Sheet 'LuckyJackLevel3' 'c0bf3f28-0ad7-440f-b27d-6b9eb37e25e9' @(
    '53ed08c1-93ad-48d1-94c7-28242397ffb6', '41c8dc94-cb5e-496e-a7b1-9842c5cd2f62',
    'ac689f1d-39aa-463c-ae2c-74027fe67dcd', 'f2ea88d7-1dd5-434f-876a-6e89717581d6',
    '25ebc8e5-f112-4be8-800d-fb118ac04656', '0b40cef2-f45d-4695-ad74-619af5256f12'
) }
if ($Level4Sheet -ne '') { Install-Sheet $Level4Sheet 'LuckyJackLevel4' '50d84a00-b52c-4827-8c63-b43cfeb75a0a' @(
    '6fd9d536-f81d-4a45-a307-f4732f64b783', 'a24189c8-8626-42c5-928b-ca6e4173cac5',
    '7dd2dca1-12a1-445d-9b37-11743d1a2e91', '9af602aa-a27b-4518-a67d-0c173817b075',
    '2e3d104a-27d3-43e4-bb87-8d148005ee7b', 'ab4f213d-5197-4a70-9bd2-f4992659c046'
) }
if ($Level5Sheet -ne '') { Install-Sheet $Level5Sheet 'LuckyJackLevel5' '05539e63-8152-46d1-831e-17c10e90fead' @(
    '04e8c0ea-0348-45d3-a27a-2da8134daaef', '161408f7-6237-49f7-a386-300d2b6e7644',
    '927ccbae-1f8b-4a50-82f5-244177daee01', '936741c8-8760-49cb-af6a-c401f0cb020c',
    '245f7bc8-5e07-4a6a-b0f6-9ece0ca7f3c0', 'a6e78396-7dcb-47ad-a970-c3267b414db5',
    '10ad913c-7ebc-49c5-b924-2a43d8aee83c', '3bd3129b-6efe-418a-ae9f-2bce8025eaec'
) }
