# Recuperación y protección de partidas

Revisión del 3 de diciembre de 2026 sobre `d0d414a`. La primera entrega
implementa las correcciones de persistencia propuestas en el documento externo
«SIS-INF Modo adulto y auditoria.md». Sus resultados de pruebas previas son
antecedentes del documento; las comprobaciones de esta entrega se registran
por separado en [Verificaciones](VERIFICACIONES.md).

## Estado actual

- `student_simulation.gd` comprueba tipos, enteros, notas, colecciones y
  registros académicos antes de usar un expediente. La inicialización directa
  rechaza un estado inválido mediante `load_error`, conserva el perfil recibido
  y deja `state` vacío; no debe continuarse una simulación con ese error.
- `simulation_save_store.gd` valida cada candidato antes de elegirlo: archivo
  principal, respaldo `.bak` y nombre antiguo. `read_slot_result()` distingue
  espacio vacío, carga normal, recuperación y archivos inválidos, con mensaje
  y procedencia. `read_slot()` conserva su contrato de devolver el perfil.
- Un espacio dañado permanece ocupado. La interfaz permite revisarlo o borrarlo
  con confirmación; la creación automática de carreras lo omite. La carga
  recuperada avisa que puede faltar progreso reciente y no sobrescribe el
  principal al mostrar el aviso.
- El guardado usa un temporal. Solo un principal validado puede sustituir al
  respaldo. Si no se puede actualizar el respaldo, se intenta confirmar el
  guardado y se muestra el aviso correspondiente. Un fallo del temporal o de
  su reemplazo continúa siendo un error de guardado.
- `global_profile_store.gd` separa la persistencia de logros del controlador.
  Escribe mediante temporal y valida las colecciones conocidas. Ante corrupción
  conserva una copia `.corrupt`, `.corrupt.1`, etc., sin sobrescribir una copia
  anterior. Si no puede preservar el original, bloquea su escritura durante
  esa sesión. El controlador informa del problema y reconstruye los logros
  recuperables de las partidas válidas; los logros exclusivos del perfil dañado
  no se pueden reconstruir necesariamente.
- `EXTRA_LOAD_MIN_AVERAGE` nombra el umbral de carga adicional sin cambiar su
  valor ni el cálculo. No se añade el límite de 60 semestres del ejemplo del
  informe: el juego admite recorridos más largos y no corresponde invalidar
  sus guardados por una nueva regla de validación.
- Los mensajes de resultado utilizan el color de texto del tema para conservar
  contraste con el fondo oscuro.

Las partidas antiguas sin `simulation` conservan su ruta de migración. La fase
`TITULADO` y las notas desconocidas de historiales heredados siguen admitidas.
Una versión de simulación desconocida se rechaza y se conserva sin convertir.
La validación es de formato y uso seguro de los campos cubiertos; no certifica
la autenticidad de un JSON local ni funciona como sistema contra trampas.

## Comprobaciones reproducibles

Desde la raíz, con Godot 4.7.2 disponible como `godot`:

```powershell
godot --headless --path game --script res://tests/test_save_tamper.gd
godot --headless --path game --script res://tests/test_simulation_storage.gd
godot --headless --path game --script res://tests/test_global_profile_storage.gd
godot --headless --path game --script res://tests/test_storage_recovery_ui.gd
godot --headless --path game --script res://tests/test_student_simulation.gd
```

La prueba del motor completa las cinco menciones y serializa, valida y recarga
después de cada semestre. Las pruebas de almacenamiento usan directorios propios
en `game/.test-artifacts/`, con datos ficticios. La de interfaz comprueba el
aviso de recuperación, el espacio dañado y la conservación del perfil global.
El parámetro `-- --capture`, sin `--headless`, genera la captura del aviso:

```powershell
godot --path game --script res://tests/test_storage_recovery_ui.gd -- --capture
```

![Aviso real de recuperación con datos ficticios](evidencias/guardado/partida-recuperada.png)

La imagen muestra el perfil recuperado y advierte sobre progreso reciente;
no acredita una prueba de corte físico de energía.

## Propuestas pendientes del informe externo

| Área responsable | Propuesta | Qué falta y criterio de cierre |
|---|---|---|
| Motor y frontend | Modo adulto, comandos y filtro único; ocultar objetos de tienda y mochila | Implementar conjuntamente la exclusión en Simular/demostración, confirmación, persistencia, indicador y pruebas de ambas modalidades. Esta entrega no cambia la tienda ni añade contenido adulto. |
| Frontend | Botones, pestañas, inventario, indicadores, rótulos y tipografías | Contrastar cada propuesta con las reglas visuales vigentes y las capturas del juego; comprobar navegación sin rueda y texto al 120 %. No adoptar automáticamente el rediseño del inicio sugerido en el informe. |
| Motor | Parciales, consecuencias de reprobación, final por semestres, economía y ritmo | Definir contratos compatibles con guardados anteriores y comprobar recorridos completos antes de cambiar reglas. |
| Frontend y motor | Modo docente, alto contraste y teclas configurables | Definir alcance y persistencia; verificar acceso por teclado y avisos de partidas de exploración. |
| Frontend | Animaciones laterales y personaje de pausa | Conservar el contrato de [pendientes de simulación](PENDIENTES_FRONTEND_SIMULACION.md); falta la prueba prolongada de demostración. |
| Diseño y motor | Amistades, eventos, trabajos, audio y demás ideas de la Parte C | Son propuestas de planificación; falta concretar una experiencia comprobable, recursos y licencia antes de integrarlas. |
| Backend/datos y usuario | Reglas, mallas, evaluación y contenido académico | Aportar originales de planes, resoluciones, reglamentos de notas/carga/recursado y material docente autorizado, con fecha y cohorte. No se verificaron nuevos datos institucionales. Véase [fuentes pendientes](PARA_BACKEND_DATOS_Y_FUENTES.txt). |

Quedan sin verificar cortes físicos durante una escritura, permisos reales de
disco lleno o denegado en cada plataforma y uso en Linux/macOS. Los errores de
respaldo y apertura del temporal se reproducen mediante rutas bloqueadas en las
pruebas. La revisión no valida todavía todos los campos de exploración, economía
o minijuegos: su ampliación corresponde a motor y debe conservar compatibilidad.
