# Mapa del código de SIS-INF

Revisión del 1 de enero de 2027 a partir de `e57f181`.
Inventario de los 77 archivos `.gd` de `game/scripts/`, agrupados por función.
Las rutas enlazan el código real; los nombres de funciones permiten localizar
las entradas sin depender de números de línea. Empezar por la
[guía para agentes](GUIA_PARA_AGENTES.md).

## Controlador, pantallas y aprendizaje

| Archivo | Qué contiene y dónde intervenir |
|---|---|
| [game.gd](../game/scripts/game.gd) | Nodo principal `Control`. `_ready()` carga preferencias/perfil global, configura tema y muestra inicio. `_make_page`, `_label`, `_add_button` y `_card` componen pantallas; coordina entradas, exámenes, opciones y guardado. |
| [student_campus.gd](../game/scripts/student_campus.gd) | `render`, `perform`, `open_office`, `open_request` y `exploration_objective`: vistas académicas, formularios, fichas y objetivos del recorrido. |
| [paged_view.gd](../game/scripts/paged_view.gd) | `CampusPagedView`: calcula cortes semánticos, controla foco y páginas. `change_page(delta)` es relativo; `go_to_page(index)` es absoluto. |
| [choice_picker.gd](../game/scripts/choice_picker.gd) | `CampusChoicePicker`: selector como botón, búsqueda, resultados paginados y señal `item_selected`; reemplaza listas que requieren desplazamiento. |
| [ui_design.gd](../game/scripts/ui_design.gd) | Tamaños tipográficos, espacio y colores de estado; `font_size`, `need_state` y `state_color`. La migración de tamaños de vistas especializadas sigue parcial. |
| [ui_components.gd](../game/scripts/ui_components.gd) | Indicadores de necesidades: `need` y `update_need`; barra, porcentaje, icono y aviso. No contiene todavía todos los componentes propuestos. |
| [ui_icons.gd](../game/scripts/ui_icons.gd) | Identificadores y carga con caché de 36 SVG originales de `assets/ui/icons/`; elección del icono de acción. |
| [curriculum_graph.gd](../game/scripts/curriculum_graph.gd) | Dibujo, encuadre, zoom, arrastre y ramas de la malla. Señales `subject_selected`, `semester_changed`, `layout_changed`, `branches_changed`. |
| [graph_routing.gd](../game/scripts/graph_routing.gd) | Validación geométrica de la disposición y distancias entre segmentos; soporte de conexiones legibles. |
| [graph_subject_popup.gd](../game/scripts/graph_subject_popup.gd) | Ficha superpuesta de materia; `open` y `close`, regreso al foco del grafo. |
| [course_glimpse.gd](../game/scripts/course_glimpse.gd) | Ilustración compacta de una materia dentro de su ficha. |
| [study_demo.gd](../game/scripts/study_demo.gd) | Controles de la demostración de estudio; `setup`, parámetro y actualización de explicación/modelo. |
| [study_model.gd](../game/scripts/study_model.gd) | Dibujos didácticos por familia de temas. Un dibujo genérico no garantiza cobertura pedagógica específica de cada materia. |

## Motor académico, datos y persistencia

| Archivo | Qué contiene y dónde intervenir |
|---|---|
| [student_simulation.gd](../game/scripts/student_simulation.gd) | Modelo `RefCounted`: validación de perfil/estado, catálogo indexado, inscripción, respuestas, historial, cambios de plan, documentos, pagos, auxiliatura y graduación. `snapshot()` expone datos para las vistas. |
| [catalog.gd](../game/scripts/catalog.gd) | `UniCatalog`: carreras, menciones, temas, descripciones, preguntas y acceso al catálogo curricular. Utilizar sus funciones de consulta para resolver materias. |
| [uto_curricula.gd](../game/scripts/uto_curricula.gd) | `UtoCurricula`: bloques comunes y finales por mención, siglas y prerrequisitos; `semesters`. Coordinar cambios con motor/datos. |
| [simulation_procedures.gd](../game/scripts/simulation_procedures.gd) | Definiciones de trámites, oficinas, documentos y pasos; `definition` y `current_step`. |
| [simulation_commands.gd](../game/scripts/simulation_commands.gd) | `execute` analiza comandos de la consola y llama al modelo; funciones `describe*` preparan explicaciones. |
| [simulation_save_store.gd](../game/scripts/simulation_save_store.gd) | Almacenamiento de espacios: `read_slot_result`, `save_slot`, `remove_slot`; validación, respaldo, compatibilidad antigua y mensajes de recuperación. |
| [global_profile_store.gd](../game/scripts/global_profile_store.gd) | Perfil global: `load_profile` y `save_profile`, preservación de dañados y escritura temporal; bloquea escritura si no puede conservar el original. |
| [achievement_board.gd](../game/scripts/achievement_board.gd) | Filtros de logros, medallas y progreso de la partida y del perfil. |
| [achievement_catalog.gd](../game/scripts/achievement_catalog.gd) | Definiciones de logros, compatibilidad de identificadores, evaluación, acumulaciones y presentación de secretos. |

