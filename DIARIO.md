# Diario de Miki Tweaks

Este archivo es la memoria del proyecto. Claude lo lee antes de trabajar y apunta aquí todo lo que hace, con fecha.
Los cambios de cada versión, para los usuarios, están en `CHANGELOG.md`.

## Resumen

- **Qué es:** una app para Windows (PowerShell + WPF) que optimiza el PC para jugar en competitivo.
- **Qué hace:**
  - Escanea el hardware, Windows y los juegos, y propone solo los ajustes que tienen sentido.
  - Benchmark de FPS y latencia (con PresentMon).
  - Herramientas de red: bufferbloat y ruta hasta los servidores.
  - Modos de un clic.
  - Diagnóstico y limpieza.
- **Seguridad:** todo se puede deshacer.
- **Idiomas:** español e inglés.
- **Dónde está:**
  - Repositorio: `mikimagdalenius-dev/miki-tweaks`.
  - Web: https://mikimagdalenius-dev.github.io/miki-tweaks/
- **Actualización:** desde la 8.5 se actualiza sola.

### Quién ha hecho qué

- **Miki:** la idea, las decisiones y las pruebas en su PC.
- **Claude:** el código, los tests, la web, las capturas y las publicaciones. Hace commit, push y releases él mismo.

### Cómo se publica

1. Añadir una sección `## X.Y` en `CHANGELOG.md`.
2. Ejecutar `.\publicar.ps1 X.Y`. El script hace las comprobaciones, los tests, `version.json`, el ZIP, el push y la release.

Antes de publicar, probar abriendo `github\Abrir Miki Tweaks.cmd`. No hacer push del script sin publicar versión: la huella de `version.json` fallaría.

## Estado (02/12/2026)

- **Versión 10.0 publicada (02/12):** el rediseño «minimal negro» (Miki lo probó: «ya lo he probado, publica todo») y la revisión de seguridad. Tests 33/33, CI en verde, canal y huella comprobados desde fuera.
- **Versión 9.1 publicada:** 6 ajustes nuevos sacados de estudiar vídeos y otras apps. **9.0.1:** arregla la suspensión a los 10 min. **9.0:** menú de 5 entradas con pestañas, inicio guiado y estilo renovado. A Miki le gusta más así.
- **Lo próximo:** Miki pasará la app a 5-10 amigos. Hasta tener sus comentarios, no añadir funciones nuevas.
- **Sin probar en uso real:**
  - ventanas emergentes;
  - Benchmark;
  - tests de red con resultados;
  - ajustes que necesitan admin;
  - el botón "Copiar informe".
- **Ideas para más adelante:**
  - firma digital (SignPath), cuando haya usuarios;
  - recomendar "Quitar Widgets" si a algún amigo le falla "Sin Widgets".

## Registro

### Antes del 10/11/2026
- Versiones 7.7 a 8.2. Las copias están en `Desktop\Miki Tweaks\versiones-antiguas-7.7-a-8.2.zip`.

### 10/11/2026
- **8.3:** estado inicial en GitHub.
  - Protección de la carpeta de datos.
  - Las copias ya no se pierden al deshacer los ajustes de red.
  - Aviso de NVIDIA en portátiles.
- **Canal de actualizaciones y web:**
  - script de publicación;
  - tests con Pester;
  - GitHub Actions;
  - plantilla de fallos.
- **8.4 y 8.4.1:**
  - capturas en español e inglés;
  - descarga directa en la web;
  - releases con el nombre fijo `Miki-Tweaks.zip`.
- **8.4.2:** ajustes más claros y plurales correctos.
- **8.5:** se actualiza sola en segundo plano.
- **8.5.1:**
  - Arreglado: en Windows 11 se creía en Windows 10.
  - Los ajustes aplicados por error salen en Limpieza.
- **8.5.2:** "Sin Widgets" solo aparece si están instalados, y nuevo "Quitar Widgets".
- **8.5.3:** el Modo Juego ya no deja Windows Update en pausa durante semanas.

### 13/11/2026
- **9.0:** rediseño con menú de 5 entradas y pestañas, inicio guiado ("Optimizar ahora" y siguientes pasos) y estilo renovado.

