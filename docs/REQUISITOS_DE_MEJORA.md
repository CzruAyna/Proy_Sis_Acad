# Requisitos de mejora del juego

Registro del 3 de diciembre de 2026. El usuario adoptó los dos análisis
aportados como requisitos de mejora. Este registro conserva sus identificadores,
los relaciona con el código y distingue implementación, antecedentes y pendientes.
Los informes no sustituyen los resultados de las pruebas de esta versión.

## Procedencia y aplicación

- `SIS-INF Modo adulto y auditoria.md`: diagnóstico externo sobre `d0d414a`,
  especificación ADU, correcciones FIX, interfaz UI y propuestas GAME.
- `SIS-INF Analisis de capturas y mejoras de diseno.md`: revisión externa del
  catálogo de capturas, continuidad de UI y nuevas propuestas UI-12 a UI-23,
  BUG y CAP. Reconoce los avisos de recuperación incorporados en `ee3adb5`.

Los originales permanecen en la carpeta externa del usuario. Se adoptan sus
objetivos y criterios de comprobación; los fragmentos de código y diagnósticos
se contrastan con el juego antes de incorporarlos. Los plazos sugeridos en los
informes son estimaciones externas, no tiempos de trabajo registrados.

Se conservan pixel art, menú inicial de cuatro acciones, identidad de la partida,
azul para Sistemas, rojo para Informática, esferas, campus, pizarras y minijuegos.
Las mejoras usan botones y teclas, sin barras de desplazamiento ni rueda en menús.
La rueda sigue reservada al zoom de mapa y malla. La solicitud más reciente de
otro PR permite su rama temporal de revisión; al integrar se retira esa rama y
se conserva `main` sin revisiones abiertas.

Cuando una propuesta actualiza otra, se aplica la más reciente: UI-4 apunta a
filas compactas, sin fijar una cantidad que recorte el texto al 120 %. UI-9 no
reabre el diseño aprobado del inicio. Las propuestas que cambian reglas
académicas corresponden al responsable del motor y necesitan su validación;
no se aplican como arreglos de presentación.

## Estado vigente

Actualización del 1 de enero de 2027. Las mejoras del campus se detallan en
[Aulas, laboratorios y servicios](AULAS_Y_SERVICIOS.md).

