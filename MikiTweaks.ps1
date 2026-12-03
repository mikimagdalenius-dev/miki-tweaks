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
$AppVersion   = '11.0'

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
function New-LogoBitmap([int]$s) {
    # Dibuja el logo a 256 px y lo escala: «M» inclinada con líneas de velocidad sobre un degradado violeta-cian
    $big = New-Object Drawing.Bitmap 256, 256
    $g = [Drawing.Graphics]::FromImage($big); $g.SmoothingMode = 'AntiAlias'; $g.InterpolationMode = 'HighQualityBicubic'; $g.Clear([Drawing.Color]::Transparent)
    $rr = { param($x, $y, $w, $h, $r) $p = New-Object Drawing.Drawing2D.GraphicsPath; $p.AddArc($x, $y, $r, $r, 180, 90); $p.AddArc($x + $w - $r, $y, $r, $r, 270, 90); $p.AddArc($x + $w - $r, $y + $h - $r, $r, $r, 0, 90); $p.AddArc($x, $y + $h - $r, $r, $r, 90, 90); $p.CloseFigure(); $p }
    # Plano: cuadrado lima y «M» inclinada en casi negro con líneas de velocidad. Sin degradados ni brillos.
    $bg = & $rr 4 4 248 248 64
    $g.FillPath((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(203, 242, 74))), $bg)
    $ink = [Drawing.Color]::FromArgb(12, 12, 13)
    $pts = @(@(58, 196), @(58, 62), @(100, 62), @(130, 120), @(160, 62), @(202, 62), @(202, 196), @(164, 196), @(164, 132), @(140, 176), @(120, 176), @(96, 132), @(96, 196))
    $mk = { param($dx, $dy) [Drawing.PointF[]]@($pts | ForEach-Object { New-Object Drawing.PointF ([float](134 + 0.88 * ($_[0] - 0.2 * $_[1] + 26 - 130) + $dx)), ([float](129 + 0.88 * ($_[1] - 129) + $dy)) }) }
    $g.FillPolygon((New-Object Drawing.SolidBrush $ink), (& $mk 0 0))
    $pen = New-Object Drawing.Pen $ink, 10
    $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
    $g.DrawLine($pen, 30, 108, 56, 108); $g.DrawLine($pen, 22, 136, 50, 136); $g.DrawLine($pen, 28, 164, 44, 164)
    $g.Dispose()
    if ($s -eq 256) { return $big }
    $out = New-Object Drawing.Bitmap $s, $s
    $g2 = [Drawing.Graphics]::FromImage($out); $g2.InterpolationMode = 'HighQualityBicubic'; $g2.SmoothingMode = 'AntiAlias'; $g2.PixelOffsetMode = 'HighQuality'
    $g2.DrawImage($big, 0, 0, $s, $s); $g2.Dispose(); $big.Dispose()
    return $out
}
function New-AppIcon {
    $png = Join-Path $DataDir 'logo.png'; $ico = Join-Path $DataDir 'logo.ico'; $ver = Join-Path $DataDir 'logo.v2'
    if ((Test-Path $png) -and (Test-Path $ico) -and (Test-Path $ver)) { return }   # logo.v2: el logo plano nuevo ya está generado
    Set-Content -Path $ver -Value '2' -ErrorAction SilentlyContinue
    $b = New-LogoBitmap 256; $b.Save($png, [Drawing.Imaging.ImageFormat]::Png); $b.Dispose()
    # .ico con varios tamaños para que se vea nítido en el escritorio, la barra de tareas y el menú Inicio
    $sizes = @(256, 64, 48, 32, 24, 16); $imgs = @()
    foreach ($z in $sizes) { $bm = New-LogoBitmap $z; $ms0 = New-Object IO.MemoryStream; $bm.Save($ms0, [Drawing.Imaging.ImageFormat]::Png); $bm.Dispose(); $imgs += , $ms0.ToArray() }
    $ms = New-Object IO.MemoryStream; $bw = New-Object IO.BinaryWriter $ms
    $bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]$sizes.Count)
    $off = 6 + 16 * $sizes.Count
    for ($i = 0; $i -lt $sizes.Count; $i++) {
        $z = $sizes[$i]; $bw.Write([byte]$(if ($z -ge 256) { 0 } else { $z })); $bw.Write([byte]$(if ($z -ge 256) { 0 } else { $z }))
        $bw.Write([byte]0); $bw.Write([byte]0); $bw.Write([uint16]1); $bw.Write([uint16]32); $bw.Write([uint32]$imgs[$i].Length); $bw.Write([uint32]$off); $off += $imgs[$i].Length
    }
    foreach ($d in $imgs) { $bw.Write($d) }
    $bw.Flush(); [IO.File]::WriteAllBytes($ico, $ms.ToArray()); $bw.Dispose()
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
        $r.Latest = "$($d.Version)"; $r.Date = "$($d.ReleaseDateTime)"; $r.Url = "$($d.DownloadURL)"; $r.Size = "$($d.DownloadURLFileSize)"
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
UEsDBBQAAAAIAAAAIVDMbuwS2RkAAGhuAAAHAA
AAYXBwLmNzc9VdW2+j2JZ+z69gKooU1xgOYOw4
WCp1XTXzcF7maKSeR4yxTRsDBThOysqPmcf5He
ePzVr7AvsGJlXdI41anQqw73vttb512/ltW+SN
vY3i5MJ+O6bZS/ixivfpU7Gqqzg8Vdk9fqv/Ft
G3zrnYbv2JtS2qY9TcvyOP7yYr0sA5SXf7JvRc
13p0Xfqubqqkiffhwr+zPH9+R99u0rrMopdwnR
Xx4fUmrIqiudxYlm2vd+Gt+9H97H5Z2XYZ5UkW
3nquF3gLeG6ew9uvi69fvn6Dh+MpvF1+enx8/A
oPm/QY3i4+PXxcuvCUpXkC1T77M3/BHv3w1l/M
3FmwIt0UVXg7+/Jl+Q1bSvMDdOp6vreEp3NU5e
Htt2+f5sEDPK6jDT4tPi0+wVMBJYPPn2fLj7Sd
JKqTMD6t09heJz/SpLp3vMXUmzqzqTeB8slzWS
jflw9Td+p4WODm9eb9ZV0823X6I8134bqoNkll
w5vVMap2aR66qzLabPCb+3qzb47ZdF1sXi77dq
XvVusoPuyq4pRvwqeousclnKyKp6TaZsU53Keb
TZK/3pBqhm2evvtHsisS6z///d20jvLarpMq3a
7iIoMlou01zzCTc7I+pFCZ7OkRtmuPg4ryJo2y
FBZhszpBTaidJXET5kWesP1PfyShF5TPsMsh/Z
oW+UUbdFFNpE5hTyYw6lPTQGlx3Gm+hxE20Ny2
iE+1/ZTW6TpLLsWpIdvul89WXWTpxuoaZt9sIN
Y6acIZjsaBlUkunBBxwP+SHsuiamBOrzc3zjnN
L+d00+xxlZ/Oq27Jn/arsqhTnEdYJVnUpE/Jij
e0q9LNCn/YTXKEN01iV8W5DucLGJe3raw5DFDf
Hqcu4QS0zUZrmMKpSVZ0BPOFC5XYCOgDI5Uq2q
QnaF2mA3wbZfYO/03y5j5OqzhLpmR97WP6fJ/m
Vl3t1tN2iSxvdjdtKiCAMqqgykR8sBbzuwnMOc
0b6DJ5glc13WJSCHlBSH7D6d7bMJgp/pissmTb
hL5/t2qKMgxgjKQUnSJ+s5zHmm0THiTotCjVd7
A2m6KpDWuT5riZrjBxOz1Gu0SbPsw0uvfn8yn/
33EfYMblszRJeJ6IbRHK9ZGc8Idx+vxUHKP60N
P3woXdsgLyM2rYxI7PU1iVCX96mcLaTKbAglxp
D14JFX7YJxFs9dR5SpPz1GnS+HDR6e8HnJhN8h
x6QLt/e2+to6qKrPpUwlkpKuv9325oKy3Bb7Pk
eQVHd5fbKVBqHcYJTm+1i8pwhgTG+I5N93DRkd
y6gDN5DD3lnOEBwxFnxa64iOJgqYqCTgxQ5jCH
trOkwcWFmcfIVxzXT46r8x6GRt4lsN7nKipZ+9
b6IvIKoN9XNj8rj57kOeKE2AaqayZwUbG+FV1d
JZm1SYzreAJGdqpqeMFIxtCzcv7FkRhnLQ7Ogk
/5RZKg4rlqj6TlBHPlJGnNhGG0hRHCasJA8yaM
mqa630RNZDf+ZKUfOUIMLjnOZKyKmJB7CPc4TT
pcA6P4r3sb21AqOcDuh1oFklb3XtwNpFwqOhnh
wrNIjHAcpeacLDdwFkbittdxXWzIKLQ0lrZoFx
1k/2RKOLj6FplaFe0uSF+hxygMpOM2ZIcEClTY
76jz6i35LOkizAwkKdG6U8YX4+ECSKAvLz33wo
EfkiPAySQe1uKXOco/T5NcgN/g3ZhZPkC53kFb
KRPWi27LFtfEpMA9nHMsL7W8XufYYlCE9hII3V
AQRtdIFEZURKj7IOEE+C1O5JkqrEOgrq5ly/Hm
NZXm5FdxgPTQifjq1lt4n7wv2lm1ukrOs6Ha58
D/5H1m1W632y3tpn7acVwkHA/yO9BucUA4XOHW
f8aKq22aZXQl6Feb1XV8KqgAvjVRjQKKyDcJkC
k4CkZyOuZ1GDy4FEtpbPQIx54NCI45aRD5ibjm
OIns0hLlgghn+EFknkQB+AP0iooi1pD23hIUnX
WPDDxXSg8+76EdcXRqCii5TndvEpZLFDcEy7J5
Oo++Kjxtx53NkyPKSmB0F5UCVckrNOY5C849kc
UTsXmMntmezXDdodUjsMjBZmcdEyaSYql1M4dm
dtExyWD3L/qq48EO8Qc5+EvSKy9O5YnGk7oN8C
dGFsM35AFpJxhmmEToACaPo7yMG2mD/GtoBhdJ
nq1hfwJAN6QO9JeCwmHnpyMgtThsovUpiyp8rq
WtoEvPRmTVxyjLLl2vSMIaqxHl4EKRgzOUg6Q5
QIqXIRnHllQcy8KIpgw6DW0eePMgknC5vHWZuu
NelbRMqM5qC4cXVdhZk5S15aj01CcyFQqYCxSC
vMxyx8DdVZQD6qfLAKJQEPKItyyouhdH1gqpZc
c4l6OFFDkalC923a5hHAfLq60036Y5TFPsDxSn
PFEP6qulFIBR6d0dxLlhn683vx2Sl20Fp7C2SK
8XGOilQJpuXkJn9kr5OWWTkZX++H5Kk2oTEdaO
u92yRJ/w2wAVq+DPYroyY1UFASG2kGtrdVwVWY
Z0z8gNShSbop9uyKCSfCOdKBt3zrb3oT+nZxOa
cOrjBV957NUGuDsbBh3rXrPMrN7CXNpGRP7Svf
w5NkPH+WGTPl2MaoRnwK7pzqSFKAPCNdleFK4j
zIbwETPTCl3LteIoi+95Y9Z7gDrexFr2oUC6/F
bbZau+4/6vRWbp+YZ+NQUU105gejaSapM8N3an
ypxKUK9jOOqMxKy9J033QdtOzxe3c6YKc89x54
Zt9OWh8EnRHp06iUVJ0DG2ttPlnVh9QYV4VB+U
7VMpk1sAGAd03AUBFVjzQ58Oqqp4noumo46VnE
pkViKThBrnqNrUEoMBJa8pBKWRcCA+53IIe+hL
KkEa8l2ANI9ut5allRzZSjYvGZJWBWJWBwZOfV
rDAaovqkwcwcmINYKKctqIFV2uGBNE4OJaLXxh
PJHwoh4Y1K9LMN3Br6esmfbFSjOe4Mx0KSrOgC
kPvQtl1OqlCZiMtpIByptJizbCCqBp/U62RS+D
sGlEVPBuOMoau4seoxyUhFd0b2UfBG2fNA8KUN
VoimOrUQoOANJb32oDRC4kkgzajVP74pbkQEA9
ruXrWIRCZ5Ny22+1JyuPvM9CVGVxd5LCk9B4JC
8LX/c0J+d3EL2Z7XmaaOWACdUHlA4ImtncA2Xu
vowHA1mFcUkLlhN1BlQ2zDfZ36ANZhTDlgwM8/
d7OG2sYLhO4GPS2ubevTMY5HQbOFHVlW1kPhOB
RQM0z5J7d9Iz8t6Bt6NSm/JoqQ/vh23T2BCsYL
TOQIU06hqTvuOzSbbRKWsAvwpttOMR7QbYzb4A
TaBnr3X/iUTnfUrlgGUH+Rkh+zmSfSCQ/YA9R+
G8U9HA49d8EtwyI5QW1kay8/jeg/fY1muXWayz
SY8t5xXfs5WXVlqdsQzwS9B44rSMMgLwj1Gadw
CfmDuWRpuHCs2xYj80R6xi9ZWxm/3puDZTkWYE
IPJj718UsTCsy/smz8QS0Ji6DX3AkMPZBZHdAR
2DAyxMZNQzKkmq4nwZ8CJy6xf6D4kjkazmIIPk
+uxitD571XGhKLwPJoVXwHFQ6LKtimOrJ7ommP
j7vU/YHkA+Xs5b6eAPFmgcU2S2BYMVH39tnbo9
arbC2X5vuSS+gxIpbih20cM7FyrvxHEPMs/fKf
eEcpYDGtmb7E2zzvJzG3ycL+dfDThvVovDoJ1o
DjTS/1rqfC7pa97cmQv46G2Sr+t9bRZ8ARV8OA
jVumUEVfIwRNzDT5PlPA01gns9EuyaNU7ahZUa
dIZfAgnCRmHrxtWaM5hAThlhHWZuwRkF5RbcWS
TVVPZcZ4qoP8oqtUFH9YArChMUW1DhxHQYIrUD
a+lFGs7D8k4ePqUWbjdAHHwsNkmte4GXLaYj/B
EY8tIII2UT9CtrjzuAOKbwdfz452IKrthexRQD
gMvACwJV5wtqZYq96pxYSNXoCPKXgIXgBWzrOu
gOMliDqRlYXFrjWqrsGmHXT/lfp0zOMNZ4hLHF
1xgOYzFMqlDfSIdlzE6OG2c/Sqh7rUtLl97+aO
ktTgBZNQY5namhTjcCw5er5g6CFhU8JNpAPZ+Z
OaPdmFn6vjhJV5zkbOwkWXfjTemy5csg8g+8TQ
cj/0zWcHyPS0YKpfm2kAvdPnz7uPjq8pH1sdNu
X2TZxRrWpZ5Pyo6WezMjAQJij/441U1CfazNOH
KUpEYfxlyoGBN51F8INs3eleb/JyhsFEw4hTdO
meSbKyCxQYx4HERp5ExiufRYivTkafSEM5POs9
tnXWfNOevoj0JTKNn3TX2dehUCFek3aMd9FBX6
voBKdytp03oJE7jgrRNvh+6whC0oYA/YCAydws
FgrZz3L32zvf34+Gn+6VEyO2tOYZi7bOAUhN6A
TZf13kQ7ebGVpSaMW7P5Y826aa65QnQCoPot4Q
MhccIRyUfPDLOgs7adSDPMAn/jH6sn6SPlq1B3
Zwir8fXwnR4UIOn7aDDVGInCaTpHak94zUwnnJ
0aKtfPZJARc4ZM5+UL4bsG65PR40vMCtc0BoJl
pJHXZLBOT4g17gV+5JMxK+OuHAkrRWTjSrSWpd
b7G8xVKx0UTMu6NQkR/DpWwGNNC0+oBuE9xUzb
4bTbz9++LL98ksLNXOXIBXOhcZPU+OkQsoN62i
TbM+myvHbsFHYB9YD1NC9vdXa1RjgqiDtfF4kb
560qEbTcfimiFhloCL120YaiW1OGx4ThIPgo04
QCDwxbZktJpmiEBNdCN4zO817I/kq7tYhcHRcW
IoJSaikGNdHXov1MKRdc6fLHhCuYhWw72BbePn
Q9P4ynxT62Viud9LIJtMtW33l4asfsXW0HDMLC
EBVPo3S6qPhHd5PsxDhREvxuLe/ov4/+nRoIj+
P5IPIEybTSIcXjd2sW8LCgNipmVBQEdkG1pTYI
gbjaLfpl+MTM0cUoWD6P32UPtsBfSW7Ea7sVUd
zojG4h0SEhS4G+TOQn0qfRXUt6k40YM6WbPpFL
zBALNEPM+s0QrfwVqE9Ws+l8ASZeMXuglGJFe2
0RbO3KsZlE4vQNAmymCzDi7IjKyNokVlRmaRyR
PAqneBrIReGbFEguOZKAspgup49TZ8nMPpuqKO
1tmsHSAYs9VfceEbvX4oM7Q3pvPo669CRAuHjC
w96Z15XaLBy1eFoXzxcx6aiTH4+YBWUO8kDr/V
hPIhmIxXpSjPz4NY3bKGvinxZ91dcWR5ZBzNJZ
l20mVyA0GARmfkqpWA1IkH1KIMBsVY/qWFBNYl
xUDqSkPAqsolaCXaqiwTyq2QKZJGEUdFWE0Gtt
Iiz0uhMBPXHXPn/cRPUec4Re4FyL71iKHLzsJr
SporOmfndxO2x41HyCY5QGw0C+MF9sDmes9+q+
chq0FFedIZRKdoOYrdIYOaX45oy+2856TLv/cD
XGSEBr5vDm4ikrdlI8Bj9OXBHwdeeomOj47nME
iv8mjay/F3nxbvq5yIEio3p6hEcicFXTnKx+yk
Narq6CLzEShln2yCQIFFdsMYHRFgNr1+QGy7uY
ltNFsGF2W5mMSuwTzhnnsHN3FWdpaZcRkDWpcY
+C0r0DwOaasxWvsI9XOiDFgHc1fc1TY6+JKdwQ
k0+i55oiqk2JnpWoHFIIvRCE/sI1uPqvORck5q
Yblb02KLxD0KNBcicXgoAO+tkGjrIBSmbeCvRM
Wjbpicg/d4r/OcuJWYhQrVPxE18RJ6IZ37TjfL
1R9CkcoJWEvMyvBGcfJrK+R/q8Zk2mpYbMydto
kwie8+4IbgHML3vYsSVw2u3mIvrUMUT7t2OCLO
W+2z8gYFz6C82/6Um5cZl/4pVESpOwZ6Kkdgks
hIZIhgjLNG0z0+RM0q4EydXkluRXlu/GtfxXzF
GTgnr0JCwyAEHDE5BsQBU3LPHazrmskm1S1XaV
bE5xsrGPBTMT4ePk8n76vrXGvucWknbR7c2poq
vvuN6x7pLFBUrtLcOC48l9BrAv93+HVayn1kdq
mZ9a/5bWTQHKSTa1/iPZpSgZp9bnKN7/83+gVN
yc4Cj+gF2EdagnBIWW1VsM+TTu1DU7t3/Fhj/K
RF9WsEHNldgCzS3S1qOOkV5zxM8YmgX2tQioWQ
Q7qxvdpqsI+uF+iIUJ+c1BtoIeaNoF4QkGEyj5
FsWxISijjJvM7Mo2pSXLyVNIXen2xeYWLiGPoQ
2A5rOHbiwaODblD0WrJgqnmKuJxnQvzOAxGTbq
H2qQs9FFNqSfC0aIRRuKL1mk6T5VnHHjpLKLao
MfGdw7Z/V7rJCuvACS8Z/ZIRW6oK39fJKqatCf
KyZGaByIzpjKQ6y++H2tJAPCs/DJVJeUII1fdR
UTQpZgkeIrplsS7w8KPjQn/EnWUIpF40NLj3I8
p6drcn9u7MWA0cMQUz/XgurnSmwnUcjj3kBu+K
QY5gYv7giUhGspCGOo5lxN1TaN5PrOK7H36r5T
11Od7ORt//kEzhlvUDVm+W+iiuup2m8lANnUyv
OzieWrG23PpltCEaNVFrVUg1WrPpsDncgnxm18
wVjgD1o9ZspuoF1Rs/IJOB//wx2U9s4M3GcycO
+a4SvE/OF6YLnjzcn6kFRurXu/7Z5SbF40ybAb
mrBSBR5I+IDINx0ggCaMJqu/UkUXhSeAVcIWV2
fYG3tdJdEhJD9tfCHdtoSyUNLeWYoXYsIxKLFK
yiRq7hEo2tu0mYKohenfE4Q/BQg5mXTONyboKb
5mfqpj/KZ8bE9k32NTbq4Dzf7YehrjFQ9G0pMS
lMJGss+Fyj5HMuy57tuILeeoOAFU7EaIwl4nzT
lJcgn7rWEFcJ2Fow8Nrq+Zz/7koE5hhdWIzeX8
rp0k9a+IqVqO8fqfpW6464LqjdJHSvWCzsphLn
BFR2jX8ZRd8NaBVvzliQpNxmLKBW8ySy9mrsCg
oxHt63iStNTvxZ4LtvORZoxqEGLiBq6fB/PnmM
V93zy/7dKEx4U2Q2MirJKTS/yyRoUDRwAMO9ds
E/BpwESpYFGDhqXk1/H2LCX3jlyu0KRZZr2f8l
/arZIT68Vb51hRIcVWcZBYvIRkGvK694ZM7i51
ZwuHx5qFVpxuKxBS1q76539v0xh/BVUL5ZYFgi
tt6IVhTpm28Ygi9lOwnqrJaRlKPw30ULQ/qhGn
uE3AYxoYdsb0P7+PCnACBlV8JEI+6JcZobaEbZ
rV+HHtkqK9LZt0tHHtYkm9WQqInH2mKuA9efdM
rgfE7U2q9lkz+MdekwYvYLZr1D+0u2+ucQliZz
ba1QXjgBcIvgYWgUEPapqXkkGDgeOlHo/lda9G
KI+37lfP94KR+YCKgsJvrdSi0dS0bBXv0QnROz
BNkIauctxkI9PKvKUUgd7lDptNhSQwpu3ggyrV
PbNUX4yV6hSQscaNNpjlGHbdtkHUq4tSXs+wFu
S0UI/rmcMUIdgmjNU1bCnlR9zCqlTRh70fbtMK
4AYQS7YxJAnWTdTUv4DpPV/B9H0BlYOM24jotc
u4WKqN27EUOn6DnWk3ka3Q9AchwnE37EQ6stTD
nbXweV51bbIua3eWtFzJlaDzotfzrNicr9s4zc
ZTMrlhG7g+V9VgOGuXHxmy4QJNi34sDuq3Q/uN
eLTWPfZr+I5WxLVuYrxxdjCT/dD5GVQRPe6TUO
M7KEmRxg3ZE8Z4QFa4u8MOw6U46AxEXVTLr2DK
Lm2hLLIXHPhFjbMQsLRy4d0ccEsM2MpOtlt2R7
KNJg4Ez7Qor4EN/1HA2SFnpO3TidTYCrLJWkBH
YAVXu0Iv5ToTF6HjTVlU4qXW7JceS/+iNQCMiq
2DzqxmP+QAMh9XwcxPsis4TWByOeEsy7fEFeMg
OjfhI2/jcXzKiqio0RadCiYGK9zch3mzp4z73s
7/1Z9Mpvz7xvz9ojox2jGaIRf71ou42PceOz/7
CjSjJ3C0X01grWv4WsxwN/5NwomLxBj2TNThsW
a+4HQXriG5YqQl5G+MQuR8ZCkcaBYw2h/8QUdk
MNBSEC6GXyy9L963torIT2ZCqPCsfPudmDTJbJ
+1RhR6qaAecu3e8Yy0IecNK9LjGjrQrM787YAi
y3qthH81ouAnlJloxsMJfyycMJipjNyJFv0V8E
BvALt64dco8GBK9WUj7GcZ5KuRYdBl+CnYYYgJ
V7eSMIT2ZZJlaVmnbLhm6TwsnDkx/B8LZuj6Wt
owJ8QF05jwintNoxm29ko3gP2cnIJONcj3die8
HIoqLEoMB5+tCck4hb3EeSQWyAELFDzYDGJSOp
dVse1J6zHatLVc/CznaSRXhAOf4FUPXqf9EaLc
JHHBgnig3aQiwyBf2kfh70iodUb4DQw2mqy91c
vcnGQ4OWAmzRuo57paPtrYTnkeGYEhmscIDq6Q
Uz3m+tnWOsWubaD3OalZfqw1422zLKKUJjW71u
gLZrW03fr7m4JDA82w3RsYWn+3DJcy4gcMk1Ot
7mPvuGX1LXZpM0vo0YJnVFdJW028rmsoWcKpi1
IzTHS35JGvTnMuBq4pobm1WNLAIFR7lHCZnaoi
vMFw98VzPV+j2yFVlOgdS66PqnmlyG6ku9ZG3f
SlgpL53GzkgJUx3e6OocAf2XfNyNQR90jv5AOm
YJF1mbA28YKbNmGWyUwBrns9QbJsF5CaTPugwJ
trmR3Cakbo5yD3o5EZH4H+UkS38hBassNsk3TE
okg8FpcaVTba+oS1od3Q2MYiEP5i0YiEoI1IQB
w60IOVDl2mr+GXW3eBfwhLRS/LlUkOmxFLF14t
Lg4ZhRgPTQZnhLVdrKau+dFa5nihN/iMfv0vTg
z5lDxqMlAj01SXkteSz89FnyqWP0OQKP7RijdF
womJtbT2r96E39pYZQT7enP79I+kOZXcp4jLMF
XetR5K9UNZXdSLw/8XUEsDBBQAAAAIAAAAIVA1
fODM5y0AAASRAAAGAAAAYXBwLmpzvX3bcuTGle
B7f0U2pm0BVjWaZF8ks9jt7Yvk1gwpaZu0NA6a
G0QBYBVE3ARkFUlxGDFP8zoRsxuxL/uil41wbD
hiN/wwEd4380/8JXsumYlMAFWkNTPrkJuoRF5P
njz3PPCWbSpa2WSx9KYPnjwRB9l5Jo4u0ui8FX
/+V5GVMm3Ooh/ERToLxVGVRCKH/27/OM/iSKyy
VSrSUnxdXaTN4SLNc+FjB9w+rNvtYBc7hSb17Y
/zrIxEEZXQx3VcJBMRhuGNiKtS1FUrD9K2jeap
uLJ7g5cybWVEtYq0bKPv0lZcy6s65ebhgwfwqp
ViAV2Il+IiK5PqIowXTVWk4uc/dwtCWMUqSy+m
qlGblgk0qsTLV9zBr+hPaM3HrwKxi8O3VZ6GeT
X3vb/80794E1EFupdH0EWWYB9JFS9hljKcp/Kz
PMXHN1dfJH6WmMppDrV9Gc0nIs7biVjIIg+w7b
VQFeC96Sdu0kimqitsFUxFdiZ8aBqINIzzqG2/
jApsA0X8DnsUD1+KcpnnWCkry7R5f3SwD5Xw3V
Q0qVw2pUin4sZMq43hdYsTOQRsKOc+PHMfABTP
Axi0QdikdR7Fqf/k+Od7r7yPTp7gKrCNfy28n3
u78E9U1FOAjrdHv3JJP17Rjzn9+Mj7CH98v6z4
3Uf07m+e/nLqiZvgOD4BUKlNi5LksxUsfD9rZQ
qL8L20aaoGWqU4KO4eDAyoBD3AzkB50c539QLS
sOAtDMTHwhP/yYM/sINZmZYVjATDIGo+Nv8TMr
2UVSt8C/+SdLVMc0BywGDZRMkyjrPbP5aizbAk
qmsAnLz9Ec8ADJnf/h62pevxQZ5K8e6Lt0cA2m
sD6iMNaHxz3J6If/gH0eqXnyN2tITbEaHFkW/D
/XfX/u+S4Hc3CHi/mIiM6kTH2YlBsMOjD9DHsf
dZG0dlGjWiyMTXbxHSf7tM57C+uCrqSGazPG2x
9KBKKvz7NQwSNXA6KxgbC94BTkSNjBDe3us6hw
PfiDgqZllFDXFXqOWHNCuzOIO30aJqIm/yQAjv
MJsvsxRPr6ijllscLVvxHU2Cf4n0+2VWUx/vsm
he3v6xlVlMv79Jadivl6VcRgzzJBVyqZby+rtl
i11HNK2EO/yqllmR/dDNA8aAxYlKleM6cWrfVL
CjUAmRnkCkBhTfL29/zyuM7DVfb93AkQGwAb7p
sfS7bfuNgtoCtqoReQW0rsHJIXYQEWtTRh+exl
/++z+Lw1Qtobn9EVursiaFCcpMF/6P/ypexzJb
VfrXbyPqcAYo2N7+QQ0bYRU1C7eCiGgfAIDLFu
bMmMsQi7OqjHLeRdiMtMHBaTupn8MKlvEtncYW
4cAzj3Le+CJNuNos+k4tvpRNBQPlvM/IQWAtt3
9oo5zA0AIGRLx3PKYLVT2flHiPBPyBNlE+X5bE
AeAEAorKLFE49pkNVCGBOcFQUXckYaEAx5bexv
ntjy0AmlaVqjqAmYjwMARQunQFM8/a9Pb/VCGw
QVxK1AoJsKtEvUwTmBSCD6E3a+A1tFM0oM1KpO
sFIhsAuW6W6SwK9RwRxyo6dUAO1P4cwGSg6yZJ
CZlo5xp9GkVkNrvb9sPbP0wIBlm55KpvozJOc9
UsS2hG6ui+/fo3+OfX/OfD6wM6S7CSKM8JAmpL
8fHNEo/5CI4K70ugabd/KtWOwehZGWdJSswYlj
67/VP7PQAGlnoCxPRsWcJs4RXArWxz4FuHEuhM
7AfiGiBheBo0aa4O0zyNZdW8znPfO04iGT2WJ1
4QnlXNZ1G88EtmicjPHpYhvm9TGbZNHAjnJ5C6
MkTC/RYlhVJO3Z/w+sh32wPTA1p50yf+s6hpIq
Ixt3+QS8BWi4w/8gHDG5jdkCEVFQhQAMpSMyVc
Ks46DWdLKQEaD4GNbiGNT0PYcBAMgGtXLcDa98
poJaKJ4IpA8+NFVntBoPjz1PSUAN5kIDdATzsA
TJfxFdElMk7N1WF50M6pkTTR3ONVw//v3AdoZO
/EDFc1C6syBjp1juwp6DPfmQEw/GTWyrwI+Dg0
APDBgxdMRFtXkgvwCUuSSrZcgk8e8/51cC6qVW
rDmQe5hPYoCuGJ/XvxRJC8822WyIX4hdje2pqA
SNnV+K2u8T7N5gvJVRDUOKOwlVco5aVnOM1LlB
t+5k3tV7Kq4c2VfoOTVm9g+V83VQ10+8r3Hj8u
LmGmqodgY8Urb6I7VFvUQ008l4mDkIrTo1ghJM
nauyBggEwKBKXZFccnEwG4xQ9woPllHElVbQFE
d5dkOyhdQgOvSVtECpjJvKmW9VdnXJF+7Eet5J
9tXDXQECBaw+7rHgiPdlFGvLGpQLuoLr4BWRuF
37sIQIhCuYVzK9zhFYu3iAMA9vk8T32vwimuQp
S2X6LQjaim8QDWoARxeOWtPsCSckAprPCIzhoM
MOxxkRENfgitYZu44gfEjLtrc8dA4c6hrrMoWB
HQ8Hv0MCBDVXL7xyJFJmptt4EpMAd4CechyeaZ
BDGxLQLrJFwAf0RUB4gm2QopOMp2gFp+W6AUD9
VRkPc8G2xxlSPcjk+wCDZA+Ci1olq0BWgr9gSP
Bc8ff8yD6Zbwwh0NCvBMx1YpDWT1e879nkO/T+
EPdmneZfwug3fb+BdfxiEwWEC2t4ssT3zsta0j
RALGPSXqZ0GgBoIpOC2Q3iNYnEKoBMW48LBetg
sgY1AC856gIgr4TbRSECHllVZnPbCeeWP9VmfU
jsrhlCOtBLKOtDvQJEsIpIgHkVyEQLh9OEr0DO
cMyGkJq4CxegyMaD/wD8+bWsDHPVOrL4OwjhJg
to00iOFtAfa1QLFT/zGXBXbrBbQGUapNP8+rSP
rAld6CfLKUKXQDNMrHJQSoxWpK9U2UL1MkVwtk
UDAbRqnt51uAUDvPt0zvAFN9iv1KKyi8coM3MP
jHLegsU1UMR6DN0qIG4RNk5wzZcI4i6y7qWSBb
Ao9kuwMqYyCj1BUJsXAQQNCGv1kTqZ4QjZjLwh
jbW4D6CSvFqnBPVKjcB12lHa6k2mNVqiFe4Stk
tlUYa9qPck1GBxEITFmVKXAArv34JaFsry4Aoo
Cqp0Yg+q3/6Poxt/iFWNzUl8HpVKwqoFnYsjo7
A6whzjXoygwLQ5q561XRXGE31M/HuPJd9SvYuP
6Ped43avk8tZfq7T3Xo7oyC+o2NUdtM23gX9q9
7AfSMGArQQFvU5DNSzMunlseCURwUHaRZfuZoT
64JrTmtAqn4dxksG/blmq8hToxkDYm//D3V2qP
iOLxrNS5xn+UDQQRfYQMAxNI50rvHCPEsyWc9y
+jlW+TXxTnXhpeMxENCRgvXaaCY8MvxyqDm0qV
+6VQ9zBUHFnZELAE2+tDNu/O1xwEzFl3/CQZc3
TzYxmep1cn0MscHxxqECnqFhm6erqHZFawXL7z
0nt0DbqyPw/zaJbmwY33qlew9wTrQ+k8RHIIsI
celrUpwArw85T24uZUjR4ZuXGu5zWFwoGoCZLE
r3EVvj11/sG7PX+slUoYmcG+i1AOHPIc8e6bLe
hzFkXc8xL5I9XoM3V8RcKHwB3dLz1EHYMUoO6f
93ECF9btwWEI4haRvQ3C0CKNQIojbIosmSgiS8
86mcgBJYBkbrP4yDYpums6/RsahyX/OW70/MY7
OQXszUuDurDQQGsjeRkovSzCh7xUx7aq4bhIPL
bb065USdKRom37+BMk3frSsypdkKze1WLZXVe7
AdQEYjEyEBGuG1fiVHjibEFT0ybQqQG9179ESF
4a7NE21YdQ0da9SFzBOnoDURA+np+o2vgK+GC3
uXS8HlKHqh10SEfyeOuEcBs6nVc+o7A1b1VmVM
eHbp+6NyOkMxEATIJCOjL2/Ny2J10V2ndDVmBj
cW8cEbUhBQskLJnlucfScBGh5rahUl/ZRNo3oR
nfGJzBXwgYswIk5bBK1EjUEp0+gJSk+aCXz/7+
6MPrO6rviq6WampOJWrIJZwsRMLu1wEs0NeyvF
ptGzdVnh+Rqrc1wh1AylkWpc3QejZfUpS+Ap2N
LejTbq/tKVg4us9njbdkKvZHGAFX1AgJuz8hKe
4wRG3OhvTLPqQXWmy3pmU0iacTcRbBAaNRbYqo
Kytyu7+WXM5y6IGUGmQJR/640RYk9ECd4KjMig
ih8S5lRu+Fz1tHuL0ARRblkEW4APHhKJOoNtd5
Jn1PkIaxlFqKjtMs96k+EJtyDoTjidhZO+fFdp
/FEWa/hJ1vz71XXESzfOmZaT5GcfRqN3wGs1SM
jwc0sgjMJwi/qwCTcH6GHeo/f+1Az8cH2jzKab
B21WTrtfboWMEV1AxQoZhjA57wE70Csf+7E6CW
OaLIm6rK06g0Y//5X8Ud2/mpu501u9kOtWygBo
pB6UFGvWXXnSlZhI1iOPF5pfGLt0xB5shXvQ3s
/ihk9A3/Frjs3Yga79Vf/ulfDAh5JrP1K/slrA
ztXVkbzfIUV/UQpzG9w0LmwZbkV54iSf09mqlS
Iv56N0ApTOOv4UdgXIPtADZ5Vp73Tl/fkYGqsd
C2JyCG86xkyuZtPyMG2w5mDgxpAZvftBLHfxtJ
Uj+1zXhIKQKtQZxVldyHKbX+vlpSkwLfaeVrDc
nPm6hIfQUgRWFQV/YPQ2Tf5SGWae8loYpVvIs/
8QlW/gTtdl5ghtFcu1Pa2zQmpIO/zA9gEfiAWg
LJYGvIgwcNvA30QeEfdrt1suYU4k5ihW3gVXef
R1Vz04na4ROlxAOLcRLzew9H1t8nDmiLfXlOAC
CroD7M7Kg+DNlseJwlJ9gbMQ3dGgexxkBkhK4U
eXVNQJXLTHYmQjZL5CUVbusQ5XZeEMq5IKnuxW
Q6DB86/4IguAe+VQrVcDHroYEnNUuTQK2XUA1t
aBYIHOWpITQb9KnPrKQt6Po33ncQ4EF2YG5t+c
FYNpJ6GvQrr+LzNPGl8l1oUgEj9zZlExHt08+u
Nc1hGw4bwnbUr4khEJ/7mxyi1lz+Gkor7kU3P9
CBVNLgGtp545z9u2T+noStsR6bAcC13K7h80ps
u2hPoSYWerbLGdbX1k7T3lHF3S2ydW5p5oV/ga
PBnpGmDFvGmyW1ov3oWvY1bLlBwxYj6jRQd8l6
NKxjREEWa7hUK41VdA2FaAEjxo7URQR8/uHLl+
MHzQXtcpTHdYf/Xv514nnLUZ73KRIgGm85gMw1
H2O1aXedY6LF5mgGsIu0zpfCHF46ri4+Y5WDqE
SfTybTot2lIYuoVsNB15Mh8IDO3/Q1lp42czO2
ZUuzYy5ntpRP+4WlkPQM3jlW82xnyx3bNIyxoD
1pNp92rMvOzDNnHU0w5NdnY+4TrZnVDbqq6ygf
es14x3CbcHiX0MpwFsXny3qgsDHMLfgcsMLGCu
NUHIwobOqQLBtXI9MmBtXzezwzB32+y4aiXlUQ
xNJ51Vz5BxPWAAM2ZOK7r1EMsF/cPOivQY1kLc
LSHxmbF7b942AoHu0Y7Ult8yDKR3PiRViCdtG5
AlrXFeAikUKyprogJgU/NdcolwVqQtrNwyZf4+
zYYT8HkD5o8mqP/plp8Yy8KPhuBoyogFNmXgC1
Jh5FhV1bPebKMxoGhSEBQxN7GTOvTNXX9LVZJ7
H5W+HOc5huJn4htsKtTygGDXWH4QkAetwqenww
gvVMjNdshjeP6u7QUSiX3gG3RVEl6ddZnrcg2e
Mzuohw4zHIyxtrYO1LkWAlHkW1DrEIBVY2hpqe
NBovwjnIXW1PPLnXIqwgsU6sU1z9wkUYGkMzXT
2kQbn5uPdpDdLNjEm7hG5G8Gbew5ufiDGbceaZ
hTPPN+PMPMSoUoDJCM50LNwF+fzCMIR77oUO0e
vO9eLCgPjSZpA9uC4u+gLnZc9ZQBCUaNvR/oVL
EIlrVNMuwxX6GztHgynYSwtTpPYDSgyIhyfIMi
AuQG2P5j8JKZ3wxA4tdY8aIMTC154jrEuqRAJT
WKVkg0L0yHqkKwkJKiM4mBiiZhOvUzWfG4fody
e+mAg8rl8kNu2fVZfuhtG5RuMaqDG5++pM2YOh
jcuCodySCcgRBy1nVuzWDK0XWG/Mem8ilsZrbE
/tcuVKmI25Eqxq2pkwG3cmkEVYa8QOGm+yQV3q
iJOC+LkjoStcXFSN1Ggx1GkYGm43htcSXId+ID
V65wGiMPVqnQeoop5nKGWxR3TWlz1xh1HuhGea
yU0nNvZ3dmaxnk0qtRqpP389+bBiWbzzt0JVVz
YhSfdDdeHLCbn9r2wk7dEUeWGLoBJOnglcIR+3
pVGbyNaA6nGcBxzkrlw7xsMmnYFw26s3jIbtGr
D/XFcGvXgYJSuoljXZrKgpWut1LqtdE0F7gAG0
u10g7ZvoO/xJ4bTi5liG0CyKJZmuuJRA6Qibp3
ud8GMr3GWhiac0LG2oluO8Hl3Dv0BqMfhY8zEo
sS3MfRkpabvOSRRQMhghk12xqJrU49mhpnqxuC
LN1aoBRV1f8EN3pTRZaNXR7H5bfGUaYzVloUYT
tTKRW12pZVj/DqbbSunpGip+Uw8190TUZNFjYm
KaY2nQYiOu/+qUt2gNjycUV3yd6mm3LQlS+Gdq
FX5PQR40Bt1hQObBALd+IsyAFOzjrYW30My3zw
j6n5uBHxsW0zl0Ow32Gurbpm205U2xjPiRwFja
e0WWK3swNOzoIAdtihQAU9UYVRTNCTC+PlbdyB
1hNCr1Q34C0gYKl0Ry0cAZG1OuFYFDSAJNLHd1
H4bYDYWpZoyk1qlyevdG7EhZ4+jRbjWLhpGtaL
gFiGnAbO/YIIDKGnL/UIHE5r/sZpGdvaWzRNDC
h11hE4/DOdmVK507RXQeMH5QmZx81TfGEoJ4hM
dKNCsyD3qe7sCNXlMtj6ymg4sP2Hx48wF77dRz
7oLVc+qkuxRBzYe3IrA9G4zMzYhRvdhWq40fXs
VGsq9V27l0VAAFR4bbzwn04QxPkKV3zMZU3YXi
ZCRbZriAOQOwU6dnSuwbSLELI1ZkSTswT7HVoD
MY4TF22xsWa1cDbosjJSYaEQhnAlsNisezCfz7
As+LDpgyxCJGCb1FWwk//SRZ+q+5JNLJ2mvFap
wH/FUTQlMaCXSniumQfGY4gXZieqhcne7VqgI3
/rKSxCZr7cbRtk479OB6VIBW0jGrw3AAmsjrby
O8N1Y7NtdAycQKWAg4nqVn0iIHD9BYH7V7UNuV
92Mi3uP9K+BIgD4f0jn8aKqJeAuocfv7CR6NZZ
RnP0Qo7qTurTTo37rixhcy8VJnhjZUIOWA0Cjx
TUX0/RJIfIvSTZuKGghcVIZiv2phrRK7NffjSr
rRueth1DOdoglebFjdhA8OQ1pAK+wrcFANqa+p
R8fFxC4A51vWGMlFD7ASn+vs9lwD7liEpb2jba
xivXPNzgGemDnZ7H3tmA+FMF6hVVksIqBjSZaA
cJbn6RzoTNmm82WWRKpdHWKo4fDoWWiaFrW8ck
wNcBZ+0g2mgDVD08n/p+tMMOxp0LtnYlHDjg+h
5c8wV3+Mwjx9jiTmOR+y+i4KigCeheeMHAs4uW
vIzFqyamgIRZI53ZVw5Ed7VLtG75EDQjewwxxF
L0nyUiXE+rjGLJtThUWuwuzvMwO8uNpRlf2e3b
2aA5FQIUFEW1QJFriMFka5lH2as29c88OBSR3s
PIe4lSiMHIQgAOjby9SLDo9DLeShLZDgdTQQe1
rfK+ZNlngkQvbuBKg3/YnNgy7qeD6wVL6NmoSp
A6ACopNvALhuNWjH6+8jHXBkfONdUSdMKN4gBj
5VlMKu6rI/K7yKCS5Z89erx0gO7GAy/YvvHumb
aI7Jxln6QCGOe8CNFW5CY0Q8bZVQmuc9lZB4qE
8a9Q3VIU1qEI8V5VEj9gJy9HXFTnN0Na/adJQw
m2X9a4nmLSgkhxhFaZwENh/PM5uNwy+Li0PB0j
XGzi61BnfakaSZLPs2HQ20Od74J7CBKEJmte6l
ZVfXlzID5EOj6yYf17193zAjJ4roIQ45peK+fg
IjM0ZoC86MTL+0c33FAVbvBj1Dh7bSEveUlt4B
ucsCUzcs5t9Xv1Xstucur6XDBwmvEKfqjGJ+Tv
fSQoOOinQ1/MFEl67DdOZh/UqZgw3WMaoqZ7ll
R1UIyEXG0IDdjOGf3fLSamdhIQ5D6SNOXWuCmf
r4rFvZM1GcGlKjjwOI2urRyNq1XMetasZdru5K
wnpOxnjezUYboR1bPW0JViN6V8GWqZ3psN6ypf
XgblmNLCgF1uLixbnr9x/Yo6GG8e1Q/bByLaGu
W+d84JCOz4k4VgPiaKIqKl5lFebu2qDAXVHnvD
kfMe3SCHCEKzrB52sNtPAauJ45zbwoEF2vyWJR
hSs2WFB3lm12aJ097zl5eghBiobSXhqXIdrmgl
j2zPw1lDDEcYP0QdAwpzwfUMO9XoeX8qucFxRr
U69bRebrrSa99iYEPtZsHciXF2w2zschGQQM9S
ZSTkRdv3PIdcxkwrAnXWZQzaHKdCtraNWP2qsy
dmz7cRi15xRE4EcXUQY6TnvOhUF3o7vb/Bg3Pg
5X3TZrA7mtdxowyPldUCAD5cfYZCgLjC8Kw1xT
+VrKJoNeAEvJvFk3adumCVmYYsLYtS6NWOF9zJ
xrHd5zL3eNFvdOhwaQFQvK5yTW54SGvxG7uul9
4AhaWw+QrXsGqILyOW8mOIMdgANMg+CkBx6iqs
Ow9f4hq4cOZbC7l9g5Rurew0ukIt3WbMZl5yVy
QV3ZuChgqNEgOyfcFrPWjMH44g4QX7Q/FcTYN9
N0B9Q9XGfRBE2Fc7pXS+BbpJf4TluyYT/WoCTZ
92k75cYNu2Nfwvbip2yKuaalH5QiNp47gHIh0d
r+I/cz+yH1hkHo6h621/6g6I7WfuGvo/4ycVV9
YjKAVqmy8WNsGbPPQ89gOH5W1kvZQ6lMTYLfTa
gSKpkZxwkIRg2+NA2FRXS5r0Jd4QX8wlcv8I55
2NZpnseLlPaWbsIwSDLc8kVUztOhHE4AVkPRoF
UJ5ZgFpHN0cOYOozB+hnnUYBFZOMuXjT8gV5lh
2Co3l4ZwMBTY7WjvTUYtviBEEa013eoYi/Ii38
tVnVZnGLOljCLLYkaztUHeC/U2V9h3zC18aK+j
poN/YyD4fcK4YThYIbAyJcmyzNOZBhZoEOkSof
Fa1kaYL6AyIbJZDBQEXQTwC8LtvCo75L7rhgB3
MX5BQGP5AkTN+4S9Y71Ofl5Q7Ms9bhZwxY0XC5
53NwsWIYhbLV8+wafOuq/vZfVifLASHjtV3REV
L+4QFHuzv1DW7ydPxNuqPMuawtwgU+4CyiIIxC
9DmyiaoiPho6kyXkYJ3jGHGsoHH3QHBqUwipmh
/VeHq0wvBJDRImtTn7KGaMbzCAjy6ou4MlcetR
+sWmWY9Ogiakpv6lSzTScf7bWrucBcJm+qy5fe
ltgSz57Bf4AWNRwXkbz0DnZ2xPbOavspPjzdXm
17TxAzVvNXH027KdCNN+i8lwgiRQMfVThczgav
PT2zfbQojgSkqs7f0KZZvChKEpWXJFA9vG7PRy
996krVqt+8Kg1P53yCxHZXTAtH+3RGdTrUo1Gf
2BiQ67foC7K4MJd+WTmFdNcS88D4Fu8bb8+kBN
0Jik6NdtjVUncklTXQoshVyU4GJxFLlSc2MS5C
28eAL+GI/e3hV1+GLRGb7OwKSzl1Qa+8cPJB9b
qEQQrdLfuROHBYBRkxg3AUbFgme6cUR0ZdEaqg
hjkUTviOL2oCODvl4ernLej7swoVy3rjOAq6YO
iH3dS6dVEGEOVsWaW3f4gwbxG8J58TOSTgOZUZ
hhi0gsgYO7bw1JNrg1wx2uPOEWw07U7fdUK2gT
85FllgS1hz7Fp0Hxr0lwzad9Z5oMOz1905pnti
NF3ACIKKviht7MuuBVlWY+kqlMdOEcmzCGD3FP
Si7KyJWszidPvjWRbjowQlEP+WlcQ/ZxmCkzO6
IXlGt6LyvIorUVRlBuIs+qFW2WokARWhHIU1fU
jp7ncKcnqVt5gJit1n5NrS+6R7RkoK4giwdPRK
0QQwtqnvvBva5C3rpGP7b2WEucMccaXHqlSVKb
AlZoXoljhKixrTmLylWwMo2J4imkXSJwu3Yn83
gNNZqbL1bJ81gc5xMrO0FyvA3bow0psAuY1UcH
pnD+yFybahFSLbRbOvtOmd4tcHFs1eVHtntxJy
He/3ta12EG/ssm772tnBgGfr22wYKmTJNWZv5k
1UL3p78y2M/skLgOZ7jPJ8Bg8lObBq2Zpbd8Ul
FSlZ3UibYRhSvQATt4U7NsupKZMc94K2T3+lt+
T00bX/LTTIxBPhl5hLJsCIqc+zyzTxt4ObCbx/
D8XGTYk/QK6lvy9wqBW0LC7dVqfWZWx7HgxcbN
q1n4URSAbUh9WF3arnNmOwTQZ2azv4dyBsPLr+
9gb+eX/jCTSspM0qfQ36TSw/4Ma/5HQ4r/YwBa
643IY2nrik5C7fQourbXyKrvBxxzxqD8ZqjoJK
XeVX1LqGhUuyJgO0b4wMczqKJvN7oAkSprSHJl
Lr//wSbVwgD7PDK8qVI84jubyx/V4CWvZcWhKT
qrzakw05BChLFaJIzOZxudC2QYQu/HIdTNAKS7
GHU3vLZlVypWeIz521ugEh1JCGZmjYkNqtIhtz
o6YJY0bb2KDtnkxcs73fGMJxfBIcZyd9lwIvIH
Gs7toEQFdGQzj0nUwgEz2PhALU0xzJkTbEd2YX
zGU4ItxuoyzrCLfhc/E0fL745ID+frOzAFE3fH
7wlMtz+PPJ4hn8efxJJ/cCdlwauwxNMJRadb/c
ZKFx6lIvaz1nXDXSDygeysRBUrSgSNdyLRPLSY
0b7L7tX7UApHOt8MnwSo+c3eMsYMxBx85sLlPe
736BXzKasAU9SuiMoO4i6MeuqYCQy8oz8mpSs5
EIhvE7CmXnCy5HHGzliIPNvawg7gQDeSM23ReD
Cnx7Z6YcOBYXnVlclMbfs5VwXFc/fks7mlwttu
96GdFjm6HzZeQayp0EkCLzyM523zi/+0X5kczE
LNyZxHAKRdX3tfSEqII1sgtlv8OfGmwgw6a9+8
4X6/C0kP2rQdKReTjt2AqJHobxYmT6P/7P7i4M
v26t1z8vZ209Xc8Xd7ZAEd/azBQNa6Pe8673jr
eNRyJeKE3qMAR4YAqmAAXn39TQT2oV3gMDqtoy
s/bER3o5FbIDPegDmAtwkO3YyQU9JEBjWKAKlP
WTbDDvIkkmldxoAT5FvpUiBlVLYPQbRowVOq6M
A9CiWZY2MrK+9xAoVeHgqy/fqxBAK9xFg0kpzw
ZaWq/9avYdbFSIY2Sg1Rds072+6QzrPl2YxtPg
hIspi2YytGha8bg4JzwklM7S/MAbJWpLC3VpHW
b1rokuKPPZgm99QM+q0sKyEW4F8L5dZOpKtmIe
POI3Yn0StuMO4xHlTk51SrJvbCVZiG96u52g9+
Ebx1SVWKrF9I4BW2vAQc/tMOdoH2iYXpjk9GQg
p2/TJwwWjpi+eTK5PRmX67O06aG1dyjY4+H+ha
C7wS+2QN5eGKvlE/H8lwM5/9mWLeg//eVEPP30
HgK+FQjW4YNGU3ViSUFHCwMfTqPg4wtS7+0HM0
t8toVVftsLYx7EZvQVxEutIA6iLkbMBUgO1K3t
seSWdJUBM/+gHXzEw0D5jnrRsmw7wVeYVWpgm6
zpt1XrXTVuZCF5s1apoV4JzivLtrnXlEIpcHMv
cU1tvnuXYS77ZE0ltjNR0GJSNakib2l5+6cHJo
o3WnHKpZ+Yn9FmniWtW/V4bCVopLOzNaWIS1RZ
o34UV7ustUCC0yoprKClzO/a+UY1oOUgDxOblH
SOxhK9be5WlFN2kbTazqqE3C7KkZKXMBhGco2O
ZRlVOUlon7mpTjeKKw0IB91NvG+yrP6+Dv2wik
eQM641wk/Qy73y07J1JGpcK/vGqCWPMp/3MlFE
NQXTq1suSF6qsSTulcoZW5EMaiWYba80W7zDK7
HRIZGZWLQ6Kz0S5D+aPtjoZihYGdvgaSjIBKVY
zEaXwz0cDut8CZaNPQGOdl9goB5ThNW5/mqRx0
6bYNpr65Jcqn8f9w2ovDtP80/EJ2L72ePt550W
C0P9290//267YojmB7rcujETfaFvwHat9iPyVg
9kS10VgWt9wgTBzF8DCtZves+HRIw0OoNx3pGq
ipxUEwk9/Jp4K2i63l9kmFVBzMqMMO0Nx74iJ7
2cTtYplPBHrDqhjOPAiThD4kg6Fw73ushqmMLH
iH+qkZ3Tpd+KclnrBJuDRHhuijuAi6aDZjc3kk
/eI8+9EJNX831Qb5g1OElH1entO2Q75aO7S9Eq
x63tkdjvx7Q/eMC7ZYYm0HRO2E61pA+D1NrtiI
+jwoMWHRSglSU79Y9hIXlWfw1naxftGAi9LYTZ
z2C3tgIAAMZWjlTZ0u9PsEKybMguviue72zBOq
MW5B6oHS9nWfx4lv4AOo0ffvrJZGsSbj+dbAce
50iAKsBjgLok6PAIMM9Y1i74rqW7HGvCJo86Zz
uCcxi+wA5V1gP6+ABOalhv26m2PZj800/XT377
xWR7Eq6fewddxzXOmCWPsiKtlhJvtj77dCsI7r
8XW/fYCNyvsb148e+1Fxf4HQMTSdL6w5Ta9CEl
vOzR27d7txuK2NEqa6t+WmBZgW57ZB1KKqCjMR
HnWekk6FCZ46kKq/4Ou6NyAX0Qx8PGRPqrc3Wa
eKxNxynO06jRe8vVcRh6gGrWxjONkWtILmhQL7
a2RrNxkfd2xH1IwAD69WaZ5bKLu+qIVQadO9DA
735RtofjI58+b4XfDgrjeskfzgHkwRe/1i/m9R
Kde1bwaFcGDf78v9/yreF//G+6KX4ki5o2UfGb
Nk3ogv0Tla4Fyo4qGeVU+Os3uo35ohY1XPxAr9
//QK8x8JPGVHVN9lT8XBp+PUB1Tc8nJx3fos83
vuQFkxpYq1sInQZYU+JRYZS/GrOHKu1PBRlZ6p
9hiN8r9fT7TjV9aHYB2ULx/eBjkTBH/makvV1s
ObLd+8rxDmPjJkE/Q7WJo9kmQhbuN2qYu9BnMP
EQUN7n4zAMoR5+ECtPQNIm8FDvIw7X1pk09nCc
iZ/Rg1KyT7oaY2g6A114lZZZEokrla9u/PM7LP
N/m+aY+tK/MALpBZf8mtNROdO5UFmpcCPng42c
dzZqd8e6ToEYA4EbyoMXYc1vOomvF+ehOjjQeX
3wigztjkkMdGFSgVl1OSMY9oe2b/V5jW8zufCp
A0wvg3+VIdIZxJ1519lg6l0OsU7oO8Tcf3dINi
Y/oGrTAWdzM7pQPBHRruDEDtRFj2C39K0xmZJV
oE4b6HiorekbyTiOubg8Ppa+kowfO8OyNxF9J2
o4UXXH2ZtRBSLeVPglE+/1DUqqMLj0fIgV3Hik
M5A70Xj3EPpe0XtHNO/ucZIHgL5qQMMcyrRWAT
stPnZvmBzyK4nPLNB3rXSbqdvCqW8+EWYmRasf
meEgIolWpI8K9f93/B2uvk50DsVp00EVJzeodv
rommd7AyQfn2mKN6d2/2/oC4Bukil/m4yPCjpP
9NoC9Xk4q/V/7tGFu2JHi/D7QeRot4h3IwtN3M
mOAgNRbIBgfeMT0elB07Kz39mNnXslXOsrvFui
q70HEWCktwUU9wnXByZb1OwDosKHNUk1QV3vIk
Vch1UviqLFitok0LUBde4puTnlReUGDqhqd33B
Sl/DtS4m0A25ddfN9vAGaxEWy1xm44aGUVf6i3
An3wmfCvz/s/CTx665gVyqfb+sudI2i5J52r/W
RoXDS5KO67ayXbf93IXxXVeG1CU33iZaL37DrW
fgoXLP7nRtQsStT8cClOINVLFGOqDvPww+Bud4
7D/0w1QstxxaU4rhPRYqHms9kh8V0I34onEcDl
uYu46cw6RVnNG+fGoZ/sekBd03mX1DCh2wwrbX
zNFKyAK1Me0Ja/ZrJ0gXS3X3fd/EyPXRYNMlUO
UWu9fcXi9lZdbYuoE1qJDy6XS7MreaDTMGfXpX
NCGmmMO/yUTEuwJU1vNdujfHkgE9oOqJGaKAe+
NDBHopaq9b4XaHh8+sfIv8tZeoPFzw7Y8tix1j
OUgoczwemh/bLC+OOrsk1Y2HpJI8VWd5BZS5CO
tYKvkAao/xI6rSMZ+eQEjzBEalrl9dLFB6pOR9
Ws7W9HFPsbRxIouXb0ZadXiYkefGqQMi+WOxfd
KnBGjZNbEXvVALJ3jSswJRHDZJ08Tvn9/s9b6D
Yq14zFaq2iG00FPunn2cF129ri4pHQbNSAdKm4
I1q9k4MiV9GXwSejz1T5GWbfQdB89aGXvGVJOq
xI8tGys5+7nQD6/9EH/+X+yJAC30z/9Xf2Bxgn
leyts/FWlTIT/6jhL90DedxSLC3DT1MsfEbmTd
Ff4VxloD6YUpNVgpUABzzLE9aZLMppggOOhbW5
WlkyVHdttwiID+ZoXQ2R0L9brv1DGhLhgXga57
adqym15yklztuOUv9BX4l+XSmHEhjacqzxf9xo
epmjWLK5QiW83XlKjp6+/a0PFjrylpT+YTgVP7
1OvP0gbTnp8V28wrnzOMEtD0JwoKjun/lco+uo
sWZfeLcvShFH7XGaZJ1cV70HShp2Ik7X9WGUhT
NB/5qDJaz1NyWZKgfpHJeIEHAwMrDDXAOHNvUe
WRt6tY+bsv3h6xNJrFkmM1psPvgWvGv/ayIyDn
nLrBBzpP9VCNRGJnxzYWYRTH8Cr4KZcoTWPdo6
vrF6FSamHbKEsLMGzcKvjjxFc+1Khu7bjqo5N3
Zg3g7NQCIam1u31+MR2piGccananfaSSwkGzJx
16armstT+yEzh4rVB6iJp6haMukGsrQKC7QtFT
LGp956S2aULd29VjfmF9oKq45xepptat4bWTCO
eVufrCsXa2BlPocILZvbQidIhxpMJ9v0LVBQU5
6YeUU3kdfqAzGHZd+YRHthxzSO1am7SBHgfGEw
SnC/70NpevF4X6/on6LJhbqPJ1oRGyu10kXm6q
OBFEWtG78A4RF+Ns0LqsLlsG3afUPqUr3JIziD
35L787fgJAb6XPZRzqC+Dmn8C7f6fVLPxxTBlR
W3w8EeyKwzVOXYdXl1QL17w/cOyZqzfX65JsjX
8qsF9qPGJdEPHgrNKnC3etW2Rjp56k2N2eeWek
YtSev82rFikE3nssOFt4KBdp6VfnVp6B894XFG
NqNcFPccfpLtl3OQPJ2CiKEpoJjdHIUfI37Aoj
SHedOMDx5UMljWhKluW74wWzd8qtHWAUed9ljs
AfdEh2s12F8EyFrhU9ClXuOmXv2ETxxj6OSVKg
+XxmL0RkbCrMdGAyP4ll8b3/Qackhu7qqIlRsK
O1VhOMTfxsAB9qSgCip40Q4g1LeMO6j01wG4yx
GuyXZRe2Tk2vp6Gt+p4drjuE7GLbVd44PjV0jx
E9cmPUNlshfMlJNQrfeSUrqEDSHF+GHFRJV1H+
mGzRu5tizUJpZ5HoFN5rpWftITsvkSxu4z3RQS
QNZzF2zzEoGsG0l3QOtz/u9ixe6EhGfkfMdbEh
hiTWCR4Cu9mo+5F24sEFucNGJFJAIMw3MTHxXd
b3W3HeaxuqDAy2KNvLwfD5c0LLNKwxy3Ap36Vn
EcjiOgP1I1s636jPPNzIX9d80QjRz+QmsDNDQJ
U6pYiQjd2qELbRu9RdXY6uCezrzGQow0Wa0R+O
R+is60WH45iOGIMM2p5BO2T6UXLFvGbN1unbua
gEaC/fBtznsGB54gUnZHKiyy+ljU3QpwPsnGKQ
8PYtShXtLo2AMschxtUcfcAVgm7nqykEAX8j+P
8BUEsDBBQAAAAIAAAAIVD0ATZhFmABAPhfAQAT
AAAAZm9udHMvYXJjaGl2by53b2ZmMgAjQNy/d0
9GMgABAAAAAV/4ABQAAAADTqAAAV+EAAEAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAGpk3G+4wHIpwP0
hWQVKSTQZgP1NUQVSCFCc8AIUuL4E2EQgKgdFA
gaE+C4ReADCJ8hIBNgIkA4k4BCAFixwHjH0MB1
vhMnOGliNyNIR3W/DUOaJK9gQoFkSZz0OvREPG
bv6GSGVQY4j2HhFQFk3XkhNGHl4lw5vO22bh9y
Klkv3///+pSWUMTfBPSwEAVbdt/5+QYG7kUI5c
kGsLRMfII4cm2lJG3o8jzoLioWtmv+X08AOZwl
qhW1TEXXCIlhKXw1IuaqJDiSp+PhdduM4zKIfB
HztlaPSDLEPR/Dao5pmcXITXQhkIp3fyUMT8XB
TfroUCas1Se7cfFs5q3ozyIzwMxU18ktg0YLKG
/tQoIYjsYtV3btnYjX9hf/4Q4vI8RkFYxFHKXu
wqrQjdVuqXxc4L0z7seUNH0P4VLZlRYb7wc30i
PxDW8bDuWJPuT7Gf+osFgxdUcX3L7XA8bcTT7o
Jn8r6/4P4uf7iHbTRJInGIXuwb7Ete9Jg/qhJE
wjUxs9FZF04fXek+4MKtm/rLaGnMlbt2rWZTCC
oGw3Lc2dDGSA7O1cw6vUWLX0qsgmnYX9OtBpyr
qGLu9cy4MVJHVV7mbmuHSIs+UEK040i8tpeNJ7
1TBm0pW/5xJBd0/R/UOUrNuW4wq6KLfcOxoTwE
2MZI7H+ERKSEsh606CUs9aGfUA7xa+tnXm4Xyx
aw1ALLkhILUhLt0mkUYhH2t/p7ekZdeqWeZyVG
NRZKCEjsG6Bt/h8hSBjTqXNlIFPnC2PRHtaiXk
Xu/bg7KiRLQpFuQcE5F+3L3ssU/v/d22/fJK/N
9A9MqaFUhWOh6NbnDMagMB5ZayH+ef96+lr7nP
vQ9/UAVOSMIcBMyIQQzCZjNNH4o3/6n+r/z1qD
G7UlWzIrdlJIm15G7paUS/wA4OsAQIoHCycuOX
bsyLZ488zi+X/GcPe9P8GkeymEtoRYyOanb4RM
rZxO6oM//3gW/7dw2iaN2bBJ2ik8WPrB3jkz7w
PAAhxu/F6d38/I9sJca/kDYIlUdILEeideQJBb
uXXCH5g7rBb8Kvdp73f1QhvGMIbvKstAMlEA+E
R0jM8BhJPxFiBWgBSgCSyNQSm7DRN4C13++gE3
/f+z3k66XdNpJxWjHeZRIAmEoBbFAoSAF66oPL
PvqvvJZvX1ODBJUkHDzCwgubt3bINlt5Q1/9Bw
z3KXAD41FwgSInj+Ya3f2y/iwEW9NGqas/NbRq
JaJovbfLbys/V1QJzfuyBx5shR4tBBRodBYqdA
oBWtZriZqqqLuhpwaEGr+dGt/z7PZlZMqi2aTr
tmy22/yhO7AgwMBCInokCA8f9bS//YGXsArFKy
DJvr66qSU7WHiMnw75b9HxhmOm233Xalprt+Xd
pnpn/29cql1/Xt9TWpbEccBjwQNAkRUQh4ht7N
+vHoxAhJgIRQCl2gVK5A29t2N+ztOzH9E5GZlV
OVZ+a7TuHh+7U+73vdQz3wkZZIhV1sNKGwqFPV
HaLyu2tDCkiFFaFdGaTJBqbPUE6rqoTGxOnu9C
D3zBLyaw/hxYq9y4/Pve63SEO0GeSQAybZEpcK
GFZ4PVkoUwhYdj/ZrP/3VIOkgd3ZS58AYv8kcu
wkoCdpzEnm/BOg+dLODoi6u4oP9gGCAf/h3dbf
MI86/j+beVQqD9qClsiLqAHcVtMTk5iSG4zsDS
aMERsVgqQJBuplYFz0V15/RIZ3Qzrtv7E1kqXR
EIotUxwHNlni/w+Aq/tVkec7rpqriusAKIsc3A
24aiFKkKB+tsqoXjDA/9f0le6x0tpzR2kF5Qvh
MGKtfr/zUpH+pqAmp1WNaTpCJjTpMgv0GAXgSg
jP35el2fW/NphskpKySJlfNBu/SJmXoEw2R+YK
kCBnjbWHW9bP6u6szG4wK6tJZmUBUnY2SGVXA9
CvqhYnq5qYZTfpgdHSaklZjqOMwxgZ/ysLmMlq
QDHVDZLTbMzEYozseseR56xx7mrPe96jjrrqtr
uH017tea9U0xZLPd5wSB0cQiwqmMAdK39RaVRx
4CpEPnUL8gg4KQYMnOlExcD/w0EJ91ZkZ2e+Ip
Uy3yFXqQtdlUu7sipXvUqVKkqVctEZ+q9lSvWm
dbVa51MIERqQo/A0/6yp1d+tccgrOaOYkYxUZt
DQzAAbM/vQWr86b1bRuodK/CHOF41YukzIJ4vN
Hqa+e6KD+SLeqVStFxqlUa0R2Q9eEiGJfbFE0h
IJPfL/+9Oyfdfy7H6vF7TM3g3g6Wc0tmZC1KYi
LJ/u+/J/et+S7S+Z5AFZSxoNyfaARyF/6esLzR
ogdoBlLznsIHUEXTpA6rGoPZNwlZNuU2XbVGmK
nK1CRVWmKXL2/3SWrb58xO2FqHSKbp9jBbjnKl
UqlufP+AvWT14gHbFD3g35FNJII6N0hN4Q+gIE
bXge/vCn9/1R51oKKYz5x/JAsjhcA5QT5Xie51
7V3ND7arGELKBzCqzVqT21DKIWKCBlKPz33Df9
Y1f40yTWGcWoOGp/tZuulu0YjiYyABDB7DiIrF
sgkrSMH/z95+8nrxI5xSZa597/gJakkXd9VjT8
gBOecjT893+mZqWopMsoPMAOd9VoAXtb+h+stI
n3RFtKWIswJQgo8EQd1ter0noQq3qM7RERRDoO
t/3H/ydz9TwQsEXxOBdZRIUQIAQkWSzbqNu4u1
+aOn+QOV24/fS8TTvFHIIETTDnClbfDfvv7zGz
LZ2ZXy6lSBEREQklBPEH8W0L5APLfW+SQqV4pM
sHqqD0Qtfv+7l6SoJTy2F6XwrfhpkMdbuU3EqD
GI8x9d9D+X0mHfHtmTRNp8KdiGMBjoxfH2Q//f
ckMLZaVre/9+lb7d8iKiAqVVQUJIGEEFBb0dgg
cFY1+2Ela+STAEIJGNtiNKshaKBRfDhBM6gVA9
qr2qA3H4IhIA8aeXR97RFPkA8jAFABgAWBnM5w
ATiVAYLh1YC5yu2k7XUUa37jaz7mTR7nHq7iUs
7icJYzM4zaHsFffMxmruE8jgzTtocWJY9wGSex
OIzZ7vfyI6+ykRu4OMzZ7nbwCvdwCQtD53b7Id
ywnT7ksnDKNtybg9+lNQkhLye4s/D1qSZUY1bx
NJ+qHEUsoJqZzOBTrHvTKLRrHCP9SQAMW6SiKm
/IUeJiyhCu38Xm08BQjR4JAfyquPW0KTbkDY+N
UHAkpZ/XxETA6EeoHGeLGoUiOdaVVmLpKMb+Pu
acGo/mGWVxApTHWrYShUE5in7lMQQf4VHF657w
aR1XIvXXpQSfenlYjwlE+r5ZJf+PvSkOKXRuzT
QpHi6aOagPS9JnxbWz72J+yz/9ZhgN2eO+epN7
PyqxDd9dIif6Av12yH+GbC2LokR+Qfz8Zwb978
jPTIeLnGPfHDlOVHsgziCjUd2P6Ak2P1g//CHJ
vNXn5eIrYHIBZgFiMIrsQt8d+uNnj7nr7F/K2B
/98mrhCtmU9jfOnZxy8q+wWcE/ut/pVv/yrf+9
Wp6+T/7l/xedDPw7AKAxm6Hzh/OT59Za1LWi/f
SV4wxROfefuf5zhlTzg89efvgUb5P3nzu7OYxN
5evnH1sbufQqW3z+z9ecPN1uLT7/12vOnd7xrd
jt82evchrWO7xw7hF2TbuH799bPMHetuhH3h/t
IB0fPbI10j/71svX/1lub3L35Mq8sllIKwvawW
8vvjhqXBY7uvzyGMshPWHi/+D7+srLo4ErzeTx
H2M7/1Ri8vQmS2869e9cff00m4pl+tiWxMHP2e
KdJ7cGDUtMZ8feLUbOrB9ffXG/3yANe3W/1xTf
/49ti+7/lU1mT24P611NwpP3riru/TZ2F289lF
tWXKrKu37Jrf488OMnd1jLn5NJ/IFN+WuPH54u
r9x6ZKjQLrx/itpPyZisyOKn1Xj11K70uV+Ph2
mYhDNY2T9/4kzI3yfT9ENXvl9W7xfG2Qc3peZf
DiX7g4/Pfj/WR/n1u0917zD94tSwZszlkycePN
V7LJz68v47H/0WS30b7mPfFlJQXvujyf+TfFze
ePnSIFvZcumVSwPJV/94yaya2N5NR/IBurL8V/
xO7lRMZF//NP5o10zqo/N+aeSMCYPeu+XIn7Wy
2Bt8b+Sfpu3w4Buy8h/cyciZK6cZWSfrv3hh2C
FXLvnzqwQWvaJ/eH7QWFuv/sqiGc2s8cu/feJ5
caRP/A88jjoL84XfUfAnbZLp6761+veEFmaX/s
UjQ4p2CRCcMwuEtmYJTTF2qI1Ha/5zJ1pkejK9
PeZ68FN+rPBvfS5WPPyzJ3/XpHaVM5Q6yGMRnF
Uwt8vvHkT++3ZOSIkdy+AtiRwsS44tPalGF4TH
395aHv5Rbt4y9Hf/je3L7x0E9tu29pV3DyL9fW
v7fnerRn/q7zygKeAfertWnYX4tyipd0Dmc4F0
w0lSBlXxyHVXrpksr7Z4eBlUQ6sr1V30itqw3d
mP5Pmwd9fICfeKEYehMdmjISurnS5xlcxxZv5L
Nb+TSfdnpRscHjfrIdFU/+yYMPWWYTei36u8HW
sRFiMyKTTLBBdmGvxoVJmHlBEWJs14WKrc9u5p
s/QfAoBtfy6xrPsnsDtOPC3eFqFAAO68XWjVA6
eNtrZ61t6NEEkLhpzZTv9zHdfRMTg4MOBzEVXJ
vAAK0vj2AguqCktwRujSJzipFCh1EZfTIPcaIU
IU5mOQqEUce9M9NG5P9YRjxzir76BngrEey4m/
NHY8Wt0VN2pm6dd22qOJw4zI39z9szdTb9/f1z
H1lqHr+899O2r9ZiaBbGXelakIjC2mb/mRPpei
W2mQt2s9C76Z3TU8/PfMdRYyuGvXmq9OAtgmyI
OulBypHqKIuKwESAxtBEeaiXBoM0OVLasJmM3K
po+2ekB0Bow9PdRc67KJGU+LDfldIUkhHhAFs3
FvZzx1tASbqd6hsTnByqwMAsgu9CSelKpXYQN8
iFU25PfBvsMYicjzt/84SCR4JBUYEaHRNqbmJl
i4ttsId25f9ETCJkm8WA84OhiBxf5ZYMtmILYc
rFEpK+PTI/VezW4OT5zrS+PywY+5fEjQuz/Mcm
a8YixiOJB7CHqNtBQj1pGcSG3/UYQq3IbjV35T
US9rM1RNudjLQpVMXEkcihMNnjV78k3yr1pQxR
O4m+CtzmphcFBg2PJRJdk1w8WSWtR/9VxKVmyq
699CCHyGl6fxGVTz4zQPlG0AHHRVI4gaDLJ9Pg
iY2WUKKmD7yS7mK3Zs29BzUs4oThUmW0XvqhfX
M59UfUZ1SlBOySPjNtM6So7avuU6pVYN9ssp4s
ygvBAQF00bGbXUViVwq9Eg3OIQklHdfb1iEnxO
ABFuoEfZRGV6gaf2eRtAxJh0ZTm9k3BxbHQ00i
LZlFUhNHrBJa8eechVcgA7QvVJ/UdhYVTEm38X
tUFSHOUCJhGY8WouK+19A6AVPu0DaakzAFitoB
eIt8E/eBuC3nLcE5nNYJQKOegQJgGcq87XVfVg
za0UNaYu6JUXayro5kMhqD410zyIDr0EnWb4uw
TYMrtzIUZEBB54zmJNT3+UgDFiEUUQBPTr8NpD
151wgJuFFMdrxiqXK14wN6iUGT/1xuCOuBmA+v
/sU7P+8Y15SJrYM1c6nkM3XFsSzTuDp3LqD2gd
IS82za/TyESSt206WDlNN4AH1hAek7bfNQ3c8i
8Q+qLXp0fUfdn09CYV2vumuYlgO/c0OD0wJK5F
9Nz0umrpzC17N88T03zqjZemjUSenQ24yurNTU
/v0VoEsA8a2YmD2IiVQt/N+p0f+Za3/IUrD3A7
13IRJ3HQe3e6+TjQI4BFzpy30ZT/l6yBCtnYpX
QMOPTmmAHWbldgeC26Ng1cOjSuhYxhWGZfBvq1
GLnLZU7xid/Y9KElk/9MKif5k8RJiBwxT3QT2S
FEUm/efoVn/QN7+xsIewk/EpYRmtaeWbtn7cja
COzwXvxYaykpsRUb4hWZKbnTJ+UQ0gsplDwBHo
dav7NWUkR517qX2GJZSHG8RlGChFNod2qRwMAw
vmI+ncqCs0w9USz51MZTloHvEUwmwjB9SD3Hwf
uHjmFpmOdL2cE72Ab5wBiOXfw5rHXfYBtiBv/B
eZAMBDaE3b3r7XY/3ezzaI93bzd2eWf0Y7225/
Z4ORbcvbuzq4hgBEv3Q9D+1jHY2nvtwjWcbeFW
f1fyxmjHWm3LbfHN2vxpzsMNVjVBQ5Cuelnnql
DBcgDGyaJi1EtVW8XExsu/RlnLrRTFcDKAhgtS
swaRBPBm/vnCziKFYx7i1rRS8RTTOgCBCZcqVO
yYB5+PzHVEl238HPX8zET0TnEAY2IqDOAZChA8
i5LIA0tIyDUSYqg2qxhHnkA8ppeLzxE3nFjHiF
QnQDoz+uthwqCtkKJLtD9bUPNxyIYTYTCXEjEo
252cDolx5ASxBospMHjcSVgWYVLXwaIndrACt1
ywB+yOZgq8s27oaYB34lzUnYM6g2insTjw4kI4
P4nzZG2rayHvu9ff+kVu6ayFO+4Gy1mr5gLI+f
VGDBIGiaEMBzwUiDb/A/45VvMy7dzUCjubuhdx
AUPosqBtEeX8h8DeZtYupYi4UU4zjrmDtSJmMB
hss0KGSOX8pl8peTfGzFhJMwN/JMYrsYDfiDpX
+S51eWNR35ilSNCsa+ZCl3Xk8ZCujzjDzunEwV
jO9bgqOCGepWRxPoxGKUBHHzTPEggINJfA2ou6
cdKrc37MCxbOX5ubuwZ9wa+/3aFvA9DtFl8IXx
yxg2i7fs5Av8SGRJe41Y5IAMF/ObVVUsctnZdU
AaJyaDCElsNbEqqMizLsW6pU68iSdATXnJVPlr
YTkZ8ZC4g/i1Wz10J/zqkcqlF/WNvyBT48sx2m
6xuR2BS15FArN3ILf/zFw5JTs6gJyWX/Snmuil
FLla5ToQUS7Zu5tQM6wZwTJCe2PiNyCkjR7DDy
bOXaZnhZzQtRY1e7QWTzowjXHxyiBBYYElR3wK
jSgK0aW37fUNGWksgKY8vWS17ezTDsvt4e1zGX
g7KC2xlLyzjjW1RSGbUnKDvBZQgnQqthkXiuG/
c/vBkiDIaEU+aaZYuS34nT9KbIQHZe2njgg9wK
A6yIDJFlfaBSubELjw1w39MRN6/EGAoUuUyMGg
6sErSe0JqpCrVqYVSeYTfFDEb7zCTZSMwlRlOU
OCiPNfcA6M9zKwmAlbKWbmzGfV9WoAMaQeBVvr
i7F1JvhvnhcUljODjMTcZCmSGizHZxWgT+QA/A
Rz3EQ5M3P6zzvEUD0Di34ClXHaJdtEmzyr+huX
dAL+gtG3cBYMQ5HdBurdN8Najy0HYLyThIUYfD
/D7jR4AWcQ38N6cDoL/GC6d+GyZv66cx8aG+uz
daX+nV633o2a2ry9GNoDmaEsp7ahDJF5XDG0QU
El6SE3c+0m5v2NZ54ATAoCFB1hho5m0ghRdhPp
wyXnd3/9RWVOt1gjESwP76vfZwB25g6SPtZcQK
Z30c76ra3UvDrqefHK8rhotxLSFkO1MLx5Llhs
TewRj6dH/HuhPjON5vigRkd5+9rRI6SlI3+qlr
6qrL6IQXt/Aa3ZtNyz+zmU5G9zdwXNHGL53fjP
Gw2pxWTgq3X8WWv/305xYXpTVtF66KLbtHMAzp
yad13LVE9/sfXOGyxeBBK2eFY3Hh3g3rYqnLPn
MIVuMhCBZnyXfPpInbKHWqzgZyU+UluQUySKxg
mPGkMWxymO2gj3SmQvv00n4ZZwa7/G049Mmkb5
fa1WbX86PjHwZY/gNvl33iA+587H+2OVUiwyn7
z98jHNVYI6cDtsz8w/3yl4vlcnMV/NNhy6i/jE
y+lHEcos8wRa+L5P5G6ICpcdophp3fmbXutNsf
H2zgBlZTxKspTtpdZU5ahZaYyHNQnR/Abss8ps
fNyONOH4fxJUR7mGDyObodWyLM/6LVbrWUryVf
3tNtYEf5qgtt0No7SJhyrmBqPxvPctqeaTw1qr
azZWaEMQNztdmno+pBsnM7y+/WIFWhSQ4ipz//
BJzOJbtC0zsdqe1/8Q7O5EFJhmZJ9BEI3TyOdq
4jlqLITY+ZZHKaAmbtyz9Cr4ZK2Hi7sDGHpZTa
KdBX8ZO/MH7w9VDGTWXnQ1wuBl5HUHkHyYAGA/
H0WH0fK4nc7BNsnSU4lVNKde9lwLGxvSzGzrlR
2I4TjnPoesIpOTosomCfQ+wdxU9Aijt6GkCCTN
tL72STP1k3P/fHCl0yLPI71WZIt57Rw/w5fFz1
9LPrckJgbv4qVzsLWl83jbSiioln3Fm9ksrWyV
bcqkfkxtIjW+bRkpyAziKutnktfdNJRN7GWREI
keQI/6Av8fbjjnDHUVfczp3FIBeOAh/qmkvyun
q9B2SzXxIx9mvB7mFv+f0/hl+ROCq3YROfd5Lv
sG8Pw1Ie+g6tsuuC+3CV+0mTvygtMbCNfLqbBR
xfFmKgXQfrrrzN4+tA3Yb2HKdrO+KH+rLEBQ1x
Hsqv7firsr4M+jOxDC6H/V6H6lBGi9THTfiuK7
3+OIhjyXCxLX138H7dSutVcsSZ261st4YeM2jL
S0Fp4VgX/ymPI+ln5Cy93wLvez5kl+ucjv3dRA
hAYpUDdX5YJ5hUaPc9b9Fi+IiXyle+FIfNErVG
qDcmjsbpz4g1xQxxmrU4agGx6x2Xl+eK6wrcdK
t89IBPlXnkiXLehI9sMjYYi8kEYCIghwwC5AYj
0CSOiAHzJjI+KHcYHZDp4LLH8ylJrkAq3ETAQh
TCiTsZM44gIS5yMBIfCnCX8BK6CqsGdH0dlYHJ
cjsMnbTMQ4Jz3CUjyUmTkoStQoh8EwMyhFzLAl
RI3BVc4APjDsvlAokggKlA6Zy4q6SHTOPeBMj0
7lJIdBbU4xx3VXOBmCFAEQRIbNCByAA3sINMHk
rBeJPB3FWZbhKIeAdxVtwiKR0U7NMjtgGyEoxz
bTbQeew0hrJUFQOBkLgLAZqxM7HrlemuiE0Eik
9OCiROHfAMSgAjkK5gmlWpKBWesQCXSQniDq0M
6gz5gK6Iw3YkAnBhKyiNyDwZYQXRG5hYEOJkCF
VeTscVwsMQJmPxusXjzaINfvyxBZB3ESgIU7CE
fV0hwuIQj4XlaWKlgFKNI8340muafAXThwsVI5
WoBtVgpFqjqTOo3khjjGus0YxrExhvMtQUDeim
ihk15l1NMx3djGWRmZqe11m+wJiWZrV5WBosUG
u00Nr9zzZYZFSLbb0lts5S67DMmiy3tVa0tTkg
ZpWDEtY4JFplRZXCSUzssqS2VDHcR46oNB5ijh
7lNR57Qu/bPhJVSu1+LyId0dUwDCm0aNJwCWFE
mJLYmBxMSm08rnmMG3dinm/zNTqPQdCL4gr9IV
e0OitQvPgqAXCXWbHkVdVRt1r1cY1aLRA6RwUX
yQ8ht3Y6QvjMkLwff71KbLropIX1bIDaWReldZ
WcTlp9Y8AJISP734sCgOYw/s/OkIHXb/bZlXR3
dOTdu3pyt3Zz/l/cuqpltsQaqmPlTDDVYBkUzU
v4nqARjS0TuPUSIN/fUuWrN04Ldvm/ZxWdcdsd
9zxNPZHYfdExcSujiCeBRJJIJoUSSimjnAoqqa
KaOsbQ7FLDaZQTFGw4cOHBR4AQERKkyJCjQIkD
ahzRoMXN3R2euwP36ohsvx4MzsL+oxM4O+tHCE
DBwCEgoUHfG7uFT+IYRTwJJJJEMikfpu2LPlM4
pXkRKPaSiJeCMsqpoJIqqr0mgzqv3xmzd8YGzz
X7t1DrjTk7iGz18IEt9EfUgS17zr8rhw4ZMow0
aAADlgpw4KmEMLTWDclpIsAACgYOAQlN9KjKpf
s9ZvBlfP0yWkj1eUyF6SwgRoceA04444IRVzzk
1T3Fb+yILdo2dsB27e4CkHr5n15e+MUrvM4xhy
IOAwQ6DCWJBIxQoDAkBnQHJETbva666JZhhNSf
P6ENjsYZjNs9In96+iUdxeNMPoM7+ngbNY2La5
lYdnkcobg0Mac36HH7UlPj6ZYUAUsaoCzgSh4x
Jk5w5jaDYJYOVaTMyECcsqVAp0c7Lzx8GbM7u3
Hi3sqrAuzn5Mz7efgu5i+QI5xJBJWp4Aw0dz9R
4E8FSMc6NzjpLA4pVjLn4sHG8Z214NRVWtEAOW
IzAboSgsL0Z53ZAAUgneEADWKKtZ2Tvhx2jR0B
X79sh9fXjW+VzoQduH9iHZSfJJGJJj5j6JzlVQ
yrAIqKasqcy7TlK2NgYYb2hdwXYm/8I0twhmPN
wpjSrw+sZB8jz7e78ObypILaacPLf1MMZ4AnW3
W5CouPHb4FY+kMoNH6Rvo8aGtQ+Rq+h9z3oaZC
6qfjjHSqYLpiQMBFCmxI6NBgSPIhiouH74YTTd
BMkE1UfapVad03VHrzMukY80AyExNTNGHZgjMO
cKyR2CFmkPblHCG1Iz2v3Ea88kbQgib+8Vhpd6
YmI8AyF1qBOb1laDmYajZMsVUrOpgBggPKq6Gd
iK6amE0hrF5JC/AirCIAxs7n8yWwJukmvITk+3
5gK71RbRZkAtvFC1yZD/2bkfPL9p6nLVFag6XU
EF7bXJuVpxoQro+TIBElEzjt0HFoEiJQl1AOAN
ZHFYBPBYAp5k4WVKjmuOvJUXqlEWLKPO0/QoiZ
ZmkC4eUPu7Gcuza7Kg4W7WZsu2aDXSmYyXDasW
gg0b48NDhoUbkqUVjNIcrJUeOB/QoO0HMcSOYY
kDbKPBkBWVAex+wtREaw+T1XRBlVHKKOYzTRRh
d9DHGKc1xijGvcRNWMeCuOeVyNAIAHIUIAHQCA
z0Ft6hPO5tc1l2D4kU6Ou6AwAkYet7vr/AtxX/
xMeVlZQuAy0rG7AOQ6pA4Cy4WZ/XNMvXRuOMcf
yAQU2ivIEAFgNPwvBXtIfuVRg+iaz4fn6dHBlJ
aDiFYGZEIW5OTcPL+cXMzTAXJt6+NbJo4p+lqw
KNhLUz7wvML1yR2h1c9pkBSGnC2kjpdTfoYMNd
XfpS95fvW/yl2S8oOWW/TSFV+dKmvx9KGroGAr
TrE+gVNQ4N9xDdJaglQTlg6ZlyqkrYQ/Q0ChVh
SnGPEdhICgyMY2Vsvg2jjkTKCquJSNwGLpvwpO
NRQKkA8rn6bIansByCNlKl4ZyliVyNaaKCX8XM
tqJLrnqjyROoxCDLVGqBQiAZEAiGpEHETTotvI
qAESMAFGXjeCtXSIoBFKEAVhTEBHdiIVUEdB0f
Kuz5pCkd0lK1A+Pgfqy4tEltxbxcIja4tMBY3c
JJEWFW004S/3KNMQoPWHOEQojyiq8PB6GmgBBQ
8l3U6EBE+Wqo5sBojrcCrEhSPsD+uSPoF9Dk/D
TeT4CfQtcocCb5wAPXDOttaj7qF/o+/X//9D+v
9rqOA8L2r79wiKLcazzE3kMn69OOl98P8P/aAs
kFDEK54L4NeXjxsYoSdjyWaIngFVv9VACikA9d
8aPW9ntt/C9u6VXuY9DRLYDPR1Z75aHtSr/H2G
5RAwkv8+zXrBmSkL7AcIe4XCrCgfc7zzTu8OTa
r6ztu/l6bMyFuKkTdLXGAmdcYv2z9SOsTF3bDe
/QQd8FjcjjvKtWglV9e+3q7fbErk+j/K1ZsNwG
9VjL4kPHaSWgSmF/4CHD1Fvv1c/ZHWY+5pv9hj
HysbLXo5Yc7eE0KRvFpSY4/NzdcnHdmljJpULK
Phvhlfwn1GyPjb130W4Z69M8F3rvLdz13WJOU5
fah+/nvfLkk+4Cd/lf9yb2Dvj5Nn/5V9ZfP9KD
pMF/8Efac1sp8XBy/+veflH2CprwzGpd8lPkP6
9qts0rnuVwfz8u/hn7Z7F/zq72CfdwKzHXvo4s
+y3mkm6Ouj+Pgf+w93l6KaiD3/z+7d1UtRbnhe
/OErnUEjlcQvL+GLGvk3x9TLP7LvpqWoMKz8oQ
FP7f5AfU0YXv/Jmwrq2u+OwNs/pX5n492IA0ff
/9JAgRNRRDA+uV3wQ2sfitefv9qJ721F7nHoq+
WOrXaiokj82Eqf3XwzGh2pX3nPWlUsGwbq62ah
MyFKv7/yolomkKV/5z9tQliUFVH+iHrGlPHIM2
78+buHzZ3ifBn77N1//lB86fT8TqhKd/9A7f53
UUHMuu/52RbRjmJj3n/vnzYzrUgX+4rgu2oHiw
Txvvypv6i+Xo7E0oA/rd2ai+RxqvbpV2aTovzn
kH8bAf9m6Voki6vNT78R7lXnN0NuKzw8Tj4Tqe
NFJ+h/xzt7kSAed8b8YfbZfCSNS73Q/8yS+PwT
8Clf4YMH5r/vn+xv5W2v/mW7f+a7H4Bn/ibN+R
lPdsD90vdX/+G8W2vO33kZuZ4JrPbwjzcS9WV7
lEft6uyW/7Vd7r7naXaYvuzd35n4X3TpRJHv/8
7Mf3o+WKevbNW/6wz+U+on3/+vMf984T/eXt7+
6E8n3fXTw1I0+tN3Np78W7r005+fUt85cAN+9R
h9ZdbPd9/lmsRfPRL7/2/fvHVY/ebt0/9z6of0
89+eyvz78ak8Qxg8DTN/5uKv7R7dNfjorR9/8t
Jx+SY9A+Rm8uAvaX8jvzt4B17/Fj5DvSFij//l
8ZtvggWCUewfyS+INYd+3vF/JyYDRHjwuvdShM
Gn5mf8n7QPHult7T3+r/2v/YHA1f7nXxf2n9B3
xz9h342TjLDzU8NL/vyHwtwXWxfwa7+xclJ/9+
f5ew8uLI7dflmcPDju7L6rd5vO+q4lcVsv8hPH
0p/Ya+n5eHLXkXr46vUhsk9dviB7TMj2z5w5J9
mJ5w/8LFS6fTxjZ89Jto/+tPid/y7qv8Xd/8TJ
f3QSSLeePHXluMOWuuQfLm9iOdzvX/0fT945o7
isXnr6n79e8j1cktg/PHWtt3wOF088XTg57XxX
Wvi7R8vfN+UbB//srvzLgL/1wPPjbx82PlQ/vi
glf4CN4t9Scdf8uy3s/v2R7t/GyVuHy1Wga3X5
veFT5EM06/4HwrvBBWW4/6/e1aVXNfhbAXvo07
3Xph2Z3bTz1FMd8XMExHq5agn//shftdlc/0dK
JZ78o3Mfe4UOn/qr/OyL4sZBFs8HdSPwp/3y+O
+eAjfvs+DG/XZj08yPhvmf/msPfnXu00MO13p6
OTuGX5L+3t0+HEDeKR4ALLFODn9gNsCwWrjyqd
pWC9o6QMrjSAhOYP9/5v7ybCmAHZWN6wF4Pw4i
yyB73ddAwRNVoua3Tg/IDRfpygl4cOobRT8h+B
uoiK/DL9CcpEBRzYtWbfLnBfQcwvIuu/+qbwgz
cyXstPb9K0tweRVZodMAEqnyudWMPwLg6mYBh6
UDt9BAm3XoAbqMBIcrRBmEr83BHrcwj2S/vRBf
WEQ1aYLOLQMyUQIoEZcJgq7Fhi7/adsda73C28
roOPjuHQcAQPz6jg9bfLSlTZ33oIoN3nFIIn7x
alht/DUjWeEQbF6CNKEgQp9k1JEq1Vv1TkOhGE
pH9euVNCtJjCRIimRIsTSQltd/brNO/ubNq7cI
FPwVZQWATcNbsK35W9OPAGhDaUdWlCiJO1Mk9f
/BKwDIAgCgIB0Exvr/HzIR43r15lcdAAD/l6EQ
vQYAgD/c/8GffGCiv/zg95DzWQ5/F4rgt4DHKM
CPQQBYAZDvNQAAfMpyHT4U9cYDL4mNPnXYO055
o9eAJ85rc9IH/zrpgOLDGP9Xvtfhi6P+ADEwsX
GJiElIqThQc6Sh48aDJxMv3vz4CxAo2CVnXNbj
RuqEiRFrlASp0qTLkCtfgUJFStSoU2+Mccabos
FUjWa4EAy4qMszR3zsndfagwVD4Rs2z5JuV9kj
DQCd/hRIvW8GHc8qf2B50z4hEVk4CAwNjkTHIs
TDJ6AkI6fAoeVMz8DIyScuLHyY+QribqxI4ayi
RBgpWpwUiZIkyzGaTZZ4xSqUKlOl3GeVJptgok
mmqTWdq+qwIAcSkAvuuuem2+64BQKAB4EQoeN0
e+y42DVlV0wAZAQXIAzKp2at8QgGIn5pBTCPgS
NEAQBtU3UJYh8Gt8pNIT5+T24ZSIz/HiwLSSZT
kFsutPF31OVD/zB0vdwKYYzfbq3YaMGZaPPgNs
sKclZNVla0vx/h9uk9JZ1F/aqxRQVTADkdQiwf
AeU4N+oUNYcKRYUYbb4ts2Q6gkwNIECSzaisS1
g1BGgFygCJZpQOsIXbC2EFZQMwRgckwYIIyWIK
GdHZXggjKHf7a20QfaVHIDOcRYiSJRPEa3rsrU
jkbkqCFQciSVqFcM3FOEg9pxqhvvc5hWpsrDg2
YwhxjFZ/CzFMIUxqnGyE4LlNVhxIaphpE5j0pS
WIIWNH4WGqdayDC2Hs5JsUoRgtlwV+vE9T0aw0
VCG0XYxD0t+jyKrZzBueyxrVKLZSq0BozF9jpJ
hK3NQTkHMMd4oiqpJLIkFyhcCEX0pklVOjVH8/
9CHEIQ0QNmfgG7Rp4gZCtFrFK1J3awvje8LD7B
3CqZZ063q1mHBRYdysty5yShfXwngpcwxbD4p1
EsIFhTTAa98TBE4Z1k7gCTnV2mHOl8t0H/YTY1
fSC86mHH7/Rj+HOHCQjUYYVsmogZwhQejX6W35
M7DuQ4LTjKccx0qgSebEshHaYu8hDLafYhyP43
1mBjziv7pnEH4/jwlc/67ZrJ3xbltmHjaX2INd
4krj4UY9n48lE9rD2GFVq8e/6rvn34ZCKkoIw2
6UtIKbjUhfQlvWTuDluVWpRzDvOXZj80SuIcmG
CWrSLzGGGD1tsYWiOMEngNAXG65NWrE5SiA+It
3BSWrJp15wZM9qKq02p5Vq5AbljgQDhW7zK5Uu
bRRQDX4zsos4tCFqyBYWDkzOo0YLN6XiDq8kAV
1pBlfSWz5R7DHa8p4R71/cBLEhk0wV4sVDqDnF
4nFjdJWECDcq7JVkA+X5CtsnUXG6LJKxpq0+7V
GsppK0qXPU3YWo35ALRT93Phg6UAdF4Cv0zK82
pX1Blakau1NTD2qIhbUqb3w/u4QhoHSGXLJSLS
I31UEa2IolLc+VJCksKcaxEINi0MxTogwqUrqz
Hdi6TSpDQi+H60+nXi7G4zA/sCjQlPcs3eTC+V
EQPZuFeDLNr8Q2etuw62SiqSOdgJXB3T4iWRJr
W3MZSIxzIrFkYk9xlSKAJXC8hMGEYA4aismUxi
lIE4Baizrxpy2w8QxOFomKrtcTJF+rsoq/p9JZ
/RuFsliVah/dWwaE+kjewT7X/cfsrcZ3u5nuuq
/74mo0Zyw7thFiA6J61YBVT7ubWm3lpf5P1yn7
GkkL7WrtDolruSU7iSgUwqtJcipMclNyBY67yZ
Qg7lanfsZv3KdPcFzAzOcKPUBfsqPGfTc7YAk/
S4deLPVPwSWpRs5S6gaFeggVLDx6/YOQ9HS2vY
z+WQZb1V/ZgJ+c95S8mrZq0lVrRKZP4Y2Z5eMM
Gy/ENFi4ey4imaUZon6cZZO5+vOkBLgZtV4tDB
xAMqqT/qRKcUlAHY+TlOLJ+8ritpXTecQp21BE
qmWP/2TAGSaT20el9icVsOCb1CdDnjqpfRqyL8
TGAhMkfNp0HqLyjXw7+4W0P/yKjQzWmBJ/13Gt
1+8/4k9qRqnafpNd+OX3UWAjBRTm+lwa1bDgu+
oEkAmkbtWVH4MQa6IlX0lxIE0uF4t9uIhgLCao
pgiDhy4XPmuak4/ZqJ7R0YGv05XymhmpM+xHku
oaDJdRpqfEH+OP3UUvouJ8dcUPM1CE2SjMwHPf
Sr8pjVPFTRkFyvJ5yIRRw+274DLKJDUMEUhUg8
VpqTpGTgsftYTbrGxzitV88wETZpxRJj1U4q4a
KG1uqU3Q/gO5GIZINImknPiRvJ6mJGMhElTNoK
WTrufpkA6RhWn8L+JkOo2xuK/FkMeGIr2hfuKw
AQ/TL60zNEDQ4iN9HFXGL2U8JAZAt5Ixs4SjNt
qaYLA3LmvGocyyJo6Cgku0qRRrgoDZvwSfNtPs
wc4iUfHkaczbpmwZep0aQU1L9WcD0+cDMns8oY
A9a5ptUs6CGcRS3Ng+WSbKBI/s2SEeedXK+fAI
mExY51Sb6VMQdAIwR/DtvkygzqvBlJjSilanSX
cPa+TPo3b78PYLiI0Mx9/IRxxdAJkqq8H1B7g2
4Iyz1G2M5qFUzzGo8co0sKtZmJpIYJvcpmMJab
fXQ6PRSAPULSJHcnzUPExWyWSLuWrv+4utTB8N
Q1DJjDZO6TIGmBG/BAxgp0yRi/m8zPfJmXU6dC
4zH/sLurA7yc3K8iQOAgIDTjbtNmJsWrN4oPX5
tKRpkL7vUOmr3egtssPFQj1ziMZ3sxSTva2/Q1
gnevLxCA7Lafggi0KhwpdZaOI0GybhKmMyw3bE
dflxQ8AWk0wUnnuPbTYNPyeN6yMJC0ZheBcVkt
lDDbVObqRe7NiFg1btnCJQbMo83W0j8WQCZMbx
7PO3+wbEbpQWFBZ8WwmjQDGykpVYYmnZkZEl8h
/BOX/vjVZPkhwEUn6+8/ajyimMZmcYqe7FNozC
zMcioMFQGiXNV9PzJmbGVflORYBVyrKLOi1Cmk
u+4qd7vJ5d9wbCcyrv50OBhN41iMzSHdxo4hMM
FzSVZixbOP1RsUsWonUsDv/UtdQgMd7xQuVntg
SzzYsla/p5nx5Ssj7vfhRe3eMloZo6oG0jiDG9
qmSNNMuk974DC6Sg426mashf/0yAn0rHgu8rFn
b45lZLIRytSnC4VsJg4feEthpK+UNUX/9RqB7U
DEkLIyz0be3xTEPRwYwwwNSeIBrk1lp2L/9zdk
GNpiY5WY5Xruhda2VBWPizccskK2QGOI9nYY3R
0hCXXquwvTYxnPdqvNUOteDw7KXbZd+fg9xfRQ
vGcjseSuVZGKp47bN4QD5uoViDKKTkokrBOlaw
6EMvzt5SzSvGCB5VmBN3ABMzNyTzrTNO7jRPJ6
TtEOwfykVXKNiDtkXbO9iDPlS4NuP7CRy1Zjds
2UP64VEhUXq1kdO2U8DQzB+dMXosGmvh9zC/rw
D/XOEuY28LDFLxFvYVegYhGNAf/Axzw/XbEae3
l/JYMz0Qa8xgV8VFtLXLX9QauuNXZoBMcuJf/V
oioUrRGDukRiMYu8lm7Br0o6Z1FcXh5R9sLvYv
whBqipFRT8iQ7oaCN86ngHUwDTe0d/ZlL4y6FK
aURBLvCjsFLdX65TR6wly1Fs9vxu/SSAff8/XS
qCZ/+W16LF4YI61YGi44Un+TuOHW96DEJzjm9Q
hT62SFdopUSd3mMQa9M4gA+VUv+KPj+7dSwsnN
idwMrWG7HCT5WKZeJoziDM+g45l101oAS895g2
vhPfQ52DOFaHZpLsst4OdWo7T3zsNYfAT2WCNr
VYDcptYrEZYWvAa5nO32puVY5pZtgv6Zbx9iXK
H/+uyXS01h7benP38g6LDmy1Nf33/SdOYLnc5r
QVgISznJ8yWWOARvx4xUsLbOXvneKi9i+CG2vm
Da5kFC0tXU1aGIT67XzBLUFNn7sxQsoaRIRIYS
5dMEw14XIHkOdrqs3MrDTHAGXtAbugZVY8ka1+
hZG5Na+QZ/ujZ6i0oicYWwArxlM2+izmbeYr03
bekoP2pj3bzFMr4L9tlkOR/wuqsl98/3HyxZqx
DQl6pni1mWmOCF16rpEK4v9r+zSnyBEyMLjqGn
C/92FabUsIelVG4dPwSRezpbiRUt4zw90k2xZA
Im3UJmq4Sa3TLkMbyjatc/s2tpoQzg5W//PRCJ
RprltH8REmP24l/TX/HfzCm/PPj3jUw5lYB+ha
i6zpscbpb0erIjitAky2T52GlWjvYHqmr6lw2m
Xhvh+uoP5Qw1GRdR2RUO7b8/nJdX8YFN8l8M78
XuLbu7RyJ+eRDb+YOOq6rwQWTCZLZPvv4ZwxAM
9BALXusymarfuKGu3RAmumPg3ZH9QoGzrMv0pB
K1uUZTjn3eg7hca5Ff7PoBey8CmuGMkEEtmVcW
3FI2Y6qxKMJB5ZdwM3hlDTtVgpmbWVMNYS1GFn
0MPYYdayo6c+7V9qXfAI+huKqrZp2KgoAB3T6c
SxK51MvthvYFRS72QvNh4XDH0qEyYvbOzt4dZu
JW3V0jJttKF/L/1Pm1I7+nf7SveM3xcsNoXTu+
O+Lv1AVvAhWM322k34Vbzg6WL+Yi6i9+7j/ixn
2RI3gGOpzY/lwmnHK796DrWuDfnM1aIqx7X50G
fUUVNzl99P3V3490Qf7knryxbPdC9RNrMpRuQk
ZqVe1cs6pTMg0jDP7EjeUrHm2eO7pIqfUqd/NV
pqmgh+mqe6L1Qu4hEe+Q5HyQ4NavJznk6ou08M
N/NbE5wrBMvUMHvbKtieXIBfCU32vj3rRcHbxG
gt6lWrNbe4416vUt1D99DRsfYTbxGU7D6fwGkO
jdHFA2oCmH7iO3AezQI4qwhXIXqtvkb2NfuSba
JYNP6h+NuameFy01f+P8AEwj1axJJH+4sP8mj+
HmhURuY+4pzBhOXUfDg2bjTObBPuPMgCnizCiN
YWxHbor+rLt6ew1cAxUKN0d4y9gspszMykouvP
qgrgm6aPw5kOjlLj03kfL25insO7lw9aurV9oT
YgGUd/HdX1wwPC/tZ4ON5RuFLQPOx3zIK1xz/j
WPj6t/59FnH31xf6BI+i29D3ykCPrWul9+n3p9
i/fqs1PtmH4Y/jCu7jtj4wIPA3PGLT5n/PX0D4
8dGov2Lw140eHAPu2jughQ48pLlsMVkt9vmRk5
ipADKiyMtT2qL+gWzyY8Genc3wMkenc1UcJde5
FOSremet/dx9hkWfoX7OFG9TtsMWwnO29EHTOx
9sA1ENrc6WxZ7cLxGP0jc4rpAauWWZsXscfmu4
guZq/XLobU135vo2n3wLq7kV6omxX/phta29Xz
l87UzX9m7w2809SUh0QQNNl//Oil3Wcb458pfv
j8BzQGjIeJjsPE37wXDOdF3/6ngcFRsNb+d++8
08EZkVYGW8ne0J4XqluVC80f635Ip3/UmBb7MJ
9W13o/XTPbuKaMUNc29yFD4jIh8IgrQ41wrl8W
rngEBFxODpGPMYuzySHuvWHrZCSnh7qZcyYwWW
Ngk56cri84ynMMG8Bp9SRYL4H1Z5/QUSDNi1tt
wjUHrnliXOM7jz3rYNv61BVqat/0RO9AYs2Cjo
cx0+S0NfNST9klc61Ttf0d/SWQ5t317HlIaQi/
k4fn/ZyOVjiVz8kR0Nw6oaF7T/vD86q58Kmi4d
Bq8NWg/7e8LJE3oTUac00fPn3lGbPsd6JTzplz
HIqFt3RPQAIpaEaUdVr6eluZ6Bw0A9NWYw+jCl
3fxi9zHPBnEkU5flr6nD7SZtfHkoZJAekaEyTs
hqST2Up00H3h5vkzTwahTyUKc4I08rw+wppJFh
83AD1hj8YHrX0/DFSTcluJ8ObsN+5yH02PMkwi
yn5tl//26OFjRLvv3I8ybRjeu+mj0hpGmsopg4
pp+MkHfSd9o8B+//3rLZeDpm3eZrhMNVyX3F/w
9OqB2YSH98xBQ750maE0pXpbKw9e9UgVUiST6Y
f3f1rNHbpB8cxJz/LwpRZOTMbeqkcAs7fqWfSW
g5/g6z9Z+35UX/WPN1USv1eCe6Vt65ThNsbfbW
cQ65qAYid/+b8ubBVw07MPBFadGN0Go6Sk8Ru+
tKdtduNHzU6WRfYUzvjhNiMZG7PYZlL/OXt75+
VAL9qgLPjunu0fMUxGEOEKwdJc+50l+V8sS2Yp
dzc6mbcCZZLklCSFvdcWLW83wLhJ+FqUk+bs79
VWA8YgPXG6di0QH9myJPC/hUUsTfHcIRW84/jN
BPb8xUKZ+pMvR5Qi1wirQt/TaaITbu5NnbP90M
YIvSeq/1kzZ331E8vVb6z06a12KStRx0h/f192
9j5c92hzc9XK9637Anfzt2vZYjZtuZ13WMQ78u
f35XD/eS1lOOTItyRFsPPzoq4sGh3e3gamb+ez
Nd36R+i3uttLT1wL+kvIdZ8yVa70lN2xqXpjAh
QFx/aFK97+Jm/ElImf0qVosHbjddvWJF8xpgBB
KSIg68x9FJ6pKvvmxeXPv98l1RJ3gFtJvgX9IZ
IeXfEr0xGi7/puBzlEOBq1inF2xDG99CAoiLnY
gYJ48ED2xAXqcbZFFIvAGmZ6vROfrZatjZXOfr
wfutwh41zQ1J7Wu+KiJMEKFKWK+8qnJ+g3o0jm
/LwSOcdA8vmR2sfsFziw2bGyqTHs8Kgfut5HoO
m3KujR5MKbjMxqN1wUc7JcPriQu+gZFMTd7ABB
LAj9TNskB9EYTZsaE96o8G4X7PV+0TZmdNmpzw
yW5Yw9g7aTNpGi809t3b4KmY0UHY31jvLk0eWK
uIsVCMcvs9svuyfMERKXA+3MzHFO12y1bGvk5m
Ja4rx1GoQuOhDOv42HM6Q3xL8Rr1WmS5iM7sO/
0GWzyXqbvtBZs7vWaf7VTbO7+e79VAdv8e5wps
sZ7Prqg07OqwOym82CaYG3Vi9/BVC9TXnPZjQr
v687r3Je6I1qY1aXs29qL45UKjfOA69Sruhqmr
eZ6sKyE3vx/gfGQdZI4ZcjEtNuizVW2HE/knVS
eJnkKjpkz8iGpNLvp1ZbKLM5i+NZM7LsCxBxfj
oksWfbO7C0ypQN8bPwxcfnbxcosl85mQHrPfpU
n5TunM4ByLuvKZnHbK3382SusY26h2V8iEnow5
OPkW0rcEbPZ3ff/fpNZv7t2XPO+RSrtsC2/RvI
1ovYdf/7y30n/qMtmW9Piv8YjHgLRFRX0qNJch
+j3RrTkL+v5e19FFtMYcjQ9Wn0wu1R7wUOH+2h
YrfwkxN9w9KW185HmBAkL3LU1RRyY9omOYnZat
nRyKeVK5qzplZaU5gBWJNutpS8XGnMRXaDoclc
orT1AcjcjtUrw4ypndwbgompD0/Hry+IPZv27U
PltjkMXOXCHD2hF5qvo0RXNv989+dOVEYXT5oB
4ZO+yafVYNRJ45e9xacdJg/PUyTdzKAf//k267
9XihUIp86zffn28uejd8l0xBPA6r7PZbbZcKPR
QY+409somWaHHOSyf22gu/1oQ0QUx5ku718gaD
7lGMtLEK+xOwwV5z1+gXyCRRLN8pe+emj0DBOF
NdXKhbajDspR1J/kcz7L7/mZUHniv3dcWH6iOG
501yjHt/Tp5IaFh5d5V5RO2pD9jG4wcMEdzKCS
6OhFPU4ijQiGML6GOsDftj+kmKfuSbRHiGmGUQ
fdmSa029LcPa81JBtOJYXLb5KLXKtu6RK+4XU/
KIFHyWbtViX1ZSYfSAB2ORdCliGR012CXlJH6D
3+AtgSIYhNoq7e0UlLaEJIXePsaJFfZlIVlkcu
njJLZdpCaOc+cybBz5B8Nq9cxwL14APnlKweLs
9v8ssCW/HcJ3vAXVJiYUzgp2Y3z9cG8xy7QiuN
7/C55eqIcYTeS+7QB+NYdfOflX3jGL6cXDm/FY
D5wpGWmz6l0lQDDNsg/YSMv515mg0+9URVU9yl
0lxxhfCZnTg5UrE7Rumrb7jYqhzfYIhJNx1lte
781/zH8tZWMmPXrt3/Av9w9d5/5e/a3lqz/VTf
XwnknMn7W6fsB1hvU9/VZLn554s3P89uuX+w+F
VvNB52/p7I7uz/M//49ctHEjoiNWBq0ytcQImj
TlvySiGAXzKvCuoY/738V3fnBEkdaN0fWpPhFN
Y5VXzSolWmbQ/aZAzsxg5qeiwmBKdG8RMNcr4q
968Lf/6lUMfh9/PUTV3r6VGaTLZWmHNW263nuK
lXNWeSk2WrD+YXr8m2dLZP3nJzv1zsRKxO+ELz
SETS3xlKC3K/qD+2W1zc9UNw2eFCdryr+qPaUe
c85eyGwocEp60kMpMgEzUlHaTlmj/br2V/IMW9
+b3dgsj0as/3y1NivqgHmNYsYq06AIr7/eI6VX
8goMrFN/HemFaVK9oS2R/bwilU9t2h3Q+xWSXO
DgrTQAszsCL3ZWUn1dR0NFNd1u0uuykFXZO2T3
nlKXMGnP70Am9urWlz+r8PzaD20Odvnjx4M1VS
UPR4k4fqYEBrkSVGUKvowlFhlriFTzzn7Cw6XW
eYABhA579rEXLiI3PqLh1ObbEEEcQu7yPCfd6X
xh3nLN83FtqYKWOM7hE/Z6YAez3Q75cAd/NOLV
H3ShlX9LrDtxwcf98ogwsQQRSnD4JhaZco+PTP
SjuwlJg47vFWVhiAJI21rqNDL7gOC4s7HncZZ1
tmG9IHH3r4d2Q182FGcKUkJN8D1jPj6i1kPbrY
vDtUpUSe93S7UyEXbX/7jxc5yvlT1mg6f3rTh6
khhm34eJp2LFtuBUzMESMKOn11R1Hd+plhpeEN
MjVqN9V8C2rlES3KA8eB4Vtb/+EaN+w0TdGEa2
rGGp/cbJqm1zSADc5gQ6uaBYHVJxkvjl5dan0s
a9xfp8pi42jbvEm6EHAAjkxbnQUdcrmdxQNfe6
ai2rFUN6VSvAkr0cGa+3r3QNHtOntjl1tKE467
zY67goinfM1PBwbaJ+y2uh0t2ux5oIGZmqPHvH
fWwpsAhsbaf1HGPE2RrvqUIDma+RNq18/6ToSY
1IKzGnUD1GqbGg2aBgBoi/6PRFH6PRwtTWq/cv
3wx8AgjfDn6PqIJi0aWM894up6y1QTI1dD3qIP
ybNusZuSKwLdP+N2wDqa+OFMc9MvfoJRkorAgF
x6/Y77+kyO7CCoe+gykJdaom538t2ht6tQgRj6
JNHjmZXThlEQGMNDpKM9iSG5Ug4ue4wn/HR9jW
NQwY77h8PdvpXFjvubzUjiOC5W6zXTP2hVj83A
/vuzVcteCOQPbPC+6DaBY03vPEzff5PhaPDIgw
8Nmg640oYk4B+Doz5XH/hUPVd6oyNyjwScn8PP
sE/c+fnV6bVfCx07brmGhikIjZ4/OSaGqCulzz
wjXJQtzR+CtSLW0RfkBt9GpStJuyj4Zgl8vwK+
Xyl4CDy4RVxzDAivjCYsN4cU9KOOdkE7+IbRdG
zFevGpR+6uehC5sc6oH74REcys+t7r1kgvXvK+
/CeJ8Co5fJVUcLX8mDTG5cWEwgqPWwHcY2Ily6
EbPAY36y0bFO5k0GlNzZesxxnFEaXwQQX8kBR6
APgP5X8/4RnqEunPUMt56N1u23bszPeShpN/7k
TVDofa79CBH7hRnQSH2u/Q/gb/Fa5d/p0UL4Y+
I2mfyPz2gXFWfhnMxCZ3KDLdPQycYfvOuXdX7s
JD5yRfCvyMdOcd3xvzaG+BtrcARyyO3c++nAvb
0TTFqY49DqqFs9ay9XsN8MD+ZBt+qlW6ViXALa
6XBvFiyNCTafnPy7618iNr0gEzSTxqnvfu+Ol4
YNgS/zg75Xxn/ohzDJonUifeSbKJmZiGpfNO3N
4nwgxRdn1t4Lr1ok3nVmrWy7c8RNl79a+7jg1e
e8r1Nn0j/nF28oU47nrSHXQ2NlPM7dDqRBjtkQ
52Hc+ff2ybQquDLxlplnTakYD9MMbcRxM26PW2
9W4NFelKPTgKURvsG1x7CKMAnuy4Lao0e35PTG
l+9+ly16cbv0lFocTSyoU9yaW1jdsqhE973RjI
n123ngb62HpwYPQDrt6jjgMAKWLcsgPUigze0C
/11+en/3zm9PRfpOWyBc85uguTk69dHHpuPjj2
Xnp+6pBaOD2PbbnhfZZy7aKQc+vB9UZLsrPwot
cp6X8bG4cERw41Pup1sTD+rGeMf88HBnEOCQx0
ukFrmohz9Ef/NQIBT4M+IcmhXxqG+Nf+1yR9pB
8rML5sxsOfm4B6847TtqpfrbLBp+/ZszvvjB8e
v2z58M6evIq0t1GcNJgJ9j3Y8Iw0E01Mdz+7cX
7ShpdLP/qyX5cm+sTuijG9WH4eXDUaNARu/Hfp
U8maN/EnqmfaKwPVVR46sl5gJfb6QJKSM0cGyR
p3j7E6bT1fArJ3i2+LdGPD8Tsx44GfzVouyhgM
ouxpU9QzbQlyvT4N3b1gWTwrzBoMwsxFlcs1j5
IUBn0f/N6aJmvcaspYLKZUwjDRmvaOhWQ0oC/h
PxnVxqaD0f48hi+TFwOewa9HJXraBB10fntoOv
GX61eq6F2mCEhm9k/43ynFSvIT6u8SB3EdBG2D
ie8dwqnhnYQJ7/Sf2D8DqJXB78mWsypmrNT2Qn
Rpx1kM3TGdj1Q2XkJ2RysXLqpv7Tq0dRr4WJlP
PBEzvr4bE2WfOfV3wdtOtnx7cCsj4J4vTUU/NJ
f+3dn/znsnfTR6VKYeAH552nyF2VcPP3D4pZJr
Rx448iJIO1V6vxS4NglHXvOI4ajXz5ZKF/7GT6
N4JGo9NHD9ybL7ZU7P101s9t6A4try7mjv3frr
+yXgDvSY6W/MrVr94Mz/glbkwen//eX/8Uiflw
XIS2PXlEsHr+rQwrg/digpiEJII7LNj1z9zx/P
ZnVIUNf3wcPg+syzovs+YaBJPbrgyU37H6u9sF
QMWONPtUhA5evzYG6dDHqA4y0RbgKSf3je0vc7
l8MScm0mQo40n4Y5YvKIKLHZF7uy9xoYzjex1N
e3KY1XerJMV/RNRvFAEKfm0nDCRl/cesDEHMXB
tfoDnkzTAXD6dOOLA84bzohbbvk97RXw5XSE3x
LLK7Yb/T+p+PVnwAM1I2+r+o6zXhv1+Z2P/GSt
1T4xbh5EXp6KulS3h9+xChBzR4GY0bXpi048w7
dvnva5KdlpBcdq5N2MaOXZt1nseoxOuP5ncyTo
/DV90P6JdAJXesC5Wmjmn7p4z/ItX8sWfHr+12
ucwTXx9ih2XNKIOBdDCBkOO46eUPLR/i6+vOfr
zyCalDrdEKl4YunoJy1OoZDfEyyMd3OZ/gFddE
BzoKLztoc2TWggeddox1Ddf/3jPDeNPyiwoX93
Xmu7+3f5Vb+7tsUMoHvsW8etvlo86i+rO+HOUB
9UhIIQoNjvleHufa2hseAsjLvnOaNIuSsEFGLX
xygjiutDjZLc0k++aDLpOs6nC7FgEsk+HeccuO
/unu1R2uw5MpwizxLK/yuOOG81nSmSLaZpQWAW
KanVWa2adyYljTRLjzljuDumz/T1mTUj8aBSfT
v5iIhaFsdTqu8sWtweitxvH3lOr5lmamImWSJ8
QJTLT6YTnq5r6Keg8KcWeIo/rYkmkYs73AdFyM
ixh63hYbfebCtf05/04czmD+qUSpmM7bACeLdp
3fhSI6PcvPpA0rulwis+bW7xiwJH+dFi8oUsKI
u6QzpdyGAcqdEanVKjoWNcfr+j/D6N7Lk/N/I8
0GP8+yYj4XfP3AXu0MHcuXevnlrdNi1OCw9XLw
3afeVfygIbsyWj7yh4qBlIWXnT7zbXKW7f725o
Y1Im85tvzfApAGfeonAfxeRyT/uysZ1a741xiM
e/v63XJrtZ/LcZTIJHmm79O0DmF5mxQm7FhMLA
mZcadaaxE0w72lKZz4NDXaoGs8UY5/dQpDPQ/e
3dD8rKm3/3gw6K2/drG7r9lYlmviE+98X3Yrk/
wDzv8qufE/9VD2cml09/OdWz2wSfZ/X1g/d3/G
bpY4evY3yV6OaDdyRsjjb3/bFkn0t8LzFPXOO4
5jn2H9Rn+dH3QvPUlY4rnyHfxwDBUwScAYBdhy
bXPfYVwEM9ACC6PkYkBz0ecyH2Erw/CYdIism9
KY9xbKftZQjh5M15A2MM15+4s7j/xvSQ15KDN2
f/3pAPfHqZt/Nt4seovym7Be014pDwapE7RN+3
iEMiUUqv9H1sUbm3yN+l8ICSY8pEh+r1xKl2n/
ohY58yXm2iwKQrppI1jpm2y3TeYkZeNKH1EXM/
8b+DLJtYvTA22PS17Z/56XN7v/fXR/Zd7+BrDr
/g+FNOveAsS9sll69ybcwNsrtL7p/pgxtywcNJ
j/x9fFfeWzxZPAM9l44XXvZ7o128W/u40meOr2
G6vfUa9D83+OMjSg9Q2EIhJ2KMxS7H6SDcQwqQ
PU9xPdXrHN20l9M/z0nCCHMd4H4WE5v3s3w2sp
wk4GMjGsJ6RYwXHSjukASaJJk0noxAo4dkucnN
VOihOFGZSuUp1UZ1z42baWKkSeM1bDB9rJlLNO
ebgzb3EQsbLfZb+pblWCuT1t5k/TX+D9k0YjPL
Nqwds3Z9a88qP5/y+xP+GPGX0r477Nf7b7XDbz
mKdTzZ07Zc1yZYXNLDDR6Z6OYqtyRuT3fH3Lsg
dz3M9uS5pzbP0j3n9GVD+vuqMe1eV3qzz9sh7x
/7dKSfo3K5HZZs6hfaaMjLRSe6Rb7p9Bn1J/s+
0UCLwUWHoUDy1nB/7b+kv9RXH//wCRrJhndgnM
M5hi8gfLWivvxNXCc5j3RXZWDeJb+U4n6qBzlM
U+sXmszw68HJSjbzuJr3q8w5gc8LVbJuFTndyE
+iShtNG/X5JKZX7PgRZ9TkxvOyToJK4sORLMUs
9WvTStMhfXYzJHltdG2zgrOzOQ35Krdf3pD86y
0ozldFfyr5W6lB2Sflja2QZJ/Kuap5al6qrW0d
K7uN7dFi28m6hwGYw1r+x5KngviA826orFYAAI
ICBChgYBFIKRCeE0Svz9j6feo4z+KUeB3RJb6J
yIlfEECcEBnxE2JMXuSTrwNtmIYMZmGafgAG9g
8dsaC/Fd0b8g8OPLGSqO2sq0yVBZ4hMJATo8bS
Br3kdXG7P13CcNzTWZPgq09H/On8AyXM/1wmSo
qmK5plWyA6gUIwrbkGg4n89cvhSDgUiqTiPjpq
8IerLd1N08sf07dGxLR0DB33mBw2X2m2AuAQnd
sLCLi3owYgfF1jchhIv237NVqzcGwpCmFa4mV9
DdFtfa3BV4RqKRPnAATKqwxVGrgIO/3SH/oy28
gX+8tCvbrXUJwMT5KfL4s0NQCE8t1Rke2ZdtDq
/h6s5hg3223dvKZBU7vr3C/0RSOxmF0MzieIgh
GDBIDdFlXdeAHdV6G6DngtXnL9ztDXg0WEaqlg
qSQvhbLeMuqwhm2rjXJYX62PLtWMoFqvZNXFtC
ZUGMjev5cXwwyuCRWCrpU0WG2twMAHgiEJrBAM
wRAMwRNX7jyR/Euzmm/3+KuUc161vyt1rehsrt
zlWj4Cwzk4rj9DzxxSSw2TuiBtrtyu6HnG5Ket
5Tvw88sFVaTj2we/7HnaDNfk7JyJ6DiJwrWJhY
aUMvan+HkcCFjHO8axYxazk+Ln9pzTxbF+pMBt
Ys5F/HyfUxc9dLbobWLyQt5HQCpkQi2UQiYdAA
O4laOZEYBXghVdIZ5s1BHeJRg/Um5RcrBZT/tI
vJDiqCrlORc2TZNdcc0okI6KjOVVF+e1y4Jm0J
pMWjIsNtu2wWImboerXDNCOuMWhkTk3lRKo5Hz
GdDYkaubIMKzcyeUErjephBF4UonKD7AYUZPCx
IUq+sbnkMthdl7/cHebK1LAAQP/vlMvwDYxoht
z9g6FOKNqAnjvWHfH3aB9wIALaWDaiBpNVnWkk
KS4fXKoVvWuKsLpfF5qymuy2EDyXfumzCBsQZk
DFrOLcmd0fXKtz+pG7o9RVCVNvU9w/q8bAXdII
59Tk0qiwAZnw3TutINLywXcyth71Eps3vG2F+h
KpKWZ2h1VgR+VPuZqK9XNqwgUrxguMxUIagE+L
BAVjajWFlZWfdSe/VhH1Bvy/32pQPv6nZ7HdL9
0XqQF7u3/MWvM8oqiu/Km/Z46w8g18Z0I1TxH3
vSi8kyCQGp4q5v9W2Ws3V/Eff7swjwYft8yY2k
lVdAu9spihGM1gtxsXn8IC3ZXo8gkt/Kwz3hsJ
Pu7MuL9d/u5nRXv4yzhtrX3Re52Nm+zIt9GJ0f
Qz+9Zvtw2DN09uXFlpiOENYNZw21TzPESBj3S1
iE/soOwsZZdrdF+VddXd/5IGsYzc/5m35bhTU6
jxmU79415oFf2xB8JmHSY/jhh3fd9djXkkaL7u
gi7H3OhKvOuX3TX0r0eggs8PJCOFYvihtPoUgD
6Yh9mLe0ppsETuQz+4UIPWY5r/K+HFIEFx5IhB
6zjT/XlR1z9FhrpLXvi7TnvqpP6OI+EUUfaw2L
1feggUUPhkTX0kOE/pjnCcOW/IDPi8Kkd48sSC
sVbjcXiHwThSnfUdvROzXMaEQoTz0PdcdniFCe
XmIYGFtLhPJE/GL2FSMRyvNjG++SHBL+wPIVmZ
BiFSliU5jaGzb5vOqGxjzZpiQvKVTiWcpmJXG9
nUtprHFxLnH60rmwfMyV3gYc11nqmqaWK5BQQT
E8aigiR0VFt/br8FwvR1eEpX97F3v+ckaOy6sm
eT1gYaHBabzx111/B/7167+wqVY93X2ON+VOJr
FL119zi070mvZZ658aVtQx6WBJ9skugB9BiAgJ
hYvPARMjSRCj3SMwDr24WpUXxHpdLBRUaUgZdF
fuh/48CZSRjGqFT2a/uBiKK86UpC60ivP3sr2X
nUQWcGAgDACxGBTe6i103TgJru9phna+2VHiQ6
bBK5+Yijn7mWr32s4u40X4PsSQKU5fBL+fbDW6
2Uk0NL+hWe0T5Yr+xLA16f9fA1CL2BvjHGPbMn
HEnV9lf4T6OS5ObHKdWLGGgULgYAdbhTyQJnrV
V7OYmxHoA0ZcgbnSNV6Byr5V/pY/JLTCWLR1V9
e2ZYWoyMLYDcPgkyltoWpNCVXteFny7iYkfglM
UfmuMRnQotcbzalwLkeZXZ2CDFY0CDv1Y68bgq
ddKwx1XdOQqws//eH3e60qCfuAuYz61JNBPo0K
pFUy6TLGFQqtTiFhpyoBr4O24IIXEZgjGeykox
V/YHNrrPYKm+0GYB4BBT0jiwnSi/+/QU0jrlbT
2IN369QSaUkkanI2k7ZIaTfMaa+dsjdmoSn4i9
V9bNQamDhIGYQL7ZENAN3FIVWydomb0vJnjcHJ
5uAvUjq3dBy2ZdVPF0HYa6BCwNJRHK5qjxwGEq
n8ZQWPafUHSXFNiNuza65s1XRBuNisvSm1dZBC
Dd/v1v2kHZXBYWvlArzFDeO2n0IB8DHG4UKxig
rnXR3VnKEySTrSME11uEjFbCIbHzBweRk9mjlm
u0nyP34T/vv/+maPzGYp1JITVJeZTCEtEE8RfP
j0Cn9Z+8fpZE1gDwwpEKxJXhx7EpofteDPXtLs
PcSwBU6W/1P9WAn6x1NlLEMUygQhE6uFgODj0A
nJTeV9/qu8qzUwkXe+l4iEAoFQJJHO0KFD0u3B
/CCycrTL+TLypLX78/3IwM1POa8d4vBWZQU52T
qXUVAz4u/Nut/eKSEChCCohCcyEjmskEH4D54F
ri8lSE+9YKCj8F9GTtRI4XeOA7DM/h8y458fWA
Tde/AH+gjQgWqNqqyIFQ4xh8B6a7eom1WhzukA
/rOzqwae+Lem1JIhy3ThlkFDbxl037E3A/cfPt
x6e66BszAtcWa6iFApYdijwDFBBIrK5nKrA5XW
opzRva+0cKWiLLP5xcPlJ1K8V/LWZBimzJL3aX
Z6mr9XQrGCxIuCKOsmUK+tC3Oj2t4CZZOa9dH3
Wg0CJUmq056ulD14kaPzYWybFWRZ0x7PvWtwiq
YpEq23OgQB3EnXcKAa5fLsfgYgfIrKSqbrCozi
BTVcJ3kJG8sDaiJeRE07aFiu6fa4mmAGtW/YZd
J5oeS+zMjZaYaRui80CjKBMV5VRbwgDWzQrFgF
G9hGbETRtUfc9ctVsO2VZarp2LKN8n1XB6HP1G
59Kl1bGSgicETHogqLvydI3RAe5U7Cmm6wLZIr
zEr0nKluzdVuPp0SieJIOBJh6DCOJjPZy9BCr0
4Zr8leQV4Rfbj5GtiXqEUwAOZUW52UypVpvQ/T
sEKWkaNMWznD+6dQ7eqfUC4zdl5cjlblKdd0uQ
yZhVetz0Zh9uzgZP7TP5SWsF+kGDQCQtsOItMS
uLY791DsDiCKc4wwJLeKPNM2twpDBeRFjZsLlh
kw2jEidYjChBTbGPJ78TH8HTX32ElvMi/tYGQg
sMjshjMntcvd45fyqDSnBR46KiHE43mafcoRrz
6dwn9pub7r6DP84nTB+oo9A7EVtTZRN2EBwF6s
0GH7XAjzBVHJhkW32Fm7b0L8+wJjEJhmTDjGoB
iK5qw/EzoMtkenwyc2SMMWI24qH1Rwc8risJAZ
oQ6eLEyGXpgGAsn/J0wAu8E8TQFC1fn/fZjrpO
TD/8seSjuMcLsSygBc1lERK+pN68rqwozACLlh
rhaMnfvwLERi5IbTQSH8Fj9w1y9vMSMpYTgJBg
1YyqAneW6kz6r9eT7PXYwz6Zg6aHoAXrEQC0VQ
AHEQB7EQF+uL0DgaQMMYNAhTj/NfAn1/07K9B/
1Qsech5gREMcA7g+JIMPhLipAslk6lupPCXXZL
HhUzL6bM9DHTIySDcLAO3zTjdvuG3O917YMFEZ
k9tJLF6la64IAgta4nDDQOuFyJIg5XMDY8e+/w
jW5GZLAsWR6Bll31qX51/vamvY4xtgOMO86aDt
hTZyV61J9j7NXHcQJm+opO3Xe5aV2PCviqRE5F
NWEgvMbxl0U7lHLQMkijwlhmg6jOyQcCICBMSW
GlwwpcVReQfZrmpXoAkE05olA2RrkogfGh4PWk
17Px6KxefFT8jD324PVCypqc++xutB4gqwHjw4
ELsdk0Zh+riXic0qGpqu1WVIRP0NTNtFpdnfer
LMSJkO9bkUiqUFR1dyVIbax0t4RpCFYX6uYciF
XXWLexoiVDtY0cmohxwLnriXZLpnrxshDjJd2P
kslS6ev7R0xIXC6mP9IgZm7x83fjEhKLCmdEZQ
F5CE3rvaPV2Pl0KtIJlWoN9RTelVoxwKsmL8un
T69qAyKI/KkT1dWzZ5tNUaO/UW+q8pG8qo4WKx
rT4+EDXFJ7yTGi+devIEIjNML78A5MYAJjmNxI
VyLo1Nddt7no0U/mrvq4LBf7lOHYALpPdRdilO
ZMjMDSHmVV3l/MbTtKd597fqXOpV45m+RCs511
XgXaBknfmDkBfvdYNQLoFOPyY8pXVLHApskoop
BCPdlJKFU7AgEuh05/hGs2sXljZhqEuK1tmniA
Gm7MVoF1bbaENIuGWGLydbuyYI7+xu+CvZ10ki
NpaOczGRIeS6NdWQNur9G0Vnc49eJ8PgFLujF+
E8C7CKkk1NKK7j3xHa1jDE9yv2Bh1vPNGOAqL6
XPMlr3BVWC8Ews78ZcXwLAqitLRPhHxL0HYumq
Go6KHKkTPivzkhv6GvPSpHM+wCkq9cZcbwIvmC
bU4IL43t/n4vPyJvowLthwYGJz6lrFeozhEkMV
fQqVxbb3aVqAVtekHspyyMl7P5pvuq4/PslxQf
MdYyeEURrFieqiImu60aMg42RfcGO2fnnWbwLv
w/KK9o7gh1GXGfzABiyEwQ52sIO95fxZ4v5J8r
EDZ0r1XjkuGx1yiVvaXZbBkZSOLcSGdcRPdmWq
SmT/knjSzCKKcFMNIiYHKv6ae3LTI6QX6/rt10
C/WnCIEFAHVf56n09fPgzeXIEaKXS7+nXrqgdd
T8+61ySL37q5X0+MVxwUZ+vkRpYZb4Fre7hpwc
PohEBGpdVv+oQl+YcVNAr1HaLF+IdJYDFFPLSm
loYfv/fujpIOKphYGJ93Rfw4ZQ9YObUh1l4WBK
VWEj2NAriWsOj2xbzQfAyTz70YVMsBmnVEIDi5
oiOrixiSpdHH3tcv7JCrgQDo1/nE5CCb9x/wjF
Fk3+3eogmAbNUtAGsBzWRoCxyGhCz3l+dGk2Hu
/n4tcSoignR/j0pGRtSQ2RLoXaBzN8VMBo2xng
6EJqlpGpaXrl7ZyRgm9IRYUQC0MvQ8ttvXAw2B
6IJghYnv9p2+xJf4El9i4RudxtrxVwtvP+GfAe
HKyvfavI2Mi/fVaySMZxv8i6vZNh+d4sQAj2dX
wp8U+G02thzkEWTiyurfvTZvszHb8wqwvNGyur
D8NtPkuY4gGr7qvTb22CNZnBigY/gJn3DzNhxT
l7YCCfGoFgWMhQFcychA2YyyFWUzBstDZ0g/F4
wPT69wK3wT/qOY8CuXTyaxvV4afNHrTa/3Rll8
/MS790mdrH0P5fQ/UbR904HoEsLKW/l1iPdAhB
524f9LgWfOwnxAsXc+id5Fr/gEFb0NZZTFXMGp
k5egzv6XUuHSXoDAeLFDsERXoPWq8Wa88GnbQq
1Wsc27+FkE8gsacAJvsIATOIGRGC8JfLOtedbP
8+2fu3wKle+H+SSulPe2nfA716Ny/j3A6+xdG+
AprH03J/ql/y0ZonoqeaTiyDGg5RnDWAEpN56B
TLybN/1tpIQBAsxhCnUuOeCDKw/DUlHiV1ttvy
bwh3i2xPopYwpsSp/1RdfuP98xZv+rie/1CS4E
49mAk+3jotnoTQ4L02Fvsa5LUuJsu4CSxPyhw8
KdkktPThQXpoTFhEYmJiamhbjn6FuipvkSv2Dw
BN2oljhjtEbZn+x0FxsgfNH49QUMp3gnd5a+8D
VHoow8Mz2ortXpZtDFfhuXkz5urMv5s777BZqp
csFV8zWgRyb8n+5KPw6LuKYQ3okL/1ABARE8V1
T3zQ7ZWdh97qcNfRiN0RiNRc3vcqPgL8oYYwJe
UB2VFNXlVoeadZZHeQinBcFHaepgFp6Q4TzGhg
lnmoSSwJbN0nSKMFbCTpcgWHYw5j6TFVNFda4P
JkpUU6A6QW9mHeHJfLvablsWig6prZZIUi2YZl
3wkDLT1HMz6PYunRF7Ou3pBU5jTjPGFNDPq/af
dL1OmAbTa/tOEECcFhekPwmdVPlfJctR8pLHnr
3dQtoKJZNGFcWayLS+i0ehJhmRsNDy75Yl4gKY
wfXqUC0Ch4cCLgimo2XVBI7aCBeIZzmMRQmHAq
tx1G9waXhWU0DU4qHAQu4CKAe8rgWfO1jdZN5e
BXjhsf2N95lpR6ArIPCnfDFPxBXgwnRqDz4tTO
+6h2f9L1hNrrzpMrtQbsieGYcCBWW40KX92iQF
hytxdgGPbRYV4PJty1y2xP9EALCBvUTIEiHABj
awNfa4kmuqyl5vLTf/51F0+ONXreL2t73G+Bpn
Bh8/+mIyNoIHrHN1BYS1l94nEIVfLBtmn4czdx
HRvpPoTfRxgYquWSF44tiOqobARr27NE931NqW
6CPidB1s0buoaNcgB3JhBjRALmRBLsmNmUebEd
kEG3Z9VRXONavdqlm0X1gXdMaD16fDtJI3LS+T
LabCsLy9wgZcRLGUFmXhqG8eBsQq800lZDenl7
vuozJC0iofQT3dTJvQrTap2L5/mdOG3Z4xPpwQ
FDIp5XPKPae6ega6FmlgLmptp4OzxaFGQiju5t
/DlhjfaOCRYazKoiwH8CrSr+xoZtaZ/Ca9q987
aK4t4DoowNWeHcc1aX1B+DTFUuGZUYvXAWKdad
Kfssac3cp1toETmnW/zZJwO8ogU8k2qhwd6Fpd
TriseiTgFrExGcHv5ltKkaFGn/uPd4LAwUm2uF
1e73q4UdWbekrEomnK4LUNHIR4iIBlrhEwT1qB
DJuobRyARWChnf4lNOqiB4e1EsZZFxE48Dw0WG
SRW5uIPd21p1eFTaz18ZmZlN4x0ENDEye71Rw+
rkT2EN62ResQo69BSC09kjm3ltJ0/oC3XxXMVD
7PUuYtmox8r+trWZvQpBLKNgmSVQFkcIIEK6/7
lK9ide3KmMZNTkjuYAvex9ygy1ERS/axuIloSu
4g2d0W3EA2obXWOF/cgTCneJbSCAKmArqNH+M8
P4ZgCrOt7AsQa+0g8c5xEXTaWzxl7qRKa4yD7B
Fn7p2L3Lp0njjuOM+yLTVfNXCzoTOF6xebXhhz
/uTl861BuZEcKAlo3gu7iE7mSX6QXlIjZmFOqn
f7ukqqxcCGOjB8YhADlw6AAqHTTN8hf/Oxrrf/
zfKjwPsCWkTYv8R69PbbxVV0P82eCtWO/xzlYP
MK/E8kKKGADE1RYmcZslyQEXt4H8AH1hOxPnvX
XdR7JUGyshIxOKEh2qkmqDSWU1zvGF47Tb+OpZ
wxS3EfHYzEnEKCrDFLqQfoEmufAgXIQg4ykB8+
zfAe8TdlwIqNQXZ7HvelLECnny4+xTMgdmrXmV
2c2wzsqTBxT83G7ePHDs62DhxJBjWQgAEOKBCU
IkahBx0vcyRgJSDam5eQc6b+TZV9kJXAI8jaaA
tGOVL74fFO9iLIFLNl/YjeujEx7ji7l4+GBWb1
QA/VRy2dc6YZY73ioygjQvlYIUycSTmme6D0an
rJdv9z9EJnCJ6Dmo/G3kcWLEzjKHsoP7AgltRI
aiQHJDV0ABQIShF72BPiv68tuSkNWHF0R1F1+6
L+/dQ+0e14fAhERVcU7KuoB/seeeNNldBCICpt
K0XVVdTmDcQ+/BF1MySoSl1PG1VdRE2kY/hpqD
shEBXdTvCrKGD//yhFXw6FQFTaOgp+FRV1CA3C
lkYhEBXdjV1F9VJLYGw3CoHYSVdT5AJ4wAMe8I
AHPBu89g+1jx5nk9jsmYN5OdvFA+lTaE2MB/28
Z3ueeKGwBJpWFNF1djb8Zf+XVjT4pLm9mLFWFp
DWFBXAZJrF5yVYvcYrm42DiXfcZroQpezY4YP5
cFfO9piUHC+tH0B8z6UFe1Z+m6sTZbi05rXMsc
sgw8Vt+wXekPUUGS4V7xOi5WImw3kjcLaX1f8I
4TxaPKDO9IBwXvXOxXZXBzJ4LniABwSAO7iDO3
iAeyy+xPV0yO9puSlOyK+yonOgKJhkF3QmWd1M
yRtGEv2NqlFeiyVPi7yLGphiRj6ZhRtAerKW2A
0xLAq6JSdyiMLpkbHed4YtArfd0rD2avDRXLNg
Wfchn7T0rnhFMdPMrL1yDN7dtG+izWp1UCMw1b
zJGdJYyKPwwnsJcjcgSZtHcBs8yfvxUMR3eYO1
g2RqnheyslMn4HiNnR8TE7gSqFpt6FrUC8iQpo
FLMlywBJsQm9TRh+RxR0eHl92dJ1MLQWrNoOBr
cgvOSMeG89p/Ne+Q72i1KOud4A1bEU2R5dK0w0
DwL2upT9spf7wDtqrCeUeqAkpQgzqMQWIMgIFN
UYNA8advUeR7WLMA1oQAJrcSUtSI+zexMU64vA
gSbIMfnN+ykgMIT1AFgttptI7O3GVgYp/85yiZ
3+cSVKkIrY0dyswSLIQFhAGqnTnwhChfBgsLfJ
ET/MRPsSGFC6SCPHm4jGD/n2mjx6E70Qg6olj3
AlHUkziFc8AXglTIl/TuXAUDRh4hRuGPeAIVds
ROkS+pKvgsI31yrnS9jsfTpnoRKldKl0YL5Drx
nsL4jHXlNEFnwAhT6MwYAAUiQASnDIu/iNkVCM
gJ40Zp9QT6S1LQrutUVCihlmqTtwp2JabkKtpn
o09SZC4UTvQEuaS94xpEKvrRceezhUoCG7hcOc
igQhKSkIQk2fEOwe0mKSzQsDGdnV+UYbweD+n2
hSO/593WBtUbzWYdrgsEyFaERg3Nuov1VqtFzQ
Cpwb0dU7MOVA6HIbJm+ljHjMlJ2xJ5CytHyB/8
VGBvmzApGY5xN2gAgayGWrFbQwvmJn4ukV5/KA
LBFwEEoNZev7cjgYgCv0+qlNoLBPiEQZBWwmaV
WOvxWByJLEw4no373W6vZ9LAIH/4sP+8xajTaT
RqheQwpZuaOJVILSsV87lUNY1MxytcM2dr7Edx
iiLwZEPspGpoGyRoo1E3VDtICUn7jx5vNhvupr
hQDbaxvyF33+cffpKJ8fY7pN4yAaw2XMW6eRon
bzNIo8cFFgYWKGAS32xMMzhNx43i2IvAeuQthX
2FLY+RtyWxIBm1v3Ws62J4iq1QxVaWy7CjS6b7
n2x+w+d/qwBcVGWVh37YFAQsBB9EUOh8cWPFZY
FXJkKR7cL/l4KTdTj2Zj4N+kKqvfo7hz9tZ+da
cRShi/r+atjwdPvVdU3AqXLcNBxmIFI3svn/se
O4itINULdv05fz+9bkXdf2VCWwxpQTRJph4GFI
PMktD79QJQi1fiIVnpTXlSXMv12+IKNpJrziRV
7A2POD1sojLxjDOI9izg6hIhBV64+qsXOvZlSg
gAuS6M8fXt2yczarusJlM5arYbL4Y5gNk+Z7cK
hUUSTK25ztcriTAzRVVZY3sW+9z+ui2TuRVXAf
pLykRXc3BvuLm6knSe7fp6HbVnat1Ig/Hg7GFY
90ZRt64vAAMYICLGxsbILkfOsrLkaz00Ow6/za
9eWv32A1eEhAa0UqN2rkAjabr9DS0RPGThBgNg
OruaH3JHzc/sVfutFAIhEzeWZma6QQDYWoW+Dh
5Kya6ZPVOFFHAWFac1gNUrNyDsxlw9LUcp/UqF
3Ff61ti6V13A2uc6MIvI7h4IlGF8W6vkNwbQ80
LWQIn+TamiBoLS8FKX6KPO/FVVVGPgK2W5+jYQ
6aOUwt79ii+3Bh1a46o2hbmlZynPd+HZ/YIjNt
B8d8ch0m61j+VQOlSkmcUMpo9ew6xNjJgVst+O
QDubVHjbg551XiXdVwNzn4rvbz6joPutWHCHh3
K0kBXbruvch9dAyNqVXwxN9c996V1923PArU14
bIhGz1IIRVWbZfLtc6+WUy+ibifddUJRquK2V/
RFfRZ1IXVx2mbHw2HiUPX4U+f1ZWdUtdSWI7xU
i8lraKK9j2r/v/fn1p1jHz7fwxLkRmRdWmRMMV
RTUaMQ/zUYUqVJPqo2Nm+hhUW2dUDFLyWmsIhi
AblJrQcAeEMXhgLAYesWJm4bxw/a/qeX3EaPcn
MrF8qdnME55eAwJxu2iCOrpa6CmbiNS0+XwQrk
TD0waVENlvakI3UE3Ta1qrm152eQqdzry12+So
ricGhswmgKl2LZ/eYE+62qRhNhWjKV7+t3moqf
CkcUFHj58YRl09mNX1xMBA2nhk/hbNnn1yyQmh
OOOsQICVbd+2B9IelfirGjHgTytmtgzPCV4ueB
EYurxey7KbA9qfi7ZoMapSCPjVipktyXOzj/PE
V5aL1/FoKlVyvJh1/TEzC1M1YpJ/rZhZeeOypv
UUp6nnGrrmuAnMctr1p0IVqSq1tA/Az3ZYqlRV
qVJaEpUmNVmxS67D2FGolQTSgqqkOTk4yduE88
0UTmfB4hT0UxiLcjast0pNGczdpw5l63qcSTe7
7oYctUiA3KtnMym0vC4HbXhrS/VjO+yrdGl2AL
bZa2815/ECp4kjO8BXrRRUOOoynROcBWxpiZmL
k+DVpQpZTQGcfLtwpdVdo82euNSXPi/8GLke71
A9Ln/KcuzjSUvAAYHKXt/cGiKazGXJ3z66rQHA
6sG9nDiBfuUMq5DlcAH6TaVpYnC7q7pH4Ia8L2
0PkZALStnav3rylppWIfzDsFrWpVQ+1i9DNPzW
VvbzvoWOnzrR7Xmjky0/UPfKSuImcjOuDdqTkf
gc5jnUnmI3gGXvU/7J0iQZ1zLpLbT1pBasD4ks
fU4z3GYCBM6CzAKIoKy5qpv/adXQJDUc2uar2h
Abo41PNZPNk/x/CBS6iV2MTteWc5NVMhZsrek9
ki8EVVtpNbULwrw4F5smOjz5b/44JicM80miNS
EgAF0boQpHTj2uHYNoUjXQZtUqC0oEJGhK3BhW
0Q0MzT8WBhyXjcOJqIPLBc5jTY4JjL1JMSS4YP
Wgr1kh7YQQ7RxgeSTGmLt87c7Evs6xsomrr+oj
weYl7rZCo+WaYoq8ZDvLc0TvJ0qAuSXXxc9xKe
lBnyHaUH0OPvoewZq4C/typIrbOnpZgwwpp5HD
GnLiLs8Z9lJlQ8ZA+HP+uSEnab5c9pUll/bIRk
OMyx8THyIgRWIFAHJFcBehoZIQoBYQ9qGhIoNP
gcUVG3wZvL42BVcJv3qMcFwIP3GX52Rbp1hpA+
zPVdqxgz0SnGlRC2ML7Ci0gpvsoXqgOaRjmiDu
8t6ugrZlbF4lOXZBHQ4Yb6v1U5WgCabrJXqJAi
+FtMm55mX+jGCjZpxwjpZC1D3f1cjvyh2KKTOd
nsYByJ8eVo9oipp6Lpl7VmqranqsZsNus2xtjm
OXrTCzEa0fN2GXxBvKY90VXJvNN8UXqwPDt0zc
w/t+h0/A/yQs9iGweDxUXkQOIGY/v5bpbtnJyk
61udbaM8DtPw6LA4qnqxsqtdEPxnM4LWlTu44V
TClpvuU8xcVBHmfiHt7/rGDKHLLG8VhbkPrsgO
9hqv1TxSaYWcKqJxAYyIWHvN7aUf3oZc7xKDfH
lyBZBbMtrzWg8HO63FxfJlgn06bTCsWwTtKCiu
pzbta/ri3qLBhbxcyGdVa/wZiMAgMtV2aZMWwo
kCFSBXPC+3VmzTS3EiComNhKDAYvLPrWBeU13q
e0zVSl5lisdFnizgVkQIGgqKoShGVx+wP1ulwO
J59O07MS4r88l/ZvPK7f7sNRKlir9gJ1Sun0NA
sIfBOlgrVWaAjwgHwiLQ8zGingEp+OuOczRIG9
F4PB84KDOtuoDHBJsY5x5+zmSgFXMi8slGp1jX
WQCdkwCSZBDmRBDmQrcF825YzxYiIggz5NRI1y
D3rlgLiz36AV7hXnF/ozgrqqgocL4s6mBrUMAm
u9ssmrccr2Gf8Rd+L1KehZREu5bwPizn2g8mU1
bGpoe1sNitlQdmpnuE4F44IRzVdqPCDu9NYqYf
HeFoROAgc0bhLPsRYtdtqlVZNWLQIUwv/2sxRR
lTJoRUk1WiIkXEEVEyHkxHFHrIIa5Ydo+/e+wv
thQmhB3JvjHIfsqVydU7nkMkW8U6iiWqqcWRfm
8XhcZrmIcaB7uaerWepn0vgsfrXQsAsLpFKVWg
iJdwqVZEsVTGtnOsdwb6bWKgX/WWpMOPARIEIY
O1J4wHltIoK5+2JLvFOsmltBJsq++OyHkCaVRJ
ahRNmwDMMXyhXKj3inWAW4ghUi/298IQ0XFGS5
pYmipgXaeHGP5EVlrXULDgiVjCsYJIbvfTQWJa
nmNIW1myjK2y6Gnp80MLIg3ilWYa4gIxCh8vOe
ScWBF6MiHalUafHtwmYvVSqzdoEjVYAVHDo++S
hNu0ercCQOxtth1pBLLNS5xqrLevI5NWEC3oEu
z4DXfgS7tAhWlRhp5uNgda43Gb5rYrg5he5ceF
vtH0ncRZAHBFFUNAcXRZcn0lXL2gm5q/4hwvLF
F0n23VS6G6cFoSs80/tPffHur3kxnHDbfzor1D
1K+x/mO+sfmMKO3/mEx5O2EAOelP1VS3uIKBIX
4e0gmyoA/J9olfVE8cgscZGxHInLrHd1aT8Mrv
a9IMrujg6NAogJ44BrRWcFLin2LeY768fgP+Ju
le6jOr8zgPfUY7IeDR7Zcu9bpxpflGhf0MLSei
aOq8nlun2b1/XDh4w9fToYsyEht+HEMUYmYW5D
QrHXWGuAD6JE/pFfu2R7Iyt688+tLLY9/xxCbo
pKiqmXl2jjDJqPyL1R2aR072ttrTPmVTfJl85i
YrtFR6Wlem766E6L9iM3snuOIDq0Uv5xVRwyY8
S1CvsZe21L2Cqu0glfFlJ63xnzpLtIa2gK7QSu
hUmJdoMJi/rrmJLgR6adFY9tROMRkNb43H1uEa
0ifb4p/1+M0ik8P+RD2ESnGqqWsJu7jGYyXWUn
+3AidG0AuTte98i1g5Y+3vjosQWaBTAfFgmJki
UW+LDo3CzrERVY5a5GsvfVh7SDrFjG/gb0o7V1
SLApmc1SwAcW7ymdqW5NZjdvDcMujRaWsur/5b
hE8PWXwCa1NCCFLCV1pivgHMstl1iNu+tY/UtU
VV6Abdm0rKCVLzm/6B7GwZlKidqpLQ3Zm91ace
87n07Do4ABRugSb+nyOctx4SwSEqwDBeIT2M9d
Q6DFwyeedltLq2jIJjv5x0OVdkWlWsH407LA5v
fy5xlTobL4x0X987brQUl9Yfc0hoSVVispgAxs
9FW7jwC/aHxtCZ+o/yASViDre+T+vM5SbWdY8E
HIY78kUXjq/Tm54VKrH1Ev5Kvmv5HYD1LA2koM
KDCXEvr8n6KxrpU3RR2UPrdSEpu9Rzfvo8ajom
5dmIoVcepKBAyaN38IhJTHS9CcuKM0b0nX0RxX
tXPt99QWjxWJ1xV/D3wppOFLIZf7cZdSwH3mJB
LVN/rEd/7ZTKNpelDL7Z9S/2VaF7pq8FnQCmmy
IuoeMiXrgutgdddMuqdPYV4Jnc4vUU0izs6KGC
EZ5ou0/yLFK2H54KwaPl0E13axaWmCUMKkRbAr
oGBDqV39SYZ1/BQC/+BzDtImxj7IER1NDYqRoG
APGMugx4phCj1dKM3JvVEbBj3jbAm4MJNR9Dgu
a6Iqlj6ifpRhV9N4+wjDU6ipe2LdaK7CXcYR86
Rgw+GwyG2N3qEk8TVLbW9scT+2ESY0QP9i1UEA
WgmFwvoZsEyNQWJQTgSP0pocQ5PcGQG03GGuAh
8sR926Zi3XBQ1McCaUYfdrufLinkZTY9VstzaA
a26M9WfA+xcLhThSVbkCEJNQGJ/oyrtceRoyCX
ly5Mvv6Q/x2HVkNAoA/U3fdeu4n4BQOB8o4y8r
HtaA16SZ+29wby2PCmkHim7fX284re3e5kZl+G
vKeJr82whin/j2tZHi7e4OsdTdh97wsXy2Uy42
fr8eQA06wr4g5/z5/eDVp09GirY9lhU/5zdRYF
eq41y5vrCm3Y9whn+ONY+rOKNlq/vT7WGd+KdC
KLvZqunQ/Ril+ecYbhwIJGaY+6Ck4J8+FCiKBp
p23E/Oho8M24+vbzdKpAsfoxU0lO+FuoeUyRRu
NN9+KGn824dXPe1SkuzY2dz+GGVUa74d6h7W94
yHWm2e8sVgjOoR/CAQ0k4gzRlDiJfKKmhheu/x
/Rv1pHHqd3USckJegcTbDYxbZRkt8JHbF3f0Do
TvjQ5SoGCY/F3vS+pDyX2/H25AdkOltGikUjQy
21XwEEFmPr81XE2u/hWKFeHmRHddlGSwpK4qy0
FGnctzJBTIQ1CZxsg2guKrLEwwKgqCIL7oixLj
B2CREhl2fJwiRAyt69zTvhfcTDMJvgPntxXmDq
ycWBu6XFMzxTXMGbRvl6VGqwzhP6SiA+Hk+Khf
1TMgfiko5BmotMGNyOmnn48xAyCCSBGCX9t5yT
cG8LJMUctu9k+iFFlDZU9F5yZub15HUBxEXUHt
fycpqG2jD+//t3pds19Nmcv+ZZnPQ5RtWdaGd+
UwzkjJUtPVojLu0iMkMIsZS5DAyzyHABHyt46o
mJIyBXqcBwvgJ2U7MA/mwXyY64W3al6N5OvJn+
3ruiG8cDs3VrDf0dI5HNZlMt5WjjXkHajFIo+e
zOJSAxetvtgScHzGSuHW71XRb4oAlamOu/JJ38
mW2ZG3xooiSzacIkdbEZSCFm6q7YlbAxbNZ7nu
jCRZiW9lvnoj52DafDSB0aEHXGEisBwWZMMOCL
PgX2JG9rrjo/VICG6p0f40TsbCFIH6t+ZOfzYI
UOvuIRF0ESiKglaCKscs5XmIWMWjiUQTOMWJro
KIaXxYiCSOnjEGOmx1WV7CooVR7YotedIqZprd
Ln6G7A95+0yURWC8vPUQvkIm8gTcH9//iWC/hQ
qSFUb3i+UBNO6Yx9y3fFe+10CKTwhbPWRU99UQ
VuXd0kdhJKqtLgs2tuSqA0uB9IBWpnIqIWcnFA
caOXBFbUlaWR0ZNre+nj2E2MmzOVp5P3u6mqv1
cWCR8wR3qaGIMIjBPUFfvjo0Og+Cjp2NRiUiYz
KhijEa6YfHaxMCxKy8NLQhMwEIxG6Bd/O2VbY2
CjNiAdPxeyU7Ua+lLidl+lpRHeLSqCvqpui9X0
JF0M1GS+IE72Ze6UTYI1d6ofXx0N+9wA/2ElLh
ehnaDdT8JA2pMwjF83AwbUvzSbAarq3RNXd124
h6EZeaLlvp2isvIiyiMxQNXqpkbTmploqtXkQn
EygfnAniBe/xZAE4LCDMvOhOQb/uxq6PsDCbqe
mUl7Lyy0TOaMPvTjyTidgRMwyy3BValtoVtbpA
E2tDXjd+6ULTdW1yxjWQnOayIWLUVC09qUolP2
UoFe+zI7c3hBHdBz8p19Ln7KggrGIyXJHTRUkh
lrp6OfdnVZAKBAwp7p4iRSdcCVFFbGpDdJWSms
YWAe5CazGLgXYB1QdExtPEVkIRK9zCMs8B7S6b
xZRH/YO38UqTvPSQzzTqZQguPLRmV+uxrhXm41
jiqPcmNxqm9a6KeJ+5QgoJikVNsTFV7EI151GN
qm2t2JjqpmlpdI13OkJFdYRbY/MvLgsGKmihhQ
ABAhLMVMHv5X3n+qOmrCgL8S8FMIK7bxbLK4X4
u5Ko33+OpFI+SahMhjBFZZ0YggL/TtGNY+Mk9n
vvIlY4hS22ZGDjH1Um3kkaDfY58faLu2iC1B77
MXriYHFDZj9NCoEIhIfioWTEI8zDHuPkH6m1dH
WJ/HsoIOORRA+BXorrQPdxUZsJFgsDjTpCfoiS
Ngsm71uohOBptGSbTGPPV3wiuYEURsT/TZ1TIN
32l7n71DniUceeTzhW3Etrv1Ck/wQTqnhYjcFt
yrkSjgteRSFN6/C8CBJC6ehxfwulTcQ7qiQa4y
/dRxDEnSW/KCLWxV/rChkRlNSpCFbNBmxZJ8zj
iJIs5RATnQ4g3mu9i2jNnPKiQBFooUmCrKpDOe
WfOx5uYaIe2tPwJqX5kF2KNiplcmchMQ+eRR1m
GOcNApRUXVUdPhU0C+LRlGnBpLXQ6YI91P6GO+
4k0pbhYBkZJAN8BIgT9zBgUkJPxBbMAA8vbDCU
Pzf5vWLtfvF9LXsRFW4U006TFNSsZOYOkdLwcZ
EVbhTTVJMUnG8J6tHaHVwbDUVYuFFMa+25uiBr
PMrzg/ws3CjGq/Ys5mpNJkolpmALN5ZXiS3erR
K+nQaejc5lQT3DvK5JXZpKFnfhRnlKLRYoVLIk
oUKFClXa06HQf4RPcq9J58XbmPG0LT3X5X5gZf
2pXtDWb3IxzccJIP9xykSjSZewmC4BuJjm49tm
eauLHQnhR1Ei9VW9AGiaJv3GwxCQiKV6bAYRF9
PMvMJ6JiZgdHWkruN9voZm8vnqmZiA3CmvFToQ
y8U0M3+unokJyDTTabC8z4WbIyccV0LNjSR5c0
Pig7jhJEkyf00EkgeGYsVL5SE5z6wQe86ZFPlZ
7fSFAOnbE3+OcPSN+i/Oyccdiyj53VR8ZsgQ69
5aAIxZsYhFOAE6CSj1WTxVLs/njSZ104/CzR44
M0rPdeFDIggByu25oed4qlMUDLOsBxWic6I8r1
4AIOD34WLkdOTDklJVqoNvlbHis3DtMBYMi8ZW
Moo7XigPSbstSRim6+SJJFcl2wHRVKJdu3tBTv
9vXgp+N/IGv4MY62Gz/4gZlhq/Xwh89k2sh01o
T4KERhwrf2ZZfASQ1wAe3j2g77MogLxo8wxO2E
sEkNdG7TvLQ6/I69ZW3qqIER3QMthzYMOGDRvp
8/vlnjX4ulNGiAirZrbbf38LnBRCOIlX/2yxuO
cy8psVcO29lTqlHnW6PKEkdaasFp7MZWa0PTTg
XpweKy+Re9mg5zGXvAr1eYlAOD4uFokkchplpk
+rAHB54yzX91te6mHH4GDTCRlpgnOJNpoT7ssM
l2uSjgGTkEkidQAEZp7YY3TMVieEDJdYSc5lBa
9LoiObSteulaideHRbUP+r9Bf/ffQlncInH/3z
8p44B+H8/TOwSISSOkbX72dIO+Hv29jDGPHJ5r
8RjPswnt8PwtxavvnEBJKMlNEi11Jdl9pf0juL
qrhbl5ewuqVpxKe30g16POR3zzUPx85eZjL3wQ
xGwELWGAAF4vczAnvr42uvGH6OKG/6OXaePbWS
LSeIsoLQp1//8y9dlwVMI0dT3wJZIcSn9QVxb/
p8wdTs1UZy4Pd2KFO+3kgRdGqrNxj0YlrlHvdP
B7MMKpVGq9HodHrDojeNpDGYDAaDTqPd8E36Sa
GEhQIBrwcEPYApoJbigYIqWuqxGEU5iXHSbWlk
MVrKo0nKSrVkg0l6KiAFoD2Wjs3N0qBFRugQo/
owuuMlX8Drls0EonHO7Qqu0+gMJmsy6GxyuG1p
ptY58Cl9XT2F3otpkYnJAIB/noTWQABfb+mG1W
qJlqq1HtRc3HgxonsvtBKW+s/ehWFk7xkBo9qn
2cFNeCkaRclAiOJZEJqynJPH8WaLgPBWI84Cn4
Cj1GPTrOl4PBr21HYawNM6xW5u0Y/v5xV8q3tQ
lRgiWtaMKpZYmg5UmawoRpXzSgWJxjn3hcO9AB
1A4r9wQzWyjJFCa6jkb/48BJbYlw5+T/ig/mBR
vZhOhktLTdm9Bgwjww8sn0Q0fp7cQL1KqpbamM
64h1GNOs2EtCZ6otmtCc6begb8N02bzjUTgpap
6Q4AyrOmKn4vphlRTUGKQbw2tu7OqmcLDWkayp
pCEWZnPceQeFkWKBSJ4EJ3Q/uep0xC8znGRK9H
f+tyaSt9PH9bAqF+i82fn0u/KpKmpbrQvtNuWw
tnW2yt3/CGcYwwrmuEshOMKPS8BelcoiisgKKE
KS0V8GQNGHqt3mE4w3Cy6WP7qLPIcMQRBO7u5h
mDyfzJqAe04ApuoAENaECzERc+Ofu/f/32tjtF
/2N28OsjMK3AcppqKyZ//z/U0l7nfmfiL/w7+Z
+ty/91zn0d3JXAY4if000jpqgr1ZsVPf//j8rX
ZSNy3L4usTpbqNQXwLXtNC04CEAEOEDZzYgq3r
G+p63jYKbI/7HAT/2UjhtY+UQQfggC5wCYogbl
yMbn3vamPHRFgoRoE3RGAkcRGU80SPXRkY0Qvp
mLXlajTs4S0I9EEkjxbFOYGEHV7dF9gqB3Lm59
wnM8SAuxX1ThpujeqKajn0+bKg2zIPZqAZ4VMn
iRH+c7q0gF5CAHR3AEOUhBDrI/PJhRxHY/Ea7c
yGRAQxBATlHn8kmAPCIRyn7TEmd/plqFhxP4Hg
e/ZJrG5YjusAIf79PQxNnyv1AA4BytbhiC5wHY
jNTome5zRQQk+F2lVBPECaUIIaNRRYTRActme0
MFeO7qUCJlRHzjAaGXHhZTRQGcYBRFGHCz8hA3
CjUYuVvIgB8cSymxK1ke4O4lARECrSsEw44Izm
j//MtOjqkZmLgx0DPQV/B+H93+PxLd75q/qG1n
7UH5A6oz74uqRE1WEoBW+CE97RdhjScxLxZVif
qqxBGteNzx+vEIE8qiKlEjbasVTa1oW2aPQ4uq
RM2uzeHT+715u62LaiLN+od4ViPqd4MXxbaoSs
QxJauFt72Hs4t4uKhKrkOWAS4EEOUWqV5XXQQA
/wP6N09j/gmDijsfB44Hk5jBx0bfsILICjOrhM
fj1etXkcEf/GckVfQzUY5A+WsPwlWE+B96cAl8
HMXJfDAzWA9WCeS9Cy9eeC4m/MIu1ymuu7s6KA
jNRNEj+RCxIWnu/mQvk/BruxxS3BfOXY2qZxNF
m+TRIQlsqEO9Y1wT3cYytz+ddj0p1L17Hwvs+q
luS7sl4xz1NecV7xrWXTc8qoDSV0VpU/hlKQMu
CnHPc5XuBGOS+Ef5u1mJ2WoSM8yYGrUMfKku3e
dtlHvYM5kWiuIlseobMNLT1TDyoQ2qoUNQn6QO
KXBenx29TVTrUAnooWvKIo434klWx9LSmDVUjY
wV7lN0nQ6GMy9rOKMasrytOkLkwfPfXw3f1jD3
k6VgNMg7MmYu6r6DppU60GCtKaHBdWoNqNS6jM
BicGwNa+VRZ04qLh/pecwOQl/L6p9pkIBgxMVX
TWJozJRShz9ebc2r4yCoccBodig/CpsAIGcFU6
lM2iDhWmKM0DoUekpnbYTwiEBkkbyRgiTX6FHr
NoHnSKXreZoaFAU4BvXpMhPpWVmOKCZFJhEjPA
/VqWUanlahGm45ntJvrGq3qJodvYO8lGoLdnTX
asL3Wz7Ml5qhZvwWTBhnh6+LTg8ME2JnhriXHK
ie8algCYVLKx2tqFu3vtqZqWXdNF1r2BO7a63d
A6F7oKxIXT9uSRPP9oRfhKIsyckmU4u49BZMDX
KaaZ1C4XantKCsC3K0anufHjxX2wmOctdakUx8
IqULQ46q02a7GUWl76almfU19MwgZ9IKqst18k
d/MZ5zYDbSDnV5WJ+pu/anbFWYMfUN4/A8JWaY
oUSJEiU7V41X0m/VpfY9UxGArvneVBXh3l23SA
GFnhLpJicLUXLKaONGT0xsQCoo9JQwPDHZ+Cw3
gVAQYEC3FCGh0FNSCWquFZXqtCuKI3mh0FPCeT
VTUlN1xGZTFR0KPeW1yxGgqr8ol0wpotBTZnJk
qapRPJcQKAo99Ypw2WzD+nMa7NocXLmCuynxTf
gEgBqFrlW9z+7auasaan4gjsIiEbRAuBcjW6Xk
0FmOPMasZqXQLV3wvIB5VA7ZYNQa12tYQavj+V
EmmayYKbirnbm3VhnmWC75ZKl6Q4RSxdwhkXoT
u4zShmGt5ltrj/nmm2d+GgnhblkyGOr1dBeJqT
GWXhn5V6OkyAR+MximKIwSYn9bErkKe/F0en6Z
/2x7neHmiRvA54JXEIGqFcdVtam0OpVlo5kRip
QDAh53/zxXKFk0uPNpawRRFWw1DIQIpl1PyTjD
HWSlkBoEF7tWDdQKT4FgxExFfSO/aKquN5pbvR
ml2em0C3HCaNDrVGKeF9UozUfQKI0Q8SjwbM22
tNbgQHqn+hgOhMAO07A44ZK4A8WwfvPmRIVYvc
KGC0PC5pKAHx8PVKzNg1/LT92WgeUR9GhLK0Ey
c3imRYx4x0yhTRPzkGMOOrSWZIre0nOx/DXLxp
VT6YV1i+ozX5mXvSW2Ba6t3kgqTrrx84m7pX6o
hE/mSmYmrL0iKLf4MYbQlZ3P5osCwNzPF21eD0
qFKvq9Zs8YTz6LNn16GwZaLrKXrcpkjBLUdhp5
rJgc28SBihOusZqWLnvmZpVxSur+FPxen4IRZQ
yQdYTzJe5w5s1U+4gMciQiRDfIbN8dT5iRsSIz
tdLEFXJ8vElORayuxKXTELTj0tp5L7EZ9JhB73
jlTccUS1DHMe6qjCBNKKGmiceLQepOlF4ohbkj
PL+UVS4dbWT4CixaaSRDcTOZ6gRpYSWTfsk8A8
E49iSpdYWyNcfYFPzo5EbWcakEJscxow3nBZTw
6urxBR2Vi16NvNC4g2l8zDbDSt93czIcjlUz3K
vldCnzP9UpAegvKOsMHKXYGum2VtLgMLq2VkRd
2AGhmt9dZ5Yq2qmVrSslzH3ayBasIRstivNL0F
UU7MFFuGOQDSOf1NSJEHe5mf3+5nQ0nVd93wtS
1haiTMv8sc24T8jk5maqbjKKQkteppTZOmYxXw
UiuRZ5GAIb6CcpWww2XBT61lPqoww+PMWl8RJC
JxpoKCq7iTr1mIumxaf5yVeyYJBle1HkmJaLBw
YDo8yubps7UZMX+m6WufUrGXNgbInFqRoTSsZ1
ZT3zFQFdpdbYoD6duW5PO9AdSOpZ3UBPOR9WwG
b4E1bAMlie8xX74VK8fYHuIlBuPzPdKfLG24Qj
EsrhHqw+SAyLbDdaiOwa9CE6sg9PTQDhZqg3Nn
d4oq95aYn+toCVdiVLTdOpM1rTIoTK4eB+yyio
NCKpIpXyoXIfq7LA/Qss3QzHLY1ZKZMwy55GA/
qEaWs/W1otbesYenUQcVdKBAZLYR3shEOwDtbB
2pyvG4gH19F/bh6gYyZEu0bJItnAX/tj86Di81
tSqGUbN3FD2+3/BbP+U05w5s1CeHqmKAG6Tmp6
9UsZ3pj0Azs0xYsmaqO/Syu2c8EcXuhfA98bc/
fBHZ8HGLcfs5qmelDY7m21tGM1Pu+HWXBsMfI2
l6yln7XbwWJBltsK7SOeQ67R8yp86eCFJJN/aZ
g2uuqo0sxrzvjChfpK2AX/nljrvQLpEXf0iXyi
Zh/zrk4Jk1+3rmuMx6p6OBxeS6JeDycX8AkUYB
8/UXvRAUH2sdYPIjgxh0u9/T9g6x5i6vXF4oVh
TFGJA2ux3t8IeQJqZ67ks8p1Hw+X3dqZwkmIFY
5CIg1JQzceGwShaTiu5QIJSUO3fh43DJr2qsgK
IXhmWHyF5fCjvu/EWe79tz96UIgPeFcf2X1B35
PLwVMqYfVm4OKzZZratPe1rZMThqDnA94PSJjk
m7ypfG07p2gKkN5m7KmVXcx0q6RtlErQlZHtqY
PK3aJzZW6jreqSK+di6/00MuJ7Q4zXhrofly3T
a+9Ke+EvBxx233777a/6Ab3Gn+6iZSGtUzmm6W
Nq4rrMlLjIZt+um5aPcWlfyaSUrI9zLS98JHAM
m04Q9cwocJsVd6l06OuIAl/ZUWsg55cQSWjahn
zBIA71macF2p4at54vx9zbCDnNYDLqNaPJXLnP
d7HSmzeQLo5T1NTn47JpzmY6m6uNz2UL05OFb3
pCUfqDNSR/jCS68qcUodvHlEgAhRpMCVnDZ0fY
y5xyeDGPeTmYU0bX9xPVslkQ3cM2HCRMvuGXnp
XZEwrBF4ghI2uqN5WOyFlC8RRq77ss4LmUrdrx
3FTeXqY7ig6//bo0ZaakvZhnUg5mSUCgDOC2oy
0ON1EV0NZorppp+O13esBsSgpMWjJsslI0fSbQ
vSOpuQqKpTKvOg3OMehX76GdOLqHbTiGm/U/5P
6P3xJVnryvjIL4GULluJzKiuxOEMKfyNgUg/hG
/YT9VW+MpI0uVuGYe6NuPnGU1uyJJCLpnCynEQ
emgfgcEvOm+/ID6JudffBruCQOfpFlqPrJJcjs
H6MkCRiU3wpMO6w2sViic3gTsxfLcN2zd4UcIB
6nxK8vM59EaiQjWWnWresVPim5kcOfPWdxyhgh
bEO1MkkaENLWXMhpWKHceMyIUtEQa3RG7Jh7UJ
mFwqkpOW26OXrfHMeUqhSKXoWPXC4mnQp8o/I0
sDiVHOc5xu3ZlgQ7pHPpLEsVdqYcQ/ROtaNiI3
Rvs9G4eNau8WVUpb/i/Xq52zkAsakhoMBzQ/bO
vxrNQGva6KFCmvMh82RtXSSx5zpRjN6+sZH6EE
mEjUWhQ4BRWOZnZ47Yjge4xhEw+BoEYBcW8Ftj
ABeCIvnDAk6hG8o0R73ND947kFIJPEy1z1qZ8H
/67H2/uf3FPvIfcE0rhezp//tJ9s3O24/8v/7t
Rt9FKfB/J+R1feX0mS89KYCPo7ycuzE/A52S/h
fTTj8Ngg3/opII+THnVeuvyr70Sl4uPvLQilnb
SflyAYbSNM9Ba+290uvb5wxCJzr8IVo30jnKFB
sCMfyXlm1XFR4Ix3FO1pGUCinKj7gwk2kZONCq
0cCRVoVAuE4o6gFRzNGhAv7irtHqJP2xUgGeh3
cOxEHE3DyB5NHfdHbRAdtJ5PpZazsuRepTkENM
OENp1YweHk9SrW13ZayX04BjSXWwT9TCbz/nPh
hBx6ti5lGO1p87R/xbmxRXdHdbGmpi2OlypV4W
2/PpqMAZ2SilChVLaYq5tuucCX7IX0OgztF1c3
c0fGZUQfqzGl3/5Svl012yTdLSMd9jjv5Olnav
SrCTodU/8wwGQ0GQ2op5oxVDJKKIDdHeUSFu6S
aH11nsG26q3DoSUQGK4jh69pjJYj3URiiQF9Fy
sNJDgcvv1JlaCAdvKoPl9e5rOkW7f2lWZmhg20
bqBtsk2IiOACfBQFGYwiS1lnpQnudBKgFfQMjw
Q2RwsirSPTyhrTnMMzeZNNvD/aA2mf6jFbI+cE
iLPK+gSWDastraygl3Um76bN9KGWrzZZ7CVTeL
lSGFQaquupIdYjPkjLYDcW6qLLb2kahgUX3lfX
Z1e+lGdF3O/VFct911qpCSbG0J0c9PVn5+QC5w
muPb29si57DNydI1+Wq+hZubZPbe395KKbHDP3
pRkJAyO7jH5fN4kc771q4AWLDYOrTCRGoCBbK8
bnPSeUaHT77u0GUZp004BKPrjqkQqOBiXJY5oJ
/mfbY+22wEZb7ko87xbOmBVA6OdcwrUcRZsn/J
i/mEFBCNE7b01+ncfAAB7x6+zIB5ksl/VDuF5V
C9E6VFc6KCs9GVT4Pj5aZgV0QdpgZ7WhCT4KtS
q60aqQfeQ2joxRyqKowByma+l0PKLUttDtV7c5
2M2SuHW7fSjh/xbI424ztAVYGU/UssXENZLd69
8JNYNAx1t3ibaQb7A16nJ5w8bnqo5MM3vy4+8h
+kFF0S/c0G2cJOMw0JwVseXLa1ZoePmpU0KYKC
xpZLjbJOrUW5FBrlgctBr0vlXVz5IrDumYKcyh
Clu9KJOZpj6bs0ZvVtRw8U9yol+VE+jF6oAalg
+ZDHSRR5foKkbiiAnCa68swg7XXubNb0wwOkL7
/5Cnzkn0HpH6Fq2W63eoQ5rTopxItpk2JNVQdR
Ak7toZYQPm9NaklW0XaKLtO8i7Oj30FRC49dUQ
cWbO1Q2YVbHJ8PUxvpslTLkSVLlizpWW4nc/n9
/fyyeVs2VygW39xyUZpyxbHBg9rsNLYFeMcrU1
Zjh0djvj9Ef8N6hFCFad2pTJ4ata90JshX0O08
jeuZ1Ear31NBf0cNeykEEcdyOIKGIbaZitQG21
ZruBR4F/xGkJBEQynTNgTj2Bctp5Num6T85cND
xxjnSyrTXtG/aq9xf7CWOihumhiGwps2NXeEiO
an4TPbyB7VVPY6GkOWyVtsYDyH8i0AHNpINF7L
aAQC52nmsuSMYja/wgcFkFFG2MaxO6aLhs0Is4
B+eHllDiB446VUdyGNGsOpckdbZkivJ+Bd2gBY
4Qp2wMnXyrXnIi1EN2pMkKQipDnZkZKgmlhIY8
tnaasklB9R5CGJ+GiYqfGTts+pyGYbSQTth0RZ
hRsWljq0p645VPDCzWR8KPJC2zpuMv65Z2FsLX
0kMZFTSeHs9215iSbkpdWozRUvKtRICfId9S5t
nflVkE+1NHQMRSUQtpkSJSWo57kyxKUJZ+uX+i
yAc7dfHrvsBg6UdbtpzkDImkAll1Yp5R9Coiwk
cQJBkrmByxOJJKvwPlpiCB6CCl9aRyze4al1aG
Zq0CQta0nNpLrkHb3UIuYXBjwDC1QMTvs8vB5E
JyLOOV57arTmH0mS5VVEREREFMWb43zU3ZMH0p
yJwtntviaqNoa2/yliIQLnayveeg4cET8bxkJk
/6O35Epon261esILaqkScy8PukcKDD1CuAE1dC
/WRokRdeemdP3QZrU5iGCsXsCcGIqxHSCydqBR
kck2hAMBg7Gq61SksRbbuAvOrJELeKNRcGak70
5/OKiFafolkznaTKus2bl5zDW5ZrqidbRWbWrG
iBEgZGiZYwTA5Zt16zEJaFGwQenHeEtirocSRR
X1Ze+kGA0xJ/pqF6s04UF+SYCq93VZ3TXDY3ke
c4hoaM8MCzct+Dh1dhdlNZUBCARvtn0bKHE6Ak
NNURnREMjSez4L206uNpoPrKZjUNNoHUI45gqB
GyoRS4FHZsRthmmA8w+02RZ4WtGhmOocMz6C/E
fYcsW1RVs3FMJp3GmgMvFUAAjrmjXvEZSIXPVA
23a7BIoJFlqAYDsoiw9D8yrGIPK6NBL9dCmLrw
qPSH+P9AjySF29OV/e6dEfK6Il7muSGN+Nbcas
kUr/Dm4zAo5Vuo5NFc8RZx3W8+mmT6BLK5Xux5
Dd/YE1hRKmug5DMi1e1jSWkOPj1FUbYypwe0N5
NsKEMCgD44TP5+rrfFqIzx2eiolkZGStSbMlVm
hufMDAdZpJ9rDk2iCofcYcqpIvTdF7tFTK5w6r
U8m4SJtMxZmLZd8Tw6dpt8JrrGbT1cxWzJ2MeN
w+QfpjvsEdihMYa65EaJsNqZkbOH4n4Ha+K3i8
7VbIJhNuVFpDkmJkq+KUxZotQtoaDWexUWUZZj
AYOl8fFCWpIjTUjd1uW7QMhmpzFcueJCtFrqGw
irw4z/lnO46bptfKz0oTRYPLFWcsln2ljDYwGG
UzcOdTgbp3eZB+LkV2DS5XnLdY9pVCXYcQAsfR
V83Y4lt7CYpXVMYkTtgNLlecvlj2lSRgslGWJL
upDV2eMm0vxPgXEMnB4HLFSYz53A7s71CnZdXx
jtbq6qLpMiMInBQXU34pvaCM6v8x45trnh5Lrp
tb8cpXCEusQWh8h2wj7AM/CrS4bkTqW75HaO9d
bbPL//9PGGgVb0pXG8SERGL9FvbeWhyE16iKEK
1JWDWckZ7/JuyvMoVzZfBhqJA24hKwUi16zYLE
GDfdfLC0HzN2J98fpOf+mtPE3q+vqREgVVaWlL
Z5NtokY0bfM1ln16KSWdJLgs+jW1k7VEUxltwD
Fq6AtHFQ+lB/SIzwageF2IqzspWs2or2MIWW1p
/TZC/6YNpo2EgSrKijbRZozGsz8840e3eoxxPk
+jBa8sHX7EWNj4NJVSzanKhDl0LTtiHGv8kmjF
X1VdM0us6DQ3t9pUfW3ngZ+4gUIYtjFTXGwt5a
cbi7LZ9kG405PZNvJ27RrHlsUiyWDFLalxahIv
dK52qm8V1G4oAX9hHhODVmdUGRwt6WrcPzTLBK
uruLchmg9v3YaORTaxOdhG+JcZT9vezZLaaS57
PnQvauQYQT2tHLpxhCbZUQXJfpVbUmrZ8UShq8
pWTkmtUdlznE3x4ag1/OZzcH11btoKCuOpUdLT
QIgi/HynyKCgWcdj4+zu9r5RrO72IuyR3DbZop
1ptpismmmKIwUp7Czd3eIqEU1YXabXjVCUvT5F
fEEpmcpiLirfP/0zuicSdPtqRAM2tVi/emFiPz
4HujYjjJwGXJFybEMNRdnzqnvE8BkaC4ElTKVe
H9N6vC5Pbrbz6Q3KHml8+fFFI7btv4qXbgto0j
LqReC8F0Evy+7Z1rt5fL79l/s+mIL0gpaPTV88
X1e/LrC9Aje1xlyq3eFyiuFn8cq3NM5KITX/Vq
Q0QZRreG4bszcfOC3FncehXbmqw1PNYE33ZYTa
3pZSMWRqP5n+G4D5fy3zM4vC7GLebfqal207WP
I3mNyseG8lsnVulzyu8omg0U3kXCq9XXh384hE
X2rD4MLanttkaVC3QxIZqSFV+yFOEiMPcHKl3p
Kxt50Y4PBd3fV2wPOgRLaocKeqgsNxt8nLG5wj
7UpHN5qBjFcdGChgLMm1daW0DpShdNhUadap5Z
oCKMRq1OSGnF6kZtJJAn2D4bABLuS8KpjzEnBe
1MQDMAInCrhLnxeTgMmaFswY+Gp4ZiBNOlac1y
HH9/mCICpVKM9QRoWp5mm7LGaGq8ZMglHgSQuY
tFmZdWFyb5sFzCTNRQrE5kMy/LwR1Etq4fr+ry
vyvmSk42zZeNQeOOG2xb12bI0vS66TZCQEndzn
ouFmGxCIXK0VxV2jiPnNFS8OKJBDSsuQJEFrAZ
W4YGnRxXsVoAoCktndxoAg3I9JGUF5TSei3sd8
zn5NAtF0xNmMKG75geGTlxOal7/G101d6UJNeS
uaK2nLYeE4y5ClVuO3MueKmiQzRQ9MOeGxDnms
5BDCHMVoU5nHDSvHzEPM4qXIQUpZAKIq9SfUrG
jm1293fn3c2b81kgaHpqyVWNSwYiR7IHflyKWj
P42/ecWy2NgFoRq5fcmHOe3L5bGMhcr5729T0i
PhSjWqzDzg8aRyTixHHicoLt5TA/qE/BTXlNcf
75/P9ICYjrmmKY/5/xafmj1ys0+OUyXvw38LG4
a231GYI8ea78WWR//uyD9Q6mXnSa5jldvSZwEb
VqRt/wKkmA8NtRHDOp1cvf2i2eIa+rtEYb5qYj
4oMnWtsOiZUPP5iVBVe1XVnY7kn6FeWwESnq6n
7CN1ftBsEsnjYYGBLweplt+Oi6dtvaY8otjvDi
gIKkqGkcUiDUXeFa3Rgq8qpbWBqWOivu6iUuz5
cwm7xeUffBUryLgRo3H1g4Sp3j+Vx9QYAEOQ6Z
bEFiEy4tgmaVMG+sJEOHPNgRtjfMaBu2btIHM5
doMMa79VVMl5y5Ujfv/y/ylkuXUzP07yVOj1/y
FPqHdc7bYq0OiGDVKgk6Mm+SmZXa3JgitDq+lO
q6rPsGza5F9Bin3LA/3Ch7v1GOD4VleaCTrsEu
GhtAfelAB6TNvZm6JofsaFwEp+M1wbteNXy+bO
8dLY9FprzKvtJ3LPe0vbx/dS6VPd7t5/6aF+Om
l/4HQjCozkTXll3gqtYJwREognZea0M35rGRuy
kVgk9HGn5M17DOmB9CrywjI/zEH1oRk9Nn0LAD
YLejnlx1e5uUJB4Dt5xUedpUOXlZ+d1bxQHO24
gTvHm3IequWHh19bSgWtsDm7QTT4opW976aFvS
L3PYRsQtrKYDgPO4Y3xVl1zRsKJOSMXRhCrccT
/qzX0Iku1u7RK9z15uiHWewq/2fcIwG37yTjbF
T4Wn2axG7+0JKnBC40ZlmM2Tg4Da1eCIYZvFDL
KgBEYwgArwUAGextFRJDMvXIw2HaKME+hU9NrF
fP/Ki5l0GkxiprJxg3d2sT4Yh26K2Of65Wa3yW
MjOL1Nup10LLOQtpxZDunkHhN287FpKny1zNUy
4KRYZHqyhkonjjJT0TLzqVmcyoU4zw8y+VV8wp
iKXu20TTjDi02JdJm9feNrIcOGDpnymusj2WVH
qdbsvGEXmyGYlQoa9SmDyiRqaVg150UUoAfyrY
HzDm6SJUWeCuSOqs/tCcK+oDYPTl4lleLMzbLr
CZmMpnlOUfsWhBtMJbUsoCBYxqvV4dAzd5IEd0
pBG4HCPZ78qtGVa7ikorV8uRKJkSyXBLwfkhSI
NK3btczdIzgpazzgr5SMywI6N2e6LF0eWQctLD
/U2mAsjIM8yIdcWvmny2KsUfd4ODUAOeBDTApa
9OXg8eLzhZPKFo2CIb/2s03bwlnCNq8HjZTllQ
SQ9GTyDs8URsqyWZntruRdWjJAUTRctqTWHtCd
Ioy3URnC0aJ8P7L3uRncLF4R8Y38+PHjx8KPz5
LXZoi7sRzL3x2/+KsvVItqo+yh09zPbMcihXul
G5gg4FQb4Enzef0QBCH/wYRg6XEqaLfH+xkmSo
gxGZbDDYmGZ0wcPzbuK1Ep+FHIEXHcujebPysx
eJRJ2P5myOd2Z2dhG5PRVsD6By3cFkBbTKAKhd
bthCiVgq04QmmkVfH5S2TBnKTTfL2e9nmXMRlt
BUw/UEpeYfTmuBKq0OriQtuE9wUvVEhF5vOV5i
TnrfVyce4qQLXEKln9cBpElJGCMNkLPSViwJQQ
2cOh9wdclls/ljEZrQvPW8Wcw3gKbJFIdpS60w
RzCbKPnxOQAgCHpYzJaF142aqZ+4UbsFHMJdyy
BTfVxHvohX3eAwtb6HZOsdIYjUMasPdrBNU8Ry
aKynIXBkn27QBUfga+Br8OPwtfg6/B1+BrC77e
mkPtA7CSK3Z2g2ZB634YPtLes1zv5Awkgp2B1P
h/2Hm6uE3oZqyUJPTSozknX711Qy+Qxzd0e6L9
X2vel/jESOmkeNrhy7aZduW4HxdihIfE4kVMeR
V8DnmoJshXeI3Yxyrb0ocLbB86hyQS/PX2sK6H
clW9SkHwvM/yXJqohER10DnzzXxjWdnWBp22UO
AokuIKkTiXCmEskNtO5Nswo83Vw14WY0YAlyCh
Hg23nQo1ZNj2pVkZLgDmjqjbuuLH5pCvvBfZjh
GRyxtx4L9DmS1a2lJ8US7A6TRxUZzksbWsvvcF
MX3jTCP4twz8dj1b58eK4RV94KJQCm21cCG7cU
srOWKur6qsxtWYBbkezEsl2Yq1PtNYyme9ulr/
LQpDstHaiszbtT+IUl7PcU8TYyK99wksh4jvQk
Nr+bgPaYKLvKj0KwC4XbAH2dyjKziGNDDfbSQL
QiitdAmjkhS8EKSNRV5hYTy3lr1/x8yBjLtQ6N
G6bqy1xg4DojM3ogdKdPBEnwp1W56dx80G7HQo
UZF1GpaS0NFSEGDiEpki8+KLF+0qNKu0+IssLC
dDWXReG1cXl1kY6ITA4W0pBoc2DhbntEg7mGpz
Jm3eeyscuul8sv1paXLddJ82tcEDRkQSRjNVYU
05DYG8VSSWigA1w4lZeKW0fZEKta/rWQ5nd1/l
fNOvs5VGdWGf5gjdEYuZTZu9s3D2H2jjtGCFkn
Pxesls/vVVqbOC8SeBGtr6aIs+pWlDhXbNbSUW
EozJ4nuD16vUzuaSplieOfNzI0NS1s1MyrW2m9
5FIS9HFjw6F9v2lsmU10v47pt9v17+nHKKybvJ
ENI+uxiHTrkhbmjrqe2WRQCrpHBEx2iKk9BPzM
yd2en5MvO6GC6rXJRRX+ULnqRUbi70psz91p8m
9OY+S7hW+ZA6PoYLIUyP0ziZgRicuxGLaI1vZb
A8t0Omzjc9yVk0piX53rl0Pv1TO9gaMeyHQ3uo
B54E85zlFO7FJXN50hDrqeuKIi+bugzC5ZP/ZQ
27+sM3sNUKr9i+RpTo3fuvIj254USHC7ORkqj0
UjGot3OJ1zt0gwkL5xFauLUepRJSWeZnbHkuQw
5d3EisFzCd8Xzy3321o+PFWx8WvyyDP0+e4KnS
fABWsE4RU6u9jDLHEj7bHoVKqliozMcee3Z++W
TEOh9dvE+lIsRxm2YaZ73QM6VVVCtUFEtmrXM0
qb5w6na55deGVgwNymFS2EuVR0aVGTuGQe3U/X
OHOogUn5ROXbnUEGkQovURIAhBCEKQIqK03iZ1
rtZUYIicxHC+JmljxwXO9QMxPQ3wBmg86qzSjd
F4xiSHXBitGZQfRBE2mMwmyRqOerLhT/a5cCOE
xGMdfLFqLYJI65yTpVI2hNAbETLvHYvU9141if
fqsBF21G/iqM/WWv3z93iFAAhOSLGURkEme/1o
le7Ow5VGHOBoddo8LSH3D1C1sdUB18sxymcSxu
8uhpFnx2MEqZ5eSPwyxFzRxRP/dVXIFhPDUsmR
j7iIq12zrQB2ayZjntFwJ088n3xqBCkbglPJAs
H7QKhI4GGhPaZSCpzQSycsKptU67HYdJ+sZ3XZ
ngVAUwuup5YLNpxyxsUt6NaxiczuyqqIMVphCw
uva4VIK+xZ+OTRR3JJWZAwZ+6pwgaaV1ZYlVoj
xyyhZb4EftSmoMOAIWiUVjjO//y5wBdvgOtdUv
9UwdUr+D6eknOsYC4OCfdEXY+svmDjxJbldliT
4TsNJwKOK5+J4BHjqh5rRRIkOA2FuingfTDmn1
ptvMFyhl1XhmytIScyLs94gFO/IkCIEAECGoQc
52yG0R81IJCHh+eVwPye7BtgNUoHtm19cRWj03
yOBDkRWN6P3ud6+Fv56MD1xUfYHUFQUO/1sNV8
vjC/D4JOIbuYLDoV8dKbztYg0LupLxYnH5ye1j
x46YYH+ckyUPHNYIB15DaFBMrjya6Ez0xCUb+a
G/v/9fIE69ojZLZXgb8LX/JbJmWqR6BTs6TD59
/68Mlf/f4znTJG2Hjo8BwGDh9EP3E53TwbaboH
rXwO39OXfYtfrY/G/GxUgU10Dp8HNkf3Vk8s70
aa7rHWNYfv97cmFs+3bHA4j7BpzOVH/YsXCdMZ
khqEo1atZv6uTdmf3P+8dmin89r6p9inuYcYRS
fxE+05duHo73/7nMIIG626fhXrX67oUtWqFduz
G7uxlGf9R604wWx1Ilp1XWvL5/kpPWJaee21Vf
+xe9qs/yMg261wHt73s+BL/aVpKb/Z6OU7xvsX
4oCqu7Z/jfGYjBvXNz6FD/1Q8TbY4KdveBkGDD
d4fFGONGS4QvKL8kvJw2Bl+ew+9wlyfAmU8cCk
MRBlIrAcL4ANjbTtsIoJXCHMXdn//F/so9w902
38xdwNcJ1a/Ml/IIA/9KG7r9F9SPTwYWeHXtRS
HBLYqdwkju97eraVsl53PaTNx89oKs+B5MSJi7
HyKYD5EsjubASI6b6EYIH6iXoM/qxK+nsr6nOb
UKkc3d7Y9Ydnqjx7bYHVryBo792lrDaDW3g/Ic
KZFHMQZYuDZjcVfQvCkppet4NzeX0vOAp5PnZ3
SKwaVdakRXrYvs1VVqv3pHLWuiGyKK4KkQlzOE
cglvOpNweTkaAnz3Qn9SIEXIedTfnezjgaYsX7
Z6rBEtVC0zR6UbbeLAqowZgxgAIEKGADqD3F8E
F7cNTuPjxe+wF4eJv7x3M5//A212N3Pp/E7w4q
4UrMLfCSPXF0u+imauxohMGZCndWdAoCdqXro+
vE0VQfb3RnD29zt8W1AlwJc1b1KpzS4cgN8miq
jz3C2cPb3LwZ/B5coQqjN1jj56sgWOU+d7jywV
wBZpRkyLJiQbjoLDMJIcfgZObpqgL/uako3yRl
dLl9Eyu2jb81RPOFpF3y/UsYuDZhehH4Uacakd
nGH0JBwB3wwkT/gwSwMj5lOOK9w0XBRwnnjXwO
DuL7pbkKNgAJiJ3nzZO/4D8jUlBVhVOZAFGKYP
Nsj3e/s48KqgBYVadfQ8J5e/foL/wxPfz02lMV
fuZDPiJUlC533w9wyWJfsvtC3iAHBVALM4476x
d+GKS/N50utglKsRTZ6P2OSSwa8i7sdEWyfImT
R1p4JEezfyxpwz/iZ2vuD7Dfp94zd4BGvTAlOL
WGM32alS84OxjVDso3Dofj/fEE32w0WoPZFAcO
YoST8uANEQ9F45law+RSi2x4rc68XO6D8I+kPl
9yy+dK65hVYiUJHSJeQl/jDDkifTIpHG3m77ns
AuhmCxN1aqf4aODFqNbs6duLOQ5kfXBHnLRJDC
5/YrE8r3w1Uj/izaF1jN52V+lGtlauX+PsfEQg
VKvV5nrHEt1tTcMiAiJaEQuuemMoyOJi0JX+yX
M3nHeIEV9yr/wnbcNGPopt1wiU0Mg0Wp+/6N73
c5l1zIrlPyeM2VAzWOMM+atrvaHVbkCuSnNcVg
zEgaHZIUu8d6IYNgcywdWUserkeDme1Od72e2t
cJ4gvissS0THscJf8lvj8Nht1lzbc0kT23Utdb
d+E3EooM1WNtwQCKKUt4dyC7hZnmD/S4IJ9n+q
H/3YrA0jMZa9EkOb4bxBqDyOUmuvyNvX0VTYqy
SH08l0frnXSIbjMM4hEVVpCfn1TtJcy/KDNuEg
O8oayRrH0FBCeEzhUrUgykGs75TVYhfy1phiVb
dzTtEakFXt+ER3C/uhzE+g3R9abpAchO5cc/kN
GecUo9qrzsM05mdne6R6suRZT0jpb7JCUflisV
y1cLn97p/0IooQpXgK9bmd/aR4LiZFsgqmVUeM
8SxM/JzUigkTtaOrczKxclIr6YcRusGCIY5ykn
I/BnDO5nlMwcX4yK9+gza9at+KFhpQ0EBd0FTk
z9wfB17Gop9nVJYvBkHOS5zDOM9RYLxFJwZmHx
H0FYln/rkLQ7nWGQjFuUS1yrkcZhmXQ4d28TDK
fPCXV0YH4yjr/UmEDHee6rrpWlJTUKlLt6zVoP
Q9n10rlQiEd4T2JKeDuRKVxRMKxROSY3RxXrur
YD+Knm3GeAoTnh5XeuPp4ljNxykTImTiCKJMez
qYcyNKJNgUr2c4CW9iTAGnlqJvBJgquht8CKJm
qnHeoqtgB/Z7vco8tfjSsiSKkqS8a5VbgsphVM
AURMDMFoId6/DMklqWi6SRTh0qwzAuq9bIkY/Z
aphqnNfpKthRk2e8EWLNk9NUxbL7WKr50EupMk
al6YnAHo8MN3C2scRwUEE5HzH1j+RlBEbJl2qU
KKPEJTvWP3RmEGQLrpVLa3ItTp32NE3M4fmVzB
IOMhpfcb5QE4atftQXeSQUi0mtkKLohKoV1O8r
em+fxq4reJ406koJpnuO9QUgOtmC8MPYEQWMHv
AC+NiDZ4wuabHeXUBE25z8+OB194ZhzFIG/ksx
h8tkYGpZ6s3QoKliGqIXBE9vrwDgXE1ry5ACXu
HVhGD3ZF0nknJaRdRV3uPom5LhD/V4l1CRI/3h
gczwdATNyxsyVEwZo1FiFLrPncpdBBC54B7Qch
nLVZrAbGlFXAaosS+BKL1z42iC/WHCsNfOonGa
G5FqBsPz7iaVJbhCto6Bs/QyGBoFP+66yX81Oi
E/NtvvO41G4aquFUQTqOI1ugIAKgAcMNifT1do
VBGrv6chQsOo65MJuNJa1gV5P3op7M7QWbh07p
BNF+8d/2POkofKb/92BKePPmKQDLMWGukSTN46
nXXM46jDnARl1F5No1yGWpZNSuWJvGqFGhlLRs
R/fyEkQGaDeWGXHSvO6kORdOkfwLWsjIxRLgfp
7EdCcvnWcFMacduaWfuJalF09/YzXcz9x8Aj6s
C2rCT5WeZeTVphSIUgUTsb8NqbsR2+emWRrxlQ
JKKgb2tKC0cc1spESUTB51jC/B2lWJid8MOhbM
eTDQlNaZlqfwVBDqZE7bixmAZ7XoVx1TXuswqx
kANjoRiywQbZkJ3SPTsiC/iOdJi3a4w+qil7hF
t28TJD3rmhZjVbRuPOvMlmH2qVSrt6UsToUO5N
yLaThS4fIUYqFr7ORJ3cJZ1yHOfywFNmSNvZc0
wzN55V+bN8uTjdEHXyfvCUPXC3SXw2b9NePGV0
oKfsETl3r4sa3erJ9Q4JkGPUCcWQAzZFObB793
s6YjtDNs08iwv8455XnxaS5Bzh3qOj16muZwvd
s/iz9NdwjlTkfwcWPXHgiSXLPaWCUQNm8gndOw
IagatWXi1EAFwWvZfgMQUpci+QLXM0ek1WVT3f
0PhUHhbKiKiTP8dM2Wz17M7g4i74MNC4xO4IJA
rQVCSiTj78M276OFeVgyvcMtzns75ZAhWQq2dA
OoW0+2p/iNDNeERGAvkQ5dO1HFch/UOiFhzSKS
W9VuMP/aNELZ73ZtwUB27GrzPjczwxF6dtpF8R
K8PGM3o8xq2bXI2zC/yYqAW3FjfFw2Gxm9PLDI
6VGSOBNKg28llRWpOa0CXSxruVyKYhiL7VlKZ0
o+JnThsREaX55Yx0unUL/RpBNQXSuYyIwh6US0
4Xry3O0QCBZ6Km9f2oKhEMOz98e6N7X8QeYivd
kF7CuPwr9nRFRNmLIlDVcBlFs10yIiIKvrWUyx
YfOJmvVQtdxzc3YgwydaZZZb5pJptm6jtrHDHZ
b+olxymGZmpaHYYRhiUQrIkgMK/oZq7AzBGAT7
5nTjeMU8ithC+YiuTztMWihVh0dLAfetNW1Dd4
IyX0Vr4dv1DY8jvNCqGAzRmm9NMDnJb9JdJ66w
2F9WHaihyGFzWzcu3PTI7ChAfKK7QZBgi/cLAn
jRXFhEenECQNy0oyzTFXYuaCuuY+98ZYjVVgaA
dLTUqboppMFWeaQ32LV6pwTrjlmSlsOBtVEFTV
Z+kfgfWt8VpOKpP0M2YuaHVk2ZQwHzGGNg9WjZ
Cq7kx6ibnVr2mOOR0zFzT9t6+9MON5mY9Kc9zC
DV1MG6113ua5CxJb70YfeduNbnSDG/K6l2d3jM
mq+XOh85Tietll7bz3VU6bf9ROpv+GCY53cdsO
glNFRh6tXXN5bLDsyt+0n2Fbqt/jLtVVnpD5Te
B9cdEfGlqqlmWI0xi0SFuk0w+BG3b2233FsVjM
j5juoaM1MsNBJV2WdrbYRn2NImt73T3qYYkdEc
Nr0pmHnv4DRmDQWoeFyhIN7+3Y4z2Rx27v2Ek6
eZsQnQiMrPD8IiRC3fnsoZbuWUAbHzlA7il3or
tf1bWtaaLI2jKz7laVELIDbRMczp/gm4gSURxE
1SpLY+bz8WG/x+aPznfmeYTXeF/zWmPKmWnmWl
acK/qHmwOuOUYsTav7Ue2EF5TNlfVrghNbqfvt
dhJeiyhfiNKyV1B0UxzmJKNZcfwlzd5FnVy6rn
AZf+iyZlBnHN6bVray9+HSLA9zjQsqeRkiVEeb
tIrMlKIrLnvkazBIQoVsShQUvHLJASLI7WnFcK
p97IfaqTBGRH8fl0KwIiTIBBR47ZY2R0wQn1rR
VSP9IgS+VnYaeyiV0ZDpI1e4KLZbc1XtclOQHq
lrmq1hrWcf4rZQeDM8ZmybULG/tt5LUjpN0Oyc
JINrFeT5x4DDPqw805XA1GZrunPTY3Lok5S1S7
NLAt+/ni/6jX/eiJQ7v5T5DwuLDJVak+wzWQaE
6nExo1pPzladZPB+9h09vcXV+6qScTp2LhGzmM
pMgJTo6eOX0KyOVV8S3KYNOwt+POaUezFFhxaA
xjQE+km6O3MpG5zZtKnFyZitzh3s7XkGfmIrMY
V3RZJTxbQcgfHVgE1eNMIOFVuqLGi4Jj/ZvO/L
o7u69+DOrcGHiSMdGruVeM+nvYysXdo0AYC5pK
tAxSfvYzpWcm4dytlvEWkzDe0glWG58+afl5bL
4CmW9+XwCV+3WyWQNtlEkxtddUgU+Yoz6pLtfw
1VNICk0kE3/kJNzj0zay2LzTgurfUKt8zBlqOc
ENydJYRpvFZp3FovKk09X6qwaTX6YtOym81+4X
q0ATreUwWjdlqwYQi6lyjFLuIACwKGUhEm7h9o
QyJT7+yk/CH1ps5CO59gIvmmwrhjHqSoUIh60c
yoYa4WHm/fGZ512bQmOR80DRGEYmnkwuTE8Alm
w14e7hgWDRFHO/mf6tiHcT4hDrhqW+o0+oz7Q5
Zf0WhpDtlG/4JRb+y/jnY0fOnQbA2BXuFiXAlI
Ymtpnr/UCprEYMMby03NMmW9VI2XnXReXXCqbg
rzWBChQBBNI6Jwp9qoSy1+eO2FzNOFK4bSasR0
CFHM7pnIHrK2srG6qArZCKRHzD4VkaE8PAV5Zt
rYNBQ3Ri1dlcM8rEZpGXaYApVd6DClW+Z4Vfzn
Rkw5T7z7ZDHT0Vsmq1BcYp5fkhobTnZIpWDNtF
HbQmrE88Gh2STOmRW26GgccyVqpaQ2oYO27ahs
IsqKOimljXPQpR+PeOEchOCa3mqV4QKz6dJcjJ
SfC0mGyk2Te57hOsgck4C4fapd7HnOZeuJNfBM
HdGlOOeFiU5KIygzGwdrSySnCoylEseEIq00Xe
pf9YzXEq6dgElAu0ZDDtQeN08CJ5MjsVAsV3L5
zEWbLe5vF3Lpha/UQdvbbGF4szpj4lU42BWE7S
WfXyJmcNiEqCBgNlnOlezS7skU1xLCvYPeYnWI
RQazzwKh0M+FLbosvM3fMoPBYgy+KwTxWe0Tmb
vkXoZ1TCqTXt67RuhBt4sdubcE/biU4wcs9wx2
cy13Yk6eZvIUEOe61rKUPgoMjhjrKqF9VQg+ln
WK0oN40Ul6dNu+xZj4UcnO4n6v+BPfYc1LYU38
UoEFH0JU5+67mtxYO7HGsTYHgQoQjBetRKFn7b
Aw2gro2pD9wuttqyRQYoX5Hn1GppfWmHEXNjWl
HfGq1G+dAdN1rlnnmCThTXnJYMtHM6DGAi6wp5
lF2wJ2XFwrrRyFM2wYAkxZ6E2zJ36pJQMOQiDE
lkkxqTkRXxsvG6JuOIOJC2nIHk2w0BO17BDahq
JQOnMqDZCs0KxpvLj2dhWjUN+REt4fXxentxOh
682hPr2Rmf1ciBtKF7pM4ql2PqjU3JpdK3bOCH
JhLVAY9xHP5OE+zwXpFwjmuFKJNwHX8uSG08eP
3usQLhrjIUQHe0O9QaIZ/1Kaw6XxjWvoDU6UVi
qfd22gQEGSO2RR96jJeSd484OfTPrrPe29W7Ps
8vaRBAmri5ukCJeapkmbn2WvM8zLo9It60aPnA
ZP667CGYtRJtLRl5vn5eh0e/xUET/7orcHHKF1
RvJjlDT1hwtMzvi7fWm8uDllGlVfr2i2wsTRTz
tk/Wct9KyWcbXSlr6MMaxfS4/dMZjdenzIbXcs
DxMMwoj+tgvbtH+GDN2wQWsVGNIIdWWVsjdeag
xHEwaOTSuGkvmmjkZkCZ8JnjVG9n3bHpyvTOhQ
QabqkQsxOqQ1OuXK1VqiDn2m26mheWsbDo5h40
C2ljWR7Uz2tWG+42BMUPNIqJq0uKu4LiRnWteO
ZJl5N1v4/+d+yuDnTfWZQTzKDZToV1AkHLHIgv
WwJNetq6q50KpqvzFWyLckJlI+VLhpIZllZdXa
c3XRl65rHQ0pbbjIPtK5CLGUc2uSJuLFeheX02
E5lRT853qcLwY35H1h00Q5VJxQIdNqMcpyzxGd
0+sWlhFpkNWFXlx5vIZfsitRe4vES0w5YGq8Vt
stkCsFq3N1KRWpUmjIhHOiaqAF4eJDEbT40zs5
OcDEWrzGQEFQGBOXI+gOeYW/L723lcwW000jWd
xOpnPUfQ+yyX5G5ZaK8G/MCl9oB+viFlnxgRgb
zxB5RtOVLnvkBrIiltL3ODlgl30YIZ+UfTIJrN
Oup+9M66jqXahbAV9SEUIUJSWQKqUfBq02Au8E
1TtBhGChNwsEtgSS0CpIZPkoTwXNJ9hKOD8yk6
SQXpmyLQ1Y63o+q1QF5OAqO0iuMjKPXLsZscwV
Ua3gco6zX5ZrXWuhCiu4fOGYdSBEuKSpUrY35K
ftzSbLNxvatlSoimqmrGIpqtVjLS0TvENQhsuZ
V0HV4pyyqlCzmFmpogKtDrW3/z/513Srw/5LPp
C0kiTpsvzsuO7hZu5J6vzSjnJcTpun3riO+Zi4
1qF5EqFUfaNmM1hsitJevQjhzIJl7G4TLdi72j
xJGQEpwg2jvS1jVB1ZqjaKh3jPXr0cTyZ9GyxR
Sh6y3IyDattPr9K6t+HxOp+M26V2X0e+y66uej
KRb/jjt9DepBaZx82V1zls1fWbJxdV2ZscVBn6
HCbO6C2jHrxga0Y0ozZaRdoGIJnUpyq8Vqm2CD
lfOc6Lj2z1R6Btx81udCLiHKyaiijuo//mULmP
g/HduFI5C3JzxQ97iqSBatbhPrV1o3x8xITIE8
ORzOo/Tiiclii+qhMeoCuLw2UxamI8FJpc6RJE
lFv1mgixXsWyc8/rJgEAzh/zXlKLJSXaztVxzs
l2vucwo2f7lnEbmxCR+qZtPOLWGplaR9HxbCLc
NzZAQXd2GPR59d1xicdJkSu1EdFqMxo+dCDlkD
qW3EalyupYnYxrOBkgOHJfgI3xQWU0nbSsTqnh
4L/3lyGrTyfSWQWnwMWmYm515VJRBwqJvZgq6U
hUO/wT9t7BGHbiYtfthD7PgqZNYuXHr+2DJ2OL
FAhrTE6dX87twGM9wxfyHBzwDdsWLdYjRM1DBA
fWOMrNilVMPup+ToXUtA2NoLK2RFUR7TnDfYqK
i6ke5sPOc+TORM25WlOi+8xmXg1FpQAQU0qFSt
MMV42ljc5jcdNyMao2Z3zRKHns8eXEuk64zPvT
0GCxlVsqeSQhFtWwHB46qwgIHova52JpsCmBRi
Td5INNasgVRWGStKb3WfHEp03ywZ+bwqZMGZ/K
6wKWju+qh8WQxeeQhInmh073WN4ULjufsu/PCs
IFUEedaDfn8CkMRNQmm3JsomeJS0OhgWheSMKf
zw6js5Mz84EpnMzgmPEu00slp1LYWi6K0rIkKx
d+ut1CT6zrXFD1KaspP2LqYLZAjHftrDGC9ROP
CMFe3lMxBYyEVP95MKs2UkAx5wQaFg1MQl43VK
Ces621AbmqWkJorB1osPNDIHlem0QiEWx2jQEN
o/OypDi/MMZjGKnpFbN/tuPN1+3pm1E9W333Yp
ux6enJ3obA3wrsmeBogDhP8U6oS9yFHwDlicn7
/ZQ8Yv7VrSpZPeRhyXrUrwOdOAC9YbC433ctvY
jBUbSR8ZTPOZMvJzlU4Dhcu9JdURdsVEs9LoQk
NPyWKd0sogi64luhQUjAah4bJJcyPG8LBqmz9R
H+RRtWeFXDGh3yycktX7mXIGiUIrFhiZbhRGKv
uYEmyStmf5LpV7hTnvI02t1I6DG0jtzJ2OBABZ
dFPb/uV7lFvnLe+6aAV2IrREDcC5J6CDCu/ThA
cRtZ5w3r2rthf6XQHt8+bDQ6tnkl0wap6BmfLd
U7+HIp/xWeyAoNWNIbtN9ASh1/I1U73XymxiAm
hKmRY96FWqjKqs1GAjNmvCBx9X4fdEv2MZyVUC
CQB722wrlwaos6M+qjtYGZnq86nt5FilMFtCIp
mu6yyBt6CH10o84PEEuz6eWplZC5v5ux0mFrMv
Li2cX7cV6RiZ8AnZ6FMt8X7kEVpTX72YP5Fi5i
lF9CtnNTWzNvfFk1n8jq1LBSEidLTuo9IcHc55
2RBCb7qpf03VZ9il/VVIW+qatP8SvqYBkfwfJc
QWsOTEbsyIEzzuyW2KKsK5uNT9DCnKH4KUy2eH
SFpDdnkjVtgTqUlVVEHXEuddCJNgc1M9SYK2Db
/CIjZ865MLLaonwdD64DDTLNcyLlm0QR3qEm5b
CAeCt/Fv4s/PmySIrlz4a9dfQlr527Vcbxspou
4DZV9fFVOAiXWPODQWfvWuXZ/7dKwWYZAfGqVP
qIZnIt7sfvlGYzydKm9AGfABBE8Mou1ObeE7Za
iL3/ES/V+jTQiD4Jc7o+jmcSgtyLXHLL+14KRr
IACkD1v4C7POjN3QU41BpgNku/smzQiMqgnC19
2f+07syv636XKE3N3VoKQNgX2Pfw+pZQjNFX4l
qioDWw+Pyq7sSUfqpSeyITY+J6VkuBNGBRflho
ec+xeHbGbMMEuiQBjpqvYryUyb1mwmBYOo1Z1S
kjU6qBvFZSiS6zBV5hUS3Znu0BS2wKlof0RZhS
rLcsCUeQvT3E7ZR96t1SBWwLrqebsq4dMXq/gi
1riW7Sw02hD0mhD1liDF1Y+dQek2AsGM3Qi4g6
EaeFTwMLMWPKO7LwEyWQH39+/CSFLUOoQt6Ci1
WMUmLdzf1t5UgbqaADzwpG9eZJwv3a/p5klIXR
EAvRdD0qMgpd5MOY9MSejlfU782cT6HrhmUma8
R1Mb48o7mmPDXkHEzRDF/eJP+cP0OzAe+6rUqZ
o804EI/oTNb+xudm9MzUA+DIRtZ8hmPwcdEjfj
ZELGCKGVJcjgpe9IjO3xQlWgcZrXZILJeDQb/O
uv8yATAVsTRuhq8peB4Iml2J5LqOy31RtgrZYe
rFePLDOTyliCBA7tfQqFrTc2QVOwWyd7oIIP3S
EeZWL49XWxelty0HYYYKx7AdpyWZckHm8/QKxd
gfpwp5wsp7G+Zzj6rqMO5sDx+Fh584sqaNakZm
mhxO/Pwfi81qhgwYq1q9eAmRP1t/cLA8qaMcbE
ycjAiG7EjxrNtUXL5HUJ9BSyJYkkR7pMLiEOaE
BW1Rs8H89r936j58876XIkNgxUAeT7HpoJP6tt
abT87BCnBkr5BufaAPTg5el9v0e86JIZ0Y/ANm
SUh6AxGB+elSitRAGLRZdjqGHPB0DelESQxYL0
olEwt3a001NAb0rAP3CcRJF2jACrGQBaMgGmIh
Wo8pauWP1vU/UJqTfYTxpoTTtUuFTpKraHL445
/VrJXTF9cFfOm9Uuc0uGRD81ak00rnRyL2eD4k
uVYusE4OneIiXRWgH7HIT3NmVm2ZToWRrmp+BH
sxnHKTZIl1KDRnRrp2nOgRaNUNegWna5fVD4ZS
lOlE91mHIufggGiIhWwYBTEQmy0WL3anWW/p19
s50s3Q7QwrioxmjlUl8vVNSlqv8T16NSaR0NRT
mpp0sgdmg1VMHwZRbLePc5JEHrzpYnrQK+zLFM
NHdMhjw3UV0zpKY3Wm18pE/rmKZPqXeMK75TFH
U5HijauYjV7aDZ1j9SWR720rq7z7/FEwkXfj6V
TVYWFDbAZ0/s0X+sv5Z2G4j8Pf/Pfmt4y9Jb4r
9xK/mf6y43dHBvs4/M1F6lTjFYw/e0PmN/NFKo
l+CaN9HP5mluMYw2E4OgQtOIHHcZ1kJzYy8M8I
iuF4XlQta/GNSWCBHbVls0UIKhfyxU9BtYOf8v
Jdz2+FcdSqG5SVdliZVAlRscEASf57d0h8BZlL
2gJcKe4G7WaLYZw+RC3lYGk33zJSdd6XbrB20H
27UoZicO4KFyC24G7SRwWJQECek/CfJ6R047vQ
hhBs8ZdOvZm1gKkercTJmbOHCzLIMAxaqUmXA1
lJp/GdAGmslkL9dvEzim6QYoGPkw/JrHMOy/Ht
gZUQW04ZFgPknZTjuavK0s0pdVoJvJ4Td5i4HU
nuBmCjx8DGKWBVxRFAMpMdAUSQjysrnCtsIn/u
+9kfzltU/bHaVx2IZQrr1c4Mk+avjT93GKZx7O
mq+Y5RbSY/FOF2u/fFeUun8Uhf/tA38Amddlgy
WZyBSMQiRSx72NpFm7+TCMaCdDRdwPzAmqup6Q
ynswUBTHxCzwEZqiVbcblUyBdzyUS6BiCQvAVC
I0izFTgrbxujKC6rzFaQGTOayaIxabJ4P7US/o
34p6emzHpHnFF9Hvl8IZdJpzN7W8mUTniYqpOJ
ahUiNY7/R6goKnBwUqQznMcWSmVSiURljAHg8l
bT0rx5IJStKyBZDCM54kDJSlUSw+iiNegUbF2s
YhKQMv1tzOcus6Nk24Td0Xg6mYei/DgMC7EJSC
mp6UyY4pB1wUbyy/+9qd9uNsR8KoOD1d33yFSt
yeBVNj48JwuUrydgjgRrCBy8uhSc5uj7+kLlfN
88CyY8+8lZSRpzet04QmjiSZjj8OFsQ8xVBqMF
zk1WqNn6w6EzzSPho+3/i/7pRDJTtHsb+r0W0a
+SiNIg1v1QW9c+dXwLMPBMw9S2C/3/5gx9/SYd
909P2xSp/P9EUjPrjeLFwVb694aZz67XSd8f4i
K4euE29zYRj0wHkusMMsvHfqvdrOj4+Z8unI3f
DxiEhuzrWeYq293qJuDL2uZV3bC8wPFzlEMJQu
bDCxmfUlFD/epxC/aO8lRTIInVSpd7bhxa6lxq
7W8sMyLYemHe+23ncSmS5+DiwfAlFl0FSzd1GY
CekI7M//6jkQuaJjOFl5Zv/Z8fjV52RO+/Mokf
pNBhuxUEw4MhlyTE427gCFrQjmgHGp/+x38hS6
9yBohPmDeBhJC/lQsl8pdi8gcOtOF7MGTv89pi
uz88BK8LoStbNAHla4nsf9hy55Xp3jN5n06ypo
XT/Z6QlIJHlJzGLoJ0r0HIl662nkz0pmPgASZg
+FT2kgCPoIrVxEkxMaoa1Ob8FJ8sJr4A8421e7
phS73VJOHn9tG4CVV32wtRYmEC5jTZBqosBYkg
HlIjG506vRS2xkC8obrgSSH2i72g9NGz2gXcSM
Ek4fHLGHSA4tUXB+l1e5oR0KsKxN1g5AW6bB8g
OrFCp9X+s2YL50RJ1m238t8YCsXyECgLxvXRBz
LcHvIJ4r0WlM/lClCzgyYxbwRjwCbERLFgA4HO
s8FPeTp2s+n8ZJhG/XvooN+sgPSS11L0Q92xzx
C8bruBysrvZ69ppXGVK6KYarwlGYJQKG86JtEd
6+FpvVqnkQtZDJoCosMRGXylI9SNpKvOveT4Lb
oAwidYz4+i0NdAgCeCbPmb2/dHbHXnWuB3gHR9
M+yPZ+7xSpiT5ynK7ZFgZnSVTOeL+mz/W28AUI
TF6vQlcId4kxzneR+7SQbhBi/xEMy0tOznI4iC
Ob+O0fZgtk3idsNunNvowZBm2DHict62ahF91q
3dio5pJzo6RBbYGh+mHGNcCpYU588KTu8N8ANJ
whVtmuZGgyExhiml1UaQWO0ZZXrVr9Md6q9tGy
8rr2+nqlaEsbUGi0agO+B/zmu37FkIKg3byHnH
/HTUNvl5BrNjPdPGx4fLroJZkzlXEwpbstyFbs
NzsDu2PJ1QMWozsolb1Go0xMeLUHlVexOZYd4c
JVECjUahUL3AwI1ziYx/vFYWzi34n8Yf5n0e6b
ASHuzCJpBQrvvCgxM0ammR1qJkQM5GfGfoMD9F
h0cm/TAwE1YghWO80xuwGgZXPDiP1CqLC6d2Zz
AIbPs/XtZqNZIMrZCxcdMZDGZ7y/dHxGViM0iw
4VYSmHpRO5vlBXBJAB2j0GW5IB3yEDNHqAAM4E
wybIE3eoC8V5Zj3M0ZnRxq3WZwgXA/NieIkMkS
icaAhrq56iZXzb2H3vLzeLSajlNnBjTU1s3QKc
n9uru12lAok2kMaKjLm8EEk67VzBwM6NT9zWAK
lHVct8Ed5icYDNSpLZxlmVBny2Ps6CE0BurUKc
6wTLB1l3YdV/kqDQbqER1ksMEGP7Vtn+zYWb6t
7mdl//WD3ymJ8QdBcDPJmr+bf+wH9gD6f4g3X/
+ilv9jw5+8av2J6OdrVfI7zI9bpn+W/Tu+n5mu
4uTQ7dmE0Ze653WQJ5s2e1bcnQ5XnJhArsRbpr
37iqL7Q3iwx+s9c5XGJE4myiH730aZPyEPGhSM
AfC7K8nkPQW4erf87JfwnJkwWxOrhBaEjyE/wu
7ozFanJ/IzWSCzIPXFqk2cXbVoMX3A4kXuAmrh
4bfhgFqx56Q/x6RzMyPWlalTR+ZvhQSaKUA7ld
GkwvO+iNJ8GHcDU6EKDflgttuVQaDc3khWiDt+
AkOlkxftUzK4qPW7RBr3nU6vm+lRBcQjnhekFO
mHwCmiTlcu77itgjEdVTMhG455qql3IKWmvdsm
JWffiVMio6HltHbiy77uuNVOUWApL56jhaxlRx
wfmGgVBMKTuHoMPzBMn+NS0nHrYduC75DoukFb
jVeyVVxJuZtWPiMBDjeMoHe0TNTsCm0H1aXH1n
RuHcboayldC48fu2Rm/XvFAF8a7DTTN8MAv6xb
jrtv71pXlm6xmNbBCoYHV7b9pZIs8bQpm9pJ0r
c3IYAVWnWYFYegd7fonMAzjY6jh8cL1TyIRRm0
1azakQMOxWNbPWvfSYxcioyawe2gra085IXcNF
1LaCP1ARIk4ZmG/Sg9zYtdunvXRMpszFQk9Tu8
IAti0/br9vKqz+CnOIOz9adSoFXWPhU54srURI
Wcs71SYbZtRY2hY5bmqrTCjD9FHfVPDxcKnW93
mc7yC8guN2Pb+BCLp351vNgYDcCJkykR+a1AU2
o8hWSnSbMiayWcmDwlXrdod+PtV+bALZ5dNRFF
DIb/yUNiaonu289gsOJYKjSpUKFcufK9S5VPCD
20RA9veydiFdm+57StvTa9b+UugUB5KQPrSEna
x6dlfkBLMzZKIp3Q8mS1KVV9xmtYvVXVTeoF61
mqQs20F5JvIyYIlclysAamKrSejVpiWgYKIt7A
6kHKQtNW+EV0DKpoQkm4fVmmdhNqwzHgI0tRjD
CDSqiDeVBfHKECMIArQstS49cP5FH0HtdkyEs1
8XrSl9OOeZLk4RMwPBg0tMy89peg+agu/0z9pW
k6nSafgjqjZeb1RFWbrI03GYsDrRleg1TV1VwI
w5J0NNx1B1pmXrdU1bW9sNPIcHtTyTPEPbzWqW
qjDUaR8rW8gcihA60ZXh9VtckW57F6LQZYxxpK
Zl5T5XNS8PlU+FxvClMon+j7n+b22XWcxzUukI
3pzDzkER28NjIFQzwiiga6hI9aRNDpFDnfGzF3
xXk9UiC1V9phRn1Syvra+/hq05sKBillfcVdnL
eFYoVFJ6bWsZkcTVBrqgJ5Coy+T+nrMPn9su70
uXfrI/Ldzs/5VC17xzohlQhYDAnj1D0FBQ+niw
muoJRVSsTj4bwQiQU6HLhIMTKhJ9nR4jwsPDxB
d2kA3rCehUrOi0vSyyuJounx5+Kf1DC+pTD/QO
/OzkAJsSQStBnebekDev9gwLXNGkHN24ubv+dJ
M/hscptPAzRcWIQZOy5iFCmVI/tNiAXnYQeug7
u9GrDm6GWhJvbFTfATUYrfxCccXiChSRSut3o0
W3SiLUv2I8yJUOMm/dVEcBhwNJH2x8eJbhTrcG
E7Hk++rDidaEt/brjXgJsTAMGMwwMMpCiU/79x
mYB8N4UqW5l8Jr23tz5fLjrhAzap8e6xLFROYF
xuYF0E2YE2ux3r+5JC0xEXyzxB222xVf1LaKBa
WhhhDp0pUo1QB2Og8p7XRuwzDo4wfFpF10dj5n
yExiNua1w4O4FvqUY3xrqVHeq9thE1NDSg5KIU
DBi3F/zeMtTvRq/RU/szZYamzKHvj7OAcZN4Wt
xp+kVKThB3Tm6hus8fNkIYjjEBAgZhRDUcDYpX
igRcZ8u09gGYaOmnLLUIpHocxZm9PMcdXYf878
iAoKEps9EVEFBB2q7dD86uFO6pXOoPSpjSg6fX
RVtHTVvalq336335vFo2esDCTJ55PvsG2K4s7Q
AZvP1dr3d0iQBBMAkhgg1YqoAlNuoAGvz9qxaL
LCFACyrRIgC2tAIYsHbpQ2HgVpxV96f5g+Ns/a
AYmmCq1BKlMqEMKqDgnnecJQRwdhq8R1b20KIR
LPJNGFgS+W7LJTC+ag33ShKF4AjY1J8F1U4+Nr
q7EEYUHaSxS0VPIJ4VSlcrbXUsXblSVlk5ryq0
tVtoIpICNYq3n5iK45ICdC0nqhPDCl5tLoL1f5
Z6ZM7DQqMkR6xkRTqiRCs82tVHtAw+JUJVFuuS
yzWnbia3wMoslaxsvPtSibxuxk5VyJmI1wgJh1
eoSPXlHavecmq9IDMd6L8E/nawALhFI9YpoXMV
pX8/kwFmbMN+/HuOllXxbytUpnqkWUVzNw0iZT
uZ1sVLI99JKxDO84FlZUhO8oWcHYNo/NY/6Miy
iHeuGnoR4s+TilFKF06W8EXgpXR1+kZdl+BUkY
j5m9Aw4XrKPqCykL0lJj11/YmTwZGmQo/WwqSa
p2p2kTgpIEIkhEOUFBIhBEJ5UPsAmKCbsZ0oyT
hcbosLePvDYWRHvGkJDMW5vNluNte1wkHRkONy
NEgpinUosgrP7K0uZUJ8+qf8QnmJb7b+QPUCmW
TpJMuL57kJJuUagIMRcVhweSeVk8N5v+mwabIs
bc/9zVYcQLAhiEztBJOPijhDIGI6m9rUZkzZxG
bMZHPsRnPayjf0oL0cKmdI1M1IU+inU90N5GL2
ydSKj5uBWdTkqcR/aGzxrJATqUjlgdLVVqr1eu
MDqkEk5Qo2ULhP/8yLpSZ9PnTX8wT++Mzoy232
azqDnFrMH7FcVHXmV0g4D1qN/G/BvxsWd9Xbd+
6nXV8VkhObPqKBuvkWWVkAnMqAc+06AfGY/Rnq
5cayVtuuzGn+IqtLhVIUsENBMpUuUZjM+9SvF2
W515aGlc+6mTdZZqHNiCNeYbe+7XYOnLDodCqt
We8NhRILWG3b/PRli0ihwJdnt1ftrlBDotEbol
axHpdiByKDO5OoDiCpe4vAiqpFwWKMq8K95H4S
RbY4xlVR1GFSgU2myp/1Zd+IHEUDm73lctHvJH
PFQnQHUYdKfAuTcrfJAFXwzgoMF79OaO3No94L
haFWkGnO6BCvSy+kAnJD3+00AswBGgTIFYZ8XN
TXjhWN/HRG/c73RT3CC3kdYNNAqTGSYv84hbBO
cTZ/ecvjscAcKzWoWqfOVOeKJl96eqELeCjXpW
3U1AoVLVIi4Lygdql26D2Pi+EnkxrqGWxEunYa
h5FJgRVengbaFsfxqhWVufAmbZIS/+aKkZUCbN
7KpEJhA4TJdQRFTVLifZS0NQyj5UipFkrmyZYp
7Cny4qjuF1ufTVtoIcAm1Ce1kEe+qeAH8J9Pzy
CIBNHFhWFK1TV8OMlZid+6sUCenHfi5iYdyVxX
KnPpi9Sw9iirwOqKhkqRDpR5rlKVJsyNi8FtEF
AixwsKnQ3WqVKqghz6Mg8M8+R11RnNl5hveI0l
dvyxNMQwQs430tc81+GdV2dqOEuJwWKT7dvqCK
WOmqfJj6Aulo04MyZSNT6sssqCVfpWWWUneQvp
x8yKBNOk9YJmBukufwqX291cOMGc1uogR5zmLW
HHq5fdJbx8QlKpqDl/BdckPJtRCJkcY74Oze6Q
BFpacm626g45tb1FH6iLv27LCdn4+lEFOb3meK
phjAolzf27OmFBGyw+r8w7iqSzRINPi9HCIDms
DqnMfoifI04a983p70KTkFuC/L4/PisX0h6/cz
Jv87VC2wMgP7lGkMM56uCvBDC1mPCiXh0VWo06
hyHeewkIfnCFoZ7I9whmowCmLLpdBgiH3O8EmV
3JV85Esvnyvk3GtOG+LUTn2uangs+ozaDSBM4R
pFWWkLAY0pwjgm00yoVDi4RGm/epl69bkM29Xp
YCrnxr+ex9OsTgKI44YD5Eb517C0S0dkVlToCJ
MW31XBbinLU5FXLbXcf5HWueNVJIJNLTlpZROW
MV4lK6ym0l/HNV4JyZSzAkTY5yqdKkSJNac/lr
Okf/4oZj7mpnFva5xortznJ3s+ckMIkkDiIyu7
EDmnIGcBDY+eNIr12vP9xnkF0tgvkLhVSnCXmJ
KG2EDf+QVBfR1iXGoPCChlf8/szrzRz+l6QIJC
Z1yrsOG01P1Ni21AD61dh2epZ5Dn6Gc3Dz9uiM
usb+xTuDyiSw/dtuhxIaxux2LJe/bZdLJ+SoRq
hzJRfgjcobALh0IylkFLDeJsLMrhoCupFmXXWm
qudVWJ1onWGupwYVjDwvW+Kketvj145I0OEhZB
bzafSuMa8SMI4VzeO1sfngNma2VUCjNCqYwt5E
bzPwfX10TH48DM+2nkNY91UT8inzqJkjXnjgQ8
Why0TTDKLN83I8ppYmbcY89JsmR3gRCp1miPq0
GpmeQD1dbprBR7+jfcaF8+8qXH1cVrpB2ug2En
38xNQtrW6A8UxzDW7GzK46hTfT4uNo3RZ1+VtW
5+MJjvNE1RETVWTW8T6dTldN1jXx/OQt3lzQZn
LnGHKUbgex9rLH5ZRGLkkhlwniIatkewOF6nKG
MMslbHgKJeKYjjTkPs4mtRWdlXwmaZpr05R0da
xq4rqbII6ggufdViY5tWk3+oaS08Zksts+s0G2
ydR8g0+r7sbAYVpo4QwttFBDS7S677GmDwT+jf
Xecnp7sbjiZ+i4+AtP2HXheh9MPnjOWpqteIXi
UvnTW37/rezM3M9epdMYYqZyzg5vtyhSMQv3fJ
EP3kGoya6WAIJ78BZ/I88e+bC4Y4bx+0qnV950
q5K6605syvtGkrYGvfEZuna68qosq9h2SwDMx/
4mMF/n2e9s+aE6yE9OCshaU7z0b4bZ3JshtXIn
t4Ef4EpZqFVXsizRVBtQkfKFLoDrScnOyGc0qM
A44xQokKdAlev5N9hyH+4GfaQXy5c2giP/aJVg
hx3WES1TR2+pDBd+fktGbV+1kkXJGnqhgXoXqa
GVLXMA9LwqkVbH44skUhn31+uZzM2rjxdGjcfn
ctiIK5VqzFb1z94CZ35bYw+Xt5XkopFwXh3kcn
AnvKObw2ILIUTCqWA6666srVQNPxCHFz50RM2O
LtqzNRFvMFpIcg/tE918fd1rFw1Rx6Y4v2+91T
NzFVVR1H6Vl22cUUolkpEy6q7wZbK5wnkluT7o
1Kn0w26UDVmnXWNUG0fs8nyc5/JYXPa6YSCEoB
kqk5snxs1KVN2tq4O92QkKIrPRbRIS7piUnSJ9
2v03ZFUCBNiIXAMva14o6IYwh6nacQIjIKibCD
okRZJwpoJsQIgmd7UGrC7ZizMFJodoejJP4zC8
7skQNhJpeZCRb2EjyCMQbleafpLNUlGZ2cMztn
FrbkhAFfiWAhfhyojL5UA3r9RMyPK6I3WC4TB0
JSH88e6NrbbKDp/9E6g/1caqvm4b3PEHLg9uT9
/b3Vw8w8e/t6WUVM9pbXmZ7oaFo8ZVA8cMYdsj
6PhjRRmTgEw1hHtHBZepRHnoDRFjMfMOdnTww/
lTUXjb8vZmPpEWX16tpJduljrGQqjrls5FdHVj
h8wfmNWM2WPzbM3LuT3ZEiOWBoMQIO9iRPrJ7c
qRIWbl+ZmcX6TIV+QwaYd7+qkCKN6xVgvlmDP1
tk86Y+rbnz+rCecz5ZxhqWoAYyc5i3CTs5zpTG
c5O5j/3eLe1s+afj/40h/VH1WX/1dNX33XD6Gj
xvB95S4ZIENasSF/CXPiLEKotnK0znlZ6PP/Fm
PGq+uKHCJt+qbauRmvVOT97izeUTSPM/33eVst
ohY75NOpTm0Q6nV0n9dPojI+EiuVequdMBDTEY
+Wc8OWeEFQKpVSgYI74Z0DVXEoVOWjWbGFT86Z
vIrc5dKuew815tgdzZfR1PpgqMplFt0dlu5L95
1/Z9Kgq3Y1pBdZ3X6/wyyCkdA0FShcItKq1oZ/
Ahmm2qbQL2aLxdA3p4VouTdkg6Wqm+9gzz/AIM
JgyAhGC/mO9jGbzeEeYTNodPoaawiSSUKAFsRJ
HJk73rkHmobw2lpHZjhsM5MqzINj+yOd0Y/6Yj
qIvKtPn0Ht4SaVJfUh0jGzdZykYKEivcwmmG3J
f1n9dzbbfK9pkMjEibXZsBA3v2I+yKCixQ5LnK
PL/YuePVtLynfz1MzJc6rPj64+a46vmtMFBgg0
M79+RgiqeWpLhuquqliRhTuJMuCoxQhOLCazqp
ArFK1Ak/TsSkqDk9rFqQyeV+VGJdL9/Gq3CpBC
m//E10dZ0jS8yGKUl5NPSHpUw7tIUwu6pigbbx
cUkJrod7wqr8w1KYoV5BhVWa+C1VC4bgylVQbL
dtRG9/PHYT5YBp0vkaU3dqs4djzPQWFRdw8jmV
E9pLYiK5uV9faYtdla0k63P2i8Dz7CTjEnT9bI
VGRJlDpBlblujMB8c1XNC5j7+Xxa01hfBlXPn+
p6K8wf6aGITBTz9nz7kmxbrhfKaCHKdYxBJeu4
VDutA1BjCDonAx/rW1h9kDmLXvTOcMJOpX4IpK
4MuIpmJVG1keq+SgzHjVHyOGsubgkDnfj1i6F4
tpBZJ+kqls3zHZ4feMUnh6/QyrdDh6ekIVImmq
r+ykiTVEkx7eqt7HUHOb3BqsaA9z6Odmmok7zd
X0KLRUXxduCORHNPcw1a9hB70WTSUtWciLZ0w7
gYzh7lly79SiczLxnZIlOwWIXcwWXSEWjUNEGp
mJ26gFjcTOpGKHAhvDZSgUrMODX0Pa8SoR41TN
T+i8Oe5S4HMEcTL7lDH02PjwlADKaL9qISGCZB
gRU4t947xHjbNpa2L+q69DYMw3yXnMiLUl2767
vCKlOYS4674KY0jxXgHw6dF0OCIeUX66HD6yDg
pRSHGASTbko/uSon8LIqIO4u6wCjXOuCTft9GE
qXhpSqGeMZaAJIe4xZI8qqri+uUmROyKe1UOR9
yog4ju7VGL2AeZLsdh8VKbUaxijxlGy9edmf0s
1Hi1pM6clLjsq0RLGJIQgh6NXBqrod7moxVAAH
cS6slQFdkvoujKcYM8Ht58x52IAkiEHxeFLOkX
A7XJvo3vjf+cu6ODq6FWRTZN/Jq8+aiE+s5aga
k17Fkpr9p8pF62s+twugpg6Ob4hlLpUbkMOnF9
SBKcVRmXzUFcilS36jY6qqJnM1lKTKFKPbAH5H
fD+QpXB6tMRXNUPsDbm4h9pVjIKKZYtCalihdv
D9hWXnRDWUdDDwRk1/naDc8iUMWvc5VNxarfGG
EoVS1RIr3HmK3vlOs7jqnGAPlfDuZXo5UaScQH
1nUdpb1V7GEqKfcNFOBNgjcuVYbEZrJBqVK9GH
MjyM7tubE3BzJr+lyYspJfYmhdY35vtCnbmKZF
onxCX+4MRIYLPmNS+ffPu24kNUUR2tdnzRU2gW
h/ceachQN4yx07tG0nNHt14/XnhgcOaQVKPe5A
nfsU9EKzkqv3qICGlS4zNslYtCvAqn2YuyphEm
/jnIhlvblaV639i3IVEkHUuRGGrYMRVzQqnsL5
T7RukRmatbvJLLYCBBgZXIgaLgZGWKUAbKFxmK
rIWhGivLfeMF/ag6almeM31fQ2kRO3bOzfgn24
c28jtgLV6VfkaXXoEpqjr9QeaqVHmKxbMRVgul
btAq6aQg3TfmEZfEV7Xe9nlKdgxlgubp7sZtLp
/jT6fbgn48FGlFOZbiuINQiUphEJKCa1Hnld0X
aCtJMM8UyS0OA9FnnVnmqFOnVp3VruWXQW1aGw
AtbZq3T7xG6m72dqBI67LhU2GMn4oXkZnYnWXv
eAUu/iLFUU6BVmZrDBXY25cMWOHZM0EoAmlMBQ
EEfNDq2EPkFsS6XiqkNhmwVElqaOFvNVuHZflm
6HnhYIagXJHz9A9VCyWdtiYKSNSdqNf3uiFN9p
JRKKw0DljRdM4k5rDrmjVoz1CmgOlXk0VB8xdS
A6iDLXWNudU921WWv7V4Z1IyZHzbdIZkozGHIz
ZNxcpQtVFdtQknpOtIUdO4kFkNgv/NcRArgcHu
zc7H3nZSQ5JtTYNMOqorZcPTlQgyLWkxzn1v0E
BPqqz1X6PRgR+tuGvDRD00RvtECOmKHzxQ1QnQ
VBmYpLuBrDZZoDdRzD4u8zo+FQIzig1uYr67np
OKkqiophSDm43YepdAkuro5WKec7SgRFHpXEVQ
qMXTx1ubT+2E+ReFTZ15lnlud2MXFTaL7UNe6q
EmRNMS0R6HQaDXvOtLFMSH+TnUGz7tH64rHdUF
XmTrXeXiqqEtcGVTTKy7HpwktYRAW/s6Bp5aRZ
+8MA8xjnmiV03PprmeTiJWFNdNcDnSNs5KUFeJ
sqnyYcawAhT9QUd5JcmY16urhx0txV0C440NIe
oxCk5LqgoNI0TWU4mwFd53i+PVQzzk5cSc1Wqz
MRLS3qmcYjTN/3cPMmCLIw9FuB6pa18CPEHT9Q
AbIDSrJejbuj9Ju7yqEoIwu0Jlqkro70THfIoI
AV3r1up8aFiWvb2wCMrheddC8uIYO5MKbOiJsz
cy8+a8HjztIpTJXtWaDsYVXOvGY3WornfnEVcl
n9CArNWkVbGblc3p0d0wmFy48OHOwIWBC2+r4I
/q7FhGv7cYh/ZW/OYnR3H7FSK3P55OVwn/UEUz
FRt5zADzsrb0fTckk7mKCM9JD1HdvV/J5HJxzK
sS68CMML/17JLjUrUspwvtn2sznuCIpiVfmW0D
4LabFhIRdzCCSEEPKYk/w8sorXsk++fydSBohH
IWz6Y1vx0XnL0HW7ik2fuhg1QRgJGnrObJH40n
BD8xDhfYp9jIJ++9dUZ0zxnwf/ZAu2GY8H/HGV
HcawkXBI+xBS41KQ23QkAOw5G3CKkSDvJ71SYi
0ubW0o32aGh72q7HLguiPXwM3pg+asdS/gPI9T
7HyBZVHOHvNOhU0jVOdZJTnOo+Qe+fU0xes2md
LTgumELoWdl9Vlm/9gG9+ur//on+bP5lt2n57e
3fdAKYbCUm9XeYv83xm3L8lDD4zVus339iSXT/
6f9Ecfbe7EZJZuLrwy+9R5bya9FhrgN6tr21ep
iitUq6zIKHbmVp2HpAUo/bT+ls6+p1+wYSynco
inNnuV1y7wip4yNer3WNpwp7QpPjPRKXrqa0Lb
CTclxdLjFrw5pdeduFNbLc3nxuZNsuOmCQSzsy
8XjSdYDc1ck8u3rINIqXvnNX6FzoXbsOplp7YC
G6DYCb8fm2+xsdWXbLMfABwA+Ak9uWhhsG6lpa
DEiQak+I9vxWSXxhydAuo9fzRfcMCl5tHuKnFJ
iJ+tf2MYGTmegFm8lnKRwfxNy8zEO5PHmeYxfg
yjwszO4MmkElwfdKfTyzqybBDmpnVKkgq8GSGx
gvUM6YBOGZiWpzlxHx2Cvneo9wCUlBeRrnA6FV
2xMmhvETj8LRpRqUny0hGvWWjVd4mT5XCmmHJC
tJdkUGLW6SA0MnGpbiu6qz6Bwv2Y6p6MbenJ96
6Kp9QSfIO2TSvWHJLKA8Syjgw0wnnjg04SPaHq
2WqB4vNGjGWMmqJurSyyyCpMbG0ldutGMdi5zp
c/RUHnZTGvip0AGXLfbpXtFkFpUlDago2YE+l1
inqGyf7JdS29P0BVEw0SPg4aR0d3TsEkq0O2TO
SNszgpysJVdk8ApXfV+bQ/Td/DL1tVAawqpx4j
athuM1PU6NQdlweW0e4dB+fWGUOuIJYPHPxI4u
TusQHRgFaAP+IXFgHGppHdFFR+Twof5yQ5NHao
Of2nUbtcFJbXS6e4CyczBa13yVB2D2hlZCb9ZZ
CHY6dVpc45aS2FI8VmoOF0D04U+GSsVJ2VbDVW
QgQwWys0exHli73tf2jGKRI7nUJrNbWzbnbD+w
FY5lKq6zJ9eqwsFBb1+uJuJqCj1sqgpS7VZ3NI
6GCyA/VRCcToPgVRD6ShShi4qykRAza0yMpwWT
D2tUppipHelD5bS21pR/nKFUtVrN3vMYRVwOnW
Pwlfj5Aof7K05JU5/rRonZ4tft8E8phUZqZyA+
35kvrVW7NPf2i1DXNQiZ9YZBlBcB8MFTngPabg
0Qapj2w3IYmx+W7E6Gem7w2nYs0gQrWPvSPQzW
meYgvfzESWlSdvupj5CPSdjEJxFJPOR9/hwdh7
VPmSAqL75yHrODx7RyZR+5zYtU28Ncn8ds8W31
PJAPZ58Jqlts8+vWXMmyYdMN+NA2XsFzEvlAsV
M8pYYBjhh9M1aUUyMIOrKT4fIu0Djsk/6yybaQ
F4LeUIeEKkdl5eXqqRC6Rupyg+y4bm/JC0+JtK
wrF/NInuqHzl29+NSS0HHYXTo8GcKQ3vGU7SrY
GtkeYRggH9D2TNV4OAziilurMitSxatEKPbIsH
ajCK4oALUo1b16th1VxrF7BA/X0TmoD8gzzOJw
yuE8qFbO2f87OKA5l+SOguwE16eWSAdJ071Wf/
rgZZBepk/EuiyCD7IVqli4dcN5mtCszcS9CxvH
lgp7FPnykl/8sy8rUT898ql6uf6C88lsL2ZFNW
RbLrNRS40Znm3p9PBURFIEuxw/Spr52Fp7vws3
w6UxVOjwof2+Mqdirvlw3ESZcW4XV+n5lpzlGx
44q6taMBFwjaWr5/GW81lJvwPeNx/GZs63zhW6
2arVTtZlXisL1L5cLNGI5WaX3/vs+F1ANsR7g3
OPdFLIwj2/W8sYoga8Y2X3hmmfSSJAIzH5sqdu
fYOp7QDgcqn+ME736wEGiFnb0r8aXg1pVksWcy
yrcemib2Z1aG1mTSrSfbIurzgG9CaxCp3NbDGv
Gx2X2wnmtH9Lu1Gb93duuyk07XundOVnBy/AiW
W8uNtoCp3nlSLYrnfa9cYvaeppYly2h/qsVEvp
CILLeOwVhU6LeWu8isW1scQiTLS1Rksgn/DZqe
aSfhEzqPkGne9B4TgXWs77uzQNNPRUVbfw7FcY
VQDXbsyNHyZiI/ch/Io9RipPDP2o3zvAHn7G/g
y8hnr+T98KFv9gpMkoXQ7q1tffvZqH09l9ID/E
6vdgc+fvrD/cflsCKlH7xxNGxDde5JL02FV3zv
LWu2Hh57finHkyeQx4oJHbjRZ9M5YKNo4S7Pg9
pBVqdhMY+VsrOR17sBfbpgqIe0Opv/wEBO/ZTX
ibq/pJWGptBRwSCHG1k/7ZG6quG8fWXpvij1I9
yvBHKdPu6mD+ZCZXvv65XePB/Vh7qMcwjKci40
NTezxqWn77VNIjvWA3r/oIPNWhDglCdpahxQf1
5hpsU0YDjrJvxob7sfHQrGeJSYzEpW+CLgPbUI
0RZAUBp97HS/vn9R0T6QsCZ0sA6JsjHwXMCd1E
YpjDY2EeSoroWXVexnp+VDSNxX8nFlCtqtKx8d
AVCjDOGEh9B4WIj2jUSGqwv6Xm0Fn/qLnVLTcF
7m6xkPQLS4KNg9w4CVHRDtdFemQXG5pc8xF+TA
Pufld+2m9cZ9IfXN9yV9dh05u0fiF6dvyiZf0B
akV8fz0+RwfMTvv/IH8iZWxFCSqarpvbTw1GwZ
K9arLDX/TenSB7dEHEGxaeXu2JJpNBp5qPVNOB
1OId4sRUdsMlwBktr3tcLNFqeUPUsJb/Z2lfNa
UwOwA8YcJ9z1QDx+gn5ZA+Ncy/ciN1DjWI7Glt
VmC7J6Q9VIYmp6qrTbG6iVw05yaKojVTpturxF
qDHl4lTjSK5ebtYX7S88i9URLEiYNIhdQ8j0mF
QXQsCEnqT632ArD+8FVxjPG9+o4UbXnhOBOb3C
/enHc1w9BAdkrLoxGM6qmvrlfKbcaKH79OcnlF
0hsPw1oAR6RPIaa23kuLq5hlLsrrEQcSSZCq40
qUXEew8VTUfhJU0p8P2PWFRtxZF3MvqTSS/uI3
fySVy62TRNly9YwD4fBkpDcm20Aelcv2XN8KND
pxzZV0OclXoqSnVKpU/CTgNj+TPG/NDz8clW7Z
RYrJxMLtlrrEAh6XDcO00h0rz6Y03fu6w1rd3N
yRRG13prM0chPpXjfPl0FAMBPwIFDMXAHdl8ZD
//eetWyKL1HarXq1QqWH+lnDpFLGxa55MuwES4
vFZ41WINXcsjEhxVhwWkD45mqan4x09I2nMj5O
DfuXXBSQjo6/mATIAA6C1cpPQtL9ujhtMeXvEO
E+R9OC4d1ru8k3NIJ03gI/LO6HwByQPfHL38vN
4+vppZyLpcjV4k1sGULufZFZzGk12Yj4CQOW/k
2THfx+BE+WhWC8Cjg1fN9V54+kZlVz4BObP+Zi
6Ck3biu3gBRgyfMm4tP903TYszSMe4JSS5pQuY
LjWCKJeH5CLn3A4zCFskwk5mRcgblvfEbdJAQ1
c2Zw01hTIy7BT/h87uESHw6l6+xe0dtnReofwo
deY6G5v8DnDwCTD+lL1b2R4NWC0ECJqPuI9nf1
h+yB7SnR6iRTb1M8OwVTOvrBc9V91kdoPE/Urb
agBGQGX8vlz+u74sLzzBiE79nJnZB0v5wcJOma
RqbSeKh5Kx4ZO5/jdtWi/ILDi+Xs+UHq/2QqpT
/fSgTdpvth8rlg7GdeQsbn/2uxhE+nYUaEsKp+
XouRXrgEJr1ntUMIeL+zAGEN9J4YOrB3dIboWG
XXqNUaHYSHTJYpKxYZMoqYVIhIiERStQnFvgzs
RiCbRT86C/fGNw3zt2zj2MNMftZ4PktksEfmLl
bgyj0Ln3qXEH2uYbFyQsfrdihWi3RWd7qUyua0
3fSlOMGP39xPLBKq0sAeL1fjQpGBO6nNRS52MD
Sx0WxDdTFX1JBVdZqkzTh6aOEv1mV4JZeOV2Lu
/6bDKotvL2FoIZdEioMn7GnOjx2L+47D5eC0hy
oItDPOAA0fNr7mPfsaASATLNK1OjibbpQ5ZsA0
owiW7Ql8nWMy9NDcxM3xVOQg2h2qq38Z8Ao94U
fp/UqHYWUmsfnu3XKphqg6kVgGed9Fm0JqVkHf
Rj4suzt79nkJ7oY6XAXCOiyvEykXpSyH1YxrRb
qSB0vNSmhEnucuSsTZedyXNZaFf2Kwf4OHWd7Q
UVv+BltW2Nu/jfO4wJeQ5faVF/WlfOpT4XAsU+
TxIBt6ko8oty4x/G3/21e+E5uWHfkuv3hiX7/e
cPVbhntzvfka4Ss0aNEMK/sXPm+eLO+x7jA9XL
P/KMt1uz5Ao23D47EBhHLjMlS7+AndCcPAr8eV
jsBPEkCz4C5+XLPPLdePLen+qaBzO0rb2nIUJ8
Lq8dg/wdoA5ns+vasd1pjLUMhEgySt86qkBcAV
a0e/2ab4kyf/g56eX0/Rus/+50v8svQG4XVatU
Jthix6Qp+bxug4LeZjOYbtmiRCMXM4p3aTF6lk
tqIvjRhYmw3hr6VXFpSv42JI7r8ipz6jLYOlZw
+EzQRhsHHWr0Yo1OBKLNF11wSbml2xM/ZqnHgg
ag1D3STZWpmJttqZOjzVPSIyx28L6mhP4bnjjq
4jdVURHQVtXE6ObGfS8tARDQUDuMWUH1GS0I3Y
9kDUGIaY8JPQnPY6qMyFcJRq4ORMuWIR08Drih
TLrmLa8zrSlwYCIIQf9FEIBdSIphPdm7Yo1GxX
67iq1374ekCgaEUj37FpvWeMIeAJP978RvIMVB
q4QjEr6WzLyr9ZBRgiSXybypLg0bnEVigt6ZMv
hQXYXcT9du0ocoTsARsxnoMiasasS0d0aNwtmn
PigPZMsPelvgp+8Pdl0haRBdXR1IEDZSHof9oy
biTKkQcW8lIKhilp6PqnLiIjun2SufNTI08DDW
767CFV/7RxptloFNcDFqlQwBZMhBbkgBXHhQ2v
AppCDNEbi9+0J+w6tElB742kF7uqVrck9P6vMQ
xSPORJHQ73xockHP7RG0+w60UhxoVvJzw9fb0m
fkRRHW8kWuC6ynhdAQ8jcF0lTCKXyynB/V9jOO
T5gUHQMn1haiBpK/M4rq6dqp4uLKoJ5U2FuyOr
8jhEqL/vcsKzjxfgBLRYTthpIPWA3SVwdB0d5t
lXRlPnoTm9BXFGDlFiy0FWDMspfxkUTDrWGA63
h08jRawtS01ZyfoySroru/E4VN4mUd4Akb5Bmp
+zMT775UzSYThGdMDu04g0xbHjFhcshocebPuE
Y0Ixq+eapjZKqpMlTCPTVZrOZNNU8A/1g19H3C
zEhAkjRjBu6qJWgpB8PnH3Llx6DYws0WykYv62
y+BfHg+6eUUdkskd3/6SXsWoRpi/7ub3fYXvO5
S2z7f9fPwi5iAjS9EQPdVR9Zz6gQARtbzJOpnv
jjqM6be2lS8/QZeudeBmBXZnSmxeMtMLlAIBn5
OSLMN23uVsASbgP0vwd12PjLYf/bJPH1JgayFY
233/l7KFhK955xfz7qa78DbAUUsrmAAba/2coW
Eo2wkMdqQxNhrFqtB4Oaiefa3pXPIFiiP5BdTV
wARwL2GFoO2QUw5mK2C+/dgeI3mX05hOjm4FuW
VqS1woWy+7vPQj9YvwEmXVwHMT+GyHEgFwqeSq
SY9XojE9m4q+gtTjNtukkFWKVnmq/BJMKL/2Sx
so2/5VjNuCI8y0ytls7RhXE9ERjKbl7CnYiPEh
PyK0gwNQXvstxY68hFcL5Dk+NIrxRh4FHm2SUw
7qBg4eClx+hEzJzx9rsT56t34liHA0/ONduZJi
z4vD475CdNbH0lVRWvPRgKBhWJ1pQHt7L00DPE
E5wJjOVsvatKPPh9z7acF/N3q2ffuh9TVshukr
Kc0YL7fSuc4QhlHtXCZRqXTrmQGHDw1O3RTO0w
Evofng1s77m8G9nsWXjpZy2AEpIQYB6p3T9dF1
TX7m/7tbm3feYPtqD3AgHHC8A0Y8gP3dxuewCt
zfBRd/PuRwnB6EIbzlHS8pC+na+ocXPpKMW6uD
maTTje3OV44x5VSrrMRXV2mMwatxpuLNxtMWDj
YUZt45o9QzEqQ3n9Wr2/HN61f29+3duydq3aNU
hNyEVRWlud948TlEGZPVduJibttBav17jW9ZVH
CbeB2MY3HnxCXq0/NL48I90Es7voKwcx3Hv/An
qA8Pl7c1Iznv+8Hft42rKNcmO6N1jbqN5NSfl+
WeV4g33/XjLBe90yrSQ1g0RN3t9vYP5beaTUUZ
c8X99wJISdTcetdMymx1MXA7FYlaCokdYrdNfO
p2XuYid402LKeCCzPri3JEII6l1fPQMqT2+Wrj
qACmIs8rk0DDudRGBKSdmXd8MGaHaULpiSbrlO
4aCsaPb8FkQWMnF3nH4P8cHn4v8BSGiiN6SwBL
qCjFn1wPaBAJb0SamiTVaHbex3kK0wJEg4IH5S
wMkGLDTeqk7vMOSTmEpzKNEVTNsPRuF2C7N8k7
GGDpp9A1mQnzQJTGKtjUnFz44JSyMTo/M5n1Zb
31ORQ842lYJ5lQT+/+7Mj6awuMkFU5TuEcWg+Q
YnelqsVouVBuyjsg9v+TbCtnoJwBnGoMgBVwdj
qogXIG3tx3OrP+LkzwbVvrBdj0KR5Y9wKJ4TR/
fEV6KDestTG02pCHRTkkYE3bmgtPIKMvXczkAw
o8hN7kma5NQe4S26Na3TMRr/j3bDI0gFhGcoqm
TDaDuNm0dEViAstQBMkj5I3WcNo9Ho1mGIb6TY
k7jKrFSVBWoZDbbEIYUZXWRM8mIXhhzUbyAcWM
UGV8RwEPO3URwAx5/+4mnlF1x3njH4W8rGpeKl
IhYBv7Gy+LzSxuPF6ipHpou2TK4Znr0EFSy6yG
KFm58Dy9v1cURgy3CqjtCzjSvhLbDoHMOrnR0z
+qjwfJ8zAVYrMo7LBqupfoZtcxDc5gucpy8XhO
8gq4mlq1rjtgcQjc4MMIC9VWYmQjJ4BsQLHq2C
VVupsTeVukZsSqP+gH7Z4XELIzGtXZpiDiEOYi
x3fNCSWvtio1ccDlUObOSLEoE1nVBeoKD3MaW8
8JCUfdkg5gFZl1nX0/UrqHegHwkZieN904h6mi
EWvn8ueJgbQ4UQggrhJkdiJLq/RDR8Qw4ryH7t
0khwgQVc0fVcVl0DpwaeCIalq+n5um9pjG7VzE
UWjg+0DNkhilpB6rkIzSmWRhENquax4Dz41SzG
A99Pl7K7guK9bpWhsiZ8J/vB0y3CPr6WD0uFar
lnuqej/HnIfcMGWNj1DPmvpT/l1fFqg6NWufEa
ahSwxTTZrWshT1COVtKw2LlHIwLgyuOyErTxTM
PwEeCkDVDhQVIj1BtxjAG/CGIt9gXs66S5MeDu
4AROgqkWVpx+aUBq48hm7sxPcPhFjCMs+zvT7L
R81nc75+9XXLFYrjdhu7FtQsYyJepUE9Hr8/lV
IQF2R2HbeThuM8COKy2ApYaTQYWOz5q7+lxeLz
8y6xRcUMixJLS6zwPIp2PA24UNkaAJ6bWOVca0
rdsr4S4nNyeFf82uD/Da+/dr67uygQO0GxMY5l
Gw1VIOWTYZG8KaJLyZi/eTqdjccRE5V87t/wXH
zbtb2yEmJYAuJsuAJojAgh6UKmzj3SPClOGJNL
RjUWp99fqIrhyGCV4LggjIXhwAm7iWjOUutPsh
amI/wIE8r5z1HmXPJD+IAqFYJVk3hOwCRKATAM
c1xuaWRMcOnz0f4lj7luyNiTMEbPZfUpVZSLT0
zUexAqUTXHOBlDBXAzs8Tdljgm0tJLaH8EXilV
mT8kBoFAIm/JUaUlS69RxvBTNhhLUEoD0vkoOU
klif0o5+1wqmAOYjBkQmp2AupZvE5h5lb50vCp
aXxKIt9VH1FQbqFVN9+UbIyNL9P00/erYsv9Oz
8asp2IWdXVoboV6cZ5Z+diqgf6bQ3JhoH5u+on
VL33t/Pz1HMsUNmWH55dvjwSRFUVoWsCrGyDBE
VuojaqVCKUtka4AyZB7LpFdxgJ8Kj62dXFzPEw
27WmlB0w6zRQ+G/5ZyV97c0fL8nYHL5hT6iKWP
HHclIVENur82XIVjW7q1LR9kXBIZ6fa6OQrFc0
PqX3NPNUaMumoLiE6tSb8t7LAgbX4F0dyG5KOt
j76tnEEcIgzT1w0iTbHoutnzQzGdqz3HWbRKRa
YvUKL4WYYHWwmLMgnay+kWK+r77g5aJKy0tliC
wo/VpzODQPan3BGKx2C2da1ErEWeDvjaW6rbBV
p6/CYa1nweb76hJ7vbEUtp4rNlJ7q7YT+Nvrw6
2b9BgfVVtDj8WkITrGv15jcvJ7WApjvsmXZyC1
cjqWsIMc4GAHOthBDtw1f5IwqlXCWf6eAFuX/5
tTpmU5XtGQN9cUnZ8yW4pVXp0Qv1hoOSu9oXjq
FBjDH5+NxvRJd4qnx1+a+zZvvBjiutNedY7sNF
W9qRtOaJvhmCsCWVZA5klMbCI8zqCEmUpYRztK
Q0N6KsWWSNn0cHSDGnafhXnbNurJvGu3h8P5Es
YwBFzamp4wTZT279DZIkTgMvicEDTEQ4CQrmaG
uSSDKdKoBjQN93RtapKXzbBpoVHSNsgwJjG5Kp
VYzGGBmyHLzYLHK0V9en+B+owZAjuwd8mP1B1s
SxLrKtAo6MrYJoF6rRDWwZTzFGUZmzU75xyvPJ
zKxU2Z7gY8iy0TG3KfjtBAVls7jY9SDFhtmFSD
XCr16OaqqjZ0oBrNOpwXyejH5hINEWFbrE9gmv
4SkMsS9uQ+sPpzY0WptStPmgfqli2sB3XPN9U5
/Y8aLNtKCJVz1iXX7aqr++Z5UFP8UWFYt8tJxh
GLC01TIqGcwdOU07zshLxkSl1BykNCCXdoodqi
GrBwB1B/xQvdE+3z2FxmVLpDpFBeJEHoXlk5fi
zVn6Beeq6p7OvGxoRbji46/EbmBqnVuS/b66jc
HVRRsL2FuGIfq6ccNTV1dTU1R7e4P9t6wM89Qv
BYoiuexj0nHn3Sev9VvoSD/8ci95pBzuftnH1O
+NM3rt24cT9Z/Ng5WrfubRKvZbzlp59/5ROYcd
W1I1NvNOsQ+5wWlv/oboWNOz/y3wP/+hjK7ABP
Ei/K5FS0o1aXUpreu3HLs3yJ/6Y3O4NtldIir+
bJormAY8qBn1jdsD/3Pf8TN7ZHZNuABS9WBBB9
0YEJ6Xdh6brZT3//AiVXXOHUTUf6zjncc6kX/l
zaTS1X4Z097hlXLgonvomVh9FccPTgKcernAqc
8nCnjtDinOpI2I5elJ67hCrpBQ85N6P3w6fHFQ
s2zCm3XK5ufXZ6vEXkhQ0XvcEwU72RWCTzVv4v
foKRpWTX9tTz6ytDFw+ftaVhWDQEduhJtKyo4Y
QuesbLzGookkoFxVSLi+VAFUVlbY0YUsPKGzIp
oJG8p4denkCBGyoxPHnCO1wR3XfqdKckPdVx/O
SdnXP3EvpwfvWIrmNLYzDKCSTESMXac3RveZeW
t1iAIlaJ7SmqbWNAlg2pGoDKYVQoAhlhZYFlRC
NHRBWjXsWLK5LIa9tb2TEiLd2qCR0ieBUjnh6B
Jph4lXE2IzVA/buCABhA579F2nPzDlK3Efrf3o
o1UR9tlEW2U69kDR2OffJxLXDMK8sqFKorBSsg
1VTAEjrTJlScy0hW1TLRwceJzarhhQ662dTSUg
kX7bf4ESAEnRorAAIR70Yb+hQ44XtwdyxEpC7g
tWUgKtLDO/0YobWXgvLFGlLR65usCLC06BB2dm
JoPpMNJTaZ/UQ+dpM5OOJwNRw6wnP1cxu+Fwk4
m7WNCxa+fRvDJt337rmRsDWOUSal0Ma7zXV3t4
EV747nK5tML4pnlCp/sC+o1I2QEDhOnTM6Mvnm
kWfHAEQNHROquZyzRsdehZBbBRZLQ8rZeCnmfD
zEHH2YUF6HFmxv6Yx0F0xQNnS8cuAKUF1BPWoH
ANSHg1aGWp0Vslp1QMS36MpABUbDaEiG0Q+X/r
zm+K6fVNL2CNOXGxicYlTF+RJDZe5A3cbv0mI2
RRxe/VqDKKlSd526JdK8FJWsWQCyZ/d70usRRC
avDp1tkLNih5UlThQYnBPQvNm65vcnbt9/dVQA
hfsC1d4NtIE2likDB7VcItspsa4jQ2LiMsph97
njVdFdy634fOGZfMs+adwp7bpMiZzp0r5UTRQh
ngKrcG1feaUHSgMOmbM1+HNST6NM6ptTVmS7i0
kiZK85Op2kDmy56sTOc/tHcixsd2dJihoosJFz
A3EzCCoU+KqMUAfk6sPmOfCYZ8O6FXnfxGntej
4g/nCODlwfzJC5VMYdno40md/auUwscTXTmlwu
/aIary4NF3M/yn3bTr3FcYCuyRiZsrTvKBF9U0
/NrE7KAjLEGwYoq4fTbJHwQz7CJWhIBTB2gjh5
Dl+GgVkk3gajabXWNa4eLKXORFGwirE+HQ4WMA
WK6iKnSEzwJTPtFThWc5HZQMmEvINbrqxj6MzE
XGNo4jbOdrh21zap7aDsoTYzM1ypRKuaE4MTpt
NfibMwlLsIsHq3nfPVaKE1S3ftVPlnsutdc4BW
a1r1Gss2T/nlGvnLHhOKGDStgeAVgRrVQPGYOH
c0gNc89lRG1bBlCHuMsG3uwSBeQ8RjkBGQhi0P
0Su8aFh+UKI5I8D2++zHpixek9PofQOgmpeMDS
nRK3/SlWoJewRLDfUY8mTdB+WgN/MG3vN3s2Z/
eCUm7DdO/fIcgUJwhCn+rofG7joELa5yvYaey9
PH4aZC0VUPLzhdueqno9d9k7HL2FliDtgqTILF
sBM2QQNMgRkwreHRCM/NByp0VbQRls4XWHt0wA
iZqyGf/ctCY6sQciAyept/jeZrwQCGGI2Yy0n8
K+G4BuFG8FN6Ewy5sTZnYBolhSXKgqwwSRT5qh
oK0auYbLs5poHLtWyYIEAAE8GKVk+z3nI9z4yG
P9OGIPniIzhIEw+vMtnRmama0fSPRsCff03FOV
2KpkWv3MMrSMJemZKQU6NcMzQydpoHnbyMsOjC
0tg+iW05h12Eh5v0gjNP5SZBvfZpL6uHiXrMCW
yC1u9N0y8MfLwcB6bBr7uBAy0coFponLxujgKC
Gg+XFSE6uyDUgXjzQ5/Nu6xoGfMpQdnozll4Tk
JmT9+s+6G/1uGUBCE31JMwwGjHu1I72AlrlfOZ
dVauYbww2mVtCKntyXJQC+GD8u4Pa7iabRnzHW
6I2K8d5up979PFu6HPYv8/o8kIR5id1wT8wuyB
4Zzi5DArINJc5EBU5WFOHB1os0EH+IDanFo4WK
HCCslKB/413nelbxAgqHoVZoPVDo5AndQozG6N
L7kWRrdhqMiaKCmpOUWRGN1A4cxZ8mW43mw39v
YO6LEx639oNAdyYPd673v/sOVIwaUwV+yVonA5
opzcK0PbTv0GrY45g+n5qreb/TqO+xIhG56aOf
7AKfXlbzpV+omlUfKSdswajeYAAb651ftcZ3x4
aBDKmEEaTVWN+LAsVWZksvLkKZbXxjBOHodENV
xoPClNgQzMsfjaYJgnpRgkwFWtB0YXMhKkSxq2
EEF0mQl7VVXfG6l8abqYtLLsalpbBPqUFmOZn0
BdzPsTHqwj6McfGsMEwJ/vkv7HmLwkrjbt0AT6
Jh7vJktdkvSzoOK09xqmXE6jhVxODILFfHMt4W
tl98Qig5pDLWoAuzfzM/Od+Wnmq88Ofk3rG8i+
WD+kbPwUBzkaLGgR2qxhEFJkKJAjO5Wp+mg9rY
HQl9ZhJjlmYAZRBtOrhHUdKZS/+lfPNqBcCa7D
jTa6EiLhYDiVmo1hWjzXCt6JpX12bFci15G1dJ
YdcVE4mqKYPXZys4UuQVEwPMwDb71rxevE0n49
M3L3MMcEyi+VxPtJpNmEW4RilyJmM7licS3eTU
vaWhk6sdT85ytpn9yrVCVG9vzkXC69Eimkc+Vn
rOcT2ycdgcBkDPOAfL1rpeS1SRsDYQ/8C21wCn
6Gn+EP+NUOl58HQDcvydkJrHPhA87soJFUHg/C
ti4cIbnNdoof8EFrD3X5PgmXXOoI0jIaOMCDNi
SKaOFQtYCk3UsK104jkDo/7sZ3pwR10BnQ0hk7
Y2ePZxIYZ3a+yd1S0qXGgM4g9rQgJ8MxKuVD/A
AP2rQoIpmuJy0CFXYS0d0BH7SGSYqLB+HyPFQI
P1Mc4wd6kMNSJFk9a0Hhi5NxypX8gA+64SQibb
86QAIJJJBAAgkkIUv1d0V4pfoDNVAV+t1HtCB2
Yo/TzwA5QrDFl2GIA/6sHmLqixZQg9a/9rEivJ
6Cvxk7VKAMKVSMHihgYFLELLLlc8slxK9nSFgB
NeQaaQPt6RNVEEvatXVZKGp1X5Q/kj0fwgh0tM
hH+jWxt+M77kHXIdWqlEokuV0qbYJnJOEhKO6J
MozqvTVbpknE+y+r9vwEYUqKhwbT3Wq0prS3hL
TX3scaqGeQNGwpZC9VJ3WedrswfkpfTdgf4B9i
5tLY0Kk66lOyWiA+lTf80WcHG9iAi09VA7zVUp
Lmut0ZUCPwQ5+Ljo0RgRI4nweGwtguSRZ/POuf
glC+f5/E3n7KGu6VN+11b61jCVCs5z5fxjpFOT
7nahewzqLUg6vYxDqNsvGtK7uHtYiy+a3raGFN
2N8NHjCCMxjBqBgjGMEIRongjcl3ajWv+n281I
XftwKOIBrDZcWrYGCv4CFOGBP5TPMJeY0HZB4M
B9UYIWsDjbyJXncXgfbT6XZ7U6+RO9ForMYAQZ
CNEsyzdWRD7wlF8ppG00vy8snvW1m7740Rumcx
OE6RmQyJZZY+bSHoW2EstdtxU+2dxXbOFjJ/7A
fDGjpLvg5SlhTrra9+3wprgTmmNW4ubKz5Swqo
6Be7FxFGr58Xb2ymA3VUcyHaQzaTV3vG17AMQ5
Zte07z960gzn/HSlbXc91s6A8Wtc0ScPcU7ikc
iPqDzwwrMbbIcO8JkKhw7z6qef8xffZrYBPBx5
mfo9K87XPzW5fWEIxJzxTXfdF/gd1nWGIXSLtQ
dPM1bXQ3eX/h0R7E8RPk124H2VOgxvqTco8e7X
9jtd/AsLpnykzwmqaIhI9Ab5Ya6iBWxBHEIAYx
iEH8AW0pRX+CHPIfqwBEwLfCdIDq2ZuEYfw693
H1xh5wFRGUxs8DQVvXCXxnQC+n5HCw31lo7Vik
hEG4JW7yyyWgEOGWgoeBarJOp6kuluFb9D2NTk
sz0NqupHJoxsXgZQ5wkLvhx4H6YhcdqnFCT2Sg
kvfhGQgJErS+ms+KXQ5oiny9bQrltYIEJIokgu
ThJMqRH6Gvg7uHZmQzeLiGpj4zBZ+5Ru9RN7Yf
lW/ohhQS3irHbi3wWylzAvF55NXR8KCzCHOIDr
Shvow2D5PwWSymwYyIMOt4l4/QUXFLlRpxaAgc
P+0WodePJQQ5e6hLJf1uEdpbTYqklRjy+npO7v
F96dVEzvnhCqqhBlqgBqqhZn+N+rymulJmeXcd
tHrA8nem7E5tP3TWPeZIudwSZWz/juTCkdhwv/
be8hYQ1rrnvVxiBWO+tqa1p6UGdIkarWX6OSX4
W3ZHt8GDCWNS7JkjP3cHPokpDAqXr1OE2L7X40
X1qiBK9J4C2vE7JFOMFWRN39QN+W0mYI+m/ftK
mZyIhjVpUWT2BYNOGwl8KTDdsWql9iyKv+0sLE
YutpvVesFeUw0V0y8RvjUtfcvORLGgNE/RTEsn
d0s7zq8j80CSiLeallDT79OFDiYnBdXwGHi94Z
Od7KrwKNQbIodzNVJM11KInRuiIapR0bfQYKif
FMKhOyCF8WY8XrqO0xUZqK4ycyolkjHo9zuH05
kEjA16u5HQaAwGIIremkaZM1QoFQQauQzIYUt1
kxZwWejWQMgIdHvSSlDxZZLzA3/3hOJZxW6pIc
cWHxKeyUPCrAmASCS3EnTZwIO8nPJyuO5pqC1N
1uRqn3YxIMht8Kj2Dz+ZukEF4rB5blNjdWBKGW
Ot8hRxmiLyaSOF8c9kc+dwHYrbxWc296H+GCBO
p19Re+pWalhyE7/MkDCiOsXapgerMuMNZxz40s
rfJTbleLGZa1+6vAya5omBh6xtup2h+t7CNM+d
nsuzcEZwlTt7nDaDZEEvCxuAoMp2ZkjNq2HkTL
OrGyeQ4jQ/R8hyWYmYtK58Cl4nm4ZqmE2bOQ7L
0D1E3bZUEqVUT3KO0xRg2DSBn3ZdpUdApZHa/M
qs1amHs6Th30oC6tIIgqxZq6xd+cbnQe2eVb2w
F2sQ7qQ22rV0cjtLRsN+ny6UOYWb4HCUj+N37n
VApKqOxR3v3V5UH5W0j/hcknVGcYArYiVhRA4D
nSlRKdpJXQ4JxoxJW32gcFX6dMmn39vSP4gSuR
RsjyG3ka3jYYRg+LGuE/LFcsHSeYY+I78waAns
k/BJKbBH8lrMb5NMjTM7i1EIKjFDV0gd+/EvDV
YTVe0b7fuq+e8yDHjY4QdT1SsVU8lFDFbb8Rhk
UyVBChVDPhnN0z+9aRcddUxWlDUh91EYxA63Hc
yRzJPLaeWUb/N601pBxJ0KQtoJHauEKKa9Dlym
6siLhs+mWyEkQhIKvCgQsQOxo4eWK82C+dz1W+
RhpjE14XRhVzU7e6KJfDJRKg5VSFHmgv6UAEQl
r6WlmY1TyFkNxuOx5ZxQXRGknNHkTAw5AubiyL
wRbF+Inc5ktagEwAmDb7BmTRFt55XGWpnTD4yO
clyGB3cI2hjg49tKj9K6E9DJyG2S4+xL5+KQE3
9bPCVAWM0SXDxWQ7dsQbOvi2YjaRBL3dYF803n
mdlaLjg2pxKzeq8SUL9hEeJ0Mspw7DrW9fvu+Y
3TeUq1V28hOv6pNuwuzmIEI709AJttp122laYJ
eh3W0JaEscArapPnm+7aV52fmgulpBDLZZ6gSk
7lx45XrT7q2N7Q9hk6XaxbcGwHBm6jVodlM2in
kBg8Mm98KhPf9CwelRyOk6TFfLupqzqRpnmGJo
k8hutmKLMEteUC3XUScO3VU8Objm4Y6FVKWlsV
kDLEtPl5PoqrwSrcFCsqKDK1EVT0fUXfBxVURd
83BoggmdqXWY1I+Olh7OxE/9z+8dJg/ZO7T6+s
R/MLim/c++UV+xkauXzaYDfgms2bGH7NNenR5V
3rhzvsdgA4CFVIlThKEIghgJgE8zGwLwB6N8Jb
lejUSqVa555WhYsLcGw2QDNAVFN97uS/aeS+ae
eHcMPBM0dx/2s6RP8CljXSI5muIhuKoZtMndO1
stIFIqH7SzU01OOQc8nPzkITrIzmDOfWSDMofh
WHb8galxi7SJZBKKyy3wANCB8cerZUZYi5w0Hb
DdUJnyuHaeDz37tmQ0rvp2h1iRsurzbp6OaV/N
RTLVf+ydv1YXTLy9CtdZ0RG3eW7uGy2+cmTljn
msGmKQmGIA0HcLfngiwUSXJq2yvHbky5EF17CR
hBAapqh7tvQgAaAVLdv/l23kYQA4l7ZozHvA+1
S1wKOnKSbOx/Gl81Jc9Y6WJuWHHB5b4gXvB4An
Qk8HL6pvJjIoki+NKwu0pgg6+JNa2a39VXqmz/
an3YC8JlP8f50VLJOXTsVtjxvTZIKoU5dbCu9C
ViiVYgwM3EkLOlMTX/TMulLPTSxLClZwrZeDfn
xDKBwGAv735s4PeCl0FKUAM7urSPxhMnBlR3NL
60j0Qpzmb3bmJI1jivzKuGOfml4Yh/gYMgqf/D
hKyxg4B6o1p1qaTsSdGHxi5gZSptSj8zq3l4zE
P4w7EiB7kRgQ3ufb8MtSm9qytw32bZzM/KqCaE
jZ/jev6/7mMPfuvcCfZqScQbwKc65smobjkO4O
c4ImxAz3+oTZrP6KfiS7wbTNQYUR6GlbDttinF
MDSUNQ+d2ACdlGTHu1HkK0BK2Ix+4IfaKf2s8Q
r4nPkyLFga5diyIFouKcuzqiqzhEmXarH/q5Zq
TwEjQ2RPLXU6irhe8Ad+qJ0Xd3USn9JRUs9/J2
csy3LqOKz2MhBwr+V/eGiDjpTO15s04XWshkkT
3qRztermTGn/HjSwQAMLNLBAI9ZOmSB7R/8HDb
ZXCnJ3+QCoKQZEHAU5oiZwePvzCS+7wQq3oGLG
KhglI9qNgDNQPm5FK9h2fOD49alX0PwrwS9HzZ
cAo4c8GHM8QgDFamT3CVQ5WLqCaoRfjtYJTEPh
+wrfBwU0UEADBbTSWvlO/g/Q+OzVAPu6zWH/Kd
6tHokp917GVw3A9Eo8W+66QRPmxwiUJwNERb3r
QLkZOAU6aArfB82YIQI2jdyH336+tKYnZ+N1q6
NzfwADxJUYAXH6R3Yvfs8Fyey4Alo38xXC1fz2
cOlu/HLr2toch1xyeK6WlHJCdaUEKptCI4T2rc
6g6cPoDphuhUmwGxAy5qWL/6MLa9EBcd/WIFnW
8rC6wrZsqwIX4HYZpMjeFXjay1knCmb9dTTBOU
paILEDsywKRAcnYtxbb7rIwuUZsYPNxJT8iMN/
hrWyzKI4o+zB+Tioy9wUWAjmwgQQ/HM35+B8Gj
kuPyXCbXK1UMbq+KxoDsW26zWn8Hjgj8VfNBd0
CUtm91UseQGDmwGvpZ9urKC2V82/KxhCAnWkU8
+WaklgO3MgwJnxkexM8c690i+N+vZLSTFIJc/L
OhfM2dHFfMAz9wy11mrWcMiCMCEOcZE9unoUnX
G1FheO0urlo/EswfDx3ZAw3kO/nN8GuS0vLzTW
vAxPY3q2vQ+QUXOm2pSM3Wcu8jkqyiogH98NNS
hb6PiFl9ajafLuG1ADfxx+l4+CeuMUdl953jqg
YobnCxwGh8Ghxgw4oFOKyC0d/5x3k2sRhICtaY
j5W40HklyphqHI0dVVflCUrwxtTZ7EeD65xq6P
1QEpyC4Na/4GEx+8g4r6+QktwAKw/DXFoE21gs
tR2bxuCr1l6mca1vgmbcquq6t2a2tay+gzK5XD
tm2DuPJc3uc5hlpYqH1TgYToS4oZKqtDBok5SV
dFsW49T0mGA2f44LXQ7zAkCse7rKaNwaumTDcW
t6mC0p78Wet4XktRnYmxfUC0lLiWGtT22tKvUN
O5yj55hRF0102VyGzfD46UrRZWD285m3Cru3ju
khfgwT4Zw9o7vraTak/87RY/wgwfjpFrJz41K7
iWIvfRjq2r46CINkXnYmrat2Hc941pzwdf1U3v
Z0GaXd2DhgYgxq+9fswqsjLx6bfo0CrVJFyvjK
hCITwx2Dy2Hl71jpo2UDUeWvs6KdK4UhVC0HRH
i/w9g5tsglEyppyvvrTTRu8NdeF1T4AIqTa/Es
S9gi5lWUX2rQcmpRGuJY7ZNYPOlJP5fNG5hs0e
QielmOvbTRXM7YS/dzVvT4iJRhVzbwOySlacbw
j3mrPqNFRjHpP+uLbcFJq83PazTdU1jZes2xq0
1zFvmm9QvQwNWDGpnwcgbC/dxMefrf/vlLd47B
aL3dMPorNFAcVn5LyuA1l2iqbmXAx3VBivpluI
nVg7c/Fvm0e40FVB8kmNUqKq/E3sAg0vlV0vuG
uj8z7kZsOe4of5BaUpAJlpRqBWUwIoRsK3/uPb
2f9z8zkMwuL+ujyz6pcGXyehvTyRGscj514qDA
WJeoFZtTne7wC0HYbpBWnDfX3uRHJjic28JHs+
acaQ6PUex6mpdUxR7JpiG55p9xsRJEVRaGpHEO
ir1cYMu6N+Wkgrzx+re7DJdlXiJ7h4LdVMDUVv
qbrxuKv62DBnFnadzrWTSVdat/VyC9tbIZR9/P
9lScwTMqYfHiPXD6Es/oSqDhC3MwsRS2V1+cq1
oZ9Ox8GohC5Vl2twRVitZo50XwHGCy0ti2NmD9
zlSb1IuqX2Q2OcYniLHbbbod33FK4uv1wnSSt7
y7jFkCxqMw9sEQcJYyN0veODJlvkJNNTJYi8MO
gPtmReFHXH9207Ho+HYTN8bTm6CDyTejOcJBof
H9+D/Vd4z6/9iGL6l/RnbVaOOBvSx/cHQD5Rf9
lGr3T32Uf+u94PGC4OyBVec94oy+uzX2+WTQNr
WVeQ+6tFVd33sXv0BW3vPzfkf82eXJQPv41+B5
8TtNy9i6gHBjPHek0LOPuvAZ3BAsxJ+7gMVtAv
54uze5/56GyMdU5bKnzfGO6GMZZgV+LtZ+qZ9c
eRy3PVm1Qj8K346UdRdQ1mU/zZjJVoLsmXDi+h
OJXBsYAN36/++3OIunfi+uxXKPneS+PElUcPyM
Pw1Sro+QCVna19Bf9o1op+yNPK6kI04au/1Kyy
ecuBSoEaAnsf7J/pC91t5/pWVMBfFQNUO7MvXr
uLZ5oo+tOwQgQV1BPQW9x7yt3u0/VBuQ9IPm1v
yP8EbqySbI2bCkPhdxtX+GLLDN7FrDQMQ6Gmrs
pJONM6wKlmGPv6+Pr4+q715Fcq6GjaMPxHXn/i
nHSK5IyR/pHG4NuElYDMI7a4zpRFrwjK3YQKJz
jSVXXkdRpiB69l0LR6jhiVbVCfk9P5HHL2/ipW
hXCWrxQGqC2SNUZhu5ju7u2N1k2FV+Zgb7HZPG
dBrW6hGsOr/XLjw5/NjMKqBzNi3iKO0SJgn7Ow
6YNI/Wh9U7jZAUdMMguiVSIwJmwLFx74rPt6he
MCjIvVSKyf3TBiCXDzmUniBEM4tXmIu+2V1/eg
1jn0YWqiJf9MW/ofd4SivlmJjSmB7tTcGyOu45
F7K5MQUj4p/Hfgs3KHjgPOz9cxxjpevPdK4Rm9
lM1kjrND2ZO93KIP+P0Vbx8jruMLe6+qW1sV1W
kFuYPZCtQGyFh5Hf/ZmxGGh8Wupo3W1HfSZQAB
UWCNldfxu73ZMBymqcEPBGy+wxcGbgrGMeI6vr
r3mlChUMKvxmi15Q4+AsgDeIy4jn/vvSZJEAGa
8ttcKd0RQuHGoB8rr7MgrDX2BasFltPJqaYHMy
Ccq6YLcdJYIHWcyZRbOH60MCJZG4SDlyNWSXBG
VtUzqesylmUDBkP6dbqOKI5GKYDWgzTN1jnfl6
6nEnR5mXLknmUZmraRfF8e+zQc0izOywVXqlD0
3cUfSULLn83CGEGMvBAQpxESXmYBMqjiBCZJKD
BioM9wjUZSRYYRhLmZRFGiUY3ayFYqXmIvUw7n
iEnGFoovPUENhMl6vVIsjlYyibxsii2R41jGMI
w2aEszBWrlZa153R5masBQaI5cb/CDYBqhH8Fw
OcCvRnssEDDIvPRBQ0lLY7p4TTZqwKALAqO3kR
RkjRSzBaOgZUbrVBZKNbjAPuhUZShEq+WJRg4Y
hJGoZ2h1GT9CUZ9hcFTluOKC3wEZBKAYn/cNgK
wdOP4wUrgkKP5cDogJZvMj7k4cH+/w7SzGyAh6
X8jLlB+6WYebrVYcDzuZVdwPeJkFaV7Ie5l7j5
ibbof7goXC3TCdvfnZ4fFMRXIg5SbpTH61AXJ/
GtRFE2jRqoEWrVSTzsusbEXnmvjnCLBO+LPQTU
PT5VxNdbd+wL1fisjRBvVrCbRo1UCL9krgrGlj
HbfyzxEgOhgqOFFD5v0DpoETjBtQu9wDvOYZwC
7bApsAdsUV2LwFduUU2AQwq6CCzVtgVzOBTQC7
MglsAthVRmATikUelEojeZl4BrPwvwBshvIFYH
MhXoAd5qKa1UyH/CLa/ekzC+T87Qw2FzvvpeJT
i9sufxtPF6/1YxkPNReiKYALZagdt9wGkWnrHz
98Xta0orbzoBZPnvONfNw0LqafgT/VezZcARGj
1I5K+5W2V9+JpVe+snLNw9eIYEVeP+WrPmlvNI
ZYGfI97/3TifnLx1Yvnr4Nzg9bfiTj4sRr7/33
85e+ix99gnu1QmA1EGLwIdQvR+uHX794y5FvIK
B0at25ab6F33xjEXYCGMeHqP6aM/7yc/dNA/ra
ITidtR6xTxX2tl/t/GX5mkNnD13WqZ/0Iwebb0
6+ZM8/mjx0XFxfiJi/zjSa/+OGx1+6/6Wf50il
rYAbF8oLUZMYkpqfpRXffxx+4OPbrw5r3UdS7T
+d2v/a4d/v8z9PWEGdCFWasRfmGBxaXH/4vwHf
7lmPynkvvp6yb4APw+br+6yL1O67j/TnD9lX74
/fH8VamBhm8Hg8Ho/HK4ooYWI1mG2vVkLDbJzS
ECAri8F/kDRAI0pwt/8QoP3Dg7gKdxGeP6wE6y
GQEx6Uh0ABPPimwEcTXMoDC8GDieEqmop2jgdN
CXJABEbbwX9EALTddbvw9LacCo9uK0B4rqdDzm
4LZSjH9xiFhLB+Ki96GaAfPxmyO51DouKVG7Ug
NwA/RFEe/vWqFEqM9s59CgzHMQP8xOxzfDb/ZT
zI+FZVD5eg3VRKJlMC/KpQoA4RvsgYjhBKD8qJ
5mOAUHrYfNH82tJQIRgUAAJVtN4OFs4kT6Hc/N
wBQHeko9wrfGlMzLoig2WITMYGw6qPc9My3d0B
zDBmWKpA8lkgxoMMvNPo96fxzC/LbXihlCFWLR
hTnlHRbLygq4oXTSwE/AJmXsYvZhrhMywrS0Ba
FTMp4RYDXRUzNp2g7At8cpyZIpDF7LMqpkLGLw
b2iE64jF8MoqITawETOHDgwHWcAQcOfFkLKzXn
H71CI/Q1+isljq4Y/KDGZDjAmtHCp6Ow1pn4ih
pUIEsZTUeHCpBQFmqhIzKQ9eXeiqjXzzsQ6UsN
3hDxBKdEwjVye2pCtYEhOoqiVKKqNyo25YnNoC
vcUYr5ca0wRMccC99XNLRV3MKCzudmNdDb1d3l
rKJcVxXV9BaGku/6hm5oM1lsH+TW6LisfRADzp
EhgkVeI1TEf5Me37wX2ylqiASKFn0lrN5hNVmN
vOWuONiwqJGRqvHzHaDmEaK2Jc9RmoRuGSSjjn
Ub84GgmWFdj3QFmsbQaXQHUlUq1HIJjQpaeFtm
bwxU88JrFiitBQyro3COCzvwJKH1yw6n+xJLWo
K+uTklw/qvI9rQ5mxmMLJkDcNzE9MAYhC97TYN
kYUqoLRYGbGhhp3VIdiJb/xp9gCOsou3DlbS3v
mSiZ5FPUvrW91S4+V4bttHqoXg2C7vbfexMoRy
uuZlQGFuZmPjPU5/gE5rLwW5ND7z9i3NtNQlu2
bYGVCPeZKmnBflXebOGpXwETXQ2qok7yRV26FK
kQOCjdsunbfDKTsPxXEtiuLvOE1j1n2riYd6ih
ZjXKa+yjzDiCJQDXP73LA5HqF2ZI76sJXCCY2Y
lXN5VQDwa/bBkbv5eLhqdkBLyo0GySK0lhyMoM
nm4v0nsLlvOHbakFn5oqbichWDKVWYHMprYSl2
WQhbsmP5VS47YZFU6WBkJ9RTGwPkCMWsXdr7NL
czhspgnuZjp67wl6kV1igXbIVHRylkLStXcIY4
Z3bsLDfFWZp+TSRqgLSwKjTb6Ais3jddg/6tn6
LyqJvr7VypWuITevbWzxcU3Uimpoi+bzWbTlOS
O23fLcGL2rpifxdNu9VUGnmQVJvhnDkH1Aiijm
bYLmZ2DjEuBzfjwrhFhfNXfooXrkpiubfp8qcP
dL7EkzSbp2KtHl3v1r0ky7302LW56wZB2ysjO4
I2rOlFRzraC86NudK1arx2Q6yTibQ68wuVGVVH
oiU3bB7LXwO3pq742sZ/eWX5fjdVdAiWqNSaQ+
bjshAcQ2m1Vi9Ff1gqwWoT3OSjpOqy+cC0RCTy
4uOyTP56cNQ2BNPwwjx1ZDH1smjYzEpt+XEw3N
HxmZ13zkcvYq5TphCdOU/4zsD1qSu+tu3fb0Sq
LnhzCEJN8D42kTrnDOcmOO99kLJfWcMGUXontB
EXH1VGvQVny67hctyK13AL7sCtuIXecN0esBSl
/jZfNk3ssLZCyhhKpgjRKPv5kxTw28Ps6e2Lru
/HjTdY8FCuU9XOizTd11+JeGnh8mXSbsiy1ZNY
8ddZlvDVSgluOzVLsPHH3D1VhfsmTP/bz/+H++
++uzrcs9nH5VKhmnMWlrSUPAdl7Ui9LqSUo1OW
Wmi7NhDtnFX192ySJS9La1hXT+hYGcfsc2/8MK
EYt33GLCGxVgGcU1FXt/Pb6Y6eovQ8r3+XWcRJ
uox/J8aw3YwZMBbVIXgs2qtPwXtlxDGLW+cU5L
a9WcJstrFrGnwwzzl2IeWUXo5pzjmVRhw5sAue
K0p1VWT9+ns0H0Egi5quOYSm+wzpXCvLbS+bJX
hrs+nYmgPIEVkUBqqKpTTDejdLZzVXtasyWMTx
Om20OkUBXWOx6cfA2p3FRpmtUqW5rVWzhIcAe1
EvinNT1X5D8l557iA1Pdispy3DznSO21znHOc4
yzm53Cmo69V82rN27zkeNAJvyoXisvjcHh/tfu
L7v+709f0f/PVr8ij7ZYmFUm7DBe1u/TmLAXKR
L6se7RPAH752BXcWrTsTghCGlvkN1+ZHkM5SLk
Xrca8A5VBKdxIOnS3uNEqVmN+PxWqVihB2h0qi
Eo0KHVcUL2JdSmHuTP16l7LlELg1ualXXHKrZ6
lA1k9IqNfwKhYjerpByMRBqDMiIZfmYVzLTt/k
7FG7pEeg9vKXfynjrGkqHePSxuKFV1j7TlLUWv
KprCx2Q7Ok85n5qsrMXuiZA1Ge3zZVurvceMNR
nnqgRa8nwhWbIJowLBHM4imssLDALIy8kJ93eI
vLz96JeyEWjaQUWXHXOL5fIfZNnOvA/zbc5XJf
k7fFsQu0ILNlza0camnPQXb2ckuv2ukMtAS/hb
3STBbouWnRF1KZCYxZwZv6a3ZvOlKKCAoRbdqA
rFrRyKw1No/Vjfxxl2VQNcZT3dF3aUa77ucDLz
3357tWz4GmKQs9CMMMzx2u79gJxmVbTx3ef56F
EHqhpIG/6tNLU7X9JiSQc6c5G+O1UG3VlXNEHA
ZsTZTj6+ZWDbjc7zgpJOpQuI73va1cx4flpciL
2PY8nzRzmFrmKXaN4q/Y9SwLLA87k/FTv8mVWi
siOVCuXh0X3sM38395Fkvbm+UE2NkqezTfIvwm
7+mFFrRpZtFYuQxvNoh1297HdVmkcZKkPUjEKI
FlHe+vpzpQSrX9PEbEqewS1ZQUzOeQWCbb+n9y
xZVZEGOk3ggXqtV3rT7PAKXn/Bncc15tAWZkfM
zTFJ1UylQjxDCYUoTqYV4mkaYpEJJnUav1M6hV
JpZVz77A827QsiMVIbDt47b0PidnovvTMrBf+b
TKu1U+hPKODt4L7+q4KvUvK8W9hLno6ZmQn6JU
p8vndgsATjzO+xN+5V8odzP/LMh5kiMG9YjXgc
L4oD1QHPGlU/WqcSd5kyKjCKKge0K0PUvILXIF
6fEsXKgOZ114SzYahVsTLZ7eU7QWVxVxSr9Mw4
Xiz9CmiPDW0XiB+tvXZdIU15cpw+Ffik2agamd
zvu7kzza3rRbMbMpcb5N0198n79OteRWnraqdQ
XS8Lcye7TeNLqprdYi8vgpRACCj8O8+z6SByN0
dHCMAQsHkzCzujStMDQCNjxtBqOsc1SHYIkwd9
DZlwSe2mf4RgXBOcPERlnJ+azpWyr0LCSiaWmH
FFohOqnoYV3W7m3bTcE8++yOX+4q3PmnpwzEUz
L+ed6+Pz4em7YCaQ5zQODlY4jrLzyCJUfVHDcA
XLeg2Qab3mKz4RFb0qsnZHpLBDMUy5p3in3bbi
03gn80zVaDUKt5rdsyx/72uO5GW2/cwGzmD5Ja
WcgWaX5aVMNGl3JpEJJC601GY1mNkuV8uG+f8E
Pj1dOp/KDU+y5Q+hXSIO24RVIZcmXQ+Y8dXGPr
XfDnLYTUHLtnJX/aHahVzrBso9HZPtAFEYXoS8
rYPqmEaZJwFW2mV2P5WquWJL5yxBupQ0bpaXTd
hR0hwspPgjL7QmivE6ut1Mgj3z+fDbR6vVDobA
2eSFC+8340q3zZccw03ufFl5uwJHb1NPbZspQ3
u/tRyUfwZjMJt+Ves1UcWA/xZrUCVfI78aA5Vy
rnfzyxCKEBfiKI4mQa5wVzkizAc5KoOOluLhIx
qF0omMtd1TJqsikef1BAt+clrbJ2DUFQyQiXyN
d4BCCa1jimWkOA19Zjs/0h9b4EEJi4Bcomh7PI
Y0xp6bYDTD3RvSNiToihXFKKcRDmqfe8p0O5za
QMM1WWmnNsrnmSftpGpMkZFfDNQ1IHLc375Mt9
q/ssXdekSNamueCmB5uecxSJpJxpxXEn6dR3uk
6Qb2a/pByDHMe7/T6MNxsAOhVpT1k59JLepL0S
aX0eKStrEaCyB2haRi7Pun3/RSrON2zsr/aKph
ttqhOu/k1rdAadzvIOTVJXEAUZtPSzfxlX19F7
rXk321TTC89wk1H8sYP3y+aE73w7nfbAkzEuR2
GQjGVzh4//4AXPBqNWXMdSsvvIT1ELiEsl4Go3
bPL0SBHtkCmcKQY7ns53kOeW9hFLdBf6qX/22g
L7Pd6DV/7g/sf2PIwIcGRc1fq4vLrqDTtd8b3G
U8aTU+TKGkdbq37juDfuvMIhBPRf9OTH27/r/X
+R2HwG1KUDVs/0VRuNh+cvE8Xxlr7pdxsvX/ly
X8O8+mnkfQtgD8FvXf3c3qnVqH1Bmz1bfenn+s
/LZVXpwxk/BIzeXMyOJxwe/Ls+bJlgabpmk5xc
xtMJLYlG6NKZIEAG08xX26eH9Hz39BRA02/xw2
dHAEef7msQXQES/zlzJcoz2v5HO06E2i/G3UNE
vNsM8aRGl9Uc4Xjl01t7zSWPFnvxv/bGf2lfdr
qEU0b7LTj+4RN/fPDhvX7Ns/8/Sncw6B0M9KEC
He2SPgraV3pyVywvdr3qebG9cw5aNau8GnNYSE
Oqp/k8RO/V6WNYPx+Tylg3m9quHvich/4dcFBJ
83TztT3+2gk95dv6f2RgD+twfBCjJzqES0bQLc
86utDGr/N5v2f6HXD//4/Wf4O/H/pv++EY3A0k
/Rt41YBqC8bHWDQU3/7t8CFw0/Dc/gfc6/wiuP
7/u0e+64bXZXbE13PagMfwu/nZxS/UyV142vOD
cfQdy+G/SfHniARjqbE/jv6mG78jgCf3DkdgWK
0KAaCQAZQygkIgFNqUHAojhcsA8c+AHuOrvz1n
6tLm0/s+/S886OrDtyQ39H3z8eWb6PJw70H/5d
OfvKxeqPrqrp7P/8d4vuQ/extKf+lU1GxFavfq
2T8FSHpZET50px3Uv/Q3pNPqMV5kVEHczR+Qyk
Qux+aygZoLrXAXIyuY/559YjNkgAkmWGCCCebD
mBlH3ftsyfP9uydfnQVk+i3Vx8OvA/lPwI8+HS
JFqQbXA3IsRntVhc8QyM4/nEU7Mb+sOGys50jG
wzsnyCB4V5INtKXNIKJLHV3JIi6jIPjgQwF88M
EHH/xQXaVv6r2cWUtIxe/1vuIRdnytLsInLHzT
HERtxnvgP+/j4x6eyNe2kI/qzXUhMsFudKf//N
Dvn9Rr92Mj9x+SIFNcpeFKXQy2+q3wf6fD3zWA
jXfmyb+5r1d91Myvmq/qYIzDvBxMLNc7/ZJv+r
4EXmPGq+75cyb7sY1xJlBvPvVSm3yciX0Krr3w
PoQ/GNDwr+K5T39t3a/Fb5zdnKE7327eQ7tVRl
Ow/x8Wiu7/4mb8NfY3YfY80FX9wMCna3/0XPWP
7cMfRV9ff3i3euDaF8f4ayu6aD25N/r0djz3Z3
Fdn3wIJK+fM1uu3dykhSsv5WurRfYSmy2VNEo5
ykiMuQzXEJcjIDk4DF73O0DsCTV9jM+v5H/aFA
afoHr9bGo16wn2Jb/7Fp/E71Bb6Ov6g1/MOsQ1
Y9I37/H8v5fua5L+b0v0+8Fk/3PmKe3RuxZh1u
PxB/2l/2Qvg75ehJdGnJfI+YN983K8UkmixaCE
1iJ3m7Rsvn54+sN+ZiZ1czoV7VLduU0qmUCRwE
rYFVbCCliprAgsrjJ8JBHk17fFx1X8/NodUWrU
s2XhgmS5EGqAZL73db+1f+XK7rSqPU9hWz5xcE
pp2otPUr0xtpDOOcxqSHXjtOxNsMNaVkftyrbP
rBZDlZZQ3JZqLlZuv4qvNnnTi23KHC00Qkmati
iNGkinra7SmEqSHYt2gU1nzeEeShqzIFEX9sUK
7eliMVaSYfSmAEGxIMDvVSpxdo7cMy/xLDxqn9
2aVRlzl077xI+eY9FBmi9Vhw0Ik+cWZVVWpwEu
NTzOXqxabmVR5Vh4x1zN9X5C3SdtQaOZ4IotTU
oIHVPMlQ019WDrtkQpL4/vQgIH0wuKqSu1KmkD
YXFcIczoCyJbrutSCzE8xcKu9klm21BJeXTbZO
w6WbXvu2ANJ8nz2nLciThrITLyTS+UASwVTkPc
VM3UbGjjiXVH+UzP8/1qAQ444IMDDjjgEEcVBo
HZ+39Um4M3z0DbNHe/t5720Vce+VfwWALkZ6ge
FnU82uA+xMdf4z92lh50W/3mb4bp26Uz+8P5uz
7d9qtibx/503wSN5tIz4G9Qq3z6sDxm0Cc6D5F
Q1p38/f6uU9/0Xsd+KJ19d7kq3ezbgOGs94Y0r
evDp9W+jnko5XIuCZ6bh2EbSdQ351aP7P74Cus
15b2Nsxcze7BCbujK5aIgy6GRID3YrvTKzs9Tt
esO1v6sY77fKs4FzTE34QJCFu5xI9ZJILVzetZ
BIKuEwVIHY8cjxiJKOnScQnGGW3hq+ffV4+JsH
IZC0g2PRjN670ogKx8fJC1WxJ4LG+q0LBF630i
7godFS1F/e7UI5whiruwTKl+Qx7L6lFBnpAdX1
6NOxcoC5uhjmda1NB+w6lfPg09NLMBT+U+RWBu
VkO+YtnrnODiHAn2MsiDUvlRFNGsdjZffaxLeg
2HukIdNnWOxHdN8li3WrV+Imi1OlITJ6HUEaIR
zB0b0EXc2il4uvql0ZnVNXLBKkFXrZL2lqWPPH
1+rSmOUeSKaqcyP380pjr3a+RSa1nj8KbO66yG
h3WmY227Htx99fpVke9kd6BXA+FL6/P2HNqM80
R6SZ5jhGh7LKepVIdxJl3yxfLGPPT6/fPzXGtB
No5ezwtsEYFQtS5KR5yPTXdiIVO99/WjLeuU1z
evLoQVVfvz//4Iw2Q8f/R/fuD7vusHWiY3k9M/
0P4EKgjwpcyCWlb2uqTThWUwNpxBISCTyMJCJo
Z7Vyhp4lkGp31AS1b9jLEXmu6OXE3ojnvJfPnp
w6243LlgUoPmi8bPfGG7OKjLOrNAXKFsoeR1Z0
AYfY3G8YjT4nkoeEUIMTnUi4f95cznDYGuYupJ
hss2mlkQhz9uMuSuNXJa86pvcIAlosrV6VpW7H
JPa13l87WIIWibFrdSSmiW2hkCb+6gzpbs8Nud
sdM0TcOrTj1TctOm+S9vcupEFOQTzvhcn9V7XO
VbkTDLxNIuQ1tpMliS4vpgQ47UgrrBwcAQ3X5t
bR9LQm2QgQtR1UYXyt/L0ZovkDCB3+rlkHICRT
EqqESTVMGtEPa1JMLVHxhZHq9IORx3fH3uSj5b
SiAtDHqaVdCI/LpW4OF8HrPBv1ek433S4iAMTK
SozLJ0OfIydGRoElRNAyllbRL8N5EvgOeqQtMP
H/MpjrHrKe8NyXL39EJiPcR+U5fQpofFmgQDcd
WI+b7OKqz77GO9cDTKISg3KcSmEEPCUjBJV75u
/zwvkrSfz2Y+zV+VjTeNvfXBZ7WWt/AR4SMDMU
IcVAia4pm6XJqVTV41RpNUqf2ws2YfW3bOFFWS
4sKQTCFbW/TJKrKK/Tq7tbz298thcoVS9qyhoO
ybVMjJizH5YwRpFn/8ar1FoV5top3i2q01WLXw
oRroEt5kFGrRUVukllIlm6Op3X2fi9J6iGt03s
eNIo8T+ewsHhzOqhwaj9nih77/v7K6dEFl7bUO
xr/iuqiFqvTKMl20TVFv2qL6qK6zKtfKmqYw4f
TRMwtmrC1bSUFF3ZKWEOVVM1/eEseJvlH8bvJq
HxfZ5Vhr9FI8FkimLn5/b3TxZHXDB+vXGR3aQ5
90TVmo6eqiagtVUXtR0KHuN1lPepZRN9DUdIUm
Nh6ZxGZTHo1eSND0mUKKFn1fE2uMsvHE5yIOY1
h78hSK0jUpIzV0KhAE5masxW1Ia0tjNi0IINoq
7hqlDvCFZRgp5L5CrlGn+rbH4lj2TOKO1Hqt4b
/ZMfXeSdl2C5g5FUGUxfYT0GCnjXllWlbsD9Tp
mdAja64WbUXDeFBJebGcHWnXDPBTPaQRMgDgo3
EB7GulrwW+o4De93zFd3zTewRZv1/mDjVBsXcm
cc3W1rPN1ebCpmGpe56webl9DbSRP376cHcM5u
nkI/qWN+PViwVqMM6THBCOvNacq/RftRYPPvHB
t67yGZoSuD9dF9AUe4DWs11bqgdt5ruLNOnev9
+uLl26NJfRiDqNgsibfxfjROB7Fm+bMIfgv5+f
C8eyKf4U3CJE/aSjZf78Cj7fPthlGOqrPvpwQ/
F8yE8giGprDhlTb9mzqM6NrrNPoREAHpqMFMJ8
Mlde9cyaZ10xmTgfdU7RGWyc1XJ1LSgCZootsm
4ZiqIT/F+walvYfIh01zr7ZMlPLUWsOnOsqrQb
d0wfKJYVI9h6Aa6xxxBtdV9o6Dp6A5E35I5jii
MMIKUrPtPnTAe3bzWSYpcpO/P7zMHPz/OIqGuq
dZct4EtGx4osiWhQ8g0sCA5pPzuHpDk0E1dubQ
1eR9qrItez5TtiQUNIlK9QkricZ5Ck9tOd7TCK
cuyXm8a+WUA5Ymk9sFdXqkc4PvH445G3Zjicnx
hpRe3NsgCZgW0eUJKU0zHW93mfH7I8tbRRQ5Nb
26Hq8MtKTRK0SU+leVVHC37gH8IiVNQ0NSwpNL
Fruaj5zQlrw3tn+vi6dUD5Yn8Z2ttfP/2A4AzN
/b0YLGAyr913c0f9un30xE1XnXRAiJ+D+OLr11
ZZvQTVilOi1AmTNDvelddvrNEUFeh5rFLaRVm0
NxeirxxR8tBn3ckHfsI+fGQX3qc5FIQWTHK2er
U9nRSSp64koJXhjUPG0S1H6NTZBjCDYGJ7y4oa
fKD80QtO7QtxZU3j+WBw43LVWLXXh+6gKZuZsZ
UmOyJgudGDi1htQUQ2QFUVkb3tRBXzMg9CQNh0
nzWtZL4kh1KcjzXEkAV1uSmrurG7MgQ8m8YzKR
FPstkVI2cazMHqCX3L6fJS5w3sU+vs8uXYVC5j
QbrLyyf+6QORRrrCoeOQNk9B4+4+4EZ8XsPYyU
Mo7BpTrL3jWBnen/1A4BOVxBx6AgDNha9jKhjA
nDWFvhCp+OK9WwRwq7S27oNHh3Gj1lnCmhhjCD
Gl0yIk9POEFnLTS/ZCu1FhT6PR6G4sajcpUDQZ
lrYSc/W3SE38LTHJJB7FnBuwq8nEJOqnE5emBH
ApnAmBmXcPDET4BerHRTp2YV2ox7oNHwqhXmi1
LKLO8xg04eU1SUTVEMVmtIxN3zFk79urqj6jMb
BFP2ZcoBGsnYjFxGvJMZpnXzMZRo5DO42l1BtR
J5jZP1ay6BrT6J1H34KTpR3CJqWERmVyTsZkgT
Y5gUO93pluLYCy95BgHVupws4A8B0RaUeNngrq
jlUhUs60tXCKy1mm88wEZONK4Pk6JA45QozaKl
BxHqwghWmnmZy9Krsmdrt1NptPbLTnna82bjPg
4rZ4+Vx1LythhlYSvZDi5ro57SHqWfeW6+ncBP
qWoyPtOBLG+7Cg+ez6kLCf6bi5vVHNuoNQhWf0
HiLcU2ECW7cAvkAlikCbuqPF7IntsCUu64woNx
4ns8SSOLYA3AcJYe2YYQVHhNu3NvJG0u2YFZXW
1m72HsYncCy88eA3VPGD6cgkfKkY7syWWVZdUA
4DS95KvsSr1SaM9Zfu0qfOF0GAvDcelLlUTCun
8pt1NqM4Ei0G8NcQ4P+X0waS/1K/C4oUNHWi5I
eIzGZqyb5VTN9l31M9zk73PDOOuyEBrIMkeXC3
DM+txEBIY4rrTIxXakLt6Ep16QsBZ612Fc1Non
ymKCu10rUD4PxAa8rMgpjf/tY2Js2OUpwym525
QNgh+Mdn3WAM540+bpG+QiEDpSHQy3jDyS4Hm1
uz2rbwGlZcic4/61N8TrqPWigImKOVRGt17/8n
k+Wr6PfecEKQzTd3I86+ombuvz71cNlko3FeMU
psZxny0LGEK022n3aZfBpqGEKhSkVHyZuURq6Q
VrM1BbnKcCevfG9jLh/Rw4CSJIPZRxWqB4HJp2
iO/pMwrrxtTZXYR9CrrPjatZsKWBDpM8voa3Nh
6vHyRzZ6uv4XTqoPAdkCD7cyZL6sxbENAPI0Z7
VWqxGes/IiDkqI6bz5cDJJvV+Mrp0Mq6fTUiJj
eIZr/I7J4XqP35c9+ppR07juxRQViC8npoaZIx
1A1xOZtGK3Mtt58FrRC6ulgGsJx1SRO0ce7eoa
O0WEhLd8KtLLnfZiryeiIQRymOLrhPYTva1hG4
YVFqVYq2YvOi4+WvK+AC2BxNc1438j5/bqUkJp
wP1a6Hebd49izdaNhfbPIHpRcS6XJLNmwQNKWK
+uAGTOL/Io5LZTgWAzigwgGCqvnHaJ0+X2x7Mz
271ceiOmt7nfbaQjU771O5w5Pt92Ng8wKfhWwK
roCvfTzmV6J5yGqLbQZOx8ilgnEGFI0tfX1hA5
vltsFxBDTEadZ7RcRJGDu75bLAxQQDZqD954cZ
7EO26kA/U3LF6NxkhrTqSWljlN6tVQDsk1y1or
mqA359TLgTdEWGIl4mvNeUtaS6whFju689rOOe
ecc845E8LpDz66lla/pl9/OxxONb+BpBgkHjas
+LhjGaqK47b3uNbUdmY70d8/Ho8Z5oYGhomQpB
f4/dx54de3n3Tw+iWdJiNqB5n5t57L/c1XU/Tn
KMncwruJMK5IOCyFCHARRCYcUGiD4EXWef3PEz
KZcPi6CsbkokRBAxcuBHiRWeCNP6xno2AWJHhT
HxynNqYbsK7IpbbnqalxreruNjV2DRXYs8my7/
e8KY7TtCSFIVDUpGFYFoFNJpw5alENxXQvEE3y
jIod/j4uu6ZJVNGXDZRYXVv6YRC3q5atJ/C0H1
Gy3xQKigJujy+wKtbmc7C/OXYzFzvptBc+OO20
Y+XTu99LXu97QX7l/wDFlwbhg0PUtpgKFUwA3z
W6QtOsiChIbeo342ELfnySeQ2H8zXq4nuX5aqg
9xRulY0LkFKZr5or9RIVyvYuJ4JAUm208HMU4o
I01Xl3vVGpD+SpaS9U2WaUXbdKiUAi5vbF5tV6
v+744dPJJfCyo4XVGZoxnDjycyDTahQSMXziPU
vxSqq512uH+c1aYWDK59DyOUJpN5uBI7MHOzko
pEpnywaFWOfLqRz3CBZBajSYwBEZCseSacaE4q
kMClqtLqse6bQqpdF2RjvW7AdkwwFwTluiDc2Z
Vd1eMymda5rPRifmnlfFqL1FYJf0LKNQKJazZF
n51CttalNhtmr/SJ9pIr3LgoNn7xODGZRYg3W9
Yf/8IwVFLeHMqmdaw2chiTV5+oXJpG6zy7di+d
fNauZoNX+mLF+czBUWKM22cPF8ny2n/BC10FI1
Y4VudpyWZrerWGDiMIeoORGHC02J8sV6vOzr9f
9QjwS/z3KpSQTJ4bHVOOu5nUM14VLDEhGAhEUM
8s9JWLWa50IzUFc8bT8Im1uXE+1DIOXhYci5uZ
LEYRF/cn3uRvcHsWs1k6oGStQN6wL54TEKQrMx
NpUHtleCM5ucrGcXznUOJEbmIZAyoWyOjgQJwd
hclaAPRfkcHV1b0GLNOxo9DNflJmlCVc2VOg70
eyZE+qQ8wqRmAX4fgeClrqWnqpmdSWwhMhSfDZ
DWbUYrrbWIYIlZ+ldjz1WpsoMU6tjAaQdAUlUf
jjTtrO16Zos4Mi/V+qTI2DVBmWjyIWOwcL/c7B
SV2uRvxIueLeXhFlU86qYtZC9xqxW5nY4mKuH/
4Gwbev98A/ee4GdHSyEUSifmRj5XiEXthsnKgi
K4beYHYHF0PvdMgxvXADmWko8CBadWeM9Nw+7N
a7YBFRqy2sPR9VUA2p3M9S5bl57aeyfJqRxR8n
OaBGqmooNjIIFHHV1CiS8wzAUhQ7xueXPEy5Hl
P7x3zbIii5xCQgUtUNmdcqPlPJVSMvmruUYEpz
2kCbWD106KzSA9h62gJo2ZzA5OcQHHiF0CqjPH
+SveugmHMIYezd6VpVZV23i+y168yuqL1Vqnw2
3Fyr72R8N6Kkh1qj+kEssjbcenWENVVQ8HKciC
rMQURM4PL/+f+bGp7pGTQ8NQbS8DkNWYND/40s
JWGExzKypx1paE87IYUUI7KJddGqBF+4K9HrKZ
qOHcb+kPuq1oKbW2OvLGEHghh5i7sGAtOS5t7k
r9iI8PgxwyCJcFJ3n8MKVqZCdsfma81qYD7VSY
w0GkL7f2YNkhh3L9EgUcH48MNeP0rfYO0arhiY
JC8WDpk8PuUBFbfDSOO29m1haR0BoWkPPTB654
fWRN6tkipQS9fsuCRqDyV36YyZhdTHy5qK6nc7
Yo/rOh9ZJF6yn1VnhNWbbCG0q39fZNJyAZ/LSF
M79nLEKlXcQUom/8cD51q7gloV096J1frC0+2X
O19MHqyypJjK4vn5WmdKPmtNaNS/Q0RRmNVbwc
eULJnh+Pq1/QqZmTF/TWfcksb5BY8Z35N/PGRi
NA/g5+6kMKqaXF87LQ7XXYvoeiz1fNdjaelzTG
n9otRcJ23ffNNCNyER0sqRNkQ7TWM+VDJ/I+vT
tUjZaqGyeFnTgw/s3LPxvf0neSw95tDTwmzcE0
rf4iVLDWMwerkX9DxxitunOJ8lSoNXX0jImZlz
XsUf23ooHar5fomjFzLGvHOrrEfU0U8O9nth9q
mZOYopHC55BW7P89GLqMR1/BKbEzE5HgFzY8lM
Pdm5hGxGIiH2b1/lnHNkrOeekGr1V/Xz3A6BC5
esAPkiqK2zLHhpOnGauaKiFZIalye583kBUBpZ
bNBaN9QYuiWpYqinuvlC/gVHpxpjS3Kl+FGI31
KaoDqN324r7KzW7ZoIoeRXTFmQYa8OipYJ7LGA
mR5Z8UUxcheyFgOYF/nbxIWARuK8fNada21nux
ScXGgKS/Nibbn7IOgnXXLE/vXVxE45TyGz5sW1
kNL3O++eaqDO3YvD7T079m7qZ4nxB8cYx+QxIl
EiNxUnJd1XFaroxCGHPKDjx1fXaepiha1A1Dn1
jsvgAkliYx0NF681UEA6V0k8msq4xudQhf8rf4
hezmi3TOI0erjnmAgeuf3rFdc7LkKI1C0tUKpg
kD2LHtwVTXtH4tI52gbGsYz6kHlNrdIjJ14oIq
Vqumxk4Ehf45MXsstvB1Ilv3sLhn/XAsfV0pjb
VrgIcDQ7w7JPIIr11IczS8n1AOtRcFGwLciaXL
Xr+InwAgY0Bp5Jk3qS6q5AV82pankjMiDLyak8
qFHw2lHKByovCosq9wsXKccLFysIeKyyBfZ/Cd
XxvsA/zsQz2RXBjLMs9xCTZ40w7QQ8u7H6O6oe
kkQ2Gb7JWndWcXri2obq4tZmqEIqZPj93KX1tF
TFcDz+n8rremDf/mvO/ax+eSkINvOMjVC9Pom/
tGKFttBe288fFXeb4yeExMo70r1D/J/NJ/j8Xh
h2v9+ihhmYefhD+HbW6w3GGtTvBdtcAN1NcNeV
m9sXU4U33qaoEisqzYFzYxuojP4ck+Rof4djIF
O8Rfv7gkYadpQ+ij77offTgFkEEFhvMIb9LbvD
XzC4NHFwC/O76mxWaxcBCi1XJUV9RAOoX6Burr
hrZMWt07z+oKvacANRM+yZj2MXpc73ZIpjqewZ
92LaQZXN048ULbWVgy5uRn9Jd4NXc8wROAJhfV
AceXODi+1dL3PBYS1pkolixQSt/KKrSUvo++Fv
VhlRKIzLWA3sBVa+LHje/Phdo4Yq6lBGTPg9je
3Gm4RgHYGr11T6LP3L5ARC7F30NrCFJnGekOfR
7BW5sp0O52YEIiGTMFHoQp/ihWFX8Unwi+in8E
nwPcmLXa03y24brH1jb48oVfmns3ET2bqF5Nhk
VmKakDURMCe/kIHLxa8vYkoCmZ/BZ+oZc8ejh4
xtX5yeHst6Rns5rm1+BuNTEQv4VtqO/fKuvekz
3kvcLH8bEPDp3b7tfdMmm21BBz7/zmpaNLHXNj
PyXdLP8MhXjy1YyI4FOClJflpz7IZD24Mugfq9
VYU+1tgasyLcx0YoB3qVHGYItOAWdgdOjcPGjK
O3hIi16E/BxiEyfkYPiRn4gGWcRQDPJ39h2gsf
z4VSSD1KGYL5tgj3SLRGpMNRQ4pDHaTgHI+8oz
mOzQAzrl3ZZwg6w4me+wyZHG2LKoojDBfXPIGb
BRgGJZir4TuRn2oUMe7sFVg5IzyIA3HKTJMGEs
BYeigEJiZ/3J+5kWkxVvjbKvgYsj+0QD+/6Gpr
kyw1CZUN57d1lMmUzU9eI7YrKQnp6wHyDsADtW
rkRtUUs4+aC1tPLYbBtKeW9SmYX2cqk6Nu3MEA
qxm4MeWLfNjM3xeN/tqLnL+DgzON3x/UrEqFed
EKxnQ+pQ5An/m9hJtyy1D+w+w7hT6TaMg+s2T7
TcQ0BIxkuiM7H5iB3Hm5epjONmjry3Gpdl6ACR
IQy2wL76p569cefzNvuXWHAOY62+7k+XZ7Lkvc
txmZfEb6Cngtf/aDgTe60FpZz5vYCjqPvGCBBi
iCDpGgLT4c8Ribs7U28ta2nDIn/PXg98pPpQq9
M9Coy6q9s/lyzDJbNdQuUSvNyy9OUoQhGKirV/
PEtbxY7h4Oou8eJTb4K3Se19S06PGqvn098pRy
EybQJKrlCoCIlJmjvC0dwcus4y9F7/HuE+z5bm
xv+5VJiGixemUV5Yw431PpX56V+/jIHWAHLfPE
u8A/FTtghiPevW+wCxnDwQg0XABVk8DOXGFrZO
Jm9Ap9PpdIN76N71Syd8HLpISDGGkE8YSaIY4x
jggYRijAdEBxKK0XfV5gosg++KYnTFaP7rjoVk
11ByGkokEolESWwpSSImjdzbrd93m1cRItvYuF
BfhT9HBv3g1tIwqJf2JV5rcyAMF7+s9HR6/fqs
FHSUaPlAk+wJNsFP4Al0HUXg0R4L3+sXKppZbU
LDwAWdun6OkTbNH0RDdR3iJ4R4hT3QHNHeWvmy
JS/oakgTmSFCtcWdPLcjroc83ETUqG5Zw2II0N
TespCZ98jRdi+R2enzbr1sGh8CrMMqBy8GwmcL
9BPUA2E6+2b0UWkN1521MetuiNsRfTF+onvu7r
UYGmx03f0fvc1Vrbokfxnxx/6jbrY69XVd1+pU
p2LSvUJteBPRuv8L+RogVuJSSgUliCH24tpSmy
6MabWjP1c2PurPv/T++9f3piK5/MP1jwZvPPrJ
kWteUETEsnb/yG68c8stb/zEnZ6kdB10vJBqdF
PqXbO//6MB2l1037LW64zjmVbdf3SG1/R1g5++
KWPzqQ73DnWX6f4K+2exm6Xi5sEwWkf3MHuyxz
5c2te+YS7jqMW/ePUhtc1+XeMZRXM+tyF6RJzw
9+B41k3YehPBvubaW5uxv1ncTynaA3nQH7nzrq
/YDXH7dPyv6ml/F1ilVH+ue/fVa6/9TfnFJz9Y
qxpmKQ/Tdvyfyju3Ry9mYEDcmjGuSvKXg6O7gT
P/tD2A0Stnq5P4j8fuowGifaoT6v/PPTje2V5v
Cyg3rmQ7dW2t3tx/0LWPlhEsOgIEBQhQwMA6XW
Me7V+8Ba0/fqy97ehGQ26I234SNyrDzM8/kufu
XjsQ0jJMvX1Fuvs/+r/xtAxjqucN76KgpdGdx5
fw7ToA9WFw/gKZ6rQrYxkGH79A2vAmb7R43eyg
ggUm8Az8mSgvlcGnF1PwnvYq8r0WAL9pzncAtQ
h5nwaiw9SaFW2lr7CE99cS0WENg3tAoCS65xsN
4cuu8wKk0jNU8Su3RYr/jyLRdeCCMgKHf1iv0I
z6ynWo3PRbAXxWyAOCf76cdu2HsLsIqqn3kJWr
15WQnYdXn7UDAl039ZT/mY2xbUJlyC6ALnSgAx
3owgx0ijrBAGGTLobDBUv5WMGS556tiTIriqmw
Dj1HLfP4gxqrM5jhUuVap1MOIU6LAhFyWO8bq/
1OyiiPd9/lUCi7v5NzudzR4oU2I0m6Ica00/lD
DGpo5jgaHMma1BmO57NWlgve5B/GrEF8F9YlZ6
0Idr5JMvqjkiVBN72wzBXQi3EMtcA5bEDTs1HI
dgsuly//GSzQdFCkVz9aOtzsIPPZUQhYvfSLLp
8tldosrwTEndgYal8zHxFc8Tj5j5bmNGERFmAh
dZGDMyyIhYArTxEZbeWVigJvMDYOwPVWFgJwkL
5v/+7ddSkQWwYbf/rMQEAGjkT//34MBeZg5Grh
KIoBGoJw8QfiNUP+ykdAGvHbwL2vFUP+23KZyw
UjfryRr2iS5M8WdTA+lrLsZcGvB+mLsiimSv4d
PMzlMLFx/RwxQIz+XqwxB+UVFxgwYMCAAVPZNx
ZxN74CWUeuk4BMyN+TiHyzRZGcNKQijiwIqhVg
WpoK9KALXehAj3QbmcpdavonZnHPLWPJ9TsXxW
m6nhKqBynl6/0CA7HgVe/seE+LIP6RuFlWIUas
Wxa1u6It1XeGUxm1mxGGzN/T3eRlqW4keTMRBo
d2XoNLBxKmRCAggTTTImZU1Y9fUHuW12OVVu6A
Q/OibGarXdFtLfp+LfKcwhK4XM9i2m2Vbqp5Oa
xf0fTytkLceGCo46ri0twnkdCOkrlgSynjVAfd
qYBCSj+/ZwhLgILG9b4vAoBWVSzxcynrQ5kV36
ucncU03+w5pwoi8CEi5gs4taqBcFJiAWEQF7VM
ylzLoQUqCcosh0Yi2Pnxm3zppslbUIQNPy8LU9
H3b4DNwiJx6IOd8zP9K/c7u6H1ZLPSpNCP45Vf
yM7sjJDmdTRU1A1/0O/UFONPN/N2nr/CH5XW3i
Kb+Y3Ald+Ghha1fi0xpGo9sGpIhyR/WcFbMcxW
pzLcCrXuE4ZUrTtodMCOlC5HFvbJWIfhQ/QeUH
cVs45BdhasBXkWbEXcgNVZa9E54FiL0CsAHbKY
PQk2IwnumSDoZj5IoKc0DNMGDcG0KQ0S06Y0iG
lTGsS0KQ1it+EiQB4B8giQp8G6Kv32B//7+sUw
cUdqp/hhhbr7Cx3S0l2A07W7tqNQ76ze98VOES
ktcrhu1h5KqJ+6+PXoRhDD4elteG+hZl9rT9bt
C13CZ6qyDO/pL0fvuulpzf4wowc1g087EZukI4
/hwxPTSV+0SY/5Fv61np7SlHqUySitQBc6ynig
pTRywPAlyeQ9RSJ5pV2qdq+04idxaKJMunf2kC
hBHIEWHRQUhXgnqe7ljcSBQ9dtSFnHniNXbozU
P5MQhbn0rbV5D8IXbJZjjkTSp7+q/ICotAiAsY
OlfBicZj4N5fzppEiBK2zFtHWMJFyWnZ+H+dGq
Xkiz7QTN8cbtCk40IdqmPERGJdffL+LsQOnmqe
tSMruKTpuubBlnMyaAXXzww1294b5G+87nNXMb
dNBwrXEgYTwJI91t1mgGn8w3zPeVvppSDrUxt+
n1JvNa59aYEVrmQ0/pYTajq5k8kSgu4hbQ4pIl
CN3C6VklCM8xeEVaV7oHf9iXkkRu4a+skkTu4F
usEoRu4SuskkTu4A+sx37rVXN1W36PLI/r+yCN
JsDf3yQC35xcBbFVfnuGCji1gAQ8pOF1Qg3Mjv
fGZ2E2icaubH3fkevZTvyPLxq16tsOkyxQZbZw
UQLuu+/8KEUmpWZwy2nlYl/UILR71y5FrehlZb
D1n2VolGxgjo10y+uvWvzeV7rg7oV714JEIeqb
CPuhwuZTNpaiKLRv+r7ssjcKVFnNPJREUN3eP/
ei6+dZyk2vnH3bYVygJ2ydoSTKsNv7KxT0XDGJ
s5RjLRXCC/eqUYUMYCVAKzubh8WC7Ph2hrAV9O
3eNYWQh2jinGXu0USUug657TwOVKHTe9WCQfdn
0tMr1v/GO9HwOcHrsMnAH7vNEPBFtHjgsV8G4O
VeEYHX0TnQkQh0JOmF+JBI5AHnf/T++H9R9VtB
+W7zIGbY+leKa6wv8fYwOth8ce+7Hwnj/7l2H0
tbwpNeXv5jQbt/2j5am41aPe2cTdIbBt9H1bV9
XA2jqWDZQ8Mk+Phuf4j19bKeLjZ6+LYe5l7xKa
aEJfnl1HX4xIhTNWg3ezp1brn81mux3KrUHBWQ
BKXgBZCEcP+tvz3Mf69azN3BGyuoNPqZz9297h
f5n75DLK9l3PvEfQ98FbM+krlDUCk//OLiT9sR
q4YpVAnp8tH+mR+Cj3a3+p9vWvXiDrPfPVq0yl
Vn90lQJ7+2Io7hO+aA+YAD5L6AjAcCgUDmQgle
62s+jX81k1vnUcIUT4qK7vhpPOWPeL2OaHnu7n
VLIjrNj1hvwLr7P/Z/CQa30fpqW/07oNP46bYa
RiC8X5/6py83LMO50JapXpY8huZH9E+EteF1nq
2Q5vs1Qr4PyWonY/DJxRS8K+lq6nKHMlCSwCFN
dW308MX2zhA4oxsZO6SVqo0OjvZfUov0CoimYd
rTeK2BW3gi1s/3+7WS2fK8HJCfJY3BW+zr9++h
IXC8a3WZusAwvjxevSUjfMz/ysZmYtY0Xgvabc
fQRdfVAgS7cEMCAV0nCpGQ4l2PCYG6SeFVjwC7
7UKFsShUaqS8Ub4f1b4UfFcm3zoP0NbfuxdXMF
6P9a0fwc+0yo0vWPhdIS6fndev0p9YVvef1eQk
FIFnFc12L7YvZs6d69nSUBQYvPYu4HCQYrdRhw
oFCEJYTvEaAso3Jk37NKEhPgypOKTlZ+r5ad5T
ytni8vmRK2PXUipHJF4Ex6gI0VUPRPxN66+dQ7
CnRX8P3W2ffLM8dF65kydzOXd2jh4JWAvFtL5D
MItZ9NDFbCL/1c0mdjm0qPTZwNz5mJyyf224p+
SuX8DOD2beRKtzss1n3rtvW5/ark3JxgNefsQN
ysiYM3NnMmFiIuZRzXI82K/zCdOi4UfVojSVhL
nWajE7mU3/ie2TvOzI34vvmnrH5M8nrdKKW8Tt
SE4Pev0CiMWPKlJSiB8tSm1KSU8U910/qiI019
ymX4FqyY3wfk2E6sLrrb/t37kDN+8I/7rryEYd
4f9YcHVTjvBflHADjth2zMOSEP7FJTbWCP/awk
10FMCpOAAHnIXO69G7QA3hzbSDIOwc6w+sZD2B
LoHAyrEJgA5TYlQZTXDZqKAbbAZKjipvtIEylG
2dMpfF2zpFcFunCLQpWUqyyYYA8guDIcGD+tW3
/v3F0yJYo/aRl+Ap7RwfFPRT65+l1+0Dgb7L7R
UvUU9piHizK1+dNNbfoBaGl8Cft+QZ5C61CXwU
zJAylhIu7lYxcxC8iGkgajzD+RM/lTSf6SEM3t
kebCkq/2QTckRClHeku2vLkuogbKfrVVIJAC8T
j/wJaKeyYwjUcHr8+iK84CLCeorhwyWDFUUExO
f+y8tMfbwSsO7twah7dXVfJWHkDr5uNsGpJO1A
aRP9VytCAblkr0K4jg69v63mSmvlWuoUtdd81M
KYy/CKXXFXd42Ri+uKJVC1Pcssix1iMDsaUDwi
GtCWYrAu3Frci3lc4UzAgQMHDhy4hZeSqsaFmf
qnYOD6v78JuVvjm5M7h+tXqTt5Y+478/VOO3o0
AJ9aIvsMt2TFTnQa1X/yr/Q5vj8FwIhwgMivUP
Ntm1EvCAi6+OvHHQDdZdIOWp81BpSHbyRvfAei
oX0m7SCflwwz3EKcssExw5dVMTNE7jqtVmZrj+
4JjmHVnwVrRoK8LCBo/S3LGjTviMiUG83/6lEH
VDTk86sdqI0YgDv3qtvQgcKFZPYO/NzWsOUW8l
wMTpqYCWMFHQ7gvoIT4Tg4E86AY5c77h+vxRhi
0jhiL+862zxgpasMaIR+QMWIK5aZlMYWM9p5M4
4u7wq+WMZLjjFmtMNm4IWIM5bxEmONtQegdIyC
OWSOaVBa7lhbtJdH3RtUs8cyk9Lyx4w2+A4FQi
HLTEojkRnts2ZoiaihkWUmpRHJIlBsm88pUgDJ
ZGjD7nOv99zvAU+6Z3YPAakyUkZB4qbb5F8B+u
p98PsnIA0pZYlIHLtNdKW83ieXt+JBWvhIkpFI
wHPEU5KOxK/dKSkb5NhtsgKI1BQ1wofBSUoZK4
ljtwtZXp/eoDrIfXdKygb5rdtk5q6zxmZp+Wto
gH4n1YQBQ4nAD4WjpCunf4Wa8CNLKWU8JY7dJu
uAaosraA/sjqsU5IHZowoAIvK83XuwqAv5g4ai
7QAAj/7FLxUAwONHzyIJw12R6XsUAAgIAACAAH
rNbCmAHzYTuyfrQUPhFfvfppY41LNxD67X3s2s
Tn0Zlcy8wROSmLsv0QfIM3l9ICXCKPj1MSRTMD
F7A53NfTWKof+WQLCVCAcOv1rDAZ7KwZ+V/oj6
t+uLC1wp/5Df8jry3hansC2I7ZBQe5FqFybUpn
M4sg+AGf2L5EEHyjS/UlNFVM8FUuNKXvXJ68I7
iS9OpeA3ToQhiYRM7O7skbtlSwM7gfm24N0pgJ
Ob8IuycQFn1WUOmNkoQc0ltfahdmDsBAkJxq5Y
oRDx4VUHCHQYzrT86TJM1nJJJovDSThtFFxSXt
doa5bakAXaG85cqxLBt/ZoBMetm9wywRK1W0ey
jOTjiwcumAjGH58Zt1RgxRcvjHi7ERock9IsEs
LX2bPNyTJhJrHgFQ+2QkpS1dTK5iyBQQLQVogo
LltJUpWfXZ/1KI0lixsAFrAjZCc5017yyCI9Wt
iWDGPK0iuOEVgPgP46Af/z669mVF6OyfIdIaoQ
kHJR2oAcsUfvZW0AuaIgp3FjFbI/30ZxLtpaFL
meXtYQDItWcKZ06cFVDuSNx86NhPT6JoiYc3LS
I1KSzFuefcCvydksimCIUs6YPqlZYcBOHYmTK3
yT+PnXwlDh7mZvwDw8OE8KPHoCbv951U4DdoO7
cBeO3fMmrJ9dLR4umpcFAnAbdUixEFCecseGHI
DplE6/Hfw0e5zvJEgzaghO40H59+GP4eEUPYGg
6dbisLT+gQCwqhhAwCgbBNAqGQpEDV6M9D6c/Q
ACsMqABLyK0ACtWOhAkAEMwMhXTKDLVSxgylZs
YMhMHGBMJi5wjgmPWzB8Oi8JeDhAyGAVEZUGYg
LlJBTiSbGEkZFxJscjCUUyeputnP8LgMMb09FW
pQrR6z9qqeMRxroeMwJxtOPRah9Ga3bkoqvpXg
tvY1vElSbo9xK2GI1pnRbjvG3kaIanKAxDWZs5
gNZQTdnEh6kCmrpFKyGW8pOQCMIg9DvQViBmye
eYh7SaZjNbWz7MrOcyOaGb8GhXxRctJLKicizn
i9jEsiYGdlptYW0rsydimGnWF3c5Hc708Rft+t
rWF8tACauV8Wiy5bMPYZGY3MQVhp1au1o0dgzN
XmdkcJTab9r5LqywiFAiWuqF032dkB25T3ZNaP
lD5u6R6a4LwhJzNIWZKI2ZBvHA1XHuQDBuJxem
ettCqvR1S74hdmagZi5fpEw4M23qza4duf3itS
fl7GU5glkGF3eYCgjjDVP1PF4CYJs/OAYXggbn
lfrdg/YSo3JWzsV7RhXaXHSJKzfuPFx2xVXXLn
Hrd91HJbPrbqhyy0o+fgM+s1z81u/JbXdUuytI
sBFCfBQaFGIQB1EXu/UwtcYaY6tRMcaJ9UEcpj
jOb4JR4iVIdM9kDaaGAFMkhQTJUi6f63Jj/JNp
mhlmmm6b//rLjTpkGs3mf26VrUkL2P/lyJUn3y
eH3B0apEMGZEIWZEMOOOGkzYzqL+nr0uVw/Xdq
JVW4kBd+BBFGFHEkkUb236b8/2PjHo94xhQvR/
zsm158XA7UfoW1Q7vtihaoQhAIj3d8MLEUKhbG
ihezv4UMOeOsfSKiYqY5ZeVUYEDjG0v84m+uDH
wCzKPMNhxffHVQKy1Hq91vJ1qC0BKcEfToFmLh
4xGgZ1dCFWnPnoTHmohEZmSiEp2YxCYuoywzbK
klTzzw0NMcSEISk5TkpCQ1aUlPRjIzOrZkJTs5
yU1e8lOQQkqcQmqaOBTXsob6Dt8KJJE7s1V+oI
vre7DLUYZeq9vvOBGjTw/U+pE57pYmwUYn0/JX
vGeaUBevbtMZX307O3T23SaVpZPjWLmuj7ZO36
yAcyZLpzqqqI7qI5d75gYAY7pz+soAZNZYfYhb
16+P8QqIYRO8mWHYZEyth3bXaLFLWd05g3DFEA
P3LELkriEcI0IShhAQ8XtECO4awjEidhGsM8AV
AwQOiBBwjIDAAMcCECEgIOAYhbzJe9FhLTSOm5
S3P0yFv+6lGU99DEnc3rApHvTm4SbmuKIfWcaw
vZ/GYnqNJEhy9Vq+Qq9N5rCTjJmrVW1nx2jQXQ
NLaMbVUzemzPCp6zOGHwhji5h8vm+rVymN7S1n
aHh4u3Try5Yu+u3a2iHB7fV6vSUIIj0WFJ/Wri
qdTvNaj2Fox+1CR7/BY3BNxIp73n4348iNgmGu
7d2ZEj7lmSGgNEkRF8eMMa113ptB3PTuOAuYyz
3Lhs+QBULnXVebZPmq3saZs3YjD2IAZIwwca79
/+EBZyGfSBzkTefugv9zQ2QMwWgiYfAJW40blU
aCub8ViklnlwIAUEsDBBQAAAAIAAAAIVAvlD31
lwcAACQRAAANAAAAZm9udHMvT0ZMLnR4dKVXXY
/buhF9568Y7EORBbTeJO1tgbwptpwVrlf2lbVJ
8yhLtM1GElVSsuN/3zOk/Lmboh/BApEpcubMmZ
kz1Fi3B6M2244+vv/4nrKtpNAUW7XTtDD6H7Lo
KOy7rTaW3m27rrWfHh83qtv2q1Gh68d53ahVbx
+yQysfh4P3QmRbZWmqm46Wet3tcyMJC5UqZGNl
SX1TSkMdfC3jGc1b2fjNM78hoK/SWKUb+jD6MP
LGhrNsptCtgpGVrPQ+oLwpeTGvrKZ8l6sqX1WS
9oBIOU3DPyjvPglGDuC2MKrt7MiqaqTN5nE+nQ
khHv73f8LhX0QJTedJRrN4HCXL6BI+PdDHv9JU
rkyfmwNIfv+3/8uhWKRR+Px5FglO1UYjbtJrx+
UrHukdArwnZr/TZDtV91XegRxtqnKvSilKuQOL
bS1xCFYKXYE+bfJO7SSt2VTri8AGzkTfttp0zp
t7WxiJvboRcr3GCwclL/JS1qpwmalUs+kVXBcw
Xtd9ozolrc8aDML6DjiQqbWRkleF5ijWJq8lYP
4g1dB+q4qt82epzg9IPNktgip97ms2gh/Y2eam
a8D9VrXCVYAGUmNHwpEFMlAmKBrrAjhVo7cMND
DcYyEAVX2p+KHWpVor70nAIyIxqPeOTwFwdaAc
pambDf8PowdHdqM7srpCiR54sbay2kk74uYSzl
kAsEUFH3ywORC6Qe086Rw03hd5w3BW6JSKgch6
JcuSn25gANijNt6dL3rYs8emG/gF19u8c6+MtN
KALtGAYXuCy3Ez3FskDvTAELN9fm8DsdV71I9x
aNkIABtZyfzc4uzR5YA6CARXx8C6J8PIf/bKSF
d+qJ9zJrCWI59Hnbjo/1IDNTvL27Y6COx1BOqi
d1ZcQbJ7y9x2J+zayY0ylwGgLCbRNE7iLJ4nS3
F3pVd3wLBG7TAaNmOl65C1quD/FKVPMI2PIiqe
kAdp3tn7t7AzgQVOGtRNnZsfnD6Lpiq2TIdy1S
18ZcCh7k0hvcMAhaCQ4EG/fCaGkF3/IZS7dMis
l4AE6b2MgVnyKbetLIai9s4pX3dejkVxmgYWhl
1iEAtbn2NZNXl11LZbflg6oBOseqDpWvrR+a1u
pKshKy6r95Y/OvHHPp+P3feGz5u2qaE5bC0vXV
N1OsDbSnb4EQjuj34FEep6XqCHh6NYcF04hdGY
GVh29boeAjqB9iviloKAHRbbvNmwUdRvnftKwz
LL5LECr8lg7KKRe5LNThndMMccrJ+yr0O0atNw
j0l2I/kJTb2BPtb83Mli26gir8TeKM4i3PuGa2
FFu9AQSnNifEjXFSa4X0Tpc7xcohHoTzSeJ5Oh
KRbS1Mq6YYb6hF2J4OC96ViLnGjz3IAcb2RwBD
241qsOTQwWRM4z+8TslW93qOeZz6J7CNxOCK90
Bp3sDTJ8CK6kz88QSGt1pdLou9NPd1Gwl27F2S
0qwt1uBkLWmicDpwxslYoL2X4S4sM9JVJ5BXuV
ykabY8UoZF7hHNS2R4WciydAQ9OpcnDgtqjR3M
ehNowM2JLVGkn5eP/vT75J6NHacXT8N/MiuBkY
Moc6cEIElxCS6Scnrgg7SWetgBxD4fxMv9A7p/
GQPT/LjsJW0sAnq0+HMw85Bij6Qv7sjmq37eu8
eYCUl+4yt8UD94Q2TKZD0AJoaxTfZmqARGect9
eyw1OHO4WSVWldmHyOHcDECnziJuaV/Gp8ayuP
Z4b5C5VXEOudkvuzWqFaDbLzZ5SGfpWUX+cEx9
ybK50WrNN+XACOJfmzBXuqI27nDjeh9qoBh847
Iim0wTxvuWDRZbcqOgwV7ED2B2lu+MqCycl9MV
Q+aKwdIYyYRwSLdMv3hOZCMDhonph/uXc3gmaA
PUT7hoAPI3f4erjYe9WHfJNDBw+3B3cL8dfCWn
OLy6bEl4dkW3mJq0an3Bg9iFvasfVnIVvXznnx
o9F71P5GDiwN8od9Zxyv6OJXvoSvQBvfJv72cJ
secU4PuPnNc3Ojbyc5gqmzOAVvjaBA1L11TFy2
LPKASxIS9/pK4UXQHfIUXk3X2zvYZV/Sr+5e4j
+9e9Ev7l7ifPe6nTIZT5kk5NFy/VW3klBMNt6j
GDiknVa40a8vB/JRdY7qzHdXwWjQ73yVi5fjWR
g/R6nIniL/PbacT7NvYRpRvKRFOv8aT6IJ3YVL
/L4L6FucPc1fMsKONEyy7/hAoDD5Tr/HySQQ0d
/xpbVc0jyl+Hkxi6NJQHEynr1M4uQLfca5ZM5f
fM9xBqPZ3B0dTMURzk0FsIyf8DP8HM/i7HtA0z
hL2OYURkNahGkWj19mYUqLl3Qxx4djmExgNomT
aQov0XOUZAKoxvPF9zT+8pQFOJRhMaAsDSfRc5
j+HjDCOUJOyW0ZASVsUPQ1YgaewtmM8FacbNDT
fDbB7s8R0If4kvRwgN7xF9AkfA6/RMuzXd7mIx
BnBvjAlyiJ0nAW0HIRjWN+AHVxGo0zxxXoRvAz
hxB3imX0xwsWsE8MLpCDp8i5AOYQf2MuDXIRJ4
iQ7WTzNDtB+RYvo4DCNF4Cgpimc8DlFOIEJ/0F
FHK+kgEvp4XXXhcEdvFp4QOcROEMBpcM49Xekf
gXUEsDBBQAAAAIAAAAIVC7MbQS3QUAAN4RAAAK
AAAAaW5kZXguaHRtbJVYa27jNhD+n1NwBRT5s/
Ij2xS7qW0gj0W7D2/T2MBif9LS2OJaEhmSsuMe
oAfoPXqK3qQn6ZDUg7ItJwUSkBrODD8OPw6HHr
26++12/u3+PUl0lk7ORqYhKc1X4wBUYARAY2wy
0JRECZUK9Dgo9DJ8G1TiRGsRwmPBNuPglucach
3OICok07vwnqcs2gUkcgPjIIYlLVIdKhmRcwXp
8vxnovQuBU9Czotc0SWELE9ZDkYjkky0jZbosS
Vg2cr3EVNNrwxIzXQKkylbMzLfAl2rUd+Jzkbo
fU0kpOPAQlAJgA5IImE5DqgQvUjZIPTLKCx4vM
MmZhsSpVSpcbBleUBY7DqTM0L8wZhr5UZtbzLq
4+DE11CCa6dhe6XGmfFjpgRpxxZUWt9t7ylf8c
CuMowlXU2mHz59GC0mvVF/MZl/fX/9aVZ6s4Y5
3Vhf2JppsDn0aNz4Hn17T02yVaJLQO2RKGGCJC
wGt6aMx3CLIpyQoTP8V4LmraE5PNllmwF/PvRr
dUvHInIeTevjs2aVgbfEBwfRW2cb6Daq8ePAot
Ca585xlBl0ZlepZDRM6cKwY8pylrE/zD6M1GZF
Ngy2N/xpHAzIgAwv8A8HBNUJQevpkPyUDAdB3w
DcGJhugpMz0qe9GenT8zNKiDRB2bB3GZBd2W5Z
rJNx8A55DCYMpvt/oEQpV7iBZaT2YN2ClC+NQu
+S4H/6jrybDgflR4hfnWh8vlVdd/ZAukPxKgzJ
DYN8AzmLKQlDq6IwDIzXZDGwHF02XyGNeAZHTs
82bRicDCvpgq2CSYt5GVXrSmRjpCfzgtzfvq45
65ouG5tXMJkgf6gBGcaQ0t1Vb/BWBZVDSjQX0N
vz2E+GNUJRH3oMBllSc8K6PL+5bDy/VxHNAf0b
yGRHNBAhueD5ihPFU05wrwn9XigNijwWQDQGFx
A1pmoWc4JdNDW5XfAemXMUKXRRQAwkxnRJI5CI
W9RASzaVaHGW01h/vCwT5ELnM4S6F+kSviQZQ/
zHQm24+O+ff9Ux2yOUt+FZocGFjmwxBstuUJeX
KvBS1dZx6B5tWApNsmovNc3X9Uoq1WoZtzRbMF
yFAInyGuQxuu+RVHokvajcfSxghduGoPCssQVe
W8iVi2NrXtEMUqZ0uQvean7BEXWCQ/Vt5U1fKm
dUrlgeImWv3gzEU73KKbKjC4hJ96oFYGole5P4
FjgcHdkGY3fnhg4uDS9plCmhyRrXCuOArDa8Tc
udeD5/zEAX4pns4V/naxatfdDK2H9ywoo2zcBM
g7kb8b7uDIOyd/+INUY3VmAu0/b+1DlMPQaN9u
/BiUTi6d0ZPXEUgasY9g52wpUOfFBuiRWzW9nQ
HDxP91eW665TZCqaWvGLqw0602zH2X/RsWpmef
BIeIQ3LgXxF1DFpq8XMwW1RaRbXEHRvREN6sVm
NE0nP+Cn7XSTBC1bPMHvDprsJ8SgNrBkrM7yvQ
RBJc1j3uv1XpanWoDQl2q7bsrfE8F+AIVPAxpj
dns23k5XVSGnCsvOhtzLkp22h3Pa4VI1o8y7qq
sC3vZQ07RH4C0511iOl2baHGlrZnuHERGQx/V+
mI87V977NbARd9W/rY2i8rGMrwX6eBDKtj61vG
ofrLi5Z+8Y7omM67022ZRKTWVzgtq2VNS210Kk
u9ryWuDbDu+1yNxvXB2ewFHfhc1Lw9YEeUX6JD
PlRLnPHny+cdNhe7g2vlnwp6Mnim8YvjEr0w+m
b+JfP7Tc7h6kzYvSYG5ehDZZXnjJ0o3NikVneu
QbfIdVs37mqxNXGmLXuap0b0z/sA4/TLBo9Jli
EOuwf8abjHdX8k3tZdNG7eQBFpzXGaf09QD4so
lMcUITLmlXHXV6Sd6Tj2+u1frEsvZBfQO1h2j2
z9+v7a8FLC8MJ48CeiZeX7hXe+UR1jTyZW+N+v
XdeuKLqnYyveoGNx/V6fUucN9Sc1qBct0qIdiv
IxnByo+lhKpxP4MQJSP3+8R3m1ad1GiVP1D03a
85/wFQSwECFAAUAAAACAAAACFQzG7sEtkZAABo
bgAABwAAAAAAAAAAAAAAAAAAAAAAYXBwLmNzc1
BLAQIUABQAAAAIAAAAIVA1fODM5y0AAASRAAAG
AAAAAAAAAAAAAAAAAP4ZAABhcHAuanNQSwECFA
AUAAAACAAAACFQ9AE2YRZgAQD4XwEAEwAAAAAA
AAAAAAAAAAAJSAAAZm9udHMvYXJjaGl2by53b2
ZmMlBLAQIUABQAAAAIAAAAIVAvlD31lwcAACQR
AAANAAAAAAAAAAAAAAAAAFCoAQBmb250cy9PRk
wudHh0UEsBAhQAFAAAAAgAAAAhULsxtBLdBQAA
3hEAAAoAAAAAAAAAAAAAAAAAErABAGluZGV4Lm
h0bWxQSwUGAAAAAAUABQAdAQAAF7YBAAAA
'@

# ======================= Arranque =======================
[AppDomain]::CurrentDomain.Add_UnhandledException({ param($s, $e) Write-CrashLog $e.ExceptionObject 'proceso' })
if ($env:FT_TEST -ne '1') {
    try { $dlst = Get-ModeState; if ((@(@($dlst.dlPaused) | Where-Object { $_ }).Count -or $dlst.odPath) -and -not (Test-GameRunning)) { Resume-Downloads; Log 'âœ“ Descargas de Windows reanudadas (no habÃ­a ningÃºn juego abierto)' } } catch {}
    Start-WebUI
}