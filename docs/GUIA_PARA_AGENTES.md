# SIS-INF: guía de entrada para agentes

Revisión del 1 de enero de 2027 a partir de `e57f181`. Consulta también la
[guía de aulas y servicios](AULAS_Y_SERVICIOS.md).
Este documento permite continuar el proyecto sin depender de la conversación
que lo originó. Describe la implementación de ese corte; los resultados de
ejecución se distinguen de los requisitos todavía pendientes.

## Orden de lectura

1. Leer completos `AGENTS.md` y `REGLAS_USUARIO.txt` de la raíz cuando estén
   disponibles. Son instrucciones del proyecto y el registro acumulativo del
   usuario. Están ignorados por Git en este corte: pueden faltar en otra copia.
   No afirmar que se leyeron si no se recibieron; solicitar el registro al
   responsable para tareas que dependan de esas instrucciones.
2. Leer esta guía para entender el producto, sus flujos y sus límites.
3. Consultar el [mapa del código](MAPA_DEL_CODIGO.md) para localizar módulos.
4. Seguir [Desarrollo local](DESARROLLO_LOCAL.md) para ejecutar y comprobar.
5. Revisar [Requisitos de mejora](REQUISITOS_DE_MEJORA.md),
   [Coordinación](PENDIENTES_FRONTEND_SIMULACION.md) y la guía del área afectada.

El [índice general](README.md) enlaza las especificaciones de cada sistema.
La [guía de documentación](GUIA_DOCUMENTACION.md) explica cómo registrar cambios.

## Qué es el proyecto

SIS-INF es un juego de escritorio educativo de Godot 4.7.2, escrito en
GDScript, con una recreación pixel art de la FNI. La persona puede recorrer el
campus, estudiar y rendir actividades, tramitar documentos simulados y construir
un recorrido académico hasta la titulación. Todo el juego funciona localmente;
la ejecución ordinaria no necesita un servidor, una base de datos externa ni
credenciales. Python interviene en herramientas de recursos y empaquetado.

El alcance vigente comprende Ingeniería de Sistemas e Ingeniería Informática.
Sistemas ofrece tres menciones: Dirección y Gestión de Sistemas Empresariales,
Gestión de la Información y Modelamiento y Optimización de Recursos-Procesos.
Informática ofrece Desarrollo de Software y Telemática. Los nombres y reglas
usados por el juego no certifican normativa universitaria vigente.

El menú inicial contiene únicamente **Jugar, Simular, Opciones y Salir**:

| Flujo | Qué permite | Estado que utiliza |
|---|---|---|
| Jugar una partida | Crear o continuar uno de tres espacios; elegir nombre, carrera y mención; cursar, gestionar trámites y explorar. | Perfil individual con expediente, exploración y sesiones recreativas. |
| Visitar el campus | Recorrer espacios y mesas sin crear un expediente académico. | Sesión de visita en memoria. |
| Simular una historia | Generar capítulos de una carrera con semilla, enfoque, resultados y posibles aplazos, auxiliatura y graduación. | Modelo académico aislado; no ocupa un espacio de partida. |
| Terminal demostrativa | Presentar automáticamente ambas carreras y cinco menciones, en bucle, con pausa, velocidad y detalle. | Guion de orientación de solo lectura. |
| Opciones | Cambiar pantalla, movimiento, tamaño del texto, suavizado y bajo consumo. | Preferencias locales en `settings.cfg`. |

## Qué incluye el juego

### Recorrido académico

El motor controla inscripción y carga de materias, prerrequisitos y regulares,
paralelos, inicio del periodo, tres respuestas por materia, cierre y conservación
de intentos. Los proyectos tienen un flujo de prototipo, pruebas y entrega.
La interfaz ofrece búsqueda de materias, historial y malla interactiva.

Los expedientes simulados contienen pasos por oficina, documentos,
comprobantes, observaciones y cancelación. Los trámites académicos se atienden
en Decanato; las auxiliaturas, en Dirección de Carrera. Hay postulaciones,
competencia y trabajo de auxiliatura, y vías de titulación por excelencia,
tesis o proyecto. El motor decide requisitos y resultados; las pantallas
presentan esos estados y envían las acciones.

Consultar [Simulación del estudiante](SIMULACION_ESTUDIANTE.md) y
[Guía de juego](GUIA_Y_RUTINA_ESTUDIANTIL.md). Los umbrales del código son
parámetros del simulador; su existencia no confirma una regla institucional.

### Campus y vida cotidiana

La exploración incluye exteriores, edificios, aulas, pasillos, plantas,
escaleras, mobiliario, monumentos, NPC, perros e interacciones contextuales.
Hay mapa con zoom y flecha de orientación, minimapa, objetivo siguiente,
horario, celular, mochila, comida, bebida, equipamiento y recolección de botellas.
Hambre, sed y dinero pertenecen al sistema de vida diaria.