| Requisito | Estado y evidencia | Pendiente y criterio de cierre |
|---|---|---|
| FIX-1: validar partidas | Implementado en `ee3adb5`; validación de estado y `test_save_tamper.gd`. | Mantener regresiones para estados antiguos y dañados. |
| FIX-2: recuperar y avisar | Implementado; principal, respaldo y avisos reales en `test_storage_recovery_ui.gd`. | Usabilidad con personas ajenas al desarrollo. |
| FIX-3: guardar aunque falle el respaldo | Implementado; advertencia sin impedir el reemplazo principal. | Mantener pruebas de fallos de almacenamiento. |
| FIX-4: perfil global robusto | Implementado; temporal, respaldo, copia del dañado y aviso. | Véase [auditoría de guardado](AUDITORIA_GUARDADO.md). |
| FIX-5: constante de carga extra | Implementado: `EXTRA_LOAD_MIN_AVERAGE`; sin cambiar el umbral. | Ninguno específico de presentación. |
| FIX-6: retirar licor del modo educativo | Implementado en `campus_daily.gd` y probado en `test_campus_services.gd`. | Conservar la compatibilidad de existencias antiguas al desarrollar ADU. |
| ADU-1: puerta central y comandos | Pendiente, motor/interfaz. | Predeterminado apagado, confirmación, persistencia, HUD y pruebas de exclusión de Simular/feria. |
| ADU-2: filtrar contenido adulto | Pendiente, motor/contenido. | Marcar datos, filtrar tiendas y guardar inventario oculto sin pérdida ni uso educativo. |
| ADU-3: bar oculto | Pendiente, contenido/interfaz. | Recurso propio, interacción jugable y filtro central comprobado. |
| ADU-4: diálogos y logros | Pendiente, contenido/motor. | Estados y logros separados, ocultos en educativo y demostración. |
| UI-1: botones reconocibles | Implementado: marco pixel art, iconos originales y foco; conservado inicio aprobado. | Revisión con estudiantes. |
| UI-2: pestañas activas | Implementado: cuatro pestañas operables con clic y F2–F5, icono y subrayado activo. | Mantener prueba de cambio de sección y límites de ventana. |
| UI-3: lectura sin texto fantasma | Implementado: ambiente detenido y oculto en lectura, tarjetas opacas y sin fractura interior. | Conservar ambiente temático en mallas y movimiento reducido. |
| UI-4: lista de materias compacta | Parcial: orientación y horario en una fila; búsqueda, filtro y ficha conservados. | Frontend: filas e insignias que aprovechen la ventana sin perder contenidos al 120 %. |
| UI-5: siglas de la malla | Pendiente de revisión visual, frontend. | Comparar posiciones y contraste en todas las menciones, estados y zoom. |
| UI-6: pasos de trámites | Parcial: botones visibles y cancelar destacado; flujo de oficinas existente. | Frontend: stepper de oficinas con estado, iconos y texto alternativo. |
| UI-7: necesidades del HUD | Implementado: barras, icono, porcentaje y aviso textual; ámbar desde 60 y rojo desde 80. | Pulso opcional desde 90 pendiente, sujeto a accesibilidad. |
| UI-8: mochila y celular | Pendiente, frontend. | Cuadrícula de inventario y estados de clases, con navegación sin rueda. |
| UI-9: inicio | Se conserva el diseño previamente aprobado. | Frontend: cualquier ajuste posterior debe respetar sus cuatro acciones y composición. |
| UI-10 / UI-12: tipografía y tokens | Parcial: `ui_design.gd`, función común, escala 80/100/120; migrados controles comunes, campus, paginador y demostraciones de estudio. | Frontend: migrar tamaños restantes de vistas especializadas; no se afirma que desaparecieron todos los literales. |
| UI-11: letreros próximos | Implementado en `campus_service_art.gd` y `test_campus_signs.gd`. | Validar señalización con jugadores. |
| UI-13: componentes compartidos | Parcial: botones, tarjetas, pestañas, iconos y necesidades reutilizables. | Frontend: ListRow, Badge, KeyCap y pantalla de muestra completa. |
| UI-14: tablero del campus | Parcial: pestañas activas y acción siguiente visible. | Frontend: resumen de progreso, dinero y fecha en tarjetas compactas. |
| UI-15: historial | Parcial: plan agrupado, nota sin decimales y resultado con símbolo; nota exacta en ayuda emergente. | Frontend: tabla y filtro; conservar cada intento y su plan de origen. |
| UI-16: tiendas | Filas con producto, efectos, saldo, precio e impedimentos de compra. | Revisar comprensión con jugadores. |
| UI-17: exámenes | Parcial: panel oscuro, pregunta legible, respuestas a ancho completo y teclas; proyectos y defensas amplían acciones. | Frontend/motor: puntos de avance y modelos de estudio propios por materia; no mostrar un modelo genérico como verificado. |
| UI-18: celebraciones | Pendiente, frontend. | Pantallas para semestre, auxiliatura y título usando los estados reales. |
| UI-19: logros | Filtros, medallas y metas con progreso en `achievement_board.gd`. | Mantener la reserva de secretos y pruebas del perfil global. |
| UI-20: feria | Pendiente, frontend/motor. | Texto grande, avance automático y exclusión de contenido adulto. |
| UI-21: reglas de minijuegos | Pendiente, frontend. | Ayuda breve, rival y dificultad identificables, controles completos. |
| UI-22: mapa y accesos | Rótulos según zoom, puertas y rutas a ocho puestos comprobadas. | Confirmar accesos reales con referencias fechadas. |
| UI-23: variedad de exteriores | Pendiente, frontend/datos. | Comparar recreaciones con referencias originales, sin inventar plantas reales. |
| BUG-1: páginas repetidas | Corregido en la herramienta de captura: usaba un índice como salto relativo. El paginador ofrece ahora `go_to_page`. | Mantener cobertura de todos los registros; no atribuir a la partida un fallo exclusivo del capturador. |
| BUG-2: texto de puertas | Pendiente de reproducción, frontend. | Recorrer entradas y salida; cambiar el rótulo únicamente donde el estado real sea incorrecto. |
| CAP-1: formularios y estados | Parcial: captura real desde Decanato, necesidades altas y comparativas antes/después. | Herramientas/frontend: completar celebraciones y feria cuando existan. |

## Motor, datos y experiencia de juego

