# Cambios

## 11.0.2
- **Logo nuevo** a juego con la interfaz: una «M.» con el punto azul hielo sobre grafito, como el nombre de arriba a la izquierda. Sale en el icono del escritorio, la barra de tareas, la bandeja y la web.

## 11.0.1
Arreglos de la interfaz nueva:
- **La cinta de abajo ya no corre a toda velocidad** si tienes las animaciones de Windows apagadas (por ejemplo, con «Sin animaciones de ventanas»): ahora se queda quieta y se lee.
- **El 100 de la puntuación ya no sale cortado**, y el número se recoloca bien al cambiar el tamaño de la ventana.
- **Modos:** el título de cada tarjeta salía enorme y metido en una caja oscura.
- **Benchmark:** las cifras de latencia y tirones ya no se salen de su casilla.
- La fecha del driver nuevo de NVIDIA sale como el resto (01/12/2026) en vez de en inglés.

## 11.0
Interfaz completamente nueva, con animaciones:
- **Diseño «cinético» en azul hielo sobre grafito:** la puntuación rueda como un cuentakilómetros, las secciones entran con movimiento y abajo corre una cinta con datos en vivo (procesador, gráfica, temperatura, RAM, pantalla).
- **Toda la app pasada al diseño nuevo:** Inicio, ajustes, Modos, Benchmark, Rendimiento en vivo, Red, Periféricos, Salud del PC, Caché, Actualizaciones, Historial y Ajustes.
- **Rendimiento en vivo con gráfica del último minuto** en cada dato y el ping a cada región de servidores.
- **Benchmark más claro:** la gráfica de cada fotograma, la comparación en una tabla y el historial con botón para borrar.
- **Asistente del perfil en pantalla grande,** con las opciones en tarjetas.
- **Las preguntas salen dentro de la ventana,** sin cuadros de Windows.
- Atajos: F5 vuelve a escanear y Esc cierra los avisos.

Por dentro:
- La ventana usa Microsoft Edge WebView2, que ya viene con Windows 11. Si falta (algún Windows 10), la app avisa y abre la descarga oficial.
- Los componentes de WebView2 van en la carpeta lib del ZIP. Si actualizas desde la 10.0, se descargan solos una vez del paquete oficial de Microsoft, y solo se usan si su huella coincide exactamente.

## 10.0
Diseño nuevo, «minimal negro»:
- **Negro puro con un solo color de acento** (naranja por defecto; los demás temas siguen en Ajustes), letra grande y fina y menos cajas.
- **Pestañas arriba:** Inicio, Juegos, Windows, Limpieza, Red y Herramientas, con Ajustes en la esquina.
- **Cada sección con su resumen a la izquierda:** cuántas mejoras quedan y un botón para aplicar las recomendadas de una vez.
- **Ajustes en filas:** pulsa una para ver por qué se recomienda.
- **Inicio más claro:** la puntuación en grande, los pasos a seguir y el modo activo.

Más seguridad:
- La actualización automática se descarga y se comprueba en memoria antes de instalarse.
- El botón para descargar el driver de NVIDIA solo abre enlaces seguros (https).
- PresentMon se acepta solo si lo firma Intel Corporation.
- «Copiar informe» ya no incluye tu nombre de usuario ni el nombre del PC (se pega en GitHub, que es público).

## 9.1
Ajustes nuevos, sacados de comparar con WinUtil y Win11Debloat y de vídeos que miden cada ajuste con benchmarks:
- **Caché de sombreadores de NVIDIA a 10 GB:** si la caché se llena, el driver borra sombreadores y el juego vuelve a dar tirones en zonas por las que ya pasaste.
- **Apagar VBS del todo:** desde Windows 11 24H2, quitar la Integridad de memoria no apaga VBS, que es lo que de verdad cuesta FPS. Si VBS sigue en marcha, la app lo detecta y te lo ofrece.
- **«Finalizar tarea» con clic derecho** en la barra de tareas, para cerrar un juego congelado al momento.
- **Sin programas que se instalan solos** al conectar un ratón, unos cascos o un monitor (Razer, Logitech...).
- **Sin Copilot, Click to Do ni anuncios de Microsoft 365** en Configuración.
- **Explorador más rápido y con extensiones visibles.**
- **Modo MSI:** ya no se propone si la gráfica ya lo usa. Las RTX 30 o posteriores, las RX 6000 o posteriores y los drivers recientes lo activan solos, aunque el registro no lo diga.

## 9.0.1
- **Corregido:** al activar el Modo Juego, el PC podía suspenderse a los 10 minutos sin tocarlo. El plan «Máximo rendimiento» trae de fábrica apagar la pantalla a los 10 min, y en los portátiles con espera moderna eso suspende el equipo. Ahora, al cambiar de modo, el plan nuevo recibe tus propios tiempos de pantalla y suspensión.

