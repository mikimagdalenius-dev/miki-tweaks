# Capturas de la interfaz web (WebView2) de Miki Tweaks, sin admin y sin tocar el sistema.
# Uso (desde la raíz del repo):
#   powershell -STA -File .\herramientas\capturas-web.ps1 -Out <carpeta> [-Lang es|en] [-Steps 'wait:1500;shot:bienvenida;facts;wait:2500;shot:inicio']
# Pasos: wait:<ms> · shot:<nombre> · facts (carga herramientas\facts.xml como si acabara el escaneo) · goto:<sección> · js:<código> · size:<ancho>x<alto>
param([string]$Out, [ValidateSet('es', 'en')][string]$Lang = 'es', [switch]$Qa, [switch]$Bench, [switch]$Empaquetada, [string]$Steps = 'wait:1800;shot:bienvenida;facts;wait:2600;shot:inicio;goto:Windows;wait:1600;shot:windows')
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
if ($Bench) {
    # Dos mediciones inventadas (solo para ver la página del Benchmark en las capturas)
    $rnd = New-Object Random 7
    $mk = { param($id, $date, $label, $fps, $low)
        $ft = 1000 / $fps
        [ordered]@{ Id = $id; Date = $date; Game = 'fortnite'; GameName = 'Fortnite'; Label = $label; Mode = 'juego'; Applied = 60; AvgFps = $fps; Low1 = $low; Low01 = [math]::Round($low * 0.8)
            InputLat = 18.4; Latency = 12.1; StutPerMin = 1.2; Sd = 0.9; Frames = $fps * 60; Seconds = 60; AvgFt = $ft; P99Ft = 1000 / $low; GpuBound = 72; PresentMode = 'Hardware: Independent Flip'
            Graph = @(1..120 | ForEach-Object { [math]::Round($ft + $rnd.NextDouble() * 0.8 + $(if ($_ % 37 -eq 0) { 4 } else { 0 }), 2) }) } }
    ConvertTo-Json -Depth 5 -InputObject @((& $mk 'a1' '2026-12-01 20:10' 'Antes de los ajustes' 212 148), (& $mk 'a2' '2026-12-02 21:30' 'Después de los ajustes' 236 171)) |
        Set-Content (Join-Path $iso 'MikiTweaks\benchmarks.json') -Encoding UTF8
}
$env:LOCALAPPDATA = $iso
$env:COMPUTERNAME = 'MI-PC'
$env:FT_TEST = '1'
if (-not $Empaquetada) { $env:MT_REPO = $repo }   # -Empaquetada: como la app instalada (ui sacada del script y DLL de lib o de NuGet)
$env:MT_CAP_FACTS = $facts; $env:MT_CAP_STEPS = $Steps

$code = [IO.File]::ReadAllText((Join-Path $repo 'MikiTweaks.ps1'))
$code = $code.Replace('if (-not $Check -and -not ([Security.Principal.WindowsPrincipal]$me).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {', 'if ($false) {')
$code = $code.Replace("(Join-Path ([Environment]::GetFolderPath('Desktop')) 'Miki Tweaks - errores.txt')", "(Join-Path `$DataDir 'errores-escritorio.txt')")
$tmp = Join-Path $iso 'app.ps1'; [IO.File]::WriteAllText($tmp, $code, (New-Object Text.UTF8Encoding($true)))
. $tmp
# Las pruebas no cambian de verdad el modo, el plan de energía ni las tareas programadas: solo lo anotan en la carpeta aislada
function Invoke-Mode($id) { $st = Get-ModeState; $st.current = $id; Save-ModeState $st; Write-ModeLog "(prueba) modo $id" }
function Set-AutoMode($on) { Write-ModeLog "(prueba) cambio automático: $on" }
function Set-GameWatch($on) { Write-ModeLog "(prueba) Modo Juego automático: $on" }
if ($Lang -eq 'en') {
    # Apunta los textos que se quedan sin traducir (MikiTweaks\sin-traducir.txt)
    function Tr([string]$s) { $r = if ('MtI18n' -as [type]) { [MtI18n]::T($s) } else { $s }; if ($r -ceq $s -and $s -match '[a-záéíóúñ]{3}') { Add-Content (Join-Path $DataDir 'sin-traducir.txt') $s -Encoding UTF8 }; $r }
}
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