El campus utiliza geometría derivada de OpenStreetMap, ajustes de escala y
recreaciones artísticas propias. Se conserva la orientación indicada por el
usuario: norte a la derecha, sur a la izquierda, este abajo y oeste arriba.
La matriz 8 × 8 es material de revisión; no es una cuadrícula del mapa jugable.
La iluminación alterna día/noche con reloj acelerado. Las rutinas, caricias y
el encuentro raro de Piedritas conservan estado entre guardados.

Consultar [Exploración](EXPLORACION_FNI.md),
[Cartografía](CARTOGRAFIA_FNI_Y_ESCALA.md) y
[Vida y rendimiento](VIDA_CAMPUS_Y_RENDIMIENTO.md). La distribución interior y
la sede del centro siguen sujetas a fuentes originales pendientes.

### Sala recreativa

Hay cuatro mesas contra rivales locales: ajedrez, billar de ocho bolas,
ping-pong y Ruta del campus. Sus motores validan acciones y revisiones,
avanzan física o rival y serializan las sesiones. La variante antigua de
billar se conserva para recuperar sesiones anteriores.

Las partidas recreativas tienen estado propio: ganar una mesa no cambia notas
ni concede automáticamente un título académico. Véase
[Sala de juegos del bloque E](JUEGOS_BLOQUE_E.md).

### Presentación y accesibilidad

El arte y la tipografía son pixel art. Sistemas usa azul e Informática rojo;
las menciones tienen ambientes propios. El inicio conserva la ruptura negra,
la terminal interior y el emblema geométrico. Las pantallas de lectura usan
tarjetas opacas y ocultan el ambiente de texto.

La interfaz prioriza teclado, foco visible, botones, pestañas y paginación.
La rueda se usa para zoom en mapa y malla; los menús no dependen de rueda,
sliders ni barras de desplazamiento. Se contemplan letra al 80/100/120 %,
movimiento reducido y bajo consumo. Los indicadores de necesidades combinan
icono, porcentaje, color y aviso textual.

Controles de referencia: WASD/flechas para recorrer, E para interactuar,
Tab para mochila, M para mapa, G para guía, H para horario, C para celular,
F2–F5 para secciones de la partida y Escape para volver o pausar según la vista.
La ayuda de cada pantalla es la referencia contextual. F10 abre la consola
académica opcional en una partida; el modo docente propuesto sigue pendiente.

## Cómo está organizado

La escena principal contiene un `Control` con `game.gd`. La mayor parte de las
pantallas y dibujos se construye mediante código: no buscar una escena `.tscn`
para cada menú. Los módulos de presentación usan `Control` o `RefCounted` y
mantienen referencias al controlador; varios usan `WeakRef`.

```mermaid
flowchart TD
    Start[project.godot → scenes/main.tscn] --> Game[game.gd]
    Game --> UI[student_campus.gd]
    UI -->|acciones validadas| Sim[student_simulation.gd]
    Sim --> Data[catalog.gd / uto_curricula.gd]
    Sim --> Steps[simulation_procedures.gd]
    Sim -->|snapshot y resultados| UI
    Game --> Store[simulation_save_store.gd / global_profile_store.gd]
    Game --> Explorer[campus_exploration_ui.gd]
    Explorer --> World[campus_world.gd]
    World --> Daily[campus_daily.gd / campus_classes.gd / campus_life.gd]
    Explorer --> Tables[minigame_session_ui.gd → motores recreativos]
    Game --> Story[career_story_ui.gd → career_story.gd → modelo aislado]
    Game --> Demo[career_presentation_view.gd → career_presentation.gd]
```

El [mapa del código](MAPA_DEL_CODIGO.md) cubre los 77 scripts de ejecución del
corte y las herramientas. [Arquitectura](ARQUITECTURA.md) explica los contratos
y la separación de responsabilidades.

## Datos y guardado: lo que otro agente necesita saber

| Dato | Propietario y contrato |
|---|---|
| `current_profile` | Perfil de la partida en el controlador; contiene identidad y estados de los módulos. |
| `simulation` | Expediente del motor académico. Fases `INSCRIPCION`, `CURSANDO`, `TITULADO`; historial, inscripciones, documentos, pagos, trámites y actividades. |
| `campus_exploration` | Posición, orientación, ambiente/planta, visitas y estados de exploración, vida cotidiana y población. |
| `minigames` | Sesiones recreativas independientes; conservar versión, revisión y estado aleatorio serializado. |
| Perfil global | Logros y acumulaciones entre partidas en `perfil_global.json`. |
| Preferencias | `ConfigFile` en `settings.cfg`, sección `game`; no es JSON. |