### Contratos que atraviesan esas capas

- `Simulation.new(profile)` conserva una referencia al perfil. El motor
  sincroniza `profile["simulation"]` y campos derivados; no asumir que crear
  otra instancia produce una copia aislada. Para un escenario independiente,
  preparar un perfil separado o una copia profunda válida.
- Consultar `eligibility`, `planning_available`, `assistant_eligibility`,
  `excellence` y `snapshot` para presentar disponibilidad. Las operaciones como
  `enroll`, `start_term`, `answer`, `close_term`, `open_procedure`,
  `advance_procedure`, `pay` e `issue_document` devuelven diccionarios con
  `ok` y `message`, y datos adicionales según la acción.
- Las respuestas reciben el índice esperado: `answer(course, partial, correct)`,
  `assistant_answer`, `support_session` y `defense_answer` verifican su progreso.
  Respetar ese orden al reproducir un recorrido.
- `student_campus.perform` ejecuta el método del modelo, registra el resultado,
  pide guardado al controlador y reconstruye la vista. No cambiar directamente
  una nota o un trámite desde una función de dibujo.
- `game._save_profile()` captura exploración/sesiones, actualiza la fecha y llama
  al almacén. Un error de disco debe llegar a la presentación; no convertirlo
  en éxito ni interpretar datos inválidos como un espacio vacío.
- `read_slot_result` devuelve `profile`, `status`, `message`, `source`;
  `status` puede ser `empty`, `ok`, `recovered` o `invalid`. `read_slot` es la
  consulta simplificada y no ofrece por sí sola todo el contexto del aviso.

## Exploración, navegación y estado del campus

| Archivo | Qué contiene y dónde intervenir |
|---|---|
| [campus_exploration_ui.gd](../game/scripts/campus_exploration_ui.gd) | Coordinación de visita/partida, HUD, mapa, oficinas, mochila, celular, tiendas, clases, monumentos y mesas. `open`, `show_world`, `capture` y métodos `show_*`. |
| [campus_world.gd](../game/scripts/campus_world.gd) | `Control` jugable: entrada y movimiento, cámara, interiores, reloj, población, interacciones y render del mundo. `restore`/`snapshot` para estado espacial. |
| [campus_map.gd](../game/scripts/campus_map.gd) | Catálogo de edificios, puertas, aulas, pisos y estaciones; consultas de tamaños, accesos y obstáculos y migración de posición exterior. |
| [campus_overview.gd](../game/scripts/campus_overview.gd) | Mapa interactivo, centro, zoom y orientación; señales `view_changed`, `closed`. |
| [campus_inspection_overlay.gd](../game/scripts/campus_inspection_overlay.gd) | Inspecciones paginadas de monumentos, pisos y personajes; señales de cierre y acción. |
| [campus_room_layout.gd](../game/scripts/campus_room_layout.gd) | `make`: distribución recreada de un ambiente, dimensiones, mobiliario y accesos. |
| [campus_collision.gd](../game/scripts/campus_collision.gd) | Preparación de índices y consulta `can_stand` para colisiones exteriores. |
| [campus_routes.gd](../game/scripts/campus_routes.gd) | Construcción de rutas, línea libre y búsqueda de camino para desplazamientos. |
| [campus_life.gd](../game/scripts/campus_life.gd) | Población y rutinas persistentes, perros, caricias, visitas y migración de posiciones; `build`, `advance`, `snapshot`. |
| [campus_classes.gd](../game/scripts/campus_classes.gd) | Horarios, talleres, citas, conflictos, clase activa y textos de pizarra/tiempos. |
| [campus_load_lab.gd](../game/scripts/campus_load_lab.gd) | Modelo del reparto de carga y pila de asignaciones para deshacer. |
| [campus_services_ui.gd](../game/scripts/campus_services_ui.gd) | Catálogo de puestos, copias, repaso y prácticas optativas. |
| [campus_daily.gd](../game/scripts/campus_daily.gd) | Economía y necesidades, tiempo, rasgos, equipamiento, inventario, notas y botellas. `restore`, `snapshot`, `advance`, `buy`, `consume`. |
| [campus_scale.gd](../game/scripts/campus_scale.gd) | Constantes que coordinan escala exterior, velocidad, tamaño de personaje y huella. |
| [campus_cartography.gd](../game/scripts/campus_cartography.gd) | Lee el extracto local `fni_osm.json`, consulta geometrías y conserva atribución OSM/ODbL. |
| [campus_grid.gd](../game/scripts/campus_grid.gd) | Códigos y límites de las 64 celdas de revisión cartográfica. |
| [campus_floor_plan.gd](../game/scripts/campus_floor_plan.gd) | Dibujo de planos de planta para inspección, separado de la colisión del mundo. |

