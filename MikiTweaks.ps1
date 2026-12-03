<#
  Miki Tweaks · (v7.7)
  Fortnite, VALORANT, League of Legends, CS2, Apex, Rainbow Six Siege, Overwatch 2, Rocket League, Marvel Rivals, Dota 2, PUBG
  1) Escanea el PC  2) Propone solo los ajustes que tienen sentido en ese equipo  3) Aplica / revierte con copia de seguridad
  Nunca toca: Medal, Riot Vanguard. Los planes de energía no se modifican (los Modos solo eligen cuál está activo).
#>
param([string]$Mode, [switch]$Auto, [switch]$Check, [switch]$Watch, [switch]$Tray, [switch]$Web)   # -Web: lo usaban las pruebas de la 10.x; ya no hace nada

# ======================= Elevación =======================
$me = [Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $Check -and -not ([Security.Principal.WindowsPrincipal]$me).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    $extra = ''; if ($Mode) { $extra += " -Mode $Mode" }; if ($Auto) { $extra += ' -Auto' }; if ($Watch) { $extra += ' -Watch' }; if ($Tray) { $extra += ' -Tray' }
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File `"$PSCommandPath`"$extra"
    exit
}

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Drawing
$ErrorActionPreference = 'Stop'
$Inv = [Globalization.CultureInfo]::InvariantCulture

# ======================= Rutas =======================
$DataDir     = Join-Path $env:LOCALAPPDATA 'MikiTweaks'
$OldDataDirs = @((Join-Path $env:LOCALAPPDATA 'CompetitiveTweaks'), (Join-Path $env:LOCALAPPDATA 'FortniteTweaks'))
if (-not (Test-Path $DataDir)) { $od = $OldDataDirs | Where-Object { Test-Path $_ } | Select-Object -First 1; if ($od) { Copy-Item $od $DataDir -Recurse; Remove-Item (Join-Path $DataDir 'app'), (Join-Path $DataDir 'logo.png'), (Join-Path $DataDir 'logo.ico') -Recurse -Force -ErrorAction SilentlyContinue } }
$FsoKey      = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers'
$AppDir      = Join-Path $DataDir 'app'
$AppPath     = Join-Path $AppDir 'MikiTweaks.ps1'

# ======================= Juegos soportados =======================
$GameDefs = @(
    @{ Id = 'fortnite'; Name = 'Fortnite'; Abbr = 'FN'; Color = '#7C3AED'; Api = 'dx12'; Exes = @('FortniteClient-Win64-Shipping.exe')
       Epic = 'Fortnite'; EpicRel = @('FortniteGame\Binaries\Win64\FortniteClient-Win64-Shipping.exe'); Riot = $null; RiotRel = @()
       Rel = @('Fortnite\FortniteGame\Binaries\Win64\FortniteClient-Win64-Shipping.exe')
       Tips = @('Modo de renderizado: Rendimiento', 'NVIDIA Reflex: Activado + Aumento', 'Si vas sobrado de FPS, resolución 3D al 100 %; bájala solo si no llegas a los Hz del monitor') },
    @{ Id = 'valorant'; Name = 'VALORANT'; Abbr = 'VAL'; Color = '#E8404D'; Api = 'dx11'; Exes = @('VALORANT-Win64-Shipping.exe')
       Epic = $null; EpicRel = @(); Riot = 'valorant.live'; RiotRel = @('ShooterGame\Binaries\Win64\VALORANT-Win64-Shipping.exe')
       Rel = @('VALORANT\live\ShooterGame\Binaries\Win64\VALORANT-Win64-Shipping.exe')
       Tips = @('NVIDIA Reflex: Activado + Aumento', 'Modo de pantalla: Pantalla completa', 'Sincronización vertical desactivada') },
    @{ Id = 'lol'; Name = 'League of Legends'; Abbr = 'LoL'; Color = '#B8862B'; Api = 'dx11'; Exes = @('League of Legends.exe')
       Epic = $null; EpicRel = @(); Riot = 'league_of_legends.live'; RiotRel = @('Game\League of Legends.exe')
       Rel = @('League of Legends\Game\League of Legends.exe')
       Tips = @('Modo de ventana: Pantalla completa', 'Sincronización vertical desactivada', 'Limitar FPS a un valor fijo alto (por ejemplo 240) para que los frametimes sean estables') },
    @{ Id = 'cs2'; Name = 'Counter-Strike 2'; Abbr = 'CS2'; Color = '#D97706'; Api = 'dx11'; Exes = @('cs2.exe')
       Epic = $null; EpicRel = @(); Riot = $null; RiotRel = @()
       Rel = @('Counter-Strike Global Offensive\game\bin\win64\cs2.exe')
       Tips = @('NVIDIA Reflex: Activado + Aumento', 'Modo de pantalla: Pantalla completa', 'Sincronización vertical desactivada') },
    @{ Id = 'apex'; Name = 'Apex Legends'; Abbr = 'APX'; Color = '#C2272D'; Api = 'dx11'; Exes = @('r5apex.exe', 'r5apex_dx12.exe')
       Epic = $null; EpicRel = @(); Riot = $null; RiotRel = @()
       Rel = @('Apex Legends\r5apex.exe', 'Apex Legends\r5apex_dx12.exe', 'Apex\r5apex.exe', 'Apex\r5apex_dx12.exe')
       Tips = @('NVIDIA Reflex: Activado + Aumento', 'Modo de pantalla: Pantalla completa', 'Sincronización vertical desactivada') },
    @{ Id = 'r6'; Name = 'Rainbow Six Siege'; Abbr = 'R6'; Color = '#0EA5E9'; Api = 'dx11'; Exes = @('RainbowSix.exe', 'RainbowSix_Vulkan.exe')
       Epic = $null; EpicRel = @(); Riot = $null; RiotRel = @()
       Rel = @("Tom Clancy's Rainbow Six Siege\RainbowSix.exe", "Tom Clancy's Rainbow Six Siege\RainbowSix_Vulkan.exe", "Tom Clancy's Rainbow Six Siege X\RainbowSix.exe")
       Tips = @('NVIDIA Reflex: Activado + Aumento', 'Modo de pantalla: Pantalla completa', 'Sincronización vertical desactivada') },
    @{ Id = 'ow'; Name = 'Overwatch 2'; Abbr = 'OW'; Color = '#EA7A1E'; Api = 'dx11'; Exes = @('Overwatch.exe')
       Epic = $null; EpicRel = @(); Riot = $null; RiotRel = @()
       Rel = @('Overwatch\_retail_\Overwatch.exe')
       Tips = @('NVIDIA Reflex: Activado + Aumento', 'Reducir búfer: Activado', 'Modo de pantalla: Pantalla completa') },
    @{ Id = 'rl'; Name = 'Rocket League'; Abbr = 'RL'; Color = '#2563EB'; Api = 'dx11'; Exes = @('RocketLeague.exe')
       Epic = 'Rocket League'; EpicRel = @('Binaries\Win64\RocketLeague.exe'); Riot = $null; RiotRel = @()
       Rel = @('rocketleague\Binaries\Win64\RocketLeague.exe')
       Tips = @('Modo de pantalla: Pantalla completa', 'Sincronización vertical desactivada', 'One Frame Thread Lag: activado') },
    @{ Id = 'rivals'; Name = 'Marvel Rivals'; Abbr = 'MR'; Color = '#BE123C'; Api = 'dx12'; Exes = @('Marvel-Win64-Shipping.exe')
       Epic = 'Marvel Rivals'; EpicRel = @('MarvelGame\Marvel\Binaries\Win64\Marvel-Win64-Shipping.exe'); Riot = $null; RiotRel = @()
       Rel = @('MarvelRivals\MarvelGame\Marvel\Binaries\Win64\Marvel-Win64-Shipping.exe')
       Tips = @('NVIDIA Reflex: Activado + Aumento', 'Modo de pantalla: Pantalla completa', 'Sincronización vertical desactivada') },
    @{ Id = 'dota'; Name = 'Dota 2'; Abbr = 'D2'; Color = '#9F1D1D'; Api = 'dx11'; Exes = @('dota2.exe')
       Epic = $null; EpicRel = @(); Riot = $null; RiotRel = @()
       Rel = @('dota 2 beta\game\bin\win64\dota2.exe')
       Tips = @('Modo de pantalla: Pantalla completa', 'Sincronización vertical desactivada') },
    @{ Id = 'pubg'; Name = 'PUBG'; Abbr = 'PG'; Color = '#CA8A04'; Api = 'dx11'; Exes = @('TslGame.exe')
       Epic = $null; EpicRel = @(); Riot = $null; RiotRel = @()
       Rel = @('PUBG\TslGame\Binaries\Win64\TslGame.exe')
       Tips = @('NVIDIA Reflex: Activado + Aumento', 'Modo de pantalla: Pantalla completa', 'Sincronización vertical desactivada') }
)
# Juegos extra: añade los tuyos en juegos.json (junto a la app o en la carpeta de datos), sin tocar el código
foreach ($gf in @($(if ($PSScriptRoot) { Join-Path $PSScriptRoot 'juegos.json' }), (Join-Path $DataDir 'juegos.json'))) {
    if (-not $gf -or -not (Test-Path $gf)) { continue }
    try {
        foreach ($g in @(Get-Content $gf -Raw -Encoding UTF8 | ConvertFrom-Json)) {
            $h = @{}; foreach ($p in $g.PSObject.Properties) { $h[$p.Name] = $p.Value }
            foreach ($k in 'Exes', 'Rel', 'EpicRel', 'RiotRel', 'Tips') { $h[$k] = @($h[$k] | Where-Object { $_ }) }
            if (-not $h.Abbr) { $h.Abbr = "$($h.Name)".Substring(0, [math]::Min(3, "$($h.Name)".Length)).ToUpper() }
            if ("$($h.Color)" -notmatch '^#[0-9A-Fa-f]{6}$') { $h.Color = '#475569' }; if (-not $h.Api) { $h.Api = 'dx11' }   # el color se usa con transparencia (#AARRGGBB)
            if ($h.Id -and $h.Name -and $h.Exes.Count -and -not ($GameDefs | Where-Object { $_.Id -eq $h.Id })) { $GameDefs += $h }
        }
    } catch {}
}
$GameDefById = @{}; foreach ($g in $GameDefs) { $GameDefById[$g.Id] = $g }
$BackupFile  = Join-Path $DataDir 'backup.json'
$LogFile     = Join-Path $DataDir 'tweaks.log'
New-Item -ItemType Directory -Force -Path $DataDir | Out-Null
$FnIni       = Join-Path $env:LOCALAPPDATA 'FortniteGame\Saved\Config\WindowsClient\GameUserSettings.ini'
$GameBarKey  = 'HKCU:\Software\Microsoft\GameBar'
$GmTask      = 'MikiTweaks - Modo Juego'
$ApprovedRun = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'

# ======================= Backup =======================
$script:Backup = @{}
if (Test-Path $BackupFile) {
    try {
        $o = Get-Content $BackupFile -Raw -Encoding UTF8 | ConvertFrom-Json
        foreach ($p in $o.PSObject.Properties) { $script:Backup[$p.Name] = $p.Value }
    } catch {}
}
function Save-BackupFile { ($script:Backup | ConvertTo-Json -Depth 6) | Set-Content -Path $BackupFile -Encoding UTF8 }
function Backup-Item($key, $value) { if (-not $script:Backup.ContainsKey($key)) { $script:Backup[$key] = $value; Save-BackupFile } }
function Get-BackupItem($key) { if ($script:Backup.ContainsKey($key)) { return $script:Backup[$key] } return $null }
function Clear-BackupItem($key) { if ($script:Backup.ContainsKey($key)) { $script:Backup.Remove($key); Save-BackupFile } }
function Test-HasBackup($id) { foreach ($k in @($script:Backup.Keys)) { if ($k -eq $id -or $k -like "$id#*") { return $true } }; return $false }

# ======================= Ajustes de la app =======================
$AppVersion   = '11.0.2'

# ======================= Protección contra errores =======================
# Si algo falla en un PC concreto, la app no se cierra: guarda el detalle y sigue con lo demás.
$script:SafeErrors = New-Object System.Collections.Generic.List[string]
function Write-CrashLog($err, $where) {
    try {
        # Se busca en toda la cadena de excepciones la capa de PowerShell, que es la que sabe la línea y la instrucción
        $rec = $null; $ex = $null
        if ($err -is [Management.Automation.ErrorRecord]) { $rec = $err; $ex = $err.Exception } elseif ($err -is [Exception]) { $ex = $err }
        $chain = @(); $e = $ex
        while ($e) { $chain += $e; if (-not $rec -and $e -is [Management.Automation.IContainsErrorRecord] -and $e.ErrorRecord -and $e.ErrorRecord.InvocationInfo) { $rec = $e.ErrorRecord }; $e = $e.InnerException }
        $inner = if ($chain.Count) { $chain[-1] } else { $null }
        $msg = if ($inner) { "$($inner.Message)" } else { "$err" }
        if ($rec) {
            $msg += "`r`nInstrucción: $("$($rec.InvocationInfo.Line)".Trim())"
            $msg += "`r`nLínea $($rec.InvocationInfo.ScriptLineNumber), columna $($rec.InvocationInfo.OffsetInLine)"
            if ($rec.ScriptStackTrace) { $msg += "`r`n$($rec.ScriptStackTrace)" }
        } elseif ($inner) { $msg += "`r`n$($inner.StackTrace)" }
        $os = try { (Get-CimInstance Win32_OperatingSystem -ErrorAction Stop).Caption } catch { 'Windows' }
        $bld = try { $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction Stop; "$($cv.CurrentBuild).$($cv.UBR)" } catch { [Environment]::OSVersion.Version.Build }
        $txt = "Miki Tweaks $AppVersion  |  $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')  |  $where`r`n$os (build $bld)$(if ($script:CurrentKey) { "  |  sección abierta: $($script:CurrentKey)" })`r`n$msg`r`n$('-' * 70)"
        Add-Content -Path (Join-Path $DataDir 'errores.log') -Value $txt -Encoding UTF8 -ErrorAction SilentlyContinue
    } catch {}
}
function Get-ErrorReport($max = 8) {
    # Los últimos fallos de errores.log, listos para pegar al reportar en GitHub ($null si no hay ninguno)
    $f = Join-Path $DataDir 'errores.log'
    if (-not (Test-Path $f)) { return $null }
    $entries = @(((Get-Content $f -Raw -Encoding UTF8) -split '(?m)^-{70}\s*$') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if (-not $entries.Count) { return $null }
    $last = @($entries | Select-Object -Last $max)
    $r = "Miki Tweaks $AppVersion · $(if ($entries.Count -eq 1) { '1 error registrado' } else { "$($last.Count) de $($entries.Count) errores registrados" })`r`n`r`n" + ($last -join "`r`n$('-' * 70)`r`n")
    # Se pega en GitHub (público): sin la carpeta de usuario, el nombre de usuario ni el del PC
    foreach ($p in @(@($env:USERPROFILE, '%USERPROFILE%'), @($env:USERNAME, '<usuario>'), @($env:COMPUTERNAME, '<PC>'))) {
        if ("$($p[0])".Length -ge 2) { $r = $r -replace [regex]::Escape($p[0]), $p[1] }
    }
    $r
}
function Copy-ErrorReport {
    $r = Get-ErrorReport
    if (-not $r) { Show-AppToast 'No hay ningún error registrado en este PC.' 'info'; return }
    [Windows.Clipboard]::SetText($r)
    Show-AppToast 'Informe copiado. Pégalo al reportar el fallo en GitHub.' 'ok'
}
function Invoke-Safe($where, [scriptblock]$code) {
    try { & $code } catch { Write-CrashLog $_ $where; [void]$script:SafeErrors.Add($where) }
}
# Canal de actualizaciones: dirección https de un version.json. Se puede fijar aquí antes de repartir la app
# (p. ej. https://raw.githubusercontent.com/<usuario>/miki-tweaks/main/version.json) o en Ajustes.
$UpdateUrlDefault = 'https://raw.githubusercontent.com/mikimagdalenius-dev/miki-tweaks/main/version.json'
$ProjectUrlDefault = 'https://github.com/mikimagdalenius-dev/miki-tweaks'   # Página del proyecto (por ejemplo, la de GitHub) cuando exista: activa el botón «Web del proyecto»
$SupportUrlDefault = ''   # Enlace de donaciones (Ko-fi, GitHub Sponsors...) cuando exista: activa el botón «Apoyar el proyecto»
$SettingsFile = Join-Path $DataDir 'ajustes.json'
function Get-Setting($name, $default) {
    try { if (Test-Path $SettingsFile) { $o = Get-Content $SettingsFile -Raw -Encoding UTF8 | ConvertFrom-Json; if ($null -ne $o.$name) { return $o.$name } } } catch {}
    return $default
}
function Set-Setting($name, $value) {
    $h = @{}
    try { if (Test-Path $SettingsFile) { $o = Get-Content $SettingsFile -Raw -Encoding UTF8 | ConvertFrom-Json; foreach ($p in $o.PSObject.Properties) { $h[$p.Name] = $p.Value } } } catch {}
    $h[$name] = $value
    ($h | ConvertTo-Json -Depth 5) | Set-Content -Path $SettingsFile -Encoding UTF8
}

# ======================= Idiomas (espanol / ingles) =======================
# Los textos de la app estan escritos en espanol. En ingles, MtI18n los traduce al vuelo con un diccionario:
# frases exactas y plantillas con datos variables ("Escaneo completado: {0} ajustes analizados").
$I18nCs = @'
using System; using System.Collections.Generic; using System.Text; using System.Text.RegularExpressions;
using System.Windows; using System.Windows.Controls; using System.Windows.Documents; using System.Windows.Media;
public static class MtI18n {
  public static bool On = false;
  static Dictionary<string, string> Map = new Dictionary<string, string>();
  static List<KeyValuePair<Regex, string>> Tpl = new List<KeyValuePair<Regex, string>>();
  static List<int> TplLen = new List<int>();
  static Dictionary<string, string> Cache = new Dictionary<string, string>();
  static HashSet<string> Outs = new HashSet<string>();
  public static void Add(string es, string en) { if (!string.IsNullOrEmpty(es) && !Map.ContainsKey(es)) { Map[es] = en; if (en != es) Outs.Add(en); } }
  public static void AddTpl(string es, string en) {
    string[] parts = Regex.Split(es, @"\{(\d+)(?::[^}]*)?\}");
    StringBuilder sb = new StringBuilder("^"); int lit = 0;
    for (int i = 0; i < parts.Length; i++) {
      if (i % 2 == 0) { sb.Append(Regex.Escape(parts[i])); lit += parts[i].Length; }
      else sb.Append("(?<g" + parts[i] + ">.*?)");
    }
    sb.Append("$");
    if (lit < 4) return;
    Regex rx = new Regex(sb.ToString(), RegexOptions.Singleline | RegexOptions.CultureInvariant);
    int pos = 0; while (pos < TplLen.Count && TplLen[pos] >= lit) pos++;
    Tpl.Insert(pos, new KeyValuePair<Regex, string>(rx, en)); TplLen.Insert(pos, lit);
  }
  public static string T(string s) {
    if (!On || string.IsNullOrEmpty(s)) return s;
    if (Outs.Contains(s)) return s;
    string r; if (Cache.TryGetValue(s, out r)) return r;
    r = Tr(s); if (Cache.Count < 50000) { Cache[s] = r; if (r != s) { Outs.Add(r); Cache[r] = r; } } return r;
  }
  static string Tr(string s) {
    string v; if (Map.TryGetValue(s, out v)) return v;
    string t = s.Trim();
    if (t.Length > 0 && t.Length != s.Length && Map.TryGetValue(t, out v)) { int i = s.IndexOf(t); return s.Substring(0, i) + v + s.Substring(i + t.Length); }
    foreach (KeyValuePair<Regex, string> kv in Tpl) {
      Match m = kv.Key.Match(s);
      if (m.Success) return Regex.Replace(kv.Value, @"\{(\d+)(?::[^}]*)?\}", delegate (Match x) {
        Group g = m.Groups["g" + x.Groups[1].Value]; if (!g.Success) return "";
        string gv = g.Value; return (gv.Length > 0 && gv != s) ? T(gv) : gv; });
    }
    return s;
  }
  static void Inl(InlineCollection c) {
    foreach (Inline i in c) {
      Run r = i as Run; if (r != null) { string n = T(r.Text); if (!object.ReferenceEquals(n, r.Text) && n != r.Text) r.Text = n; continue; }
      Span sp = i as Span; if (sp != null) Inl(sp.Inlines);
    }
  }
  static void One(DependencyObject d) {
    TextBlock tb = d as TextBlock;
    if (tb != null) {
      if (tb.Inlines.Count == 1 && tb.Inlines.FirstInline is Run && !System.Windows.Data.BindingOperations.IsDataBound(tb, TextBlock.TextProperty)) { string s0 = tb.Text; string n0 = T(s0); if (n0 != s0) tb.Text = n0; }
      else Inl(tb.Inlines);
    }
    if (d is System.Windows.Controls.Primitives.TextBoxBase || d is PasswordBox) return;
    ContentControl cc = d as ContentControl;
    if (cc != null) { string s = cc.Content as string; if (s != null) { string n = T(s); if (n != s) cc.Content = n; } }
    HeaderedContentControl hc = d as HeaderedContentControl;
    if (hc != null) { string s = hc.Header as string; if (s != null) { string n = T(s); if (n != s) hc.Header = n; } }
    FrameworkElement fe = d as FrameworkElement;
    if (fe != null) { string s = fe.ToolTip as string; if (s != null) { string n = T(s); if (n != s) fe.ToolTip = n; } }
    Window w = d as Window; if (w != null && w.Title != null) { string n = T(w.Title); if (n != w.Title) w.Title = n; }
  }
  public static void Walk(DependencyObject root) {
    if (!On || root == null) return;
    HashSet<DependencyObject> seen = new HashSet<DependencyObject>(); Stack<DependencyObject> st = new Stack<DependencyObject>(); st.Push(root);
    while (st.Count > 0) {
      DependencyObject d = st.Pop(); if (!seen.Add(d)) continue;
      try { One(d); } catch { }
      if (d is Visual || d is System.Windows.Media.Media3D.Visual3D) {
        int n = 0; try { n = VisualTreeHelper.GetChildrenCount(d); } catch { }
        for (int i = 0; i < n; i++) { DependencyObject c = VisualTreeHelper.GetChild(d, i); if (c != null) st.Push(c); }
      }
      foreach (object o in LogicalTreeHelper.GetChildren(d)) { DependencyObject c = o as DependencyObject; if (c != null) st.Push(c); }
    }
  }
  public static MessageBoxResult Box(string text, string caption, MessageBoxButton b, MessageBoxImage i) { return MessageBox.Show(T(text), caption, b, i); }
  public static int Count { get { return Map.Count + Tpl.Count; } }
}
'@
function Initialize-I18n {
    try {
        if (-not ('MtI18n' -as [type])) {
            Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Xaml
            Add-Type -TypeDefinition $I18nCs -ReferencedAssemblies PresentationFramework, PresentationCore, WindowsBase, System.Xaml -ErrorAction Stop
        }
        $pref = "$(Get-Setting 'lang' 'auto')"
        $script:Lang = if ($pref -in 'es', 'en') { $pref } elseif ([Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName -eq 'es') { 'es' } else { 'en' }
        [MtI18n]::On = ($script:Lang -eq 'en')
        if ([MtI18n]::On -and [MtI18n]::Count -eq 0) {
            $d = $I18nEnJson | ConvertFrom-Json
            foreach ($pp in $d.map) { [MtI18n]::Add([string]$pp[0], [string]$pp[1]) }
            foreach ($t in $d.tpl) { [MtI18n]::AddTpl([string]$t[0], [string]$t[1]) }
        }
    } catch { $script:Lang = 'es'; try { [MtI18n]::On = $false } catch {} }
}
function Get-MsgBox { if ('MtI18n' -as [type]) { return [scriptblock]::Create('param($a,$b,$c,$d) [MtI18n]::Box($a,$b,$c,$d)') }; return [scriptblock]::Create('param($a,$b,$c,$d) [Windows.MessageBox]::Show($a,$b,$c,$d)') }
function Tr([string]$s) { if ('MtI18n' -as [type]) { return [MtI18n]::T($s) }; return $s }
$I18nEnJson = @'
{"tpl":[["no se pudieron reactivar estas tareas: {0}","these tasks couldn't be re-enabled: {0}"],["powercfg no pudo reactivar la hibernación (código {0})","powercfg couldn't re-enable hibernation (code {0})"],["bcdedit no pudo restaurar {0} (código {1})","bcdedit couldn't restore {0} (code {1})"],["{0} · gráfica dedicada","{0} · dedicated GPU"],["Juego abierto ({0})","Game open ({0})"],["esta versión de Windows (build {0}) bloquea la política de Widgets. Para quitarlos del todo, usa «Quitar Widgets» en Limpieza → Apps preinstaladas.","this version of Windows (build {0}) blocks the Widgets policy. To remove them completely, use «Remove Widgets» in Cleanup → Preinstalled apps."],["✓ Miki Tweaks {0} instalada. Se usará la próxima vez que abras la app.","✓ Miki Tweaks {0} installed. It will be used the next time you open the app."],["Miki Tweaks {0} instalada. Se usará la próxima vez que abras la app.","Miki Tweaks {0} installed. It will be used the next time you open the app."],["Descargando Miki Tweaks {0}...","Downloading Miki Tweaks {0}..."],["No se pudo actualizar: {0}","Couldn't update: {0}"],["Detectada: {0} tarea","Detected: {0} task"],["{0} actualización de Windows pendiente","{0} pending Windows update"],["✓ {0} actualización instalada. Reinicia el PC para terminar.","✓ {0} update installed. Restart the PC to finish."],["✓ {0} actualización instalada.","✓ {0} update installed."],["✓ Perfil guardado ({0} ajuste): {1}","✓ Profile saved ({0} setting): {1}"],["Perfil guardado: {0} ajuste","Profile saved: {0} setting"],["Perfil cargado desde {0} ({1} ajuste marcado)","Profile loaded from {0} ({1} setting selected)"],["Perfil cargado: {0} ajuste marcado. Revísalo y pulsa Aplicar cambios.{1}","Profile loaded: {0} setting selected. Review it and press Apply changes.{1}"],["Gráfica dedicada: {0}","Dedicated graphics card: {0}"],["Detectado: {0} sin modo MSI","Detected: {0} without MSI mode"],["Detectado en el arranque: {0}","Detected at boot: {0}"],["Modos para tu perfil: {0}","Modes for your profile: {0}"],["{0}  (falló)","{0}  (failed)"],["Instalado: {0}","Installed: {0}"],["Instalado: {0}  ·  del {1}","Installed: {0}  ·  from {1}"],["{0}  ·  {1}","{0}  ·  {1}"],["{0}  ·  {1}  ·  {2}","{0}  ·  {1}  ·  {2}"],["\nInstrucción: {0}","\nStatement: {0}"],["\nLínea {0}, columna {1}","\nLine {0}, column {1}"],["  |  sección abierta: {0}","  |  open section: {0}"],["sección {0}","section {0}"],["Windows no deja cambiar {0} en este PC ({1} / {2})","Windows won't let {0} be changed on this PC ({1} / {2})"],["{0} del portátil","Laptop {0}"],["Servicios: {0}","Services: {0}"],["Quitar {0}","Remove {0}"],["{0} Si algún día la quieres, se reinstala gratis desde la Microsoft Store.","{0} If you ever want it back, it reinstalls for free from the Microsoft Store."],["Detectado: {0}","Detected: {0}"],["· {0}: se ha abierto la Microsoft Store para reinstalarla","· {0}: the Microsoft Store has been opened to reinstall it"],["esta versión de Windows (build {0}) bloquea la política de Widgets. Puedes ocultarlos a mano en Configuración > Personalización > Barra de tareas > Widgets.","this version of Windows (build {0}) blocks the Widgets policy. You can hide them manually in Settings > Personalization > Taskbar > Widgets."],["Detectadas: {0} tareas","Detected: {0} tasks"],["No abrir {0} al encender","Don't open {0} at startup"],["{0} a {1} Hz","{0} at {1} Hz"],["Detectado: {0} a {1} Hz (admite hasta {2} Hz)","Detected: {0} at {1} Hz (supports up to {2} Hz)"],["la pantalla no aceptó {0} Hz (código {1})","the display didn't accept {0} Hz (code {1})"],["Conexión activa: {0}","Active connection: {0}"],[" (libera {0:0.0} GB)"," (frees {0:0.0} GB)"],["Desactivar la hibernación{0}","Turn off hibernation{0}"],["Detectados: {0} dispositivos que Windows puede apagar","Detected: {0} devices Windows can turn off"],["{0} está en solo lectura","{0} is read-only"],["{0} Se cambia en el archivo de configuración del juego; ciérralo antes de aplicar.","{0} It's changed in the game's settings file; close the game before applying."],["Detectado en {0}: {1} = {2}","Detected in {0}: {1} = {2}"],["{0} está abierto. Ciérralo del todo y vuelve a aplicar.","{0} is open. Close it completely and apply again."],["{0} está abierto. Ciérralo del todo y vuelve a intentarlo.","{0} is open. Close it completely and try again."],["Juegos detectados: {0}","Games detected: {0}"],["Evita los picos de ping periódicos de la Wi-Fi: la tarjeta {0}. Al aplicarlo, la Wi-Fi se desconecta un par de segundos.","Prevents periodic Wi-Fi ping spikes: the card {0}. When applied, Wi-Fi disconnects for a couple of seconds."],["Conectado por Wi-Fi: {0}","Connected over Wi-Fi: {0}"],["Detectado: Reflex {0}","Detected: Reflex {0}"],["Limitar FPS a {0}","Cap FPS at {0}"],["Detectado: tope en {0} · monitor a {1} Hz","Detected: cap at {0} · monitor at {1} Hz"],["Windows le da prioridad alta a {0} cada vez que se abre, para que Discord, Medal o el navegador no le roben CPU.","Windows gives {0} high priority every time it opens, so Discord, Medal or the browser don't steal its CPU."],["Detectado: {0} · {1}","Detected: {0} · {1}"],["Siempre en la {0}","Always on the {0}"],["Ajusta el perfil de {0} en el panel de control de NVIDIA: la gráfica no baja de frecuencia en mitad de la partida y el procesador no prepara fotogramas de más. Solo afecta a este juego.","Sets the {0} profile in the NVIDIA Control Panel: the graphics card doesn't drop its clock mid-match and the processor doesn't prepare extra frames. It only affects this game."],["Detectado: {0} · driver {1}","Detected: {0} · driver {1}"],["NVIDIA rechazó el ajuste «{0}» (código {1})","NVIDIA rejected the setting «{0}» (code {1})"],["Estás usando la batería ({0} %)","You're on battery ({0}%)"],["Monitor de {0} Hz conectado a la gráfica dedicada","{0} Hz monitor connected to the dedicated graphics card"],["Funciona a {0} MT/s.","Running at {0} MT/s."],["RAM en doble canal ({0}x{1} GB)","RAM in dual channel ({0}x{1} GB)"],["La RAM va a {0} MT/s (los módulos admiten {1})","RAM runs at {0} MT/s (the modules support {1})"],["La RAM va más lenta de lo que admite ({0} de {1} MT/s)","RAM runs slower than it supports ({0} of {1} MT/s)"],["Disco casi lleno ({0} GB libres)","Disk almost full ({0} GB free)"],["Espacio en disco correcto ({0} GB libres)","Disk space OK ({0} GB free)"],["Tu cable de red va a {0} en vez de 1 Gbps","Your network cable runs at {0} instead of 1 Gbps"],["Conectado por cable ({0})","Connected by cable ({0})"],["Driver NVIDIA {0}","NVIDIA driver {0}"],["Plan de energía: {0}","Power plan: {0}"],["{0} juego{1} competitivo{2} detectado{3}","{0} competitive game{1} detected"],["Abierto ahora: {0}","Open now: {0}"],["Llevas {0} días sin reiniciar","You haven't restarted in {0} days"],["El driver de la gráfica tiene {0} meses","The graphics driver is {0} months old"],["El disco {0} tiene problemas","Disk {0} has problems"],["El disco {0} está muy desgastado ({1} %)","Disk {0} is very worn ({1}%)"],["La batería está al {0} % de su capacidad original","The battery is at {0}% of its original capacity"],["Windows tarda {0} s en arrancar","Windows takes {0} s to start"],["Tienes la compilación {0}. Actualiza a Windows 10 22H2 desde Windows Update: es la única versión que recibe parches de seguridad (ESU) y la que tiene todos los ajustes de esta app.","You have build {0}. Update to Windows 10 22H2 from Windows Update: it's the only version that gets security patches (ESU) and has all of this app's settings."],["El soporte normal terminó el 14 de octubre de 2025. Este PC recibió su última actualización hace {0} días, así que parece inscrito en ESU, que da parches gratis hasta el 12 de octubre de 2027.","Mainstream support ended on October 14, 2025. This PC got its last update {0} days ago, so it seems enrolled in ESU, which gives free patches until October 12, 2027."],["la última actualización instalada es de hace {0} días","the last installed update is from {0} days ago"],["El soporte terminó el 14 de octubre de 2025 y {0}. Inscríbete gratis en ESU desde Windows Update (parches hasta el 12 de octubre de 2027) o pasa a Windows 11: algunos anticheats y juegos nuevos ya lo exigen.","Support ended on October 14, 2025 and {0}. Enroll in ESU for free from Windows Update (patches until October 12, 2027) or move to Windows 11: some anti-cheats and new games already require it."],["TPM detectado{0}. El procesador también tiene que estar en la lista de Microsoft: compruébalo con la app «Comprobación de estado del PC».","TPM detected{0}. The processor also has to be on Microsoft's list: check it with the «PC Health Check» app."],["el driver de NVIDIA no respondió (código {0})","the NVIDIA driver didn't respond (code {0})"],["NVIDIA no guardó el perfil (código {0})","NVIDIA didn't save the profile (code {0})"],["✓ Cerrados para jugar: {0}","✓ Closed for gaming: {0}"],["✓ Descargas en pausa mientras juegas: {0}","✓ Downloads paused while you play: {0}"],["Activando {0}...","Activating {0}..."],["✓ Plan de energía: {0}","✓ Power plan: {0}"],["✓ Perfil de energía: {0}","✓ Power profile: {0}"],["· La pantalla no aceptó {0} Hz (código {1})","· The display didn't accept {0} Hz (code {1})"],["✓ Pantalla del portátil: {0} Hz → {1} Hz","✓ Laptop screen: {0} Hz → {1} Hz"],["✓ Pantalla del portátil: ya a {0} Hz","✓ Laptop screen: already at {0} Hz"],["✓ {0}: activa","✓ {0}: on"],["✓ {0}: en pausa","✓ {0}: paused"],["· {0}: no se pudo cambiar ({1})","· {0}: couldn't be changed ({1})"],["✓ Apps en segundo plano: {0}","✓ Background apps: {0}"],["· Descargas: {0}","· Downloads: {0}"],["· No se pudieron cerrar algunos programas: {0}","· Some programs couldn't be closed: {0}"],["{0} activado","{0} activated"],["el script descargado tiene {0} errores de sintaxis","the downloaded script has {0} syntax errors"],["Driver NVIDIA nuevo: {0} (tienes {1})","New NVIDIA driver: {0} (you have {1})"],["{0} actualizaciones de Windows pendientes","{0} pending Windows updates"],["Miki Tweaks {0} disponible","Miki Tweaks {0} available"],["[{0}] Aviso semanal: {1}","[{0}] Weekly check: {1}"],["Juego detectado ({0}): activando el Modo Juego","Game detected ({0}): activating Game Mode"],["Juego cerrado: volviendo al {0}","Game closed: going back to {0}"],["No se pudo cambiar de modo: {0}","Couldn't change mode: {0}"],["Solo Windows {0}","Windows {0} only"],["{0} mejora{1} pendiente{2}","{0} pending improvement{1}"],["{0} en la gráfica dedicada","{0} on the dedicated graphics card"],["Batería {0} %","Battery {0}%"],["{0} núcleos · {1} hilos","{0} cores · {1} threads"],["{0} GB libres de {1} GB","{0} GB free of {1} GB"],["  ·  del {0}","  ·  from {0}"],["Abierta la descarga: {0}","Download opened: {0}"],["· Driver: no se pudo comprobar ({0})","· Driver: couldn't check ({0})"],["Hay un driver nuevo: {0}  ·  publicado el {1}","There's a new driver: {0}  ·  released on {1}"],["Descargar {0}","Download {0}"],["Driver NVIDIA: hay versión nueva {0} (tienes {1})","NVIDIA driver: new version {0} available (you have {1})"],["✓ Tienes el último driver ({0})","✓ You have the latest driver ({0})"],["Driver NVIDIA: al día ({0})","NVIDIA driver: up to date ({0})"],["No se pudo consultar Windows Update ({0}). Prueba con «Abrir Windows Update».","Couldn't query Windows Update ({0}). Try «Open Windows Update»."],["{0} necesaria{1}  ·  {2} opcional{3}","{0} required  ·  {2} optional"],["Instalar {0} necesaria{1}","Install {0} required"],["Windows Update: {0} necesarias, {1} opcionales","Windows Update: {0} required, {1} optional"],["La instalación falló: {0}","The installation failed: {0}"],["✓ {0} actualizaciones instaladas. Reinicia el PC para terminar.","✓ {0} updates installed. Restart the PC to finish."],["✓ {0} actualizaciones instaladas.","✓ {0} updates installed."],["Windows Update: instalación terminada (código {0}, reinicio: {1})","Windows Update: installation finished (code {0}, restart: {1})"],["En total hay {0} en cachés y temporales. Marca lo que quieras limpiar.","In total there are {0} in caches and temporary files. Select what you want to clean."],["Liberar {0}","Free up {0}"],["Limpiando: {0}","Cleaning: {0}"],["Limpiando: {0}...","Cleaning: {0}..."],["✓ Liberados {0}. Lo que quede estaba en uso o es reciente.","✓ Freed {0}. Whatever is left was in use or is recent."],["✓ Caché y temporales: liberados {0}","✓ Cache & temp files: freed {0}"],["Muy caliente · {0} W","Very hot · {0} W"],["Caliente · {0} W","Hot · {0} W"],["{0:0.0} de {1:0.0} GB en uso","{0:0.0} of {1:0.0} GB in use"],["✓ Perfil guardado ({0} ajustes): {1}","✓ Profile saved ({0} settings): {1}"],["Perfil guardado: {0} ajustes","Profile saved: {0} settings"],["✗ Perfil no válido: {0}","✗ Invalid profile: {0}"],["Perfil cargado desde {0} ({1} ajustes marcados)","Profile loaded from {0} ({1} settings selected)"],[" En ese PC usabas el {0}: actívalo en Modos si quieres lo mismo."," On that PC you were using {0}: turn it on in Modes if you want the same."],["Perfil cargado: {0} ajustes marcados. Revisa y pulsa Aplicar cambios.{1}","Profile loaded: {0} settings selected. Review them and press Apply changes.{1}"],["✗ Punto de restauración: {0}","✗ Restore point: {0}"],["Devuelve a su valor original los {0} ajustes que esta app ha cambiado en este PC. Las apps quitadas no se reinstalan solas (están en la Microsoft Store).","Restores the original value of the {0} settings this app has changed on this PC. Removed apps don't reinstall by themselves (they're in the Microsoft Store)."],["Encontrado: {0}. Marca en este PC los mismos ajustes (los que existan aquí) para que los revises antes de aplicarlos.","Found: {0}. Selects the same settings on this PC (those that exist here) so you can review them before applying."],["Color cambiado a {0}","Color changed to {0}"],["✗ Icono en la bandeja: {0}","✗ Tray icon: {0}"],["✗ Aviso semanal: {0}","✗ Weekly check: {0}"],["Aviso de prueba: {0}","Test notification: {0}"],["✗ Preparar publicación: {0}","✗ Prepare release: {0}"],["✓ Publicación preparada en {0}","✓ Release prepared in {0}"],["Copias de seguridad de tus ajustes, registro y perfiles de este PC: {0}","Backups of your settings, log and profiles on this PC: {0}"],["Gratis para todo el mundo. Si te ha servido, puedes apoyar el proyecto para que siga mejorando. Instalada en {0}; para usarla en otro PC, copia al pen la carpeta que contiene «Abrir Miki Tweaks.cmd».","Free for everyone. If it's helped you, you can support the project so it keeps improving. Installed in {0}; to use it on another PC, copy the folder that contains «Abrir Miki Tweaks.cmd» to a USB stick."],["No se pudo comprobar: {0}","Couldn't check: {0}"],["Actualizar a {0}","Update to {0}"],["Hay una versión nueva: {0}{1}","There's a new version: {0}{1}"],["✓ Tienes la última versión ({0}).","✓ You have the latest version ({0})."],["Miki Tweaks {0} disponible: actualízala desde Ajustes","Miki Tweaks {0} available: update it from Settings"],["Hay una versión nueva de Miki Tweaks: {0}","There's a new version of Miki Tweaks: {0}"],["· Actualizaciones de la app: {0}","· App updates: {0}"],["Se descargará Miki Tweaks {0}, se comprobará su huella y la app se reiniciará. Tus ajustes y copias de seguridad se mantienen. ¿Seguir?","Miki Tweaks {0} will be downloaded, its fingerprint checked and the app will restart. Your settings and backups are kept. Continue?"],["✗ Actualización: {0}","✗ Update: {0}"],["No se pudo actualizar: {0}","Couldn't update: {0}"],["✓ Miki Tweaks actualizada a {0}. Reiniciando...","✓ Miki Tweaks updated to {0}. Restarting..."],["✗ Test de polling: {0}","✗ Polling test: {0}"],["✓ Tu ratón funciona a unos {0} Hz (pico medido: {1:0} Hz). Perfecto para jugar.","✓ Your mouse runs at about {0} Hz (measured peak: {1:0} Hz). Perfect for gaming."],["Tu ratón funciona a unos {0} Hz (pico: {1:0} Hz). Súbelo a 1000 Hz o más en el software de la marca: se nota en la puntería.","Your mouse runs at about {0} Hz (peak: {1:0} Hz). Raise it to 1000 Hz or more in the brand's software: you'll notice it in your aim."],["Test de polling rate: {0} Hz (pico {1:0} Hz)","Polling rate test: {0} Hz (peak {1:0} Hz)"],["✓ {0} instalado: ábrelo para comprobar si hay firmware nuevo.","✓ {0} installed: open it to check for new firmware."],["Software oficial: {0}. Ahí se configura y se actualiza el firmware.","Official software: {0}. That's where it's configured and the firmware is updated."],["De hace {0} meses","{0} months old"],["Versión {0}","Version {0}"],["Fecha: {0}  ·  Placa: {1}","Date: {0}  ·  Board: {1}"],["Encendido: {0} días","Powered on: {0} days"],["Desgaste: {0} %","Wear: {0}%"],["Temperatura: {0} °C","Temperature: {0} °C"],["Salud {0} %: algo gastada","Health {0}%: somewhat worn"],["Salud {0} %","Health {0}%"],["Salud {0} %: muy gastada","Health {0}%: very worn"],["Capacidad actual: {0:N0} mWh de {1:N0} mWh originales","Current capacity: {0:N0} mWh of {1:N0} mWh original"],["Ciclos de carga: {0}","Charge cycles: {0}"],["Arranque de Windows: {0} segundos","Windows startup: {0} seconds"],["Medido por Windows en el último arranque completo ({0}).","Measured by Windows on the last full startup ({0})."],["✗ Reparar Windows: {0}","✗ Repair Windows: {0}"],["Terminó con códigos DISM {0} / SFC {1}. Reinicia y, si sigues con problemas, vuelve a ejecutarlo.","Finished with codes DISM {0} / SFC {1}. Restart and, if you still have problems, run it again."],["no se encuentra {0}. ¿Hay conexión a internet?","{0} can't be found. Is there an internet connection?"],["Se pierden paquetes ({0} %) en tu propia red","Packets are being lost ({0}%) in your own network"],["Se pierden paquetes ({0} %) en tu operador","Packets are being lost ({0}%) at your ISP"],["Tu red de casa está bien, pero la pérdida empieza en el salto {0} ({1}), que ya es de tu operador. Si se repite en días y horas distintas, llama a tu operador con este resultado.","Your home network is fine, but the loss starts at hop {0} ({1}), which already belongs to your ISP. If it happens on different days and at different times, call your ISP with this result."],["Se pierden paquetes ({0} %) lejos de tu casa","Packets are being lost ({0}%) far from your home"],["Tu red y tu operador están bien: la pérdida empieza en el salto {0} ({1}), ya en internet o cerca del servidor. No depende de ti. Si te pasa a menudo con esta región, aquí es donde una app tipo ExitLag sí puede ayudar, porque usa otra ruta.","Your network and your ISP are fine: the loss starts at hop {0} ({1}), already on the internet or near the server. It doesn't depend on you. If it happens often with this region, this is where an app like ExitLag can actually help, because it uses another route."],["Ruta sana: llegas a {0} sin perder paquetes ({1} ms)","Healthy route: you reach {0} without losing packets ({1} ms)"],["Tu router tarda {0} ms en contestar. Por cable debería ser 1-2 ms; por Wi-Fi es normal algo más. Si vas por cable, reinicia el router.","Your router takes {0} ms to reply. On cable it should be 1-2 ms; on Wi-Fi a bit more is normal. If you're on cable, restart the router."],["El mayor aumento (+{0} ms) aparece en el salto {1} ({2}): suele ser el tramo largo hasta otro país o hasta la red del juego. Es normal y no depende de ti.","The biggest increase (+{0} ms) appears at hop {1} ({2}): it's usually the long stretch to another country or to the game's network. It's normal and doesn't depend on you."],["No se pudo hacer el test: {0}","The test couldn't run: {0}"],["Velocidad medida (aproximada): {0} Mbps de bajada  {1}  {2} Mbps de subida  {3}  pérdida {4} %  {5}  el test ha usado unos {6} MB de datos.","Measured speed (approximate): {0} Mbps down  {1}  {2} Mbps up  {3}  loss {4}%  {5}  the test used about {6} MB of data."],["Resultado: nota {0}. En reposo {1} ms; con la conexión ocupada sube hasta +{2} ms{3}.","Result: grade {0}. At rest {1} ms; with the connection busy it rises up to +{2} ms{3}."],["Test de bufferbloat: nota {0} (reposo {1} ms, descarga +{2} ms, subida +{3} ms, {4}/{5} Mbps)","Bufferbloat test: grade {0} (rest {1} ms, download +{2} ms, upload +{3} ms, {4}/{5} Mbps)"],["Siguiendo la ruta hasta {0}... tarda unos 15 segundos.","Following the route to {0}... it takes about 15 seconds."],["No se pudo analizar: {0}","Couldn't analyze: {0}"],["Ruta hasta {0}: {1} saltos. Cada salto es un router por el que pasan tus paquetes; la pérdida solo importa si sigue hasta el destino.","Route to {0}: {1} hops. Each hop is a router your packets go through; loss only matters if it continues to the destination."],["Tu router  {0}  {1}","Your router  {0}  {1}"],["Destino: {0}{1}","Destination: {0}{1}"],["Ruta hasta {0}: {1}","Route to {0}: {1}"],["HERRAMIENTAS DE CONEXI{0}N","CONNECTION TOOLS"],["No se pudo medir: {0}","Couldn't measure: {0}"],["Test de conexión: {0}","Connection test: {0}"],["INFORME DE MIKI TWEAKS {0}  ·  {1}","MIKI TWEAKS REPORT {0}  ·  {1}"],["Equipo: {0} {1}  ·  {2}","Computer: {0} {1}  ·  {2}"],["Procesador: {0} ({1} núcleos / {2} hilos)","Processor: {0} ({1} cores / {2} threads)"],["Gráfica: {0}  ·  Driver {1}","Graphics: {0}  ·  Driver {1}"],["RAM: {0} GB {1} ({2}x{3} GB a {4} MT/s)","RAM: {0} GB {1} ({2}x{3} GB at {4} MT/s)"],["Pantalla principal: {0} Hz  ·  Plan de energía: {1}","Main display: {0} Hz  ·  Power plan: {1}"],["BIOS: {0} ({1})  ·  Placa: {2}","BIOS: {0} ({1})  ·  Board: {2}"],["Disco: {0} {1} GB · {2} · desgaste {3} % · {4} °C","Disk: {0} {1} GB · {2} · wear {3}% · {4} °C"],["Batería: salud {0} % · {1} ciclos","Battery: health {0}% · {1} cycles"],["Arranque de Windows: {0} s","Windows startup: {0} s"],["PUNTUACIÓN: {0} / 100","SCORE: {0} / 100"],["✓ Informe guardado: {0}","✓ Report saved: {0}"],["No se pudo descargar PresentMon: {0}","Couldn't download PresentMon: {0}"],["✓ PresentMon {0} descargado y verificado (firma de Intel)","✓ PresentMon {0} downloaded and verified (Intel signature)"],["Benchmark: esperando a {0} ({1} s)","Benchmark: waiting for {0} ({1} s)"],["Esperando a que abras {0}... Puedes minimizar esta ventana: la medición empezará sola.","Waiting for you to open {0}... You can minimize this window: the measurement will start by itself."],["Medición terminada: {0} FPS medios, {1} en el 1 % más bajo","Measurement finished: {0} average FPS, {1} in the 1% lows"],["✓ Benchmark {0}: {1} FPS medios, 1 % bajos {2}, latencia {3} ms","✓ Benchmark {0}: {1} average FPS, 1% lows {2}, latency {3} ms"],["ÚLTIMA MEDICIÓN  ·  {0}  ·  {1}","LAST MEASUREMENT  ·  {0}  ·  {1}"],["{0} fotogramas en {1} s","{0} frames in {1} s"],["La gráfica va al límite ({0} % del tiempo ocupada): para más FPS, baja ajustes gráficos o la resolución 3D.","The graphics card is maxed out (busy {0}% of the time): for more FPS, lower graphics settings or 3D resolution."],["El procesador es el que limita (la gráfica solo va al {0} %): bajar gráficos casi no dará FPS; cierra programas en segundo plano.","The processor is the limit (the graphics card is only at {0}%): lowering graphics will barely give FPS; close background programs."],["Procesador y gráfica están equilibrados (gráfica al {0} %).","Processor and graphics card are balanced (graphics card at {0}%)."],["Presentación directa a la pantalla ({0}): la vía de menor latencia.","Direct presentation to the screen ({0}): the lowest-latency path."],["La imagen pasa por el compositor de Windows ({0}), que añade latencia: usa pantalla completa o activa las optimizaciones para juegos en ventana.","The image goes through the Windows compositor ({0}), which adds latency: use fullscreen or turn on the optimizations for windowed games."],["{0} en los mínimos (1 % más bajo)","{0} in the lows (1% lows)"],["Imagen del resultado guardada: {0}","Result image saved: {0}"],["{0}{1:0.#} % de FPS medios  ·  {2}{3:0.#} % en el 1 % más bajo","{0}{1:0.#}% average FPS  ·  {2}{3:0.#}% in the 1% lows"],["✗ Cambio automático: {0}","✗ Automatic switching: {0}"],["✗ Modo Juego automático: {0}","✗ Automatic Game Mode: {0}"],["Modo Juego cerrará: {0}","Game Mode will close: {0}"],["Abiertos ahora: {0}","Open now: {0}"],["Pausar descargas al jugar: {0}","Pause downloads while gaming: {0}"],["✓ {0} activado","✓ {0} activated"],["Instalado en {0}","Installed in {0}"],["Cach{0} y temporales","Cache and temporary files"],["Sección {0} no disponible","Section {0} not available"],["{0} cambio{1} pendiente{2} de aplicar","{0} pending change{1}"],["{0} mejora{1} recomendada{2} sin aplicar  ·  {3} ajustes ya activos","{0} recommended improvement{1} not applied  ·  {3} settings already active"],["Con los cambios marcados llegarías a {0} / 100","With the selected changes you'd reach {0} / 100"],["Aplicar {0} cambio{1}","Apply {0} change{1}"],["Devuelve a su valor anterior los {0} ajustes de esta tanda que siguen activos","Restores the previous value of the {0} settings from this batch that are still active"],["· No se pudo crear el punto de restauración: {0}","· Couldn't create the restore point: {0}"],["↺ {0}: restaurado","↺ {0}: restored"],["· {0}: no había copia, se deja igual","· {0}: there was no backup, left as is"],["Aviso del escáner: {0}","Scanner warning: {0}"],["Escaneo completado: {0} ajustes analizados","Scan complete: {0} settings analyzed"],["Partes que fallaron en este PC: {0}","Parts that failed on this PC: {0}"],["{0}  ·  opcional: en tu perfil no juegas","{0}  ·  optional: your profile doesn't include gaming"],["{0}  ·  tu perfil prioriza {1}","{0}  ·  your profile prioritizes {1}"],["Los modos cambian bastante: un portátil cuida la batería y la temperatura; un sobremesa puede ir siempre a tope o en silencio. Hemos detectado un {0}.","Modes change quite a bit: a laptop looks after battery and temperature; a desktop can always run at full power or quietly. We've detected a {0}."],["Activar ahora el {0}","Turn on {0} now"],["Perfil de uso: {0} (prioridad: {1})","Usage profile: {0} (priority: {1})"],["Perfil guardado: {0}","Profile saved: {0}"],["Hay un driver nuevo para tu gráfica: {0}","There's a new driver for your graphics card: {0}"],["Puedes liberar {0} en temporales","You can free up {0} in temporary files"],["Se aplicará {0} cambio y llegarías a {1} / 100. Todo se puede deshacer.","{0} change will be applied and you'd reach {1} / 100. Everything can be undone."],["Se aplicarán {0} cambios y llegarías a {1} / 100. Todo se puede deshacer.","{0} changes will be applied and you'd reach {1} / 100. Everything can be undone."],["Se aplicará {0} cambio. Todo se puede deshacer.","{0} change will be applied. Everything can be undone."],["Se aplicarán {0} cambios. Todo se puede deshacer.","{0} changes will be applied. Everything can be undone."],["NVIDIA rechazó el tamaño de la caché (código {0})","NVIDIA rejected the cache size (code {0})"],["Aplicar {0} recomendados →","Apply {0} recommended →"],["Tiempo de cada fotograma (más plano = más fluido; los picos son tirones)  ·  media {0}","Time per frame (flatter = smoother; spikes are stutters)  ·  average {0}"],["Variación: {0}","Variation: {0}"]],"map":[["Aún no has aplicado ningún cambio desde esta versión. Cada vez que pulses «Aplicar cambios» quedará aquí una tanda con fecha que podrás deshacer por separado.","You haven't applied any changes since this version. Every time you press «Apply changes», a dated batch will appear here that you can undo separately."],["· Descargas: se pausarán solo mientras tengas un juego abierto","· Downloads: they will be paused only while a game is open"],["✓ Descargas de Windows reanudadas (no había ningún juego abierto)","✓ Windows downloads resumed (no game was open)"],["Juego cerrado","Game closed"],["Panel de noticias y tiempo, y el proceso que lo mantiene cargado en segundo plano. En las versiones recientes de Windows 11 es la forma de quitarlos del todo.","News and weather panel, and the process that keeps it loaded in the background. On recent versions of Windows 11 this is the way to remove them completely."],["Aplicado por error en una versión anterior (este PC tiene Windows 11): desmárcalo y aplica para deshacerlo","Applied by mistake in an earlier version (this PC has Windows 11): untick it and apply to undo it"],["Reiniciar ahora","Restart now"],["Buscando...","Searching..."],["Se actualiza sola: al abrir la app busca la versión nueva y la instala en segundo plano.","It updates itself: when you open the app it looks for a new version and installs it in the background."],["Devuelve a su valor original el ajuste que esta app ha cambiado en este PC. Las apps quitadas no se reinstalan solas (están en la Microsoft Store).","Restores the original value of the setting this app has changed on this PC. Removed apps don't reinstall by themselves (they're in the Microsoft Store)."],["Devuelve a su valor anterior el ajuste de esta tanda que sigue activo","Restores the previous value of the setting from this batch that is still active"],["Copiar informe","Copy report"],["No hay ningún error registrado en este PC.","No errors have been recorded on this PC."],["Informe copiado. Pégalo al reportar el fallo en GitHub.","Report copied. Paste it when reporting the bug on GitHub."],["Si vas sobrado de FPS, resolución 3D al 100 %; bájala solo si no llegas a los Hz del monitor","If you have FPS to spare, 3D resolution at 100%; only lower it if you can't reach your monitor's Hz"],["NVIDIA Reflex: Activado + Aumento","NVIDIA Reflex: On + Boost"],["Modo de renderizado: Rendimiento","Rendering mode: Performance"],["Sincronización vertical desactivada","Vertical sync off"],["Modo de pantalla: Pantalla completa","Window mode: Fullscreen"],["Limitar FPS a un valor fijo alto (por ejemplo 240) para que los frametimes sean estables","Cap FPS at a high fixed value (for example 240) so frametimes stay stable"],["Modo de ventana: Pantalla completa","Window mode: Fullscreen"],["Reducir búfer: Activado","Reduce buffering: On"],["One Frame Thread Lag: activado","One Frame Thread Lag: on"],["Esta sección no se ha podido mostrar en este PC. El resto de la app funciona con normalidad.\r\nPulsa «Copiar informe» y pégalo al reportar el fallo en GitHub para que se pueda arreglar.","This section couldn't be shown on this PC. The rest of the app works normally.\nPress «Copy report» and paste it when reporting the bug on GitHub so it can be fixed."],["No encuentro la configuración de Fortnite (abre el juego una vez).","Can't find the Fortnite settings (open the game once)."],["Fortnite está abierto. Ciérralo del todo y vuelve a aplicar.","Fortnite is open. Close it completely and apply again."],["GameUserSettings.ini está en solo lectura.","GameUserSettings.ini is read-only."],["Identificando el equipo","Identifying the computer"],["Analizando el procesador","Analyzing the processor"],["Analizando la memoria RAM","Analyzing RAM"],["Detectando gráficas y pantallas","Detecting graphics cards and displays"],["Comprobando energía y almacenamiento","Checking power and storage"],["Buscando juegos competitivos","Looking for competitive games"],["Revisando seguridad y servicios","Checking security and services"],["Analizando la red","Analyzing the network"],["Revisando apps y funciones de Windows","Checking Windows apps and features"],["Revisando programas de inicio","Checking startup programs"],["Detectando periféricos y salud del hardware","Detecting peripherals and hardware health"],["Ratón","Mouse"],["Micrófono","Microphone"],["Calculando recomendaciones","Calculating recommendations"],["Cliente de Steam. Se abre solo cuando lo necesites.","Steam client. It opens by itself when you need it."],["Vanguard sigue arrancando igual; solo se quita el launcher.","Vanguard still starts as usual; only the launcher is removed."],["Launcher que no hace falta nada más encender.","A launcher you don't need right at startup."],["App compañera de LoL/Valorant que consume recursos en segundo plano.","LoL/Valorant companion app that uses resources in the background."],["Gestor de mods; no hace falta al encender.","Mod manager; not needed at startup."],["Sincroniza en segundo plano y puede usar disco y red en mitad de una partida.","Syncs in the background and can use disk and network in the middle of a match."],["Navegador abierto en segundo plano.","Browser left open in the background."],["Proceso extra del navegador.","Extra browser process."],["Asistente de Opera GX","Opera GX assistant"],["Solo hace falta con Rocket League abierto.","Only needed while Rocket League is open."],["Lo necesitas para Fortnite, pero puede arrancar cuando lo abras tú.","You need it for Fortnite, but it can start when you open it."],["Déjalo si lo usas siempre al jugar.","Keep it if you always use it while gaming."],["Software del ratón. Quítalo solo si tu configuración está guardada en el ratón.","Mouse software. Remove it only if your settings are saved on the mouse."],["Cambiador de voz. Quítalo si no lo usas a diario.","Voice changer. Remove it if you don't use it daily."],["Ábrelo antes de jugar a CS2 si lo necesitas.","Open it before playing CS2 if you need it."],["Launcher de EA. Ábrelo cuando vayas a jugar.","EA launcher. Open it when you're going to play."],["Launcher de Blizzard. Ábrelo cuando vayas a jugar.","Blizzard launcher. Open it when you're going to play."],["Launcher de Ubisoft. Ábrelo cuando vayas a jugar.","Ubisoft launcher. Open it when you're going to play."],["Plataforma de overlays que consume recursos en segundo plano.","Overlay platform that uses resources in the background."],["Fondos animados: usan GPU. Se pausa sola en pantalla completa; quítalo si juegas en ventana.","Animated wallpapers: they use the GPU. It pauses itself in fullscreen; remove it if you play windowed."],["Quítalo solo si no lo usas al encender.","Remove it only if you don't use it at startup."],["Monitor en segundo plano de CCleaner.","CCleaner background monitor."],["Busca actualizaciones de Adobe en cada arranque.","Checks for Adobe updates at every startup."],["actualizador de Adobe","Adobe updater"],["Quítalo si no usas Adobe a diario.","Remove it if you don't use Adobe daily."],["Déjalo si lo usas para trabajar.","Keep it if you use it for work."],["Microsoft Teams (clásico)","Microsoft Teams (classic)"],["Servicio cerrado por Microsoft.","Service shut down by Microsoft."],["Solo sirve al conectar un iPhone.","Only needed when connecting an iPhone."],["Sincronización de archivos: déjalo si lo usas.","File sync: keep it if you use it."],["Asistente de Opera","Opera assistant"],["Quítalo si no tienes reuniones a diario.","Remove it if you don't have meetings every day."],["Editor de vídeo preinstalado.","Preinstalled video editor."],["App de noticias de Microsoft Start.","Microsoft Start news app."],["App del tiempo de Microsoft Start.","Microsoft Start weather app."],["El Tiempo","Weather"],["Componente que mete resultados de Bing en Windows.","Component that adds Bing results to Windows."],["Búsqueda de Bing","Bing Search"],["App de consejos y novedades de Windows.","Windows tips and news app."],["Juegos de cartas con anuncios.","Card games with ads."],["App de contactos antigua.","Old contacts app."],["App de mapas de Windows.","Windows maps app."],["Para enviar comentarios a Microsoft.","For sending feedback to Microsoft."],["Centro de opiniones","Feedback Hub"],["App de tareas.","To-do app."],["Reproductor de vídeo antiguo (el nuevo Reproductor multimedia se queda).","Old video player (the new Media Player stays)."],["Películas y TV","Movies & TV"],["Solo sirve con gafas de realidad mixta de Windows.","Only useful with Windows mixed reality headsets."],["Portal de realidad mixta","Mixed Reality Portal"],["Visor de modelos 3D.","3D model viewer."],["Visor 3D","3D Viewer"],["Asistente retirado por Microsoft.","Assistant retired by Microsoft."],["Panel para desarrolladores que Microsoft ha retirado. No afecta a Visual Studio, VS Code ni a tus herramientas.","Developer dashboard that Microsoft has retired. It doesn't affect Visual Studio, VS Code or your tools."],["Control parental.","Parental controls."],["Juegos promocionales preinstalados.","Preinstalled promotional games."],["juegos de King (Candy Crush...)","King games (Candy Crush...)"],["App promocional preinstalada.","Preinstalled promotional app."],["Alarmas, temporizador y cronómetro.","Alarms, timer and stopwatch."],["Alarmas y reloj","Alarms & Clock"],["Conecta el móvil con el PC. Quítalo solo si no lo usas.","Connects your phone to your PC. Remove it only if you don't use it."],["Enlace Móvil","Phone Link"],["Automatización de tareas. Quítalo solo si no lo usas.","Task automation. Remove it only if you don't use it."],["Quítalo solo si no lo usas para el trabajo o las clases.","Remove it only if you don't use it for work or school."],["Lanzador de Office. Word, Excel y compañía no se tocan.","Office launcher. Word, Excel and the rest aren't touched."],["Cliente de correo nuevo de Windows.","Windows' new mail client."],["Outlook (nuevo)","Outlook (new)"],["Asistente de IA de Microsoft.","Microsoft's AI assistant."],["Quítalo solo si no lo usas.","Remove it only if you don't use it."],["Editor 3D retirado por Microsoft (el Paint normal se queda).","3D editor retired by Microsoft (regular Paint stays)."],["App para impresoras 3D.","App for 3D printers."],["Editor de modelos 3D antiguo.","Old 3D model editor."],["Para comprar datos móviles en PC con SIM.","For buying mobile data on PCs with a SIM."],["Planes móviles","Mobile Plans"],["Cartera de pagos retirada.","Retired payment wallet."],["App de mensajes antigua.","Old messaging app."],["Versión antigua de OneNote. Quítala solo si no la usas.","Old version of OneNote. Remove it only if you don't use it."],["OneNote para Windows 10","OneNote for Windows 10"],["Apps antiguas de correo que Microsoft ha retirado. Quítalas solo si no las usas.","Old mail apps that Microsoft has retired. Remove them only if you don't use them."],["Correo y Calendario","Mail and Calendar"],["SERVICIOS Y SEGUNDO PLANO","SERVICES AND BACKGROUND"],["APPS PREINSTALADAS","PREINSTALLED APPS"],["Sin anuncios ni sugerencias de Windows","No Windows ads or suggestions"],["PRIVACIDAD Y ANUNCIOS","PRIVACY AND ADS"],["Quita las apps que Windows instala por su cuenta, los consejos, las recomendaciones del menú Inicio y el ID de publicidad.","Removes the apps Windows installs on its own, tips, Start menu recommendations and the advertising ID."],["Windows muestra contenido promocional por defecto","Windows shows promotional content by default"],["Telemetría y seguimiento al mínimo","Telemetry and tracking at minimum"],["Reduce los datos de diagnóstico que envía Windows y desactiva el historial de actividad y las experiencias personalizadas con esos datos.","Reduces the diagnostic data Windows sends and turns off activity history and experiences personalized with that data."],["Configuración de fábrica de Windows","Windows factory settings"],["Sin Bing en la búsqueda de Windows","No Bing in Windows search"],["La búsqueda del menú Inicio solo busca en tu PC: más rápida y sin resultados web.","Start menu search only searches your PC: faster and without web results."],["Windows mezcla resultados web en la búsqueda","Windows mixes web results into search"],["Sin Widgets","No Widgets"],["Quita el panel de Widgets (noticias, tiempo...) y el proceso que lo mantiene cargado en segundo plano.","Removes the Widgets panel (news, weather...) and the process that keeps it loaded in the background."],["Detectado: Windows 11","Detected: Windows 11"],["Detiene \"Experiencias del usuario y telemetría asociadas\" y el servicio de mensajes push WAP, que envían datos de uso en segundo plano.","Stops \"Connected User Experiences and Telemetry\" and the WAP push message service, which send usage data in the background."],["Servicios de telemetría desactivados","Telemetry services disabled"],["Administrador de mapas descargados, modo demo de tienda y fax. Si algún día los necesitas, los vuelves a activar aquí.","Downloaded maps manager, store demo mode and fax. If you ever need them, turn them back on here."],["Servicios que casi nadie usa","Services almost nobody uses"],["Solo si nunca imprimes desde este PC: sin ella no funcionan las impresoras ni \"Imprimir en PDF\".","Only if you never print from this PC: without it, printers and \"Print to PDF\" don't work."],["Sin cola de impresión","No print spooler"],["Limpiar temporales automáticamente cada semana","Clean temporary files automatically every week"],["MANTENIMIENTO AUTOMÁTICO","AUTOMATIC MAINTENANCE"],["Activa el Sensor de almacenamiento de Windows para que borre solo los archivos temporales que ya no usa ninguna app. No toca la papelera ni tus descargas.","Turns on Windows Storage Sense so it deletes only temporary files no app uses anymore. It doesn't touch the Recycle Bin or your downloads."],["Así la caché no vuelve a crecer sin que te des cuenta","So the cache doesn't grow again without you noticing"],["Tareas programadas de telemetría desactivadas","Telemetry scheduled tasks disabled"],["Tareas que recopilan datos de compatibilidad y de uso en segundo plano (pueden arrancar a mitad de partida).","Tasks that collect compatibility and usage data in the background (they can start in the middle of a match)."],["Edge sin precarga ni segundo plano","Edge without preloading or background"],["Edge deja de precargarse al encender el PC y de seguir abierto al cerrarlo. En su configuración verás \"administrado por tu organización\": es normal.","Edge stops preloading when the PC starts and stops staying open after you close it. In its settings you'll see \"managed by your organization\": that's normal."],["Detectado: Microsoft Edge","Detected: Microsoft Edge"],["Chrome se precarga al encender aunque no lo uses.","Chrome preloads at startup even if you don't use it."],["Google Chrome (precarga)","Google Chrome (preload)"],["Programa que arranca con Windows para todos los usuarios.","Program that starts with Windows for all users."],["Detectado en el inicio de Windows (todos los usuarios)","Detected at Windows startup (all users)"],["Monitor secundario","Secondary monitor"],["Monitor principal","Main monitor"],["Pone la pantalla a la frecuencia más alta que admite. Es de los cambios que más se notan: más imágenes por segundo y la imagen llega antes.","Sets the display to the highest refresh rate it supports. It's one of the most noticeable changes: more frames per second and the image arrives sooner."],["Sin avisos de Teclas especiales","No Sticky Keys prompts"],["Evita que pulsar Mayús cinco veces o mantenerla pulsada te saque del juego con el aviso de Teclas especiales, Teclas filtro o Teclas de alternancia.","Stops pressing Shift five times or holding it from kicking you out of the game with the Sticky Keys, Filter Keys or Toggle Keys prompt."],["Pasa mucho al correr o agacharse con Mayús","Happens a lot when running or crouching with Shift"],["Optimizaciones para juegos en ventana","Optimizations for windowed games"],["Los juegos DirectX 10/11 en ventana o ventana sin bordes usan el modo de presentación moderno de Windows 11: menos latencia, casi como en pantalla completa.","DirectX 10/11 games in windowed or borderless mode use Windows 11's modern presentation mode: less latency, almost like fullscreen."],["Detectado: Windows 11 22H2 o posterior","Detected: Windows 11 22H2 or later"],["Windows Update no reinicia mientras juegas","Windows Update doesn't restart while you play"],["Fija las horas activas de 10:00 a 4:00: Windows Update no reiniciará el PC por su cuenta en ese tramo. Las actualizaciones se siguen instalando.","Sets active hours from 10:00 to 4:00: Windows Update won't restart the PC on its own during that time. Updates still install."],["Evita reinicios automáticos en mitad de una partida","Prevents automatic restarts in the middle of a match"],["El botón Xbox del mando no abre la Game Bar","The controller's Xbox button doesn't open the Game Bar"],["Si juegas con mando, evita que la Game Bar se abra en mitad de la partida al tocar el botón Xbox.","If you play with a controller, stops the Game Bar from opening mid-match when you touch the Xbox button."],["Útil si juegas con mando","Useful if you play with a controller"],["Sin limitación de energía en segundo plano","No background power throttling"],["Windows deja de frenar los programas en segundo plano (Discord, Medal...) para ahorrar energía. Rendimiento más constante a cambio de algo más de consumo con batería.","Windows stops slowing down background programs (Discord, Medal...) to save power. More consistent performance in exchange for slightly higher battery use."],["Detectado: PC de sobremesa","Detected: desktop PC"],["Detectado: portátil (con batería durará algo menos)","Detected: laptop (battery will last a bit less)"],["Sin animaciones de ventanas","No window animations"],["Abrir, minimizar y maximizar ventanas sin animación: Windows se siente más rápido. Es solo estético.","Open, minimize and maximize windows without animation: Windows feels faster. It's purely cosmetic."],["Preferencia personal","Personal preference"],["Repetición de teclado más rápida","Faster keyboard repeat"],["Una tecla mantenida empieza a repetirse antes y más deprisa. Cómodo para chatear y editar; no cambia la latencia de cada pulsación.","A held key starts repeating sooner and faster. Handy for chatting and editing; it doesn't change the latency of each press."],["Sin retraso al arrancar programas de inicio","No delay for startup programs"],["Los programas que arrancan con Windows (como Medal o Discord) se abren sin la espera que Windows añade al encender.","Programs that start with Windows (like Medal or Discord) open without the wait Windows adds at startup."],["Windows retrasa los programas de inicio unos segundos","Windows delays startup programs by a few seconds"],["Desactivar MPO (solo si tienes parpadeos)","Disable MPO (only if you get flickering)"],["Arregla parpadeos, pantallazos negros o tirones raros que algunas gráficas tienen con juegos en ventana o con Discord y el navegador encima. Si no te pasa, déjalo como está.","Fixes flickering, black screens or odd stutters some graphics cards have with windowed games or with Discord and the browser on top. If it doesn't happen to you, leave it as is."],["Solución conocida para un fallo de algunos drivers","Known fix for a bug in some drivers"],["Windows no sube actualizaciones a otros PC","Windows doesn't upload updates to other PCs"],["Por defecto Windows puede usar tu conexión para enviar trozos de actualizaciones a otros equipos. Así tu subida queda libre para jugar.","By default Windows can use your connection to send pieces of updates to other computers. This keeps your upload free for gaming."],["Optimización de distribución activada por defecto","Delivery Optimization on by default"],["DNS rápido (Cloudflare 1.1.1.1)","Fast DNS (Cloudflare 1.1.1.1)"],["Usa el DNS de Cloudflare en vez del de tu operador. Puede acelerar la carga de webs y launchers; no cambia el ping dentro de las partidas.","Uses Cloudflare's DNS instead of your ISP's. It can speed up loading websites and launchers; it doesn't change in-game ping."],["Sin Recall (capturas de pantalla de la IA)","No Recall (AI screenshots)"],["Impide que Windows haga capturas periódicas de tu pantalla para la función Recall en los PC que la tienen. En los demás no cambia nada.","Stops Windows from taking periodic screenshots of your screen for the Recall feature on PCs that have it. On others nothing changes."],["Detectado: Windows 11 24H2 o posterior","Detected: Windows 11 24H2 or later"],["Borra el archivo hiberfil.sys. El PC se sigue pudiendo suspender igual; solo dejas de poder hibernar y se desactiva el inicio rápido (que a veces da problemas con drivers).","Deletes the hiberfil.sys file. The PC can still sleep as usual; you just can't hibernate anymore and Fast Startup is turned off (it sometimes causes driver problems)."],["Hibernación desactivada por esta app","Hibernation turned off by this app"],["Detectado: hiberfil.sys en el disco","Detected: hiberfil.sys on the disk"],["Actualizador de firmware de DualSense","DualSense firmware updater"],["Accesorios de Xbox","Xbox Accessories"],["Sin ahorro de energía en USB y Bluetooth","No power saving on USB and Bluetooth"],["Windows deja de poder «dormir» el ratón, el teclado, los concentradores USB y el adaptador Bluetooth para ahorrar energía. Evita microcortes, desconexiones y picos de retardo, también en los cascos Bluetooth.","Windows can no longer put the mouse, keyboard, USB hubs and Bluetooth adapter to sleep to save power. Prevents micro-cuts, disconnections and lag spikes, Bluetooth headsets included."],["La búsqueda del menú Inicio y de la barra de tareas solo busca en tu PC: más rápida y sin resultados web de Bing.","Start menu and taskbar search only searches your PC: faster and without Bing web results."],["Sin «Noticias e intereses» en la barra de tareas","No «News and interests» on the taskbar"],["Quita el widget del tiempo y las noticias de la barra de tareas de Windows 10 y el proceso de Edge que lo mantiene cargado en segundo plano.","Removes the weather and news widget from the Windows 10 taskbar and the Edge process that keeps it loaded in the background."],["Detectado: Windows 10","Detected: Windows 10"],["Cortana desactivada","Cortana disabled"],["Desactiva Cortana (Microsoft ya la ha retirado) y su botón en la barra de tareas. La búsqueda de Windows sigue funcionando igual.","Turns off Cortana (Microsoft has already retired it) and its taskbar button. Windows search keeps working the same."],["Sin el botón «Reunirse ahora»","No «Meet Now» button"],["Quita de la barra de tareas el acceso directo a las reuniones de Skype, que Microsoft ya no usa.","Removes the shortcut to Skype meetings from the taskbar, which Microsoft no longer uses."],["Pantalla completa exclusiva clásica en todos los juegos","Classic exclusive fullscreen in all games"],["En Windows 10 las «optimizaciones de pantalla completa» convierten muchos juegos en una ventana sin bordes, lo que puede añadir algo de latencia. Esto fuerza la pantalla completa exclusiva de verdad en todos. Si algún juego da problemas al cambiar de ventana, desactívalo.","On Windows 10, \"fullscreen optimizations\" turn many games into a borderless window, which can add some latency. This forces true exclusive fullscreen in all of them. If a game has trouble when switching windows, turn it off."],["Ajuste habitual en Windows 10 para juegos competitivos","Common Windows 10 setting for competitive games"],["Sincroniza procesador y gráfica para que cada fotograma llegue antes a la pantalla. Es lo que más baja la latencia en CS2 con una NVIDIA.","Syncs CPU and GPU so each frame reaches the screen sooner. It's what lowers latency the most in CS2 with an NVIDIA card."],["Con la sincronización vertical activa, cada fotograma espera al monitor y se nota el retraso al apuntar.","With vertical sync on, each frame waits for the monitor and you feel the delay when aiming."],["Quita la espera al monitor en cada fotograma: menos retraso al apuntar.","Removes the wait for the monitor on each frame: less delay when aiming."],["El motor no prepara fotogramas de más: el coche responde antes al mando o al teclado. Es el ajuste de latencia más importante de Rocket League.","The engine doesn't prepare extra frames: the car responds to the controller or keyboard sooner. It's the most important latency setting in Rocket League."],["One Frame Thread Lag activado","One Frame Thread Lag on"],["Quita la espera al monitor en cada fotograma: menos retraso al controlar el coche.","Removes the wait for the monitor on each frame: less delay when controlling the car."],["Imagen más nítida en los giros rápidos y algún FPS más.","Sharper image in fast turns and a few more FPS."],["Sin desenfoque de movimiento","No motion blur"],["Prioridad de red para tus juegos (QoS)","Network priority for your games (QoS)"],["Marca el tráfico de tus juegos como urgente (DSCP 46, como las videollamadas) para que el router lo deje pasar primero cuando la red está ocupada. Solo tiene efecto si tu router respeta estas marcas (QoS o WMM, habitual en routers Wi-Fi); si no, no cambia nada.","Marks your games' traffic as urgent (DSCP 46, like video calls) so the router lets it through first when the network is busy. It only works if your router honors these marks (QoS or WMM, common on Wi-Fi routers); otherwise nothing changes."],["busca otras redes lo mínimo","scans for other networks as little as possible"],["prefiere la banda de 5 GHz","prefers the 5 GHz band"],["Wi-Fi estable para jugar","Stable Wi-Fi for gaming"],["Modo de renderizado Rendimiento","Performance rendering mode"],["DirectX 12 con el nivel gráfico ligero (ES3.1), lo que Fortnite llama \"Rendimiento\". Es el modo que más FPS da y el que menos carga la CPU en portátiles, a cambio de gráficos más simples.","DirectX 12 with the light graphics level (ES3.1), what Fortnite calls \"Performance\". It's the mode that gives the most FPS and puts the least load on the CPU in laptops, in exchange for simpler graphics."],["Detectado: DirectX 12 con gráficos completos","Detected: DirectX 12 with full graphics"],["Detectado: ya usas el modo Rendimiento","Detected: you already use Performance mode"],["activado + aumento","on + boost"],["Sincroniza CPU y GPU para que cada fotograma llegue a la pantalla lo antes posible. Es lo que más baja la latencia en una tarjeta NVIDIA.","Syncs CPU and GPU so each frame reaches the screen as soon as possible. It's what lowers latency the most on an NVIDIA card."],["Pantalla completa exclusiva","Exclusive fullscreen"],["La pantalla completa real tiene menos latencia que ventana o ventana sin bordes.","True fullscreen has less latency than windowed or borderless."],["Detectado: modo ventana","Detected: windowed mode"],["Detectado: ya en pantalla completa","Detected: already fullscreen"],["Ajusta el tope de FPS a la frecuencia de tu monitor. Con Reflex no hace falta, pero da frametimes más estables y el portátil se calienta menos.","Sets the FPS cap to your monitor's refresh rate. With Reflex it isn't necessary, but it gives more stable frametimes and the laptop runs cooler."],["Prioridad de CPU alta","High CPU priority"],["Obliga a Windows a usar la gráfica dedicada y nunca la integrada.","Forces Windows to use the dedicated graphics card and never the integrated one."],["Detectado: portátil con gráfica integrada + dedicada","Detected: laptop with integrated + dedicated graphics"],["Panel de NVIDIA: máximo rendimiento y baja latencia","NVIDIA panel: maximum performance and low latency"],["Sin optimizaciones de pantalla completa","No fullscreen optimizations"],["Fuerza la pantalla completa exclusiva clásica en este juego DirectX 11. En algunos equipos baja un poco la latencia y en otros no cambia nada: pruébalo y quédate con lo que mejor te vaya.","Forces classic exclusive fullscreen in this DirectX 11 game. On some PCs it lowers latency a little and on others nothing changes: try it and keep whatever works best for you."],["Detectado: juego DirectX 11","Detected: DirectX 11 game"],["Modo Juego siempre activo","Game Mode always on"],["Activa el Modo Juego y añade una tarea que lo reactiva en cada inicio de sesión, para que no se apague solo tras reiniciar.","Turns on Game Mode and adds a task that turns it back on at every sign-in, so it doesn't switch off by itself after restarting."],["Windows a veces lo desactiva solo tras reiniciar","Windows sometimes turns it off by itself after restarting"],["Resolución de temporizador global","Global timer resolution"],["En Windows 11 la herramienta de resolución de temporizador no tiene efecto sin esta opción. Con ella, los frametimes son más estables.","On Windows 11 the timer resolution tool has no effect without this option. With it, frametimes are more stable."],["Detectado: SetTimerResolution arranca con Windows","Detected: SetTimerResolution starts with Windows"],["Prioridad multimedia para juegos","Multimedia priority for games"],["Sube la prioridad de programación de los juegos y quita el límite de red del planificador multimedia de Windows.","Raises the scheduling priority of games and removes the network limit of the Windows multimedia scheduler."],["Valores por defecto de Windows pensados para ofimática","Windows defaults designed for office work"],["Desactivar Integridad de memoria","Turn off Memory integrity"],["Suele dar algunos FPS más y algo menos de latencia, a cambio de menos protección frente a drivers maliciosos. Si un anticheat te la pide, vuelve a activarla aquí.","It usually gives a few more FPS and slightly less latency, in exchange for less protection against malicious drivers. If an anti-cheat asks for it, turn it back on here."],["Detectado: VBS apagado","Detected: VBS off"],["Detectado: virtualización de seguridad (VBS) en marcha","Detected: virtualization-based security (VBS) running"],["Sin grabación en segundo plano de Xbox","No Xbox background recording"],["Evita que Game DVR grabe en segundo plano. Tu programa de clips (Medal, Outplayed, NVIDIA...) sigue grabando igual.","Stops Game DVR from recording in the background. Your clip program (Medal, Outplayed, NVIDIA...) keeps recording as usual."],["Game DVR consume GPU mientras juegas","Game DVR uses the GPU while you play"],["Programación de GPU acelerada por hardware","Hardware-accelerated GPU scheduling"],["La GPU gestiona su propia memoria de vídeo. Necesaria para que Reflex rinda al máximo.","The GPU manages its own video memory. Needed for Reflex to perform at its best."],["Sin \"Mejorar precisión del puntero\"","No \"Enhance pointer precision\""],["Quita la aceleración de ratón de Windows para que el movimiento sea siempre 1:1.","Removes Windows mouse acceleration so movement is always 1:1."],["Afecta a todo el sistema, no solo a un juego","Affects the whole system, not just one game"],["Desactivar Nahimic (audio MSI)","Turn off Nahimic (MSI audio)"],["Se asocia a menudo con tirones y picos de DPC latency. Pierdes sus efectos de sonido; tus cascos funcionan igual.","It's often linked to stutters and DPC latency spikes. You lose its sound effects; your headset works the same."],["Detectado: servicio NahimicService instalado","Detected: NahimicService installed"],["Sin ahorro de energía en el Ethernet","No Ethernet power saving"],["Desactiva Ethernet de consumo eficiente, Ethernet ecológico, Power Saving y Gigabit Lite, que pueden provocar microcortes y picos de ping. La conexión se corta 2-3 s al aplicar.","Turns off Energy-Efficient Ethernet, Green Ethernet, Power Saving and Gigabit Lite, which can cause micro-cuts and ping spikes. The connection drops for 2-3 s when applied."],["Sin moderación de interrupciones","No interrupt moderation"],["Los paquetes se procesan al instante en vez de agruparse: algo menos de latencia de red a cambio de un poco más de CPU. La conexión se corta 2-3 s al aplicar.","Packets are processed instantly instead of being grouped: slightly lower network latency in exchange for a bit more CPU. The connection drops for 2-3 s when applied."],["Edge se precarga al encender aunque no lo uses.","Edge preloads at startup even if you don't use it."],["Microsoft Edge (precarga)","Microsoft Edge (preload)"],["Programa que arranca con Windows.","Program that starts with Windows."],["Detectado en el inicio de Windows","Detected at Windows startup"],["ajustes de los juegos","game settings"],["ajustes de red","network settings"],["Así la CPU y la GPU rinden al 100 %. Juega siempre enchufado.","This way the CPU and GPU run at 100%. Always play plugged in."],["Conectado al cargador","Connected to the charger"],["Con batería el portátil limita mucho la potencia. Enchúfalo antes de jugar.","On battery the laptop limits power a lot. Plug it in before playing."],["Es la pantalla con menos latencia: juega en ella. La pantalla del portátil pasa por la gráfica integrada y añade retardo.","It's the screen with the least latency: play on it. The laptop screen goes through the integrated graphics and adds delay."],["La imagen pasa por la gráfica integrada (Optimus) y añade latencia. Si el programa del fabricante (MSI Center, Armoury Crate...) tiene \"GPU Switch\" / modo solo dedicada, actívalo.","The image goes through the integrated graphics (Optimus) and adds latency. If the manufacturer's software (MSI Center, Armoury Crate...) has \"GPU Switch\" / dedicated-only mode, turn it on."],["Juegas en la pantalla del portátil","You're playing on the laptop screen"],["Con un solo módulo pierdes bastantes FPS en casi todos los juegos. Añadir un segundo módulo igual es la mejora de hardware más rentable.","With a single module you lose quite a few FPS in almost every game. Adding a second identical module is the most cost-effective hardware upgrade."],["RAM en un solo canal","RAM in single channel"],["En los portátiles es normal: el procesador o la BIOS fijan la velocidad máxima y no se puede cambiar.","On laptops this is normal: the processor or BIOS sets the maximum speed and it can't be changed."],["Activa el perfil XMP (Intel) o EXPO (AMD) en la BIOS. Es gratis y da FPS, sobre todo en el 1 % más bajo. Si el PC se vuelve inestable, desactívalo otra vez.","Turn on the XMP (Intel) or EXPO (AMD) profile in the BIOS. It's free and gives FPS, especially in the 1% lows. If the PC becomes unstable, turn it off again."],["Con menos de un 10-15 % libre Windows y las cachés de sombreado van peor. Libera espacio.","With less than 10-15% free, Windows and shader caches work worse. Free up space."],["Suficiente para cachés de sombreado y actualizaciones.","Enough for shader caches and updates."],["El cable de red da un ping mucho más estable.","A network cable gives a much more stable ping."],["Estás jugando por Wi-Fi","You're playing over Wi-Fi"],["Tu tarjeta es Gigabit, pero el enlace con el router se ha negociado a menos velocidad. Casi siempre es el cable (un hilo dañado o un cable antiguo) o el puerto del router: prueba otro cable Cat 5e o Cat 6 y otro puerto. A veces basta con desenchufarlo y volver a enchufarlo. Así tu conexión no pasa de 100 Mbps y el ping sube más cuando la red está ocupada.","Your card is Gigabit, but the link with the router negotiated a lower speed. It's almost always the cable (a damaged wire or an old cable) or the router port: try another Cat 5e or Cat 6 cable and another port. Sometimes unplugging it and plugging it back in is enough. This way your connection can't go above 100 Mbps and ping rises more when the network is busy."],["La mejor opción para un ping estable.","The best option for a stable ping."],["Busca actualizaciones de vez en cuando en la NVIDIA App (instalación limpia).","Check for updates now and then in the NVIDIA App (clean install)."],["La app no modifica tus planes: los Modos solo eligen cuál está activo.","The app doesn't modify your plans: Modes only choose which one is active."],["Si tienes alguno en una carpeta poco habitual, ábrelo y vuelve a escanear: la app también detecta los juegos que están en marcha.","If you have one in an unusual folder, open it and scan again: the app also detects games that are running."],["No se ha encontrado ningún juego competitivo","No competitive games found"],["La prioridad y la gráfica se aplican la próxima vez que lo abras. Los ajustes del archivo de Fortnite necesitan que el juego esté cerrado.","Priority and graphics card apply the next time you open it. Fortnite file settings need the game to be closed."],["Abre Fortnite una vez y vuelve a escanear para ver sus ajustes del juego.","Open Fortnite once and scan again to see its in-game settings."],["No se encontró la configuración de Fortnite","Fortnite settings not found"],["Lo exigen VALORANT (Vanguard), FACEIT y otros anticheats en Windows 11.","Required by VALORANT (Vanguard), FACEIT and other anti-cheats on Windows 11."],["Arranque seguro (Secure Boot) activado","Secure Boot enabled"],["VALORANT y otros anticheats lo exigen en Windows 11. Se activa desde la BIOS/UEFI del PC.","VALORANT and other anti-cheats require it on Windows 11. It's turned on from the PC's BIOS/UEFI."],["Arranque seguro (Secure Boot) desactivado","Secure Boot disabled"],["Windows tiene actualizaciones a medio instalar. Reinicia antes de jugar para que no te pille en mitad de una partida.","Windows has half-installed updates. Restart before playing so it doesn't catch you mid-match."],["Tienes un reinicio pendiente","You have a pending restart"],["Reiniciar de vez en cuando libera memoria y termina las actualizaciones. Ojo: con el inicio rápido de Windows, apagar no cuenta como reiniciar.","Restarting now and then frees memory and finishes updates. Note: with Windows Fast Startup, shutting down doesn't count as restarting."],["Los drivers nuevos suelen traer mejoras para juegos recientes. Mira la página Actualizaciones.","New drivers usually bring improvements for recent games. Check the Updates page."],["Windows lo marca como no saludable. Haz copia de seguridad de lo importante y mira la página Salud del PC.","Windows marks it as unhealthy. Back up anything important and check the PC Health page."],["Le queda poca vida útil. Plantéate cambiarlo y guarda copia de lo importante.","It has little lifespan left. Consider replacing it and back up anything important."],["Dura bastante menos que nueva. Si juegas siempre enchufado, limita la carga al 80 % en el software del portátil.","It lasts much less than when new. If you always play plugged in, limit charging to 80% in the laptop's software."],["Quitar programas de «Inicio de Windows» es lo que más lo acelera.","Removing programs from «Windows startup» is what speeds it up the most."],["Tu Windows 10 no es la última versión (22H2)","Your Windows 10 isn't the latest version (22H2)"],["Windows 10 con actualizaciones de seguridad extendidas","Windows 10 with extended security updates"],["no se ve ninguna actualización reciente","no recent update can be seen"],["Windows 10 sin actualizaciones de seguridad","Windows 10 without security updates"],[" y arranque seguro activo"," and Secure Boot enabled"],["; el arranque seguro se activa en la BIOS","; Secure Boot is turned on in the BIOS"],["Tu PC tiene lo básico para Windows 11","Your PC has the basics for Windows 11"],["Windows 11 lo necesita. En muchos PC viene desactivado en la BIOS (Intel PTT o AMD fTPM): actívalo ahí antes de dar por hecho que no es compatible.","Windows 11 needs it. On many PCs it comes disabled in the BIOS (Intel PTT or AMD fTPM): turn it on there before assuming it isn't compatible."],["No se detecta chip TPM","No TPM chip detected"],["gestión de energía al máximo rendimiento","power management at maximum performance"],["modo de baja latencia activado","low latency mode on"],["Modo Juego","Game Mode"],["Máximo rendimiento y mínima latencia para tus partidas.","Maximum performance and minimum latency for your matches."],["Apps en segundo plano bloqueadas","Background apps blocked"],["Descargas de Windows Update y OneDrive en pausa","Windows Update and OneDrive downloads paused"],["Indexación de búsqueda y SysMain en pausa","Search indexing and SysMain paused"],["Plan de energía: Alto rendimiento","Power plan: High performance"],["Pantalla del portátil a su frecuencia máxima","Laptop screen at its maximum refresh rate"],["Modo Trabajo","Work Mode"],["Windows ágil y completo: todo lo útil del día a día funcionando.","Snappy, complete Windows: everything useful for everyday work running."],["Apps en segundo plano permitidas (notificaciones y sincronización)","Background apps allowed (notifications and sync)"],["Búsqueda de Windows y SysMain activos","Windows Search and SysMain on"],["Plan de energía: Equilibrado","Power plan: Balanced"],["Batería","Battery"],["Ahorro de batería","Battery Saver"],["Más horas lejos del enchufe, con menos consumo y menos calor.","More hours away from the outlet, with lower power use and less heat."],["Pantalla del portátil a 60 Hz","Laptop screen at 60 Hz"],["Plan de energía: Equilibrado con máxima eficiencia","Power plan: Balanced with maximum efficiency"],["Creación","Creation"],["Modo Creación","Creation Mode"],["Toda la potencia para editar, renderizar o hacer streaming, sin cerrar ninguno de tus programas.","All the power for editing, rendering or streaming, without closing any of your programs."],["Modo Silencio","Quiet Mode"],["Menos ruido y temperatura: el procesador no apura al máximo. Ideal para trabajar, ver series o dejar el PC descargando.","Less noise and heat: the processor doesn't push to the max. Ideal for working, watching shows or leaving the PC downloading."],["Apps en segundo plano permitidas","Background apps allowed"],["crear contenido","creating content"],["navegar y ver series","browsing and watching shows"],["trabajar o estudiar","working or studying"],["jugar en competitivo","competitive gaming"],["jugar por diversión","casual gaming"],["Sin perfil","No profile"],["uso general","general use"],["Portátil","Laptop"],["Para navegar, ver series y el día a día: todo funcionando, sin gastar de más.","For browsing, watching shows and everyday use: everything running, without wasting power."],["Modo Diario","Everyday Mode"],["Cierra los programas que elijas","Closes the programs you choose"],["No se cierra ningún programa: OBS, editores y grabación siguen igual","No program is closed: OBS, editors and recording keep running"],["Búsqueda de Windows y SysMain activos (para tus archivos y proyectos)","Windows Search and SysMain on (for your files and projects)"],["Teams (clásico)","Teams (classic)"],["· Windows está instalando una actualización: no se pausan las descargas para no interrumpirla","· Windows is installing an update: downloads aren't paused so it isn't interrupted"],["✓ Descargas: no había ninguna en marcha","✓ Downloads: none were running"],["✓ Descargas reanudadas","✓ Downloads resumed"],["· No encontré tu plan de alto rendimiento; el plan se deja como está","· Couldn't find your high performance plan; the plan is left as is"],["máxima eficiencia","maximum efficiency"],["· El perfil de energía no se pudo cambiar en este equipo","· The power profile couldn't be changed on this computer"],["Indexación de búsqueda","Search indexing"],["la dirección del canal tiene que empezar por https://","the channel address has to start with https://"],["el version.json no tiene version, url y sha256","the version.json doesn't have version, url and sha256"],["la descarga tiene que ser https","the download has to be https"],["la huella del archivo no coincide con la del version.json (descarga dañada o manipulada)","the file's fingerprint doesn't match the version.json (damaged or tampered download)"],["la versión del script no coincide con la anunciada","the script version doesn't match the announced one"],["Miki Tweaks - publicar","Miki Tweaks - publish"],[". Ábrela y mira la página Actualizaciones.",". Open it and check the Updates page."],["todo al día","all up to date"],["Abrir Miki Tweaks","Open Miki Tweaks"],["Quitar el icono hasta el próximo inicio","Remove the icon until next startup"],["sin modo","no mode"],["Escanea y optimiza el PC para juegos competitivos","Scans and optimizes the PC for competitive games"],["Optimiza tu PC para jugar en competitivo.","Optimize your PC for competitive gaming."],["Analiza tu hardware, tu configuración de Windows y tus juegos, y te propone solo los ajustes que tienen sentido en tu equipo. Todo se puede deshacer.","It analyzes your hardware, your Windows settings and your games, and suggests only the settings that make sense on your computer. Everything can be undone."],["Escanear mi PC","Scan my PC"],["Tarda unos 15 segundos","Takes about 15 seconds"],["Modo rápido","Quick mode"],["No se toca","Never touched"],["Medal, Riot Vanguard, tus planes de energía, Xbox, Microsoft Store, Defender ni Windows Update.","Medal, Riot Vanguard, your power plans, Xbox, Microsoft Store, Defender or Windows Update."],["Al usar Miki Tweaks aceptas que cambie ajustes de Windows bajo tu responsabilidad. Todo se puede deshacer y nada se toca sin que lo marques.","By using Miki Tweaks you accept that it changes Windows settings at your own risk. Everything can be undone and nothing is touched unless you select it."],["Analizando tu PC","Analyzing your PC"],["Volver a escanear","Scan again"],["Puntuación de tu PC","Your PC score"],["Buscar en esta sección","Search this section"],["Marca todos los recomendados de esta sección","Select all recommended settings in this section"],["Deja esta sección como está ahora en tu PC","Leave this section as it is now on your PC"],["Aplicar cambios","Apply changes"],["Reiniciar ahora","Restart now"],["Impacto alto","High impact"],["Impacto medio","Medium impact"],["Impacto bajo","Low impact"],["Requiere reinicio","Requires restart"],["Ya estaba así antes de usar la app","It was already like this before using the app"],["OPCIONALES  ·  TIENEN ALGUNA CONTRAPARTIDA","OPTIONAL  ·  WITH SOME TRADE-OFF"],["DENTRO DEL JUEGO  ·  REVÍSALO EN SUS AJUSTES","IN THE GAME  ·  CHECK IT IN ITS SETTINGS"],["de 100","out of 100"],["Puntuación de optimización","Optimization score"],["Aplicar recomendados","Apply recommended"],["Revisar ajustes","Review settings"],["Liberar espacio","Free up space"],["Cambiar de modo","Change mode"],["Medir FPS","Measure FPS"],["TUS JUEGOS","YOUR GAMES"],["Todo optimizado","Fully optimized"],["TU EQUIPO","YOUR COMPUTER"],["Pantalla del portátil (integrada)","Laptop screen (integrated)"],["Gráfica","Graphics"],["Pantalla principal","Main display"],["Energía","Power"],["DIAGNÓSTICO","DIAGNOSTICS"],["Aún no hay actividad en esta sesión.","No activity in this session yet."],["No encontré tu gráfica en el catálogo de NVIDIA","Couldn't find your graphics card in NVIDIA's catalog"],["NVIDIA no devolvió ningún driver","NVIDIA didn't return any driver"],["DRIVER DE LA GRÁFICA","GRAPHICS DRIVER"],["Al instalarlo, elige \"Instalación personalizada\" y marca \"Instalación limpia\".","When installing, choose \"Custom installation\" and check \"Perform a clean installation\"."],["Comprobar otra vez","Check again"],["Actualizaciones de Windows","Windows updates"],["Busca las actualizaciones pendientes: seguridad, calidad y drivers que Windows considera necesarios.","Looks for pending updates: security, quality and drivers that Windows considers necessary."],["Abrir Windows Update","Open Windows Update"],["Buscando el último driver en nvidia.com...","Looking for the latest driver on nvidia.com..."],["Para tu gráfica, lo más fiable es la herramienta oficial del fabricante, que detecta el driver exacto.","For your graphics card, the most reliable option is the manufacturer's official tool, which detects the exact driver."],["Abrir web oficial","Open official website"],["No se pudo comprobar ahora (sin conexión o la web de NVIDIA no respondió).","Couldn't check right now (no connection or NVIDIA's website didn't respond)."],["Abrir web de NVIDIA","Open NVIDIA website"],["Buscando actualizaciones... puede tardar uno o dos minutos.","Looking for updates... it can take a minute or two."],["Buscar otra vez","Search again"],["✓ Windows está al día.","✓ Windows is up to date."],["Windows Update: al día","Windows Update: up to date"],["Descargando e instalando... puede tardar varios minutos. No apagues el PC.","Downloading and installing... it can take several minutes. Don't turn off the PC."],["Windows Update: instalando las actualizaciones necesarias...","Windows Update: installing required updates..."],["Terminó con errores; ábrelo en Windows Update para ver el detalle.","It finished with errors; open Windows Update to see the details."],["✓ No había nada pendiente.","✓ Nothing was pending."],["Archivos temporales","Temporary files"],["Temporales de Windows y de tus programas. Solo se borran los que llevan más de un día sin usarse.","Temporary files from Windows and your programs. Only those unused for more than a day are deleted."],["Descargas de Windows Update","Windows Update downloads"],["Instaladores de actualizaciones que ya se aplicaron. Windows los vuelve a descargar si hiciera falta.","Installers for updates that are already applied. Windows downloads them again if needed."],["Optimización de distribución","Delivery Optimization"],["Copias de actualizaciones que Windows guarda para compartir con otros PC.","Copies of updates Windows keeps to share with other PCs."],["Restos de instaladores de drivers","Driver installer leftovers"],["Carpetas que dejan los instaladores de NVIDIA y AMD al descomprimirse (pueden ocupar varios GB).","Folders left by NVIDIA and AMD installers when they unpack (they can take several GB)."],["Informes de errores y volcados","Error reports and dumps"],["Informes de fallos y volcados de memoria de cuelgues antiguos. No los necesitas salvo para depurar un problema concreto.","Crash reports and memory dumps from old crashes. You don't need them unless you're debugging a specific problem."],["Caché de miniaturas","Thumbnail cache"],["Vistas previas de fotos y vídeos del Explorador. Se regeneran solas (las carpetas con muchas fotos tardarán un poco la primera vez).","Explorer previews of photos and videos. They regenerate on their own (folders with lots of photos will take a moment the first time)."],["Caché de sombreadores (shaders)","Shader cache"],["Útil después de actualizar el driver o si un juego da tirones raros. Las primeras partidas tendrán algún tirón mientras se vuelve a generar.","Useful after updating the driver or if a game has odd stutters. The first matches will stutter a bit while it rebuilds."],["Papelera de reciclaje","Recycle Bin"],["Vacía la papelera. Revisa antes que no haya nada que quieras recuperar.","Empties the Recycle Bin. Check first that there's nothing you want to recover."],["Limpieza profunda de componentes de Windows","Deep cleanup of Windows components"],["Elimina versiones antiguas de componentes que dejan las actualizaciones (DISM). Puede tardar 5-15 minutos; el espacio que libera no se puede calcular antes.","Removes old versions of components that updates leave behind (DISM). It can take 5-15 minutes; the space it frees can't be calculated beforehand."],["Espacio que puedes liberar","Space you can free up"],["OPCIONAL  ·  MÍRALO ANTES DE MARCARLO","OPTIONAL  ·  CHECK IT BEFORE SELECTING"],["Midiendo cuánto ocupa cada cosa...","Measuring how much each thing takes up..."],["· Descargas de Windows Update: se salta porque hay una instalación en marcha","· Windows Update downloads: skipped because an installation is in progress"],["Comprobando cuánto se ha liberado...","Checking how much was freed..."],["Temperatura de la gráfica","Graphics card temperature"],["Memoria RAM","RAM"],["Ping a internet (1.1.1.1)","Internet ping (1.1.1.1)"],["Resolución del temporizador","Timer resolution"],["LO QUE MÁS PROCESADOR USA AHORA","WHAT'S USING THE MOST CPU RIGHT NOW"],["Alto: revisa tu conexión","High: check your connection"],["Sin respuesta","No response"],["Sin conexión a internet","No internet connection"],["La de Windows por defecto","Windows default"],["Buena precisión","Good precision"],["Alta precisión: ideal para jugar","High precision: ideal for gaming"],["TU PERFIL","YOUR PROFILE"],["Cambiar perfil","Change profile"],["Decide qué modos tienes y qué ajustes se te recomiendan. Cámbialo si usas el equipo de otra forma.","Decides which modes you have and which settings are recommended. Change it if you use the computer differently."],["Crea un punto de restauración de Windows antes de cada tanda de cambios. Windows solo guarda uno cada 24 horas.","Creates a Windows restore point before each batch of changes. Windows only keeps one every 24 hours."],["Punto de restauración antes de aplicar","Restore point before applying"],["Ajuste: punto de restauración antes de aplicar desactivado","Setting: restore point before applying turned off"],["Ajuste: punto de restauración antes de aplicar activado","Setting: restore point before applying turned on"],["Crear ahora","Create now"],["Crear un punto de restauración ahora","Create a restore point now"],["Una copia del estado de Windows a la que volver desde «Restaurar sistema» si algo fallara.","A copy of Windows' state to go back to from «System Restore» if something went wrong."],["✓ Punto de restauración creado","✓ Restore point created"],["✓ Creado","✓ Created"],["No se pudo","Couldn't do it"],["Deshacer todos los cambios de la app","Undo all the app's changes"],["Deshacer todo","Undo everything"],["¿Seguro que quieres deshacer todos los ajustes que ha cambiado la app en este PC?","Are you sure you want to undo all the settings the app has changed on this PC?"],["Deshacer todos los cambios","Undo all changes"],["LLEVAR TU CONFIGURACIÓN A OTRO PC","TAKE YOUR SETUP TO ANOTHER PC"],["Guardar mi selección","Save my selection"],["Guarda qué ajustes tienes activos y tu modo en perfil.json: junto a la app (en el pen si la abriste desde ahí) y en Documentos.","Saves which settings you have on and your mode to perfil.json: next to the app (on the USB stick if you opened it from there) and in Documents."],["Guardar perfil","Save profile"],["No hay ningún perfil.json junto a la app ni en Documentos. Guarda uno en tu PC y cópialo al pen.","There's no perfil.json next to the app or in Documents. Save one on your PC and copy it to the USB stick."],["Cargar perfil","Load profile"],["Cargar un perfil","Load a profile"],["Elige el color de acento: botones, interruptores, gráficas y puntuación.","Choose the accent color: buttons, switches, charts and score."],["Color de la app","App color"],["AVISOS E INFORMES","NOTIFICATIONS AND REPORTS"],["Junto al reloj: cambia de modo con clic derecho, abre la app con doble clic y muestra la temperatura de la gráfica al pasar el ratón. Arranca solo al iniciar sesión.","Next to the clock: switch modes with a right-click, open the app with a double-click and see the graphics card temperature on hover. Starts on its own when you sign in."],["Icono en la bandeja del sistema","System tray icon"],["Icono en la bandeja activado","Tray icon turned on"],["✓ Icono en la bandeja activado","✓ Tray icon turned on"],["↺ Icono en la bandeja desactivado","↺ Tray icon turned off"],["Cada sábado comprueba en segundo plano si hay un driver NVIDIA nuevo o actualizaciones de Windows pendientes, y te avisa con una notificación. Si todo está al día, no molesta.","Every Saturday it checks in the background for a new NVIDIA driver or pending Windows updates, and lets you know with a notification. If everything is up to date, it stays quiet."],["Aviso semanal de drivers y actualizaciones","Weekly driver and update check"],["✓ Aviso semanal activado (sábados a las 18:00)","✓ Weekly check turned on (Saturdays at 18:00)"],["↺ Aviso semanal desactivado","↺ Weekly check turned off"],["Probar ahora","Test now"],["Todo al día: driver y Windows actualizados.","All up to date: driver and Windows updated."],["Exportar informe","Export report"],["Exportar informe del PC","Export PC report"],["Crea en el escritorio un archivo de texto con tu equipo, diagnóstico, periféricos, salud del hardware y todos los ajustes. Útil para pedir ayuda o guardarlo.","Creates a text file on the desktop with your computer, diagnostics, peripherals, hardware health and all settings. Useful for asking for help or keeping a record."],["ACTUALIZACIONES DE LA APP","APP UPDATES"],["Buscar ahora","Check now"],["Canal (dirección https de un version.json)","Channel (https address of a version.json)"],["Crea en el escritorio la carpeta «Miki Tweaks - publicar» con el script y su version.json para subirlos al canal","Creates the «Miki Tweaks - publicar» folder on the desktop with the script and its version.json to upload to the channel"],["Preparar publicación","Prepare release"],["La dirección tiene que empezar por https://","The address has to start with https://"],["Canal de actualizaciones guardado","Update channel saved"],["DATOS Y ACERCA DE","DATA AND ABOUT"],["Abrir carpeta","Open folder"],["Carpeta de datos","Data folder"],["Atajos de teclado","Keyboard shortcuts"],["F5: volver a escanear  ·  Ctrl+F: buscar en la sección  ·  Esc: cerrar el aviso de cambios aplicados  ·  Doble clic en la barra de título: maximizar.","F5: scan again  ·  Ctrl+F: search the section  ·  Esc: close the applied changes notice  ·  Double-click the title bar: maximize."],["Web del proyecto","Project website"],["Apoyar el proyecto","Support the project"],["Miki Tweaks cambia ajustes de Windows, de tus juegos y de tus dispositivos. Úsala bajo tu responsabilidad: antes de aplicar crea un punto de restauración, cada ajuste se puede deshacer y nada se toca sin que lo marques. La mejora depende de cada PC y no se garantiza una cifra concreta: mídela tú mismo con el Benchmark.","Miki Tweaks changes settings in Windows, your games and your devices. Use it at your own risk: it creates a restore point before applying, every setting can be undone and nothing is touched unless you select it. The improvement depends on each PC and no specific figure is guaranteed: measure it yourself with the Benchmark."],["Aviso de uso","Terms of use"],["Sin canal configurado. Si subes la app a internet (por ejemplo a GitHub), pon abajo la dirección de su version.json y todas las copias avisarán y se actualizarán solas.","No channel set up. If you upload the app to the internet (for example to GitHub), put the address of its version.json below and every copy will notify and update itself."],["Comprueba si hay una versión nueva cada vez que abres la app.","Checks for a new version every time you open the app."],["Descargando y comprobando...","Downloading and checking..."],["No se pudo iniciar el test en este equipo.","The test couldn't start on this computer."],["Mueve el ratón en círculos rápidos y amplios durante 6 segundos...","Move the mouse in fast, wide circles for 6 seconds..."],["Repetir test","Repeat test"],["No se ha detectado movimiento suficiente. Repite el test moviendo el ratón sin parar.","Not enough movement detected. Repeat the test moving the mouse without stopping."],["TUS PERIFÉRICOS","YOUR PERIPHERALS"],["Integrado en el portátil: se actualiza con la BIOS y Windows Update.","Built into the laptop: it updates with the BIOS and Windows Update."],["Marca no reconocida: busca el software oficial con el botón.","Brand not recognized: look for the official software with the button."],["Buscar firmware oficial","Search for official firmware"],["TEST DE POLLING RATE DEL RATÓN","MOUSE POLLING RATE TEST"],["¿A cuántos Hz va de verdad tu ratón?","How many Hz does your mouse really run at?"],["Muchos ratones vienen a 500 Hz de fábrica o se resetean tras una actualización. Pulsa «Iniciar test» y mueve el ratón en círculos rápidos.","Many mice ship at 500 Hz or reset after an update. Press «Start test» and move the mouse in fast circles."],["Iniciar test","Start test"],["Sin fecha","No date"],["Buscar BIOS oficial","Search for official BIOS"],["Las BIOS nuevas suelen mejorar estabilidad, compatibilidad y a veces temperaturas. Se instalan solo con la herramienta oficial del fabricante y con el cargador puesto.","New BIOS versions usually improve stability, compatibility and sometimes temperatures. Install them only with the manufacturer's official tool and with the charger plugged in."],["Buen estado","Good condition"],["Con problemas","Has problems"],["Windows no da datos SMART de este disco.","Windows doesn't provide SMART data for this disk."],["Haz copia de seguridad de lo importante cuanto antes.","Back up anything important as soon as possible."],["Para cuidarla: si juegas siempre enchufado, activa en el programa del fabricante (MSI Center, Armoury Crate, Lenovo Vantage...) el límite de carga al 80 %.","To look after it: if you always play plugged in, turn on the 80% charge limit in the manufacturer's software (MSI Center, Armoury Crate, Lenovo Vantage...)."],["Batería del portátil","Laptop battery"],["Rápido","Fast"],["Quitar programas de la sección «Inicio de Windows» es lo que más lo acelera.","Removing programs from the «Windows startup» section is what speeds it up the most."],["Reparar ahora","Repair now"],["Comprueba y repara los archivos del sistema con las herramientas oficiales de Microsoft (DISM y SFC). Útil si notas fallos raros, cuelgues o errores. Tarda entre 10 y 30 minutos y puedes seguir usando el PC.","Checks and repairs system files with Microsoft's official tools (DISM and SFC). Useful if you notice odd failures, freezes or errors. It takes 10 to 30 minutes and you can keep using the PC."],["Reparar Windows","Repair Windows"],["Se van a comprobar y reparar los archivos de Windows (DISM + SFC). Tarda entre 10 y 30 minutos. ¿Empezar?","Windows files will be checked and repaired (DISM + SFC). It takes 10 to 30 minutes. Start?"],["Reparando... (no apagues el PC)","Repairing... (don't turn off the PC)"],["Reparar Windows: DISM /RestoreHealth y SFC /scannow en marcha...","Repair Windows: DISM /RestoreHealth and SFC /scannow running..."],["Terminado con avisos","Finished with warnings"],["✓ Terminado","✓ Finished"],["Reparación terminada: Windows está en buen estado o se ha reparado. Reinicia cuando puedas.","Repair finished: Windows is in good condition or has been repaired. Restart when you can."],["Europa · París","Europe · Paris"],["Europa · Fráncfort","Europe · Frankfurt"],["Europa · Irlanda","Europe · Ireland"],["Europa · Estocolmo","Europe · Stockholm"],["EE. UU. · Oeste","US · West"],["EE. UU. · Este","US · East"],["no hay respuesta de internet ahora mismo.","there's no internet response right now."],["la conexión no responde de forma estable ni siquiera en reposo.","the connection doesn't respond steadily even at rest."],["los servidores de prueba de Cloudflare te han puesto un límite temporal por hacer varios tests seguidos. Espera unos 10 minutos y repítelo.","Cloudflare's test servers have temporarily limited you for running several tests in a row. Wait about 10 minutes and try again."],["no se pudo cargar la conexión con los servidores de prueba (puede que tu red los bloquee).","couldn't load the connection with the test servers (your network may block them)."],["tu red no deja hacer este diagnóstico (bloquea los pings). Usa la medición de latencia de Rendimiento en vivo.","your network doesn't allow this diagnosis (it blocks pings). Use the latency measurement in Live performance."],["El servidor de destino no responde","The destination server isn't responding"],["No se ha podido medir la latencia final. Prueba con otra región o vuelve a intentarlo en un rato.","The final latency couldn't be measured. Try another region or try again in a while."],["Los paquetes ya se pierden entre tu PC y el router. Por Wi-Fi: acércate al router, usa la banda de 5 GHz o, mejor, un cable. Por cable: prueba otro cable u otro puerto y reinicia el router.","Packets are already lost between your PC and the router. On Wi-Fi: move closer to the router, use the 5 GHz band or, better, a cable. On cable: try another cable or port and restart the router."],["Algunos saltos intermedios no contestan a todos los pings: es normal (los routers de internet dan poca prioridad a los pings) y no afecta a tu partida, porque al destino llega todo.","Some intermediate hops don't answer every ping: that's normal (internet routers give pings low priority) and it doesn't affect your match, because everything reaches the destination."],["Con una ruta así, una app tipo ExitLag apenas te mejoraría el ping.","With a route like this, an app like ExitLag would barely improve your ping."],["Ping con la conexión ocupada (bufferbloat)","Ping with the connection busy (bufferbloat)"],["La causa más común de los picos de lag en casa: alguien descarga, ve una serie o sube fotos y tu ping se dispara. Este test mide tu ping en reposo y con la conexión a tope, y te dice si tu router lo gestiona bien. En fibra rápida usa hasta 1 GB de datos: no lo hagas con datos móviles.","The most common cause of lag spikes at home: someone downloads, watches a show or uploads photos and your ping shoots up. This test measures your ping at rest and with the connection maxed out, and tells you whether your router handles it well. On fast fiber it uses up to 1 GB of data: don't run it on mobile data."],["Hacer el test","Run the test"],["Midiendo durante unos 25 segundos: primero en reposo, luego descargando y después subiendo a tope. Mientras tanto, no uses internet en este PC.","Measuring for about 25 seconds: first at rest, then downloading and then uploading at full speed. Meanwhile, don't use the internet on this PC."],["error desconocido","unknown error"],["sin medir","not measured"],["En reposo","At rest"],["Tu router gestiona muy bien el tráfico: aunque alguien en casa descargue o vea vídeos, tu ping apenas sube. Si notas lag, no viene de aquí: mira la ruta hasta el servidor más abajo.","Your router handles traffic very well: even if someone at home downloads or watches videos, your ping barely rises. If you notice lag, it doesn't come from here: check the route to the server below."],["Tu ping sube algo cuando la conexión está ocupada. Si notas tirones cuando otros usan internet, activa QoS o SQM en tu router (o pide a los demás que pausen las descargas grandes mientras juegas).","Your ping rises a bit when the connection is busy. If you notice stutters when others use the internet, turn on QoS or SQM on your router (or ask others to pause big downloads while you play)."],["Cuando la conexión está ocupada tu ping se dispara: esta es la causa típica de los picos de lag cuando alguien ve una serie, descarga juegos o sube fotos. Solución: en la configuración del router, activa «QoS», «SQM» o «Smart Queue» y limita la velocidad a un 90 % de la que tienes contratada. Si tu router no lo tiene, juega por cable y activa «Pausar descargas mientras juegas» en Modos.","When the connection is busy your ping shoots up: this is the typical cause of lag spikes when someone watches a show, downloads games or uploads photos. Fix: in the router settings, turn on «QoS», «SQM» or «Smart Queue» and limit the speed to 90% of your plan. If your router doesn't have it, play on cable and turn on «Pause downloads while gaming» in Modes."],[" (medido por TCP porque tu red bloquea los pings)"," (measured over TCP because your network blocks pings)"],["¿Dónde se pierde tu conexión?","Where is your connection failing?"],["Sigue el camino de tus paquetes salto a salto hasta una región de servidores y te dice si el problema está en tu casa, en tu operador o más lejos (donde ya no depende de ti).","It follows your packets hop by hop to a server region and tells you whether the problem is at your home, at your ISP or further away (where it no longer depends on you)."],["Analizar ruta","Analyze route"],["Analizar otra vez","Analyze again"],[" (medido por TCP)"," (measured over TCP)"],["Sin respuesta (normal en algunos routers)","No response (normal for some routers)"],["Latencia a las regiones de servidores","Latency to server regions"],["Mide la latencia, la estabilidad (jitter) y la pérdida de paquetes hasta los centros de datos donde se alojan muchos juegos online.","Measures latency, stability (jitter) and packet loss to the data centers where many online games are hosted."],["Medir conexión","Measure connection"],["Midiendo... tarda unos 15 segundos.","Measuring... it takes about 15 seconds."],["Medir otra vez","Measure again"],["Latencia media · jitter (variación) · pérdida. Para jugar: menos de 50 ms, jitter bajo y 0 % de pérdida.","Average latency · jitter (variation) · loss. For gaming: under 50 ms, low jitter and 0% loss."],["PERIFÉRICOS","PERIPHERALS"],[" (opcional)"," (optional)"],["Informe guardado en el escritorio","Report saved to the desktop"],["Sin modo elegido","No mode selected"],["Se registraron muy pocos fotogramas. ¿Estaba el juego en primer plano y en partida?","Very few frames were recorded. Was the game in the foreground and in a match?"],["PresentMon no devolvió tiempos de fotograma válidos.","PresentMon didn't return valid frame times."],["PresentMon no guardó datos. Comprueba que el juego estaba abierto y en primer plano; algún anticheat puede bloquear la medición.","PresentMon didn't save data. Check that the game was open and in the foreground; some anti-cheats can block the measurement."],["no encontré la versión de consola en GitHub","couldn't find the console version on GitHub"],["la firma digital no es de Intel; descarga descartada por seguridad","the digital signature isn't Intel's; download discarded for safety"],["Medición de FPS y latencia","FPS and latency measurement"],["Mide antes y después de aplicar los ajustes","Measure before and after applying the settings"],["Elige juego y duración, pulsa Empezar y entra en partida o en el campo de tiro. La medición empieza sola cuando el juego está abierto, con un aviso sonoro al empezar y al terminar.","Choose the game and duration, press Start and get into a match or the practice range. The measurement starts by itself when the game is open, with a sound at the start and at the end."],["DURACIÓN","DURATION"],["NOMBRE DE LA MEDICIÓN","MEASUREMENT NAME"],["Empezar medición","Start measurement"],["No se ha detectado ningún juego compatible en este PC.","No compatible game was detected on this PC."],["Antes de los ajustes","Before the settings"],["Después de los ajustes","After the settings"],["· PresentMon no tenía una firma válida de Intel: se vuelve a descargar","· PresentMon didn't have a valid Intel signature: downloading it again"],["Descargando PresentMon (menos de 1 MB) desde el GitHub oficial de Intel y comprobando su firma...","Downloading PresentMon (under 1 MB) from Intel's official GitHub and checking its signature..."],["Juego detectado. Ponte en la escena que quieras medir: la medición empieza en unos segundos.","Game detected. Go to the scene you want to measure: the measurement starts in a few seconds."],["Midiendo... juega con normalidad y no salgas del juego hasta oír el aviso.","Measuring... play normally and don't leave the game until you hear the sound."],["Analizando los fotogramas...","Analyzing the frames..."],["Medición cancelada.","Measurement canceled."],["Medición","Measurement"],["✓ Medición guardada. Aplica ajustes y vuelve a medir con la misma escena para ver la diferencia.","✓ Measurement saved. Apply settings and measure again in the same scene to see the difference."],["Medición guardada","Measurement saved"],["FPS medios","Average FPS"],["1 % más bajo","1% lows"],["Lo que notas en los tirones","What you notice in stutters"],["Los peores momentos","The worst moments"],["0,1 % más bajo","0.1% lows"],["Del ratón a la pantalla","From mouse to screen"],["Del fotograma a la pantalla","From frame to screen"],["Variación: ","Variation: "],["Hay tirones frecuentes: prueba a limpiar la caché de sombreadores (Caché y temporales), revisa la temperatura en Rendimiento en vivo y cierra lo que no uses.","There are frequent stutters: try clearing the shader cache (Cache & temp files), check the temperature in Live performance and close what you don't use."],["COMPARAR CON","COMPARE WITH"],["Medición borrada del historial","Measurement deleted from history"],["Antes y después","Before and after"],["Tirones por minuto","Stutters per minute"],["Latencia (ms)","Latency (ms)"],["Después","After"],["Imagen guardada en Imágenes > Miki Tweaks y copiada: pégala en Discord o súbela a TikTok o Instagram.","Image saved in Pictures > Miki Tweaks and copied: paste it in Discord or upload it to TikTok or Instagram."],["Diferencia pequeña: dentro de lo que varía entre partidas. Repite la medición para confirmarlo.","Small difference: within what varies between matches. Repeat the measurement to confirm it."],["Ha ido a peor: revisa si la escena era la misma o deshaz los últimos cambios.","It got worse: check that the scene was the same or undo the latest changes."],["Mejora clara respecto a la medición elegida.","Clear improvement over the selected measurement."],["Variación (ms)","Variation (ms)"],["Modos para tu perfil: ","Modes for your profile: "],["Modo activo","Active mode"],["Cambio automático","Automatic switching"],["Al desenchufar el cargador pasa a Ahorro de batería y, al volver a enchufarlo, recupera el modo que tenías. También mantiene tu modo después de reiniciar.","When you unplug the charger it switches to Battery Saver and, when you plug it back in, it restores the mode you had. It also keeps your mode after restarting."],["✓ Cambio automático de modo activado","✓ Automatic mode switching turned on"],["↺ Cambio automático de modo desactivado","↺ Automatic mode switching turned off"],["Modo Juego automático al abrir un juego","Automatic Game Mode when you open a game"],["En cuanto abres uno de tus juegos se activa el Modo Juego, y al cerrarlo vuelve solo al modo que tenías. Funciona en segundo plano con un consumo mínimo.","As soon as you open one of your games, Game Mode turns on, and when you close it, it goes back to the mode you had. It runs in the background with minimal resource use."],["✓ Modo Juego automático activado","✓ Automatic Game Mode turned on"],["Modo Juego automático activado","Automatic Game Mode turned on"],["↺ Modo Juego automático desactivado","↺ Automatic Game Mode turned off"],["Modo Juego automático desactivado","Automatic Game Mode turned off"],["Cerrar programas al activar el Modo Juego","Close programs when Game Mode turns on"],["Marca los que quieres que se cierren solos para liberar procesador, memoria y red. Los navegadores se cierran como si lo hicieras tú y recuperan sus pestañas al abrirlos.","Select the ones you want closed automatically to free up CPU, memory and network. Browsers close as if you did it yourself and restore their tabs when you open them."],["Cerrar ahora","Close now"],["  ·  abierto","  ·  open"],["Ahora mismo no hay ninguno abierto.","None are open right now."],["Programas marcados cerrados","Selected programs closed"],["Pausar descargas mientras juegas","Pause downloads while gaming"],["Al activar el Modo Juego se pausan Windows Update, la optimización de distribución y OneDrive para que no te quiten ancho de banda ni provoquen picos de ping. Vuelven solas al cambiar de modo o al cerrar el juego. Steam y Epic ya pausan sus descargas durante las partidas.","When Game Mode turns on, Windows Update, Delivery Optimization and OneDrive are paused so they don't take your bandwidth or cause ping spikes. They resume by themselves when you switch modes or close the game. Steam and Epic already pause their downloads during matches."],["Tarda unos segundos; la pantalla puede parpadear un momento.","It takes a few seconds; the screen may flicker for a moment."],["Hecho, con algún aviso","Done, with some warnings"],["Puedes cambiar de modo cuando quieras.","You can switch modes whenever you want."],["Hecho, con algún aviso (míralo en el Registro)","Done, with some warnings (check the Log)"],["Cambia el PC entero de un clic según lo que vayas a hacer. Puedes volver a cualquier modo cuando quieras.","Change the whole PC with one click depending on what you're going to do. You can go back to any mode whenever you want."],["Inicio de Windows","Windows startup"],["Procesador, gráfica, temperatura, memoria y conexión en tiempo real.","Processor, graphics card, temperature, memory and connection in real time."],["Rendimiento en vivo","Live performance"],["Seguridad, perfiles para llevar tu configuración a otro PC y datos de la app.","Safety, profiles to take your setup to another PC and app data."],["Tu ratón, teclado, mandos y audio: marca, software oficial, firmware y test de polling rate.","Your mouse, keyboard, controllers and audio: brand, official software, firmware and polling rate test."],["BIOS, discos, batería y arranque de Windows, más una reparación del sistema con las herramientas de Microsoft.","BIOS, disks, battery and Windows startup, plus a system repair with Microsoft's tools."],["Salud del PC","PC Health"],["Mide FPS, estabilidad y latencia con PresentMon de Intel, y compara antes y después de aplicar los ajustes.","Measures FPS, stability and latency with Intel's PresentMon, and compares before and after applying the settings."],["El driver de tu gráfica y las actualizaciones de Windows, comprobados en directo cada vez que abres la app.","Your graphics driver and Windows updates, checked live every time you open the app."],["Caché y temporales","Cache & temp files"],["Libera espacio borrando lo que Windows, los drivers y los juegos acumulan y ya no necesitan.","Frees up space by deleting what Windows, drivers and games pile up and no longer need."],["Quita lo que Windows trae y no necesitas para jugar. Nunca se tocan Xbox, Microsoft Store, Defender, Windows Update ni las funciones de desarrollo (Hyper-V, WSL, Docker).","Removes what Windows ships with that you don't need for gaming. Xbox, Microsoft Store, Defender, Windows Update and developer features (Hyper-V, WSL, Docker) are never touched."],["Limpieza de Windows","Windows Cleanup"],["Cierra Fortnite antes de aplicar sus ajustes; se guarda una copia de tu configuración original.","Close Fortnite before applying its settings; a copy of your original settings is saved."],["Ajustes del sistema que ayudan a todos tus juegos. Tus planes de energía no se modifican.","System settings that help all your games. Your power plans aren't modified."],["Programas que arrancan al encender. Medal y Riot Vanguard no aparecen: siguen como siempre.","Programs that start when the PC turns on. Medal and Riot Vanguard don't appear: they stay as always."],["Todo lo que ha hecho la app en esta sesión.","Everything the app has done in this session."],["Cada vez que aplicas cambios queda una tanda con fecha. Puedes deshacer una tanda concreta sin tocar las demás.","Every time you apply changes, a dated batch is kept. You can undo a specific batch without touching the others."],["● Se aplicará","● Will be applied"],["● Se revertirá","● Will be reverted"],["✓ Ya estaba así","✓ Already like this"],["✓ Activo","✓ Active"],["Todo al día  ·  sin cambios pendientes","All up to date  ·  no pending changes"],["Va bien, pero aún puede rendir más","Doing well, but it can still perform better"],["Hay bastante margen de mejora","There's plenty of room for improvement"],["Tu PC está listo para competir","Your PC is ready to compete"],["  (falló)","  (failed)"],["Deshacer esta tanda","Undo this batch"],["No queda nada activo de esta tanda que se pueda deshacer","Nothing from this batch is still active to undo"],["Deshacer una tanda anterior","Undo a previous batch"],["Cambios aplicados","Changes applied"],["No cierres la app, tarda unos segundos.","Don't close the app, it takes a few seconds."],["Aplicando cambios...","Applying changes..."],["Creando punto de restauración...","Creating restore point..."],["✓ Punto de restauración (Windows crea como máximo uno cada 24 h)","✓ Restore point (Windows creates at most one every 24 h)"],["Ya puedes jugar. Si mediste antes, vuelve a medir en Benchmark para ver la mejora.","You can play now. If you measured before, measure again in Benchmark to see the improvement."],["Algunos cambios necesitan reiniciar el PC para surtir efecto.","Some changes need a PC restart to take effect."],["Más tarde","Later"],["Escaneo iniciado","Scan started"],["Escaneo completado","Scan complete"],["Parte del análisis ha fallado en este PC. Puedes copiar el informe en Ajustes → Carpeta de datos.","Part of the analysis failed on this PC. You can copy the report in Settings → Data folder."],["Tu perfil: creas contenido (OBS, editores y renders no se frenan en segundo plano)","Your profile: you create content (OBS, editors and renders aren't slowed down in the background)"],["silencio y temperatura","quiet and temperature"],["batería y temperatura","battery and temperature"],["¿Qué ordenador es?","What kind of computer is it?"],["¿Para qué lo usas?","What do you use it for?"],["Marca todo lo que hagas a menudo. Con esto decidimos qué modos tienes y qué ajustes te recomendamos.","Select everything you do often. This decides which modes you have and which settings we recommend."],["¿Qué prefieres en el día a día?","What do you prefer day to day?"],["Cuando no estás jugando ni haciendo nada pesado.","When you're not gaming or doing anything heavy."],["¿Cómo lo usas normalmente?","How do you usually use it?"],["Así sabemos si cambiar de modo solo al desenchufarlo y cuánto cuidar la batería.","This tells us whether to switch modes when you unplug it and how much to look after the battery."],["Tu configuración","Your setup"],["Con batería. Modos para jugar enchufado, trabajar y alargar la batería.","With battery. Modes for gaming plugged in, working and making the battery last."],["Siempre enchufado. Modos para rendir al máximo o ir en silencio.","Always plugged in. Modes for maximum performance or running quietly."],["Fortnite, VALORANT, CS2... Máximos FPS y mínima latencia.","Fortnite, VALORANT, CS2... Maximum FPS and minimum latency."],["Juegos con amigos o de un jugador, sin obsesionarse con los FPS.","Games with friends or single-player, without obsessing over FPS."],["Office, navegador, videollamadas, clases.","Office, browser, video calls, classes."],["Editar vídeo o fotos, hacer streaming, grabar.","Editing video or photos, streaming, recording."],["Internet, YouTube, Netflix y poco más.","Internet, YouTube, Netflix and little else."],["Máximo rendimiento","Maximum performance"],["Que todo vaya lo más rápido posible, aunque gaste más y haga más ruido.","Everything as fast as possible, even if it uses more power and makes more noise."],["Rendimiento cuando hace falta y tranquilo el resto del tiempo.","Performance when needed and calm the rest of the time."],["Ventiladores tranquilos y el PC más fresco.","Quiet fans and a cooler PC."],["Más horas sin cargador y un portátil más fresco.","More hours without the charger and a cooler laptop."],["En la mesa, con el cargador puesto.","At the desk, with the charger plugged in."],["Casi siempre enchufado","Almost always plugged in"],["Clase, trabajo, sofá... lo desenchufas cada día.","Class, work, couch... you unplug it every day."],["A menudo con batería","Often on battery"],["Los ajustes de juegos pasan a opcionales y desaparece el Modo Juego.","Game settings become optional and Game Mode disappears."],["Nuevo Modo Creación, y Windows deja de frenar OBS y los editores en segundo plano.","New Creation Mode, and Windows stops slowing down OBS and editors in the background."],["Sin ahorro de batería: en su lugar tienes un Modo Silencio.","No battery saver: instead you get a Quiet Mode."],["Se recomienda limitar los FPS para que el equipo vaya más fresco.","Capping FPS is recommended so the computer runs cooler."],["El modo del día a día también usa el plan de alto rendimiento.","The everyday mode also uses the high performance plan."],["Qué cambia","What changes"],["Tus modos","Your modes"],["Automático","Automatic"],["Y volver a tu modo al enchufarlo.","And go back to your mode when you plug it in."],["Pasar a Ahorro de batería al desenchufar el cargador","Switch to Battery Saver when unplugging the charger"],["Al cerrarlo vuelve solo al modo que tenías.","When you close it, it goes back to the mode you had."],["Activar el Modo Juego al abrir un juego","Turn on Game Mode when opening a game"],["El modo que mejor encaja con tu perfil para el día a día.","The mode that best fits your profile for everyday use."],["Ahora no","Not now"],["Atrás","Back"],["Guardar y empezar","Save and start"],["Marca al menos una opción","Select at least one option"],["Reiniciando el PC...","Restarting the PC..."],["Hay una tarea en marcha (por ejemplo, Windows Update). Si cierras ahora se interrumpe. ¿Cerrar igualmente?","There's a task running (for example, Windows Update). If you close now it will be interrupted. Close anyway?"],["Algo ha fallado, pero la app sigue funcionando. Hay un informe en el escritorio.","Something failed, but the app keeps working. There's a report on the desktop."],["Resumen","Overview"],["Modos","Modes"],["Actualizaciones","Updates"],["Periféricos","Peripherals"],["Red","Network"],["Limpieza","Cleanup"],["Inicio","Home"],["Historial","History"],["Registro","Log"],["Ajustes","Settings"],["Juegos","Games"],["JUEGOS","GAMES"],["SISTEMA","SYSTEM"],["Almacenamiento","Storage"],["Alto","High"],["Medio","Medium"],["Bajo","Low"],["Antes","Before"],["Siguiente","Next"],["Auriculares","Headset"],["Azul","Blue"],["Blanco","White"],["Naranja","Orange"],["Violeta","Violet"],["Lima","Lime"],["Bueno","Good"],["Excelente","Excellent"],["Lento","Slow"],["Buscar","Search"],["Cambiar","Change"],["Cambio","Change"],["Consejos","Tips"],["Contactos","People"],["Desactivado","Off"],["Activado","On"],["Activo","Active"],["ACTIVO","ACTIVE"],["Activar","Activate"],["Descargando","Downloading"],["Subiendo","Uploading"],["Descargar","Download"],["Descartar","Discard"],["Desgastado","Worn"],["Detectado","Detected"],["Diario","Everyday"],["Enchufado","Plugged in"],["Equilibrio","Balanced"],["Guardar","Save"],["Instalar","Install"],["Actualizar","Update"],["Integrado","Built-in"],["Juego","Game"],["JUEGO","GAME"],["Latencia","Latency"],["Limpiar","Clean"],["Listo","Done"],["Mando","Controller"],["Mantenimiento","Maintenance"],["Mapas","Maps"],["Memoria","Memory"],["Mensajes","Messages"],["Opcional","Optional"],["Sobremesa","Desktop"],["Procesador","Processor"],["Teclado","Keyboard"],["Reciente","Recent"],["Recomendado","Recommended"],["Recomendados","Recommended"],["RECOMENDADOS","RECOMMENDED"],["Rendimiento","Performance"],["Silencio","Quiet"],["Trabajo","Work"],["Tirones","Stutters"],["Cancelar","Cancel"],["Cerrar","Close"],["Aplicar","Apply"],["Deshacer","Undo"],["Abrir","Open"],["Empezar","Start"],["Aún no hay mediciones de este juego. Haz una ahora (antes de aplicar ajustes) y otra después: aquí verás la diferencia en FPS, estabilidad y latencia.","No measurements for this game yet. Take one now (before applying settings) and another one after: here you'll see the difference in FPS, stability and latency."],["Automático usa el idioma de Windows. Al cambiarlo, la app se reinicia.","Automatic uses the Windows language. Changing it restarts the app."],["CONEXIÓN","CONNECTION"],["HERRAMIENTAS DE CONEXIÓN","CONNECTION TOOLS"],["El firmware se actualiza siempre con el programa oficial de cada marca y sin desconectar el periférico mientras tanto. Ninguna app genérica puede hacerlo de forma segura.","Firmware is always updated with each brand's official program and without unplugging the peripheral meanwhile. No generic app can do it safely."],["Estas opciones las guarda el propio juego o tu cuenta, así que la app no las cambia por ti.","These options are saved by the game itself or your account, so the app doesn't change them for you."],["Las actualizaciones opcionales (normalmente drivers alternativos) se muestran pero no se instalan: el driver de la gráfica es mejor instalarlo desde arriba.","Optional updates (usually alternative drivers) are shown but not installed: it's better to install the graphics driver from above."],["Medal, el Bluetooth, el Modo Juego de Windows y los ajustes de las demás secciones no cambian con los modos. Tus planes de energía no se modifican: el modo solo elige cuál está activo.","Medal, Bluetooth, Windows Game Mode and the settings in other sections don't change with modes. Your power plans aren't modified: the mode only chooses which one is active."],["Nunca se tocan tus documentos, descargas, partidas guardadas ni clips de Medal. Si un archivo está en uso, simplemente se salta.","Your documents, downloads, saved games and Medal clips are never touched. If a file is in use, it's simply skipped."],["Para comparar de forma justa: misma escena (por ejemplo el campo de tiro o un mapa creativo), mismos gráficos, misma duración y nada más abierto. Usa PresentMon, la herramienta de Intel en la que se basan HWiNFO, FrameView u OCCT.","For a fair comparison: same scene (for example the practice range or a creative map), same graphics, same duration and nothing else open. It uses PresentMon, the Intel tool that HWiNFO, FrameView and OCCT are based on."],["Se actualiza cada segundo mientras tienes esta página abierta; al salir deja de medir para no gastar recursos. Truco: déjala abierta en otra pantalla mientras juegas en ventana para ver la temperatura.","It updates every second while this page is open; when you leave it stops measuring so it doesn't waste resources. Tip: leave it open on another screen while you play windowed to watch the temperature."],["Tu perfil","Your profile"],["portátil","laptop"],["sobremesa","desktop"],["AJUSTES","SETTINGS"],["APARIENCIA","APPEARANCE"],["BATERÍA","BATTERY"],["DISCOS","DISKS"],["HISTORIAL","HISTORY"],["RECOMENDADO","RECOMMENDED"],["SEGURIDAD","SAFETY"],["Temporizadores de Windows en automático","Windows timers on automatic"],["Algún programa o guía antigua dejó forzado el temporizador de Windows en el arranque (HPET u otros). Forzarlo resta rendimiento y añade latencia en muchos PC; sin forzar, Windows usa el temporizador más rápido de tu procesador. Es volver a lo que trae Windows de fábrica.","Some program or old guide left the Windows timer forced at boot (HPET or others). Forcing it lowers performance and adds latency on many PCs; when it isn't forced, Windows uses your processor's fastest timer. It's going back to Windows' factory setting."],["Temporizadores devueltos a automático por esta app","Timers set back to automatic by this app"],["Modo MSI para la gráfica","MSI mode for the graphics card"],["La gráfica avisa al procesador con interrupciones por mensaje (MSI) en vez de por línea compartida: menos latencia de interrupción y menos tirones raros en algunos equipos. NVIDIA no lo activa en todas sus gráficas y lo desactiva al reinstalar el driver; si eso pasa, la app te lo vuelve a proponer.","The graphics card signals the processor with message-signaled interrupts (MSI) instead of a shared line: lower interrupt latency and fewer odd stutters on some PCs. NVIDIA doesn't enable it on all its cards and turns it off when the driver is reinstalled; if that happens, the app will suggest it again."],["Sin parches automáticos tras cierres inesperados","No automatic patches after crashes"],["Si un juego se cierra de golpe varias veces, Windows le aplica en silencio una protección de memoria (Fault Tolerant Heap) que puede hacerlo ir más lento para siempre. Con esto deja de hacerlo; los juegos se ejecutan tal como los hizo su desarrollador.","If a game crashes several times, Windows silently applies a memory protection to it (Fault Tolerant Heap) that can make it run slower for good. With this it stops doing so; games run exactly as their developer made them."],["Documentado por Microsoft; activado por defecto","Documented by Microsoft; on by default"],["El juego no baja de volumen en las llamadas","Game volume doesn't drop during calls"],["Por defecto, Windows baja un 80 % el resto de sonidos cuando detecta una llamada, y en muchas partidas con Discord dejas de oír los pasos. Con esto el juego se oye siempre igual.","By default, Windows lowers other sounds by 80% when it detects a call, and in many matches with Discord you stop hearing footsteps. With this the game always sounds the same."],["Windows atenúa el audio en las llamadas por defecto","Windows lowers audio during calls by default"],["Sin inicio rápido (apagar es apagar de verdad)","No Fast Startup (shutting down really shuts down)"],["Con el inicio rápido, apagar el PC guarda el estado de Windows y de los drivers en el disco y lo recupera al encender, así que los fallos y fugas de memoria se arrastran días. Sin él, cada encendido es limpio. El arranque tarda unos segundos más.","With Fast Startup, shutting down saves the state of Windows and its drivers to disk and restores it at startup, so glitches and memory leaks carry over for days. Without it, every startup is clean. Booting takes a few seconds longer."],["Inicio rápido activado","Fast Startup on"],["Windows Update no cambia tus drivers","Windows Update doesn't change your drivers"],["Windows Update a veces sustituye el driver de la gráfica que instalaste tú por uno más antiguo o genérico, y pierdes rendimiento sin darte cuenta. Con esto deja de instalar drivers; las actualizaciones de seguridad siguen igual. Los drivers los actualizas tú desde la página Actualizaciones o la web del fabricante.","Windows Update sometimes replaces the graphics driver you installed with an older or generic one, and you lose performance without noticing. With this it stops installing drivers; security updates stay the same. You update drivers yourself from the Updates page or the manufacturer's website."],["Sin efectos de transparencia","No transparency effects"],["La barra de tareas, el menú Inicio y las ventanas dejan de ser translúcidos. Ahorra un poco de procesador y de gráfica en segundo plano; el cambio es sobre todo estético.","The taskbar, Start menu and windows stop being translucent. It saves a little CPU and GPU in the background; the change is mostly cosmetic."],["Transparencias activadas","Transparency on"],["Sin marca de último acceso en el disco","No last-access timestamps on the disk"],["Windows apunta la fecha de último acceso cada vez que se lee un archivo, lo que añade escrituras al disco al cargar juegos con miles de archivos. Microsoft indica que desactivarlo acelera el acceso a archivos; algún programa de copias de seguridad antiguo podría usar esa fecha.","Windows records the last-access date every time a file is read, which adds disk writes when loading games with thousands of files. Microsoft states that turning it off speeds up file access; some old backup programs might use that date."],["Detectado: marca de último acceso activada","Detected: last-access timestamps on"],["ajustes avanzados","advanced settings"],["Herramientas","Tools"],["Optimizar ahora","Optimize now"],["Ver qué cambia","See what changes"],["Siguientes pasos","Next steps"],["Mide tus FPS","Measure your FPS"],["Haz una medición ahora y otra después de optimizar para ver la diferencia.","Measure now and again after optimizing to see the difference."],["Elige cómo usas el PC ahora","Choose how you're using your PC right now"],["Modo Juego, Trabajo o Ahorro de batería con un clic.","Game, Work or Battery saver mode in one click."],["Instálalo para tener las últimas mejoras en los juegos.","Install it to get the latest game improvements."],["Puedes instalarlas desde la app.","You can install them from the app."],["Cachés de Windows, drivers y juegos que ya no se usan.","Windows, driver and game caches that are no longer used."],["Caché de sombreadores de NVIDIA a 10 GB","NVIDIA shader cache at 10 GB"],["Los juegos guardan en el disco los sombreadores ya compilados. Si la caché se llena, NVIDIA borra los antiguos y el juego vuelve a dar tirones al pasar por zonas en las que ya estuviste. Con 10 GB cabe todo lo que juegas; solo ocupa el espacio que se usa de verdad.","Games save already-compiled shaders to disk. If the cache fills up, NVIDIA deletes the old ones and the game stutters again in areas you've already been to. 10 GB fits everything you play; it only takes up the space actually used."],["«Finalizar tarea» con clic derecho en la barra de tareas","\"End task\" when right-clicking the taskbar"],["Si un juego o un programa se queda congelado, lo cierras con clic derecho en su icono de la barra de tareas, sin abrir el Administrador de tareas.","If a game or app freezes, close it by right-clicking its taskbar icon, without opening Task Manager."],["Opción de Windows 11 que viene escondida","Hidden Windows 11 option"],["Explorador más rápido y con extensiones visibles","Faster File Explorer with visible extensions"],["El Explorador deja de analizar cada carpeta para decidir si es de fotos, música o documentos, así que las carpetas grandes abren antes. Además se ven las extensiones (.exe, .zip, .png...), lo que ayuda a no abrir un archivo falso. Las carpetas usan una vista normal; cada una recuerda la vista que le pongas.","File Explorer stops scanning every folder to guess whether it holds photos, music or documents, so big folders open faster. File extensions (.exe, .zip, .png...) are also shown, which helps you avoid opening a fake file. Folders use a normal view; each one remembers the view you set."],["Windows esconde las extensiones por defecto","Windows hides file extensions by default"],["Apagar VBS del todo","Turn VBS fully off"],["Ya tienes la Integridad de memoria quitada, pero Windows mantiene en marcha la seguridad basada en virtualización (VBS), que es lo que de verdad cuesta rendimiento: según la CPU, entre un 2 y un 15 % en juegos. Con esto se apaga al reiniciar. Algunos anticheats (FACEIT, Valorant en ciertos PC) pueden pedirla: si te lo piden, deshazlo aquí.","Memory integrity is already off, but Windows keeps virtualization-based security (VBS) running, and that's what really costs performance: 2 to 15 % in games depending on the CPU. This turns it off after a restart. Some anti-cheats (FACEIT, Valorant on some PCs) may require it: if they ask, undo it here."],["Detectado: Integridad de memoria quitada pero VBS sigue en marcha","Detected: memory integrity off but VBS still running"],["Sin programas que se instalan solos al conectar algo","No apps installing themselves when you plug something in"],["Al enchufar un ratón, unos cascos o un monitor, Windows descarga por su cuenta la app del fabricante (Razer Synapse, Logitech, la app del monitor...). Con esto deja de hacerlo; el dispositivo funciona igual y, si quieres su programa, lo instalas tú desde la web del fabricante.","When you plug in a mouse, headset or monitor, Windows downloads the maker's app on its own (Razer Synapse, Logitech, the monitor app...). This stops it; the device works the same and, if you want its software, you install it yourself from the maker's website."],["Windows instala apps de los fabricantes por defecto","Windows installs manufacturer apps by default"],["Sin Copilot, Click to Do ni anuncios de Microsoft 365","No Copilot, Click to Do or Microsoft 365 ads"],["Quita el botón de Copilot de la barra de tareas, desactiva Click to Do (la IA que analiza lo que hay en tu pantalla) y los anuncios de Microsoft 365 en la página de inicio de Configuración. Si tienes la app de Copilot, se queda instalada pero no se integra en Windows.","Removes the Copilot button from the taskbar and turns off Click to Do (the AI that analyzes what's on your screen) and the Microsoft 365 ads on the Settings home page. If you have the Copilot app, it stays installed but isn't built into Windows."],["Windows 11 trae la IA y los anuncios activados por defecto","Windows 11 ships with AI and ads turned on"],["Ver →","View →"],["MODO","MODE"],["Modo","Mode"],["PUNTUACIÓN DE TU PC","YOUR PC SCORE"],["AJUSTES APLICADOS","SETTINGS APPLIED"],["Optimizar ahora →","Optimize now →"],["Aplicar 1 recomendado →","Apply 1 recommended →"],["Aplicar recomendados →","Apply recommended →"],["Escanear mi PC →","Scan my PC →"],["MODO RÁPIDO","QUICK MODE"],["NO SE TOCA","NEVER TOUCHED"],["ANALIZANDO TU PC","ANALYZING YOUR PC"],["PASOS","STEPS"],["Cambiar →","Change →"],["Deshacer lo marcado en esta sección","Undo what's marked in this section"],["Elige uno: cambia el plan de energía, la pantalla y lo que corre en segundo plano.","Pick one: it changes the power plan, the screen and what runs in the background."],["Marca y aplica los ajustes recomendados de esta sección","Marks and applies the recommended settings in this section"],["Ajustes aplicados","Settings applied"],["Aplicar 1 recomendado","Apply 1 recommended"],["Aplicar {0} recomendados","Apply {0} recommended"],["Dentro del juego · revísalo en sus ajustes","In the game · check it in its settings"],["Diagnóstico","Diagnostics"],["Escanea tu PC y te propongo solo los ajustes que tienen sentido en tu equipo. Todo se puede deshacer.","Scan your PC and I'll suggest only the settings that make sense for your computer. Everything can be undone."],["Esta sección todavía está en la versión clásica","This section is still in the classic version"],["Se está pasando al nuevo diseño. Mientras tanto puedes usarla abriendo la app sin el modo de prueba.","It's being moved to the new design. Meanwhile, you can use it by opening the app without test mode."],["Juegos compatibles","Supported games"],["Ningún ajuste coincide con la búsqueda.","No setting matches your search."],["Opcionales · tienen alguna contrapartida","Optional · they have some trade-off"],["Pantalla","Display"],["Preparando...","Preparing..."],["Tu PC,","Your PC,"],["a tope.","maxed out."],["Tu equipo","Your computer"],["Tus juegos","Your games"],["Ver","View"],["alto","high"],["medio","medium"],["bajo","low"],["1 % bajo","1% low"],["Actualizaciones de la app","App updates"],["Al activar el Modo Juego","When Game Mode turns on"],["Apariencia","Appearance"],["Avisos e informes","Notifications and reports"],["Batería y temperatura","Battery and temperature"],["Borrar esta medición","Delete this measurement"],["Comparar con","Compare with"],["Compartir resultado (imagen)","Share result (image)"],["Conexión","Connection"],["Crear contenido","Create content"],["Datos y acerca de","Data and about"],["Discos","Drives"],["Driver de la gráfica","Graphics driver"],["Duración","Duration"],["F5: volver a escanear  ·  Esc: cerrar el aviso de cambios aplicados  ·  Doble clic en la barra de título: maximizar.","F5: scan again  ·  Esc: close the changes-applied notice  ·  Double-click the title bar: maximize."],["FPS medios en la última medición","Average FPS in the last measurement"],["Fecha","Date"],["Herramientas de conexión","Connection tools"],["Hielo","Ice"],["Juego · medición","Game · measurement"],["Jugar en competitivo","Competitive gaming"],["Jugar por diversión","Casual gaming"],["Llevar tu configuración a otro PC","Take your setup to another PC"],["Lo que más procesador usa ahora","Using the most CPU right now"],["Midiendo...","Measuring..."],["Navegar y ver series","Browsing and streaming"],["Nombre de la medición","Measurement name"],["Opcional · míralo antes de marcarlo","Optional · check it before selecting it"],["Región","Region"],["Rojo","Crimson"],["Seguridad","Security"],["Tandas de cambios","Change batches"],["Test de polling rate del ratón","Mouse polling rate test"],["Trabajar o estudiar","Work or study"],["Tu perfil de uso","Your usage profile"],["Tus periféricos","Your peripherals"],["abierto","open"],["Sí, continuar","Yes, continue"]]}
'@
Initialize-I18n

# ======================= Registro =======================
function Get-RegValue($Path, $Name) { try { return (Get-ItemProperty -Path $Path -Name $Name -ErrorAction Stop).$Name } catch { return $null } }
function Set-RegValue($Path, $Name, $Value, $Type = 'DWord') {
    try {
        if (-not (Test-Path $Path)) { New-Item -Path $Path -Force | Out-Null }
        New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType $Type -Force -ErrorAction Stop | Out-Null
    } catch {
        # Plan B: algunas claves (p. ej. políticas en builds recientes de Windows 11) rechazan el proveedor de PowerShell pero aceptan reg.exe
        $first = $_.Exception.Message
        $key = "$Path" -replace '^HKLM:\\?', 'HKLM\' -replace '^HKCU:\\?', 'HKCU\'
        $t = switch ($Type) { 'String' { 'REG_SZ' } 'Binary' { 'REG_BINARY' } 'QWord' { 'REG_QWORD' } default { 'REG_DWORD' } }
        $d = if ($Type -eq 'Binary') { (@($Value) | ForEach-Object { '{0:X2}' -f [byte]$_ }) -join '' }
             elseif ($t -eq 'REG_DWORD') { $n = [int64]$Value; if ($n -lt 0) { $n += 4294967296 }; '0x{0:x}' -f $n }
             else { "$Value" }
        $out = & { $ErrorActionPreference = 'Continue'; & reg.exe add $key /v $Name /t $t /d $d /f 2>&1 }
        if ($LASTEXITCODE -ne 0) {
            $why = (@($out) | ForEach-Object { "$_".Trim() } | Where-Object { $_ -and $_ -notmatch 'RemoteException' } | ForEach-Object { $_ -replace '^ERROR:\s*', '' }) -join ' '
            throw "Windows no deja cambiar $Name en este PC ($first / $why)"
        }
    }
}
function Remove-RegValue($Path, $Name) { Remove-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue }

# ======================= Tareas programadas =======================
# Se consultan por COM: Get-ScheduledTask tarda ~0,7 s por tarea y esto apenas unos milisegundos.
$script:TaskSvc = $null
function Get-TaskCom($fullPath) {
    try {
        if (-not $script:TaskSvc) { $script:TaskSvc = New-Object -ComObject Schedule.Service; $script:TaskSvc.Connect() }
        $folder = Split-Path $fullPath; if (-not $folder) { $folder = '\' }
        return $script:TaskSvc.GetFolder($folder).GetTask((Split-Path $fullPath -Leaf))
    } catch { return $null }
}
function Test-TaskExists($name) { return [bool](Get-TaskCom "\$name") }

# ======================= INI de Fortnite =======================
function Read-Ini {
    $bytes = [IO.File]::ReadAllBytes($FnIni)
    $enc = New-Object Text.UTF8Encoding($false)
    if ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) { $enc = [Text.Encoding]::Unicode }
    elseif ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) { $enc = New-Object Text.UTF8Encoding($true) }
    $text = [IO.File]::ReadAllText($FnIni)
    $lines = New-Object System.Collections.Generic.List[string]
    foreach ($l in ($text -split "`r?`n")) { $lines.Add($l) }
    while ($lines.Count -gt 0 -and $lines[$lines.Count - 1] -eq '') { $lines.RemoveAt($lines.Count - 1) }
    return @{ Lines = $lines; Encoding = $enc }
}
function Write-Ini($ini) { [IO.File]::WriteAllText($FnIni, (($ini.Lines -join "`r`n") + "`r`n"), $ini.Encoding) }
function Get-IniValue($Key) {
    if (-not (Test-Path $FnIni)) { return $null }
    $rx = '^' + [regex]::Escape($Key) + '=(.*)$'
    foreach ($l in (Read-Ini).Lines) { if ($l -match $rx) { return $Matches[1] } }
    return $null
}
function Set-IniValue($Key, $Value, $Section) {
    $ini = Read-Ini; $rx = '^' + [regex]::Escape($Key) + '='; $found = $false
    for ($i = 0; $i -lt $ini.Lines.Count; $i++) { if ($ini.Lines[$i] -match $rx) { $ini.Lines[$i] = "$Key=$Value"; $found = $true } }
    if (-not $found) {
        $idx = $ini.Lines.IndexOf("[$Section]")
        if ($idx -ge 0) { $ini.Lines.Insert($idx + 1, "$Key=$Value") }
        else { $ini.Lines.Add(''); $ini.Lines.Add("[$Section]"); $ini.Lines.Add("$Key=$Value") }
    }
    Write-Ini $ini
}
function Assert-FortniteClosed {
    if (-not (Test-Path $FnIni)) { throw 'No encuentro la configuración de Fortnite (abre el juego una vez).' }
    if (Get-Process -Name 'FortniteClient-Win64-Shipping' -ErrorAction SilentlyContinue) { throw 'Fortnite está abierto. Ciérralo del todo y vuelve a aplicar.' }
    if ((Get-Item $FnIni).IsReadOnly) { throw 'GameUserSettings.ini está en solo lectura.' }
    $copy = Join-Path $DataDir 'GameUserSettings.original.ini'
    if (-not (Test-Path $copy)) { Copy-Item $FnIni $copy }
}

# ======================= Logo de la app (Miki Tweaks) =======================
# «M.» como el nombre de la interfaz (azul hielo sobre grafito). .ico en base64 con PNG de 256, 64, 48, 32, 24 y 16 px
# dibujados uno a uno (en docs/maquetas, fuera de git); el primero es el de 256. Líneas cortas: el escáner de claves confunde trozos largos con tokens.
$LogoIco = @'
AAABAAYAAAAAAAEAIAALagAAZgAAAEBAAAABAC
AAKQ0AAHFqAAAwMAAAAQAgACQJAACadwAAICAA
AAEAIACBBQAAvoAAABgYAAABACAAEAQAAD+GAA
AQEAAAAQAgAJICAABPigAAiVBORw0KGgoAAAAN
SUhEUgAAAQAAAAEACAYAAABccqhmAAAQAElEQV
R4nOy9CZBmR3Ie9tU/fXfPPYPBMbh2gcV93+di
vbvkUhQdkhg2FVIobMsKm3aQEbYlBxmWJdGULF
uWGQzTJBVWmHY4HGHZphzBXS521wssjgEWi2Ox
2F1gT4C4McBgMHff3dOp9/73qiozK+v9f8909/
9Pz58BzOt6r46sqsz8srLqvX8I5yDtuvjGS4e2
tz43MjR8Z6u15fotw0OXu+HhPa61ZbTl3BANDb
VaKFIjI46I4JwDqChYXPS1eIzycaD2/SpDWa4s
Hwq4ugAyz8OVVUehukz7nr8qYzttlmfPfXb23N
cjnpfXFeM+Z0Pnb7df5AeF5z6Db08Oh+yvaIDV
L/oLzo9uj/Oh+8f7HdN+4iR/aTo7nlDj164t8r
myvEyniVZadPr06RVaLgZ1fmV56fDKaXr79Mry
j5dW6EU6tfDMkSPvf4BzjBzOAdq2//pdUztHf2
NkZOxXh8cnrhsamxjOc+7iRStdLm8+Q55SXW8g
ai6QPO6UnxujlHuhdOI5UwJRO3EdaZNXgpQdrf
DWPTL6A6M75P9L+TOUlhubyA6ZdSZpi/9O6bp+
KUakukfBGC4tzC8uzS++trS89P/S3Kk/PHTo0A
z6nPrWAFxw5XVfHN0++RtDo+MPjkxu3eVKTGdI
LpA7IJxDDmk5skvIS/MpoF/1c/tqPeiQ31Jyjq
QdPQJZjY34HTwB875SSg7Fgn/WTdMTQKPn4XII
3fZsuvcMEr7QgY/cuFjpjOdyenkZi4sLh5bnF5
9YmJv9X48c+uAJ9CH1lQHY9ulPX7V9asc/HZ7Y
+gsjE5Pb2wrNlZTR6eUlLC0tY2VpCcvFYC8X15
WV08UErGClnI3C9aUiLf37JuLaDZieQy6dKC2Q
QGoXlHXTmRBL4eaMIEW+5E9K20vYJwNUkxtmvZ
ZSJHw4SvnJpGU9+jnl+VNGM3oOze3p+sN0u3JB
6VAsL1ECUcttwfDICIaGhjBUXIslKIaGR/L9KG
RyYX7uyOL84lfmZk/8kxMff/wm+oR6bgBKpZ+a
2PU7o5Njf2l0ctvOUsIj4kRkLwawcLEWsTBXXB
fnGGIgRTRWTugsy+cLas8hpD2JCjqns/XVDadI
qG1IBqHRhMhyDW0hXYJ46ALh2kgbGYlueCxgIn
eC5LL+rGfQyE9Efu5heE8gprWnYPWHjccKqfLK
E1hJPRGT/+Lm2Pg4hkfHi+sERsbG2HgF8StAqj
YGC0tfWVyc+UdHDx58Dz2kXhoAt//G239/dNv2
/6hA+3F2G+Xolig+PzODudkZLBbK7wIOOvZvRZ
Uud+hKE7JvNHHtth7Ds0fQS9gUYY3SvECokf+Z
9wQ8fyZ7lidgtGHWp9JJvVkjQGq4eP+MemAYFT
1eoj09XsRAghJ+LH51fR6ERgpDMLF1CpNT20w+
C7k+OT8/9/sfvf3m76BHtPFqcPEdE5fsdv/L+L
Ztv1YE9IaFcBeDVir9/Ox0W/GFV10PaleIz+6r
jDZPzCNI8lNEgG7TGT9eksqfdf9JIRp1uJ94Ak
Dj2hfo7AmodGN9xD0TI41mT8DeJbDrlXwQ0BX/
dvm0/s7j0bG894SKB2MTk5jcuq191da1CB7Oz8
3P/slHb735n5dJbCBtqAG48Lob/tOpXft+v1D8
EX6/dItmp09h5sTx9t+BM670gHLnu1DmRgoNYM
09g0T5+INuytn5uokRpBU2tK/aCYgLXr+OCZCq
xkhzfkXzze3LNNlGjbeRpHV/DKMDi2+7vrUs7/
lrbRnC1h07MbltG4otbHBqG4Lp2b/70Xtv/jE2
iDbEAOz51LWfmdy549HxHbuvajdaK3WxrYrpky
cK5T9ZrLVWakTrDtmFkLI/kjU8I4nUUIimAByp
DifKZyK2Kp/UT8xzsHSAxwyQ8Qg04lixgRRpxZ
q0rvBMPAFe38oKc7c7IHYuXXdc9ZflE+k0xpCM
n+5Ph/q4lc6Wp5yHEDredf+9LE5t31n8vwNbim
Ai539hdvpn0zOnvrgR8YF1NwAXX3vLb07sveD3
h0dHhbmbOXECp04crRXAT2rkyDHWgpI3sZtFfC
atjcSfM35Y9VzWkjTAsS8IqUmE7j0DSp/74sH9
FNWRNG68fqs9q36KSk11O13Vl6k/KJvVXuLtEF
IktTydhjoaPAlA8ZnU1Yl/yvOaGY/8rkhl7Lft
3lN4BbvAaWl5+fTciZO/WXgD/wLrSOtpAIYvv/
WuJ8d27X2gVWydeGQrnBycPPIJThfbdhWSk438
6M4TSCAXIgMakZ3XSxYfZ3OltH5wZEnzJy4FYo
HVxQBcI3IzaZT1i8fdewJVPbL+ZuTMR9UTT4DO
JBagzw8019c4Ho3lXeQ/s7vQNA6choaHseOCC9
s7CAhDQZg9deqJD978+ZewTrGBdTEA+6667t6p
vRd8c2RiaqtH3nKf/uSxT9rbeGbTzl/01p2Rj1
yec20M0gxpduLtQxqJ5OoEIjReCaabH4nSZIQa
OzsXVlVPquNkexo6HZKkknmj0Fgf5fjKI2ETH9
HTIdX9pvbJKA+lfN2VP7NYgFGetCeSzvHY5CR2
7LmgOldQU7lbcOr4yS8c+ei9l7DGtAVrTBffdO
u/3Lbv4j8aGh0f9ZZ+rojqH/3oI6wsLwEeuRF1
O6YZwkMitC9ArHwgVh5KmWP9zmg3KmmV3zElZ/
y00y56LCKdy2/Un1yd4hOMf2f0E2o8mFEimB4O
SLXHx4fXXzOsyydpNV68PkA+h+CL7PEgsPmDnp
BodKz2RX/S+vl4xfmg7HjAaf4R5E0bQcRmzf6L
/FweaiMW2ldUAmUZFysPF42MjrXvbRkqFtBjY3
9nYmJi9NTxY9/CGpLDGtKlN9/1WIH8X/CTVZ7M
O3n0COamp8Ugtf913kZKJYBDo5KnpLQ93DXW8M
ZzoXM1BZkkI82FjBryi/rSmIAG+lg8RYWsC5G5
f8bIDSTopevz7eq0uCHSxHVUpKkR+YmxSaw80H
jSMIv8rD49HopfxmB8zE9IWv03+A4zSpCzT83j
7Wli63bs2HsByiW0p5mTJx8vlgRfxBrRmnkAl9
161wuF8j/klX9pcQHHDn1YuC/zQTk4Akclt9f2
QalkgTrN7sO6HWMLaXvyebTM6kpW2qlrQ35xVf
zAJUjI+ys8A8a3hCbZcanslieVIqdT4xhIIB4E
AsbxQxaJ4SwktNK8n2T0z1+UJ6HHj+UPxfk46P
bFeMhdjDCeZMil7n/Nt5PWvuabzH5D9zuj/CWV
OlSC5+jEBLZsqXYKRkZHPzU+Mfn5k8eO/u9YA3
JYA7r89nt/MrFz97VVjdWx3WOHPoprUN5UPdha
qLzbm3LobJaTrFrZmbDBSURU+cz6z4p4S+wuSW
GKuXSgiNdjVWvcNwQp8QTQ5Ro6Uyc1Ih+6RMJO
fFCmPt0f6tyPdSyf9E90ncx6u46BKCp1Zc9Flx
aGIB6YLYKDP3z/L352C86SWjg7cl75210oGJ2b
Kdf7H4JvJXHlFMrv/GMXxoBlF/erpK+gTov7hv
J3RHhff7Wm98gXG9T8dJkODLL6yeKPIRpSo5SP
Ecj+ivFCHMek/2haQ8f22IDH+gyjrZHMstV+PE
R/hQdBsn9Apj9kziPgzXtMm/xD8p+UJ1WeOvRf
5OfgRqn8Oqn80nOhjphT6tLhg+8W3sCpcG9i69
ab93/6mh+gY+lmOqvCl91694uTu/fe5Qe3WJ8U
a/5PVM1MWAFYUX6RZveb0h7Z+eNYfxQKQOgMsl
2Opj3NFirws0ksHW+bV5M0ssBG6iSr0Z7ViIVc
rlsEVnVSms7vi4cMmTQh9jezJu6Yzu3rZxDVeM
bHGeYYZMrXf4fyGaRP8gfjn24JJvx2oB0X7MPU
th0hPTt96un33/jZIzhDOuMYwP6bb//zqT37Pu
d1Y/r4MZw6dhSoLTwIEGt8MhDJpfv7bdLK7riF
5vVo5M+t7XPtsyvF+hoyMP68GOTyA9ozSDwTGL
EE8ZwPh4xp8PGwjFUUct5/JO2iThsN8gmQxsnk
TyMj5wfQa3cS+Z0qzyqotT0qHYTnJOTCKg9VHq
q80V3OYG4tL3cD1PiBl9fyKY1Bym8zle/KlK8k
j45Vy4HhkdErxsbHryt2B/41zoDOyABccuNtf7
x170V/s+xJyfvMqZO18julJED0ADLuI598Xh6Q
9fDBBWwlF/Vm2lHKo7cI0ekaGZNXM3/sjzBiBC
Z8sX1Sz/lWo++ovy+0jxzjQ/UbMS08jVAvFN91
Bsi04JdS4xKHxZ4/rWzJMhB6nnn/ZD/iOETl0v
yedflEfrQSG/0Waahxgxj/VK67p4XZ2XJrMGwT
Do+O3Tg6NjE0feLYk1glrdoAXHjjbX93+wUX/X
2v/HPTMzhx5HD7WW5NmSKzRn5bySzktz0Kl7G0
2rNQSA/dnrztlHJoPp1zmfy6+piBFHI3IrVLkY
r3xyOIHm+E+4YnwOtJENQlngCPlsfxS5Et9j9W
ENNGf/k81Qw703ZIiJfnAtAY00jnW5UHmj2hkD
9FbgE2Fv8dPIjVIr+m+SLWVih++8MkZT3Do6MP
D42Nn5o5cew7q6lnVRzsvfrqh3defOVTraHhNu
sLxRbf0UMH65qUMoEjDFuRO2vN72BafpF0IuDV
9bsCDlJrctTO51Kp6IZ0h3jEr5vCXEsRhcZ+TE
En0mhy8kfkRySNfX3OroAqXT/f1w8cBbc46RfA
Oyb7p9LN0XHqvjzX7sAgK2/0V4+vYljw1fVuQE
jb/W/ub3e095LLMDpeLQdOLy/T0cNHbj526L3X
ui2/ml2A1tbd+7/eVv6C+/IzXMcOf1Q9MdwsgV
QOwRiIwWOWml+dVZ+y1OQRCVLXQju+Pkv5GcKJ
9ur8ifvc6ep02tVKxeq3CiLyF6PFcfyANGYBZJ
APBmLy+kVSz49E+gRJQ0GlW06fkGPjJso7Vb7b
6LjLtN+hvFFhMr4kkZsY305alyhPoVprNwARlH
j5mqGu+nsG9MmHH7RPD5a0ZWjIbd257WmsQq+7
znjZbfccGJmcmPB9O/bxR+1XePXkAkqYwYXLKS
FxapJdFFY9Wbw+cd/JeoUSq/p9w7xdF9fYwnhA
X13mmsmf1Otiu3yulZEI/CO9T+T775hR4FuZgL
C2/KKNmjNiAqIesHpcSDeuiUXzsn0II2WVl0bF
HCey+E/X8lb5FFSkPMGpeePjJ+YDoR45bjDGjZ
Vn4yf5VeO1Siq/e3nko/g18rGx8V37r7qm6w+Q
dhUD2H/DLb81seeCv91qVcyXb/MtzM/COd47mE
rIO5uuyZ1ACmvNL9ecVn0kLC8pIfX3Zf1KGAHF
f9OVusyX0QGiRBkiOblmDYhhxQagkCRF7q5jAq
jbYcoJY/yCByeMQLdr6kraNVInu0CU8hGHJ+VX
gkI9DnVzorzufxjPzDkASPnzWi/BKPYfvJuhXW
PeiBS/YPyemRFYOX26+H+l/SJRSUPDI1eMjIy+
O33y+Pc7le3Y4p5rrtm6Y/clR4bHxQBF0QAAEA
BJREFUx4fL9PzsTOH6H4rFnaqqli4ReIHRuQ7p
6Ab7arlSsHTMALs7gSHrbvgrbQ9mWl/N/CQtvB
dKQoay7h8Zhfg36+rHdDZn/Ul4Ar5SnW6qt6t3
Bcw+MaMAOrPyBGEUkv6R5ps/8z3scDKRWw0wI0
YUx79bfqHGK8PTmdDuiy7B+ORU++/lxYXFU4c/
2n348OHppjIdlwAT49u+Xip/ydby8lKh/B/Hh1
63ghIhKD/VzznSSChk1XhkZmnSaV8fATLAiGhi
VfUJYqv6OGKL9hDnXOcnq3ySH8kaXbYX2/HjJR
mErJF1j1j9Pp9GqsaYgEcyn+IIxbLrdMoPVwZn
j1edIUViX95lo+O8PMzyFSNhPECifQR+KJ0gVE
rIwSTvudTt1Rni+Ee+uu+vNV4yoHk2dPTQh0U8
YLH999DI6Mjw1M4/7VSm0QCU7/WP79z9gGf2eF
v5PacunQzVOeGOA1F6OWWMhctNTq4+pkQkYglO
KY+9ZpXupIPYhyeIK1Ra5EemXlGPA5CuPWWMQP
ZLCCdcNLYwjFNdPtYrx7tsx1IWbazF+FlGG0iN
HJApD9UfVl70A13wj9TYomFtTZn2SfVblIOYhy
aQ4vLF5Q2snsYYAlL+zoTKmNzRjz8K6YmpyS/t
vvDSu5rKNBqAiV27vuzKH0Uo/p6bmWm/nSQHBc
ZkkBpUNhxskIHOg6qVlCsNazCpD9omsEmX9VtG
wd5n5ldY90N9FI1CUAqX1Cf4Yt2xYwTa2EIZzY
iA0hNAOh5CGXJI6o1cXU/dYIpszLgSIJEw5d/X
F8vrfrgM/y5WozyCJEBMIrsccEAgP1wmBiL4N/
hN2uXjywdcJlHzx6YT6e6JMB+rpsW5uer1+4Ja
W7ZgautU4wnBbBDw4utv/kdTu/f9sp/Uo+23+1
bU6EIIqxB6bmlVPvEHUwau3MnhF0hlgapXX6tJ
daECy7OAQGwn+HCmEXGqX2r3wSzP63fKWGh+Vc
NcFlh5cP4dwHdDAuK42tPg452kIT0BgaTRk1AM
inQ30XHZn7Q88fLKGGhrnRp5J5RR15sDCTUM0N
+PYILa0F+X9jdMCDL8Qi1jqxvJ/J8Fla/gl18e
LmloZGT78Ojo9PSJ4+YBoZwH4Ma27/wt1Ey1P9
d9erl+xNb6XElJzVUIsCCZBDQgf0i3/9CDxcqz
tGODyKpPhQrSXRYIyg29cwIhqqtGjhRJIqK4FC
m45XcaKZURYvd5PyODDIkg6xfzwYuTVQ8fZ4r8
O49MfHwhjbfoALpDttC+Y/1gAbhceafKO46kJO
QvznfmrD3rJ0sifTcglVffHrL8yvFKxgfcllE6
/6His6PyZ/NOHjsS0mMTU78LOfuBTA/g0htv/e
cTO/d8tmSlXFeUe/628qn9aP7YSUtpWlT2R6qk
Vj3sATQ/vP7YnqX8aTEXETrw48AtuFYCkdb56p
pivUY56FgBjykACXKL/jZ4AvDLD+TrY+mEb1Uu
GhdWjjR/sn9aHghiImQ5k/84HqLfSidjeSRyCI
XcENYRAmyS+SCjvNUesccJv7JdNeywYhYi41nS
4sJ8+7PjJV9bhoaGh0ZHlwogf0bnMz2A4akd/4
lnrnzFN/wolzEJlBk833exBmIWMdQHgmVEdD3Q
Qhj40dFfuY9s1wuF3JE/2Z4WfpcIk3RT0/6GaH
d9y/YENPIyoSHRXCRWDwBlTKRnkCJxrEisidnj
wBdXbiglRhwfYvVxXU9iHhoZE/7Jnm7WD9n/en
xJls+1l/If+Uj4hcof2lPjDGucwTwJl5mvzjGL
M6USuEvP3dPY+OR/aeVLDMCFN97690YmJyY977
OnfCVOuplQblidP+vGttMudC6Wj0oAkkrL60Ey
+crt1um6PXsXwUEjuzRKvj3H+Nda6ER9SX5Vn1
PPOT/SCHAEdEz46jSg+EMYTxieAEQa0joADAEZ
P1wGnRNIJ/9AMFLcc5L5nTK6yCAjkwueDQpMeP
9Dv+SylBs/YU2UsW7it0o7g18mlzDaS/odGEv4
46DB5XctlgElnTp+NPw9Oja2fd8Vn/rPdJ7EAI
xPbfsHnsnyNd/yhFHoVqYTDmotCUhh8yTGQk8a
GcLqyxlKlQittPyBH8GGE3wI4ZANiCQyj5G9sh
tskoUy138K5GLGSxot+1pVEJuR9UEgUbLG1Wtq
Xp3jxl4iumzfKSSWwuzqGymSN5SHKo90NwOM/2
A8WT3m+CmotT2xyC8fv/gHJPggyrGN5LGfFn9c
nojScwxnSyvtX96KXsDo6Njf13mEAbjo6quvG5
2ofsq0ZKFd2JysivRkCzdIK5Eo7xCRW05i98jP
LC0gkBSCD996Tqm1dsM2DuwadhdkA7KcsBbKMy
DPj9xVSNbe7D7AkYWNCR8vyH7zcdFKro1zgmwu
NcbeiErjnLZb3XYN/IM1zMcDiKBgGSPRMaQg4N
t1DEhtZE1ABLnxhppP2O06aXzT8U37mXgeYO2u
EU0f417A+J5dF154A38uDMCWia3/g/97vthPXF
leFp13VudBhrBBDDa0cCSTzK+qXDJpeo2nzh14
T6LOQ6JhMLcMSN11CKWP9fP8rH34NM+v6mP1A1
qYfX/TGIBtVGHXz4TTXhM7gbzeuKZrasszAfS5
AITyyJcXyMj5l1onxkMgpe9/w26C1Z4Yt+qJ3d
9UTuL4g/HLBgwQ/AExfywv2FPjE+Xb9NRiM2tG
5ZuC5QdEKn7av1L8T/hzYQDGJrd90Qvfwmz9AU
IhrMCZIzdDELLKo04p6RbIy9vXa34XJjmkfX1h
lDkSu2SNKJAdLu0vxfuO98f3I/DrWH1QSquNjh
+3aES00kRkclL4ubAERHNJvVw5Yr9i2rgIhCTG
lzA2Kq3zgzT/kFJPMI2mjlnIV8hdiqx8/ABzfi
K/eryYuBIffyTyAZ5PzxekfgBKl5N5jvVEfuX8
rhXNTJ8Mf4+Ojn+JPwsGYN+11/+N4fHJUc/M7M
wMBO8kmSc1eE1rf8eEAxwZoJULYbI6IX+65qcw
yTymAF8fDH6cE8igx9453h5XypySqnKCf6MBZp
xMY+O0J8DqJaQ3WDq/ptb9pWR8oNt3ChmFUWUT
5yRyS/7XcJ+c80tWf6EcDTX+iAPKxxfKWCWegJ
gvYtVI/rRR4vIcjBKrx55fYT7OivjXhIeLaODe
Sy/9NZ8OBmB0Yttv+06Un/mKDDjD7WGd5pMKKd
v+hhg759Q1V54LM6sHTg26UmJ+DbPiIkO6PmWx
PdI659eSLsM3vzpZjhszcM+gZiNYuXg/a2Sd8r
icXoM7VV9aT4I0pPjSMQUl/BYf0uo5o12nQKJ5
bZ0YzUZ+kfLbYdzMcU9ARWaT7QLBWJrja/VTPL
DHFTkQZHNyllRuCfrjwSWNjoyF3YBgAIbHxj7j
eZ2r3X/HewfFPENyPkjccDnnEiSPg9xUXg5uLN
/ujlIGikrNkZ+QDKKlZPLq0jUdkjlsTvM1q9PC
zQqw/kAgSxwPXl9ox1wTx34Sqx/Qa2pnro3Bho
mM+lyuvJofE4kD35BKTk39l8qUtCf4U/NPTD59
u9DjHW8Qq4fzK/kzOuTlTrLf7CkpJU/4FOPDB/
bsaebUifD38Mjorf7vtgHYftVVnx4emxj1jS/M
VEGDoIxeSZUwgYwxSYQxDH+2PLLlnZpsB+62+f
yhPnijI9tF6AYr7yJ/EjFU/Yj3QdIjCOcMAIkA
7ArnhBJFxIweDRD5FcIDpgSMD84vIpSo/kOWdx
D9lgHbyEez0UYQ4mSrluXnt5M1LiDGJdTs4niH
cSDFrxho2V+u5Jo/bpQ0ww5pPUI+mPyk1l4Ov5
hvPqxifJEfH2YcuNyvBS3MxiX90Mjo2PYLLv10
+XfbAGwbm/r1kHF+jnPHmNb79mDCwJgm1iqb21
AeUvjSTpNsV00uq1a1r2avQz1eqIQRcUiVFySE
TwujpfRKB2GuKRF3DwQUswuE8pCsP7umRhBChH
LIGgHOT5y3zsjIjbjQKVLloc7q+/YY/4Dkt2qX
DUfSX8au8ACQeADg/fQMOsmu7yfvTqOn5FT+7P
hA/QE1v5HP9fYASn4XS91GNR6TE8N/p/y7bQDc
yNgveuFaXFhgpSCFUXWO9ODyWbaE2RsPoQxaCJ
0UIscsq28XTpVzhjDy9l0s72J5PXlSKZzBX9OV
5eeeAriR4DECvaaVFUZhiPUSqfqYTGnjGxHNVb
UEJewOcZL+Z9uF4h/K2NoeCFg9oXni/YWJrAm/
oZ9pv2U/XX6c0DS+TZ4SukNyc3xYu6K/zpyPta
D5udnwd2touL0b0DYAI8X63zNRvk/sqdOk+DWz
KBCSBEvJ07U/ZYSIjElFZpARywEG/8jwn1NOJM
bHV2CmGSWeAm8HHsm4kpNSem4EgdyXczzfovtc
aBqR0RmI01Q+53lAGd3Y/5i2zjUY/KK5vxZ/Lq
kQyH/phxhIOcEfwOWAz5Mv59g0MQFxlqdDjaCY
ejokjQfI7u8a0MLcfPh7eHi4/WO+pQEY2jI6Pu
obXVycN5l1TBk8s1WSSwOEtqXCB0P4HESFNR+r
L+8bZ8JgID/3JMCi9kk3GJJz/sx0XS9qpNX1aK
HXCCPHS1YQDhux/nIj4JUTgDRGGeMgzgUQKx/S
rLwyll4ow3xo6+b7z/rlQSLedrbxhtFfhojO4I
8EYwZ/rF8CWVWMQ4wTkMwP32KGACmZP8gtSX3h
E8P7FcYHlM6n7u8akF8ClDRU/6xQa9/VN36p1W
q1G11eXARWmDjxSSDfdYKFwJYn4HgyM5lhTPWk
6PJgg5WZDN683b6sLwiHk8YtChegtC1tT+fj9U
AJU4IwLvILKybQUB/4fEghTv5wDHEAJNF13g9P
dYbIr6/HKG+Mz2reDTD7S7EeF9lh5Qg5ZBXzHe
aX99OpfqrpdECncw9iPAAk3wiktL9g/e3qG4G8
3BpQ+Qnxto7XPJbHglsjo0Of9W2VH/0UwsOENn
a2G/cRbFANdw5Qws/+0O057T46UR5JeanMHvmd
gfyymBP9iHyp+r2XwfhN8vF6WH/lssAZSOM7yk
rW6fy+fnMswCpv8ZG2W2VM+Ic0noJv0azmFxl+
M/1N+ERjP53uJ6DK6X6ygoQULIQRSvnk/TLHh/
FJ3cwHkJmPtaWl5cXw9/Do+F9poTV8q2/r9Gnr
7D9bk0AjcIPQ+fJI99WruySEKGkPSNxH3i6y5Z
sGF8K4cGMR+BZCJTqSGB3nmLRa9STIHZE/GjW9
ZpT1E0vDZZCOs8VvQCIVhDHm++Rs/DQSh3o675
OzZgNDFlLaHkDKbxgvNn5I2ucDXMsVpLw0t0ds
fCDBKshTGA7w/spyanwQ5dnqH4QHoMZHtLe2dL
r+FaGStrSGH2xtGRn6tG+87R5EbTeQtDYCBDQF
OsIY+a/feiETk+GSSUzdZJ5W+Q2kTvl1oj6B/D
4Na9YcUzYnJ9toL7Eu/BLai0aEjx+csWb09ft8
YUAgEMp/448jpbB6iOV59ygYc0ghFgMquqc+oF
oAABAASURBVIE0EKtjGEC6LHMSUXn/ARM8UiTP
xDycly/eMZafWQ25zAMkyOnxySA5ax+sHj4eMo
1Efnj/wIyuHg/d7lrS0iIzAFtalxUewJbtvvHy
9/4iV55FgomkFC2tnEQVJQ6PSQiJnAwk7fJJrC
7KKIlyyA6qYC8RdlaeMSyAnQwl1tfAsK+GCWYw
YpH/MH4sv0QqLjQU++u0cLH+kXEuoF2cZL8pzk
dqlMEGHmKcGs/2a34BYTRTJJcxAdYwuxAbvjQG
xccbAKzov683ts/mS/BpeTqUzm8gp9k1xie2I8
rr/hGkjeAeANaeTi/FJUDLuaki/jc06hsPH/5k
nQNc4sZJpVDcisGE4Tmw7ErYhLBqz4MrIfFizh
AGKWRk8JvEENSkVu071p/oifB0dXXQyF1V7KRR
UN/jJ+ursoAyqsooNSGHLs+uot/k+2HvBnBhD/
mVp9L1Wp73V1Wf9pPYRfXTIVmbcxTo7Ok4mCcC
63o6jo/TCqD5lMvVOB8O0na4xnl06+wBBJAv62
+5iZZrYcg3HsZTdI5vyUjljEYi9k1OCgzPgRdA
fhI1YgRhIyVsZAibgTimcnHGbSXTV8rc5/xD3e
f95ZPLs3s+EYpTpnxVIkUOKM9DnrQL5TlSCs/D
jj6b+QGs/jv6KjoPJi+Mzwg25Lshxj375ZxGT4
eNT5h3YuPh7P7CGUhOcjwFn9Kz0fkdG3/eXyEH
ZOzqrCXRSvjTudZYq7AArTC4Db/2mwSu2pVFZa
n67NhgNnsOUgqQGJUUwX0xp4Q0SoecfGdMYlN5
adyi5ef8OPbcpyEQSngCoqO+m051XyEjH3dR1k
X+YZwL8O3HhgxjK5U+QVZwRhi/2riydsH5psin
ss3MkzDGi+tUKMeVhrOVQUjBZ8M5gsgQMwok+i
s9KygkZwOk+NT9JZIdoMQIwfZU+PJayc/Z0spK
bHxLqzXSIje0xTPR/uGPbhE18MZ7g8ZJCBbTFJ
Zuov85IWXtMf4CAjDlBmu2CfnDZIEJEVT9gl+I
9qGeB2o0VghKwsun4yw9IgdtJAGJrBDIKpQQcn
55+2D1SH5juzU70soDwqhW/BEzpjCQFaocqfaU
XGkSfEpPIhkffyO0Z8UA9Hwwc8wymO8usHqq7G
wAvfwn/VOeCuvvWpI8r9Maam0Zrk4BBfcELjMJ
LLoKNteJcMtJSAYTzhAyoAnBoYUFkhHZXsPaP0
qR6mdsPyoF8yB8fUBq6eFkfsNY2ciojQ9rl8mm
gCJengmX3a6DtBnONnKIyGbz6wJ/YPylyOpsPk
N7nZAVqx4fsOZSPlX/nNT5lE89TsjOJxcIOZ5W
DEAOixe45hOPxMpxRTl7Kg8DeWoVLkCr/O2/9g
NloYQl8hZKD6KTFsWJwUx3D4JRCTd8wYoBNZeh
Xbh0UPngITMJ3pPg7YikOYlqMqCMQn0jUXrU5Z
RyCqOTWkO1zACazgV4IwcmE/osOUcqe41MAFwG
yS3+CHmEdMzRoNA+V678GhkMiaUyQrENxpZ5jg
CMX95d3j/SusQDfHI8ZXtqXJXcdj7xyBQmVOjL
W56Knn/e4NpSeQK4xfdnWa+kxSQp3HIS4+hJYd
Zrel+7SyYZTKlie4iWkWBMoqUMYMpZ5xJ+HyvP
jQqUkoMZB1etxaMxTK9a6aMyi44jNQZqn5yi0X
KMPxhGCxxZwZAHndbIVU4beTifLs5vsjyDMuq8
XSda1vvy0jizhlW7VYPOQHKFrKyl+C/y/WPjEe
aN26BOnoowIn48G/qH5AEzBsj0T3oS60ktjjwV
yag/gMQDEDKoEDb0VSN6mDTSMhLqSfJ74Xa8Pd
2QNelo9FSiMsT+5txa0s36+tjVCUsOdA48IhpZ
Nv5O1ecRwJnlMsgDhZChHEllZfW4UA8fRzaArr
s1sh7f6m5ENj4MHdfIxPsX6wlGifdPyyHQ3D82
Hv5GBLsOMQA1j13FAKAr5O3Z/SPO5zpSSw+qFA
40CDWi9Hri5dApCq/LWWtp7g6pQWT1ROGEUCLO
p+nhGP3NCVl0j13FjTAiEJ6AMAqAYbxgGK8Msj
pjzVsbK4RxiuVcDiETfqGQB4rfPJ8Q7YEhHdgD
zadENnNrF7Ee7qmkxpkkn8Suq+kfz99F/+Q8gv
HZxTyo+efzgKR/is91pFYcnKBGcS7Z5NvM8XKy
M/Vj8P3fahB9hWq2ECdXDqKfbG45HWsvs3tgCQ
nvH0khE9mcS5QwGBs2TML4AEqJUyQWSCmMkDJe
nk0/Ttx2EavQKJeskWPOTHvN0X8k7REk0iFFSD
B+GULKAK2KGZBUbl+B5rNxjWyCQa5/UV4Fv6vp
H1j/kJ8H2R6p9uI4mfO3ER6An5zIVc0zu/JBlE
Iay0WlMdzZ0KmoTIGYuxcmndVPrBxXIuGm8/aA
VEhCc04pX4xqR9uk3E2mBHyYoNuB5Jeg2hEFIY
1lO22cDBRSlQqtRh64NVgjG+3y/iaeCvH+yZZX
s0amzHhLJHdoipLzecj2j/PN+0dd9E82J8DO7h
9E/6z5XE3/1ppWFQOAIWzgnQTYIJJAwtQdYkLi
HGtPrvk5oopZYfVoJeD9sfhs7F/Nj+BTaA2Y0Y
sNhtEjGSXnRivaIG6EKJSTyJNZI4tyzvAcDA+A
jXfkM9YTusmUzkSqpH9o7h94/5DvH3SFkODD+P
TyBdbf8ED0j4+ntXzl87qK/oUHnjagf+tIHWMA
LhlEa/AB3nt/niAdfD6IcRR5ewHR0TSIvmCdnx
mXKMycTwg+m/sHVS6n7CyjsBHpMiBBEGatcmtk
2a/EWiEfzc+sPYWRhYE8UOWElIv+cVts9w9G/9
DsqTj+BwQYyP4hY9yrBrqfBxetxZn0DxDykYLQ
uREDGNKDykxe7JSzA3PeXXHOC6OT+VHnb/H7df
5E22T9D917N/7jv/U3MTY6ytjtMBhu1Q/SbJTP
zo+/emNGOhMTfk1vvvMOfuu//x/BrUaMWSgj4J
FohaR0rQgtivl0OYq2JjCm7rukfZa/rqc8HS5s
oFE/r2difAL/7Hf+IS6++CI0E3U9bquu50zLGv
TYNx/DH/7xH4lx4nJijZ+eB9+U1LO6/Ep+Hnw9
60lDXPgiV4BABK/kIh+Q9xwIfC0udd0Jy1k3wB
Chuu7YthVXXX4ZJicnsVlo947tePCuO/HsS98N
9ySSGwHQFFqE9tnIyhCSteSNVp2NIY8SVlaPk1
YEqafCEZLwyEMP4I7bbsH2bduwGejVV18V/dNG
KvXE1Py1icQ4CQ8wJGP92hNcz2XAGcQAmHAJ4S
CG5GcSAyDh9q2v3esN7SoMwCOFZxOMLOpxBYKy
C8/JVTm62yevh5/WIAYQKkYwOrFc8xr5kQfux7
atW7GZiPdPe4jn+TkAdoMLdV1BWi4XA2DCz5UA
m4vKo5d33XITrth/cUSA+lknZBVEHnnQ/drzTG
IAbCI4nxLpIp8333ADbrv5ZuklnuMUbacRA8AZ
zIPP78sLTwzY6BjAGp4DMDwHAF2fAyDItRCEod
00dOEFe/HI/feGDnZEVr1m5BmQegBhC1NmQ0Ce
0J6FPFAZeHuRT4l00bh//rMPYe+e3dhMFLFqcA
4gKikg3BVPwg1y0mjEQXSpdnNhg7Skm43Gi6Dm
HTdeL5DVI0a0jcxoaiTWSKKMZkAq6PFzzDhTHn
m0x6CEtmmf/Nabbi5/cAKbjYQHUN0Jf53n5wCQ
WDQhxIDhOUhl9/WDyHBPNyfdcPXVeODOOxSSMm
R1/DAUKWRGQIz6Mcx3AbT1ZPUDrjkGwOe1nsDo
GNieyi//whdw9aevxGYk4QH4G1yeocAPOOsYAL
CBHgCIGxoVA4Dnvdt9cilkQbhC7U61Fy0jsTQb
401HZTDwc2UwULnrxIxnSRERfEliRjbjATjHkF
xZWeUBpDEAJsxwgrFonO399UcefGDTBf9KisPY
w3MO60gtOemAFLKaScjJrnMJoQm8mkIGgSCxAl
8Q55UHUAYDb7/pBkxMTIjJTpEDEOsvQCA3fH7I
qDFX1kDBA6hyBiNLCnk4UsF7JvmTjuXjm667Dr
feeOOmCv55ihhnxADEPAD2bgyTd8Mo2zGAjfQA
nFNA7jJI7gRCCaGpSbpBaefatQnp9gWRFbLNSh
cXwcBf+fwjyJ0AFIDBkUMYWY8cJGQrMbasHr7v
H+aZGQNhreGNgm2cvfDfe9cd2L17FzYrdRUDYP
NSiXM81yImdLUxgHWGwVZ6CCQTAyB1SCX0zRIy
CCELhxwQhSz1OM4fD6CkEv0fvPtOpGtqStaEiX
Y7iJiKf2x7DnW+BGmghFDtBvCCjhsVSP4Kevi+
+9SJzc1FTkO/GQMgjp3IvssBKf8dYwDrDIMtju
w1u4abiYDQws1clbCwGAIxIWUF+KBgk3sAJZXB
wIfuvkt6Vo4hjlJ6PrCNa/h22iUy640xAGE09B
pXeJ0idqAQi6rg31Wf/hQ2K0XbK5EbejwznhwQ
9SjUSFG59TwmMYB1ppbcQqqbFR5AekwVzkJyhH
w8TcojID0WKn80DtjUHkBJO7Ztw9233pwoI/cE
AhlGOUUOnp/kfATPgXiSeQ6U8RwMo444n/fedW
cR/JvCZqUAesiMp5gPl3hy0dWC0JtQv5rH5BzH
OlNLbiFxrhDWIJFJLjROIbmylAB0TACss1UGoN
M5gs1MQ0NbCgNwS/sFGjvA6nOSQBw/Puy2NK7E
yksrnK7hE09CWmknEIsDoMPll16K2266CZsx+M
cp6EF91fPRvqtA0jWMf7KaYPMoYmFYfzI8ACi3
L43mu0Z3k0wkT4WNAG5R2/VQHETa/B5ASZdfch
F+5YuPII3+8z9grOGJGVeka3gF2c1rTp7WA0/M
cyDR3hc/91lcfNGF2OwkPducB6DnQ3sOyJRDGg
Nizaw3tZL35j1XAFuLQgkf0PRdAJE/8Ryqhhrf
72fJzU6TZTCwcKNLikrKhAxynKNRZWtOlZ30us
w05g1nz/UE1PMtkQp46N7NHfwrKYwv7zggHIF2
0hif4DmQrlB6DhJc7XcO1ota+u0+4kLH3BqO5K
kHAGkh2eBwIZXCJpEJST3nhwdQ0tVXXombr7vW
ROA4znlPoDn6T4kwNq45hfHgmCCN+eceeABXXn
4pNjtFZI7gxR/kxid6Yno+AO3ZSZCUu2HrTS2T
aSijAM5kNycCM0JHzBMAQyYBQRBjfD7Q3mIP/d
+6/17D8lMavVeIkewbq+AJN96AXF6F+eHGRUir
RCYOAg8V/O7csQPnA1kfpBUgB+UBEKkYQKzLKU
/Cg6mcD9/u+lNLuy1c+PxFCk3nE4E+Q+p2Uhce
BNgy4fyg4aEh3Hfn7ZgcH+dQ0H4WEJ9sxIjR5r
qygDhsfCHHWwKTOm8Q5r3MINf83qhfedlluPv2
29snGs8HSs7y+4uB3NoYaA8gluPz6ez52ABq5Q
NAzmYW6kWVmlnBdC2lPAnmQXBPw/Ig+PcEzhe6
/JKLi2Dg56pEkCqp5AJhABHYkzcAD1ncnbSNuD
No6qMRAAAQAElEQVSNcH7/H/jCIw+fF8E/TwSN
kgjjFcYHDvY0OAmqpkdnn+uQ6+P1oZZslB0+AW
W2LIzzACED49kwDgFJgCQWkMQQziMPoKSJAv1v
v/GGehwogxTRWKfLMH1ugLosH6VVfn2YbM+j+O
P2m2/a9MG/SJSAFvzFycM+XJlLskCVknkliIAs
0hOB60ktjiggFp0HQxbIdJZJ4kBu7wbwdJWMng
a4XwWcVx5AOY633HADbr7+WmgPICgr8TUn0O1b
g8mxbIJYxoVhJ94Awvxyj+Oh++/DDddeh/OH4p
a1Hi/hmfnnziUgyT0APo/VY/YuB6s+Add1olYq
TATNjUuY54PChZBSJCfptkYhjBawuvpi55PaS2
oHAx+4j40rCeQNabDxBEOaNlXSKZCJPRZIVXsa
TmYQwp5E/x+8H7t2nh/Bv4p0jAQZz0h6YhrTBK
o5mPNjz+f6UvJFICvgodeaydl+nj27GwDlhubK
47yldjDwjtslQjDhIiANwEIjhas9uZBitpgbg9
zZf8jyLEB1+WX7z6vgX0X2vnzntwC1B8AEXRiN
hvMYG0CtNCpPidvCkVwIU8K0FEaBLICKIfDyBO
tcwPloCy4pgmt/6fOPCOX2G3UB+V31NCCFsLk6
DWa0Idb+TeVl+1X6vrvuxL69e3FekfKMhF5Ajl
ecnyoHB/4ETIGOMZ2NoBZMJOZCEXsnkFxcdcCP
dzYWDNF9bUwoeh6iPM4/2jY1hc/ee7dcLgHgtl
R7ANBGkz3g46uNdDAj3EjzeQBDtuL/h+67F5OT
EziviPvzwgh4D6DpLUBREfuX0vntlQcAE8nlbk
D0AAg8v3RLSZTPxQLS9jqfCzifqBSoW8tg4LXX
KuQ2ostcxFQ63fdngV6xxWdbE332/8F778GN51
XwryY/7jpGwsbJfAsQahdLGd3UM6PeeADySz+s
E8IvBANy1+BWcg9C+aHREUA+FmAEXM5D2lMEA8
ufRpP7/c0n/qR7imTfPwK9g/Uqtza6+mz7ww+c
b8G/mti4pWCWegDOpfMFVdwC0eRE5wZRy2Y+sq
GBHMrdTw+lZPzUpFyn8jhvaWR4GHeF7wRQumb3
VwuZPHILI1s9d8G68jREfXG6KJSfmpjAbTfdeJ
4F/2qK0F4lBRjycVIgCn0uA8pzgNot2NgTgJ5a
cLKPAliU0FjID+7+gKDPBUQkd5nyqZDS+az9NV
115RX4pc9/Djbyc6WXaf5bjMKzc9KYR2PB64E0
OlStUX/lS7+Ay/fvx3lJEaKrZD2gwQOAegsQyl
P2d9h4UqiHz8/GngD01Iq8lX8Qmg4xyE6QGAxu
ERHKE3KxAHk4xbePZDDPVyqDgY/cdw+yyA+Zlm
tS6Vl1t++vyyOkH77/PAz+eVIeABjoVUnpzgNg
y2DEO1nwg5gvb8Q3ilrpWry2dEknAOnGWK+WAq
s7F5Bxn1Sz5yOV83Dt1Vfjikv328gPhfy12ZT7
y9RYDHVaIBr3BFB+8ut2XPOZq3HekkYjDnqJh6
U9NV9Igmd4LMAz3aXZCGrxQJF3/2qWU2aEe0JJ
oKnTuQDt3gR3E74e+zzARtPS8jL+9M+/hie+/Z
0NnQxNF++7AF946IEq0QXy+6uezxSZYp+sfX8G
WLj/rruxe8fGfvL7xMmT+L0/+J/x9jvvouekpl
/srgjwSqP4LvEc+DwhjRn4BxtIrciMk52peIKT
0gEuLdIrVe9Dh/JQViGmeTIOpjyX0AsqT+Rt2d
LCE88+h5nZWfSKyhduHrrnHhvCGaLoNXt64i8K
ndB2pB4XF8qJiXHcf8/dGB4ewkbS+x8cxL/6f/
4Uy8tL6A/SnpYct8oYyOPXEcS4lYB8d8A/1p7D
BlLLt5nuBpDRmepOFDZC9ARy5ZH1BKTQUXLtNT
1+4Fl8dPgwekmfvvJy/OIjn9XWVqzRk3MVADOi
+sSftN4C+SFPHP7bv/SLGx78K9v9yc9+humZ6T
5aB0YlTr/MZHkA7AH0fCG75u+pByA7kzKll/IR
SJrOBWhPwFfAyiGKnYwp9H72Z+Zm8cOf/LSnxq
gMBt59+y3QG8fBbdTLMEjjUOUqyUnhqgs6mRRG
/I5bbtnw4F+p+C9/7xXINXSvSY97CprQHgDCg2
S+oqcGO3awgdSSTKUIHJf8Os2MA6zyvphEflIx
hDSmENewvaTxsbH29Xs/eK2ny4By7/2uW2/FFf
svUWvIOB9a+bXxrUiWi54EqyeMP+Hm629o/97f
RtO7732Ax771xIYjYUcSoCc9LwGSiu/O72ZQrz
0AJyZf7OsTN0iOpSnTGZkOax5fBRHk9wbkqPq0
GrOe0M7t29v8tJcBH/d2GXDxhfvwhYcfishB6R
ZqQCJoRIEQKmeeG1DnOorr5z/7EPbu2YONpJWV
FfzwtVfbXkCv5z8hAZKAPG/BlmHKc3F8YpB6Wn
C9OQHoSbwL4C1YZI6SWIBAFC2EKg2wzib1aE9A
ubU9GY5Inu/pYhnw8zff7OkyoAwG3lO+JgwlbF
DIX9+Ry62o7CFtIRkiAk0Vbn8vgn+npkv3//tt
5br88suL9ofRLyR2R7inyo1BlVF68QwUAbBlbu
pB94LqGIDNnBULEKY5ESZ+W78goetxrBpS5UPJ
3hGz1N979UeYnZtDL+nqT12BBwul7HrNr91RkZ
Et13R9xR+ffeB+XHLRRdhoKqP/Tx14ps3XhcUW
6OhY/3x2zMEhWe4CxhqeDzsHyVr+lfEAenMC0F
MLCjko1zklZBbCCATna3lRD4lyVkzAiQZ6RG3l
qDygF4qg1KFPjqCXtGvHDnzugfuQ7vNn1vzKU8
giPzcGdbZHHnxgw3/vr3T/v/+DH/an+98mpgcC
JPX+P/9DemoA14t03nrxE2vsXQAnhQNKOEQnuS
fglJsjo/k8zT2BuiG4xBNwvTCEJnk+3nr3Pfz0
56+jl8uAdjDwtltx5aWXdo38fNx9BjGfCvnLbO
V3CXvxe38nT53CSy+/7NnsLwoDiw7Rf/DFPeK/
8lxNNB6yXC/kqwWFAG1eXGqp8vv6EtGhjAdPo6
ke5jbpwEmviPP/vVdf7fky4MK9e3HvnXd0RH4B
oQ3IH9Ks2Oc/+2AR/NuNjaYPCvf//3/88fbfAW
T6hQKYsfGDWvNzOeZGuK6AGEjK+ettf+U5AMPd
l54AhCXjSpt6AhCeQE5oU4+iN5bQohD4Ka7PF8
GpQ4c/QS+pPJlXfScAkT+kyA9lmzXSp2tYn41w
6003b3jwrXT/X/nhq6I/O3bsLIKfY+gLYuJp/g
ZgOpBs7V/diMut/tj/9yTPAXg3vX7Y7AlQ4glI
5M6vMQHVeQBpTKC3tLv8+AXrz9vlMuD113vO3w
3XXFMYAf6WYP0gGCueJnNZVxWr9vu5Uf7Lv/BF
XP3pK7HRdOzYcXz7O88J+RkZGcbQli3oF0rGEU
hArLvoP0mPm89XD0h5AEiYlucCqn186d47tgqQ
CMRWBcbuQvVM2D0dI+ghle8C6GXIcy+9jJnZGf
SSyq/yPFJ+Ohyp8eRGHMYaX6Qh56ekzz54fxH8
24qNpnfeexdPPX0gyF+vlCFPDBTB5VgiODHwi+
PfX+//awrvAmihCZ4Akepsug8NhfyxHoL0BEgh
ETXEBHorBIEronB97OneHwoqg4E333A9JsfG6z
vS6GpPwEZ+qOUYtb/3d+uNGx/8W15exvdL9x/2
crBfKPHuKRcY5+ApET+Ud9ID6CXosXMATiK3U7
sCznXReV+A1QPLE1BCSFZMoLdSIN2z6lKi/8s/
eLW9Zu0lXb7/EvzKL/2CNJJSy421J4QHhnCt5v
W+u+/E7t0b+9pvSSdOnJTRf+cSz6sf6Iyi/yRj
ZonnVWfs6e6SQG5/5UoJSk8+gVk0jjyIyA4RE9
CegDQCMgDZTx5AxWdIF3y+/MMf4tRMb5cBkxMT
eLgdB1Dj5SCMNrttrPmZsUX1ye9e/N6fd/81P/
1Gq43+t8lZngD6IvrvqaUW4Uij+fIbcxCDoAy2
Am5SCKpkVXqt3uj0SQwgGD9E5Sn5+9rjT+KDgx
+i13TDtde2g4HJ2X4wD80ytkCyfPvldvDvU9ho
qtz/HyZGq98orNnV+FL05+uMSARbR/9heBK9pB
Z3v9sk/BMAHPnrb/xF5tM1vSxfIX9TTIDX32t3
iJMwToBYU7/4yvfbwttLagcDi6Cd3k1p3OcPa3
4Ia1C+9rt1amNP/pV0/PgJPP/CS5m1f/8Yg8QD
djIQnix/A3giWfZy/ekTDyAeUhDQDjR0BmI5oJ
E/1sPSMBCIjJgAz9BDkssdeX3+5VdwvFi79pLK
YGD5O31XXnZpO62RKUyng7HmjxkmJyZxx2239O
ST32+/+w4OfPvb6Sq0zygdT2Z0OeILsKtjAU7J
j4itoefUkr3jTFHSuagE+uvBBNIxAJ1Gh5gARX
e7H6gaDt9PYmtowrPPv4DX33oLvabyZOB9d97Z
/ts+208NyI92xvKrPxfvuxAbTfMLCzjw7LcTLa
jkiDC0ZbhPloOkQO/szv7L6D96TpXZJ265ABYB
E1fhFmtPwEWLF4hWERMInobrCxMQjZtEAL9Mee
Hl77WFuJfUPhl43z0wt/rUMsDfr//wDwr0v7Un
n/w+cuQoXnjpu9JFQS1HRfKSSy7uk9eB5S//lK
SVPLoCMnZUpfsz+u+pMgCBO0I84QcgWcNX96Rb
rPY5hXtE6ComAOn+98MygBgf0nJX6ceeOoBDPf
5eYEnXfOYq3Hvn7UjWmGq+Ej+7yHDLjTf25Ks/
5Vi+8v3v44evvsoZDXwphntM0rMqyZRPYWTl58
FkDKZ/lrkl1R5AvBHck3DfMZmRCG2fD3AwPQnl
GVTlfVK5T1ooekSJUWPXt997D6/1+HuBJZWf7L
7/rrvAvxRkjit3YeoJuvv227Br105sNJ04dQpP
PfMM9MnRBCL7hIKHKsDNSRsl1v5pLAZW+T6gVr
oGYwnlpoh9TyB/PkC4n+1/kY8JxIwBsbi/1UPS
RkwYx4Kefu47OHlqGr2k8qs9t918E1N+SpGfeX
hcye69686e7P2/8cYb+OrXvq6Wi8Sxpm8QsiR7
7U8htgJ/cdLoCs+BMrttPaaWsGSEpFPcXSHFPE
fsbKBETCqEchP3MFzqPvWaiI1LMGrMuD36zW/h
jTffQq/p8ksvxcP33RvGU3tUYkDr8X/o/vt6sv
ffDv49820xjjoGRdzK9gG1p901ffdf8c/l3D92
/XH2XxPbBci4u6GzqSfAEZvHApyqJ1ZP0b1nng
AST4CAvnABPH81chrXA88/3/Ng4I7t23BP/Z0A
gTQaoern5f0y/47t27HRdPDgh3jsiScSfvSauR
+m3xOXa8BAcuXxxuUCBdDrl7P/mtgugI9WOnBP
QKd99uoqEduMCdTFkgAI8wQitEIiQ6+JOl8ff/
oADn50CL2koaEh3HLTDcnyy0L+kibHx9sfFinL
bSSV71C88NJLeOvtt+NNHjMC+k75S5KHrVyyTI
78EzuBDSsvrAAAEABJREFUyd/7RyyvwLTX1OJu
CXe/pJIjAonhCfB04gm0H+hzAmCWk2sVpcahx5
Ttf31565138eL3vtcHLwjtx+fK3xEkaaXkeFfn
Ah4p8l1y8cZ/9LP91d9XvifukVr7U/Bc+oRy4O
UfB+yiJB2XwyTL9xG1uLsYJ0EjdxR6yxOwYwLy
22e8vjAEFD0MQUrJekbEtiTZMWidfuqZ53D02H
H0krZv24Y7b7sN2noKoavH/55i16AX7/2//noZ
/PtGvMHlrGZQYUrvyUBwJsAC8cNjDn5wfSPOFr
WEcLBr4glklL5NzIOAiAnYJwbFkl/HGPrN/fNX
yqefKeIAr/30p+gl+WUAWOylfVXzVgYMb7/55g
1fh87PF8G/bz8b0inye377ywEIoEfWrkpM8/EW
oIf+i2lwavG9GDOa335gdEZ5Br68jAnAfHcg7B
IQVOCK+mz21dq04Vp+067XwcD2MuDhByIiBaMc
l2f3330n9u3d2F/8Kenghx/im48/UacMuXJMPv
pMW6hezJNSeo4G+q0/Z3oO/WcFWnwNbu7rn3FM
QL71lz8vEC2/8AT6gihEcztdH3vq6SIY+BF6Sa
VbX37Su5o15QnUQnpHsUyYnJzERpIP/r39zjty
fvn8E9Q5hj4j6nLfH+nJv5ChD6kV14g6mg8ZE/
CIbcUESLqZaUwgTi4cdyCqGEDiafTLYJERw8ik
33n3Pbz48is9DQaWZ+dvLdz7kqKHEsf38ksva3
9HYKPp6NFjePLppyt+BHIieYGJg03/EOeLua4e
8QnCo40egPIY+pBaFvIm+5ZIJyeJehKfVX8hgJ
RFJHVOgHkeoT70jxuYftONhJvKnz/17Ld7Hgy8
4rJL24d8rDXp5x/5LC64YC82ml778Y9w4Jln29
zINTMlyJmATB+QZEeDG4l9/7A6INWfvjNqFbUs
5LU8AXPtrictWAPEepSbFOt1+dgA+sNgxgAmBa
H1aXGtO3Dgue/gRz/9CXpJ5W5A+XPiTvCPNn/l
kWH/s+cbRXPz83jpe6+oNbNGfgiQ6DcPIOGHZO
wieAKAWOpb4Npv1Op+Xz/jCSg3J5yAgjrTT/Ik
lbVLID2B3g8aF9JOQuufl0ZgZmYWvaJyGXDD9d
clSHTjddfh2quvwkbTh0Xw71v+5F8W+UnFAKi/
EJOhkQlqToJBP771l6NW9/v6sD0BVh4k3SW+Ko
iDln4RxTIy/eEBdHuN4/WVr38T77z/PnpJV15x
Oe69644agaoYQHn0d9eujf3qbxX8+y7efvud6k
ZbXuQ3Ji3k98jZN8Tc/+gxVwwKkKzuQAS2+6oj
KbXMNTdbq7eTq/AEzO8JIF5Cvdn6Cf2yZIoxjE
5XhPTMzAyee+EFLC0toVe0a8dO3HX77ZG/0v2/
5eYNd//bwb9id0QiprHbpJCfg0jfkFBq6alyve
BGAqJEf1JLrrmlslI3nkCd33sC0UIiHQRer3aj
Qv3sl4h6TMG9W+X1W08/g8M9/Dnx8me1yt/48+
N6+WWX4aorr8RGUzv49+yzETGD8vs1MzHk51/N
Rf9RWOuj/ce5uu+vqWUpuaeuYgKJErf/BYQnwO
shOZhm/f2wB0Cy/8TSTqUh7//gtR/hlfJz1z0U
gE9deXn7ff+Sn/vvuXvDf/G39IRK5RfnEYS7TG
q516+HwZhWK9DK7ftrue5naiX7mAy6tfJankCV
m5JAGXzaV8f/EMbCqr9/dgHqv2SayHzOO/69wg
DMzvbu58Tby4A7bm8PZHn0d3x8HBtJ5Y+pfvkr
j0J/qSj9Rp7+fkG/uQCOo51Udi6vDtJjdn1lxb
LU0vvcSYSuJO0JgLv/fF+cxGRXd6Plj/USa4jX
T6y+HlNet7t6/uVHv97TYGC1DLgJk+OT+EwR/d
/Is//lbyY8/+IL7Z9SS9f8GjE18usB7jGRlF+p
7MRAz9oS739qRfeLCYhAbCRGISarjCS9JOlR1O
XCW39Cu3X9EG5WzynnyVDuebQGJfo/9/zzPQ0G
Xn/tNfhn//i/wUX79mEj6fjx43jhhZfQvOaXSp
Uif58gaJDj6o9k399Y+/fDFna3pHYBKPEEsjEB
kgERiNgAiTVfUr+z6k/PDfScHEW+2x1m7wD4NH
8OiGsZDPy4h8HA8os/n3/kYUxt8K/+vPbjH+Pp
Z55Z5ZrfG4P+8gBIgRIPYMf+VM/OpbW/p1ZUWk
R3BkrJhaWOBbgnEGwDB/oa+fmaXiJlrn70BzFb
5bpJg3lAxfUHr71W/fbdOSYUZ0Nl8K9UfomUmT
U/qrRYXvbZUUC+zK3S+ncCHPpNbFdDLeGWuSi8
4jADR36dJn6Sj5QnAHQ665+cG+g7BJAxkq7SbI
34ZBEJP3nqFM4Xevvdd/GVP38U5j65WPP7EiQv
Clx6Tdohzb/vf24a+RafHO0JJJOllge+YPKYKD
Em4RqQQdYv1th9YlPTwNVqr8DXvvFNvP4Xb+J8
oDLe8dxz38F04QU0rvl9AQNUhDz0AQXk5/JcP5
Ag6c5JI9Dia3YH/ctAqSdgxwQonTyi5JhkQEpR
f1WoH78MJD2ZzFU/N/r7zLef6/nHQjaCPj58GI
8/8UT0/ABjze9zSzlIl5XoC1JYx0AyA47nGLXE
mh1SiHlMQCs3u4SCPAYAeGV2plLw+uSg9o8l5U
YvWH7YSBDTLlkWfPPJJ9tfxNnMVPa1/LmvH/zw
VTSv+QHuSVqBZf5CTa9JGHnt2fIM5yi1kjU7xb
V7U0xAH4qptJt7AszycyXh9dfIb70F2A9Dys/S
x7Pq1I51yDTsdC3E75RfDv7uyz3/cvB60uzsLL
73yitIlntY3Zo/xlDQF9QWaw2CDDTPZeUvqZW8
neUMd7bJE+CWWkxq5q0/ZUFjO+xEIvpjDZjYuD
O9Fv+/UBiAzRwMLIN/f/aVr8qz/YmnyJSlFizp
CUr56Acy9UCv/c9hapFCsASpjXRJ2eg9uzp+H3
qSrd0C6jMPAFx6m9NkpX3/Cd947HG8sUmDge3g
XxHnmPUn/9p3c/v8daEG5I8eYu9Jn/WP/dskHk
D5D38LL6brvhnIr9fwzB8SFlFbflE/pM2wjE6v
iThjiEYvpBXjpDrEbEWbDmzSYGA7+FfEOchc80
t/vnHNz8EA/UHBU3WC7ep6jit/SW0DwJE9OylM
CZKz/kiV3XL3/P3o/lfomI8R9Jgio2zWjfv8Gs
op7S+uj5XBwIObKxjog3/f/8EP4nxWD3wOeWlA
/pCO2XtOYXq9R4fNgfyeKg/ApwLi10m2hosxAJ
cgNmBsifAb2u3LWNK+WwMmjOorZdJ2gfLLOC++
/N1NFQw8cfJU+OKvHAaH1a759bmBfiDlsFTXza
H7bQq7AG3yv3pbklJu6Z4T8oc8DIvPiZDsFoTm
XYoIvSZ/os+v5WUamTRY/xHTRb+eePoZHD12DJ
uF3njjdTz66NeivCjjnyyLgHBfKL/yAPuFvPtf
UpTXzWMBYgyg/Ud9V08Wd/PFpEEESFB7CBz5TX
dJGAfHlCfe7w8PQMU4VpMW5eN4lIeCypdlNgMt
Li62f/AjAXxh1B26WvOLbP2lYJsp6q+pigE4C6
lTJQ7XYARqTwBAso8vBi1FStZQNkbQW5IeTbr7
0fA8XEk9rzyIA9/+dvulmXOdDn/yCQ4UHo2JjI
k8IKTNNb8AEfSDAASSRry/jNPZUu0B1KmMEQhA
DT2ZPGrrhPenJ1Mipe0R6BhB70ltabEAl2t6Dr
1VBHHO4it//vX2F3POZWoH/155Bd9/NfO2Y91h
J5LW1q80Bu1ruwD6hgLybzLlL0nFAAxPIPppTJ
kra59+6YUMI6GRE8wIkGzPQ7+jvhnsFME6XY3+
i9gGYWZ2Gs89/52efizkbOnEyZN46sCBZJ5yMZ
HQf+TW/MYytB+o3/hZY2pxZM+v2ZUnIISdnST0
2dHFuQGrPXa/L6jNX/rbhc1ph/RQlVomFf9/68
mni/3zT3Cu0htvvIE//+qj8qaeX1QxAK7s7cdk
r/lDsX5SNstj3UTU0kro3S8dza5mt7LsySu9zl
aKKqnODXQdI+jxoHt+fYyDrem7ShPMqx+f8kMh
rxdKdC7S/Pw8nj7wTJUQng4xwLSRX8aQqgqk0e
gzZdu8ut+mGANwFlKTXIsJ5NeegLrvYCtD/ceq
YgS9ICakga1OV9bPUN7J8QXitfxs9rkYDCwPMz
32+GNVws9n+TcTF3PNn0P+PrH55yMNAdF/j/vw
/IOHEfGVKQ/unSgf7vPAF9XFXKw/aY/E856T5u
+Mrqnx4yfdvvLVr+FX/+pfxQ3XbfxPdp8ptX/u
68UX8dZb7wjQiEaQRMCTVjLjwcCBG/0AEutEv3
Z4x6ry4/O/jju+++tYT3r5zm3oFbVqqG6TsNTt
G+manXsEYh/fQbh/HMjTSc+soWsj0C9IkN3apA
5bn9pDCvXJ9PTsDJ77zrkVDCzfaPzuyy8L5I9i
QYYn5LpA/jjhAWwGtCHU4v6XAHpzrU5Sq/0Toe
0QuwKVpwDTHayyW1tB1BdCoI2gY/f1mh5EmTSJ
GAv8uNT9fPyJp86pYOAbr7+Br37t0bwxhJp/0j
Eikss9yxi4gQXYKGqJSYC9ZitJegLR7Ye+j+jW
cY9A7Bbw5QJS46A9jV4R38KTa3ik98NyyMovjS
a3nT8o9tHLl2nMvfQ+o3bw75kD0hiqKL8EkSpP
da3fEnRoQH7lIg1o3allI7eeRLKF2ZEhuB7B0+
hu2BrTa2NARdPRHx6A8mdjmlRaPS8pZ8RIWs1y
PJ4qlKp8qabfqQz+ffOxx9t/e0/NjAG070MFep
UnZCK/bRwGtH4UYwDKDVeyzaL3juu0mlRJeiuR
1H1hSxCVv28+BiFltfs05H1hzRQ0lv3+6qNfb+
+r9zNVwb8X8Pbbb4MHhoXyK4Tn8hTv+xIVyeUR
W372gQd4PlCLQT9z67gll9Faa83H3d3UjSMzRo
BMjKCTUdlwSqW5i2v+rUGhDC6O39PPPlO42P37
sZCjR4/iiSefghXQ455jXB74GIBy7xXyWydHB4
HAjaP2OQAvjeZZf7FW11s9GaXVFlwpiRB+AGb0
vB8QgLTx6iLdvuqYiQ4YpgHExx5/Agc/PIh+pV
dfew1PHzhgL9uoQakt5BcgUJEOFA9oY6hFzDLb
yKxiA3x54KzJh1AKM0ZgfQ9AIAf6Qwp4/1Q6+x
wsDf7c8ARYbOWtwrX+8U9+gn4MBs7NzeGl776c
D9yqtT6qJEN+kvLArKNG/n6x/ecLtfi+u7TYhi
fg3VcY+/j1rEnkyygzm/TQIPcI+sX/a7PlVH81
kvHnxNLW8kYekuGro/L65NP9GQwsf9PgiW99Ky
B5sgzgHiQfnjih4b7+3YemLeIBrT+19PvtXkir
2xGpk8APQ77oCXQ66w/lKgBCC3z76BeSL/Sk/d
PPkbix0Xgi2jonPQNf/tGvfa3vgoFl8O/FF1/E
m2+9Bbmvn/HYAoR75Aebf8qu+YONYGAyoPWnFk
cuGDGA6NY68xtMfsYAABAASURBVL603GxtV88i
9xSkVjAumMdQXfoDAXS/zv6q3Gewrc9aqQ4801
/BwDL4960nnuSOGsy1fnUD4oZA/opya36u/H0y
/ecFtYgjMfzgR/dVInP0CIT7D/1WnIGYohWkyp
5k6DXllVVcyUpTWAakuyk5o1kpxTcff6zYb++f
YGAZ/HvGH/5xcX65HHDEJ6X8Efl9Me0pUaL8Ai
wGtK7UcgqJnVjDBaiPa3QHNH0ZqF44GEaiIuHd
EXMfzQy9Jb480sbN5Z5zpCwzC7e/rlcjKVOKt9
5+By+89GJffDm4fFPxQBH5F56f/8OpdE1iCy+M
iy0PVBdIYgrcZRjQulJLRvHVPnX1BCwDuDsf1o
DKcjuF/B1jBMg/7yVxZNZILbZARZqa05AeAkBy
PItbTz75dNv17jW9/c47+LM/+7KY1wgSymXjxk
yBhAv3KRgDMzAa2on1DWh9qcUnoSR7EqQRIOHe
8Svk80yMgBKlSGMF/QAAaf/41XVIG1cooxfaQT
S6xfXpIg7w6o9+hF7S8vIynn/+eczMzsI+4cdd
RYQJ5vNHlFnrt4unvx2YvCswoHWnlkRghfxMyV
NjYLt7EdFUjID0WhnqHIG89gOF5UmbKPV8+HNt
NJnHINOpJxUHhOrnVAQDD/T0YyHHjx1vGwDOL1
/rgy2HJBggXPX3D7g8BNDJjd+ANoRayRrNcV03
1uioM4KkF8jdPmS2wppiBB5BGDL0mhKg40itnz
MEh8on18wuKDlJSBXC/+Uvf7Vwwd9Fr+jVH72K
p58+UCV4P0S67I0D99jkOQet/LGakGb+vwCfAW
0Iuc/ceR/5F3wO/sXP6zU7+7INmEyLDVvAnHXi
yfpQjDNeBebPwb9ApJ4zoyC/VGTnTx8Y/HYcld
DhXEOZK2R7TZQYCxL8y37b1UfjqfKJ/PX4Ws8D
QtvPpdZa/Epldub9TD+4sY/WQBiDZPnQeD/1NC
y647sn0W+00V8E2n/VNeHvehfActOcAH7tvgpl
UtBI2iPg90V2Y1kALSQQnkHNbuaqEXWVShn6g7
Serq6qfBMpaHRqke3EVc0DYn/NNbboNv9OgdJp
Py987c3YAFciPn7WPFh8AMKjE8PkmJISa8BBzG
eCMZDt8HostgfUTC0uDGJw28hNMAM19RrOl/NP
xJUJh68gEepkUklacieFtavdBH71+f3a2qVudz
6Ns0w31W/w45UQqh+6n7z/lmdAlI6nY+ONNFYD
Nh/w/EHOe0BmdZ/HAJrms56OWL9vD/Z4ZU8Mkk
R+5OofUFfU4oNJ9R9RmBQSQwFpQC5drRYeROEx
hUi6nVF4pHAHgFCTr4VM54fUMVhIC6fTxPrHkc
mp/E7lz9Qn2lP8QKbFliFTLlAO6aPR1soom9fG
JLbL73carzj+eUQW7YfqSLWH+AcfX6j5ZPMcht
shNf40UPzVUktH5bVScWQB1GTDCx0ZwsOQRBYI
QsX3wYV7H3RMnqTz7anqEs/AWR5C7srZNdPE3E
xSaf4czfXp+w3ILoSbkByS0Uphjx9HepLGh1sP
P0diQJmyNSCxfyrbp8y+vlJOLx+8PRjtgRS7lJ
7DsOofUFfUkkpe3UyUHakllpOskQLSVWAIYiTB
dw/M5xxZwIQCsBGRlOdCBpLymALQfKVVpjPXHD
/CrW26QiNhB6Tn48nyVbedVBo1X0J5AcWnGv86
g/YstLEM9QdQ4EmG/IS0ncCuk8ab1z+gVVNLIi
26n3QDqdpXjijW5DMpjGtOIOcZCKFwSrnRcNYe
yCOpQ4pkjVd0uFJX17jM4vxkjCyMtTzrRxPS6/
GEhNA4P+DzoxA/TBcDAyeVnvMHbtzArwjzLdsD
a0+NswPSwLCSC96/AZ0xhV8GEsKZc/vqQn7yQd
IjACLiITznWgtwqSAFTVwWq1wGkkHKtMk/8WWC
Q26XAdSMuBqJkv4SNdbXqf6EP2j+KdtfPT9hVN
k4+/qNgQ35rN0Hyb9D3kMx5s3JXQfdoDdeCPVD
GjXeXmCf9S+0w4zJgM6YWn5SSAgFgjBAKA8JJa
ieaqRVQsGVXUhxzQExafBXlU94BgohI/9kIKPk
V3sKCPeRIi8zPjKthD+XP1c/Sc8F6nnkH5BbtC
nS+7P5cGo8w/gRtHGFUB5C4xrfEcyYg6PU6LP2
nOYHSi4E8iv5gTZCaplGJD3HAZ0VtcR+v7DkCA
itdZXqWbMQQU4SksmTFUEKb8KAbhfKTeXC5WxE
UtfEU7A8B1jGwKn7LlV+Xj5Xv2vmLxnnpJ98fu
SwJRX4gad0/MW8APZyj9j0OOkJiOpAYh4F8ov2
lVJzYyfGGxnkl+MwoLOnVkCkYJGjcjqFJHLyGB
IAwhhUj2sEySkl2HNLeFi7voQdM4j5BRKBUk/G
cSOlkFYLI8FEopySmOXN+qVnBVhreBJKks6Haj
j8nxoFUjfS+WDGq7a5fjq4xwL1XI53hj/AQHxt
xLz8GSACIDFuA1pTasGlQmwKk59EZ3sE/gdAwY
WI2KQaSiaRiaRSC4iSwgvK8KeFv64wQVDklADZ
qzur57x+B9uDQRi/bH9EBgjl81cb6aPySKOUGj
OINOX74/h8sOfKdZBGGEYgF0JehCcHyIEd0JpT
K1j2ROgSbQr3xb4yIPbtE6FCnGw4FQ2HFi6Sng
HLoNkJRkMrA7Q2IkVSXl4gDmWves0ensN6Tuk4
JWnGj4XsosMk+JXdZcrIjV3WyEXPDWp+omfH0o
Dh+TH+xfgTM155PviJRGkM/HhCC8aA1olalcWt
U5Rzu2xL34gQgGnhJeJIzwCwPAPFl1NXCIY1g4
DVDZ7Wxq+rKwlj2VU5Y5wSZM9lQNpvpxpOkLZ+
zGMx1to+DKM1n4ELMp9DW1WVjMpszDvjL1nrt/
lxA+XfAGpxJCuJFJIKpPH3/eOAVGQLoYuWnSzP
ICiTtd8um01jBpR3Q9kfPtot/68KZJHXqf51la
Z8mjOoeCE2fuYwK/5kf6zxivcj0qdrbL0rEY2w
ik3w8XW6H0iNaegX48dEfGQ9jfD/gNadqhiAT/
lJ4UpeX7ua/HpWzX17/pz0mrPZMyDq5Blk+CUo
dxWK/0Tb2FUvQzqlkU9DtxM5cSayw0B61l/I8j
mkh9Jdqgs0L8PSLxsh6YYeb8mf5Mfe1zeRf6Dz
G04tkHSvuYWuTEFOGAyh9siH9EpMWGQ03vAMfH
tmzMASWkTkUZ6CuLICOd1HTmfP+rkcJ9Efhuyk
PINE51R9eaSPBSXSkzSqAunjc4EK4jnsmAMbV6
f6I42SnQ71D2hDKcYAmFJqRJFCAhhSJi9cSLmQ
wHge8jnDCNhuqxDiGhI9MmpPIRUyK50iLzogc8
fnqsPxxB0hZySTfvD+MORMjCYZbBnGzzaaLjHu
pJUfZKzxneTbGfMFLiYquu+vjrU/oA2n6teBmV
B6pMgLD5MSJ5EG3C2Gcr8pIlB4zq9EmcMolAi3
58OZsQObX8EmABkt17sPJDyQMEarec7r5e1JXU
MTsoer5QnBNo58/jodxgppnkExJGy8g/JQJN/2
uRCSsQXecZLyMKCNpyGeCJ4AuHA5ibS1EEikhV
pzE/xJQfjnUMaCnyeAfC6EPSCfzG95CMKI1adW
4ueuXOSfpOfg6wPZ6ThA3eUPac4nHz9CumZ3Th
lhGMqk+l9XmBgHbVQ80oPEwJE1AcqliEaD8wfk
dhfA+mcaYd6RHtBGf36r36kl3DjhCXgZYB4BtD
CqGIHjQlCjYiJlYBXE9iIfOmYAsZvQpCS+FX/f
8yfWpJTGFGJ+Ow2sLn+S1u055kEgh+xNRo6QX9
NDjid1s3yj5HnkR/cfil89XyTnC1Dt9075B5RS
y0ZipexAFpG40kZhU56BbkEng/FQQhf40VdDuZ
zBL5qVqXfXDF/gyG4bD3s8IMdNj2c6wWoCkFzF
vAKZNT4l/Ao+k+YGyt9v1Fo5fbqaGK28ILUm55
NvIJdQTgoVEUkhE8/FAzTHDEh7ClBbhHwNSp2V
EMik0ZwGVpc/1x41rN0FsrP++nnhVz+epNb0fj
whkd6eD2U8oPbxoeYdyHgmjE+C5G9AfUflz88V
BoD9CJ1rhRhASSnSIhMjoGTfvi4I+b65cgiUEU
iAiSOHq4XUOmcAmZ8Lp+SfC7NHLmufGvk0YCC1
gdxW/QyZ7WWI5l/1r5okaKRNx8sYPxjjT3WMhB
sV3x/HnvP+ID5PjARYmvVvQP1DrtUKf5e6XywB
4izxQJS26FHJbQRIhbsqm7qFBGETtGegpRha++
RaOOVXuqeRfyjPwUJan6bmNDo8z9WvjKTgTyE7
Gf0Eqy9YoUAS6WN+xPH2RtTPA8gwPpTZx+eeFu
sfONIb1wH1FXEDAFpZbmGFTvt0q1WLYKK0sO97
YUbOvYUQekApKyG5JhAlXBKEduWVjBgCf+sOqh
99cg181fzy8XX8ClEgsZEwKlYui2UktTHKL5PQ
eY0vXL8B9Su1XDQAhQOw2Cr/8Tdca0tagkmtUF
ZwJORCxBGNEiHWiJ96BlI7pGfAzxlorYARQ0Ao
ZyKp2b9Yr6006XMz3Vi/5qd+LrQOch0AqXzJeF
hKGhCf79aw4gHJgXRtb3t+llEB78eA+pq4B0C0
Mt8q//E3WluG7FIM8Q1ARhIjIC3D0ngEzwBQ5w
oaYgbck8gYAeqAlCLtlDIxxEXGKIl99E7pXP1d
8cfzSShPXkgClFJWD7jxIoIaf430Rgwkh/hW/w
Z0ztCWoQjytEInWuU//sbw8HCH4hI5U6Gqn3Nk
Yc89EjUHwLjQNZ0ziCzVGQJ/EpEyVy68JvKy7G
eadrz+bviJfFOSZtm0UQpX64Qe5FYpjGUaS3vP
JNl9IDVuA+U/J2loeCT8XYQADrdOL59+3XrYRK
mbWd83nud3DywhRCZQlo8dQF+FEjcpHdPaDrp5
5leltU0FlPFxxmPudotxgYy5UA7pKYf0nk1q7M
ZA6c994jq+suKOt0DL3w8PRzp5AAYRhf+lcBqe
ATJK7z0DyHcQms4ZJIin3HUopEyA30RaWuM0b5
9U+1DPFb+iP4SmM/j+KjyvbpDesflBivRijT+g
TUFDI8wDoNM/by3Nnz4QHg6fgQFgRDWk5JEk4x
lQLmZQxQTMGEJdpzgsw5ARIT+HuDyyJsi71uls
+y5VOmat5GEnNO/TU6c1fXWD51fsCJdgsMbffM
SX+fOLc3/aOvzRO4/5iS7dA3MnYDWkEK8rz8DB
9AzaxRCF2iNherbealYjZiwfr4A8AQfkAn9m2n
WZX/Ef+dL82f2Qx52b9+lNpAc7pwAdGGRIT9Fz
GdDmo3IHYMtQZQBKeTh28OCz5Z7A8vLiQtgJGB
0fw5oRF272dqBAHKB7zwAd1rZEeaTkSAqYa+hw
pS7T1GV+rXSw+ZLI7vvj0LSWD8ZSIL02asa4G/
kGtLlpdHwi/O11vr0puLS09FMr05pSjViWZ+Cp
2TNoiiEYnkIjckqElem1vsb6E+Xk/QOLgQhkt9
fwIu2gkD6OpzneA6QN+enqAAAJeElEQVQ/L2mM
6bbX+bYBWFle+oZ/MDI2jnUn5Rkgh1QsX1yz8v
ffkXgKvnxnT4EShAUh9SRgIbOF1Lk0rz+H5CT5
5/0RyI7Yf2v5oMevnX2wph9QRSPMAHidbxuAmb
mZf+mFY7QwAP7jGRtCBnRK91q6/wA1egro5Cl0
8hzMtEZmA6nRIc09AfNqReehkJ2t4f14ULqWHy
D9gDSV6/+R0dH23+VbgHOL8/+i/LttAE4cOvQW
jwOMTUyiJ6QRLbjJ9WNkrla5nKeQ8RzW+uq745
U8276T/Jr9yfYb5lp+gPQD0jQ+MRX+XlpcPFEE
AN8t/w4Hg4s1wQv+74mt29E3VCOtQLb6asUQAi
JangJHUuoUYzi7q6g/WaNrfiK/kX8095eNy4AG
1InGt24Nf59eXgpnf4IBmDs1/bseOcanpuRrg3
1CJIQ/IqeIIXTjMaj6rKtbj+ed+NH8qxu6/wMa
UDfUKnR5fLLyAEoZWpiZ/Yfhmf/jyKEPnlhcWJ
j26fGprTg3iClFWPNSI3LKtTLMNJFeY0tkXv3z
XPvWmp1dMVD2AZ0djU/FD6GWOn74w/fC4T8B80
uLc4/7vyemNsHXUzPIaW3FhROMao2eXKGQWlwp
NuNU/bn2OX8DGtA60ARz/7mOlyQMwPzszH/thX
FsYgJbunw56Jwm7VZrBLaulHuOTHpAA+oNlcf7
/dkeohUszM3+V/y5MABHP/roR4WLEF4P3rpjFw
Y0oAGduzS1M+rwwvz8J0c+/PAn/HkS6Zufm/nn
ofD27WhtOct3AwY0oAH1hFqtLZjatiOkFxbm/1
udxxnl3BXX3TQ9Mjra9htOHTuKE0cOY0ADGtC5
Rdv37A1efIH+0+/89LUksm/t9dHi3Mwf+MTk9h
19uSU4oAENKE/l1t8kQ/+l+dk/tPK5THn3qetv
Xhgaqb4Qcup44QV8MvACBjSgc4V27LkAUzt2tv
9eXlpcevNHPyzPAScR6Ry00/zs9O/5ROlGDJ0P
OwIDGtAmoFJXvfKXND/T1mVzO8o1VXTZNdcfHh
uf2FP+vTg/h4/ffxcDGtCA+psu2H9ZeKt3fm72
k3d/9uO9ubyNi/vZ6en/wJ8LKCvcFIeDBjSgTU
wTW7cF5S91d+7k7N9qyt9oAD754N2vzs1MhxcH
yqhiqzXYFhzQgPqRyi37Ukc9lbp7+MO3v9FYBh
1o4cTRX1peXmq7AVuGhrDrwosxoAENqP9o94WX
YEv94z6nC50tdbdTmY5wPjs7Oz0+MTlWuBUPlu
nyaGHpWpQxgQENaED9QVt37i62/eJr/DOnTv7T
Qx+8/5VO5Ry6pP1XXfPKxNTWW3360HvvYCl+Q2
RAAxpQj2hkbKwI/F0e0rPTp77//hs/u62bsl2f
8FmZPfXA0sLCgk/vLpYCgwNCAxpQb6k88LOrcP
09LS4szLy/vHBf1+W7zXjw4MHZUzMn/p2VlerX
xMulwB7W8IAGNKCNpz0X78fQULXuL3XzxIkjv4
i33+7aNV9VSH/2xImfj05MXDo6Nn57mS6NwPDI
GOamT2FAAxrQxtLuiy4R3++cPnn8Tw6/9+4fra
IKrHpPb/r4sa+MT05+aXh0bH+ZHh4Zaf+s+Pzs
DAY0oAFtDO3cd6E4l1Os+58++OYbfw2rpDNaxL
//F6/fN3vq1Es+PbV9B7bt3oMBDWhA60/lXv8k
+3Dv7KkTzxdBv0dwBtT1LoBFl119zU/GJrde69
OFC4LjHx/CgAY0oPWhnRdcKLb7ZqenX3n/jZ/e
jjOkszIABbUKI/AjbgTKeMCRjw5iQAMa0NpSue
b3X/ctaW565ufvvfGTa3AWdLb7eCvvvv6z62ZO
ngwfGiy/Jrz34ssGW4QDGtAaUalL5Qs+XPkLnX
vibJW/pDU52H/q2JH/c2R84lMjo6O3lD8rVu4O
TExuxcLcHFZOn8aABjSgM6MyyL73kktRBN3b6f
IU7qkTJ/63D996/VexBrRmb/ZMHz/6Z6PjE7uG
R0bvKY1A+WJCGRxcPr2MpXh+aEADGlCXVH6Nq9
zn99/lLH/Tr1D+f3Donb/4e1gjWtNX+4otwm8U
XsDbreHhX9nS2tJeA5RuS3lWoL1NOPhE9oAG1J
FKl3/XvouwjX3Rt/yqz4njx/69w++9tap9/o5t
YR1o+759V27bvvPA+MTUfn/v9PISjh/+uHxFEQ
Ma0IBsKmNo2/dcEE73lTQ/N/Ph0eNHb50+dOhj
rDGtiwHwdMmnPv3/TUxt/2s8IDg/O4tjhw/h9N
IiBjSgAVU0NDKMHXsubP8gj6fyhzyKYN+XD771
xl/BOtG6GoCS9lxy2V+e2rbt/xoZHROfJD557A
hOHj0yWBYM6PymIl62fdcebN0pf4RncWH+1PTJ
k3+j/CgP1pHW3QD4di684uo/mZya/Pe3DA2FNs
sA4czxY5g+cRxUBDgGNKDzhUqveOuOnZjcthNb
hmIo7vTyMs1Mz/wfH739+t/GBvwy7EYZgDZt27
v/qu3btz46NjnxmXKnwFO5VThz8kT78+ODbcMB
bWYqI/ol2pen+fjn9crtvfmZ2ddPnDj1l04efv
8NbBBtqAHwtOfSK/76+Pj4742NT1zMDUFJZZBw
9tTJKlg4WB4MaDNQIePjk1vbv9LLD/OUVCr+wv
zsh7Ozc//FJ++9/X9jg6knBsBTaQimJib+YGR8
IvlscbnnOT9bGIOTJ8tPGw+MwYDOLSqUfnR8sk
D6rUVgb6r94Q5N5Se7Z2dnf7MXiu+ppwbA0779
l/+H45OT/51lCDwtFEagPFnYvpbfIxwYhAH1Ex
UKX3i0GBkfx+jYRKH849mspeIvzMz89qH33/kT
9Jj6wgB42n7BBZ+anNj2j4fHRn+p2DXYqZcHnJ
aLbcSl4v/Ti0vt63JxLb+IQsX/K4VxoBVq/z2g
AZ0tuWKt7loOrUIey7/LtfvQyAiGh4expdi+Gx
4eafzlrLabvzB3ZHF+6atzsyd+98THH7+JPqG+
MgCcdl144fXj41O/Uwzsw4VB2Df4PYIBnUtUgt
HS/MLHBVA9PT1z8rf7Sek59a0B4LRv375JNz75
G8NbRv7d4dHhG4dGRgc/VDigvqPlxYXFxcWlHy
0tLfzrIoD1Px06dKjvP5N1ThgAi3bu23/T2MTo
X2+5LfcU7tmewj3b5lxr0m1pjRdLh1HntgwNDQ
8N3kke0FnT8tJysao8vVy48gt0emWOaGWmuHGy
WGYeppXl5xYW5//VkYMHf4pzkP4NAAAA//8l7m
FcAAAABklEQVQDAO2y7+7K+fipAAAAAElFTkSu
QmCCiVBORw0KGgoAAAANSUhEUgAAAEAAAABACA
YAAACqaXHeAAAM3klEQVR4nORbe4wdVRn/nblz
9+5td7e7e7el7fYB2JbyqNsuVMAoMQUSgfAIiS
kCDQY0JPUPgRhjIomAUf7gISnoH4hoURSQgGCK
Yox/KI1xt0hbINuiUl67fcq23bt79z52jvM4j+
/MzJ2Z3VIo8CXb0zPn+b1+33fmzLWRgRad0ffd
XGHWertY+AxnuQJjzOYWs9wSnLsdmPvnlm41Un
cc7pdBg1fwoNkvObgTPA/aufHcbHdE4YjxDml3
/6Ycx91P3X1QbdTqb9Qbtd/sf+vNH6fxxpo3LS
ssXjXnscKcrqurtapdq0ygWq2CMTGEhYb63MsK
189dhgKZcMEjV8xC1LlgTrYFzEEw52hhyHbHCd
WlsBx/3paWIlrbZqO10NqoTVaeGN6DrwP/qSKj
AHK9Z/VvKnZ0fqNar+XLR0bF9iGYd/8sbx2meJ
aWIC0gKLWmgeaa18xqzfqy8Z5zwSS4bhdMGkyL
fkwKUwjFNVG0dXVh1uz2eqVSfnDvnje/DUM7Lr
Nh7hetWrOp2NWz8fD7h3KTExMB0+4fs6yAM8vb
huXW3eW958zyheLXRenXPaEwKEth3vaZlrgyJO
EvLGBHdWChnap20HbpHlroyv2EMKsuD9VKJdfR
XTqvta0tXz48+temAlh8Zv/9ha7St0YP7GdTU1
OEScGEFWbWUqVs9y2CCCFglhlMg1iK8A9hSboO
1c6jddD+pA7dn5P+jsvLRHmMdXT2XFBsa+t0hf
BiRABzT1v1lba58+57f/8+5njmJDUvzF4zq+uq
FH1BhAUlBCghGBqNYzZCPL4eEoaQqdHftJfAOi
rlMXT2zDvXbi3umjh6+HV/m6Ldbu8u/Wr04AGX
eUdvVjEfxgD9XGmaMdNdoIXnPgiEx5j5PDQPIp
Yys7qyqBDEOc4U/rdvmLW1tW/2ePae+RaweFX/
bxtAn+cvYQ1rzUoMoG4QYAFtD4SgNa7Mn+zR9G
1a58l1znWojbRzso4EXN1PCcF1ByuXs+d09ywb
O/z+M6xn6dIFnUuWv3to30hOb1owI32dhXzc0y
ij6K81oRaVvqjQXaK5Gecdx4mpQ4U6v85jQqBD
owM3o4MRDRzDVSQf8xYtnRo7MLok17Xk1IfcKd
bUJidNzVsmBijN+8KBgQ1UWBoPAn0wFUJBNKRR
PK7Ow3Xi8/I56DgD/blhQUoZlNx6Pt9iWQWr07
ILrRfUJioCWKTvi8mZYMoiGvb51m5gWAoRhoEN
lukOGvXVQqa7UB82QhxT+6IsMj3AELZkhMUgbG
V8HHau5XwrZ+dL1eok2YQYyJgSShTo4AtFA5tF
mNfRgUtrEJZjAKsBtNqdpJSVb4eZViCisSV2Hi
ICjijVqhVYtt3rZvR20dC4CqhkUmMRGhqle4Tc
RWIG3XRSHemaVG4hzV3uFxr4/H95jKUhSh42uJ
liq+UK26ZxWKN2zObE5nlcKPOB0RLCQBMhsIgQ
4oVM3E+JQLuJMhTt+mq/CogVJrBYC/DImWrYlh
SYYTZxWEDNjiGaJzAa5y0iLKJJFsrYhHSZ0Y9o
EnQcBUzTUhmTwMgiGSU3xGiSu+ecFY7XxuI8hg
kQM2uCEbGaDGskFDqbCxmxmtRMmh0NS6LA3oRs
dVoLDNtYXIWe1Vfj9itOR0es2TICnCCnvv3Yev
dmPCfNVGqE0+SFaZ92uEL7qzbeiS8sINIGHcfF
YBrixrD9iTuweYCJfEJjhao3E4AONdQCeABw3i
jPvJd9Hpes60MHpkenlP+I5zftD5IWn0mpSZUt
qeeqxPVYf83F6CtgGnQUPdtdAfyTmxgQWS9Klq
95BnVuB0Joy5v7UBqtPOcGnM1Db4SkTxIMAMGg
hd+5aJrMS+J0ukwY4JEVNs/IJECiDyXS/FW46U
uIfSlCmdYZ3mrcdv5yzIzC0QSpUcAji1NrpEIQ
fsb5jNl3qQsrL14X7Mi3BG7MTy3BF85F12HtAs
yQqJB5dgvQquYxmzItYSbUs/pS3GgIFULj3HQz
t7zy0uWYi2MjFSL9dZAIgB5ZRjymGqebPBYJtJ
yOS26Zp05pJqrT+rVY31/CjEmxwUk+wc18IoYs
sTqiFsCVzx4L/x6tXH09FoIcaWMsYubgR4ib7w
F4yK3jqIkFcDKZg1Sqld1AlEBLPotb+6hQuRay
f453we+8BPAbG0MVaaQtCwID0pj3yKKDwpqJaK
oZ7duBrfuSOszH2msv9pMdEEtQQl5zJfoSwG9o
26vJApbEm5QJZJm+DtP3vT8nSx5QxlP/TpSAC4
aX4yaqeVJetWENepuO3I0d21qQ7h2eyjmpaUtI
ImEBJPmBeN3EySbTZnGbB5/+L4aT+hSWYd3NVK
hy/uuSwW/3y7gjIwZpS6VYkOICFJj8d2kOxQBp
CUhbGvxfT2Pn3qQ+Leg791YsIEL2FXbLhYngNz
R4DzJRJKrwlBQoIIuFzNIEKCGctFm652MDtuP+
V95J7rf8c7htNXmhyU/C9/tXJAzYjYF7kMmXPa
LYlRb/JVkKNZ2obypLyDKTi+Yjj27HrsROC7B2
wzot5AU3Ym0C/9WdL+LuzHlIOHrxDOitzgJ6sD
bPMGClLO71GbkXL7yWHLDmrrgEXxZzn7OxH6c2
7XkIA7/7hZw9G4WiVxayeEhiPBSqgjidYW0hrE
eefcXdegKVluOqi7z51+CGsxJi3/A2/Ox5fVWe
YQOAkbxlE4IlkxEpBCbdIS5ja766Ft6WxzGQCI
YlrLzsQrD+9Vi5sHmvoa2bMOBwgGfmJZTMZSOV
CRofHRh5gJMJTeHfwLh/zsu4/x9vJHadu+IybL
hmefPYX92JLT8YxrS5pxaQkSx5VPWncMyQGHyW
wjPuQbvPyN1/wY4kKOjpxzfPaa7+ozv/hEdCQJ
xpfRICs5IFeocmF+OB72lMSF8cxh3dZhcMxxL6
F9DR3qztEHY892uED07pW5ie70sSmaCjQ1ME/b
NuQl9EekJ77PnXcBAzoOFBPPys3kdw0ZltKJ8m
8x5Zhtlw88MjjQEZFpe3s9Jt/vBLDI5g2jT00g
MYCAk/m09PBy80WUwwaTBPLSITBsg02iHlNty3
dTemRdUd2HLXsNa8M808ZAZkc8IkE5PJ10rq0i
LD3Dqf0ONGfvgitl9xGlZnfNFxcPBJPBwKyU7C
aXT9wU7xP7fceBRnb4z22X3zpSi//BKakRXJ/D
g1P2EZGU6DkXH+932P4snBQ8hGwxh4+PfBdIb5
Z8eAmRB5HxByA/llhf+9Xto0sr9jAKH3/JmfDy
YfkyUN/R33DerQS5Oxmd5LZCFLM62jgc4DxCYy
TcXNz1ulEAcfwN92pY8eGrgT7yngNZOxmaB7Vr
L06ynzm5pwVEil0Lc6WpPDuOOFHcnv9KrbseVH
+hufwH0c4y3y8SK29Mw+fmhkWNx0Bze9UP8H9G
0tuTsM1dPIPJ9zKJOSzHFOnpuv5yQG6XxAC+Xs
belvCpNAsKd3cRAFGIkCXEUB8bEkgtI3b/pxAq
0DMSWdRwrBvA02botJqTAAIEBIhfXBka0AkBx5
FBMkpEG9YmbROhkHwbzcfHBFLZ+L/zj67KGZRo
hJjvBR/XiQrTI+sUWdDUhNQ9zpyY8NhGWIK22p
YUUhUwiYFOMQ0rhoB7nN4OQ7AXacAdAXgEJvg4
lA9VyVML/J4VoIWkhkuKw74nwOggEqqnBlGXA0
BqgoAqQy7/l3GlXeeDWx3fa+jPa+8FE+Kn1eMa
mF4CUEgWKJbzswMYJTzDCFRt9UUgswymmYe1KG
l41Yw3ZPAzV30UKwKah7e0ZK3aAL1R8hH5ZmTd
vlCPV2TViEo0uQ8sMiV0111wVYHZAXL1wzKc0x
5PsKEwDTUmJ9nkYBRDRNAfAjIWbVLKfReMfOt5
gNRhIEMz0mZwd6+pMZHJMZJSdH49Bveoxk6yOi
fEsBU436nlyxvb0rn29ZV5usZBvJQxoEjfsE8L
i+as9yS/thU9ucbkzV67f7Od/S0844cnD43XZ8
WsjViJsFjr+z6/U2//df9erkT9q7uvFpofbObj
QmKw96/1cJ/8krV42PHthbrNfSP0X4OFO+UED3
vPmTe4ZeK3p1+ZshPj5x5Gul+Qu5ZeXwSSWPt9
L8Xn50bOw6+UxxO3HkyOutbbM7OrpL53u/rjrR
QOtYycrlXL9fhOr4xL0H3t2zST431F0+PPpnNy
rk55R6vlidmGDer6w+CeSF+bm9i3llYvyuvW+/
+T3aFrF375eVduus3Z3dpctzdt7OHB5PQPIStI
5SD+Z099THyoe/euDtt34a6dN8+LJC7yl4pKW1
eM1kZdyeLJdR/ZgIo1CchdbZs9FanN2oVipPjb
yFG6fz4+kInXTyqbfmc/lrXYNY4SJDwc3k8vpX
EScGMe9lg+Wl9Wxyql4dalQbj+97b89DaeP+Dw
AA//+lfKxnAAAABklEQVQDAJI3nq3HqsmVAAAA
AElFTkSuQmCCiVBORw0KGgoAAAANSUhEUgAAAD
AAAAAwCAYAAABXAvmHAAAI2UlEQVR4nNRaW2wd
Rxn+Zn18nNgn9nFsx7dA1CYmiWrZSdpCUFoQKR
UqIKV9iFBAIARJC2/cKsRDhPuAkBAUkEAqoLYS
D6gBlRYhUkEhUqNSgWPRNqFJ3DZp2sZ2Gjvx5T
g+PvbZnc7OfXdn9zhKU6W/bM3OzuzMf///+efk
kALdWwf21+fz95L6fB8lXntAyFpCAEoBEj5IoO
yFeM/asB/IfhDwfiBb0ae8RbzPvqWU9anq8z2m
6jwy6VeXR5eWq4em3j73hAtPEn/RsnnzTcVC27
PLgb9xsbzAERYziZhOHKuoSWHLkQn71PQ50uw5
oBpZPsbe87m8H3DiRSvH2bPH9m1Y1URXFRqPz8
/P7ZmZmHjT3rrO7vT07xgqFNufKJVmO5YqSxJh
AuJ5srX6kH1YEpFEqj4Jv1cSo2I5hr7gARelaL
VkIegkFlNCCVaXF0mlXO4qtrZ9c9WaFlyZnT6a
IKD3lsGDdasLD81NX8ppNeH/nkWEZ4iR4ySGNH
RDOM523yYKlmC1+mlJGiKI6IL6PhbmS7nVTY27
m1rW+ooIotRmbbHr9MzlyTzlSBmkqea0QJJKjg
vdJ9amQm24bnNNCWLqE+2LeZS99i3dV22gbSTw
LduQlLd391amr8ytL42PT4W6gNZC23Nzs9MJ5G
EjHxITUae6qHppSYh5iK0DYv0rJvBWMAkONVSa
YEsyhOnJiw3Fxubnwmev+eatfRW/ut73q0Z31U
c28rCRFy2sPk3YCiLr2UTYktQ4Ww/aZOLjEphn
wmJ5fmtHx/o+r6Wx4f7y/DzRXkYhQzyNfNSQw3
FP2wSseVR+ryWRynlicdYiLmOcxKi4MjtL6pvy
X/Norv4TQjxEk64p96xFiBK3lzToFK+k+tAMVm
ph+so7mXEaG6eI2b0GxsidHsnlNsAhRniKE4aj
cUkk1CfBOTh0XnlIy2tR47UUkRZVxishzhBsDL
FoNR8h+lHcJgiJIk08h07b4jZIWIxOqIMYNy5T
jNu+FglD5hKoBt05prN5LiXPMhgqJNA98HEMtj
VoJJVnUSolHHSA0ltH8e8z0qUqDktW22pBaRdu
/+QtaKu3IrOO0CoqM1LmzuLw0ZMRIriEaEyRPO
RyOhJynKWOemL8rq9+D9/fVkBNONOPz3zj15gg
wt3bQckOE+RzD+KnB3eio9Z6Z59iBPwg8opLiA
BJGkCsqE4NZ+E2HCds3IFvDVBEPk9qCb5+3/ba
yLvAspE4eEA8jJuWYKXQiYHP90PwieqcRuqYWK
7zu/hsfwNWDnEbcLPTE7haCRYs8WPl0Du4F3vC
VJpCZ6Na3Oyhd/92bMHVgSs3ShIQQ1pwnl6lBB
isHcDefSZVptY6wDZ8e8cGXBWoeBGzpSQB9qhN
DKWpH1WWlhxv8xj81AP6DKAlEf7d8yXc3u1Yp4
J0sAxWGbCTAHP4kFmiFn+Quvb4yVOYcw1sGsDB
Tut7eXjZf982h/Gew8snSql7aLWO22icgKjLoz
x1FX4Z6YtfeAGj866RTbjj/gF5slJq+ADu6nMY
7xsn8M/UPSjieKWBx8+iPD+niBz3MiQA+iSefu
Wyc6h3+z7ssYJS94Mfw6AD/7MnHkEWKBuKO5gE
AUJ7LIOjxgZSjYAh+Jd/vY4p11jbVty7V0iS0k
F8Z2efY9Iohh+ZQDr2Ki4hU30kAeYkZSQQZNoA
0zHQw3/AMScOazD46X1ive17MNiTnFE5/ncMnT
cnLCcNlk1meUMP2tVRYwM1vBBXr+BFPPyf15zD
DX13Yj9b77Yv9KM3MVrBqSOPi2WQir6MgbS2BM
xZVCZUkbNr+gaU+hj/yYs4BScF2P3l3TjQ7/Cd
UyM49JisAyFrC2nAAc2aJb2QPECr7FAduNMXV0
T+Es/83+XMG3Dz3V/BlvbkyNixx/HnWhIWm2iX
nkmA1jWrWlBbAkxSvrCV3z35P0w6ZjRv/ojD94
/i6C+GrQidjTzJplAQYNQnZsjIiAXUlD7w19/j
2DhWBJWXn8HQmNknE2i27hsCAuXyknWZdAgsIk
bwsxdGURumMPzHR6PlxUwCaoxrAmJh30TiGl5I
ziPseexH/8BLlRo7jR3Db5+OphnIiMQrhZxRGy
pLI1Qe37J8BOU2YI6Lj+HQyD5s29We+sWZ4Ycx
LAu4vOLm8C5DMwWcWs4xAzqAW0cORMZOfnEXyq
+eSHzjEdvrxF0q0iNxxGbY/KceHcF5pMFpDP9q
zLI1mSbg2sFLRGBpA8iyAWuebod/judPu6dXXv
obfnjejvCBvj+4ViA9fVvo7OVL0fIfYKrTeuYK
trOzWgCRewI1LtUVkYgvmNj3m8NovvUO59IuFW
pp72A2QJUXorISRoRiBRTJarRMsEi0Om0V0BAv
lauIq7NLHSxNtlnTpWZATpeuLaQQCGlQWY6K1H
us+kyyhUBOcxsGSUSz3PcCeU6A1nkqapucM57w
QmF9SHFc1QU5R62appFcUn3468BSnzjnYxAszK
NamnUiGl5wuID03LSJzkxNSp3nr0SrbEJNtMqD
qa2t6+JBR1SiqxTXznUFxfZ1yDHM3mFs6eSctu
OAlIThvFEjzfB4XyEvOa8kkMbxawbPu5jzPC/M
xTr53pYt8DYQxBgLBVQlTyMbsQkYTlOj89cBdY
E/8S56QdU/7rESqQZlWIGIBZTdYdHIOcEHEn0V
DOV7bVfXC3V2O5mrZ/dnDHd2XXOk0FLMnk1j2W
okiNlZ7PVDOA6FlpbwqulIqBjehi39szMXLxSW
l2plZDcG1OfzKK7rmn7z9CvtYWUuWJi7fE9xXW
cVHxBo6ej0SzOX7mSPAb/oXiiV3mpqal7T0NS4
q7KwgBsZQtfpB/6PJ8+/fSjs65v60uz0s+ENeH
OxdVdlsZzLPtC8/1BXn0dbZ3dl2fcfunDuzJB6
n8jQWnt6PlxoWvP84kL5Q+w6HzcCFIqt4Q8+Xi
tdmbk7/mOP1BSzvbv7tnzD6r3MOX6U5Uub2AGk
ixCaw/sAzJn5LD5NsFgU3rz9d6lS/tPUxMSIa+
67AAAA//+0QPplAAAABklEQVQDAN10Sj1jWiE4
AAAAAElFTkSuQmCCiVBORw0KGgoAAAANSUhEUg
AAACAAAAAgCAYAAABzenr0AAAFNklEQVR4nLxX
XWgcVRT+7uxkk103u0l/UncjDYluQ01M2kZBkC
q1L1FQKlqLSPHBIorgQ0BE0NpiH9SCD9IXFZVS
BGtFAlLBh7xE+9BEpEnE+tOkJHabYlraZHeT3e
zOHO/cOz93dme3tmoPTM7OvXPPz3e+e++JDkUS
3d2diUj8GNPDnaamtYKxiJhg/CH5DRHxVwKZpt
CmITVxDZhCMzLFPCxtGPydLTNGV/j4TG4599y1
+flZxydzfqR6th7UmiJD+Vw2JgY0TU4z50MmnI
tITJLOLG1a2pDOLKfOu+m8GzI4MsTSWKIlS0w7
/Nfs9NuW3ZBwfnf//lXCgWJhJQymgYX4sND8sb
QVDGNSW8FoMipmI8OYmg35tYUYk9oaKy7nG8ko
70i0Jc384tVRlkinu6KR1jOFwnKz49TSEE6sAJ
hbAhJ/ZNb+jO1MKzXPnKzMjYo5biOaaFkslYrb
Qm3tnZ/lC8t9FuQaf6gCAagIMCdzDwHJCRkcsz
nicoWR+44KXSoWmuKtazp0hPS0qDC3Rg7MrtY8
2F0CMlljCyFDWadqgq2Z/B7euMpoDs5dmkGU8m
rK4ATjZa4g4uMCs4uvIOMw23KmuBJI+TkvpGyU
2nUeZIuY1aQxpO/FYEfcdebygYefnR3FqXN2Zr
YTx3pq4EH0tegSYlK4QYuYPjmKX8G8YJxqGEar
Lmqk7HM89RIOD25EoExvwj0vfuiVUtKcP1sw9M
Y7eDQVtGgGX/MAXoP04zh3RJP7WzVWR+7sxZtt
cicwuS1kMI88i/tSddaRYp5VBCDZ62wtuk4MXX
hgX6+w5B5KXO97YgvW11vmcoCqINAYkW/rXE/a
+3fjcTtYcRLSM9iZbqy/yC169ZQmnBK5B0RVDH
PTnECKrNmMXU96Z33y1Z3oV/xnJqewhFpBBCDg
ZuKUoTJMOofxP9SBGPoe3mMzvQ9D96eVuYs4M1
Ws9u3YD0LAMsQgMyLreK36iPDuyC9QzTb27MD+
Nh7A1t3oT6r+p3A8thbxCgvMvcAoKAByz3RJxO
oA6NgIJrLqWBp9e9swuLcH7cro2VMfYAwB6234
gzimSefkBlD1kbh8jmP45yu+4c09r2BXeq03UJ
zEt4cyCOSxS9iaCCj3eVAG/DYbPvoTMupw90PY
vs57XRj/Ch8FcciSWuMQCCjO+e0QjACfHz+C73
9DDbmIsU+GbQQRmESNCT8HZOdSvVgGmcGB76ZQ
DLKSmcAXY7UQhI1AsGhe+2QjUSMAqwz49AROX6
42cvaH93HaNGQvqBg4kW/CnoUBfPnjEgbspyHp
v2c0ZpLXw1lOqiCwG04xP4yPxzP+6eIETr51QR
CZAndRfWHrN3bSSj5ndzxWRwSpYfcHvotd6YDE
+eEdMqJLdsppEzf5wutI8UeVycd6UZqfE7+jzX
HoDgFlRyM7TIKj7fvbtIOwS+nb16Rq0zvW/6Ho
LrwVmcs2SvoUSJjOhQXZ65keEpLkNgIKB5Z/n8
Tlbz73OaSVnL8Ebak7lnLZpWbZhtldEYP3u0qc
M93eWgoCNyqxeGtW1xoa5vniZtkZeb2hiwR5bZ
SvCyZ/F3wzEgrrl3SNaZzC2CST8/cF5OVcV9+0
MC0T0qORGV3TnzbKpTBuoTRFb8uXqfx8qJDNzr
Wu29DMA9hu3gB7/43oDWFEYrH3Fi78eVT8b5hb
vDrSsuH2st6gbysVi034HyUST1xrjEYPXZo9f9
B699G8JZnsiIabjhiG0VVaXW03yUzgP5AQ0xb1
cDjDQvr5wurKy+q/538DAAD//2oSaf0AAAAGSU
RBVAMAU0RWSxWmjPQAAAAASUVORK5CYIKJUE5H
DQoaCgAAAA1JSERSAAAAGAAAABgIBgAAAOB3Pf
gAAAPFSURBVHicrFVNaBVXFP7unZn3mrQ+oS+N
6fMltVJDJG1jFWwXlS4qVKQguDCE4rZUCnYnVi
jpon+b0oUFoWKFQim0i4AQuiqUQqEkgSRkodKF
RhMjRhd5Rs28mbnH+5+Z9xQDeuDOnTl37nfOd8
6554awsmXHjrdR2nSKGN+FgPWBMTCpJyK9TkKA
kYDIMj2TnCHUd2rmNCFO/GrAxAxR9s3tpaUptU
9hoDb41tkmZUezjMrgXGq5xGfWNElwUha0EYlo
wc1Mak7Tdb0cPAzWnn+hcvbmtSvHWff2nfvFc6
U/00yEPAgMuDRCioEcGlQZsR7nwdUsPHiqwYWd
w6iURB3lg0Gl/srvzSSpMwnOuBzKiH03TOSAY2
Mpk30IsiRJhs3MbshQBh2dmwZCAq/rcCiPtedc
RkmCcxMmkQmPynS4hGGmlFwOtaz+09aZdoFZH7
Is7Q0zyqpmjZmwqE06TAF8ojMJx4QB1eD2fwuq
nFbY5AhZtmmz2RVKfeh+4iOjuHCgz3pi5eZ/OH
bqPBbI5xxs93GcP7EXXbQORyszOD18EuPOuAob
Y1HoY6jo9/XiVTkK0rsPn71xDiemyZYs4dDR97
F3W7X4X2MZL7mSdlSkcJcUU4p4hGzBm4dfN9Wk
SpVGMLy7isdJHtwbWN+cW1ldRWxft+48gkPCno
NP9mGgbPRxHLeBMxsRb8CDy1ouULhzDZfc/uoQ
joyouu/G6DuDMPh3MTt3Iw8vS1WFUbQycCe0hQ
Hm8df/zkIJQ/s/BQ19jHf7rer2HMYW0MYArSEq
nMz8onw/NzaNZffdvwtfHx7EVvu5OPkzxtAiyv
v2HOSOf4GdPI0XfsGkj0I/Dr5Xs++X8c8PEy0J
JR2FVvEMVJcs5EBZyybx/b+Xvapsk4tLExi9nr
aBtXpvGOQamGhhoBrY4ldTuFjYEmNm/FvtgLC9
6O+1EobjA5ibamCPHGG1u8iAXDdsY5DKVvwdxm
dz5bg8gd9+MjljeLKwF1+uUxyvmf7PuG8Tvtd4
6rZChC3FXPVVP/wI274840FnP3gN6Z1bKHd0Iq
TMXiKqC3LT0HR3zDUwxsxJ143P3Q9ivWLuXZzG
wo+j3kB2f9X5D9bVU1+8v7pS0zeZBbcU4ENmmx
rl+v1GpLOyeSkMIq4KseYy7FowPIONgT1K5A15
QwX9TBhFSWHFxvxpwKNSKeWMTgf3GivT1Z7aHg
k2kKUJnoWo5HZWKn8szV/9wldaT+/2YzzinycP
4s1JElc2VIN5kWSjqNyQF30jbSYnby3M/6rUDw
EAAP//gIaAUAAAAAZJREFUAwBY4zy8olukggAA
AABJRU5ErkJggolQTkcNChoKAAAADUlIRFIAAA
AQAAAAEAgGAAAAH/P/YQAAAkdJREFUeJyEUr9r
FEEU/mZ29+7MeecZuTsuoI1FPE80Yk7QThREGy
0EUTix0MJGxH9AwcIuNjYWCahoI1oG01hIEBWL
xF/oNYIxckYtvOCF3Z2d8c3M7mZNkwe7b95783
3vxzwXABtpjU1J1zuqOK8pBYcxQEkJyAhSCKNV
GAKRIDsULmNLnDvPfnz9co41du65tyKiDnddgD
tEx4lTEUhCEcB8BE61CFJ74+bhh65gzmFGOA1m
rkeagxGBFBFpWwlzHNJkc4pQAkZ3VASIwD/iKi
WroJqZzk6frkRRH0whBunLFKc7RBVr3TgjgrBC
dcPTmW7cncHJbbASfMat41cwpWdRv4rHT06gGY
f6r29i/OykTcKQI3plB5aV3CiOXa6SX6F9aX8K
TkSDE+F6wnpgiH2LvZ7RO9rnMR7tQqfVIOs3fv
5K0BLpZUtgp534/O5HLOpDo4nOqTPYPULn728x
v5ypIFMxl8lTJZ7+bcx2DQPaF1qo6qrmH6CvMh
VkCRC/b8qgFnD96Tv4dCyXSvT/hOcTL5HJj6xw
JeIlSfyS7MlHeBX37M9N49qCjX8IXFzcPoF9b/
pwSptMnFXqDSVoafQCmX0we6xWe1V6RpFZ5+Le
gxi9M21ic4e2gvsrYOUtVYoLzWWXxpzsU5mNjC
yJJnUrwyiOHTAEf2Zn4OrtrdTqvWAwqNt6mP1U
3Kv6v9+1kh8qfuP5fOHF6nxUvBNyXbCWwobCe1
as1erloeL90A+aIgwbVLezDi7yvNySk/O6y4O/
p/8BAAD//x+JMYcAAAAGSURBVAMAAogiyi9OhF
MAAAAASUVORK5CYII=
'@
function New-AppIcon {
    $png = Join-Path $DataDir 'logo.png'; $ico = Join-Path $DataDir 'logo.ico'; $ver = Join-Path $DataDir 'logo.v3'
    if ((Test-Path $png) -and (Test-Path $ico) -and (Test-Path $ver)) { return }   # logo.v3: el logo «M.» de la 11.0.2
    $b = [Convert]::FromBase64String(($LogoIco -replace '\s', ''))
    [IO.File]::WriteAllBytes($ico, $b)
    $len = [BitConverter]::ToUInt32($b, 14); $off = [BitConverter]::ToUInt32($b, 18)
    [IO.File]::WriteAllBytes($png, $b[$off..($off + $len - 1)])
    Set-Content -Path $ver -Value '3' -ErrorAction SilentlyContinue
}

# ======================= Escáner (se ejecuta en segundo plano) =======================
$ScanScript = {
    param($sync)
    $ErrorActionPreference = 'SilentlyContinue'
    function Step($p, $msg) { $sync.Progress = $p; $sync.Step = $msg; [void]$sync.Steps.Add($msg); Start-Sleep -Milliseconds 90 }
    $f = @{}
    try {
        Step 4 'Identificando el equipo'
        $os = Get-CimInstance Win32_OperatingSystem; $cs = Get-CimInstance Win32_ComputerSystem
        $f.OS = "$($os.Caption -replace 'Microsoft ', '') · build $($os.BuildNumber)"
        $f.Maker = ("$($cs.Manufacturer)" -replace 'Micro-Star International Co\., Ltd\.', 'MSI' -replace ' Inc\.?| Corporation| Co\., Ltd\.', '').Trim()
        $f.Model = "$($cs.Model)".Trim()

        Step 14 'Analizando el procesador'
        $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
        $f.CPU = ("$($cpu.Name)" -replace '\(R\)|\(TM\)|\d+th Gen |CPU|@.*$', '' -replace '\s+', ' ').Trim()
        $f.Cores = $cpu.NumberOfCores; $f.Threads = $cpu.NumberOfLogicalProcessors

        Step 26 'Analizando la memoria RAM'
        $mods = @(Get-CimInstance Win32_PhysicalMemory)
        $f.RamGB = [math]::Round((($mods | Measure-Object Capacity -Sum).Sum) / 1GB)
        $f.RamModules = $mods.Count
        $f.RamModGB = if ($mods.Count) { [math]::Round($mods[0].Capacity / 1GB) } else { 0 }
        $f.RamSpeed = ($mods | Select-Object -First 1).ConfiguredClockSpeed
        $f.RamType = switch (($mods | Select-Object -First 1).SMBIOSMemoryType) { 34 { 'DDR5' } 26 { 'DDR4' } 24 { 'DDR3' } default { '' } }
        # Velocidad que admiten los módulos: la que da Windows o la del perfil XMP/EXPO deducida del modelo (F4-3600C16, CMK16GX4M2B3200C16, KF436C17...)
        $f.RamRated = [int](($mods | Measure-Object Speed -Maximum).Maximum)
        foreach ($pn in @($mods | ForEach-Object { "$($_.PartNumber)".Trim() })) {
            $x = 0
            if ($pn -match '(\d{4})C\d{2}') { $x = [int]$Matches[1] } elseif ($pn -match '^KF[45](\d{2})C') { $x = [int]$Matches[1] * 100 }
            if ($x -ge 1600 -and $x -le 10000 -and $x -gt $f.RamRated) { $f.RamRated = $x }
        }

        Step 40 'Detectando gráficas y pantallas'
        $vcs = @(Get-CimInstance Win32_VideoController)
        $d = $vcs | Where-Object { $_.Name -match 'NVIDIA|Radeon RX|Radeon Pro|Arc\(TM\) A' } | Select-Object -First 1
        $i = $vcs | Where-Object { $_.Name -match 'Intel.*(UHD|Iris|Graphics)|AMD Radeon\(TM\) Graphics|Radeon Graphics' } | Select-Object -First 1
        $main = if ($d) { $d } else { $i }
        $f.GPU = ("$($main.Name)" -replace '\(R\)|\(TM\)', '').Trim()
        $f.GPUDriver = "$($main.DriverVersion)"
        $f.GPUDriverDate = if ($main.DriverDate) { ([datetime]$main.DriverDate).ToString('dd/MM/yyyy') } else { '' }
        $f.IsNvidia = [bool]($d -and $d.Name -match 'NVIDIA')
        $f.Hybrid = [bool]($d -and $i)
        $f.dGPUHz = if ($d) { [int]$d.CurrentRefreshRate } else { 0 }
        $f.dGPURes = if ($d -and $d.CurrentHorizontalResolution) { "$($d.CurrentHorizontalResolution)x$($d.CurrentVerticalResolution)" } else { '' }
        $f.iGPUHz = if ($i) { [int]$i.CurrentRefreshRate } else { 0 }
        $f.MainHz = if ($main) { [int]$main.CurrentRefreshRate } else { 0 }
        if ($f.IsNvidia) {
            $smi = "$env:SystemRoot\System32\nvidia-smi.exe"
            if (Test-Path $smi) { $f.NvDriver = "$(& $smi --query-gpu=driver_version --format=csv,noheader | Select-Object -First 1)".Trim() }
        }

        Step 52 'Comprobando energía y almacenamiento'
        $bat = Get-CimInstance Win32_Battery | Select-Object -First 1
        $f.Laptop = [bool]$bat
        $f.OnAC = (-not $bat) -or ($bat.BatteryStatus -ne 1)
        $f.BatteryPct = if ($bat) { [int]$bat.EstimatedChargeRemaining } else { $null }
        $ap = (powercfg /getactivescheme) -join ' '
        if ($ap -match '\(([^)]+)\)') { $f.PowerPlan = $Matches[1] }
        $sd = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$env:SystemDrive'"
        $f.DiskFreeGB = [math]::Round($sd.FreeSpace / 1GB); $f.DiskSizeGB = [math]::Round($sd.Size / 1GB)
        $pd = Get-PhysicalDisk | Select-Object -First 1
        $f.Disk = ("$($pd.FriendlyName)" -replace '^NVMe ', '').Trim(); $f.DiskBus = "$($pd.BusType)"; $f.DiskType = "$($pd.MediaType)"

        Step 64 'Buscando juegos competitivos'
        $roots = New-Object System.Collections.Generic.List[string]
        $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam').SteamPath
        if ($steam) {
            $steam = $steam -replace '/', '\'
            $roots.Add((Join-Path $steam 'steamapps\common'))
            $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
            if (Test-Path $vdf) {
                foreach ($m in [regex]::Matches([IO.File]::ReadAllText($vdf), '"path"\s+"([^"]+)"')) { $roots.Add((Join-Path ($m.Groups[1].Value -replace '\\\\', '\') 'steamapps\common')) }
            }
        }
        foreach ($drv in @(Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Free })) {
            foreach ($sub in 'Riot Games', 'Games', 'SteamLibrary\steamapps\common', 'Epic Games', 'Program Files\Epic Games', 'Program Files\EA Games',
                'Program Files\Electronic Arts', 'Program Files (x86)\Ubisoft\Ubisoft Game Launcher\games', 'Program Files (x86)', 'Program Files') { $roots.Add((Join-Path $drv.Root $sub)) }
        }
        $epic = @{}
        Get-ChildItem 'C:\ProgramData\Epic\EpicGamesLauncher\Data\Manifests\*.item' | ForEach-Object {
            try { $j = Get-Content $_.FullName -Raw | ConvertFrom-Json; $epic["$($j.DisplayName)"] = "$($j.InstallLocation)" } catch {} }
        $riot = @{}
        Get-ChildItem 'C:\ProgramData\Riot Games\Metadata\*\*.product_settings.yaml' | ForEach-Object {
            $m = Select-String -Path $_.FullName -Pattern 'product_install_full_path:\s*"?([^"]+)"?' | Select-Object -First 1
            if ($m) { $riot[$_.Directory.Name] = ($m.Matches[0].Groups[1].Value -replace '/', '\').Trim() } }
        $running = @{}
        Get-Process | Where-Object { $_.Path } | ForEach-Object { $running["$($_.Name).exe".ToLower()] = $_.Path }
        $games = New-Object System.Collections.Generic.List[object]
        foreach ($g in $sync.GameDefs) {
            $cand = New-Object System.Collections.Generic.List[string]
            foreach ($e in $g.Exes) { if ($running[$e.ToLower()]) { $cand.Add($running[$e.ToLower()]) } }
            if ($g.Epic) { foreach ($k in @($epic.Keys)) { if ($k -like "$($g.Epic)*") { foreach ($r in $g.EpicRel) { $cand.Add((Join-Path $epic[$k] $r)) } } } }
            if ($g.Riot -and $riot[$g.Riot]) { foreach ($r in $g.RiotRel) { $cand.Add((Join-Path $riot[$g.Riot] $r)) } }
            foreach ($root in $roots) { foreach ($r in $g.Rel) { $cand.Add((Join-Path $root $r)) } }
            $seen = @{}; $found = New-Object System.Collections.Generic.List[string]
            foreach ($c in $cand) {
                if ($seen[$c.ToLower()]) { continue }; $seen[$c.ToLower()] = $true
                if (Test-Path -LiteralPath $c) { $found.Add($c) }
            }
            if ($found.Count) {
                $isRun = $false; foreach ($e in $g.Exes) { if ($running[$e.ToLower()]) { $isRun = $true } }
                $games.Add(@{ Id = $g.Id; Paths = $found.ToArray(); Running = $isRun })
            }
        }
        $f.Games = $games.ToArray()
        $fnG = $games | Where-Object { $_.Id -eq 'fortnite' } | Select-Object -First 1
        $f.FnInstalled = [bool]$fnG
        $f.FnExe = if ($fnG) { $fnG.Paths[0] } else { 'C:\Program Files\Epic Games\Fortnite\FortniteGame\Binaries\Win64\FortniteClient-Win64-Shipping.exe' }
        $ini = Join-Path $env:LOCALAPPDATA 'FortniteGame\Saved\Config\WindowsClient\GameUserSettings.ini'
        $f.FnIni = Test-Path $ini
        $f.FnRunning = [bool](Get-Process -Name 'FortniteClient-Win64-Shipping' -ErrorAction SilentlyContinue)
        if ($f.FnIni) {
            $txt = [IO.File]::ReadAllText($ini)
            foreach ($k in 'PreferredRHI', 'PreferredFeatureLevel', 'bDisableMouseAcceleration', 'LatencyTweak2', 'FullscreenMode', 'FrameRateLimit') {
                if ($txt -match "(?m)^$k=(.*)$") { $f["Fn_$k"] = $Matches[1].Trim() }
            }
        }

        Step 76 'Revisando seguridad y servicios'
        $dg = Get-CimInstance -Namespace root\Microsoft\Windows\DeviceGuard Win32_DeviceGuard
        $f.VBS = ($dg.VirtualizationBasedSecurityStatus -eq 2)
        $f.HVCI = ((Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity').Enabled -eq 1)
        $f.Nahimic = [bool](Get-Service NahimicService)
        $f.TimerTool = [bool](Get-Process | Where-Object Name -match 'TimerResolution|ISLC') -or [bool](Get-CimInstance Win32_StartupCommand | Where-Object Name -match 'TimerResolution|ISLC')

        Step 86 'Analizando la red'
        $up = @(Get-NetAdapter -Physical | Where-Object Status -eq 'Up')
        $wired = $up | Where-Object { $_.MediaType -eq '802.3' -and $_.InterfaceDescription -notmatch 'Virtual|Bluetooth' } | Select-Object -First 1
        if (-not $wired) { $wired = Get-NetAdapter -Physical | Where-Object { $_.MediaType -eq '802.3' -and $_.InterfaceDescription -notmatch 'Virtual|Bluetooth' } | Select-Object -First 1 }
        if ($wired) { $f.NicName = $wired.Name; $f.NicDesc = "$($wired.InterfaceDescription)"; $f.NicSpeed = "$($wired.LinkSpeed)"; $f.NicUp = ($wired.Status -eq 'Up') }
        $f.WifiOnly = (-not $f.NicUp) -and [bool]($up | Where-Object { "$($_.MediaType)" -match '802\.11' })

        Step 90 'Revisando apps y funciones de Windows'
        $f.Appx = @(Get-AppxPackage | ForEach-Object { $_.Name })
        $f.EdgeInstalled = (Test-Path "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe") -or (Test-Path "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe")
        $f.WinBuild = ([int](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction SilentlyContinue).CurrentBuildNumber); if (-not $f.WinBuild) { $f.WinBuild = [Environment]::OSVersion.Version.Build }   # el registro no se deja engañar por el modo de compatibilidad

        Step 94 'Revisando programas de inicio'
        $f.StartupNames = @((Get-Item 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run').Property)
        $f.StartupNamesLM = @((Get-Item 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run' -ErrorAction SilentlyContinue).Property)
        $f.StartupNamesLM32 = @((Get-Item 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run' -ErrorAction SilentlyContinue).Property)

        Step 97 'Detectando periféricos y salud del hardware'
        # ---- Periféricos: ratones, teclados, mandos (USB y Bluetooth) ----
        $pnp = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue)
        # Nombre que da cada USB (BusReportedDeviceDesc), leído UNA vez por CIM directo.
        # Antes se pedía con Get-PnpDeviceProperty dispositivo a dispositivo (y dentro de otro bucle): ~25 s de escaneo.
        $usbAll = @($pnp | Where-Object { "$($_.InstanceId)" -like 'USB\VID_*' })
        $busDesc = @{}
        foreach ($u in $usbAll) {
            try {
                $pr = @((Invoke-CimMethod -InputObject $u -MethodName GetDeviceProperties -Arguments @{ devicePropertyKeys = [string[]]@('DEVPKEY_Device_BusReportedDeviceDesc') } -ErrorAction Stop).deviceProperties)
                if ($pr.Count -and $pr[0].Data) { $busDesc["$($u.InstanceId)"] = "$($pr[0].Data)" }
            } catch {}
        }
        $devs = [ordered]@{}
        foreach ($d in $pnp) {
            $kind = switch ($d.Class) { 'Mouse' { 'Ratón' } 'Keyboard' { 'Teclado' } 'XnaComposite' { 'Mando' } 'XboxComposite' { 'Mando' } default { $null } }
            if (-not $kind -and $d.Class -eq 'HIDClass' -and "$($d.FriendlyName)" -match 'game controller|controlador de juego|gamepad|DualSense|Wireless Controller' -and $d.InstanceId -notmatch '^SWD\\') { $kind = 'Mando' }
            if (-not $kind) { continue }
            $vid = ''; $pid2 = ''
            if ($d.InstanceId -match 'VID_([0-9A-F]{4})&PID_([0-9A-F]{4})') { $vid = $Matches[1]; $pid2 = $Matches[2] }
            elseif ($d.InstanceId -match 'VID&02([0-9A-F]{4})_PID&([0-9A-F]{4})') { $vid = $Matches[1]; $pid2 = $Matches[2] }
            $bus = if ($d.InstanceId -match '\{0000[0-9A-F]{4}-0000-1000-8000-00805F9B34FB\}|BTH') { 'Bluetooth' } elseif ($vid) { 'USB' } else { 'Integrado' }
            $key = if ($vid) { "$vid`:$pid2" } else { "int:$kind" }
            if ($devs.Contains($key)) { if ($devs[$key].Kinds -notcontains $kind) { $devs[$key].Kinds += $kind }; continue }
            $name = $null
            if ($vid -and $bus -eq 'USB') {
                $usb = $usbAll | Where-Object { $_.InstanceId -like "USB\VID_$vid&PID_$pid2\*" } | Select-Object -First 1
                if ($usb -and $busDesc["$($usb.InstanceId)"]) { $name = $busDesc["$($usb.InstanceId)"] }
            }
            if ($bus -eq 'Bluetooth') {
                $bt = $pnp | Where-Object { $_.Class -eq 'Bluetooth' -and $_.InstanceId -match '^BTH(LE|ENUM)\\DEV_' -and $d.InstanceId -match ($_.InstanceId -replace '^.*DEV_([0-9A-F]{12}).*$', '$1') } | Select-Object -First 1
                if ($bt) { $name = "$($bt.FriendlyName)" }
            }
            if (-not $name) { $name = if ($bus -eq 'Integrado') { "$kind del portátil" } else { "$($d.FriendlyName)" } }
            $devs[$key] = @{ Vid = $vid; Pid = $pid2; Name = $name.Trim(); Kinds = @($kind); Bus = $bus }
        }
        # Audio externo: auriculares, cascos y micrófonos (sin los integrados ni los virtuales)
        $seenA = @{}
        foreach ($a in @($pnp | Where-Object { $_.Class -eq 'AudioEndpoint' })) {
            $fn = "$($a.FriendlyName)"
            $inner = if ($fn -match '\(([^()]+)\)\s*$') { $Matches[1] } else { $fn }
            $inner = ($inner -replace '^\d+-\s*', '' -replace '\s*Hands-Free$', '').Trim()
            if ($inner -match 'Realtek|Intel|NVIDIA|AMD High Definition|High Definition Audio|Virtual|WO Mic|Steam Streaming|Voicemod|Broadcast|Oculus|Smart Sound|^\d+\w+$') { continue }
            if ($seenA[$inner]) { continue }; $seenA[$inner] = $true
            $k2 = if ($fn -match 'Auricular|Headphone|Headset|Cascos') { 'Auriculares' } elseif ($fn -match 'Micr|Microphone') { 'Micrófono' } else { 'Audio' }
            $bus = if ($a.InstanceId -match 'BTH') { 'Bluetooth' } elseif (@($pnp | Where-Object { $_.Class -eq 'Bluetooth' -and "$($_.FriendlyName)" -eq $inner }).Count) { 'Bluetooth' } elseif ($a.InstanceId -match 'USB') { 'USB' } else { 'Audio' }
            $vid = ''; $usbN = $usbAll | Where-Object { "$($_.FriendlyName)" -ne '' -and $busDesc["$($_.InstanceId)"] -eq $inner } | Select-Object -First 1
            if ($usbN -and $usbN.InstanceId -match 'VID_([0-9A-F]{4})&PID_([0-9A-F]{4})') { $vid = $Matches[1]; $bus = 'USB' }
            $devs["audio:$inner"] = @{ Vid = $vid; Pid = ''; Name = $inner; Kinds = @($k2); Bus = $bus }
        }
        foreach ($v in @($devs.Values)) {
            # Los receptores y teclados gaming exponen varias interfaces (ratón + teclado): se muestra la principal
            if ($v.Kinds.Count -gt 1) {
                if ($v.Name -match 'Dongle|Mouse|Receiver|Receptor|Rat') { $v.Kinds = @('Ratón') }
                elseif ($v.Name -match 'Keyboard|Teclado|Wooting|TKL|\d+HE\b|Huntsman|Apex') { $v.Kinds = @('Teclado') }
            }
        }
        $f.Peripherals = @($devs.Values)
        $f.InstalledApps = @(Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue | ForEach-Object { "$($_.DisplayName)" } | Where-Object { $_ })

        # ---- BIOS y placa ----
        $bios = Get-CimInstance Win32_BIOS
        $f.BiosVersion = "$($bios.SMBIOSBIOSVersion)"
        $f.BiosDate = if ($bios.ReleaseDate) { ([datetime]$bios.ReleaseDate).ToString('dd/MM/yyyy') } else { '' }
        $bb = Get-CimInstance Win32_BaseBoard; $f.Board = ("$($bb.Manufacturer -replace 'Micro-Star International Co\., Ltd\.', 'MSI') $($bb.Product)").Trim()

        # ---- Discos (SMART) ----
        $f.Disks = @(Get-PhysicalDisk | ForEach-Object {
            $rc = $_ | Get-StorageReliabilityCounter -ErrorAction SilentlyContinue
            @{ Name = ("$($_.FriendlyName)" -replace '^NVMe ', '').Trim(); Media = "$($_.MediaType)"; Bus = "$($_.BusType)"; SizeGB = [math]::Round($_.Size / 1GB)
               Health = "$($_.HealthStatus)"; Wear = $rc.Wear; Temp = $rc.Temperature; Hours = $rc.PowerOnHours; ReadErr = $rc.ReadErrorsUncorrected } })

        # ---- Batería ----
        $des = (Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData -ErrorAction SilentlyContinue | Select-Object -First 1).DesignedCapacity
        $full = (Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity -ErrorAction SilentlyContinue | Select-Object -First 1).FullChargedCapacity
        if ($des -and $full) {
            $f.BatteryHealth = [math]::Min(100, [math]::Round(100 * $full / $des)); $f.BatteryDesign = $des; $f.BatteryFull = $full
            $f.BatteryCycles = (Get-CimInstance -Namespace root\wmi -ClassName BatteryCycleCount -ErrorAction SilentlyContinue | Select-Object -First 1).CycleCount
        }

        # ---- Tiempo de arranque ----
        $ev = Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Diagnostics-Performance/Operational'; Id = 100 } -MaxEvents 1 -ErrorAction SilentlyContinue
        if ($ev) {
            try { $x = [xml]$ev.ToXml(); $bt = ($x.Event.EventData.Data | Where-Object { $_.Name -eq 'BootTime' }).'#text'; if ($bt) { $f.BootSeconds = [math]::Round([int]$bt / 1000); $f.BootDate = $ev.TimeCreated.ToString('dd/MM/yyyy') } } catch {}
        }

        Step 100 'Calculando recomendaciones'
    } catch { $sync.Error = $_.Exception.Message }
    $sync.Facts = $f
    $sync.Done = $true
}

# ======================= Motor de tweaks =======================
$script:Tweaks = New-Object System.Collections.Generic.List[object]
function Add-Tweak([hashtable]$h) {
    foreach ($k in @{ Reboot = $false; Group = $null; OS = $null; Why = ''; Tier = 'Recomendado'; Applied = $false; HasBackup = $false; Toggle = $null; StatusText = $null; Card = $null }.GetEnumerator()) {
        if (-not $h.ContainsKey($k.Key)) { $h[$k.Key] = $k.Value }
    }
    $script:Tweaks.Add([pscustomobject]$h)
}

$RegCheck = { param($t)
    foreach ($v in $t.Data) {
        $cur = Get-RegValue $v.Path $v.Name
        if ($null -eq $cur) { return $false }
        $a = "$cur"; $e = "$($v.Value)"
        if ($e -match '^-\d+$') { $e = "$([int64]$e + 4294967296)" }
        if ($cur -is [int] -and $cur -lt 0) { $a = "$([int64]$cur + 4294967296)" }
        if ($a -ne $e) { return $false }
    }
    return $true }
$RegApply = { param($t)
    $i = 0
    foreach ($v in $t.Data) {
        $cur = Get-RegValue $v.Path $v.Name
        Backup-Item "$($t.Id)#$i" @{ absent = ($null -eq $cur); value = $cur }
        Set-RegValue $v.Path $v.Name $v.Value $v.Type; $i++
    } }
$RegRevert = { param($t)
    $i = 0; $any = $false
    foreach ($v in $t.Data) {
        $b = Get-BackupItem "$($t.Id)#$i"
        if ($null -ne $b) {
            if ($b.absent) { Remove-RegValue $v.Path $v.Name } else { Set-RegValue $v.Path $v.Name $b.value $v.Type }
            Clear-BackupItem "$($t.Id)#$i"; $any = $true
        }
        $i++
    }
    return $any }
$IniCheck = { param($t)
    if (-not (Test-Path $FnIni)) { return $false }
    foreach ($v in $t.Data) { if ("$(Get-IniValue $v.Key)" -ne "$($v.Value)") { return $false } }
    return $true }
$IniApply = { param($t)
    Assert-FortniteClosed; $i = 0
    foreach ($v in $t.Data) {
        $cur = Get-IniValue $v.Key
        Backup-Item "$($t.Id)#$i" @{ absent = ($null -eq $cur); value = $cur }
        Set-IniValue $v.Key $v.Value $v.Section; $i++
    } }
$IniRevert = { param($t)
    Assert-FortniteClosed; $i = 0; $any = $false
    foreach ($v in $t.Data) {
        $b = Get-BackupItem "$($t.Id)#$i"
        if ($null -ne $b) { if (-not $b.absent) { Set-IniValue $v.Key $b.value $v.Section }; Clear-BackupItem "$($t.Id)#$i"; $any = $true }
        $i++
    }
    return $any }

function RegV($Path, $Name, $Value, $Type = 'DWord') { @{ Path = $Path; Name = $Name; Value = $Value; Type = $Type } }
function IniV($Key, $Value, $Section = '/Script/FortniteGame.FortGameUserSettings') { @{ Key = $Key; Value = $Value; Section = $Section } }
function New-RegTweak([hashtable]$h, $Data) { $h.Data = $Data; $h.Check = $RegCheck; $h.Apply = $RegApply; $h.Revert = $RegRevert; Add-Tweak $h }
function New-IniTweak([hashtable]$h, $Data) { $h.Category = 'fortnite'; $h.Data = $Data; $h.Check = $IniCheck; $h.Apply = $IniApply; $h.Revert = $IniRevert; Add-Tweak $h }

$StartupKnown = @{
    'Steam'                      = @('Steam', $true, 'Cliente de Steam. Se abre solo cuando lo necesites.')
    'RiotClient'                 = @('Riot Client', $true, 'Vanguard sigue arrancando igual; solo se quita el launcher.')
    'GalaxyClient'               = @('GOG Galaxy', $true, 'Launcher que no hace falta nada más encender.')
    'GogGalaxy'                  = @('GOG Galaxy', $true, 'Launcher que no hace falta nada más encender.')
    'com.blitz.app'              = @('Blitz', $true, 'App compañera de LoL/Valorant que consume recursos en segundo plano.')
    'electron.app.CurseForge'    = @('CurseForge', $true, 'Gestor de mods; no hace falta al encender.')
    'OneDrive'                   = @('OneDrive', $true, 'Sincroniza en segundo plano y puede usar disco y red en mitad de una partida.')
    'Opera GX Stable'            = @('Opera GX', $true, 'Navegador abierto en segundo plano.')
    'Opera GX Browser Assistant' = @('Asistente de Opera GX', $true, 'Proceso extra del navegador.')
    'BakkesMod'                  = @('BakkesMod', $true, 'Solo hace falta con Rocket League abierto.')
    'EpicGamesLauncher'          = @('Epic Games Launcher', $false, 'Lo necesitas para Fortnite, pero puede arrancar cuando lo abras tú.')
    'Discord'                    = @('Discord', $false, 'Déjalo si lo usas siempre al jugar.')
    'Pulsar Fusion'              = @('Pulsar Fusion', $false, 'Software del ratón. Quítalo solo si tu configuración está guardada en el ratón.')
    'VoicemodV3'                 = @('Voicemod', $false, 'Cambiador de voz. Quítalo si no lo usas a diario.')
    'FACEIT'                     = @('FACEIT', $false, 'Ábrelo antes de jugar a CS2 si lo necesitas.')
    'EADM'                       = @('EA app', $true, 'Launcher de EA. Ábrelo cuando vayas a jugar.')
    'EA Desktop'                 = @('EA app', $true, 'Launcher de EA. Ábrelo cuando vayas a jugar.')
    'Battle.net'                 = @('Battle.net', $true, 'Launcher de Blizzard. Ábrelo cuando vayas a jugar.')
    'UbisoftConnect'             = @('Ubisoft Connect', $true, 'Launcher de Ubisoft. Ábrelo cuando vayas a jugar.')
    'Ubisoft Game Launcher'      = @('Ubisoft Connect', $true, 'Launcher de Ubisoft. Ábrelo cuando vayas a jugar.')
    'Overwolf'                   = @('Overwolf', $true, 'Plataforma de overlays que consume recursos en segundo plano.')
    'Wallpaper Engine'           = @('Wallpaper Engine', $false, 'Fondos animados: usan GPU. Se pausa sola en pantalla completa; quítalo si juegas en ventana.')
    'Spotify'                    = @('Spotify', $false, 'Quítalo solo si no lo usas al encender.')
    'CCleaner Smart Cleaning'    = @('CCleaner', $true, 'Monitor en segundo plano de CCleaner.')
    'CCleanerMonitoring'         = @('CCleaner', $true, 'Monitor en segundo plano de CCleaner.')
    'AdobeAAMUpdater-1.0'        = @('actualizador de Adobe', $true, 'Busca actualizaciones de Adobe en cada arranque.')
    'Adobe Creative Cloud'       = @('Adobe Creative Cloud', $false, 'Quítalo si no usas Adobe a diario.')
    'Teams'                      = @('Microsoft Teams', $false, 'Déjalo si lo usas para trabajar.')
    'com.squirrel.Teams.Teams'   = @('Microsoft Teams (clásico)', $false, 'Déjalo si lo usas para trabajar.')
    'Skype for Desktop'          = @('Skype', $true, 'Servicio cerrado por Microsoft.')
    'iTunesHelper'               = @('iTunes Helper', $true, 'Solo sirve al conectar un iPhone.')
    'GoogleDriveFS'              = @('Google Drive', $false, 'Sincronización de archivos: déjalo si lo usas.')
    'Dropbox'                    = @('Dropbox', $false, 'Sincronización de archivos: déjalo si lo usas.')
    'Opera Browser Assistant'    = @('Asistente de Opera', $true, 'Proceso extra del navegador.')
    'Zoom'                       = @('Zoom', $false, 'Quítalo si no tienes reuniones a diario.')
}

# ======================= Limpieza de Windows =======================
# Lista basada en lo que quitan por defecto Win11Debloat y WinUtil, en su versión prudente.
# Nunca se tocan: Xbox, Microsoft Store, Defender, Windows Update, Hyper-V, WSL, Docker, Bluetooth.
$BloatApps = @(
    @{ Pkg = 'Clipchamp.Clipchamp'; Name = 'Clipchamp'; Desc = 'Editor de vídeo preinstalado.'; Rec = $true },
    @{ Pkg = 'Microsoft.BingNews'; Name = 'Noticias'; Desc = 'App de noticias de Microsoft Start.'; Rec = $true },
    @{ Pkg = 'Microsoft.BingWeather'; Name = 'El Tiempo'; Desc = 'App del tiempo de Microsoft Start.'; Rec = $true },
    @{ Pkg = 'Microsoft.BingSearch'; Name = 'Búsqueda de Bing'; Desc = 'Componente que mete resultados de Bing en Windows.'; Rec = $true },
    @{ Pkg = 'Microsoft.Getstarted'; Name = 'Consejos'; Desc = 'App de consejos y novedades de Windows.'; Rec = $true },
    @{ Pkg = 'Microsoft.MicrosoftSolitaireCollection'; Name = 'Solitaire Collection'; Desc = 'Juegos de cartas con anuncios.'; Rec = $true },
    @{ Pkg = 'Microsoft.People'; Name = 'Contactos'; Desc = 'App de contactos antigua.'; Rec = $true },
    @{ Pkg = 'Microsoft.WindowsMaps'; Name = 'Mapas'; Desc = 'App de mapas de Windows.'; Rec = $true },
    @{ Pkg = 'Microsoft.WindowsFeedbackHub'; Name = 'Centro de opiniones'; Desc = 'Para enviar comentarios a Microsoft.'; Rec = $true },
    @{ Pkg = 'Microsoft.Todos'; Name = 'Microsoft To Do'; Desc = 'App de tareas.'; Rec = $true },
    @{ Pkg = 'Microsoft.ZuneVideo'; Name = 'Películas y TV'; Desc = 'Reproductor de vídeo antiguo (el nuevo Reproductor multimedia se queda).'; Rec = $true },
    @{ Pkg = 'Microsoft.MixedReality.Portal'; Name = 'Portal de realidad mixta'; Desc = 'Solo sirve con gafas de realidad mixta de Windows.'; Rec = $true },
    @{ Pkg = 'Microsoft.Microsoft3DViewer'; Name = 'Visor 3D'; Desc = 'Visor de modelos 3D.'; Rec = $true },
    @{ Pkg = 'Microsoft.549981C3F5F10'; Name = 'Cortana'; Desc = 'Asistente retirado por Microsoft.'; Rec = $true },
    @{ Pkg = 'Microsoft.SkypeApp'; Name = 'Skype'; Desc = 'Servicio cerrado por Microsoft.'; Rec = $true },
    @{ Pkg = 'Microsoft.Windows.DevHome'; Name = 'Dev Home'; Desc = 'Panel para desarrolladores que Microsoft ha retirado. No afecta a Visual Studio, VS Code ni a tus herramientas.'; Rec = $true },
    @{ Pkg = 'MicrosoftCorporationII.MicrosoftFamily'; Name = 'Microsoft Family'; Desc = 'Control parental.'; Rec = $true },
    @{ Pkg = 'king.com.*'; Name = 'juegos de King (Candy Crush...)'; Desc = 'Juegos promocionales preinstalados.'; Rec = $true },
    @{ Pkg = '*TikTok*'; Name = 'TikTok'; Desc = 'App promocional preinstalada.'; Rec = $true },
    @{ Pkg = '*Disney*'; Name = 'Disney+'; Desc = 'App promocional preinstalada.'; Rec = $false },
    @{ Pkg = '*Instagram*'; Name = 'Instagram'; Desc = 'App promocional preinstalada.'; Rec = $false },
    @{ Pkg = '*Facebook*'; Name = 'Facebook'; Desc = 'App promocional preinstalada.'; Rec = $false },
    @{ Pkg = 'Microsoft.WindowsAlarms'; Name = 'Alarmas y reloj'; Desc = 'Alarmas, temporizador y cronómetro.'; Rec = $false },
    @{ Pkg = 'Microsoft.YourPhone'; Name = 'Enlace Móvil'; Desc = 'Conecta el móvil con el PC. Quítalo solo si no lo usas.'; Rec = $false },
    @{ Pkg = 'Microsoft.PowerAutomateDesktop'; Name = 'Power Automate'; Desc = 'Automatización de tareas. Quítalo solo si no lo usas.'; Rec = $false },
    @{ Pkg = 'MSTeams'; Name = 'Microsoft Teams'; Desc = 'Quítalo solo si no lo usas para el trabajo o las clases.'; Rec = $false },
    @{ Pkg = 'Microsoft.MicrosoftOfficeHub'; Name = 'App Microsoft 365'; Desc = 'Lanzador de Office. Word, Excel y compañía no se tocan.'; Rec = $false },
    @{ Pkg = 'Microsoft.OutlookForWindows'; Name = 'Outlook (nuevo)'; Desc = 'Cliente de correo nuevo de Windows.'; Rec = $false },
    @{ Pkg = 'Microsoft.Copilot'; Name = 'Copilot'; Desc = 'Asistente de IA de Microsoft.'; Rec = $false },
    @{ Pkg = 'SpotifyAB.SpotifyMusic'; Name = 'Spotify'; Desc = 'Quítalo solo si no lo usas.'; Rec = $false },
    @{ Pkg = 'Microsoft.MSPaint'; Name = 'Paint 3D'; Desc = 'Editor 3D retirado por Microsoft (el Paint normal se queda).'; Rec = $true },
    @{ Pkg = 'Microsoft.Print3D'; Name = 'Print 3D'; Desc = 'App para impresoras 3D.'; Rec = $true },
    @{ Pkg = 'Microsoft.3DBuilder'; Name = '3D Builder'; Desc = 'Editor de modelos 3D antiguo.'; Rec = $true },
    @{ Pkg = 'Microsoft.OneConnect'; Name = 'Planes móviles'; Desc = 'Para comprar datos móviles en PC con SIM.'; Rec = $true },
    @{ Pkg = 'Microsoft.Wallet'; Name = 'Microsoft Pay'; Desc = 'Cartera de pagos retirada.'; Rec = $true },
    @{ Pkg = 'Microsoft.Messaging'; Name = 'Mensajes'; Desc = 'App de mensajes antigua.'; Rec = $true },
    @{ Pkg = 'Microsoft.Office.OneNote'; Name = 'OneNote para Windows 10'; Desc = 'Versión antigua de OneNote. Quítala solo si no la usas.'; Rec = $false },
    @{ Pkg = 'MicrosoftWindows.Client.WebExperience'; Name = 'Widgets'; Desc = 'Panel de noticias y tiempo, y el proceso que lo mantiene cargado en segundo plano. En las versiones recientes de Windows 11 es la forma de quitarlos del todo.'; Rec = $false },
    @{ Pkg = 'microsoft.windowscommunicationsapps'; Name = 'Correo y Calendario'; Desc = 'Apps antiguas de correo que Microsoft ha retirado. Quítalas solo si no las usas.'; Rec = $false }
)
$TelemetryTasks = @(
    '\Microsoft\Windows\Customer Experience Improvement Program\Consolidator',
    '\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip',
    '\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser',
    '\Microsoft\Windows\Application Experience\ProgramDataUpdater',
    '\Microsoft\Windows\Autochk\Proxy',
    '\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector',
    '\Microsoft\Windows\Feedback\Siuf\DmClient',
    '\Microsoft\Windows\Feedback\Siuf\DmClientOnScenarioDownload')

function Add-ServiceTweak($Id, $Name, $Desc, $Tier, $Services) {
    $present = @($Services | Where-Object { Get-Service $_ -ErrorAction SilentlyContinue })
    if ($present.Count -eq 0) { return }
    Add-Tweak @{ Id = $Id; Category = 'Limpieza'; Group = 'SERVICIOS Y SEGUNDO PLANO'; Name = $Name; Desc = $Desc; Impact = 'Bajo'; Tier = $Tier; Glyph = '&#xE713;'; Data = $present
        Why = "Servicios: $($present -join ', ')"
        Check = { param($t) foreach ($s in $t.Data) { if ("$(Get-RegValue "HKLM:\SYSTEM\CurrentControlSet\Services\$s" 'Start')" -ne '4') { return $false } }; return $true }
        Apply = { param($t)
            $i = 0
            foreach ($s in $t.Data) {
                $k = "HKLM:\SYSTEM\CurrentControlSet\Services\$s"
                Backup-Item "$($t.Id)#$i" @{ absent = $false; value = (Get-RegValue $k 'Start'); delayed = (Get-RegValue $k 'DelayedAutostart') }
                Stop-Service $s -Force -ErrorAction SilentlyContinue
                Set-RegValue $k 'Start' 4; $i++
            } }
        Revert = { param($t)
            $i = 0; $any = $false
            foreach ($s in $t.Data) {
                $k = "HKLM:\SYSTEM\CurrentControlSet\Services\$s"; $b = Get-BackupItem "$($t.Id)#$i"
                if ($null -ne $b) {
                    Set-RegValue $k 'Start' ([int]$b.value)
                    if ($null -ne $b.delayed) { Set-RegValue $k 'DelayedAutostart' ([int]$b.delayed) }
                    if ([int]$b.value -eq 2) { Start-Service $s -ErrorAction SilentlyContinue }
                    Clear-BackupItem "$($t.Id)#$i"; $any = $true
                }
                $i++
            }
            return $any }
    }
}

function Add-DebloatTweaks($f) {
    # ---- Apps preinstaladas (solo las que están instaladas en este PC) ----
    foreach ($a in $BloatApps) {
        $hit = @(@($f.Appx) | Where-Object { $_ -like $a.Pkg })
        if ($hit.Count -eq 0) { continue }
        Add-Tweak @{ Id = "app_$($a.Pkg -replace '[^A-Za-z0-9]', '')"; Category = 'Limpieza'; Group = 'APPS PREINSTALADAS'; Name = "Quitar $($a.Name)"; Impact = 'Bajo'
            Tier = $(if ($a.Rec) { 'Recomendado' } else { 'Opcional' }); Glyph = '&#xE74D;'; Data = $a.Pkg
            Desc = "$($a.Desc) Si algún día la quieres, se reinstala gratis desde la Microsoft Store."
            Why = "Detectado: $($hit[0])"
            Check = { param($t) return (-not (Get-AppxPackage -Name $t.Data -ErrorAction SilentlyContinue)) }
            Apply = { param($t)
                $pk = @(Get-AppxPackage -Name $t.Data)
                if ($pk.Count) { Backup-Item $t.Id @{ absent = $false; value = "$($pk[0].PackageFamilyName)" } }
                $pk | Remove-AppxPackage -ErrorAction Stop }
            Revert = { param($t)
                $b = Get-BackupItem $t.Id; if ($null -eq $b) { return $false }
                Start-Process "ms-windows-store://pdp/?PFN=$($b.value)"
                Log "· $($t.Name): se ha abierto la Microsoft Store para reinstalarla"
                Clear-BackupItem $t.Id; return $true }
        }
    }

    # ---- Privacidad y anuncios ----
    $cdm = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
    New-RegTweak @{ Id = 'deb_ads'; Category = 'Limpieza'; Group = 'PRIVACIDAD Y ANUNCIOS'; Name = 'Sin anuncios ni sugerencias de Windows'; Impact = 'Bajo'; Glyph = '&#xE72E;'
        Desc = 'Quita las apps que Windows instala por su cuenta, los consejos, las recomendaciones del menú Inicio y el ID de publicidad.'
        Why  = 'Windows muestra contenido promocional por defecto' } @(
        (RegV $cdm 'SilentInstalledAppsEnabled' 0), (RegV $cdm 'SystemPaneSuggestionsEnabled' 0), (RegV $cdm 'SoftLandingEnabled' 0),
        (RegV $cdm 'SubscribedContent-338388Enabled' 0), (RegV $cdm 'SubscribedContent-338389Enabled' 0),
        (RegV $cdm 'SubscribedContent-353694Enabled' 0), (RegV $cdm 'SubscribedContent-353696Enabled' 0),
        (RegV $cdm 'RotatingLockScreenOverlayEnabled' 0),
        (RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' 'Enabled' 0),
        (RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'Start_IrisRecommendations' 0))
    New-RegTweak @{ Id = 'deb_devicemeta'; Category = 'Limpieza'; Group = 'PRIVACIDAD Y ANUNCIOS'; Name = 'Sin programas que se instalan solos al conectar algo'; Impact = 'Bajo'; Glyph = '&#xE772;'
        Desc = 'Al enchufar un ratón, unos cascos o un monitor, Windows descarga por su cuenta la app del fabricante (Razer Synapse, Logitech, la app del monitor...). Con esto deja de hacerlo; el dispositivo funciona igual y, si quieres su programa, lo instalas tú desde la web del fabricante.'
        Why  = 'Windows instala apps de los fabricantes por defecto' } @((RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Device Metadata' 'PreventDeviceMetadataFromNetwork' 1))
    if ($f.WinBuild -ge 22000 -or (Test-HasBackup 'deb_copilot')) {
        New-RegTweak @{ Id = 'deb_copilot'; OS = '11'; Category = 'Limpieza'; Group = 'PRIVACIDAD Y ANUNCIOS'; Name = 'Sin Copilot, Click to Do ni anuncios de Microsoft 365'; Impact = 'Bajo'; Glyph = '&#xE72E;'
            Desc = 'Quita el botón de Copilot de la barra de tareas, desactiva Click to Do (la IA que analiza lo que hay en tu pantalla) y los anuncios de Microsoft 365 en la página de inicio de Configuración. Si tienes la app de Copilot, se queda instalada pero no se integra en Windows.'
            Why  = 'Windows 11 trae la IA y los anuncios activados por defecto' } @(
            (RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowCopilotButton' 0),
            (RegV 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot' 1),
            (RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot' 1),
            (RegV 'HKCU:\Software\Policies\Microsoft\Windows\WindowsAI' 'DisableClickToDo' 1),
            (RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI' 'DisableClickToDo' 1),
            (RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent' 'DisableConsumerAccountStateContent' 1))
    }
    New-RegTweak @{ Id = 'deb_telemetry'; Category = 'Limpieza'; Group = 'PRIVACIDAD Y ANUNCIOS'; Name = 'Telemetría y seguimiento al mínimo'; Impact = 'Bajo'; Glyph = '&#xE72E;'
        Desc = 'Reduce los datos de diagnóstico que envía Windows y desactiva el historial de actividad y las experiencias personalizadas con esos datos.'
        Why  = 'Configuración de fábrica de Windows' } @(
        (RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' 'AllowTelemetry' 0),
        (RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' 'PublishUserActivities' 0),
        (RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' 'UploadUserActivities' 0),
        (RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy' 'TailoredExperiencesWithDiagnosticDataEnabled' 0))
    New-RegTweak @{ Id = 'deb_bing'; Category = 'Limpieza'; Group = 'PRIVACIDAD Y ANUNCIOS'; Name = 'Sin Bing en la búsqueda de Windows'; Impact = 'Bajo'; Reboot = $true; Glyph = '&#xE721;'
        Desc = 'La búsqueda del menú Inicio solo busca en tu PC: más rápida y sin resultados web.'
        Why  = 'Windows mezcla resultados web en la búsqueda' } @(
        (RegV 'HKCU:\Software\Policies\Microsoft\Windows\Explorer' 'DisableSearchBoxSuggestions' 1),
        (RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' 'BingSearchEnabled' 0))
    # Sin el paquete de Widgets no hay nada que quitar (antes el ajuste salía siempre y fallaba en Windows 11 reciente)
    if ($f.WinBuild -ge 22000 -and ((@($f.Appx) -contains 'MicrosoftWindows.Client.WebExperience') -or (Test-HasBackup 'deb_widgets'))) {
        New-RegTweak @{ Id = 'deb_widgets'; OS = '11'; Category = 'Limpieza'; Group = 'PRIVACIDAD Y ANUNCIOS'; Name = 'Sin Widgets'; Impact = 'Medio'; Reboot = $true; Glyph = '&#xE80A;'
            Desc = 'Quita el panel de Widgets (noticias, tiempo...) y el proceso que lo mantiene cargado en segundo plano.'
            Why  = 'Detectado: Windows 11' } @((RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh' 'AllowNewsAndInterests' 0))
        ($script:Tweaks | Where-Object Id -eq 'deb_widgets').Apply = { param($t)
            try { & $RegApply $t }
            catch {
                Clear-BackupItem "$($t.Id)#0"
                throw "esta versión de Windows (build $(([int](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction SilentlyContinue).CurrentBuildNumber))) bloquea la política de Widgets. Para quitarlos del todo, usa «Quitar Widgets» en Limpieza → Apps preinstaladas."
            } }
    }

    # ---- Servicios y segundo plano ----
    Add-ServiceTweak 'deb_svc_telemetry' 'Servicios de telemetría desactivados' 'Detiene "Experiencias del usuario y telemetría asociadas" y el servicio de mensajes push WAP, que envían datos de uso en segundo plano.' 'Recomendado' @('DiagTrack', 'dmwappushservice')
    Add-ServiceTweak 'deb_svc_misc' 'Servicios que casi nadie usa' 'Administrador de mapas descargados, modo demo de tienda y fax. Si algún día los necesitas, los vuelves a activar aquí.' 'Recomendado' @('MapsBroker', 'RetailDemo', 'Fax')
    Add-ServiceTweak 'deb_svc_print' 'Sin cola de impresión' 'Solo si nunca imprimes desde este PC: sin ella no funcionan las impresoras ni "Imprimir en PDF".' 'Opcional' @('Spooler')
    New-RegTweak @{ Id = 'deb_storagesense'; Category = 'Limpieza'; Group = 'MANTENIMIENTO AUTOMÁTICO'; Name = 'Limpiar temporales automáticamente cada semana'; Impact = 'Bajo'; Glyph = '&#xEDA2;'
        Desc = 'Activa el Sensor de almacenamiento de Windows para que borre solo los archivos temporales que ya no usa ninguna app. No toca la papelera ni tus descargas.'
        Why  = 'Así la caché no vuelve a crecer sin que te des cuenta' } @(
        (RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy' '01' 1),
        (RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy' '04' 1),
        (RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy' '2048' 7))
    $tasks = @($TelemetryTasks | Where-Object { Get-TaskCom $_ })
    if ($tasks.Count) {
        Add-Tweak @{ Id = 'deb_tasks'; Category = 'Limpieza'; Group = 'SERVICIOS Y SEGUNDO PLANO'; Name = 'Tareas programadas de telemetría desactivadas'; Impact = 'Bajo'; Glyph = '&#xE823;'; Data = $tasks
            Desc = 'Tareas que recopilan datos de compatibilidad y de uso en segundo plano (pueden arrancar a mitad de partida).'
            Why  = $(if ($tasks.Count -eq 1) { 'Detectada: 1 tarea' } else { "Detectadas: $($tasks.Count) tareas" })
            Check = { param($t) foreach ($p in $t.Data) { $s = Get-TaskCom $p; if ($s -and $s.Enabled) { return $false } }; return $true }
            Apply = { param($t)
                $was = @()
                foreach ($p in $t.Data) {
                    $s = Get-TaskCom $p
                    if ($s -and $s.Enabled) { $was += $p; [void](Disable-ScheduledTask -TaskPath ((Split-Path $p) + '\') -TaskName (Split-Path $p -Leaf) -ErrorAction SilentlyContinue) }
                }
                Backup-Item $t.Id @{ absent = $false; value = ($was -join '|') } }
            Revert = { param($t)
                $b = Get-BackupItem $t.Id; if ($null -eq $b) { return $false }
                $fail = @()
                foreach ($p in ("$($b.value)" -split '\|' | Where-Object { $_ })) {
                    $task = Get-ScheduledTask -TaskPath ((Split-Path $p) + '\') -TaskName (Split-Path $p -Leaf) -ErrorAction SilentlyContinue
                    if ($task) { try { [void]($task | Enable-ScheduledTask -ErrorAction Stop) } catch { $fail += (Split-Path $p -Leaf) } }
                }
                if ($fail.Count) { throw "no se pudieron reactivar estas tareas: $($fail -join ', ')" }
                Clear-BackupItem $t.Id; return $true }
        }
    }
    if ($f.EdgeInstalled) {
        New-RegTweak @{ Id = 'deb_edge'; Category = 'Limpieza'; Group = 'SERVICIOS Y SEGUNDO PLANO'; Name = 'Edge sin precarga ni segundo plano'; Impact = 'Medio'; Glyph = '&#xE774;'
            Desc = 'Edge deja de precargarse al encender el PC y de seguir abierto al cerrarlo. En su configuración verás "administrado por tu organización": es normal.'
            Why  = 'Detectado: Microsoft Edge' } @((RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' 'StartupBoostEnabled' 0), (RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' 'BackgroundModeEnabled' 0))
    }
}

# ======================= Tweaks extra (v5) =======================
function Add-StartupTweakLM($name, $approvedKey, $idPrefix) {
    # Programas que arrancan para todos los usuarios. Nunca se tocan drivers, audio, seguridad ni Medal/Vanguard.
    if ($name -match 'Medal|Vanguard|SecurityHealth|RtkAud|Realtek|Nahimic|NVIDIA|NvBackend|Intel|igfx|IAStor|AMD|Radeon|Synaptics|ELAN|Defender|ctfmon|BTServer|Bluetooth|Logi|Razer|Corsair|SteelSeries|MSI') { return }
    $k = $StartupKnown[$name]
    if ($name -like 'GoogleChromeAutoLaunch*') { $k = @('Google Chrome (precarga)', $true, 'Chrome se precarga al encender aunque no lo uses.') }
    if (-not $k) { $k = @($name, $false, 'Programa que arranca con Windows para todos los usuarios.') }
    Add-Tweak @{ Id = "$idPrefix$name"; Category = 'Inicio'; Name = "No abrir $($k[0]) al encender"; Desc = $k[2]; Impact = 'Bajo'
        Tier = $(if ($k[1]) { 'Recomendado' } else { 'Opcional' }); Glyph = '&#xE768;'; Data = @{ Name = $name; Key = $approvedKey }
        Why = 'Detectado en el inicio de Windows (todos los usuarios)'
        Check = { param($t) $b = Get-RegValue $t.Data.Key $t.Data.Name; return (($null -ne $b) -and (($b[0] -band 1) -eq 1)) }
        Apply = { param($t)
            $b = Get-RegValue $t.Data.Key $t.Data.Name; Backup-Item $t.Id @{ absent = ($null -eq $b); value = 'enabled' }
            Set-RegValue $t.Data.Key $t.Data.Name ([byte[]](@(3, 0, 0, 0) + [BitConverter]::GetBytes([DateTime]::Now.ToFileTime()))) 'Binary' }
        Revert = { param($t)
            $b = Get-BackupItem $t.Id; if ($null -eq $b) { return $false }
            if ($b.absent) { Remove-RegValue $t.Data.Key $t.Data.Name } else { Set-RegValue $t.Data.Key $t.Data.Name ([byte[]](2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)) 'Binary' }
            Clear-BackupItem $t.Id; return $true }
    }
}

function Add-ExtraTweaks($f) {
    # ---------- Monitores a su frecuencia máxima ----------
    foreach ($ad in @(try { [CtNative]::ActiveDisplays() } catch { @() })) {
        $parts = "$ad" -split '\|'; $dev = $parts[0]; $adapter = $parts[1]; $primary = ($parts[2] -eq '1')
        if ($f.Hybrid -and $adapter -match 'Intel|AMD Radeon\(TM\)|Radeon Graphics') { continue }   # la pantalla del portátil la controlan los modos
        $rates = @([CtNative]::Rates($dev)); if ($rates.Count -lt 2) { continue }
        $max = ($rates | Measure-Object -Maximum).Maximum; $cur = [CtNative]::Current($dev)
        $mon = [CtNative]::MonitorName($dev); if (-not $mon -or $mon -match 'Generic|gen.rico') { $mon = if ($primary) { 'Monitor principal' } else { 'Monitor secundario' } }
        Add-Tweak @{ Id = "disp_$($dev -replace '[^A-Za-z0-9]', '')"; Category = 'Windows'; Name = "$(if ($primary) { 'Monitor principal' } else { 'Monitor secundario' }) a $max Hz"; Impact = 'Alto'; Glyph = '&#xE7F4;'
            Data = @{ Dev = $dev; Max = [int]$max }
            Desc = 'Pone la pantalla a la frecuencia más alta que admite. Es de los cambios que más se notan: más imágenes por segundo y la imagen llega antes.'
            Why  = "Detectado: $mon a $cur Hz (admite hasta $max Hz)"
            Check = { param($t) return ([CtNative]::Current($t.Data.Dev) -ge $t.Data.Max) }
            Apply = { param($t)
                Backup-Item $t.Id @{ absent = $false; value = [CtNative]::Current($t.Data.Dev) }
                $r = [CtNative]::SetRate($t.Data.Dev, [int]$t.Data.Max); if ($r -ne 0) { throw "la pantalla no aceptó $($t.Data.Max) Hz (código $r)" } }
            Revert = { param($t)
                $b = Get-BackupItem $t.Id; if ($null -eq $b) { return $false }
                [void][CtNative]::SetRate($t.Data.Dev, [int]$b.value); Clear-BackupItem $t.Id; return $true }
        }
    }

    # ---------- Windows ----------
    New-RegTweak @{ Id = 'win_stickykeys'; Category = 'Windows'; Name = 'Sin avisos de Teclas especiales'; Impact = 'Medio'; Glyph = '&#xE765;'
        Desc = 'Evita que pulsar Mayús cinco veces o mantenerla pulsada te saque del juego con el aviso de Teclas especiales, Teclas filtro o Teclas de alternancia.'
        Why  = 'Pasa mucho al correr o agacharse con Mayús' } @(
        (RegV 'HKCU:\Control Panel\Accessibility\StickyKeys' 'Flags' '506' 'String'),
        (RegV 'HKCU:\Control Panel\Accessibility\Keyboard Response' 'Flags' '122' 'String'),
        (RegV 'HKCU:\Control Panel\Accessibility\ToggleKeys' 'Flags' '58' 'String'))
    if ($f.WinBuild -ge 22621) {
        Add-Tweak @{ Id = 'win_windowedopt'; OS = '11'; Category = 'Windows'; Name = 'Optimizaciones para juegos en ventana'; Impact = 'Medio'; Glyph = '&#xE740;'; Data = $null
            Desc = 'Los juegos DirectX 10/11 en ventana o ventana sin bordes usan el modo de presentación moderno de Windows 11: menos latencia, casi como en pantalla completa.'
            Why  = 'Detectado: Windows 11 22H2 o posterior'
            Check = { param($t) return ("$(Get-RegValue 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences' 'DirectXUserGlobalSettings')" -match 'SwapEffectUpgradeEnable=1') }
            Apply = { param($t)
                $k = 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences'; $cur = Get-RegValue $k 'DirectXUserGlobalSettings'
                Backup-Item $t.Id @{ absent = ($null -eq $cur); value = $cur }
                $rest = ("$cur" -replace 'SwapEffectUpgradeEnable=\d;?', '').Trim()
                Set-RegValue $k 'DirectXUserGlobalSettings' ('SwapEffectUpgradeEnable=1;' + $rest) 'String' }
            Revert = { param($t)
                $k = 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences'; $b = Get-BackupItem $t.Id; if ($null -eq $b) { return $false }
                if ($b.absent) { Remove-RegValue $k 'DirectXUserGlobalSettings' } else { Set-RegValue $k 'DirectXUserGlobalSettings' $b.value 'String' }
                Clear-BackupItem $t.Id; return $true }
        }
    }
    New-RegTweak @{ Id = 'win_activehours'; Category = 'Windows'; Name = 'Windows Update no reinicia mientras juegas'; Impact = 'Medio'; Glyph = '&#xE777;'
        Desc = 'Fija las horas activas de 10:00 a 4:00: Windows Update no reiniciará el PC por su cuenta en ese tramo. Las actualizaciones se siguen instalando.'
        Why  = 'Evita reinicios automáticos en mitad de una partida' } @(
        (RegV 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' 'SmartActiveHoursState' 0),
        (RegV 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' 'ActiveHoursStart' 10),
        (RegV 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' 'ActiveHoursEnd' 4))
    New-RegTweak @{ Id = 'win_gamebarpad'; Category = 'Windows'; Name = 'El botón Xbox del mando no abre la Game Bar'; Impact = 'Bajo'; Tier = 'Opcional'; Glyph = '&#xE7FC;'
        Desc = 'Si juegas con mando, evita que la Game Bar se abra en mitad de la partida al tocar el botón Xbox.'
        Why  = 'Útil si juegas con mando' } @((RegV 'HKCU:\Software\Microsoft\GameBar' 'UseNexusForGameBarEnabled' 0))
    New-RegTweak @{ Id = 'win_powerthrottle'; Category = 'Windows'; Name = 'Sin limitación de energía en segundo plano'; Impact = 'Bajo'; Tier = 'Opcional'; Reboot = $true; Glyph = '&#xE945;'
        Desc = 'Windows deja de frenar los programas en segundo plano (Discord, Medal...) para ahorrar energía. Rendimiento más constante a cambio de algo más de consumo con batería.'
        Why  = $(if ($f.Laptop) { 'Detectado: portátil (con batería durará algo menos)' } else { 'Detectado: PC de sobremesa' }) } @((RegV 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling' 'PowerThrottlingOff' 1))
    New-RegTweak @{ Id = 'win_animations'; Category = 'Windows'; Name = 'Sin animaciones de ventanas'; Impact = 'Bajo'; Tier = 'Opcional'; Reboot = $true; Glyph = '&#xE7C4;'
        Desc = 'Abrir, minimizar y maximizar ventanas sin animación: Windows se siente más rápido. Es solo estético.'
        Why  = 'Preferencia personal' } @(
        (RegV 'HKCU:\Control Panel\Desktop\WindowMetrics' 'MinAnimate' '0' 'String'),
        (RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'TaskbarAnimations' 0))
    New-RegTweak @{ Id = 'win_keyrepeat'; Category = 'Windows'; Name = 'Repetición de teclado más rápida'; Impact = 'Bajo'; Tier = 'Opcional'; Reboot = $true; Glyph = '&#xE765;'
        Desc = 'Una tecla mantenida empieza a repetirse antes y más deprisa. Cómodo para chatear y editar; no cambia la latencia de cada pulsación.'
        Why  = 'Preferencia personal' } @((RegV 'HKCU:\Control Panel\Keyboard' 'KeyboardDelay' '0' 'String'), (RegV 'HKCU:\Control Panel\Keyboard' 'KeyboardSpeed' '31' 'String'))
    New-RegTweak @{ Id = 'win_startupdelay'; Category = 'Windows'; Name = 'Sin retraso al arrancar programas de inicio'; Impact = 'Bajo'; Tier = 'Opcional'; Glyph = '&#xE768;'
        Desc = 'Los programas que arrancan con Windows (como Medal o Discord) se abren sin la espera que Windows añade al encender.'
        Why  = 'Windows retrasa los programas de inicio unos segundos' } @((RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize' 'StartupDelayInMSec' 0))
    New-RegTweak @{ Id = 'win_mpo'; Category = 'Windows'; Name = 'Desactivar MPO (solo si tienes parpadeos)'; Impact = 'Bajo'; Tier = 'Opcional'; Reboot = $true; Glyph = '&#xE7F4;'
        Desc = 'Arregla parpadeos, pantallazos negros o tirones raros que algunas gráficas tienen con juegos en ventana o con Discord y el navegador encima. Si no te pasa, déjalo como está.'
        Why  = 'Solución conocida para un fallo de algunos drivers' } @((RegV 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' 'OverlayTestMode' 5))

    # ---------- Red ----------
    New-RegTweak @{ Id = 'net_dosvc'; Category = 'Red'; Name = 'Windows no sube actualizaciones a otros PC'; Impact = 'Bajo'; Glyph = '&#xE839;'
        Desc = 'Por defecto Windows puede usar tu conexión para enviar trozos de actualizaciones a otros equipos. Así tu subida queda libre para jugar.'
        Why  = 'Optimización de distribución activada por defecto' } @((RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization' 'DODownloadMode' 0))
    $route = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1
    $alias = if ($route) { (Get-NetAdapter -InterfaceIndex $route.ifIndex -ErrorAction SilentlyContinue).Name } else { $null }
    if ($alias) {
        Add-Tweak @{ Id = 'net_dns'; Category = 'Red'; Name = 'DNS rápido (Cloudflare 1.1.1.1)'; Impact = 'Bajo'; Tier = 'Opcional'; Glyph = '&#xE774;'; Data = $alias
            Desc = 'Usa el DNS de Cloudflare en vez del de tu operador. Puede acelerar la carga de webs y launchers; no cambia el ping dentro de las partidas.'
            Why  = "Conexión activa: $alias"
            Check = { param($t)
                $ni = @([Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() | Where-Object { $_.Name -eq $t.Data }) | Select-Object -First 1
                if ($ni) { return (@($ni.GetIPProperties().DnsAddresses | ForEach-Object { "$_" }) -contains '1.1.1.1') }
                return (@((Get-DnsClientServerAddress -InterfaceAlias $t.Data -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses) -contains '1.1.1.1') }
            Apply = { param($t)
                $cur = @((Get-DnsClientServerAddress -InterfaceAlias $t.Data -AddressFamily IPv4).ServerAddresses)
                $guid = (Get-NetAdapter -Name $t.Data).InterfaceGuid
                $static = "$(Get-RegValue "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$guid" 'NameServer')"
                Backup-Item $t.Id @{ absent = (-not $static); value = ($cur -join ',') }
                Set-DnsClientServerAddress -InterfaceAlias $t.Data -ServerAddresses @('1.1.1.1', '1.0.0.1'); Clear-DnsClientCache }
            Revert = { param($t)
                $b = Get-BackupItem $t.Id; if ($null -eq $b) { return $false }
                if ($b.absent) { Set-DnsClientServerAddress -InterfaceAlias $t.Data -ResetServerAddresses } else { Set-DnsClientServerAddress -InterfaceAlias $t.Data -ServerAddresses @("$($b.value)" -split ',') }
                Clear-DnsClientCache; Clear-BackupItem $t.Id; return $true }
        }
    }

    # ---------- Limpieza: privacidad y mantenimiento ----------
    if ($f.WinBuild -ge 26100) {
        New-RegTweak @{ Id = 'deb_recall'; OS = '11'; Category = 'Limpieza'; Group = 'PRIVACIDAD Y ANUNCIOS'; Name = 'Sin Recall (capturas de pantalla de la IA)'; Impact = 'Bajo'; Tier = 'Opcional'; Glyph = '&#xE72E;'
            Desc = 'Impide que Windows haga capturas periódicas de tu pantalla para la función Recall en los PC que la tienen. En los demás no cambia nada.'
            Why  = 'Detectado: Windows 11 24H2 o posterior' } @(
            (RegV 'HKCU:\Software\Policies\Microsoft\Windows\WindowsAI' 'DisableAIDataAnalysis' 1),
            (RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI' 'DisableAIDataAnalysis' 1))
    }
    $hib = Get-Item "$env:SystemDrive\hiberfil.sys" -Force -ErrorAction SilentlyContinue
    if ($hib -or (Test-HasBackup 'deb_hibernate')) {
        $gb = if ($hib) { ' (libera {0:0.0} GB)' -f ($hib.Length / 1GB) } else { '' }
        Add-Tweak @{ Id = 'deb_hibernate'; Category = 'Limpieza'; Group = 'MANTENIMIENTO AUTOMÁTICO'; Name = "Desactivar la hibernación$gb"; Impact = 'Bajo'; Tier = 'Opcional'; Glyph = '&#xEDA2;'; Data = $null
            Desc = 'Borra el archivo hiberfil.sys. El PC se sigue pudiendo suspender igual; solo dejas de poder hibernar y se desactiva el inicio rápido (que a veces da problemas con drivers).'
            Why  = $(if ($hib) { 'Detectado: hiberfil.sys en el disco' } else { 'Hibernación desactivada por esta app' })
            Check = { param($t) return ((Get-RegValue 'HKLM:\SYSTEM\CurrentControlSet\Control\Power' 'HibernateEnabled') -eq 0) }
            Apply = { param($t) Backup-Item $t.Id @{ absent = $false; value = 1 }; powercfg /h off | Out-Null }
            Revert = { param($t) if ($null -eq (Get-BackupItem $t.Id)) { return $false }; powercfg /h on | Out-Null; if ($LASTEXITCODE) { throw "powercfg no pudo reactivar la hibernación (código $LASTEXITCODE)" }; Clear-BackupItem $t.Id; return $true }
        }
    }

    # ---------- Inicio: programas para todos los usuarios ----------
    foreach ($n in @($f.StartupNamesLM)) { if ($n) { Add-StartupTweakLM $n 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run' 'startupm_' } }
    foreach ($n in @($f.StartupNamesLM32)) { if ($n) { Add-StartupTweakLM $n 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run32' 'startupw_' } }
}

# ======================= Periféricos (marcas y ajustes) =======================
$VendorDefs = @{
    '046D' = @('Logitech', 'Logitech G HUB', 'G HUB');           '1532' = @('Razer', 'Razer Synapse', 'Synapse')
    '1038' = @('SteelSeries', 'SteelSeries GG', 'SteelSeries');   '1B1C' = @('Corsair', 'Corsair iCUE', 'iCUE')
    '0951' = @('HyperX', 'HyperX NGENUITY', 'NGENUITY');          '03F0' = @('HyperX', 'HyperX NGENUITY', 'NGENUITY')
    '3554' = @('Pulsar', 'Pulsar Fusion', 'Pulsar');              '1E7D' = @('ROCCAT', 'ROCCAT Swarm', 'Swarm')
    '0B05' = @('ASUS ROG', 'Armoury Crate', 'Armoury');           '1462' = @('MSI', 'MSI Center', 'MSI Center')
    '31E3' = @('Wooting', 'Wootility', 'Wootility');              '3367' = @('Endgame Gear', 'Endgame Gear Software', 'Endgame')
    '361D' = @('Finalmouse', 'Finalmouse (web)', 'Finalmouse');   '2516' = @('Cooler Master', 'MasterPlus+', 'MasterPlus')
    '3434' = @('Keychron', 'Keychron Launcher (web)', 'Keychron'); '054C' = @('Sony PlayStation', 'Actualizador de firmware de DualSense', 'DualSense')
    '045E' = @('Microsoft / Xbox', 'Accesorios de Xbox', 'Xbox Accessories'); '2DC8' = @('8BitDo', '8BitDo Ultimate Software', '8BitDo')
    '1395' = @('EPOS / Sennheiser', 'EPOS Gaming Suite', 'EPOS'); '10F5' = @('Turtle Beach', 'Turtle Beach Audio Hub', 'Turtle Beach')
    '1AF3' = @('ZOWIE', '', '');                                  '057E' = @('Nintendo', '', '')
}
$BrandByName = [ordered]@{
    'Logitech|^G\d{3}|^G PRO|^PRO X' = @('Logitech', 'Logitech G HUB', 'G HUB'); 'Razer|DeathAdder|Viper|BlackShark|Huntsman' = @('Razer', 'Razer Synapse', 'Synapse')
    'SteelSeries|Arctis|Aerox|Apex Pro' = @('SteelSeries', 'SteelSeries GG', 'SteelSeries'); 'HyperX|Cloud' = @('HyperX', 'HyperX NGENUITY', 'NGENUITY')
    'Corsair|Virtuoso|HS\d{2}' = @('Corsair', 'Corsair iCUE', 'iCUE'); 'Wooting' = @('Wooting', 'Wootility', 'Wootility')
    'Pulsar|Xlite|X2' = @('Pulsar', 'Pulsar Fusion', 'Pulsar'); 'Sennheiser|^HD \d|^Momentum|^PXC' = @('Sennheiser', 'Sennheiser Smart Control', 'Smart Control')
    'Sony|WH-1000|DualSense' = @('Sony', 'Sony Headphones Connect', 'Headphones Connect'); 'Astro' = @('Astro', 'ASTRO Command Center', 'ASTRO')
    'Elgato|Wave' = @('Elgato', 'Elgato Wave Link', 'Wave Link'); 'Rode|RØDE' = @('RØDE', 'RØDE Central', 'Central'); 'Yeti|Blue' = @('Logitech (Blue)', 'Logitech G HUB', 'G HUB')
}
function Get-DeviceBrand($dev) {
    if ($dev.Vid -and $VendorDefs.ContainsKey($dev.Vid)) { return $VendorDefs[$dev.Vid] }
    foreach ($k in $BrandByName.Keys) { if ($dev.Name -match $k) { return $BrandByName[$k] } }
    return $null
}

function Add-PeripheralTweaks($f) {
    # Ahorro de energía de Windows en ratón, teclado, concentradores USB y Bluetooth
    $ids = @(Get-PnpDevice -PresentOnly -Class Mouse, Keyboard, HIDClass, USB, Bluetooth -ErrorAction SilentlyContinue | ForEach-Object { "$($_.InstanceId)".ToUpper() })
    $all = @(Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable -ErrorAction SilentlyContinue)
    $inst = @(foreach ($o in $all) { $n = "$($o.InstanceName)".ToUpper(); foreach ($id in $ids) { if ($n.StartsWith($id)) { $o.InstanceName; break } } })
    if ($inst.Count -eq 0) { return }
    Add-Tweak @{ Id = 'per_usbpower'; Category = 'Perifericos'; Name = 'Sin ahorro de energía en USB y Bluetooth'; Impact = 'Medio'; Glyph = '&#xE88E;'; Data = $inst
        Desc = 'Windows deja de poder «dormir» el ratón, el teclado, los concentradores USB y el adaptador Bluetooth para ahorrar energía. Evita microcortes, desconexiones y picos de retardo, también en los cascos Bluetooth.'
        Why  = "Detectados: $($inst.Count) dispositivos que Windows puede apagar"
        Check = { param($t)
            $m = @{}; foreach ($o in @(Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable -ErrorAction SilentlyContinue)) { $m[$o.InstanceName] = $o.Enable }
            foreach ($n in $t.Data) { if ($m[$n] -eq $true) { return $false } }; return $true }
        Apply = { param($t)
            $was = @()
            foreach ($o in @(Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable -ErrorAction SilentlyContinue)) {
                if ($t.Data -contains $o.InstanceName -and $o.Enable) { $was += $o.InstanceName; Set-CimInstance -InputObject $o -Property @{ Enable = $false } -ErrorAction SilentlyContinue }
            }
            Backup-Item $t.Id @{ absent = $false; value = ($was -join '|') } }
        Revert = { param($t)
            $b = Get-BackupItem $t.Id; if ($null -eq $b) { return $false }
            $on = @("$($b.value)" -split '\|' | Where-Object { $_ })
            foreach ($o in @(Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable -ErrorAction SilentlyContinue)) { if ($on -contains $o.InstanceName) { Set-CimInstance -InputObject $o -Property @{ Enable = $true } -ErrorAction SilentlyContinue } }
            Clear-BackupItem $t.Id; return $true }
    }
}

# ======================= Ajustes propios de Windows 10 =======================
function Add-Win10Tweaks($f) {
    $w10Ids = @('w10_feeds', 'w10_cortana', 'w10_meetnow', 'w10_fse')
    $win11 = (-not $f.WinBuild -or $f.WinBuild -ge 22000)
    # Hasta la 8.5 la app podía creerse en Windows 10 estando en Windows 11 (ver WinBuild): si se aplicó alguno de estos, se muestra para deshacerlo
    if ($win11 -and -not @($w10Ids | Where-Object { Test-HasBackup $_ }).Count) { return }
    if (-not $win11) {
    if ($f.WinBuild -lt 19041 -and -not (Test-HasBackup 'win_hags')) { [void]$script:Tweaks.RemoveAll([Predicate[object]] { param($x) $x.Id -eq 'win_hags' }) }
    # En Windows 10: quitar de cada ajuste lo que solo existe en Windows 11 y añadir su equivalente de Windows 10
    $ads = $script:Tweaks | Where-Object { $_.Id -eq 'deb_ads' } | Select-Object -First 1
    if ($ads) { $ads.Data = @($ads.Data | Where-Object { $_.Name -ne 'Start_IrisRecommendations' }) }
    $bing = $script:Tweaks | Where-Object { $_.Id -eq 'deb_bing' } | Select-Object -First 1
    if ($bing -and -not (@($bing.Data) | Where-Object { $_.Name -eq 'CortanaConsent' })) {
        $bing.Data = @($bing.Data) + @(RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' 'CortanaConsent' 0)
        $bing.Desc = 'La búsqueda del menú Inicio y de la barra de tareas solo busca en tu PC: más rápida y sin resultados web de Bing.'
    }
    # Ajustes que necesitan una versión mínima de Windows 10
    $minBuild = @{ 'win_gamebarpad' = 18362; 'win_powerthrottle' = 16299; 'deb_storagesense' = 17763; 'net_dosvc' = 16299; 'deb_bing' = 18362; 'win_activehours' = 18362 }
    foreach ($id in @($minBuild.Keys)) {
        if ($f.WinBuild -lt $minBuild[$id] -and -not (Test-HasBackup $id)) { [void]$script:Tweaks.RemoveAll([Predicate[object]] { param($x) $x.Id -eq $id }) }
    }
    }
    New-RegTweak @{ Id = 'w10_feeds'; Category = 'Limpieza'; Group = 'PRIVACIDAD Y ANUNCIOS'; Name = 'Sin «Noticias e intereses» en la barra de tareas'; Impact = 'Medio'; Reboot = $true; OS = '10'; Glyph = '&#xE80A;'
        Desc = 'Quita el widget del tiempo y las noticias de la barra de tareas de Windows 10 y el proceso de Edge que lo mantiene cargado en segundo plano.'
        Why  = 'Detectado: Windows 10' } @(
        (RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds' 'EnableFeeds' 0),
        (RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds' 'ShellFeedsTaskbarViewMode' 2))
    New-RegTweak @{ Id = 'w10_cortana'; Category = 'Limpieza'; Group = 'PRIVACIDAD Y ANUNCIOS'; Name = 'Cortana desactivada'; Impact = 'Bajo'; Reboot = $true; OS = '10'; Glyph = '&#xE72E;'
        Desc = 'Desactiva Cortana (Microsoft ya la ha retirado) y su botón en la barra de tareas. La búsqueda de Windows sigue funcionando igual.'
        Why  = 'Detectado: Windows 10' } @(
        (RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search' 'AllowCortana' 0),
        (RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowCortanaButton' 0))
    New-RegTweak @{ Id = 'w10_meetnow'; Category = 'Limpieza'; Group = 'PRIVACIDAD Y ANUNCIOS'; Name = 'Sin el botón «Reunirse ahora»'; Impact = 'Bajo'; OS = '10'; Glyph = '&#xE714;'
        Desc = 'Quita de la barra de tareas el acceso directo a las reuniones de Skype, que Microsoft ya no usa.'
        Why  = 'Detectado: Windows 10' } @((RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' 'HideSCAMeetNow' 1))
    New-RegTweak @{ Id = 'w10_fse'; Category = 'Windows'; Name = 'Pantalla completa exclusiva clásica en todos los juegos'; Impact = 'Medio'; Tier = 'Opcional'; Reboot = $true; OS = '10'; Glyph = '&#xE740;'
        Desc = 'En Windows 10 las «optimizaciones de pantalla completa» convierten muchos juegos en una ventana sin bordes, lo que puede añadir algo de latencia. Esto fuerza la pantalla completa exclusiva de verdad en todos. Si algún juego da problemas al cambiar de ventana, desactívalo.'
        Why  = 'Ajuste habitual en Windows 10 para juegos competitivos' } @(
        (RegV 'HKCU:\System\GameConfigStore' 'GameDVR_FSEBehaviorMode' 2),
        (RegV 'HKCU:\System\GameConfigStore' 'GameDVR_FSEBehavior' 2),
        (RegV 'HKCU:\System\GameConfigStore' 'GameDVR_HonorUserFSEBehaviorMode' 1),
        (RegV 'HKCU:\System\GameConfigStore' 'GameDVR_DXGIHonorFSEWindowsCompatible' 1))
    if ($win11) {
        foreach ($id in $w10Ids) {
            $tw = $script:Tweaks | Where-Object { $_.Id -eq $id } | Select-Object -First 1
            if (-not $tw) { continue }
            if (Test-HasBackup $id) { $tw.Tier = 'Opcional'; $tw.Why = 'Aplicado por error en una versión anterior (este PC tiene Windows 11): desmárcalo y aplica para deshacerlo' }
            else { [void]$script:Tweaks.Remove($tw) }
        }
    }
}

# ======================= Configuración dentro del juego (CS2, Apex, Rocket League, Rainbow Six) =======================
# Solo se cambian claves que YA existen en el archivo del juego: si una no está, ese ajuste no se ofrece.
function Read-CfgFile($path) {
    $b = [IO.File]::ReadAllBytes($path)
    $enc = if ($b.Length -ge 2 -and $b[0] -eq 0xFF -and $b[1] -eq 0xFE) { [Text.Encoding]::Unicode }
           elseif ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF) { New-Object Text.UTF8Encoding($true) }
           else { New-Object Text.UTF8Encoding($false) }
    $text = [IO.File]::ReadAllText($path)
    return @{ Lines = [Collections.Generic.List[string]]@($text -split "`r?`n"); Enc = $enc; NL = $(if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }) }
}
function Find-CfgLine($lines, $fmt, $section, $key) {
    # Devuelve los índices de las líneas con esa clave (en la sección indicada, si es un .ini)
    $out = @(); $cur = ''
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $l = $lines[$i]
        if ($fmt -eq 'ini') {
            if ($l -match '^\s*\[(.+)\]\s*$') { $cur = $Matches[1]; continue }
            if ((-not $section -or $cur -eq $section) -and $l -match ('^\s*' + [regex]::Escape($key) + '\s*=')) { $out += $i }
        } elseif ($l -match ('^\s*"' + [regex]::Escape($key) + '"\s')) { $out += $i }
    }
    return $out
}
function Get-CfgValue($path, $fmt, $section, $key) {
    $c = Read-CfgFile $path; $idx = @(Find-CfgLine $c.Lines $fmt $section $key); if (-not $idx.Count) { return $null }
    $l = $c.Lines[$idx[0]]
    if ($fmt -eq 'ini') { return ($l -replace '^[^=]*=', '').Trim() }
    if ($l -match '^\s*"[^"]+"\s+"([^"]*)"') { return $Matches[1] }; return $null
}
function Set-CfgValue($path, $fmt, $section, $key, $value) {
    $c = Read-CfgFile $path; $idx = @(Find-CfgLine $c.Lines $fmt $section $key); if (-not $idx.Count) { return }
    foreach ($i in $idx) {
        if ($fmt -eq 'ini') { $c.Lines[$i] = ($c.Lines[$i] -replace '=.*$', "=$value") }
        else { $c.Lines[$i] = [regex]::Replace($c.Lines[$i], '^(\s*"[^"]+"\s+")[^"]*(")', { param($m) $m.Groups[1].Value + $value + $m.Groups[2].Value }) }
    }
    if ((Get-Item $path).IsReadOnly) { throw "$(Split-Path $path -Leaf) está en solo lectura" }
    [IO.File]::WriteAllText($path, ($c.Lines -join $c.NL), $c.Enc)
}
$GameCfgDefs = @{
    cs2  = @{ Fmt = 'kv'; Section = $null; Files = { param($f) $s = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath; if ($s) { @(Get-ChildItem (Join-Path ($s -replace '/', '\') 'userdata\*\730\local\cfg\cs2_video.txt') -ErrorAction SilentlyContinue | ForEach-Object FullName) } }
              Settings = @(
                @{ Key = 'setting.r_low_latency'; Value = '2'; Nvidia = $true; Name = 'NVIDIA Reflex: Activado + Aumento'; Impact = 'Alto'; Desc = 'Sincroniza procesador y gráfica para que cada fotograma llegue antes a la pantalla. Es lo que más baja la latencia en CS2 con una NVIDIA.' },
                @{ Key = 'setting.mat_vsync'; Value = '0'; Name = 'Sincronización vertical desactivada'; Impact = 'Medio'; Desc = 'Con la sincronización vertical activa, cada fotograma espera al monitor y se nota el retraso al apuntar.' }) }
    apex = @{ Fmt = 'kv'; Section = $null; Files = { param($f) @(Get-ChildItem "$env:USERPROFILE\Saved Games\Respawn\Apex\local\videoconfig.txt" -ErrorAction SilentlyContinue | ForEach-Object FullName) }
              Settings = @(@{ Key = 'setting.mat_vsync_mode'; Value = '0'; Name = 'Sincronización vertical desactivada'; Impact = 'Medio'; Desc = 'Quita la espera al monitor en cada fotograma: menos retraso al apuntar.' }) }
    rl   = @{ Fmt = 'ini'; Section = 'SystemSettings'; Files = { param($f) @(Get-ChildItem (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Rocket League\TAGame\Config\TASystemSettings.ini') -ErrorAction SilentlyContinue | ForEach-Object FullName) }
              Settings = @(
                @{ Key = 'OneFrameThreadLag'; Value = 'True'; Name = 'One Frame Thread Lag activado'; Impact = 'Alto'; Desc = 'El motor no prepara fotogramas de más: el coche responde antes al mando o al teclado. Es el ajuste de latencia más importante de Rocket League.' },
                @{ Key = 'UseVsync'; Value = 'False'; Name = 'Sincronización vertical desactivada'; Impact = 'Medio'; Desc = 'Quita la espera al monitor en cada fotograma: menos retraso al controlar el coche.' },
                @{ Key = 'MotionBlur'; Value = 'False'; Name = 'Sin desenfoque de movimiento'; Impact = 'Bajo'; Desc = 'Imagen más nítida en los giros rápidos y algún FPS más.' }) }
    r6   = @{ Fmt = 'ini'; Section = 'DISPLAY'; Files = { param($f) @(Get-ChildItem (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Rainbow Six - Siege\*\GameSettings.ini') -ErrorAction SilentlyContinue | ForEach-Object FullName) }
              Settings = @(@{ Key = 'VSync'; Value = '0'; Name = 'Sincronización vertical desactivada'; Impact = 'Medio'; Desc = 'Quita la espera al monitor en cada fotograma: menos retraso al apuntar.' }) }
}
function Add-GameCfgTweaks($f) {
    foreach ($gid in $GameCfgDefs.Keys) {
        if (-not (@($f.Games) | Where-Object { $_.Id -eq $gid })) { continue }
        $cd = $GameCfgDefs[$gid]; $files = @(& $cd.Files $f | Where-Object { $_ }); if (-not $files.Count) { continue }
        foreach ($s in $cd.Settings) {
            if ($s.Nvidia -and -not $f.IsNvidia) { continue }
            $have = @($files | Where-Object { $null -ne (Get-CfgValue $_ $cd.Fmt $cd.Section $s.Key) })
            if (-not $have.Count) { continue }
            $cur = Get-CfgValue $have[0] $cd.Fmt $cd.Section $s.Key
            Add-Tweak @{ Id = "cfg_$($gid)_$($s.Key -replace '[^A-Za-z0-9]', '')"; Category = $gid; Name = $s.Name; Desc = "$($s.Desc) Se cambia en el archivo de configuración del juego; ciérralo antes de aplicar."; Impact = $s.Impact; Glyph = '&#xE7FC;'
                Why = "Detectado en $(Split-Path $have[0] -Leaf): $($s.Key) = $cur"
                Data = @{ Game = $gid; Files = $have; Fmt = $cd.Fmt; Section = $cd.Section; Key = $s.Key; Value = $s.Value }
                Check = { param($t) foreach ($p in $t.Data.Files) { if (-not (Test-Path $p) -or "$(Get-CfgValue $p $t.Data.Fmt $t.Data.Section $t.Data.Key)" -ne $t.Data.Value) { return $false } }; return $true }
                Apply = { param($t)
                    $names = @($GameDefById[$t.Data.Game].Exes | ForEach-Object { [IO.Path]::GetFileNameWithoutExtension($_) })
                    if (Get-Process -Name $names -ErrorAction SilentlyContinue) { throw "$($GameDefById[$t.Data.Game].Name) está abierto. Ciérralo del todo y vuelve a aplicar." }
                    $i = 0
                    foreach ($p in $t.Data.Files) {
                        # Copia del archivo original (una sola vez por archivo)
                        $dir = Join-Path $DataDir "copias-juegos\$($t.Data.Game)"; New-Item -ItemType Directory -Force $dir | Out-Null
                        $copy = Join-Path $dir ("{0}-{1}" -f ([BitConverter]::ToString([Security.Cryptography.MD5]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($p.ToLower()))) -replace '-', '').Substring(0, 8), (Split-Path $p -Leaf))
                        if (-not (Test-Path $copy)) { Copy-Item $p $copy }
                        Backup-Item "$($t.Id)#$i" @{ absent = $false; value = (Get-CfgValue $p $t.Data.Fmt $t.Data.Section $t.Data.Key) }
                        Set-CfgValue $p $t.Data.Fmt $t.Data.Section $t.Data.Key $t.Data.Value; $i++
                    } }
                Revert = { param($t)
                    $names = @($GameDefById[$t.Data.Game].Exes | ForEach-Object { [IO.Path]::GetFileNameWithoutExtension($_) })
                    if (Get-Process -Name $names -ErrorAction SilentlyContinue) { throw "$($GameDefById[$t.Data.Game].Name) está abierto. Ciérralo del todo y vuelve a intentarlo." }
                    $i = 0; $any = $false
                    foreach ($p in $t.Data.Files) {
                        $b = Get-BackupItem "$($t.Id)#$i"
                        if ($null -ne $b -and (Test-Path $p)) { Set-CfgValue $p $t.Data.Fmt $t.Data.Section $t.Data.Key "$($b.value)"; Clear-BackupItem "$($t.Id)#$i"; $any = $true }
                        $i++
                    }
                    return $any }
            }
        }
    }
}

# ======================= Red: prioridad para los juegos y Wi-Fi estable =======================
$QosNla = 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\QoS'
function Add-NetPlusTweaks($f) {
    # Prioridad (QoS/DSCP) para el tráfico de los juegos detectados
    $exes = @(@($f.Games) | ForEach-Object { $GameDefById["$($_.Id)"].Exes } | Where-Object { $_ } | ForEach-Object { [IO.Path]::GetFileName("$_") } | Select-Object -Unique)
    $names = @(@($f.Games) | ForEach-Object { $GameDefById["$($_.Id)"].Name } | Where-Object { $_ })
    if (($exes.Count -or (Test-HasBackup 'net_qos')) -and (Get-Command New-NetQosPolicy -ErrorAction SilentlyContinue)) {
        Add-Tweak @{ Id = 'net_qos'; Category = 'Red'; Name = 'Prioridad de red para tus juegos (QoS)'; Impact = 'Bajo'; Tier = 'Opcional'; Reboot = $true; Glyph = '&#xE7FC;'; Data = $exes
            Desc = 'Marca el tráfico de tus juegos como urgente (DSCP 46, como las videollamadas) para que el router lo deje pasar primero cuando la red está ocupada. Solo tiene efecto si tu router respeta estas marcas (QoS o WMM, habitual en routers Wi-Fi); si no, no cambia nada.'
            Why  = "Juegos detectados: $($names -join ', ')"
            Check = { param($t)
                if ("$(Get-RegValue $QosNla 'Do not use NLA')" -ne '1') { return $false }
                $have = @(Get-NetQosPolicy -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
                foreach ($e in @($t.Data)) { if ($have -notcontains "MikiTweaks - $e") { return $false } }
                return $true }
            Apply = { param($t)
                $cur = Get-RegValue $QosNla 'Do not use NLA'
                Backup-Item $t.Id @{ absent = ($null -eq $cur); value = $cur }
                Set-RegValue $QosNla 'Do not use NLA' '1' 'String'
                $have = @(Get-NetQosPolicy -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
                foreach ($e in @($t.Data)) { if ($have -notcontains "MikiTweaks - $e") { New-NetQosPolicy -Name "MikiTweaks - $e" -AppPathNameMatchCondition $e -DSCPAction 46 -NetworkProfile All -IPProtocolMatchCondition Both | Out-Null } } }
            Revert = { param($t)
                $b = Get-BackupItem $t.Id; if ($null -eq $b) { return $false }
                @(Get-NetQosPolicy -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'MikiTweaks - *' }) | ForEach-Object { Remove-NetQosPolicy -Name $_.Name -Confirm:$false -ErrorAction SilentlyContinue }
                if ($b.absent) { Remove-RegValue $QosNla 'Do not use NLA' } else { Set-RegValue $QosNla 'Do not use NLA' "$($b.value)" 'String' }
                Clear-BackupItem $t.Id; return $true }
        }
    }

    # Wi-Fi: menos búsquedas de otras redes (causan picos periódicos) y preferencia por 5 GHz
    $wifi = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { "$($_.MediaType) $($_.PhysicalMediaType)" -match '802\.11' } | Sort-Object { $_.Status -ne 'Up' }) | Select-Object -First 1
    if (-not $wifi) { return }
    $onWifi = ($wifi.Status -eq 'Up') -and -not $f.NicUp
    if (-not $onWifi -and -not (Test-HasBackup 'net_wifi')) { return }
    $props = @(Get-NetAdapterAdvancedProperty -Name $wifi.Name -AllProperties -ErrorAction SilentlyContinue)
    $items = @()
    $roam = $props | Where-Object { $_.RegistryKeyword -match '^Roam(ing)?Aggressiveness$' } | Select-Object -First 1
    if ($roam -and @($roam.ValidRegistryValues).Count) {
        $low = @(@($roam.ValidRegistryValues) | ForEach-Object { [int]"$_" } | Sort-Object)[0]
        $items += @{ Kw = $roam.RegistryKeyword; Value = "$low"; Label = 'busca otras redes lo mínimo' }
    }
    $band = $props | Where-Object { $_.RegistryKeyword -match 'PreferredBand|BandPreference|PreferBand' } | Select-Object -First 1
    if ($band -and @($band.ValidDisplayValues).Count) {
        $dv = @($band.ValidDisplayValues); $rv = @($band.ValidRegistryValues)
        for ($i = 0; $i -lt [math]::Min($dv.Count, $rv.Count); $i++) {
            if ("$($dv[$i])" -match '5\s?G' -and "$($dv[$i])" -notmatch '2[\.,]4|6\s?G') { $items += @{ Kw = $band.RegistryKeyword; Value = "$($rv[$i])"; Label = 'prefiere la banda de 5 GHz' }; break }
        }
    }
    if (-not $items.Count) { return }
    Add-Tweak @{ Id = 'net_wifi'; Category = 'Red'; Name = 'Wi-Fi estable para jugar'; Impact = 'Medio'; Glyph = '&#xE701;'; Data = @{ Nic = $wifi.Name; Items = $items }
        Desc = "Evita los picos de ping periódicos de la Wi-Fi: la tarjeta $(($items | ForEach-Object { $_.Label }) -join ' y '). Al aplicarlo, la Wi-Fi se desconecta un par de segundos."
        Why  = "Conectado por Wi-Fi: $($wifi.InterfaceDescription)"
        Check = { param($t)
            foreach ($it in @($t.Data.Items)) {
                $p = Get-NetAdapterAdvancedProperty -Name $t.Data.Nic -RegistryKeyword $it.Kw -AllProperties -ErrorAction SilentlyContinue
                if (-not $p -or "$(@($p.RegistryValue)[0])" -ne "$($it.Value)") { return $false }
            }
            return $true }
        Apply = { param($t)
            $i = 0
            foreach ($it in @($t.Data.Items)) {
                $p = Get-NetAdapterAdvancedProperty -Name $t.Data.Nic -RegistryKeyword $it.Kw -AllProperties -ErrorAction Stop
                Backup-Item "$($t.Id)#$i" @{ value = "$(@($p.RegistryValue)[0])" }
                Set-NetAdapterAdvancedProperty -Name $t.Data.Nic -RegistryKeyword $it.Kw -RegistryValue $it.Value -ErrorAction Stop; $i++
            } }
        Revert = { param($t)
            $i = 0; $any = $false
            foreach ($it in @($t.Data.Items)) {
                $b = Get-BackupItem "$($t.Id)#$i"
                # Si falla, la copia se conserva para poder reintentar (antes se borraba y el valor original se perdía)
                if ($null -ne $b) { try { Set-NetAdapterAdvancedProperty -Name $t.Data.Nic -RegistryKeyword $it.Kw -RegistryValue "$($b.value)" -ErrorAction Stop; Clear-BackupItem "$($t.Id)#$i" } catch { Write-CrashLog $_ "deshacer $($t.Id) ($($it.Kw))" }; $any = $true }
                $i++
            }
            return $any }
    }
}

# ======================= Ajustes avanzados con pruebas (Windows 10 y 11) =======================
# Fuentes: guía PC-Tuning (valleyofdoom), documentación de Microsoft y pruebas publicadas. Solo se proponen si aplican al PC.
function Get-BcdTimers {
    $o = @{}
    try { $out = & bcdedit.exe /enum '{current}' 2>$null } catch { $out = @() }
    foreach ($l in @($out)) { if ("$l" -match '^\s*(useplatformclock|useplatformtick|disabledynamictick|tscsyncpolicy)\s+(\S+)') { $o[$Matches[1]] = $Matches[2] } }
    return $o
}
function Add-AdvancedTweaks($f) {
    # 1) Temporizadores forzados en el arranque (HPET y similares): Windows elige solo el mejor si no se fuerza
    $bcd = Get-BcdTimers
    if ($bcd.Count -or (Test-HasBackup 'adv_bcdtimers')) {
        Add-Tweak @{ Id = 'adv_bcdtimers'; Category = 'Windows'; Name = 'Temporizadores de Windows en automático'; Impact = 'Medio'; Reboot = $true; Glyph = '&#xE916;'
            Desc = 'Algún programa o guía antigua dejó forzado el temporizador de Windows en el arranque (HPET u otros). Forzarlo resta rendimiento y añade latencia en muchos PC; sin forzar, Windows usa el temporizador más rápido de tu procesador. Es volver a lo que trae Windows de fábrica.'
            Why  = $(if ($bcd.Count) { "Detectado en el arranque: $(($bcd.Keys | Sort-Object) -join ', ')" } else { 'Temporizadores devueltos a automático por esta app' })
            Check = { param($t) (Get-BcdTimers).Count -eq 0 }
            Apply = { param($t)
                $cur = Get-BcdTimers
                Backup-Item $t.Id @{ values = $cur }
                foreach ($k in @($cur.Keys)) { & bcdedit.exe /deletevalue '{current}' $k 2>&1 | Out-Null; if ($LASTEXITCODE) { throw "bcdedit no pudo quitar $k" } } }
            Revert = { param($t)
                $b = Get-BackupItem $t.Id; if ($null -eq $b) { return $false }
                foreach ($pp in @($b.values.PSObject.Properties)) {
                    $v = "$($pp.Value)"; $v = if ($pp.Name -eq 'tscsyncpolicy') { $v.ToLower() } elseif ($v -match '^(Yes|S.?|Ja|Oui|1|On|True)$' -and $v -notmatch '^No') { 'yes' } else { 'no' }
                    & bcdedit.exe /set '{current}' $pp.Name $v 2>&1 | Out-Null
                    if ($LASTEXITCODE) { throw "bcdedit no pudo restaurar $($pp.Name) (código $LASTEXITCODE)" }
                }
                Clear-BackupItem $t.Id; return $true }
        }
    }

    # 2) Modo MSI de la gráfica dedicada (interrupciones más rápidas), solo si el dispositivo lo admite y no está activo
    $gpu = @(Get-PnpDevice -Class Display -PresentOnly -ErrorAction SilentlyContinue | Where-Object { "$($_.FriendlyName)" -match 'NVIDIA|Radeon RX|Radeon Pro|Arc\(TM\) A' }) | Select-Object -First 1
    if ($gpu) {
        $mk = "HKLM:\SYSTEM\CurrentControlSet\Enum\$($gpu.InstanceId)\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
        # Las RTX 30+, RX 6000+ y los drivers desde 2025 ya usan MSI aunque el registro no lo diga: Windows numera esas IRQ por encima de 2^31
        $msiLive = $false
        try { $pe = Get-CimInstance Win32_PnPEntity -Filter "PNPDeviceID='$($gpu.InstanceId -replace '\\', '\\')'"; $msiLive = [bool]@(Get-CimAssociatedInstance -InputObject $pe -ResultClassName Win32_IRQResource | Where-Object { [uint64]$_.IRQNumber -ge 2147483648 }).Count } catch {}
        if ((Test-Path $mk) -and ((-not $msiLive -and "$(Get-RegValue $mk 'MSISupported')" -ne '1') -or (Test-HasBackup 'adv_msi'))) {
            New-RegTweak @{ Id = 'adv_msi'; Category = 'Windows'; Name = 'Modo MSI para la gráfica'; Impact = 'Bajo'; Tier = 'Opcional'; Reboot = $true; Glyph = '&#xE950;'
                Desc = 'La gráfica avisa al procesador con interrupciones por mensaje (MSI) en vez de por línea compartida: menos latencia de interrupción y menos tirones raros en algunos equipos. NVIDIA no lo activa en todas sus gráficas y lo desactiva al reinstalar el driver; si eso pasa, la app te lo vuelve a proponer.'
                Why  = "Detectado: $($gpu.FriendlyName) sin modo MSI" } @((RegV $mk 'MSISupported' 1))
        }
    }

    # 3) Fault Tolerant Heap: Windows "parchea" a escondidas los programas que se cierran de golpe, y eso puede frenarlos
    New-RegTweak @{ Id = 'adv_fth'; Category = 'Windows'; Name = 'Sin parches automáticos tras cierres inesperados'; Impact = 'Bajo'; Tier = 'Opcional'; Glyph = '&#xE90F;'
        Desc = 'Si un juego se cierra de golpe varias veces, Windows le aplica en silencio una protección de memoria (Fault Tolerant Heap) que puede hacerlo ir más lento para siempre. Con esto deja de hacerlo; los juegos se ejecutan tal como los hizo su desarrollador.'
        Why  = 'Documentado por Microsoft; activado por defecto' } @((RegV 'HKLM:\SOFTWARE\Microsoft\FTH' 'Enabled' 0))

    # 4) Windows baja el volumen del juego al detectar una llamada (Discord, Teams...)
    New-RegTweak @{ Id = 'adv_ducking'; Category = 'Windows'; Name = 'El juego no baja de volumen en las llamadas'; Impact = 'Bajo'; Glyph = '&#xE767;'
        Desc = 'Por defecto, Windows baja un 80 % el resto de sonidos cuando detecta una llamada, y en muchas partidas con Discord dejas de oír los pasos. Con esto el juego se oye siempre igual.'
        Why  = 'Windows atenúa el audio en las llamadas por defecto' } @((RegV 'HKCU:\Software\Microsoft\Multimedia\Audio' 'UserDuckingPreference' 3))

    # 5) Inicio rápido: al apagar no se reinicia de verdad el núcleo de Windows ni los drivers
    if ((Test-Path "$env:SystemDrive\hiberfil.sys") -or (Test-HasBackup 'adv_faststartup')) {
        New-RegTweak @{ Id = 'adv_faststartup'; Category = 'Windows'; Name = 'Sin inicio rápido (apagar es apagar de verdad)'; Impact = 'Bajo'; Glyph = '&#xE7E8;'
            Desc = 'Con el inicio rápido, apagar el PC guarda el estado de Windows y de los drivers en el disco y lo recupera al encender, así que los fallos y fugas de memoria se arrastran días. Sin él, cada encendido es limpio. El arranque tarda unos segundos más.'
            Why  = 'Inicio rápido activado' } @((RegV 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' 'HiberbootEnabled' 0))
    }

    # 6) Windows Update no instala drivers (evita que cambie el de la gráfica por uno más antiguo)
    if ("$($f.GPU)" -match 'NVIDIA|AMD|Radeon' -or (Test-HasBackup 'adv_wudrivers')) {
        New-RegTweak @{ Id = 'adv_wudrivers'; Category = 'Windows'; Name = 'Windows Update no cambia tus drivers'; Impact = 'Medio'; Tier = 'Opcional'; Glyph = '&#xE895;'
            Desc = 'Windows Update a veces sustituye el driver de la gráfica que instalaste tú por uno más antiguo o genérico, y pierdes rendimiento sin darte cuenta. Con esto deja de instalar drivers; las actualizaciones de seguridad siguen igual. Los drivers los actualizas tú desde la página Actualizaciones o la web del fabricante.'
            Why  = "Gráfica dedicada: $($f.GPU)" } @((RegV 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' 'ExcludeWUDriversInQualityUpdate' 1))
    }

    # 7) Transparencias del escritorio
    New-RegTweak @{ Id = 'adv_transparency'; Category = 'Windows'; Name = 'Sin efectos de transparencia'; Impact = 'Bajo'; Tier = 'Opcional'; Glyph = '&#xE790;'
        Desc = 'La barra de tareas, el menú Inicio y las ventanas dejan de ser translúcidos. Ahorra un poco de procesador y de gráfica en segundo plano; el cambio es sobre todo estético.'
        Why  = 'Transparencias activadas' } @((RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'EnableTransparency' 0))

    # 8) Marca de último acceso en NTFS (solo si está activa: en la mayoría de PC modernos Windows ya la tiene apagada)
    $la = Get-RegValue 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' 'NtfsDisableLastAccessUpdate'
    if (($null -ne $la -and (([int64]$la -band 1) -eq 0)) -or (Test-HasBackup 'adv_lastaccess')) {
        New-RegTweak @{ Id = 'adv_lastaccess'; Category = 'Windows'; Name = 'Sin marca de último acceso en el disco'; Impact = 'Bajo'; Tier = 'Opcional'; Glyph = '&#xEDA2;'
            Desc = 'Windows apunta la fecha de último acceso cada vez que se lee un archivo, lo que añade escrituras al disco al cargar juegos con miles de archivos. Microsoft indica que desactivarlo acelera el acceso a archivos; algún programa de copias de seguridad antiguo podría usar esa fecha.'
            Why  = 'Detectado: marca de último acceso activada' } @((RegV 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' 'NtfsDisableLastAccessUpdate' (-2147483647)))
    }

    # 9) Caché de sombreadores de NVIDIA (perfil global): si se llena, el driver borra sombreadores y vuelven los tirones
    if ($f.IsNvidia -and ('CtNvDrs' -as [type])) {
        Add-Tweak @{ Id = 'adv_nvshadercache'; Category = 'Windows'; Name = 'Caché de sombreadores de NVIDIA a 10 GB'; Impact = 'Medio'; Glyph = '&#xE7F4;'; Data = [uint32]0x00AC8497
            Desc = 'Los juegos guardan en el disco los sombreadores ya compilados. Si la caché se llena, NVIDIA borra los antiguos y el juego vuelve a dar tirones al pasar por zonas en las que ya estuviste. Con 10 GB cabe todo lo que juegas; solo ocupa el espacio que se usa de verdad.'
            Why  = "Detectado: $($f.GPU) · driver $($f.NvDriver)"
            Check = { param($t) Invoke-NvDrs { $v = [CtNvDrs]::Get([CtNvDrs]::Global(), $t.Data); return ($v[0] -eq 0 -and [uint32]$v[2] -ge 10240) } }
            Apply = { param($t)
                Invoke-NvDrs -Save {
                    $p = [CtNvDrs]::Global(); $v = [CtNvDrs]::Get($p, $t.Data)
                    Backup-Item $t.Id @{ absent = -not ($v[0] -eq 0 -and $v[1] -eq 0); value = [uint32]$v[2] }
                    $r = [CtNvDrs]::Set($p, $t.Data, [uint32]10240); if ($r -ne 0) { throw "NVIDIA rechazó el tamaño de la caché (código $r)" } } }
            Revert = { param($t)
                $b = Get-BackupItem $t.Id; if ($null -eq $b) { return $false }
                Invoke-NvDrs -Save { $p = [CtNvDrs]::Global(); if ($b.absent) { [void][CtNvDrs]::Delete($p, $t.Data) } else { [void][CtNvDrs]::Set($p, $t.Data, [uint32]$b.value) } }
                Clear-BackupItem $t.Id; return $true }
        }
    }

    # 10) «Finalizar tarea» al hacer clic derecho en la barra de tareas (Windows 11 23H2 o posterior)
    if ($f.WinBuild -ge 22631) {
        New-RegTweak @{ Id = 'adv_endtask'; OS = '11'; Category = 'Windows'; Name = '«Finalizar tarea» con clic derecho en la barra de tareas'; Impact = 'Bajo'; Glyph = '&#xE711;'
            Desc = 'Si un juego o un programa se queda congelado, lo cierras con clic derecho en su icono de la barra de tareas, sin abrir el Administrador de tareas.'
            Why  = 'Opción de Windows 11 que viene escondida' } @((RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings' 'TaskbarEndTask' 1))
    }

    # 11) Explorador: ver extensiones y no adivinar el tipo de cada carpeta (las de descargas con miles de archivos tardan en abrir)
    New-RegTweak @{ Id = 'adv_explorer'; Category = 'Windows'; Name = 'Explorador más rápido y con extensiones visibles'; Impact = 'Bajo'; Tier = 'Opcional'; Glyph = '&#xEC50;'
        Desc = 'El Explorador deja de analizar cada carpeta para decidir si es de fotos, música o documentos, así que las carpetas grandes abren antes. Además se ven las extensiones (.exe, .zip, .png...), lo que ayuda a no abrir un archivo falso. Las carpetas usan una vista normal; cada una recuerda la vista que le pongas.'
        Why  = 'Windows esconde las extensiones por defecto' } @(
        (RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'HideFileExt' 0),
        (RegV 'HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell' 'FolderType' 'NotSpecified' 'String'))
}

function Build-Catalog($f) {
    $script:Tweaks = New-Object System.Collections.Generic.List[object]

    # ---------- FORTNITE (archivo de configuración del juego) ----------
    if ($f.FnIni -and $f.FnInstalled) {
        $perf = ("$($f.Fn_PreferredFeatureLevel)" -eq 'es31') -and ("$($f.Fn_PreferredRHI)" -ne 'dx11')
        New-IniTweak @{ Id = 'fn_perfmode'; Name = 'Modo de renderizado Rendimiento'; Impact = 'Alto'; Glyph = '&#xE945;'
            Desc = 'DirectX 12 con el nivel gráfico ligero (ES3.1), lo que Fortnite llama "Rendimiento". Es el modo que más FPS da y el que menos carga la CPU en portátiles, a cambio de gráficos más simples.'
            Why  = $(if ($perf) { 'Detectado: ya usas el modo Rendimiento' } else { 'Detectado: DirectX 12 con gráficos completos' }) } @((IniV 'PreferredRHI' 'dx12' 'D3DRHIPreference'), (IniV 'PreferredFeatureLevel' 'es31' 'D3DRHIPreference'))
        ($script:Tweaks | Where-Object Id -eq 'fn_perfmode').Check = { param($t) if (-not (Test-Path $FnIni)) { return $false }; ("$(Get-IniValue 'PreferredFeatureLevel')" -eq 'es31') -and ("$(Get-IniValue 'PreferredRHI')" -ne 'dx11') }
        if ($f.IsNvidia) {
            $rm = @{ '0' = 'desactivado'; '1' = 'activado'; '2' = 'activado + aumento' }["$($f.Fn_LatencyTweak2)"]
            New-IniTweak @{ Id = 'fn_reflex'; Name = 'NVIDIA Reflex: Activado + Aumento'; Impact = 'Alto'; Glyph = '&#xE945;'
                Desc = 'Sincroniza CPU y GPU para que cada fotograma llegue a la pantalla lo antes posible. Es lo que más baja la latencia en una tarjeta NVIDIA.'
                Why  = "Detectado: Reflex $rm" } @((IniV 'LatencyTweak2' '2'))
        }
        New-IniTweak @{ Id = 'fn_fullscreen'; Name = 'Pantalla completa exclusiva'; Impact = 'Medio'; Glyph = '&#xE740;'
            Desc = 'La pantalla completa real tiene menos latencia que ventana o ventana sin bordes.'
            Why  = $(if ($f.Fn_FullscreenMode -eq '0') { 'Detectado: ya en pantalla completa' } else { 'Detectado: modo ventana' }) } @((IniV 'FullscreenMode' '0'), (IniV 'LastConfirmedFullscreenMode' '0'), (IniV 'PreferredFullscreenMode' '0'))
        if ($f.MainHz -gt 0) {
            $cap = (@(60, 75, 120, 144, 165, 170, 180, 240, 280, 360) | Sort-Object { [math]::Abs($_ - $f.MainHz) } | Select-Object -First 1)
            $curCap = "$($f.Fn_FrameRateLimit)" -replace '\.0+$', ''
            New-IniTweak @{ Id = 'fn_fpscap'; Name = "Limitar FPS a $cap"; Impact = 'Bajo'; Tier = 'Opcional'; Glyph = '&#xE7F4;'
                Desc = "Ajusta el tope de FPS a la frecuencia de tu monitor. Con Reflex no hace falta, pero da frametimes más estables y el portátil se calienta menos."
                Why  = "Detectado: tope en $(if ($curCap -eq '0' -or -not $curCap) { 'ilimitado' } else { $curCap }) · monitor a $($f.MainHz) Hz" } @((IniV 'FrameRateLimit' ("{0}.000000" -f $cap)))
        }
    }
    # ---------- AJUSTES POR JUEGO ----------
    $gpuShort = ($f.GPU -replace 'NVIDIA GeForce |AMD Radeon |Laptop GPU', '').Trim()
    foreach ($g in @($f.Games)) {
        $def = $GameDefById[$g.Id]
        $prioId = if ($g.Id -eq 'fortnite') { 'fn_priority' } else { "g_$($g.Id)_priority" }
        New-RegTweak @{ Id = $prioId; Category = $g.Id; Name = 'Prioridad de CPU alta'; Impact = 'Medio'; Glyph = '&#xE9D9;'
            Desc = "Windows le da prioridad alta a $($def.Name) cada vez que se abre, para que Discord, Medal o el navegador no le roben CPU."
            Why  = "Detectado: $(Split-Path $g.Paths[0] -Leaf) · $($f.CPU)" } @($def.Exes | ForEach-Object { RegV "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$_\PerfOptions" 'CpuPriorityClass' 3 })
        if ($f.Hybrid) {
            $gpuId = if ($g.Id -eq 'fortnite') { 'fn_gpu' } else { "g_$($g.Id)_gpu" }
            New-RegTweak @{ Id = $gpuId; Category = $g.Id; Name = "Siempre en la $gpuShort"; Impact = 'Alto'; Glyph = '&#xE7F4;'
                Desc = 'Obliga a Windows a usar la gráfica dedicada y nunca la integrada.'
                Why  = 'Detectado: portátil con gráfica integrada + dedicada' } @($g.Paths | ForEach-Object { RegV 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences' $_ 'GpuPreference=2;' 'String' })
        }
        if ($f.IsNvidia -and ('CtNvDrs' -as [type])) {
            Add-Tweak @{ Id = "g_$($g.Id)_nvcp"; Category = $g.Id; Name = 'Panel de NVIDIA: máximo rendimiento y baja latencia'; Impact = 'Medio'; Glyph = '&#xE7F4;'
                Data = @{ Exes = @($def.Exes); Friendly = $def.Name }
                Desc = "Ajusta el perfil de $($def.Name) en el panel de control de NVIDIA: la gráfica no baja de frecuencia en mitad de la partida y el procesador no prepara fotogramas de más. Solo afecta a este juego."
                Why  = "Detectado: $($f.GPU) · driver $($f.NvDriver)"
                Check = { param($t)
                    Invoke-NvDrs {
                        foreach ($exe in $t.Data.Exes) {
                            $p = [CtNvDrs]::ProfileFor($exe, $t.Data.Friendly, $false); if ($p -eq [IntPtr]::Zero) { return $false }
                            foreach ($s in $NvSettings) { $v = [CtNvDrs]::Get($p, $s.Id); if ($v[0] -ne 0 -or $v[2] -ne $s.Value) { return $false } }
                        }
                        return $true } }
                Apply = { param($t)
                    Invoke-NvDrs -Save {
                        foreach ($exe in $t.Data.Exes) {
                            $p = [CtNvDrs]::ProfileFor($exe, $t.Data.Friendly, $true)
                            foreach ($s in $NvSettings) {
                                $v = [CtNvDrs]::Get($p, $s.Id)
                                # Si el valor ya estaba en el perfil del juego se guarda; si lo heredaba del global, al deshacer se quita
                                Backup-Item "$($t.Id)#$exe#$($s.Id)" @{ absent = -not ($v[0] -eq 0 -and $v[1] -eq 0); value = [uint32]$v[2] }
                                $r = [CtNvDrs]::Set($p, $s.Id, [uint32]$s.Value); if ($r -ne 0) { throw "NVIDIA rechazó el ajuste «$($s.Label)» (código $r)" }
                            }
                        } } }
                Revert = { param($t)
                    if (-not (Test-HasBackup $t.Id)) { return $false }
                    Invoke-NvDrs -Save {
                        foreach ($exe in $t.Data.Exes) {
                            $p = [CtNvDrs]::ProfileFor($exe, $t.Data.Friendly, $false); if ($p -eq [IntPtr]::Zero) { continue }
                            foreach ($s in $NvSettings) {
                                $b = Get-BackupItem "$($t.Id)#$exe#$($s.Id)"; if ($null -eq $b) { continue }
                                if ($b.absent) { [void][CtNvDrs]::Delete($p, $s.Id) } else { [void][CtNvDrs]::Set($p, $s.Id, [uint32]$b.value) }
                                Clear-BackupItem "$($t.Id)#$exe#$($s.Id)"
                            }
                        } }
                    return $true }
            }
        }
        if ($def.Api -eq 'dx11') {
            Add-Tweak @{ Id = "g_$($g.Id)_fso"; Category = $g.Id; Name = 'Sin optimizaciones de pantalla completa'; Impact = 'Bajo'; Tier = 'Opcional'; Glyph = '&#xE740;'
                Desc = 'Fuerza la pantalla completa exclusiva clásica en este juego DirectX 11. En algunos equipos baja un poco la latencia y en otros no cambia nada: pruébalo y quédate con lo que mejor te vaya.'
                Why  = 'Detectado: juego DirectX 11'
                Data = @($g.Paths)
                Check = { param($t) foreach ($p in $t.Data) { if ("$(Get-RegValue $FsoKey $p)" -notmatch 'DISABLEDXMAXIMIZEDWINDOWEDMODE') { return $false } }; return $true }
                Apply = { param($t)
                    $i = 0
                    foreach ($p in $t.Data) {
                        $cur = Get-RegValue $FsoKey $p
                        Backup-Item "$($t.Id)#$i" @{ absent = ($null -eq $cur); value = $cur }
                        $rest = if ($cur) { ("$cur" -replace '^~\s*', '').Trim() } else { '' }
                        Set-RegValue $FsoKey $p ('~ ' + ("$rest DISABLEDXMAXIMIZEDWINDOWEDMODE").Trim()) 'String'; $i++
                    } }
                Revert = { param($t)
                    $i = 0; $any = $false
                    foreach ($p in $t.Data) {
                        $b = Get-BackupItem "$($t.Id)#$i"
                        if ($null -ne $b) { if ($b.absent) { Remove-RegValue $FsoKey $p } else { Set-RegValue $FsoKey $p $b.value 'String' }; Clear-BackupItem "$($t.Id)#$i"; $any = $true }
                        $i++
                    }
                    return $any }
            }
        }
    }

    # ---------- WINDOWS ----------
    Add-Tweak @{ Id = 'win_gamemode'; Category = 'Windows'; Name = 'Modo Juego siempre activo'; Impact = 'Medio'; Glyph = '&#xE7FC;'; Data = $null
        Desc = 'Activa el Modo Juego y añade una tarea que lo reactiva en cada inicio de sesión, para que no se apague solo tras reiniciar.'
        Why  = 'Windows a veces lo desactiva solo tras reiniciar'
        Check = { param($t) ((Get-RegValue $GameBarKey 'AutoGameModeEnabled') -eq 1) -and (Test-TaskExists $GmTask) }
        Apply = { param($t)
            Set-RegValue $GameBarKey 'AutoGameModeEnabled' 1; Set-RegValue $GameBarKey 'AllowAutoGameMode' 1
            $ps = Join-Path $DataDir 'modo-juego.ps1'
            Set-Content -Path $ps -Encoding ASCII -Value @(
                '$k=''HKCU:\Software\Microsoft\GameBar'''
                'if(-not(Test-Path $k)){New-Item $k -Force|Out-Null}'
                'New-ItemProperty $k -Name AutoGameModeEnabled -Value 1 -PropertyType DWord -Force|Out-Null'
                'New-ItemProperty $k -Name AllowAutoGameMode -Value 1 -PropertyType DWord -Force|Out-Null')
            $user = [Security.Principal.WindowsIdentity]::GetCurrent().Name
            $act = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$ps`""
            $trg = New-ScheduledTaskTrigger -AtLogOn -User $user; $trg.Delay = 'PT20S'
            $pri = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited
            $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 2)
            Register-ScheduledTask -TaskName $GmTask -Action $act -Trigger $trg -Principal $pri -Settings $set -Force | Out-Null }
        Revert = { param($t)
            if (Test-TaskExists $GmTask) { Unregister-ScheduledTask -TaskName $GmTask -Confirm:$false; return $true }
            return $false }
    }
    if (($f.TimerTool -and $f.WinBuild -ge 22000) -or (Test-HasBackup 'win_timer')) {
        New-RegTweak @{ Id = 'win_timer'; OS = '11'; Category = 'Windows'; Name = 'Resolución de temporizador global'; Impact = 'Medio'; Reboot = $true; Glyph = '&#xE916;'
            Desc = 'En Windows 11 la herramienta de resolución de temporizador no tiene efecto sin esta opción. Con ella, los frametimes son más estables.'
            Why  = 'Detectado: SetTimerResolution arranca con Windows' } @((RegV 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel' 'GlobalTimerResolutionRequests' 1))
    }
    New-RegTweak @{ Id = 'win_mmcss'; Category = 'Windows'; Name = 'Prioridad multimedia para juegos'; Impact = 'Bajo'; Glyph = '&#xE7FC;'
        Desc = 'Sube la prioridad de programación de los juegos y quita el límite de red del planificador multimedia de Windows.'
        Why  = 'Valores por defecto de Windows pensados para ofimática' } @(
        (RegV 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile' 'NetworkThrottlingIndex' -1),
        (RegV 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games' 'GPU Priority' 8),
        (RegV 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games' 'Priority' 6),
        (RegV 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games' 'Scheduling Category' 'High' 'String'),
        (RegV 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games' 'SFIO Priority' 'High' 'String'))
    if ($f.HVCI -or (Test-HasBackup 'win_hvci')) {
        New-RegTweak @{ Id = 'win_hvci'; Category = 'Windows'; Name = 'Desactivar Integridad de memoria'; Impact = 'Medio'; Tier = 'Opcional'; Reboot = $true; Glyph = '&#xE72E;'
            Desc = 'Suele dar algunos FPS más y algo menos de latencia, a cambio de menos protección frente a drivers maliciosos. Si un anticheat te la pide, vuelve a activarla aquí.'
            Why  = $(if ($f.VBS) { 'Detectado: virtualización de seguridad (VBS) en marcha' } else { 'Detectado: VBS apagado' }) } @((RegV 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' 'Enabled' 0))
    }
    # Desde 24H2, quitar la Integridad de memoria no apaga VBS: la capa de virtualización sigue en marcha y es la que cuesta FPS
    if (($f.VBS -and -not $f.HVCI) -or (Test-HasBackup 'win_vbs')) {
        New-RegTweak @{ Id = 'win_vbs'; Category = 'Windows'; Name = 'Apagar VBS del todo'; Impact = 'Medio'; Tier = 'Opcional'; Reboot = $true; Glyph = '&#xE72E;'
            Desc = 'Ya tienes la Integridad de memoria quitada, pero Windows mantiene en marcha la seguridad basada en virtualización (VBS), que es lo que de verdad cuesta rendimiento: según la CPU, entre un 2 y un 15 % en juegos. Con esto se apaga al reiniciar. Algunos anticheats (FACEIT, Valorant en ciertos PC) pueden pedirla: si te lo piden, deshazlo aquí.'
            Why  = 'Detectado: Integridad de memoria quitada pero VBS sigue en marcha' } @((RegV 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard' 'EnableVirtualizationBasedSecurity' 0))
    }
    New-RegTweak @{ Id = 'win_gamedvr'; Category = 'Windows'; Name = 'Sin grabación en segundo plano de Xbox'; Impact = 'Medio'; Glyph = '&#xE714;'
        Desc = 'Evita que Game DVR grabe en segundo plano. Tu programa de clips (Medal, Outplayed, NVIDIA...) sigue grabando igual.'
        Why  = 'Game DVR consume GPU mientras juegas' } @((RegV 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled' 0), (RegV 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled' 0))
    New-RegTweak @{ Id = 'win_hags'; Category = 'Windows'; Name = 'Programación de GPU acelerada por hardware'; Impact = 'Medio'; Reboot = $true; Glyph = '&#xE7F4;'
        Desc = 'La GPU gestiona su propia memoria de vídeo. Necesaria para que Reflex rinda al máximo.'
        Why  = "Detectado: $($f.GPU)" } @((RegV 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' 'HwSchMode' 2))
    New-RegTweak @{ Id = 'win_mouse'; Category = 'Windows'; Name = 'Sin "Mejorar precisión del puntero"'; Impact = 'Medio'; Glyph = '&#xE962;'
        Desc = 'Quita la aceleración de ratón de Windows para que el movimiento sea siempre 1:1.'
        Why  = 'Afecta a todo el sistema, no solo a un juego' } @((RegV 'HKCU:\Control Panel\Mouse' 'MouseSpeed' '0' 'String'), (RegV 'HKCU:\Control Panel\Mouse' 'MouseThreshold1' '0' 'String'), (RegV 'HKCU:\Control Panel\Mouse' 'MouseThreshold2' '0' 'String'))
    if ($f.Nahimic) {
        Add-Tweak @{ Id = 'win_nahimic'; Category = 'Windows'; Name = 'Desactivar Nahimic (audio MSI)'; Impact = 'Bajo'; Tier = 'Opcional'; Glyph = '&#xE767;'; Data = $null
            Desc = 'Se asocia a menudo con tirones y picos de DPC latency. Pierdes sus efectos de sonido; tus cascos funcionan igual.'
            Why  = 'Detectado: servicio NahimicService instalado'
            Check = { param($t) (Get-Service NahimicService).StartType -eq 'Disabled' }
            Apply = { param($t)
                Backup-Item 'win_nahimic' @{ absent = $false; value = "$((Get-Service NahimicService).StartType)" }
                Stop-Service NahimicService -Force -ErrorAction SilentlyContinue
                Set-Service NahimicService -StartupType Disabled }
            Revert = { param($t)
                $b = Get-BackupItem 'win_nahimic'; if ($null -eq $b) { return $false }
                $st = "$($b.value)"; if ($st -notin @('Automatic', 'Manual', 'Disabled')) { $st = 'Automatic' }
                Set-Service NahimicService -StartupType $st; Start-Service NahimicService -ErrorAction SilentlyContinue
                Clear-BackupItem 'win_nahimic'; return $true }
        }
    }

    # ---------- RED ----------
    if ($f.NicName) {
        $nicTweaks = @(
            @{ Id = 'net_power'; Name = 'Sin ahorro de energía en el Ethernet'; Impact = 'Bajo'; Tier = 'Recomendado'
               Desc = 'Desactiva Ethernet de consumo eficiente, Ethernet ecológico, Power Saving y Gigabit Lite, que pueden provocar microcortes y picos de ping. La conexión se corta 2-3 s al aplicar.'
               Keys = @('*EEE', 'EnableGreenEthernet', 'PowerSavingMode', 'GigaLite', 'AdvancedEEE') },
            @{ Id = 'net_intmod'; Name = 'Sin moderación de interrupciones'; Impact = 'Bajo'; Tier = 'Opcional'
               Desc = 'Los paquetes se procesan al instante en vez de agruparse: algo menos de latencia de red a cambio de un poco más de CPU. La conexión se corta 2-3 s al aplicar.'
               Keys = @('*InterruptModeration') })
        foreach ($nt in $nicTweaks) {
            $present = @($nt.Keys | Where-Object { Get-NetAdapterAdvancedProperty -Name $f.NicName -RegistryKeyword $_ -ErrorAction SilentlyContinue })
            if ($present.Count -eq 0) { continue }
            Add-Tweak @{ Id = $nt.Id; Category = 'Red'; Name = $nt.Name; Desc = $nt.Desc; Impact = $nt.Impact; Tier = $nt.Tier; Glyph = '&#xE839;'
                Why = "Detectado: $($f.NicDesc)"
                Data = @{ Adapter = $f.NicName; Keywords = $present }
                Check = { param($t)
                    foreach ($k in $t.Data.Keywords) {
                        $p = Get-NetAdapterAdvancedProperty -Name $t.Data.Adapter -RegistryKeyword $k
                        foreach ($rv in @($p | ForEach-Object { $_.RegistryValue })) { if ("$rv" -ne '0') { return $false } }
                    }
                    return $true }
                Apply = { param($t)
                    $i = 0
                    foreach ($k in $t.Data.Keywords) {
                        $p = Get-NetAdapterAdvancedProperty -Name $t.Data.Adapter -RegistryKeyword $k
                        Backup-Item "$($t.Id)#$i" @{ absent = $false; value = "$($p.RegistryValue)" }
                        Set-NetAdapterAdvancedProperty -Name $t.Data.Adapter -RegistryKeyword $k -RegistryValue '0' -NoRestart; $i++
                    }
                    Restart-NetAdapter -Name $t.Data.Adapter -Confirm:$false }
                Revert = { param($t)
                    $i = 0; $any = $false
                    foreach ($k in $t.Data.Keywords) {
                        $b = Get-BackupItem "$($t.Id)#$i"
                        if ($null -ne $b) { Set-NetAdapterAdvancedProperty -Name $t.Data.Adapter -RegistryKeyword $k -RegistryValue (("$($b.value)" -split ' ')[0]) -NoRestart; Clear-BackupItem "$($t.Id)#$i"; $any = $true }
                        $i++
                    }
                    if ($any) { Restart-NetAdapter -Name $t.Data.Adapter -Confirm:$false }
                    return $any }
            }
        }
    }

    # ---------- INICIO (Medal y Vanguard nunca aparecen) ----------
    foreach ($name in @($f.StartupNames)) {
        if ($name -match 'Medal|Vanguard|SecurityHealth') { continue }
        $k = $StartupKnown[$name]
        if ($name -like 'MicrosoftEdgeAutoLaunch*') { $k = @('Microsoft Edge (precarga)', $true, 'Edge se precarga al encender aunque no lo uses.') }
        if (-not $k) { $k = @($name, $false, 'Programa que arranca con Windows.') }
        Add-Tweak @{ Id = "startup_$name"; Category = 'Inicio'; Name = "No abrir $($k[0]) al encender"; Desc = $k[2]; Impact = 'Bajo'
            Tier = $(if ($k[1]) { 'Recomendado' } else { 'Opcional' }); Glyph = '&#xE768;'; Data = $name
            Why = 'Detectado en el inicio de Windows'
            Check = { param($t) $b = Get-RegValue $ApprovedRun $t.Data; return (($null -ne $b) -and (($b[0] -band 1) -eq 1)) }
            Apply = { param($t)
                $b = Get-RegValue $ApprovedRun $t.Data
                Backup-Item $t.Id @{ absent = ($null -eq $b); value = 'enabled' }
                $new = [byte[]](@(3, 0, 0, 0) + [BitConverter]::GetBytes([DateTime]::Now.ToFileTime()))
                Set-RegValue $ApprovedRun $t.Data $new 'Binary' }
            Revert = { param($t)
                $b = Get-BackupItem $t.Id; if ($null -eq $b) { return $false }
                if ($b.absent) { Remove-RegValue $ApprovedRun $t.Data } else { Set-RegValue $ApprovedRun $t.Data ([byte[]](2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)) 'Binary' }
                Clear-BackupItem $t.Id; return $true }
        }
    }
    Invoke-Safe 'ajustes de los juegos' { Add-GameCfgTweaks $f }
    Invoke-Safe 'ajustes Debloat' { Add-DebloatTweaks $f }
    Invoke-Safe 'ajustes Extra' { Add-ExtraTweaks $f }
    Invoke-Safe 'ajustes Peripheral' { Add-PeripheralTweaks $f }
    Invoke-Safe 'ajustes Win10' { Add-Win10Tweaks $f }
    Invoke-Safe 'ajustes de red' { Add-NetPlusTweaks $f }
    Invoke-Safe 'ajustes avanzados' { Add-AdvancedTweaks $f }
}

function Test-Tweak($t) {
    $ok = $false; try { $ok = [bool](& $t.Check $t) } catch {}
    $t.Applied = $ok
    $t.HasBackup = if ($t.Id -eq 'win_gamemode') { Test-TaskExists $GmTask } else { Test-HasBackup $t.Id }
}

# ======================= Diagnóstico =======================
function Build-Diagnostics($f) {
    $d = New-Object System.Collections.Generic.List[object]
    function D($lvl, $title, $text) { $d.Add(@{ Level = $lvl; Title = $title; Text = $text }) }
    if ($f.Laptop) {
        if ($f.OnAC) { D 'ok' 'Conectado al cargador' 'Así la CPU y la GPU rinden al 100 %. Juega siempre enchufado.' }
        else { D 'warn' "Estás usando la batería ($($f.BatteryPct) %)" 'Con batería el portátil limita mucho la potencia. Enchúfalo antes de jugar.' }
    }
    if ($f.Hybrid) {
        if ($f.dGPUHz -gt 0) { D 'ok' "Monitor de $($f.dGPUHz) Hz conectado a la gráfica dedicada" 'Es la pantalla con menos latencia: juega en ella. La pantalla del portátil pasa por la gráfica integrada y añade retardo.' }
        else { D 'warn' 'Juegas en la pantalla del portátil' 'La imagen pasa por la gráfica integrada (Optimus) y añade latencia. Si el programa del fabricante (MSI Center, Armoury Crate...) tiene "GPU Switch" / modo solo dedicada, actívalo.' }
    }
    if ($f.RamModules -ge 2) { D 'ok' "RAM en doble canal ($($f.RamModules)x$($f.RamModGB) GB)" "Funciona a $($f.RamSpeed) MT/s." }
    elseif ($f.RamModules -eq 1) { D 'warn' 'RAM en un solo canal' 'Con un solo módulo pierdes bastantes FPS en casi todos los juegos. Añadir un segundo módulo igual es la mejora de hardware más rentable.' }
    if ($f.RamRated -and $f.RamSpeed -and [int]$f.RamSpeed -lt 0.95 * [int]$f.RamRated) {
        if ($f.Laptop) { D 'info' "La RAM va a $($f.RamSpeed) MT/s (los módulos admiten $($f.RamRated))" 'En los portátiles es normal: el procesador o la BIOS fijan la velocidad máxima y no se puede cambiar.' }
        else { D 'warn' "La RAM va más lenta de lo que admite ($($f.RamSpeed) de $($f.RamRated) MT/s)" 'Activa el perfil XMP (Intel) o EXPO (AMD) en la BIOS. Es gratis y da FPS, sobre todo en el 1 % más bajo. Si el PC se vuelve inestable, desactívalo otra vez.' }
    }
    $pct = if ($f.DiskSizeGB) { [math]::Round(100 * $f.DiskFreeGB / $f.DiskSizeGB) } else { 100 }
    if ($pct -lt 12) { D 'warn' "Disco casi lleno ($($f.DiskFreeGB) GB libres)" 'Con menos de un 10-15 % libre Windows y las cachés de sombreado van peor. Libera espacio.' }
    else { D 'ok' "Espacio en disco correcto ($($f.DiskFreeGB) GB libres)" 'Suficiente para cachés de sombreado y actualizaciones.' }
    if ($f.WifiOnly) { D 'warn' 'Estás jugando por Wi-Fi' 'El cable de red da un ping mucho más estable.' }
    elseif ($f.NicUp -and "$($f.NicDesc)" -match 'GbE|Gigabit|2\.5G|1000' -and "$($f.NicSpeed)" -match '^(10|100) Mbps$') { D 'warn' "Tu cable de red va a $($f.NicSpeed) en vez de 1 Gbps" 'Tu tarjeta es Gigabit, pero el enlace con el router se ha negociado a menos velocidad. Casi siempre es el cable (un hilo dañado o un cable antiguo) o el puerto del router: prueba otro cable Cat 5e o Cat 6 y otro puerto. A veces basta con desenchufarlo y volver a enchufarlo. Así tu conexión no pasa de 100 Mbps y el ping sube más cuando la red está ocupada.' }
    elseif ($f.NicUp) { D 'ok' "Conectado por cable ($($f.NicSpeed))" 'La mejor opción para un ping estable.' }
    if ($f.NvDriver) { D 'info' "Driver NVIDIA $($f.NvDriver)" 'Busca actualizaciones de vez en cuando en la NVIDIA App (instalación limpia).' }
    if ($f.PowerPlan) { D 'info' "Plan de energía: $($f.PowerPlan)" 'La app no modifica tus planes: los Modos solo eligen cuál está activo.' }
    $gc = @($f.Games).Count
    if ($gc -eq 0) { D 'warn' 'No se ha encontrado ningún juego competitivo' 'Si tienes alguno en una carpeta poco habitual, ábrelo y vuelve a escanear: la app también detecta los juegos que están en marcha.' }
    else { D 'ok' "$gc juego$(if ($gc -ne 1) { 's' }) competitivo$(if ($gc -ne 1) { 's' }) detectado$(if ($gc -ne 1) { 's' })" ((@($f.Games) | ForEach-Object { $GameDefById[$_.Id].Name }) -join '  ·  ') }
    $run = @(@($f.Games) | Where-Object { $_.Running } | ForEach-Object { $GameDefById[$_.Id].Name })
    if ($run.Count) { D 'info' "Abierto ahora: $($run -join ', ')" 'La prioridad y la gráfica se aplican la próxima vez que lo abras. Los ajustes del archivo de Fortnite necesitan que el juego esté cerrado.' }
    if ($f.FnInstalled -and -not $f.FnIni) { D 'warn' 'No se encontró la configuración de Fortnite' 'Abre Fortnite una vez y vuelve a escanear para ver sus ajustes del juego.' }
    # ---- Arranque seguro, reinicios y antigüedad del driver ----
    $sb = $null; try { $sb = Confirm-SecureBootUEFI -ErrorAction Stop } catch {}
    if ($sb -eq $true) { D 'ok' 'Arranque seguro (Secure Boot) activado' 'Lo exigen VALORANT (Vanguard), FACEIT y otros anticheats en Windows 11.' }
    elseif ($sb -eq $false) { D 'warn' 'Arranque seguro (Secure Boot) desactivado' 'VALORANT y otros anticheats lo exigen en Windows 11. Se activa desde la BIOS/UEFI del PC.' }
    if ((Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') -or (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired')) {
        D 'warn' 'Tienes un reinicio pendiente' 'Windows tiene actualizaciones a medio instalar. Reinicia antes de jugar para que no te pille en mitad de una partida.'
    }
    try {
        $boot = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime; $days = [int]((Get-Date) - $boot).TotalDays
        if ($days -ge 7) { D 'info' "Llevas $days días sin reiniciar" 'Reiniciar de vez en cuando libera memoria y termina las actualizaciones. Ojo: con el inicio rápido de Windows, apagar no cuenta como reiniciar.' }
    } catch {}
    if ($f.GPUDriverDate -and -not $f.IsNvidia) {
        try {
            $dd = [datetime]::ParseExact($f.GPUDriverDate, 'dd/MM/yyyy', $null); $mo = [int](((Get-Date) - $dd).TotalDays / 30)
            if ($mo -ge 6) { D 'warn' "El driver de la gráfica tiene $mo meses" 'Los drivers nuevos suelen traer mejoras para juegos recientes. Mira la página Actualizaciones.' }
        } catch {}
    }
    # ---- Salud del hardware ----
    foreach ($dk in @($f.Disks)) {
        if ($dk.Health -and $dk.Health -ne 'Healthy') { D 'warn' "El disco $($dk.Name) tiene problemas" 'Windows lo marca como no saludable. Haz copia de seguridad de lo importante y mira la página Salud del PC.' }
        elseif ($null -ne $dk.Wear -and [int]$dk.Wear -ge 80) { D 'warn' "El disco $($dk.Name) está muy desgastado ($($dk.Wear) %)" 'Le queda poca vida útil. Plantéate cambiarlo y guarda copia de lo importante.' }
    }
    if ($f.BatteryHealth -and [int]$f.BatteryHealth -lt 70) { D 'warn' "La batería está al $($f.BatteryHealth) % de su capacidad original" 'Dura bastante menos que nueva. Si juegas siempre enchufado, limita la carga al 80 % en el software del portátil.' }
    if ($f.BootSeconds -and [int]$f.BootSeconds -gt 60) { D 'info' "Windows tarda $($f.BootSeconds) s en arrancar" 'Quitar programas de «Inicio de Windows» es lo que más lo acelera.' }
    # ---- Windows 10: soporte y paso a Windows 11 ----
    if ($f.WinBuild -and $f.WinBuild -lt 22000) {
        if ($f.WinBuild -lt 19045) {
            D 'warn' 'Tu Windows 10 no es la última versión (22H2)' "Tienes la compilación $($f.WinBuild). Actualiza a Windows 10 22H2 desde Windows Update: es la única versión que recibe parches de seguridad (ESU) y la que tiene todos los ajustes de esta app."
        }
        $last = $null; try { $last = (Get-HotFix -ErrorAction Stop | Where-Object { $_.InstalledOn } | Sort-Object InstalledOn -Descending | Select-Object -First 1).InstalledOn } catch {}
        $days = if ($last) { [int]((Get-Date) - $last).TotalDays } else { $null }
        if ($null -ne $days -and $days -le 60) {
            D 'info' 'Windows 10 con actualizaciones de seguridad extendidas' "El soporte normal terminó el 14 de octubre de 2025. Este PC recibió su última actualización hace $days días, así que parece inscrito en ESU, que da parches gratis hasta el 12 de octubre de 2027."
        } else {
            D 'warn' 'Windows 10 sin actualizaciones de seguridad' "El soporte terminó el 14 de octubre de 2025 y $(if ($null -ne $days) { "la última actualización instalada es de hace $days días" } else { 'no se ve ninguna actualización reciente' }). Inscríbete gratis en ESU desde Windows Update (parches hasta el 12 de octubre de 2027) o pasa a Windows 11: algunos anticheats y juegos nuevos ya lo exigen."
        }
        $tpm = $null; try { $tpm = Get-Tpm -ErrorAction Stop } catch {}
        $tpmDev = @(Get-PnpDevice -PresentOnly -Class SecurityDevices -ErrorAction SilentlyContinue | Where-Object { "$($_.InstanceId)" -match 'MSFT0101|PNP0C31' -or "$($_.FriendlyName)" -match 'TPM|Trusted Platform|plataforma segura' }).Count -gt 0
        $tpmOk = $tpmDev -or ($tpm -and $tpm.TpmPresent); $sbOk = $false; try { $sbOk = [bool](Confirm-SecureBootUEFI -ErrorAction Stop) } catch {}
        if ($tpmOk -and $f.RamGB -ge 4) {
            D 'info' 'Tu PC tiene lo básico para Windows 11' "TPM detectado$(if ($sbOk) { ' y arranque seguro activo' } else { '; el arranque seguro se activa en la BIOS' }). El procesador también tiene que estar en la lista de Microsoft: compruébalo con la app «Comprobación de estado del PC»."
        } elseif (-not $tpmOk -and $tpm) {
            D 'info' 'No se detecta chip TPM' 'Windows 11 lo necesita. En muchos PC viene desactivado en la BIOS (Intel PTT o AMD fTPM): actívalo ahí antes de dar por hecho que no es compatible.'
        }
    }
    return $d
}

# ======================= Modos (Juego / Trabajo / Ahorro de batería) =======================
if (-not ('CtNative' -as [type])) {
    Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices; using System.Collections.Generic;
public static class CtNative {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
  public struct DISPLAY_DEVICE { public int cb; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string DeviceName; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceString; public int StateFlags; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceID; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceKey; }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
  public struct DEVMODE { [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName; public short dmSpecVersion; public short dmDriverVersion; public short dmSize; public short dmDriverExtra; public int dmFields; public int dmPositionX; public int dmPositionY; public int dmDisplayOrientation; public int dmDisplayFixedOutput; public short dmColor; public short dmDuplex; public short dmYResolution; public short dmTTOption; public short dmCollate; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName; public short dmLogPixels; public int dmBitsPerPel; public int dmPelsWidth; public int dmPelsHeight; public int dmDisplayFlags; public int dmDisplayFrequency; public int dmICMMethod; public int dmICMIntent; public int dmMediaType; public int dmDitherType; public int dmReserved1; public int dmReserved2; public int dmPanningWidth; public int dmPanningHeight; }
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool EnumDisplayDevices(string lpDevice, uint iDevNum, ref DISPLAY_DEVICE dd, uint flags);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettings(string dev, int mode, ref DEVMODE dm);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsEx(string dev, ref DEVMODE dm, IntPtr hwnd, uint flags, IntPtr lParam);
  [DllImport("powrprof.dll")] static extern uint PowerSetActiveOverlayScheme(Guid overlay);
  [DllImport("powrprof.dll")] static extern uint PowerGetEffectiveOverlayScheme(out Guid overlay);
  static DEVMODE NewMode() { DEVMODE m = new DEVMODE(); m.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE)); return m; }
  public static string FindDisplay(string adapterRegex) {
    DISPLAY_DEVICE d = new DISPLAY_DEVICE(); d.cb = Marshal.SizeOf(d);
    for (uint i = 0; EnumDisplayDevices(null, i, ref d, 0); i++) {
      if ((d.StateFlags & 1) != 0 && System.Text.RegularExpressions.Regex.IsMatch(d.DeviceString, adapterRegex)) return d.DeviceName;
      d = new DISPLAY_DEVICE(); d.cb = Marshal.SizeOf(d);
    }
    return null;
  }
  public static int Current(string dev) { DEVMODE m = NewMode(); return EnumDisplaySettings(dev, -1, ref m) ? m.dmDisplayFrequency : 0; }
  public static int[] Rates(string dev) {
    DEVMODE cur = NewMode(); EnumDisplaySettings(dev, -1, ref cur);
    List<int> l = new List<int>(); DEVMODE m = NewMode();
    for (int i = 0; EnumDisplaySettings(dev, i, ref m); i++) {
      if (m.dmPelsWidth == cur.dmPelsWidth && m.dmPelsHeight == cur.dmPelsHeight && m.dmDisplayFrequency > 1 && !l.Contains(m.dmDisplayFrequency)) l.Add(m.dmDisplayFrequency);
      m = NewMode();
    }
    l.Sort(); return l.ToArray();
  }
  public static int SetRate(string dev, int hz) { DEVMODE m = NewMode(); EnumDisplaySettings(dev, -1, ref m); m.dmDisplayFrequency = hz; m.dmFields = 0x400000; return ChangeDisplaySettingsEx(dev, ref m, IntPtr.Zero, 0x01, IntPtr.Zero); }
  public static uint SetOverlay(string guid) { return PowerSetActiveOverlayScheme(new Guid(guid)); }
  public static string[] ActiveDisplays() {
    List<string> r = new List<string>(); DISPLAY_DEVICE d = new DISPLAY_DEVICE(); d.cb = Marshal.SizeOf(d);
    for (uint i = 0; EnumDisplayDevices(null, i, ref d, 0); i++) {
      if ((d.StateFlags & 1) != 0) r.Add(d.DeviceName + "|" + d.DeviceString + "|" + (((d.StateFlags & 4) != 0) ? "1" : "0"));
      d = new DISPLAY_DEVICE(); d.cb = Marshal.SizeOf(d);
    }
    return r.ToArray();
  }
  public static string MonitorName(string dev) { DISPLAY_DEVICE m = new DISPLAY_DEVICE(); m.cb = Marshal.SizeOf(m); return EnumDisplayDevices(dev, 0, ref m, 0) ? m.DeviceString : ""; }
  [DllImport("ntdll.dll")] static extern int NtQueryTimerResolution(out uint min, out uint max, out uint cur);
  public static double TimerResolutionMs() { uint a, b, c; NtQueryTimerResolution(out a, out b, out c); return c / 10000.0; }
}
'@
}

# ======================= Panel de control de NVIDIA (NvAPI DRS, la API oficial del driver) =======================
# Perfiles por juego como los del panel de NVIDIA, sin herramientas externas. IDs de función de nvapi_interface.h.
if (-not ('CtNvDrs' -as [type])) {
    try {
        Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
public static class CtNvDrs {
  [DllImport("nvapi64.dll", EntryPoint = "nvapi_QueryInterface", CallingConvention = CallingConvention.Cdecl)] static extern IntPtr QI(uint id);
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct PROFILE { public uint version; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 2048)] public string profileName; public uint gpuSupport; public uint isPredefined; public uint numOfApps; public uint numOfSettings; }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct APP { public uint version; public uint isPredefined; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 2048)] public string appName; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 2048)] public string userFriendlyName; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 2048)] public string launcher; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 2048)] public string fileInFolder; public uint flags; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 2048)] public string commandLine; }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct SETTING { public uint version; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 2048)] public string settingName; public uint settingId; public int settingType; public int settingLocation; public uint isCurrentPredefined; public uint isPredefinedValid; public uint predefinedValue; [MarshalAs(UnmanagedType.ByValArray, SizeConst = 4096)] public byte[] predefinedRest; public uint currentValue; [MarshalAs(UnmanagedType.ByValArray, SizeConst = 4096)] public byte[] currentRest; }
  [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int D0();
  [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int DOutPtr(out IntPtr s);
  [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int DSess(IntPtr s);
  [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int DFindApp(IntPtr s, ushort[] app, out IntPtr p, ref APP a);
  [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int DFindProf(IntPtr s, ushort[] name, out IntPtr p);
  [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int DCreateProf(IntPtr s, ref PROFILE pi, out IntPtr p);
  [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int DCreateApp(IntPtr s, IntPtr p, ref APP a);
  [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int DGet(IntPtr s, IntPtr p, uint id, ref SETTING st);
  [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int DSet(IntPtr s, IntPtr p, ref SETTING st);
  [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int DDel(IntPtr s, IntPtr p, uint id);
  static T F<T>(uint id) where T : class { IntPtr f = QI(id); if (f == IntPtr.Zero) throw new Exception("NvAPI: función 0x" + id.ToString("X8") + " no disponible en este driver"); return Marshal.GetDelegateForFunctionPointer(f, typeof(T)) as T; }
  static ushort[] U(string s) { ushort[] b = new ushort[2048]; for (int i = 0; i < s.Length && i < 2047; i++) b[i] = s[i]; return b; }
  static uint Ver(Type t, uint v) { return (uint)Marshal.SizeOf(t) | (v << 16); }
  static IntPtr Session = IntPtr.Zero;
  public static int Open() {
    int r = F<D0>(0x0150E828)(); if (r != 0) return r;                       // NvAPI_Initialize
    IntPtr s; r = F<DOutPtr>(0x0694D52E)(out s); if (r != 0) return r;       // DRS_CreateSession
    Session = s; return F<DSess>(0x375DBD6B)(Session);                       // DRS_LoadSettings
  }
  public static int Save() { return F<DSess>(0xFCBC7E14)(Session); }        // DRS_SaveSettings
  public static void Close() { if (Session != IntPtr.Zero) { F<DSess>(0xDAD9CFF8)(Session); Session = IntPtr.Zero; } }
  // Perfil del driver para ese .exe. Si no existe y create=true, crea «Miki Tweaks - nombre» y le añade el .exe
  public static IntPtr ProfileFor(string exe, string friendly, bool create) {
    APP a = new APP(); a.version = Ver(typeof(APP), 4); IntPtr p;          // NVDRS_APPLICATION_V4
    if (F<DFindApp>(0xEEE566B2)(Session, U(exe), out p, ref a) == 0) return p;
    if (!create) return IntPtr.Zero;
    string name = "Miki Tweaks - " + friendly;
    if (F<DFindProf>(0x7E4A9A0B)(Session, U(name), out p) != 0) {
      PROFILE pi = new PROFILE(); pi.version = Ver(typeof(PROFILE), 1); pi.profileName = name;
      int r1 = F<DCreateProf>(0xCC176068)(Session, ref pi, out p); if (r1 != 0) throw new Exception("NvAPI CreateProfile " + r1);
    }
    APP n = new APP(); n.version = Ver(typeof(APP), 4); n.appName = exe; n.userFriendlyName = friendly;
    int r2 = F<DCreateApp>(0x4347A9DE)(Session, p, ref n); if (r2 != 0) throw new Exception("NvAPI CreateApplication " + r2);
    return p;
  }
  // Devuelve {estado, ubicación (0 = en este perfil), valor}
  public static long[] Get(IntPtr p, uint id) {
    SETTING st = new SETTING(); st.version = Ver(typeof(SETTING), 1); st.predefinedRest = new byte[4096]; st.currentRest = new byte[4096];
    int r = F<DGet>(0x73BF8338)(Session, p, id, ref st);
    return new long[] { r, st.settingLocation, st.currentValue };
  }
  public static int Set(IntPtr p, uint id, uint v) {
    SETTING st = new SETTING(); st.version = Ver(typeof(SETTING), 1); st.settingId = id; st.settingType = 0; st.currentValue = v; st.settingName = ""; st.predefinedRest = new byte[4096]; st.currentRest = new byte[4096];
    return F<DSet>(0x577DD202)(Session, p, ref st);
  }
  public static int Delete(IntPtr p, uint id) { return F<DDel>(0xE4A26362)(Session, p, id); }   // vuelve al valor del perfil global
  [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int DGlobal(IntPtr s, out IntPtr p);
  // Perfil global (la pestaña «Configuración global» del panel de NVIDIA)
  public static IntPtr Global() { IntPtr p; int r = F<DGlobal>(0x617BFF9F)(Session, out p); if (r != 0) throw new Exception("NvAPI GetCurrentGlobalProfile " + r); return p; }
}
'@
    } catch {}
}
$NvSettings = @(
    @{ Id = [uint32]0x1057EB71; Value = 1; Label = 'gestión de energía al máximo rendimiento' },
    @{ Id = [uint32]0x007BA09E; Value = 1; Label = 'modo de baja latencia activado' })
function Invoke-NvDrs([scriptblock]$code, [switch]$Save) {
    $r = [CtNvDrs]::Open(); if ($r -ne 0) { [CtNvDrs]::Close(); throw "el driver de NVIDIA no respondió (código $r)" }
    try { $out = & $code; if ($Save) { $s = [CtNvDrs]::Save(); if ($s -ne 0) { throw "NVIDIA no guardó el perfil (código $s)" } }; return $out } finally { [CtNvDrs]::Close() }
}

$ModeFile     = Join-Path $DataDir 'modo.json'
$AutoTask     = 'MikiTweaks - Modo automatico'
$BalancedPlan = '381b4222-f694-41f0-9685-ff5bb260df2e'
$OverlayGuids = @{ balanced = '00000000-0000-0000-0000-000000000000'; efficiency = '961cc777-2547-4f9d-8174-7d86181b8a7a' }
$ModeOrder    = @('juego', 'trabajo', 'bateria')
$ModeDefs = @{
    juego   = @{ Name = 'Modo Juego'; Short = 'Juego'; Glyph = '&#xE7FC;'; Color = '{DynamicResource AccentBrush}'; Soft = '{DynamicResource AccentSoft}'; Fg = '{DynamicResource AccentBrush}'
                 Desc = 'Máximo rendimiento y mínima latencia para tus partidas.'
                 Items = @('Plan de energía: Alto rendimiento', 'Pantalla del portátil a su frecuencia máxima', 'Indexación de búsqueda y SysMain en pausa', 'Apps en segundo plano bloqueadas', 'Descargas de Windows Update y OneDrive en pausa')
                 Plan = 'game'; Overlay = $null; Hz = 'max'; Search = $false; SysMain = $false; BgApps = $false }
    trabajo = @{ Name = 'Modo Trabajo'; Short = 'Trabajo'; Glyph = '&#xE821;'; Color = '#3B82F6'; Soft = '#161616'; Fg = '#9A9A9A'
                 Desc = 'Windows ágil y completo: todo lo útil del día a día funcionando.'
                 Items = @('Plan de energía: Equilibrado', 'Pantalla del portátil a su frecuencia máxima', 'Búsqueda de Windows y SysMain activos', 'Apps en segundo plano permitidas (notificaciones y sincronización)')
                 Plan = 'balanced'; Overlay = 'balanced'; Hz = 'max'; Search = $true; SysMain = $true; BgApps = $true }
    bateria = @{ Name = 'Ahorro de batería'; Short = 'Batería'; Glyph = '&#xE859;'; Color = '#10B981'; Soft = '#161616'; Fg = '#9A9A9A'
                 Desc = 'Más horas lejos del enchufe, con menos consumo y menos calor.'
                 Items = @('Plan de energía: Equilibrado con máxima eficiencia', 'Pantalla del portátil a 60 Hz', 'Indexación de búsqueda y SysMain en pausa', 'Apps en segundo plano bloqueadas')
                 Plan = 'balanced'; Overlay = 'efficiency'; Hz = 'min'; Search = $false; SysMain = $false; BgApps = $false }
    creacion = @{ Name = 'Modo Creación'; Short = 'Creación'; Glyph = '&#xE714;'; Color = '#E0B954'; Soft = '#161616'; Fg = '#9A9A9A'
                 Desc = 'Toda la potencia para editar, renderizar o hacer streaming, sin cerrar ninguno de tus programas.'
                 Items = @(); Plan = 'game'; Overlay = $null; Hz = 'max'; Search = $true; SysMain = $true; BgApps = $true }
    silencio = @{ Name = 'Modo Silencio'; Short = 'Silencio'; Glyph = '&#xE708;'; Color = '#7FA6E0'; Soft = '#161616'; Fg = '#9A9A9A'
                 Desc = 'Menos ruido y temperatura: el procesador no apura al máximo. Ideal para trabajar, ver series o dejar el PC descargando.'
                 Items = @('Plan de energía: Equilibrado con máxima eficiencia', 'Búsqueda de Windows y SysMain activos', 'Apps en segundo plano permitidas')
                 Plan = 'balanced'; Overlay = 'efficiency'; Hz = 'max'; Search = $true; SysMain = $true; BgApps = $true }
}

# ======================= Perfil de uso (asistente inicial) =======================
# type: portatil | sobremesa · uses: competitivo, casual, trabajo, creacion, basico · priority: rendimiento | equilibrio | silencio · battery: enchufado | bateria
$UseLabels = [ordered]@{ competitivo = 'jugar en competitivo'; casual = 'jugar por diversión'; trabajo = 'trabajar o estudiar'; creacion = 'crear contenido'; basico = 'navegar y ver series' }
function Get-UseProfile {
    $p = Get-Setting 'perfil' $null
    if (-not $p -or -not "$($p.type)") { return $null }
    return @{ Type = "$($p.type)"; Uses = @(@($p.uses) | Where-Object { $_ } | ForEach-Object { "$_" }); Priority = "$($p.priority)"; Battery = "$($p.battery)" }
}
function Test-Gamer($p) { return (-not $p) -or [bool](@($p.Uses) | Where-Object { $_ -in @('competitivo', 'casual') }) }
function Get-ProfileText($p) {
    if (-not $p) { return 'Sin perfil' }
    $u = @($p.Uses | ForEach-Object { $UseLabels[$_] } | Where-Object { $_ })
    $u = if ($u.Count -gt 1) { ($u[0..($u.Count - 2)] -join ', ') + ' y ' + $u[-1] } elseif ($u.Count) { $u[0] } else { 'uso general' }
    if ($script:Lang -eq 'en') { $ue = @($p.Uses | ForEach-Object { Tr $UseLabels[$_] } | Where-Object { $_ }); $ue = if ($ue.Count -gt 1) { ($ue[0..($ue.Count - 2)] -join ', ') + ' and ' + $ue[-1] } elseif ($ue.Count) { $ue[0] } else { 'general use' }; return "$(if ($p.Type -eq 'portatil') { 'Laptop' } else { 'Desktop' }) for $ue" }
    return "$(if ($p.Type -eq 'portatil') { 'Portátil' } else { 'Sobremesa' }) para $u"
}
function Update-ModesForProfile {
    # Decide qué modos existen y ajusta sus textos al tipo de equipo y al uso
    $p = Get-UseProfile
    $lap = if ($p) { $p.Type -eq 'portatil' } else { $true }
    $hz = if ($lap) { 'Pantalla del portátil a su frecuencia máxima' } else { $null }
    $t = $ModeDefs.trabajo
    if (-not $p -or @($p.Uses) -contains 'trabajo') { $t.Name = 'Modo Trabajo'; $t.Short = 'Trabajo'; $t.Glyph = '&#xE821;'; $t.Desc = 'Windows ágil y completo: todo lo útil del día a día funcionando.' }
    else { $t.Name = 'Modo Diario'; $t.Short = 'Diario'; $t.Glyph = '&#xE80F;'; $t.Desc = 'Para navegar, ver series y el día a día: todo funcionando, sin gastar de más.' }
    $fast = $p -and $p.Type -eq 'sobremesa' -and $p.Priority -eq 'rendimiento'
    $t.Plan = $(if ($fast) { 'game' } else { 'balanced' }); $t.Overlay = $(if ($fast) { $null } else { 'balanced' })
    $t.Items = @(@($(if ($fast) { 'Plan de energía: Alto rendimiento' } else { 'Plan de energía: Equilibrado' }), $hz, 'Búsqueda de Windows y SysMain activos', 'Apps en segundo plano permitidas (notificaciones y sincronización)') | Where-Object { $_ })
    $ModeDefs.juego.Items = @(@('Plan de energía: Alto rendimiento', $hz, 'Indexación de búsqueda y SysMain en pausa', 'Apps en segundo plano bloqueadas', 'Cierra los programas que elijas') | Where-Object { $_ })
    $ModeDefs.creacion.Items = @(@('Plan de energía: Alto rendimiento', $hz, 'Búsqueda de Windows y SysMain activos (para tus archivos y proyectos)', 'No se cierra ningún programa: OBS, editores y grabación siguen igual') | Where-Object { $_ })
    $order = @()
    if (Test-Gamer $p) { $order += 'juego' }
    if ($p -and @($p.Uses) -contains 'creacion') { $order += 'creacion' }
    $order += 'trabajo'
    $order += $(if ($lap) { 'bateria' } else { 'silencio' })
    $script:ModeOrder = $order
}
Update-ModesForProfile

function Get-ModeState {
    $s = @{ current = ''; lastAC = 'juego'; autoSwitched = $false; gamePlan = '' }
    if (Test-Path $ModeFile) { try { $o = Get-Content $ModeFile -Raw -Encoding UTF8 | ConvertFrom-Json; foreach ($p in $o.PSObject.Properties) { $s[$p.Name] = $p.Value } } catch {} }
    return $s
}
function Save-ModeState($s) { ($s | ConvertTo-Json) | Set-Content -Path $ModeFile -Encoding UTF8 }
function Write-ModeLog($msg) {
    if (Get-Command Log -ErrorAction SilentlyContinue) { Log $msg }
    else { try { Add-Content -Path $LogFile -Value ("[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $msg) -Encoding UTF8 } catch {} }
}
function Get-PlanName($guid) { $l = (powercfg /list) -join "`n"; if ($l -match "$guid\s+\(([^)]+)\)") { return $Matches[1] }; return $guid }
function Test-PlanExists($guid) { return ($guid -and (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes\$guid")) }
function Get-GamePlan([switch]$Create) {
    # Ojo: en portátiles con suspensión moderna, Windows oculta de «powercfg /list» los planes que no están activos.
    # Por eso se comprueba en el registro y no en esa lista.
    $s = Get-ModeState
    if (Test-PlanExists $s.gamePlan) { return $s.gamePlan }
    $g = $null
    $l = (powercfg /list) -join "`n"
    if ($l -match '([0-9a-f\-]{36})\s+\((Alto rendimiento|High performance|Rendimiento máximo|Máximo rendimiento|Ultimate Performance)\)') { $g = $Matches[1] }
    if (-not $g) {
        # Planes ocultos con nombre propio (creados por el usuario) que sean de alto rendimiento
        foreach ($k in @(Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes' -ErrorAction SilentlyContinue)) {
            $n = "$((Get-ItemProperty $k.PSPath -ErrorAction SilentlyContinue).FriendlyName)"
            if ($n -match '^(Alto rendimiento|High performance)$') { $g = $k.PSChildName; break }
        }
    }
    if (-not $g -and $Create) {
        # Último recurso en un PC sin plan de alto rendimiento: se crea UNA vez el «Máximo rendimiento» de Windows y se recuerda
        $o = (powercfg /duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61) -join ' '
        if ($o -match '([0-9a-f\-]{36})') { $g = $Matches[1] }
    }
    if ($g) { $s.gamePlan = $g; Save-ModeState $s }
    return $g
}
# El plan de destino recibe los tiempos de pantalla y suspensión del plan actual: «Máximo rendimiento» trae 10 min de pantalla
# y, con espera moderna, apagar la pantalla suspende el PC
function Copy-PlanTimeouts($to) {
    foreach ($s in @('SUB_VIDEO VIDEOIDLE', 'SUB_SLEEP STANDBYIDLE')) {
        $sub, $set = $s -split ' '
        # Las dos últimas cifras 0x de la consulta son los valores actuales con corriente y con batería (sin depender del idioma)
        $v = @([regex]::Matches(((powercfg /query SCHEME_CURRENT $sub $set) -join "`n"), '0x([0-9a-f]{8})') | ForEach-Object { [Convert]::ToUInt32($_.Groups[1].Value, 16) })
        if ($v.Count -lt 2) { continue }
        powercfg /setacvalueindex $to $sub $set $v[-2] | Out-Null
        powercfg /setdcvalueindex $to $sub $set $v[-1] | Out-Null
    }
}
function Get-InternalDisplay { try { return [CtNative]::FindDisplay('Intel|AMD Radeon\(TM\)|Radeon Graphics') } catch { return $null } }
function Test-OnAC { $b = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue | Select-Object -First 1; return (-not $b) -or ($b.BatteryStatus -ne 1) }

# Programas que se pueden cerrar al activar el Modo Juego (el usuario elige cuáles en Modos).
# Nunca aparecen: Steam, Epic, Discord, Battle.net, Medal, Vanguard ni el software del ratón/teclado.
$CloseApps = [ordered]@{
    'chrome' = 'Google Chrome'; 'msedge' = 'Microsoft Edge'; 'firefox' = 'Firefox'; 'opera' = 'Opera / Opera GX'; 'brave' = 'Brave'
    'OneDrive' = 'OneDrive'; 'Dropbox' = 'Dropbox'; 'GoogleDriveFS' = 'Google Drive'; 'ms-teams' = 'Microsoft Teams'; 'Teams' = 'Teams (clásico)'
    'Spotify' = 'Spotify'; 'Overwolf' = 'Overwolf'; 'wallpaper64' = 'Wallpaper Engine'; 'Creative Cloud' = 'Adobe Creative Cloud'
    'PhoneExperienceHost' = 'Enlace Móvil'; 'Zoom' = 'Zoom'
}
function Close-GameNuisances {
    $sel = @(Get-Setting 'closeOnGame' @()) | Where-Object { $CloseApps.Contains("$_") }
    if (-not $sel.Count) { return }
    $closed = @()
    foreach ($n in $sel) {
        $ps = @(Get-Process -Name $n -ErrorAction SilentlyContinue); if (-not $ps.Count) { continue }
        # Primero se pide cerrar la ventana (los navegadores guardan las pestañas); lo que siga abierto se termina
        foreach ($p in $ps) { try { if ($p.MainWindowHandle -ne [IntPtr]::Zero) { [void]$p.CloseMainWindow() } } catch {} }
        Start-Sleep -Milliseconds 1500
        Get-Process -Name $n -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        $closed += $CloseApps[$n]
    }
    if ($closed.Count) { Write-ModeLog "✓ Cerrados para jugar: $($closed -join ', ')" }
}

# ---------- Descargas en pausa mientras juegas ----------
# Solo se paran servicios que estaban en marcha (su tipo de inicio no cambia) y vuelven a arrancar al salir del Modo Juego
$DlServices = @('wuauserv', 'UsoSvc', 'DoSvc', 'BITS')
function Suspend-Downloads {
    $st = Get-ModeState; $paused = @(@($st.dlPaused) | Where-Object { $_ })
    if (@(Get-Service TrustedInstaller -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Running' }).Count) {
        Write-ModeLog '· Windows está instalando una actualización: no se pausan las descargas para no interrumpirla'; return
    }
    foreach ($n in $DlServices) {
        try { $sv = Get-Service $n -ErrorAction Stop; if ($sv.Status -eq 'Running') { Stop-Service $n -Force -ErrorAction Stop; if ($paused -notcontains $n) { $paused += $n } } } catch {}
    }
    $odPath = $st.odPath
    $od = @(Get-Process OneDrive -ErrorAction SilentlyContinue | Where-Object { $_.Path }) | Select-Object -First 1
    if ($od) {
        $odPath = $od.Path
        # Primero se le pide que se cierre; si sigue abierto, se termina (OneDrive retoma la sincronización al volver a abrirse)
        try { & taskkill.exe /im OneDrive.exe 2>&1 | Out-Null } catch {}
        Start-Sleep -Seconds 3
        Get-Process OneDrive -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    }
    $st.dlPaused = @($paused); $st.odPath = $odPath; Save-ModeState $st
    $what = @(); if ($paused.Count) { $what += 'Windows Update' }; if ($od) { $what += 'OneDrive' }
    if ($what.Count) { Write-ModeLog "✓ Descargas en pausa mientras juegas: $($what -join ' y ')" } else { Write-ModeLog '✓ Descargas: no había ninguna en marcha' }
}
function Test-GameRunning {
    $names = @($GameDefs | ForEach-Object { $_.Exes } | ForEach-Object { [IO.Path]::GetFileNameWithoutExtension($_) })
    return [bool]@(Get-Process -Name $names -ErrorAction SilentlyContinue).Count
}
function Resume-Downloads {
    $st = Get-ModeState
    $paused = @(@($st.dlPaused) | Where-Object { $_ })
    if (-not $paused.Count -and -not $st.odPath) { return }
    foreach ($n in $paused) { try { $sv = Get-Service $n -ErrorAction Stop; if ("$($sv.StartType)" -ne 'Disabled' -and $sv.Status -ne 'Running') { Start-Service $n -ErrorAction Stop } } catch { Write-ModeLog "· No pude reanudar el servicio $n; Windows lo volverá a arrancar cuando lo necesite" } }
    # OneDrive se vuelve a abrir a través del Explorador para que no se ejecute como administrador
    if ($st.odPath -and (Test-Path $st.odPath) -and -not (Get-Process OneDrive -ErrorAction SilentlyContinue)) { try { Start-Process explorer.exe -ArgumentList "`"$($st.odPath)`"" } catch {} }
    $st.dlPaused = @(); $st.odPath = $null; Save-ModeState $st
    Write-ModeLog '✓ Descargas reanudadas'
}

function Invoke-Mode($id) {
    $m = $ModeDefs[$id]
    Write-ModeLog "Activando $($m.Name)..."
    # Plan de energía: se elige cuál está activo y solo se le copian tus tiempos de pantalla y suspensión
    $guid = if ($m.Plan -eq 'game') { Get-GamePlan -Create } else { $BalancedPlan }
    if ($guid) { try { Copy-PlanTimeouts $guid } catch {}; powercfg /setactive $guid | Out-Null; Write-ModeLog "✓ Plan de energía: $(Get-PlanName $guid)" }
    else { Write-ModeLog '· No encontré tu plan de alto rendimiento; el plan se deja como está' }
    if ($m.Overlay) {
        try { [void][CtNative]::SetOverlay($OverlayGuids[$m.Overlay]); Write-ModeLog "✓ Perfil de energía: $(if ($m.Overlay -eq 'efficiency') { 'máxima eficiencia' } else { 'equilibrado' })" }
        catch { Write-ModeLog '· El perfil de energía no se pudo cambiar en este equipo' }
    }
    # Frecuencia de la pantalla del portátil
    $dev = Get-InternalDisplay
    if ($dev) {
        $rates = @([CtNative]::Rates($dev))
        if ($rates.Count) {
            $target = if ($m.Hz -eq 'max') { ($rates | Measure-Object -Maximum).Maximum } elseif ($rates -contains 60) { 60 } else { ($rates | Measure-Object -Minimum).Minimum }
            $cur = [CtNative]::Current($dev)
            if ($cur -ne $target) {
                $r = [CtNative]::SetRate($dev, [int]$target)
                if ($r -eq 0) { Write-ModeLog "✓ Pantalla del portátil: $cur Hz → $target Hz" } else { Write-ModeLog "· La pantalla no aceptó $target Hz (código $r)" }
            } else { Write-ModeLog "✓ Pantalla del portátil: ya a $cur Hz" }
        }
    }
    # Servicios: solo se paran o se arrancan; su tipo de inicio no cambia
    foreach ($sv in @(@{ N = 'WSearch'; On = $m.Search; L = 'Indexación de búsqueda' }, @{ N = 'SysMain'; On = $m.SysMain; L = 'SysMain' })) {
        try {
            $s = Get-Service $sv.N -ErrorAction Stop
            if ($sv.On) { if ($s.StartType -ne 'Disabled' -and $s.Status -ne 'Running') { Start-Service $sv.N -ErrorAction Stop }; Write-ModeLog "✓ $($sv.L): activa" }
            else { if ($s.Status -eq 'Running') { Stop-Service $sv.N -Force -ErrorAction Stop }; Write-ModeLog "✓ $($sv.L): en pausa" }
        } catch { Write-ModeLog "· $($sv.L): no se pudo cambiar ($($_.Exception.Message))" }
    }
    # Apps en segundo plano
    Set-RegValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications' 'GlobalUserDisabled' $(if ($m.BgApps) { 0 } else { 1 })
    Write-ModeLog "✓ Apps en segundo plano: $(if ($m.BgApps) { 'permitidas' } else { 'bloqueadas' })"
    try { if ($id -eq 'juego') { if ((Get-Setting 'pauseDownloads' $true) -and (Test-GameRunning)) { Suspend-Downloads } elseif (Get-Setting 'pauseDownloads' $true) { Write-ModeLog '· Descargas: se pausarán solo mientras tengas un juego abierto' } } else { Resume-Downloads } } catch { Write-ModeLog "· Descargas: $($_.Exception.Message)" }
    if ($id -eq 'juego') { try { Close-GameNuisances } catch { Write-ModeLog "· No se pudieron cerrar algunos programas: $($_.Exception.Message)" } }
    $st = Get-ModeState; $st.current = $id; Save-ModeState $st
    Write-ModeLog "$($m.Name) activado"
}

function Test-AutoMode { Test-TaskExists $AutoTask }
function Set-AutoMode($on) {
    if (-not $on) { if (Test-AutoMode) { Unregister-ScheduledTask -TaskName $AutoTask -Confirm:$false }; return }
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $script = if (Test-Path $AppPath) { $AppPath } else { $PSCommandPath }
    $q = "&lt;QueryList&gt;&lt;Query Id=`"0`" Path=`"System`"&gt;&lt;Select Path=`"System`"&gt;*[System[Provider[@Name='Microsoft-Windows-Kernel-Power'] and EventID=105]]&lt;/Select&gt;&lt;/Query&gt;&lt;/QueryList&gt;"
    $xml = @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.2" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo><Description>Miki Tweaks: Ahorro de batería al desenchufar, vuelve al modo anterior al enchufar y mantiene el modo tras reiniciar.</Description></RegistrationInfo>
  <Triggers>
    <EventTrigger><Enabled>true</Enabled><Subscription>$q</Subscription></EventTrigger>
    <LogonTrigger><Enabled>true</Enabled><UserId>$sid</UserId><Delay>PT30S</Delay></LogonTrigger>
  </Triggers>
  <Principals><Principal id="Author"><UserId>$sid</UserId><LogonType>InteractiveToken</LogonType><RunLevel>HighestAvailable</RunLevel></Principal></Principals>
  <Settings>
    <MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <ExecutionTimeLimit>PT2M</ExecutionTimeLimit>
    <Enabled>true</Enabled>
  </Settings>
  <Actions Context="Author"><Exec><Command>powershell.exe</Command><Arguments>-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "$script" -Auto</Arguments></Exec></Actions>
</Task>
"@
    Register-ScheduledTask -TaskName $AutoTask -Xml $xml -Force | Out-Null
}

# Ejecución sin ventana (tarea automática o acceso directo con -Mode)
if ($Auto) {
    Start-Sleep -Seconds 3
    $st = Get-ModeState
    if (-not $st.current) { exit }
    if (-not (Test-OnAC)) {
        if ($st.current -ne 'bateria') { $st.lastAC = $st.current; $st.autoSwitched = $true; Save-ModeState $st }
        Invoke-Mode 'bateria'
    } else {
        if ($st.current -eq 'bateria' -and $st.autoSwitched) {
            $back = if ($st.lastAC) { $st.lastAC } else { 'juego' }
            $st.autoSwitched = $false; Save-ModeState $st; Invoke-Mode $back
        } else { Invoke-Mode $st.current }
    }
    exit
}
# ======================= Actualizaciones de la propia app =======================
function Get-UpdateUrl { return $UpdateUrlDefault }   # siempre el canal oficial (antes se podía cambiar en Ajustes)
# Se ejecuta en segundo plano: descarga y valida el version.json del canal
$UpdateCheckWork = {
    param($url, $current)
    $r = @{}
    try {
        if ($url -notmatch '^https://') { $r.Error = 'la dirección del canal tiene que empezar por https://'; return $r }
        $ProgressPreference = 'SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $m = Invoke-RestMethod $url -TimeoutSec 20 -Headers @{ 'Cache-Control' = 'no-cache' }
        # GitHub (raw) y otros servidores lo envían como texto plano: entonces llega como cadena, a veces con BOM
        if ($m -is [string]) { $m = $m.TrimStart([char]0xFEFF) | ConvertFrom-Json }
        if (-not $m.version -or -not $m.url -or -not $m.sha256) { $r.Error = 'el version.json no tiene version, url y sha256'; return $r }
        $r.Version = "$($m.version)"; $r.Url = "$($m.url)"; $r.Sha = "$($m.sha256)".ToUpper(); $r.Notes = "$($m.notes)"
        $r.Newer = ([version]$r.Version -gt [version]$current)
    } catch { $r.Error = $_.Exception.Message }
    return $r
}
$UpdateInstallWork = {
    param($info, $appPath)
    $r = @{}
    try {
        if ($info.Url -notmatch '^https://') { throw 'la descarga tiene que ser https' }
        $ProgressPreference = 'SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        # En memoria, no en %TEMP%: un programa sin permisos podría cambiar el archivo entre la comprobación y la copia
        # (la app instalada se ejecuta como admin)
        $bytes = (Invoke-WebRequest $info.Url -UseBasicParsing -TimeoutSec 120).RawContentStream.ToArray()
        $sha = [Security.Cryptography.SHA256]::Create()
        $h = (-join ($sha.ComputeHash($bytes) | ForEach-Object { $_.ToString('X2') })); $sha.Dispose()
        if ($h -ne $info.Sha) { throw "la huella del archivo no coincide con la del version.json (descarga dañada o manipulada)" }
        $text = [Text.Encoding]::UTF8.GetString($bytes).TrimStart([char]0xFEFF)   # el BOM delante de <# rompería el análisis
        $e = $null; [void][Management.Automation.Language.Parser]::ParseInput($text, [ref]$null, [ref]$e)
        if ($e.Count) { throw "el script descargado tiene $($e.Count) error$(if ($e.Count -ne 1) { 'es' }) de sintaxis" }
        if ($text -notmatch "\`$AppVersion\s*=\s*'([^']+)'" -or $Matches[1] -ne $info.Version) { throw 'la versión del script no coincide con la anunciada' }
        Copy-Item $appPath "$appPath.anterior" -Force
        [IO.File]::WriteAllBytes($appPath, $bytes); Unblock-File $appPath -ErrorAction SilentlyContinue
        $r.Ok = $true
    } catch { $r.Error = $_.Exception.Message }
    return $r
}

# ======================= Aviso semanal (driver y Windows Update) =======================
$WeeklyTask = 'MikiTweaks - Aviso semanal'
function Show-Toast($title, $text) {
    try {
        [void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
        [void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime]
        $x = New-Object Windows.Data.Xml.Dom.XmlDocument
        $x.LoadXml("<toast><visual><binding template='ToastGeneric'><text>$([Security.SecurityElement]::Escape($title))</text><text>$([Security.SecurityElement]::Escape($text))</text></binding></visual></toast>")
        $aumid = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
        [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($aumid).Show([Windows.UI.Notifications.ToastNotification]::new($x))
        return $true
    } catch { return $false }
}
function Get-WeeklyStatus {
    # Devuelve los avisos pendientes: driver NVIDIA nuevo y actualizaciones necesarias de Windows
    $msgs = @()
    try {
        $gpu = Get-CimInstance Win32_VideoController | Where-Object { $_.Name -match 'NVIDIA' } | Select-Object -First 1
        $smi = "$env:SystemRoot\System32\nvidia-smi.exe"
        if ($gpu -and (Test-Path $smi)) {
            $ProgressPreference = 'SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $inst = "$(& $smi --query-gpu=driver_version --format=csv,noheader | Select-Object -First 1)".Trim()
            $x = [xml](Invoke-WebRequest 'https://www.nvidia.com/Download/API/lookupValueSearch.aspx?TypeID=3' -UseBasicParsing -TimeoutSec 30).Content
            $name = ("$($gpu.Name)" -replace '^NVIDIA ', '').Trim()
            # Copia de $DriverCheckWork: esta función tiene que ser autónoma (se serializa al segundo plano y corre con -Check)
            $all = @($x.LookupValueSearch.LookupValues.LookupValue)
            $hit = $all | Where-Object { $_.Name -eq $name } | Select-Object -First 1
            if (-not $hit) { $hit = $all | Where-Object { $_.Name -like "*$name*" } | Select-Object -First 1 }
            if ($hit) {
                $os = if (([int](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction SilentlyContinue).CurrentBuildNumber) -ge 22000) { 135 } else { 57 }
                $j = Invoke-RestMethod "https://gfwsl.geforce.com/services_toolkit/services/com/nvidia/services/AjaxDriverService.php?func=DriverManualLookup&pfid=$($hit.Value)&osID=$os&languageCode=1033&isWHQL=1&dch=1&sort1=0&numberOfResults=1" -TimeoutSec 30
                $latest = "$($j.IDS[0].downloadInfo.Version)"
                if ($latest -and ([version]$latest -gt [version]$inst)) { $msgs += "Driver NVIDIA nuevo: $latest (tienes $inst)" }
            }
        }
    } catch {}
    try {
        $res = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher().Search('IsInstalled=0 and IsHidden=0 and BrowseOnly=0')
        if ($res.Updates.Count -gt 0) { $msgs += $(if ($res.Updates.Count -eq 1) { '1 actualización de Windows pendiente' } else { "$($res.Updates.Count) actualizaciones de Windows pendientes" }) }
    } catch {}
    try {
        # Versión nueva de Miki Tweaks (autónomo: también se ejecuta en segundo plano sin el resto de la app)
        $u = $UpdateUrlDefault
        if ($u -match '^https://') { $m = Invoke-RestMethod $u -TimeoutSec 20; if ($m -is [string]) { $m = $m.TrimStart([char]0xFEFF) | ConvertFrom-Json }; if ($m.version -and [version]"$($m.version)" -gt [version]$AppVersion) { $msgs += "Miki Tweaks $($m.version) disponible" } }
    } catch {}
    return $msgs
}
function Invoke-WeeklyCheck {
    $m = @(Get-WeeklyStatus)
    if ($m.Count) { [void](Show-Toast 'Miki Tweaks' (($m -join ' · ') + '. Ábrela y mira la página Actualizaciones.')) }
    try { Add-Content -Path $LogFile -Value ("[{0}] Aviso semanal: {1}" -f (Get-Date -Format 'dd/MM HH:mm'), $(if ($m.Count) { $m -join ' · ' } else { 'todo al día' })) -Encoding UTF8 } catch {}
}
function Test-WeeklyCheck { Test-TaskExists $WeeklyTask }
function Set-WeeklyCheck($on) {
    if (-not $on) { if (Test-WeeklyCheck) { Unregister-ScheduledTask -TaskName $WeeklyTask -Confirm:$false }; return }
    $script = if (Test-Path $AppPath) { $AppPath } else { $PSCommandPath }
    $user = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    $act = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$script`" -Check"
    $trg = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Saturday -At '18:00'
    $pri = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited
    $set = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 10)
    Register-ScheduledTask -TaskName $WeeklyTask -Action $act -Trigger $trg -Principal $pri -Settings $set -Force | Out-Null
}

# ======================= Modo Juego automático al abrir un juego =======================
$WatchTask = 'MikiTweaks - Modo Juego automatico'
function Test-GameWatch { Test-TaskExists $WatchTask }
function Set-GameWatch($on) {
    if (-not $on) {
        if (Test-GameWatch) { Stop-ScheduledTask -TaskName $WatchTask -ErrorAction SilentlyContinue; Unregister-ScheduledTask -TaskName $WatchTask -Confirm:$false }
        return
    }
    $script = if (Test-Path $AppPath) { $AppPath } else { $PSCommandPath }
    $user = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    $act = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$script`" -Watch"
    $trg = New-ScheduledTaskTrigger -AtLogOn -User $user; $trg.Delay = 'PT45S'
    $pri = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
    $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew
    Register-ScheduledTask -TaskName $WatchTask -Action $act -Trigger $trg -Principal $pri -Settings $set -Force | Out-Null
    Start-ScheduledTask -TaskName $WatchTask -ErrorAction SilentlyContinue
}
function Invoke-GameWatch {
    # Comprueba cada 5 s si hay un juego abierto. Al abrirlo activa el Modo Juego (y pausa las descargas); al cerrarlo (20 s sin juego) vuelve al modo anterior o, si ya se estaba en Modo Juego, reanuda las descargas.
    $names = @($GameDefs | ForEach-Object { $_.Exes } | ForEach-Object { [IO.Path]::GetFileNameWithoutExtension($_) })
    $idle = 0; $dlIdle = 0; $dlDone = $false
    while ($true) {
        try {
            $run = @(Get-Process -Name $names -ErrorAction SilentlyContinue)
            $st = Get-ModeState
            # Sin juego ni nada en pausa: la próxima partida vuelve a pausar las descargas
            if (-not $run.Count -and -not $st.watchActive -and -not @(@($st.dlPaused) | Where-Object { $_ }).Count -and -not $st.odPath) { $dlDone = $false }
            if ($run.Count) {
                $idle = 0
                if ($st.current -ne 'juego' -and -not $st.watchActive) {
                    $st.watchPrev = $(if ($st.current) { $st.current } else { 'trabajo' }); $st.watchActive = $true; Save-ModeState $st
                    Write-ModeLog "Juego detectado ($($run[0].Name)): activando el Modo Juego"; Invoke-Mode 'juego'; $dlDone = $true
                }
                elseif (-not $dlDone -and $st.current -eq 'juego' -and (Get-Setting 'pauseDownloads' $true)) { Write-ModeLog "Juego abierto ($($run[0].Name))"; Suspend-Downloads; $dlDone = $true }
                $dlIdle = 0
            } elseif (-not $st.watchActive -and (@(@($st.dlPaused) | Where-Object { $_ }).Count -or $st.odPath)) {
                # Se siguió en Modo Juego tras cerrar el juego: las descargas vuelven igualmente a los ~20 s
                $dlIdle++; if ($dlIdle -ge 4) { Write-ModeLog 'Juego cerrado'; Resume-Downloads; $dlIdle = 0; $dlDone = $false }
            } elseif ($st.watchActive) {
                $idle++
                if ($idle -ge 4) {
                    $prev = if ($st.watchPrev -and $ModeDefs.ContainsKey("$($st.watchPrev)")) { "$($st.watchPrev)" } else { 'trabajo' }
                    $st.watchActive = $false; Save-ModeState $st
                    Write-ModeLog "Juego cerrado: volviendo al $($ModeDefs[$prev].Name)"; Invoke-Mode $prev; $idle = 0; $dlDone = $false
                }
            }
        } catch {}
        Start-Sleep -Seconds 5
    }
}

# ======================= Icono en la bandeja del sistema =======================
$TrayTask = 'MikiTweaks - Bandeja'
function Test-TrayIcon { Test-TaskExists $TrayTask }
function Set-TrayIcon($on) {
    if (-not $on) {
        if (Test-TrayIcon) { Stop-ScheduledTask -TaskName $TrayTask -ErrorAction SilentlyContinue; Unregister-ScheduledTask -TaskName $TrayTask -Confirm:$false }
        return
    }
    $script = if (Test-Path $AppPath) { $AppPath } else { $PSCommandPath }
    $user = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    $act = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File `"$script`" -Tray"
    $trg = New-ScheduledTaskTrigger -AtLogOn -User $user; $trg.Delay = 'PT20S'
    $pri = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
    $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew
    Register-ScheduledTask -TaskName $TrayTask -Action $act -Trigger $trg -Principal $pri -Settings $set -Force | Out-Null
    Start-ScheduledTask -TaskName $TrayTask -ErrorAction SilentlyContinue
}
function Open-MainApp {
    $exe = Join-Path $AppDir 'MikiTweaks.exe'
    if (Test-Path $exe) { Start-Process $exe }
    else { Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File `"$(if (Test-Path $AppPath) { $AppPath } else { $PSCommandPath })`"" }
}
function Invoke-Tray([int]$ExitAfterSeconds = 0) {
    Add-Type -AssemblyName System.Windows.Forms, System.Drawing
    $script:TrayMutex = New-Object Threading.Mutex($false, 'Local\MikiTweaksTray')
    if (-not $script:TrayMutex.WaitOne(0)) { return }   # ya hay un icono en marcha
    [Windows.Forms.Application]::EnableVisualStyles()
    $ni = New-Object Windows.Forms.NotifyIcon; $script:TrayIcon = $ni
    $ico = Join-Path $DataDir 'logo.ico'
    $ni.Icon = if (Test-Path $ico) { New-Object Drawing.Icon($ico, 16, 16) } else { [Drawing.SystemIcons]::Application }
    $menu = New-Object Windows.Forms.ContextMenuStrip
    $hdr = $menu.Items.Add('Miki Tweaks'); $hdr.Enabled = $false
    [void]$menu.Items.Add('-')
    $script:TrayModeItems = @{}
    foreach ($id in $ModeOrder) {
        $it = New-Object Windows.Forms.ToolStripMenuItem($ModeDefs[$id].Name); $it.Tag = $id
        $it.Add_Click({ param($s, $e)
            $st = Get-ModeState; $st.autoSwitched = $false; $st.watchActive = $false; Save-ModeState $st
            try { Invoke-Mode $s.Tag; $script:TrayIcon.ShowBalloonTip(2500, 'Miki Tweaks', "$($ModeDefs[$s.Tag].Name) activado", 'Info') }
            catch { $script:TrayIcon.ShowBalloonTip(4000, 'Miki Tweaks', "No se pudo cambiar de modo: $($_.Exception.Message)", 'Warning') }
            Update-TrayState })
        [void]$menu.Items.Add($it); $script:TrayModeItems[$id] = $it
    }
    [void]$menu.Items.Add('-')
    $open = $menu.Items.Add('Abrir Miki Tweaks'); $open.Font = New-Object Drawing.Font($open.Font, [Drawing.FontStyle]::Bold); $open.Add_Click({ Open-MainApp })
    $quit = $menu.Items.Add('Quitar el icono hasta el próximo inicio'); $quit.Add_Click({ $script:TrayIcon.Visible = $false; [Windows.Forms.Application]::Exit() })
    $ni.ContextMenuStrip = $menu
    $ni.Add_MouseDoubleClick({ Open-MainApp })
    $script:TrayTick = 0
    function script:Update-TrayState {
        $cur = (Get-ModeState).current
        foreach ($k in $script:TrayModeItems.Keys) { $script:TrayModeItems[$k].Checked = ($k -eq $cur) }
        $txt = 'Miki Tweaks · ' + $(if ($cur -and $ModeDefs.ContainsKey($cur)) { $ModeDefs[$cur].Name } else { 'sin modo' })
        # Temperatura solo en Modo Juego: preguntar a nvidia-smi despierta la gráfica dedicada y en un portátil gastaría batería
        $smi = "$env:SystemRoot\System32\nvidia-smi.exe"
        if ($cur -eq 'juego' -and (Test-Path $smi)) {
            try { $tc = 0.0; $raw = "$(& $smi --query-gpu=temperature.gpu --format=csv,noheader,nounits | Select-Object -First 1)".Trim()
                  if ([double]::TryParse($raw, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$tc)) { $txt += " · GPU $([math]::Round($tc)) °C" } } catch {}
        }
        $script:TrayIcon.Text = $txt.Substring(0, [Math]::Min(63, $txt.Length))   # Windows limita el texto a 63 caracteres
        $script:TrayLastText = $script:TrayIcon.Text
    }
    Update-TrayState
    $timer = New-Object Windows.Forms.Timer; $timer.Interval = 10000
    $timer.Add_Tick({ Update-TrayState; if ($ExitAfterSeconds -and ((++$script:TrayTick) * 10 -ge $ExitAfterSeconds)) { $script:TrayIcon.Visible = $false; [Windows.Forms.Application]::Exit() } })
    $timer.Start()
    $ni.Visible = $true
    [Windows.Forms.Application]::Run()
    $ni.Visible = $false; $ni.Dispose(); $script:TrayMutex.ReleaseMutex()
}

if ($Tray) { Invoke-Tray; exit }
if ($Mode -and $ModeDefs.ContainsKey($Mode)) { $st = Get-ModeState; $st.autoSwitched = $false; Save-ModeState $st; Invoke-Mode $Mode; exit }
if ($Check) { Invoke-WeeklyCheck; exit }
if ($Watch) { Invoke-GameWatch; exit }
function Invoke-OldInstallCleanup {
    # Pasa a Miki Tweaks lo que dejaron las versiones anteriores (Fortnite Tweaks y Competitive Tweaks) y las retira
    try {
        # 1) Tareas programadas con nombre antiguo: se vuelven a crear con el nombre y las rutas nuevas
        [void](Get-TaskCom '\_')   # inicializa el servicio COM
        $oldNames = @(try { @($script:TaskSvc.GetFolder('\').GetTasks(1)) | ForEach-Object { $_.Name } | Where-Object { $_ -match '^(FortniteTweaks|CompetitiveTweaks) - ' } } catch { })
        foreach ($old in @($oldNames | ForEach-Object { Get-ScheduledTask -TaskName $_ -TaskPath '\' -ErrorAction SilentlyContinue })) {
            $xml = [string](Export-ScheduledTask -TaskName $old.TaskName -TaskPath $old.TaskPath)
            $xml = $xml -replace '\\(FortniteTweaks|CompetitiveTweaks)\\', '\MikiTweaks\' -replace 'CompetitiveTweaks\.ps1', 'MikiTweaks.ps1'
            $newName = $old.TaskName -replace '^(FortniteTweaks|CompetitiveTweaks) - ', 'MikiTweaks - '
            Register-ScheduledTask -TaskName $newName -Xml $xml -Force | Out-Null
            Unregister-ScheduledTask -TaskName $old.TaskName -TaskPath $old.TaskPath -Confirm:$false
        }
        # 2) Accesos directos antiguos
        foreach ($dir in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
            foreach ($n in 'Competitive Tweaks.lnk', 'Fortnite Tweaks.lnk') { Remove-Item (Join-Path $dir $n) -Force -ErrorAction SilentlyContinue }
        }
        # 3) Carpetas de datos antiguas: a la Papelera, solo si sus copias de seguridad ya están en Miki Tweaks
        Add-Type -AssemblyName Microsoft.VisualBasic
        foreach ($od in $OldDataDirs) {
            if (-not (Test-Path $od)) { continue }
            if ((Test-Path (Join-Path $od 'backup.json')) -and -not (Test-Path (Join-Path $DataDir 'backup.json'))) { continue }
            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($od, 'OnlyErrorDialogs', 'SendToRecycleBin')
        }
    } catch {}
}
# ======================= MikiTweaks.exe =======================
# Lanzador propio: aloja PowerShell dentro del proceso (en el Administrador de tareas sale «Miki Tweaks»),
# lleva el logo como icono y pide administrador por sí mismo. Se compila en cada PC con el compilador de .NET de Windows.
function Build-Launcher([string]$OutExe, [string]$Level = 'requireAdministrator') {
    $v = ($AppVersion -replace '[^\d\.]', '') + '.0.0'; $v = (($v -split '\.')[0..3]) -join '.'
    $src = @"
using System; using System.IO; using System.Reflection; using System.Windows.Forms;
using System.Management.Automation; using System.Management.Automation.Runspaces;
[assembly: AssemblyTitle("Miki Tweaks")] [assembly: AssemblyProduct("Miki Tweaks")] [assembly: AssemblyDescription("Optimiza el PC para juegos competitivos")]
[assembly: AssemblyVersion("$v")] [assembly: AssemblyFileVersion("$v")]
static class MikiTweaksLauncher {
  [STAThread] static int Main(string[] args) {
    string script = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "MikiTweaks.ps1");
    if (!File.Exists(script)) { MessageBox.Show("No encuentro MikiTweaks.ps1 junto a este programa. Vuelve a abrir la app desde el pen o la carpeta original para reinstalarla.", "Miki Tweaks", MessageBoxButtons.OK, MessageBoxIcon.Error); return 1; }
    try {
      InitialSessionState iss = InitialSessionState.CreateDefault();
      iss.ExecutionPolicy = Microsoft.PowerShell.ExecutionPolicy.Bypass;
      iss.ApartmentState = System.Threading.ApartmentState.STA;
      iss.ThreadOptions = PSThreadOptions.UseCurrentThread;
      using (Runspace rs = RunspaceFactory.CreateRunspace(iss)) {
        rs.Open();
        using (PowerShell ps = PowerShell.Create()) {
          ps.Runspace = rs; ps.AddCommand(script); ps.Invoke();
          if (ps.Streams.Error.Count > 0 && Environment.GetEnvironmentVariable("FT_TEST") == "1") { foreach (ErrorRecord e in ps.Streams.Error) Console.Error.WriteLine(e.ToString()); }
        }
      }
      return 0;
    } catch (Exception ex) {
      try { string d = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "MikiTweaks"); Directory.CreateDirectory(d); File.AppendAllText(Path.Combine(d, "errores.log"), DateTime.Now.ToString("dd/MM/yyyy HH:mm:ss") + "  |  lanzador\r\n" + ex.ToString() + "\r\n" + new string('-', 70) + "\r\n"); } catch { }
      MessageBox.Show("Miki Tweaks no ha podido arrancar: " + ex.Message, "Miki Tweaks", MessageBoxButtons.OK, MessageBoxIcon.Error); return 1;
    }
  }
}
"@
    $tmp = Join-Path $env:TEMP ("mt_build_" + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Force $tmp | Out-Null
    try {
        $man = Join-Path $tmp 'app.manifest'
        Set-Content -Path $man -Encoding UTF8 -Value @"
<?xml version="1.0" encoding="utf-8"?>
<assembly manifestVersion="1.0" xmlns="urn:schemas-microsoft-com:asm.v1">
  <assemblyIdentity version="$v" name="MikiTweaks"/>
  <trustInfo xmlns="urn:schemas-microsoft-com:asm.v2"><security><requestedPrivileges xmlns="urn:schemas-microsoft-com:asm.v3"><requestedExecutionLevel level="$Level" uiAccess="false"/></requestedPrivileges></security></trustInfo>
  <compatibility xmlns="urn:schemas-microsoft-com:compatibility.v1"><application><supportedOS Id="{8e0f7a12-bfb3-4fe8-b9a5-48fd50a15a9a}"/></application></compatibility>
  <application xmlns="urn:schemas-microsoft-com:asm.v3"><windowsSettings><dpiAware xmlns="http://schemas.microsoft.com/SMI/2005/WindowsSettings">true/pm</dpiAware></windowsSettings></application>
</assembly>
"@
        $ico = Join-Path $DataDir 'logo.ico'
        $cp = New-Object CodeDom.Compiler.CompilerParameters
        $cp.GenerateExecutable = $true; $cp.OutputAssembly = $OutExe; $cp.IncludeDebugInformation = $false
        foreach ($r in 'System.dll', 'System.Core.dll', 'System.Windows.Forms.dll', ([PSObject].Assembly.Location)) { [void]$cp.ReferencedAssemblies.Add($r) }
        $cp.CompilerOptions = "/target:winexe /optimize /win32manifest:`"$man`"" + $(if (Test-Path $ico) { " /win32icon:`"$ico`"" } else { '' })
        $res = (New-Object Microsoft.CSharp.CSharpCodeProvider).CompileAssemblyFromSource($cp, $src)
        if ($res.Errors.HasErrors) { throw (($res.Errors | Where-Object { -not $_.IsWarning } | ForEach-Object { $_.ToString() }) -join "`n") }
    } finally { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

function Protect-DataDir {
    # La app y sus tareas se ejecutan como admin y cargan scripts, PresentMon y copias de esta carpeta:
    # si el usuario normal pudiera escribir aquí, cualquier programa podría conseguir admin sin aviso de UAC
    $ok = {
        $a = Get-Acl $DataDir
        $w = [Security.AccessControl.FileSystemRights]'Write, Delete, ChangePermissions, TakeOwnership'
        # Nadie salvo Administradores y SYSTEM puede tener permisos de escritura (p. ej. la carpeta puede traer «mikim: control total» explícito)
        $writers = @($a.GetAccessRules($true, $true, [Security.Principal.SecurityIdentifier]) | Where-Object { $_.AccessControlType -eq 'Allow' -and ($_.FileSystemRights -band $w) -and $_.IdentityReference.Value -notin 'S-1-5-32-544', 'S-1-5-18' })
        $a.AreAccessRulesProtected -and $a.GetOwner([Security.Principal.SecurityIdentifier]).Value -eq 'S-1-5-32-544' -and -not $writers.Count
    }
    if (& $ok) { return }
    # El dueño también pasa a Administradores: el dueño puede cambiar los permisos aunque no tenga escritura
    & icacls.exe $DataDir /setowner '*S-1-5-32-544' /T /C /Q | Out-Null
    # Solo en la raíz (con /T los archivos se quedarían sin permisos) y luego todo lo de dentro hereda de ella.
    # El /reset previo quita permisos explícitos que /grant:r no toca (como «usuario: control total»)
    & icacls.exe $DataDir /reset /Q | Out-Null
    & icacls.exe $DataDir /inheritance:r /grant:r '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-545:(OI)(CI)RX' /Q | Out-Null
    & icacls.exe (Join-Path $DataDir '*') /reset /T /C /Q | Out-Null
    if (-not (& $ok)) { throw 'icacls no pudo proteger la carpeta de datos' }   # icacls con /C devuelve 0 aunque falle
}

function Install-App {
    try {
        New-Item -ItemType Directory -Force -Path $AppDir | Out-Null
        if (([Security.Principal.WindowsPrincipal]$me).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            try { Protect-DataDir } catch { Write-CrashLog $_ 'proteger la carpeta de datos' }
        }
        if ($PSCommandPath -and ($PSCommandPath -ne $AppPath)) {
            $same = (Test-Path $AppPath) -and ((Get-FileHash $AppPath).Hash -eq (Get-FileHash $PSCommandPath).Hash)
            if (-not $same) { Copy-Item $PSCommandPath $AppPath -Force; Unblock-File $AppPath -ErrorAction SilentlyContinue }
            # Juegos personalizados del pen: se copian a la carpeta de datos para que la app instalada también los vea
            $gj = Join-Path $PSScriptRoot 'juegos.json'; $gjDst = Join-Path $DataDir 'juegos.json'
            if ((Test-Path $gj) -and (-not (Test-Path $gjDst) -or (Get-Item $gj).LastWriteTime -gt (Get-Item $gjDst).LastWriteTime)) { Copy-Item $gj $gjDst -Force }
        }
        New-AppIcon
        $ico = Join-Path $DataDir 'logo.ico'
        # MikiTweaks.exe: se (re)compila si falta o es de otra versión. Un .exe en uso no se puede sobrescribir, pero sí renombrar.
        $exe = Join-Path $AppDir 'MikiTweaks.exe'
        Remove-Item "$exe.old" -Force -ErrorAction SilentlyContinue
        $want = (((($AppVersion -replace '[^\d\.]', '') + '.0.0') -split '\.')[0..3]) -join '.'
        if (-not (Test-Path $exe) -or "$((Get-Item $exe).VersionInfo.FileVersion)" -ne $want) {
            try {
                if (Test-Path $exe) { Move-Item $exe "$exe.old" -Force }
                Build-Launcher $exe
            } catch { Write-CrashLog $_ 'compilar MikiTweaks.exe'; if (-not (Test-Path $exe) -and (Test-Path "$exe.old")) { Move-Item "$exe.old" $exe -Force } }
        }
        $useExe = Test-Path $exe
        $ws = New-Object -ComObject WScript.Shell
        foreach ($l in (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Miki Tweaks.lnk'), (Join-Path ([Environment]::GetFolderPath('Programs')) 'Miki Tweaks.lnk')) {
            if (Test-Path $l) {
                $o = $ws.CreateShortcut($l)
                if ($useExe -and $o.TargetPath -eq $exe) { continue }
                if (-not $useExe -and $o.Arguments -like "*$AppPath*") { continue }
            }
            $s = $ws.CreateShortcut($l)
            if ($useExe) { $s.TargetPath = $exe; $s.Arguments = '' }
            else { $s.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"; $s.Arguments = "-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File `"$AppPath`"" }
            $s.WorkingDirectory = $AppDir; $s.IconLocation = "$ico,0"; $s.WindowStyle = 1; $s.Description = 'Escanea y optimiza el PC para juegos competitivos'
            $s.Save()
            # Con PowerShell, el acceso directo se marca «Ejecutar como administrador»; el .exe ya lo pide por su manifiesto
            if (-not $useExe) { $b = [IO.File]::ReadAllBytes($l); $b[0x15] = $b[0x15] -bor 0x20; [IO.File]::WriteAllBytes($l, $b) }
        }
    } catch {}
}
if ($env:FT_TEST -ne '1') { Invoke-OldInstallCleanup; Install-App }

# ======================= Interfaz =======================


$NS = 'xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"'   # XAML de la imagen para compartir el Benchmark
function New-El([string]$x) { $__el = [Windows.Markup.XamlReader]::Parse($x.Replace('{NS}', $NS)); if (($script:Lang -eq 'en') -and ('MtI18n' -as [type])) { try { [MtI18n]::Walk($__el) } catch {} }; return $__el }
function Esc($s) { [Security.SecurityElement]::Escape((([string]$s) -replace '[\x00-\x08\x0B\x0C\x0E-\x1F\x7F\uFFFE\uFFFF]', '')) }

function DoEvents {
    $fr = New-Object Windows.Threading.DispatcherFrame
    [void][Windows.Threading.Dispatcher]::CurrentDispatcher.BeginInvoke([Windows.Threading.DispatcherPriority]::Background, [Func[object, object]] { param($o) $o.Continue = $false; $null }, $fr)
    [Windows.Threading.Dispatcher]::PushFrame($fr)
}


$script:LogLines = New-Object System.Collections.Generic.List[string]

# ---------- Puntuación ----------
$Weights = @{ Alto = 3; Medio = 2; Bajo = 1 }



# ---------- Tarjetas ----------











# Inicio guiado: hasta 3 cosas que hacer después de optimizar, solo con datos reales (driver, Windows Update, temporales...).
# Se rehace cuando llega cada dato en segundo plano.




# ---------- Tareas en segundo plano (red, Windows Update) ----------
$script:AsyncJobs = New-Object System.Collections.ArrayList
$script:AsyncTimer = New-Object Windows.Threading.DispatcherTimer
$script:AsyncTimer.Interval = [TimeSpan]::FromMilliseconds(300)
$script:AsyncTimer.Add_Tick({
    foreach ($j in $script:AsyncJobs.ToArray()) {
        if ($j.H.IsCompleted) {
            $script:AsyncJobs.Remove($j)
            $res = $null
            try { $out = $j.Ps.EndInvoke($j.H); if ($out.Count) { $res = $out[$out.Count - 1] } } catch { $res = @{ Error = $_.Exception.Message } }
            $j.Ps.Dispose()
            try { & $j.Done $res } catch { Log "✗ $($_.Exception.Message)" }
        }
    }
    if ($script:AsyncJobs.Count -eq 0) { $script:AsyncTimer.Stop() }
})
function Start-Async($Work, $ArgList, $Done) {
    $ps = [powershell]::Create(); [void]$ps.AddScript($Work)
    if ($null -ne $ArgList) { foreach ($a in @($ArgList)) { [void]$ps.AddArgument($a) } }
    [void]$script:AsyncJobs.Add(@{ Ps = $ps; H = $ps.BeginInvoke(); Done = $Done })
    $script:AsyncTimer.Start()
}

$DriverCheckWork = {
    param($gpuName)
    $ProgressPreference = 'SilentlyContinue'; $r = @{}
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $x = [xml](Invoke-WebRequest 'https://www.nvidia.com/Download/API/lookupValueSearch.aspx?TypeID=3' -UseBasicParsing -TimeoutSec 30).Content
        $name = ($gpuName -replace '^NVIDIA ', '').Trim()
        $all = @($x.LookupValueSearch.LookupValues.LookupValue)
        $hit = $all | Where-Object { $_.Name -eq $name } | Select-Object -First 1
        if (-not $hit) { $hit = $all | Where-Object { $_.Name -like "*$name*" } | Select-Object -First 1 }
        if (-not $hit) { $r.Error = 'No encontré tu gráfica en el catálogo de NVIDIA'; return $r }
        $os = if (([int](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction SilentlyContinue).CurrentBuildNumber) -ge 22000) { 135 } else { 57 }
        $j = Invoke-RestMethod "https://gfwsl.geforce.com/services_toolkit/services/com/nvidia/services/AjaxDriverService.php?func=DriverManualLookup&pfid=$($hit.Value)&osID=$os&languageCode=1033&isWHQL=1&dch=1&sort1=0&numberOfResults=1" -TimeoutSec 30
        $d = $j.IDS[0].downloadInfo
        if (-not $d.Version) { $r.Error = 'NVIDIA no devolvió ningún driver'; return $r }
        $r.Latest = "$($d.Version)"; $r.Date = try { [datetime]::ParseExact("$($d.ReleaseDateTime)".Trim(), 'ddd MMM dd, yyyy', [Globalization.CultureInfo]::InvariantCulture).ToString('dd/MM/yyyy') } catch { "$($d.ReleaseDateTime)" }; $r.Url = "$($d.DownloadURL)"; $r.Size = "$($d.DownloadURLFileSize)"
    } catch { $r.Error = $_.Exception.Message }
    return $r
}
$WuSearchWork = {
    $r = @{}
    try {
        $s = New-Object -ComObject Microsoft.Update.Session
        $res = $s.CreateUpdateSearcher().Search('IsInstalled=0 and IsHidden=0')
        $list = @()
        foreach ($u in $res.Updates) { $list += @{ Title = "$($u.Title)"; MB = [math]::Round($u.MaxDownloadSize / 1MB); Optional = [bool]$u.BrowseOnly; Driver = ($u.Type -eq 2) } }
        $r.Updates = $list
    } catch { $r.Error = $_.Exception.Message }
    return $r
}
$WuInstallWork = {
    $r = @{}
    try {
        $s = New-Object -ComObject Microsoft.Update.Session
        $res = $s.CreateUpdateSearcher().Search('IsInstalled=0 and IsHidden=0 and BrowseOnly=0')
        $col = New-Object -ComObject Microsoft.Update.UpdateColl
        foreach ($u in $res.Updates) { if (-not $u.EulaAccepted) { $u.AcceptEula() }; [void]$col.Add($u) }
        $r.Count = $col.Count
        if ($col.Count -gt 0) {
            $dl = $s.CreateUpdateDownloader(); $dl.Updates = $col; [void]$dl.Download()
            $in = $s.CreateUpdateInstaller(); $in.Updates = $col; $ir = $in.Install()
            $r.Result = [int]$ir.ResultCode; $r.Reboot = [bool]$ir.RebootRequired
        }
    } catch { $r.Error = $_.Exception.Message }
    return $r
}

# ---------- Página de actualizaciones ----------



# ---------- Caché y temporales ----------
$CacheDefs = @(
    @{ Id = 'temp'; Name = 'Archivos temporales'; Rec = $true; Glyph = '&#xE74D;'
       Desc = 'Temporales de Windows y de tus programas. Solo se borran los que llevan más de un día sin usarse.'
       Paths = @('%TEMP%', '%SystemRoot%\Temp'); MinAgeHours = 24 },
    @{ Id = 'wu'; Name = 'Descargas de Windows Update'; Rec = $true; Glyph = '&#xE777;'
       Desc = 'Instaladores de actualizaciones que ya se aplicaron. Windows los vuelve a descargar si hiciera falta.'
       Paths = @('%SystemRoot%\SoftwareDistribution\Download'); Special = 'wu' },
    @{ Id = 'do'; Name = 'Optimización de distribución'; Rec = $true; Glyph = '&#xE895;'
       Desc = 'Copias de actualizaciones que Windows guarda para compartir con otros PC.'
       Paths = @('%SystemRoot%\ServiceProfiles\NetworkService\AppData\Local\Microsoft\Windows\DeliveryOptimization\Cache'); Special = 'do' },
    @{ Id = 'gpuinst'; Name = 'Restos de instaladores de drivers'; Rec = $true; Glyph = '&#xE7F4;'
       Desc = 'Carpetas que dejan los instaladores de NVIDIA y AMD al descomprimirse (pueden ocupar varios GB).'
       Paths = @('%SystemDrive%\NVIDIA', '%SystemDrive%\AMD') },
    @{ Id = 'dumps'; Name = 'Informes de errores y volcados'; Rec = $true; Glyph = '&#xE7BA;'
       Desc = 'Informes de fallos y volcados de memoria de cuelgues antiguos. No los necesitas salvo para depurar un problema concreto.'
       Paths = @('%ProgramData%\Microsoft\Windows\WER\ReportArchive', '%ProgramData%\Microsoft\Windows\WER\ReportQueue', '%LOCALAPPDATA%\Microsoft\Windows\WER\ReportArchive', '%LOCALAPPDATA%\Microsoft\Windows\WER\ReportQueue', '%LOCALAPPDATA%\CrashDumps', '%SystemRoot%\Minidump', '%SystemRoot%\LiveKernelReports', '%SystemRoot%\MEMORY.DMP') },
    @{ Id = 'thumbs'; Name = 'Caché de miniaturas'; Rec = $false; Glyph = '&#xE8B9;'
       Desc = 'Vistas previas de fotos y vídeos del Explorador. Se regeneran solas (las carpetas con muchas fotos tardarán un poco la primera vez).'
       Paths = @('%LOCALAPPDATA%\Microsoft\Windows\Explorer\thumbcache_*.db', '%LOCALAPPDATA%\Microsoft\Windows\Explorer\iconcache_*.db') },
    @{ Id = 'shaders'; Name = 'Caché de sombreadores (shaders)'; Rec = $false; Glyph = '&#xE7FC;'
       Desc = 'Útil después de actualizar el driver o si un juego da tirones raros. Las primeras partidas tendrán algún tirón mientras se vuelve a generar.'
       Paths = @('%LOCALAPPDATA%\D3DSCache', '%LOCALAPPDATA%\NVIDIA\DXCache', '%LOCALAPPDATA%\NVIDIA\GLCache', '%USERPROFILE%\AppData\LocalLow\NVIDIA\PerDriverVersion\DXCache', '%USERPROFILE%\AppData\LocalLow\NVIDIA\PerDriverVersion\GLCache', '%LOCALAPPDATA%\AMD\DxCache', '%LOCALAPPDATA%\AMD\DxcCache', '%LOCALAPPDATA%\AMD\VkCache', '%LOCALAPPDATA%\AMD\GLCache', '%USERPROFILE%\AppData\LocalLow\Intel\ShaderCache') },
    @{ Id = 'recycle'; Name = 'Papelera de reciclaje'; Rec = $false; Glyph = '&#xE74D;'
       Desc = 'Vacía la papelera. Revisa antes que no haya nada que quieras recuperar.'
       Paths = @(); Special = 'recycle' },
    @{ Id = 'dism'; Name = 'Limpieza profunda de componentes de Windows'; Rec = $false; Glyph = '&#xE713;'
       Desc = 'Elimina versiones antiguas de componentes que dejan las actualizaciones (DISM). Puede tardar 5-15 minutos; el espacio que libera no se puede calcular antes.'
       Paths = @(); Special = 'dism' }
)

$CacheFilesFn = {
    # Devuelve SOLO archivos dentro de rutas que existen. Nunca usa -Path con -Recurse sobre rutas inexistentes
    # (en PowerShell 5.1 eso buscaría por todo el disco).
    param($x)
    if ($x -match '[\*\?]') {
        $parent = Split-Path $x; $leaf = Split-Path $x -Leaf
        if ($parent -and (Test-Path -LiteralPath $parent -PathType Container)) { Get-ChildItem -LiteralPath $parent -Filter $leaf -Force -File -ErrorAction SilentlyContinue }
    } elseif (Test-Path -LiteralPath $x) {
        $it = Get-Item -LiteralPath $x -Force -ErrorAction SilentlyContinue
        if ($it.PSIsContainer) { Get-ChildItem -LiteralPath $x -Recurse -Force -File -ErrorAction SilentlyContinue } else { $it }
    }
}
$CacheSizeWork = {
    param($defs, $filesFn)
    $files = [scriptblock]::Create($filesFn)
    $r = @{}
    foreach ($d in $defs) {
        $sum = 0L
        foreach ($p in $d.Paths) { try { $sum += [long](& $files ([Environment]::ExpandEnvironmentVariables($p)) | Measure-Object Length -Sum).Sum } catch {} }
        if ($d.Special -eq 'recycle') {
            $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
            foreach ($drv in @(Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Free })) {
                try { $sum += [long](& $files (Join-Path $drv.Root "`$Recycle.Bin\$sid") | Where-Object { $_.Name -ne 'desktop.ini' } | Measure-Object Length -Sum).Sum } catch {}
            }
        }
        $r[$d.Id] = $sum
    }
    return $r
}
$CacheCleanWork = {
    param($defs, $ids, $sync, $filesFn)
    $files = [scriptblock]::Create($filesFn)
    $r = @{ Done = @() }
    foreach ($d in $defs) {
        if ($ids -notcontains $d.Id) { continue }
        $sync.Step = $d.Name
        try {
            switch ($d.Special) {
                'wu' { Stop-Service wuauserv, bits -Force -ErrorAction SilentlyContinue }
                'do' { try { Delete-DeliveryOptimizationCache -Force -ErrorAction SilentlyContinue } catch {} }
                'recycle' { Clear-RecycleBin -Force -ErrorAction SilentlyContinue }
                'dism' { Start-Process dism.exe -ArgumentList '/Online /Cleanup-Image /StartComponentCleanup /Quiet' -Wait -WindowStyle Hidden }
            }
            $cut = if ($d.MinAgeHours) { (Get-Date).AddHours(-$d.MinAgeHours) } else { Get-Date }
            foreach ($p in $d.Paths) {
                $x = [Environment]::ExpandEnvironmentVariables($p)
                & $files $x | Where-Object { $_.LastWriteTime -lt $cut } | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue }
                if (($x -notmatch '[\*\?]') -and (Test-Path -LiteralPath $x -PathType Container)) {
                    Get-ChildItem -LiteralPath $x -Recurse -Force -Directory -ErrorAction SilentlyContinue | Sort-Object { $_.FullName.Length } -Descending |
                        Where-Object { -not (Get-ChildItem -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue) } |
                        ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue }
                }
            }
            if ($d.Special -eq 'wu') { Start-Service bits, wuauserv -ErrorAction SilentlyContinue }
            $r.Done += $d.Id
        } catch { $r["err_$($d.Id)"] = $_.Exception.Message }
    }
    $sync.Step = ''
    return $r
}

function Format-Size($b) {
    if ($b -ge 1GB) { return ('{0:0.0} GB' -f ($b / 1GB)) }
    if ($b -ge 1MB) { return ('{0:0} MB' -f ($b / 1MB)) }
    if ($b -gt 0) { return ('{0:0} KB' -f [math]::Max(1, $b / 1KB)) }
    return '0 MB'
}




# ---------- Ventana, transiciones, buscador ----------







# ---------- Rendimiento en vivo ----------
$MonitorWork = {
    param($sync)
    $ping = New-Object System.Net.NetworkInformation.Ping
    $smi = "$env:SystemRoot\System32\nvidia-smi.exe"; $hasSmi = Test-Path $smi
    $cores = [Environment]::ProcessorCount; $n = 0
    while ($sync.Run) {
        try {
            $sync.Cpu = [int](Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'").PercentProcessorTime
            $os = Get-CimInstance Win32_OperatingSystem
            $sync.RamTotal = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
            $sync.RamUsed = [math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1MB, 1)
            if ($hasSmi) {
                $g = "$(& $smi --query-gpu=utilization.gpu,temperature.gpu,clocks.gr,power.draw,memory.used,memory.total --format=csv,noheader,nounits | Select-Object -First 1)" -split ',\s*'
                if ($g.Count -ge 6) { $sync.Gpu = [int]$g[0]; $sync.GpuTemp = [int]$g[1]; $sync.GpuClock = [int]$g[2]; try { $sync.GpuPower = [math]::Round([double]::Parse("$($g[3])".Trim(), [Globalization.CultureInfo]::InvariantCulture)) } catch { $sync.GpuPower = '?' }; $sync.VramUsed = [int]$g[4]; $sync.VramTotal = [int]$g[5] }
            }
            try { $rep = $ping.Send('1.1.1.1', 1000); $sync.Ping = $(if ($rep.Status -eq 'Success') { [int]$rep.RoundtripTime } else { -1 }) } catch { $sync.Ping = -1 }
            $sync.TimerMs = [CtNative]::TimerResolutionMs()
            if (($n % 3) -eq 0) {
                $sync.Top = @(Get-CimInstance Win32_PerfFormattedData_PerfProc_Process | Where-Object { $_.Name -notin '_Total', 'Idle' } |
                    Group-Object { $_.Name -replace '#\d+$', '' } | ForEach-Object { [pscustomobject]@{ N = $_.Name; C = ($_.Group | Measure-Object PercentProcessorTime -Sum).Sum / $cores } } |
                    Sort-Object C -Descending | Select-Object -First 6 | ForEach-Object { '{0}|{1:0}' -f $_.N, $_.C })
            }
            $sync.Tick++
        } catch { $sync.Err = $_.Exception.Message }
        $n++; Start-Sleep -Milliseconds 1000
    }
}
$script:MonHist = @{}


function Start-Monitor {
    if ($script:MonPs) { return }
    $script:MonSync = [hashtable]::Synchronized(@{ Run = $true; Tick = 0 })
    $script:MonPs = [powershell]::Create(); [void]$script:MonPs.AddScript($MonitorWork).AddArgument($script:MonSync)
    $script:MonH = $script:MonPs.BeginInvoke(); $script:MonLast = -1
    if (-not $script:MonTimer) {
        $script:MonTimer = New-Object Windows.Threading.DispatcherTimer; $script:MonTimer.Interval = [TimeSpan]::FromMilliseconds(400)
        $script:MonTimer.Add_Tick({ Update-Monitor })
    }
    $script:MonTimer.Start()
}
function Stop-Monitor {
    if ($script:MonTimer) { $script:MonTimer.Stop() }
    if ($script:MonPs) { $script:MonSync.Run = $false; $ps = $script:MonPs; $script:MonPs = $null; try { [void]$ps.BeginStop($null, $null) } catch {} }
}



# ---------- Ajustes ----------

function Find-Profile {
    $c = @()
    if ($PSScriptRoot) { $c += (Join-Path $PSScriptRoot 'perfil.json') }
    $c += (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Miki Tweaks - perfil.json')
    foreach ($x in $c) { if (Test-Path $x) { return $x } }
    return $null
}


# ---------- Actualizaciones de la app (interfaz) ----------
# ---------- Test de polling rate (Raw Input) ----------
function Initialize-RawMouse {
    if ('CtRawMouse' -as [type]) { return $true }
    try {
        $refs = @([AppDomain]::CurrentDomain.GetAssemblies() | Where-Object { $_.GetName().Name -in 'PresentationCore', 'WindowsBase', 'System.Xaml' } | ForEach-Object { $_.Location })
        Add-Type -ReferencedAssemblies $refs -TypeDefinition @'
using System; using System.Runtime.InteropServices; using System.Windows.Interop;
public static class CtRawMouse {
  [StructLayout(LayoutKind.Sequential)] struct RAWINPUTDEVICE { public ushort UsagePage; public ushort Usage; public uint Flags; public IntPtr Target; }
  [DllImport("user32.dll", SetLastError = true)] static extern bool RegisterRawInputDevices(RAWINPUTDEVICE[] d, uint n, uint size);
  static System.Diagnostics.Stopwatch sw = System.Diagnostics.Stopwatch.StartNew();
  static long[] ring = new long[32768]; static int head = 0; static int count = 0; static bool attached = false;
  public static bool Active = false;
  static IntPtr Hook(IntPtr hwnd, int msg, IntPtr w, IntPtr l, ref bool handled) {
    if (msg == 0x00FF && Active) { ring[head] = sw.ElapsedTicks; head = (head + 1) % ring.Length; if (count < ring.Length) count++; }
    return IntPtr.Zero;
  }
  public static bool Start(IntPtr hwnd) {
    if (!attached) { HwndSource.FromHwnd(hwnd).AddHook(new HwndSourceHook(Hook)); attached = true; }
    RAWINPUTDEVICE[] d = new RAWINPUTDEVICE[1]; d[0].UsagePage = 1; d[0].Usage = 2; d[0].Flags = 0x100; d[0].Target = hwnd;
    head = 0; count = 0; Active = true;
    return RegisterRawInputDevices(d, 1, (uint)Marshal.SizeOf(typeof(RAWINPUTDEVICE)));
  }
  public static void Stop() {
    Active = false;
    RAWINPUTDEVICE[] d = new RAWINPUTDEVICE[1]; d[0].UsagePage = 1; d[0].Usage = 2; d[0].Flags = 0x1; d[0].Target = IntPtr.Zero;
    RegisterRawInputDevices(d, 1, (uint)Marshal.SizeOf(typeof(RAWINPUTDEVICE)));
  }
  public static double Rate(double windowMs) {
    long now = sw.ElapsedTicks; long win = (long)(windowMs * System.Diagnostics.Stopwatch.Frequency / 1000.0); int n = 0;
    for (int i = 0; i < count; i++) { int idx = (head - 1 - i + ring.Length) % ring.Length; if (now - ring[idx] <= win) n++; else break; }
    return n * 1000.0 / windowMs;
  }
}
'@
        return $true
    } catch { Log "✗ Test de polling: $($_.Exception.Message)"; return $false }
}

# ---------- Página Periféricos ----------


# ---------- Página Salud del PC ----------


$RepairWork = {
    $r = @{}
    try {
        $p1 = Start-Process dism.exe -ArgumentList '/Online /Cleanup-Image /RestoreHealth' -Wait -PassThru -WindowStyle Hidden; $r.Dism = $p1.ExitCode
        $p2 = Start-Process sfc.exe -ArgumentList '/scannow' -Wait -PassThru -WindowStyle Hidden; $r.Sfc = $p2.ExitCode
    } catch { $r.Error = $_.Exception.Message }
    return $r
}

# ---------- Test de conexión a regiones ----------
$ConnTargets = @(
    @('Cloudflare', '1.1.1.1'), @('Google', '8.8.8.8'),
    @('Europa · Fráncfort', 'dynamodb.eu-central-1.amazonaws.com'), @('Europa · París', 'dynamodb.eu-west-3.amazonaws.com'),
    @('Europa · Irlanda', 'dynamodb.eu-west-1.amazonaws.com'), @('Europa · Estocolmo', 'dynamodb.eu-north-1.amazonaws.com'),
    @('EE. UU. · Este', 'dynamodb.us-east-1.amazonaws.com'), @('EE. UU. · Oeste', 'dynamodb.us-west-2.amazonaws.com'))
$ConnWork = {
    param($targets)
    $out = @()
    foreach ($t in $targets) {
        $ms = New-Object System.Collections.Generic.List[double]; $fail = 0
        try { $ip = ([Net.Dns]::GetHostAddresses($t[1]) | Where-Object { $_.AddressFamily -eq 'InterNetwork' } | Select-Object -First 1) } catch { $ip = $null }
        if (-not $ip) { $out += @{ Name = $t[0]; Avg = -1; Jit = 0; Loss = 100 }; continue }
        for ($i = 0; $i -lt 10; $i++) {
            $c = New-Object Net.Sockets.TcpClient; $sw = [Diagnostics.Stopwatch]::StartNew()
            try { $task = $c.ConnectAsync($ip, 443); if ($task.Wait(1500) -and $c.Connected) { $ms.Add($sw.Elapsed.TotalMilliseconds) } else { $fail++ } } catch { $fail++ } finally { $c.Close() }
            Start-Sleep -Milliseconds 60
        }
        if ($ms.Count) {
            $avg = ($ms | Measure-Object -Average).Average; $jit = 0; for ($i = 1; $i -lt $ms.Count; $i++) { $jit += [math]::Abs($ms[$i] - $ms[$i - 1]) }
            if ($ms.Count -gt 1) { $jit = $jit / ($ms.Count - 1) }
            $out += @{ Name = $t[0]; Avg = [math]::Round($avg); Jit = [math]::Round($jit, 1); Loss = [math]::Round(100 * $fail / 10) }
        } else { $out += @{ Name = $t[0]; Avg = -1; Jit = 0; Loss = 100 } }
    }
    return @{ Rows = $out }
}
# ---------- Herramientas de conexión: bufferbloat y ruta ----------
# Bufferbloat: ping en reposo y con la conexión saturada (descargando y subiendo con los servidores de prueba de Cloudflare)
$BloatWork = {
    param($x)
    Add-Type -AssemblyName System.Net.Http
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $target = '1.1.1.1'; $pinger = New-Object Net.NetworkInformation.Ping; $useTcp = $false
    function Probe {
        if (-not $useTcp) { try { $r = $pinger.Send($target, 1000); if ($r.Status -eq 'Success') { return [double]$r.RoundtripTime } } catch {}; return $null }
        $c = New-Object Net.Sockets.TcpClient; $sw = [Diagnostics.Stopwatch]::StartNew()
        try { $t = $c.ConnectAsync($target, 443); if ($t.Wait(1000) -and $c.Connected) { return [double]$sw.Elapsed.TotalMilliseconds } } catch {} finally { $c.Close() }
        return $null
    }
    function Med($l) { $s = @($l | Sort-Object); $n = $s.Count; if (-not $n) { return $null }; if ($n % 2) { return [double]$s[[int][math]::Floor($n / 2)] }; return ([double]$s[$n / 2 - 1] + [double]$s[$n / 2]) / 2 }
    $ok = 0; for ($i = 0; $i -lt 3; $i++) { if ($null -ne (Probe)) { $ok++ } }
    if (-not $ok) { $useTcp = $true; $ok = 0; for ($i = 0; $i -lt 3; $i++) { if ($null -ne (Probe)) { $ok++ } } }
    if (-not $ok) { return @{ Error = 'no hay respuesta de internet ahora mismo.' } }
    # 1) En reposo
    $idle = New-Object Collections.Generic.List[double]; $lost = 0
    for ($i = 0; $i -lt 20; $i++) { $v = Probe; if ($null -eq $v) { $lost++ } else { $idle.Add($v) }; Start-Sleep -Milliseconds 180 }
    if ($idle.Count -lt 5) { return @{ Error = 'la conexión no responde de forma estable ni siquiera en reposo.' } }
    # 2) Con carga
    # .NET Framework solo abre 2 conexiones por servidor si no se le dice otra cosa: no bastaría para llenar una fibra
    [Net.ServicePointManager]::DefaultConnectionLimit = 32
    $client = New-Object Net.Http.HttpClient; $client.Timeout = [TimeSpan]::FromSeconds(30)
    function NetBytes($dir) {
        # Bytes reales que han pasado por las tarjetas de red (cuenta también las descargas a medias)
        $s = [int64]0
        foreach ($ni in [Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
            if ("$($ni.OperationalStatus)" -ne 'Up' -or "$($ni.NetworkInterfaceType)" -match 'Loopback|Tunnel') { continue }
            try { $st = $ni.GetIPStatistics(); $s += $(if ($dir -eq 'down') { $st.BytesReceived } else { $st.BytesSent }) } catch {}
        }
        return $s
    }
    function Load($kind, $seconds) {
        $samples = New-Object Collections.Generic.List[double]; $lostL = 0; $limited = $false
        $jobs = New-Object Collections.Generic.List[object]
        $chunk = if ($kind -eq 'down') { 50000000 } else { 8000000 }
        $cap = if ($kind -eq 'down') { [int64]1200000000 } else { [int64]400000000 }
        $payload = if ($kind -eq 'up') { New-Object byte[] $chunk } else { $null }
        $b0 = NetBytes $kind; $bStart = $null; $tStart = 0.0
        $sw = [Diagnostics.Stopwatch]::StartNew()
        while ($sw.Elapsed.TotalSeconds -lt $seconds) {
            for ($i = $jobs.Count - 1; $i -ge 0; $i--) {
                $j = $jobs[$i]
                if (-not $j.T.IsCompleted) { continue }
                $okT = ("$($j.T.Status)" -eq 'RanToCompletion')
                if ($j.Stage -eq 'head' -and $okT) {
                    $resp = $j.T.Result
                    if ([int]$resp.StatusCode -eq 429) { $limited = $true; $resp.Dispose(); $jobs.RemoveAt($i); continue }
                    if ($resp.IsSuccessStatusCode) { try { $j.R = $resp; $j.T = $resp.Content.ReadAsStreamAsync().Result.CopyToAsync([IO.Stream]::Null); $j.Stage = 'body'; continue } catch {} }
                    $resp.Dispose()
                } elseif ($okT -and $j.Stage -eq 'post') { try { if ([int]$j.T.Result.StatusCode -eq 429) { $limited = $true }; $j.T.Result.Dispose() } catch {} }
                if ($j.R) { try { $j.R.Dispose() } catch {} }
                $jobs.RemoveAt($i)
            }
            $used = (NetBytes $kind) - $b0
            if ($limited -or $used -ge $cap) { break }
            while ($jobs.Count -lt 6) {
                if ($kind -eq 'down') { $jobs.Add(@{ Stage = 'head'; R = $null; T = $client.GetAsync("https://speed.cloudflare.com/__down?bytes=$chunk", [Net.Http.HttpCompletionOption]::ResponseHeadersRead) }) }
                else { $jobs.Add(@{ Stage = 'post'; R = $null; T = $client.PostAsync('https://speed.cloudflare.com/__up', (New-Object Net.Http.ByteArrayContent -ArgumentList (, $payload))) }) }
            }
            if ($sw.Elapsed.TotalSeconds -ge 2) {
                if ($null -eq $bStart) { $bStart = NetBytes $kind; $tStart = $sw.Elapsed.TotalSeconds }
                $v = Probe; if ($null -eq $v) { $lostL++ } else { $samples.Add($v) }
            }
            Start-Sleep -Milliseconds 120
        }
        $bEnd = NetBytes $kind; $secs = $sw.Elapsed.TotalSeconds - $tStart
        $client.CancelPendingRequests()
        foreach ($j in $jobs) { try { [void]$j.T.Wait(800) } catch {}; if ($j.R) { try { $j.R.Dispose() } catch {} } }
        $mbps = if ($null -ne $bStart -and $secs -gt 0.5) { [math]::Round(($bEnd - $bStart) * 8 / $secs / 1e6) } else { 0 }
        return @{ Samples = $samples; Lost = $lostL; Mbps = $mbps; Bytes = [int64]($bEnd - $b0); Limited = $limited }
    }
    $d = Load 'down' 8
    $u = Load 'up' 7
    $client.Dispose()
    $idleMed = Med $idle
    $dMed = if ($d.Bytes -gt 0) { Med $d.Samples } else { $null }
    $uMed = if ($u.Bytes -gt 0) { Med $u.Samples } else { $null }
    $dInc = if ($null -ne $dMed) { [math]::Max(0, [math]::Round($dMed - $idleMed)) } else { $null }
    $uInc = if ($null -ne $uMed) { [math]::Max(0, [math]::Round($uMed - $idleMed)) } else { $null }
    $incs = @(@($dInc, $uInc) | Where-Object { $null -ne $_ })
    if (-not $incs.Count) {
        if ($d.Limited -or $u.Limited) { return @{ Error = 'los servidores de prueba de Cloudflare te han puesto un límite temporal por hacer varios tests seguidos. Espera unos 10 minutos y repítelo.' } }
        return @{ Error = 'no se pudo cargar la conexión con los servidores de prueba (puede que tu red los bloquee).' }
    }
    $worst = ($incs | Measure-Object -Maximum).Maximum
    $grade = if ($worst -lt 5) { 'A+' } elseif ($worst -lt 30) { 'A' } elseif ($worst -lt 60) { 'B' } elseif ($worst -lt 200) { 'C' } elseif ($worst -lt 400) { 'D' } else { 'F' }
    $total = 20 + $d.Samples.Count + $d.Lost + $u.Samples.Count + $u.Lost
    return @{ Idle = [math]::Round($idleMed); DownInc = $dInc; UpInc = $uInc; Grade = $grade; Worst = $worst
              DownMbps = $d.Mbps; UpMbps = $u.Mbps; Loss = [math]::Round(100 * ($lost + $d.Lost + $u.Lost) / [math]::Max(1, $total)); MB = [math]::Round(($d.Bytes + $u.Bytes) / 1e6); Tcp = $useTcp; Limited = [bool]($d.Limited -or $u.Limited) }
}

# Ruta: traceroute propio (pings con TTL en paralelo) + 10 pings a cada salto + diagnóstico de dónde empieza la pérdida
$RouteWork = {
    param($t)
    $name = $t[0]; $hostName = $t[1]
    try { $ip = ([Net.Dns]::GetHostAddresses($hostName) | Where-Object { $_.AddressFamily -eq 'InterNetwork' } | Select-Object -First 1) } catch { $ip = $null }
    if (-not $ip) { return @{ Error = "no se encuentra $hostName. ¿Hay conexión a internet?" } }
    $buf = New-Object byte[] 32; $hops = @{}; $maxTtl = 25; $reach = 0
    for ($try = 0; $try -lt 3; $try++) {
        $pend = @{}
        for ($ttl = 1; $ttl -le $maxTtl; $ttl++) {
            if ($hops.ContainsKey($ttl)) { continue }
            if ($reach -and $ttl -gt $reach) { break }
            $pend[$ttl] = (New-Object Net.NetworkInformation.Ping).SendPingAsync($ip, 2000, $buf, (New-Object Net.NetworkInformation.PingOptions($ttl, $true)))
        }
        foreach ($k in @($pend.Keys)) {
            try { $r = $pend[$k].Result } catch { continue }
            $s = "$($r.Status)"
            if ($s -eq 'TtlExpired' -or $s -eq 'Success') {
                $hops[$k] = "$($r.Address)"
                if ($s -eq 'Success' -and (-not $reach -or $k -lt $reach)) { $reach = $k }
            }
        }
        Start-Sleep -Milliseconds 200
    }
    if (-not $hops.Count) { return @{ Error = 'tu red no deja hacer este diagnóstico (bloquea los pings). Usa la medición de latencia de Rendimiento en vivo.' } }
    $end = if ($reach) { $reach } else { ($hops.Keys | Measure-Object -Maximum).Maximum }
    $rows = @(); for ($ttl = 1; $ttl -le $end; $ttl++) { $rows += @{ Ttl = $ttl; Addr = $(if ($hops.ContainsKey($ttl)) { $hops[$ttl] } else { $null }); Ms = (New-Object Collections.Generic.List[double]); Lost = 0; Name = '' } }
    $dn = @{}; foreach ($h in $rows) { if ($h.Addr) { try { $dn[$h.Ttl] = [Net.Dns]::GetHostEntryAsync($h.Addr) } catch {} } }
    for ($round = 0; $round -lt 10; $round++) {
        $pend = @{}
        foreach ($h in $rows) { if ($h.Addr) { $pend[$h.Ttl] = (New-Object Net.NetworkInformation.Ping).SendPingAsync($h.Addr, 1000) } }
        foreach ($h in $rows) { if ($pend.ContainsKey($h.Ttl)) { try { $r = $pend[$h.Ttl].Result; if ("$($r.Status)" -eq 'Success') { $h.Ms.Add([double]$r.RoundtripTime) } else { $h.Lost++ } } catch { $h.Lost++ } } }
        Start-Sleep -Milliseconds 300
    }
    foreach ($h in $rows) { if ($dn.ContainsKey($h.Ttl)) { try { if ($dn[$h.Ttl].Wait(1500) -and "$($dn[$h.Ttl].Result.HostName)" -ne $h.Addr) { $h.Name = "$($dn[$h.Ttl].Result.HostName)" } } catch {} } }
    $priv = '^(10\.|192\.168\.|169\.254\.|172\.(1[6-9]|2\d|3[01])\.|100\.(6[4-9]|[7-9]\d|1[01]\d|12[0-7])\.)'
    $out = @(foreach ($h in $rows) {
        @{ Ttl = $h.Ttl; Addr = $h.Addr; Name = $h.Name; Dest = $false; Private = [bool]($h.Addr -and $h.Addr -match $priv)
           Avg = $(if ($h.Ms.Count) { [math]::Round(($h.Ms | Measure-Object -Average).Average, 1) } else { $null })
           Loss = $(if ($h.Addr) { [math]::Round(100 * $h.Lost / 10) } else { $null }) }
    })
    if ($reach) { $out[-1].Dest = $true; $fAvg = $out[-1].Avg; $fLoss = $out[-1].Loss }
    else {
        # El destino no contesta a los pings: se mide conectando a su puerto 443
        $ms = New-Object Collections.Generic.List[double]; $fail = 0
        for ($i = 0; $i -lt 10; $i++) {
            $c = New-Object Net.Sockets.TcpClient; $sw = [Diagnostics.Stopwatch]::StartNew()
            try { $tk = $c.ConnectAsync($ip, 443); if ($tk.Wait(1500) -and $c.Connected) { $ms.Add($sw.Elapsed.TotalMilliseconds) } else { $fail++ } } catch { $fail++ } finally { $c.Close() }
            Start-Sleep -Milliseconds 80
        }
        $fAvg = if ($ms.Count) { [math]::Round(($ms | Measure-Object -Average).Average, 1) } else { $null }; $fLoss = [math]::Round(100 * $fail / 10)
        $out += @{ Ttl = $end + 1; Addr = "$ip"; Name = ''; Dest = $true; Private = $false; Avg = $fAvg; Loss = $fLoss }
    }
    $level = 'ok'; $verdict = ''; $detail = @()
    $label = { param($h) if ($h.Name) { "$($h.Name)" } else { "$($h.Addr)" } }
    if ($null -eq $fAvg) {
        $level = 'bad'; $verdict = 'El servidor de destino no responde'
        $detail += 'No se ha podido medir la latencia final. Prueba con otra región o vuelve a intentarlo en un rato.'
    } elseif ($fLoss -ge 10) {
        $origin = $null
        for ($i = 0; $i -lt $out.Count; $i++) {
            $h = $out[$i]; if ($null -eq $h.Loss -or $h.Loss -lt 10) { continue }
            $later = @($out[$i..($out.Count - 1)] | Where-Object { $null -ne $_.Loss })
            if (-not @($later | Where-Object { $_.Loss -lt 10 }).Count) { $origin = $h; break }
        }
        $level = 'bad'
        if (-not $origin -or $origin.Ttl -eq 1) {
            $verdict = "Se pierden paquetes ($fLoss %) en tu propia red"
            $detail += 'Los paquetes ya se pierden entre tu PC y el router. Por Wi-Fi: acércate al router, usa la banda de 5 GHz o, mejor, un cable. Por cable: prueba otro cable u otro puerto y reinicia el router.'
        } elseif ($origin.Ttl -le 4 -or $origin.Private) {
            $verdict = "Se pierden paquetes ($fLoss %) en tu operador"
            $detail += "Tu red de casa está bien, pero la pérdida empieza en el salto $($origin.Ttl) ($(& $label $origin)), que ya es de tu operador. Si se repite en días y horas distintas, llama a tu operador con este resultado."
        } else {
            $verdict = "Se pierden paquetes ($fLoss %) lejos de tu casa"
            $detail += "Tu red y tu operador están bien: la pérdida empieza en el salto $($origin.Ttl) ($(& $label $origin)), ya en internet o cerca del servidor. No depende de ti. Si te pasa a menudo con esta región, aquí es donde una app tipo ExitLag sí puede ayudar, porque usa otra ruta."
        }
    } else {
        $verdict = "Ruta sana: llegas a $name sin perder paquetes ($fAvg ms)"
        $r1 = @($out | Where-Object { $_.Ttl -eq 1 -and $null -ne $_.Avg }) | Select-Object -First 1
        if ($r1 -and $r1.Avg -ge 8) { $level = 'warn'; $detail += "Tu router tarda $($r1.Avg) ms en contestar. Por cable debería ser 1-2 ms; por Wi-Fi es normal algo más. Si vas por cable, reinicia el router." }
        $prev = 0.0; $best = $null; $jump = 0.0
        foreach ($h in @($out | Where-Object { $null -ne $_.Avg })) { $j = $h.Avg - $prev; if ($j -gt $jump -and $h.Ttl -gt 1) { $jump = $j; $best = $h }; $prev = [math]::Max($prev, $h.Avg) }
        if ($best -and $jump -ge 25) { $detail += "El mayor aumento (+$([math]::Round($jump)) ms) aparece en el salto $($best.Ttl) ($(& $label $best)): suele ser el tramo largo hasta otro país o hasta la red del juego. Es normal y no depende de ti." }
        if (@($out | Where-Object { -not $_.Dest -and $_.Loss -ge 10 }).Count) { $detail += 'Algunos saltos intermedios no contestan a todos los pings: es normal (los routers de internet dan poca prioridad a los pings) y no afecta a tu partida, porque al destino llega todo.' }
        if ($level -eq 'ok') { $detail += 'Con una ruta así, una app tipo ExitLag apenas te mejoraría el ping.' }
    }
    return @{ Rows = $out; Verdict = $verdict; Level = $level; Detail = ($detail -join "`n`n"); Target = $name; Via = $(if ($reach) { 'ping' } else { 'tcp' }) }
}











# ---------- Informe del PC ----------
function Export-Report {
    $f = $script:Facts; $L = New-Object System.Collections.Generic.List[string]
    $L.Add("INFORME DE MIKI TWEAKS $AppVersion  ·  $(Get-Date -Format 'dd/MM/yyyy HH:mm')"); $L.Add('=' * 70)
    $L.Add("Equipo: $($f.Maker) $($f.Model)  ·  $($f.OS)")
    $L.Add("Procesador: $($f.CPU) ($($f.Cores) núcleos / $($f.Threads) hilos)")
    $L.Add("Gráfica: $($f.GPU)  ·  Driver $(if ($f.NvDriver) { $f.NvDriver } else { $f.GPUDriver })")
    $L.Add("RAM: $($f.RamGB) GB $($f.RamType) ($($f.RamModules)x$($f.RamModGB) GB a $($f.RamSpeed) MT/s)")
    $L.Add("Pantalla principal: $($f.MainHz) Hz  ·  Plan de energía: $($f.PowerPlan)")
    $L.Add("BIOS: $($f.BiosVersion) ($($f.BiosDate))  ·  Placa: $($f.Board)")
    foreach ($d in @($f.Disks)) { $L.Add("Disco: $($d.Name) $($d.SizeGB) GB · $($d.Health) · desgaste $($d.Wear) % · $($d.Temp) °C") }
    if ($f.BatteryHealth) { $L.Add("Batería: salud $($f.BatteryHealth) % · $($f.BatteryCycles) ciclos") }
    if ($f.BootSeconds) { $L.Add("Arranque de Windows: $($f.BootSeconds) s") }
    $L.Add(''); $L.Add("PUNTUACIÓN: $(Get-Score) / 100"); $L.Add('')
    $L.Add('JUEGOS'); foreach ($g in @($f.Games)) { $L.Add("  $($GameDefById[$g.Id].Name): $($g.Paths[0])") }
    $L.Add(''); $L.Add('PERIFÉRICOS'); foreach ($d in @($f.Peripherals)) { $b = Get-DeviceBrand $d; $L.Add("  $($d.Name) · $($d.Kinds -join '+') · $($d.Bus)$(if ($b) { ' · ' + $b[0] })") }
    $L.Add(''); $L.Add('DIAGNÓSTICO'); foreach ($d in $script:Diags) { $L.Add("  [$($d.Level)] $($d.Title)") }
    $L.Add(''); $L.Add('AJUSTES')
    foreach ($t in ($script:Tweaks | Sort-Object Category)) { $L.Add(("  [{0}] {1,-10} {2}{3}" -f $(if ($t.Applied) { 'X' } else { ' ' }), $t.Category, $t.Name, $(if ($t.Tier -eq 'Opcional') { ' (opcional)' } else { '' }))) }
    $file = Join-Path ([Environment]::GetFolderPath('Desktop')) ("Informe Miki Tweaks {0}.txt" -f (Get-Date -Format 'yyyy-MM-dd HHmm'))
    [IO.File]::WriteAllLines($file, $L, (New-Object Text.UTF8Encoding($true)))
    Log "✓ Informe guardado: $file"
    Show-AppToast 'Informe guardado en el escritorio'
    Start-Process notepad.exe "`"$file`""
}

# ---------- Temas de color, avisos dentro de la app y estado lateral ----------
# Acento (color plano), fondo suave para chips y color del texto encima del acento
$AccentThemes = [ordered]@{
    'Naranja' = @('#FF6A2B', '#2B140A', '#000000'); 'Lima'    = @('#CBF24A', '#22270F', '#000000')
    'Azul'    = @('#5B9DFF', '#14213A', '#0B0B0C'); 'Rojo'    = @('#FF5A60', '#2D1416', '#0B0B0C')
    'Violeta' = @('#A48BFF', '#211C38', '#0B0B0C'); 'Blanco'  = @('#E8E8EA', '#1E1E1E', '#0B0B0C')
}


# ---------- Benchmark (PresentMon de Intel) ----------
$BenchFile = Join-Path $DataDir 'benchmarks.json'
$ToolsDir  = Join-Path $DataDir 'tools'
$PmPath    = Join-Path $ToolsDir 'PresentMon.exe'
function Get-BenchRuns { try { if (Test-Path $BenchFile) { return @((Get-Content $BenchFile -Raw -Encoding UTF8 | ConvertFrom-Json)) } } catch {}; return @() }
function Save-BenchRuns($runs) { (ConvertTo-Json -InputObject @($runs) -Depth 6) | Set-Content -Path $BenchFile -Encoding UTF8 }

$BenchAnalyze = {
    param($csv)
    $inv = [Globalization.CultureInfo]::InvariantCulture
    $rows = @(Import-Csv $csv)
    if ($rows.Count -lt 30) { return @{ Error = 'Se registraron muy pocos fotogramas. ¿Estaba el juego en primer plano y en partida?' } }
    $cols = @($rows[0].PSObject.Properties.Name)
    if ($cols -contains 'SwapChainAddress') { $rows = @(($rows | Group-Object SwapChainAddress | Sort-Object Count -Descending | Select-Object -First 1).Group) }
    function Col($names) { foreach ($n in $names) { if ($cols -contains $n) { return $n } }; return $null }
    function Nums($name) {
        $l = New-Object System.Collections.Generic.List[double]
        if ($name) { foreach ($r in $rows) { $v = 0.0; if ([double]::TryParse("$($r.$name)", [Globalization.NumberStyles]::Float, $inv, [ref]$v) -and $v -gt 0) { $l.Add($v) } } }
        return , $l
    }
    $ft = Nums (Col @('MsBetweenPresents', 'FrameTime', 'MsBetweenAppStart'))
    if ($ft.Count -lt 30) { return @{ Error = 'PresentMon no devolvió tiempos de fotograma válidos.' } }
    $s = @($ft | Sort-Object); $n = $s.Count
    $mean = ($ft | Measure-Object -Average).Average
    function Pct($p) { $i = [math]::Min($n - 1, [math]::Max(0, [int][math]::Ceiling($p * $n) - 1)); return $s[$i] }
    $med = Pct 0.5
    $var = 0.0; foreach ($x in $ft) { $var += ($x - $mean) * ($x - $mean) }; $sd = [math]::Sqrt($var / $n)
    $lim = [math]::Max(2.5 * $med, $med + 8)
    $stut = 0; foreach ($x in $ft) { if ($x -gt $lim) { $stut++ } }
    $dur = ($ft | Measure-Object -Sum).Sum / 1000
    $gpu = Nums (Col @('MsGPUBusy', 'GPUBusy'))
    $lat = Nums (Col @('DisplayLatency', 'MsUntilDisplayed'))
    $inp = Nums (Col @('MsAllInputToPhotonLatency', 'AllInputToPhotonLatency'))
    $pcl = Nums (Col @('MsPCLatency'))
    $pmCol = Col @('PresentMode')
    $mode = if ($pmCol) { "$(($rows | Group-Object $pmCol | Sort-Object Count -Descending | Select-Object -First 1).Name)" } else { '' }
    $pts = New-Object System.Collections.Generic.List[double]; $bk = [math]::Max(1, [int][math]::Ceiling($ft.Count / 240))
    for ($i = 0; $i -lt $ft.Count; $i += $bk) { $mx = 0.0; for ($j = $i; $j -lt [math]::Min($ft.Count, $i + $bk); $j++) { if ($ft[$j] -gt $mx) { $mx = $ft[$j] } }; $pts.Add([math]::Round($mx, 2)) }
    return @{
        Frames = $n; Seconds = [math]::Round($dur); AvgFps = [math]::Round(1000 / $mean, 1)
        Low1 = [math]::Round(1000 / (Pct 0.99), 1); Low01 = [math]::Round(1000 / (Pct 0.999), 1)
        AvgFt = [math]::Round($mean, 2); P99Ft = [math]::Round((Pct 0.99), 2); Sd = [math]::Round($sd, 2)
        StutPerMin = [math]::Round($stut / [math]::Max(0.1, $dur / 60), 1)
        GpuBound = $(if ($gpu.Count) { [math]::Round(100 * (($gpu | Measure-Object -Average).Average) / $mean) } else { $null })
        Latency = $(if ($lat.Count) { [math]::Round(($lat | Measure-Object -Average).Average, 1) } else { $null })
        InputLat = $(if ($pcl.Count) { [math]::Round(($pcl | Measure-Object -Average).Average, 1) } elseif ($inp.Count -ge 10) { [math]::Round(($inp | Measure-Object -Average).Average, 1) } else { $null })
        PresentMode = $mode; Graph = $pts.ToArray()
    }
}
$BenchWork = {
    param($sync, $pm, $exes, $seconds, $csv, $analyzeText)
    $names = @($exes | ForEach-Object { [IO.Path]::GetFileNameWithoutExtension($_) })
    $sync.State = 'wait'
    while (-not $sync.Cancel -and -not (Get-Process -Name $names -ErrorAction SilentlyContinue)) { Start-Sleep -Milliseconds 500 }
    if ($sync.Cancel) { return @{ Cancelled = $true } }
    $sync.State = 'countdown'
    for ($i = 10; $i -gt 0; $i--) { if ($sync.Cancel) { return @{ Cancelled = $true } }; $sync.Count = $i; Start-Sleep -Seconds 1 }
    Remove-Item $csv -ErrorAction SilentlyContinue
    $a = @(); foreach ($e in $exes) { $a += '--process_name'; $a += "`"$e`"" }
    $a += @('--output_file', "`"$csv`"", '--timed', "$seconds", '--terminate_after_timed', '--stop_existing_session', '--session_name', 'MikiTweaks', '--no_console_stats')
    $sync.State = 'capture'; $sync.Start = Get-Date
    $p = Start-Process -FilePath $pm -ArgumentList $a -PassThru -WindowStyle Hidden
    while (-not $p.HasExited) { if ($sync.Cancel) { try { $p.Kill() } catch {}; return @{ Cancelled = $true } }; Start-Sleep -Milliseconds 300 }
    if (-not (Test-Path $csv)) { return @{ Error = 'PresentMon no guardó datos. Comprueba que el juego estaba abierto y en primer plano; algún anticheat puede bloquear la medición.' } }
    $sync.State = 'analyze'
    try { return (& ([scriptblock]::Create($analyzeText)) $csv) } catch { return @{ Error = $_.Exception.Message } }
}
$PmDownloadWork = {
    param($dir)
    $r = @{}
    try {
        $ProgressPreference = 'SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $rel = Invoke-RestMethod 'https://api.github.com/repos/GameTechDev/PresentMon/releases/latest' -Headers @{ 'User-Agent' = 'MikiTweaks' } -TimeoutSec 30
        $asset = @($rel.assets | Where-Object { $_.name -match '^PresentMon-[\d\.]+-x64\.exe$' }) | Select-Object -First 1
        if (-not $asset) { $r.Error = 'no encontré la versión de consola en GitHub'; return $r }
        $tmp = Join-Path $dir 'PresentMon.download'
        Invoke-WebRequest $asset.browser_download_url -OutFile $tmp -UseBasicParsing -TimeoutSec 120
        $sig = Get-AuthenticodeSignature $tmp
        if ($sig.Status -ne 'Valid' -or "$($sig.SignerCertificate.Subject)" -notmatch '^CN=Intel Corporation,') { Remove-Item $tmp -Force; $r.Error = 'la firma digital no es de Intel; descarga descartada por seguridad'; return $r }
        Move-Item $tmp (Join-Path $dir 'PresentMon.exe') -Force
        $r.Version = "$($rel.tag_name)"
    } catch { $r.Error = $_.Exception.Message }
    return $r
}

function Format-Num($v, $fmt = '0') { if ($null -eq $v -or "$v" -eq '') { return '—' }; return ([double]$v).ToString($fmt) }


# ---------- Compartir el resultado del Benchmark como imagen ----------
function Export-BenchShare {
    $sh = $script:BenchShare; if (-not $sh) { return }
    $base = $sh.Base; $now = $sh.Now
    $acc = Get-WebAccent
    $sign = { param($v) if ($null -eq $v) { '-' } else { ('{0}{1:0.#} %' -f $(if ($v -ge 0) { '+' } else { '' }), $v) } }
    $num = { param($v, $f) if ($null -eq $v -or "$v" -eq '') { '-' } else { ([double]$v).ToString($f) } }
    $big = if ($null -ne $sh.FpsP) { (& $sign $sh.FpsP) + ' FPS' } else { 'Antes y después' }
    $bigCol = if ($null -eq $sh.FpsP -or $sh.FpsP -ge 0) { $acc } else { '#FFEF6F6F' }
    $sub = if ($null -ne $sh.LowP) { "$(& $sign $sh.LowP) en los mínimos (1 % más bajo)" } else { '' }
    $game = if ($GameDefById.ContainsKey("$($sh.Game)")) { $GameDefById["$($sh.Game)"].Name } else { "$($sh.Game)" }
    $f = $script:Facts
    $pc = (@(("$($f.CPU)" -replace '\(R\)|\(TM\)|CPU|Processor|\d+-Core|@.*$', '' -replace '\s+', ' ').Trim(), ("$($f.GPU)" -replace '^(NVIDIA|AMD|Intel\(R\))\s+', '' -replace '\s+GPU$', '' -replace '\s+', ' ').Trim()) | Where-Object { $_ }) -join '  ·  '
    $row = { param($label, $a, $b, $fmt, $higherBetter)
        $p = if ($null -eq $a -or $null -eq $b -or "$a" -eq '' -or "$b" -eq '' -or [double]$a -eq 0) { $null } else { 100 * ([double]$b - [double]$a) / [double]$a }
        $col = if ($null -eq $p -or [math]::Abs($p) -lt 1.5) { '#FFA0A0A7' } elseif (($p -gt 0) -eq $higherBetter) { '#FF4CC38A' } else { '#FFEF6F6F' }
        "<Grid Margin=`"0,14,0,0`"><Grid.ColumnDefinitions><ColumnDefinition Width=`"*`"/><ColumnDefinition Width=`"190`"/><ColumnDefinition Width=`"190`"/><ColumnDefinition Width=`"170`"/></Grid.ColumnDefinitions><TextBlock Text=`"$(Esc $label)`" FontSize=`"30`" Foreground=`"#FFC8C8CD`"/><TextBlock Grid.Column=`"1`" Text=`"$(& $num $a $fmt)`" FontSize=`"30`" Foreground=`"#FFA0A0A7`" TextAlignment=`"Right`"/><TextBlock Grid.Column=`"2`" Text=`"$(& $num $b $fmt)`" FontSize=`"30`" FontWeight=`"SemiBold`" Foreground=`"#FFEDEDEF`" TextAlignment=`"Right`"/><TextBlock Grid.Column=`"3`" Text=`"$(& $sign $p)`" FontSize=`"30`" FontWeight=`"SemiBold`" Foreground=`"$col`" TextAlignment=`"Right`"/></Grid>"
    }
    $rows = (& $row 'FPS medios' $base.AvgFps $now.AvgFps '0' $true) + (& $row '1 % más bajo' $base.Low1 $now.Low1 '0' $true) + (& $row 'Tirones por minuto' $base.StutPerMin $now.StutPerMin '0.#' $false)
    if ($null -ne $sh.Lat0 -and $null -ne $sh.Lat1) { $rows += (& $row 'Latencia (ms)' $sh.Lat0 $sh.Lat1 '0.0' $false) }
    $el = New-El @"
<Border {NS} Width="1080" Height="1080" Background="#FF0F0F11" Padding="80,72">
 <DockPanel>
  <StackPanel DockPanel.Dock="Top" Orientation="Horizontal">
   <Image x:Name="Lg" Width="76" Height="76"/>
   <StackPanel Margin="22,0,0,0" VerticalAlignment="Center">
    <TextBlock Text="Miki Tweaks" FontSize="34" FontWeight="SemiBold" Foreground="#FFEDEDEF"/>
    <TextBlock Text="$(Esc $game)  ·  antes y después de optimizar" FontSize="24" Foreground="#FF8E8E95"/>
   </StackPanel>
  </StackPanel>
  <TextBlock DockPanel.Dock="Bottom" Text="Medido con el Benchmark de Miki Tweaks (PresentMon de Intel)  ·  $(Get-Date -Format 'dd/MM/yyyy')" FontSize="21" Foreground="#FF5F5F66" Margin="0,30,0,0" TextWrapping="Wrap"/>
  <StackPanel VerticalAlignment="Center">
   <TextBlock Text="$(Esc $big)" FontSize="128" FontWeight="Bold" Foreground="$bigCol"/>
   <TextBlock Text="$(Esc $sub)" FontSize="34" Foreground="#FFC8C8CD" Margin="4,0,0,40"/>
   <Grid Margin="0,0,0,4"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="190"/><ColumnDefinition Width="190"/><ColumnDefinition Width="170"/></Grid.ColumnDefinitions>
    <TextBlock Grid.Column="1" Text="Antes" FontSize="22" Foreground="#FF5F5F66" TextAlignment="Right"/><TextBlock Grid.Column="2" Text="Después" FontSize="22" Foreground="#FF5F5F66" TextAlignment="Right"/><TextBlock Grid.Column="3" Text="Cambio" FontSize="22" Foreground="#FF5F5F66" TextAlignment="Right"/>
   </Grid>
   $rows
   <TextBlock Text="$(Esc $pc)" FontSize="22" Foreground="#FF76767D" Margin="0,40,0,0" TextTrimming="CharacterEllipsis"/>
  </StackPanel>
 </DockPanel>
</Border>
"@
    try { $img = New-Object Windows.Media.Imaging.BitmapImage; $img.BeginInit(); $img.CacheOption = 'OnLoad'; $img.UriSource = New-Object Uri (Join-Path $DataDir 'logo.png'); $img.EndInit(); $el.FindName('Lg').Source = $img } catch {}
    $el.Measure((New-Object Windows.Size 1080, 1080)); $el.Arrange((New-Object Windows.Rect 0, 0, 1080, 1080)); $el.UpdateLayout()
    $rtb = New-Object Windows.Media.Imaging.RenderTargetBitmap(1080, 1080, 96, 96, [Windows.Media.PixelFormats]::Pbgra32); $rtb.Render($el)
    $dir = Join-Path ([Environment]::GetFolderPath('MyPictures')) 'Miki Tweaks'; New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $file = Join-Path $dir ("Resultado $game $(Get-Date -Format 'yyyy-MM-dd HHmm').png" -replace '[\\/:*?"<>|]', '')
    $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder; $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($rtb))
    $fs = [IO.File]::Create($file); try { $enc.Save($fs) } finally { $fs.Close() }
    try { [Windows.Clipboard]::SetImage($rtb) } catch {}
    Log "Imagen del resultado guardada: $file"
    Show-AppToast 'Imagen guardada en Imágenes > Miki Tweaks y copiada: pégala en Discord o súbela a TikTok o Instagram.' 'ok'
    try { Start-Process explorer.exe "/select,`"$file`"" } catch {}
    return $file
}



# ---------- Modos (interfaz) ----------



$ModesSectionText = @('Modos', 'Cambia el PC entero de un clic según lo que vayas a hacer. Puedes volver a cualquier modo cuando quieras.')

# ---------- Navegación ----------
function Get-GameCats { @(@($script:Facts.Games) | ForEach-Object { $_.Id }) }
function Get-Categories { @(Get-GameCats) + @('Windows', 'Limpieza', 'Red', 'Inicio') }
$SysNav = @(
    @{ Key = 'Windows'; Label = 'Windows'; Glyph = '&#xE770;' },
    @{ Key = 'Limpieza'; Label = 'Limpieza'; Glyph = '&#xE74D;' },
    @{ Key = 'Red'; Label = 'Red'; Glyph = '&#xE839;' },
    @{ Key = 'Inicio'; Label = 'Inicio de Windows'; Glyph = '&#xE768;' })

function Get-SectionText($key) {
    if ($key -eq 'modos') { return $ModesSectionText }
    if ($key -eq 'monitor') { return @('Rendimiento en vivo', 'Procesador, gráfica, temperatura, memoria y conexión en tiempo real.') }
    if ($key -eq 'ajustes') { return @('Ajustes', 'Seguridad, perfiles para llevar tu configuración a otro PC y datos de la app.') }
    if ($key -eq 'perifericos') { return @('Periféricos', 'Tu ratón, teclado, mandos y audio: marca, software oficial, firmware y test de polling rate.') }
    if ($key -eq 'salud') { return @('Salud del PC', 'BIOS, discos, batería y arranque de Windows, más una reparación del sistema con las herramientas de Microsoft.') }
    if ($key -eq 'benchmark') { return @('Benchmark', 'Mide FPS, estabilidad y latencia con PresentMon de Intel, y compara antes y después de aplicar los ajustes.') }
    if ($key -eq 'actualizaciones') { return @('Actualizaciones', 'El driver de tu gráfica y las actualizaciones de Windows, comprobados en directo cada vez que abres la app.') }
    if ($key -eq 'cache') { return @('Caché y temporales', 'Libera espacio borrando lo que Windows, los drivers y los juegos acumulan y ya no necesitan.') }
    if ($key -eq 'Limpieza') { return @('Limpieza de Windows', 'Quita lo que Windows trae y no necesitas para jugar. Nunca se tocan Xbox, Microsoft Store, Defender, Windows Update ni las funciones de desarrollo (Hyper-V, WSL, Docker).') }
    $f = $script:Facts
    if ($GameDefById.ContainsKey($key)) {
        $g = @($f.Games) | Where-Object { $_.Id -eq $key } | Select-Object -First 1
        $sub = if ($key -eq 'fortnite') { 'Cierra Fortnite antes de aplicar sus ajustes; se guarda una copia de tu configuración original.' } else { "Instalado en $(Split-Path $g.Paths[0])" }
        return @($GameDefById[$key].Name, $sub)
    }
    switch ($key) {
        'resumen'  { @('Inicio', "$($f.Maker) $($f.Model)  ·  $($f.OS)  ·  $(Get-ProfileText (Get-UseProfile))") }
        'Windows'  { @('Windows', ("$($f.OS)  $([char]0xB7)  " + 'Ajustes del sistema que ayudan a todos tus juegos. Tus planes de energía no se modifican.')) }
        'Red'      { @('Red', "$($f.NicDesc)  ·  $($f.NicSpeed)") }
        'Inicio'   { @('Inicio de Windows', 'Programas que arrancan al encender. Medal y Riot Vanguard no aparecen: siguen como siempre.') }
        'registro' { @('Registro', 'Todo lo que ha hecho la app en esta sesión.') }
        'historial' { @('Historial', 'Cada vez que aplicas cambios queda una tanda con fecha. Puedes deshacer una tanda concreta sin tocar las demás.') }
    }
}

# Menú de 5 entradas; cada una agrupa secciones que se muestran como pestañas (las claves de sección no cambian)
function Get-NavGroups {
    $sys = @($SysNav | Where-Object { $k = $_.Key; $k -notin 'Limpieza', 'Red' -and ($script:Tweaks | Where-Object Category -eq $k) } | ForEach-Object { @{ Key = $_.Key; Label = $(if ($_.Key -eq 'Windows') { 'General' } else { $_.Label }) } })
    $games = @(@(Get-GameCats) | ForEach-Object { @{ Key = $_; Label = $GameDefById[$_].Name } })
    @(
        @{ Key = 'g-inicio'; Label = 'Inicio'; Glyph = '&#xE80F;'; Tabs = @(@{ Key = 'resumen'; Label = 'Resumen' }) },
        @{ Key = 'g-juegos'; Label = 'Juegos'; Glyph = '&#xE7FC;'; Tabs = $games + @(@{ Key = 'modos'; Label = 'Modos' }, @{ Key = 'benchmark'; Label = 'Benchmark' }) },
        @{ Key = 'g-windows'; Label = 'Windows'; Glyph = '&#xE770;'; Tabs = $sys + @(@{ Key = 'cache'; Label = "Cach$([char]0xE9) y temporales" }, @{ Key = 'actualizaciones'; Label = 'Actualizaciones' }) },
        @{ Key = 'g-limpieza'; Label = 'Limpieza'; Glyph = '&#xE74D;'; Tabs = @(@{ Key = 'Limpieza'; Label = 'Limpieza' }) },
        @{ Key = 'g-red'; Label = 'Red'; Glyph = '&#xE839;'; Tabs = @(@{ Key = 'Red'; Label = 'Red' }) },
        @{ Key = 'g-herramientas'; Label = 'Herramientas'; Glyph = '&#xE90F;'; Tabs = @(@{ Key = 'monitor'; Label = 'Rendimiento en vivo' }, @{ Key = 'perifericos'; Label = "Perif$([char]0xE9)ricos" }, @{ Key = 'salud'; Label = 'Salud del PC' }) },
        @{ Key = 'g-ajustes'; Label = 'Ajustes'; Glyph = '&#xE713;'; Tabs = @(@{ Key = 'ajustes'; Label = 'Ajustes' }, @{ Key = 'historial'; Label = 'Historial' }, @{ Key = 'registro'; Label = 'Registro' }) }
    )
}
# Recomendados sin aplicar de una sección (solo las categorías de ajustes tienen)
function Get-PendCount($key) { @($script:Tweaks | Where-Object { $_.Category -eq $key -and $_.Tier -eq 'Recomendado' -and -not $_.Applied }).Count }




# Muestra la pestaña que se vio por última vez en esa entrada del menú (o la primera)





# ---------- Cambios pendientes ----------


# ---------- Historial de cambios ----------
$HistoryFile = Join-Path $DataDir 'historial.json'
function Get-ChangeHistory { try { if (Test-Path $HistoryFile) { return @(Get-Content $HistoryFile -Raw -Encoding UTF8 | ConvertFrom-Json | ForEach-Object { $_ }) } } catch {}; return @() }
function Add-ChangeHistory($label, $items) {
    $arr = @(foreach ($x in $items) { $x })
    if (-not $arr.Count) { return }
    $h = @(Get-ChangeHistory) + @([pscustomobject]@{ Id = [guid]::NewGuid().ToString(); Date = (Get-Date).ToString('yyyy-MM-dd HH:mm'); Label = $label; Items = $arr })
    if ($h.Count -gt 60) { $h = @($h[($h.Count - 60)..($h.Count - 1)]) }
    try { (ConvertTo-Json -InputObject @($h) -Depth 5) | Set-Content -Path $HistoryFile -Encoding UTF8 } catch {}
}


# ---------- Aplicar ----------


# ---------- Escaneo ----------




# ---------- Perfil de uso: cómo cambia las recomendaciones ----------
function Apply-UseProfileToCatalog {
    $p = Get-UseProfile; if (-not $p) { return }
    $gameIds = @($GameDefById.Keys)
    $gamingWin = @('win_gamemode', 'win_mmcss', 'win_timer', 'win_hags', 'win_gamedvr', 'win_mouse', 'win_windowedopt', 'win_hvci', 'win_vbs', 'adv_nvshadercache')
    foreach ($t in $script:Tweaks) {
        if (-not (Test-Gamer $p) -and $t.Tier -eq 'Recomendado' -and ($gameIds -contains $t.Category -or $gamingWin -contains $t.Id)) {
            $t.Tier = 'Opcional'; $t.Why = "$($t.Why)  ·  opcional: en tu perfil no juegas"
        }
        if (@($p.Uses) -contains 'creacion' -and $t.Id -eq 'win_powerthrottle') {
            $t.Tier = 'Recomendado'; $t.Why = 'Tu perfil: creas contenido (OBS, editores y renders no se frenan en segundo plano)'
        }
        if (($p.Priority -eq 'silencio' -or ($p.Type -eq 'portatil' -and $p.Battery -eq 'bateria')) -and $t.Id -eq 'fn_fpscap') {
            $t.Tier = 'Recomendado'; $t.Why = "$($t.Why)  ·  tu perfil prioriza $(if ($p.Type -eq 'portatil') { 'batería y temperatura' } else { 'silencio y temperatura' })"
        }
    }
}

# ---------- Asistente: tipo de equipo y uso ----------

function Get-SetupSteps { $s = @('tipo', 'uso', 'prioridad'); if ($script:Wiz.Type -eq 'portatil') { $s += 'bateria' }; $s += 'resumen'; return $s }
function Get-WizProfile { $w = $script:Wiz; return @{ Type = $w.Type; Uses = @($w.Uses); Priority = $w.Priority; Battery = $(if ($w.Type -eq 'portatil') { $w.Battery } else { '' }) } }
function Get-WizRecommendedMode {
    $p = Get-WizProfile
    if ($p.Type -eq 'sobremesa' -and $p.Priority -eq 'silencio') { return 'silencio' }
    $onlyGames = -not (@($p.Uses) | Where-Object { $_ -notin @('competitivo', 'casual') })
    if ($onlyGames -and $p.Priority -eq 'rendimiento' -and -not ($p.Type -eq 'portatil' -and $p.Battery -eq 'bateria')) { return 'juego' }
    return 'trabajo'
}

# ======================= Interfaz web (WebView2) =======================
# Nueva interfaz en HTML (carpeta ui) dentro de una ventana WPF con WebView2. La lógica es la de siempre;
# aquí solo cambia lo que se ve.
# La página manda {cmd, ...} con postMessage; PowerShell contesta con mensajes {type, ...} (Send-Web).
$WebOrigin = 'https://app.miki-tweaks.example/'
# ---------- Archivos de la interfaz ----------
# La página (ui/) va empaquetada dentro de este mismo script ($WebUiPack, al final): así la actualización sigue siendo de un solo archivo con su huella.
# Las DLL de WebView2 (firmadas por Microsoft) van en la carpeta lib del ZIP. Si faltan (por ejemplo, al actualizar desde la 10.x),
# se bajan del paquete oficial de NuGet. En los dos casos solo se usan si su huella SHA-256 es exactamente la de aquí.
$WebLibUrl = 'https://www.nuget.org/api/v2/package/Microsoft.Web.WebView2/1.0.4370.26'
$WebLibArch = switch ("$env:PROCESSOR_ARCHITECTURE") { 'ARM64' { 'arm64' } 'x86' { 'x86' } default { 'x64' } }
$WebLibFiles = [ordered]@{
    'Microsoft.Web.WebView2.Core.dll' = @{ Zip = 'lib/net462/Microsoft.Web.WebView2.Core.dll'; Sha = '43319ABB99F77A74CC7E05C987E8E3DC9029BFD95BB2BBB9EEF61C4976998313' }
    'Microsoft.Web.WebView2.Wpf.dll'  = @{ Zip = 'lib/net462/Microsoft.Web.WebView2.Wpf.dll'; Sha = 'BACBC2252B260D20329B8BEDC09390E61DF21B7E8AEF3FC1411862D86DDBAE03' }
    'WebView2Loader.dll'              = @{ Zip = "runtimes/win-$WebLibArch/native/WebView2Loader.dll"; Sha = @{ x64 = '37996D81F0F3A13E93549F74F722FCE25D70B00E93E4A470C34B75D7231BFD1D'; arm64 = '048DF2F5366A771B8B358BE6D0180B7F663F0C5FCC5AB61B5C78888E97408D13'; x86 = '1E6A7D2B10B407073E2F8A9D984E1148D31587E6A9E4617C4148E3D4217E9F61' }[$WebLibArch] }
}
function Test-WebLib($dir) {
    if (-not $dir) { return $false }
    foreach ($k in $WebLibFiles.Keys) { $f = Join-Path $dir $k; if (-not (Test-Path $f) -or (Get-FileHash $f -Algorithm SHA256).Hash -ne $WebLibFiles[$k].Sha) { return $false } }
    return $true
}
function Get-WebLibDir {
    # Siempre desde la carpeta de la app (solo el administrador puede escribir en ella): nadie puede cambiar las DLL que carga la app con permisos de admin
    $dst = Join-Path $AppDir 'lib'
    if (Test-WebLib $dst) { return $dst }
    New-Item -ItemType Directory -Force $dst | Out-Null
    foreach ($d in @($env:MT_REPO, $PSScriptRoot) | Where-Object { $_ }) {
        $src = Join-Path $d 'lib'
        if ((Join-Path $src '.') -ne (Join-Path $dst '.') -and (Test-WebLib $src)) { foreach ($k in $WebLibFiles.Keys) { Copy-Item (Join-Path $src $k) (Join-Path $dst $k) -Force }; if (Test-WebLib $dst) { return $dst } }
    }
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        Log 'Descargando los componentes de WebView2 (paquete oficial de Microsoft en NuGet)...'
        $wc = New-Object Net.WebClient; $bytes = $wc.DownloadData($WebLibUrl)
        Add-Type -AssemblyName System.IO.Compression
        $zip = New-Object IO.Compression.ZipArchive((New-Object IO.MemoryStream(, $bytes)), [IO.Compression.ZipArchiveMode]::Read)
        foreach ($k in $WebLibFiles.Keys) {
            $e = $zip.GetEntry($WebLibFiles[$k].Zip); if (-not $e) { throw "el paquete no trae $($WebLibFiles[$k].Zip)" }
            $ms = New-Object IO.MemoryStream; $s = $e.Open(); $s.CopyTo($ms); $s.Dispose(); $b = $ms.ToArray()
            $h = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($b)) -replace '-', ''
            if ($h -ne $WebLibFiles[$k].Sha) { throw "huella incorrecta en $k" }   # se comprueba antes de escribir nada
            [IO.File]::WriteAllBytes((Join-Path $dst $k), $b)
        }
        $zip.Dispose()
    } catch { Write-CrashLog $_ 'descargar WebView2' }
    if (Test-WebLib $dst) { return $dst }
    return $null
}
function Get-WebUiDir {
    foreach ($d in @($env:MT_REPO, $PSScriptRoot) | Where-Object { $_ }) { $p = Join-Path $d 'ui'; if (Test-Path (Join-Path $p 'index.html')) { return $p } }   # desarrollo: la carpeta ui del repo
    if (-not $WebUiPack) { return $null }
    $bytes = [Convert]::FromBase64String(($WebUiPack -replace '\s', ''))
    $h = ([BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($bytes)) -replace '-', '').Substring(0, 12)
    $dir = Join-Path $AppDir "ui-$h"
    if (-not (Test-Path (Join-Path $dir 'index.html'))) {
        Get-ChildItem $AppDir -Directory -Filter 'ui-*' -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue   # las de versiones anteriores
        Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
        $zip = New-Object IO.Compression.ZipArchive((New-Object IO.MemoryStream(, $bytes)), [IO.Compression.ZipArchiveMode]::Read)
        $tmp = "$dir.tmp"; Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
        [IO.Compression.ZipFileExtensions]::ExtractToDirectory($zip, $tmp); $zip.Dispose()
        Move-Item $tmp $dir
    }
    return $dir
}
function Send-Web($obj) {
    if (-not $script:WebCore) { return }
    try { $script:WebCore.PostWebMessageAsJson((ConvertTo-Json -InputObject $obj -Compress -Depth 8)) } catch { Write-CrashLog $_ 'web: enviar' }
}
# Lo que antes pintaba WPF ahora se manda a la página
function Show-AppToast($text, $kind = 'ok') { Send-Web @{ type = 'toast'; text = (Tr "$text"); kind = $kind } }
function Log($msg) {
    $msg = Tr "$msg"
    $line = "[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $msg
    $script:LogLines.Add($line)
    try { Add-Content -Path $LogFile -Value $line -Encoding UTF8 } catch {}
    Send-Web @{ type = 'log'; line = $msg }
    DoEvents
}
function Update-NextSteps { }
function Update-SideStatus { }
function Update-ModeChip { Send-WebModes }
function Build-WelcomeModes { }

# ---------- Estado de los ajustes ----------
function Test-WebLocked($t) { $t.Applied -and -not $t.HasBackup }
function Reset-WebWants([bool]$Preselect) {
    foreach ($t in $script:Tweaks) {
        $want = if ($t.Applied) { $true } elseif ($Preselect -and $t.Tier -eq 'Recomendado') { $true } else { $false }
        if ($t.PSObject.Properties['Want']) { $t.Want = $want } else { $t | Add-Member -NotePropertyName Want -NotePropertyValue $want }
    }
}
function Get-Score([switch]$Projected) {
    $tot = 0.0; $got = 0.0
    foreach ($t in @($script:Tweaks | Where-Object Tier -eq 'Recomendado')) {
        $w = $Weights[$t.Impact]; if ($t.Category -eq 'Inicio') { $w = 0.5 }
        $tot += $w
        $on = if ($Projected) { [bool]$t.Want } else { $t.Applied }
        if ($on) { $got += $w }
    }
    $warn = @($script:Diags | Where-Object { $_.Level -eq 'warn' }).Count
    if ($tot -eq 0) { return 100 }
    return [int][math]::Round([math]::Max(0, 100 * $got / $tot - 5 * $warn))
}
function Get-WebChanges { @($script:Tweaks | Where-Object { -not (Test-WebLocked $_) -and ([bool]$_.Want -ne [bool]$_.Applied) }) }
function ConvertTo-WebTweak($t) {
    [ordered]@{ id = "$($t.Id)"; cat = "$($t.Category)"; name = (Tr "$($t.Name)"); desc = (Tr "$($t.Desc)"); why = (Tr "$($t.Why)"); impact = "$($t.Impact)"
        tier = "$($t.Tier)"; applied = [bool]$t.Applied; backup = [bool]$t.HasBackup; want = [bool]$t.Want; reboot = [bool]$t.Reboot; os = "$($t.OS)" }
}
function Get-WebCategory($c) {
    $blocks = New-Object System.Collections.Generic.List[object]
    $mine = @($script:Tweaks | Where-Object { $_.Category -eq $c })
    $grp = @($mine | ForEach-Object { $_.Group } | Where-Object { $_ } | Select-Object -Unique)
    if ($grp.Count) {
        foreach ($g in $grp) { $blocks.Add(@{ title = (Tr $g); ids = @(foreach ($tier in 'Recomendado', 'Opcional') { $mine | Where-Object { $_.Group -eq $g -and $_.Tier -eq $tier } | ForEach-Object { "$($_.Id)" } }) }) }
    } else {
        foreach ($tier in 'Recomendado', 'Opcional') {
            $ids = @($mine | Where-Object { $_.Tier -eq $tier } | ForEach-Object { "$($_.Id)" })
            if ($ids.Count) { $blocks.Add(@{ title = (Tr $(if ($tier -eq 'Recomendado') { 'Recomendados' } else { 'Opcionales · tienen alguna contrapartida' })); ids = $ids }) }
        }
    }
    $tips = @()
    if ($GameDefById.ContainsKey($c)) { $tips = @($GameDefById[$c].Tips | Where-Object { $script:Facts.IsNvidia -or $_ -notmatch 'Reflex' } | ForEach-Object { Tr $_ }) }
    @{ blocks = $blocks.ToArray(); tips = $tips; tipsNote = (Tr 'Estas opciones las guarda el propio juego o tu cuenta, así que la app no las cambia por ti.') }
}
function Get-WebPending {
    $n = @(Get-WebChanges).Count
    $score = Get-Score; $proj = Get-Score -Projected
    $text = if ($n -gt 0) { "$n cambio$(if ($n -ne 1) { 's' }) pendiente$(if ($n -ne 1) { 's' }) de aplicar" } else { 'Todo al día  ·  sin cambios pendientes' }
    $heroProj = if ($n -gt 0 -and $proj -ne $score) { "Se aplicará$(if ($n -ne 1) { 'n' }) $n cambio$(if ($n -ne 1) { 's' }) y llegarías a $proj / 100. Todo se puede deshacer." } elseif ($n -gt 0) { "Se aplicará$(if ($n -ne 1) { 'n' }) $n cambio$(if ($n -ne 1) { 's' }). Todo se puede deshacer." } else { '' }
    $tabPend = @{}; $navPend = @{}
    foreach ($g in (Get-NavGroups)) {
        $sum = 0
        foreach ($tb in $g.Tabs) { $c = Get-PendCount $tb.Key; if ($c) { $tabPend[$tb.Key] = $c }; $sum += $c }
        if ($sum) { $navPend[$g.Key] = $sum }
    }
    [ordered]@{ type = 'pending'; count = $n; score = $score; projected = $proj; text = (Tr $text); heroProj = (Tr $heroProj); tabPend = $tabPend; navPend = $navPend }
}
function Get-WebModes {
    $cur = (Get-ModeState).current
    $desc = if ($cur -and $ModeDefs.ContainsKey($cur)) { (@($ModeDefs[$cur].Items) | Select-Object -First 3 | ForEach-Object { Tr $_ }) -join '  ·  ' } else { Tr 'Elige uno: cambia el plan de energía, la pantalla y lo que corre en segundo plano.' }
    @{ cur = "$cur"; desc = $desc; order = @($ModeOrder | ForEach-Object { @{ id = $_; short = (Tr $ModeDefs[$_].Short) } }) }
}
function Get-WebChip { $cur = (Get-ModeState).current; if ($cur -and $ModeDefs.ContainsKey($cur)) { Tr $ModeDefs[$cur].Name } else { $null } }
function Send-WebModes { Send-Web @{ type = 'modes'; modes = (Get-WebModes); chip = (Get-WebChip) } }
function Get-WebNextSteps {
    $steps = @()
    if ($script:DriverNewer) { $steps += @{ text = "Hay un driver nuevo para tu gráfica: $($script:DriverResult.Latest)"; sub = 'Instálalo para tener las últimas mejoras en los juegos.'; key = 'actualizaciones' } }
    if ($script:WuResult -and -not $script:WuResult.Error) {
        $need = @(@($script:WuResult.Updates) | Where-Object { -not $_.Optional }).Count
        if ($need) { $steps += @{ text = "$need actualización$(if ($need -ne 1) { 'es' }) de Windows pendiente$(if ($need -ne 1) { 's' })"; sub = 'Puedes instalarlas desde la app.'; key = 'actualizaciones' } }
    }
    if ($script:CacheSizes) {
        $all = 0L; foreach ($d in $CacheDefs) { $all += [long]$script:CacheSizes[$d.Id] }
        if ($all -ge 1GB) { $steps += @{ text = "Puedes liberar $(Format-Size $all) en temporales"; sub = 'Cachés de Windows, drivers y juegos que ya no se usan.'; key = 'cache' } }
    }
    if (@(Get-BenchRuns).Count -eq 0) { $steps += @{ text = 'Mide tus FPS'; sub = 'Haz una medición ahora y otra después de optimizar para ver la diferencia.'; key = 'benchmark' } }
    $steps += @{ text = 'Elige cómo usas el PC ahora'; sub = 'Modo Juego, Trabajo o Ahorro de batería con un clic.'; key = 'modos' }
    @($steps | Select-Object -First 3 | ForEach-Object { @{ text = (Tr $_.text); sub = (Tr $_.sub); key = $_.key } })
}
function Get-WebHome {
    $f = $script:Facts
    $score = Get-Score
    $recPend = @($script:Tweaks | Where-Object { $_.Tier -eq 'Recomendado' -and -not $_.Applied }).Count
    $active = @($script:Tweaks | Where-Object Applied).Count
    $title = if ($score -ge 90) { 'Tu PC está listo para competir' } elseif ($score -ge 70) { 'Va bien, pero aún puede rendir más' } else { 'Hay bastante margen de mejora' }
    $text = "$recPend mejora$(if ($recPend -ne 1) { 's' }) recomendada$(if ($recPend -ne 1) { 's' }) sin aplicar  ·  $active ajustes ya activos"
    $first = @($script:Tweaks | Where-Object { $_.Tier -eq 'Recomendado' -and -not $_.Applied } | Select-Object -First 1)
    $games = @(foreach ($g in @($f.Games)) {
        $pend = Get-PendCount $g.Id
        @{ id = "$($g.Id)"; name = "$($GameDefById[$g.Id].Name)"; sub = (Tr $(if ($pend) { "$pend mejora$(if ($pend -ne 1) { 's' }) pendiente$(if ($pend -ne 1) { 's' })" } else { 'Todo optimizado' })) }
    })
    $drv = if ($f.NvDriver) { "Driver $($f.NvDriver)" } else { "Driver $($f.GPUDriver)" }
    $scr = if ($f.Hybrid -and $f.dGPUHz -gt 0) { "$($f.dGPURes) · gráfica dedicada" } elseif ($f.Hybrid) { 'Pantalla del portátil (integrada)' } else { '' }
    $pwr = if ($f.OnAC) { 'Enchufado' } else { "Batería $($f.BatteryPct) %" }
    $ramSub = "$($f.RamModules)x$($f.RamModGB) GB" + $(if ($f.RamSpeed) { " · $($f.RamSpeed) MT/s" } else { '' })
    $gpuVendor = if ("$($f.GPU)" -match '^(NVIDIA|AMD)\s') { $Matches[1] } else { '' }
    $gpuShort = ("$($f.GPU)" -replace '^NVIDIA\s+(GeForce\s+)?', '' -replace '^AMD\s+', '').Trim(); if (-not $gpuShort) { $gpuShort = "$($f.GPU)" }
    $hw = @(
        @{ label = (Tr 'Procesador'); value = "$($f.CPU)"; sub = (Tr "$($f.Cores) núcleos · $($f.Threads) hilos") },
        @{ label = (Tr 'Gráfica'); value = $gpuShort; sub = "$(if ($gpuVendor) { "$gpuVendor · " })$drv"; tip = "$($f.GPU)" },
        @{ label = (Tr 'Memoria'); value = "$($f.RamGB) GB $($f.RamType)"; sub = $ramSub },
        @{ label = (Tr 'Pantalla principal'); value = "$($f.MainHz) Hz"; sub = (Tr $scr) },
        @{ label = (Tr 'Almacenamiento'); value = "$($f.Disk)"; sub = (Tr "$($f.DiskFreeGB) GB libres de $($f.DiskSizeGB) GB") },
        @{ label = (Tr 'Energía'); value = (Tr $pwr); sub = "$($f.PowerPlan)" })
    [ordered]@{
        score = $score; recPend = $recPend; heroTitle = (Tr $title); heroText = (Tr $text)
        firstPendCat = $(if ($first.Count) { "$($first[0].Category)" } else { 'Windows' })
        next = @(Get-WebNextSteps); modes = (Get-WebModes); games = $games; hw = $hw
        diags = @(@($script:Diags) | ForEach-Object { @{ level = "$($_.Level)"; title = (Tr "$($_.Title)"); text = (Tr "$($_.Text)") } })
    }
}
function Send-WebState($cur) {
    $nav = @(foreach ($g in (Get-NavGroups)) {
        if ($g.Key -eq 'g-limpieza' -and -not ($script:Tweaks | Where-Object Category -eq 'Limpieza')) { continue }
        $sum = 0; $tabs = @(foreach ($tb in $g.Tabs) { $c = Get-PendCount $tb.Key; $sum += $c; @{ key = "$($tb.Key)"; label = (Tr "$($tb.Label)"); pend = $c } })
        @{ key = $g.Key; label = (Tr $g.Label); tabs = $tabs; pend = $sum }
    })
    $sec = @{}; foreach ($g in $nav) { foreach ($tb in $g.tabs) { $tx = @(Get-SectionText $tb.key); $sec[$tb.key] = @((Tr "$($tx[0])"), (Tr "$($tx[1])")) } }
    $cats = @{}; foreach ($c in (Get-Categories)) { if ($script:Tweaks | Where-Object Category -eq $c) { $cats[$c] = Get-WebCategory $c } }
    Send-Web ([ordered]@{ type = 'state'; cur = $cur; tweaks = @($script:Tweaks | ForEach-Object { ConvertTo-WebTweak $_ }); nav = $nav; sec = $sec; cats = $cats; home = (Get-WebHome); pending = (Get-WebPending) })
}

# ---------- Escaneo ----------
$script:WebScanTimer = New-Object Windows.Threading.DispatcherTimer
$script:WebScanTimer.Interval = [TimeSpan]::FromMilliseconds(90)
$script:WebScanTimer.Add_Tick({
    $s = $script:Sync
    $target = if ($s.Done) { 100.0 } else { [double]$s.Progress }
    $script:Shown += ($target - $script:Shown) * 0.22
    if ($target -ge 100 -and $script:Shown -gt 99.2) { $script:Shown = 100 }
    Send-Web @{ type = 'scan'; pct = [math]::Round($script:Shown, 1); steps = @($s.Steps.ToArray() | ForEach-Object { Tr "$_" }); done = [bool]($s.Done -and $script:Shown -ge 100) }
    if ($s.Done -and $script:Shown -ge 100 -and -not $script:Finishing) {
        $script:Finishing = $true; $script:WebScanTimer.Stop()
        try { [void]$script:ScanPs.EndInvoke($script:ScanHandle) } catch {}
        $script:ScanPs.Dispose(); $script:ScanPs = $null
        Complete-WebScan
    }
})
function Start-WebScan {
    if ($script:ScanPs) { return }
    $script:Sync = [hashtable]::Synchronized(@{ Progress = 0; Step = ''; Steps = [Collections.ArrayList]::Synchronized((New-Object Collections.ArrayList)); Done = $false; Facts = $null; Error = $null; GameDefs = $GameDefs })
    $script:ScanPs = [powershell]::Create()
    [void]$script:ScanPs.AddScript($ScanScript).AddArgument($script:Sync)
    $script:ScanHandle = $script:ScanPs.BeginInvoke()
    $script:Shown = 0.0; $script:Finishing = $false
    Log 'Escaneo iniciado'
    Send-Web @{ type = 'scan'; pct = 0; steps = @(); done = $false }
    $script:WebScanTimer.Start()
}
function Complete-WebScan {
    $script:SafeErrors.Clear()
    $script:Facts = $script:Sync.Facts; if (-not $script:Facts) { $script:Facts = @{} }
    if ($script:Sync.Error) { Log "Aviso del escáner: $($script:Sync.Error)"; Write-CrashLog $script:Sync.Error 'escáner' }
    Invoke-Safe 'catálogo de ajustes' { Build-Catalog $script:Facts }
    Invoke-Safe 'perfil de uso' { Apply-UseProfileToCatalog }
    if ($null -eq $script:Tweaks) { $script:Tweaks = New-Object System.Collections.Generic.List[object] }
    foreach ($t in $script:Tweaks) { Invoke-Safe "comprobar $($t.Id)" { Test-Tweak $t } }
    $script:Diags = @(); Invoke-Safe 'diagnóstico' { $script:Diags = @(Build-Diagnostics $script:Facts) }
    Reset-WebWants $true
    Log "Escaneo completado: $($script:Tweaks.Count) ajustes analizados"
    Send-WebState 'resumen'
    if ($script:SafeErrors.Count) { Log "Partes que fallaron en este PC: $($script:SafeErrors -join ', ')"; Show-AppToast 'Parte del análisis ha fallado en este PC. Puedes copiar el informe en Ajustes → Carpeta de datos.' 'warn' }
}

# ---------- Aplicar, modos, reinicio ----------
function Invoke-WebApply {
    $changes = @(Get-WebChanges)
    $label = if ($script:ApplyLabel) { $script:ApplyLabel } else { 'Cambios aplicados' }; $script:ApplyLabel = $null
    if ($changes.Count -eq 0) { return }
    $before = Get-Score
    Send-Web @{ type = 'busy'; title = (Tr 'Aplicando cambios...'); sub = (Tr 'No cierres la app, tarda unos segundos.') }; DoEvents
    $hItems = New-Object System.Collections.Generic.List[object]
    $reboot = $false; $fail = 0
    if ((@($changes | Where-Object { $_.Want }).Count -gt 0) -and [bool](Get-Setting 'restorePoint' $true) -and $env:FT_TEST -ne '1') {
        Log 'Creando punto de restauración...'
        try {
            Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue
            Checkpoint-Computer -Description 'Miki Tweaks' -RestorePointType MODIFY_SETTINGS -WarningAction SilentlyContinue
            Log '✓ Punto de restauración (Windows crea como máximo uno cada 24 h)'
        } catch { Log "· No se pudo crear el punto de restauración: $($_.Exception.Message)" }
    }
    foreach ($t in $changes) {
        $on = [bool]$t.Want
        $nm = if ($GameDefById.ContainsKey("$($t.Category)")) { "$($GameDefById[$t.Category].Name): $($t.Name)" } else { $t.Name }
        try {
            if ($on) { [void](& $t.Apply $t); Log "✓ $($t.Name)"; $hItems.Add(@{ Id = $t.Id; Name = $nm; Action = 'aplicado'; Ok = $true }) }
            else {
                $res = @(& $t.Revert $t)
                if ($res.Count -and $res[-1] -eq $true) { Log "↺ $($t.Name): restaurado"; $hItems.Add(@{ Id = $t.Id; Name = $nm; Action = 'restaurado'; Ok = $true }) } else { Log "· $($t.Name): no había copia, se deja igual" }
            }
            if ($t.Reboot) { $reboot = $true }
        } catch { Log "✗ $($t.Name): $($_.Exception.Message)"; $fail++; $hItems.Add(@{ Id = $t.Id; Name = $nm; Action = $(if ($on) { 'aplicado' } else { 'restaurado' }); Ok = $false }) }
    }
    Add-ChangeHistory $label $hItems.ToArray()
    foreach ($t in $script:Tweaks) { Test-Tweak $t }
    $script:Diags = Build-Diagnostics $script:Facts
    Reset-WebWants $false
    $after = Get-Score
    Send-WebState $null
    $sub = if ($reboot) { 'Algunos cambios necesitan reiniciar el PC para surtir efecto.' } else { 'Ya puedes jugar. Si mediste antes, vuelve a medir en Benchmark para ver la mejora.' }
    Send-Web @{ type = 'done'; ok = (-not $fail); title = (Tr $(if ($fail) { 'Hecho, con algún aviso' } else { 'Cambios aplicados' })); sub = (Tr $sub); reboot = $reboot; delta = ($after - $before) }
}
function Invoke-WebMode($id) {
    if (-not $ModeDefs.ContainsKey($id)) { return }
    $m = $ModeDefs[$id]
    $st = Get-ModeState; $st.autoSwitched = $false; $st.watchActive = $false; Save-ModeState $st
    Send-Web @{ type = 'busy'; title = (Tr "Activando $($m.Name)..."); sub = (Tr 'Tarda unos segundos; la pantalla puede parpadear un momento.') }; DoEvents
    $ok = $true
    try { Invoke-Mode $id } catch { $ok = $false; Log "✗ $($_.Exception.Message)" }
    Send-WebModes
    Send-Web @{ type = 'done'; ok = $ok; title = (Tr $(if ($ok) { "$($m.Name) activado" } else { 'Hecho, con algún aviso' })); sub = (Tr 'Puedes cambiar de modo cuando quieras.'); reboot = $false; delta = 0 }
}

# ---------- Datos en vivo para la cinta de abajo ----------
function Initialize-WebLive {
    $script:WebCpu = $null
    try { $script:WebCpu = New-Object System.Diagnostics.PerformanceCounter('Processor Information', '% Processor Utility', '_Total'); [void]$script:WebCpu.NextValue() } catch {}
    $script:WebCi = New-Object Microsoft.VisualBasic.Devices.ComputerInfo
    $vc = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue)
    $script:WebHz = ($vc | Where-Object CurrentRefreshRate | Measure-Object CurrentRefreshRate -Maximum).Maximum
    $script:WebGpu = ($vc | Where-Object Name -match 'NVIDIA|AMD|Radeon|Arc' | Select-Object -First 1).Name; if (-not $script:WebGpu -and $vc.Count) { $script:WebGpu = $vc[0].Name }
    $script:WebBuild = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').CurrentBuildNumber
    $script:WebSmi = Get-Command nvidia-smi.exe -ErrorAction SilentlyContinue
    $script:WebGpuTemp = $null; $script:WebTick = 0
}
function Send-WebLive {
    if ($script:WebSmi -and ($script:WebTick % 3 -eq 0)) {
        try { $t = & $script:WebSmi.Source --query-gpu=temperature.gpu --format=csv,noheader,nounits 2>$null; $script:WebGpuTemp = [int][double]("$($t | Select-Object -First 1)".Trim()) } catch {}
    }
    $script:WebTick++
    $cpu = if ($script:WebCpu) { [math]::Min(100, [math]::Round($script:WebCpu.NextValue())) } else { 0 }
    $tot = $script:WebCi.TotalPhysicalMemory / 1GB
    Send-Web ([ordered]@{ type = 'live'; cpu = $cpu; gpuTemp = $script:WebGpuTemp; gpu = "$($script:WebGpu)"; hz = $script:WebHz; build = "$($script:WebBuild)"
        ramUsed = ('{0:N1}' -f ($tot - $script:WebCi.AvailablePhysicalMemory / 1GB)); ramTotal = [math]::Round($tot) })
}

# ---------- Peticiones de la página ----------
function Invoke-WebCmd($m) {
    switch ("$($m.cmd)") {
        'listo' {
            $dict = @{}
            if ($script:Lang -eq 'en') { foreach ($s in @($m.strings)) { $tr = Tr "$s"; if ($tr -ne "$s") { $dict["$s"] = $tr } } }
            $accent = if ($env:MT_ACCENT) { $env:MT_ACCENT } else { Get-WebAccent }
            Send-Web ([ordered]@{ type = 'hola'; pc = $env:COMPUTERNAME; lang = $script:Lang; dict = $dict; accent = $accent; chip = (Get-WebChip)
                welcome = @{ games = @($GameDefs | ForEach-Object { $_.Name }); profile = (Get-ProfileText (Get-UseProfile)); modes = (Get-WebModes) } })
            if ($script:Tweaks.Count -and $script:Facts) { Send-WebState 'resumen' }
            elseif (-not (Get-UseProfile)) { Show-Setup 'first' }   # primera vez: el asistente antes que nada
            Send-WebLive; $script:WebLiveTimer.Start()
            if (-not $script:WebStarted) { $script:WebStarted = $true; if ((Get-UpdateUrl) -and $env:FT_TEST -ne '1') { try { Start-UpdateCheck -Quiet } catch {} } }
        }
        'drag' {
            $h = (New-Object System.Windows.Interop.WindowInteropHelper $script:WebWin).Handle
            [void][MtWeb.Win]::ReleaseCapture(); [void][MtWeb.Win]::SendMessage($h, 0xA1, [IntPtr]2, [IntPtr]::Zero)
        }
        'min' { $script:WebWin.WindowState = 'Minimized' }
        'max' { $script:WebWin.WindowState = $(if ($script:WebWin.WindowState -eq 'Maximized') { 'Normal' } else { 'Maximized' }) }
        'close' { if ($m.force) { $script:WebForceClose = $true }; $script:WebWin.Close() }
        'scan' { Start-WebScan }
        'want' { $t = $script:Tweaks | Where-Object { $_.Id -eq "$($m.id)" } | Select-Object -First 1; if ($t -and -not (Test-WebLocked $t)) { $t.Want = [bool]$m.on }; Send-Web (Get-WebPending) }
        'wantMany' { foreach ($it in @($m.items)) { $t = $script:Tweaks | Where-Object { $_.Id -eq "$($it[0])" } | Select-Object -First 1; if ($t -and -not (Test-WebLocked $t)) { $t.Want = [bool]$it[1] } }; Send-Web (Get-WebPending) }
        'discard' { foreach ($t in $script:Tweaks) { if (-not (Test-WebLocked $t)) { $t.Want = [bool]$t.Applied } }; Send-Web (Get-WebPending) }
        'apply' { Invoke-WebApply }
        'applyRec' {
            foreach ($t in @($script:Tweaks | Where-Object { $_.Category -eq "$($m.key)" -and $_.Tier -eq 'Recomendado' -and -not (Test-WebLocked $_) })) { $t.Want = $true }
            Invoke-WebApply
        }
        'mode' { Invoke-WebMode "$($m.id)" }
        'reboot' { Log 'Reiniciando el PC...'; if ($env:FT_TEST -ne '1') { Start-Process shutdown.exe -ArgumentList '/r /t 5 /c "Miki Tweaks: reiniciando para aplicar los cambios"' -WindowStyle Hidden }; $script:WebWin.Close() }
        'nav' {
            $script:WebCur = "$($m.key)"
            if ($script:WebCur -eq 'monitor') { Start-Monitor } else { Stop-Monitor }
            if ($script:WebCur -ne 'perifericos' -and $script:WebPoll.Busy) { Stop-PollTest }
        }
        'panel' { Send-WebPanel "$($m.key)" }
        'act' { Invoke-WebAct "$($m.key)" "$($m.a)" $m.v }
        'setup' { if ("$($m.a)" -eq 'open') { Show-Setup 'welcome' } else { Invoke-WebSetup "$($m.a)" $m.v } }
        'log' { Write-CrashLog "$($m.msg)" 'web: página' }
    }
}

# ---------- Paneles (Modos, Ajustes, Historial, Registro, Caché, Actualizaciones) ----------
# Cada panel es una lista de bloques sencillos que la página sabe pintar:
#   h (título) · row (título, texto, estado, lista, casillas y controles) · note · mode (tarjeta de modo) · log
# Controles: btn, tg (interruptor), seg (elegir uno), sw (colores), size (texto a la derecha).
# La página solo devuelve {cmd:'act', key, a, v}: el nombre de la acción y, como mucho, un id que aquí se busca.
$WebTrKeys = @('t', 'd', 'st', 'l', 'sub')
function ConvertTo-WebTr($o) {
    if ($o -is [System.Collections.IDictionary]) {
        foreach ($k in @($o.Keys)) {
            $v = $o[$k]
            if ($v -is [string]) { if ($WebTrKeys -contains $k) { $o[$k] = Tr $v } }
            elseif ($k -in 'items', 'ps', 'cols', 'c' -and $null -ne $v) { $o[$k] = @(foreach ($x in @($v)) { if ($x -is [string]) { Tr $x } else { ConvertTo-WebTr $x } }) }
            elseif ($v -is [System.Collections.IDictionary] -or $v -is [array]) { $o[$k] = ConvertTo-WebTr $v }
        }
        return $o
    }
    if ($o -is [array]) { return , @(foreach ($x in $o) { ConvertTo-WebTr $x }) }
    return $o
}
function WBtn($a, $t, [switch]$P, [switch]$Off, $v, $ask) {
    $b = @{ k = 'btn'; a = $a; t = "$t" }
    if ($P) { $b.p = $true }; if ($Off) { $b.off = $true }; if ($null -ne $v) { $b.v = "$v" }; if ($ask) { $b.ask = (Tr $ask) }
    $b
}
function WTg($a, [bool]$on, [switch]$Off, $v) { $x = @{ k = 'tg'; a = $a; on = $on }; if ($Off) { $x.off = $true }; if ($null -ne $v) { $x.v = "$v" }; $x }
function WRow($t, $d, $c = @(), $more = @{}) { $r = @{ k = 'row'; t = "$t"; d = "$d"; c = @($c | Where-Object { $_ }) }; foreach ($k in $more.Keys) { $r[$k] = $more[$k] }; $r }
function WH($t) { @{ k = 'h'; t = $t } }
function WNote($t) { @{ k = 'note'; t = $t } }

function Get-WebPanel($key) {
    switch ($key) {
        'modos' { Get-WebModesPanel }
        'ajustes' { Get-WebSettingsPanel }
        'historial' { Get-WebHistoryPanel }
        'registro' { @{ blocks = @(@{ k = 'log'; txt = $(if ($script:LogLines.Count) { $script:LogLines -join "`n" } else { Tr 'Aún no hay actividad en esta sesión.' }) }) } }
        'cache' { Get-WebCachePanel }
        'actualizaciones' { Get-WebUpdatesPanel }
        'monitor' { Get-WebMonitorPanel }
        'perifericos' { Get-WebPeripheralsPanel }
        'salud' { Get-WebHealthPanel }
        'benchmark' { Get-WebBenchPanel }
        'nettools' { Get-WebNetToolsPanel }
        default { $null }
    }
}
function Send-WebPanel($key) {
    $p = $null
    try { $p = Get-WebPanel $key } catch { Write-CrashLog $_ "web: panel $key" }
    if (-not $p) { Send-Web @{ type = 'panel'; key = $key; none = $true }; return }
    $p = ConvertTo-WebTr $p
    Send-Web ([ordered]@{ type = 'panel'; key = $key; hero = $p.hero; blocks = @($p.blocks) })
}

# ---- Modos ----
function Get-WebModesPanel {
    $cur = (Get-ModeState).current; $prof = Get-UseProfile; $gamer = Test-Gamer $prof
    $b = New-Object System.Collections.Generic.List[object]
    foreach ($id in $ModeOrder) { $m = $ModeDefs[$id]; $b.Add(@{ k = 'mode'; id = $id; t = $m.Name; d = $m.Desc; items = @($m.Items); on = ($id -eq $cur) }) }
    $b.Add((WH 'Automático'))
    if (-not $prof -or $prof.Type -eq 'portatil' -or (Test-AutoMode)) {
        $b.Add((WRow 'Cambio automático' 'Al desenchufar el cargador pasa a Ahorro de batería y, al volver a enchufarlo, recupera el modo que tenías. También mantiene tu modo después de reiniciar.' @(WTg 'auto' (Test-AutoMode))))
    }
    if ($gamer -or (Test-GameWatch)) {
        $b.Add((WRow 'Modo Juego automático al abrir un juego' 'En cuanto abres uno de tus juegos se activa el Modo Juego, y al cerrarlo vuelve solo al modo que tenías. Funciona en segundo plano con un consumo mínimo.' @(WTg 'watch' (Test-GameWatch))))
    }
    if ($gamer) {
        $sel = @(Get-Setting 'closeOnGame' @()); $openNow = @(); $opts = @()
        foreach ($k in $CloseApps.Keys) {
            $procs = @(Get-Process -Name $k -ErrorAction SilentlyContinue)
            $mb = [math]::Round((($procs | Measure-Object WorkingSet64 -Sum).Sum) / 1MB)
            if ($procs.Count) { $openNow += "$($CloseApps[$k]) ($(if ($mb -ge 1024) { '{0:0.0} GB' -f ($mb / 1024) } else { "$mb MB" }))" }
            $o = @{ v = $k; t = "$($CloseApps[$k])"; on = ($sel -contains $k) }; if ($procs.Count) { $o.l = 'abierto' }
            $opts += $o
        }
        $b.Add((WH 'Al activar el Modo Juego'))
        $b.Add((WRow 'Cerrar programas al activar el Modo Juego' 'Marca los que quieres que se cierren solos para liberar procesador, memoria y red. Los navegadores se cierran como si lo hicieras tú y recuperan sus pestañas al abrirlos.' @(WBtn 'closeNow' 'Cerrar ahora') @{
            chk = @{ a = 'closeApp'; o = $opts }; st = $(if ($openNow.Count) { "Abiertos ahora: $($openNow -join '  ·  ')" } else { 'Ahora mismo no hay ninguno abierto.' }) }))
        $b.Add((WRow 'Pausar descargas mientras juegas' 'Al activar el Modo Juego se pausan Windows Update, la optimización de distribución y OneDrive para que no te quiten ancho de banda ni provoquen picos de ping. Vuelven solas al cambiar de modo o al cerrar el juego. Steam y Epic ya pausan sus descargas durante las partidas.' @(WTg 'pauseDl' ([bool](Get-Setting 'pauseDownloads' $true)))))
    }
    $b.Add((WNote 'Medal, el Bluetooth, el Modo Juego de Windows y los ajustes de las demás secciones no cambian con los modos. Tus planes de energía no se modifican: el modo solo elige cuál está activo.'))
    $heroTxt = if ($cur -and $ModeDefs.ContainsKey($cur)) { $ModeDefs[$cur].Short } else { '—' }
    @{ hero = @{ txt = (Tr $heroTxt); l = 'Modo activo'; sub = (Get-ProfileText $prof) }; blocks = $b.ToArray() }
}

# ---- Ajustes ----
$WebAccents = [ordered]@{ 'Hielo' = '#3DD8FF' }; foreach ($k in $AccentThemes.Keys) { $WebAccents[$k] = $AccentThemes[$k][0] }
function Get-WebAccent { $n = "$(Get-Setting 'accent' 'Hielo')"; if ($WebAccents.Contains($n)) { $WebAccents[$n] } else { $WebAccents['Hielo'] } }
function Get-WebUndoAll { @($script:Tweaks | Where-Object { $_.HasBackup -and $_.Applied -and $_.Id -notlike 'app_*' }) }
function Get-WebUpdateState {
    $i = $script:UpdateInfo
    if ($script:UpdateReady) { return @{ st = "✓ Miki Tweaks $script:UpdateReady instalada. Se usará la próxima vez que abras la app."; tone = 'ok'; go = 'Reiniciar ahora' } }
    if ($script:UpdateBusy) { return @{ st = "Descargando Miki Tweaks $($i.Version)..." } }
    if ($script:WebUpdChecking) { return @{ st = 'Buscando...' } }
    if (-not $i) { return @{ st = 'Se actualiza sola: al abrir la app busca la versión nueva y la instala en segundo plano.' } }
    if ($i.Error) { return @{ st = "No se pudo comprobar: $($i.Error)"; tone = 'warn' } }
    if ($i.Newer) { return @{ st = "Hay una versión nueva: $($i.Version)$(if ($i.Notes) { '  ·  ' + $i.Notes })"; tone = 'acc'; go = "Actualizar a $($i.Version)" } }
    @{ st = "✓ Tienes la última versión ($($i.Version))." }
}
function Get-WebSettingsPanel {
    $b = New-Object System.Collections.Generic.List[object]
    $b.Add((WH 'Tu perfil'))
    $b.Add((WRow (Get-ProfileText (Get-UseProfile)) 'Decide qué modos tienes y qué ajustes se te recomiendan. Cámbialo si usas el equipo de otra forma.' @(WBtn 'setup' 'Cambiar perfil')))
    $b.Add((WH 'Seguridad'))
    $b.Add((WRow 'Punto de restauración antes de aplicar' 'Crea un punto de restauración de Windows antes de cada tanda de cambios. Windows solo guarda uno cada 24 horas.' @(WTg 'restorePoint' ([bool](Get-Setting 'restorePoint' $true)))))
    $b.Add((WRow 'Crear un punto de restauración ahora' 'Una copia del estado de Windows a la que volver desde «Restaurar sistema» si algo fallara.' @(WBtn 'restoreNow' 'Crear ahora')))
    $nb = @(Get-WebUndoAll).Count
    $b.Add((WRow 'Deshacer todos los cambios de la app' "Devuelve a su valor original $(if ($nb -eq 1) { 'el ajuste' } else { "los $nb ajustes" }) que esta app ha cambiado en este PC. Las apps quitadas no se reinstalan solas (están en la Microsoft Store)." @(WBtn 'undoAll' 'Deshacer todo' -Off:($nb -eq 0) -ask '¿Seguro que quieres deshacer todos los ajustes que ha cambiado la app en este PC?')))
    $b.Add((WH 'Llevar tu configuración a otro PC'))
    $b.Add((WRow 'Guardar mi selección' 'Guarda qué ajustes tienes activos y tu modo en perfil.json: junto a la app (en el pen si la abriste desde ahí) y en Documentos.' @(WBtn 'saveProfile' 'Guardar perfil' -P)))
    $pf = Find-Profile
    $b.Add((WRow 'Cargar un perfil' $(if ($pf) { "Encontrado: $pf. Marca en este PC los mismos ajustes (los que existan aquí) para que los revises antes de aplicarlos." } else { 'No hay ningún perfil.json junto a la app ni en Documentos. Guarda uno en tu PC y cópialo al pen.' }) @(WBtn 'loadProfile' 'Cargar perfil' -Off:(-not $pf))))
    $b.Add((WH 'Apariencia'))
    $b.Add((WRow 'Color de la app' 'Elige el color de acento: botones, interruptores, gráficas y puntuación.' @(@{ k = 'sw'; a = 'accent'; v = "$(Get-Setting 'accent' 'Hielo')"; o = @($WebAccents.Keys | ForEach-Object { @{ v = $_; t = $_; hex = $WebAccents[$_] } }) })))
    $b.Add((WRow 'Idioma / Language' 'Automático usa el idioma de Windows. Al cambiarlo, la app se reinicia.' @(@{ k = 'seg'; a = 'lang'; v = "$(Get-Setting 'lang' 'auto')"; o = @(@{ v = 'auto'; t = 'Automático' }, @{ v = 'es'; t = 'Español' }, @{ v = 'en'; t = 'English' }) })))
    $b.Add((WH 'Avisos e informes'))
    $b.Add((WRow 'Icono en la bandeja del sistema' 'Junto al reloj: cambia de modo con clic derecho, abre la app con doble clic y muestra la temperatura de la gráfica al pasar el ratón. Arranca solo al iniciar sesión.' @(WTg 'tray' (Test-TrayIcon))))
    $b.Add((WRow 'Aviso semanal de drivers y actualizaciones' 'Cada sábado comprueba en segundo plano si hay un driver NVIDIA nuevo o actualizaciones de Windows pendientes, y te avisa con una notificación. Si todo está al día, no molesta.' @((WBtn 'weeklyTest' $(if ($script:WebWeeklyBusy) { 'Comprobando...' } else { 'Probar ahora' }) -Off:([bool]$script:WebWeeklyBusy)), (WTg 'weekly' (Test-WeeklyCheck)))))
    $b.Add((WRow 'Exportar informe del PC' 'Crea en el escritorio un archivo de texto con tu equipo, diagnóstico, periféricos, salud del hardware y todos los ajustes. Útil para pedir ayuda o guardarlo.' @(WBtn 'export' 'Exportar informe')))
    $b.Add((WH 'Actualizaciones de la app'))
    $u = Get-WebUpdateState
    $b.Add((WRow "Miki Tweaks $AppVersion" '' @($(if ($u.go) { WBtn 'appUpdate' $u.go -P -Off:([bool]$script:UpdateBusy) }), (WBtn 'appCheck' 'Buscar ahora' -Off:([bool]($script:WebUpdChecking -or $script:UpdateBusy)))) @{ st = $u.st; tone = $u.tone }))
    $b.Add((WH 'Datos y acerca de'))
    $b.Add((WRow 'Carpeta de datos' "Copias de seguridad de tus ajustes, registro y perfiles de este PC: $DataDir" @((WBtn 'copyReport' 'Copiar informe'), (WBtn 'openData' 'Abrir carpeta'))))
    $b.Add((WRow 'Atajos de teclado' 'F5: volver a escanear  ·  Esc: cerrar el aviso de cambios aplicados  ·  Doble clic en la barra de título: maximizar.'))
    $b.Add((WRow "Miki Tweaks $AppVersion" "Gratis para todo el mundo. Si te ha servido, puedes apoyar el proyecto para que siga mejorando. Instalada en $AppDir; para usarla en otro PC, copia al pen la carpeta que contiene «Abrir Miki Tweaks.cmd»." @($(if ($ProjectUrlDefault) { WBtn 'web' 'Web del proyecto' }), $(if ($SupportUrlDefault) { WBtn 'support' 'Apoyar el proyecto' -P }))))
    $b.Add((WRow 'Aviso de uso' 'Miki Tweaks cambia ajustes de Windows, de tus juegos y de tus dispositivos. Úsala bajo tu responsabilidad: antes de aplicar crea un punto de restauración, cada ajuste se puede deshacer y nada se toca sin que lo marques. La mejora depende de cada PC y no se garantiza una cifra concreta: mídela tú mismo con el Benchmark.'))
    @{ blocks = $b.ToArray() }
}
# Lo que en la clásica tocaba los interruptores de WPF
function Save-Profile {
    $ids = @($script:Tweaks | Where-Object { $_.Want } | ForEach-Object { $_.Id })
    $st = Get-ModeState
    $json = ([ordered]@{ app = 'Miki Tweaks'; version = $AppVersion; created = (Get-Date).ToString('yyyy-MM-dd HH:mm'); pc = $env:COMPUTERNAME; mode = $st.current; tweaks = $ids }) | ConvertTo-Json -Depth 4
    $saved = @()
    $targets = @(); if ($PSScriptRoot -and ($PSScriptRoot -ne $AppDir)) { $targets += (Join-Path $PSScriptRoot 'perfil.json') }
    $targets += (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Miki Tweaks - perfil.json')
    foreach ($x in $targets) { try { Set-Content -Path $x -Value $json -Encoding UTF8 -ErrorAction Stop; $saved += $x } catch {} }
    Log "✓ Perfil guardado ($($ids.Count) ajuste$(if ($ids.Count -ne 1) { 's' })): $($saved -join '  y  ')"
    Show-AppToast "Perfil guardado: $($ids.Count) ajuste$(if ($ids.Count -ne 1) { 's' })"
    Send-WebPanel 'ajustes'
}
function Load-Profile {
    $f = Find-Profile; if (-not $f) { return }
    try { $o = Get-Content $f -Raw -Encoding UTF8 | ConvertFrom-Json } catch { Log "✗ Perfil no válido: $f"; return }
    $want = @($o.tweaks); $n = 0
    foreach ($t in $script:Tweaks) { if (-not (Test-WebLocked $t) -and -not $t.Want -and ($want -contains $t.Id)) { $t.Want = $true; $n++ } }
    Log "Perfil cargado desde $f ($n $(if ($n -eq 1) { 'ajuste marcado' } else { 'ajustes marcados' }))"
    $modeTxt = if ($o.mode -and $ModeDefs.ContainsKey("$($o.mode)")) { " En ese PC usabas el $($ModeDefs["$($o.mode)"].Name): actívalo en Modos si quieres lo mismo." } else { '' }
    Send-WebState 'resumen'
    Show-AppToast "Perfil cargado: $n $(if ($n -eq 1) { 'ajuste marcado. Revísalo' } else { 'ajustes marcados. Revisa' }) y pulsa Aplicar cambios.$modeTxt"
}
function Show-UpdateState { Send-WebPanel 'ajustes' }
function Start-UpdateCheck([switch]$Quiet) {
    if ($script:UpdateReady -or $script:UpdateBusy) { Show-UpdateState; return }
    $script:WebUpdChecking = $true; $script:UpdQuiet = [bool]$Quiet; Show-UpdateState
    Start-Async $UpdateCheckWork @((Get-UpdateUrl), $AppVersion) {
        param($r)
        $script:UpdateInfo = $r; $script:WebUpdChecking = $false; Show-UpdateState
        if ($r.Newer) { Log "Hay una versión nueva de Miki Tweaks: $($r.Version)"; Start-UpdateInstall -Auto }
        elseif ($r.Error -and -not $script:UpdQuiet) { Log "· Actualizaciones de la app: $($r.Error)" }
    }
}
function Start-UpdateInstall([switch]$Auto) {
    if ($script:UpdateReady) { Open-MainApp; $script:WebWin.Close(); return }   # botón «Reiniciar ahora»
    $i = $script:UpdateInfo; if (-not $i -or -not $i.Newer -or $script:UpdateBusy) { return }
    $script:UpdateBusy = $true; $script:UpdAuto = [bool]$Auto; Show-UpdateState
    Start-Async $UpdateInstallWork @($i, $AppPath) {
        param($r)
        $script:UpdateBusy = $false
        if (-not $r -or $r.Error) {
            Log "✗ Actualización a $($script:UpdateInfo.Version): $($r.Error)"
            if (-not $script:UpdAuto) { Show-AppToast "No se pudo actualizar: $($r.Error)" 'warn' }
            Show-UpdateState; return
        }
        $script:UpdateReady = $script:UpdateInfo.Version
        Log "✓ Miki Tweaks $script:UpdateReady instalada; se usará al volver a abrir la app"
        if ($script:UpdAuto) { Show-AppToast "Miki Tweaks $script:UpdateReady instalada. Se usará la próxima vez que abras la app." 'ok'; Show-UpdateState }
        else { Open-MainApp; $script:WebWin.Close() }
    }
}

# ---- Historial ----
function Get-WebHistoryPanel {
    $hist = @(Get-ChangeHistory); [array]::Reverse($hist)
    if (-not $hist.Count) { return @{ hero = @{ n = 0; l = 'Tandas de cambios' }; blocks = @(WNote 'Aún no has aplicado ningún cambio desde esta versión. Cada vez que pulses «Aplicar cambios» quedará aquí una tanda con fecha que podrás deshacer por separado.') } }
    $byId = @{}; foreach ($t in $script:Tweaks) { $byId[$t.Id] = $t }
    $b = New-Object System.Collections.Generic.List[object]
    foreach ($x in $hist) {
        $items = @($x.Items)
        $undo = @(Get-WebBatchUndo $x $byId)
        $d = try { [datetime]::ParseExact("$($x.Date)", 'yyyy-MM-dd HH:mm', $null).ToString('dd/MM/yyyy · HH:mm') } catch { "$($x.Date)" }
        $list = @($items | ForEach-Object { @{ t = "$($_.Name)$(if (-not $_.Ok) { '  (falló)' })"; s = $(if (-not $_.Ok) { 'bad' } elseif ($_.Action -eq 'aplicado') { 'ok' } else { 'undo' }) } })
        $b.Add((WRow $d "$($x.Label)  ·  $($items.Count) cambio$(if ($items.Count -ne 1) { 's' })" @(WBtn 'undoBatch' 'Deshacer esta tanda' -v $x.Id -Off:(-not $undo.Count)) @{ items = $list }))
    }
    @{ hero = @{ n = $hist.Count; l = 'Tandas de cambios' }; blocks = $b.ToArray() }
}
function Get-WebBatchUndo($x, $byId) {
    @(@($x.Items) | Where-Object { $_.Action -eq 'aplicado' -and $_.Ok -and $byId[$_.Id] -and $byId[$_.Id].Applied -and $byId[$_.Id].HasBackup } | ForEach-Object { $byId[$_.Id] })
}

# ---- Caché y temporales ----
function Get-WebCacheSel {
    if (-not $script:WebCacheSel) { $script:WebCacheSel = @{}; foreach ($d in $CacheDefs) { $script:WebCacheSel[$d.Id] = [bool]$d.Rec } }
    $script:WebCacheSel
}
function Get-WebCachePanel {
    $sel = Get-WebCacheSel; $sz = $script:CacheSizes
    if (-not $sz -and -not $script:WebCacheBusy) { Start-CacheScan }
    $b = New-Object System.Collections.Generic.List[object]
    foreach ($tier in @($true, $false)) {
        $b.Add((WH $(if ($tier) { 'Recomendado' } else { 'Opcional · míralo antes de marcarlo' })))
        foreach ($d in @($CacheDefs | Where-Object { $_.Rec -eq $tier })) {
            $size = if (-not $sz) { '...' } elseif ($d.Special -eq 'dism') { '—' } else { Format-Size ([long]$sz[$d.Id]) }
            $b.Add((WRow $d.Name $d.Desc @(@{ k = 'size'; t = $size }, (WTg 'cacheSel' ([bool]$sel[$d.Id]) -Off:([bool]$script:WebCacheBusy) -v $d.Id))))
        }
    }
    $b.Add((WNote 'Nunca se tocan tus documentos, descargas, partidas guardadas ni clips de Medal. Si un archivo está en uso, simplemente se salta.'))
    $selB = 0L; $n = 0; foreach ($d in $CacheDefs) { if ($sel[$d.Id]) { $n++; if ($sz) { $selB += [long]$sz[$d.Id] } } }
    $state = if ($script:WebCacheState) { $script:WebCacheState } elseif (-not $sz) { 'Midiendo cuánto ocupa cada cosa...' } else { $all = 0L; foreach ($d in $CacheDefs) { $all += [long]$sz[$d.Id] }; "En total hay $(Format-Size $all) en cachés y temporales. Marca lo que quieras limpiar." }
    $big = if ($sz) { Format-Size $selB } else { '...' }
    $btn = if ($selB -gt 0) { "Liberar $(Format-Size $selB)" } else { 'Limpiar' }
    @{ hero = @{ txt = $big; l = 'Espacio que puedes liberar'; sub = $state
            btns = @((WBtn 'clean' $btn -P -Off:(($n -eq 0) -or -not $sz -or $script:WebCacheBusy)), (WBtn 'rescan' 'Analizar otra vez' -Off:([bool]$script:WebCacheBusy))) }
        blocks = $b.ToArray() }
}
function Start-CacheScan {
    $script:WebCacheBusy = $true; $script:WebCacheState = 'Midiendo cuánto ocupa cada cosa...'
    Start-Async $CacheSizeWork @($CacheDefs, "$CacheFilesFn") { param($r) $script:WebCacheBusy = $false; Show-CacheSizes $r }
}
function Show-CacheSizes($r) { $script:CacheSizes = $r; if ($script:WebCacheState -like 'Midiendo*') { $script:WebCacheState = $null }; Update-NextSteps; Send-WebPanel 'cache' }
function Start-CacheClean {
    $sel = Get-WebCacheSel
    $ids = @($CacheDefs | Where-Object { $sel[$_.Id] } | ForEach-Object { $_.Id })
    if ($script:WuBusy -and ($ids -contains 'wu')) { $ids = @($ids | Where-Object { $_ -ne 'wu' }); Log '· Descargas de Windows Update: se salta porque hay una instalación en marcha' }
    if (-not $ids.Count -or $script:WebCacheBusy) { return }
    $before = 0L; foreach ($i in $ids) { $before += [long]$script:CacheSizes[$i] }
    $script:CacheBefore = $before; $script:CacheIds = $ids; $script:WebCacheBusy = $true; $script:WebCacheState = 'Limpiando...'
    $script:CacheSync = [hashtable]::Synchronized(@{ Step = '' })
    Log "Limpiando: $(($CacheDefs | Where-Object { $ids -contains $_.Id } | ForEach-Object { $_.Name }) -join ', ')"
    Send-WebPanel 'cache'
    $script:CacheTimer = New-Object Windows.Threading.DispatcherTimer; $script:CacheTimer.Interval = [TimeSpan]::FromMilliseconds(400)
    $script:CacheTimer.Add_Tick({ $s = "$($script:CacheSync.Step)"; if ($s -and $s -ne $script:CacheLastStep) { $script:CacheLastStep = $s; $script:WebCacheState = "Limpiando: $(Tr $s)..."; Send-WebPanel 'cache' } })
    $script:CacheTimer.Start()
    Start-Async $CacheCleanWork @($CacheDefs, $ids, $script:CacheSync, "$CacheFilesFn") {
        param($r)
        $script:CacheTimer.Stop(); $script:WebCacheState = 'Comprobando cuánto se ha liberado...'; Send-WebPanel 'cache'
        Start-Async $CacheSizeWork @($CacheDefs, "$CacheFilesFn") {
            param($sz)
            $now = 0L; foreach ($i in $script:CacheIds) { $now += [long]$sz[$i] }
            $freed = [math]::Max(0, $script:CacheBefore - $now)
            $script:WebCacheBusy = $false; $script:WebCacheState = "✓ Liberados $(Format-Size $freed). Lo que quede estaba en uso o es reciente."
            Log "✓ Caché y temporales: liberados $(Format-Size $freed)"
            $script:CacheSizes = $sz; Update-NextSteps; Send-WebPanel 'cache'
        }
    }
}

# ---- Actualizaciones (driver y Windows Update) ----
function Get-WebUpdatesPanel {
    $f = $script:Facts; $u = $script:WebUpd
    if (-not $u) { $u = $script:WebUpd = @{ Drv = ''; DrvTone = ''; Wu = 'Busca las actualizaciones pendientes: seguridad, calidad y drivers que Windows considera necesarios.'; WuTone = '' } }
    if (-not $script:DriverResult -and -not $u.DrvBusy -and -not $u.DrvDone) { Start-DriverCheck }
    $inst = if ($f.NvDriver) { $f.NvDriver } else { $f.GPUDriver }; if ($f.GPUDriverDate) { $inst += "  ·  del $($f.GPUDriverDate)" }
    $b = New-Object System.Collections.Generic.List[object]
    $b.Add((WH 'Driver de la gráfica'))
    $drvBtns = @(); if ($u.DrvUrl) { $drvBtns += (WBtn 'drvOpen' $u.DrvBtn -P) }; $drvBtns += (WBtn 'drvCheck' 'Comprobar otra vez' -Off:([bool]$u.DrvBusy))
    $b.Add((WRow "$($f.GPU)" "Instalado: $inst" $drvBtns @{ st = $u.Drv; tone = $u.DrvTone }))
    if ($u.DrvHint) { $b.Add((WNote 'Al instalarlo, elige "Instalación personalizada" y marca "Instalación limpia".')) }
    $b.Add((WH 'Windows Update'))
    $list = @(); $need = 0
    if ($script:WuResult -and -not $script:WuResult.Error) {
        foreach ($x in @($script:WuResult.Updates)) { $list += @{ t = "$($x.Title)$(if ($x.MB -gt 0) { "  ·  $($x.MB) MB" })"; s = $(if ($x.Optional) { 'opt' } else { '' }) }; if (-not $x.Optional) { $need++ } }
    }
    $wuBtns = @((WBtn 'wuSearch' $(if ($script:WuResult) { 'Buscar otra vez' } else { 'Buscar' }) -P -Off:([bool]($u.WuBusy -or $script:WuBusy))))
    if ($need -and -not $script:WuBusy) { $wuBtns += (WBtn 'wuInstall' "Instalar $need necesaria$(if ($need -ne 1) { 's' })" -P) }
    $wuBtns += (WBtn 'wuOpen' 'Abrir Windows Update')
    $b.Add((WRow 'Actualizaciones de Windows' '' $wuBtns @{ st = $u.Wu; tone = $u.WuTone; items = $list }))
    $b.Add((WNote 'Las actualizaciones opcionales (normalmente drivers alternativos) se muestran pero no se instalan: el driver de la gráfica es mejor instalarlo desde arriba.'))
    @{ blocks = $b.ToArray() }
}
function Start-DriverCheck {
    $f = $script:Facts; $u = $script:WebUpd; if (-not $u) { [void](Get-WebUpdatesPanel); return }
    $u.DrvUrl = $null; $u.DrvHint = $false
    if ($f.IsNvidia) {
        $u.Drv = 'Buscando el último driver en nvidia.com...'; $u.DrvTone = ''; $u.DrvBusy = $true
        Start-Async $DriverCheckWork @($f.GPU) { param($r) $script:WebUpd.DrvBusy = $false; Show-DriverResult $r }
    } else {
        $url = if ($f.GPU -match 'AMD|Radeon') { 'https://www.amd.com/es/support/download/drivers.html' } elseif ($f.GPU -match 'Intel') { 'https://www.intel.com/content/www/es/es/support/detect.html' } else { '' }
        $u.Drv = 'Para tu gráfica, lo más fiable es la herramienta oficial del fabricante, que detecta el driver exacto.'; $u.DrvDone = $true
        if ($url) { $u.DrvUrl = $url; $u.DrvBtn = 'Abrir web oficial' }
    }
    Send-WebPanel 'actualizaciones'
}
function Show-DriverResult($r) {
    $script:DriverResult = $r; $u = $script:WebUpd; $u.DrvDone = $true
    if (-not $r -or $r.Error) {
        $u.Drv = 'No se pudo comprobar ahora (sin conexión o la web de NVIDIA no respondió).'; $u.DrvTone = 'warn'
        $u.DrvUrl = 'https://www.nvidia.com/es-es/drivers/'; $u.DrvBtn = 'Abrir web de NVIDIA'
        Log "· Driver: no se pudo comprobar ($($r.Error))"
    } else {
        $inst = "$($script:Facts.NvDriver)"; $newer = $false
        try { $newer = ([version]$r.Latest) -gt ([version]$inst) } catch { $newer = ($r.Latest -ne $inst) }
        $script:DriverNewer = $newer
        if ($newer) {
            $u.Drv = "Hay un driver nuevo: $($r.Latest)  ·  publicado el $($r.Date)"; $u.DrvTone = 'acc'
            $u.DrvUrl = "$($r.Url)"; $u.DrvBtn = "Descargar $($r.Latest)"; $u.DrvHint = $true
            Log "Driver NVIDIA: hay versión nueva $($r.Latest) (tienes $inst)"
        } else { $u.Drv = "✓ Tienes el último driver ($($r.Latest))"; $u.DrvTone = 'ok'; Log "Driver NVIDIA: al día ($inst)" }
    }
    Update-NextSteps; Send-WebPanel 'actualizaciones'
}
function Start-WuSearch {
    $u = $script:WebUpd; $u.WuBusy = $true; $u.Wu = 'Buscando actualizaciones... puede tardar uno o dos minutos.'; $u.WuTone = ''
    Send-WebPanel 'actualizaciones'
    Start-Async $WuSearchWork $null { param($r) $script:WebUpd.WuBusy = $false; Show-WuResult $r }
}
function Show-WuResult($r) {
    $script:WuResult = $r; $u = $script:WebUpd
    if (-not $r -or $r.Error) { $u.Wu = "No se pudo consultar Windows Update ($($r.Error)). Prueba con «Abrir Windows Update»."; $u.WuTone = 'warn' }
    else {
        $all = @($r.Updates); $need = @($all | Where-Object { -not $_.Optional }).Count; $opt = $all.Count - $need
        if ($all.Count -eq 0) { $u.Wu = '✓ Windows está al día.'; $u.WuTone = 'ok'; Log 'Windows Update: al día' }
        else {
            $u.Wu = "$need necesaria$(if ($need -ne 1) { 's' })  ·  $opt opcional$(if ($opt -ne 1) { 'es' })"; $u.WuTone = $(if ($need) { 'acc' } else { 'ok' })
            Log "Windows Update: $need necesarias, $opt opcionales"
        }
    }
    Update-NextSteps; Send-WebPanel 'actualizaciones'
}
function Start-WuInstall {
    $u = $script:WebUpd; $script:WuBusy = $true
    $u.Wu = 'Descargando e instalando... puede tardar varios minutos. No apagues el PC.'; $u.WuTone = 'acc'
    Log 'Windows Update: instalando las actualizaciones necesarias...'
    Send-WebPanel 'actualizaciones'
    Start-Async $WuInstallWork $null {
        param($r)
        $u = $script:WebUpd; $script:WuBusy = $false
        if (-not $r -or $r.Error) { $u.Wu = "La instalación falló: $($r.Error)"; $u.WuTone = 'warn'; Log "✗ Windows Update: $($r.Error)" }
        else {
            $ok = ($r.Result -eq 2 -or $r.Result -eq 3)
            $n = if ($r.Count -eq 1) { '1 actualización instalada' } else { "$($r.Count) actualizaciones instaladas" }
            $u.Wu = if ($r.Count -eq 0) { '✓ No había nada pendiente.' } elseif ($r.Reboot) { "✓ $n. Reinicia el PC para terminar." } elseif ($ok) { "✓ $n." } else { 'Terminó con errores; ábrelo en Windows Update para ver el detalle.' }
            $u.WuTone = $(if ($ok -or $r.Count -eq 0) { 'ok' } else { 'warn' })
            $script:WuResult = $null
            Log "Windows Update: instalación terminada (código $($r.Result), reinicio: $($r.Reboot))"
        }
        Update-NextSteps; Send-WebPanel 'actualizaciones'
    }
}
function Update-NextSteps { if ($script:Facts -and $script:Tweaks.Count) { Send-Web @{ type = 'next'; next = @(Get-WebNextSteps) } } }

# ---- Bloques extra de la fase 3: stats (cifras grandes), graph, table, notes, ctl (fila de controles con etiqueta), tweaks, mon, top ----
function WTable($cols, $rows, $align) { @{ k = 'table'; cols = @($cols); rows = @($rows); al = "$align" } }
function WCtl($l, $c) { @{ k = 'ctl'; l = $l; c = @($c | Where-Object { $_ }) } }
function WSeg($a, $v, $opts) { @{ k = 'seg'; a = $a; v = "$v"; o = @($opts) } }

# ---- Rendimiento en vivo ----
function Get-WebMonitorPanel {
    $tiles = @(@{ id = 'cpu'; l = 'Procesador' })
    if ($script:Facts.IsNvidia) { $tiles += @{ id = 'gpu'; l = 'Gráfica' }; $tiles += @{ id = 'temp'; l = 'Temperatura de la gráfica' } }
    $tiles += @{ id = 'ram'; l = 'Memoria RAM' }; $tiles += @{ id = 'ping'; l = 'Ping a internet (1.1.1.1)' }; $tiles += @{ id = 'timer'; l = 'Resolución del temporizador' }
    $b = New-Object System.Collections.Generic.List[object]
    $b.Add(@{ k = 'mon'; tiles = $tiles })
    $b.Add((WH 'Lo que más procesador usa ahora')); $b.Add(@{ k = 'top' })
    $b.Add((WH 'Conexión'))
    foreach ($x in @(Get-WebConnBlocks)) { $b.Add($x) }
    $b.Add((WNote 'Se actualiza cada segundo mientras tienes esta página abierta; al salir deja de medir para no gastar recursos. Truco: déjala abierta en otra pantalla mientras juegas en ventana para ver la temperatura.'))
    @{ blocks = $b.ToArray() }
}
function Update-Monitor {
    $s = $script:MonSync; if (-not $s -or $s.Tick -eq $script:MonLast) { return }
    $script:MonLast = $s.Tick; $v = @{}
    if ($null -ne $s.Cpu) { $v.cpu = @{ v = "$($s.Cpu) %"; n = $s.Cpu; max = 100; s = "$($script:Facts.CPU)" } }
    if ($null -ne $s.Gpu) { $v.gpu = @{ v = "$($s.Gpu) %"; n = $s.Gpu; max = 100; s = ('{0} MHz  ·  VRAM {1:0.0} / {2:0.0} GB' -f $s.GpuClock, ($s.VramUsed / 1024), ($s.VramTotal / 1024)) } }
    if ($null -ne $s.GpuTemp) {
        $v.temp = @{ v = "$($s.GpuTemp) °C"; n = $s.GpuTemp; max = 100; tone = $(if ($s.GpuTemp -ge 85) { 'bad' } elseif ($s.GpuTemp -ge 75) { 'warn' } else { '' })
            s = (Tr $(if ($s.GpuTemp -ge 85) { "Muy caliente · $($s.GpuPower) W" } elseif ($s.GpuTemp -ge 75) { "Caliente · $($s.GpuPower) W" } else { "Normal · $($s.GpuPower) W" })) }
    }
    if ($null -ne $s.RamUsed -and $s.RamTotal) { $pct = [math]::Round(100 * $s.RamUsed / $s.RamTotal); $v.ram = @{ v = "$pct %"; n = $pct; max = 100; s = (Tr ('{0:0.0} de {1:0.0} GB en uso' -f $s.RamUsed, $s.RamTotal)) } }
    if ($null -ne $s.Ping) {
        if ($s.Ping -ge 0) { $v.ping = @{ v = "$($s.Ping) ms"; n = $s.Ping; s = (Tr $(if ($s.Ping -le 20) { 'Excelente' } elseif ($s.Ping -le 50) { 'Bueno' } else { 'Alto: revisa tu conexión' })) } }
        else { $v.ping = @{ v = (Tr 'Sin respuesta'); s = (Tr 'Sin conexión a internet') } }
    }
    if ($null -ne $s.TimerMs) { $v.timer = @{ v = ('{0:0.0##} ms' -f $s.TimerMs); n = $s.TimerMs; max = 16; s = (Tr $(if ($s.TimerMs -le 0.6) { 'Alta precisión: ideal para jugar' } elseif ($s.TimerMs -le 1.1) { 'Buena precisión' } else { 'La de Windows por defecto' })) } }
    $top = @(); if ($s.Top) { foreach ($row in @($s.Top)) { $p = "$row" -split '\|'; $top += @{ t = $p[0]; v = "$($p[1]) %" } } }
    Send-Web @{ type = 'mon'; v = $v; top = $top }
}

# ---- Herramientas de conexión (Rendimiento en vivo y Red) ----
function Get-WebNet { if (-not $script:WebNet) { $script:WebNet = @{ Conn = @{}; Bloat = @{}; Route = @{ Sel = 2 } } }; $script:WebNet }
function Get-WebConnBlocks {
    $c = (Get-WebNet).Conn
    $st = if ($c.St) { $c.St } else { 'Mide la latencia, la estabilidad (jitter) y la pérdida de paquetes hasta los centros de datos donde se alojan muchos juegos online.' }
    $out = @(WRow 'Latencia a las regiones de servidores' $st @(WBtn 'connGo' $(if ($c.Busy) { 'Midiendo...' } elseif ($c.Rows) { 'Medir otra vez' } else { 'Medir conexión' }) -P -Off:([bool]$c.Busy)))
    if ($c.Rows) {
        $out += (WTable @('Destino', 'Latencia', 'Jitter', 'Pérdida') @(foreach ($x in @($c.Rows)) {
                    $tone = if ($x.Avg -lt 0) { 'bad' } elseif ($x.Avg -le 40) { 'ok' } elseif ($x.Avg -le 90) { 'warn' } else { 'bad' }
                    @{ c = @("$($x.Name)", $(if ($x.Avg -lt 0) { 'Sin respuesta' } else { "$($x.Avg) ms" }), "$($x.Jit) ms", "$($x.Loss) %"); tone = @('', $tone, '', $(if ($x.Loss -gt 0) { 'warn' } else { '' })) }
                }) 'r')
    }
    $out
}
function Start-WebConn {
    $c = (Get-WebNet).Conn; if ($c.Busy) { return }
    $c.Busy = $true; $c.Rows = $null; $c.St = 'Midiendo... tarda unos 15 segundos.'
    Start-Async $ConnWork (, $ConnTargets) {
        param($r)
        $c = $script:WebNet.Conn; $c.Busy = $false
        if (-not $r -or $r.Error) { $c.St = "No se pudo medir: $($r.Error)" }
        else {
            $c.Rows = @($r.Rows); $c.St = 'Latencia media · jitter (variación) · pérdida. Para jugar: menos de 50 ms, jitter bajo y 0 % de pérdida.'
            Log "Test de conexión: $((@($r.Rows) | ForEach-Object { "$($_.Name) $($_.Avg) ms" }) -join ', ')"
        }
        Send-WebPanel $script:WebCur
    }
}
function Get-WebNetToolsPanel {
    $n = Get-WebNet; $k = $n.Bloat; $r = $k.Res
    $b = New-Object System.Collections.Generic.List[object]
    $b.Add((WH 'Herramientas de conexión'))
    $st = if ($k.St) { $k.St } else { 'La causa más común de los picos de lag en casa: alguien descarga, ve una serie o sube fotos y tu ping se dispara. Este test mide tu ping en reposo y con la conexión a tope, y te dice si tu router lo gestiona bien. En fibra rápida usa hasta 1 GB de datos: no lo hagas con datos móviles.' }
    $b.Add((WRow 'Ping con la conexión ocupada (bufferbloat)' $st @(WBtn 'bloatGo' $(if ($k.Busy) { 'Midiendo...' } elseif ($r) { 'Repetir test' } else { 'Hacer el test' }) -P -Off:([bool]$k.Busy))))
    if ($r) {
        $tone = { param($v) if ($null -eq $v) { '' } elseif ($v -lt 30) { 'ok' } elseif ($v -lt 60) { 'ok' } elseif ($v -lt 200) { 'warn' } else { 'bad' } }
        $fmt = { param($v) if ($null -eq $v) { 'sin medir' } else { "+$v ms" } }
        $gt = switch ($r.Grade) { { $_ -in 'A+', 'A', 'B' } { 'ok' } 'C' { 'warn' } default { 'bad' } }
        $b.Add(@{ k = 'stats'; o = @(@{ l = 'Nota'; v = "$($r.Grade)"; tone = $gt }, @{ l = 'En reposo'; v = "$($r.Idle) ms" }, @{ l = 'Descargando'; v = (& $fmt $r.DownInc); tone = (& $tone $r.DownInc) }, @{ l = 'Subiendo'; v = (& $fmt $r.UpInc); tone = (& $tone $r.UpInc) }) })
        $b.Add((WNote "Velocidad medida (aproximada): $($r.DownMbps) Mbps de bajada  ·  $($r.UpMbps) Mbps de subida  ·  pérdida $($r.Loss) %  ·  el test ha usado unos $($r.MB) MB de datos."))
        $adv = switch ($r.Grade) {
            { $_ -in 'A+', 'A' } { 'Tu router gestiona muy bien el tráfico: aunque alguien en casa descargue o vea vídeos, tu ping apenas sube. Si notas lag, no viene de aquí: mira la ruta hasta el servidor más abajo.' }
            'B' { 'Tu ping sube algo cuando la conexión está ocupada. Si notas tirones cuando otros usan internet, activa QoS o SQM en tu router (o pide a los demás que pausen las descargas grandes mientras juegas).' }
            default { 'Cuando la conexión está ocupada tu ping se dispara: esta es la causa típica de los picos de lag cuando alguien ve una serie, descarga juegos o sube fotos. Solución: en la configuración del router, activa «QoS», «SQM» o «Smart Queue» y limita la velocidad a un 90 % de la que tienes contratada. Si tu router no lo tiene, juega por cable y activa «Pausar descargas mientras juegas» en Modos.' }
        }
        $b.Add(@{ k = 'notes'; o = @(@{ t = $adv; tone = $gt }) })
    }
    $q = $n.Route; $rr = $q.Res
    $regions = @(for ($i = 0; $i -lt $ConnTargets.Count; $i++) { if ($ConnTargets[$i][0] -notmatch 'Google') { @{ v = "$i"; t = $ConnTargets[$i][0] } } })
    $st = if ($q.St) { $q.St } else { 'Sigue el camino de tus paquetes salto a salto hasta una región de servidores y te dice si el problema está en tu casa, en tu operador o más lejos (donde ya no depende de ti).' }
    $b.Add((WRow '¿Dónde se pierde tu conexión?' $st @(WBtn 'routeGo' $(if ($q.Busy) { 'Analizando...' } elseif ($rr) { 'Analizar otra vez' } else { 'Analizar ruta' }) -P -Off:([bool]$q.Busy))))
    $b.Add((WCtl 'Región' @(WSeg 'routeSel' $q.Sel $regions)))
    if ($rr) {
        $b.Add(@{ k = 'notes'; o = @(@{ t = "$($rr.Verdict)"; d = "$($rr.Detail)"; tone = $(switch ($rr.Level) { 'ok' { 'ok' } 'warn' { 'warn' } default { 'bad' } }) }) })
        $b.Add((WTable @('#', 'Salto', 'Latencia', 'Pérdida') @(foreach ($h in @($rr.Rows)) {
                    $lbl = if ($h.Dest) { "Destino: $($rr.Target)$(if ($rr.Via -eq 'tcp') { ' (medido por TCP)' })" } elseif (-not $h.Addr) { 'Sin respuesta (normal en algunos routers)' } elseif ($h.Ttl -eq 1 -and $h.Private) { "Tu router  ·  $($h.Addr)" } elseif ($h.Name) { "$($h.Name)" } else { "$($h.Addr)" }
                    $lc = if ($null -ne $h.Loss -and $h.Loss -ge 10) { if ($h.Dest) { 'bad' } else { 'warn' } } else { '' }
                    @{ c = @($(if ($h.Dest) { '' } else { "$($h.Ttl)" }), $lbl, $(if ($null -eq $h.Avg) { '-' } else { "$($h.Avg) ms" }), $(if ($null -eq $h.Loss) { '-' } else { "$($h.Loss) %" })); tone = @('dim', $(if (-not $h.Addr) { 'dim' } else { '' }), '', $lc) }
                }) 'r'))
    }
    @{ blocks = $b.ToArray() }
}
function Start-WebBloat {
    $k = (Get-WebNet).Bloat; if ($k.Busy) { return }
    $k.Busy = $true; $k.Res = $null; $k.St = 'Midiendo durante unos 25 segundos: primero en reposo, luego descargando y después subiendo a tope. Mientras tanto, no uses internet en este PC.'
    Start-Async $BloatWork (, 0) {
        param($r)
        $k = $script:WebNet.Bloat; $k.Busy = $false
        if (-not $r -or $r.Error) { $k.St = "No se pudo hacer el test: $(if ($r) { $r.Error } else { 'error desconocido' })" }
        else {
            $k.Res = $r
            $k.St = "Resultado: nota $($r.Grade). En reposo $($r.Idle) ms; con la conexión ocupada sube hasta +$($r.Worst) ms$(if ($r.Tcp) { ' (medido por TCP porque tu red bloquea los pings)' })."
            Log "Test de bufferbloat: nota $($r.Grade) (reposo $($r.Idle) ms, descarga +$($r.DownInc) ms, subida +$($r.UpInc) ms, $($r.DownMbps)/$($r.UpMbps) Mbps)"
        }
        Send-WebPanel 'nettools'
    }
}
function Start-WebRoute {
    $q = (Get-WebNet).Route; if ($q.Busy) { return }
    $tg = $ConnTargets[[int]$q.Sel]
    $q.Busy = $true; $q.Res = $null; $q.St = "Siguiendo la ruta hasta $($tg[0])... tarda unos 15 segundos."
    Start-Async $RouteWork (, $tg) {
        param($r)
        $q = $script:WebNet.Route; $q.Busy = $false
        if (-not $r -or $r.Error) { $q.St = "No se pudo analizar: $(if ($r) { $r.Error } else { 'error desconocido' })" }
        else {
            $q.Res = $r; $q.St = "Ruta hasta $($r.Target): $(@($r.Rows).Count) saltos. Cada salto es un router por el que pasan tus paquetes; la pérdida solo importa si sigue hasta el destino."
            Log "Ruta hasta $($r.Target): $($r.Verdict)"
        }
        Send-WebPanel 'nettools'
    }
}

# ---- Periféricos ----
function Get-WebPeripheralsPanel {
    $f = $script:Facts
    $b = New-Object System.Collections.Generic.List[object]
    $b.Add((WH 'Tus periféricos'))
    $list = @($f.Peripherals | Sort-Object { if ($_.Bus -eq 'Integrado') { 1 } else { 0 } })
    $script:WebFw = @()
    if ($list.Count -eq 0) { $b.Add((WNote 'No se ha detectado ningún periférico externo.')) }
    $i = 0
    foreach ($d in $list) {
        $brand = Get-DeviceBrand $d
        $soft = if ($brand -and $brand[2]) { @($f.InstalledApps | Where-Object { $_ -match [regex]::Escape($brand[2]) } | Select-Object -First 1) } else { @() }
        $sub = @(($d.Kinds | ForEach-Object { Tr $_ }) -join ' + ', (Tr "$($d.Bus)")); if ($brand) { $sub = @($brand[0]) + $sub }
        $softTxt = if ($d.Bus -eq 'Integrado') { 'Integrado en el portátil: se actualiza con la BIOS y Windows Update.' }
                   elseif ($soft.Count) { "✓ $($soft[0]) instalado: ábrelo para comprobar si hay firmware nuevo." }
                   elseif ($brand -and $brand[1]) { "Software oficial: $($brand[1]). Ahí se configura y se actualiza el firmware." }
                   else { 'Marca no reconocida: busca el software oficial con el botón.' }
        $q = if ($brand) { "$($brand[0]) $($d.Name) firmware update" } elseif ($d.Vid) { "$($d.Name) USB VID $($d.Vid) PID $($d.Pid) software firmware" } else { "$($d.Name) firmware update" }
        $script:WebFw += ('https://www.google.com/search?q=' + [uri]::EscapeDataString($q))
        $btns = if ($d.Bus -eq 'Integrado') { @() } else { @(WBtn 'fw' 'Buscar firmware oficial' -v $i) }
        $b.Add((WRow "$($d.Name)" ($sub -join '  ·  ') $btns @{ st = $softTxt; tone = $(if ($soft.Count) { 'ok' } else { '' }) }))
        $i++
    }
    $b.Add((WNote 'El firmware se actualiza siempre con el programa oficial de cada marca y sin desconectar el periférico mientras tanto. Ninguna app genérica puede hacerlo de forma segura.'))
    $b.Add((WH 'Test de polling rate del ratón'))
    $p = $script:WebPoll; if (-not $p) { $p = $script:WebPoll = @{ St = 'Muchos ratones vienen a 500 Hz de fábrica o se resetean tras una actualización. Pulsa «Iniciar test» y mueve el ratón en círculos rápidos.'; Hz = '— Hz' } }
    $b.Add((WRow '¿A cuántos Hz va de verdad tu ratón?' '' @(@{ k = 'size'; t = $p.Hz; id = 'pollHz'; big = $true }, (WBtn 'pollGo' $(if ($p.Busy) { 'Midiendo...' } elseif ($p.Done) { 'Repetir test' } else { 'Iniciar test' }) -P -Off:([bool]$p.Busy))) @{ st = $p.St; tone = $p.Tone }))
    $tw = @($script:Tweaks | Where-Object { $_.Category -eq 'Perifericos' } | ForEach-Object { "$($_.Id)" })
    if ($tw.Count) { $b.Add((WH 'Ajustes')); $b.Add(@{ k = 'tweaks'; ids = $tw }) }
    @{ blocks = $b.ToArray() }
}
function Start-PollTest {
    $p = $script:WebPoll; if (-not $p -or $p.Busy) { return }
    if (-not (Initialize-RawMouse)) { $p.St = 'No se pudo iniciar el test en este equipo.'; Send-WebPanel 'perifericos'; return }
    $hwnd = (New-Object Windows.Interop.WindowInteropHelper $script:WebWin).Handle
    [void][CtRawMouse]::Start($hwnd)
    $script:PollMax = 0.0; $script:PollStart = Get-Date
    $p.Busy = $true; $p.St = 'Mueve el ratón en círculos rápidos y amplios durante 6 segundos...'; $p.Tone = 'acc'
    Send-WebPanel 'perifericos'
    if (-not $script:PollTimer) {
        $script:PollTimer = New-Object Windows.Threading.DispatcherTimer; $script:PollTimer.Interval = [TimeSpan]::FromMilliseconds(100)
        $script:PollTimer.Add_Tick({
            $r = [CtRawMouse]::Rate(250); if ($r -gt $script:PollMax) { $script:PollMax = $r }
            Send-Web @{ type = 'set'; id = 'pollHz'; t = ('{0:0} Hz' -f $r) }
            if (((Get-Date) - $script:PollStart).TotalSeconds -ge 6) { Stop-PollTest -Finish }
        })
    }
    $script:PollTimer.Start()
}
function Stop-PollTest([switch]$Finish) {
    if ($script:PollTimer) { $script:PollTimer.Stop() }
    if ('CtRawMouse' -as [type]) { if ([CtRawMouse]::Active) { [CtRawMouse]::Stop() } }
    $p = $script:WebPoll; if (-not $p) { return }
    $p.Busy = $false; if (-not $Finish) { return }
    $p.Done = $true; $m = $script:PollMax
    if ($m -lt 60) { $p.Hz = '—'; $p.St = 'No se ha detectado movimiento suficiente. Repite el test moviendo el ratón sin parar.'; $p.Tone = 'warn' }
    else {
        $std = @(125, 250, 500, 1000, 2000, 4000, 8000) | Where-Object { $m -ge $_ * 0.8 } | Select-Object -Last 1; if (-not $std) { $std = 125 }
        $p.Hz = "$std Hz"
        if ($std -ge 1000) { $p.St = ('✓ Tu ratón funciona a unos {0} Hz (pico medido: {1:0} Hz). Perfecto para jugar.' -f $std, $m); $p.Tone = 'ok' }
        else { $p.St = ('Tu ratón funciona a unos {0} Hz (pico: {1:0} Hz). Súbelo a 1000 Hz o más en el software de la marca: se nota en la puntería.' -f $std, $m); $p.Tone = 'warn' }
        Log ('Test de polling rate: {0} Hz (pico {1:0} Hz)' -f $std, $m)
    }
    Send-WebPanel 'perifericos'
}

# ---- Salud del PC ----
function Get-WebHealthPanel {
    $f = $script:Facts
    $b = New-Object System.Collections.Generic.List[object]
    $b.Add((WH 'BIOS'))
    $age = $null; try { $age = [int](((Get-Date) - [datetime]::ParseExact($f.BiosDate, 'dd/MM/yyyy', $null)).TotalDays / 30) } catch {}
    $st = if ($null -eq $age) { 'Sin fecha' } elseif ($age -ge 24) { "De hace $age meses" } else { 'Reciente' }
    $b.Add((WRow "Versión $($f.BiosVersion)" "Fecha: $($f.BiosDate)  ·  Placa: $($f.Board)" @(WBtn 'bios' 'Buscar BIOS oficial') @{ pill = @{ t = $st; tone = $(if ($age -ge 24) { 'warn' } else { 'ok' }) }; ps = @('Las BIOS nuevas suelen mejorar estabilidad, compatibilidad y a veces temperaturas. Se instalan solo con la herramienta oficial del fabricante y con el cargador puesto.') }))
    $b.Add((WH 'Discos'))
    foreach ($d in @($f.Disks)) {
        $ok = ($d.Health -eq 'Healthy'); $wear = if ($null -ne $d.Wear) { [int]$d.Wear } else { $null }
        $st = if (-not $ok) { 'Con problemas' } elseif ($null -ne $wear -and $wear -ge 80) { 'Desgastado' } else { 'Buen estado' }
        $bits = @(); if ($null -ne $wear) { $bits += "Desgaste: $wear %" }; if ($d.Temp) { $bits += "Temperatura: $($d.Temp) °C" }; if ($d.Hours) { $bits += "Encendido: $([math]::Round($d.Hours / 24)) días" }
        $ps = @($(if ($bits.Count) { ($bits | ForEach-Object { Tr $_ }) -join '  ·  ' } else { 'Windows no da datos SMART de este disco.' })); if (-not $ok) { $ps += 'Haz copia de seguridad de lo importante cuanto antes.' }
        $b.Add((WRow "$($d.Name)" "$($d.SizeGB) GB  ·  $($d.Media)  ·  $($d.Bus)" @() @{ pill = @{ t = $st; tone = $(if ($st -eq 'Buen estado') { 'ok' } elseif ($st -eq 'Desgastado') { 'warn' } else { 'bad' }) }; ps = $ps }))
    }
    if ($f.BatteryHealth) {
        $b.Add((WH 'Batería'))
        $h = [int]$f.BatteryHealth
        $st = if ($h -ge 80) { "Salud $h %" } elseif ($h -ge 60) { "Salud $h %: algo gastada" } else { "Salud $h %: muy gastada" }
        $ps = @(); if ($f.BatteryCycles) { $ps += "Ciclos de carga: $($f.BatteryCycles)" }
        $ps += 'Para cuidarla: si juegas siempre enchufado, activa en el programa del fabricante (MSI Center, Armoury Crate, Lenovo Vantage...) el límite de carga al 80 %.'
        $b.Add((WRow 'Batería del portátil' ('Capacidad actual: {0:N0} mWh de {1:N0} mWh originales' -f $f.BatteryFull, $f.BatteryDesign) @() @{ pill = @{ t = $st; tone = $(if ($h -ge 80) { 'ok' } elseif ($h -ge 60) { 'warn' } else { 'bad' }) }; ps = $ps }))
    }
    $b.Add((WH 'Windows'))
    if ($f.BootSeconds) {
        $s = [int]$f.BootSeconds; $st = if ($s -le 30) { 'Rápido' } elseif ($s -le 60) { 'Normal' } else { 'Lento' }
        $b.Add((WRow "Arranque de Windows: $s segundos" "Medido por Windows en el último arranque completo ($($f.BootDate))." @() @{ pill = @{ t = $st; tone = $(if ($s -le 30) { 'ok' } elseif ($s -le 60) { '' } else { 'warn' }) }; ps = @('Quitar programas de la sección «Inicio de Windows» es lo que más lo acelera.') }))
    }
    $rp = $script:WebRepair
    $b.Add((WRow 'Reparar Windows' 'Comprueba y repara los archivos del sistema con las herramientas oficiales de Microsoft (DISM y SFC). Útil si notas fallos raros, cuelgues o errores. Tarda entre 10 y 30 minutos y puedes seguir usando el PC.' @(WBtn 'repair' $(if ($rp.Busy) { 'Reparando... (no apagues el PC)' } else { 'Reparar ahora' }) -Off:([bool]$rp.Busy) -ask 'Se van a comprobar y reparar los archivos de Windows (DISM + SFC). Tarda entre 10 y 30 minutos. ¿Empezar?') @{ pill = @{ t = 'Mantenimiento' }; st = $rp.St; tone = $rp.Tone }))
    @{ blocks = $b.ToArray() }
}
function Start-RepairWindows {
    if ($script:WebRepair.Busy) { return }
    $script:WebRepair = @{ Busy = $true; St = 'Reparando... puede tardar hasta 30 minutos. Puedes seguir usando el PC.'; Tone = 'acc' }
    Log 'Reparar Windows: DISM /RestoreHealth y SFC /scannow en marcha...'
    Send-WebPanel 'salud'
    Start-Async $RepairWork $null {
        param($r)
        if ($r.Error) { $script:WebRepair = @{ St = "No se pudo reparar: $($r.Error)"; Tone = 'warn' }; Log "✗ Reparar Windows: $($r.Error)" }
        else {
            $ok = ($r.Dism -eq 0 -and $r.Sfc -eq 0)
            $script:WebRepair = @{ Tone = $(if ($ok) { 'ok' } else { 'warn' }); St = $(if ($ok) { 'Reparación terminada: Windows está en buen estado o se ha reparado. Reinicia cuando puedas.' } else { "Terminó con códigos DISM $($r.Dism) / SFC $($r.Sfc). Reinicia y, si sigues con problemas, vuelve a ejecutarlo." }) }
            Log "Reparar Windows terminado (DISM: $($r.Dism), SFC: $($r.Sfc)). El detalle está en C:\Windows\Logs\CBS\CBS.log"
            Show-AppToast 'Reparación de Windows terminada'
        }
        Send-WebPanel 'salud'
    }
}

# ---- Benchmark ----
function Get-WebBench {
    if (-not $script:WebBench) {
        $runs = @(Get-BenchRuns); $pref = if ($runs.Count) { "$($runs[-1].Game)" } else { '' }
        $ids = @(@($script:Facts.Games) | ForEach-Object { "$($_.Id)" })
        $g = if ($ids -contains $pref) { $pref } elseif ($ids.Count) { $ids[0] } else { $null }
        $script:WebBench = @{ Game = $g; Seconds = 60; Label = $null; Base = $null; St = $null; Tone = '' }
    }
    $script:WebBench
}
function Select-BenchGame($id) {
    $b = Get-WebBench; $b.Game = $id; $b.Base = $null
    $b.Label = if (@(Get-BenchRuns | Where-Object { $_.Game -eq $id }).Count) { 'Después de los ajustes' } else { 'Antes de los ajustes' }
}
function Get-WebBenchPanel {
    $b = Get-WebBench; $s = $script:BenchSync
    $running = $s -and $s.State -in @('wait', 'countdown', 'capture', 'analyze')
    if (-not $b.Label -and $b.Game) { Select-BenchGame $b.Game }
    $blk = New-Object System.Collections.Generic.List[object]
    $games = @(@($script:Facts.Games) | ForEach-Object { @{ v = "$($_.Id)"; t = $GameDefById[$_.Id].Name } })
    $st = if ($b.St) { $b.St } elseif (-not $games.Count) { 'No se ha detectado ningún juego compatible en este PC.' } else { 'Elige juego y duración, pulsa Empezar y entra en partida o en el campo de tiro. La medición empieza sola cuando el juego está abierto, con un aviso sonoro al empezar y al terminar.' }
    $blk.Add((WH 'Medición de FPS y latencia'))
    $blk.Add(@{ k = 'note'; t = $st; tone = $b.Tone; big = $true })
    if ($games.Count) {
        $blk.Add((WCtl 'Juego' @(WSeg 'bGame' $b.Game $games)))
        $blk.Add((WCtl 'Duración' @(WSeg 'bDur' $b.Seconds @(30, 60, 120 | ForEach-Object { @{ v = "$_"; t = "$_ s" } }))))
        $blk.Add((WCtl 'Nombre de la medición' @(@{ k = 'input'; a = 'bLabel'; v = (Tr "$($b.Label)"); max = 40 })))
        $blk.Add((WCtl '' @($(if ($running) { WBtn 'bCancel' 'Cancelar' } else { WBtn 'bStart' 'Empezar medición' -P -Off:([bool]$b.Busy) }))))
    }
    $blk.Add((WNote 'Para comparar de forma justa: misma escena (por ejemplo el campo de tiro o un mapa creativo), mismos gráficos, misma duración y nada más abierto. Usa PresentMon, la herramienta de Intel en la que se basan HWiNFO, FrameView u OCCT.'))
    $all = @(Get-BenchRuns); $runs = @($all | Where-Object { $_.Game -eq $b.Game })
    $hero = $null
    if ($running) { $hero = @{ txt = "$($b.Big)"; l = 'Midiendo' } }
    if ($runs.Count -eq 0) { $blk.Add(@{ k = 'notes'; o = @(@{ t = 'Aún no hay mediciones de este juego. Haz una ahora (antes de aplicar ajustes) y otra después: aquí verás la diferencia en FPS, estabilidad y latencia.' }) }) }
    else {
        $r = $runs[-1]
        if (-not $hero) { $hero = @{ n = [int][math]::Round([double]$r.AvgFps); l = 'FPS medios en la última medición' } }
        $blk.Add((WH ("Última medición  ·  {0}  ·  {1}" -f "$($r.Label)", $r.Date)))
        $latTxt = if ($null -ne $r.InputLat) { (Format-Num $r.InputLat '0.0') + ' ms' } elseif ($null -ne $r.Latency) { (Format-Num $r.Latency '0.0') + ' ms' } else { '—' }
        $blk.Add(@{ k = 'stats'; o = @(
                    @{ l = 'FPS medios'; v = (Format-Num $r.AvgFps); sub = "$($r.Frames) fotogramas en $($r.Seconds) s" },
                    @{ l = '1 % más bajo'; v = (Format-Num $r.Low1); sub = 'Lo que notas en los tirones'; tone = 'acc' },
                    @{ l = '0,1 % más bajo'; v = (Format-Num $r.Low01); sub = 'Los peores momentos' },
                    @{ l = 'Latencia'; v = $latTxt; sub = $(if ($null -ne $r.InputLat) { 'Del ratón a la pantalla' } else { 'Del fotograma a la pantalla' }) },
                    @{ l = 'Tirones'; v = ((Format-Num $r.StutPerMin '0.#') + ' /min'); sub = ('Variación: ' + (Format-Num $r.Sd '0.0') + ' ms'); tone = $(if ([double]$r.StutPerMin -gt 5) { 'warn' } else { '' }) }) })
        $g = @($r.Graph | ForEach-Object { [double]$_ })
        if ($g.Count -gt 1) { $blk.Add(@{ k = 'graph'; pts = $g; avg = [double]$r.AvgFt; max = [math]::Max([double]$r.P99Ft * 1.8, [double]$r.AvgFt * 2.2); t = "Tiempo de cada fotograma (más plano = más fluido; los picos son tirones)  ·  media $(Format-Num $r.AvgFt '0.00') ms" }) }
        $notes = @()
        if ($null -ne $r.GpuBound) {
            if ([double]$r.GpuBound -ge 90) { $notes += @{ t = "La gráfica va al límite ($($r.GpuBound) % del tiempo ocupada): para más FPS, baja ajustes gráficos o la resolución 3D." } }
            elseif ([double]$r.GpuBound -le 65) { $notes += @{ t = "El procesador es el que limita (la gráfica solo va al $($r.GpuBound) %): bajar gráficos casi no dará FPS; cierra programas en segundo plano."; tone = 'warn' } }
            else { $notes += @{ t = "Procesador y gráfica están equilibrados (gráfica al $($r.GpuBound) %)."; tone = 'ok' } }
        }
        if ("$($r.PresentMode)" -match '^Hardware') { $notes += @{ t = "Presentación directa a la pantalla ($($r.PresentMode)): la vía de menor latencia."; tone = 'ok' } }
        elseif ("$($r.PresentMode)" -match 'Composed') { $notes += @{ t = "La imagen pasa por el compositor de Windows ($($r.PresentMode)), que añade latencia: usa pantalla completa o activa las optimizaciones para juegos en ventana."; tone = 'warn' } }
        if ([double]$r.StutPerMin -gt 5) { $notes += @{ t = 'Hay tirones frecuentes: prueba a limpiar la caché de sombreadores (Caché y temporales), revisa la temperatura en Rendimiento en vivo y cierra lo que no uses.'; tone = 'warn' } }
        if ($notes.Count) { $blk.Add(@{ k = 'notes'; o = $notes }) }
        if ($runs.Count -ge 2) {
            $prev = @($runs[0..($runs.Count - 2)]); [array]::Reverse($prev)
            $base = $prev | Where-Object { "$($_.Id)" -eq "$($b.Base)" } | Select-Object -First 1
            if (-not $base) { $base = ($prev | Where-Object { "$($_.Label)" -match 'Antes' } | Select-Object -Last 1); if (-not $base) { $base = $prev[-1] } }
            $blk.Add((WH 'Comparar con'))
            $blk.Add((WCtl '' @(WSeg 'bBase' "$($base.Id)" @($prev | Select-Object -First 8 | ForEach-Object { @{ v = "$($_.Id)"; t = "$($_.Label)  ·  $($_.Date)" } }))))
            foreach ($x in @(Get-WebBenchCompare $base $r)) { $blk.Add($x) }
        }
    }
    if ($all.Count) {
        $blk.Add((WH 'Historial'))
        $blk.Add((WTable @('Fecha', 'Juego · medición', 'FPS', '1 % bajo', 'Latencia', '') @(foreach ($x in ($all | Sort-Object Date -Descending | Select-Object -First 20)) {
                        $lt = if ($null -ne $x.InputLat) { (Format-Num $x.InputLat '0.0') + ' ms' } elseif ($null -ne $x.Latency) { (Format-Num $x.Latency '0.0') + ' ms' } else { '—' }
                        @{ c = @("$($x.Date)", "$($x.GameName)  ·  $($x.Label)", (Format-Num $x.AvgFps), (Format-Num $x.Low1), $lt); tone = @('dim', '', 'b', 'acc', 'dim'); del = @{ a = 'bDel'; v = "$($x.Id)"; t = 'Borrar esta medición' } }
                    }) 'r'))
    }
    @{ hero = $hero; blocks = $blk.ToArray() }
}
function Get-WebBenchCompare($base, $now) {
    function Pct2($a, $c) { if ($null -eq $a -or $null -eq $c -or "$a" -eq '' -or [double]$a -eq 0) { return $null }; return 100 * ([double]$c - [double]$a) / [double]$a }
    $fpsP = Pct2 $base.AvgFps $now.AvgFps; $lowP = Pct2 $base.Low1 $now.Low1
    $bLat = if ($null -ne $now.InputLat -and $null -ne $base.InputLat) { @($base.InputLat, $now.InputLat) } else { @($base.Latency, $now.Latency) }
    $head = if ($null -ne $fpsP) { ('{0}{1:0.#} % de FPS medios  ·  {2}{3:0.#} % en el 1 % más bajo' -f $(if ($fpsP -ge 0) { '+' } else { '' }), $fpsP, $(if ($lowP -ge 0) { '+' } else { '' }), $lowP) } else { '' }
    $good = ($fpsP -ge 2 -or $lowP -ge 3); $bad = ($fpsP -le -3 -and $lowP -le -3)
    $verdict = if ($good) { 'Mejora clara respecto a la medición elegida.' } elseif ($bad) { 'Ha ido a peor: revisa si la escena era la misma o deshaz los últimos cambios.' } else { 'Diferencia pequeña: dentro de lo que varía entre partidas. Repite la medición para confirmarlo.' }
    $rows = foreach ($d in @(@('FPS medios', $base.AvgFps, $now.AvgFps, $true, '0'), @('1 % más bajo', $base.Low1, $now.Low1, $true, '0'), @('0,1 % más bajo', $base.Low01, $now.Low01, $true, '0'),
            @('Latencia (ms)', $bLat[0], $bLat[1], $false, '0.0'), @('Variación (ms)', $base.Sd, $now.Sd, $false, '0.0'), @('Tirones por minuto', $base.StutPerMin, $now.StutPerMin, $false, '0.#'))) {
        $p = Pct2 $d[1] $d[2]; $chg = if ($null -eq $p) { '—' } else { ('{0}{1:0.#} %' -f $(if ($p -ge 0) { '+' } else { '' }), $p) }
        $better = if ($null -eq $p -or [math]::Abs($p) -lt 1.5) { $null } elseif ($d[3]) { $p -gt 0 } else { $p -lt 0 }
        @{ c = @($d[0], (Format-Num $d[1] $d[4]), (Format-Num $d[2] $d[4]), $chg); tone = @('', 'dim', 'b', $(if ($null -eq $better) { 'dim' } elseif ($better) { 'ok' } else { 'bad' })) }
    }
    $script:BenchShare = @{ Base = $base; Now = $now; FpsP = $fpsP; LowP = $lowP; Game = $now.Game; Lat0 = $bLat[0]; Lat1 = $bLat[1] }
    @(@{ k = 'notes'; o = @(@{ t = $head; d = $verdict; tone = $(if ($good) { 'ok' } elseif ($bad) { 'bad' } else { 'warn' }); big = $true }) },
        (WTable @('', "$($base.Label)", "$($now.Label)", 'Cambio') @($rows) 'r'),
        (WCtl '' @(WBtn 'bShare' 'Compartir resultado (imagen)')))
}
function Start-Bench {
    $b = Get-WebBench; if (-not $b.Game) { return }
    if ($script:BenchSync -and $script:BenchSync.State -in @('wait', 'countdown', 'capture', 'analyze')) { return }
    if (Test-Path $PmPath) {
        $sig = Get-AuthenticodeSignature $PmPath
        if ($sig.Status -ne 'Valid' -or "$($sig.SignerCertificate.Subject)" -notmatch '^CN=Intel Corporation,') { Remove-Item $PmPath -Force -ErrorAction SilentlyContinue; Log '· PresentMon no tenía una firma válida de Intel: se vuelve a descargar' }
    }
    if (-not (Test-Path $PmPath)) {
        $b.Busy = $true; $b.Tone = ''; $b.St = 'Descargando PresentMon (menos de 1 MB) desde el GitHub oficial de Intel y comprobando su firma...'; Send-WebPanel 'benchmark'
        Start-Async $PmDownloadWork @($ToolsDir) {
            param($r)
            $b = $script:WebBench; $b.Busy = $false
            if (-not $r -or $r.Error) { $b.St = "No se pudo descargar PresentMon: $($r.Error)"; $b.Tone = 'warn'; Log "✗ PresentMon: $($r.Error)"; Send-WebPanel 'benchmark'; return }
            Log "✓ PresentMon $($r.Version) descargado y verificado (firma de Intel)"; Start-Bench
        }
        return
    }
    $b.Tone = ''; $b.RunSeconds = $b.Seconds; $b.Big = '···'
    $script:BenchSync = [hashtable]::Synchronized(@{ State = 'wait'; Cancel = $false; Count = 0; Start = $null })
    Log "Benchmark: esperando a $($GameDefById[$b.Game].Name) ($($b.Seconds) s)"
    if (-not $script:BenchTimer) {
        $script:BenchTimer = New-Object Windows.Threading.DispatcherTimer; $script:BenchTimer.Interval = [TimeSpan]::FromMilliseconds(250)
        $script:BenchTimer.Add_Tick({ Update-BenchStatus })
    }
    $script:BenchLastState = ''; $script:BenchLastBig = $null; $script:BenchTimer.Start()
    $exes = [string[]]$GameDefById[$b.Game].Exes
    Start-Async $BenchWork @($script:BenchSync, $PmPath, $exes, $b.Seconds, (Join-Path $ToolsDir 'ultima-medicion.csv'), "$BenchAnalyze") { param($r) Finish-Bench $r }
    Update-BenchStatus
}
function Update-BenchStatus {
    $s = $script:BenchSync; $b = $script:WebBench; if (-not $s -or -not $b) { return }
    switch ($s.State) {
        'wait' { $b.St = "Esperando a que abras $($GameDefById[$b.Game].Name)... Puedes minimizar esta ventana: la medición empezará sola."; $b.Big = '···' }
        'countdown' { if ($script:BenchLastState -ne 'countdown') { [System.Media.SystemSounds]::Beep.Play() }; $b.St = 'Juego detectado. Ponte en la escena que quieras medir: la medición empieza en unos segundos.'; $b.Big = "$($s.Count)" }
        'capture' {
            if ($script:BenchLastState -ne 'capture') { [System.Media.SystemSounds]::Exclamation.Play() }
            $b.St = 'Midiendo... juega con normalidad y no salgas del juego hasta oír el aviso.'; $b.Big = "$([math]::Max(0, $b.RunSeconds - [int]((Get-Date) - $s.Start).TotalSeconds)) s" }
        'analyze' { $b.St = 'Analizando los fotogramas...'; $b.Big = '···' }
    }
    $key = "$($s.State)|$($b.Big)"
    if ($key -ne $script:BenchLastBig) { $script:BenchLastBig = $key; Send-WebPanel 'benchmark' }
    $script:BenchLastState = $s.State
}
function Finish-Bench($r) {
    if ($script:BenchTimer) { $script:BenchTimer.Stop() }
    $b = $script:WebBench; if ($script:BenchSync) { $script:BenchSync.State = 'done' }
    if (-not $r -or $r.Cancelled) { $b.St = 'Medición cancelada.'; $b.Tone = ''; Send-WebPanel 'benchmark'; return }
    if ($r.Error) { $b.St = "No se pudo medir: $($r.Error)"; $b.Tone = 'warn'; Log "✗ Benchmark: $($r.Error)"; Send-WebPanel 'benchmark'; return }
    $run = [ordered]@{ Id = [guid]::NewGuid().ToString(); Date = (Get-Date).ToString('yyyy-MM-dd HH:mm'); Game = $b.Game; GameName = $GameDefById[$b.Game].Name
        Label = $(if ("$($b.Label)".Trim()) { (Tr "$($b.Label)".Trim()) } else { 'Medición' }); Mode = "$((Get-ModeState).current)"; Applied = @($script:Tweaks | Where-Object Applied).Count }
    foreach ($k in $r.Keys) { $run[$k] = $r[$k] }
    Save-BenchRuns (@(Get-BenchRuns) + @([pscustomobject]$run))
    [System.Media.SystemSounds]::Asterisk.Play()
    [void](Show-Toast 'Miki Tweaks' ("Medición terminada: {0} FPS medios, {1} en el 1 % más bajo" -f (Format-Num $r.AvgFps), (Format-Num $r.Low1)))
    $b.St = '✓ Medición guardada. Aplica ajustes y vuelve a medir con la misma escena para ver la diferencia.'; $b.Tone = 'ok'; $b.Base = $null
    Log ("✓ Benchmark {0}: {1} FPS medios, 1 % bajos {2}, latencia {3} ms" -f $run.GameName, (Format-Num $r.AvgFps), (Format-Num $r.Low1), (Format-Num $r.Latency '0.0'))
    $b.Label = 'Después de los ajustes'
    Show-AppToast 'Medición guardada'
    Update-NextSteps; Send-WebPanel 'benchmark'
}
function Render-BenchResults { Send-WebPanel 'benchmark' }

# ---- Acciones de la fase 3 ----
function Invoke-WebAct3($key, $a, $v) {
    switch ($a) {
        'connGo' { Start-WebConn }
        'bloatGo' { Start-WebBloat; $key = 'nettools' }
        'routeGo' { Start-WebRoute; $key = 'nettools' }
        'routeSel' { $i = 0; if ([int]::TryParse("$v", [ref]$i) -and $i -ge 0 -and $i -lt $ConnTargets.Count) { (Get-WebNet).Route.Sel = $i }; return $true }
        'fw' { $i = 0; if ([int]::TryParse("$v", [ref]$i) -and $i -ge 0 -and $i -lt @($script:WebFw).Count -and "$($script:WebFw[$i])" -match '^https://') { Start-Process "$($script:WebFw[$i])" }; return $true }
        'pollGo' { Start-PollTest; return $true }
        'bios' { $f = $script:Facts; Start-Process ('https://www.google.com/search?q=' + [uri]::EscapeDataString("$($f.Maker) $($f.Model) BIOS download support")); return $true }
        'repair' { Start-RepairWindows; return $true }
        'bGame' { if ($GameDefById.ContainsKey("$v") -and -not ($script:BenchSync -and $script:BenchSync.State -in @('wait', 'countdown', 'capture', 'analyze'))) { Select-BenchGame "$v"; (Get-WebBench).St = $null } }
        'bDur' { if ("$v" -in '30', '60', '120') { (Get-WebBench).Seconds = [int]"$v" }; return $true }
        'bLabel' { (Get-WebBench).Label = ("$v" -replace '[\x00-\x1F]', '').Trim(); if ((Get-WebBench).Label.Length -gt 40) { (Get-WebBench).Label = (Get-WebBench).Label.Substring(0, 40) }; return $true }
        'bStart' { Start-Bench; return $true }
        'bCancel' { if ($script:BenchSync) { $script:BenchSync.Cancel = $true; (Get-WebBench).St = 'Cancelando...'; Send-WebPanel 'benchmark' }; return $true }
        'bBase' { (Get-WebBench).Base = "$v" }
        'bShare' { Invoke-Safe 'compartir resultado' { [void](Export-BenchShare) }; return $true }
        'bDel' { Save-BenchRuns @(Get-BenchRuns | Where-Object { "$($_.Id)" -ne "$v" }); Log 'Medición borrada del historial'; (Get-WebBench).Base = $null }
        default { return $false }
    }
    Send-WebPanel $key
    return $true
}

# ---------- Asistente del perfil (fase 4): misma lógica que la versión clásica, pintado por la página ----------
function Show-View($v) { if ($v -eq 'ResultsView' -and $script:Tweaks.Count) { Send-WebState $script:WebCur } else { Send-WebWelcome } }
function Send-WebWelcome { Send-Web @{ type = 'welcome'; welcome = @{ games = @($GameDefs | ForEach-Object { $_.Name }); profile = (Tr (Get-ProfileText (Get-UseProfile))); modes = (Get-WebModes) } } }
function Update-WelcomeProfile { }
function Show-Setup([string]$From = 'welcome') {
    $p = Get-UseProfile
    $det = if (Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue | Select-Object -First 1) { 'portatil' } else { 'sobremesa' }
    $script:Wiz = @{ Step = 0; From = $From; Detected = $det; Type = $(if ($p) { $p.Type } else { $det }); Uses = @(if ($p) { $p.Uses })
        Priority = $(if ($p -and $p.Priority) { $p.Priority } else { 'equilibrio' }); Battery = $(if ($p -and $p.Battery) { $p.Battery } else { 'enchufado' })
        AutoBattery = $null; AutoGame = $null; Activate = $true }
    Render-SetupStep
}
function Render-SetupStep {
    $w = $script:Wiz; $steps = @(Get-SetupSteps); if ($w.Step -ge $steps.Count) { $w.Step = $steps.Count - 1 }
    $key = $steps[$w.Step]; $lap = ($w.Type -eq 'portatil')
    $q = switch ($key) {
        'tipo'      { @('¿Qué ordenador es?', "Los modos cambian bastante: un portátil cuida la batería y la temperatura; un sobremesa puede ir siempre a tope o en silencio. Hemos detectado un $(if ($w.Detected -eq 'portatil') { 'portátil' } else { 'sobremesa' }).") }
        'uso'       { @('¿Para qué lo usas?', 'Marca todo lo que hagas a menudo. Con esto decidimos qué modos tienes y qué ajustes te recomendamos.') }
        'prioridad' { @('¿Qué prefieres en el día a día?', 'Cuando no estás jugando ni haciendo nada pesado.') }
        'bateria'   { @('¿Cómo lo usas normalmente?', 'Así sabemos si cambiar de modo solo al desenchufarlo y cuánto cuidar la batería.') }
        'resumen'   { @('Tu configuración', (Get-ProfileText (Get-WizProfile)) + '.') }
    }
    $opts = switch ($key) {
        'tipo' { @(@('Portátil', 'Con batería. Modos para jugar enchufado, trabajar y alargar la batería.', 'portatil'), @('Sobremesa', 'Siempre enchufado. Modos para rendir al máximo o ir en silencio.', 'sobremesa')) }
        'uso' { @(@('Jugar en competitivo', 'Fortnite, VALORANT, CS2... Máximos FPS y mínima latencia.', 'competitivo'), @('Jugar por diversión', 'Juegos con amigos o de un jugador, sin obsesionarse con los FPS.', 'casual'),
                @('Trabajar o estudiar', 'Office, navegador, videollamadas, clases.', 'trabajo'), @('Crear contenido', 'Editar vídeo o fotos, hacer streaming, grabar.', 'creacion'), @('Navegar y ver series', 'Internet, YouTube, Netflix y poco más.', 'basico')) }
        'prioridad' { @(@('Máximo rendimiento', 'Que todo vaya lo más rápido posible, aunque gaste más y haga más ruido.', 'rendimiento'), @('Equilibrio', 'Rendimiento cuando hace falta y tranquilo el resto del tiempo.', 'equilibrio'),
                @($(if ($lap) { 'Batería y temperatura' } else { 'Silencio y temperatura' }), $(if ($lap) { 'Más horas sin cargador y un portátil más fresco.' } else { 'Ventiladores tranquilos y el PC más fresco.' }), 'silencio')) }
        'bateria' { @(@('Casi siempre enchufado', 'En la mesa, con el cargador puesto.', 'enchufado'), @('A menudo con batería', 'Clase, trabajo, sofá... lo desenchufas cada día.', 'bateria')) }
        default { @() }
    }
    $o = @(foreach ($x in $opts) {
        $sel = switch ($key) { 'tipo' { $w.Type -eq $x[2] } 'uso' { @($w.Uses) -contains $x[2] } 'prioridad' { $w.Priority -eq $x[2] } 'bateria' { $w.Battery -eq $x[2] } }
        @{ v = $x[2]; t = (Tr $x[0]); d = (Tr $x[1]); on = [bool]$sel; badge = $(if ($key -eq 'tipo' -and $x[2] -eq $w.Detected) { Tr 'Detectado' } else { '' }) } })
    $msg = [ordered]@{ type = 'setup'; step = $w.Step + 1; total = $steps.Count; kicker = (Tr 'Tu perfil de uso'); q = (Tr $q[0]); d = (Tr $q[1]); multi = ($key -eq 'uso'); opts = $o
        back = (Tr $(if ($w.Step -gt 0) { 'Atrás' } elseif (Get-UseProfile) { 'Cancelar' } else { 'Ahora no' })); next = (Tr $(if ($key -eq 'resumen') { 'Guardar y empezar' } else { 'Siguiente' }))
        nextOff = ($key -eq 'uso' -and -not @($w.Uses).Count); hint = $(if ($key -eq 'uso' -and -not @($w.Uses).Count) { Tr 'Marca al menos una opción' } else { '' }) }
    if ($key -eq 'resumen') {
        $p = Get-WizProfile
        $mods = @(); if (Test-Gamer $p) { $mods += 'Modo Juego' }; if (@($p.Uses) -contains 'creacion') { $mods += 'Modo Creación' }
        $mods += $(if (@($p.Uses) -contains 'trabajo') { 'Modo Trabajo' } else { 'Modo Diario' }); $mods += $(if ($lap) { 'Ahorro de batería' } else { 'Modo Silencio' })
        $notes = @()
        if (-not (Test-Gamer $p)) { $notes += 'Los ajustes de juegos pasan a opcionales y desaparece el Modo Juego.' }
        if (@($p.Uses) -contains 'creacion') { $notes += 'Nuevo Modo Creación, y Windows deja de frenar OBS y los editores en segundo plano.' }
        if (-not $lap) { $notes += 'Sin ahorro de batería: en su lugar tienes un Modo Silencio.' }
        if ($p.Priority -eq 'silencio' -or ($lap -and $p.Battery -eq 'bateria')) { $notes += 'Se recomienda limitar los FPS para que el equipo vaya más fresco.' }
        if ($p.Type -eq 'sobremesa' -and $p.Priority -eq 'rendimiento') { $notes += 'El modo del día a día también usa el plan de alto rendimiento.' }
        if ($null -eq $w.AutoBattery) { $w.AutoBattery = $lap -and (($p.Battery -eq 'bateria') -or (Test-AutoMode)) }
        if ($null -eq $w.AutoGame) { $w.AutoGame = (@($p.Uses) -contains 'competitivo') -or (Test-GameWatch) }
        $rec = Get-WizRecommendedMode
        $recName = if ($rec -eq 'trabajo') { if (@($p.Uses) -contains 'trabajo') { 'Modo Trabajo' } else { 'Modo Diario' } } else { $ModeDefs[$rec].Name }
        $rows = @()
        if ($lap) { $rows += @{ a = 'AutoBattery'; t = (Tr 'Pasar a Ahorro de batería al desenchufar el cargador'); d = (Tr 'Y volver a tu modo al enchufarlo.'); on = [bool]$w.AutoBattery } }
        if (Test-Gamer $p) { $rows += @{ a = 'AutoGame'; t = (Tr 'Activar el Modo Juego al abrir un juego'); d = (Tr 'Al cerrarlo vuelve solo al modo que tenías.'); on = [bool]$w.AutoGame } }
        $rows += @{ a = 'Activate'; t = (Tr "Activar ahora el $recName"); d = (Tr 'El modo que mejor encaja con tu perfil para el día a día.'); on = [bool]$w.Activate }
        $msg.sum = @{ lModes = (Tr 'Tus modos'); modes = @($mods | ForEach-Object { Tr $_ }); lNotes = (Tr 'Qué cambia'); notes = @($notes | ForEach-Object { Tr $_ }); lAuto = (Tr 'Automático'); rows = $rows }
    }
    Send-Web $msg
}
function Invoke-WebSetup($a, $v) {
    $w = $script:Wiz; if (-not $w) { return }
    $key = @(Get-SetupSteps)[$w.Step]
    switch ($a) {
        'pick' {
            $v = "$v"
            switch ($key) {
                'tipo' { if ($v -in 'portatil', 'sobremesa') { $w.Type = $v } }
                'prioridad' { if ($v -in 'rendimiento', 'equilibrio', 'silencio') { $w.Priority = $v } }
                'bateria' { if ($v -in 'enchufado', 'bateria') { $w.Battery = $v } }
                'uso' { if ($v -in 'competitivo', 'casual', 'trabajo', 'creacion', 'basico') { if (@($w.Uses) -contains $v) { $w.Uses = @($w.Uses | Where-Object { $_ -ne $v }) } else { $w.Uses = @($w.Uses) + $v } } }
            }
            $w.AutoBattery = $null; $w.AutoGame = $null
        }
        'tg' { if ("$($v.id)" -in 'AutoBattery', 'AutoGame', 'Activate') { $w["$($v.id)"] = [bool]$v.on }; return }
        'back' { if ($w.Step -gt 0) { $w.Step-- } else { $script:Wiz = $null; Exit-Setup; return } }
        'next' {
            if ($key -eq 'uso' -and -not @($w.Uses).Count) { return }
            if ($key -eq 'resumen') { Complete-Setup; return }
            $w.Step++
        }
        default { return }
    }
    Render-SetupStep
}
function Exit-Setup { if ($script:Tweaks.Count -and $script:Sync.Facts) { Send-WebState $script:WebCur } else { Send-WebWelcome } }
function Complete-Setup {
    $w = $script:Wiz; $p = Get-WizProfile; $script:Wiz = $null
    Set-Setting 'perfil' @{ type = $p.Type; uses = @($p.Uses); priority = $p.Priority; battery = $p.Battery }
    Update-ModesForProfile
    Log "Perfil de uso: $(Get-ProfileText $p) (prioridad: $($p.Priority))"
    $lap = ($p.Type -eq 'portatil')
    try { if ($lap -and $w.AutoBattery) { if (-not (Test-AutoMode)) { Set-AutoMode $true; Log '✓ Cambio automático de modo activado' } } elseif (Test-AutoMode) { Set-AutoMode $false; Log '↺ Cambio automático de modo desactivado' } } catch { Log "✗ Cambio automático: $($_.Exception.Message)" }
    try { if ((Test-Gamer $p) -and $w.AutoGame) { if (-not (Test-GameWatch)) { Set-GameWatch $true; Log '✓ Modo Juego automático activado' } } elseif (Test-GameWatch) { Set-GameWatch $false; Log '↺ Modo Juego automático desactivado' } } catch { Log "✗ Modo Juego automático: $($_.Exception.Message)" }
    if ($w.Activate) { $rec = Get-WizRecommendedMode; try { $st = Get-ModeState; $st.autoSwitched = $false; $st.watchActive = $false; Save-ModeState $st; Invoke-Mode $rec } catch { Log "✗ $($_.Exception.Message)" } }
    Update-ModeChip; $script:WebPanelsDirty = $true
    Show-AppToast "Perfil guardado: $((Get-ProfileText $p).ToLower())"
    if ($script:Tweaks.Count -and $script:Sync.Facts) { Complete-WebScan } else { Send-WebWelcome }   # con el perfil nuevo cambian las recomendaciones
}

# ---- Acciones de los paneles ----
function Invoke-WebAct($key, $a, $v) {
    switch ($a) {
        # Modos
        'mode' { if ($ModeDefs.ContainsKey("$v")) { Invoke-WebMode "$v" } }
        'auto' { try { Set-AutoMode ([bool]$v); Log $(if ($v) { '✓ Cambio automático de modo activado' } else { '↺ Cambio automático de modo desactivado' }) } catch { Log "✗ Cambio automático: $($_.Exception.Message)" } }
        'watch' { try { Set-GameWatch ([bool]$v); Show-AppToast $(if ($v) { 'Modo Juego automático activado' } else { 'Modo Juego automático desactivado' }) $(if ($v) { 'ok' } else { 'info' }) } catch { Log "✗ Modo Juego automático: $($_.Exception.Message)" } }
        'closeApp' {
            $k = "$($v.id)"; if (-not $CloseApps.Contains($k)) { return }
            $cur = @(Get-Setting 'closeOnGame' @() | Where-Object { $_ -and $_ -ne $k }); if ($v.on) { $cur += $k }
            Set-Setting 'closeOnGame' @($cur); Log "Modo Juego cerrará: $(if ($cur.Count) { ($cur | ForEach-Object { $CloseApps[$_] }) -join ', ' } else { 'nada' })"
        }
        'closeNow' { Close-GameNuisances; Show-AppToast 'Programas marcados cerrados' }
        'pauseDl' { Set-Setting 'pauseDownloads' ([bool]$v); Log "Pausar descargas al jugar: $(if ($v) { 'activado' } else { 'desactivado' })" }
        # Ajustes
        'setup' { Show-Setup 'ajustes' }
        'restorePoint' { Set-Setting 'restorePoint' ([bool]$v); Log "Ajuste: punto de restauración antes de aplicar $(if ($v) { 'activado' } else { 'desactivado' })" }
        'restoreNow' {
            Send-Web @{ type = 'busy'; title = (Tr 'Creando punto de restauración...'); sub = (Tr 'Tarda unos segundos.') }; DoEvents
            $ok = $true
            try { Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue; Checkpoint-Computer -Description 'Miki Tweaks (manual)' -RestorePointType MODIFY_SETTINGS -WarningAction SilentlyContinue; Log '✓ Punto de restauración creado' }
            catch { $ok = $false; Log "✗ Punto de restauración: $($_.Exception.Message)" }
            Send-Web @{ type = 'done'; ok = $ok; title = (Tr $(if ($ok) { 'Punto de restauración creado' } else { 'No se pudo crear' })); sub = (Tr 'Windows crea como máximo uno cada 24 horas.'); reboot = $false; delta = 0 }
        }
        'undoAll' { foreach ($t in @(Get-WebUndoAll)) { $t.Want = $false }; $script:ApplyLabel = 'Deshacer todos los cambios'; Invoke-WebApply }
        'saveProfile' { Save-Profile }
        'loadProfile' { Load-Profile }
        'accent' { if ($WebAccents.Contains("$v")) { Set-Setting 'accent' "$v"; Send-Web @{ type = 'accent'; hex = $WebAccents["$v"] } } }
        'lang' {
            $new = "$v"; if ($new -notin 'auto', 'es', 'en' -or $new -eq "$(Get-Setting 'lang' 'auto')") { return }
            Set-Setting 'lang' $new; Log "Idioma: $new"
            if ($env:FT_TEST -eq '1') { return }
            Show-AppToast 'Reiniciando para cambiar el idioma... / Restarting to change the language...' 'ok'
            $t = New-Object Windows.Threading.DispatcherTimer; $t.Interval = [TimeSpan]::FromMilliseconds(900)
            $t.Add_Tick({ param($ts, $te) $ts.Stop(); try { Open-MainApp } catch {}; $script:WebWin.Close() })
            $t.Start()
        }
        'tray' { try { Set-TrayIcon ([bool]$v); Log $(if ($v) { '✓ Icono en la bandeja activado' } else { '↺ Icono en la bandeja desactivado' }) } catch { Log "✗ Icono en la bandeja: $($_.Exception.Message)" } }
        'weekly' { try { Set-WeeklyCheck ([bool]$v); Log $(if ($v) { '✓ Aviso semanal activado (sábados a las 18:00)' } else { '↺ Aviso semanal desactivado' }) } catch { Log "✗ Aviso semanal: $($_.Exception.Message)" } }
        'weeklyTest' {
            if ($script:WebWeeklyBusy) { return }
            $script:WebWeeklyBusy = $true; Send-WebPanel 'ajustes'
            $work = [scriptblock]::Create("`$AppVersion = '$AppVersion'; `$UpdateUrlDefault = '$UpdateUrlDefault'; " + 'return ,@(& {' + (Get-Command Get-WeeklyStatus).Definition + '})')
            Start-Async $work $null {
                param($r)
                $script:WebWeeklyBusy = $false
                $m = @($r | Where-Object { $_ })
                $txt = if ($m.Count) { ($m -join ' · ') + '.' } else { 'Todo al día: driver y Windows actualizados.' }
                if (-not (Show-Toast 'Miki Tweaks' $txt)) { Show-AppToast $txt 'info' }
                Log "Aviso de prueba: $txt"; Send-WebPanel 'ajustes'
            }
        }
        'export' { Export-Report }
        'appCheck' { Start-UpdateCheck }
        'appUpdate' { Start-UpdateInstall }
        'copyReport' { Copy-ErrorReport }
        'openData' { Start-Process explorer.exe $DataDir }
        'web' { if ($ProjectUrlDefault -match '^https://') { Start-Process $ProjectUrlDefault } }
        'support' { if ($SupportUrlDefault -match '^https://') { Start-Process $SupportUrlDefault } }
        # Historial
        'undoBatch' {
            $x = @(Get-ChangeHistory) | Where-Object { "$($_.Id)" -eq "$v" } | Select-Object -First 1; if (-not $x) { return }
            $byId = @{}; foreach ($t in $script:Tweaks) { $byId[$t.Id] = $t }
            $undo = @(Get-WebBatchUndo $x $byId); if (-not $undo.Count) { return }
            foreach ($t in $undo) { $t.Want = $false }
            $script:ApplyLabel = 'Deshacer una tanda anterior'; Invoke-WebApply
        }
        # Caché
        'cacheSel' { $sel = Get-WebCacheSel; if ($sel.ContainsKey("$($v.id)") -and -not $script:WebCacheBusy) { $sel["$($v.id)"] = [bool]$v.on } }
        'clean' { Start-CacheClean; return }
        'rescan' { if (-not $script:WebCacheBusy) { $script:WebCacheState = $null; Start-CacheScan } }
        # Actualizaciones (solo enlaces https: la dirección viene de la web de NVIDIA y la app corre como admin)
        'drvOpen' { $url = "$($script:WebUpd.DrvUrl)"; if ($url -match '^https://') { Start-Process $url; Log "Abierta la descarga: $url" }; return }
        'drvCheck' { Start-DriverCheck; return }
        'wuSearch' { if (-not $script:WebUpd.WuBusy -and -not $script:WuBusy) { Start-WuSearch }; return }
        'wuInstall' { if (-not $script:WuBusy) { Start-WuInstall }; return }
        'wuOpen' { Start-Process 'ms-settings:windowsupdate'; return }
        default { [void](Invoke-WebAct3 $key $a $v); return }
    }
    Send-WebPanel $key
}

# ---------- Ventana ----------
function Start-WebUI([string]$CapDir) {
    $lib = Get-WebLibDir; $ui = Get-WebUiDir
    if (-not $lib -or -not $ui) {
        [void](Get-MsgBox).Invoke((Tr 'No se han podido preparar los archivos de la interfaz. Comprueba la conexión a internet o descarga otra vez el ZIP de la web de Miki Tweaks.'), 'Miki Tweaks', 'OK', 'Error')
        Write-CrashLog "lib: $lib, ui: $ui" 'archivos de la interfaz'; return
    }
    Add-Type -AssemblyName Microsoft.VisualBasic
    Add-Type -Path (Join-Path $lib 'Microsoft.Web.WebView2.Core.dll')
    Add-Type -Path (Join-Path $lib 'Microsoft.Web.WebView2.Wpf.dll')
    [Microsoft.Web.WebView2.Core.CoreWebView2Environment]::SetLoaderDllFolderPath($lib)
    try { [void][Microsoft.Web.WebView2.Core.CoreWebView2Environment]::GetAvailableBrowserVersionString() } catch {
        # Windows 11 ya lo trae; en algún Windows 10 hay que instalar el motor de Edge que usa la ventana
        if ((Get-MsgBox).Invoke((Tr 'Falta Microsoft Edge WebView2, el componente de Windows que dibuja la ventana de la app. Es gratis y oficial de Microsoft. ¿Abrir la página de descarga?'), 'Miki Tweaks', 'YesNo', 'Warning') -eq 'Yes') { Start-Process 'https://go.microsoft.com/fwlink/p/?LinkId=2124703' }
        return
    }
    if (-not ('MtWeb.Win' -as [type])) {
        Add-Type -Namespace MtWeb -Name Win -MemberDefinition '[DllImport("user32.dll")] public static extern bool ReleaseCapture(); [DllImport("user32.dll")] public static extern System.IntPtr SendMessage(System.IntPtr h, int m, System.IntPtr w, System.IntPtr l);'
    }
    $w = New-Object System.Windows.Window
    $w.Title = 'Miki Tweaks'; $w.Width = 1160; $w.Height = 780; $w.MinWidth = 1000; $w.MinHeight = 660
    $w.WindowStyle = 'None'; $w.ResizeMode = 'CanResize'; $w.WindowStartupLocation = 'CenterScreen'
    $w.Background = New-Object Windows.Media.SolidColorBrush ([Windows.Media.Color]::FromRgb(10, 12, 13))
    $ch = New-Object System.Windows.Shell.WindowChrome
    $ch.CaptionHeight = 0; $ch.GlassFrameThickness = 0; $ch.ResizeBorderThickness = 5; $ch.CornerRadius = 0
    [System.Windows.Shell.WindowChrome]::SetWindowChrome($w, $ch)
    try { New-AppIcon; $img = New-Object Windows.Media.Imaging.BitmapImage; $img.BeginInit(); $img.CacheOption = 'OnLoad'; $img.UriSource = New-Object Uri (Join-Path $DataDir 'logo.png'); $img.EndInit(); $w.Icon = $img } catch {}
    $grid = New-Object System.Windows.Controls.Grid; $grid.Margin = 3   # franja invisible para agarrar los bordes: WebView2 tapa el resto
    $w.Content = $grid
    $w.Add_StateChanged({ $grid.Margin = $(if ($script:WebWin.WindowState -eq 'Maximized') { 7 } else { 3 }) })
    $wv = New-Object Microsoft.Web.WebView2.Wpf.WebView2
    $props = New-Object Microsoft.Web.WebView2.Wpf.CoreWebView2CreationProperties
    $props.UserDataFolder = Join-Path $env:LOCALAPPDATA 'MikiTweaks-web'
    $wv.CreationProperties = $props
    $wv.DefaultBackgroundColor = [System.Drawing.Color]::FromArgb(255, 10, 12, 13)
    [void]$grid.Children.Add($wv)
    $script:WebWin = $w; $script:WebView = $wv; $script:WebUiDir = $ui; $script:WebCur = 'resumen'

    Initialize-WebLive
    $script:WebLiveTimer = New-Object Windows.Threading.DispatcherTimer
    $script:WebLiveTimer.Interval = [TimeSpan]::FromMilliseconds(1500)
    $script:WebLiveTimer.Add_Tick({ try { Send-WebLive } catch {} })

    $wv.Add_CoreWebView2InitializationCompleted({
        param($s, $e)
        if (-not $e.IsSuccess) { [Windows.MessageBox]::Show("No se pudo iniciar WebView2:`n$($e.InitializationException.Message)", 'Miki Tweaks') | Out-Null; $script:WebWin.Close(); return }
        $core = $script:WebView.CoreWebView2; $script:WebCore = $core
        $core.SetVirtualHostNameToFolderMapping('app.miki-tweaks.example', $script:WebUiDir, [Microsoft.Web.WebView2.Core.CoreWebView2HostResourceAccessKind]::Deny)
        $st = $core.Settings
        $st.AreDefaultContextMenusEnabled = $false; $st.IsZoomControlEnabled = $false; $st.IsStatusBarEnabled = $false
        $st.AreBrowserAcceleratorKeysEnabled = $false; $st.AreDevToolsEnabled = ($env:MT_DEVTOOLS -eq '1'); $st.IsPasswordAutosaveEnabled = $false; $st.IsGeneralAutofillEnabled = $false
        # La página solo puede estar en su origen y no abre ventanas: todo lo de fuera lo abre PowerShell
        $core.Add_NavigationStarting({ param($s2, $n) if (-not $n.Uri.StartsWith($WebOrigin)) { $n.Cancel = $true } })
        $core.Add_NewWindowRequested({ param($s2, $n) $n.Handled = $true })
        $core.Add_WebMessageReceived({
            param($s2, $m)
            if (-not $m.Source.StartsWith($WebOrigin)) { return }
            try { Invoke-WebCmd ($m.WebMessageAsJson | ConvertFrom-Json) } catch { Write-CrashLog $_ 'web: comando' }
        })
        $core.Navigate($WebOrigin + 'index.html')
    })
    $w.Add_Loaded({ [void]$script:WebView.EnsureCoreWebView2Async() })
    $w.Add_Closing({ param($s, $e)
        # con una tarea a medias (Windows Update, limpieza...) se pregunta dentro de la propia ventana
        if ($script:AsyncJobs -and $script:AsyncJobs.Count -gt 0 -and -not $script:WebForceClose) { $e.Cancel = $true; Send-Web @{ type = 'askClose'; text = (Tr 'Hay una tarea en marcha (por ejemplo, Windows Update). Si cierras ahora se interrumpe. ¿Cerrar igualmente?') }; return }
        $script:WebLiveTimer.Stop(); $script:WebScanTimer.Stop(); if ($script:ScanPs) { try { $script:ScanPs.Stop(); $script:ScanPs.Dispose() } catch {} }; Stop-Monitor })
    $w.Dispatcher.Add_UnhandledException({ param($s, $e) Write-CrashLog $e.Exception 'interfaz web'; $e.Handled = $true; try { Show-AppToast 'Algo ha fallado, pero la app sigue funcionando. Hay un informe en el escritorio.' 'warn' } catch {} })
    if ($CapDir) { Start-WebCapture $CapDir }
    [void]$w.ShowDialog()
}

# ---------- Capturas automáticas (pruebas: herramientas/capturas-web.ps1) ----------
function Start-WebCapture([string]$CapDir) {
    [void](New-Item -ItemType Directory -Force $CapDir)
    $script:CapDir = $CapDir; $script:CapQ = New-Object System.Collections.Queue; $script:CapTask = $null; $script:CapStream = $null; $script:CapWait = $null
    foreach ($step in @($env:MT_CAP_STEPS -split ';' | Where-Object { $_ })) { $script:CapQ.Enqueue($step) }
    $script:CapTimer = New-Object Windows.Threading.DispatcherTimer
    $script:CapTimer.Interval = [TimeSpan]::FromMilliseconds(200)
    $script:CapTimer.Add_Tick({
        if ($script:CapTask) { if (-not $script:CapTask.IsCompleted) { return }; $script:CapStream.Dispose(); $script:CapTask = $null }
        if ($script:CapWait -and (Get-Date) -lt $script:CapWait) { return }
        if (-not $script:WebCore -or $script:CapQ.Count -eq 0) { if ($script:CapQ.Count -eq 0) { $script:CapTimer.Stop(); $script:WebWin.Close() }; return }
        $step = "$($script:CapQ.Dequeue())"; $k, $v = $step -split ':', 2
        switch ($k) {
            'wait' { $script:CapWait = (Get-Date).AddMilliseconds([int]$v) }
            'shot' { $script:CapStream = [IO.File]::Create((Join-Path $script:CapDir "$v.png")); $script:CapTask = $script:WebCore.CapturePreviewAsync([Microsoft.Web.WebView2.Core.CoreWebView2CapturePreviewImageFormat]::Png, $script:CapStream) }
            'facts' { $script:Sync = @{ Facts = (Import-Clixml $env:MT_CAP_FACTS); Error = $null; Steps = [Collections.ArrayList]::new() }; Complete-WebScan }
            'goto' { $script:WebCur = $v; Send-Web @{ type = 'goto'; key = $v } }
            'js' { [void]$script:WebCore.ExecuteScriptAsync($v) }
            'size' { $wh = $v -split 'x'; $script:WebWin.Width = [int]$wh[0]; $script:WebWin.Height = [int]$wh[1] }
        }
    })
    $script:WebWin.Add_ContentRendered({ $script:CapTimer.Start() })
}

# ======================= Interfaz empaquetada =======================
# ZIP en base64 de la carpeta ui. Lo escribe herramientas/empaquetar-ui.ps1 (publicar.ps1 lo llama); no editar a mano.
$WebUiPack = @'
UEsDBBQAAAAIAAAAIVCMQflFOBoAADBvAAAHAA
AAYXBwLmNzc9VdW2+jypZ+z69gOooU9xgOYOw4
WGrtvmrm4bzM0Uh7HjFgm20MNOA4aSs/Zh7nd5
w/NmtVFVA3Lunee6TR1k4HqHutWutbt8pvuzyr
zV0Qxlf22ylJX/yPZXhInvJNVYb+uUzv8Vv1t4
C+tS75bufOjF1enoL6/h15fDfbkAYucbI/1L5j
28ajbdN3VV3GdXjwV+6d4bjLO/o2SqoiDV78bZ
qHx9cbv8zz+npjGKa53fu39kf7s/1lY5pFkMWp
f+vYjues4Ll+9m+/rr5++foNHk5n/3b96fHx8S
s8RMnJv119evi4tuEpTbIYqn12F+6KPbr+rbta
2AtvQ7rJS/928eXL+hu2lGRH6NR2XGcNT5egzP
zbb98+Lb0HeNwGET6tPq0+wVMOJb3Pnxfrj7Sd
OKhiPzxvk9Dcxj+SuLy3nNXcmVuLuTOD8vFzkU
vf1w9ze245WODm9eb9dZs/m1XyI8n2/jYvo7g0
4c3mFJT7JPPtTRFEEX6zX28O9Smdb/Po5XpoV/
pusw3C477Mz1nkPwXlPS7hbJM/xeUuzS/+IYmi
OHu9IdU02zx/9494n8fGf/77u3kVZJVZxWWy24
R5CktE26ufYSaXeHtMoDLZ0xNs1wEHFWR1EqQJ
LEK0OUNNqJ3GYe1neRaz/U9+xL7jFc+wyz79mu
TZVRl0Xs6ETmFPZjDqc11DaX7cSXaAEdbQ3C4P
z5X5lFTJNo2v+bkm2+4Wz0aVp0lkdA2zbyYQax
XX/gJHY8HKxNeGEHHA/5KcirysYU6vNzfWJcmu
lySqD7jKT5dNt+RPh02RVwnOwy/jNKiTp3jTNL
Qvk2iDP8w6PsGbOjbL/FL5yxWMy9mVxhIGqG6P
VRVwAtpmgy1M4VzHGzqC5cqGSmwE9IGRShlEyR
laF+kA3wapucd/46y+D5MyTOM5WV/zlDzfJ5lR
lfvtvF0iw1nczesSCKAISqgy4x+M1fJuBnNOsh
q6jJ/gVUW3mBRCXuCT33C69yYMZo4/Zps03tW+
695t6rzwPRgjKUWniN8M67Fi24QHCTrNC/kdrE
2U15VmbZIMN9PmJm4mp2AfK9OHmQb37nI5b/63
7AeYcfEsTBKeZ3xbhHJdJCf8oZ1+cypOQXXs6X
tlw24ZHvkZ1Gxip+c5rMqseXqZw9rM5sCCbGEP
XgkVfjjEAWz13HpK4svcqpPweFXp7wecmCh+9h
2g3b+9N7ZBWQZGdS7grOSl8f5vN7SVluB3afy8
gaO7z8wEKLXywxint9kHhb9AAmN8x6R7uOpIbp
vDmTz5jnTO8IDhiNN8n195cbCWRUEnBihzWELb
aVzj4sLMQ+Qrlu3Gp83lAEMj72JY70sZFKx9Y3
vleQXQ7yubn5EFT+IccUJsA+U147goX98IRldJ
ZG0C4zqdgZGdywpeMJLR9Cydf34k2lnzgzPgU3
YVJCh/rtojaVjeUjpJSjO+H+xghLCaMNCs9oO6
Lu+joA7M2p1t1CNHiMEmx5mMVRITYg/+AadJh6
thFP91b2IbUiUL2P1Qq0DS8t7zu4GUS0UnI1x4
5okRjqPQnJVmGs7CSNx0Oq6LDWmFlsLSVu2ig+
yfzQkHl98iUyuD/RXpy3cYhYF03PnskECBEvud
dF6ddTNLuggLDUkKtG4V4VV7uAASqMtLzz134I
fkCHAygYe1+GWJ8s9RJBfgN3g3ZZYPUK530EbC
hPWq27LVmJjkuId1CcWlFtfrEhoMitBePK4bCs
LoGvHCiIoIeR8EnAC/hbE4U4l1cNTVtWxYzrKi
0pz8yg+QHjoeX906K+eT80U5q0ZXyXrWVPvsuZ
+cz6za7W63o91UT/sGF3HHg/wOtJsfEQ6XuPWf
seJml6QpXQn61WR1LZcKKoBvdVChgCLyTQBkEo
6CkZxPWeV7DzbFUgobPcGxZwOCY04aRH7CrzlO
Ir22RLkiwhl+EJknUAD+AL2ipIjVp723BEVn3S
MDL6XUg9v00I44ONc5lNwm+zcJyzWKG4Jl2Tyt
R1cWnqZlL5bxCWUlMLqrTIGy5OUac6xVwz2RxR
OxeQqe2Z4tcN2h1ROwyMFmFx0TJpJirXSzhGb2
wSlOYfev6qrjwfbxBzn4a9JrU5zKE4UndRvgzr
QsptmQB6Qdb5hhEqEDmDwMsiKshQ1yx9AMLpI4
W83+eIBuSB3oLwGFw8zOJ0BqoV8H23MalPhcCV
tBl56NyKhOQZpeu16RhBVWw8vBlSQHFygHSXOA
FK9DMo4tKT+WlRZNaXQa2jzw5kEkYTfy1mbqjj
0qaZlQXVQGDi8osbM6LirDkumpT2RKFLDkKAR5
mWFPgbubIAPUT5cBRCEn5BFvGVD1wI+sFVLrjn
GuJwspcjQoX+y63cI4joZTGUm2SzKYJt8fKE5Z
LB/UV0MqAKNSuzvyc8M+X29+O8YvuxJOYWWQXq
8w0GuONF2/+NbilfJzyiYDI/nx/ZzEZRQQ1o67
3bJEl/BbDxUr789iuiJjlQUBITa/0daqsMzTFO
mekRuUyKO8n27IoOIsEk6UiTtnmgffXdKzCU1Y
1emKrxzuVbSA9avv4dOMflvjNwOWKk4NNJVluR
EG2xgQObRkwOTizEiDdiFx+SKQEmw6dM4HxcKz
eQuTahvh+VT7cpQxvZIRfYiSp6tW8XA0aDfZ6/
QWqWtcst1V4lPcuAnn0bM53zZsWMc0vG8aM94D
OHJmxroPN9INM9ouW4UfKWbLs1fH1fSrqKzI1D
k2aSJx1/FzbXbKz7kAhTwE5sCI0jg4wnQflI1z
XH7jFrL4dyx7qZEvrjiUZlK0R6uKQ152dKyw7X
R9x1dfUbEfVEdp+2QabGwGjGda9orAEKz5oU9r
lZVCx0ZjU8d8zgWyN56tQo1LUEaVwJJALaxzTs
0kPKuZczGEVtQlFUAQ+c6BoEe7W8vCiE9sJeuX
FEmrBMGsQgmrOm/hAFVXWYpO4H3EfkGFP23ECK
4j5gce6thGC3gYFyXcqwc49WsfTNtwqzlrpn2x
UcwtODNV7vIzYOpG70Jp7QDCBHRmXsFk5SyERZ
tgN1DsBFa6Q78Et2lEuDTdNLhs6i46jHJQdo5o
69I+cPYB0jyoTGWtqJqtDsq5DEhvfasNoDoXSN
JrN07uq7E9exxOsg1XRS8UbOvU4X47P1l55H0G
4jCjcUBJPAnNTeKyNOueZOT8DuI9vQVQEaINxE
KFA6UDwmw2d0+auysiSE9UemzSgmEFncmVDfNN
Fjtog5nRsCUNw/z9Hk4bK+hvY/gYt9a8d+80Jj
zVak6Ue2kbmZeFY9EA5tP43p71jLx34O2o5KYc
WurD+2FrNjYEKxhsU1A6tdrJrO/4RPEuOKc1IF
6ujXY8vKUBuznkoDv07LXqcRHovE8NHbAFIT8j
ZL9Esvc4sh+wAEmcd86bhNyqmURjy+FKc2sjWI
Zc58F5bOu1y8zXiZJTy3n592zlhZWWZyyqBAXo
SGFSBCnBtKcgyTqVgBhI1loriQzmsWI/mEesYv
SVMevD+bTVU5FiNiDy4+BeJbEwrP27Ol/GGtCY
vA19wLCBsysiuz06BgtYGM+oF1SSlPnlOuB3bO
xl6HEkrkeymoMMstGAV5M14FFXh6QiP+hUZA7H
QaHrrsxPrWZp62Di7/cuYXsA+ZpyzkYFf7BA05
gis0Zo7P74a+sG7lHMJc72e8sl8R2USHBDsYse
3rmSeSeOe5B5/k65J5QzLNDI3mShWnS2olvv43
K9/KrBeYuKHwbtRHG5kf63QudLQV9zltaSw0dv
k3xd71u94POo4MNByPYwLagSh8HjnuY0GdbTUC
O41xPBrl7jpF0YiUZn+CWQwG0Utq5drSWDCeSU
Edah5xYNo6DconEvCTWlPVeZIuqPokqt0VEd4I
rcBPkWZDgxH4ZI7cBaehGG87C+E4dPqaWxGyAO
PuVRXKl+43WL6Qh/BIa81sJI0Wj9ytprXEYNpn
BV/PjnYopGsR3FFAOAS8MLPFnn8yppir3qHF9I
1ugI8heABec3bOta6EDS2I+p4ZhfWu1ayuwaYd
dPeWznTM4w1niCsYVjDIexGCZVqDelwzJ6t8iN
dZgk1J3WCaZKb3ey9OYngKwaw6Iu1FCnmo3hy6
i5g6BFCQ/xVlOH8tooCfZTZum6/CRtfpKLqZNk
3U03vouWL43IPzZtWhgrqLOf43tcMlIoyXa5WO
j24dvH1Ve7GVkfO+32RZRdrGFV6rmk7GS5t9AS
ICD24I9zVcfUK1tPI0dBavRhzJWMMZFH/YVgU+
+Pqf9/gsJawoRzeGMVcRaNgMQaMeJpEKWRM4nl
klPB05Oj0BPOTDjPdp91nTVnbYM/ckWhZN+jap
x6JQLl6ddrx33iFfq+EEx7J2jTagkduGhaJ94O
1cUJW5DDHrARaDqFg8FauRxe+mZ7+/Hx0/LTo2
B2VtzIMHfRwMkJvQGbLuu9DvbiYktLTRi3YvPH
mlVdj7lCVAKg+i3hAz5x2xHJR88Ms6Cztq1AMc
wCf2s+lk/CR8pXoe5eE4jjqgE/PShA0PfRYKow
EonTdK7XnoCchUo4ezm4rp/JICNuGDKdl8sF/G
qsT1ofMTErjGkMBMsII6/IYK2eoGzcC/zYTEav
jNti7KwQw40r0VqWWn+xt5StdFAwKarWJETw61
QBjzUNPKEKhHckM22H024/f/uy/vJJCFCzpSPn
LbnGdVLjp4POjvJpE2zPpMti7NhJ7ALqAeupX9
7q7GqNcFQQd74uEmnetCrF3Db2Sx61iECD67WL
T+TdmiI8JgwHwUeRxBR4YKAzW0oyRS0kGAv20L
rJeyH7K+3WIHJ1WiAJD0qppRjURFeJD9QlaTRK
lzslwEEvZNvBtvD2oev5YTot9rG1Suqkl02gXb
b83gS0dszeVnZAIyw0cfQ0rqeLo3+0o3jPR5aS
cHljfUf/fXTv5NB5HM8HnicIppUOKZ6+GwuvCS
Rq42gmRUFgF1RbaoMQiKvdoF+GT8wSXYyc5fP0
XfRgc/yVZFO8tlsRhLXK6FYCHRKy5OhLR348fW
rdtaQ30YixkLrpE7nEDLFCM8Si3wzRyl+O+kQ1
m84XYOKI2QOlFCvaa4tga1dMzT3ip68RYAtVgB
FnR1AERhQbQZEmYUAyL6z8aSB7pdkkT3DJkZSV
1Xw9f5xba2b2icq8MHdJCksHLPZc3jtE7I5FFH
eG9N4MHnnpSUhx/oSHvTOvS7VZAGv+tM2fr3ya
Uic/HjFvSh/kgdb7qZ5EMhCD9SQZ+fFrErZx2c
Q/zfuqxxZHlEHM0lkVbe6XxzXoeXp+SqlYDkgQ
fUogwExZj+pYUEViXGQOJCVJcqyikoJdyrzGzK
vFCpkkYRR0VbhgbWUiLFi7EwE9kdpu8xgF1QGz
il7gXPPvWFIdvOwmFJXBRVG/u7gdNjxqPsExCo
NhIJ+bLzaHM1Z7tV8bGjQkV50mlEp0g+it0hg5
JfnmtL7bznpMu/8wGmPEoTV9QHT+lOZ7IR6jOU
6NIuCqzlE+NfLd5wAU/ygJjL/nWf5u/jnPgCKD
an6CRyJwZdOcqH6KQ1pvRsEXHwnDLHtkEgSKS7
YYT2uLgbWrM43lnU/k6SLYMB+uiCelAnLnrOGw
S3sTpklhFgGQNalxj4LSvgPAZuvzG0fYxysdkG
TAG014c+RobWIK10Txk+i5Og8qXWpoySuHFEKv
OKG/sjWu/jHngsDcVKOy04aRdwh6Mkju5ILn0U
E/m8BRIqBk5q1Az6Rhkp6I/LPn+J+1numFCNU6
JT/xiDjhzfi6HW/WG0WfxAFaSdiU+ZVw7uNM1P
dIn2PWZFpqyJy8C6KY85x3R3AHYH7dw44NjtPu
oivvU8eg7t9OMbKU+27/gIBx6a80Y6cnScdm/o
lXEltNAqWJkqoPiiYB0102DCEvkm7C0lbbNDcx
LbUrQRI/GyPzK0ueawwAr5jwJsT7qBldZACc8s
eBXI/qdFjitV2Ooox3cVmZZRydwzgyTzmzIOHj
7Pp+/r411L5vjCftfpjRuaQbY9nOqeoyz7stw1
NEy8CangFNO1ypjtR7W2Lx+OQKBdjY+7/Duldz
4yM17c+Nf0uqOgftJp0b/xHvExStc+NzEB7++T
9QKqzPcJZ/ABnAalUzAmOL8i2eABq4auu947/i
BJhk4y9K2MZ6JDhB8au09ahnpdee8TOWao7/rT
xqV8HOqlo1CktIYbgfYqJChnUUzahHmulBmIrG
hkq+BWGoieoowjrV+8J1mdBivhZSV7J7MRsTGZ
c60UZQN7OHbgwaeTZvHvJWz+TOeqNnajPMMGlI
ZxmpfshR0lof25CCz1kxVm0sv2DSpvtUNpwfJ5
VeZSP+xOjgJavfY8a0xQUQvAfMkCnRBW3t5/Ni
ZY/AUrJRQuNAdNrsIWI2xu9bKf8QnrlPurqkBG
l81NdMCFnAVZKzmW5JeDhKAFOfYyiYUymYDY8t
PYoBoY6qCv65wRsDVhNNUP5SicpfSsGhRKMPey
PB4ZNk2Ru8K8STcryFKI6hmks5O1w3kvGdl4L3
5X2nvqsq3ovb/vM5o4umQdka5r6JKsazw99KAK
KttkkJJ6azbrQ9m25wRbRmXVRzNWax6qKPlCKf
GLdxOWuDO2g2WUi7gYZJxUzIKQr4H+6gsHd65L
8QkX/XTLNCzKGuRqZbzpKsD8keV7p32+4pxQKS
jYf92ISVSvBAwAdEvqkAAVRptHn9lTo+LzwB0h
K2uLnA3pjbMg6OPvlp4gvhgieUhYL6z3LEEBNO
QYllXMRBfY9A0dwl9RxELUz/nqgIc4CQs1nnvW
OCnqJw5ug6hW9KAXd49j01Z2ccaPYH59MgsXAw
FJ+UoBQ2kX2uZPY5kWEvVedIaFgnyYsgYzdCFO
Y2ri9xnAnYbwsrgOvMHX1ocDtmf/uTo0K5FZZD
PtfLu3aS1EHD53pZ2huH1qrlr4vK10ofIVcMOi
uGucCIjtCu4zm94kUHrfjLYhmaTMWUq6bJNLnq
uQKDjlq0r+JJ0lK/G3zJGd8n2kHKQYiJG7h9Hk
zAYyb7Q/38tnsaHlfKDLWZtFJSL3HsahUOHAEw
7EyxYMCnARunhEU1GpaUoNe0Z0jJe+Q+hzpJU+
P9vPml3Soxl5+/6I4V5XJ0JQ+L0ZQQbEtO916T
Ct7l/uzg8BgL3wiTXQlCytiX//zvXRLir6Bqod
wyQHAlNb2jzCqSNqCRx34S1pM1OSXF6aeBHor2
RzlkFbcJeEwNw06Z/uf2UQFOQKOKT0TIR/X+JN
SWsE29Gj+tXVK0t2WdjjatXSypNksBkXVIZQW8
J3GfyXWP+M1J1T5rRvOx16TRFNDbNaofynU7Y1
yCGKq1hnnOOOB4nLOChXDQg5pkhWDQYOB4rQZ0
Od2rCcrjrf3VcR1vYkKhpKA0F2Uq4WxyXreM9+
iE6LWbOkhDVzms04l5aeQmjC66u0s+1psKSWRN
28EHWao7eqm+mirVKSBjjWttMOsp7Lptg6hXV6
m8mqLNyWmuXqNnDlMEZ5vQVlewpZBgcQurUgYf
Dq6/S0qAG0AsaaTJMqzqoK5+AdM7roTp+yIyBx
m3FtEr93+xXB27Yyl0/Bo7034mWqHpD8qnsjqA
LkuzfiniJmwIqWzqfT+BCjrVUGolNL+putUZnp
X7UFqGZfMMK0yDU0HCK+bOY/g9mZM8yfEbQloD
6aBBVG9pJdMdNpirs5eti4t2r5B7ay74NOjH/C
h/O7bfiP9sq5UM5DuaHLeqPfLG2sNMDkOHbVCf
dBoHhhxNQumPNK7J1dBGH7LC3R17GJzVIFSPV1
yVbA6mGdMWijx9wYFf5agODnhLF/ItAeSEAMTM
eLdjdzibaA9BpE2LNjWw4T9yOGjkQLV9WoEcyU
E2WQkf8QxvtCv0iW5TfhE6RpYGBV66zX7pcQus
WmvBpEg+6MyoD0PeIv0B5nwCJJejoQlMZSdsaP
2WKGYcROd5fGzaeJyeIMNrdbRFq4SJEW+rn9UH
yuXvzexf3dls3nyP9N+vssejHaMen7FvvfCMfe
9xCrCvQDNqukj7VYfsuobHIpS78UdxQ1wkorFn
olYT2eZyLn7u0pMRiy4hf23MY8NH1tyBZnKmP9
SEjkhjzaWInQ/2WDtfnG9tFZ6fLLjA5EXx9js7
aUrbIW0tLvTSQzXA275r8t+GPD2sSI8f6UhzSL
O3o4807TUp/tXwozmhzJ6DoYun6QAExcIklMEa
ngY0uPK/gi7o9WOjt41NwhK6PGN+mP1spCui5S
Tc0vwUKNHEp8sbTdhF+zJO06SoEn70egE+LL8F
evk/FuDQ/1gyc0OrK6aG4VX9ipo0bEIW7iX7OX
kGnSrQ8O2efTFAlluUEBgEWxOSBwu7ivOIDZAX
BmiNsBnETnUpynzXk2ykNZQrNwSkWZPcMiJEmg
mOugU7lZKQZxSHOYsMgnbjkgyDfGkfub+HIdeZ
4IzQGH7S9q4xfXOCNeaI+T1voJ5xXX+yBZ9yRD
ICTYiQFkSMkFM15Rrd1uTFLpOgt0zJuYesNe2t
uSzOlaZa28bki3KVZOLq+5tCVj3FWt4brlp9Nz
RXReIHjNCTTflT7+pl9Q12+TRLM1IicmT/S1uN
v0RsKIXDqvJCsXZ0d/eRr1Z9yQcuT6EZv1hSwy
BkIxd3xZ6sSrzBGvjFsR1XodshlZXoJ+tGb5Wz
XZHdCDfATbp/TMYty6XePAIro7ulHgOUP7Lviu
WqI+6JLs8HTAwj6zJjbeK1O20aL5OZHKx3ekJ3
2S4gNen2QcI9Y/km3GoG6Dwht7aRGZ+A/hJEwe
IQWrLDHJhkwqIIPBaXmgTaktZnrA3l3sg2wIHw
F4OGOXhtmANC1YEejGTojwIo+OXWXuEf9JLRy3
qjk8N6xNIFffOLQ0bBR2mTwWnxbhcAqmqItJY+
COkNjqhf/8sZQ44qh5oW5HA32U/ltOTzcyGtko
VQE3mKf3zjTeF1fLovrf2rN/q3hlsRwb7e3D79
I67PReOoxGWYS+9at6f8oSiv8gXo/wtQSwMEFA
AAAAgAAAAhUGT/Kj/oLQAALpEAAAYAAABhcHAu
anO9fdtu5MiV4Ht9RRSn3E26s1iS6tJtZam8dW
m7PCN115bk7jFkLcQkqUy2eGsyMiW1RsA8zesA
swvsy774ZQFjYWAXfhjA+2b9ib9kzyUiGEEyU3
LPzBrtEjMY1xMnzj0OvWWbilY2WSy96YMnT8RB
dp6Jo4s0Om/Fn/9VZKVMm7PoB3GRzkJxVCWRyO
G/2z/OszgSq2yVirQUH6qLtDlcpHkufOyA24d1
ux3sYqfQpL793TwrI1FEJfRxHRfJRIRheCPiqh
R11cqDtG2jeSqu7N7gpUxbGVGtIi3b6Lu0Fdfy
qk65efjgAbxqpVhAF2JPXGRlUl2E8aKpilR88o
lbEMIqVll6MVWN2rRMoFEl9l5xBz+nP6E1H78K
xC4O31Z5GubV3Pf+8k//4k1EFeheHkEXWYJ9JF
W8hFnKcJ7KL/MUH99c/Srxs8RUTnOo7ctoPhFx
3k7EQhZ5gG2vhaoA700/cZNGMlVdYatgKrIz4U
PTQKRhnEdt+1VUYBso4nfYo3i4J8plnmOlrCzT
5v3RwT5UwndT0aRy2ZQinYobM602htctTuQQsK
Gc+/DMfQBQPA9g0AZhk9Z5FKf+k+NPXr7yPj15
gqvANv618D7xduGfqKinAB3vJf3KJf14RT/m9O
NT71P88f2y4nef0ru/efqzqSduguP4BEClNi1K
ki9XsPD9rJUpLML30qapGmiV4qC4ezAwoBL0AD
sD5UU739ULSMOCtzAQnwlP/CcP/sAOZmVaVjAS
DIOo+dj8T8j0Ulat8C38S9LVMs0ByQGDZRMlyz
jObv9YijbDkqiuAXDy9nd4BmDI/Pb3sC1djw/y
VIp3v3p7BKC9NqA+0oDGN8ftifiHfxCtfvkLxI
6WcDsitDjybbj/9tr/bRL89gYB7xcTkVGd6Dg7
MQh2ePQR+jj2vmzjqEyjRhSZ+PAWIf23y3QO64
uroo5kNsvTFksPqqTCvx9gkKiB01nB2FjwDnAi
amSE8PZe1zkc+EbEUTHLKmqIu0ItP6ZZmcUZvI
0WVRN5kwdCeIfZfJmleHpFHbXc4mjZiu9oEvxL
pN8vs5r6eJdF8/L2j63MYvr9TUrDfliWchkxzJ
NUyKVayuvvli12HdG0Eu7w61pmRfZDNw8YAxYn
KlWO68SpfVPBjkIlRHoCkRpQfL+8/T2vMLLXfL
11A0cGwAb4psfS77btNwpqC9iqRuQV0LoGJ4fY
QUSsTRl9eBp/+e//LA5TtYTm9nfYWpU1KUxQZr
rwf/xX8TqW2arSv34TUYczQMH29g9q2AirqFm4
FURE+wAAXLYwZ8ZchlicVWWU8y7CZqQNDk7bSf
0cVrCMb+k0tggHnnmU88YXacLVZtF3avGlbCoY
KOd9Rg4Ca7n9QxvlBIYWMCDiveMxXajq+aTEey
TgD7SJ8vmyJA4AJxBQVGaJwrEvbaAKCcwJhoq6
IwkLBTi29DbOb3/XAqBpVamqA5iJCA9DAKVLVz
DzrE1v/08VAhvEpUStkAC7StTLNIFJIfgQerMG
XkM7RQParES6XiCyAZDrZpnOolDPEXGsolMH5E
DtzwFMBrpukpSQiXau0adRRGazu20/vP3DhGCQ
lUuu+jYq4zRXzbKEZqSO7tsPv8Y/v+Q/H18f0F
mClUR5ThBQW4qPb5Z4zEdwVHhfAU27/VOpdgxG
z8o4S1JixrD02e2f2u8BMLDUEyCmZ8sSZguvAG
5lmwPfOpRAZ2I/ENcACcPToElzdZjmaSyr5nWe
+95xEsnosTzxgvCsar6M4oVfMktEfvawDPF9m8
qwbeJAOD+B1JUhEu63KCmUcur+hNdHvtsemB7Q
yps+8Z9FTRMRjbn9g1wCtlpk/JEPGN7A7IYMqa
hAgAJQlpop4VJx1mk4W0oJ0HgIbHQLaXwawoaD
YABcu2oB1r5XRisRTQRXBJofL7LaCwLFn6empw
TwJgO5AXraAWC6jK+ILpFxaq4Oy4N2To2kieYe
rxr+f+c+QCN7J2a4qllYlTHQqXNkT0Gf+c4MgO
Ens1bmRcDHoQGADx68YCLaupJcgE9YklSy5RJ8
8pj3r4NzUa1SG848yCW0R1EIT+zfiyeC5J1vs0
QuxE/F9tbWBETKrsZvdI33aTZfSK6CoMYZha28
QikvPcNpXqLc8BNvar+SVQ1vrvQbnLR6A8v/0F
Q10O0r33v8uLiEmaoego0Vr7yJ7lBtUQ818Vwm
DkIqTo9ihZAka++CgAEyKRCUZlccn0wE4BY/wI
Hml3EkVbUFEN1dku2gdAkNvCZtESlgJvOmWtZf
n3FF+rEftZJ/tnHVQEOAaA27r3sgPNpFGfHGpg
Ltorr4BmRtFH7vIgAhCuUWzq1wh1cs3iIOANjn
8zz1vQqnuApR2t5DoRtRTeMBrEEJ4vDKW32EJe
WAUljhEZ01GGDY4yIjGvwQWsM2ccWPiBl31+aO
gcKdQ11nUbAioOH36GFAhqrk9o9FikzU2m4DU2
AO8BLOQ5LNMwliYlsE1km4AP6IqA4QTbIVUnCU
7QC1/LZAKR6qoyDveTbY4ipHuB2fYBFsgPBRak
W1aAvQVrwUPBY8f/YZD6Zbwgt3NCjAMx1bpTSQ
1e8593sO/T6FP9ileZfxuwzebeNffBmHwGAB2d
4usjzxsde2jhAJGPeUqJ8FgRoIpuC0QHqPYHEK
oRIU48LDetkugIxBCcx7gooo4DfRSkGElFdanf
XAeuaN9VudUTsqh1OOtBLIOtLuQJMsIZAiHkRy
EQLh9uEo0TOcMyCnJawCxuoxMKL9wD88b2oBH/
dMrb4MwjpKgNk20iCGtwXY1wLFTv3HXKYARJMb
omXy1JtY/eVpOQf6+WpPPA30qAAtfT79SqsevC
aDETCpz1rQRqaqGJC7zdKiBrESpOIMGWyOwugu
alAgNQL3Y4sCqlkgfdQViaeA4iBCw9+siVRPiC
DMP2GM7S1A6oTVXVX4UlSotgddpR2upNpjVaqB
i9rZQjZahbGm6iixZHTEgHSUVZkCbefaj/cIGX
t1ARAFVD01os5v/DjKY//R9WNqdgN8BSQ6//Hj
BaDm6VSsKiBM2El1dgaoQexp0KuZAYxulqEXSN
OGU6x+PkYg7KpfwUZQfMZLuFGQ4HXtqbd/zdK4
xWBtsMkgPcJP3NX5MhWzjMR2pUo1KBvLqIhAsE
YBi6RyEEXLqEOSHPXStIF/CRuyH0gXAdQAVb1N
sb6ZPJ5wni4I66AWI3P3M0OnEDBo92kV9sMJyw
APti0legu1ZyCCzCjg78/VnhNtZIRRFAD/UdYS
PDgjBBvYRTpXGuoYyZ4tgTJ8Fa18m1Cj4LdnuN
JENCSK7LnsB8eGX479BjGDKvdLoe5hqHi3sjZg
CbbXh3bendc5iKKz7jhLMvvo5scyPE+vTqCXOT
4ENtWJFB2MDAU+fYkEWbAEv7PnPboGrdqfh3k0
S/PgxnvVK3j5BOtD6TxEwgmwhx6WtSnACvDzlP
bi5lSNHhkJc67nNYXCgVAKMscvcRW+PXX+wbs9
f6zVTxiZwb6LUA4cQh7x7pst6PMgxQbyEjkp1e
izf3xFYorAHd0vPUQdgxRF1Jz3cQIX1u3BYQiC
GZHRDWLTIo1A3iNsiizpKSKb0DrpyQElgGRuCw
ORbXx013T6NzQO6whz3Oj5jXdyCtiblwZ1YaGB
1lvyMlAaXIQPeamObVXDcZF4bLenXamSuSNFIP
fxJ8jE9aVnVbogqb6rxVK+rnYDqAnEYmQgon43
rmyq8MTZgqamTaBTAxqyf4mQvDTYo62vD6Gira
WRYIN19AaiyHw8P1G18RXw725z6Xg9pA5VO+iQ
juTx1gnhNnQ6r3xGYWveqswomQ/dPnVvRpxnIg
CYBIV0ZOz5uW1Puiq074aswMbi3jjCbEOqGMhi
Mstzj+XmIkIdb0OlvlqKtG9CM74xOIO/EDBmBU
jKYZWou6glOn0AKUnzQS9f/v3Rx9d3VN8VXS3V
1JxK1KVLOFmIhN2vA1igr6V+tdo2bqo8PyKlcG
uEO4DUtCxKm6H1rMOkUn0N2h3b2qfdXttTsHB0
n88ab8lU7I8wAq6oERJ2HzQ+ekS9z4b0Xh/SCy
3gW9MyOsfTiTiL4IDRqDZF1JUVud1fSy5nOfRA
6g+yhCN/3LwLQkWgTnBUZkWE0HiXMqP3wuetIw
ZfgMqLwswiXID4cJRJVLDrPJO+J0gXWUotb8dp
lvtUX4u3T8TO2jkvtvssjjB7D3a+PfdecRHNcs
8z03yM4u3VbvgMZqkYHw9oZBGYTxB+VwEm4fwM
O9R//tqBno8PtHmU02DtqskqbO3RsYIrKCSgHj
DHBjzhJ3r1oam+OwFqmSOKvKmqPI1KM/af/1Xc
sZ1fuNtZs0PuUMsGaqAY1CNk1Ft23ZmSRdh8hh
OfVxq/eMsUZI581dvAQ4BCRt9FYIHL3o2o8V79
5Z/+xYCQZzJbv7KfwcrQMpa10SxPcVUPcRrTO2
xpHmxJfuUpktTfo5kqJeKvdwPUxzT+AD8C40Rs
B7DJs/K8d/r6Lg9UooW2UgExnGclUzZv+xkx2H
Ywc2BIC9j8ppU4/ttIkqKqrctDShFoNeSsquQ+
TKn199WSmhT4Titfa0j+oomK1FcAUhQGtWr/ME
T2XR5imfZzEqpYxbv4E59g5U/QwucFZhjNtTv1
vk1jQjr4y/wAFoEPqCWQDLaGPHjQwNtAHxT+Yb
dbJ2tOIe4kVtgGXnX3eVQ1N52oHT5RSjywGCcx
v/dwZP194oC22JfnBACyH+rDzC7tw5ANjMdZco
K9EdPQrXEQawxERuhKkVfXWFS5zGRnImSzRF5S
4bYOUW7nBaGcC5LqXkymw/ChmzAIgnvgW6VQDR
ezHhp4UrM00dYSQjW0tlkgcJSnhtBs0Kc+s5K2
oOvf+OlBgAfZgbm15TFj2UjqadCvvIrP08SXys
uhSQWM3NuUTUS0Tz+71jSHbThsCNtRDygGS/zC
3+Q6teby11BacS+6+ZEOpJIG19DOG+fs3yXz9y
RsjfXYDACu5XZjMBPbLtpTUIqFnu1yhvW1XdS0
d1Rxd4tsnVuaeeFf4GiwZ6Qpw5bxZkmtaD+6ln
0NW27QsMWIOg3UXbIeDesYUZDFGi7VSmM/XUMh
WsCIsSN1EQGff7i3N37QXNAuR3lcd/jv5Yknnr
cc5XlfIAGi8ZYDyFzzMVabdtc5JlpsjmYAu0jr
3BPm8NJxdfEZqxxEJXqHMpkW7S4NWUS1Gg66ng
yBB3T+pq+x9LSZm7EtW5odczmzpXzaLyyFpGca
z7GaZ7tl7timYTQG7Umz+bRjXXZ7njnraIIhvz
4bc7Rozaxu0KldR/nQv8Y7htuEw7uEVoazKD5f
1gOFjWFuweeAFTZWGKfiYERhU4dk2bgamTYxqJ
7f45k56PNdNhT1qoIgls6r5so/mLAGGLAhE999
QDHAfnHzoL8GNZK1CEt/ZGxe2PaPg6F4tGO0J7
XNg3ggzYkXYQnaRedaaF3XgotECsma6oKYFPzU
XKNcFqgJaYcQm3yNW2SHPSJA+qDJq5f0z0yLZ+
RvwXczYEQFnDLzAqg18Sgq7NrqMVee0TAoYAkY
mniZMfPKVH1NX5t1Epu/Fe48h+lm4qdiK9z6nK
LVUHcYngCgx62ixwcjWM/EeM1mePOo7g4dBX3p
HXBbFFWSfsjyvAXJHp/RmYQbj+Fg3lgDa1+KBC
vxKKp1iEUosLIx1PSk0XgRzkHuanviyb0WYYWT
dWKd4uoXLsLQGJrp6iENys3HvVlrkG5mTNoldD
OCN/Me3vxIjNmMM88snHm+GWfmIcafAkxGcKZj
4S7I5xeGIdxzL3QwX3euFxcGxJc2g+zBdXHRFz
gve84CgqBE2472L1yCSFyjmnYZrqIc9AjjaDAF
L9PCFKn9gBID4uEJsgyIC1Dbo/mPQkonkLFDS9
2jBgix8LXnCOuSKpHAFFYp2aAQPbIe6UpCgsoI
DiaGqNnE61TN58Yh+t2JLyYCj+uvEpv2z6pLd8
PoXKNxDdSY3H11puzB0MZlwVBuyQTkiIOWMyvK
a4bWC6w3Zr03sU3jNbandrlyJczGXAlWNe1MmI
07E8girDViB4032aAudWxKQfzckdAVLi6qRmq0
GOo0DA23G8NrCa5DP5AavfMAUUB7tc4DVFHPM5
Sy2CM668ueuMMod8IzzeSmExv7OzuzWM8mlVqN
1J+/nnxYsSze+VuhqiubkKT7sbrw5YTCCK5sJO
3RFHlhi6ASTp4JcSFHuaVRmxjYgOpxRAgc5K5c
e9fDJp2BcNurN4yb7RqwE15XBr14GE8rqJY12a
yoKa7rdS6rXRNre4ChtrtdyO2b6Dv8SYG34uZY
htAsiiWZrriUQOkIm6cvO+HHVrjLQhNPaVjaUC
3HeT26hn+B1GKYsuZjUGJbmPsyUtJ2nZMooGQw
Qia7YlE1qcezQ031YnFFmqtVA4q6vuCH7kppst
Cqo9n9tvjKNMZqykKNJmplIre6Usuw/h1Mt5XS
0zVUpKceau6JqMmix8TENMfSoMVGXP/VKW/RGh
5PKK74OtXTblsSpPDP1Cr8niJFaAy67YDMgwFu
/USYASnYx/sNb6GZb58R9D83Az82LKZz6HYa7D
XUt03baMubYhnxI4q6vVcMurIHQ8OODnJ4p0gB
MFWNkZLRnADj62PVjdwRRqNSP+QnIG2gcEkkFw
2csTHlWhE4hCTQxHJX92GI3VCYasZIap0qp3dv
xI6UNY4e7VazaBjZioZbgJgGzPaODQKorCH3Dx
VIbP7LbhbZ2Vs6SwQtfNgVNvE48JNdudK5fUTn
ASMNlcnJV31j1CGIR3isRLMi86Dn6Q7cODfV8s
hqOrgigc2HdySw10495y5YPadOuusT1Hx4fwLb
s8HI3KEY1Ytttdr44VUUJftatZ1LRwVQGGW4/Z
xAH87wBFl6x2xM1V0oTkayZYYLmDMAO3V6psS+
gRS7MGJFlrQD8xRbDTqDER5jt71hsXY14LY4Um
LiFoFwJrDVoHg8m8C/L/C86IApQyxilNBbtJXw
04+Spf+a6ySdrL1WrMZ5wF81ITSlkUB3qpgOyW
eGE2gnpofK1enLWlXgxl9Vkthkrd042tZphx5c
jwrQSjpmdRgOQBN5/W2E98Zqx+YaKJlYAQsBx7
P0TFrk4AEa66N2D2q78n5MxHu8qQUcCdDnYzqH
H001EW8BNW5/P8GjsYzy7IcIxZ3Uvb8G/VuX4f
jqJl7/zNCGCqQcEBolvqmIvl8CiW9RumlTUWcY
3heK/aqFtUrs1tykK+nu566H8dF0iiZ4BWJ1Ez
44DGkBrbAvy0E1pL6mHh0XE7sAnG9ZYyQXPcBK
fK6z23MNuGMRlvaOtrGK9c41Owd4YuZks/e1Yz
4UwniFVmWxiICOJVkCwlmep3OgM2WbzpdZEql2
dYihhsOjZ6FpWtTyyjE1wFn4UXedAtYMTSf/ny
4+wbCnQe9GikUNOz6Elj/DXP0xCvP0OZKY53zI
6rsoKAJ4Fp4zcizg5K4hM2vJqqEhFEnmdFfCkR
/tUe0avUcOCN3ADnO8vSTJS5UQ6+Mas2xOFRa5
Csi/zwzwimtHVfZ7dvdqDkRChQQRbVElWOAyWh
jlUvZpzr5xzQ8HJnWw8xziVqIwchCCAKDvOVMv
OjwOtZCHtkCCF9dA7Gl9r5g3WeKRCNm7PaDe9C
c2D7rQ5fnAUvk2ahKmDoAKiE6+AeC61aAdr7+P
dMCR8Y13RZ0woXiDGPhUUQq7qsv+rPAqJrhkzV
+vHiM5sIPJ9C++paTvrDkmG2fpA4U47gE3VrgJ
jRHxtFVCaZ73VELioT5p1DdUhzSpQTxWlEeN2A
vI0RcbO83R1bxq01HCbJb1ryWat6CQHGIUpXES
2Hw8z2w2Dr8sLg4FS9cYO7vUGtxpR5JmsuzbdD
TQ5pgbgMAGogiZ1bqXll1dX98MkA+Nrpt8XPf2
fcOMnCiihzjklIr7+gmMzBihLTgzMv3SzvUVB1
i9G/QMHdpKS9xTWnoH5C4LTN2wmH9f/Vax2567
vJYOHyS8QpyqM4r5OX2ZFhp0VKSr4Q8munRxpj
MP61fKHGywjlFVOcstO6pCQC4yhgbsZgz/7JaX
VjsLC3EYSjRx6loTzNTHZ93Knoni1JAafRxA1F
aPRtau5TpuVTPucnVXEtZzMsbzbjbaCO3Y6mlL
sBrRuwq2TO1Mh/WWLa0Hd8tqZEEpsBYXL85dv/
/AHg01jG+H6oeVawl13TrnA4d0fE7EsRoQRxNV
UfEqqzB31wYF7oo65835iGmXRoAjXNEJPl9roI
XXwPXMaeZFgeh6TRaLKlyxwYK6s2yzQ+vsec/J
00MIUjSU9tK4DNE2F8SyZ+avoYQhjhukD4KGOW
UEgRruRTy8vl/lvKBYm3rdKjJfbzXptTch8LFm
60C+vGCzcT4OySBgqDeRciLq+p1DrmMmE4Y96T
KDag5VpqtdQ6t+1F6VsWPbj8OoPacgAj+6iDLQ
cdpzLgy6u9/d5se48XG46rZZG8htvdOAQc7vgg
IZKD/DJkNZYHxRGOaaytdSNhn0AlhK5s26Sds2
TcjCFBPGrnVpxArvY+Zc6/Cee7lrtLh3OjSArF
hQPiexPic0/I3Y1U3vA0fQ2nqAbN0zQBWUz3kz
wRnsABxgGgQnPfAQVR2GrfcPWT10KIPd7WHnGK
l7Dy+RinRbsxmXnZfIBXVl46KAoUaD7JxwW8xv
MwbjiztAfNH+WBBj30zTHVD3cJ1FEzQVzukGLo
FvkV7iO23Jhv1Yg5Jk36ftlBs37I59CduLH7Mp
5pqWflCK2HiWAcqaRGv7j9zP7IfUGwahqxvbXv
uDojta+4W/jvrLxFX1iWkDWqXKxo+xZcw+Dz2D
4fhZWS9lD6UyNQl+N6FKqGRmHCcgGDX4ejUUFt
Hlvgp1hRfwC1+9wNvoYVuneR4vUtpbugnDIMlw
yxdROU+HcjgBWA1Fg1YllGO+kM7RwTk+jML4JW
Zcg0Vk4SxfNv6AXGWGYassXhrCwVBgt6O9Nxm1
+IIQRbTWdKtjLMqLfC9XdVqdYcyWMoosixnN1g
Z5L9TbXHbfMTfMob2Omg7+jYHg9wnjhuFghcDK
lCTLMk9nGligQaRLmcZrWRthvoDKhMhmMVDQXZ
kXLwi386rskPuuGwLcxfgFAY3lCxA17xP2jvU6
+XlBsS/3uFnAFTdeLHje3SxYhCButXz5BJ8667
6+l9WL8cFKeOxUdUdUvLhDUOzN/kJZv588EW+r
8ixrCnODTLkLKN8gEL/M3DQXPpoq42WU4B1zqK
F88EF3YFAKo5gZ2n91uMr0QgAZLbI29Sm/iGY8
j4Agr34VV+bKo/aDVasM0yNdRE3pTZ1qtunk05
ftai4w68mb6nLP2xJb4tkz+A/QoobjIpI972Bn
R2zvrLaf4sPT7dW29wQxYzV/9em0mwLdeIPOey
kjUjTwUYXD5Wzw2tMz20eL4khAqur8DW2axYui
JFEZTALVw+v2fPTSp65UrfrNq9LwdM48SGx3xb
RwtE9nVKdDPRr1iY0BuX6DviCLC3PpV5VTSHct
MWOMb/G+8fZMStCdoOjUaIddLXVHUlkDLYpcle
xkcFK2VHliE+MitH0M+BKO2N8efv1V2BKxyc6u
sJRTF/TKCydzVK9LGKTQ3bIfiQOHVZARMwhHwY
ZlsndKcWTUFaEKaphD4YTv+KImgLNTHq5+3oK+
P6tQsaw3jqOgC4Z+2E2tWxdlFFHOllV6+4cIMx
zBe/I5kUMCnlOZYYhBK4iMsWMLTz25NsgVoz3u
HMFG0+70XSdkG/iTY5EFtoQ1x65F96FBf8mgfW
edBzo8e92dY7onRtMFjCCo6IvSxr7sWpBlNZau
QnnsFJE8iwB2T0Evys6aqMV8T7e/O8tifJSgBO
LfspL45yxDcHLuNyTP6FZUnldxJYqqzECcRT/U
KluNpKoilKOwpo8p3f1OQU6v8hZzRrH7jFxbep
90z0hJQRwBlo5eKZoAxjb1nXdDm7xlnXRs/62M
MMuYI670WJWqMgW2xKwQ3RJHaVFjLpS3dGsABd
tTRLNI+mThVuzvBnA6K1Ven+2zBrOjaJ14LMDd
ujDSmwC5jVRwemcP7IXJtqEVIttFs6+06Z3i1w
cWzV5Ue2e3EnId7/e1rXYQb+yybvva2cGAZ+vb
bBgqZMk1Zm/mTVQvenvzLYz++QuA5nuM8nwGDy
U5sGrZmlt3xSUVKVndSJthGFK9AFO8hTs2y6kp
5xz3grZPf6W35PTRtf8tNMjEE+GXmEsmwIipX2
SXaeJvBzcTeP8eio2bEn+AXEt/X+BQK2hZXLqt
Tq3L2PY8GLjYtGs/CyOQDKgPqwu7Vc9txmCbDO
zWdvDvQNh4dP3tDfzz/sYTaFhJm1X6GvSbWH7E
jd/jdDivXmKyXHG5DW08cUnJXb6FFlfb+BRd4e
OOedQejNUcBZW6yq+odQ0Ll2RNBmjfGBnmdBRN
5vdAEyRMaQ9NpNb/+SXauEAeZodXlCtHnEdyeW
P7vQS07Lm0JCZVefVSNuQQoKxXiCIxm8flQtsG
Ebrwy3UwQSssxR5O7S2bVcmVniE+d9bqBoRQQx
qaoWFDareKbMyNmiaMGW1jg7YvZeKa7f3GEI7j
k+A4O+m7FHgBiWN11yYAujIawqHvZAKZ6HkkFK
Ce5kiOtCG+M7tg1sMR4XYbZVlHuA2fi6fh88Xn
B/T3m50FiLrh84OnXJ7Dn88Xz+DP4887uRew49
LYZWiCodSq++UmC41Tl3pZ6znjqpF+QPFQJg6S
ogVFupZrmVhOatxg923/qgUgnWuFT4ZXeuTsHm
cBYw46dmZzmfJ+9wv8ktGELehRQmcEdRdBP3ZN
BYRcVp6RV5OajUQwjN9RKDtfcDniYCtHHGzuZQ
VxJxjIG7HpvhhU4Ns7M+XAsbjozOKiNP5LWwnH
dfXjt7SjydVi+66XET22GTpfRq6h3EkAKTKP7G
z3jfO7X5QfyUzMwp1JDKdQVH1fS0+IKlgju1D2
O/ypwQYybNq773yxDk8L2b8aJB2Zh9OOrZDoYR
gvRqb/4//s7sLw69Z6/Uk5a+vper64swWK+NZm
pmhYG/Wed713vG08EvFCaVKHIcADUzAFKDj/uo
Z+UqvwHhhQ1ZaZtSc+0supkB3oQR/AhIKDvMhO
1ughARrDAlWgrJ9kg3kXSTKp5EYL8CnyrRQxqF
oCo98wYqzQcWUcgBbNsrSRkfVliECpCgdff/Ve
hQBa4S4aTEp5NtDSeu3Xs+9go0IcIwOtvmCb7v
VNZ1j36cI0ngYnXExZNJOhRdOKx8U54SHBPn3z
A2+UqC0t1KV1mNW7JrqgzGcLvvUBPatKC8tGuB
XA+3aRqSvZinnwiN+I9UnYjjuMR5Q7OdUpyb6x
lWQhvuntdoLeh28cU1ViqRbTOwZsrQEHPbfD7K
R9oGEiYpLTk4Gcvk0fO1g4YvrmyeT2ZFyuz9Km
h9beoWCPh/ungu4Gv9gCeXthrJZPxPOfDeT8Z1
u2oP/0ZxPx9It7CPhWIFiHDxpN1YklBR0tDHw4
jYKPL0i9tx/MLPHZFlb5bS+MeRCb0VcQL7WCOI
i6GDEXIDlQt7bHklvSVQbM/IN28BEPA+U76kXL
su0EX2FWqYFtsqbfVq131biRheTNWqWGeiW2At
VmJsvXlEIpcHMvcU1tvnuXYdb7ZE0ltjNR0GJS
Nakib2l5+6cHJoo3WnHKpR+Zn9FmniWtW/V4bC
VopLOzNaWIS1RZo34UV7ustUCC0yoprKClHPHa
+UY1oOUgDxOblHSOxhK9be5WlFN2kbTazqqE3C
7KkZKXMBhGco2OZRlVOUlon7mpTjeKKw0IB91N
vG+yrP6+Dv2wikeQM641wk/Qy73y47J1JGpcK/
vGqCWPcqT3MlFENQXTq1suSF6qsXTvlcoZW5EM
aiWYba80W7zDK7HRIZGZWLQ6Kz0S5D+dPtjoZi
hYGdvgaSjIBKVYzEaXwz0cDut8CZaNPQGOdl9g
oB5ThNW5/r6Rx06bYNpr65Jcqn8f9w2ovDtP88
/F52L72ePt550WC0P9290//267YojmR7rcujFn
faFvwHat9iPyVg9kS10VgWt97ATBzN8NCtZves
+HRIw0OoNx3pGqipxUEwk9/Jp4K2i63l9kmFVB
zMqMMO0Nx74iJ72cTtYplPBHrDqhDObAiThD4k
g6Fw73ushqmMJniH+qkZ3Tpd+KclnrBJuDRHhu
ijuAi6aDZjc3kk/eI8+9EJNX831Qb5g1OElH1e
ntO2Q75aO7S9Eqx63tkdjvx7Q/eMC7ZYYm0HRO
2E61pE+I1NrtiI+jwoMWHRSglSU79Y9hIXlWf4
CztYt2DITeFsLsJ7BbWwEAAGMrR6ps6fcnWCFZ
NmQX3xXPd7ZgnVELcg/UjpezLH48S38AncYPv/
h8sjUJt59OtgOPcyRAFeAxQF0SdHgEmGcsaxd8
19JdjjVhk4ydsx3BOQxfYIcq6wF9pgAnNay37V
TbHkz+6RfrJ7/9YrI9CdfPvYOu4xpnzJJHWZFW
S4k3W599sRUE99+LrXtsBO7X2F68+Pfaiwv8bp
+JJGn9YUpt+uQSXvbo7du92w1F7GiVtVU/LbCs
QLc9sg4lFdDRmIjzrHQSdKjM8VSFVX+H3VG5gD
6I42FjIv3VuTpNPNam4xTnadToveXqOAw9QDVr
45nGyDUkFzSoF1tbo9m4yHs74j4kYAD9erPMct
nFXXXEKoPOHWjgF8Io28PxkU8fwsKvDIVxveRP
7ADy4Itf6hfzeonOPSt4tCuDBn/+32/51vA//j
fdFD+nRU2bqPh1myZ0wf6JStcCZUeVjHIq/OUb
3cZ8e4saLn6g1+9/oNcY+Eljqromeyp+WA2/Hq
C6pueTk45v0Yce93jBpAbW6hZCpwHWlHhUGOWv
xuyhSvtTQUaW+mcY4vdKPf2+U00fml1AtlB8P/
isJMyRvy5pbxdbjmz3vnK8w9i4SdDPUG3iaLaJ
kIX7NRvmLvTBTDwElPf5OAxDqIefzsoTkLQJPN
T7iMO1dSaNPRxn4if0oJTsk67GGJrihy1WaZkl
kbhS+erGP9TDMv+3aY6pL/0LI5BecMkvOR2VM5
0LlZUKN3I+2Mh5Z6N2d6zrFIgxELihPHgR1vym
k/h6cR6qgwOd1wevyNDumMRAFyYVmFWXM4Jhf2
j7Vp/X+DaTC586wPQy+FcZIp1B3Jl3nQ2m3uUQ
64S+Q8z9d4dkY/IDqjYdcDY3owvFExHtCk7sQF
30CHZLXyWTKVkF6rSBjofamr6RjOOYi8vjY+kr
yfhZNCx7E9EXpYYTVXecvRlVIOJNhV8x8V7foK
QKg0vPh1jBjUc6A7kTjXcPoe8VvXdE8+4eJ3kA
6KsGNMyhTGsVsNPiY/eGySG/kvjMAn3XSreZui
2c+uZjYmZStPqRGQ4ikmhF+qhQ/3/HX+zq60Tn
UJw2HVRxcoNqp4+uebY3QPLxmaZ4c2r3/4a+Fe
gmmfK3yfiooPNEry1QH5KzWv/nHl24K3a0CL8f
RI52i3g3stDEnewoMBDFBgjWNz4RnR40LTv7nd
3YuVfCtb7GuyW62nsQAUZ6W0Bxn3B9ZLJFzT4i
Knxck1QT1PUuUsR1WPWiKFqsqE0CXRtQ556Sm1
NeVG7ggKp21xex9DVc62IC3ZBbd93sJd5gLcJi
mcts3NAw6kp/Ee7kO+FTgf9/Fn7+2DU3kEu175
c1V9pmUTJP+9faqHB4SdJx3Va267afuzC+68qQ
uuTG20Trxa+99Qw8VO7Zna5NiLj1xViAUryBKt
ZIB/T9h8Fn4xyP/cd+mIrllkNrSjG8x0LFY61H
8qMCuhFfNI7DYQtz15FzmLSKM9qXTy3D/5i0oP
sms29IoQNW2PaaOVoJWaA2pj1hzX7tBOliqe6+
75sYuT4abLoEqtxi95rb66WszBpbN7AGFVI+nW
5X5lazYcagT++KJsQUc/g3mYh4V4DKer5L9+ZY
MqAHVD0xQxRwb3yIQC9F7XUr3O7w8JmVb5G/9h
KVhwu+/bFlsWMsBwlljsdD82Ob5cVRZ5ekuvGQ
VJKn6iyvgDIXYR1LJR9A7TF+RFU65tMTCGmewK
jU9auLBUqPlLxPy9maPr5ULG2cyOLlm5FWHR5m
5Llx6oBI/lhsn/QpAVp2TexFL9TCCZ70rEAUh0
3SNPFL6Tcve99BsVY8ZitV7RBa6Cl3zz7Oi65e
V5eUDoNmpAOlTcGa1WwcmZK+DD4ePZ76p0jLNv
qOg2etjD1jqklV4meZjZWc/Vzoh9d+iD//L/ZE
gBb65/+rP9g4wTwv5e2firSpkB99R4l+6OvPYh
Fhbpp6mWNiN7LuCv8KY62B9MKUGqwUKIA55tie
NElmU0wQHPStrcrSyZIju204REB/s0Lo7I6Fet
136phQF4yLQNe9NG3ZTS85Sa523PIX+gr8y3Jp
zLiQxlOV54t+48NUzZrFFUqRreZrStT09Xdt6P
ix15S0J/OJwKl96vUHbINpz8+KbeaVzxlGCWj6
EwUFx/T/XGUf3UWLsvtFOfpQCr/rDNOk6uI9aL
rQUzGS9j/ADKQpmo98fhmt5ym5LElQv8hkvMCD
gYEVhhpgnLm3qPLI21Ws/N2v3h6xNJrFkmM1ps
Mvh2vGv/ayIyDnnLrBBzpP9VCNRGJnxzYWYRTH
8Cr4MZcoTWPdo6vrF6FSamHbKEsLMGzcKvjjxF
c+1Khu7bjqo5N3Zg3g7NQCIam1u31+MR2piGcc
ananfaSSwkGzJx16armstT+yEzh4rVB6iJp6ha
MukGsrQKC7QtFTLGp956S2aULd29VjfmF9oKq4
5xepptat4bWTCOeVufrCsXa2BlPocILZvbQidI
hxpMJ9v0LVBQU56YeUU3kdfqAzGHZd+YRHthxz
SO1am7SBHgfGEwSnC/70NpevF4X6/on6LJhbqP
J1oRGyu10k9jZVnAgirehdeIeIi3E2aF1Wly2D
7lNqX9AVbskZxJ78l98ePwGgt9LnMg71BXDzT+
Ddv9VqFv44poyoLT6eCHbF4RqnrsOrS6qFa94f
OPbM1ZvrdUm2xj8V2C81HrEuiHhwVunThbvWLb
KxU09S7G7PvDNSMWrP3+ZVixQC7z0WnC08lIu0
9KtzK8/Aee8LijG1muBHu+N0l+y7nIFkbBRFCc
2ExmjkKPkbdoURpLtOHOD48qGSRjQly/Ld8YLZ
O+XWDjCKvO8yR+APOiS72a5CeKZC14oehSp3nb
J3bKJ4Yx/HJCnQfD6zFyIyNhVmOjCZH8Wy+N7/
oFMSQ3d11MQo2NFaqwnGJn42gA81JQDR00YI8Y
YlvGHdxya4DcZYDfbLsgtbp6bX09BWfc8O1x1C
drHtKm8cnxq6x4geuTFqm60QvuSkGoXvvJIVVC
Bpji9DDqqkqyh/TLbo3U2xZqG0s0h0Cu+10rNe
IjsvkSxu4z3RQSQNZzF2zzEoGsG0l3QOtz/u9i
xe6EhGfkfMdbEhhiTWCR4Cu9mo+5F24sEFucNG
JFJAIMw3MTHxXdb3W3HeaxuqDAy2KNvLwfCL54
SWaVhjluFSvkvPIpDFdQbqR7Z0vlGfebiRv675
ohGin8lNYGeGgCp1ShEhG7tVIWyjd6m7uhxdE9
jXmclQhos0oz8cj9BZ14sOxzEdMQYZtD2Ddsj0
o+SKec2ardO3c1EJ0F6+DbjPYcHyxAtOyOREl1
9KG5ugTwfYOcUg4e1blCraXRoBZY5DjKs5+ogr
BN3OV1MIAv5G8P8DUEsDBBQAAAAIAAAAIVD0AT
ZhFmABAPhfAQATAAAAZm9udHMvYXJjaGl2by53
b2ZmMgAjQNy/d09GMgABAAAAAV/4ABQAAAADTq
AAAV+EAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
Gpk3G+4wHIpwP0hWQVKSTQZgP1NUQVSCFCc8AI
UuL4E2EQgKgdFAgaE+C4ReADCJ8hIBNgIkA4k4
BCAFixwHjH0MB1vhMnOGliNyNIR3W/DUOaJK9g
QoFkSZz0OvREPGbv6GSGVQY4j2HhFQFk3XkhNG
Hl4lw5vO22bh9yKlkv3///+pSWUMTfBPSwEAVb
dt/5+QYG7kUI5ckGsLRMfII4cm2lJG3o8jzoLi
oWtmv+X08AOZwlqhW1TEXXCIlhKXw1IuaqJDiS
p+PhdduM4zKIfBHztlaPSDLEPR/Dao5pmcXITX
QhkIp3fyUMT8XBTfroUCas1Se7cfFs5q3ozyIz
wMxU18ktg0YLKG/tQoIYjsYtV3btnYjX9hf/4Q
4vI8RkFYxFHKXuwqrQjdVuqXxc4L0z7seUNH0P
4VLZlRYb7wc30iPxDW8bDuWJPuT7Gf+osFgxdU
cX3L7XA8bcTT7oJn8r6/4P4uf7iHbTRJInGIXu
wb7Ete9Jg/qhJEwjUxs9FZF04fXek+4MKtm/rL
aGnMlbt2rWZTCCoGw3Lc2dDGSA7O1cw6vUWLX0
qsgmnYX9OtBpyrqGLu9cy4MVJHVV7mbmuHSIs+
UEK040i8tpeNJ71TBm0pW/5xJBd0/R/UOUrNuW
4wq6KLfcOxoTwE2MZI7H+ERKSEsh606CUs9aGf
UA7xa+tnXm4Xyxaw1ALLkhILUhLt0mkUYhH2t/
p7ekZdeqWeZyVGNRZKCEjsG6Bt/h8hSBjTqXNl
IFPnC2PRHtaiXkXu/bg7KiRLQpFuQcE5F+3L3s
sU/v/d22/fJK/N9A9MqaFUhWOh6NbnDMagMB5Z
ayH+ef96+lr7nPvQ9/UAVOSMIcBMyIQQzCZjNN
H4o3/6n+r/z1qDG7UlWzIrdlJIm15G7paUS/wA
4OsAQIoHCycuOXbsyLZ488zi+X/GcPe9P8Gkey
mEtoRYyOanb4RMrZxO6oM//3gW/7dw2iaN2bBJ
2ik8WPrB3jkz7wPAAhxu/F6d38/I9sJca/kDYI
lUdILEeideQJBbuXXCH5g7rBb8Kvdp73f1QhvG
MIbvKstAMlEA+ER0jM8BhJPxFiBWgBSgCSyNQS
m7DRN4C13++gE3/f+z3k66XdNpJxWjHeZRIAmE
oBbFAoSAF66oPLPvqvvJZvX1ODBJUkHDzCwgub
t3bINlt5Q1/9Bwz3KXAD41FwgSInj+Ya3f2y/i
wEW9NGqas/NbRqJaJovbfLbys/V1QJzfuyBx5s
hR4tBBRodBYqdAoBWtZriZqqqLuhpwaEGr+dGt
/z7PZlZMqi2aTrtmy22/yhO7AgwMBCInokCA8f
9bS//YGXsArFKyDJvr66qSU7WHiMnw75b9Hxhm
Om233Xalprt+Xdpnpn/29cql1/Xt9TWpbEccBj
wQNAkRUQh4ht7N+vHoxAhJgIRQCl2gVK5A29t2
N+ztOzH9E5GZlVOVZ+a7TuHh+7U+73vdQz3wkZ
ZIhV1sNKGwqFPVHaLyu2tDCkiFFaFdGaTJBqbP
UE6rqoTGxOnu9CD3zBLyaw/hxYq9y4/Pve63SE
O0GeSQAybZEpcKGFZ4PVkoUwhYdj/ZrP/3VIOk
gd3ZS58AYv8kcuwkoCdpzEnm/BOg+dLODoi6u4
oP9gGCAf/h3dbfMI86/j+beVQqD9qClsiLqAHc
VtMTk5iSG4zsDSaMERsVgqQJBuplYFz0V15/RI
Z3Qzrtv7E1kqXREIotUxwHNlni/w+Aq/tVkec7
rpqriusAKIsc3A24aiFKkKB+tsqoXjDA/9f0le
6x0tpzR2kF5QvhMGKtfr/zUpH+pqAmp1WNaTpC
JjTpMgv0GAXgSgjP35el2fW/NphskpKySJlfNB
u/SJmXoEw2R+YKkCBnjbWHW9bP6u6szG4wK6tJ
ZmUBUnY2SGVXA9CvqhYnq5qYZTfpgdHSaklZjq
OMwxgZ/ysLmMlqQDHVDZLTbMzEYozseseR56xx
7mrPe96jjrrqtruH017tea9U0xZLPd5wSB0cQi
wqmMAdK39RaVRx4CpEPnUL8gg4KQYMnOlExcD/
w0EJ91ZkZ2e+IpUy3yFXqQtdlUu7sipXvUqVKk
qVctEZ+q9lSvWmdbVa51MIERqQo/A0/6yp1d+t
ccgrOaOYkYxUZtDQzAAbM/vQWr86b1bRuodK/C
HOF41YukzIJ4vNHqa+e6KD+SLeqVStFxqlUa0R
2Q9eEiGJfbFE0hIJPfL/+9Oyfdfy7H6vF7TM3g
3g6Wc0tmZC1KYiLJ/u+/J/et+S7S+Z5AFZSxoN
yfaARyF/6esLzRogdoBlLznsIHUEXTpA6rGoPZ
NwlZNuU2XbVGmKnK1CRVWmKXL2/3SWrb58xO2F
qHSKbp9jBbjnKlUqlufP+AvWT14gHbFD3g35FN
JII6N0hN4Q+gIEbXge/vCn9/1R51oKKYz5x/JA
sjhcA5QT5Xie517V3ND7arGELKBzCqzVqT21DK
IWKCBlKPz33Df9Y1f40yTWGcWoOGp/tZuulu0Y
jiYyABDB7DiIrFsgkrSMH/z95+8nrxI5xSZa59
7/gJakkXd9VjT8gBOecjT893+mZqWopMsoPMAO
d9VoAXtb+h+stIn3RFtKWIswJQgo8EQd1ter0n
oQq3qM7RERRDoOt/3H/ydz9TwQsEXxOBdZRIUQ
IAQkWSzbqNu4u1+aOn+QOV24/fS8TTvFHIIETT
DnClbfDfvv7zGzLZ2ZXy6lSBEREQklBPEH8W0L
5APLfW+SQqV4pMsHqqD0Qtfv+7l6SoJTy2F6Xw
rfhpkMdbuU3EqDGI8x9d9D+X0mHfHtmTRNp8Kd
iGMBjoxfH2Q//fckMLZaVre/9+lb7d8iKiAqVV
QUJIGEEFBb0dggcFY1+2Ela+STAEIJGNtiNKsh
aKBRfDhBM6gVA9qr2qA3H4IhIA8aeXR97RFPkA
8jAFABgAWBnM5wATiVAYLh1YC5yu2k7XUUa37j
az7mTR7nHq7iUs7icJYzM4zaHsFffMxmruE8jg
zTtocWJY9wGSexOIzZ7vfyI6+ykRu4OMzZ7nbw
CvdwCQtD53b7IdywnT7ksnDKNtybg9+lNQkhLy
e4s/D1qSZUY1bxNJ+qHEUsoJqZzOBTrHvTKLRr
HCP9SQAMW6SiKm/IUeJiyhCu38Xm08BQjR4JAf
yquPW0KTbkDY+NUHAkpZ/XxETA6EeoHGeLGoUi
OdaVVmLpKMb+PuacGo/mGWVxApTHWrYShUE5in
7lMQQf4VHF657waR1XIvXXpQSfenlYjwlE+r5Z
Jf+PvSkOKXRuzTQpHi6aOagPS9JnxbWz72J+yz
/9ZhgN2eO+epN7PyqxDd9dIif6Av12yH+GbC2L
okR+Qfz8Zwb978jPTIeLnGPfHDlOVHsgziCjUd
2P6Ak2P1g//CHJvNXn5eIrYHIBZgFiMIrsQt8d
+uNnj7nr7F/K2B/98mrhCtmU9jfOnZxy8q+wWc
E/ut/pVv/yrf+9Wp6+T/7l/xedDPw7AKAxm6Hz
h/OT59Za1LWi/fSV4wxROfefuf5zhlTzg89efv
gUb5P3nzu7OYxN5evnH1sbufQqW3z+z9ecPN1u
LT7/12vOnd7xrdjt82evchrWO7xw7hF2TbuH79
9bPMHetuhH3h/tIB0fPbI10j/71svX/1lub3L3
5Mq8sllIKwvawW8vvjhqXBY7uvzyGMshPWHi/+
D7+srLo4ErzeTxH2M7/1Ri8vQmS2869e9cff00
m4pl+tiWxMHP2eKdJ7cGDUtMZ8feLUbOrB9ffX
G/3yANe3W/1xTf/49ti+7/lU1mT24P611NwpP3
riru/TZ2F289lFtWXKrKu37Jrf488OMnd1jLn5
NJ/IFN+WuPH54ur9x6ZKjQLrx/itpPyZisyOKn
1Xj11K70uV+Ph2mYhDNY2T9/4kzI3yfT9ENXvl
9W7xfG2Qc3peZfDiX7g4/Pfj/WR/n1u0917zD9
4tSwZszlkycePNV7LJz68v47H/0WS30b7mPfFl
JQXvujyf+TfFzeePnSIFvZcumVSwPJV/94yaya
2N5NR/IBurL8V/xO7lRMZF//NP5o10zqo/N+ae
SMCYPeu+XIn7Wy2Bt8b+Sfpu3w4Buy8h/cyciZ
K6cZWSfrv3hh2CFXLvnzqwQWvaJ/eH7QWFuv/s
qiGc2s8cu/feJ5caRP/A88jjoL84XfUfAnbZLp
6761+veEFmaX/sUjQ4p2CRCcMwuEtmYJTTF2qI
1Ha/5zJ1pkejK9PeZ68FN+rPBvfS5WPPyzJ3/X
pHaVM5Q6yGMRnFUwt8vvHkT++3ZOSIkdy+AtiR
wsS44tPalGF4TH395aHv5Rbt4y9Hf/je3L7x0E
9tu29pV3DyL9fWv7fnerRn/q7zygKeAfertWnY
X4tyipd0Dmc4F0w0lSBlXxyHVXrpksr7Z4eBlU
Q6sr1V30itqw3dmP5Pmwd9fICfeKEYehMdmjIS
urnS5xlcxxZv5LNb+TSfdnpRscHjfrIdFU/+yY
MPWWYTei36u8HWsRFiMyKTTLBBdmGvxoVJmHlB
EWJs14WKrc9u5ps/QfAoBtfy6xrPsnsDtOPC3e
FqFAAO68XWjVA6eNtrZ61t6NEEkLhpzZTv9zHd
fRMTg4MOBzEVXJvAAK0vj2AguqCktwRujSJzip
FCh1EZfTIPcaIUIU5mOQqEUce9M9NG5P9YRjxz
ir76BngrEey4m/NHY8Wt0VN2pm6dd22qOJw4zI
39z9szdTb9/f1zH1lqHr+899O2r9ZiaBbGXela
kIjC2mb/mRPpeiW2mQt2s9C76Z3TU8/PfMdRYy
uGvXmq9OAtgmyIOulBypHqKIuKwESAxtBEeaiX
BoM0OVLasJmM3Kpo+2ekB0Bow9PdRc67KJGU+L
DfldIUkhHhAFs3FvZzx1tASbqd6hsTnByqwMAs
gu9CSelKpXYQN8iFU25PfBvsMYicjzt/84SCR4
JBUYEaHRNqbmJli4ttsId25f9ETCJkm8WA84Oh
iBxf5ZYMtmILYcrFEpK+PTI/VezW4OT5zrS+Py
wY+5fEjQuz/Mcma8YixiOJB7CHqNtBQj1pGcSG
3/UYQq3IbjV35TUS9rM1RNudjLQpVMXEkcihMN
njV78k3yr1pQxRO4m+CtzmphcFBg2PJRJdk1w8
WSWtR/9VxKVmyq699CCHyGl6fxGVTz4zQPlG0A
HHRVI4gaDLJ9PgiY2WUKKmD7yS7mK3Zs29BzUs
4oThUmW0XvqhfXM59UfUZ1SlBOySPjNtM6So7a
vuU6pVYN9ssp4sygvBAQF00bGbXUViVwq9Eg3O
IQklHdfb1iEnxOABFuoEfZRGV6gaf2eRtAxJh0
ZTm9k3BxbHQ00iLZlFUhNHrBJa8eechVcgA7Qv
VJ/UdhYVTEm38XtUFSHOUCJhGY8WouK+19A6AV
Pu0DaakzAFitoBeIt8E/eBuC3nLcE5nNYJQKOe
gQJgGcq87XVfVgza0UNaYu6JUXayro5kMhqD41
0zyIDr0EnWb4uwTYMrtzIUZEBB54zmJNT3+UgD
FiEUUQBPTr8NpD151wgJuFFMdrxiqXK14wN6iU
GT/1xuCOuBmA+v/sU7P+8Y15SJrYM1c6nkM3XF
sSzTuDp3LqD2gdIS82za/TyESSt206WDlNN4AH
1hAek7bfNQ3c8i8Q+qLXp0fUfdn09CYV2vumuY
lgO/c0OD0wJK5F9Nz0umrpzC17N88T03zqjZem
jUSenQ24yurNTU/v0VoEsA8a2YmD2IiVQt/N+p
0f+Za3/IUrD3A713IRJ3HQe3e6+TjQI4BFzpy3
0ZT/l6yBCtnYpXQMOPTmmAHWbldgeC26Ng1cOj
SuhYxhWGZfBvq1GLnLZU7xid/Y9KElk/9MKif5
k8RJiBwxT3QT2SFEUm/efoVn/QN7+xsIewk/Ep
YRmtaeWbtn7cjaCOzwXvxYaykpsRUb4hWZKbnT
J+UQ0gsplDwBHodav7NWUkR517qX2GJZSHG8Rl
GChFNod2qRwMAwvmI+ncqCs0w9USz51MZTloHv
EUwmwjB9SD3HwfuHjmFpmOdL2cE72Ab5wBiOXf
w5rHXfYBtiBv/BeZAMBDaE3b3r7XY/3ezzaI93
bzd2eWf0Y7225/Z4ORbcvbuzq4hgBEv3Q9D+1j
HY2nvtwjWcbeFWf1fyxmjHWm3LbfHN2vxpzsMN
VjVBQ5CuelnnqlDBcgDGyaJi1EtVW8XExsu/Rl
nLrRTFcDKAhgtSswaRBPBm/vnCziKFYx7i1rRS
8RTTOgCBCZcqVOyYB5+PzHVEl238HPX8zET0Tn
EAY2IqDOAZChA8i5LIA0tIyDUSYqg2qxhHnkA8
ppeLzxE3nFjHiFQnQDoz+uthwqCtkKJLtD9bUP
NxyIYTYTCXEjEo252cDolx5ASxBospMHjcSVgW
YVLXwaIndrACt1ywB+yOZgq8s27oaYB34lzUnY
M6g2insTjw4kI4P4nzZG2rayHvu9ff+kVu6ayF
O+4Gy1mr5gLI+fVGDBIGiaEMBzwUiDb/A/45Vv
My7dzUCjubuhdxAUPosqBtEeX8h8DeZtYupYi4
UU4zjrmDtSJmMBhss0KGSOX8pl8peTfGzFhJMw
N/JMYrsYDfiDpX+S51eWNR35ilSNCsa+ZCl3Xk
8ZCujzjDzunEwVjO9bgqOCGepWRxPoxGKUBHHz
TPEggINJfA2ou6cdKrc37MCxbOX5ubuwZ9wa+/
3aFvA9DtFl8IXxyxg2i7fs5Av8SGRJe41Y5IAM
F/ObVVUsctnZdUAaJyaDCElsNbEqqMizLsW6pU
68iSdATXnJVPlrYTkZ8ZC4g/i1Wz10J/zqkcql
F/WNvyBT48sx2m6xuR2BS15FArN3ILf/zFw5JT
s6gJyWX/SnmuilFLla5ToQUS7Zu5tQM6wZwTJC
e2PiNyCkjR7DDybOXaZnhZzQtRY1e7QWTzowjX
HxyiBBYYElR3wKjSgK0aW37fUNGWksgKY8vWS1
7ezTDsvt4e1zGXg7KC2xlLyzjjW1RSGbUnKDvB
ZQgnQqthkXiuG/c/vBkiDIaEU+aaZYuS34nT9K
bIQHZe2njgg9wKA6yIDJFlfaBSubELjw1w39MR
N6/EGAoUuUyMGg6sErSe0JqpCrVqYVSeYTfFDE
b7zCTZSMwlRlOUOCiPNfcA6M9zKwmAlbKWbmzG
fV9WoAMaQeBVvri7F1JvhvnhcUljODjMTcZCmS
GizHZxWgT+QA/ARz3EQ5M3P6zzvEUD0Di34ClX
HaJdtEmzyr+huXdAL+gtG3cBYMQ5HdBurdN8Na
jy0HYLyThIUYfD/D7jR4AWcQ38N6cDoL/GC6d+
GyZv66cx8aG+uzdaX+nV633o2a2ry9GNoDmaEs
p7ahDJF5XDG0QUEl6SE3c+0m5v2NZ54ATAoCFB
1hho5m0ghRdhPpwyXnd3/9RWVOt1gjESwP76vf
ZwB25g6SPtZcQKZ30c76ra3UvDrqefHK8rhotx
LSFkO1MLx5LlhsTewRj6dH/HuhPjON5vigRkd5
+9rRI6SlI3+qlr6qrL6IQXt/Aa3ZtNyz+zmU5G
9zdwXNHGL53fjPGw2pxWTgq3X8WWv/305xYXpT
VtF66KLbtHMAzpyad13LVE9/sfXOGyxeBBK2eF
Y3Hh3g3rYqnLPnMIVuMhCBZnyXfPpInbKHWqzg
ZyU+UluQUySKxgmPGkMWxymO2gj3SmQvv00n4Z
Zwa7/G049Mmkb5fa1WbX86PjHwZY/gNvl33iA+
587H+2OVUiwyn7z98jHNVYI6cDtsz8w/3yl4vl
cnMV/NNhy6i/jEy+lHEcos8wRa+L5P5G6ICpcd
ophp3fmbXutNsfH2zgBlZTxKspTtpdZU5ahZaY
yHNQnR/Abss8psfNyONOH4fxJUR7mGDyObodWy
LM/6LVbrWUryVf3tNtYEf5qgtt0No7SJhyrmBq
PxvPctqeaTw1qrazZWaEMQNztdmno+pBsnM7y+
/WIFWhSQ4ipz//BJzOJbtC0zsdqe1/8Q7O5EFJ
hmZJ9BEI3TyOdq4jlqLITY+ZZHKaAmbtyz9Cr4
ZK2Hi7sDGHpZTaKdBX8ZO/MH7w9VDGTWXnQ1wu
Bl5HUHkHyYAGA/H0WH0fK4nc7BNsnSU4lVNKde
9lwLGxvSzGzrlR2I4TjnPoesIpOTosomCfQ+wd
xU9Aijt6GkCCTNtL72STP1k3P/fHCl0yLPI71W
ZIt57Rw/w5fFz19LPrckJgbv4qVzsLWl83jbSi
ioln3Fm9ksrWyVbcqkfkxtIjW+bRkpyAziKutn
ktfdNJRN7GWREIkeQI/6Av8fbjjnDHUVfczp3F
IBeOAh/qmkvyunq9B2SzXxIx9mvB7mFv+f0/hl
+ROCq3YROfd5LvsG8Pw1Ie+g6tsuuC+3CV+0mT
vygtMbCNfLqbBRxfFmKgXQfrrrzN4+tA3Yb2HK
drO+KH+rLEBQ1xHsqv7firsr4M+jOxDC6H/V6H
6lBGi9THTfiuK73+OIhjyXCxLX138H7dSutVcs
SZ261st4YeM2jLS0Fp4VgX/ymPI+ln5Cy93wLv
ez5kl+ucjv3dRAhAYpUDdX5YJ5hUaPc9b9Fi+I
iXyle+FIfNErVGqDcmjsbpz4g1xQxxmrU4agGx
6x2Xl+eK6wrcdKt89IBPlXnkiXLehI9sMjYYi8
kEYCIghwwC5AYj0CSOiAHzJjI+KHcYHZDp4LLH
8ylJrkAq3ETAQhTCiTsZM44gIS5yMBIfCnCX8B
K6CqsGdH0dlYHJcjsMnbTMQ4Jz3CUjyUmTkoSt
Qoh8EwMyhFzLAlRI3BVc4APjDsvlAokggKlA6Z
y4q6SHTOPeBMj07lJIdBbU4xx3VXOBmCFAEQRI
bNCByAA3sINMHkrBeJPB3FWZbhKIeAdxVtwiKR
0U7NMjtgGyEoxzbTbQeew0hrJUFQOBkLgLAZqx
M7HrlemuiE0Eik9OCiROHfAMSgAjkK5gmlWpKB
WesQCXSQniDq0M6gz5gK6Iw3YkAnBhKyiNyDwZ
YQXRG5hYEOJkCFVeTscVwsMQJmPxusXjzaINfv
yxBZB3ESgIU7CEfV0hwuIQj4XlaWKlgFKNI834
0muafAXThwsVI5WoBtVgpFqjqTOo3khjjGus0Y
xrExhvMtQUDeimihk15l1NMx3djGWRmZqe11m+
wJiWZrV5WBosUGu00Nr9zzZYZFSLbb0lts5S67
DMmiy3tVa0tTkgZpWDEtY4JFplRZXCSUzssqS2
VDHcR46oNB5ijh7lNR57Qu/bPhJVSu1+LyId0d
UwDCm0aNJwCWFEmJLYmBxMSm08rnmMG3dinm/z
NTqPQdCL4gr9IVe0OitQvPgqAXCXWbHkVdVRt1
r1cY1aLRA6RwUXyQ8ht3Y6QvjMkLwff71KbLro
pIX1bIDaWReldZWcTlp9Y8AJISP734sCgOYw/s
/OkIHXb/bZlXR3dOTdu3pyt3Zz/l/cuqpltsQa
qmPlTDDVYBkUzUv4nqARjS0TuPUSIN/fUuWrN0
4Ldvm/ZxWdcdsd9zxNPZHYfdExcSujiCeBRJJI
JoUSSimjnAoqqaKaOsbQ7FLDaZQTFGw4cOHBR4
AQERKkyJCjQIkDahzRoMXN3R2euwP36ohsvx4M
zsL+oxM4O+tHCEDBwCEgoUHfG7uFT+IYRTwJJJ
JEMikfpu2LPlM4pXkRKPaSiJeCMsqpoJIqqr0m
gzqv3xmzd8YGzzX7t1DrjTk7iGz18IEt9EfUgS
17zr8rhw4ZMow0aAADlgpw4KmEMLTWDclpIsAA
CgYOAQlN9KjKpfs9ZvBlfP0yWkj1eUyF6SwgRo
ceA04444IRVzzk1T3Fb+yILdo2dsB27e4CkHr5
n15e+MUrvM4xhyIOAwQ6DCWJBIxQoDAkBnQHJE
Tbva666JZhhNSfP6ENjsYZjNs9In96+iUdxeNM
PoM7+ngbNY2La5lYdnkcobg0Mac36HH7UlPj6Z
YUAUsaoCzgSh4xJk5w5jaDYJYOVaTMyECcsqVA
p0c7Lzx8GbM7u3Hi3sqrAuzn5Mz7efgu5i+QI5
xJBJWp4Aw0dz9R4E8FSMc6NzjpLA4pVjLn4sHG
8Z214NRVWtEAOWIzAboSgsL0Z53ZAAUgneEADW
KKtZ2Tvhx2jR0BX79sh9fXjW+VzoQduH9iHZSf
JJGJJj5j6JzlVQyrAIqKasqcy7TlK2NgYYb2hd
wXYm/8I0twhmPNwpjSrw+sZB8jz7e78ObypILa
acPLf1MMZ4AnW3W5CouPHb4FY+kMoNH6Rvo8aG
tQ+Rq+h9z3oaZC6qfjjHSqYLpiQMBFCmxI6NBg
SPIhiouH74YTTdBMkE1UfapVad03VHrzMukY80
AyExNTNGHZgjMOcKyR2CFmkPblHCG1Iz2v3Ea8
8kbQgib+8Vhpd6YmI8AyF1qBOb1laDmYajZMsV
UrOpgBggPKq6GdiK6amE0hrF5JC/AirCIAxs7n
8yWwJukmvITk+35gK71RbRZkAtvFC1yZD/2bkf
PL9p6nLVFag6XUEF7bXJuVpxoQro+TIBElEzjt
0HFoEiJQl1AOANZHFYBPBYAp5k4WVKjmuOvJUX
qlEWLKPO0/QoiZZmkC4eUPu7Gcuza7Kg4W7WZs
u2aDXSmYyXDasWgg0b48NDhoUbkqUVjNIcrJUe
OB/QoO0HMcSOYYkDbKPBkBWVAex+wtREaw+T1X
RBlVHKKOYzTRRhd9DHGKc1xijGvcRNWMeCuOeV
yNAIAHIUIAHQCAz0Ft6hPO5tc1l2D4kU6Ou6Aw
AkYet7vr/AtxX/xMeVlZQuAy0rG7AOQ6pA4Cy4
WZ/XNMvXRuOMcfyAQU2ivIEAFgNPwvBXtIfuVR
g+iaz4fn6dHBlJaDiFYGZEIW5OTcPL+cXMzTAX
Jt6+NbJo4p+lqwKNhLUz7wvML1yR2h1c9pkBSG
nC2kjpdTfoYMNdXfpS95fvW/yl2S8oOWW/TSFV
+dKmvx9KGroGArTrE+gVNQ4N9xDdJaglQTlg6Z
lyqkrYQ/Q0ChVhSnGPEdhICgyMY2Vsvg2jjkTK
CquJSNwGLpvwpONRQKkA8rn6bIansByCNlKl4Z
yliVyNaaKCX8XMtqJLrnqjyROoxCDLVGqBQiAZ
EAiGpEHETTotvIqAESMAFGXjeCtXSIoBFKEAVh
TEBHdiIVUEdB0fKuz5pCkd0lK1A+Pgfqy4tElt
xbxcIja4tMBY3cJJEWFW004S/3KNMQoPWHOEQo
jyiq8PB6GmgBBQ8l3U6EBE+Wqo5sBojrcCrEhS
PsD+uSPoF9Dk/DTeT4CfQtcocCb5wAPXDOttaj
7qF/o+/X//9D+v9rqOA8L2r79wiKLcazzE3kMn
69OOl98P8P/aAskFDEK54L4NeXjxsYoSdjyWaI
ngFVv9VACikA9d8aPW9ntt/C9u6VXuY9DRLYDP
R1Z75aHtSr/H2G5RAwkv8+zXrBmSkL7AcIe4XC
rCgfc7zzTu8OTar6ztu/l6bMyFuKkTdLXGAmdc
Yv2z9SOsTF3bDe/QQd8FjcjjvKtWglV9e+3q7f
bErk+j/K1ZsNwG9VjL4kPHaSWgSmF/4CHD1Fvv
1c/ZHWY+5pv9hjHysbLXo5Yc7eE0KRvFpSY4/N
zdcnHdmljJpULKPhvhlfwn1GyPjb130W4Z69M8
F3rvLdz13WJOU5fah+/nvfLkk+4Cd/lf9yb2Dv
j5Nn/5V9ZfP9KDpMF/8Efac1sp8XBy/+veflH2
CprwzGpd8lPkP69qts0rnuVwfz8u/hn7Z7F/zq
72CfdwKzHXvo4s+y3mkm6Ouj+Pgf+w93l6KaiD
3/z+7d1UtRbnhe/OErnUEjlcQvL+GLGvk3x9TL
P7LvpqWoMKz8oQFP7f5AfU0YXv/Jmwrq2u+OwN
s/pX5n492IA0ff/9JAgRNRRDA+uV3wQ2sfitef
v9qJ721F7nHoq+WOrXaiokj82Eqf3XwzGh2pX3
nPWlUsGwbq62ahMyFKv7/yolomkKV/5z9tQliU
FVH+iHrGlPHIM278+buHzZ3ifBn77N1//lB86f
T8TqhKd/9A7f53UUHMuu/52RbRjmJj3n/vnzYz
rUgX+4rgu2oHiwTxvvypv6i+Xo7E0oA/rd2ai+
RxqvbpV2aTovznkH8bAf9m6Voki6vNT78R7lXn
N0NuKzw8Tj4TqeNFJ+h/xzt7kSAed8b8YfbZfC
SNS73Q/8yS+PwT8Clf4YMH5r/vn+xv5W2v/mW7
f+a7H4Bn/ibN+RlPdsD90vdX/+G8W2vO33kZuZ
4JrPbwjzcS9WV7lEft6uyW/7Vd7r7naXaYvuzd
35n4X3TpRJHv/87Mf3o+WKevbNW/6wz+U+on3/
+vMf984T/eXt7+6E8n3fXTw1I0+tN3Np78W7r0
05+fUt85cAN+9Rh9ZdbPd9/lmsRfPRL7/2/fvH
VY/ebt0/9z6of089+eyvz78ak8Qxg8DTN/5uKv
7R7dNfjorR9/8tJx+SY9A+Rm8uAvaX8jvzt4B1
7/Fj5DvSFij//l8ZtvggWCUewfyS+INYd+3vF/
JyYDRHjwuvdShMGn5mf8n7QPHult7T3+r/2v/Y
HA1f7nXxf2n9B3xz9h342TjLDzU8NL/vyHwtwX
Wxfwa7+xclJ/9+f5ew8uLI7dflmcPDju7L6rd5
vO+q4lcVsv8hPH0p/Ya+n5eHLXkXr46vUhsk9d
viB7TMj2z5w5J9mJ5w/8LFS6fTxjZ89Jto/+tP
id/y7qv8Xd/8TJf3QSSLeePHXluMOWuuQfLm9i
OdzvX/0fT945o7isXnr6n79e8j1cktg/PHWtt3
wOF088XTg57XxXWvi7R8vfN+UbB//srvzLgL/1
wPPjbx82PlQ/viglf4CN4t9Scdf8uy3s/v2R7t
/GyVuHy1Wga3X5veFT5EM06/4HwrvBBWW4/6/e
1aVXNfhbAXvo073Xph2Z3bTz1FMd8XMExHq5ag
n//shftdlc/0dKJZ78o3Mfe4UOn/qr/OyL4sZB
Fs8HdSPwp/3y+O+eAjfvs+DG/XZj08yPhvmf/m
sPfnXu00MO13p6OTuGX5L+3t0+HEDeKR4ALLFO
Dn9gNsCwWrjyqdpWC9o6QMrjSAhOYP9/5v7ybC
mAHZWN6wF4Pw4iyyB73ddAwRNVoua3Tg/IDRfp
ygl4cOobRT8h+BuoiK/DL9CcpEBRzYtWbfLnBf
QcwvIuu/+qbwgzcyXstPb9K0tweRVZodMAEqny
udWMPwLg6mYBh6UDt9BAm3XoAbqMBIcrRBmEr8
3BHrcwj2S/vRBfWEQ1aYLOLQMyUQIoEZcJgq7F
hi7/adsda73C28roOPjuHQcAQPz6jg9bfLSlTZ
33oIoN3nFIIn7xalht/DUjWeEQbF6CNKEgQp9k
1JEq1Vv1TkOhGEpH9euVNCtJjCRIimRIsTSQlt
d/brNO/ubNq7cIFPwVZQWATcNbsK35W9OPAGhD
aUdWlCiJO1Mk9f/BKwDIAgCgIB0Exvr/HzIR43
r15lcdAAD/l6EQvQYAgD/c/8GffGCiv/zg95Dz
WQ5/F4rgt4DHKMCPQQBYAZDvNQAAfMpyHT4U9c
YDL4mNPnXYO055o9eAJ85rc9IH/zrpgOLDGP9X
vtfhi6P+ADEwsXGJiElIqThQc6Sh48aDJxMv3v
z4CxAo2CVnXNbjRuqEiRFrlASp0qTLkCtfgUJF
StSoU2+MccabosFUjWa4EAy4qMszR3zsndfagw
VD4Rs2z5JuV9kjDQCd/hRIvW8GHc8qf2B50z4h
EVk4CAwNjkTHIsTDJ6AkI6fAoeVMz8DIyScuLH
yY+QribqxI4ayiRBgpWpwUiZIkyzGaTZZ4xSqU
KlOl3GeVJptgokmmqTWdq+qwIAcSkAvuuuem2+
64BQKAB4EQoeN0e+y42DVlV0wAZAQXIAzKp2at
8QgGIn5pBTCPgSNEAQBtU3UJYh8Gt8pNIT5+T2
4ZSIz/HiwLSSZTkFsutPF31OVD/zB0vdwKYYzf
bq3YaMGZaPPgNssKclZNVla0vx/h9uk9JZ1F/a
qxRQVTADkdQiwfAeU4N+oUNYcKRYUYbb4ts2Q6
gkwNIECSzaisS1g1BGgFygCJZpQOsIXbC2EFZQ
MwRgckwYIIyWIKGdHZXggjKHf7a20QfaVHIDOc
RYiSJRPEa3rsrUjkbkqCFQciSVqFcM3FOEg9px
qhvvc5hWpsrDg2YwhxjFZ/CzFMIUxqnGyE4LlN
VhxIaphpE5j0pSWIIWNH4WGqdayDC2Hs5JsUoR
gtlwV+vE9T0aw0VCG0XYxD0t+jyKrZzBueyxrV
KLZSq0BozF9jpJhK3NQTkHMMd4oiqpJLIkFyhc
CEX0pklVOjVH8/9CHEIQ0QNmfgG7Rp4gZCtFrF
K1J3awvje8LD7B3CqZZ063q1mHBRYdysty5ySh
fXwngpcwxbD4p1EsIFhTTAa98TBE4Z1k7gCTnV
2mHOl8t0H/YTY1fSC86mHH7/Rj+HOHCQjUYYVs
mogZwhQejX6W35M7DuQ4LTjKccx0qgSebEshHa
Yu8hDLafYhyP431mBjziv7pnEH4/jwlc/67ZrJ
3xbltmHjaX2INd4krj4UY9n48lE9rD2GFVq8e/
6rvn34ZCKkoIw26UtIKbjUhfQlvWTuDluVWpRz
DvOXZj80SuIcmGCWrSLzGGGD1tsYWiOMEngNAX
G65NWrE5SiA+It3BSWrJp15wZM9qKq02p5Vq5A
bljgQDhW7zK5UubRRQDX4zsos4tCFqyBYWDkzO
o0YLN6XiDq8kAV1pBlfSWz5R7DHa8p4R71/cBL
Ehk0wV4sVDqDnF4nFjdJWECDcq7JVkA+X5Ctsn
UXG6LJKxpq0+7VGsppK0qXPU3YWo35ALRT93Ph
g6UAdF4Cv0zK82pX1Blakau1NTD2qIhbUqb3w/
u4QhoHSGXLJSLSI31UEa2IolLc+VJCksKcaxEI
Ni0MxTogwqUrqzHdi6TSpDQi+H60+nXi7G4zA/
sCjQlPcs3eTC+VEQPZuFeDLNr8Q2etuw62SiqS
OdgJXB3T4iWRJrW3MZSIxzIrFkYk9xlSKAJXC8
hMGEYA4aismUxilIE4Baizrxpy2w8QxOFomKrt
cTJF+rsoq/p9JZ/RuFsliVah/dWwaE+kjewT7X
/cfsrcZ3u5nuuq/74mo0Zyw7thFiA6J61YBVT7
ubWm3lpf5P1yn7GkkL7WrtDolruSU7iSgUwqtJ
cipMclNyBY67yZQg7lanfsZv3KdPcFzAzOcKPU
BfsqPGfTc7YAk/S4deLPVPwSWpRs5S6gaFeggV
LDx6/YOQ9HS2vYz+WQZb1V/ZgJ+c95S8mrZq0l
VrRKZP4Y2Z5eMMGy/ENFi4ey4imaUZon6cZZO5
+vOkBLgZtV4tDBxAMqqT/qRKcUlAHY+TlOLJ+8
ritpXTecQp21BEqmWP/2TAGSaT20el9icVsOCb
1CdDnjqpfRqyL8TGAhMkfNp0HqLyjXw7+4W0P/
yKjQzWmBJ/13Gt1+8/4k9qRqnafpNd+OX3UWAj
BRTm+lwa1bDgu+oEkAmkbtWVH4MQa6IlX0lxIE
0uF4t9uIhgLCaopgiDhy4XPmuak4/ZqJ7R0YGv
05XymhmpM+xHkuoaDJdRpqfEH+OP3UUvouJ8dc
UPM1CE2SjMwHPfSr8pjVPFTRkFyvJ5yIRRw+27
4DLKJDUMEUhUg8VpqTpGTgsftYTbrGxzitV88w
ETZpxRJj1U4q4aKG1uqU3Q/gO5GIZINImknPiR
vJ6mJGMhElTNoKWTrufpkA6RhWn8L+JkOo2xuK
/FkMeGIr2hfuKwAQ/TL60zNEDQ4iN9HFXGL2U8
JAZAt5Ixs4SjNtqaYLA3LmvGocyyJo6Cgku0qR
RrgoDZvwSfNtPswc4iUfHkaczbpmwZep0aQU1L
9WcD0+cDMns8oYA9a5ptUs6CGcRS3Ng+WSbKBI
/s2SEeedXK+fAImExY51Sb6VMQdAIwR/Dtvkyg
zqvBlJjSilanSXcPa+TPo3b78PYLiI0Mx9/IRx
xdAJkqq8H1B7g24Iyz1G2M5qFUzzGo8co0sKtZ
mJpIYJvcpmMJabfXQ6PRSAPULSJHcnzUPExWyW
SLuWrv+4utTB8NQ1DJjDZO6TIGmBG/BAxgp0yR
i/m8zPfJmXU6dC4zH/sLurA7yc3K8iQOAgIDTj
btNmJsWrN4oPX5tKRpkL7vUOmr3egtssPFQj1z
iMZ3sxSTva2/Q1gnevLxCA7Lafggi0KhwpdZaO
I0GybhKmMyw3bEdflxQ8AWk0wUnnuPbTYNPyeN
6yMJC0ZheBcVktlDDbVObqRe7NiFg1btnCJQbM
o83W0j8WQCZMbx7PO3+wbEbpQWFBZ8WwmjQDGy
kpVYYmnZkZEl8h/BOX/vjVZPkhwEUn6+8/ajyi
mMZmcYqe7FNozCzMcioMFQGiXNV9PzJmbGVflO
RYBVyrKLOi1Cmku+4qd7vJ5d9wbCcyrv50OBhN
41iMzSHdxo4hMMFzSVZixbOP1RsUsWonUsDv/U
tdQgMd7xQuVntgSzzYsla/p5nx5Ssj7vfhRe3e
MloZo6oG0jiDG9qmSNNMuk974DC6Sg426mashf
/0yAn0rHgu8rFnb45lZLIRytSnC4VsJg4feEth
pK+UNUX/9RqB7UDEkLIyz0be3xTEPRwYwwwNSe
IBrk1lp2L/9zdkGNpiY5WY5Xruhda2VBWPizcc
skK2QGOI9nYY3R0hCXXquwvTYxnPdqvNUOteDw
7KXbZd+fg9xfRQvGcjseSuVZGKp47bN4QD5uoV
iDKKTkokrBOlaw6EMvzt5SzSvGCB5VmBN3ABMz
NyTzrTNO7jRPJ6TtEOwfykVXKNiDtkXbO9iDPl
S4NuP7CRy1Zjds2UP64VEhUXq1kdO2U8DQzB+d
MXosGmvh9zC/rwD/XOEuY28LDFLxFvYVegYhGN
Af/Axzw/XbEae3l/JYMz0Qa8xgV8VFtLXLX9Qa
uuNXZoBMcuJf/VoioUrRGDukRiMYu8lm7Br0o6
Z1FcXh5R9sLvYvwhBqipFRT8iQ7oaCN86ngHUw
DTe0d/ZlL4y6FKaURBLvCjsFLdX65TR6wly1Fs
9vxu/SSAff8/XSqCZ/+W16LF4YI61YGi44Un+T
uOHW96DEJzjm9QhT62SFdopUSd3mMQa9M4gA+V
Uv+KPj+7dSwsnNidwMrWG7HCT5WKZeJoziDM+g
45l101oAS895g2vhPfQ52DOFaHZpLsst4OdWo7
T3zsNYfAT2WCNrVYDcptYrEZYWvAa5nO32puVY
5pZtgv6Zbx9iXKH/+uyXS01h7benP38g6LDmy1
Nf33/SdOYLnc5rQVgISznJ8yWWOARvx4xUsLbO
XvneKi9i+CG2vmDa5kFC0tXU1aGIT67XzBLUFN
n7sxQsoaRIRIYS5dMEw14XIHkOdrqs3MrDTHAG
XtAbugZVY8ka1+hZG5Na+QZ/ujZ6i0oicYWwAr
xlM2+izmbeYr03bekoP2pj3bzFMr4L9tlkOR/w
uqsl98/3HyxZqxDQl6pni1mWmOCF16rpEK4v9r
+zSnyBEyMLjqGnC/92FabUsIelVG4dPwSRezpb
iRUt4zw90k2xZAIm3UJmq4Sa3TLkMbyjatc/s2
tpoQzg5W//PRCJRprltH8REmP24l/TX/HfzCm/
PPj3jUw5lYB+hai6zpscbpb0erIjitAky2T52G
lWjvYHqmr6lw2mXhvh+uoP5Qw1GRdR2RUO7b8/
nJdX8YFN8l8M78XuLbu7RyJ+eRDb+YOOq6rwQW
TCZLZPvv4ZwxAM9BALXusymarfuKGu3RAmumPg
3ZH9QoGzrMv0pBK1uUZTjn3eg7hca5Ff7PoBey
8CmuGMkEEtmVcW3FI2Y6qxKMJB5ZdwM3hlDTtV
gpmbWVMNYS1GFn0MPYYdayo6c+7V9qXfAI+huK
qrZp2KgoAB3T6cSxK51MvthvYFRS72QvNh4XDH
0qEyYvbOzt4dZuJW3V0jJttKF/L/1Pm1I7+nf7
SveM3xcsNoXTu+O+Lv1AVvAhWM322k34Vbzg6W
L+Yi6i9+7j/ixn2RI3gGOpzY/lwmnHK796DrWu
DfnM1aIqx7X50GfUUVNzl99P3V3490Qf7knryx
bPdC9RNrMpRuQkZqVe1cs6pTMg0jDP7EjeUrHm
2eO7pIqfUqd/NVpqmgh+mqe6L1Qu4hEe+Q5HyQ
4NavJznk6ou08MN/NbE5wrBMvUMHvbKtieXIBf
CU32vj3rRcHbxGgt6lWrNbe4416vUt1D99DRsf
YTbxGU7D6fwGkOjdHFA2oCmH7iO3AezQI4qwhX
IXqtvkb2NfuSbaJYNP6h+NuameFy01f+P8AEwj
1axJJH+4sP8mj+HmhURuY+4pzBhOXUfDg2bjTO
bBPuPMgCnizCiNYWxHbor+rLt6ew1cAxUKN0d4
y9gspszMykouvPqgrgm6aPw5kOjlLj03kfL25i
nsO7lw9aurV9oTYgGUd/HdX1wwPC/tZ4ON5RuF
LQPOx3zIK1xz/jWPj6t/59FnH31xf6BI+i29D3
ykCPrWul9+n3p9i/fqs1PtmH4Y/jCu7jtj4wIP
A3PGLT5n/PX0D48dGov2Lw140eHAPu2jughQ48
pLlsMVkt9vmRk5ipADKiyMtT2qL+gWzyY8Genc
3wMkenc1UcJde5FOSremet/dx9hkWfoX7OFG9T
tsMWwnO29EHTOx9sA1ENrc6WxZ7cLxGP0jc4rp
AauWWZsXscfmu4guZq/XLobU135vo2n3wLq7kV
6omxX/phta29Xzl87UzX9m7w2809SUh0QQNNl/
/Oil3Wcb458pfvj8BzQGjIeJjsPE37wXDOdF3/
6ngcFRsNb+d++808EZkVYGW8ne0J4XqluVC80f
635Ip3/UmBb7MJ9W13o/XTPbuKaMUNc29yFD4j
Ih8IgrQ41wrl8WrngEBFxODpGPMYuzySHuvWHr
ZCSnh7qZcyYwWWNgk56cri84ynMMG8Bp9SRYL4
H1Z5/QUSDNi1ttwjUHrnliXOM7jz3rYNv61BVq
at/0RO9AYs2Cjocx0+S0NfNST9klc61Ttf0d/S
WQ5t317HlIaQi/k4fn/ZyOVjiVz8kR0Nw6oaF7
T/vD86q58Kmi4dBq8NWg/7e8LJE3oTUac00fPn
3lGbPsd6JTzplzHIqFt3RPQAIpaEaUdVr6eluZ
6Bw0A9NWYw+jCl3fxi9zHPBnEkU5flr6nD7SZt
fHkoZJAekaEyTshqST2Up00H3h5vkzTwahTyUK
c4I08rw+wppJFh83AD1hj8YHrX0/DFSTcluJ8O
bsN+5yH02PMkwiyn5tl//26OFjRLvv3I8ybRje
u+mj0hpGmsopg4pp+MkHfSd9o8B+//3rLZeDpm
3eZrhMNVyX3F/w9OqB2YSH98xBQ750maE0pXpb
Kw9e9UgVUiST6Yf3f1rNHbpB8cxJz/LwpRZOTM
beqkcAs7fqWfSWg5/g6z9Z+35UX/WPN1USv1eC
e6Vt65ThNsbfbWcQ65qAYid/+b8ubBVw07MPBF
adGN0Go6Sk8Ru+tKdtduNHzU6WRfYUzvjhNiMZ
G7PYZlL/OXt75+VAL9qgLPjunu0fMUxGEOEKwd
Jc+50l+V8sS2Ypdzc6mbcCZZLklCSFvdcWLW83
wLhJ+FqUk+bs79VWA8YgPXG6di0QH9myJPC/hU
UsTfHcIRW84/jNBPb8xUKZ+pMvR5Qi1wirQt/T
aaITbu5NnbP90MYIvSeq/1kzZ331E8vVb6z06a
12KStRx0h/f1929j5c92hzc9XK9637Anfzt2vZ
YjZtuZ13WMQ78uf35XD/eS1lOOTItyRFsPPzoq
4sGh3e3gamb+ezNd36R+i3uttLT1wL+kvIdZ8y
Va70lN2xqXpjAhQFx/aFK97+Jm/ElImf0qVosH
bjddvWJF8xpgBBKSIg68x9FJ6pKvvmxeXPv98l
1RJ3gFtJvgX9IZIeXfEr0xGi7/puBzlEOBq1in
F2xDG99CAoiLnYgYJ48ED2xAXqcbZFFIvAGmZ6
vROfrZatjZXOfrwfutwh41zQ1J7Wu+KiJMEKFK
WK+8qnJ+g3o0jm/LwSOcdA8vmR2sfsFziw2bGy
qTHs8Kgfut5HoOm3KujR5MKbjMxqN1wUc7JcPr
iQu+gZFMTd7ABBLAj9TNskB9EYTZsaE96o8G4X
7PV+0TZmdNmpzwyW5Yw9g7aTNpGi809t3b4KmY
0UHY31jvLk0eWKuIsVCMcvs9svuyfMERKXA+3M
zHFO12y1bGvk5mJa4rx1GoQuOhDOv42HM6Q3xL
8Rr1WmS5iM7sO/0GWzyXqbvtBZs7vWaf7VTbO7
+e79VAdv8e5wpssZ7Prqg07OqwOym82CaYG3Vi
9/BVC9TXnPZjQrv687r3Je6I1qY1aXs29qL45U
KjfOA69SruhqmreZ6sKyE3vx/gfGQdZI4ZcjEt
NuizVW2HE/knVSeJnkKjpkz8iGpNLvp1ZbKLM5
i+NZM7LsCxBxfjoksWfbO7C0ypQN8bPwxcfnbx
cosl85mQHrPfpUn5TunM4ByLuvKZnHbK3382Su
sY26h2V8iEnow5OPkW0rcEbPZ3ff/fpNZv7t2X
PO+RSrtsC2/RvI1ovYdf/7y30n/qMtmW9Piv8Y
jHgLRFRX0qNJch+j3RrTkL+v5e19FFtMYcjQ9W
n0wu1R7wUOH+2hYrfwkxN9w9KW185HmBAkL3LU
1RRyY9omOYnZatnRyKeVK5qzplZaU5gBWJNutp
S8XGnMRXaDoclcorT1AcjcjtUrw4ypndwbgomp
D0/Hry+IPZv27UPltjkMXOXCHD2hF5qvo0RXNv
989+dOVEYXT5oB4ZO+yafVYNRJ45e9xacdJg/P
UyTdzKAf//k2679XihUIp86zffn28uejd8l0xB
PA6r7PZbbZcKPRQY+409somWaHHOSyf22gu/1o
Q0QUx5ku718gaD7lGMtLEK+xOwwV5z1+gXyCRR
LN8pe+emj0DBOFNdXKhbajDspR1J/kcz7L7/mZ
UHniv3dcWH6iOG501yjHt/Tp5IaFh5d5V5RO2p
D9jG4wcMEdzKCS6OhFPU4ijQiGML6GOsDftj+k
mKfuSbRHiGmGUQfdmSa029LcPa81JBtOJYXLb5
KLXKtu6RK+4XU/KIFHyWbtViX1ZSYfSAB2ORdC
liGR012CXlJH6D3+AtgSIYhNoq7e0UlLaEJIXe
PsaJFfZlIVlkcunjJLZdpCaOc+cybBz5B8Nq9c
xwL14APnlKweLs9v8ssCW/HcJ3vAXVJiYUzgp2
Y3z9cG8xy7QiuN7/C55eqIcYTeS+7QB+NYdfOf
lX3jGL6cXDm/FYD5wpGWmz6l0lQDDNsg/YSMv5
15mg0+9URVU9yl0lxxhfCZnTg5UrE7Rumrb7jY
qhzfYIhJNx1lte781/zH8tZWMmPXrt3/Av9w9d
5/5e/a3lqz/VTfXwnknMn7W6fsB1hvU9/VZLn5
54s3P89uuX+w+FVvNB52/p7I7uz/M//49ctHEj
oiNWBq0ytcQImjTlvySiGAXzKvCuoY/738V3fn
BEkdaN0fWpPhFNY5VXzSolWmbQ/aZAzsxg5qei
wmBKdG8RMNcr4q968Lf/6lUMfh9/PUTV3r6VGa
TLZWmHNW263nuKlXNWeSk2WrD+YXr8m2dLZP3n
Jzv1zsRKxO+ELzSETS3xlKC3K/qD+2W1zc9UNw
2eFCdryr+qPaUec85eyGwocEp60kMpMgEzUlHa
Tlmj/br2V/IMW9+b3dgsj0as/3y1NivqgHmNYs
Yq06AIr7/eI6VX8goMrFN/HemFaVK9oS2R/bwi
lU9t2h3Q+xWSXODgrTQAszsCL3ZWUn1dR0NFNd
1u0uuykFXZO2T3nlKXMGnP70Am9urWlz+r8Pza
D20Odvnjx4M1VSUPR4k4fqYEBrkSVGUKvowlFh
lriFTzzn7Cw6XWeYABhA579rEXLiI3PqLh1Obb
EEEcQu7yPCfd6Xxh3nLN83FtqYKWOM7hE/Z6YA
ez3Q75cAd/NOLVH3ShlX9LrDtxwcf98ogwsQQR
SnD4JhaZco+PTPSjuwlJg47vFWVhiAJI21rqND
L7gOC4s7HncZZ1tmG9IHH3r4d2Q182FGcKUkJN
8D1jPj6i1kPbrYvDtUpUSe93S7UyEXbX/7jxc5
yvlT1mg6f3rTh6khhm34eJp2LFtuBUzMESMKOn
11R1Hd+plhpeENMjVqN9V8C2rlES3KA8eB4Vtb
/+EaN+w0TdGEa2rGGp/cbJqm1zSADc5gQ6uaBY
HVJxkvjl5dan0sa9xfp8pi42jbvEm6EHAAjkxb
nQUdcrmdxQNfe6ai2rFUN6VSvAkr0cGa+3r3QN
HtOntjl1tKE467zY67goinfM1PBwbaJ+y2uh0t
2ux5oIGZmqPHvHfWwpsAhsbaf1HGPE2RrvqUID
ma+RNq18/6ToSY1IKzGnUD1GqbGg2aBgBoi/6P
RFH6PRwtTWq/cv3wx8AgjfDn6PqIJi0aWM894u
p6y1QTI1dD3qIPybNusZuSKwLdP+N2wDqa+OFM
c9MvfoJRkorAgFx6/Y77+kyO7CCoe+gykJdaom
538t2ht6tQgRj6JNHjmZXThlEQGMNDpKM9iSG5
Ug4ue4wn/HR9jWNQwY77h8PdvpXFjvubzUjiOC
5W6zXTP2hVj83A/vuzVcteCOQPbPC+6DaBY03v
PEzff5PhaPDIgw8Nmg640oYk4B+Doz5XH/hUPV
d6oyNyjwScn8PPsE/c+fnV6bVfCx07brmGhikI
jZ4/OSaGqCulzzwjXJQtzR+CtSLW0RfkBt9GpS
tJuyj4Zgl8vwK+Xyl4CDy4RVxzDAivjCYsN4cU
9KOOdkE7+IbRdGzFevGpR+6uehC5sc6oH74REc
ys+t7r1kgvXvK+/CeJ8Co5fJVUcLX8mDTG5cWE
wgqPWwHcY2Ily6EbPAY36y0bFO5k0GlNzZesxx
nFEaXwQQX8kBR6APgP5X8/4RnqEunPUMt56N1u
23bszPeShpN/7kTVDofa79CBH7hRnQSH2u/Q/g
b/Fa5d/p0UL4Y+I2mfyPz2gXFWfhnMxCZ3KDLd
PQycYfvOuXdX7sJD5yRfCvyMdOcd3xvzaG+Btr
cARyyO3c++nAvb0TTFqY49DqqFs9ay9XsN8MD+
ZBt+qlW6ViXALa6XBvFiyNCTafnPy7618iNr0g
EzSTxqnvfu+Ol4YNgS/zg75Xxn/ohzDJonUife
SbKJmZiGpfNO3N4nwgxRdn1t4Lr1ok3nVmrWy7
c8RNl79a+7jg1ee8r1Nn0j/nF28oU47nrSHXQ2
NlPM7dDqRBjtkQ52Hc+ff2ybQquDLxlplnTakY
D9MMbcRxM26PW29W4NFelKPTgKURvsG1x7CKMA
nuy4Lao0e35PTGl+9+ly16cbv0lFocTSyoU9ya
W1jdsqhE973RjIn123ngb62HpwYPQDrt6jjgMA
KWLcsgPUigze0C/11+en/3zm9PRfpOWyBc85ug
uTk69dHHpuPjj2Xnp+6pBaOD2PbbnhfZZy7aKQ
c+vB9UZLsrPwotcp6X8bG4cERw41Pup1sTD+rG
eMf88HBnEOCQx0ukFrmohz9Ef/NQIBT4M+Icmh
XxqG+Nf+1yR9pB8rML5sxsOfm4B6847Ttqpfrb
LBp+/ZszvvjB8ev2z58M6evIq0t1GcNJgJ9j3Y
8Iw0E01Mdz+7cX7ShpdLP/qyX5cm+sTuijG9WH
4eXDUaNARu/HfpU8maN/EnqmfaKwPVVR46sl5g
Jfb6QJKSM0cGyRp3j7E6bT1fArJ3i2+LdGPD8T
sx44GfzVouyhgMouxpU9QzbQlyvT4N3b1gWTwr
zBoMwsxFlcs1j5IUBn0f/N6aJmvcaspYLKZUwj
DRmvaOhWQ0oC/hPxnVxqaD0f48hi+TFwOewa9H
JXraBB10fntoOvGX61eq6F2mCEhm9k/43ynFSv
IT6u8SB3EdBG2Die8dwqnhnYQJ7/Sf2D8DqJXB
78mWsypmrNT2QnRpx1kM3TGdj1Q2XkJ2RysXLq
pv7Tq0dRr4WJlPPBEzvr4bE2WfOfV3wdtOtnx7
cCsj4J4vTUU/NJf+3dn/znsnfTR6VKYeAH552n
yF2VcPP3D4pZJrRx448iJIO1V6vxS4NglHXvOI
4ajXz5ZKF/7GT6N4JGo9NHD9ybL7ZU7P101s9t
6A4try7mjv3frr+yXgDvSY6W/MrVr94Mz/glbk
wen//eX/8UiflwXIS2PXlEsHr+rQwrg/digpiE
JII7LNj1z9zx/PZnVIUNf3wcPg+syzovs+YaBJ
PbrgyU37H6u9sFQMWONPtUhA5evzYG6dDHqA4y
0RbgKSf3je0vc7l8MScm0mQo40n4Y5YvKIKLHZ
F7uy9xoYzjex1Ne3KY1XerJMV/RNRvFAEKfm0n
DCRl/cesDEHMXBtfoDnkzTAXD6dOOLA84bzohb
bvk97RXw5XSE3xLLK7Yb/T+p+PVnwAM1I2+r+o
6zXhv1+Z2P/GSt1T4xbh5EXp6KulS3h9+xChBz
R4GY0bXpi048w7dvnva5KdlpBcdq5N2MaOXZt1
nseoxOuP5ncyTo/DV90P6JdAJXesC5Wmjmn7p4
z/ItX8sWfHr+12ucwTXx9ih2XNKIOBdDCBkOO4
6eUPLR/i6+vOfrzyCalDrdEKl4YunoJy1OoZDf
EyyMd3OZ/gFddEBzoKLztoc2TWggeddox1Ddf/
3jPDeNPyiwoX93Xmu7+3f5Vb+7tsUMoHvsW8et
vlo86i+rO+HOUB9UhIIQoNjvleHufa2hseAsjL
vnOaNIuSsEFGLXxygjiutDjZLc0k++aDLpOs6n
C7FgEsk+HeccuO/unu1R2uw5MpwizxLK/yuOOG
81nSmSLaZpQWAWKanVWa2adyYljTRLjzljuDum
z/T1mTUj8aBSfTv5iIhaFsdTqu8sWtweitxvH3
lOr5lmamImWSJ8QJTLT6YTnq5r6Keg8KcWeIo/
rYkmkYs73AdFyMixh63hYbfebCtf05/04czmD+
qUSpmM7bACeLdp3fhSI6PcvPpA0rulwis+bW7x
iwJH+dFi8oUsKIu6QzpdyGAcqdEanVKjoWNcfr
+j/D6N7Lk/N/I80GP8+yYj4XfP3AXu0MHcuXev
nlrdNi1OCw9XLw3afeVfygIbsyWj7yh4qBlIWX
nT7zbXKW7f725oY1Im85tvzfApAGfeonAfxeRy
T/uysZ1a741xiMe/v63XJrtZ/LcZTIJHmm79O0
DmF5mxQm7FhMLAmZcadaaxE0w72lKZz4NDXaoG
s8UY5/dQpDPQ/e3dD8rKm3/3gw6K2/drG7r9lY
lmviE+98X3Yrk/wDzv8qufE/9VD2cml09/OdWz
2wSfZ/X1g/d3/GbpY4evY3yV6OaDdyRsjjb3/b
Fkn0t8LzFPXOO45jn2H9Rn+dH3QvPUlY4rnyHf
xwDBUwScAYBdhybXPfYVwEM9ACC6PkYkBz0ecy
H2Erw/CYdIism9KY9xbKftZQjh5M15A2MM15+4
s7j/xvSQ15KDN2f/3pAPfHqZt/Nt4seovym7Be
014pDwapE7RN+3iEMiUUqv9H1sUbm3yN+l8ICS
Y8pEh+r1xKl2n/ohY58yXm2iwKQrppI1jpm2y3
TeYkZeNKH1EXM/8b+DLJtYvTA22PS17Z/56XN7
v/fXR/Zd7+BrDr/g+FNOveAsS9sll69ybcwNsr
tL7p/pgxtywcNJj/x9fFfeWzxZPAM9l44XXvZ7
o128W/u40meOr2G6vfUa9D83+OMjSg9Q2EIhJ2
KMxS7H6SDcQwqQPU9xPdXrHN20l9M/z0nCCHMd
4H4WE5v3s3w2spwk4GMjGsJ6RYwXHSjukASaJJ
k0noxAo4dkucnNVOihOFGZSuUp1UZ1z42baWKk
SeM1bDB9rJlLNOebgzb3EQsbLfZb+pblWCuT1t
5k/TX+D9k0YjPLNqwds3Z9a88qP5/y+xP+GPGX
0r477Nf7b7XDbzmKdTzZ07Zc1yZYXNLDDR6Z6O
YqtyRuT3fH3Lsgdz3M9uS5pzbP0j3n9GVD+vuq
Me1eV3qzz9sh7x/7dKSfo3K5HZZs6hfaaMjLRS
e6Rb7p9Bn1J/s+0UCLwUWHoUDy1nB/7b+kv9RX
H//wCRrJhndgnMM5hi8gfLWivvxNXCc5j3RXZW
DeJb+U4n6qBzlMU+sXmszw68HJSjbzuJr3q8w5
gc8LVbJuFTndyE+iShtNG/X5JKZX7PgRZ9Tkxv
OyToJK4sORLMUs9WvTStMhfXYzJHltdG2zgrOz
OQ35Krdf3pD86y0ozldFfyr5W6lB2Sflja2QZJ
/Kuap5al6qrW0dK7uN7dFi28m6hwGYw1r+x5Kn
gviA826orFYAAIICBChgYBFIKRCeE0Svz9j6fe
o4z+KUeB3RJb6JyIlfEECcEBnxE2JMXuSTrwNt
mIYMZmGafgAG9g8dsaC/Fd0b8g8OPLGSqO2sq0
yVBZ4hMJATo8bSBr3kdXG7P13CcNzTWZPgq09H
/On8AyXM/1wmSoqmK5plWyA6gUIwrbkGg4n89c
vhSDgUiqTiPjpq8IerLd1N08sf07dGxLR0DB33
mBw2X2m2AuAQndsLCLi3owYgfF1jchhIv237NV
qzcGwpCmFa4mV9DdFtfa3BV4RqKRPnAATKqwxV
GrgIO/3SH/oy28gX+8tCvbrXUJwMT5KfL4s0NQ
CE8t1Rke2ZdtDq/h6s5hg3223dvKZBU7vr3C/0
RSOxmF0MzieIghGDBIDdFlXdeAHdV6G6DngtXn
L9ztDXg0WEaqlgqSQvhbLeMuqwhm2rjXJYX62P
LtWMoFqvZNXFtCZUGMjev5cXwwyuCRWCrpU0WG
2twMAHgiEJrBAMwRAMwRNX7jyR/Euzmm/3+KuU
c161vyt1rehsrtzlWj4Cwzk4rj9DzxxSSw2Tui
Btrtyu6HnG5Ket5Tvw88sFVaTj2we/7HnaDNfk
7JyJ6DiJwrWJhYaUMvan+HkcCFjHO8axYxazk+
Ln9pzTxbF+pMBtYs5F/HyfUxc9dLbobWLyQt5H
QCpkQi2UQiYdAAO4laOZEYBXghVdIZ5s1BHeJR
g/Um5RcrBZT/tIvJDiqCrlORc2TZNdcc0okI6K
jOVVF+e1y4Jm0JpMWjIsNtu2wWImboerXDNCOu
MWhkTk3lRKo5HzGdDYkaubIMKzcyeUErjephBF
4UonKD7AYUZPCxIUq+sbnkMthdl7/cHebK1LAA
QP/vlMvwDYxohtz9g6FOKNqAnjvWHfH3aB9wIA
LaWDaiBpNVnWkkKS4fXKoVvWuKsLpfF5qymuy2
EDyXfumzCBsQZkDFrOLcmd0fXKtz+pG7o9RVCV
NvU9w/q8bAXdII59Tk0qiwAZnw3TutINLywXcy
th71Eps3vG2F+hKpKWZ2h1VgR+VPuZqK9XNqwg
UrxguMxUIagE+LBAVjajWFlZWfdSe/VhH1Bvy/
32pQPv6nZ7HdL90XqQF7u3/MWvM8oqiu/Km/Z4
6w8g18Z0I1TxH3vSi8kyCQGp4q5v9W2Ws3V/Ef
f7swjwYft8yY2klVdAu9spihGM1gtxsXn8IC3Z
Xo8gkt/Kwz3hsJPu7MuL9d/u5nRXv4yzhtrX3R
e52Nm+zIt9GJ0fQz+9Zvtw2DN09uXFlpiOENYN
Zw21TzPESBj3S1iE/soOwsZZdrdF+VddXd/5IG
sYzc/5m35bhTU6jxmU79415oFf2xB8JmHSY/jh
h3fd9djXkkaL7ugi7H3OhKvOuX3TX0r0eggs8P
JCOFYvihtPoUgD6Yh9mLe0ppsETuQz+4UIPWY5
r/K+HFIEFx5IhB6zjT/XlR1z9FhrpLXvi7Tnvq
pP6OI+EUUfaw2L1feggUUPhkTX0kOE/pjnCcOW
/IDPi8Kkd48sSCsVbjcXiHwThSnfUdvROzXMaE
QoTz0PdcdniFCeXmIYGFtLhPJE/GL2FSMRyvNj
G++SHBL+wPIVmZBiFSliU5jaGzb5vOqGxjzZpi
QvKVTiWcpmJXG9nUtprHFxLnH60rmwfMyV3gYc
11nqmqaWK5BQQTE8aigiR0VFt/br8FwvR1eEpX
97F3v+ckaOy6smeT1gYaHBabzx111/B/7167+w
qVY93X2ON+VOJrFL119zi070mvZZ658aVtQx6W
BJ9skugB9BiAgJhYvPARMjSRCj3SMwDr24WpUX
xHpdLBRUaUgZdFfuh/48CZSRjGqFT2a/uBiKK8
6UpC60ivP3sr2XnUQWcGAgDACxGBTe6i103TgJ
ru9phna+2VHiQ6bBK5+Yijn7mWr32s4u40X4Ps
SQKU5fBL+fbDW62Uk0NL+hWe0T5Yr+xLA16f9f
A1CL2BvjHGPbMnHEnV9lf4T6OS5ObHKdWLGGgU
LgYAdbhTyQJnrVV7OYmxHoA0ZcgbnSNV6Byr5V
/pY/JLTCWLR1V9e2ZYWoyMLYDcPgkyltoWpNCV
XteFny7iYkfglMUfmuMRnQotcbzalwLkeZXZ2C
DFY0CDv1Y68bgqddKwx1XdOQqws//eH3e60qCf
uAuYz61JNBPo0KpFUy6TLGFQqtTiFhpyoBr4O2
4IIXEZgjGeykoxV/YHNrrPYKm+0GYB4BBT0jiw
nSi/+/QU0jrlbT2IN369QSaUkkanI2k7ZIaTfM
aa+dsjdmoSn4i9V9bNQamDhIGYQL7ZENAN3FIV
Wydomb0vJnjcHJ5uAvUjq3dBy2ZdVPF0HYa6BC
wNJRHK5qjxwGEqn8ZQWPafUHSXFNiNuza65s1X
RBuNisvSm1dZBCDd/v1v2kHZXBYWvlArzFDeO2
n0IB8DHG4UKxigrnXR3VnKEySTrSME11uEjFbC
IbHzBweRk9mjlmu0nyP34T/vv/+maPzGYp1JIT
VJeZTCEtEE8RfPj0Cn9Z+8fpZE1gDwwpEKxJXh
x7EpofteDPXtLsPcSwBU6W/1P9WAn6x1NlLEMU
ygQhE6uFgODj0AnJTeV9/qu8qzUwkXe+l4iEAo
FQJJHO0KFD0u3B/CCycrTL+TLypLX78/3IwM1P
Oa8d4vBWZQU52TqXUVAz4u/Nut/eKSEChCCohC
cyEjmskEH4D54Fri8lSE+9YKCj8F9GTtRI4XeO
A7DM/h8y458fWATde/AH+gjQgWqNqqyIFQ4xh8
B6a7eom1WhzukA/rOzqwae+Lem1JIhy3ThlkFD
bxl037E3A/cfPtx6e66BszAtcWa6iFApYdijwD
FBBIrK5nKrA5XWopzRva+0cKWiLLP5xcPlJ1K8
V/LWZBimzJL3aXZ6mr9XQrGCxIuCKOsmUK+tC3
Oj2t4CZZOa9dH3Wg0CJUmq056ulD14kaPzYWyb
FWRZ0x7PvWtwiqYpEq23OgQB3EnXcKAa5fLsfg
YgfIrKSqbrCoziBTVcJ3kJG8sDaiJeRE07aFiu
6fa4mmAGtW/YZdJ5oeS+zMjZaYaRui80CjKBMV
5VRbwgDWzQrFgFG9hGbETRtUfc9ctVsO2VZarp
2LKN8n1XB6HP1G59Kl1bGSgicETHogqLvydI3R
Ae5U7Cmm6wLZIrzEr0nKluzdVuPp0SieJIOBJh
6DCOJjPZy9BCr04Zr8leQV4Rfbj5GtiXqEUwAO
ZUW52UypVpvQ/TsEKWkaNMWznD+6dQ7eqfUC4z
dl5cjlblKdd0uQyZhVetz0Zh9uzgZP7TP5SWsF
+kGDQCQtsOItMSuLY791DsDiCKc4wwJLeKPNM2
twpDBeRFjZsLlhkw2jEidYjChBTbGPJ78TH8HT
X32ElvMi/tYGQgsMjshjMntcvd45fyqDSnBR46
KiHE43mafcoRrz6dwn9pub7r6DP84nTB+oo9A7
EVtTZRN2EBwF6s0GH7XAjzBVHJhkW32Fm7b0L8
+wJjEJhmTDjGoBiK5qw/EzoMtkenwyc2SMMWI2
4qH1Rwc8risJAZoQ6eLEyGXpgGAsn/J0wAu8E8
TQFC1fn/fZjrpOTD/8seSjuMcLsSygBc1lERK+
pN68rqwozACLlhrhaMnfvwLERi5IbTQSH8Fj9w
1y9vMSMpYTgJBg1YyqAneW6kz6r9eT7PXYwz6Z
g6aHoAXrEQC0VQAHEQB7EQF+uL0DgaQMMYNAhT
j/NfAn1/07K9B/1Qsech5gREMcA7g+JIMPhLip
Aslk6lupPCXXZLHhUzL6bM9DHTIySDcLAO3zTj
dvuG3O917YMFEZk9tJLF6la64IAgta4nDDQOuF
yJIg5XMDY8e+/wjW5GZLAsWR6Bll31qX51/vam
vY4xtgOMO86aDthTZyV61J9j7NXHcQJm+opO3X
e5aV2PCviqRE5FNWEgvMbxl0U7lHLQMkijwlhm
g6jOyQcCICBMSWGlwwpcVReQfZrmpXoAkE05ol
A2RrkogfGh4PWk17Px6KxefFT8jD324PVCypqc
++xutB4gqwHjw4ELsdk0Zh+riXic0qGpqu1WVI
RP0NTNtFpdnferLMSJkO9bkUiqUFR1dyVIbax0
t4RpCFYX6uYciFXXWLexoiVDtY0cmohxwLnriX
ZLpnrxshDjJd2PkslS6ev7R0xIXC6mP9IgZm7x
83fjEhKLCmdEZQF5CE3rvaPV2Pl0KtIJlWoN9R
TelVoxwKsmL8unT69qAyKI/KkT1dWzZ5tNUaO/
UW+q8pG8qo4WKxrT4+EDXFJ7yTGi+devIEIjNM
L78A5MYAJjmNxIVyLo1Nddt7no0U/mrvq4LBf7
lOHYALpPdRdilOZMjMDSHmVV3l/MbTtKd597fq
XOpV45m+RCs511XgXaBknfmDkBfvdYNQLoFOPy
Y8pXVLHApskoopBCPdlJKFU7AgEuh05/hGs2sX
ljZhqEuK1tmniAGm7MVoF1bbaENIuGWGLydbuy
YI7+xu+CvZ10kiNpaOczGRIeS6NdWQNur9G0Vn
c49eJ8PgFLujF+E8C7CKkk1NKK7j3xHa1jDE9y
v2Bh1vPNGOAqL6XPMlr3BVWC8Ews78ZcXwLAqi
tLRPhHxL0HYumqGo6KHKkTPivzkhv6GvPSpHM+
wCkq9cZcbwIvmCbU4IL43t/n4vPyJvowLthwYG
Jz6lrFeozhEkMVfQqVxbb3aVqAVtekHspyyMl7
P5pvuq4/PslxQfMdYyeEURrFieqiImu60aMg42
RfcGO2fnnWbwLvw/KK9o7gh1GXGfzABiyEwQ52
sIO95fxZ4v5J8rEDZ0r1XjkuGx1yiVvaXZbBkZ
SOLcSGdcRPdmWqSmT/knjSzCKKcFMNIiYHKv6a
e3LTI6QX6/rt10C/WnCIEFAHVf56n09fPgzeXI
EaKXS7+nXrqgddT8+61ySL37q5X0+MVxwUZ+vk
RpYZb4Fre7hpwcPohEBGpdVv+oQl+YcVNAr1Ha
LF+IdJYDFFPLSmloYfv/fujpIOKphYGJ93Rfw4
ZQ9YObUh1l4WBKVWEj2NAriWsOj2xbzQfAyTz7
0YVMsBmnVEIDi5oiOrixiSpdHH3tcv7JCrgQDo
1/nE5CCb9x/wjFFk3+3eogmAbNUtAGsBzWRoCx
yGhCz3l+dGk2Hu/n4tcSoignR/j0pGRtSQ2RLo
XaBzN8VMBo2xng6EJqlpGpaXrl7ZyRgm9IRYUQ
C0MvQ8ttvXAw2B6IJghYnv9p2+xJf4El9i4Rud
xtrxVwtvP+GfAeHKyvfavI2Mi/fVaySMZxv8i6
vZNh+d4sQAj2dXwp8U+G02thzkEWTiyurfvTZv
szHb8wqwvNGyurD8NtPkuY4gGr7qvTb22CNZnB
igY/gJn3DzNhxTl7YCCfGoFgWMhQFcychA2Yyy
FWUzBstDZ0g/F4wPT69wK3wT/qOY8CuXTyaxvV
4afNHrTa/3Rll8/MS790mdrH0P5fQ/UbR904Ho
EsLKW/l1iPdAhB524f9LgWfOwnxAsXc+id5Fr/
gEFb0NZZTFXMGpk5egzv6XUuHSXoDAeLFDsERX
oPWq8Wa88GnbQq1Wsc27+FkE8gsacAJvsIATOI
GRGC8JfLOtedbP8+2fu3wKle+H+SSulPe2nfA7
16Ny/j3A6+xdG+AprH03J/ql/y0ZonoqeaTiyD
Gg5RnDWAEpN56BTLybN/1tpIQBAsxhCnUuOeCD
Kw/DUlHiV1ttvybwh3i2xPopYwpsSp/1RdfuP9
8xZv+rie/1CS4E49mAk+3jotnoTQ4L02Fvsa5L
UuJsu4CSxPyhw8KdkktPThQXpoTFhEYmJiamhb
jn6FuipvkSv2DwBN2oljhjtEbZn+x0FxsgfNH4
9QUMp3gnd5a+8DVHoow8Mz2ortXpZtDFfhuXkz
5urMv5s777BZqpcsFV8zWgRyb8n+5KPw6LuKYQ
3okL/1ABARE8V1T3zQ7ZWdh97qcNfRiN0RiNRc
3vcqPgL8oYYwJeUB2VFNXlVoeadZZHeQinBcFH
aepgFp6Q4TzGhglnmoSSwJbN0nSKMFbCTpcgWH
Yw5j6TFVNFda4PJkpUU6A6QW9mHeHJfLvablsW
ig6prZZIUi2YZl3wkDLT1HMz6PYunRF7Ou3pBU
5jTjPGFNDPq/afdL1OmAbTa/tOEECcFhekPwmd
VPlfJctR8pLHnr3dQtoKJZNGFcWayLS+i0ehJh
mRsNDy75Yl4gKYwfXqUC0Ch4cCLgimo2XVBI7a
CBeIZzmMRQmHAqtx1G9waXhWU0DU4qHAQu4CKA
e8rgWfO1jdZN5eBXjhsf2N95lpR6ArIPCnfDFP
xBXgwnRqDz4tTO+6h2f9L1hNrrzpMrtQbsieGY
cCBWW40KX92iQFhytxdgGPbRYV4PJty1y2xP9E
ALCBvUTIEiHABjawNfa4kmuqyl5vLTf/51F0+O
NXreL2t73G+BpnBh8/+mIyNoIHrHN1BYS1l94n
EIVfLBtmn4czdxHRvpPoTfRxgYquWSF44tiOqo
bARr27NE931NqW6CPidB1s0buoaNcgB3JhBjRA
LmRBLsmNmUebEdkEG3Z9VRXONavdqlm0X1gXdM
aD16fDtJI3LS+TLabCsLy9wgZcRLGUFmXhqG8e
BsQq800lZDenl7vuozJC0iofQT3dTJvQrTap2L
5/mdOG3Z4xPpwQFDIp5XPKPae6ega6FmlgLmpt
p4OzxaFGQiju5t/DlhjfaOCRYazKoiwH8CrSr+
xoZtaZ/Ca9q987aK4t4DoowNWeHcc1aX1B+DTF
UuGZUYvXAWKdadKfssac3cp1toETmnW/zZJwO8
ogU8k2qhwd6FpdTriseiTgFrExGcHv5ltKkaFG
n/uPd4LAwUm2uF1e73q4UdWbekrEomnK4LUNHI
R4iIBlrhEwT1qBDJuobRyARWChnf4lNOqiB4e1
EsZZFxE48Dw0WGSRW5uIPd21p1eFTaz18ZmZlN
4x0ENDEye71Rw+rkT2EN62ResQo69BSC09kjm3
ltJ0/oC3XxXMVD7PUuYtmox8r+trWZvQpBLKNg
mSVQFkcIIEK6/7lK9ide3KmMZNTkjuYAvex9yg
y1ERS/axuIloSu4g2d0W3EA2obXWOF/cgTCneJ
bSCAKmArqNH+M8P4ZgCrOt7AsQa+0g8c5xEXTa
Wzxl7qRKa4yD7BFn7p2L3Lp0njjuOM+yLTVfNX
CzoTOF6xebXhhz/uTl861BuZEcKAlo3gu7iE7m
SX6QXlIjZmFOqnf7ukqqxcCGOjB8YhADlw6AAq
HTTN8hf/Oxrrf/zfKjwPsCWkTYv8R69PbbxVV0
P82eCtWO/xzlYPMK/E8kKKGADE1RYmcZslyQEX
t4H8AH1hOxPnvXXdR7JUGyshIxOKEh2qkmqDSW
U1zvGF47Tb+OpZwxS3EfHYzEnEKCrDFLqQfoEm
ufAgXIQg4ykB8+zfAe8TdlwIqNQXZ7HvelLECn
ny4+xTMgdmrXmV2c2wzsqTBxT83G7ePHDs62Dh
xJBjWQgAEOKBCUIkahBx0vcyRgJSDam5eQc6b+
TZV9kJXAI8jaaAtGOVL74fFO9iLIFLNl/Yjeuj
Ex7ji7l4+GBWb1QA/VRy2dc6YZY73ioygjQvlY
IUycSTmme6D0anrJdv9z9EJnCJ6Dmo/G3kcWLE
zjKHsoP7AgltRIaiQHJDV0ABQIShF72BPiv68t
uSkNWHF0R1F1+6L+/dQ+0e14fAhERVcU7KuoB/
seeeNNldBCICptK0XVVdTmDcQ+/BF1MySoSl1P
G1VdRE2kY/hpqDshEBXdTvCrKGD//yhFXw6FQF
TaOgp+FRV1CA3ClkYhEBXdjV1F9VJLYGw3CoHY
SVdT5AJ4wAMe8IAHPBu89g+1jx5nk9jsmYN5Od
vFA+lTaE2MB/28Z3ueeKGwBJpWFNF1djb8Zf+X
VjT4pLm9mLFWFpDWFBXAZJrF5yVYvcYrm42DiX
fcZroQpezY4YP5cFfO9piUHC+tH0B8z6UFe1Z+
m6sTZbi05rXMscsgw8Vt+wXekPUUGS4V7xOi5W
Imw3kjcLaX1f8I4TxaPKDO9IBwXvXOxXZXBzJ4
LniABwSAO7iDO3iAeyy+xPV0yO9puSlOyK+yon
OgKJhkF3QmWd1MyRtGEv2NqlFeiyVPi7yLGphi
Rj6ZhRtAerKW2A0xLAq6JSdyiMLpkbHed4YtAr
fd0rD2avDRXLNgWfchn7T0rnhFMdPMrL1yDN7d
tG+izWp1UCMw1bzJGdJYyKPwwnsJcjcgSZtHcB
s8yfvxUMR3eYO1g2RqnheyslMn4HiNnR8TE7gS
qFpt6FrUC8iQpoFLMlywBJsQm9TRh+RxR0eHl9
2dJ1MLQWrNoOBrcgvOSMeG89p/Ne+Q72i1KOud
4A1bEU2R5dK0w0DwL2upT9spf7wDtqrCeUeqAk
pQgzqMQWIMgIFNUYNA8advUeR7WLMA1oQAJrcS
UtSI+zexMU64vAgSbIMfnN+ykgMIT1AFgttptI
7O3GVgYp/85yiZ3+cSVKkIrY0dyswSLIQFhAGq
nTnwhChfBgsLfJET/MRPsSGFC6SCPHm4jGD/n2
mjx6E70Qg6olj3AlHUkziFc8AXglTIl/TuXAUD
Rh4hRuGPeAIVdsROkS+pKvgsI31yrnS9jsfTpn
oRKldKl0YL5DrxnsL4jHXlNEFnwAhT6MwYAAUi
QASnDIu/iNkVCMgJ40Zp9QT6S1LQrutUVCihlm
qTtwp2JabkKtpno09SZC4UTvQEuaS94xpEKvrR
ceezhUoCG7hcOcigQhKSkIQk2fEOwe0mKSzQsD
GdnV+UYbweD+n2hSO/593WBtUbzWYdrgsEyFaE
Rg3Nuov1VqtFzQCpwb0dU7MOVA6HIbJm+ljHjM
lJ2xJ5CytHyB/8VGBvmzApGY5xN2gAgayGWrFb
QwvmJn4ukV5/KALBFwEEoNZev7cjgYgCv0+qlN
oLBPiEQZBWwmaVWOvxWByJLEw4no373W6vZ9LA
IH/4sP+8xajTaTRqheQwpZuaOJVILSsV87lUNY
1MxytcM2dr7EdxiiLwZEPspGpoGyRoo1E3VDtI
CUn7jx5vNhvuprhQDbaxvyF33+cffpKJ8fY7pN
4yAaw2XMW6eRonbzNIo8cFFgYWKGAS32xMMzhN
x43i2IvAeuQthX2FLY+RtyWxIBm1v3Ws62J4iq
1QxVaWy7CjS6b7n2x+w+d/qwBcVGWVh37YFAQs
BB9EUOh8cWPFZYFXJkKR7cL/l4KTdTj2Zj4N+k
Kqvfo7hz9tZ+dacRShi/r+atjwdPvVdU3AqXLc
NBxmIFI3svn/seO4itINULdv05fz+9bkXdf2VC
WwxpQTRJph4GFIPMktD79QJQi1fiIVnpTXlSXM
v12+IKNpJrziRV7A2POD1sojLxjDOI9izg6hIh
BV64+qsXOvZlSggAuS6M8fXt2yczarusJlM5ar
YbL4Y5gNk+Z7cKhUUSTK25ztcriTAzRVVZY3sW
+9z+ui2TuRVXAfpLykRXc3BvuLm6knSe7fp6Hb
Vnat1Ig/Hg7GFY90ZRt64vAAMYICLGxsbILkfO
srLkaz00Ow6/za9eWv32A1eEhAa0UqN2rkAjab
r9DS0RPGThBgNgOruaH3JHzc/sVfutFAIhEzeW
Zma6QQDYWoW+Dh5Kya6ZPVOFFHAWFac1gNUrNy
Dsxlw9LUcp/UqF3Ff61ti6V13A2uc6MIvI7h4I
lGF8W6vkNwbQ80LWQIn+TamiBoLS8FKX6KPO/F
VVVGPgK2W5+jYQ6aOUwt79ii+3Bh1a46o2hbml
ZynPd+HZ/YIjNtB8d8ch0m61j+VQOlSkmcUMpo
9ew6xNjJgVst+OQDubVHjbg551XiXdVwNzn4rv
bz6joPutWHCHh3K0kBXbruvch9dAyNqVXwxN9c
996V1923PArU14bIhGz1IIRVWbZfLtc6+WUy+i
bifddUJRquK2V/RFfRZ1IXVx2mbHw2HiUPX4U+
f1ZWdUtdSWI7xUi8lraKK9j2r/v/fn1p1jHz7f
wxLkRmRdWmRMMVRTUaMQ/zUYUqVJPqo2Nm+hhU
W2dUDFLyWmsIhiAblJrQcAeEMXhgLAYesWJm4b
xw/a/qeX3EaPcnMrF8qdnME55eAwJxu2iCOrpa
6CmbiNS0+XwQrkTD0waVENlvakI3UE3Ta1qrm1
52eQqdzry12+SoricGhswmgKl2LZ/eYE+62qRh
NhWjKV7+t3moqfCkcUFHj58YRl09mNX1xMBA2n
hk/hbNnn1yyQmhOOOsQICVbd+2B9IelfirGjHg
TytmtgzPCV4ueBEYurxey7KbA9qfi7ZoMapSCP
jVipktyXOzj/PEV5aL1/FoKlVyvJh1/TEzC1M1
YpJ/rZhZeeOypvUUp6nnGrrmuAnMctr1p0IVqS
q1tA/Az3ZYqlRVqVJaEpUmNVmxS67D2FGolQTS
gqqkOTk4yduE880UTmfB4hT0UxiLcjast0pNGc
zdpw5l63qcSTe77oYctUiA3KtnMym0vC4HbXhr
S/VjO+yrdGl2ALbZa2815/ECp4kjO8BXrRRUOO
oynROcBWxpiZmLk+DVpQpZTQGcfLtwpdVdo82e
uNSXPi/8GLke71A9Ln/KcuzjSUvAAYHKXt/cGi
KazGXJ3z66rQHA6sG9nDiBfuUMq5DlcAH6TaVp
YnC7q7pH4Ia8L20PkZALStnav3rylppWIfzDsF
rWpVQ+1i9DNPzWVvbzvoWOnzrR7Xmjky0/UPfK
SuImcjOuDdqTkfgc5jnUnmI3gGXvU/7J0iQZ1z
LpLbT1pBasD4ksfU4z3GYCBM6CzAKIoKy5qpv/
adXQJDUc2uar2hAbo41PNZPNk/x/CBS6iV2MTt
eWc5NVMhZsrek9ki8EVVtpNbULwrw4F5smOjz5
b/44JicM80miNSEgAF0boQpHTj2uHYNoUjXQZt
UqC0oEJGhK3BhW0Q0MzT8WBhyXjcOJqIPLBc5j
TY4JjL1JMSS4YPWgr1kh7YQQ7RxgeSTGmLt87c
7Evs6xsomrr+ojweYl7rZCo+WaYoq8ZDvLc0Tv
J0qAuSXXxc9xKelBnyHaUH0OPvoewZq4C/typI
rbOnpZgwwpp5HDGnLiLs8Z9lJlQ8ZA+HP+uSEn
ab5c9pUll/bIRkOMyx8THyIgRWIFAHJFcBehoZ
IQoBYQ9qGhIoNPgcUVG3wZvL42BVcJv3qMcFwI
P3GX52Rbp1hpA+zPVdqxgz0SnGlRC2ML7Ci0gp
vsoXqgOaRjmiDu8t6ugrZlbF4lOXZBHQ4Yb6v1
U5WgCabrJXqJAi+FtMm55mX+jGCjZpxwjpZC1D
3f1cjvyh2KKTOdnsYByJ8eVo9oipp6Lpl7Vmqr
anqsZsNus2xtjmOXrTCzEa0fN2GXxBvKY90VXJ
vNN8UXqwPDt0zcw/t+h0/A/yQs9iGweDxUXkQO
IGY/v5bpbtnJyk61udbaM8DtPw6LA4qnqxsqtd
EPxnM4LWlTu44VTClpvuU8xcVBHmfiHt7/rGDK
HLLG8VhbkPrsgO9hqv1TxSaYWcKqJxAYyIWHvN
7aUf3oZc7xKDfHlyBZBbMtrzWg8HO63FxfJlgn
06bTCsWwTtKCiupzbta/ri3qLBhbxcyGdVa/wZ
iMAgMtV2aZMWwokCFSBXPC+3VmzTS3EiComNhK
DAYvLPrWBeU13qe0zVSl5lisdFnizgVkQIGgqK
oShGVx+wP1ulwOJ59O07MS4r88l/ZvPK7f7sNR
Klir9gJ1Sun0NAsIfBOlgrVWaAjwgHwiLQ8zGi
ngEp+OuOczRIG9F4PB84KDOtuoDHBJsY5x5+zm
SgFXMi8slGp1jXWQCdkwCSZBDmRBDmQrcF825Y
zxYiIggz5NRI1yD3rlgLiz36AV7hXnF/ozgrqq
gocL4s6mBrUMAmu9ssmrccr2Gf8Rd+L1KehZRE
u5bwPizn2g8mU1bGpoe1sNitlQdmpnuE4F44IR
zVdqPCDu9NYqYfHeFoROAgc0bhLPsRYtdtqlVZ
NWLQIUwv/2sxRRlTJoRUk1WiIkXEEVEyHkxHFH
rIIa5Ydo+/e+wvthQmhB3JvjHIfsqVydU7nkMk
W8U6iiWqqcWRfm8XhcZrmIcaB7uaerWepn0vgs
frXQsAsLpFKVWgiJdwqVZEsVTGtnOsdwb6bWKg
X/WWpMOPARIEIYO1J4wHltIoK5+2JLvFOsmltB
Jsq++OyHkCaVRJahRNmwDMMXyhXKj3inWAW4gh
Ui/298IQ0XFGS5pYmipgXaeHGP5EVlrXULDgiV
jCsYJIbvfTQWJanmNIW1myjK2y6Gnp80MLIg3i
lWYa4gIxCh8vOeScWBF6MiHalUafHtwmYvVSqz
doEjVYAVHDo++ShNu0ercCQOxtth1pBLLNS5xq
rLevI5NWEC3oEuz4DXfgS7tAhWlRhp5uNgda43
Gb5rYrg5he5ceFvtH0ncRZAHBFFUNAcXRZcn0l
XL2gm5q/4hwvLFF0n23VS6G6cFoSs80/tPffHu
r3kxnHDbfzor1D1K+x/mO+sfmMKO3/mEx5O2EA
OelP1VS3uIKBIX4e0gmyoA/J9olfVE8cgscZGx
HInLrHd1aT8Mrva9IMrujg6NAogJ44BrRWcFLi
n2LeY768fgP+Jule6jOr8zgPfUY7IeDR7Zcu9b
pxpflGhf0MLSeiaOq8nlun2b1/XDh4w9fToYsy
Eht+HEMUYmYW5DQrHXWGuAD6JE/pFfu2R7Iyt6
88+tLLY9/xxCbopKiqmXl2jjDJqPyL1R2aR072
ttrTPmVTfJl85iYrtFR6Wlem766E6L9iM3snuO
IDq0Uv5xVRwyY8S1CvsZe21L2Cqu0glfFlJ63x
nzpLtIa2gK7QSuhUmJdoMJi/rrmJLgR6adFY9t
ROMRkNb43H1uEa0ifb4p/1+M0ik8P+RD2ESnGq
qWsJu7jGYyXWUn+3AidG0AuTte98i1g5Y+3vjo
sQWaBTAfFgmJkiUW+LDo3CzrERVY5a5GsvfVh7
SDrFjG/gb0o7V1SLApmc1SwAcW7ymdqW5NZjdv
DcMujRaWsur/5bhE8PWXwCa1NCCFLCV1pivgHM
stl1iNu+tY/UtUVV6Abdm0rKCVLzm/6B7GwZlK
idqpLQ3Zm91ace87n07Do4ABRugSb+nyOctx4S
wSEqwDBeIT2M9dQ6DFwyeedltLq2jIJjv5x0OV
dkWlWsH407LA5vfy5xlTobL4x0X987brQUl9Yf
c0hoSVVispgAxs9FW7jwC/aHxtCZ+o/yASViDr
e+T+vM5SbWdY8EHIY78kUXjq/Tm54VKrH1Ev5K
vmv5HYD1LA2koMKDCXEvr8n6KxrpU3RR2UPrdS
Epu9Rzfvo8ajom5dmIoVcepKBAyaN38IhJTHS9
CcuKM0b0nX0RxXtXPt99QWjxWJ1xV/D3wppOFL
IZf7cZdSwH3mJBLVN/rEd/7ZTKNpelDL7Z9S/2
VaF7pq8FnQCmmyIuoeMiXrgutgdddMuqdPYV4J
nc4vUU0izs6KGCEZ5ou0/yLFK2H54KwaPl0E13
axaWmCUMKkRbAroGBDqV39SYZ1/BQC/+BzDtIm
xj7IER1NDYqRoGAPGMugx4phCj1dKM3JvVEbBj
3jbAm4MJNR9Dgua6Iqlj6ifpRhV9N4+wjDU6ip
e2LdaK7CXcYR86Rgw+GwyG2N3qEk8TVLbW9scT
+2ESY0QP9i1UEAWgmFwvoZsEyNQWJQTgSP0poc
Q5PcGQG03GGuAh8sR926Zi3XBQ1McCaUYfdruf
LinkZTY9VstzaAa26M9WfA+xcLhThSVbkCEJNQ
GJ/oyrtceRoyCXly5Mvv6Q/x2HVkNAoA/U3fde
u4n4BQOB8o4y8rHtaA16SZ+29wby2PCmkHim7f
X284re3e5kZl+GvKeJr82whin/j2tZHi7e4Osd
Tdh97wsXy2Uy42fr8eQA06wr4g5/z5/eDVp09G
irY9lhU/5zdRYFeq41y5vrCm3Y9whn+ONY+rOK
Nlq/vT7WGd+KdCKLvZqunQ/Ril+ecYbhwIJGaY
+6Ck4J8+FCiKBpp23E/Oho8M24+vbzdKpAsfox
U0lO+FuoeUyRRuNN9+KGn824dXPe1SkuzY2dz+
GGVUa74d6h7W94yHWm2e8sVgjOoR/CAQ0k4gzR
lDiJfKKmhheu/x/Rv1pHHqd3USckJegcTbDYxb
ZRkt8JHbF3f0DoTvjQ5SoGCY/F3vS+pDyX2/H2
5AdkOltGikUjQy21XwEEFmPr81XE2u/hWKFeHm
RHddlGSwpK4qy0FGnctzJBTIQ1CZxsg2guKrLE
wwKgqCIL7oixLjB2CREhl2fJwiRAyt69zTvhfc
TDMJvgPntxXmDqycWBu6XFMzxTXMGbRvl6VGqw
zhP6SiA+Hk+Khf1TMgfiko5BmotMGNyOmnn48x
AyCCSBGCX9t5yTcG8LJMUctu9k+iFFlDZU9F5y
Zub15HUBxEXUHtfycpqG2jD+//t3pds19Nmcv+
ZZnPQ5RtWdaGd+UwzkjJUtPVojLu0iMkMIsZS5
DAyzyHABHyt46omJIyBXqcBwvgJ2U7MA/mwXyY
64W3al6N5OvJn+3ruiG8cDs3VrDf0dI5HNZlMt
5WjjXkHajFIo+ezOJSAxetvtgScHzGSuHW71XR
b4oAlamOu/JJ38mW2ZG3xooiSzacIkdbEZSCFm
6q7YlbAxbNZ7nujCRZiW9lvnoj52DafDSB0aEH
XGEisBwWZMMOCLPgX2JG9rrjo/VICG6p0f40Ts
bCFIH6t+ZOfzYIUOvuIRF0ESiKglaCKscs5XmI
WMWjiUQTOMWJroKIaXxYiCSOnjEGOmx1WV7Coo
VR7YotedIqZprdLn6G7A95+0yURWC8vPUQvkIm
8gTcH9//iWC/hQqSFUb3i+UBNO6Yx9y3fFe+10
CKTwhbPWRU99UQVuXd0kdhJKqtLgs2tuSqA0uB
9IBWpnIqIWcnFAcaOXBFbUlaWR0ZNre+nj2E2M
mzOVp5P3u6mqv1cWCR8wR3qaGIMIjBPUFfvjo0
Og+Cjp2NRiUiYzKhijEa6YfHaxMCxKy8NLQhMw
EIxG6Bd/O2VbY2CjNiAdPxeyU7Ua+lLidl+lpR
HeLSqCvqpui9X0JF0M1GS+IE72Ze6UTYI1d6of
Xx0N+9wA/2ElLhehnaDdT8JA2pMwjF83AwbUvz
SbAarq3RNXd124h6EZeaLlvp2isvIiyiMxQNXq
pkbTmploqtXkQnEygfnAniBe/xZAE4LCDMvOhO
Qb/uxq6PsDCbqemUl7Lyy0TOaMPvTjyTidgRMw
yy3BValtoVtbpAE2tDXjd+6ULTdW1yxjWQnOay
IWLUVC09qUolP2UoFe+zI7c3hBHdBz8p19Ln7K
ggrGIyXJHTRUkhlrp6OfdnVZAKBAwp7p4iRSdc
CVFFbGpDdJWSmsYWAe5CazGLgXYB1QdExtPEVk
IRK9zCMs8B7S6bxZRH/YO38UqTvPSQzzTqZQgu
PLRmV+uxrhXm41jiqPcmNxqm9a6KeJ+5QgoJik
VNsTFV7EI151GNqm2t2JjqpmlpdI13OkJFdYRb
Y/MvLgsGKmihhQABAhLMVMHv5X3n+qOmrCgL8S
8FMIK7bxbLK4X4u5Ko33+OpFI+SahMhjBFZZ0Y
ggL/TtGNY+Mk9nvvIlY4hS22ZGDjH1Um3kkaDf
Y58faLu2iC1B77MXriYHFDZj9NCoEIhIfioWTE
I8zDHuPkH6m1dHWJ/HsoIOORRA+BXorrQPdxUZ
sJFgsDjTpCfoiSNgsm71uohOBptGSbTGPPV3wi
uYEURsT/TZ1TIN32l7n71DniUceeTzhW3Etrv1
Ck/wQTqnhYjcFtyrkSjgteRSFN6/C8CBJC6ehx
fwulTcQ7qiQa4y/dRxDEnSW/KCLWxV/rChkRlN
SpCFbNBmxZJ8zjiJIs5RATnQ4g3mu9i2jNnPKi
QBFooUmCrKpDOeWfOx5uYaIe2tPwJqX5kF2KNi
plcmchMQ+eRR1mGOcNApRUXVUdPhU0C+LRlGnB
pLXQ6YI91P6GO+4k0pbhYBkZJAN8BIgT9zBgUk
JPxBbMAA8vbDCUPzf5vWLtfvF9LXsRFW4U006T
FNSsZOYOkdLwcZEVbhTTVJMUnG8J6tHaHVwbDU
VYuFFMa+25uiBrPMrzg/ws3CjGq/Ys5mpNJkol
pmALN5ZXiS3erRK+nQaejc5lQT3DvK5JXZpKFn
fhRnlKLRYoVLIkoUKFClXa06HQf4RPcq9J58Xb
mPG0LT3X5X5gZf2pXtDWb3IxzccJIP9xykSjSZ
ewmC4BuJjm49tmeauLHQnhR1Ei9VW9AGiaJv3G
wxCQiKV6bAYRF9PMvMJ6JiZgdHWkruN9voZm8v
nqmZiA3CmvFToQy8U0M3+unokJyDTTabC8z4Wb
IyccV0LNjSR5c0Pig7jhJEkyf00EkgeGYsVL5S
E5z6wQe86ZFPlZ7fSFAOnbE3+OcPSN+i/Oyccd
iyj53VR8ZsgQ695aAIxZsYhFOAE6CSj1WTxVLs
/njSZ104/CzR44M0rPdeFDIggByu25oed4qlMU
DLOsBxWic6I8r14AIOD34WLkdOTDklJVqoNvlb
His3DtMBYMi8ZWMoo7XigPSbstSRim6+SJJFcl
2wHRVKJdu3tBTv9vXgp+N/IGv4MY62Gz/4gZlh
q/Xwh89k2sh01oT4KERhwrf2ZZfASQ1wAe3j2g
77MogLxo8wxO2EsEkNdG7TvLQ6/I69ZW3qqIER
3QMthzYMOGDRvp8/vlnjX4ulNGiAirZrbbf38L
nBRCOIlX/2yxuOcy8psVcO29lTqlHnW6PKEkda
asFp7MZWa0PTTgXpweKy+Re9mg5zGXvAr1eYlA
OD4uFokkchplpk+rAHB54yzX91te6mHH4GDTCR
lpgnOJNpoT7ssMl2uSjgGTkEkidQAEZp7YY3TM
VieEDJdYSc5lBa9LoiObSteulaideHRbUP+r9B
f/ffQlncInH/3z8p44B+H8/TOwSISSOkbX72dI
O+Hv29jDGPHJ5r8RjPswnt8PwtxavvnEBJKMlN
Ei11Jdl9pf0juLqrhbl5ewuqVpxKe30g16POR3
zzUPx85eZjL3wQxGwELWGAAF4vczAnvr42uvGH
6OKG/6OXaePbWSLSeIsoLQp1//8y9dlwVMI0dT
3wJZIcSn9QVxb/p8wdTs1UZy4Pd2KFO+3kgRdG
qrNxj0YlrlHvdPB7MMKpVGq9HodHrDojeNpDGY
DAaDTqPd8E36SaGEhQIBrwcEPYApoJbigYIqWu
qxGEU5iXHSbWlkMVrKo0nKSrVkg0l6KiAFoD2W
js3N0qBFRugQo/owuuMlX8Drls0EonHO7Qqu0+
gMJmsy6GxyuG1pptY58Cl9XT2F3otpkYnJAIB/
noTWQABfb+mG1WqJlqq1HtRc3HgxonsvtBKW+s
/ehWFk7xkBo9qn2cFNeCkaRclAiOJZEJqynJPH
8WaLgPBWI84Cn4Cj1GPTrOl4PBr21HYawNM6xW
5u0Y/v5xV8q3tQlRgiWtaMKpZYmg5UmawoRpXz
SgWJxjn3hcO9AB1A4r9wQzWyjJFCa6jkb/48BJ
bYlw5+T/ig/mBRvZhOhktLTdm9Bgwjww8sn0Q0
fp7cQL1KqpbamM64h1GNOs2EtCZ6otmtCc6beg
b8N02bzjUTgpap6Q4AyrOmKn4vphlRTUGKQbw2
tu7OqmcLDWkayppCEWZnPceQeFkWKBSJ4EJ3Q/
uep0xC8znGRK9Hf+tyaSt9PH9bAqF+i82fn0u/
KpKmpbrQvtNuWwtnW2yt3/CGcYwwrmuEshOMKP
S8BelcoiisgKKEKS0V8GQNGHqt3mE4w3Cy6WP7
qLPIcMQRBO7u5hmDyfzJqAe04ApuoAENaECzER
c+Ofu/f/32tjtF/2N28OsjMK3AcppqKyZ//z/U
0l7nfmfiL/w7+Z+ty/91zn0d3JXAY4if000jpq
gr1ZsVPf//j8rXZSNy3L4usTpbqNQXwLXtNC04
CEAEOEDZzYgq3rG+p63jYKbI/7HAT/2UjhtY+U
QQfggC5wCYogblyMbn3vamPHRFgoRoE3RGAkcR
GU80SPXRkY0QvpmLXlajTs4S0I9EEkjxbFOYGE
HV7dF9gqB3Lm59wnM8SAuxX1ThpujeqKajn0+b
Kg2zIPZqAZ4VMniRH+c7q0gF5CAHR3AEOUhBDr
I/PJhRxHY/Ea7cyGRAQxBATlHn8kmAPCIRyn7T
Emd/plqFhxP4Hge/ZJrG5YjusAIf79PQxNnyv1
AA4BytbhiC5wHYjNTome5zRQQk+F2lVBPECaUI
IaNRRYTRActme0MFeO7qUCJlRHzjAaGXHhZTRQ
GcYBRFGHCz8hA3CjUYuVvIgB8cSymxK1ke4O4l
ARECrSsEw44Izmj//MtOjqkZmLgx0DPQV/B+H9
3+PxLd75q/qG1n7UH5A6oz74uqRE1WEoBW+CE9
7RdhjScxLxZVifqqxBGteNzx+vEIE8qiKlEjba
sVTa1oW2aPQ4uqRM2uzeHT+715u62LaiLN+od4
ViPqd4MXxbaoSsQxJauFt72Hs4t4uKhKrkOWAS
4EEOUWqV5XXQQA/wP6N09j/gmDijsfB44Hk5jB
x0bfsILICjOrhMfj1etXkcEf/GckVfQzUY5A+W
sPwlWE+B96cAl8HMXJfDAzWA9WCeS9Cy9eeC4m
/MIu1ymuu7s6KAjNRNEj+RCxIWnu/mQvk/Brux
xS3BfOXY2qZxNFm+TRIQlsqEO9Y1wT3cYytz+d
dj0p1L17Hwvs+qluS7sl4xz1NecV7xrWXTc8qo
DSV0VpU/hlKQMuCnHPc5XuBGOS+Ef5u1mJ2WoS
M8yYGrUMfKku3edtlHvYM5kWiuIlseobMNLT1T
DyoQ2qoUNQn6QOKXBenx29TVTrUAnooWvKIo43
4klWx9LSmDVUjYwV7lN0nQ6GMy9rOKMasrytOk
LkwfPfXw3f1jD3k6VgNMg7MmYu6r6DppU60GCt
KaHBdWoNqNS6jMBicGwNa+VRZ04qLh/pecwOQl
/L6p9pkIBgxMVXTWJozJRShz9ebc2r4yCoccBo
dig/CpsAIGcFU6lM2iDhWmKM0DoUekpnbYTwiE
BkkbyRgiTX6FHrNoHnSKXreZoaFAU4BvXpMhPp
WVmOKCZFJhEjPA/VqWUanlahGm45ntJvrGq3qJ
odvYO8lGoLdnTXasL3Wz7Ml5qhZvwWTBhnh6+L
Tg8ME2JnhriXHKie8algCYVLKx2tqFu3vtqZqW
XdNF1r2BO7a63dA6F7oKxIXT9uSRPP9oRfhKIs
yckmU4u49BZMDXKaaZ1C4XantKCsC3K0anufHj
xX2wmOctdakUx8IqULQ46q02a7GUWl76almfU1
9MwgZ9IKqst18kd/MZ5zYDbSDnV5WJ+pu/anbF
WYMfUN4/A8JWaYoUSJEiU7V41X0m/VpfY9UxGA
rvneVBXh3l23SAGFnhLpJicLUXLKaONGT0xsQC
oo9JQwPDHZ+Cw3gVAQYEC3FCGh0FNSCWquFZXq
tCuKI3mh0FPCeTVTUlN1xGZTFR0KPeW1yxGgqr
8ol0wpotBTZnJkqapRPJcQKAo99Ypw2WzD+nMa
7NocXLmCuynxTfgEgBqFrlW9z+7auasaan4gjs
IiEbRAuBcjW6Xk0FmOPMasZqXQLV3wvIB5VA7Z
YNQa12tYQavj+VEmmayYKbirnbm3VhnmWC75ZK
l6Q4RSxdwhkXoTu4zShmGt5ltrj/nmm2d+Ggnh
blkyGOr1dBeJqTGWXhn5V6OkyAR+MximKIwSYn
9bErkKe/F0en6Z/2x7neHmiRvA54JXEIGqFcdV
tam0OpVlo5kRipQDAh53/zxXKFk0uPNpawRRFW
w1DIQIpl1PyTjDHWSlkBoEF7tWDdQKT4FgxExF
fSO/aKquN5pbvRml2em0C3HCaNDrVGKeF9UozU
fQKI0Q8SjwbM22tNbgQHqn+hgOhMAO07A44ZK4
A8WwfvPmRIVYvcKGC0PC5pKAHx8PVKzNg1/LT9
2WgeUR9GhLK0Eyc3imRYx4x0yhTRPzkGMOOrSW
ZIre0nOx/DXLxpVT6YV1i+ozX5mXvSW2Ba6t3k
gqTrrx84m7pX6ohE/mSmYmrL0iKLf4MYbQlZ3P
5osCwNzPF21eD0qFKvq9Zs8YTz6LNn16GwZaLr
KXrcpkjBLUdhp5rJgc28SBihOusZqWLnvmZpVx
Sur+FPxen4IRZQyQdYTzJe5w5s1U+4gMciQiRD
fIbN8dT5iRsSIztdLEFXJ8vElORayuxKXTELTj
0tp5L7EZ9JhB73jlTccUS1DHMe6qjCBNKKGmic
eLQepOlF4ohbkjPL+UVS4dbWT4CixaaSRDcTOZ
6gRpYSWTfsk8A8E49iSpdYWyNcfYFPzo5EbWca
kEJscxow3nBZTw6urxBR2Vi16NvNC4g2l8zDbD
St93czIcjlUz3KvldCnzP9UpAegvKOsMHKXYGu
m2VtLgMLq2VkRd2AGhmt9dZ5Yq2qmVrSslzH3a
yBasIRstivNL0FUU7MFFuGOQDSOf1NSJEHe5mf
3+5nQ0nVd93wtS1haiTMv8sc24T8jk5maqbjKK
QkteppTZOmYxXwUiuRZ5GAIb6CcpWww2XBT61l
Pqoww+PMWl8RJCJxpoKCq7iTr1mIumxaf5yVey
YJBle1HkmJaLBwYDo8yubps7UZMX+m6WufUrGX
NgbInFqRoTSsZ1ZT3zFQFdpdbYoD6duW5PO9Ad
SOpZ3UBPOR9WwGb4E1bAMlie8xX74VK8fYHuIl
BuPzPdKfLG24QjEsrhHqw+SAyLbDdaiOwa9CE6
sg9PTQDhZqg3Nnd4oq95aYn+toCVdiVLTdOpM1
rTIoTK4eB+yyioNCKpIpXyoXIfq7LA/Qss3QzH
LY1ZKZMwy55GA/qEaWs/W1otbesYenUQcVdKBA
ZLYR3shEOwDtbB2pyvG4gH19F/bh6gYyZEu0bJ
ItnAX/tj86Di81tSqGUbN3FD2+3/BbP+U05w5s
1CeHqmKAG6Tmp69UsZ3pj0Azs0xYsmaqO/Syu2
c8EcXuhfA98bc/fBHZ8HGLcfs5qmelDY7m21tG
M1Pu+HWXBsMfI2l6yln7XbwWJBltsK7SOeQ67R
8yp86eCFJJN/aZg2uuqo0sxrzvjChfpK2AX/nl
jrvQLpEXf0iXyiZh/zrk4Jk1+3rmuMx6p6OBxe
S6JeDycX8AkUYB8/UXvRAUH2sdYPIjgxh0u9/T
9g6x5i6vXF4oVhTFGJA2ux3t8IeQJqZ67ks8p1
Hw+X3dqZwkmIFY5CIg1JQzceGwShaTiu5QIJSU
O3fh43DJr2qsgKIXhmWHyF5fCjvu/EWe79tz96
UIgPeFcf2X1B35PLwVMqYfVm4OKzZZratPe1rZ
MThqDnA94PSJjkm7ypfG07p2gKkN5m7KmVXcx0
q6RtlErQlZHtqYPK3aJzZW6jreqSK+di6/00Mu
J7Q4zXhrofly3Ta+9Ke+EvBxx233777a/6Ab3G
n+6iZSGtUzmm6WNq4rrMlLjIZt+um5aPcWlfya
SUrI9zLS98JHAMm04Q9cwocJsVd6l06OuIAl/Z
UWsg55cQSWjahnzBIA71macF2p4at54vx9zbCD
nNYDLqNaPJXLnPd7HSmzeQLo5T1NTn47JpzmY6
m6uNz2UL05OFb3pCUfqDNSR/jCS68qcUodvHlE
gAhRpMCVnDZ0fYy5xyeDGPeTmYU0bX9xPVslkQ
3cM2HCRMvuGXnpXZEwrBF4ghI2uqN5WOyFlC8R
Rq77ss4LmUrdrx3FTeXqY7ig6//bo0ZaakvZhn
Ug5mSUCgDOC2oy0ON1EV0NZorppp+O13esBsSg
pMWjJsslI0fSbQvSOpuQqKpTKvOg3OMehX76Gd
OLqHbTiGm/U/5P6P3xJVnryvjIL4GULluJzKiu
xOEMKfyNgUg/hG/YT9VW+MpI0uVuGYe6NuPnGU
1uyJJCLpnCynEQemgfgcEvOm+/ID6JudffBruC
QOfpFlqPrJJcjsH6MkCRiU3wpMO6w2sViic3gT
sxfLcN2zd4UcIB6nxK8vM59EaiQjWWnWresVPi
m5kcOfPWdxyhghbEO1MkkaENLWXMhpWKHceMyI
UtEQa3RG7Jh7UJmFwqkpOW26OXrfHMeUqhSKXo
WPXC4mnQp8o/I0sDiVHOc5xu3ZlgQ7pHPpLEsV
dqYcQ/ROtaNiI3Rvs9G4eNau8WVUpb/i/Xq52z
kAsakhoMBzQ/bOvxrNQGva6KFCmvMh82RtXSSx
5zpRjN6+sZH6EEmEjUWhQ4BRWOZnZ47Yjge4xh
Ew+BoEYBcW8FtjABeCIvnDAk6hG8o0R73ND947
kFIJPEy1z1qZ8H/67H2/uf3FPvIfcE0rhezp//
tJ9s3O24/8v/7tRt9FKfB/J+R1feX0mS89KYCP
o7ycuzE/A52S/hfTTj8Ngg3/opII+THnVeuvyr
70Sl4uPvLQilnbSflyAYbSNM9Ba+290uvb5wxC
Jzr8IVo30jnKFBsCMfyXlm1XFR4Ix3FO1pGUCi
nKj7gwk2kZONCq0cCRVoVAuE4o6gFRzNGhAv7i
rtHqJP2xUgGeh3cOxEHE3DyB5NHfdHbRAdtJ5P
pZazsuRepTkENMOENp1YweHk9SrW13ZayX04Bj
SXWwT9TCbz/nPhhBx6ti5lGO1p87R/xbmxRXdH
dbGmpi2OlypV4W2/PpqMAZ2SilChVLaYq5tuuc
CX7IX0OgztF1c3c0fGZUQfqzGl3/5Svl012yTd
LSMd9jjv5OlnavSrCTodU/8wwGQ0GQ2op5oxVD
JKKIDdHeUSFu6SaH11nsG26q3DoSUQGK4jh69p
jJYj3URiiQF9FysNJDgcvv1JlaCAdvKoPl9e5r
OkW7f2lWZmhg20bqBtsk2IiOACfBQFGYwiS1ln
pQnudBKgFfQMjwQ2RwsirSPTyhrTnMMzeZNNvD
/aA2mf6jFbI+cEiLPK+gSWDastraygl3Um76bN
9KGWrzZZ7CVTeLlSGFQaquupIdYjPkjLYDcW6q
LLb2kahgUX3lfXZ1e+lGdF3O/VFct911qpCSbG
0J0c9PVn5+QC5wmuPb29si57DNydI1+Wq+hZub
ZPbe395KKbHDP3pRkJAyO7jH5fN4kc771q4AWL
DYOrTCRGoCBbK8bnPSeUaHT77u0GUZp004BKPr
jqkQqOBiXJY5oJ/mfbY+22wEZb7ko87xbOmBVA
6OdcwrUcRZsn/Ji/mEFBCNE7b01+ncfAAB7x6+
zIB5ksl/VDuF5VC9E6VFc6KCs9GVT4Pj5aZgV0
QdpgZ7WhCT4KtSq60aqQfeQ2joxRyqKowByma+
l0PKLUttDtV7c52M2SuHW7fSjh/xbI424ztAVY
GU/UssXENZLd698JNYNAx1t3ibaQb7A16nJ5w8
bnqo5MM3vy4+8h+kFF0S/c0G2cJOMw0JwVseXL
a1ZoePmpU0KYKCxpZLjbJOrUW5FBrlgctBr0vl
XVz5IrDumYKcyhClu9KJOZpj6bs0ZvVtRw8U9y
ol+VE+jF6oAalg+ZDHSRR5foKkbiiAnCa68swg
7XXubNb0wwOkL7/5Cnzkn0HpH6Fq2W63eoQ5rT
opxItpk2JNVQdRAk7toZYQPm9NaklW0XaKLtO8
i7Oj30FRC49dUQcWbO1Q2YVbHJ8PUxvpslTLkS
VLlizpWW4nc/n9/fyyeVs2VygW39xyUZpyxbHB
g9rsNLYFeMcrU1Zjh0djvj9Ef8N6hFCFad2pTJ
4ata90JshX0O08jeuZ1Ear31NBf0cNeykEEcdy
OIKGIbaZitQG21ZruBR4F/xGkJBEQynTNgTj2B
ctp5Num6T85cNDxxjnSyrTXtG/aq9xf7CWOihu
mhiGwps2NXeEiOan4TPbyB7VVPY6GkOWyVtsYD
yH8i0AHNpINF7LaAQC52nmsuSMYja/wgcFkFFG
2MaxO6aLhs0Is4B+eHllDiB446VUdyGNGsOpck
dbZkivJ+Bd2gBY4Qp2wMnXyrXnIi1EN2pMkKQi
pDnZkZKgmlhIY8tnaasklB9R5CGJ+GiYqfGTts
+pyGYbSQTth0RZhRsWljq0p645VPDCzWR8KPJC
2zpuMv65Z2FsLX0kMZFTSeHs9215iSbkpdWozR
UvKtRICfId9S5tnflVkE+1NHQMRSUQtpkSJSWo
57kyxKUJZ+uX+iyAc7dfHrvsBg6UdbtpzkDImk
All1Yp5R9CoiwkcQJBkrmByxOJJKvwPlpiCB6C
Cl9aRyze4al1aGZq0CQta0nNpLrkHb3UIuYXBj
wDC1QMTvs8vB5EJyLOOV57arTmH0mS5VVERERE
FMWb43zU3ZMH0pyJwtntviaqNoa2/yliIQLnay
veeg4cET8bxkJk/6O35Epon261esILaqkScy8P
ukcKDD1CuAE1dC/WRokRdeemdP3QZrU5iGCsXs
CcGIqxHSCydqBRkck2hAMBg7Gq61SksRbbuAvO
rJELeKNRcGak705/OKiFafolkznaTKus2bl5zD
W5ZrqidbRWbWrGiBEgZGiZYwTA5Zt16zEJaFGw
QenHeEtirocSRRX1Ze+kGA0xJ/pqF6s04UF+SY
Cq93VZ3TXDY3kec4hoaM8MCzct+Dh1dhdlNZUB
CARvtn0bKHE6AkNNURnREMjSez4L206uNpoPrK
ZjUNNoHUI45gqBGyoRS4FHZsRthmmA8w+02RZ4
WtGhmOocMz6C/EfYcsW1RVs3FMJp3GmgMvFUAA
jrmjXvEZSIXPVA23a7BIoJFlqAYDsoiw9D8yrG
IPK6NBL9dCmLrwqPSH+P9AjySF29OV/e6dEfK6
Il7muSGN+NbcaskUr/Dm4zAo5Vuo5NFc8RZx3W
8+mmT6BLK5Xux5Dd/YE1hRKmug5DMi1e1jSWkO
Pj1FUbYypwe0N5NsKEMCgD44TP5+rrfFqIzx2e
iolkZGStSbMlVmhufMDAdZpJ9rDk2iCofcYcqp
IvTdF7tFTK5w6rU8m4SJtMxZmLZd8Tw6dpt8Jr
rGbT1cxWzJ2MeNw+QfpjvsEdihMYa65EaJsNqZ
kbOH4n4Ha+K3i87VbIJhNuVFpDkmJkq+KUxZot
QtoaDWexUWUZZjAYOl8fFCWpIjTUjd1uW7QMhm
pzFcueJCtFrqGwirw4z/lnO46bptfKz0oTRYPL
FWcsln2ljDYwGGUzcOdTgbp3eZB+LkV2DS5XnL
dY9pVCXYcQAsfRV83Y4lt7CYpXVMYkTtgNLlec
vlj2lSRgslGWJLupDV2eMm0vxPgXEMnB4HLFSY
z53A7s71CnZdXxjtbq6qLpMiMInBQXU34pvaCM
6v8x45trnh5Lrptb8cpXCEusQWh8h2wj7AM/Cr
S4bkTqW75HaO9dbbPL//9PGGgVb0pXG8SERGL9
FvbeWhyE16iKEK1JWDWckZ7/JuyvMoVzZfBhqJ
A24hKwUi16zYLEGDfdfLC0HzN2J98fpOf+mtPE
3q+vqREgVVaWlLZ5NtokY0bfM1ln16KSWdJLgs
+jW1k7VEUxltwDFq6AtHFQ+lB/SIzwageF2Iqz
spWs2or2MIWW1p/TZC/6YNpo2EgSrKijbRZozG
sz8840e3eoxxPk+jBa8sHX7EWNj4NJVSzanKhD
l0LTtiHGv8kmjFX1VdM0us6DQ3t9pUfW3ngZ+4
gUIYtjFTXGwt5acbi7LZ9kG405PZNvJ27RrHls
UiyWDFLalxahIvdK52qm8V1G4oAX9hHhODVmdU
GRwt6WrcPzTLBKuruLchmg9v3YaORTaxOdhG+J
cZT9vezZLaaS57PnQvauQYQT2tHLpxhCbZUQXJ
fpVbUmrZ8UShq8pWTkmtUdlznE3x4ag1/OZzcH
11btoKCuOpUdLTQIgi/HynyKCgWcdj4+zu9r5R
rO72IuyR3DbZop1ptpismmmKIwUp7Czd3eIqEU
1YXabXjVCUvT5FfEEpmcpiLirfP/0zuicSdPtq
RAM2tVi/emFiPz4HujYjjJwGXJFybEMNRdnzqn
vE8BkaC4ElTKVeH9N6vC5Pbrbz6Q3KHml8+fFF
I7btv4qXbgto0jLqReC8F0Evy+7Z1rt5fL79l/
s+mIL0gpaPTV88X1e/LrC9Aje1xlyq3eFyiuFn
8cq3NM5KITX/VqQ0QZRreG4bszcfOC3FncehXb
mqw1PNYE33ZYTa3pZSMWRqP5n+G4D5fy3zM4vC
7GLebfqal207WPI3mNyseG8lsnVulzyu8omg0U
3kXCq9XXh384hEX2rD4MLanttkaVC3QxIZqSFV
+yFOEiMPcHKl3pKxt50Y4PBd3fV2wPOgRLaocK
eqgsNxt8nLG5wj7UpHN5qBjFcdGChgLMm1daW0
DpShdNhUadap5ZoCKMRq1OSGnF6kZtJJAn2D4b
ABLuS8KpjzEnBe1MQDMAInCrhLnxeTgMmaFswY
+Gp4ZiBNOlac1yHH9/mCICpVKM9QRoWp5mm7LG
aGq8ZMglHgSQuYtFmZdWFyb5sFzCTNRQrE5kMy
/LwR1Etq4fr+ryvyvmSk42zZeNQeOOG2xb12bI
0vS66TZCQEndznouFmGxCIXK0VxV2jiPnNFS8O
KJBDSsuQJEFrAZW4YGnRxXsVoAoCktndxoAg3I
9JGUF5TSei3sd8zn5NAtF0xNmMKG75geGTlxOa
l7/G101d6UJNeSuaK2nLYeE4y5ClVuO3MueKmi
QzRQ9MOeGxDnms5BDCHMVoU5nHDSvHzEPM4qXI
QUpZAKIq9SfUrGjm1293fn3c2b81kgaHpqyVWN
SwYiR7IHflyKWjP42/ecWy2NgFoRq5fcmHOe3L
5bGMhcr5729T0iPhSjWqzDzg8aRyTixHHicoLt
5TA/qE/BTXlNcf75/P9ICYjrmmKY/5/xafmj1y
s0+OUyXvw38LG4a231GYI8ea78WWR//uyD9Q6m
XnSa5jldvSZwEbVqRt/wKkmA8NtRHDOp1cvf2i
2eIa+rtEYb5qYj4oMnWtsOiZUPP5iVBVe1XVnY
7kn6FeWwESnq6n7CN1ftBsEsnjYYGBLweplt+O
i6dtvaY8otjvDigIKkqGkcUiDUXeFa3Rgq8qpb
WBqWOivu6iUuz5cwm7xeUffBUryLgRo3H1g4Sp
3j+Vx9QYAEOQ6ZbEFiEy4tgmaVMG+sJEOHPNgR
tjfMaBu2btIHM5doMMa79VVMl5y5Ujfv/y/ylk
uXUzP07yVOj1/yFPqHdc7bYq0OiGDVKgk6Mm+S
mZXa3JgitDq+lOq6rPsGza5F9Bin3LA/3Ch7v1
GOD4VleaCTrsEuGhtAfelAB6TNvZm6JofsaFwE
p+M1wbteNXy+bO8dLY9FprzKvtJ3LPe0vbx/dS
6VPd7t5/6aF+Oml/4HQjCozkTXll3gqtYJwREo
gnZea0M35rGRuykVgk9HGn5M17DOmB9CrywjI/
zEH1oRk9Nn0LADYLejnlx1e5uUJB4Dt5xUedpU
OXlZ+d1bxQHO24gTvHm3IequWHh19bSgWtsDm7
QTT4opW976aFvSL3PYRsQtrKYDgPO4Y3xVl1zR
sKJOSMXRhCrccT/qzX0Iku1u7RK9z15uiHWewq
/2fcIwG37yTjbFT4Wn2axG7+0JKnBC40ZlmM2T
g4Da1eCIYZvFDLKgBEYwgArwUAGextFRJDMvXI
w2HaKME+hU9NrFfP/Ki5l0GkxiprJxg3d2sT4Y
h26K2Of65Wa3yWMjOL1Nup10LLOQtpxZDunkHh
N287FpKny1zNUy4KRYZHqyhkonjjJT0TLzqVmc
yoU4zw8y+VV8wpiKXu20TTjDi02JdJm9feNrIc
OGDpnymusj2WVHqdbsvGEXmyGYlQoa9SmDyiRq
aVg150UUoAfyrYHzDm6SJUWeCuSOqs/tCcK+oD
YPTl4lleLMzbLrCZmMpnlOUfsWhBtMJbUsoCBY
xqvV4dAzd5IEd0pBG4HCPZ78qtGVa7ikorV8uR
KJkSyXBLwfkhSINK3btczdIzgpazzgr5SMywI6
N2e6LF0eWQctLD/U2mAsjIM8yIdcWvmny2KsUf
d4ODUAOeBDTApa9OXg8eLzhZPKFo2CIb/2s03b
wlnCNq8HjZTllQSQ9GTyDs8URsqyWZntruRdWj
JAUTRctqTWHtCdIoy3URnC0aJ8P7L3uRncLF4R
8Y38+PHjx8KPz5LXZoi7sRzL3x2/+KsvVItqo+
yh09zPbMcihXulG5gg4FQb4Enzef0QBCH/wYRg
6XEqaLfH+xkmSogxGZbDDYmGZ0wcPzbuK1Ep+F
HIEXHcujebPysxeJRJ2P5myOd2Z2dhG5PRVsD6
By3cFkBbTKAKhdbthCiVgq04QmmkVfH5S2TBnK
TTfL2e9nmXMRltBUw/UEpeYfTmuBKq0OriQtuE
9wUvVEhF5vOV5iTnrfVyce4qQLXEKln9cBpElJ
GCMNkLPSViwJQQ2cOh9wdclls/ljEZrQvPW8Wc
w3gKbJFIdpS60wRzCbKPnxOQAgCHpYzJaF142a
qZ+4UbsFHMJdyyBTfVxHvohX3eAwtb6HZOsdIY
jUMasPdrBNU8RyaKynIXBkn27QBUfga+Br8OPw
tfg6/B1+BrC77emkPtA7CSK3Z2g2ZB634YPtLe
s1zv5Awkgp2B1Ph/2Hm6uE3oZqyUJPTSozknX7
11Qy+Qxzd0e6L9X2vel/jESOmkeNrhy7aZduW4
HxdihIfE4kVMeRV8DnmoJshXeI3Yxyrb0ocLbB
86hyQS/PX2sK6HclW9SkHwvM/yXJqohER10Dnz
zXxjWdnWBp22UOAokuIKkTiXCmEskNtO5Nswo8
3Vw14WY0YAlyChHg23nQo1ZNj2pVkZLgDmjqjb
uuLH5pCvvBfZjhGRyxtx4L9DmS1a2lJ8US7A6T
RxUZzksbWsvvcFMX3jTCP4twz8dj1b58eK4RV9
4KJQCm21cCG7cUsrOWKur6qsxtWYBbkezEsl2Y
q1PtNYyme9ulr/LQpDstHaiszbtT+IUl7PcU8T
YyK99wksh4jvQkNr+bgPaYKLvKj0KwC4XbAH2d
yjKziGNDDfbSQLQiitdAmjkhS8EKSNRV5hYTy3
lr1/x8yBjLtQ6NG6bqy1xg4DojM3ogdKdPBEnw
p1W56dx80G7HQoUZF1GpaS0NFSEGDiEpki8+KL
F+0qNKu0+IssLCdDWXReG1cXl1kY6ITA4W0pBo
c2DhbntEg7mGpzJm3eeyscuul8sv1paXLddJ82
tcEDRkQSRjNVYU05DYG8VSSWigA1w4lZeKW0fZ
EKta/rWQ5nd1/lfNOvs5VGdWGf5gjdEYuZTZu9
s3D2H2jjtGCFknPxesls/vVVqbOC8SeBGtr6aI
s+pWlDhXbNbSUWEozJ4nuD16vUzuaSplieOfNz
I0NS1s1MyrW2m95FIS9HFjw6F9v2lsmU10v47p
t9v17+nHKKybvJENI+uxiHTrkhbmjrqe2WRQCr
pHBEx2iKk9BPzMyd2en5MvO6GC6rXJRRX+ULnq
RUbi70psz91p8m9OY+S7hW+ZA6PoYLIUyP0ziZ
gRicuxGLaI1vZbA8t0Omzjc9yVk0piX53rl0Pv
1TO9gaMeyHQ3uoB54E85zlFO7FJXN50hDrqeuK
Ii+bugzC5ZP/ZQ27+sM3sNUKr9i+RpTo3fuvIj
254USHC7ORkqj0UjGot3OJ1zt0gwkL5xFauLUe
pRJSWeZnbHkuQw5d3EisFzCd8Xzy3321o+PFWx
8WvyyDP0+e4KnSfABWsE4RU6u9jDLHEj7bHoVK
qliozMcee3Z++WTEOh9dvE+lIsRxm2YaZ73QM6
VVVCtUFEtmrXM0qb5w6na55deGVgwNymFS2EuV
R0aVGTuGQe3U/XOHOogUn5ROXbnUEGkQovURIA
hBCEKQIqK03iZ1rtZUYIicxHC+JmljxwXO9QMx
PQ3wBmg86qzSjdF4xiSHXBitGZQfRBE2mMwmyR
qOerLhT/a5cCOExGMdfLFqLYJI65yTpVI2hNAb
ETLvHYvU9141iffqsBF21G/iqM/WWv3z93iFAA
hOSLGURkEme/1ole7Ow5VGHOBoddo8LSH3D1C1
sdUB18sxymcSxu8uhpFnx2MEqZ5eSPwyxFzRxR
P/dVXIFhPDUsmRj7iIq12zrQB2ayZjntFwJ088
n3xqBCkbglPJAsH7QKhI4GGhPaZSCpzQSycsKp
tU67HYdJ+sZ3XZngVAUwuup5YLNpxyxsUt6Nax
iczuyqqIMVphCwuva4VIK+xZ+OTRR3JJWZAwZ+
6pwgaaV1ZYlVojxyyhZb4EftSmoMOAIWiUVjjO
//y5wBdvgOtdUv9UwdUr+D6eknOsYC4OCfdEXY
+svmDjxJbldliT4TsNJwKOK5+J4BHjqh5rRRIk
OA2FuingfTDmn1ptvMFyhl1XhmytIScyLs94gF
O/IkCIEAECGoQc52yG0R81IJCHh+eVwPye7Btg
NUoHtm19cRWj03yOBDkRWN6P3ud6+Fv56MD1xU
fYHUFQUO/1sNV8vjC/D4JOIbuYLDoV8dKbztYg
0LupLxYnH5ye1jx46YYH+ckyUPHNYIB15DaFBM
rjya6Ez0xCUb+aG/v/9fIE69ojZLZXgb8LX/Jb
JmWqR6BTs6TD59/68Mlf/f4znTJG2Hjo8BwGDh
9EP3E53TwbaboHrXwO39OXfYtfrY/G/GxUgU10
Dp8HNkf3Vk8s70aa7rHWNYfv97cmFs+3bHA4j7
BpzOVH/YsXCdMZkhqEo1atZv6uTdmf3P+8dmin
89r6p9inuYcYRSfxE+05duHo73/7nMIIG626fh
XrX67oUtWqFduzG7uxlGf9R604wWx1Ilp1XWvL
5/kpPWJaee21Vf+xe9qs/yMg261wHt73s+BL/a
VpKb/Z6OU7xvsX4oCqu7Z/jfGYjBvXNz6FD/1Q
8TbY4KdveBkGDDd4fFGONGS4QvKL8kvJw2Bl+e
w+9wlyfAmU8cCkMRBlIrAcL4ANjbTtsIoJXCHM
Xdn//F/so9w90238xdwNcJ1a/Ml/IIA/9KG7r9
F9SPTwYWeHXtRSHBLYqdwkju97eraVsl53PaTN
x89oKs+B5MSJi7HyKYD5EsjubASI6b6EYIH6iX
oM/qxK+nsr6nObUKkc3d7Y9Ydnqjx7bYHVryBo
792lrDaDW3g/IcKZFHMQZYuDZjcVfQvCkppet4
NzeX0vOAp5PnZ3SKwaVdakRXrYvs1VVqv3pHLW
uiGyKK4KkQlzOEcglvOpNweTkaAnz3Qn9SIEXI
edTfnezjgaYsX7Z6rBEtVC0zR6UbbeLAqowZgx
gAIEKGADqD3F8EF7cNTuPjxe+wF4eJv7x3M5//
A212N3Pp/E7w4q4UrMLfCSPXF0u+imauxohMGZ
CndWdAoCdqXro+vE0VQfb3RnD29zt8W1AlwJc1
b1KpzS4cgN8miqjz3C2cPb3LwZ/B5coQqjN1jj
56sgWOU+d7jywVwBZpRkyLJiQbjoLDMJIcfgZO
bpqgL/uako3yRldLl9Eyu2jb81RPOFpF3y/UsY
uDZhehH4UacakdnGH0JBwB3wwkT/gwSwMj5lOO
K9w0XBRwnnjXwODuL7pbkKNgAJiJ3nzZO/4D8j
UlBVhVOZAFGKYPNsj3e/s48KqgBYVadfQ8J5e/
foL/wxPfz02lMVfuZDPiJUlC533w9wyWJfsvtC
3iAHBVALM4476xd+GKS/N50utglKsRTZ6P2OSS
wa8i7sdEWyfImTR1p4JEezfyxpwz/iZ2vuD7Df
p94zd4BGvTAlOLWGM32alS84OxjVDso3Dofj/f
EE32w0WoPZFAcOYoST8uANEQ9F45law+RSi2x4
rc68XO6D8I+kPl9yy+dK65hVYiUJHSJeQl/jDD
kifTIpHG3m77nsAuhmCxN1aqf4aODFqNbs6duL
OQ5kfXBHnLRJDC5/YrE8r3w1Uj/izaF1jN52V+
lGtlauX+PsfEQgVKvV5nrHEt1tTcMiAiJaEQuu
emMoyOJi0JX+yXM3nHeIEV9yr/wnbcNGPopt1w
iU0Mg0Wp+/6N73c5l1zIrlPyeM2VAzWOMM+atr
vaHVbkCuSnNcVgzEgaHZIUu8d6IYNgcywdWUse
rkeDme1Od72e2tcJ4gvissS0THscJf8lvj8Nht
1lzbc0kT23Utdbd+E3EooM1WNtwQCKKUt4dyC7
hZnmD/S4IJ9n+qH/3YrA0jMZa9EkOb4bxBqDyO
UmuvyNvX0VTYqySH08l0frnXSIbjMM4hEVVpCf
n1TtJcy/KDNuEgO8oayRrH0FBCeEzhUrUgykGs
75TVYhfy1phiVbdzTtEakFXt+ER3C/uhzE+g3R
9abpAchO5cc/kNGecUo9qrzsM05mdne6R6suRZ
T0jpb7JCUflisVy1cLn97p/0IooQpXgK9bmd/a
R4LiZFsgqmVUeM8SxM/JzUigkTtaOrczKxclIr
6YcRusGCIY5yknI/BnDO5nlMwcX4yK9+gza9at
+KFhpQ0EBd0FTkz9wfB17Gop9nVJYvBkHOS5zD
OM9RYLxFJwZmHxH0FYln/rkLQ7nWGQjFuUS1yr
kcZhmXQ4d28TDKfPCXV0YH4yjr/UmEDHee6rrp
WlJTUKlLt6zVoPQ9n10rlQiEd4T2JKeDuRKVxR
MKxROSY3RxXrurYD+Knm3GeAoTnh5XeuPp4ljN
xykTImTiCKJMezqYcyNKJNgUr2c4CW9iTAGnlq
JvBJgquht8CKJmqnHeoqtgB/Z7vco8tfjSsiSK
kqS8a5VbgsphVMAURMDMFoId6/DMklqWi6SRTh
0qwzAuq9bIkY/ZaphqnNfpKthRk2e8EWLNk9NU
xbL7WKr50EupMkal6YnAHo8MN3C2scRwUEE5Hz
H1j+RlBEbJl2qUKKPEJTvWP3RmEGQLrpVLa3It
Tp32NE3M4fmVzBIOMhpfcb5QE4atftQXeSQUi0
mtkKLohKoV1O8rem+fxq4reJ406koJpnuO9QUg
OtmC8MPYEQWMHvAC+NiDZ4wuabHeXUBE25z8+O
B194ZhzFIG/ksxh8tkYGpZ6s3QoKliGqIXBE9v
rwDgXE1ry5ACXuHVhGD3ZF0nknJaRdRV3uPom5
LhD/V4l1CRI/3hgczwdATNyxsyVEwZo1FiFLrP
ncpdBBC54B7QchnLVZrAbGlFXAaosS+BKL1z42
iC/WHCsNfOonGaG5FqBsPz7iaVJbhCto6Bs/Qy
GBoFP+66yX81OiE/NtvvO41G4aquFUQTqOI1ug
IAKgAcMNifT1doVBGrv6chQsOo65MJuNJa1gV5
P3op7M7QWbh07pBNF+8d/2POkofKb/92BKePPm
KQDLMWGukSTN46nXXM46jDnARl1F5No1yGWpZN
SuWJvGqFGhlLRsR/fyEkQGaDeWGXHSvO6kORdO
kfwLWsjIxRLgfp7EdCcvnWcFMacduaWfuJalF0
9/YzXcz9x8Aj6sC2rCT5WeZeTVphSIUgUTsb8N
qbsR2+emWRrxlQJKKgb2tKC0cc1spESUTB51jC
/B2lWJid8MOhbMeTDQlNaZlqfwVBDqZE7bixmA
Z7XoVx1TXuswqxkANjoRiywQbZkJ3SPTsiC/iO
dJi3a4w+qil7hFt28TJD3rmhZjVbRuPOvMlmH2
qVSrt6UsToUO5NyLaThS4fIUYqFr7ORJ3cJZ1y
HOfywFNmSNvZc0wzN55V+bN8uTjdEHXyfvCUPX
C3SXw2b9NePGV0oKfsETl3r4sa3erJ9Q4JkGPU
CcWQAzZFObB793s6YjtDNs08iwv8455XnxaS5B
zh3qOj16muZwvds/iz9NdwjlTkfwcWPXHgiSXL
PaWCUQNm8gndOwIagatWXi1EAFwWvZfgMQUpci
+QLXM0ek1WVT3f0PhUHhbKiKiTP8dM2Wz17M7g
4i74MNC4xO4IJArQVCSiTj78M276OFeVgyvcMt
zns75ZAhWQq2dAOoW0+2p/iNDNeERGAvkQ5dO1
HFch/UOiFhzSKSW9VuMP/aNELZ73ZtwUB27Grz
PjczwxF6dtpF8RK8PGM3o8xq2bXI2zC/yYqAW3
FjfFw2Gxm9PLDI6VGSOBNKg28llRWpOa0CXSxr
uVyKYhiL7VlKZ0o+JnThsREaX55Yx0unUL/RpB
NQXSuYyIwh6US04Xry3O0QCBZ6Km9f2oKhEMOz
98e6N7X8QeYivdkF7CuPwr9nRFRNmLIlDVcBlF
s10yIiIKvrWUyxYfOJmvVQtdxzc3YgwydaZZZb
5pJptm6jtrHDHZb+olxymGZmpaHYYRhiUQrIkg
MK/oZq7AzBGAT75nTjeMU8ithC+YiuTztMWihV
h0dLAfetNW1Dd4IyX0Vr4dv1DY8jvNCqGAzRmm
9NMDnJb9JdJ66w2F9WHaihyGFzWzcu3PTI7ChA
fKK7QZBgi/cLAnjRXFhEenECQNy0oyzTFXYuaC
uuY+98ZYjVVgaAdLTUqboppMFWeaQ32LV6pwTr
jlmSlsOBtVEFTVZ+kfgfWt8VpOKpP0M2YuaHVk
2ZQwHzGGNg9WjZCq7kx6ibnVr2mOOR0zFzT9t6
+9MON5mY9Kc9zCDV1MG6113ua5CxJb70YfeduN
bnSDG/K6l2d3jMmq+XOh85Tietll7bz3VU6bf9
ROpv+GCY53cdsOglNFRh6tXXN5bLDsyt+0n2Fb
qt/jLtVVnpD5TeB9cdEfGlqqlmWI0xi0SFuk0w
+BG3b2233FsVjMj5juoaM1MsNBJV2WdrbYRn2N
Imt73T3qYYkdEcNr0pmHnv4DRmDQWoeFyhIN7+
3Y4z2Rx27v2Ek6eZsQnQiMrPD8IiRC3fnsoZbu
WUAbHzlA7il3ortf1bWtaaLI2jKz7laVELIDbR
Mczp/gm4gSURxE1SpLY+bz8WG/x+aPznfmeYTX
eF/zWmPKmWnmWlacK/qHmwOuOUYsTav7Ue2EF5
TNlfVrghNbqfvtdhJeiyhfiNKyV1B0UxzmJKNZ
cfwlzd5FnVy6rnAZf+iyZlBnHN6bVray9+HSLA
9zjQsqeRkiVEebtIrMlKIrLnvkazBIQoVsShQU
vHLJASLI7WnFcKp97IfaqTBGRH8fl0KwIiTIBB
R47ZY2R0wQn1rRVSP9IgS+VnYaeyiV0ZDpI1e4
KLZbc1XtclOQHqlrmq1hrWcf4rZQeDM8ZmybUL
G/tt5LUjpN0OycJINrFeT5x4DDPqw805XA1GZr
unPTY3Lok5S1S7NLAt+/ni/6jX/eiJQ7v5T5Dw
uLDJVak+wzWQaE6nExo1pPzladZPB+9h09vcXV
+6qScTp2LhGzmMpMgJTo6eOX0KyOVV8S3KYNOw
t+POaUezFFhxaAxjQE+km6O3MpG5zZtKnFyZit
zh3s7XkGfmIrMYV3RZJTxbQcgfHVgE1eNMIOFV
uqLGi4Jj/ZvO/Lo7u69+DOrcGHiSMdGruVeM+n
vYysXdo0AYC5pKtAxSfvYzpWcm4dytlvEWkzDe
0glWG58+afl5bL4CmW9+XwCV+3WyWQNtlEkxtd
dUgU+Yoz6pLtfw1VNICk0kE3/kJNzj0zay2LzT
gurfUKt8zBlqOcENydJYRpvFZp3FovKk09X6qw
aTX6YtOym81+4Xq0ATreUwWjdlqwYQi6lyjFLu
IACwKGUhEm7h9oQyJT7+yk/CH1ps5CO59gIvmm
wrhjHqSoUIh60cyoYa4WHm/fGZ512bQmOR80DR
GEYmnkwuTE8Almw14e7hgWDRFHO/mf6tiHcT4h
DrhqW+o0+oz7Q5Zf0WhpDtlG/4JRb+y/jnY0fO
nQbA2BXuFiXAlIYmtpnr/UCprEYMMby03NMmW9
VI2XnXReXXCqbgrzWBChQBBNI6Jwp9qoSy1+eO
2FzNOFK4bSasR0CFHM7pnIHrK2srG6qArZCKRH
zD4VkaE8PAV5ZtrYNBQ3Ri1dlcM8rEZpGXaYAp
Vd6DClW+Z4VfznRkw5T7z7ZDHT0Vsmq1BcYp5f
khobTnZIpWDNtFHbQmrE88Gh2STOmRW26Ggccy
VqpaQ2oYO27ahsIsqKOimljXPQpR+PeOEchOCa
3mqV4QKz6dJcjJSfC0mGyk2Te57hOsgck4C4fa
pd7HnOZeuJNfBMHdGlOOeFiU5KIygzGwdrSySn
CoylEseEIq00Xepf9YzXEq6dgElAu0ZDDtQeN0
8CJ5MjsVAsV3L5zEWbLe5vF3Lpha/UQdvbbGF4
szpj4lU42BWE7SWfXyJmcNiEqCBgNlnOlezS7s
kU1xLCvYPeYnWIRQazzwKh0M+FLbosvM3fMoPB
Ygy+KwTxWe0TmbvkXoZ1TCqTXt67RuhBt4sdub
cE/biU4wcs9wx2cy13Yk6eZvIUEOe61rKUPgoM
jhjrKqF9VQg+lnWK0oN40Ul6dNu+xZj4UcnO4n
6v+BPfYc1LYU38UoEFH0JU5+67mtxYO7HGsTYH
gQoQjBetRKFn7bAw2gro2pD9wuttqyRQYoX5Hn
1GppfWmHEXNjWlHfGq1G+dAdN1rlnnmCThTXnJ
YMtHM6DGAi6wp5lF2wJ2XFwrrRyFM2wYAkxZ6E
2zJ36pJQMOQiDElkkxqTkRXxsvG6JuOIOJC2nI
Hk2w0BO17BDahqJQOnMqDZCs0KxpvLj2dhWjUN
+REt4fXxentxOh682hPr2Rmf1ciBtKF7pM4ql2
PqjU3JpdK3bOCHJhLVAY9xHP5OE+zwXpFwjmuF
KJNwHX8uSG08eP3usQLhrjIUQHe0O9QaIZ/1Ka
w6XxjWvoDU6UViqfd22gQEGSO2RR96jJeSd484
OfTPrrPe29W7Ps8vaRBAmri5ukCJeapkmbn2Wv
M8zLo9It60aPnAZP667CGYtRJtLRl5vn5eh0e/
xUET/7orcHHKF1RvJjlDT1hwtMzvi7fWm8uDll
GlVfr2i2wsTRTztk/Wct9KyWcbXSlr6MMaxfS4
/dMZjdenzIbXcsDxMMwoj+tgvbtH+GDN2wQWsV
GNIIdWWVsjdeagxHEwaOTSuGkvmmjkZkCZ8Jnj
VG9n3bHpyvTOhQQabqkQsxOqQ1OuXK1VqiDn2m
26mheWsbDo5h40C2ljWR7Uz2tWG+42BMUPNIqJ
q0uKu4LiRnWteOZJl5N1v4/+d+yuDnTfWZQTzK
DZToV1AkHLHIgvWwJNetq6q50KpqvzFWyLckJl
I+VLhpIZllZdXac3XRl65rHQ0pbbjIPtK5CLGU
c2uSJuLFeheX02E5lRT853qcLwY35H1h00Q5VJ
xQIdNqMcpyzxGd0+sWlhFpkNWFXlx5vIZfsitR
e4vES0w5YGq8VtstkCsFq3N1KRWpUmjIhHOiaq
AF4eJDEbT40zs5OcDEWrzGQEFQGBOXI+gOeYW/
L723lcwW000jWdxOpnPUfQ+yyX5G5ZaK8G/MCl
9oB+viFlnxgRgbzxB5RtOVLnvkBrIiltL3ODlg
l30YIZ+UfTIJrNOup+9M66jqXahbAV9SEUIUJS
WQKqUfBq02Au8E1TtBhGChNwsEtgSS0CpIZPko
TwXNJ9hKOD8yk6SQXpmyLQ1Y63o+q1QF5OAqO0
iuMjKPXLsZscwVUa3gco6zX5ZrXWuhCiu4fOGY
dSBEuKSpUrY35KftzSbLNxvatlSoimqmrGIpqt
VjLS0TvENQhsuZV0HV4pyyqlCzmFmpogKtDrW3
/z/513Srw/5LPpC0kiTpsvzsuO7hZu5J6vzSjn
JcTpun3riO+Zi41qF5EqFUfaNmM1hsitJevQjh
zIJl7G4TLdi72jxJGQEpwg2jvS1jVB1ZqjaKh3
jPXr0cTyZ9GyxRSh6y3IyDattPr9K6t+HxOp+M
26V2X0e+y66uejKRb/jjt9DepBaZx82V1zls1f
WbJxdV2ZscVBn6HCbO6C2jHrxga0Y0ozZaRdoG
IJnUpyq8Vqm2CDlfOc6Lj2z1R6Btx81udCLiHK
yaiijuo//mULmPg/HduFI5C3JzxQ97iqSBatbh
PrV1o3x8xITIE8ORzOo/Tiiclii+qhMeoCuLw2
UxamI8FJpc6RJElFv1mgixXsWyc8/rJgEAzh/z
XlKLJSXaztVxzsl2vucwo2f7lnEbmxCR+qZtPO
LWGplaR9HxbCLcNzZAQXd2GPR59d1xicdJkSu1
EdFqMxo+dCDlkDqW3EalyupYnYxrOBkgOHJfgI
3xQWU0nbSsTqnh4L/3lyGrTyfSWQWnwMWmYm51
5VJRBwqJvZgq6UhUO/wT9t7BGHbiYtfthD7Pgq
ZNYuXHr+2DJ2OLFAhrTE6dX87twGM9wxfyHBzw
DdsWLdYjRM1DBAfWOMrNilVMPup+ToXUtA2NoL
K2RFUR7TnDfYqKi6ke5sPOc+TORM25WlOi+8xm
Xg1FpQAQU0qFStMMV42ljc5jcdNyMao2Z3zRKH
ns8eXEuk64zPvT0GCxlVsqeSQhFtWwHB46qwgI
Hova52JpsCmBRiTd5INNasgVRWGStKb3WfHEp0
3ywZ+bwqZMGZ/K6wKWju+qh8WQxeeQhInmh073
WN4ULjufsu/PCsIFUEedaDfn8CkMRNQmm3Jsom
eJS0OhgWheSMKfzw6js5Mz84EpnMzgmPEu00sl
p1LYWi6K0rIkKxd+ut1CT6zrXFD1KaspP2LqYL
ZAjHftrDGC9ROPCMFe3lMxBYyEVP95MKs2UkAx
5wQaFg1MQl43VKCes621AbmqWkJorB1osPNDIH
lem0QiEWx2jQENo/OypDi/MMZjGKnpFbN/tuPN
1+3pm1E9W333Ypux6enJ3obA3wrsmeBogDhP8U
6oS9yFHwDlicn7/ZQ8Yv7VrSpZPeRhyXrUrwOd
OAC9YbC433ctvYjBUbSR8ZTPOZMvJzlU4Dhcu9
JdURdsVEs9LoQkNPyWKd0sogi64luhQUjAah4b
JJcyPG8LBqmz9RH+RRtWeFXDGh3yycktX7mXIG
iUIrFhiZbhRGKvuYEmyStmf5LpV7hTnvI02t1I
6DG0jtzJ2OBABZdFPb/uV7lFvnLe+6aAV2IrRE
DcC5J6CDCu/ThAcRtZ5w3r2rthf6XQHt8+bDQ6
tnkl0wap6BmfLdU7+HIp/xWeyAoNWNIbtN9ASh
1/I1U73XymxiAmhKmRY96FWqjKqs1GAjNmvCBx
9X4fdEv2MZyVUCCQB722wrlwaos6M+qjtYGZnq
86nt5FilMFtCIpmu6yyBt6CH10o84PEEuz6eWp
lZC5v5ux0mFrMvLi2cX7cV6RiZ8AnZ6FMt8X7k
EVpTX72YP5Fi5ilF9CtnNTWzNvfFk1n8jq1LBS
EidLTuo9IcHc552RBCb7qpf03VZ9il/VVIW+qa
tP8SvqYBkfwfJcQWsOTEbsyIEzzuyW2KKsK5uN
T9DCnKH4KUy2eHSFpDdnkjVtgTqUlVVEHXEudd
CJNgc1M9SYK2Db/CIjZ865MLLaonwdD64DDTLN
cyLlm0QR3qEm5bCAeCt/Fv4s/PmySIrlz4a9df
Qlr527Vcbxspou4DZV9fFVOAiXWPODQWfvWuXZ
/7dKwWYZAfGqVPqIZnIt7sfvlGYzydKm9AGfAB
BE8Mou1ObeE7ZaiL3/ES/V+jTQiD4Jc7o+jmcS
gtyLXHLL+14KRrIACkD1v4C7POjN3QU41BpgNk
u/smzQiMqgnC192f+07syv636XKE3N3VoKQNgX
2Pfw+pZQjNFX4lqioDWw+Pyq7sSUfqpSeyITY+
J6VkuBNGBRflhoec+xeHbGbMMEuiQBjpqvYryU
yb1mwmBYOo1Z1SkjU6qBvFZSiS6zBV5hUS3Znu
0BS2wKlof0RZhSrLcsCUeQvT3E7ZR96t1SBWwL
rqebsq4dMXq/gi1riW7Sw02hD0mhD1liDF1Y+d
Qek2AsGM3Qi4g6EaeFTwMLMWPKO7LwEyWQH39+
/CSFLUOoQt6Ci1WMUmLdzf1t5UgbqaADzwpG9e
ZJwv3a/p5klIXREAvRdD0qMgpd5MOY9MSejlfU
782cT6HrhmUma8R1Mb48o7mmPDXkHEzRDF/eJP
+cP0OzAe+6rUqZo804EI/oTNb+xudm9MzUA+DI
RtZ8hmPwcdEjfjZELGCKGVJcjgpe9IjO3xQlWg
cZrXZILJeDQb/Ouv8yATAVsTRuhq8peB4Iml2J
5LqOy31RtgrZYerFePLDOTyliCBA7tfQqFrTc2
QVOwWyd7oIIP3SEeZWL49XWxelty0HYYYKx7Ad
pyWZckHm8/QKxdgfpwp5wsp7G+Zzj6rqMO5sDx
+Fh584sqaNakZmmhxO/Pwfi81qhgwYq1q9eAmR
P1t/cLA8qaMcbEycjAiG7EjxrNtUXL5HUJ9BSy
JYkkR7pMLiEOaEBW1Rs8H89r936j58876XIkNg
xUAeT7HpoJP6ttabT87BCnBkr5BufaAPTg5el9
v0e86JIZ0Y/ANmSUh6AxGB+elSitRAGLRZdjqG
HPB0DelESQxYL0olEwt3a001NAb0rAP3CcRJF2
jACrGQBaMgGmIhWo8pauWP1vU/UJqTfYTxpoTT
tUuFTpKraHL445/VrJXTF9cFfOm9Uuc0uGRD81
ak00rnRyL2eD4kuVYusE4OneIiXRWgH7HIT3Nm
Vm2ZToWRrmp+BHsxnHKTZIl1KDRnRrp2nOgRaN
UNegWna5fVD4ZSlOlE91mHIufggGiIhWwYBTEQ
my0WL3anWW/p19s50s3Q7QwrioxmjlUl8vVNSl
qv8T16NSaR0NRTmpp0sgdmg1VMHwZRbLePc5JE
HrzpYnrQK+zLFMNHdMhjw3UV0zpKY3Wm18pE/r
mKZPqXeMK75TFHU5HijauYjV7aDZ1j9SWR720r
q7z7/FEwkXfj6VTVYWFDbAZ0/s0X+sv5Z2G4j8
Pf/Pfmt4y9Jb4r9xK/mf6y43dHBvs4/M1F6lTj
FYw/e0PmN/NFKol+CaN9HP5mluMYw2E4OgQtOI
HHcZ1kJzYy8M8IiuF4XlQta/GNSWCBHbVls0UI
KhfyxU9BtYOf8vJdz2+FcdSqG5SVdliZVAlRsc
EASf57d0h8BZlL2gJcKe4G7WaLYZw+RC3lYGk3
3zJSdd6XbrB20H27UoZicO4KFyC24G7SRwWJQE
Cek/CfJ6R047vQhhBs8ZdOvZm1gKkercTJmbOH
CzLIMAxaqUmXA1lJp/GdAGmslkL9dvEzim6QYo
GPkw/JrHMOy/HtgZUQW04ZFgPknZTjuavK0s0p
dVoJvJ4Td5i4HUnuBmCjx8DGKWBVxRFAMpMdAU
SQjysrnCtsIn/u+9kfzltU/bHaVx2IZQrr1c4M
k+avjT93GKZx7Omq+Y5RbSY/FOF2u/fFeUun8U
hf/tA38AmddlgyWZyBSMQiRSx72NpFm7+TCMaC
dDRdwPzAmqup6QynswUBTHxCzwEZqiVbcblUyB
dzyUS6BiCQvAVCI0izFTgrbxujKC6rzFaQGTOa
yaIxabJ4P7US/o34p6emzHpHnFF9Hvl8IZdJpz
N7W8mUTniYqpOJahUiNY7/R6goKnBwUqQznMcW
SmVSiURljAHg8lbT0rx5IJStKyBZDCM54kDJSl
USw+iiNegUbF2sYhKQMv1tzOcus6Nk24Td0Xg6
mYei/DgMC7EJSCmp6UyY4pB1wUbyy/+9qd9uNs
R8KoOD1d33yFStyeBVNj48JwuUrydgjgRrCBy8
uhSc5uj7+kLlfN88CyY8+8lZSRpzet04QmjiSZ
jj8OFsQ8xVBqMFzk1WqNn6w6EzzSPho+3/i/7p
RDJTtHsb+r0W0a+SiNIg1v1QW9c+dXwLMPBMw9
S2C/3/5gx9/SYd909P2xSp/P9EUjPrjeLFwVb6
94aZz67XSd8f4iK4euE29zYRj0wHkusMMsvHfq
vdrOj4+Z8unI3fDxiEhuzrWeYq293qJuDL2uZV
3bC8wPFzlEMJQubDCxmfUlFD/epxC/aO8lRTII
nVSpd7bhxa6lxq7W8sMyLYemHe+23ncSmS5+Di
wfAlFl0FSzd1GYCekI7M//6jkQuaJjOFl5Zv/Z
8fjV52RO+/MokfpNBhuxUEw4MhlyTE427gCFrQ
jmgHGp/+x38hS69yBohPmDeBhJC/lQsl8pdi8g
cOtOF7MGTv89piuz88BK8LoStbNAHla4nsf9hy
55Xp3jN5n06ypoXT/Z6QlIJHlJzGLoJ0r0HIl6
62nkz0pmPgASZg+FT2kgCPoIrVxEkxMaoa1Ob8
FJ8sJr4A8421e7phS73VJOHn9tG4CVV32wtRYm
EC5jTZBqosBYkgHlIjG506vRS2xkC8obrgSSH2
i72g9NGz2gXcSMEk4fHLGHSA4tUXB+l1e5oR0K
sKxN1g5AW6bB8gOrFCp9X+s2YL50RJ1m238t8Y
CsXyECgLxvXRBzLcHvIJ4r0WlM/lClCzgyYxbw
RjwCbERLFgA4HOs8FPeTp2s+n8ZJhG/XvooN+s
gPSS11L0Q92xzxC8bruBysrvZ69ppXGVK6KYar
wlGYJQKG86JtEd6+FpvVqnkQtZDJoCosMRGXyl
I9SNpKvOveT4LboAwidYz4+i0NdAgCeCbPmb2/
dHbHXnWuB3gHR9M+yPZ+7xSpiT5ynK7ZFgZnSV
TOeL+mz/W28AUITF6vQlcId4kxzneR+7SQbhBi
/xEMy0tOznI4iCOb+O0fZgtk3idsNunNvowZBm
2DHict62ahF91q3dio5pJzo6RBbYGh+mHGNcCp
YU588KTu8N8ANJwhVtmuZGgyExhiml1UaQWO0Z
ZXrVr9Md6q9tGy8rr2+nqlaEsbUGi0agO+B/zm
u37FkIKg3byHnH/HTUNvl5BrNjPdPGx4fLroJZ
kzlXEwpbstyFbsNzsDu2PJ1QMWozsolb1Go0xM
eLUHlVexOZYd4cJVECjUahUL3AwI1ziYx/vFYW
zi34n8Yf5n0e6bASHuzCJpBQrvvCgxM0ammR1q
JkQM5GfGfoMD9Fh0cm/TAwE1YghWO80xuwGgZX
PDiP1CqLC6d2ZzAIbPs/XtZqNZIMrZCxcdMZDG
Z7y/dHxGViM0iw4VYSmHpRO5vlBXBJAB2j0GW5
IB3yEDNHqAAM4EwybIE3eoC8V5Zj3M0ZnRxq3W
ZwgXA/NieIkMkSicaAhrq56iZXzb2H3vLzeLSa
jlNnBjTU1s3QKcn9uru12lAok2kMaKjLm8EEk6
7VzBwM6NT9zWAKlHVct8Ed5icYDNSpLZxlmVBn
y2Ps6CE0BurUKc6wTLB1l3YdV/kqDQbqER1ksM
EGP7Vtn+zYWb6t7mdl//WD3ymJ8QdBcDPJmr+b
f+wH9gD6f4g3X/+ilv9jw5+8av2J6OdrVfI7zI
9bpn+W/Tu+n5mu4uTQ7dmE0Ze653WQJ5s2e1bc
nQ5XnJhArsRbpr37iqL7Q3iwx+s9c5XGJE4myi
H730aZPyEPGhSMAfC7K8nkPQW4erf87JfwnJkw
WxOrhBaEjyE/wu7ozFanJ/IzWSCzIPXFqk2cXb
VoMX3A4kXuAmrh4bfhgFqx56Q/x6RzMyPWlalT
R+ZvhQSaKUA7ldGkwvO+iNJ8GHcDU6EKDflgtt
uVQaDc3khWiDt+AkOlkxftUzK4qPW7RBr3nU6v
m+lRBcQjnhekFOmHwCmiTlcu77itgjEdVTMhG4
55qql3IKWmvdsmJWffiVMio6HltHbiy77uuNVO
UWApL56jhaxlRxwfmGgVBMKTuHoMPzBMn+NS0n
HrYduC75DoukFbjVeyVVxJuZtWPiMBDjeMoHe0
TNTsCm0H1aXH1nRuHcboayldC48fu2Rm/XvFAF
8a7DTTN8MAv6xbjrtv71pXlm6xmNbBCoYHV7b9
pZIs8bQpm9pJ0rc3IYAVWnWYFYegd7fonMAzjY
6jh8cL1TyIRRm01azakQMOxWNbPWvfSYxcioya
we2gra085IXcNF1LaCP1ARIk4ZmG/Sg9zYtdun
vXRMpszFQk9Tu8IAti0/br9vKqz+CnOIOz9adS
oFXWPhU54srURIWcs71SYbZtRY2hY5bmqrTCjD
9FHfVPDxcKnW93mc7yC8guN2Pb+BCLp351vNgY
DcCJkykR+a1AU2o8hWSnSbMiayWcmDwlXrdod+
PtV+bALZ5dNRFFDIb/yUNiaonu289gsOJYKjSp
UKFcufK9S5VPCD20RA9veydiFdm+57StvTa9b+
UugUB5KQPrSEnax6dlfkBLMzZKIp3Q8mS1KVV9
xmtYvVXVTeoF61mqQs20F5JvIyYIlclysAamKr
SejVpiWgYKIt7A6kHKQtNW+EV0DKpoQkm4fVmm
dhNqwzHgI0tRjDCDSqiDeVBfHKECMIArQstS49
cP5FH0HtdkyEs18XrSl9OOeZLk4RMwPBg0tMy8
9peg+agu/0z9pWk6nSafgjqjZeb1RFWbrI03GY
sDrRleg1TV1VwIw5J0NNx1B1pmXrdU1bW9sNPI
cHtTyTPEPbzWqWqjDUaR8rW8gcihA60ZXh9Vtc
kW57F6LQZYxxpKZl5T5XNS8PlU+FxvClMon+j7
n+b22XWcxzUukI3pzDzkER28NjIFQzwiiga6hI
9aRNDpFDnfGzF3xXk9UiC1V9phRn1Syvra+/hq
05sKBillfcVdnLeFYoVFJ6bWsZkcTVBrqgJ5Co
y+T+nrMPn9su70uXfrI/Ldzs/5VC17xzohlQhY
DAnj1D0FBQ+niwmuoJRVSsTj4bwQiQU6HLhIMT
KhJ9nR4jwsPDxBd2kA3rCehUrOi0vSyyuJounx
5+Kf1DC+pTD/QO/OzkAJsSQStBnebekDev9gwL
XNGkHN24ubv+dJM/hscptPAzRcWIQZOy5iFCmV
I/tNiAXnYQeug7u9GrDm6GWhJvbFTfATUYrfxC
ccXiChSRSut3o0W3SiLUv2I8yJUOMm/dVEcBhw
NJH2x8eJbhTrcGE7Hk++rDidaEt/brjXgJsTAM
GMwwMMpCiU/79xmYB8N4UqW5l8Jr23tz5fLjrh
Azap8e6xLFROYFxuYF0E2YE2ux3r+5JC0xEXyz
xB222xVf1LaKBaWhhhDp0pUo1QB2Og8p7XRuwz
Do4wfFpF10dj5nyExiNua1w4O4FvqUY3xrqVHe
q9thE1NDSg5KIUDBi3F/zeMtTvRq/RU/szZYam
zKHvj7OAcZN4Wtxp+kVKThB3Tm6hus8fNkIYjj
EBAgZhRDUcDYpXigRcZ8u09gGYaOmnLLUIpHoc
xZm9PMcdXYf878iAoKEps9EVEFBB2q7dD86uFO
6pXOoPSpjSg6fXRVtHTVvalq336335vFo2esDC
TJ55PvsG2K4s7QAZvP1dr3d0iQBBMAkhgg1Yqo
AlNuoAGvz9qxaLLCFACyrRIgC2tAIYsHbpQ2Hg
VpxV96f5g+Ns/aAYmmCq1BKlMqEMKqDgnnecJQ
Rwdhq8R1b20KIRLPJNGFgS+W7LJTC+ag33ShKF
4AjY1J8F1U4+Nrq7EEYUHaSxS0VPIJ4VSlcrbX
UsXblSVlk5ryq0tVtoIpICNYq3n5iK45ICdC0n
qhPDCl5tLoL1f5Z6ZM7DQqMkR6xkRTqiRCs82t
VHtAw+JUJVFuuSyzWnbia3wMoslaxsvPtSibxu
xk5VyJmI1wgJh1eoSPXlHavecmq9IDMd6L8E/n
awALhFI9YpoXMVpX8/kwFmbMN+/HuOllXxbytU
pnqkWUVzNw0iZTuZ1sVLI99JKxDO84FlZUhO8o
WcHYNo/NY/6MiyiHeuGnoR4s+TilFKF06W8EXg
pXR1+kZdl+BUkYj5m9Aw4XrKPqCykL0lJj11/Y
mTwZGmQo/WwqSap2p2kTgpIEIkhEOUFBIhBEJ5
UPsAmKCbsZ0oyThcbosLePvDYWRHvGkJDMW5vN
luNte1wkHRkONyNEgpinUosgrP7K0uZUJ8+qf8
QnmJb7b+QPUCmWTpJMuL57kJJuUagIMRcVhweS
eVk8N5v+mwabIsbc/9zVYcQLAhiEztBJOPijhD
IGI6m9rUZkzZxGbMZHPsRnPayjf0oL0cKmdI1M
1IU+inU90N5GL2ydSKj5uBWdTkqcR/aGzxrJAT
qUjlgdLVVqr1euMDqkEk5Qo2ULhP/8yLpSZ9Pn
TX8wT++Mzoy232azqDnFrMH7FcVHXmV0g4D1qN
/G/BvxsWd9Xbd+6nXV8VkhObPqKBuvkWWVkAnM
qAc+06AfGY/Rnq5cayVtuuzGn+IqtLhVIUsENB
MpUuUZjM+9SvF2W515aGlc+6mTdZZqHNiCNeYb
e+7XYOnLDodCqtWe8NhRILWG3b/PRli0ihwJdn
t1ftrlBDotEbolaxHpdiByKDO5OoDiCpe4vAiq
pFwWKMq8K95H4SRbY4xlVR1GFSgU2myp/1Zd+I
HEUDm73lctHvJHPFQnQHUYdKfAuTcrfJAFXwzg
oMF79OaO3No94LhaFWkGnO6BCvSy+kAnJD3+00
AswBGgTIFYZ8XNTXjhWN/HRG/c73RT3CC3kdYN
NAqTGSYv84hbBOcTZ/ecvjscAcKzWoWqfOVOeK
Jl96eqELeCjXpW3U1AoVLVIi4Lygdql26D2Pi+
EnkxrqGWxEunYah5FJgRVengbaFsfxqhWVufAm
bZIS/+aKkZUCbN7KpEJhA4TJdQRFTVLifZS0NQ
yj5UipFkrmyZYp7Cny4qjuF1ufTVtoIcAm1Ce1
kEe+qeAH8J9PzyCIBNHFhWFK1TV8OMlZid+6sU
CenHfi5iYdyVxXKnPpi9Sw9iirwOqKhkqRDpR5
rlKVJsyNi8FtEFAixwsKnQ3WqVKqghz6Mg8M8+
R11RnNl5hveI0ldvyxNMQwQs430tc81+GdV2dq
OEuJwWKT7dvqCKWOmqfJj6Aulo04MyZSNT6sss
qCVfpWWWUneQvpx8yKBNOk9YJmBukufwqX291c
OMGc1uogR5zmLWHHq5fdJbx8QlKpqDl/BdckPJ
tRCJkcY74Oze6QBFpacm626g45tb1FH6iLv27L
Cdn4+lEFOb3meKphjAolzf27OmFBGyw+r8w7iq
SzRINPi9HCIDmsDqnMfoifI04a983p70KTkFuC
/L4/PisX0h6/czJv87VC2wMgP7lGkMM56uCvBD
C1mPCiXh0VWo06hyHeewkIfnCFoZ7I9whmowCm
LLpdBgiH3O8EmV3JV85Esvnyvk3GtOG+LUTn2u
angs+ozaDSBM4RpFWWkLAY0pwjgm00yoVDi4RG
m/epl69bkM29XpYCrnxr+ex9OsTgKI44YD5Eb5
17C0S0dkVlToCJMW31XBbinLU5FXLbXcf5HWue
NVJIJNLTlpZROWMV4lK6ym0l/HNV4JyZSzAkTY
5yqdKkSJNac/lrOkf/4oZj7mpnFva5xortznJ3
s+ckMIkkDiIyu7EDmnIGcBDY+eNIr12vP9xnkF
0tgvkLhVSnCXmJKG2EDf+QVBfR1iXGoPCChlf8
/szrzRz+l6QIJCZ1yrsOG01P1Ni21AD61dh2ep
Z5Dn6Gc3Dz9uiMusb+xTuDyiSw/dtuhxIaxux2
LJe/bZdLJ+SoRqhzJRfgjcobALh0IylkFLDeJs
LMrhoCupFmXXWmqudVWJ1onWGupwYVjDwvW+Kk
etvj145I0OEhZBbzafSuMa8SMI4VzeO1sfngNm
a2VUCjNCqYwt5EbzPwfX10TH48DM+2nkNY91UT
8inzqJkjXnjgQ8Why0TTDKLN83I8ppYmbcY89J
smR3gRCp1miPq0GpmeQD1dbprBR7+jfcaF8+8q
XH1cVrpB2ug2En38xNQtrW6A8UxzDW7GzK46hT
fT4uNo3RZ1+VtW5+MJjvNE1RETVWTW8T6dTldN
1jXx/OQt3lzQZnLnGHKUbgex9rLH5ZRGLkkhlw
niIatkewOF6nKGMMslbHgKJeKYjjTkPs4mtRWd
lXwmaZpr05R0daxq4rqbII6ggufdViY5tWk3+o
aS08Zksts+s0G2ydR8g0+r7sbAYVpo4QwttFBD
S7S677GmDwT+jfXecnp7sbjiZ+i4+AtP2HXheh
9MPnjOWpqteIXiUvnTW37/rezM3M9epdMYYqZy
zg5vtyhSMQv3fJEP3kGoya6WAIJ78BZ/I88e+b
C4Y4bx+0qnV950q5K6605syvtGkrYGvfEZuna6
8qosq9h2SwDMx/4mMF/n2e9s+aE6yE9OCshaU7
z0b4bZ3JshtXInt4Ef4EpZqFVXsizRVBtQkfKF
LoDrScnOyGc0qMA44xQokKdAlev5N9hyH+4Gfa
QXy5c2giP/aJVghx3WES1TR2+pDBd+fktGbV+1
kkXJGnqhgXoXqaGVLXMA9LwqkVbH44skUhn31+
uZzM2rjxdGjcfnctiIK5VqzFb1z94CZ35bYw+X
t5XkopFwXh3kcnAnvKObw2ILIUTCqWA6666srV
QNPxCHFz50RM2OLtqzNRFvMFpIcg/tE918fd1r
Fw1Rx6Y4v2+91TNzFVVR1H6Vl22cUUolkpEy6q
7wZbK5wnkluT7o1Kn0w26UDVmnXWNUG0fs8nyc
5/JYXPa6YSCEoBkqk5snxs1KVN2tq4O92QkKIr
PRbRIS7piUnSJ92v03ZFUCBNiIXAMva14o6IYw
h6nacQIjIKibCDokRZJwpoJsQIgmd7UGrC7Ziz
MFJodoejJP4zC87skQNhJpeZCRb2EjyCMQblea
fpLNUlGZ2cMztnFrbkhAFfiWAhfhyojL5UA3r9
RMyPK6I3WC4TB0JSH88e6NrbbKDp/9E6g/1caq
vm4b3PEHLg9uT9/b3Vw8w8e/t6WUVM9pbXmZ7o
aFo8ZVA8cMYdsj6PhjRRmTgEw1hHtHBZepRHno
DRFjMfMOdnTww/lTUXjb8vZmPpEWX16tpJdulj
rGQqjrls5FdHVjh8wfmNWM2WPzbM3LuT3ZEiOW
BoMQIO9iRPrJ7cqRIWbl+ZmcX6TIV+QwaYd7+q
kCKN6xVgvlmDP1tk86Y+rbnz+rCecz5ZxhqWoA
Yyc5i3CTs5zpTGc5O5j/3eLe1s+afj/40h/VH1
WX/1dNX33XD6GjxvB95S4ZIENasSF/CXPiLEKo
tnK0znlZ6PP/FmPGq+uKHCJt+qbauRmvVOT97i
zeUTSPM/33eVstohY75NOpTm0Q6nV0n9dPojI+
EiuVequdMBDTEY+Wc8OWeEFQKpVSgYI74Z0DVX
EoVOWjWbGFT86ZvIrc5dKuew815tgdzZfR1Ppg
qMplFt0dlu5L951/Z9Kgq3Y1pBdZ3X6/wyyCkd
A0FShcItKq1oZ/Ahmm2qbQL2aLxdA3p4VouTdk
g6Wqm+9gzz/AIMJgyAhGC/mO9jGbzeEeYTNodP
oaawiSSUKAFsRJHJk73rkHmobw2lpHZjhsM5Mq
zINj+yOd0Y/6YjqIvKtPn0Ht4SaVJfUh0jGzdZ
ykYKEivcwmmG3Jf1n9dzbbfK9pkMjEibXZsBA3
v2I+yKCixQ5LnKPL/YuePVtLynfz1MzJc6rPj6
4+a46vmtMFBgg0M79+RgiqeWpLhuquqliRhTuJ
MuCoxQhOLCazqpArFK1Ak/TsSkqDk9rFqQyeV+
VGJdL9/Gq3CpBCm//E10dZ0jS8yGKUl5NPSHpU
w7tIUwu6pigbbxcUkJrod7wqr8w1KYoV5BhVWa
+C1VC4bgylVQbLdtRG9/PHYT5YBp0vkaU3dqs4
djzPQWFRdw8jmVE9pLYiK5uV9faYtdla0k63P2
i8Dz7CTjEnT9bIVGRJlDpBlblujMB8c1XNC5j7
+Xxa01hfBlXPn+p6K8wf6aGITBTz9nz7kmxbrh
fKaCHKdYxBJeu4VDutA1BjCDonAx/rW1h9kDmL
XvTOcMJOpX4IpK4MuIpmJVG1keq+SgzHjVHyOG
subgkDnfj1i6F4tpBZJ+kqls3zHZ4feMUnh6/Q
yrdDh6ekIVImmqr+ykiTVEkx7eqt7HUHOb3Bqs
aA9z6Odmmok7zdX0KLRUXxduCORHNPcw1a9hB7
0WTSUtWciLZ0w7gYzh7lly79SiczLxnZIlOwWI
XcwWXSEWjUNEGpmJ26gFjcTOpGKHAhvDZSgUrM
ODX0Pa8SoR41TNT+i8Oe5S4HMEcTL7lDH02Pjw
lADKaL9qISGCZBgRU4t947xHjbNpa2L+q69DYM
w3yXnMiLUl2767vCKlOYS4674KY0jxXgHw6dF0
OCIeUX66HD6yDgpRSHGASTbko/uSon8LIqIO4u
6wCjXOuCTft9GEqXhpSqGeMZaAJIe4xZI8qqri
+uUmROyKe1UOR9yog4ju7VGL2AeZLsdh8VKbUa
xijxlGy9edmf0s1Hi1pM6clLjsq0RLGJIQgh6N
XBqrod7moxVAAHcS6slQFdkvoujKcYM8Ht58x5
2IAkiEHxeFLOkXA7XJvo3vjf+cu6ODq6FWRTZN
/Jq8+aiE+s5agak17Fkpr9p8pF62s+twugpg6O
b4hlLpUbkMOnF9SBKcVRmXzUFcilS36jY6qqJn
M1lKTKFKPbAH5HfD+QpXB6tMRXNUPsDbm4h9pV
jIKKZYtCalihdvD9hWXnRDWUdDDwRk1/naDc8i
UMWvc5VNxarfGGEoVS1RIr3HmK3vlOs7jqnGAP
lfDuZXo5UaScQH1nUdpb1V7GEqKfcNFOBNgjcu
VYbEZrJBqVK9GHMjyM7tubE3BzJr+lyYspJfYm
hdY35vtCnbmKZFonxCX+4MRIYLPmNS+ffPu24k
NUUR2tdnzRU2gWh/ceachQN4yx07tG0nNHt14/
XnhgcOaQVKPe5AnfsU9EKzkqv3qICGlS4zNslY
tCvAqn2YuyphEm/jnIhlvblaV639i3IVEkHUuR
GGrYMRVzQqnsL5T7RukRmatbvJLLYCBBgZXIga
LgZGWKUAbKFxmKrIWhGivLfeMF/ag6almeM31f
Q2kRO3bOzfgn24c28jtgLV6VfkaXXoEpqjr9Qe
aqVHmKxbMRVgulbtAq6aQg3TfmEZfEV7Xe9nlK
dgxlgubp7sZtLp/jT6fbgn48FGlFOZbiuINQiU
phEJKCa1Hnld0XaCtJMM8UyS0OA9FnnVnmqFOn
Vp3VruWXQW1aGwAtbZq3T7xG6m72dqBI67LhU2
GMn4oXkZnYnWXveAUu/iLFUU6BVmZrDBXY25cM
WOHZM0EoAmlMBQEEfNDq2EPkFsS6XiqkNhmwVE
lqaOFvNVuHZflm6HnhYIagXJHz9A9VCyWdtiYK
SNSdqNf3uiFN9pJRKKw0DljRdM4k5rDrmjVoz1
CmgOlXk0VB8xdSA6iDLXWNudU921WWv7V4Z1Iy
ZHzbdIZkozGHIzZNxcpQtVFdtQknpOtIUdO4kF
kNgv/NcRArgcHuzc7H3nZSQ5JtTYNMOqorZcPT
lQgyLWkxzn1v0EBPqqz1X6PRgR+tuGvDRD00Rv
tECOmKHzxQ1QnQVBmYpLuBrDZZoDdRzD4u8zo+
FQIzig1uYr67npOKkqiophSDm43YepdAkuro5W
Kec7SgRFHpXEVQqMXTx1ubT+2E+ReFTZ15lnlu
d2MXFTaL7UNe6qEmRNMS0R6HQaDXvOtLFMSH+T
nUGz7tH64rHdUFXmTrXeXiqqEtcGVTTKy7Hpwk
tYRAW/s6Bp5aRZ+8MA8xjnmiV03PprmeTiJWFN
dNcDnSNs5KUFeJsqnyYcawAhT9QUd5JcmY16ur
hx0txV0C440NIeoxCk5LqgoNI0TWU4mwFd53i+
PVQzzk5cSc1WqzMRLS3qmcYjTN/3cPMmCLIw9F
uB6pa18CPEHT9QAbIDSrJejbuj9Ju7yqEoIwu0
Jlqkro70THfIoIAV3r1up8aFiWvb2wCMrheddC
8uIYO5MKbOiJszcy8+a8HjztIpTJXtWaDsYVXO
vGY3WornfnEVcln9CArNWkVbGblc3p0d0wmFy4
8OHOwIWBC2+r4I/q7FhGv7cYh/ZW/OYnR3H7FS
K3P55OVwn/UEUzFRt5zADzsrb0fTckk7mKCM9J
D1HdvV/J5HJxzKsS68CMML/17JLjUrUspwvtn2
sznuCIpiVfmW0D4LabFhIRdzCCSEEPKYk/w8so
rXsk++fydSBohHIWz6Y1vx0XnL0HW7ik2fuhg1
QRgJGnrObJH40nBD8xDhfYp9jIJ++9dUZ0zxnw
f/ZAu2GY8H/HGVHcawkXBI+xBS41KQ23QkAOw5
G3CKkSDvJ71SYi0ubW0o32aGh72q7HLguiPXwM
3pg+asdS/gPI9T7HyBZVHOHvNOhU0jVOdZJTnO
o+Qe+fU0xes2mdLTgumELoWdl9Vlm/9gG9+ur/
/on+bP5lt2n57e3fdAKYbCUm9XeYv83xm3L8lD
D4zVus339iSXT/6f9Ecfbe7EZJZuLrwy+9R5by
a9FhrgN6tr21epiitUq6zIKHbmVp2HpAUo/bT+
ls6+p1+wYSyncoinNnuV1y7wip4yNer3WNpwp7
QpPjPRKXrqa0LbCTclxdLjFrw5pdeduFNbLc3n
xuZNsuOmCQSzsy8XjSdYDc1ck8u3rINIqXvnNX
6FzoXbsOplp7YCG6DYCb8fm2+xsdWXbLMfABwA
+Ak9uWhhsG6lpaDEiQak+I9vxWSXxhydAuo9fz
RfcMCl5tHuKnFJiJ+tf2MYGTmegFm8lnKRwfxN
y8zEO5PHmeYxfgyjwszO4MmkElwfdKfTyzqybB
DmpnVKkgq8GSGxgvUM6YBOGZiWpzlxHx2Cvneo
9wCUlBeRrnA6FV2xMmhvETj8LRpRqUny0hGvWW
jVd4mT5XCmmHJCtJdkUGLW6SA0MnGpbiu6qz6B
wv2Y6p6MbenJ966Kp9QSfIO2TSvWHJLKA8Syjg
w0wnnjg04SPaHq2WqB4vNGjGWMmqJurSyyyCpM
bG0ldutGMdi5zpc/RUHnZTGvip0AGXLfbpXtFk
FpUlDago2YE+l1inqGyf7JdS29P0BVEw0SPg4a
R0d3TsEkq0O2TOSNszgpysJVdk8ApXfV+bQ/Td
/DL1tVAawqpx4jathuM1PU6NQdlweW0e4dB+fW
GUOuIJYPHPxI4uTusQHRgFaAP+IXFgHGppHdFF
R+Twof5yQ5NHaoOf2nUbtcFJbXS6e4CyczBa13
yVB2D2hlZCb9ZZCHY6dVpc45aS2FI8VmoOF0D0
4U+GSsVJ2VbDVWQgQwWys0exHli73tf2jGKRI7
nUJrNbWzbnbD+wFY5lKq6zJ9eqwsFBb1+uJuJq
Cj1sqgpS7VZ3NI6GCyA/VRCcToPgVRD6ShShi4
qykRAza0yMpwWTD2tUppipHelD5bS21pR/nKFU
tVrN3vMYRVwOnWPwlfj5Aof7K05JU5/rRonZ4t
ft8E8phUZqZyA+35kvrVW7NPf2i1DXNQiZ9YZB
lBcB8MFTngPabg0Qapj2w3IYmx+W7E6Gem7w2n
Ys0gQrWPvSPQzWmeYgvfzESWlSdvupj5CPSdjE
JxFJPOR9/hwdh7VPmSAqL75yHrODx7RyZR+5zY
tU28Ncn8ds8W31PJAPZ58Jqlts8+vWXMmyYdMN
+NA2XsFzEvlAsVM8pYYBjhh9M1aUUyMIOrKT4f
Iu0Djsk/6yybaQF4LeUIeEKkdl5eXqqRC6Rupy
g+y4bm/JC0+JtKwrF/NInuqHzl29+NSS0HHYXT
o8GcKQ3vGU7SrYGtkeYRggH9D2TNV4OAziilur
MitSxatEKPbIsHajCK4oALUo1b16th1VxrF7BA
/X0TmoD8gzzOJwyuE8qFbO2f87OKA5l+SOguwE
16eWSAdJ071Wf/rgZZBepk/EuiyCD7IVqli4dc
N5mtCszcS9CxvHlgp7FPnykl/8sy8rUT898ql6
uf6C88lsL2ZFNWRbLrNRS40Znm3p9PBURFIEux
w/Spr52Fp7vws3w6UxVOjwof2+Mqdirvlw3ESZ
cW4XV+n5lpzlGx44q6taMBFwjaWr5/GW81lJvw
PeNx/GZs63zhW62arVTtZlXisL1L5cLNGI5WaX
3/vs+F1ANsR7g3OPdFLIwj2/W8sYoga8Y2X3hm
mfSSJAIzH5sqdufYOp7QDgcqn+ME736wEGiFnb
0r8aXg1pVksWcyyrcemib2Z1aG1mTSrSfbIurz
gG9CaxCp3NbDGvGx2X2wnmtH9Lu1Gb93duuyk0
7XundOVnBy/AiWW8uNtoCp3nlSLYrnfa9cYvae
ppYly2h/qsVEvpCILLeOwVhU6LeWu8isW1scQi
TLS1Rksgn/DZqeaSfhEzqPkGne9B4TgXWs77uz
QNNPRUVbfw7FcYVQDXbsyNHyZiI/ch/Io9RipP
DP2o3zvAHn7G/gy8hnr+T98KFv9gpMkoXQ7q1t
ffvZqH09l9ID/E6vdgc+fvrD/cflsCKlH7xxNG
xDde5JL02FV3zvLWu2Hh57finHkyeQx4oJHbjR
Z9M5YKNo4S7Pg9pBVqdhMY+VsrOR17sBfbpgqI
e0Opv/wEBO/ZTXibq/pJWGptBRwSCHG1k/7ZG6
quG8fWXpvij1I9yvBHKdPu6mD+ZCZXvv65XePB
/Vh7qMcwjKci40NTezxqWn77VNIjvWA3r/oIPN
WhDglCdpahxQf15hpsU0YDjrJvxob7sfHQrGeJ
SYzEpW+CLgPbUI0RZAUBp97HS/vn9R0T6QsCZ0
sA6JsjHwXMCd1EYpjDY2EeSoroWXVexnp+VDSN
xX8nFlCtqtKx8dAVCjDOGEh9B4WIj2jUSGqwv6
Xm0Fn/qLnVLTcF7m6xkPQLS4KNg9w4CVHRDtdF
emQXG5pc8xF+TAPufld+2m9cZ9IfXN9yV9dh05
u0fiF6dvyiZf0BakV8fz0+RwfMTvv/IH8iZWxF
CSqarpvbTw1GwZK9arLDX/TenSB7dEHEGxaeXu
2JJpNBp5qPVNOB1OId4sRUdsMlwBktr3tcLNFq
eUPUsJb/Z2lfNaUwOwA8YcJ9z1QDx+gn5ZA+Nc
y/ciN1DjWI7GltVmC7J6Q9VIYmp6qrTbG6iVw0
5yaKojVTpturxFqDHl4lTjSK5ebtYX7S88i9UR
LEiYNIhdQ8j0mFQXQsCEnqT632ArD+8FVxjPG9
+o4UbXnhOBOb3C/enHc1w9BAdkrLoxGM6qmvrl
fKbcaKH79OcnlF0hsPw1oAR6RPIaa23kuLq5hl
LsrrEQcSSZCq40qUXEew8VTUfhJU0p8P2PWFRt
xZF3MvqTSS/uI3fySVy62TRNly9YwD4fBkpDcm
20Aelcv2XN8KNDpxzZV0OclXoqSnVKpU/CTgNj
+TPG/NDz8clW7ZRYrJxMLtlrrEAh6XDcO00h0r
z6Y03fu6w1rd3NyRRG13prM0chPpXjfPl0FAMB
PwIFDMXAHdl8ZD//eetWyKL1HarXq1QqWH+lnD
pFLGxa55MuwES4vFZ41WINXcsjEhxVhwWkD45m
qan4x09I2nMj5ODfuXXBSQjo6/mATIAA6C1cpP
QtL9ujhtMeXvEOE+R9OC4d1ru8k3NIJ03gI/LO
6HwByQPfHL38vN4+vppZyLpcjV4k1sGULufZFZ
zGk12Yj4CQOW/k2THfx+BE+WhWC8Cjg1fN9V54
+kZlVz4BObP+Zi6Ck3biu3gBRgyfMm4tP903TY
szSMe4JSS5pQuYLjWCKJeH5CLn3A4zCFskwk5m
RcgblvfEbdJAQ1c2Zw01hTIy7BT/h87uESHw6l
6+xe0dtnReofwodeY6G5v8DnDwCTD+lL1b2R4N
WC0ECJqPuI9nf1h+yB7SnR6iRTb1M8OwVTOvrB
c9V91kdoPE/UrbagBGQGX8vlz+u74sLzzBiE79
nJnZB0v5wcJOmaRqbSeKh5Kx4ZO5/jdtWi/ILD
i+Xs+UHq/2QqpT/fSgTdpvth8rlg7GdeQsbn/2
uxhE+nYUaEsKp+XouRXrgEJr1ntUMIeL+zAGEN
9J4YOrB3dIboWGXXqNUaHYSHTJYpKxYZMoqYVI
hIiERStQnFvgzsRiCbRT86C/fGNw3zt2zj2MNM
ftZ4PktksEfmLlbgyj0Ln3qXEH2uYbFyQsfrdi
hWi3RWd7qUyua03fSlOMGP39xPLBKq0sAeL1fj
QpGBO6nNRS52MDSx0WxDdTFX1JBVdZqkzTh6aO
Ev1mV4JZeOV2Lu/6bDKotvL2FoIZdEioMn7GnO
jx2L+47D5eC0hyoItDPOAA0fNr7mPfsaASATLN
K1OjibbpQ5ZsA0owiW7Ql8nWMy9NDcxM3xVOQg
2h2qq38Z8Ao94Ufp/UqHYWUmsfnu3XKphqg6kV
gGed9Fm0JqVkHfRj4suzt79nkJ7oY6XAXCOiyv
EykXpSyH1YxrRbqSB0vNSmhEnucuSsTZedyXNZ
aFf2Kwf4OHWd7QUVv+BltW2Nu/jfO4wJeQ5faV
F/WlfOpT4XAsU+TxIBt6ko8oty4x/G3/21e+E5
uWHfkuv3hiX7/ecPVbhntzvfka4Ss0aNEMK/sX
Pm+eLO+x7jA9XLP/KMt1uz5Ao23D47EBhHLjMl
S7+AndCcPAr8eVjsBPEkCz4C5+XLPPLdePLen+
qaBzO0rb2nIUJ8Lq8dg/wdoA5ns+vasd1pjLUM
hEgySt86qkBcAVa0e/2ab4kyf/g56eX0/Rus/+
50v8svQG4XVatUJthix6Qp+bxug4LeZjOYbtmi
RCMXM4p3aTF6lktqIvjRhYmw3hr6VXFpSv42JI
7r8ipz6jLYOlZw+EzQRhsHHWr0Yo1OBKLNF11w
Sbml2xM/ZqnHggag1D3STZWpmJttqZOjzVPSIy
x28L6mhP4bnjjq4jdVURHQVtXE6ObGfS8tARDQ
UDuMWUH1GS0I3Y9kDUGIaY8JPQnPY6qMyFcJRq
4ORMuWIR08DrihTLrmLa8zrSlwYCIIQf9FEIBd
SIphPdm7Yo1GxX67iq1374ekCgaEUj37FpvWeM
IeAJP978RvIMVBq4QjEr6WzLyr9ZBRgiSXybyp
Lg0bnEVigt6ZMvhQXYXcT9du0ocoTsARsxnoMi
asasS0d0aNwtmnPigPZMsPelvgp+8Pdl0haRBd
XR1IEDZSHof9oybiTKkQcW8lIKhilp6PqnLiIj
un2SufNTI08DDW767CFV/7RxptloFNcDFqlQwB
ZMhBbkgBXHhQ2vAppCDNEbi9+0J+w6tElB742k
F7uqVrck9P6vMQxSPORJHQ73xockHP7RG0+w60
UhxoVvJzw9fb0mfkRRHW8kWuC6ynhdAQ8jcF0l
TCKXyynB/V9jOOT5gUHQMn1haiBpK/M4rq6dqp
4uLKoJ5U2FuyOr8jhEqL/vcsKzjxfgBLRYTthp
IPWA3SVwdB0d5tlXRlPnoTm9BXFGDlFiy0FWDM
spfxkUTDrWGA63h08jRawtS01ZyfoySroru/E4
VN4mUd4Akb5Bmp+zMT775UzSYThGdMDu04g0xb
HjFhcshocebPuEY0Ixq+eapjZKqpMlTCPTVZrO
ZNNU8A/1g19H3CzEhAkjRjBu6qJWgpB8PnH3Ll
x6DYws0WykYv62y+BfHg+6eUUdkskd3/6SXsWo
Rpi/7ub3fYXvO5S2z7f9fPwi5iAjS9EQPdVR9Z
z6gQARtbzJOpnvjjqM6be2lS8/QZeudeBmBXZn
SmxeMtMLlAIBn5OSLMN23uVsASbgP0vwd12PjL
Yf/bJPH1JgayFY233/l7KFhK955xfz7qa78DbA
UUsrmAAba/2coWEo2wkMdqQxNhrFqtB4Oaiefa
3pXPIFiiP5BdTVwARwL2GFoO2QUw5mK2C+/dge
I3mX05hOjm4FuWVqS1woWy+7vPQj9YvwEmXVwH
MT+GyHEgFwqeSqSY9XojE9m4q+gtTjNtukkFWK
Vnmq/BJMKL/2Sxso2/5VjNuCI8y0ytls7RhXE9
ERjKbl7CnYiPEhPyK0gwNQXvstxY68hFcL5Dk+
NIrxRh4FHm2SUw7qBg4eClx+hEzJzx9rsT56t3
4liHA0/ONduZJiz4vD475CdNbH0lVRWvPRgKBh
WJ1pQHt7L00DPEE5wJjOVsvatKPPh9z7acF/N3
q2ffuh9TVshukrKc0YL7fSuc4QhlHtXCZRqXTr
mQGHDw1O3RTO0wEvofng1s77m8G9nsWXjpZy2A
EpIQYB6p3T9dF1TX7m/7tbm3feYPtqD3AgHHC8
A0Y8gP3dxuewCtzfBRd/PuRwnB6EIbzlHS8pC+
na+ocXPpKMW6uDmaTTje3OV44x5VSrrMRXV2mM
watxpuLNxtMWDjYUZt45o9QzEqQ3n9Wr2/HN61
f29+3duydq3aNUhNyEVRWlud948TlEGZPVduJi
bttBav17jW9ZVHCbeB2MY3HnxCXq0/NL48I90E
s7voKwcx3Hv/AnqA8Pl7c1Iznv+8Hft42rKNcm
O6N1jbqN5NSfl+WeV4g33/XjLBe90yrSQ1g0RN
3t9vYP5beaTUUZc8X99wJISdTcetdMymx1MXA7
FYlaCokdYrdNfOp2XuYid402LKeCCzPri3JEII
6l1fPQMqT2+WrjqACmIs8rk0DDudRGBKSdmXd8
MGaHaULpiSbrlO4aCsaPb8FkQWMnF3nH4P8cHn
4v8BSGiiN6SwBLqCjFn1wPaBAJb0SamiTVaHbe
x3kK0wJEg4IH5SwMkGLDTeqk7vMOSTmEpzKNEV
TNsPRuF2C7N8k7GGDpp9A1mQnzQJTGKtjUnFz4
4JSyMTo/M5n1Zb31ORQ842lYJ5lQT+/+7Mj6aw
uMkFU5TuEcWg+QYnelqsVouVBuyjsg9v+TbCtn
oJwBnGoMgBVwdjqogXIG3tx3OrP+LkzwbVvrBd
j0KR5Y9wKJ4TR/fEV6KDestTG02pCHRTkkYE3b
mgtPIKMvXczkAwo8hN7kma5NQe4S26Na3TMRr/
j3bDI0gFhGcoqmTDaDuNm0dEViAstQBMkj5I3W
cNo9Ho1mGIb6TYk7jKrFSVBWoZDbbEIYUZXWRM
8mIXhhzUbyAcWMUGV8RwEPO3URwAx5/+4mnlF1
x3njH4W8rGpeKlIhYBv7Gy+LzSxuPF6ipHpou2
TK4Znr0EFSy6yGKFm58Dy9v1cURgy3CqjtCzjS
vhLbDoHMOrnR0z+qjwfJ8zAVYrMo7LBqupfoZt
cxDc5gucpy8XhO8gq4mlq1rjtgcQjc4MMIC9VW
YmQjJ4BsQLHq2CVVupsTeVukZsSqP+gH7Z4XEL
IzGtXZpiDiEOYix3fNCSWvtio1ccDlUObOSLEo
E1nVBeoKD3MaW88JCUfdkg5gFZl1nX0/UrqHeg
HwkZieN904h6miEWvn8ueJgbQ4UQggrhJkdiJL
q/RDR8Qw4ryH7t0khwgQVc0fVcVl0DpwaeCIal
q+n5um9pjG7VzEUWjg+0DNkhilpB6rkIzSmWRh
ENquax4Dz41SzGA99Pl7K7guK9bpWhsiZ8J/vB
0y3CPr6WD0uFarlnuqej/HnIfcMGWNj1DPmvpT
/l1fFqg6NWufEaahSwxTTZrWshT1COVtKw2LlH
IwLgyuOyErTxTMPwEeCkDVDhQVIj1BtxjAG/CG
It9gXs66S5MeDu4AROgqkWVpx+aUBq48hm7sxP
cPhFjCMs+zvT7LR81nc75+9XXLFYrjdhu7FtQs
YyJepUE9Hr8/lVIQF2R2HbeThuM8COKy2ApYaT
QYWOz5q7+lxeLz8y6xRcUMixJLS6zwPIp2PA24
UNkaAJ6bWOVca0rdsr4S4nNyeFf82uD/Da+/dr
67uygQO0GxMY5lGw1VIOWTYZG8KaJLyZi/eTqd
jccRE5V87t/wXHzbtb2yEmJYAuJsuAJojAgh6U
Kmzj3SPClOGJNLRjUWp99fqIrhyGCV4LggjIXh
wAm7iWjOUutPshamI/wIE8r5z1HmXPJD+IAqFY
JVk3hOwCRKATAMc1xuaWRMcOnz0f4lj7luyNiT
MEbPZfUpVZSLT0zUexAqUTXHOBlDBXAzs8Tdlj
gm0tJLaH8EXilVmT8kBoFAIm/JUaUlS69RxvBT
NhhLUEoD0vkoOUklif0o5+1wqmAOYjBkQmp2Au
pZvE5h5lb50vCpaXxKIt9VH1FQbqFVN9+UbIyN
L9P00/erYsv9Oz8asp2IWdXVoboV6cZ5Z+diqg
f6bQ3JhoH5u+onVL33t/Pz1HMsUNmWH55dvjwS
RFUVoWsCrGyDBEVuojaqVCKUtka4AyZB7LpFdx
gJ8Kj62dXFzPEw27WmlB0w6zRQ+G/5ZyV97c0f
L8nYHL5hT6iKWPHHclIVENur82XIVjW7q1LR9k
XBIZ6fa6OQrFc0PqX3NPNUaMumoLiE6tSb8t7L
AgbX4F0dyG5KOtj76tnEEcIgzT1w0iTbHoutnz
QzGdqz3HWbRKRaYvUKL4WYYHWwmLMgnay+kWK+
r77g5aJKy0tliCwo/VpzODQPan3BGKx2C2da1E
rEWeDvjaW6rbBVp6/CYa1nweb76hJ7vbEUtp4r
NlJ7q7YT+Nvrw62b9BgfVVtDj8WkITrGv15jcv
J7WApjvsmXZyC1cjqWsIMc4GAHOthBDtw1f5Iw
qlXCWf6eAFuX/5tTpmU5XtGQN9cUnZ8yW4pVXp
0Qv1hoOSu9oXjqFBjDH5+NxvRJd4qnx1+a+zZv
vBjiutNedY7sNFW9qRtOaJvhmCsCWVZA5klMbC
I8zqCEmUpYRztKQ0N6KsWWSNn0cHSDGnafhXnb
NurJvGu3h8P5EsYwBFzamp4wTZT279DZIkTgMv
icEDTEQ4CQrmaGuSSDKdKoBjQN93RtapKXzbBp
oVHSNsgwJjG5KpVYzGGBmyHLzYLHK0V9en+B+o
wZAjuwd8mP1B1sSxLrKtAo6MrYJoF6rRDWwZTz
FGUZmzU75xyvPJzKxU2Z7gY8iy0TG3KfjtBAVl
s7jY9SDFhtmFSDXCr16OaqqjZ0oBrNOpwXyejH
5hINEWFbrE9gmv4SkMsS9uQ+sPpzY0WptStPmg
fqli2sB3XPN9U5/Y8aLNtKCJVz1iXX7aqr++Z5
UFP8UWFYt8tJxhGLC01TIqGcwdOU07zshLxkSl
1BykNCCXdoodqiGrBwB1B/xQvdE+3z2FxmVLpD
pFBeJEHoXlk5fizVn6Beeq6p7OvGxoRbji46/E
bmBqnVuS/b66jcHVRRsL2FuGIfq6ccNTV1dTU1
R7e4P9t6wM89QvBYoiuexj0nHn3Sev9VvoSD/8
ci95pBzuftnH1O+NM3rt24cT9Z/Ng5WrfubRKv
Zbzlp59/5ROYcdW1I1NvNOsQ+5wWlv/oboWNOz
/y3wP/+hjK7ABPEi/K5FS0o1aXUpreu3HLs3yJ
/6Y3O4NtldIir+bJormAY8qBn1jdsD/3Pf8TN7
ZHZNuABS9WBBB90YEJ6Xdh6brZT3//AiVXXOHU
TUf6zjncc6kX/lzaTS1X4Z097hlXLgonvomVh9
FccPTgKcernAqc8nCnjtDinOpI2I5elJ67hCrp
BQ85N6P3w6fHFQs2zCm3XK5ufXZ6vEXkhQ0Xvc
EwU72RWCTzVv4vfoKRpWTX9tTz6ytDFw+ftaVh
WDQEduhJtKyo4YQuesbLzGookkoFxVSLi+VAFU
VlbY0YUsPKGzIpoJG8p4denkCBGyoxPHnCO1wR
3XfqdKckPdVx/OSdnXP3EvpwfvWIrmNLYzDKCS
TESMXac3RveZeWt1iAIlaJ7SmqbWNAlg2pGoDK
YVQoAhlhZYFlRCNHRBWjXsWLK5LIa9tb2TEiLd
2qCR0ieBUjnh6BJph4lXE2IzVA/buCABhA579F
2nPzDlK3Efrf3oo1UR9tlEW2U69kDR2OffJxLX
DMK8sqFKorBSsg1VTAEjrTJlScy0hW1TLRwceJ
zarhhQ662dTSUgkX7bf4ESAEnRorAAIR70Yb+h
Q44XtwdyxEpC7gtWUgKtLDO/0YobWXgvLFGlLR
65usCLC06BB2dmJoPpMNJTaZ/UQ+dpM5OOJwNR
w6wnP1cxu+Fwk4m7WNCxa+fRvDJt337rmRsDWO
USal0Ma7zXV3t4EV747nK5tML4pnlCp/sC+o1I
2QEDhOnTM6MvnmkWfHAEQNHROquZyzRsdehZBb
BRZLQ8rZeCnmfDzEHH2YUF6HFmxv6Yx0F0xQNn
S8cuAKUF1BPWoHANSHg1aGWp0Vslp1QMS36MpA
BUbDaEiG0Q+X/rzm+K6fVNL2CNOXGxicYlTF+R
JDZe5A3cbv0mI2RRxe/VqDKKlSd526JdK8FJWs
WQCyZ/d70usRRCavDp1tkLNih5UlThQYnBPQvN
m65vcnbt9/dVQAhfsC1d4NtIE2likDB7VcItsp
sa4jQ2LiMsph97njVdFdy634fOGZfMs+adwp7b
pMiZzp0r5UTRQhngKrcG1feaUHSgMOmbM1+HNS
T6NM6ptTVmS7i0kiZK85Op2kDmy56sTOc/tHci
xsd2dJihoosJFzA3EzCCoU+KqMUAfk6sPmOfCY
Z8O6FXnfxGntej4g/nCODlwfzJC5VMYdno40md
/auUwscTXTmlwu/aIary4NF3M/yn3bTr3FcYCu
yRiZsrTvKBF9U0/NrE7KAjLEGwYoq4fTbJHwQz
7CJWhIBTB2gjh5Dl+GgVkk3gajabXWNa4eLKXO
RFGwirE+HQ4WMAWK6iKnSEzwJTPtFThWc5HZQM
mEvINbrqxj6MzEXGNo4jbOdrh21zap7aDsoTYz
M1ypRKuaE4MTptNfibMwlLsIsHq3nfPVaKE1S3
ftVPlnsutdc4BWa1r1Gss2T/nlGvnLHhOKGDSt
geAVgRrVQPGYOHc0gNc89lRG1bBlCHuMsG3uwS
BeQ8RjkBGQhi0P0Su8aFh+UKI5I8D2++zHpixe
k9PofQOgmpeMDSnRK3/SlWoJewRLDfUY8mTdB+
WgN/MG3vN3s2Z/eCUm7DdO/fIcgUJwhCn+rofG
7joELa5yvYaey9PH4aZC0VUPLzhdueqno9d9k7
HL2FliDtgqTILFsBM2QQNMgRkwreHRCM/NByp0
VbQRls4XWHt0wAiZqyGf/ctCY6sQciAyept/je
ZrwQCGGI2Yy0n8K+G4BuFG8FN6Ewy5sTZnYBol
hSXKgqwwSRT5qhoK0auYbLs5poHLtWyYIEAAE8
GKVk+z3nI9z4yGP9OGIPniIzhIEw+vMtnRmama
0fSPRsCff03FOV2KpkWv3MMrSMJemZKQU6NcMz
QydpoHnbyMsOjC0tg+iW05h12Eh5v0gjNP5SZB
vfZpL6uHiXrMCWyC1u9N0y8MfLwcB6bBr7uBAy
0coFponLxujgKCGg+XFSE6uyDUgXjzQ5/Nu6xo
GfMpQdnozll4TkJmT9+s+6G/1uGUBCE31JMwwG
jHu1I72AlrlfOZdVauYbww2mVtCKntyXJQC+GD
8u4Pa7iabRnzHW6I2K8d5up979PFu6HPYv8/o8
kIR5id1wT8wuyB4Zzi5DArINJc5EBU5WFOHB1o
s0EH+IDanFo4WKHCCslKB/413nelbxAgqHoVZo
PVDo5AndQozG6NL7kWRrdhqMiaKCmpOUWRGN1A
4cxZ8mW43mw39vYO6LEx639oNAdyYPd673v/sO
VIwaUwV+yVonA5opzcK0PbTv0GrY45g+n5qreb
/TqO+xIhG56aOf7AKfXlbzpV+omlUfKSdswaje
YAAb651ftcZ3x4aBDKmEEaTVWN+LAsVWZksvLk
KZbXxjBOHodENVxoPClNgQzMsfjaYJgnpRgkwF
WtB0YXMhKkSxq2EEF0mQl7VVXfG6l8abqYtLLs
alpbBPqUFmOZn0BdzPsTHqwj6McfGsMEwJ/vkv
7HmLwkrjbt0AT6Jh7vJktdkvSzoOK09xqmXE6j
hVxODILFfHMt4Wtl98Qig5pDLWoAuzfzM/Od+W
nmq88Ofk3rG8i+WD+kbPwUBzkaLGgR2qxhEFJk
KJAjO5Wp+mg9rYHQl9ZhJjlmYAZRBtOrhHUdKZ
S/+lfPNqBcCa7DjTa6EiLhYDiVmo1hWjzXCt6J
pX12bFci15G1dJYdcVE4mqKYPXZys4UuQVEwPM
wDb71rxevE0n49M3L3MMcEyi+VxPtJpNmEW4Ri
lyJmM7licS3eTUvaWhk6sdT85ytpn9yrVCVG9v
zkXC69Eimkc+VnrOcT2ycdgcBkDPOAfL1rpeS1
SRsDYQ/8C21wCn6Gn+EP+NUOl58HQDcvydkJrH
PhA87soJFUHg/Cti4cIbnNdoof8EFrD3X5PgmX
XOoI0jIaOMCDNiSKaOFQtYCk3UsK104jkDo/7s
Z3pwR10BnQ0hk7Y2ePZxIYZ3a+yd1S0qXGgM4g
9rQgJ8MxKuVD/AAP2rQoIpmuJy0CFXYS0d0BH7
SGSYqLB+HyPFQIP1Mc4wd6kMNSJFk9a0Hhi5Nx
ypX8gA+64SQibb86QAIJJJBAAgkkIUv1d0V4pf
oDNVAV+t1HtCB2Yo/TzwA5QrDFl2GIA/6sHmLq
ixZQg9a/9rEivJ6Cvxk7VKAMKVSMHihgYFLELL
Llc8slxK9nSFgBNeQaaQPt6RNVEEvatXVZKGp1
X5Q/kj0fwgh0tMhH+jWxt+M77kHXIdWqlEokuV
0qbYJnJOEhKO6JMozqvTVbpknE+y+r9vwEYUqK
hwbT3Wq0prS3hLTX3scaqGeQNGwpZC9VJ3Wedr
swfkpfTdgf4B9i5tLY0Kk66lOyWiA+lTf80WcH
G9iAi09VA7zVUpLmut0ZUCPwQ5+Ljo0RgRI4nw
eGwtguSRZ/POufglC+f5/E3n7KGu6VN+11b61j
CVCs5z5fxjpFOT7nahewzqLUg6vYxDqNsvGtK7
uHtYiy+a3raGFN2N8NHjCCMxjBqBgjGMEIRong
jcl3ajWv+n281IXftwKOIBrDZcWrYGCv4CFOGB
P5TPMJeY0HZB4MB9UYIWsDjbyJXncXgfbT6XZ7
U6+RO9ForMYAQZCNEsyzdWRD7wlF8ppG00vy8s
nvW1m7740RumcxOE6RmQyJZZY+bSHoW2Estdtx
U+2dxXbOFjJ/7AfDGjpLvg5SlhTrra9+3wprgT
mmNW4ubKz5Swqo6Be7FxFGr58Xb2ymA3VUcyHa
QzaTV3vG17AMQ5Zte07z960gzn/HSlbXc91s6A
8Wtc0ScPcU7ikciPqDzwwrMbbIcO8JkKhw7z6q
ef8xffZrYBPBx5mfo9K87XPzW5fWEIxJzxTXfd
F/gd1nWGIXSLtQdPM1bXQ3eX/h0R7E8RPk124H
2VOgxvqTco8e7X9jtd/AsLpnykzwmqaIhI9Ab5
Ya6iBWxBHEIAYxiEH8AW0pRX+CHPIfqwBEwLfC
dIDq2ZuEYfw693H1xh5wFRGUxs8DQVvXCXxnQC
+n5HCw31lo7VikhEG4JW7yyyWgEOGWgoeBarJO
p6kuluFb9D2NTksz0NqupHJoxsXgZQ5wkLvhx4
H6YhcdqnFCT2SgkvfhGQgJErS+ms+KXQ5oiny9
bQrltYIEJIokguThJMqRH6Gvg7uHZmQzeLiGpj
4zBZ+5Ru9RN7YflW/ohhQS3irHbi3wWylzAvF5
5NXR8KCzCHOIDrShvow2D5PwWSymwYyIMOt4l4
/QUXFLlRpxaAgcP+0WodePJQQ5e6hLJf1uEdpb
TYqklRjy+npO7vF96dVEzvnhCqqhBlqgBqqhZn
+N+rymulJmeXcdtHrA8nem7E5tP3TWPeZIudwS
ZWz/juTCkdhwv/be8hYQ1rrnvVxiBWO+tqa1p6
UGdIkarWX6OSX4W3ZHt8GDCWNS7JkjP3cHPokp
DAqXr1OE2L7X40X1qiBK9J4C2vE7JFOMFWRN39
QN+W0mYI+m/ftKmZyIhjVpUWT2BYNOGwl8KTDd
sWql9iyKv+0sLEYutpvVesFeUw0V0y8RvjUtfc
vORLGgNE/RTEsnd0s7zq8j80CSiLeallDT79OF
DiYnBdXwGHi94ZOd7KrwKNQbIodzNVJM11KInR
uiIapR0bfQYKifFMKhOyCF8WY8XrqO0xUZqK4y
cyolkjHo9zuH05kEjA16u5HQaAwGIIremkaZM1
QoFQQauQzIYUt1kxZwWejWQMgIdHvSSlDxZZLz
A3/3hOJZxW6pIccWHxKeyUPCrAmASCS3EnTZwI
O8nPJyuO5pqC1N1uRqn3YxIMht8Kj2Dz+ZukEF
4rB5blNjdWBKGWOt8hRxmiLyaSOF8c9kc+dwHY
rbxWc296H+GCBOp19Re+pWalhyE7/MkDCiOsXa
pgerMuMNZxz40srfJTbleLGZa1+6vAya5omBh6
xtup2h+t7CNM+dnsuzcEZwlTt7nDaDZEEvCxuA
oMp2ZkjNq2HkTLOrGyeQ4jQ/R8hyWYmYtK58Cl
4nm4ZqmE2bOQ7L0D1E3bZUEqVUT3KO0xRg2DSB
n3ZdpUdApZHa/Mqs1amHs6Th30oC6tIIgqxZq6
xd+cbnQe2eVb2wF2sQ7qQ22rV0cjtLRsN+ny6U
OYWb4HCUj+N37nVApKqOxR3v3V5UH5W0j/hckn
VGcYArYiVhRA4DnSlRKdpJXQ4JxoxJW32gcFX6
dMmn39vSP4gSuRRsjyG3ka3jYYRg+LGuE/LFcs
HSeYY+I78waAnsk/BJKbBH8lrMb5NMjTM7i1EI
KjFDV0gd+/EvDVYTVe0b7fuq+e8yDHjY4QdT1S
sVU8lFDFbb8RhkUyVBChVDPhnN0z+9aRcddUxW
lDUh91EYxA63HcyRzJPLaeWUb/N601pBxJ0KQt
oJHauEKKa9Dlym6siLhs+mWyEkQhIKvCgQsQOx
o4eWK82C+dz1W+RhpjE14XRhVzU7e6KJfDJRKg
5VSFHmgv6UAEQlr6WlmY1TyFkNxuOx5ZxQXRGk
nNHkTAw5AubiyLwRbF+Inc5ktagEwAmDb7BmTR
Ft55XGWpnTD4yOclyGB3cI2hjg49tKj9K6E9DJ
yG2S4+xL5+KQE39bPCVAWM0SXDxWQ7dsQbOvi2
YjaRBL3dYF803nmdlaLjg2pxKzeq8SUL9hEeJ0
Mspw7DrW9fvu+Y3TeUq1V28hOv6pNuwuzmIEI7
09AJttp122laYJeh3W0JaEscArapPnm+7aV52f
mgulpBDLZZ6gSk7lx45XrT7q2N7Q9hk6XaxbcG
wHBm6jVodlM2inkBg8Mm98KhPf9CwelRyOk6TF
fLupqzqRpnmGJok8hutmKLMEteUC3XUScO3VU8
Objm4Y6FVKWlsVkDLEtPl5PoqrwSrcFCsqKDK1
EVT0fUXfBxVURd83BoggmdqXWY1I+Olh7OxE/9
z+8dJg/ZO7T6+sR/MLim/c++UV+xkauXzaYDfg
ms2bGH7NNenR5V3rhzvsdgA4CFVIlThKEIghgJ
gE8zGwLwB6N8JblejUSqVa555WhYsLcGw2QDNA
VFN97uS/aeS+aeeHcMPBM0dx/2s6RP8CljXSI5
muIhuKoZtMndO1stIFIqH7SzU01OOQc8nPzkIT
rIzmDOfWSDMofhWHb8galxi7SJZBKKyy3wANCB
8cerZUZYi5w0HbDdUJnyuHaeDz37tmQ0rvp2h1
iRsurzbp6OaV/NRTLVf+ydv1YXTLy9CtdZ0RG3
eW7uGy2+cmTljnmsGmKQmGIA0HcLfngiwUSXJq
2yvHbky5EF17CRhBAapqh7tvQgAaAVLdv/l23k
YQA4l7ZozHvA+1S1wKOnKSbOx/Gl81Jc9Y6WJu
WHHB5b4gXvB4AnQk8HL6pvJjIoki+NKwu0pgg6
+JNa2a39VXqmz/an3YC8JlP8f50VLJOXTsVtjx
vTZIKoU5dbCu9CViiVYgwM3EkLOlMTX/TMulLP
TSxLClZwrZeDfnxDKBwGAv735s4PeCl0FKUAM7
urSPxhMnBlR3NL60j0Qpzmb3bmJI1jivzKuGOf
ml4Yh/gYMgqf/DhKyxg4B6o1p1qaTsSdGHxi5g
ZSptSj8zq3l4zEP4w7EiB7kRgQ3ufb8MtSm9qy
tw32bZzM/KqCaEjZ/jev6/7mMPfuvcCfZqScQb
wKc65smobjkO4Oc4ImxAz3+oTZrP6KfiS7wbTN
QYUR6GlbDttinFMDSUNQ+d2ACdlGTHu1HkK0BK
2Ix+4IfaKf2s8Qr4nPkyLFga5diyIFouKcuzqi
qzhEmXarH/q5ZqTwEjQ2RPLXU6irhe8Ad+qJ0X
d3USn9JRUs9/J2csy3LqOKz2MhBwr+V/eGiDjp
TO15s04XWshkkT3qRztermTGn/HjSwQAMLNLBA
I9ZOmSB7R/8HDbZXCnJ3+QCoKQZEHAU5oiZweP
vzCS+7wQq3oGLGKhglI9qNgDNQPm5FK9h2fOD4
9alX0PwrwS9HzZcAo4c8GHM8QgDFamT3CVQ5WL
qCaoRfjtYJTEPh+wrfBwU0UEADBbTSWvlO/g/Q
+OzVAPu6zWH/Kd6tHokp917GVw3A9Eo8W+66QR
PmxwiUJwNERb3rQLkZOAU6aArfB82YIQI2jdyH
336+tKYnZ+N1q6NzfwADxJUYAXH6R3Yvfs8Fye
y4Alo38xXC1fz2cOlu/HLr2toch1xyeK6WlHJC
daUEKptCI4T2rc6g6cPoDphuhUmwGxAy5qWL/6
MLa9EBcd/WIFnW8rC6wrZsqwIX4HYZpMjeFXja
y1knCmb9dTTBOUpaILEDsywKRAcnYtxbb7rIwu
UZsYPNxJT8iMN/hrWyzKI4o+zB+Tioy9wUWAjm
wgQQ/HM35+B8GjkuPyXCbXK1UMbq+KxoDsW26z
Wn8Hjgj8VfNBd0CUtm91UseQGDmwGvpZ9urKC2
V82/KxhCAnWkU8+WaklgO3MgwJnxkexM8c690i
+N+vZLSTFIJc/LOhfM2dHFfMAz9wy11mrWcMiC
MCEOcZE9unoUnXG1FheO0urlo/EswfDx3ZAw3k
O/nN8GuS0vLzTWvAxPY3q2vQ+QUXOm2pSM3Wcu
8jkqyiogH98NNShb6PiFl9ajafLuG1ADfxx+l4
+CeuMUdl953jqgYobnCxwGh8Ghxgw4oFOKyC0d
/5x3k2sRhICtaYj5W40HklyphqHI0dVVflCUrw
xtTZ7EeD65xq6P1QEpyC4Na/4GEx+8g4r6+Qkt
wAKw/DXFoE21gstR2bxuCr1l6mca1vgmbcquq6
t2a2tay+gzK5XDtm2DuPJc3uc5hlpYqH1TgYTo
S4oZKqtDBok5SVdFsW49T0mGA2f44LXQ7zAkCs
e7rKaNwaumTDcWt6mC0p78Wet4XktRnYmxfUC0
lLiWGtT22tKvUNO5yj55hRF0102VyGzfD46UrR
ZWD285m3Cru3jukhfgwT4Zw9o7vraTak/87RY/
wgwfjpFrJz41K7iWIvfRjq2r46CINkXnYmrat2
Hc941pzwdf1U3vZ0GaXd2DhgYgxq+9fswqsjLx
6bfo0CrVJFyvjKhCITwx2Dy2Hl71jpo2UDUeWv
s6KdK4UhVC0HRHi/w9g5tsglEyppyvvrTTRu8N
deF1T4AIqTa/EsS9gi5lWUX2rQcmpRGuJY7ZNY
POlJP5fNG5hs0eQielmOvbTRXM7YS/dzVvT4iJ
RhVzbwOySlacbwj3mrPqNFRjHpP+uLbcFJq83P
azTdU1jZes2xq01zFvmm9QvQwNWDGpnwcgbC/d
xMefrf/vlLd47BaL3dMPorNFAcVn5LyuA1l2iq
bmXAx3VBivpluInVg7c/Fvm0e40FVB8kmNUqKq
/E3sAg0vlV0vuGuj8z7kZsOe4of5BaUpAJlpRq
BWUwIoRsK3/uPb2f9z8zkMwuL+ujyz6pcGXyeh
vTyRGscj514qDAWJeoFZtTne7wC0HYbpBWnDfX
3uRHJjic28JHs+acaQ6PUex6mpdUxR7JpiG55p
9xsRJEVRaGpHEOir1cYMu6N+Wkgrzx+re7DJdl
XiJ7h4LdVMDUVvqbrxuKv62DBnFnadzrWTSVda
t/VyC9tbIZR9/P9lScwTMqYfHiPXD6Es/oSqDh
C3MwsRS2V1+cq1oZ9Ox8GohC5Vl2twRVitZo50
XwHGCy0ti2NmD9zlSb1IuqX2Q2OcYniLHbbbod
33FK4uv1wnSSt7y7jFkCxqMw9sEQcJYyN0veOD
JlvkJNNTJYi8MOgPtmReFHXH9207Ho+HYTN8bT
m6CDyTejOcJBofH9+D/Vd4z6/9iGL6l/RnbVaO
OBvSx/cHQD5Rf9lGr3T32Uf+u94PGC4OyBVec9
4oy+uzX2+WTQNrWVeQ+6tFVd33sXv0BW3vPzfk
f82eXJQPv41+B58TtNy9i6gHBjPHek0LOPuvAZ
3BAsxJ+7gMVtAv54uze5/56GyMdU5bKnzfGO6G
MZZgV+LtZ+qZ9ceRy3PVm1Qj8K346UdRdQ1mU/
zZjJVoLsmXDi+hOJXBsYAN36/++3OIunfi+uxX
KPneS+PElUcPyMPw1Sro+QCVna19Bf9o1op+yN
PK6kI04au/1KyyecuBSoEaAnsf7J/pC91t5/pW
VMBfFQNUO7MvXruLZ5oo+tOwQgQV1BPQW9x7yt
3u0/VBuQ9IPm1vyP8EbqySbI2bCkPhdxtX+GLL
DN7FrDQMQ6GmrspJONM6wKlmGPv6+Pr4+q715F
cq6GjaMPxHXn/inHSK5IyR/pHG4NuElYDMI7a4
zpRFrwjK3YQKJzjSVXXkdRpiB69l0LR6jhiVbV
Cfk9P5HHL2/ipWhXCWrxQGqC2SNUZhu5ju7u2N
1k2FV+Zgb7HZPGdBrW6hGsOr/XLjw5/NjMKqBz
Ni3iKO0SJgn7Ow6YNI/Wh9U7jZAUdMMguiVSIw
JmwLFx74rPt6heMCjIvVSKyf3TBiCXDzmUniBE
M4tXmIu+2V1/eg1jn0YWqiJf9MW/ofd4SivlmJ
jSmB7tTcGyOu45F7K5MQUj4p/Hfgs3KHjgPOz9
cxxjpevPdK4Rm9lM1kjrND2ZO93KIP+P0Vbx8j
ruMLe6+qW1sV1WkFuYPZCtQGyFh5Hf/ZmxGGh8
Wupo3W1HfSZQABUWCNldfxu73ZMBymqcEPBGy+
wxcGbgrGMeI6vrr3mlChUMKvxmi15Q4+AsgDeI
y4jn/vvSZJEAGa8ttcKd0RQuHGoB8rr7MgrDX2
BasFltPJqaYHMyCcq6YLcdJYIHWcyZRbOH60MC
JZG4SDlyNWSXBGVtUzqesylmUDBkP6dbqOKI5G
KYDWgzTN1jnfl66nEnR5mXLknmUZmraRfF8e+z
Qc0izOywVXqlD03cUfSULLn83CGEGMvBAQpxES
XmYBMqjiBCZJKDBioM9wjUZSRYYRhLmZRFGiUY
3ayFYqXmIvUw7niEnGFoovPUENhMl6vVIsjlYy
ibxsii2R41jGMIw2aEszBWrlZa153R5masBQaI
5cb/CDYBqhH8FwOcCvRnssEDDIvPRBQ0lLY7p4
TTZqwKALAqO3kRRkjRSzBaOgZUbrVBZKNbjAPu
hUZShEq+WJRg4YhJGoZ2h1GT9CUZ9hcFTluOKC
3wEZBKAYn/cNgKwdOP4wUrgkKP5cDogJZvMj7k
4cH+/w7SzGyAh6X8jLlB+6WYebrVYcDzuZVdwP
eJkFaV7Ie5l7j5ibbof7goXC3TCdvfnZ4fFMRX
Ig5SbpTH61AXJ/GtRFE2jRqoEWrVSTzsusbEXn
mvjnCLBO+LPQTUPT5VxNdbd+wL1fisjRBvVrCb
Ro1UCL9krgrGljHbfyzxEgOhgqOFFD5v0DpoET
jBtQu9wDvOYZwC7bApsAdsUV2LwFduUU2AQwq6
CCzVtgVzOBTQC7MglsAthVRmATikUelEojeZl4
BrPwvwBshvIFYHMhXoAd5qKa1UyH/CLa/ekzC+
T87Qw2FzvvpeJTi9sufxtPF6/1YxkPNReiKYAL
Zagdt9wGkWnrHz98Xta0orbzoBZPnvONfNw0Lq
afgT/VezZcARGj1I5K+5W2V9+JpVe+snLNw9eI
YEVeP+WrPmlvNIZYGfI97/3TifnLx1Yvnr4Nzg
9bfiTj4sRr7/3385e+ix99gnu1QmA1EGLwIdQv
R+uHX794y5FvIKB0at25ab6F33xjEXYCGMeHqP
6aM/7yc/dNA/raITidtR6xTxX2tl/t/GX5mkNn
D13WqZ/0Iwebb06+ZM8/mjx0XFxfiJi/zjSa/+
OGx1+6/6Wf50ilrYAbF8oLUZMYkpqfpRXffxx+
4OPbrw5r3UdS7T+d2v/a4d/v8z9PWEGdCFWasR
fmGBxaXH/4vwHf7lmPynkvvp6yb4APw+br+6yL
1O67j/TnD9lX74/fH8VamBhm8Hg8Ho/HK4ooYW
I1mG2vVkLDbJzSECAri8F/kDRAI0pwt/8QoP3D
g7gKdxGeP6wE6yGQEx6Uh0ABPPimwEcTXMoDC8
GDieEqmop2jgdNCXJABEbbwX9EALTddbvw9Lac
Co9uK0B4rqdDzm4LZSjH9xiFhLB+Ki96GaAfPx
myO51DouKVG7UgNwA/RFEe/vWqFEqM9s59CgzH
MQP8xOxzfDb/ZTzI+FZVD5eg3VRKJlMC/KpQoA
4RvsgYjhBKD8qJ5mOAUHrYfNH82tJQIRgUAAJV
tN4OFs4kT6Hc/NwBQHeko9wrfGlMzLoig2WITM
YGw6qPc9My3d0BzDBmWKpA8lkgxoMMvNPo96fx
zC/LbXihlCFWLRhTnlHRbLygq4oXTSwE/AJmXs
YvZhrhMywrS0BaFTMp4RYDXRUzNp2g7At8cpyZ
IpDF7LMqpkLGLwb2iE64jF8MoqITawETOHDgwH
WcAQcOfFkLKzXnH71CI/Q1+isljq4Y/KDGZDjA
mtHCp6Ow1pn4ihpUIEsZTUeHCpBQFmqhIzKQ9e
XeiqjXzzsQ6UsN3hDxBKdEwjVye2pCtYEhOoqi
VKKqNyo25YnNoCvcUYr5ca0wRMccC99XNLRV3M
KCzudmNdDb1d3lrKJcVxXV9BaGku/6hm5oM1ls
H+TW6LisfRADzpEhgkVeI1TEf5Me37wX2ylqiA
SKFn0lrN5hNVmNvOWuONiwqJGRqvHzHaDmEaK2
Jc9RmoRuGSSjjnUb84GgmWFdj3QFmsbQaXQHUl
Uq1HIJjQpaeFtmbwxU88JrFiitBQyro3COCzvw
JKH1yw6n+xJLWoK+uTklw/qvI9rQ5mxmMLJkDc
NzE9MAYhC97TYNkYUqoLRYGbGhhp3VIdiJb/xp
9gCOsou3DlbS3vmSiZ5FPUvrW91S4+V4bttHqo
Xg2C7vbfexMoRyuuZlQGFuZmPjPU5/gE5rLwW5
ND7z9i3NtNQlu2bYGVCPeZKmnBflXebOGpXwET
XQ2qok7yRV26FKkQOCjdsunbfDKTsPxXEtiuLv
OE1j1n2riYd6ihZjXKa+yjzDiCJQDXP73LA5Hq
F2ZI76sJXCCY2YlXN5VQDwa/bBkbv5eLhqdkBL
yo0GySK0lhyMoMnm4v0nsLlvOHbakFn5oqbich
WDKVWYHMprYSl2WQhbsmP5VS47YZFU6WBkJ9RT
GwPkCMWsXdr7NLczhspgnuZjp67wl6kV1igXbI
VHRylkLStXcIY4Z3bsLDfFWZp+TSRqgLSwKjTb
6Ais3jddg/6tn6LyqJvr7VypWuITevbWzxcU3U
impoi+bzWbTlOSO23fLcGL2rpifxdNu9VUGnmQ
VJvhnDkH1AiijmbYLmZ2DjEuBzfjwrhFhfNXfo
oXrkpiubfp8qcPdL7EkzSbp2KtHl3v1r0ky730
2LW56wZB2ysjO4I2rOlFRzraC86NudK1arx2Q6
yTibQ68wuVGVVHoiU3bB7LXwO3pq742sZ/eWX5
fjdVdAiWqNSaQ+bjshAcQ2m1Vi9Ff1gqwWoT3O
SjpOqy+cC0RCTy4uOyTP56cNQ2BNPwwjx1ZDH1
smjYzEpt+XEw3NHxmZ13zkcvYq5TphCdOU/4zs
D1qSu+tu3fb0SqLnhzCEJN8D42kTrnDOcmOO99
kLJfWcMGUXontBEXH1VGvQVny67hctyK13AL7s
CtuIXecN0esBSl/jZfNk3ssLZCyhhKpgjRKPv5
kxTw28Ps6e2Lru/HjTdY8FCuU9XOizTd11+JeG
nh8mXSbsiy1ZNY8ddZlvDVSgluOzVLsPHH3D1V
hfsmTP/bz/+H++++uzrcs9nH5VKhmnMWlrSUPA
dl7Ui9LqSUo1OWWmi7NhDtnFX192ySJS9La1hX
T+hYGcfsc2/8MKEYt33GLCGxVgGcU1FXt/Pb6Y
6eovQ8r3+XWcRJuox/J8aw3YwZMBbVIXgs2qtP
wXtlxDGLW+cU5La9WcJstrFrGnwwzzl2IeWUXo
5pzjmVRhw5sAueK0p1VWT9+ns0H0Egi5quOYSm
+wzpXCvLbS+bJXhrs+nYmgPIEVkUBqqKpTTDej
dLZzVXtasyWMTxOm20OkUBXWOx6cfA2p3FRpmt
UqW5rVWzhIcAe1EvinNT1X5D8l557iA1Pdispy
3DznSO21znHOc4yzm53Cmo69V82rN27zkeNAJv
yoXisvjcHh/tfuL7v+709f0f/PVr8ij7ZYmFUm
7DBe1u/TmLAXKRL6se7RPAH752BXcWrTsTghCG
lvkN1+ZHkM5SLkXrca8A5VBKdxIOnS3uNEqVmN
+PxWqVihB2h0qiEo0KHVcUL2JdSmHuTP16l7Ll
ELg1ualXXHKrZ6lA1k9IqNfwKhYjerpByMRBqD
MiIZfmYVzLTt/k7FG7pEeg9vKXfynjrGkqHePS
xuKFV1j7TlLUWvKprCx2Q7Ok85n5qsrMXuiZA1
Ge3zZVurvceMNRnnqgRa8nwhWbIJowLBHM4ims
sLDALIy8kJ93eIvLz96JeyEWjaQUWXHXOL5fIf
ZNnOvA/zbc5XJfk7fFsQu0ILNlza0camnPQXb2
ckuv2ukMtAS/hb3STBbouWnRF1KZCYxZwZv6a3
ZvOlKKCAoRbdqArFrRyKw1No/Vjfxxl2VQNcZT
3dF3aUa77ucDLz3357tWz4GmKQs9CMMMzx2u79
gJxmVbTx3ef56FEHqhpIG/6tNLU7X9JiSQc6c5
G+O1UG3VlXNEHAZsTZTj6+ZWDbjc7zgpJOpQuI
73va1cx4flpciL2PY8nzRzmFrmKXaN4q/Y9SwL
LA87k/FTv8mVWisiOVCuXh0X3sM38395Fkvbm+
UE2NkqezTfIvwm7+mFFrRpZtFYuQxvNoh1297H
dVmkcZKkPUjEKIFlHe+vpzpQSrX9PEbEqewS1Z
QUzOeQWCbb+n9yxZVZEGOk3ggXqtV3rT7PAKXn
/Bncc15tAWZkfMzTFJ1UylQjxDCYUoTqYV4mka
YpEJJnUav1M6hVJpZVz77A827QsiMVIbDt47b0
PidnovvTMrBf+bTKu1U+hPKODt4L7+q4KvUvK8
W9hLno6ZmQn6JUp8vndgsATjzO+xN+5V8odzP/
LMh5kiMG9YjXgcL4oD1QHPGlU/WqcSd5kyKjCK
Kge0K0PUvILXIF6fEsXKgOZ114SzYahVsTLZ7e
U7QWVxVxSr9Mw4Xiz9CmiPDW0XiB+tvXZdIU15
cpw+Ffik2agamdzvu7kzza3rRbMbMpcb5N0198
n79OteRWnraqdQXS8Lcye7TeNLqprdYi8vgpRA
CCj8O8+z6SByN0dHCMAQsHkzCzujStMDQCNjxt
BqOsc1SHYIkwd9DZlwSe2mf4RgXBOcPERlnJ+a
zpWyr0LCSiaWmHFFohOqnoYV3W7m3bTcE8++yO
X+4q3PmnpwzEUzL+ed6+Pz4em7YCaQ5zQODlY4
jrLzyCJUfVHDcAXLeg2Qab3mKz4RFb0qsnZHpL
BDMUy5p3in3bbi03gn80zVaDUKt5rdsyx/72uO
5GW2/cwGzmD5JaWcgWaX5aVMNGl3JpEJJC601G
Y1mNkuV8uG+f8EPj1dOp/KDU+y5Q+hXSIO24RV
IZcmXQ+Y8dXGPrXfDnLYTUHLtnJX/aHahVzrBs
o9HZPtAFEYXoS8rYPqmEaZJwFW2mV2P5WquWJL
5yxBupQ0bpaXTdhR0hwspPgjL7QmivE6ut1Mgj
3z+fDbR6vVDobA2eSFC+8340q3zZccw03ufFl5
uwJHb1NPbZspQ3u/tRyUfwZjMJt+Ves1UcWA/x
ZrUCVfI78aA5VyrnfzyxCKEBfiKI4mQa5wVzki
zAc5KoOOluLhIxqF0omMtd1TJqsikef1BAt+cl
rbJ2DUFQyQiXyNd4BCCa1jimWkOA19Zjs/0h9b
4EEJi4Bcomh7PIY0xp6bYDTD3RvSNiToihXFKK
cRDmqfe8p0O5zaQMM1WWmnNsrnmSftpGpMkZFf
DNQ1IHLc375Mt9q/ssXdekSNamueCmB5uecxSJ
pJxpxXEn6dR3uk6Qb2a/pByDHMe7/T6MNxsAOh
VpT1k59JLepL0SaX0eKStrEaCyB2haRi7Pun3/
RSrON2zsr/aKphttqhOu/k1rdAadzvIOTVJXEA
UZtPSzfxlX19F7rXk321TTC89wk1H8sYP3y+aE
73w7nfbAkzEuR2GQjGVzh4//4AXPBqNWXMdSsv
vIT1ELiEsl4Go3bPL0SBHtkCmcKQY7ns53kOeW
9hFLdBf6qX/22gL7Pd6DV/7g/sf2PIwIcGRc1f
q4vLrqDTtd8b3GU8aTU+TKGkdbq37juDfuvMIh
BPRf9OTH27/r/X+R2HwG1KUDVs/0VRuNh+cvE8
Xxlr7pdxsvX/lyX8O8+mnkfQtgD8FvXf3c3qnV
qH1Bmz1bfenn+s/LZVXpwxk/BIzeXMyOJxwe/L
s+bJlgabpmk5xcxtMJLYlG6NKZIEAG08xX26eH
9Hz39BRA02/xw2dHAEef7msQXQES/zlzJcoz2v
5HO06E2i/G3UNEvNsM8aRGl9Uc4Xjl01t7zSWP
Fnvxv/bGf2lfdrqEU0b7LTj+4RN/fPDhvX7Ns/
8/Sncw6B0M9KECHe2SPgraV3pyVywvdr3qebG9
cw5aNau8GnNYSEOqp/k8RO/V6WNYPx+Tylg3m9
quHvich/4dcFBJ83TztT3+2gk95dv6f2RgD+tw
fBCjJzqES0bQLc86utDGr/N5v2f6HXD//4/Wf4
O/H/pv++EY3A0k/Rt41YBqC8bHWDQU3/7t8CFw
0/Dc/gfc6/wiuP7/u0e+64bXZXbE13PagMfwu/
nZxS/UyV142vODcfQdy+G/SfHniARjqbE/jv6m
G78jgCf3DkdgWK0KAaCQAZQygkIgFNqUHAojhc
sA8c+AHuOrvz1n6tLm0/s+/S886OrDtyQ39H3z
8eWb6PJw70H/5dOfvKxeqPrqrp7P/8d4vuQ/ex
tKf+lU1GxFavfq2T8FSHpZET50px3Uv/Q3pNPq
MV5kVEHczR+QykQux+aygZoLrXAXIyuY/559Yj
NkgAkmWGCCCebDmBlH3ftsyfP9uydfnQVk+i3V
x8OvA/lPwI8+HSJFqQbXA3IsRntVhc8QyM4/nE
U7Mb+sOGys50jGwzsnyCB4V5INtKXNIKJLHV3J
Ii6jIPjgQwF88MEHH/xQXaVv6r2cWUtIxe/1vu
IRdnytLsInLHzTHERtxnvgP+/j4x6eyNe2kI/q
zXUhMsFudKf//NDvn9Rr92Mj9x+SIFNcpeFKXQ
y2+q3wf6fD3zWAjXfmyb+5r1d91Myvmq/qYIzD
vBxMLNc7/ZJv+r4EXmPGq+75cyb7sY1xJlBvPv
VSm3yciX0Krr3wPoQ/GNDwr+K5T39t3a/Fb5zd
nKE7327eQ7tVRlOw/x8Wiu7/4mb8NfY3YfY80F
X9wMCna3/0XPWP7cMfRV9ff3i3euDaF8f4ayu6
aD25N/r0djz3Z3Fdn3wIJK+fM1uu3dykhSsv5W
urRfYSmy2VNEo5ykiMuQzXEJcjIDk4DF73O0Ds
CTV9jM+v5H/aFAafoHr9bGo16wn2Jb/7Fp/E71
Bb6Ov6g1/MOsQ1Y9I37/H8v5fua5L+b0v0+8Fk
/3PmKe3RuxZh1uPxB/2l/2Qvg75ehJdGnJfI+Y
N983K8UkmixaCE1iJ3m7Rsvn54+sN+ZiZ1czoV
7VLduU0qmUCRwErYFVbCCliprAgsrjJ8JBHk17
fFx1X8/NodUWrUs2XhgmS5EGqAZL73db+1f+XK
7rSqPU9hWz5xcEpp2otPUr0xtpDOOcxqSHXjtO
xNsMNaVkftyrbPrBZDlZZQ3JZqLlZuv4qvNnnT
i23KHC00QkmatiiNGkinra7SmEqSHYt2gU1nze
EeShqzIFEX9sUK7eliMVaSYfSmAEGxIMDvVSpx
do7cMy/xLDxqn92aVRlzl077xI+eY9FBmi9Vhw
0Ik+cWZVVWpwEuNTzOXqxabmVR5Vh4x1zN9X5C
3SdtQaOZ4IotTUoIHVPMlQ019WDrtkQpL4/vQg
IH0wuKqSu1KmkDYXFcIczoCyJbrutSCzE8xcKu
9klm21BJeXTbZOw6WbXvu2ANJ8nz2nLciThrIT
LyTS+UASwVTkPcVM3UbGjjiXVH+UzP8/1qAQ44
4IMDDjjgEEcVBoHZ+39Um4M3z0DbNHe/t5720V
ce+VfwWALkZ6geFnU82uA+xMdf4z92lh50W/3m
b4bp26Uz+8P5uz7d9qtibx/503wSN5tIz4G9Qq
3z6sDxm0Cc6D5FQ1p38/f6uU9/0Xsd+KJ19d7k
q3ezbgOGs94Y0revDp9W+jnko5XIuCZ6bh2EbS
dQ351aP7P74Cus15b2Nsxcze7BCbujK5aIgy6G
RID3YrvTKzs9TtesO1v6sY77fKs4FzTE34QJCF
u5xI9ZJILVzetZBIKuEwVIHY8cjxiJKOnScQnG
GW3hq+ffV4+JsHIZC0g2PRjN670ogKx8fJC1Wx
J4LG+q0LBF630i7godFS1F/e7UI5whiruwTKl+
Qx7L6lFBnpAdX16NOxcoC5uhjmda1NB+w6lfPg
09NLMBT+U+RWBuVkO+YtnrnODiHAn2MsiDUvlR
FNGsdjZffaxLeg2HukIdNnWOxHdN8li3WrV+Im
i1OlITJ6HUEaIRzB0b0EXc2il4uvql0ZnVNXLB
KkFXrZL2lqWPPH1+rSmOUeSKaqcyP380pjr3a+
RSa1nj8KbO66yGh3WmY227Htx99fpVke9kd6BX
A+FL6/P2HNqM80R6SZ5jhGh7LKepVIdxJl3yxf
LGPPT6/fPzXGtBNo5ezwtsEYFQtS5KR5yPTXdi
IVO99/WjLeuU1zevLoQVVfvz//4Iw2Q8f/R/fu
D7vusHWiY3k9M/0P4EKgjwpcyCWlb2uqTThWUw
NpxBISCTyMJCJoZ7Vyhp4lkGp31AS1b9jLEXmu
6OXE3ojnvJfPnpw6243LlgUoPmi8bPfGG7OKjL
OrNAXKFsoeR1Z0AYfY3G8YjT4nkoeEUIMTnUi4
f95cznDYGuYupJhss2mlkQhz9uMuSuNXJa86pv
cIAlosrV6VpW7HJPa13l87WIIWibFrdSSmiW2h
kCb+6gzpbs8NudsdM0TcOrTj1TctOm+S9vcupE
FOQTzvhcn9V7XOVbkTDLxNIuQ1tpMliS4vpgQ4
7UgrrBwcAQ3X5tbR9LQm2QgQtR1UYXyt/L0Zov
kDCB3+rlkHICRTEqqESTVMGtEPa1JMLVHxhZHq
9IORx3fH3uSj5bSiAtDHqaVdCI/LpW4OF8HrPB
v1ek433S4iAMTKSozLJ0OfIydGRoElRNAyllbR
L8N5EvgOeqQtMPH/MpjrHrKe8NyXL39EJiPcR+
U5fQpofFmgQDcdWI+b7OKqz77GO9cDTKISg3Kc
SmEEPCUjBJV75u/zwvkrSfz2Y+zV+VjTeNvfXB
Z7WWt/AR4SMDMUIcVAia4pm6XJqVTV41RpNUqf
2ws2YfW3bOFFWS4sKQTCFbW/TJKrKK/Tq7tbz2
98thcoVS9qyhoOybVMjJizH5YwRpFn/8ar1FoV
5top3i2q01WLXwoRroEt5kFGrRUVukllIlm6Op
3X2fi9J6iGt03seNIo8T+ewsHhzOqhwaj9nih7
7/v7K6dEFl7bUOxr/iuqiFqvTKMl20TVFv2qL6
qK6zKtfKmqYw4fTRMwtmrC1bSUFF3ZKWEOVVM1
/eEseJvlH8bvJqHxfZ5Vhr9FI8FkimLn5/b3Tx
ZHXDB+vXGR3aQ590TVmo6eqiagtVUXtR0KHuN1
lPepZRN9DUdIUmNh6ZxGZTHo1eSND0mUKKFn1f
E2uMsvHE5yIOY1h78hSK0jUpIzV0KhAE5masxW
1Ia0tjNi0IINoq7hqlDvCFZRgp5L5CrlGn+rbH
4lj2TOKO1Hqt4b/ZMfXeSdl2C5g5FUGUxfYT0G
CnjXllWlbsD9TpmdAja64WbUXDeFBJebGcHWnX
DPBTPaQRMgDgo3EB7GulrwW+o4De93zFd3zTew
RZv1/mDjVBsXcmcc3W1rPN1ebCpmGpe56webl9
DbSRP376cHcM5unkI/qWN+PViwVqMM6THBCOvN
acq/RftRYPPvHBt67yGZoSuD9dF9AUe4DWs11b
qgdt5ruLNOnev9+uLl26NJfRiDqNgsibfxfjRO
B7Fm+bMIfgv5+fC8eyKf4U3CJE/aSjZf78Cj7f
PthlGOqrPvpwQ/F8yE8giGprDhlTb9mzqM6Nrr
NPoREAHpqMFMJ8Mlde9cyaZ10xmTgfdU7RGWyc
1XJ1LSgCZootsm4ZiqIT/F+walvYfIh01zr7ZM
lPLUWsOnOsqrQbd0wfKJYVI9h6Aa6xxxBtdV9o
6Dp6A5E35I5jiiMMIKUrPtPnTAe3bzWSYpcpO/
P7zMHPz/OIqGuqdZct4EtGx4osiWhQ8g0sCA5p
PzuHpDk0E1dubQ1eR9qrItez5TtiQUNIlK9Qkr
icZ5Ck9tOd7TCKcuyXm8a+WUA5Ymk9sFdXqkc4
PvH445G3ZjicnxhpRe3NsgCZgW0eUJKU0zHW93
mfH7I8tbRRQ5Nb26Hq8MtKTRK0SU+leVVHC37g
H8IiVNQ0NSwpNLFruaj5zQlrw3tn+vi6dUD5Yn
8Z2ttfP/2A4AzN/b0YLGAyr913c0f9un30xE1X
nXRAiJ+D+OLr11ZZvQTVilOi1AmTNDvelddvrN
EUFeh5rFLaRVm0NxeirxxR8tBn3ckHfsI+fGQX
3qc5FIQWTHK2erU9nRSSp64koJXhjUPG0S1H6N
TZBjCDYGJ7y4oafKD80QtO7QtxZU3j+WBw43LV
WLXXh+6gKZuZsZUmOyJgudGDi1htQUQ2QFUVkb
3tRBXzMg9CQNh0nzWtZL4kh1KcjzXEkAV1uSmr
urG7MgQ8m8YzKRFPstkVI2cazMHqCX3L6fJS5w
3sU+vs8uXYVC5jQbrLyyf+6QORRrrCoeOQNk9B
4+4+4EZ8XsPYyUMo7BpTrL3jWBnen/1A4BOVxB
x6AgDNha9jKhjAnDWFvhCp+OK9WwRwq7S27oNH
h3Gj1lnCmhhjCDGl0yIk9POEFnLTS/ZCu1FhT6
PR6G4sajcpUDQZlrYSc/W3SE38LTHJJB7FnBuw
q8nEJOqnE5emBHApnAmBmXcPDET4BerHRTp2YV
2ox7oNHwqhXmi1LKLO8xg04eU1SUTVEMVmtIxN
3zFk79urqj6jMbBFP2ZcoBGsnYjFxGvJMZpnXz
MZRo5DO42l1BtRJ5jZP1ay6BrT6J1H34KTpR3C
JqWERmVyTsZkgTY5gUO93pluLYCy95BgHVupws
4A8B0RaUeNngrqjlUhUs60tXCKy1mm88wEZONK
4Pk6JA45QozaKlBxHqwghWmnmZy9Krsmdrt1Np
tPbLTnna82bjPg4rZ4+Vx1LythhlYSvZDi5ro5
7SHqWfeW6+ncBPqWoyPtOBLG+7Cg+ez6kLCf6b
i5vVHNuoNQhWf0HiLcU2ECW7cAvkAlikCbuqPF
7IntsCUu64woNx4ns8SSOLYA3AcJYe2YYQVHhN
u3NvJG0u2YFZXW1m72HsYncCy88eA3VPGD6cgk
fKkY7syWWVZdUA4DS95KvsSr1SaM9Zfu0qfOF0
GAvDcelLlUTCun8pt1NqM4Ei0G8NcQ4P+X0waS
/1K/C4oUNHWi5IeIzGZqyb5VTN9l31M9zk73PD
OOuyEBrIMkeXC3DM+txEBIY4rrTIxXakLt6Ep1
6QsBZ612Fc1NonymKCu10rUD4PxAa8rMgpjf/t
Y2Js2OUpwym525QNgh+Mdn3WAM540+bpG+QiED
pSHQy3jDyS4Hm1uz2rbwGlZcic4/61N8TrqPWi
gImKOVRGt17/8nk+Wr6PfecEKQzTd3I86+ombu
vz71cNlko3FeMUpsZxny0LGEK022n3aZfBpqGE
KhSkVHyZuURq6QVrM1BbnKcCevfG9jLh/Rw4CS
JIPZRxWqB4HJp2iO/pMwrrxtTZXYR9CrrPjatZ
sKWBDpM8voa3Nh6vHyRzZ6uv4XTqoPAdkCD7cy
ZL6sxbENAPI0Z7VWqxGes/IiDkqI6bz5cDJJvV
+Mrp0Mq6fTUiJjeIZr/I7J4XqP35c9+ppR07ju
xRQViC8npoaZIx1A1xOZtGK3Mtt58FrRC6ulgG
sJx1SRO0ce7eoaO0WEhLd8KtLLnfZiryeiIQRy
mOLrhPYTva1hG4YVFqVYq2YvOi4+WvK+AC2BxN
c1438j5/bqUkJpwP1a6Hebd49izdaNhfbPIHpR
cS6XJLNmwQNKWK+uAGTOL/Io5LZTgWAzigwgGC
qvnHaJ0+X2x7Mz271ceiOmt7nfbaQjU771O5w5
Pt92Ng8wKfhWwKroCvfTzmV6J5yGqLbQZOx8il
gnEGFI0tfX1hA5vltsFxBDTEadZ7RcRJGDu75b
LAxQQDZqD954cZ7EO26kA/U3LF6NxkhrTqSWlj
lN6tVQDsk1y1ormqA359TLgTdEWGIl4mvNeUta
S6whFju689rOOeecc845E8LpDz66lla/pl9/Ox
xONb+BpBgkHjas+LhjGaqK47b3uNbUdmY70d8/
Ho8Z5oYGhomQpBf4/dx54de3n3Tw+iWdJiNqB5
n5t57L/c1XU/TnKMncwruJMK5IOCyFCHARRCYc
UGiD4EXWef3PEzKZcPi6CsbkokRBAxcuBHiRWe
CNP6xno2AWJHhTHxynNqYbsK7Ipbbnqalxreru
NjV2DRXYs8my7/e8KY7TtCSFIVDUpGFYFoFNJp
w5alENxXQvEE3yjIod/j4uu6ZJVNGXDZRYXVv6
YRC3q5atJ/C0H1Gy3xQKigJujy+wKtbmc7C/OX
YzFzvptBc+OO20Y+XTu99LXu97QX7l/wDFlwbh
g0PUtpgKFUwA3zW6QtOsiChIbeo342ELfnySeQ
2H8zXq4nuX5aqg9xRulY0LkFKZr5or9RIVyvYu
J4JAUm208HMU4oI01Xl3vVGpD+SpaS9U2WaUXb
dKiUAi5vbF5tV6v+744dPJJfCyo4XVGZoxnDjy
cyDTahQSMXziPUvxSqq512uH+c1aYWDK59DyOU
JpN5uBI7MHOzkopEpnywaFWOfLqRz3CBZBajSY
wBEZCseSacaE4qkMClqtLqse6bQqpdF2RjvW7A
dkwwFwTluiDc2ZVd1eMymda5rPRifmnlfFqL1F
YJf0LKNQKJazZFn51CttalNhtmr/SJ9pIr3Lgo
Nn7xODGZRYg3W9Yf/8IwVFLeHMqmdaw2chiTV5
+oXJpG6zy7di+dfNauZoNX+mLF+czBUWKM22cP
F8ny2n/BC10FI1Y4VudpyWZrerWGDiMIeoORGH
C02J8sV6vOzr9f9QjwS/z3KpSQTJ4bHVOOu5nU
M14VLDEhGAhEUM8s9JWLWa50IzUFc8bT8Im1uX
E+1DIOXhYci5uZLEYRF/cn3uRvcHsWs1k6oGSt
QN6wL54TEKQrMxNpUHtleCM5ucrGcXznUOJEbm
IZAyoWyOjgQJwdhclaAPRfkcHV1b0GLNOxo9DN
flJmlCVc2VOg70eyZE+qQ8wqRmAX4fgeClrqWn
qpmdSWwhMhSfDZDWbUYrrbWIYIlZ+ldjz1Wpso
MU6tjAaQdAUlUfjjTtrO16Zos4Mi/V+qTI2DVB
mWjyIWOwcL/c7BSV2uRvxIueLeXhFlU86qYtZC
9xqxW5nY4mKuH/4Gwbev98A/ee4GdHSyEUSifm
Rj5XiEXthsnKgiK4beYHYHF0PvdMgxvXADmWko
8CBadWeM9Nw+7Na7YBFRqy2sPR9VUA2p3M9S5b
l57aeyfJqRxR8nOaBGqmooNjIIFHHV1CiS8wzA
UhQ7xueXPEy5HlP7x3zbIii5xCQgUtUNmdcqPl
PJVSMvmruUYEpz2kCbWD106KzSA9h62gJo2ZzA
5OcQHHiF0CqjPH+SveugmHMIYezd6VpVZV23i+
y168yuqL1Vqnw23Fyr72R8N6Kkh1qj+kEssjbc
enWENVVQ8HKciCrMQURM4PL/+f+bGp7pGTQ8NQ
bS8DkNWYND/40sJWGExzKypx1paE87IYUUI7KJ
ddGqBF+4K9HrKZqOHcb+kPuq1oKbW2OvLGEHgh
h5i7sGAtOS5t7kr9iI8PgxwyCJcFJ3n8MKVqZC
dsfma81qYD7VSYw0GkL7f2YNkhh3L9EgUcH48M
NeP0rfYO0arhiYJC8WDpk8PuUBFbfDSOO29m1h
aR0BoWkPPTB654fWRN6tkipQS9fsuCRqDyV36Y
yZhdTHy5qK6nc7Yo/rOh9ZJF6yn1VnhNWbbCG0
q39fZNJyAZ/LSFM79nLEKlXcQUom/8cD51q7gl
oV096J1frC0+2XO19MHqyypJjK4vn5WmdKPmtN
aNS/Q0RRmNVbwceULJnh+Pq1/QqZmTF/TWfcks
b5BY8Z35N/PGRiNA/g5+6kMKqaXF87LQ7XXYvo
eiz1fNdjaelzTGn9otRcJ23ffNNCNyER0sqRNk
Q7TWM+VDJ/I+vTtUjZaqGyeFnTgw/s3LPxvf0n
eSw95tDTwmzcE0rf4iVLDWMwerkX9DxxitunOJ
8lSoNXX0jImZlzXsUf23ooHar5fomjFzLGvHOr
rEfU0U8O9nth9qmZOYopHC55BW7P89GLqMR1/B
KbEzE5HgFzY8lMPdm5hGxGIiH2b1/lnHNkrOee
kGr1V/Xz3A6BC5esAPkiqK2zLHhpOnGauaKiFZ
Ialye583kBUBpZbNBaN9QYuiWpYqinuvlC/gVH
pxpjS3Kl+FGI31KaoDqN324r7KzW7ZoIoeRXTF
mQYa8OipYJ7LGAmR5Z8UUxcheyFgOYF/nbxIWA
RuK8fNada21nuxScXGgKS/Nibbn7IOgnXXLE/v
XVxE45TyGz5sW1kNL3O++eaqDO3YvD7T079m7q
Z4nxB8cYx+QxIlEiNxUnJd1XFaroxCGHPKDjx1
fXaepiha1A1Dn1jsvgAkliYx0NF681UEA6V0k8
msq4xudQhf8rf4hezmi3TOI0erjnmAgeuf3rFd
c7LkKI1C0tUKpgkD2LHtwVTXtH4tI52gbGsYz6
kHlNrdIjJ14oIqVqumxk4Ehf45MXsstvB1Ilv3
sLhn/XAsfV0pjbVrgIcDQ7w7JPIIr11IczS8n1
AOtRcFGwLciaXLXr+InwAgY0Bp5Jk3qS6q5AV8
2pankjMiDLyak8qFHw2lHKByovCosq9wsXKccL
FysIeKyyBfZ/CdXxvsA/zsQz2RXBjLMs9xCTZ4
0w7QQ8u7H6O6oekkQ2Gb7JWndWcXri2obq4tZm
qEIqZPj93KX1tFTFcDz+n8rremDf/mvO/ax+eS
kINvOMjVC9Pom/tGKFttBe288fFXeb4yeExMo7
0r1D/J/NJ/j8Xhh2v9+ihhmYefhD+HbW6w3GGt
TvBdtcAN1NcNeVm9sXU4U33qaoEisqzYFzYxuo
jP4ck+Rof4djIFO8Rfv7gkYadpQ+ij77offTgF
kEEFhvMIb9LbvDXzC4NHFwC/O76mxWaxcBCi1X
JUV9RAOoX6BurrhrZMWt07z+oKvacANRM+yZj2
MXpc73ZIpjqewZ92LaQZXN048ULbWVgy5uRn9J
d4NXc8wROAJhfVAceXODi+1dL3PBYS1pkolixQ
St/KKrSUvo++FvVhlRKIzLWA3sBVa+LHje/Phd
o4Yq6lBGTPg9je3Gm4RgHYGr11T6LP3L5ARC7F
30NrCFJnGekOfR7BW5sp0O52YEIiGTMFHoQp/i
hWFX8Unwi+in8EnwPcmLXa03y24brH1jb48oVf
mns3ET2bqF5NhkVmKakDURMCe/kIHLxa8vYkoC
mZ/BZ+oZc8ejh4xtX5yeHst6Rns5rm1+BuNTEQ
v4VtqO/fKuvekz3kvcLH8bEPDp3b7tfdMmm21B
Bz7/zmpaNLHXNjPyXdLP8MhXjy1YyI4FOClJfl
pz7IZD24Mugfq9VYU+1tgasyLcx0YoB3qVHGYI
tOAWdgdOjcPGjKO3hIi16E/BxiEyfkYPiRn4gG
WcRQDPJ39h2gsfz4VSSD1KGYL5tgj3SLRGpMNR
Q4pDHaTgHI+8ozmOzQAzrl3ZZwg6w4me+wyZHG
2LKoojDBfXPIGbBRgGJZir4TuRn2oUMe7sFVg5
IzyIA3HKTJMGEsBYeigEJiZ/3J+5kWkxVvjbKv
gYsj+0QD+/6Gprkyw1CZUN57d1lMmUzU9eI7Yr
KQnp6wHyDsADtWrkRtUUs4+aC1tPLYbBtKeW9S
mYX2cqk6Nu3MEAqxm4MeWLfNjM3xeN/tqLnL+D
gzON3x/UrEqFedEKxnQ+pQ5An/m9hJtyy1D+w+
w7hT6TaMg+s2T7TcQ0BIxkuiM7H5iB3Hm5epjO
Nmjry3Gpdl6ACRIQy2wL76p569cefzNvuXWHAO
Y62+7k+XZ7LkvctxmZfEb6Cngtf/aDgTe60FpZ
z5vYCjqPvGCBBiiCDpGgLT4c8Ribs7U28ta2nD
In/PXg98pPpQq9M9Coy6q9s/lyzDJbNdQuUSvN
yy9OUoQhGKirV/PEtbxY7h4Oou8eJTb4K3Se19
S06PGqvn098pRyEybQJKrlCoCIlJmjvC0dwcus
4y9F7/HuE+z5bmxv+5VJiGixemUV5Yw431PpX5
6V+/jIHWAHLfPEu8A/FTtghiPevW+wCxnDwQg0
XABVk8DOXGFrZOJm9Ap9PpdIN76N71Syd8HLpI
SDGGkE8YSaIY4xjggYRijAdEBxKK0XfV5gosg+
+KYnTFaP7rjoVk11ByGkokEolESWwpSSImjdzb
rd93m1cRItvYuFBfhT9HBv3g1tIwqJf2JV5rcy
AMF7+s9HR6/fqsFHSUaPlAk+wJNsFP4Al0HUXg
0R4L3+sXKppZbULDwAWdun6OkTbNH0RDdR3iJ4
R4hT3QHNHeWvmyJS/oakgTmSFCtcWdPLcjroc8
3ETUqG5Zw2II0NTespCZ98jRdi+R2enzbr1sGh
8CrMMqBy8GwmcL9BPUA2E6+2b0UWkN1521Metu
iNsRfTF+onvu7rUYGmx03f0fvc1Vrbokfxnxx/
6jbrY69XVd1+pUp2LSvUJteBPRuv8L+RogVuJS
SgUliCH24tpSmy6MabWjP1c2PurPv/T++9f3pi
K5/MP1jwZvPPrJkWteUETEsnb/yG68c8stb/zE
nZ6kdB10vJBqdFPqXbO//6MB2l1037LW64zjmV
bdf3SG1/R1g5++KWPzqQ73DnWX6f4K+2exm6Xi
5sEwWkf3MHuyxz5c2te+YS7jqMW/ePUhtc1+Xe
MZRXM+tyF6RJzw9+B41k3YehPBvubaW5uxv1nc
TynaA3nQH7nzrq/YDXH7dPyv6ml/F1ilVH+ue/
fVa6/9TfnFJz9YqxpmKQ/Tdvyfyju3Ry9mYEDc
mjGuSvKXg6O7gTP/tD2A0Stnq5P4j8fuowGifa
oT6v/PPTje2V5vCyg3rmQ7dW2t3tx/0LWPlhEs
OgIEBQhQwMA6XWMe7V+8Ba0/fqy97ehGQ26I23
4SNyrDzM8/kufuXjsQ0jJMvX1Fuvs/+r/xtAxj
qucN76KgpdGdx5fw7ToA9WFw/gKZ6rQrYxkGH7
9A2vAmb7R43eygggUm8Az8mSgvlcGnF1PwnvYq
8r0WAL9pzncAtQh5nwaiw9SaFW2lr7CE99cS0W
ENg3tAoCS65xsN4cuu8wKk0jNU8Su3RYr/jyLR
deCCMgKHf1iv0Iz6ynWo3PRbAXxWyAOCf76cdu
2HsLsIqqn3kJWr15WQnYdXn7UDAl039ZT/mY2x
bUJlyC6ALnSgAx3owgx0ijrBAGGTLobDBUv5WM
GS556tiTIriqmwDj1HLfP4gxqrM5jhUuVap1MO
IU6LAhFyWO8bq/1OyiiPd9/lUCi7v5NzudzR4o
U2I0m6Ica00/lDDGpo5jgaHMma1BmO57NWlgve
5B/GrEF8F9YlZ60Idr5JMvqjkiVBN72wzBXQi3
EMtcA5bEDTs1HIdgsuly//GSzQdFCkVz9aOtzs
IPPZUQhYvfSLLp8tldosrwTEndgYal8zHxFc8T
j5j5bmNGERFmAhdZGDMyyIhYArTxEZbeWVigJv
MDYOwPVWFgJwkL5v/+7ddSkQWwYbf/rMQEAGjk
T//34MBeZg5GrhKIoBGoJw8QfiNUP+ykdAGvHb
wL2vFUP+23KZywUjfryRr2iS5M8WdTA+lrLsZc
GvB+mLsiimSv4dPMzlMLFx/RwxQIz+XqwxB+UV
FxgwYMCAAVPZNxZxN74CWUeuk4BMyN+TiHyzRZ
GcNKQijiwIqhVgWpoK9KALXehAj3Qbmcpdavon
ZnHPLWPJ9TsXxWm6nhKqBynl6/0CA7HgVe/seE
+LIP6RuFlWIUasWxa1u6It1XeGUxm1mxGGzN/T
3eRlqW4keTMRBod2XoNLBxKmRCAggTTTImZU1Y
9fUHuW12OVVu6AQ/OibGarXdFtLfp+LfKcwhK4
XM9i2m2Vbqp5Oaxf0fTytkLceGCo46ri0twnkd
COkrlgSynjVAfdqYBCSj+/ZwhLgILG9b4vAoBW
VSzxcynrQ5kV36ucncU03+w5pwoi8CEi5gs4ta
qBcFJiAWEQF7VMylzLoQUqCcosh0Yi2Pnxm3zp
pslbUIQNPy8LU9H3b4DNwiJx6IOd8zP9K/c7u6
H1ZLPSpNCP45VfyM7sjJDmdTRU1A1/0O/UFONP
N/N2nr/CH5XW3iKb+Y3Ald+Ghha1fi0xpGo9sG
pIhyR/WcFbMcxWpzLcCrXuE4ZUrTtodMCOlC5H
FvbJWIfhQ/QeUHcVs45BdhasBXkWbEXcgNVZa9
E54FiL0CsAHbKYPQk2IwnumSDoZj5IoKc0DNMG
DcG0KQ0S06Y0iGlTGsS0KQ1it+EiQB4B8giQp8
G6Kv32B//7+sUwcUdqp/hhhbr7Cx3S0l2A07W7
tqNQ76ze98VOESktcrhu1h5KqJ+6+PXoRhDD4e
lteG+hZl9rT9btC13CZ6qyDO/pL0fvuulpzf4w
owc1g087EZukI4/hwxPTSV+0SY/5Fv61np7SlH
qUySitQBc6ynigpTRywPAlyeQ9RSJ5pV2qdq+0
4idxaKJMunf2kChBHIEWHRQUhXgnqe7ljcSBQ9
dtSFnHniNXbozUP5MQhbn0rbV5D8IXbJZjjkTS
p7+q/ICotAiAsYOlfBicZj4N5fzppEiBK2zFtH
WMJFyWnZ+H+dGqXkiz7QTN8cbtCk40IdqmPERG
JdffL+LsQOnmqetSMruKTpuubBlnMyaAXXzww1
294b5G+87nNXMbdNBwrXEgYTwJI91t1mgGn8w3
zPeVvppSDrUxt+n1JvNa59aYEVrmQ0/pYTajq5
k8kSgu4hbQ4pIlCN3C6VklCM8xeEVaV7oHf9iX
kkRu4a+skkTu4FusEoRu4SuskkTu4A+sx37rVX
N1W36PLI/r+yCNJsDf3yQC35xcBbFVfnuGCji1
gAQ8pOF1Qg3MjvfGZ2E2icaubH3fkevZTvyPLx
q16tsOkyxQZbZwUQLuu+/8KEUmpWZwy2nlYl/U
ILR71y5FrehlZbD1n2VolGxgjo10y+uvWvzeV7
rg7oV714JEIeqbCPuhwuZTNpaiKLRv+r7ssjcK
VFnNPJREUN3eP/ei6+dZyk2vnH3bYVygJ2ydoS
TKsNv7KxT0XDGJs5RjLRXCC/eqUYUMYCVAKzub
h8WC7Ph2hrAV9O3eNYWQh2jinGXu0USUug657T
wOVKHTe9WCQfdn0tMr1v/GO9HwOcHrsMnAH7vN
EPBFtHjgsV8G4OVeEYHX0TnQkQh0JOmF+JBI5A
Hnf/T++H9R9VtB+W7zIGbY+leKa6wv8fYwOth8
ce+7Hwnj/7l2H0tbwpNeXv5jQbt/2j5am41aPe
2cTdIbBt9H1bV9XA2jqWDZQ8Mk+Phuf4j19bKe
LjZ6+LYe5l7xKaaEJfnl1HX4xIhTNWg3ezp1br
n81mux3KrUHBWQBKXgBZCEcP+tvz3Mf69azN3B
GyuoNPqZz9297hf5n75DLK9l3PvEfQ98FbM+kr
lDUCk//OLiT9sRq4YpVAnp8tH+mR+Cj3a3+p9v
WvXiDrPfPVq0ylVn90lQJ7+2Io7hO+aA+YAD5L
6AjAcCgUDmQgle62s+jX81k1vnUcIUT4qK7vhp
POWPeL2OaHnu7nVLIjrNj1hvwLr7P/Z/CQa30f
pqW/07oNP46bYaRiC8X5/6py83LMO50JapXpY8
huZH9E+EteF1nq2Q5vs1Qr4PyWonY/DJxRS8K+
lq6nKHMlCSwCFNdW308MX2zhA4oxsZO6SVqo0O
jvZfUov0CoimYdrTeK2BW3gi1s/3+7WS2fK8HJ
CfJY3BW+zr9++hIXC8a3WZusAwvjxevSUjfMz/
ysZmYtY0XgvabcfQRdfVAgS7cEMCAV0nCpGQ4l
2PCYG6SeFVjwC77UKFsShUaqS8Ub4f1b4UfFcm
3zoP0NbfuxdXMF6P9a0fwc+0yo0vWPhdIS6fnd
ev0p9YVvef1eQkFIFnFc12L7YvZs6d69nSUBQY
vPYu4HCQYrdRhwoFCEJYTvEaAso3Jk37NKEhPg
ypOKTlZ+r5ad5Tytni8vmRK2PXUipHJF4Ex6gI
0VUPRPxN66+dQ7CnRX8P3W2ffLM8dF65kydzOX
d2jh4JWAvFtL5DMItZ9NDFbCL/1c0mdjm0qPTZ
wNz5mJyyf224p+SuX8DOD2beRKtzss1n3rtvW5
/ark3JxgNefsQNysiYM3NnMmFiIuZRzXI82K/z
CdOi4UfVojSVhLnWajE7mU3/ie2TvOzI34vvmn
rH5M8nrdKKW8TtSE4Pev0CiMWPKlJSiB8tSm1K
SU8U910/qiI019ymX4FqyY3wfk2E6sLrrb/t37
kDN+8I/7rryEYd4f9YcHVTjvBflHADjth2zMOS
EP7FJTbWCP/awk10FMCpOAAHnIXO69G7QA3hzb
SDIOwc6w+sZD2BLoHAyrEJgA5TYlQZTXDZqKAb
bAZKjipvtIEylG2dMpfF2zpFcFunCLQpWUqyyY
YA8guDIcGD+tW3/v3F0yJYo/aRl+Ap7RwfFPRT
65+l1+0Dgb7L7RUvUU9piHizK1+dNNbfoBaGl8
Cft+QZ5C61CXwUzJAylhIu7lYxcxC8iGkgajzD
+RM/lTSf6SEM3tkebCkq/2QTckRClHeku2vLku
ogbKfrVVIJAC8Tj/wJaKeyYwjUcHr8+iK84CLC
eorhwyWDFUUExOf+y8tMfbwSsO7twah7dXVfJW
HkDr5uNsGpJO1AaRP9VytCAblkr0K4jg69v63m
SmvlWuoUtdd81MKYy/CKXXFXd42Ri+uKJVC1Pc
ssix1iMDsaUDwiGtCWYrAu3Frci3lc4UzAgQMH
Dhy4hZeSqsaFmfqnYOD6v78JuVvjm5M7h+tXqT
t5Y+478/VOO3o0AJ9aIvsMt2TFTnQa1X/yr/Q5
vj8FwIhwgMivUPNtm1EvCAi6+OvHHQDdZdIOWp
81BpSHbyRvfAeioX0m7SCflwwz3EKcssExw5dV
MTNE7jqtVmZrj+4JjmHVnwVrRoK8LCBo/S3LGj
TviMiUG83/6lEHVDTk86sdqI0YgDv3qtvQgcKF
ZPYO/NzWsOUW8lwMTpqYCWMFHQ7gvoIT4Tg4E8
6AY5c77h+vxRhi0jhiL+862zxgpasMaIR+QMWI
K5aZlMYWM9p5M44u7wq+WMZLjjFmtMNm4IWIM5
bxEmONtQegdIyCOWSOaVBa7lhbtJdH3RtUs8cy
k9Lyx4w2+A4FQiHLTEojkRnts2ZoiaihkWUmpR
HJIlBsm88pUgDJZGjD7nOv99zvAU+6Z3YPAaky
UkZB4qbb5F8B+up98PsnIA0pZYlIHLtNdKW83i
eXt+JBWvhIkpFIwHPEU5KOxK/dKSkb5NhtsgKI
1BQ1wofBSUoZK4ljtwtZXp/eoDrIfXdKygb5rd
tk5q6zxmZp+WtogH4n1YQBQ4nAD4WjpCunf4Wa
8CNLKWU8JY7dJuuAaosraA/sjqsU5IHZowoAIv
K83XuwqAv5g4ai7QAAj/7FLxUAwONHzyIJw12R
6XsUAAgIAACAAHrNbCmAHzYTuyfrQUPhFfvfpp
Y41LNxD67X3s2sTn0Zlcy8wROSmLsv0QfIM3l9
ICXCKPj1MSRTMDF7A53NfTWKof+WQLCVCAcOv1
rDAZ7KwZ+V/oj6t+uLC1wp/5Df8jry3hansC2I
7ZBQe5FqFybUpnM4sg+AGf2L5EEHyjS/UlNFVM
8FUuNKXvXJ68I7iS9OpeA3ToQhiYRM7O7skbtl
SwM7gfm24N0pgJOb8IuycQFn1WUOmNkoQc0ltf
ahdmDsBAkJxq5YoRDx4VUHCHQYzrT86TJM1nJJ
JovDSThtFFxSXtdoa5bakAXaG85cqxLBt/ZoBM
etm9wywRK1W0eyjOTjiwcumAjGH58Zt1RgxRcv
jHi7ERock9IsEsLX2bPNyTJhJrHgFQ+2QkpS1d
TK5iyBQQLQVogoLltJUpWfXZ/1KI0lixsAFrAj
ZCc5017yyCI9WtiWDGPK0iuOEVgPgP46Af/z66
9mVF6OyfIdIaoQkHJR2oAcsUfvZW0AuaIgp3Fj
FbI/30ZxLtpaFLmeXtYQDItWcKZ06cFVDuSNx8
6NhPT6JoiYc3LSI1KSzFuefcCvydksimCIUs6Y
PqlZYcBOHYmTK3yT+PnXwlDh7mZvwDw8OE8KPH
oCbv951U4DdoO7cBeO3fMmrJ9dLR4umpcFAnAb
dUixEFCecseGHIDplE6/Hfw0e5zvJEgzaghO40
H59+GP4eEUPYGg6dbisLT+gQCwqhhAwCgbBNAq
GQpEDV6M9D6c/QACsMqABLyK0ACtWOhAkAEMwM
hXTKDLVSxgylZsYMhMHGBMJi5wjgmPWzB8Oi8J
eDhAyGAVEZUGYgLlJBTiSbGEkZFxJscjCUUyep
utnP8LgMMb09FWpQrR6z9qqeMRxroeMwJxtOPR
ah9Ga3bkoqvpXgtvY1vElSbo9xK2GI1pnRbjvG
3kaIanKAxDWZs5gNZQTdnEh6kCmrpFKyGW8pOQ
CMIg9DvQViBmyeeYh7SaZjNbWz7MrOcyOaGb8G
hXxRctJLKicizni9jEsiYGdlptYW0rsydimGnW
F3c5Hc708Rft+trWF8tACauV8Wiy5bMPYZGY3M
QVhp1au1o0dgzNXmdkcJTab9r5LqywiFAiWuqF
032dkB25T3ZNaPlD5u6R6a4LwhJzNIWZKI2ZBv
HA1XHuQDBuJxemettCqvR1S74hdmagZi5fpEw4
M23qza4duf3itSfl7GU5glkGF3eYCgjjDVP1PF
4CYJs/OAYXggbnlfrdg/YSo3JWzsV7RhXaXHSJ
KzfuPFx2xVXXLnHrd91HJbPrbqhyy0o+fgM+s1
z81u/JbXdUuytIsBFCfBQaFGIQB1EXu/UwtcYa
Y6tRMcaJ9UEcpjjOb4JR4iVIdM9kDaaGAFMkhQ
TJUi6f63Jj/JNpmhlmmm6b//rLjTpkGs3mf26V
rUkL2P/lyJUn3yeH3B0apEMGZEIWZEMOOOGkzY
zqL+nr0uVw/XdqJVW4kBd+BBFGFHEkkUb236b8
/2PjHo94xhQvR/zsm158XA7UfoW1Q7vtihaoQh
AIj3d8MLEUKhbGihezv4UMOeOsfSKiYqY5ZeVU
YEDjG0v84m+uDHwCzKPMNhxffHVQKy1Hq91vJ1
qC0BKcEfToFmLh4xGgZ1dCFWnPnoTHmohEZmSi
Ep2YxCYuoywzbKklTzzw0NMcSEISk5TkpCQ1aU
lPRjIzOrZkJTs5yU1e8lOQQkqcQmqaOBTXsob6
Dt8KJJE7s1V+oIvre7DLUYZeq9vvOBGjTw/U+p
E57pYmwUYn0/JXvGeaUBevbtMZX307O3T23SaV
pZPjWLmuj7ZO36yAcyZLpzqqqI7qI5d75gYAY7
pz+soAZNZYfYhb16+P8QqIYRO8mWHYZEyth3bX
aLFLWd05g3DFEAP3LELkriEcI0IShhAQ8XtECO
4awjEidhGsM8AVAwQOiBBwjIDAAMcCECEgIOAY
hbzJe9FhLTSOm5S3P0yFv+6lGU99DEnc3rApHv
Tm4SbmuKIfWcawvZ/GYnqNJEhy9Vq+Qq9N5rCT
jJmrVW1nx2jQXQNLaMbVUzemzPCp6zOGHwhji5
h8vm+rVymN7S1naHh4u3Try5Yu+u3a2iHB7fV6
vSUIIj0WFJ/WriqdTvNaj2Fox+1CR7/BY3BNxI
p73n4348iNgmGu7d2ZEj7lmSGgNEkRF8eMMa11
3ptB3PTuOAuYyz3Lhs+QBULnXVebZPmq3saZs3
YjD2IAZIwwca79/+EBZyGfSBzkTefugv9zQ2QM
wWgiYfAJW40blUaCub8ViklnlwIAUEsDBBQAAA
AIAAAAIVAvlD31lwcAACQRAAANAAAAZm9udHMv
T0ZMLnR4dKVXXY/buhF9568Y7EORBbTeJO1tgb
wptpwVrlf2lbVJ8yhLtM1GElVSsuN/3zOk/Lmb
oh/BApEpcubMmZkz1Fi3B6M2244+vv/4nrKtpN
AUW7XTtDD6H7LoKOy7rTaW3m27rrWfHh83qtv2
q1Gh68d53ahVbx+yQysfh4P3QmRbZWmqm46Wet
3tcyMJC5UqZGNlSX1TSkMdfC3jGc1b2fjNM78h
oK/SWKUb+jD6MPLGhrNsptCtgpGVrPQ+oLwpeT
GvrKZ8l6sqX1WS9oBIOU3DPyjvPglGDuC2MKrt
7MiqaqTN5nE+nQkhHv73f8LhX0QJTedJRrN4HC
XL6BI+PdDHv9JUrkyfmwNIfv+3/8uhWKRR+Px5
FglO1UYjbtJrx+UrHukdArwnZr/TZDtV91XegR
xtqnKvSilKuQOLbS1xCFYKXYE+bfJO7SSt2VTr
i8AGzkTfttp0zpt7WxiJvboRcr3GCwclL/JS1q
pwmalUs+kVXBcwXtd9ozolrc8aDML6DjiQqbWR
kleF5ijWJq8lYP4g1dB+q4qt82epzg9IPNktgi
p97ms2gh/Y2eama8D9VrXCVYAGUmNHwpEFMlAm
KBrrAjhVo7cMNDDcYyEAVX2p+KHWpVor70nAIy
IxqPeOTwFwdaAcpambDf8PowdHdqM7srpCiR54
sbay2kk74uYSzlkAsEUFH3ywORC6Qe086Rw03h
d5w3BW6JSKgch6JcuSn25gANijNt6dL3rYs8em
G/gF19u8c6+MtNKALtGAYXuCy3Ez3FskDvTAEL
N9fm8DsdV71I9xaNkIABtZyfzc4uzR5YA6CARX
x8C6J8PIf/bKSFd+qJ9zJrCWI59Hnbjo/1IDNT
vL27Y6COx1BOqid1ZcQbJ7y9x2J+zayY0ylwGg
LCbRNE7iLJ4nS3F3pVd3wLBG7TAaNmOl65C1qu
D/FKVPMI2PIiqekAdp3tn7t7AzgQVOGtRNnZsf
nD6Lpiq2TIdy1S18ZcCh7k0hvcMAhaCQ4EG/fC
aGkF3/IZS7dMisl4AE6b2MgVnyKbetLIai9s4p
X3dejkVxmgYWhl1iEAtbn2NZNXl11LZbflg6oB
OseqDpWvrR+a1upKshKy6r95Y/OvHHPp+P3feG
z5u2qaE5bC0vXVN1OsDbSnb4EQjuj34FEep6Xq
CHh6NYcF04hdGYGVh29boeAjqB9iviloKAHRbb
vNmwUdRvnftKwzLL5LECr8lg7KKRe5LNThndMM
ccrJ+yr0O0atNwj0l2I/kJTb2BPtb83Mli26gi
r8TeKM4i3PuGa2FFu9AQSnNifEjXFSa4X0Tpc7
xcohHoTzSeJ5OhKRbS1Mq6YYb6hF2J4OC96ViL
nGjz3IAcb2RwBD241qsOTQwWRM4z+8TslW93qO
eZz6J7CNxOCK90Bp3sDTJ8CK6kz88QSGt1pdLo
u9NPd1Gwl27F2S0qwt1uBkLWmicDpwxslYoL2X
4S4sM9JVJ5BXuVykabY8UoZF7hHNS2R4WciydA
Q9OpcnDgtqjR3MehNowM2JLVGkn5eP/vT75J6N
HacXT8N/MiuBkYMoc6cEIElxCS6Scnrgg7SWet
gBxD4fxMv9A7p/GQPT/LjsJW0sAnq0+HMw85Bi
j6Qv7sjmq37eu8eYCUl+4yt8UD94Q2TKZD0AJo
axTfZmqARGect9eyw1OHO4WSVWldmHyOHcDECn
ziJuaV/Gp8ayuPZ4b5C5VXEOudkvuzWqFaDbLz
Z5SGfpWUX+cEx9ybK50WrNN+XACOJfmzBXuqI2
7nDjeh9qoBh847Iim0wTxvuWDRZbcqOgwV7ED2
B2lu+MqCycl9MVQ+aKwdIYyYRwSLdMv3hOZCMD
honph/uXc3gmaAPUT7hoAPI3f4erjYe9WHfJND
Bw+3B3cL8dfCWnOLy6bEl4dkW3mJq0an3Bg9iF
vasfVnIVvXznnxo9F71P5GDiwN8od9Zxyv6OJX
voSvQBvfJv72cJsecU4PuPnNc3Ojbyc5gqmzOA
VvjaBA1L11TFy2LPKASxIS9/pK4UXQHfIUXk3X
2zvYZV/Sr+5e4j+9e9Ev7l7ifPe6nTIZT5kk5N
Fy/VW3klBMNt6jGDiknVa40a8vB/JRdY7qzHdX
wWjQ73yVi5fjWRg/R6nIniL/PbacT7NvYRpRvK
RFOv8aT6IJ3YVL/L4L6FucPc1fMsKONEyy7/hA
oDD5Tr/HySQQ0d/xpbVc0jyl+Hkxi6NJQHEynr
1M4uQLfca5ZM5ffM9xBqPZ3B0dTMURzk0FsIyf
8DP8HM/i7HtA0zhL2OYURkNahGkWj19mYUqLl3
Qxx4djmExgNomTaQov0XOUZAKoxvPF9zT+8pQF
OJRhMaAsDSfRc5j+HjDCOUJOyW0ZASVsUPQ1Yg
aewtmM8FacbNDTfDbB7s8R0If4kvRwgN7xF9Ak
fA6/RMuzXd7mIxBnBvjAlyiJ0nAW0HIRjWN+AH
VxGo0zxxXoRvAzhxB3imX0xwsWsE8MLpCDp8i5
AOYQf2MuDXIRJ4iQ7WTzNDtB+RYvo4DCNF4Cgp
imc8DlFOIEJ/0FFHK+kgEvp4XXXhcEdvFp4QOc
ROEMBpcM49XekfgXUEsDBBQAAAAIAAAAIVC7Mb
QS3QUAAN4RAAAKAAAAaW5kZXguaHRtbJVYa27j
NhD+n1NwBRT5s/Ij2xS7qW0gj0W7D2/T2MBif9
LS2OJaEhmSsuMeoAfoPXqK3qQn6ZDUg7ItJwUS
kBrODD8OPw6HHr26++12/u3+PUl0lk7ORqYhKc
1X4wBUYARAY2wy0JRECZUK9Dgo9DJ8G1TiRGsR
wmPBNuPglucach3OICok07vwnqcs2gUkcgPjII
YlLVIdKhmRcwXp8vxnovQuBU9Czotc0SWELE9Z
DkYjkky0jZbosSVg2cr3EVNNrwxIzXQKkylbMz
LfAl2rUd+JzkbofU0kpOPAQlAJgA5IImE5DqgQ
vUjZIPTLKCx4vMMmZhsSpVSpcbBleUBY7DqTM0
L8wZhr5UZtbzLq4+DE11CCa6dhe6XGmfFjpgRp
xxZUWt9t7ylf8cCuMowlXU2mHz59GC0mvVF/MZ
l/fX/9aVZ6s4Y53Vhf2JppsDn0aNz4Hn17T02y
VaJLQO2RKGGCJCwGt6aMx3CLIpyQoTP8V4Lmra
E5PNllmwF/PvRrdUvHInIeTevjs2aVgbfEBwfR
W2cb6Daq8ePAotCa585xlBl0ZlepZDRM6cKwY8
pylrE/zD6M1GZFNgy2N/xpHAzIgAwv8A8HBNUJ
QevpkPyUDAdB3wDcGJhugpMz0qe9GenT8zNKiD
RB2bB3GZBd2W5ZrJNx8A55DCYMpvt/oEQpV7iB
ZaT2YN2ClC+NQu+S4H/6jrybDgflR4hfnWh8vl
Vdd/ZAukPxKgzJDYN8AzmLKQlDq6IwDIzXZDGw
HF02XyGNeAZHTs82bRicDCvpgq2CSYt5GVXrSm
RjpCfzgtzfvq4565ouG5tXMJkgf6gBGcaQ0t1V
b/BWBZVDSjQX0Nvz2E+GNUJRH3oMBllSc8K6PL
+5bDy/VxHNAf0byGRHNBAhueD5ihPFU05wrwn9
XigNijwWQDQGFxA1pmoWc4JdNDW5XfAemXMUKX
RRQAwkxnRJI5CIW9RASzaVaHGW01h/vCwT5ELn
M4S6F+kSviQZQ/zHQm24+O+ff9Ux2yOUt+FZoc
GFjmwxBstuUJeXKvBS1dZx6B5tWApNsmovNc3X
9Uoq1WoZtzRbMFyFAInyGuQxuu+RVHokvajcfS
xghduGoPCssQVeW8iVi2NrXtEMUqZ0uQvean7B
EXWCQ/Vt5U1fKmdUrlgeImWv3gzEU73KKbKjC4
hJ96oFYGole5P4FjgcHdkGY3fnhg4uDS9plCmh
yRrXCuOArDa8TcudeD5/zEAX4pns4V/naxatfd
DK2H9ywoo2zcBMg7kb8b7uDIOyd/+INUY3VmAu
0/b+1DlMPQaN9u/BiUTi6d0ZPXEUgasY9g52wp
UOfFBuiRWzW9nQHDxP91eW665TZCqaWvGLqw06
02zH2X/RsWpmefBIeIQ3LgXxF1DFpq8XMwW1Ra
RbXEHRvREN6sVmNE0nP+Cn7XSTBC1bPMHvDprs
J8SgNrBkrM7yvQRBJc1j3uv1XpanWoDQl2q7bs
rfE8F+AIVPAxpjdns23k5XVSGnCsvOhtzLkp22
h3Pa4VI1o8y7qqsC3vZQ07RH4C0511iOl2baHG
lrZnuHERGQx/V+mI87V977NbARd9W/rY2i8rGM
rwX6eBDKtj61vGofrLi5Z+8Y7omM67022ZRKTW
Vzgtq2VNS210Kku9ryWuDbDu+1yNxvXB2ewFHf
hc1Lw9YEeUX6JDPlRLnPHny+cdNhe7g2vlnwp6
Mnim8YvjEr0w+mb+JfP7Tc7h6kzYvSYG5ehDZZ
XnjJ0o3NikVneuQbfIdVs37mqxNXGmLXuap0b0
z/sA4/TLBo9JliEOuwf8abjHdX8k3tZdNG7eQB
FpzXGaf09QD4solMcUITLmlXHXV6Sd6Tj2+u1f
rEsvZBfQO1h2j2z9+v7a8FLC8MJ48CeiZeX7hX
e+UR1jTyZW+N+vXdeuKLqnYyveoGNx/V6fUucN
9Sc1qBct0qIdivIxnByo+lhKpxP4MQJSP3+8R3
m1ad1GiVP1D03a85/wFQSwECFAAUAAAACAAAAC
FQjEH5RTgaAAAwbwAABwAAAAAAAAAAAAAAAAAA
AAAAYXBwLmNzc1BLAQIUABQAAAAIAAAAIVBk/y
o/6C0AAC6RAAAGAAAAAAAAAAAAAAAAAF0aAABh
cHAuanNQSwECFAAUAAAACAAAACFQ9AE2YRZgAQ
D4XwEAEwAAAAAAAAAAAAAAAABpSAAAZm9udHMv
YXJjaGl2by53b2ZmMlBLAQIUABQAAAAIAAAAIV
AvlD31lwcAACQRAAANAAAAAAAAAAAAAAAAALCo
AQBmb250cy9PRkwudHh0UEsBAhQAFAAAAAgAAA
AhULsxtBLdBQAA3hEAAAoAAAAAAAAAAAAAAAAA
crABAGluZGV4Lmh0bWxQSwUGAAAAAAUABQAdAQ
AAd7YBAAAA
'@

# ======================= Arranque =======================
[AppDomain]::CurrentDomain.Add_UnhandledException({ param($s, $e) Write-CrashLog $e.ExceptionObject 'proceso' })
if ($env:FT_TEST -ne '1') {
    try { $dlst = Get-ModeState; if ((@(@($dlst.dlPaused) | Where-Object { $_ }).Count -or $dlst.odPath) -and -not (Test-GameRunning)) { Resume-Downloads; Log 'âœ“ Descargas de Windows reanudadas (no habÃ­a ningÃºn juego abierto)' } } catch {}
    Start-WebUI
}