## 9.0
- **Nuevo diseño, más fácil de usar.** El menú pasa de ~20 entradas a 5: Inicio, Juegos, Windows, Herramientas y Ajustes. Cada una agrupa sus secciones en pestañas. No se ha quitado nada: todo sigue en su sitio, solo mejor ordenado.
- **Inicio guiado:** un botón grande «Optimizar ahora» aplica los ajustes recomendados, y debajo salen hasta 3 **siguientes pasos** según tu PC (driver nuevo, actualizaciones de Windows, espacio para liberar, medir tus FPS o elegir un modo).
- Aspecto renovado: más aire, esquinas más suaves, menos bordes, títulos más grandes y cabeceras más fáciles de leer.

## 8.5.3
- **Corregido:** el Modo Juego dejaba Windows Update en pausa mientras siguieras en ese modo, a veces semanas. Ahora las descargas solo se pausan con un juego abierto y vuelven unos segundos después de cerrarlo. Al abrir la app, si se habían quedado en pausa sin ningún juego abierto, se reanudan.
- Deshacer los ajustes de arranque (bcdedit), la hibernación y las tareas de telemetría ya no borra la copia del valor original si Windows no deja restaurarlo: avisa y se puede reintentar.
- Historial traducido al inglés y la línea de la pantalla en «Tu equipo» ya no se corta.

## 8.5.2
- **Sin Widgets:** ya no aparece si los Widgets no están instalados (antes salía siempre y fallaba en Windows 11 reciente).
- Nuevo **Quitar Widgets** en Limpieza → Apps preinstaladas: en las versiones recientes de Windows 11, Windows bloquea la directiva de Widgets y esta es la forma de quitarlos del todo. Se reinstalan desde la Microsoft Store.

## 8.5.1
- **Corregido:** al abrir la app desde su acceso directo, en Windows 11 se creía en Windows 10. Mostraba avisos de Windows 10, ocultaba ajustes de Windows 11, ofrecía ajustes de Windows 10 y buscaba el driver de NVIDIA para Windows 10.
- Si en tu Windows 11 se aplicó algún ajuste de Windows 10 por ese fallo, aparece en Limpieza marcado como «Aplicado por error» para que puedas deshacerlo.

## 8.5
- **Se actualiza sola:** al abrir la app busca la versión nueva, la descarga y la instala en segundo plano (con la misma comprobación de huella de siempre). Se usa la próxima vez que la abras, o al momento con «Reiniciar ahora» en Ajustes.
- Si una actualización falla, no molesta: la app sigue como estaba y lo vuelve a intentar al abrirla.

## 8.4.2
- Ajustes más claros: se quitan el campo del canal de actualizaciones y el botón «Preparar publicación», que solo servían para publicar la app. Las actualizaciones llegan siempre desde la web oficial.
- Frases en singular cuando toca («1 ajuste», «1 actualización pendiente»…), también en inglés.

## 8.4.1
- La app ya no deja archivos en tu escritorio cuando algo falla: el informe se guarda solo en su carpeta.
- Botón **Copiar informe** (en Ajustes → Carpeta de datos y en el aviso de error) para pegarlo al reportar un fallo en GitHub.
- En inglés, «Cache & temp files» ya no se corta en el menú lateral.

## 8.4
- **Más clara de leer:** los textos secundarios tienen más contraste.
- Cada juego luce su color en el Resumen y en el menú lateral.
- El nombre de la gráfica ya no se corta en «Tu equipo».
- La puntuación del Resumen y la del menú lateral siempre coinciden (tras cambiar de modo podían diferir).
- Barra de desplazamiento más discreta.

## 8.3
- **Ajustes avanzados con pruebas** para Windows 10 y 11 (solo aparecen si hacen falta): temporizadores de arranque en automático, modo MSI de la gráfica, sin Fault Tolerant Heap, el juego no baja de volumen en las llamadas, sin inicio rápido, Windows Update no cambia tus drivers, sin transparencias y sin marca de último acceso.
- **Seguridad:** la carpeta de la app solo la pueden modificar los administradores, así ningún programa puede usarla para conseguir permisos de admin sin el aviso de Windows.
- Al deshacer un ajuste de la tarjeta de red, si falla, ya no se pierde la copia del valor original y queda anotado en el informe de errores.
- El aviso semanal encuentra el driver de más modelos de gráfica NVIDIA (sobre todo de portátil).

## 8.2 · noviembre de 2026
- La app en **inglés y español**: detecta el idioma de Windows y tiene selector en Ajustes.

## 8.1
- **Compartir resultado:** imagen del antes y después del Benchmark, lista para redes y Discord.
- «Acerca de», botón para apoyar el proyecto y aviso de uso.

## 8.0
- Corregido un fallo de PowerShell 5.1 que podía dejar a medias «Aplicar cambios».
- El informe de errores indica la línea exacta y la sección abierta.

## 7.8
- **Herramientas de red:** test de bufferbloat y análisis de la ruta hasta los servidores.
- Prioridad de red para los juegos (QoS) y Wi-Fi estable para jugar.
- Pausar descargas de Windows Update y OneDrive mientras juegas.
- Aviso si el cable de red va a 100 Mbps en vez de 1 Gbps.

## 7.x
- Benchmark con PresentMon, modos, Modo Juego automático, perfiles de NVIDIA, salud del PC, soporte de Windows 10, historial de cambios y protección contra errores.