`campus_world` emite `progress_changed`, `context_changed`, `clock_changed` y
peticiones como `map_requested`, `activity_requested`, `minigame_requested`,
`vendor_requested`, `stairs_requested` y `backpack_requested`. La interfaz
conecta esas señales; no es necesario que el mundo conozca todas las pantallas.
Varias peticiones se conectan de forma diferida para terminar el despacho de
entrada antes de retirar su jerarquía de controles.

`campus_exploration_ui.capture()` recoge `world.snapshot()` y el checkpoint de
mesas antes del guardado. En visita libre usa memoria de sesión; en partida
escribe el grupo `campus_exploration` del perfil. Cambiar una puerta exige revisar
su geometría, colisión, punto de aparición, interacción y representación.

## Arte y geometría del campus

| Archivo | Responsabilidad |
|---|---|
| [campus_architecture.gd](../game/scripts/campus_architecture.gd) | Dibujo de edificios, árboles, canchas y plazas en pixel art. |
| [campus_terrain.gd](../game/scripts/campus_terrain.gd) | Preparación y dibujo de terreno, pasto, jardines y bosque. |
| [campus_roads.gd](../game/scripts/campus_roads.gd) | Red de caminos y aceras; pinta capas que permiten empalmes continuos. |
| [campus_landscape.gd](../game/scripts/campus_landscape.gd) | Geometrías de ambientación, rutas, agua, monumentos, obstáculos y destinos exteriores. |
| [campus_foliage.gd](../game/scripts/campus_foliage.gd) | Distribución, visibilidad y restricciones de vegetación. |
| [campus_perimeter.gd](../game/scripts/campus_perimeter.gd) | Cerco, ingreso, carretera y tránsito ambiental exterior. |
| [campus_labs.gd](../game/scripts/campus_labs.gd) | Doce ejercicios y dibujo de puestos de computación y bancos de ciencias. |
| [campus_service_art.gd](../game/scripts/campus_service_art.gd) | Arte de puestos, puertas y colocación de letreros sin solapes. |
| [campus_room_art.gd](../game/scripts/campus_room_art.gd) | Representación del mobiliario y detalles interiores según el layout. |
| [campus_landmark_art.gd](../game/scripts/campus_landmark_art.gd) | Texturas originales de monumentos y sus retratos. |
| [campus_cast.gd](../game/scripts/campus_cast.gd) | Texturas del personaje y elenco de NPC. |
| [campus_compass.gd](../game/scripts/campus_compass.gd) | Dibujo de la rosa de orientación. |

## Motores y presentación recreativa

