# Guía de pruebas manuales: de la pantalla a SQL Server

Cada prueba indica **qué hacer en el sistema**, **qué debe verse en pantalla** y **qué debe aparecer en la base de datos**. Las consultas ya están escritas en `C:\Users\Ariana\Downloads\IC\ImperiumCross\bd\PRUEBAS_ConsultasVerificacion.sql`: ábrelo en SSMS, selecciona solo el bloque con el número de la prueba y pulsa **F5**.

Haz las pruebas **en orden**: algunas usan datos creados en las anteriores.

## Antes de empezar

1. En VS Code: **Terminal → Ejecutar tarea… → "Imperium Cross: iniciar todo"**. Espera a ver `Started BackendApplication` (backend) y `Ready` (frontend).
2. Abre Chrome en `http://localhost:3000`. La primera carga en modo desarrollo puede tardar cerca de un minuto; después es normal.
3. En SSMS abre `PRUEBAS_ConsultasVerificacion.sql` y ejecuta el **bloque 0** para anotar cuántas filas tiene cada tabla.

### Cuentas para entrar

| Rol            | Correo                                 | Contraseña      |
| -------------- | -------------------------------------- | --------------- |
| Administración | `lin.admin@imperiumcross.com`          | `Imperium-demo` |
| Recepción      | `milagros.recepcion@imperiumcross.com` | `Imperium-demo` |
| Entrenador     | `pedro.entrenador@imperiumcross.com`   | `Imperium-demo` |
| Socio          | `lucia.quispe.h@gmail.com`             | `Lucia2026`     |

### Turnos y horarios ya ocupados (para elegir bien)

Pedro atiende **lunes 10:00–23:00**, **miércoles 06:00–12:00** y **viernes 17:00–22:00**. Ya están tomados: lunes 19:00 y miércoles 07:00 (Lucía), viernes 18:00 (Diego), miércoles 08:00 y viernes 19:00 (Sofía). Las sesiones empiezan desde la próxima semana.

---

## 1. Inscripción web con Yape

|              |                                                                                                                                                          |
| ------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Dónde**    | Página de inicio (sin iniciar sesión) → **Inscribirme al Plan Premium**                                                                                  |
| **Datos**    | Valeria · Torres Quispe · `valeria.torres.q@gmail.com` · contraseña `Valeria2026` · teléfono `987451236` · DNI `45672318` · objetivo **Pérdida de peso** |
| **Horarios** | Lunes **18:00** y miércoles **09:00**                                                                                                                    |
| **Pago**     | Yape · código de aprobación `715284`                                                                                                                     |

**En pantalla:** "Inscripción confirmada", estado del pago **Pagado** y los dos horarios con el texto "Quedaron reservados…".

**En SQL (bloque 1):**

- `Usuario`: Valeria con rol **Cliente** y una contraseña que empieza con `$2a$`, es decir, cifrada.
- `Cliente`: objetivo **Perdida de peso**, con la rutina **Perdida de Peso** asignada.
- `Membresia`: **Activa**, de hoy a 30 días. `Pago`: **Pagado**, Yape, código `715284`.
- `ReservaEntrenamiento`: **2 filas** (lunes 18:00 y miércoles 09:00) con Pedro, y varias sesiones en cada una.

**Comprueba también:**

- Entra como Valeria: **Perfil → Mis horarios** muestra lunes y miércoles.
- Entra como Pedro: **Mis clientes → Próximas sesiones** muestra a Valeria.

## 2. Inscripción en efectivo (los horarios esperan al pago)

|             |                                                                                                                               |
| ----------- | ----------------------------------------------------------------------------------------------------------------------------- |
| **Dónde**   | Inicio → **Inscribirme al Plan Básico**                                                                                       |
| **Datos**   | Jorge Luis · Huamán Rojas · `jorge.huaman.r@hotmail.com` · `Jorge2026` · `956328417` · DNI `71836429` · **Ganancia muscular** |
| **Horario** | Viernes **20:00**                                                                                                             |
| **Pago**    | Efectivo                                                                                                                      |

**En pantalla:** "Inscripción registrada", pago **Pendiente** y el texto "Tus horarios se reservarán automáticamente cuando recepción confirme tu pago".

**En SQL (bloque 2A):** membresía y pago **Pendiente**, **1 fila** en `HorarioPendiente` (viernes 20:00) y **0** reservas.

**Ahora confirma el pago:**