| Requisito | Responsable y estado | Comprobación necesaria |
|---|---|---|
| GAME-1: más preguntas por parcial | Motor/contenido, pendiente. | Distribución de notas, transición de partidas y preguntas propias por materia. |
| GAME-2: consecuencias al reprobar | Motor/datos, pendiente de diseño y validación. | No convertir una propuesta de penalización en regla institucional. Comparar recorridos antes/después. |
| GAME-3: final tras muchos semestres | Motor, pendiente. | Límite como regla del juego explícita, cambio de carrera y guardado compatible. |
| GAME-4: indicador de ritmo | Motor/interfaz, pendiente. | Estimación identificada como simulación, sin prometer fecha de egreso real. |
| GAME-5: economía calibrada | Motor, pendiente. | Semana de compras reproducible, sin modificar precios solo por presentación. |
| GAME-6: calendario único | Motor/interfaz, pendiente de revisión del calendario vigente. | Celular, pizarra y HUD deben coincidir para la misma partida y hora. |
| GAME-7: catálogo y prerrequisitos | Motor/datos, pendiente de contraste. | Duplicados, ciclos y equivalencias comprobados; coordinar fuentes originales. |
| GAME-8: modo docente | Motor/interfaz, pendiente. | Aviso de partida modificada y acceso explícito a comandos de depuración. |
| GAME-9: accesibilidad | Parcial en necesidades y foco; resto pendiente de frontend. | Malla identificable sin color, reasignación y contraste, respetando movimiento reducido. |
| GAME-10: presentación de feria | Frontend, pendiente. | Animaciones laterales, personaje de pausa y bucle continuo de 30 minutos medido. |

Las ideas de la Parte C se conservan como backlog: actividades de estudio
diversas, proyectos, relaciones y rutinas de NPC, eventos de semestre, metas y
rejugabilidad, profundidad de economía e inventario, sonido y respuesta de las
acciones. Motor y contenido deben concretar cada prototipo y sus criterios antes
de declararlo completo. No se incorporan penalizaciones, probabilidades ni datos
institucionales por deducción de esas ideas. Las fuentes necesarias se coordinan
en [Datos para backend](PARA_BACKEND_DATOS_Y_FUENTES.txt).

## Evidencia de interfaz

`capture_interface_review.gd` crea un perfil ficticio, entra en Decanato y
renderiza campus, materias, formulario, tienda, necesidades altas y examen.
Incluye Informática y ventana de 900 × 640 con letra al 120 %. Las capturas de
`antes` corresponden a `ee3adb5` y las de `despues` al cambio de interfaz.

| Vista | Antes | Después |
|---|---|---|
| Campus | [Antes](evidencias/interfaz/antes/01-campus.png) | [Después](evidencias/interfaz/despues/01-campus.png) |
| Materias | [Antes](evidencias/interfaz/antes/02-materias.png) | [Después](evidencias/interfaz/despues/02-materias.png) |
| Formulario real | [Antes](evidencias/interfaz/antes/03-formulario-carta.png) | [Después](evidencias/interfaz/despues/03-formulario-carta.png) |
| Tienda | [Antes](evidencias/interfaz/antes/04-kiosco.png) | [Después](evidencias/interfaz/despues/04-kiosco.png) |
| Necesidades | [Antes](evidencias/interfaz/antes/05-necesidades.png) | [Después](evidencias/interfaz/despues/05-necesidades.png) |
| Examen | [Antes](evidencias/interfaz/antes/06-examen.png) | [Después](evidencias/interfaz/despues/06-examen.png) |
| Informática | [Antes](evidencias/interfaz/antes/07-campus-informatica.png) | [Después](evidencias/interfaz/despues/07-campus-informatica.png) |
| Letra 120 % | [Antes](evidencias/interfaz/antes/08-compacto-texto120.png) | [Después](evidencias/interfaz/despues/08-compacto-texto120.png) |

`test_ui_design.gd` comprueba pestañas en cinco menciones, dos ventanas y tres
escalas; navegación sin alterar el expediente; umbrales y actualización de
necesidades; formularios contextuales y acceso a cada registro del historial.
Las suites de navegación comprueban que los controles permanezcan alcanzables
sin rueda. Los resultados ejecutados se registran en
[Verificaciones](VERIFICACIONES.md). No sustituyen pruebas de usabilidad ni
certifican rendimiento en otros equipos.