### 25/11/2026
- **9.0.1:** Miki notó que el PC se suspendía a los 10 min. Causa: el Modo Juego activa «Máximo rendimiento», que trae 10 min de pantalla, y con espera moderna (S0) apagar la pantalla suspende el portátil. Ahora, al cambiar de modo, el plan nuevo copia los tiempos de pantalla y suspensión del plan actual (`Copy-PlanTimeouts`). Probado que powercfg deja escribirlos sin admin.
- **9.1:** Miki pidió estudiar vídeos y otras apps. Se estudiaron 14 vídeos (subtítulos) y los ajustes de WinUtil y Win11Debloat; el resumen está en la wiki, en `Aprendizajes/Windows - optimizar para juegos (qué funciona y qué es mito).md`. Miki eligió 6 cosas y se hicieron:
  - caché de sombreadores de NVIDIA a 10 GB (perfil global, `CtNvDrs::Global`);
  - «Apagar VBS del todo» (`win_vbs`), que sale si la Integridad de memoria está quitada pero VBS sigue en marcha, como en el PC de Miki;
  - «Finalizar tarea» en la barra de tareas;
  - sin apps de fabricantes al conectar dispositivos;
  - sin Copilot, Click to Do ni anuncios de M365;
  - Explorador sin adivinar el tipo de carpeta y con extensiones visibles;
  - el Modo MSI ya no se propone si la gráfica ya usa MSI (IRQ por encima de 2^31).
  Tests: 33/33. GitHub dio error 500 en el push (al reintentar entró) y en la release (se reintenta sola).
- **Rediseño 10.0 («minimal negro»), aplicado pero SIN publicar ni hacer commit:** Miki eligió la maqueta D entre 4 (`docs/maquetas/2026-11-25/`; diseño en `docs/superpowers/specs/2026-11-25-rediseno-minimal-design.md`).
  - Hecho:
    - paleta negra y acento naranja `#FF6A2B`, que es el de por defecto;
    - pestañas arriba: Limpieza y Red pasan a ser propias, y Ajustes va en la esquina;
    - columna izquierda con el título, el número grande y «Aplicar N recomendados →» (que marca y aplica);
    - los ajustes, en filas con línea (al pulsar se ve el motivo);
    - el Inicio con la puntuación en grande, los pasos 01-03 y el modo en píldoras;
    - la bienvenida y el escaneo en dos columnas;
    - las tarjetas de ancho completo, en filas;
    - textos en inglés.
  - Revisado con capturas reales a 1160×780 y a 1000×660, en español y en inglés (galería de Obsidian).
  - `herramientas/capturas.ps1`: nuevos `-CapW` y `-CapH`, y sale con `[Environment]::Exit(0)` porque las consultas en segundo plano dejaban colgado el proceso.
  - **Falta:** que Miki la pruebe en su PC; después, commit y publicar la 10.0. Las cajas en cuadrícula (Rendimiento en vivo, Modos, Benchmark) mantienen la caja a propósito.

### 02/12/2026
- **Revisión de seguridad y limpieza** (Miki: «haz la misma revisión que en el juego de Roblox»). Sobre el 10.0 sin publicar: va con esa versión.
  - Bien ya: la carpeta de la app protegida (solo admin escribe, porque las tareas la ejecutan como admin); actualización solo por https, con huella SHA-256, sintaxis y versión comprobadas y copia `.anterior`; PresentMon solo con firma de Intel; los perfiles solo marcan ajustes que existen; todo lo de fuera pasa por `Esc` antes de entrar en el XAML; sin claves en el repo.
  - Arreglado:
    - la actualización descargaba a `%TEMP%` y copiaba después: un programa sin permisos podía cambiar el archivo entre la comprobación y la copia y conseguir admin sin aviso → ahora se descarga y comprueba en memoria y se escriben esos mismos bytes;
    - el botón del driver NVIDIA abría lo que devolviera la web de NVIDIA sin comprobar que fuera `https://`;
    - firma de PresentMon: el firmante tiene que empezar por `CN=Intel Corporation,` (antes valía cualquier nombre que lo contuviera; comprobado con el PresentMon actual);
    - «Copiar informe» (se pega en GitHub, que es público) quita la carpeta y el nombre de usuario y el nombre del PC.
  - Limpieza: quitados `Chip`, `New-HwCard`, `New-NavIcon` y `$ImpactStyle` (sin uso desde el rediseño); `Get-History`/`Add-History` → `Get-ChangeHistory`/`Add-ChangeHistory` (se llamaban igual que comandos de PowerShell).
  - Probado: sintaxis 0 errores, PSScriptAnalyzer 0 errores, tests 32/33 (falla solo la huella de version.json, que se rehace al publicar); la actualización real de la 9.1 sobre una copia (instala, guarda la anterior, rechaza huella y versión falsas, no deja nada en TEMP); el informe sale sin datos personales; capturas de Historial y Salud.
  - **Para el CHANGELOG de la 10.0:** «Más seguridad: la actualización se comprueba en memoria antes de instalarse, el botón del driver solo abre enlaces seguros y el informe de errores ya no incluye tu nombre de usuario ni el del PC».
  - Al probar, el código nuevo rechazaba un script bueno por el BOM del principio: arreglado antes de publicar nada.
