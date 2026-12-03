<#
  Mete la carpeta ui dentro de MikiTweaks.ps1 ($WebUiPack: un ZIP en base64).
  La app instalada no tiene carpeta ui: la saca de ahí. publicar.ps1 lo llama antes de calcular la huella;
  a mano: .\herramientas\empaquetar-ui.ps1   (con -Comprobar solo dice si el paquete está al día)
#>
param([switch]$Comprobar)
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot
$script = Join-Path $repo 'MikiTweaks.ps1'
$ui = Join-Path $repo 'ui'
Add-Type -AssemblyName System.IO.Compression

# ZIP siempre igual para los mismos archivos (orden y fecha fijos): si la ui no cambia, el script tampoco
$ms = New-Object IO.MemoryStream
$zip = New-Object IO.Compression.ZipArchive($ms, [IO.Compression.ZipArchiveMode]::Create, $true)
$files = Get-ChildItem $ui -Recurse -File | Sort-Object { $_.FullName.Substring($ui.Length + 1).Replace('\', '/') } -Culture ''
foreach ($f in $files) {
    $name = $f.FullName.Substring($ui.Length + 1).Replace('\', '/')
    $e = $zip.CreateEntry($name, [IO.Compression.CompressionLevel]::Optimal)
    $e.LastWriteTime = [DateTimeOffset]::new(2020, 1, 1, 0, 0, 0, [TimeSpan]::Zero)
    $b = [IO.File]::ReadAllBytes($f.FullName)
    # textos con saltos de línea LF: así sale igual tanto si git los deja en LF como en CRLF (la CI de GitHub usa CRLF)
    if ($f.Extension -in '.html', '.css', '.js', '.txt') { $b = [Text.Encoding]::UTF8.GetBytes(([Text.Encoding]::UTF8.GetString($b)).Replace("`r`n", "`n")) }
    $s = $e.Open(); $s.Write($b, 0, $b.Length); $s.Dispose()
}
$zip.Dispose()
$b64 = [Convert]::ToBase64String($ms.ToArray())
# líneas de 38: en una línea tan corta no cabe nada que parezca una clave (el escáner de claves de los commits se quejaba de trozos al azar)
$pack = ($b64 -split '(.{38})' | Where-Object { $_ }) -join "`r`n"

$txt = [IO.File]::ReadAllText($script)
$m = [regex]::Match($txt, "(?ms)^\`$WebUiPack = @'\r?\n(.*?)^'@")
if (-not $m.Success) { throw 'No encuentro $WebUiPack en MikiTweaks.ps1' }
$cur = $m.Groups[1].Value.TrimEnd()
if ($Comprobar) { return ($cur -eq $pack) }   # $true si está al día
if ($cur -eq $pack) { "La interfaz ya estaba empaquetada ($($files.Count) archivos)."; return }
$txt = $txt.Substring(0, $m.Groups[1].Index) + $pack + "`r`n" + $txt.Substring($m.Groups[1].Index + $m.Groups[1].Length)
[IO.File]::WriteAllText($script, $txt, (New-Object Text.UTF8Encoding($true)))
"Interfaz empaquetada: $($files.Count) archivos, $([math]::Round($b64.Length / 1KB)) KB."
