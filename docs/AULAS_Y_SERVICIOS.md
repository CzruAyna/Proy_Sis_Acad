# Aulas, laboratorios y servicios de la FNI

Revisión del 1 de enero de 2027 a partir de `e57f181`. Los niveles, el
equipamiento jugable y los servicios son recreaciones. Los ejercicios son
propios del juego y se pueden resolver sin modificar el expediente.

## Recorrido de prueba

1. Abre **Jugar** y entra al recorrido. En **G**, elige **1 Edificios**,
   **2 Tiendas y comida** o **3 Fotocopias**. Selecciona el destino y
   vuelve al recorrido con **M**. El mapa distingue los puestos en naranja,
   las copias en azul y el objetivo en amarillo. Al acercar aparecen nombres
   y accesos. Usa las flechas, **+**, **−** e **Inicio**.
2. Camina con WASD y usa **E** en la puerta o el puesto. En el juego Decanato
   tiene un nivel, el Bloque 100 tiene planta baja y un piso, y Ciclo Básico
   tiene planta baja y cuatro pisos. La escalera permite subir o bajar una
   planta por vez. **H** muestra las clases y talleres.
3. En Sistemas A o B, Física o Química, ve hasta la pizarra y pulsa **E**.
   Hay doce prácticas opcionales. Una respuesta correcta permite guardar el
   apunte. Con miopía puedes pedir lentes. Con cabeza de pollo necesitas
   copiar a mano si no llevas la agenda equipada.
4. En el exterior de Decanato o Ciclo Básico usa la fotocopiadora.
   Cada apunte cuesta un crédito la primera vez. **Tab → 3** abre Apuntes.
   Al repasar una copia puedes intentar recordar la última línea antes de
   revelarla. Las copias quedan vinculadas a la partida.
5. En Sistemas A entra al **Centro de datos** y acércate a las consolas.
   Reparte seis tareas entre tres servidores con **1–3**.
   Cada uno admite seis unidades. **U** deshace la última asignación.
   Al salir se conserva la finalización del reto, no los pasos intermedios.
6. En **Tu campus**, **L** abre los logros y **O** abre las opciones.
   El tablero muestra el avance de las metas públicas y reserva los secretos
   hasta descubrirlos. En visita libre no se conceden logros globales.

## Decisiones de implementación

- El índice por edificio y sala de `campus_map.gd` evita reconstruir todos
  los pisos para identificar un aula. El centro de datos se añade a las
  salas recreadas sin alterar el catálogo publicado LSIA. El registro de
  visitas conserva los nombres históricos y las posiciones de las escaleras.
- `campus_room_layout.gd` usa una semilla propia por ambiente y conserva la
  geometría de solo lectura para el arte y la colisión. Las sillas cambian
  de cantidad, posición, mano de la paleta y útiles. Una partida recargada
  encuentra la misma distribución sin alterar los sorteos de la simulación.
- `campus_room_art.gd` reutiliza las texturas de sillas y ladrillos.
  Los bancos de laboratorio y los equipos se dibujan con `campus_labs.gd`.
  El contenido de la práctica y la pizarra provienen del mismo registro.
  El reloj y los apuntes de clase proceden de `campus_classes.gd`.
- `campus_service_art.gd` reserva el área del personaje y evita solapes al
  colocar rótulos. `campus_services_ui.gd` presenta la oferta y los ejercicios.
  `campus_load_lab.gd` guarda el orden de asignaciones en una pila.
- Los campos opcionales `daily.copies` y `daily.lab_complete` empiezan vacíos
  en partidas antiguas. El inventario anterior de licor se conserva al
  guardar y queda fuera de la oferta, del uso y del conteo de espacios.
  El desbloqueo global sigue usando los identificadores existentes.

## Referencias y límites