- **10.0 publicada** (Miki lo probó en su PC). CHANGELOG con el diseño y la seguridad; 33/33 tests; CI en verde en main y en v10.0; `version.json` del canal = 10.0 y la huella coincide con el script de la etiqueta; el ZIP de la web responde. Las maquetas y la especificación del diseño se quedan fuera del repo (en `.git/info/exclude`): `docs/` es la web pública.

### 03/12/2026
- Miki pidió mirar **Kirillian Tweaks** (kirilliantweaks.com). Es de pago (24,99/39,99/49,99 $), con licencia atada al HWID y verificación por Discord, y no tiene lista pública de ajustes ni benchmarks. Lo único reseñable es el punto de restauración antes de cada cambio y el «aplicar/deshacer» de un clic, que Miki Tweaks ya hace mejor (ajuste a ajuste). No se copió nada.
- Miki: «nuestra app es bastante caca en diseño, quiero algo espectacular». Propuesta: interfaz en HTML dentro de WebView2 (instalado en su PC, v158), con la lógica en PowerShell. Hechas 3 maquetas animadas del Inicio en `docs/maquetas/2026-12-03/` (fuera de git): A Telemetría, B Aurora, C Cinético. Vídeos y capturas en la galería de Obsidian. **Falta:** que Miki elija; luego, una prueba real con WebView2 desde PowerShell 5.1.
- Miki eligió la **C (Cinético) con la paleta de la A** (azul hielo `#3DD8FF` sobre grafito `#0A0C0D`): `c2-cinetico-hielo.html`. Siguiente paso: prueba real con WebView2.
- **Prototipo con WebView2 funcionando** en `Documents\Claude\Miki Tweaks\prototipo-web\` (fuera del repo; se abre con `Abrir prototipo.cmd`). Ventana WPF sin marco + WebView2 1.0.4370.26 (DLL firmadas por Microsoft en `lib\`) + la C2 en `web\index.html`, con la fuente Archivo local. Puente: la página manda `postMessage` y PowerShell responde con `PostWebMessageAsJson`. Datos reales en la cinta (CPU, temperatura de la GPU con nvidia-smi, RAM, Hz, build); «Optimizar» escribe y vuelve a leer `HKCU\Software\MikiTweaks-Prueba`, y «Deshacer la prueba» lo borra. Seguridad: carpeta virtual `https://app.miki-tweaks.example/`, navegación bloqueada fuera de ese origen, sin ventanas nuevas, mensajes solo de ese origen, CSP y DevTools apagadas. `-Captura <carpeta>` hace la prueba automática (capturas, optimizar y deshacer): pasó. **Falta que Miki pruebe:** arrastrar la ventana, redimensionar, minimizar, maximizar y cerrar.
- **Fase 1 del rediseño web hecha** (rama `interfaz-web`, sin subir ni publicar). Plan en `docs/superpowers/plans/2026-12-03-interfaz-web.md` (fuera de git). La sección «Interfaz web (WebView2)» va al final de `MikiTweaks.ps1` y solo se activa con `-Web`/`MT_WEB=1`: reutiliza la lógica y redefine lo que pintaba WPF (`Show-AppToast`, `Log`, `Get-Score` con `$t.Want`…). Se ha pasado: bienvenida, escaneo, Inicio (puntuación tipo cuentakilómetros, pasos, modos, juegos, equipo, diagnóstico), secciones de ajustes con interruptores, barra de pendientes, aplicar/deshacer con registro, barrido «+N» y reinicio. Lo demás sale como «todavía en la versión clásica». Archivos: `ui/`, `lib/` (DLL de WebView2), `herramientas/capturas-web.ps1` (capturas sin admin; `-Qa` mete un ajuste falso en `HKCU\Software\MikiTweaks-QA` para probar aplicar y deshacer) y `Probar interfaz nueva.cmd`. Probado: español e inglés (21 textos nuevos al diccionario), 1160×780 y 1000×660, escaneo real, aplicar y revertir. Tests 32/33 (solo falla la huella, como siempre sin publicar).
- **Fases 2, 3 y 4 del rediseño web hechas** (rama `interfaz-web`, commits c495b42 y 6b2a4fc; sin subir ni publicar).
  - Sistema de paneles: PowerShell manda una lista de bloques (títulos, filas, tablas, cifras, gráficas, notas, tarjetas de modo, registro, monitor) y la página solo los pinta; los botones devuelven `{cmd:'act', key, a, v}` y PowerShell comprueba la acción antes de hacer nada.
  - Fase 2: Modos (página entera), Ajustes (perfil, punto de restauración, deshacer todo, perfiles para otro PC, color, idioma, bandeja, informe semanal, actualizaciones de la app, carpeta de datos), Historial, Registro, Caché y temporales, Actualizaciones (driver NVIDIA y Windows Update). Las confirmaciones salen dentro de la ventana, no en cuadros de Windows.
  - Fase 3: Rendimiento en vivo (6 cifras con gráfica de 60 s, procesos que más gastan, latencia a regiones), Benchmark (juego, duración, nombre, última medición, gráfica de fotogramas, comparar, compartir, historial con borrar), herramientas de Red (bufferbloat y ruta, debajo de los ajustes de Red), Periféricos (firmware oficial y test de polling) y Salud (BIOS, discos, reparar Windows).
  - Fase 4: el asistente del perfil en pantalla propia (pregunta grande a la izquierda, tarjetas a la derecha), que sale solo la primera vez; comprobar actualizaciones al abrir; aviso dentro de la ventana si cierras con una tarea a medias. La bandeja no cambia (es el menú de Windows y abre la app con `Open-MainApp`).
  - Traducciones: la herramienta de capturas en inglés apunta los textos sin traducir (`sin-traducir.txt`); añadidas 41, solo quedan nombres propios.
  - **Fallo pillado:** la prueba del asistente activó de verdad el Modo Trabajo en el PC de Miki (plan Equilibrado). Devuelto a Modo Juego al momento (plan Máximo rendimiento, tareas automáticas intactas) y `capturas-web.ps1` ya no cambia modos ni tareas programadas: solo lo anota en la carpeta aislada.
  - Probado con capturas en español e inglés (galería de Obsidian). Tests 32/33 (solo la huella).
  - **Falta (fase 5):** que Miki pruebe la interfaz nueva con `Probar interfaz nueva.cmd`; después meter `ui/` dentro del script al publicar, DLL en el ZIP y descarga de respaldo con huella fija, quitar la interfaz WPF y publicar la 11.0.