1. Entra como **Recepción** → **Membresías y pagos** → en la fila de Jorge pulsa **Confirmar pago**.
2. **En pantalla:** "Pago confirmado… Se reservó 1 horario elegido en la inscripción."
3. **En SQL (bloque 2B):** membresía **Activa**, pago **Pagado**, `HorarioPendiente` en **0**, **1** reserva y sus sesiones.

## 3. Administración crea una recepcionista

|           |                                                                                                                                                   |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Dónde** | Administración → **Usuarios** → **+ Agregar usuario**                                                                                             |
| **Datos** | Karen Milagros · Salas Vega · DNI `46281937` · `943187265` · `karen.salas@imperiumcross.com` · rol **Recepción** · contraseña inicial `Karen2026` |

**En pantalla:** Karen aparece en la tabla.

**En SQL (bloque 3):** rol **Recepcionista**, estado `1` y contraseña cifrada (`$2a$`).

**Comprueba:** cierra sesión y entra con `karen.salas@imperiumcross.com` / `Karen2026`. Debe abrir el panel de Recepción.

## 4. Administración crea un cliente y lo edita

|           |                                                                                                                                           |
| --------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| **Dónde** | Administración → **Clientes** → **+ Agregar cliente**                                                                                     |
| **Datos** | Andrés Felipe · Cáceres Luna · DNI `73915264` · `962784153` · `andres.caceres.l@gmail.com` · **Fuerza** · contraseña inicial `Andres2026` |

**En SQL (bloque 4):** se crean `Usuario` y `Cliente`, con la rutina **Fuerza Avanzada** asignada.

**Ahora edítalo:** pulsa el lápiz de Andrés, cambia el teléfono a `962784160` y el objetivo a **Ganancia muscular**, y guarda.

**En SQL (bloque 4 otra vez):** teléfono nuevo. En las asignaciones, **Fuerza Avanzada** queda en `0` y **Ganancia Muscular** en `1`.

## 5. Matrículas: membresía en efectivo y confirmación

1. Administración → **Matrículas y pagos** → **+ Registrar membresía** → cliente **Andrés Felipe Cáceres Luna**, plan **Plan Pro**, método **Efectivo** → **Registrar pago pendiente**.
2. Vuelve a registrar otra membresía para Andrés. **Debe rechazarse** con: "Este cliente ya tiene un pago pendiente o una renovación programada…".
3. En la fila de Andrés pulsa **Confirmar pago**.

**En SQL (bloque 5):**

- Una sola membresía (el intento repetido no creó otra fila).
- Tras confirmar: membresía **Activa** y pago **Pagado**, por S/ 99.99.

## 6. Cambio de plan y cancelación

1. En la fila pagada de Andrés pulsa **Cambiar plan** → **Plan Premium** → "Después del …" → **Yape** → **Registrar cambio**.
2. **En SQL (bloque 5):** aparece una membresía **Premium Pendiente** que empieza **el día siguiente** al vencimiento del Plan Pro.
3. En esa fila pendiente pulsa **Cancelar** y acepta.
4. **En SQL (bloque 5):** esa membresía queda **Cancelada** con el pago **Anulado**. El Plan Pro sigue **Activa**.

## 7. Membresías (planes)

1. Administración → **Membresías** → **+ Agregar membresía**: `Plan Estudiante`, precio `49.90`, duración `30`, horas por semana `2`, cambio de horario `15`, descripción "Tarifa con carné universitario vigente".
2. **En SQL (bloque 7):** el plan aparece con estado `1`.
3. Edítalo y pon **Estado: Inactivo**. **En SQL:** estado `0`. Ya no se ofrece al registrar membresías.

## 8. Producto y venta en recepción

1. Administración → **Productos** → **+ Agregar producto**: `Creatina Monohidratada 300 g`, categoría **Suplemento**, precio `89.90`, stock `20`, stock mínimo `5`.
2. **En SQL (bloque 8):** producto activo con **stock 20**.
3. Entra como **Karen** (o Milagros) → **Venta de productos** → agrega la creatina, súmale una unidad (quedan 2) → **Cobrar S/ 179.80** → **Confirmar venta**.
4. **En pantalla:** comprobante de venta.
5. **En SQL (bloque 8):**
   - **stock 18**;
   - una venta de **179.80** a nombre de quien cobró;
   - la boleta `B001` con su número;
   - el detalle con 2 unidades.

## 9. Asistencia