`user://` conserva deliberadamente el nombre histórico
`Godot/app_userdata/CAMPUS EN JUEGO`. En Windows se ubica bajo `%APPDATA%`.
Cambiar esa configuración puede dejar inaccesibles partidas existentes.

Las partidas usan `partidas/solo_partida_1.json` a `solo_partida_3.json`,
con temporales y respaldos. La lectura considera principal, `.bak` y formato
antiguo `partida_N.json`, validando antes de aceptar. El resultado diferencia
espacio vacío, datos válidos, recuperación y datos inválidos. El perfil global
dañado se preserva como `.corrupt` con sufijos si hace falta. Si no puede
preservarse, se bloquea su escritura. Véase
[Protección de partidas](AUDITORIA_GUARDADO.md).

No construir datos de prueba sobre partidas personales. Usar directorios
aislados como explica [Desarrollo local](DESARROLLO_LOCAL.md).

## Límites de implementación y trabajo pendiente

Los dos análisis externos adoptados por el usuario están desglosados en
[Requisitos de mejora](REQUISITOS_DE_MEJORA.md). FIX-1 a FIX-5 pertenecen a la
entrega de robustez; UI-1, UI-2, UI-3 y las barras de UI-7 se incorporaron en la
entrega de interfaz. Otras propuestas están parciales o pendientes.

En particular, no existe todavía el filtro central de modo adulto, sus comandos
ni una modalidad alternativa de inventario. FIX-6 excluye el licor de la
tienda y de la mochila activa. El guardado conserva los objetos antiguos. También faltan cambios de equilibrio,
varios componentes visuales, mochila en cuadrícula, celebraciones y feria.
Las ilustraciones laterales y el personaje de pausa de la demostración están
pendientes. Una señal o un boceto no equivalen a una funcionalidad terminada.

Los originales institucionales, cohortes, mallas, fuentes y fotografías pendientes
se coordinan en [Datos para backend](PARA_BACKEND_DATOS_Y_FUENTES.txt).
Los mapas y fotos originales del usuario permanecen fuera del repositorio;
la base derivada OSM conserva su atribución. El código y documentación propios
son `GPL-3.0-or-later`; los terceros conservan sus condiciones.
[Alcance de licencia](LICENCIA_CODIGO_LIBRE.md).

## Cómo continuar y colaborar

Antes de editar, comprobar el estado local y revisar las funciones afectadas y
sus llamadas. Si la tarea es visual, trabajar sobre presentación; si hace falta
cambiar una regla, documentar el requisito para motor/datos. No resolver un
problema de espacio cambiando una nota, una carga o un requisito académico.

La preferencia registrada es conservar el trabajo integrado en `main`, sin
ramas adicionales ni revisiones abiertas al terminar. No reescribir el historial
ni descartar trabajo ajeno. La petición de esta guía no crea por sí misma una
tarea en otro agente.

Un encargo útil para colaborar debe incluir:

```text
Objetivo y comportamiento esperado:
Código de referencia y estado local:
Archivos o módulo a cargo:
Contratos e invariantes que deben conservarse:
Dependencias o archivos compartidos con otro responsable:
Prueba de reproducción y comprobaciones necesarias:
Pendientes, fuentes faltantes y criterio de cierre:
Resultado entregado: archivos, motivo, pruebas ejecutadas y límites:
```

Evitar que dos responsables editen simultáneamente `game.gd`, los datos
curriculares o el mismo documento de coordinación sin acordar el alcance.
La evidencia debe separar pruebas ejecutadas, inspección de código y propuestas.
Antes de cerrar, releer las reglas completas disponibles y revisar el diff.
La respuesta de cierre comienza con `tipo: descripción breve` y explica
cambios, comprobaciones y lo que sigue sin verificar.

## Evidencia y mantenimiento de esta guía

El registro del 3 de diciembre documenta 34 suites y 114.270 aserciones de la
entrega de interfaz. Es un resultado histórico, no una ejecución del lector ni
una garantía permanente. Los resultados y límites están en
[Verificaciones](VERIFICACIONES.md). La revisión documental del 21 de diciembre
se registra allí por separado.

Las capturas comparativas versionadas están en
[Requisitos de mejora](REQUISITOS_DE_MEJORA.md#evidencia-de-interfaz).
Las galerías, ZIP y capturadores adicionales bajo `game/.test-artifacts/` son
artefactos locales ignorados: otra copia puede no tenerlos. No usarlos como
dependencia del juego o de una prueba versionada.

Actualizar esta guía cuando cambien las entradas, persistencia, contratos,
herramientas o estado de los requisitos. Revisar el código del checkout actual
antes de tratar el corte `e57f181` como estado vigente de una copia posterior.