| Archivo | Responsabilidad |
|---|---|
| [recreation_game.gd](../game/scripts/recreation_game.gd) | Contrato base de acción, revisión, fase, turno, pausa, final y serialización. |
| [chess_game.gd](../game/scripts/chess_game.gd) | Movimientos legales, jaque, promoción, finales, evaluación y rival de ajedrez. |
| [pool_game.gd](../game/scripts/pool_game.gd) | Billar de ocho bolas: tiro, colocación, grupos, objetivos legales, física y rival. |
| [legacy_pool_game.gd](../game/scripts/legacy_pool_game.gd) | Variante antigua de seis bolas utilizada para compatibilidad de sesiones. |
| [pong_game.gd](../game/scripts/pong_game.gd) | Saque, objetivo de paleta, puntos, física y rival de ping-pong. |
| [campus_property_game.gd](../game/scripts/campus_property_game.gd) | Ruta del campus: turnos, tiradas, propiedades, riqueza y rival. |
| [minigame_board.gd](../game/scripts/minigame_board.gd) | Tablero y entrada directa; traduce selección, promoción y acciones a señales. |
| [minigame_session_ui.gd](../game/scripts/minigame_session_ui.gd) | Crea/restaura motores, conecta tableros, ejecuta acciones, muestra reglas y suspende/guarda sesiones. |
| [minigame_preview.gd](../game/scripts/minigame_preview.gd) | Aspecto de las mesas dentro del campus. |
| [chess_piece_art.gd](../game/scripts/chess_piece_art.gd) | Texturas propias de piezas, con siluetas reconocibles y caché. |

`command(action, expected_revision)` rechaza revisiones obsoletas y acciones
incompatibles con el estado. `advance(delta)` mueve física o rival.
`serialize()`/`restore()` preservan la sesión, incluido el estado aleatorio de
64 bits como texto. La UI guarda en cambios discretos y suspende al salir;
evitar guardar todo el perfil en cada fotograma.

## Historia y demostración

| Archivo | Responsabilidad |
|---|---|
| [career_story.gd](../game/scripts/career_story.gd) | `generate`: ejecuta un modelo aislado con semilla/enfoque y produce capítulos, eventos y resumen. |
| [career_story_ui.gd](../game/scripts/career_story_ui.gd) | Configuración, capítulos, resumen, grafo y material de aprendizaje de la historia. |
| [career_presentation.gd](../game/scripts/career_presentation.gd) | Guion de orientación: capítulo actual, escritura, duración, pausa, detalle y avance en bucle. |
| [career_presentation_view.gd](../game/scripts/career_presentation_view.gd) | Terminal de presentación y controles; expone `animation_cue` y `pause_scene_requested` para arte pendiente. |

La historia tiene resultados simulados de un recorrido; la presentación es un
guion automático. No confundir los estados de esos módulos con la partida activa.

## Identidad visual y recursos procedurales

| Archivo | Responsabilidad |
|---|---|
| [neon_visuals.gd](../game/scripts/neon_visuals.gd) | Paletas y primitivas de líneas, texto, anillos, botones y paneles. |
| [mention_ambient.gd](../game/scripts/mention_ambient.gd) | Ambiente por mención en superficie reducida con desenfoque; respeta movimiento y bajo consumo. |
| [mention_art.gd](../game/scripts/mention_art.gd) | Ilustración temática de una mención. |
| [procedural_career_logo.gd](../game/scripts/procedural_career_logo.gd) | Emblema geométrico y sus efectos. |
| [pixel_app_icon.gd](../game/scripts/pixel_app_icon.gd) | Genera la síntesis pixel art para el icono de aplicación. |
| [pixel_mention_sprite.gd](../game/scripts/pixel_mention_sprite.gd) | Sprites temáticos por mención y color con caché. |
| [pixel_painter.gd](../game/scripts/pixel_painter.gd) | Primitivas para construir imágenes pixel art. |
| [pixel_style_box.gd](../game/scripts/pixel_style_box.gd) | `StyleBox` con marcos, esquinas, sombras, ruptura y estados de botón. |
| [broken_pixel_panel.gd](../game/scripts/broken_pixel_panel.gd) | Configuración del panel de ruptura grande. |
| [fracture_geometry.gd](../game/scripts/fracture_geometry.gd) | Dibujo geométrico de ruptura y terminal. |
| [fracture_animator.gd](../game/scripts/fracture_animator.gd) | Reloj compartido y registro de estilos/actores de efectos. |
| [menu_cave.gd](../game/scripts/menu_cave.gd) | Silueta, erosión, profundidad y escritura de terminal del inicio. |