1. Recepción → **Asistencia** → **+ Marcar asistencia** → busca `73915264` → elige a Andrés → **Confirmar asistencia**.
2. **En pantalla y en SQL (bloque 9):** Andrés con la hora de hoy y tipo **Ingreso**.
3. Intenta marcarlo otra vez: aparece "Este socio ya tiene un ingreso registrado para hoy" y el botón queda deshabilitado.
4. Busca a alguien sin membresía pagada y vigente: tampoco deja confirmar.

## 10. Horarios de entrenadores

1. Administración → **Horarios** → Pedro → **+ Agregar turno**: **Sábado 08:00 a 12:00** → **Guardar horario**.
2. **En SQL (bloque 10):** aparece el turno del sábado (`dia_semana = 6`).
3. Ahora pulsa **Quitar** en el turno del **lunes** y guarda. **Debe rechazarse** con "Hay … reservas activas el lunes…". **En SQL:** el lunes sigue ahí.
4. (Opcional) Quita el turno del sábado, que no tiene reservas, para dejarlo como estaba.

## 11. Reservas

1. Administración → **Reservas** → cliente y membresía: **Andrés … Plan Pro** → día **Miércoles** → hora **10:00** → **Crear reserva**.
2. **En SQL (bloque 11):** una reserva **Activa** de Andrés con sus sesiones semanales.
3. En la tabla de reservas pulsa **Cancelar** en la de Andrés y acepta.
4. **En SQL (bloque 11):** queda **Cancelada** con **0** sesiones reservadas.

## 12. Protección del entrenador con sesiones

1. Administración → **Usuarios** → icono de desactivar en **Pedro Navarro** → **Desactivar**.
2. **En pantalla:** "Este entrenador tiene N sesiones reservadas por delante…".
3. **En SQL (bloque 12):** Pedro sigue con estado `1`.

## 13. Entrenador: ejercicio, rutina y seguimiento

Entra como **Pedro**.

1. **Ejercicios** → **+ Nuevo ejercicio**:
   - Nombre `Hip thrust con barra`, grupo `Gluteos`, nivel **Medio**.
   - Descripción "Empuje de cadera apoyado en banco".
   - Indicaciones "Empuja con los talones".
2. **Rutina** → **+ Nueva rutina**:
   - Nombre `Glúteos y Piernas Intermedio`, objetivo **Fuerza**, nivel **Intermedio**.
   - Agrega **Hip thrust con barra**: _Series y repeticiones_, 4 × 10, descanso 90.
   - Agrega **Plancha**: _Series por tiempo_, 3 series de 45 s, descanso 30.
   - Pulsa **Guardar rutina**.
3. **En SQL (bloque 13):** el ejercicio, y la rutina con 2 detalles. La plancha tiene `series = 3`, `repeticiones = NULL` y `tiempo = 45`.
4. **Seguimiento** → **+** en Valeria → nota "Primera semana: buena técnica, subir carga el lunes" → guardar. Luego **Editar tu última nota** y cambia el texto.
5. **En SQL (bloque 13):** la nota a nombre de Pedro con la fecha de hoy y el texto editado.
6. (Opcional) Desactiva la rutina con el icono de la papelera. **En SQL:** `estado = 0`.

## 14. Portal del socio

Entra como **Valeria** (`valeria.torres.q@gmail.com` / `Valeria2026`).

1. **Pagos** → **Pagar ahora** → código `482917` → **Confirmar pago**.
2. **En pantalla:** "Renovación pagada con el código 482917. Vigencia del … al …". Empieza el día siguiente a su vencimiento.
3. Repite **Pagar ahora** con otro código: debe decir "Ya tienes una renovación programada…".
4. **Nutricional** → **Subir foto** → elige una foto de un plato → espera el análisis → **Guardar en mi día**. Luego elimínalo con la papelera.
5. **En SQL (bloque 14):**
   - una segunda membresía **Programada** y **Pagada**, con el código `482917`;
   - en `RegistroComida`, el plato con sus ingredientes; después de eliminarlo, `estado = 'Eliminado'`.

## 15. Olvidé mi contraseña

> Requiere la **contraseña de aplicación de Gmail** en la variable `MAIL_PASSWORD` (ver el README del backend). Sin ella, el enlace no se envía: aparece en la terminal del backend como `Enlace de recuperación para …`.

1. Cierra sesión → **¿Olvidaste tu contraseña?** → `valeria.torres.q@gmail.com` → **Enviar enlace**.
2. **En pantalla:** "Si el correo está registrado, te enviamos un enlace…". Prueba también con un correo que no exista: la respuesta es la misma.
3. **En SQL (bloque 15):** un registro nuevo con un hash de **64** caracteres, `usado = 0` y vencimiento a los 30 minutos.
4. Abre el enlace del correo → nueva contraseña `Valeria2027` dos veces → **Guardar contraseña**.
5. **En SQL (bloque 15):** `usado = 1`. La clave anterior ya no sirve y `Valeria2027` sí.
6. Abre el mismo enlace otra vez: "El enlace no es válido o ya expiró…".

