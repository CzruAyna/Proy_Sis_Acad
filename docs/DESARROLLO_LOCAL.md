# Desarrollo y compilación local

Revisión del 21 de diciembre de 2026 sobre `e57f181`.
Los comandos se ejecutan desde la raíz del repositorio. La
[guía para agentes](GUIA_PARA_AGENTES.md) explica los flujos y el
[mapa del código](MAPA_DEL_CODIGO.md) permite localizar módulos y pruebas.
Para comprobaciones automatizadas, utilizar el
[aislamiento de datos](#aislar-la-ejecución-de-las-partidas-personales).

## Juego de escritorio Godot

### Requisitos

- Godot 4.7.2 para editar o ejecutar el proyecto desde el código fuente.
- Edición estándar con GDScript; no se necesita .NET. El juego ordinario no
  requiere Python, un servidor, una base de datos externa, `npm` ni credenciales.
- Python 3 para las herramientas de recursos y el empaquetador. Los scripts
  Python versionados usan su biblioteca estándar.
- Para exportar Windows: plantillas de exportación de Godot 4.7.2 y el preset
  `Windows Desktop` que ya está en `game/export_presets.cfg`.

### Ejecutar desde el proyecto

Desde la raíz del repositorio:

```powershell
godot --version
godot --path game
```

El primer comando permite comprobar que la versión del editor coincide. Si
Godot no está en `PATH`, reemplazar `godot` por la ruta al ejecutable local de
Godot 4.7.2.

Para abrir el editor, usar `godot --editor --path game`. El arranque sigue
`project.godot` → `scenes/main.tscn` → `scripts/game.gd` → `_ready()`.
El controlador carga preferencias y logros, configura el aspecto y abre el menú.
Las pantallas se construyen mayormente desde GDScript.

`res://` corresponde a `game/`, no a la raíz del repositorio. El juego utiliza
GL Compatibility, tamaño de referencia 1152 × 720 y mínimo 900 × 640.
Una preferencia de pantalla completa puede cambiar el tamaño de una captura.

### Exportar un ejecutable de Windows

En Godot, instalar las plantillas correspondientes a la versión 4.7.2 desde el
administrador de plantillas de exportación. Luego, desde la raíz:

```powershell
New-Item -ItemType Directory -Force -Path 'game/build' | Out-Null
godot --headless --path game --export-release "Windows Desktop" "build/SIS-INF.exe"
```

El resultado consta de `SIS-INF.exe` y `SIS-INF.pck` dentro de
`game/build/`. Mantener ambos archivos juntos. La carpeta de exportación está
ignorada por Git y no sustituye al código fuente del proyecto.

Para obtener el instalador, los paquetes de Linux y macOS y las sumas SHA-256
de la beta, consulta [Instaladores de la beta](INSTALADORES_BETA.md).

### Partidas y preferencias

El juego guarda las partidas, preferencias y logros en el directorio local de
usuario de Godot (`user://`). Las
partidas personales no están dentro del repositorio.

Las partidas y el perfil global son JSON; las preferencias usan `ConfigFile`
en `settings.cfg`, sección `game`. El almacén de espacios reconoce principal,
respaldo y formato antiguo. Consultar [Protección de partidas](AUDITORIA_GUARDADO.md)
antes de intervenir en compatibilidad o recuperación.

El nombre visible actual es SIS-INF. En Windows se mantiene la ruta de datos
anterior mediante la configuración explícita del proyecto, para conservar
partidas y preferencias. Detalle en [Exploración FNI](EXPLORACION_FNI.md).

## Pruebas y diagnósticos

Los resultados de cada revisión están en [Verificaciones](VERIFICACIONES.md).
GitHub Actions ejecuta todos los scripts de prueba. [Automatización](AUTOMATIZACION.md)

Las pruebas de Godot son scripts independientes dentro de `game/tests/` y se
ejecutan con el mismo motor:

```powershell
godot --headless --path game --script res://tests/test_student_simulation.gd
godot --headless --path game --script res://tests/test_game_integration.gd
godot --headless --path game --script res://tests/test_simulation_storage.gd
```

Las comprobaciones de grafo, navegación, interfaz e identidad visual también
están separadas por archivo en `game/tests/`. Las capturas gráficas requieren
un entorno de escritorio y no se ejecutan en modo `--headless`. Los documentos
de [diseño visual](DISENO_VISUAL_CAMPUS.md) y [simulación](SIMULACION_ESTUDIANTE.md)
incluyen los comandos y límites conocidos de sus áreas.

Para los motores recreativos y su integración:

```powershell
godot --headless --path game --script res://tests/test_recreation_models.gd
godot --headless --path game --script res://tests/test_recreation_ui.gd
godot --headless --path game --script res://tests/test_games_room.gd
```

## Elegir el ejecutable para los ejemplos avanzados

Los bloques siguientes usan PowerShell y la variable `$Godot`. Elegir una de
estas alternativas y comprobar que la versión comienza por `4.7.2.stable`:

```powershell
$Godot = (Get-Command godot -ErrorAction Stop).Source
& $Godot --version
```

En la copia local de Windows puede existir el ejecutable ignorado:

```powershell
$Godot = (Resolve-Path 'game/.tools/Godot_v4.7.2-stable_win64_console.exe').Path
& $Godot --version
```

`.tools/` no se distribuye con el código; otra copia necesita una instalación
del motor. En macOS el ejecutable está dentro de
`Godot.app/Contents/MacOS/Godot`. El empaquetador exige la versión exacta.

## Aislar la ejecución de las partidas personales

En Windows, aislar `APPDATA` antes de arrancar. Este ejemplo restaura el entorno
del proceso al terminar, incluso si se produce un error:

```powershell
$PreviousAppData = $env:APPDATA
$TestData = Join-Path (Get-Location).Path 'game/.test-artifacts/agente-appdata'
New-Item -ItemType Directory -Force -Path $TestData | Out-Null
try {
    $env:APPDATA = $TestData
    & $Godot --path game
} finally {
    $env:APPDATA = $PreviousAppData
}
```

Usar el mismo bloque con un comando de prueba o captura en lugar de abrir el
juego. En Linux, el equivalente para una ejecución es:

```bash
mkdir -p game/.test-artifacts/agente-xdg
XDG_DATA_HOME="$PWD/game/.test-artifacts/agente-xdg" godot --path game
```

El ejemplo Linux no aísla macOS. En ese sistema, comprobar la resolución de
`user://` y utilizar un entorno de prueba separado. Revisar también los dobles
de guardado o rutas propias que utilice cada suite.

## Importación y arranque breve

Después de abrir una copia nueva o añadir recursos:

```powershell
& $Godot --headless --editor --path game --import --quit
& $Godot --headless --path game --quit-after 120
```

El primer comando regenera importaciones; el segundo ejecuta un arranque breve
sin ventana. `--quit-after 120` cuenta iteraciones del motor, no segundos.
Conservar `.uid` y ajustes `.import` versionados; `game/.godot/` es caché
regenerable. Un arranque headless no verifica aspecto visual o instalación.

## Ejecutar todas las suites

Los `test_*.gd` son programas `SceneTree`; no necesitan complemento de pruebas.
Después de definir `$Godot`, este bloque aísla datos, importa recursos y registra
cada suite. Detiene la ejecución ante un fallo o error de script:

```powershell
$PreviousAppData = $env:APPDATA
$TestData = Join-Path (Get-Location).Path 'game/.test-artifacts/agente-appdata'
$LogDirectory = Join-Path (Get-Location).Path 'game/.test-artifacts/agente-tests'
New-Item -ItemType Directory -Force -Path $TestData, $LogDirectory | Out-Null
try {
    $env:APPDATA = $TestData
    $ImportLog = Join-Path $LogDirectory 'import.log'
    & $Godot --headless --editor --path game --import --quit 2>&1 |
        Tee-Object -FilePath $ImportLog
    if ($LASTEXITCODE -ne 0 -or
        (Get-Content -LiteralPath $ImportLog -Raw) -match 'SCRIPT ERROR:') {
        throw 'Falló la importación de recursos.'
    }
    $Suites = @(Get-ChildItem -LiteralPath 'game/tests' -Filter 'test_*.gd')
    if ($Suites.Count -eq 0) { throw 'No se encontraron suites.' }
    foreach ($Suite in $Suites) {
        $TestLog = Join-Path $LogDirectory ($Suite.BaseName + '.log')
        & $Godot --headless --path game --script ('res://tests/' + $Suite.Name) 2>&1 |
            Tee-Object -FilePath $TestLog
        if ($LASTEXITCODE -ne 0 -or
            (Get-Content -LiteralPath $TestLog -Raw) -match 'SCRIPT ERROR:') {
            throw ('Falló la suite: ' + $Suite.Name)
        }
    }
} finally {
    $env:APPDATA = $PreviousAppData
}
```

Un `SCRIPT ERROR:` es fallo incluso con salida cero. Algunas suites inducen
errores de disco para comprobar su manejo: leer su contexto y resumen, sin
confundir cada mensaje `ERROR:` con una prueba fallida.

El corte `e57f181` contiene 34 suites. El bloque descubre las existentes en el
checkout; no fija esa cantidad para futuras versiones. El workflow de
[CI](../.github/workflows/ci.yml) aplica además un tiempo máximo por proceso en
Linux. El bloque local espera a cada proceso: si se bloquea, interrumpirlo y
revisar el log. Los resultados históricos no sustituyen una ejecución nueva.

## Pruebas según el área

Los nombres corresponden a archivos dentro de `game/tests/`:

| Cambio | Suites de referencia |
|---|---|
| Motor y controlador | `test_student_simulation.gd`, `test_game_integration.gd`, `test_player_rules.gd` |
| Guardado y datos inválidos | `test_simulation_storage.gd`, `test_save_tamper.gd`, `test_global_profile_storage.gd`, `test_storage_recovery_ui.gd` |
| Pantallas y formularios | `test_frontend_campus.gd`, `test_compact_navigation.gd`, `test_ui_design.gd` |
| Temas, ruptura y píxeles | `test_ambient_layout.gd`, `test_cave_visuals.gd`, `test_dynamic_menu.gd`, `test_neon_visuals.gd`, `test_pixel_ui.gd` |
| Mallas | `test_graph_clearance.gd`, `test_graph_interaction.gd` |
| Historia y terminal | `test_career_story.gd`, `test_story_navigation.gd`, `test_career_presentation.gd` |
| Campus e interiores | `test_exploration.gd`, `test_exploration_navigation.gd`, `test_exploration_handoff.gd`, `test_building_interiors.gd`, `test_large_campus.gd`, `test_natural_campus.gd`, `test_grid8_and_cast.gd` |
| Aulas, servicios, opciones y logros | `test_classroom_layout.gd`, `test_campus_signs.gd`, `test_campus_services.gd`, `test_options_achievements.gd` |
| Rutinas, clases e inventario | `test_campus_life.gd`, `test_campus_routine.gd` |
| Mesas y recuperación recreativa | `test_recreation_models.gd`, `test_recreation_ui.gd`, `test_recreation_surface.gd`, `test_games_room.gd`, `test_eight_ball.gd` |

Ejecutar primero las suites relacionadas. Si cambia un contrato compartido,
guardado o navegación común, ampliar a la batería completa.

## Generar y conservar capturas

Los capturadores requieren escritorio y render; ejecutarlos sin `--headless`.
Usar datos aislados. El capturador general crea perfiles ficticios:

```powershell
& $Godot --path game --script res://tests/capture_frontend.gd
```

La salida está en `game/.test-artifacts/frontend/`; el script crea su carpeta.
Para comprobar recuperación real con imagen:

```powershell
& $Godot --path game --script res://tests/test_storage_recovery_ui.gd -- --capture
```

`--` separa los argumentos del motor de los del script. La imagen queda en
`game/.test-artifacts/partida-recuperada.png`.

`capture_interface_review.gd` escribe comparativas en
`docs/evidencias/interfaz/despues/`; con `-- --before`, en `antes/`. Son carpetas
versionadas: no sobrescribir el antes histórico con el código actual.
[Comparativas del cambio de interfaz](REQUISITOS_DE_MEJORA.md#evidencia-de-interfaz).

Los capturadores del catálogo completo y su ZIP en `.test-artifacts/` son
artefactos locales, no herramientas garantizadas de otra copia. Para capturar
páginas usar `go_to_page(index)`; `change_page` recibe un salto relativo.
Para los formularios, abrir primero Decanato y seleccionar el tipo real.

## Empaquetador por plataforma

La interfaz completa se consulta sin construir paquetes:

```powershell
python game/packaging/build_beta.py --help
```

Ejemplo de paquete Linux local, con las plantillas instaladas:

```powershell
python game/packaging/build_beta.py --godot $Godot --target linux --version 0.0.0-dev.1
```

Los destinos son `auto`, `all`, `windows`, `linux`, `macos`. Los presets se
llaman `Windows Desktop`, `Linux Desktop` y `macOS Desktop`. Windows necesita
`makensis` accesible o `--nsis` con su ruta y `--nsis-license` con su aviso.
La salida está en `game/build/beta/`: paquetes, fuentes y manifiesto SHA-256.
La configuración y la instalación de macOS deben verificarse en el sistema de
destino. Un ZIP generado no equivale a una instalación comprobada.

## Diagnóstico y cierre

| Síntoma | Qué comprobar |
|---|---|
| No se encuentra Godot | Ruta del ejecutable instalado; `.tools/` es opcional y local. |
| Recursos o clases no reconocidos | Versión 4.7.2, `--path game`, importación y primer error de script. |
| Prueba sin resumen | Errores de script que interrumpieron el recorrido antes de `quit`. |
| Aviso de certificados de Windows | Se observó en este entorno; distinguirlo de un error de script y revisar el resultado. No desactivar validación de certificados. |
| Captura vacía o no comparable | Render gráfico, espera de disposición/render, ventana, estado y página reales. |
| Plantilla o herramienta faltante | Versión, plantillas y requisitos del destino. |
| Partida antigua ausente | Directorio `user://`, nombre histórico, espacio y estado del almacén; conservar originales y copias. |

Registrar código de referencia, comandos ejecutados, resultados, evidencia y
límites. Una prueba headless no certifica usabilidad, datos institucionales,
sesiones prolongadas ni instalación en otros sistemas.