- **Fase 5 y 11.0 PUBLICADA** (Miki: «venga haz fase 5 ya»).
  - Quitada la interfaz WPF con un script que usa el árbol de sintaxis: la ventana XAML, sus eventos, las funciones repetidas (gana la versión web) y 60 funciones que solo usaba la WPF, buscadas recorriendo desde lo que sí se ejecuta. De 7.248 a unas 4.800 líneas. Se queda WPF solo como ventana de WebView2 y para dibujar la imagen de «Compartir resultado».
  - `ui/` va dentro del script como ZIP en base64 (`$WebUiPack`, al final). La genera `herramientas/empaquetar-ui.ps1`, que `publicar.ps1` llama antes de la huella. El ZIP sale siempre igual: orden y fecha fijos y saltos de línea LF, porque la CI de GitHub saca los archivos con CRLF. Va en líneas de 38 caracteres porque el escáner de claves confundía trozos con tokens de Cloudflare. La app instalada lo saca a `app\ui-<huella>`.
  - DLL de WebView2: en `lib\` del ZIP. Se cargan siempre desde `app\lib` (solo admin escribe) y solo si su SHA-256 coincide con el fijado en el script. Si faltan, por ejemplo al actualizar desde la 10.0, se bajan del paquete oficial de NuGet 1.0.4370.26 (9,8 MB) y se comprueban en memoria antes de escribirlas. Huellas del cargador para x64, arm64 y x86. Si falta el motor WebView2 (algún Windows 10), sale un aviso que abre la descarga oficial.
  - Tests: los de las plantillas WPF se cambian por 4 de la interfaz web: el paquete al día, las huellas de las DLL, que la página no cargue nada de fuera y que no quede WPF. Resultado 35/35. `herramientas/capturas.ps1` (WPF) borrada; `capturas-web.ps1 -Empaquetada` prueba como la app instalada (sin carpetas ui ni lib, con descarga real de NuGet).
  - Arreglado: en inglés la pestaña Red salía «Red» porque el color «Rojo» se tradujo como «Red», y el traductor no retraduce lo que ya es una traducción. Ahora el color es «Crimson»; comprobado que no hay más choques así.
  - Probado: recorrido de todas las páginas, aplicar con el ajuste falso de QA, monitor, caché, actualizaciones, como instalada (descarga de NuGet) y arranque real con admin en el PC de Miki. Capturas de la web y del README rehechas en es/en.
  - Publicada: CI en verde en main y en v11.0, la huella de `version.json` coincide con el script de la etiqueta y el ZIP de la web (555 KB, con `lib`) se descarga.
  - **Falta:** que Miki la use. Su copia instalada se actualizará sola a la 11.0 al abrirla. Si a alguien le falla, mirar `errores.log` (por ejemplo, «descargar WebView2»).
- **11.0.1 publicada: fallos de la interfaz nueva.** Miki vio dos: la cinta de abajo iba «superrápido» y el 100 salía cortado. Además se recorrieron todas las páginas con capturas y salieron tres más.
  - Cinta: el PC de Miki tiene las animaciones de Windows apagadas (el propio ajuste «Sin animaciones de ventanas» lo hace), WebView2 lo pasa como `prefers-reduced-motion` y la regla ponía las animaciones infinitas a 0,01 ms en bucle. Ahora también `animation-iteration-count:1`: la cinta y los parpadeos se quedan quietos. Ojo: con esa opción de Windows la app no anima nada (es lo correcto para quien la apaga por accesibilidad).
  - El 100: el espaciado negativo estrechaba la caja de cada cifra y `overflow:hidden` cortaba los ceros (salía «1CC»); además 3 cifras a 250 px no caben en la columna. Sin espaciado negativo y con 3 cifras se usa `--h` 180 px (150 px en ventana pequeña). Las tiras del odómetro se mueven en `calc(n * var(--h))`, así que al cambiar el tamaño de la ventana ya no se quedan a medias.
  - Modos: el título de las tarjetas usaba la clase `.mt`, igual que las casillas del monitor (fase 3), y heredaba su fondo, relleno y letra de 34 px. Los estilos del monitor van ahora con `.mon .mt`.
  - Benchmark: «18,4 ms» y «1,2 /min» se salían de su casilla; el tamaño se ajusta al ancho de la casilla (`cqi`).
  - Actualizaciones: la fecha del driver salía en inglés («Tue Dec 01, 2026»); ahora es 01/12/2026.
  - Probado con capturas a 1160×780 y 1000×660 (también `-Empaquetada`). Tests 35/35. La huella de `version.json` coincide con el script de la etiqueta.
- **11.0.2: logo nuevo «M.»** (Miki: «cambia el logo a uno que se parezca a la app»). Tres propuestas en la galería de Obsidian (A «M.», C anillo, D hielo; la B se descartó porque se leía «IVI»). Miki eligió la A: M blanca Archivo 800 con el punto cuadrado azul hielo, sobre grafito con brillo, como el nombre MIKI.TWEAKS de la interfaz.
  - El logo ya no se dibuja con GDI+: `$LogoIco` lleva el .ico en base64 (PNG de 256, 64, 48, 32, 24 y 16 px dibujados uno a uno con Playwright) y `New-AppIcon` lo escribe; el `logo.png` es la imagen de 256 que va dentro. Con `logo.v3` se regenera en las copias instaladas, y el .exe se recompila con el icono nuevo al cambiar de versión. Herramienta: `docs/maquetas/2026-12-03/logos/` (`logos.html`, `iconos.py`, `avatar.py`; fuera de git). Web y README: `docs/img/logo.png` y `docs/favicon.ico`.
  - Fallo pillado por los tests antes de publicar: `MikiTweaks.ps1` está en CRLF en la copia de trabajo y la sustitución buscaba el final de la función con LF, así que borró medio script. Se restauró con git y se rehízo.
  - Foto de perfil de GitHub: la API no deja cambiarla y la extensión de Chrome no estaba conectada. Imagen cuadrada lista en `Imágenes\Miki Tweaks - foto de GitHub.png` para que Miki la suba en github.com/settings/profile.