| Referencia consultada | Qué orientó el dibujo | Qué falta comprobar |
|---|---|---|
| Dos fotos facilitadas por el usuario el 30 de diciembre de 2026 | Sillas de madera con paleta integrada, respaldos y patas, ladrillo y ventanales en un ambiente, revestimiento y proyector en el otro. | Edificio, aula, fecha y dimensiones. Las fotos se mantienen fuera del repositorio. |
| [Taller en la FNI de Oruro, galería de Bemorex](https://bemorex.com/comunidad) y [Computación de SIS-INF](https://www.sisinf.fni.uto.edu.bo/computacion/) | Estaciones con torres, pantallas y audífonos. Las actividades distinguen programación, cartografía, bases de datos y redes. | La imagen no identifica una sala LSIA o LSIB concreta. La página enumera cinco nombres aunque menciona cuatro instalaciones. |
| [Facultad Nacional de Ingeniería](https://www.fni.uto.edu.bo/) y [Aulas de Química](https://quimica.fni.uto.edu.bo/index.php/es/aulas) | Imagen de una práctica con bureta, paredes de ladrillo y separación entre aulas y laboratorios. | Disposición y equipos de cada ambiente. Los bancos, recipientes y mediciones son ilustrativos. |
| [Centro de datos de SIS-INF](https://www.sisinf.fni.uto.edu.bo/data-center/) | Armarios de red, servidores y respaldo eléctrico. | La ubicación en Sistemas A, el acceso y las consolas son decisiones de juego. La ficha describe acceso restringido. |
| [Convocatoria de Física de 2025](https://www.fni.uto.edu.bo/index.php/publicaciones/olimpiadas/item/download/286_13a7c6461f476d85c3a980f753b991c3) | Menciona Física Virtual en el aula 101 de planta baja. | En el juego se conserva CU-106 para mantener talleres y partidas. Falta confirmar equivalencia y planta vigente. El péndulo y el instrumental son recreaciones. |

Backend y datos deben contrastar los códigos y niveles con un plano fechado.
Frontend necesita referencias autorizadas de cada aula y puesto identificadas
por lugar y fecha. El criterio de cierre es poder relacionar una puerta,
una planta y una sala sin deducir capacidades de las sillas dibujadas.
Véanse [fuentes pendientes](PARA_BACKEND_DATOS_Y_FUENTES.txt) y
[referencias de interiores](REFERENCIAS_INTERIORES_FNI.md).

## Evidencia visual

Godot 4.7.2 en Windows, con una partida ficticia. La comparación usa el
código base y la revisión del campus. La sesión de muestra no representa
una partida real. El script [de capturas](../game/tests/capture_campus_services.gd)
escribe en `game/.test-artifacts/revision-campus/despues/` al ejecutarse
con el renderizador gráfico.

| Pantalla | Antes | Después |
|---|---|---|
| Tiendas | [Antes](evidencias/campus/antes/01-tiendas.png) | [Después](evidencias/campus/despues/01-tiendas.png) |
| Decanato | [Antes](evidencias/campus/antes/02-decanato.png) | [Después](evidencias/campus/despues/02-decanato.png) |
| Aula | [Antes](evidencias/campus/antes/03-aula.png) | [Después](evidencias/campus/despues/03-aula.png) |
| Mapa | [Antes](evidencias/campus/antes/04-mapa.png) | [Después](evidencias/campus/despues/04-mapa.png) |
| Guia | [Antes](evidencias/campus/antes/05-guia.png) | [Después](evidencias/campus/despues/05-guia.png) |
| Kiosco | [Antes](evidencias/campus/antes/06-kiosco.png) | [Después](evidencias/campus/despues/06-kiosco.png) |
| Opciones | [Antes](evidencias/campus/antes/07-opciones.png) | [Después](evidencias/campus/despues/07-opciones.png) |
| Logros | [Antes](evidencias/campus/antes/08-logros.png) | [Después](evidencias/campus/despues/08-logros.png) |

### Otras vistas comprobadas

- [Aula de ladrillo](evidencias/campus/despues/09-otra-aula.png)
- [Centro de datos](evidencias/campus/despues/10-Centro%20de%20datos.png)
- [Física](evidencias/campus/despues/10-CU-20.png)
- [Química](evidencias/campus/despues/10-CU-L-1.png)
- [Computación](evidencias/campus/despues/10-LSIA-1.png)
- [Redes](evidencias/campus/despues/10-LSIB-4.png)
- [Ingreso](evidencias/campus/despues/11-ingreso.png)
- [Mapa del ingreso](evidencias/campus/despues/12-mapa-acercado.png)
- [Práctica de medición](evidencias/campus/despues/13-practica.png)
- [Fotocopias](evidencias/campus/despues/14-fotocopias.png)
- [Repaso](evidencias/campus/despues/15-repaso.png)
- [Reparto de carga](evidencias/campus/despues/16-carga.png)
- [Aula a 900 × 640 con letra al 120 %](evidencias/campus/despues/17-compacto.png)
- [Guía de tiendas al 120 %](evidencias/campus/despues/18-tiendas-compacto.png)