## 16. Desactivar un cliente

1. Administración → **Reservas**: crea a Andrés una reserva el **viernes 21:00**.
2. Administración → **Clientes** → icono de desactivar en Andrés → **Desactivar**.
3. **En SQL (bloque 16):**
   - cliente y usuario en `0`;
   - **0** reservas activas;
   - **0** sesiones reservadas;
   - **0** rutinas activas.
4. Intenta entrar como Andrés: "El correo o la contraseña no coinciden."
5. Recepción **no** tiene el botón de desactivar clientes: es solo de Administración.

## 17. Dashboard y permisos

1. Administración → **Dashboard**: el gráfico de ingresos del mes debe ser igual al **bloque 17**, que suma pagos pagados y ventas por mes.
2. Entra como Valeria y escribe en la barra `localhost:3000/admin/usuarios`: debe devolverte a su portal.
3. Sin sesión, abre `localhost:3000/admin`: debe llevarte al inicio de sesión.

## 18. Sesión: una cuenta por navegador y «Atrás» después de salir

1. Entra como administrador. Abre una pestaña nueva con `localhost:3000/login`: no aparece el formulario, sino el panel del administrador.
2. En esa misma pestaña escribe `localhost:3000/socio/perfil`: te devuelve al panel del administrador.
3. Ten el administrador abierto en las dos pestañas. Pulsa **Salir** en una de ellas: la otra vuelve sola al inicio de sesión.
4. Entra como socio en una pestaña: la otra, que estaba en el login, pasa sola al portal del socio.
5. Recorre tres páginas del panel, pulsa **Salir** y luego **Atrás** varias veces: siempre quedas en el inicio de sesión, sin ver ni un instante la página anterior.

## 19. Eliminar clientes y asistencia marcada por el entrenador

1. Administración → **Clientes** → **Agregar cliente**: crea a Tomás Benites (DNI 75310864, objetivo Fuerza, contraseña Tomas2026).
2. En su fila pulsa el ícono de la papelera → **Eliminar**: desaparece de la lista.
   - SQL: `SELECT * FROM Usuario WHERE dni = '75310864'` no devuelve nada.
3. Haz lo mismo con Camila Rojas: aparece "No se puede eliminar: este cliente tiene pagos o compras registradas…". Puedes **Desactivarla** desde el mismo diálogo.
4. Entra como Pedro → **Mis clientes** → **Asistencia de mis clientes**. Ahí aparecen las sesiones que ya empezaron y siguen sin marcar.
5. Pulsa **Asistió** o **No asistió**:
   - SQL: `SELECT estado FROM SesionEntrenamiento WHERE id_sesion = …` muestra Completada o Ausente.
   - Si asistió, hay una fila nueva en `Asistencia` con `tipo_registro = 'Sesion'`.

## 20. Dashboard por mes y reservas

1. Administración → **Dashboard** → pulsa la barra **Oct** del gráfico. Todo pasa a octubre:
   - las tarjetas: Ingresos de octubre S/ 699.9, Nuevas membresías 10, Membresías vencidas 2;
   - la **Actividad de octubre 2026**, que muestra solo pagos, clientes y rutinas de octubre;
   - el **Detalle de octubre 2026**: matrículas, ventas, nuevos clientes, asistencias y pagos por método.
2. Compara los ingresos con SQL:
   ```sql
   SELECT SUM(monto) FROM Pago
   WHERE estado_pago = 'Pagado' AND fecha_pago >= '2026-10-01' AND fecha_pago < '2026-11-01';
   ```
3. Pulsa **Nov** y luego **Volver al mes actual**: la actividad y el detalle cambian con cada mes.
4. **Reservas** → la tabla muestra 6 filas por página, separadas en **Vigentes / Finalizadas / Canceladas**, con buscador.

---

## Al terminar

- Ejecuta otra vez el **bloque 0** y compáralo con lo que anotaste al inicio.
- Para borrar **solo** los datos de esta guía y poder repetirla: abre `PRUEBAS_LimpiarDatos.sql` en SSMS, conectado con tu cuenta de Windows, y pulsa **F5**. No toca a Lucía, Diego, Sofía, Melani ni al personal original.