## Recursos, herramientas y automatización

| Ruta | Función |
|---|---|
| [project.godot](../game/project.godot) y [main.tscn](../game/scenes/main.tscn) | Configuración y única escena de arranque versionada. |
| `game/assets/branding/`, `fonts/`, `ui/` | Iconos de aplicación, fuente bitmap y SVG de interfaz. [Procedencia de los SVG](../game/assets/ui/README.md). |
| `game/assets/cartography/` | Extracto local derivado OSM y su atribución. |
| [export_presets.cfg](../game/export_presets.cfg) | Windows Desktop, Linux Desktop y macOS Desktop; excluye pruebas y artefactos locales de la exportación. |
| [generate_pixel_font.py](../game/tools/generate_pixel_font.py) | Generador de la fuente bitmap con la biblioteca estándar de Python. |
| [prepare_pixel_icon.gd](../game/tools/prepare_pixel_icon.gd) | Generación de PNG/ICO a partir del dibujo del icono. |
| [prepare_campus_osm.py](../game/tools/prepare_campus_osm.py) | Convierte un extracto OSM/XML en datos locales del campus. |
| [export_campus_quadrants.gd](../game/tools/export_campus_quadrants.gd) | Exporta atlas de revisión 8 × 8; conserva su nombre histórico. |
| [benchmark_lightweight.gd](../game/tools/benchmark_lightweight.gd) | Medición acotada de mundo y efectos; no sustituye una sesión gráfica prolongada. |
| [write_engine_notices.gd](../game/tools/write_engine_notices.gd) | Produce avisos y licencias del motor para empaquetado. |
| [build_beta.py](../game/packaging/build_beta.py) | Exporta, arma paquetes, fuentes y manifiesto SHA-256 con la biblioteca estándar de Python. |
| [windows.nsi](../game/packaging/windows.nsi) y [install-linux.sh](../game/packaging/install-linux.sh) | Instalador NSIS y registro de instalación/desinstalación Linux. |
| [.github/workflows/ci.yml](../.github/workflows/ci.yml) | Importación y ejecución de todos los `test_*.gd` con detección de errores de script. |
| [.github/workflows/beta.yml](../.github/workflows/beta.yml) | Numeración, pruebas, empaquetado por plataforma y publicación automatizada. |
| [.github/actions/setup-godot/action.yml](../.github/actions/setup-godot/action.yml) | Prepara la versión fijada y verifica hashes de motor/plantillas. |

Los scripts de `game/tests/` son programas `SceneTree`; `test_*` verifica
comportamiento y `capture_*` genera evidencia visual. La tabla de pruebas por
área y los comandos están en [Desarrollo local](DESARROLLO_LOCAL.md).
Los `.uid` y ajustes `.import` versionados acompañan a sus recursos;
`game/.godot/` es caché regenerable e ignorada. Las carpetas `.tools/`,
`.test-artifacts/` y `build/` no son dependencias versionadas.

## Elegir un cambio sin mezclar responsabilidades

| Problema | Revisar primero | Comprobación asociada |
|---|---|---|
| Botón, texto, ficha o paginación | UI común, `student_campus`, `paged_view` | Diseño, navegación compacta e integración de campus. |
| Requisito, nota o expediente | `student_simulation`, catálogo, procedimientos | Simulación, almacenamiento y datos manipulados. |
| Aviso o pérdida de guardado | Controlador y dos almacenes | Recuperación gráfica, perfil global y persistencia. |
| Puerta, colisión o ubicación | Mundo, mapa, layout, escala e índice de colisión | Exploración, interiores y navegación. |
| Reloj, inventario o clase | Daily, Classes y UI de exploración | Rutina del campus e integración de oficinas/clases. |
| Mesa recreativa | Motor específico, contrato base y UI de sesión | Modelos, superficies y recuperación recreativa. |
| Datos institucionales | Registro de fuentes y motor/datos | Verificación documental antes de afirmar vigencia. |

Para funciones no listadas, buscar su definición y llamadas en el código actual.
Este mapa orienta la lectura; no reemplaza la revisión del método antes de editar.
