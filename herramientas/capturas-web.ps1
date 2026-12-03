# Capturas de la interfaz web (WebView2) de Miki Tweaks, sin admin y sin tocar el sistema.
# Uso (desde la raíz del repo):
#   powershell -STA -File .\herramientas\capturas-web.ps1 -Out <carpeta> [-Lang es|en] [-Steps 'wait:1500;shot:bienvenida;facts;wait:2500;shot:inicio']
# Pasos: wait:<ms> · shot:<nombre> · facts (carga herramientas\facts.xml como si acabara el escaneo) · goto:<sección> · js:<código> · size:<ancho>x<alto>
param([string]$Out, [ValidateSet('es', 'en')][string]$Lang = 'es', [switch]$Qa, [string]$Steps = 'wait:1800;shot:bienvenida;facts;wait:2600;shot:inicio;goto:Windows;wait:1600;shot:windows')
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot
$facts = Join-Path $PSScriptRoot 'facts.xml'
if (-not (Test-Path $facts)) { throw 'Falta herramientas\facts.xml: créalo una vez con herramientas\capturas.ps1' }

# Carpeta de datos aislada (solo el perfil, el idioma y el modo)
$iso = Join-Path $env:TEMP "mt-capturas-web-$Lang"; Remove-Item $iso -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force (Join-Path $iso 'MikiTweaks') | Out-Null
@{ lang = $Lang; restorePoint = $false; perfil = @{ uses = @('competitivo'); priority = 'rendimiento'; battery = 'enchufado'; type = 'portatil' } } | ConvertTo-Json -Depth 4 |
    Set-Content (Join-Path $iso 'MikiTweaks\ajustes.json') -Encoding UTF8
@{ current = 'juego' } | ConvertTo-Json | Set-Content (Join-Path $iso 'MikiTweaks\modo.json') -Encoding UTF8
$env:LOCALAPPDATA = $iso
$env:COMPUTERNAME = 'MI-PC'
$env:FT_TEST = '1'; $env:MT_WEB = '1'; $env:MT_REPO = $repo
$env:MT_CAP_FACTS = $facts; $env:MT_CAP_STEPS = $Steps

$code = [IO.File]::ReadAllText((Join-Path $repo 'MikiTweaks.ps1'))
$code = $code.Replace('if (-not $Check -and -not ([Security.Principal.WindowsPrincipal]$me).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {', 'if ($false) {')
$code = $code.Replace("(Join-Path ([Environment]::GetFolderPath('Desktop')) 'Miki Tweaks - errores.txt')", "(Join-Path `$DataDir 'errores-escritorio.txt')")
$tmp = Join-Path $iso 'app.ps1'; [IO.File]::WriteAllText($tmp, $code, (New-Object Text.UTF8Encoding($true)))
. $tmp
if ($Qa) {
    # Ajuste falso recomendado y sin aplicar: solo escribe en HKCU\Software\MikiTweaks-QA (para probar aplicar y deshacer)
    $script:QaOrigCatalog = ${function:Build-Catalog}
    function Build-Catalog($f) {
        & $script:QaOrigCatalog $f
        New-RegTweak @{ Id = 'qa_prueba'; Category = 'Windows'; Name = 'Ajuste de prueba (QA)'; Desc = 'Escribe un valor en HKCU\Software\MikiTweaks-QA.'; Why = 'Solo para probar la interfaz.'; Impact = 'Alto' } @(RegV 'HKCU:\Software\MikiTweaks-QA' 'Prueba' 1)
    }
}
Start-WebUI -CapDir $Out
if ($Qa) { Write-Output "Clave QA tras la prueba: $(try { (Get-ItemProperty 'HKCU:\Software\MikiTweaks-QA' -ErrorAction Stop).Prueba } catch { 'no existe' })"; Remove-Item 'HKCU:\Software\MikiTweaks-QA' -Recurse -Force -ErrorAction SilentlyContinue }
$err = Join-Path $iso 'MikiTweaks\errores.log'
if (Test-Path $err) { Write-Output '--- errores.log ---'; Get-Content $err -Encoding UTF8 | Select-Object -Last 40 }
[Environment]::Exit(0)
